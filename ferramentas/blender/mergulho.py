"""Teste do mergulho: a câmera voa até um planeta, atravessa a crosta e continua lá dentro, sem cortes.

Lá dentro fica o mundo do assunto (aqui, os trilhos de Lógica de Programação).
Todos os tempos vêm das frases da narração.

Uso:
  blender -b -P ferramentas/blender/mergulho.py -- --audio narracao.wav --tempos narracao.tempos.json --saida renders/mergulho/quadros
Opções:
  --segundos 1,5,9   renderiza só os quadros desses instantes
"""
import argparse
import bisect
import json
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from prologo import FPS, RAIZ, criar_ceu, duracao_wav, hex_linear, material_emissivo, material_planeta

RAIO = 140.0
BITOLA = 0.6


def ler_argumentos():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--audio", required=True)
    p.add_argument("--tempos", required=True)
    p.add_argument("--saida", required=True)
    p.add_argument("--segundos")
    p.add_argument("--largura", type=int, default=1280)
    p.add_argument("--altura", type=int, default=720)
    return p.parse_args(argv)


def q(segundo):
    return 1 + round(segundo * FPS)


class Linha:
    """Polilinha percorrida por distância, para o trem andar sobre o mesmo traçado dos trilhos."""

    def __init__(self, pontos):
        self.pontos = pontos
        self.acum = [0.0]
        for a, b in zip(pontos, pontos[1:]):
            self.acum.append(self.acum[-1] + math.dist(a, b))
        self.total = self.acum[-1]

    def em(self, s):
        s = min(max(s, 0.0), self.total - 1e-6)
        i = min(max(bisect.bisect_right(self.acum, s) - 1, 0), len(self.pontos) - 2)
        a, b = self.pontos[i], self.pontos[i + 1]
        f = (s - self.acum[i]) / max(self.acum[i + 1] - self.acum[i], 1e-6)
        return (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f), math.atan2(b[1] - a[1], b[0] - a[0])


def reta(a, b, n=12):
    return [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n + 1)]


def curva_s(a, b, n=48):
    """Sai e chega na horizontal, como um desvio de trilho."""
    pontos = []
    for i in range(n + 1):
        f = i / n
        pontos.append((a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * (0.5 - 0.5 * math.cos(math.pi * f))))
    return pontos


def circulo(centro, raio, voltas=1, n=128):
    """Começa embaixo e gira no sentido anti-horário, entrando na mesma direção do trilho reto."""
    passos = n * voltas
    return [(centro[0] + raio * math.cos(-math.pi / 2 + math.tau * voltas * i / passos),
             centro[1] + raio * math.sin(-math.pi / 2 + math.tau * voltas * i / passos))
            for i in range(passos + 1)]


def juntar(*trechos):
    pontos = []
    for t in trechos:
        pontos += t if not pontos else t[1:]
    return pontos


def material_solido(nome, cor, rugosidade=0.5):
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    base = mat.node_tree.nodes["Principled BSDF"]
    base.inputs["Base Color"].default_value = (*cor, 1)
    base.inputs["Roughness"].default_value = rugosidade
    return mat


def criar_trilho(nome, pontos, material):
    linha = Linha(pontos)
    for lado in (-1, 1):
        curva = bpy.data.curves.new(f"{nome} {lado}", "CURVE")
        curva.dimensions = "3D"
        curva.bevel_depth = 0.13
        curva.bevel_resolution = 2
        spline = curva.splines.new("POLY")
        spline.points.add(len(pontos) - 1)
        for i, p in enumerate(pontos):
            _, ang = linha.em(linha.acum[i])
            spline.points[i].co = (p[0] - math.sin(ang) * BITOLA * lado, p[1] + math.cos(ang) * BITOLA * lado, 0.32, 1)
        curva.materials.append(material)
        bpy.context.collection.objects.link(bpy.data.objects.new(f"{nome} {lado}", curva))
    dormente = bpy.data.meshes.get("Dormente")
    if dormente is None:
        bpy.ops.mesh.primitive_cube_add(size=1)
        modelo = bpy.context.object
        dormente = modelo.data
        dormente.name = "Dormente"
        dormente.materials.append(material_solido("Dormente", (0.09, 0.06, 0.05), 0.8))
        bpy.data.objects.remove(modelo)
    s = 0.4
    while s < linha.total:
        (x, y), ang = linha.em(s)
        obj = bpy.data.objects.new("Dormente", dormente)
        obj.location = (x, y, 0.1)
        obj.rotation_euler = (0, 0, ang)
        obj.scale = (0.32, 2.0, 0.2)
        bpy.context.collection.objects.link(obj)
        s += 1.1


def planeta_oco(planeta):
    """Por fora é o planeta do prólogo. Por dentro, a mesma casca vira o céu do mundo interior."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=192, ring_count=96, radius=RAIO)
    casca = bpy.context.object
    casca.name = planeta["nome"]
    casca.visible_shadow = False
    bpy.ops.object.shade_smooth()
    mat = material_planeta(planeta)
    nos, lig = mat.node_tree.nodes, mat.node_tree.links
    saida = nos["Material Output"]
    base = nos["Principled BSDF"]

    coord = nos.new("ShaderNodeTexCoord")
    separa = nos.new("ShaderNodeSeparateXYZ")
    faixa = nos.new("ShaderNodeMapRange")
    faixa.inputs["From Min"].default_value = 0
    faixa.inputs["From Max"].default_value = RAIO
    ceu = nos.new("ShaderNodeValToRGB")
    cor = hex_linear(planeta["cor"])
    ceu.color_ramp.elements[0].position = 0.0
    ceu.color_ramp.elements[0].color = (*[c * 0.42 for c in cor], 1)
    ceu.color_ramp.elements[1].position = 0.8
    ceu.color_ramp.elements[1].color = (0.012, 0.012, 0.05, 1)
    meio = ceu.color_ramp.elements.new(0.22)
    meio.color = (cor[0] * 0.10 + 0.012, cor[1] * 0.07 + 0.012, cor[2] * 0.05 + 0.05, 1)
    emissao = nos.new("ShaderNodeEmission")
    geometria = nos.new("ShaderNodeNewGeometry")
    mistura = nos.new("ShaderNodeMixShader")
    lig.new(coord.outputs["Object"], separa.inputs[0])
    lig.new(separa.outputs["Z"], faixa.inputs["Value"])
    lig.new(faixa.outputs["Result"], ceu.inputs["Fac"])
    lig.new(ceu.outputs["Color"], emissao.inputs["Color"])
    lig.new(geometria.outputs["Backfacing"], mistura.inputs[0])
    lig.new(base.outputs[0], mistura.inputs[1])
    lig.new(emissao.outputs[0], mistura.inputs[2])
    lig.new(mistura.outputs[0], saida.inputs["Surface"])
    casca.data.materials.append(mat)


def criar_chao(planeta):
    bpy.ops.mesh.primitive_circle_add(vertices=256, radius=RAIO - 1, fill_type="NGON")
    chao = bpy.context.object
    chao.name = "Chão"
    mat = bpy.data.materials.new("Chão")
    mat.use_nodes = True
    nos, lig = mat.node_tree.nodes, mat.node_tree.links
    base = nos["Principled BSDF"]
    base.inputs["Base Color"].default_value = (0.018, 0.018, 0.035, 1)
    base.inputs["Roughness"].default_value = 0.55
    base.inputs["Emission Color"].default_value = (*hex_linear(planeta["cor"]), 1)
    coord = nos.new("ShaderNodeTexCoord")
    separa = nos.new("ShaderNodeSeparateXYZ")
    lig.new(coord.outputs["Object"], separa.inputs[0])

    def linhas(eixo):
        """Devolve 1 perto de cada linha da grade, que se repete a cada 6 unidades."""
        operacoes = [("DIVIDE", 6), ("FRACT", None), ("SUBTRACT", 0.5), ("ABSOLUTE", None), ("GREATER_THAN", 0.488)]
        saida = separa.outputs[eixo]
        for operacao, valor in operacoes:
            no = nos.new("ShaderNodeMath")
            no.operation = operacao
            if valor is not None:
                no.inputs[1].default_value = valor
            lig.new(saida, no.inputs[0])
            saida = no.outputs[0]
        return saida

    maior = nos.new("ShaderNodeMath")
    maior.operation = "MAXIMUM"
    lig.new(linhas("X"), maior.inputs[0])
    lig.new(linhas("Y"), maior.inputs[1])
    forca = nos.new("ShaderNodeMath")
    forca.operation = "MULTIPLY"
    forca.inputs[1].default_value = 0.28
    lig.new(maior.outputs[0], forca.inputs[0])
    lig.new(forca.outputs[0], base.inputs["Emission Strength"])
    chao.data.materials.append(mat)


def criar_poeira(planeta):
    """Pontos de luz no ar dão noção de profundidade quando a câmera se move."""
    random.seed(7)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=1)
    modelo = bpy.context.object
    malha = modelo.data
    malha.materials.append(material_emissivo("Poeira", hex_linear(planeta["cor"]), 5))
    bpy.data.objects.remove(modelo)
    for _ in range(140):
        ang, r = random.uniform(0, math.tau), random.uniform(25, 115)
        obj = bpy.data.objects.new("Poeira", malha)
        obj.location = (math.cos(ang) * r, math.sin(ang) * r, random.uniform(4, 75))
        obj.scale = (random.uniform(0.1, 0.32),) * 3
        bpy.context.collection.objects.link(obj)


def criar_horizonte(planeta):
    """Sol interno e silhuetas ao longe. Os blocos ficam fora da área dos trilhos e da câmera."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, radius=12, location=(0, 90, 42))
    sol = bpy.context.object
    sol.name = "Sol interno"
    sol.visible_shadow = False
    bpy.ops.object.shade_smooth()
    sol.data.materials.append(material_emissivo("Sol interno", (1, 0.82, 0.55), 4))

    bpy.ops.mesh.primitive_cube_add(size=1)
    modelo = bpy.context.object
    malha = modelo.data
    malha.materials.append(material_solido("Bloco", (0.05, 0.042, 0.07), 0.7))
    bpy.data.objects.remove(modelo)
    random.seed(21)
    colocados = 0
    while colocados < 110:
        ang, r = random.uniform(0, math.tau), random.uniform(58, 128)
        x, y = math.cos(ang) * r, math.sin(ang) * r
        if -75 < y < 28:
            continue
        altura = random.uniform(5, 30) * (r / 90)
        obj = bpy.data.objects.new("Bloco", malha)
        obj.location = (x, y, altura / 2)
        obj.rotation_euler = (0, 0, random.uniform(0, math.pi))
        obj.scale = (random.uniform(3, 9), random.uniform(3, 9), altura)
        bpy.context.collection.objects.link(obj)
        colocados += 1


def criar_nuvens(camera, planeta, quadro_centro):
    """Plano colado na câmera: a nave atravessa a atmosfera e a troca de mundo fica coberta."""
    bpy.ops.mesh.primitive_plane_add(size=6)
    plano = bpy.context.object
    plano.name = "Atmosfera"
    plano.visible_shadow = False
    plano.parent = camera
    plano.location = (0, 0, -2)
    mat = bpy.data.materials.new("Atmosfera")
    mat.use_nodes = True
    mat.surface_render_method = "BLENDED"
    nos, lig = mat.node_tree.nodes, mat.node_tree.links
    nos.remove(nos["Principled BSDF"])
    coord = nos.new("ShaderNodeTexCoord")
    ruido = nos.new("ShaderNodeTexNoise")
    ruido.noise_dimensions = "4D"
    ruido.inputs["Scale"].default_value = 2.2
    ruido.inputs["Detail"].default_value = 10
    densidade = nos.new("ShaderNodeValue")
    # Opacidade = ruído + 2 * densidade - 1: em 0 não há nuvem, em 1 ela cobre tudo.
    dobro = nos.new("ShaderNodeMath")
    dobro.operation = "MULTIPLY_ADD"
    dobro.inputs[1].default_value = 2
    dobro.inputs[2].default_value = -1
    soma = nos.new("ShaderNodeMath")
    soma.operation = "ADD"
    soma.use_clamp = True
    cores = nos.new("ShaderNodeValToRGB")
    cor = hex_linear(planeta["cor"])
    cores.color_ramp.elements[0].position = 0.3
    cores.color_ramp.elements[0].color = (*cor, 1)
    cores.color_ramp.elements[1].position = 0.7
    cores.color_ramp.elements[1].color = (1, 0.93, 0.78, 1)
    emissao = nos.new("ShaderNodeEmission")
    emissao.inputs["Strength"].default_value = 1.3
    transparente = nos.new("ShaderNodeBsdfTransparent")
    mistura = nos.new("ShaderNodeMixShader")
    lig.new(coord.outputs["Object"], ruido.inputs["Vector"])
    lig.new(densidade.outputs[0], dobro.inputs[0])
    lig.new(ruido.outputs["Fac"], soma.inputs[0])
    lig.new(dobro.outputs[0], soma.inputs[1])
    lig.new(ruido.outputs["Fac"], cores.inputs["Fac"])
    lig.new(cores.outputs["Color"], emissao.inputs["Color"])
    lig.new(soma.outputs[0], mistura.inputs[0])
    lig.new(transparente.outputs[0], mistura.inputs[1])
    lig.new(emissao.outputs[0], mistura.inputs[2])
    lig.new(mistura.outputs[0], nos["Material Output"].inputs["Surface"])
    plano.data.materials.append(mat)
    for quadro, valor in ((quadro_centro - 26, 0), (quadro_centro - 4, 1), (quadro_centro + 4, 1), (quadro_centro + 26, 0)):
        densidade.outputs[0].default_value = valor
        densidade.outputs[0].keyframe_insert("default_value", frame=quadro)
    for quadro, valor in ((quadro_centro - 30, 0), (quadro_centro + 30, 4)):
        ruido.inputs["W"].default_value = valor
        ruido.inputs["W"].keyframe_insert("default_value", frame=quadro)


def criar_rotulo(texto, posicao, tamanho, camera, fonte, janelas, cor=(1, 1, 1)):
    dados = bpy.data.curves.new(texto, "FONT")
    dados.body = texto
    if fonte:
        dados.font = fonte
    dados.size = tamanho
    dados.align_x = "CENTER"
    dados.align_y = "CENTER"
    dados.materials.append(material_emissivo(texto, cor, 1.6))
    rotulo = bpy.data.objects.new(texto, dados)
    rotulo.location = posicao
    bpy.context.collection.objects.link(rotulo)
    rotulo.constraints.new("COPY_ROTATION").target = camera
    rotulo.scale = (0, 0, 0)
    rotulo.keyframe_insert("scale", frame=1)
    for comeco, fim in janelas:
        for quadro, valor in ((q(comeco) - 1, 0), (q(comeco) + 8, 1), (q(fim), 1), (q(fim) + 8, 0)):
            if quadro >= 1:
                rotulo.scale = (valor,) * 3
                rotulo.keyframe_insert("scale", frame=quadro)


def hermite(tabela, t):
    """Distância percorrida em função do tempo: cada ponto da tabela é (tempo, distância, velocidade)."""
    if t <= tabela[0][0]:
        return tabela[0][1]
    for (t0, s0, v0), (t1, s1, v1) in zip(tabela, tabela[1:]):
        if t <= t1:
            d = t1 - t0
            u = (t - t0) / d
            return ((2 * u**3 - 3 * u**2 + 1) * s0 + (u**3 - 2 * u**2 + u) * d * v0
                    + (-2 * u**3 + 3 * u**2) * s1 + (u**3 - u**2) * d * v1)
    return tabela[-1][1]


def criar_trem(linha, tabela, total, planeta):
    corpo = material_solido("Vagão", hex_linear(planeta["cor"]), 0.35)
    teto = material_solido("Teto", (0.03, 0.03, 0.05), 0.4)
    farol = material_emissivo("Farol do trem", (1, 0.95, 0.8), 12)
    vagoes = []
    for n, recuo in enumerate((0.0, 3.3, 6.6)):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 1.15))
        caixa = bpy.context.object
        caixa.name = f"Vagão {n}"
        caixa.scale = (2.9, 1.5, 1.2)
        caixa.data.materials.append(corpo)
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 1.85))
        cima = bpy.context.object
        cima.name = f"Teto {n}"
        cima.scale = (2.6, 1.3, 0.2)
        cima.data.materials.append(teto)
        pivo = bpy.data.objects.new(f"Trem {n}", None)
        bpy.context.collection.objects.link(pivo)
        caixa.parent = pivo
        cima.parent = pivo
        if n == 0:
            bpy.ops.mesh.primitive_uv_sphere_add(radius=0.3, location=(1.5, 0, 1.2))
            luz = bpy.context.object
            luz.data.materials.append(farol)
            luz.parent = pivo
        vagoes.append((pivo, recuo))
    for pivo, recuo in vagoes:
        anterior = None
        for quadro in range(1, total + 1, 2):
            s = hermite(tabela, (quadro - 1) / FPS) + 6.6 - recuo
            (x, y), ang = linha.em(s)
            if anterior is not None:
                while ang - anterior > math.pi:
                    ang -= math.tau
                while ang - anterior < -math.pi:
                    ang += math.tau
            anterior = ang
            pivo.location = (x, y, 0.0)
            pivo.rotation_euler = (0, 0, ang)
            pivo.keyframe_insert("location", frame=quadro)
            pivo.keyframe_insert("rotation_euler", frame=quadro)


def animar_luz(material, chaves, entrada="Emission Strength"):
    base = material.node_tree.nodes["Principled BSDF"]
    for quadro, valor in chaves:
        base.inputs[entrada].default_value = valor
        base.inputs[entrada].keyframe_insert("default_value", frame=quadro)


def pulso(nome, linha, inicio, fim, cor):
    """Uma luz corre pelo desvio para mostrar o caminho antes do trem usá-lo."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.55)
    bola = bpy.context.object
    bola.name = nome
    bola.data.materials.append(material_emissivo(nome, cor, 5))
    bola.scale = (0, 0, 0)
    bola.keyframe_insert("scale", frame=1)
    bola.keyframe_insert("scale", frame=q(inicio) - 1)
    passos = max(q(fim) - q(inicio), 1)
    for i in range(0, passos + 1, 2):
        (x, y), _ = linha.em(linha.total * i / passos)
        bola.location = (x, y, 0.9)
        bola.keyframe_insert("location", frame=q(inicio) + i)
    bola.scale = (1, 1, 1)
    bola.keyframe_insert("scale", frame=q(inicio) + 2)
    bola.keyframe_insert("scale", frame=q(fim))
    bola.scale = (0, 0, 0)
    bola.keyframe_insert("scale", frame=q(fim) + 4)


def criar_sinal(posicao, tempo_verde):
    x, y = posicao
    bpy.ops.mesh.primitive_cylinder_add(radius=0.14, depth=5, location=(x, y, 2.5))
    poste = bpy.context.object
    poste.data.materials.append(material_solido("Poste", (0.15, 0.15, 0.18)))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.75, location=(x, y, 5.4))
    lampada = bpy.context.object
    bpy.ops.object.shade_smooth()
    mat = material_emissivo("Sinal", (1.0, 0.45, 0.02), 3.5)
    lampada.data.materials.append(mat)
    animar_luz(mat, [(q(tempo_verde) - 1, (1.0, 0.45, 0.02, 1)), (q(tempo_verde) + 1, (0.05, 1.0, 0.25, 1))], "Emission Color")


def animar_camera(camera, alvo, chaves):
    for segundo, posicao, mira in chaves:
        camera.location = posicao
        camera.keyframe_insert("location", frame=q(segundo))
        alvo.location = mira
        alvo.keyframe_insert("location", frame=q(segundo))


def principal():
    args = ler_argumentos()
    planetas = json.loads((RAIZ / "godot" / "conteudo" / "planetas.json").read_text(encoding="utf-8"))
    planeta = next(p for p in planetas if p["id"] == 1)
    frases = json.loads(Path(args.tempos).read_text(encoding="utf-8"))
    duracao = duracao_wav(args.audio)
    total = math.ceil(duracao * FPS)

    def frase(trecho):
        return next(f for f in frases if trecho in f["texto"])

    t_entrar = frase("Vamos entrar")
    t_dentro = frase("Aqui dentro")
    t_divide = frase("se dividem")
    t_sim = frase("por cima")
    t_nao = frase("por baixo")
    t_nome = frase("se e senão")
    t_verde = frase("ficou verde")
    t_circulo = frase("volta em círculo")
    t_laco = frase("um laço")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    criar_ceu()

    dados = bpy.data.cameras.new("Nave")
    dados.lens = 26
    dados.clip_start = 0.1
    dados.clip_end = 3000
    camera = bpy.data.objects.new("Nave", dados)
    bpy.context.collection.objects.link(camera)
    bpy.context.scene.camera = camera
    alvo = bpy.data.objects.new("Alvo", None)
    bpy.context.collection.objects.link(alvo)
    mira = camera.constraints.new("TRACK_TO")
    mira.target = alvo
    mira.track_axis = "TRACK_NEGATIVE_Z"
    mira.up_axis = "UP_Y"

    sol = bpy.data.lights.new("Sol", "SUN")
    sol.energy = 3.2
    objeto_sol = bpy.data.objects.new("Sol", sol)
    bpy.context.collection.objects.link(objeto_sol)
    objeto_sol.rotation_euler = (math.radians(50), 0, math.radians(-35))

    planeta_oco(planeta)
    criar_chao(planeta)
    criar_poeira(planeta)
    criar_horizonte(planeta)

    # Traçado: reta, desvio, junção, círculo e saída.
    centro_laco, raio_laco = (38.0, 9.0), 9.0
    reta_inicial = reta((-48, 0), (-8, 0))
    sobe = juntar(curva_s((-8, 0), (8, 9)), reta((8, 9), (14, 9), 4), curva_s((14, 9), (30, 0)))
    desce = juntar(curva_s((-8, 0), (8, -9)), reta((8, -9), (14, -9), 4), curva_s((14, -9), (30, 0)))
    antes_laco = reta((30, 0), (38, 0), 6)
    saida = reta((38, 0), (120, 0), 24)

    trilho = material_emissivo("Trilho", (0.75, 0.78, 0.9), 0.5)
    verde = hex_linear("#3DDC84")
    laranja = hex_linear("#FF6B35")
    trilho_sim = material_emissivo("Trilho sim", verde, 0.25)
    trilho_nao = material_emissivo("Trilho não", laranja, 0.25)
    trilho_laco = material_emissivo("Trilho laço", hex_linear(planeta["cor"]), 0.5)
    criar_trilho("Reta", reta_inicial, trilho)
    criar_trilho("Sim", sobe, trilho_sim)
    criar_trilho("Não", desce, trilho_nao)
    criar_trilho("Antes do laço", antes_laco, trilho)
    criar_trilho("Laço", circulo(centro_laco, raio_laco), trilho_laco)
    criar_trilho("Saída", saida, trilho)
    criar_sinal((-12, 3.6), t_verde["inicio"])

    animar_luz(trilho_sim, [(q(t_sim["inicio"]) - 2, 0.25), (q(t_sim["inicio"]) + 8, 2.0), (q(t_sim["fim"]) + 4, 0.8), (q(t_verde["inicio"]), 0.8), (q(t_verde["inicio"]) + 10, 2.0)])
    animar_luz(trilho_nao, [(q(t_nao["inicio"]) - 2, 0.25), (q(t_nao["inicio"]) + 8, 2.0), (q(t_nao["fim"]) + 4, 0.8), (q(t_verde["inicio"]), 0.8), (q(t_verde["inicio"]) + 10, 0.1)])
    animar_luz(trilho_laco, [(q(t_circulo["inicio"]) - 2, 0.5), (q(t_circulo["inicio"]) + 15, 1.8)])
    pulso("Pulso sim", Linha(sobe), t_sim["inicio"], t_sim["fim"], verde)
    pulso("Pulso não", Linha(desce), t_nao["inicio"], t_nao["fim"], laranja)

    # O caminho do trem passa duas vezes pelo círculo. O trem começa com o último vagão no início da reta.
    caminho = Linha(juntar(reta_inicial, sobe, antes_laco, circulo(centro_laco, raio_laco, voltas=2), saida))
    parada = 26.0
    s_laco = Linha(juntar(reta_inicial, sobe, antes_laco)).total - 6.6
    s_fim = s_laco + 2 * math.tau * raio_laco + 10
    velocidade = (s_fim - s_laco) / (duracao - t_circulo["inicio"])
    criar_trem(caminho, [
        (t_dentro["inicio"], 0.0, 0.0),
        (t_divide["inicio"] + 1.2, parada, 0.0),
        (t_verde["inicio"] + 0.6, parada, 0.0),
        (t_circulo["inicio"], s_laco, velocidade),
        (duracao, s_fim, velocidade),
    ], total, planeta)

    fonte_win = Path("C:/Windows/Fonts/segoeuib.ttf")
    fonte = bpy.data.fonts.load(str(fonte_win)) if fonte_win.exists() else None
    criar_rotulo(planeta["nome"], (0, 0, RAIO * 1.28), 32, camera, fonte, [(0.2, t_entrar["inicio"] - 0.2)])
    criar_rotulo("SIM", (6, 13, 3), 3.8, camera, fonte, [(t_sim["inicio"], t_verde["inicio"] + 1.5)], verde)
    criar_rotulo("NÃO", (6, -15.5, 1.5), 2.8, camera, fonte, [(t_nao["inicio"], t_verde["inicio"] + 1.5)], laranja)
    criar_rotulo("SE / SENÃO (if / else)", (4, 8, 13), 3.2, camera, fonte, [(t_nome["inicio"], t_verde["inicio"] + 1.5)])
    criar_rotulo("LAÇO (loop)", (38, 9, 1.2), 2.6, camera, fonte, [(t_laco["inicio"], duracao)])

    # A direção de entrada aponta para o meio dos trilhos, para o mundo aparecer logo depois das nuvens.
    d = Vector((-0.42, -0.72, 0.55)).normalized()
    centro = Vector((0, 0, 0))
    cruzar = t_entrar["fim"]
    criar_nuvens(camera, planeta, q(cruzar))
    animar_camera(camera, alvo, [
        (0.0, d * 640, centro),
        (t_entrar["inicio"], d * 400, centro),
        (cruzar - 0.7, d * (RAIO + 25), centro),
        (cruzar, d * RAIO, centro),
        (cruzar + 0.7, d * (RAIO - 50), Vector((-20, 0, 0))),
        (t_dentro["inicio"] + 1.6, Vector((-50, -46, 14)), Vector((-25, 20, 22))),
        (t_dentro["fim"], Vector((-36, -30, 10)), Vector((-28, 0, 3))),
        (t_divide["inicio"] + 1.5, Vector((1, -44, 18)), Vector((3, 0, 6))),
        (t_verde["inicio"] + 0.5, Vector((3, -44, 18)), Vector((4, 0, 6))),
        (t_circulo["inicio"] - 0.2, Vector((20, -38, 16)), Vector((24, 2, 4))),
        (t_circulo["inicio"] + 2, Vector((37, -36, 18)), Vector((38, 8, 4))),
        (duracao, Vector((41, -33, 17)), Vector((38, 8, 4))),
    ])

    cena = bpy.context.scene
    cena.render.engine = "BLENDER_EEVEE"
    cena.render.resolution_x = args.largura
    cena.render.resolution_y = args.altura
    cena.render.fps = FPS
    cena.frame_start = 1
    cena.frame_end = total
    cena.render.image_settings.file_format = "PNG"
    cena.eevee.taa_render_samples = 32
    cena.view_settings.view_transform = "AgX"
    cena.view_settings.look = "AgX - Medium High Contrast"
    print(f"[mergulho] {total} quadros, cruza a crosta em {cruzar:.2f} s")

    # Absoluto: o Blender não resolve caminhos relativos a partir da pasta atual.
    saida_dir = Path(args.saida).resolve()
    saida_dir.mkdir(parents=True, exist_ok=True)
    if args.segundos:
        for texto in args.segundos.split(","):
            cena.frame_set(q(float(texto)))
            cena.render.filepath = str(saida_dir / f"t{float(texto):05.1f}.png")
            bpy.ops.render.render(write_still=True)
    else:
        cena.render.filepath = str(saida_dir) + "/"
        bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    principal()

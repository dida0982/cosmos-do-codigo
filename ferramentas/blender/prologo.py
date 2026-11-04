"""Teste de pipeline: voo pelo universo com os 14 planetas, sincronizado com a narração.

Uso:
  blender -b -P ferramentas/blender/prologo.py -- --audio narracao.wav --saida renders/prologo/
Opções:
  --tempos tempos.json   sincroniza as conexões com a frase que contém "conectado"
  --previa 6             renderiza só 6 quadros espalhados pelo vídeo
"""
import argparse
import json
import math
import sys
import wave
from pathlib import Path

import bpy
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
FPS = 30


def ler_argumentos():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--audio", required=True)
    p.add_argument("--saida", required=True)
    p.add_argument("--tempos")
    p.add_argument("--previa", type=int, default=0)
    p.add_argument("--largura", type=int, default=1280)
    p.add_argument("--altura", type=int, default=720)
    return p.parse_args(argv)


def duracao_wav(caminho):
    with wave.open(caminho) as w:
        return w.getnframes() / w.getframerate()


def hex_linear(cor):
    """Converte #RRGGBB para RGB linear, que é o espaço de cor dos materiais."""
    def canal(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(canal(int(cor[i:i + 2], 16) / 255) for i in (1, 3, 5))


def criar_ceu():
    mundo = bpy.data.worlds.new("Universo")
    bpy.context.scene.world = mundo
    mundo.use_nodes = True
    nos, lig = mundo.node_tree.nodes, mundo.node_tree.links
    fundo = nos["Background"]
    fundo.inputs["Strength"].default_value = 1.0
    coord = nos.new("ShaderNodeTexCoord")
    estrelas = nos.new("ShaderNodeTexVoronoi")
    estrelas.inputs["Scale"].default_value = 260
    rampa = nos.new("ShaderNodeValToRGB")
    rampa.color_ramp.elements[0].position = 0.0
    rampa.color_ramp.elements[0].color = (6, 6, 7, 1)
    rampa.color_ramp.elements[1].position = 0.07
    rampa.color_ramp.elements[1].color = (0, 0, 0, 1)
    nebulosa = nos.new("ShaderNodeTexNoise")
    nebulosa.inputs["Scale"].default_value = 1.6
    nebulosa.inputs["Detail"].default_value = 8
    mistura = nos.new("ShaderNodeMix")
    mistura.data_type = "RGBA"
    mistura.inputs["A"].default_value = (0.002, 0.003, 0.010, 1)
    mistura.inputs["B"].default_value = (0.020, 0.008, 0.045, 1)
    soma = nos.new("ShaderNodeMix")
    soma.data_type = "RGBA"
    soma.blend_type = "ADD"
    soma.inputs["Factor"].default_value = 1.0
    lig.new(coord.outputs["Generated"], estrelas.inputs["Vector"])
    lig.new(coord.outputs["Generated"], nebulosa.inputs["Vector"])
    lig.new(estrelas.outputs["Distance"], rampa.inputs["Fac"])
    lig.new(nebulosa.outputs["Fac"], mistura.inputs["Factor"])
    lig.new(mistura.outputs["Result"], soma.inputs["A"])
    lig.new(rampa.outputs["Color"], soma.inputs["B"])
    lig.new(soma.outputs["Result"], fundo.inputs["Color"])


def material_planeta(planeta):
    mat = bpy.data.materials.new(planeta["nome"])
    mat.use_nodes = True
    nos, lig = mat.node_tree.nodes, mat.node_tree.links
    base = nos["Principled BSDF"]
    base.inputs["Roughness"].default_value = 0.65
    cor = hex_linear(planeta["cor"])

    ruido = nos.new("ShaderNodeTexNoise")
    ruido.noise_dimensions = "4D"
    ruido.inputs["Scale"].default_value = 6.0
    ruido.inputs["Detail"].default_value = 15
    ruido.inputs["W"].default_value = planeta["id"] * 3.7
    rampa = nos.new("ShaderNodeValToRGB")
    rampa.color_ramp.elements[0].position = 0.35
    rampa.color_ramp.elements[0].color = (*[c * 0.25 for c in cor], 1)
    rampa.color_ramp.elements[1].position = 0.68
    rampa.color_ramp.elements[1].color = (*cor, 1)
    relevo = nos.new("ShaderNodeBump")
    relevo.inputs["Strength"].default_value = 0.6
    lig.new(ruido.outputs["Fac"], rampa.inputs["Fac"])
    lig.new(rampa.outputs["Color"], base.inputs["Base Color"])
    lig.new(ruido.outputs["Fac"], relevo.inputs["Height"])
    lig.new(relevo.outputs["Normal"], base.inputs["Normal"])

    # Brilho na borda: lê como atmosfera e separa o planeta do fundo escuro.
    fresnel = nos.new("ShaderNodeFresnel")
    fresnel.inputs["IOR"].default_value = 1.25
    base.inputs["Emission Color"].default_value = (*cor, 1)
    potencia = nos.new("ShaderNodeMath")
    potencia.operation = "MULTIPLY"
    potencia.inputs[1].default_value = 1.6
    lig.new(fresnel.outputs["Fac"], potencia.inputs[0])
    lig.new(potencia.outputs["Value"], base.inputs["Emission Strength"])
    return mat


def material_emissivo(nome, cor, forca=2.5):
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    base = mat.node_tree.nodes["Principled BSDF"]
    base.inputs["Base Color"].default_value = (0, 0, 0, 1)
    base.inputs["Emission Color"].default_value = (*cor, 1)
    base.inputs["Emission Strength"].default_value = forca
    return mat


def posicao_planeta(indice, total):
    """Espiral suave: os sistemas ficam vizinhos porque a lista segue a ordem do mapa."""
    angulo = indice / total * math.tau * 1.15
    raio = 15 + indice * 1.55
    altura = math.sin(indice * 1.4) * 3.2
    return Vector((math.cos(angulo) * raio, math.sin(angulo) * raio, altura))


def quebrar_nome(nome):
    """Nomes longos em duas linhas, para o rótulo não invadir o planeta vizinho."""
    palavras = nome.split()
    if len(nome) <= 16 or len(palavras) < 2:
        return nome
    meio = min(range(1, len(palavras)), key=lambda i: abs(len(" ".join(palavras[:i])) - len(nome) / 2))
    return " ".join(palavras[:meio]) + "\n" + " ".join(palavras[meio:])


def criar_planetas(planetas, camera, fonte):
    for i, p in enumerate(planetas):
        p["pos"] = posicao_planeta(i, len(planetas))
        bpy.ops.mesh.primitive_uv_sphere_add(segments=96, ring_count=48, radius=p["raio"], location=p["pos"])
        esfera = bpy.context.object
        esfera.name = p["nome"]
        bpy.ops.object.shade_smooth()
        esfera.data.materials.append(material_planeta(p))

        texto = bpy.data.curves.new(f"Rotulo {p['id']}", "FONT")
        texto.body = quebrar_nome(p["nome"])
        if fonte:
            texto.font = fonte
        texto.size = 1.6
        texto.align_x = "CENTER"
        texto.align_y = "BOTTOM"
        rotulo = bpy.data.objects.new(f"Rotulo {p['id']}", texto)
        bpy.context.collection.objects.link(rotulo)
        rotulo.location = p["pos"] + Vector((0, 0, p["raio"] * 1.2))
        p["rotulo"] = rotulo
        texto.materials.append(material_emissivo(f"Rotulo {p['id']}", (1, 1, 1), 1.4))
        restricao = rotulo.constraints.new("COPY_ROTATION")
        restricao.target = camera


def criar_conexoes(planetas, quadro_inicio, quadros_por_linha):
    """Cada linha cresce de um planeta ao outro, uma depois da outra."""
    por_id = {p["id"]: p for p in planetas}
    pares = sorted({tuple(sorted((p["id"], c))) for p in planetas for c in p["conecta"]})
    passo = quadros_por_linha / 3
    for n, (a, b) in enumerate(pares):
        pa, pb = por_id[a], por_id[b]
        curva = bpy.data.curves.new(f"Conexao {a}-{b}", "CURVE")
        curva.dimensions = "3D"
        curva.bevel_depth = 0.05
        curva.bevel_resolution = 2
        linha = curva.splines.new("BEZIER")
        linha.bezier_points.add(1)
        direcao = (pb["pos"] - pa["pos"]).normalized()
        inicio = pa["pos"] + direcao * pa["raio"]
        fim = pb["pos"] - direcao * pb["raio"]
        arco = Vector((0, 0, (fim - inicio).length * 0.07))
        linha.bezier_points[0].co = inicio
        linha.bezier_points[0].handle_left = inicio
        linha.bezier_points[0].handle_right = inicio + (fim - inicio) * 0.33 + arco
        linha.bezier_points[1].co = fim
        linha.bezier_points[1].handle_left = fim - (fim - inicio) * 0.33 + arco
        linha.bezier_points[1].handle_right = fim
        curva.materials.append(material_emissivo(f"Conexao {a}-{b}", hex_linear(pa["cor"]), 3.0))
        objeto = bpy.data.objects.new(f"Conexao {a}-{b}", curva)
        bpy.context.collection.objects.link(objeto)
        comeco = quadro_inicio + n * passo
        curva.bevel_factor_end = 0.0
        curva.keyframe_insert("bevel_factor_end", frame=comeco)
        curva.bevel_factor_end = 1.0
        curva.keyframe_insert("bevel_factor_end", frame=comeco + quadros_por_linha)
    return len(pares)


def animar_camera(camera, alvo, planetas, inicio_conexoes, total):
    """Para em cada planeta citado na narração e abre para a vista geral quando as conexões surgem."""
    por_id = {p["id"]: p for p in planetas}
    paradas = [1, 4, 7, 14]
    fim_voo = inicio_conexoes - 25
    janela = fim_voo / len(paradas)

    def chave(posicao, mira, quadro):
        camera.location = posicao
        camera.keyframe_insert("location", frame=quadro)
        alvo.location = mira
        alvo.keyframe_insert("location", frame=quadro)

    for n, pid in enumerate(paradas):
        p = por_id[pid]
        fora = Vector((p["pos"].x, p["pos"].y, 0)).normalized()
        lado = Vector((-fora.y, fora.x, 0))
        perto = p["pos"] + fora * (p["raio"] * 5.6) + Vector((0, 0, p["raio"] * 1.1))
        chegada = 1 if n == 0 else n * janela + janela * 0.3
        if n > 0:
            # Sobe no meio do trajeto para não atravessar os planetas do caminho.
            acima = (anterior_pos + perto) / 2 + Vector((0, 0, 16))
            chave(acima, (anterior_alvo + p["pos"]) / 2, (n * janela + chegada) / 2)
        chave(perto - lado * p["raio"] * 0.35, p["pos"], chegada)
        anterior_pos = perto + lado * p["raio"] * 0.35
        anterior_alvo = p["pos"]
        chave(anterior_pos, p["pos"], (n + 1) * janela)

    for p in planetas:
        p["rotulo"].scale = (0, 0, 0)
        p["rotulo"].keyframe_insert("scale", frame=1)
    for n, pid in enumerate(paradas):
        rotulo = por_id[pid]["rotulo"]
        comeco = 1 if n == 0 else n * janela + janela * 0.3
        for quadro, tamanho in ((comeco - 1, 0), (comeco + 8, 0.34), ((n + 1) * janela - 2, 0.34), ((n + 1) * janela + 6, 0)):
            if quadro < 1:
                continue
            rotulo.scale = (tamanho,) * 3
            rotulo.keyframe_insert("scale", frame=quadro)
    for p in planetas:
        p["rotulo"].scale = (0, 0, 0)
        p["rotulo"].keyframe_insert("scale", frame=inicio_conexoes - 5)
        p["rotulo"].scale = (1, 1, 1)
        p["rotulo"].keyframe_insert("scale", frame=inicio_conexoes + 15)

    xs = [p["pos"].x for p in planetas]
    ys = [p["pos"].y for p in planetas]
    centro = Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, 0))
    chave(centro + Vector((0, -44, 72)), centro, inicio_conexoes)
    chave(centro + Vector((0, -48, 78)), centro, total)

def configurar_render(args, total):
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


def quadro_das_conexoes(args, total):
    if args.tempos:
        for frase in json.loads(Path(args.tempos).read_text(encoding="utf-8")):
            if "conectado" in frase["texto"].lower():
                return int(frase["inicio"] * FPS)
    return int(total * 0.56)


def principal():
    args = ler_argumentos()
    planetas = json.loads((RAIZ / "godot" / "conteudo" / "planetas.json").read_text(encoding="utf-8"))
    total = math.ceil(duracao_wav(args.audio) * FPS)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    criar_ceu()

    dados = bpy.data.cameras.new("Nave")
    dados.lens = 32
    dados.clip_end = 500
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
    sol.energy = 3.5
    sol.use_shadow = False  # Planetas distantes não devem projetar manchas uns nos outros.
    objeto_sol = bpy.data.objects.new("Sol", sol)
    bpy.context.collection.objects.link(objeto_sol)
    objeto_sol.rotation_euler = (math.radians(58), 0, math.radians(35))

    farol = bpy.data.lights.new("Farol", "SUN")
    farol.energy = 2.2
    farol.use_shadow = False
    objeto_farol = bpy.data.objects.new("Farol", farol)
    bpy.context.collection.objects.link(objeto_farol)
    objeto_farol.parent = camera
    objeto_farol.rotation_euler = (math.radians(25), math.radians(-30), 0)

    fonte_win = Path("C:/Windows/Fonts/segoeuib.ttf")
    fonte = bpy.data.fonts.load(str(fonte_win)) if fonte_win.exists() else None
    criar_planetas(planetas, camera, fonte)

    inicio = quadro_das_conexoes(args, total)
    pares = criar_conexoes(planetas, inicio, 30)
    animar_camera(camera, alvo, planetas, inicio, total)
    configurar_render(args, total)
    print(f"[prologo] {total} quadros, {pares} conexões, conexões começam no quadro {inicio}")

    saida = Path(args.saida)
    saida.mkdir(parents=True, exist_ok=True)
    if args.previa:
        for n in range(args.previa):
            quadro = 1 + round(n * (total - 1) / max(args.previa - 1, 1))
            bpy.context.scene.frame_set(quadro)
            bpy.context.scene.render.filepath = str(saida / f"previa_{quadro:04d}.png")
            bpy.ops.render.render(write_still=True)
    else:
        bpy.context.scene.render.filepath = str(saida) + "/"
        bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    principal()

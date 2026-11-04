class_name MundoRedeNeural
extends Node3D
## Planeta IA, tema "Como uma rede neural aprende": a imagem de um 7 atravessa a rede, erra e ensina.
## O palpite, os pesos e os números na tela são ilustrativos. As fontes estão no arquivo .fontes.md.

const COR := Color("#ff4d6d")
const VIOLETA := Color("#b388ff")
const AZUL := Color("#4cc9ff")
const LARANJA := Color("#ff8a3d")
const OURO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const X_ENTRADA := -60.0
const X_OCULTA_1 := -15.0
const X_OCULTA_2 := 30.0
const X_SAIDA := 75.0
const CENTRO_VALE := Vector3(-140, 2, -60)
const LARGURA_VALE := 35.0
const ALTURA_VALE := 22.0
const ACERTO_PESO := 0.05

## Ativação dos 10 neurônios de saída. Números ilustrativos.
const SAIDA_ERRADA: Array[float] = [0.1, 0.08, 0.14, 0.42, 0.06, 0.12, 0.05, 0.1, 0.18, 0.09]
const SAIDA_CERTA: Array[float] = [0.01, 0.03, 0.02, 0.04, 0.01, 0.02, 0.01, 0.93, 0.03, 0.05]


## Forma do jogador para cada coisa em que a imagem se transforma.
class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init(textura: Texture2D) -> void:
		var imagem := Node3D.new()
		var forma_imagem := QuadMesh.new()
		forma_imagem.size = Vector2(4.4, 4.4)
		var m_imagem := StandardMaterial3D.new()
		m_imagem.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m_imagem.albedo_texture = textura
		m_imagem.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m_imagem.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		imagem.add_child(Kit.malha(forma_imagem, m_imagem, Vector3(0, 0.4, 0)))
		formas["imagem"] = imagem

		var numeros := Node3D.new()
		var luz_numero := Kit.luz(MundoRedeNeural.VIOLETA, 1.5)
		for i in 28:
			numeros.add_child(Kit.esfera(0.26, luz_numero, Vector3.ZERO, 8))
		formas["numeros"] = numeros

		var palpite := Node3D.new()
		palpite.add_child(Kit.esfera(1.7, Kit.solido(MundoRedeNeural.OURO, 0.5)))
		var tres := Kit.rotulo("3", 1.8, Color("#1a1000"))
		tres.no_depth_test = true
		tres.outline_size = 0
		palpite.add_child(tres)
		formas["palpite"] = palpite

		var erro := Node3D.new()
		erro.add_child(Kit.esfera(1.6, Kit.luz(MundoRedeNeural.LARANJA, 1.9)))
		erro.add_child(Kit.anel(2.5, 0.1, Kit.luz(Color.WHITE, 1.2), Vector3.ZERO, 48))
		formas["erro"] = erro

		var lotes := Node3D.new()
		for i in 7:
			var folha := Kit.malha(forma_imagem, m_imagem)
			folha.scale = Vector3.ONE * 0.5
			lotes.add_child(folha)
		formas["lotes"] = lotes

		for f in formas.values():
			f.visible = false
			add_child(f)
		add_child(Kit.brilho(10.0, MundoRedeNeural.COR, 0.45))

	func mudar_forma(nome: String) -> void:
		if atual == nome:
			return
		if atual != "":
			formas[atual].visible = false
		atual = nome
		formas[nome].visible = true
		pop = 0.0

	func atualizar(dt: float, t: float) -> void:
		pop = minf(1.0, pop + dt * 2.6)
		var f: Node3D = formas[atual]
		f.scale = Vector3.ONE * (0.2 + 0.8 * smoothstep(0.0, 1.0, pop))
		match atual:
			"numeros":
				for i in f.get_child_count():
					var a := TAU * i / 28.0 + t * 1.3
					f.get_child(i).position = Vector3(cos(a) * (1.4 + 0.8 * sin(i * 2.0)), sin(a * 3.0) * 1.4, sin(a) * (1.4 + 0.8 * sin(i * 2.0)))
			"erro":
				f.get_child(1).rotation = Vector3(t * 1.4, t * 0.9, 0)
			"lotes":
				for i in f.get_child_count():
					var a := TAU * i / 7.0 + t * 1.5
					f.get_child(i).position = Vector3(cos(a) * 2.4, sin(a * 2.0) * 1.2, sin(a) * 2.4)


var curva := Curve3D.new()
var estacoes: Array[Dictionary] = []
var pixels: Array[float] = []
var textura_sete: ImageTexture
var jogador: Jogador
var linhas_positivas: MeshInstance3D
var linhas_negativas: MeshInstance3D
var pontas: Array[PackedVector3Array] = []
var pulsos: MultiMeshInstance3D
var fases_pulso: Array[float] = []
var barras: Array[MeshInstance3D] = []
var saida_atual: Array[float] = []
var placa_palpite: Placa
var placa_perda: Placa
var placa_vale: Placa
var bola: MeshInstance3D
var luz_bola: MeshInstance3D
var peso := -0.9
var _ultimo_peso := 99.0
var resolvido := false
var chip: ChipRede
var folhas: MultiMeshInstance3D
var estado_placas := ""
var explosao: GPUParticles3D
var _pai: Node3D = self
## Em quais paradas cada grupo aparece, e de qual parada ele surge quando o jogador sai andando.
const CENAS := {
	"imagem": {"em": [0, 1]},
	"pesos": {"em": [2], "saindo": 1},
	"perda": {"em": [5], "saindo": 4},
	"retro": {"em": [6], "saindo": 5},
	"vale": {"em": [7], "saindo": 6},
	"repeticao": {"em": [8], "saindo": 7},
	"chip": {"em": [9]},
}
var grupos := {}


## Um 7 escrito à mão, com traço irregular, em uma grade de 28 por 28.
static func desenhar_sete() -> Array[float]:
	var traco: Array[Vector2] = [
		Vector2(6.5, 7.5), Vector2(10, 7.2), Vector2(14, 7.0), Vector2(18, 6.8), Vector2(21.5, 7.0),
		Vector2(19.5, 10.5), Vector2(17.5, 14), Vector2(15.5, 17.5), Vector2(13.7, 21), Vector2(12.6, 23.5),
	]
	var valores: Array[float] = []
	for y in 28:
		for x in 28:
			var menor := INF
			for i in traco.size() - 1:
				var a := traco[i]
				var b := traco[i + 1]
				var ab := b - a
				var u := clampf((Vector2(x, y) - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
				menor = minf(menor, Vector2(x, y).distance_to(a + ab * u))
			valores.append(clampf(1.7 - menor, 0.0, 1.0))
	return valores


func _init(def: Dictionary) -> void:
	pixels = desenhar_sete()
	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	for y in 28:
		for x in 28:
			var v := pixels[y * 28 + x]
			img.set_pixel(x, y, Color(0.04, 0.05, 0.1, 1.0).lerp(Color.WHITE, v))
	textura_sete = ImageTexture.create_from_image(img)

	add_child(Kit.ambiente(COR, 0.13, 0.65))
	add_child(Kit.sol(Vector3(-60, 25, 0), 1.3))
	add_child(Kit.chao_em_grade(Vector3(0, -40, 0)))
	_criar_caminho(def)
	_criar_imagem()
	_criar_rede()
	_criar_estacao_pesos()
	_criar_saida()
	_criar_perda()
	_criar_retro()
	_criar_vale()
	_criar_repeticao()
	_abrir("chip")
	chip = ChipRede.new()
	chip.position = Vector3(135, 1, -18)
	chip.scale = Vector3.ONE * 0.62
	_pai.add_child(chip)
	_titulo("Lembra? O modelo de linguagem", 27.0, Color("#ffd2da"), chip.position + Vector3(0, 19, 10))
	_pai = self
	explosao = _criar_explosao()
	add_child(explosao)
	jogador = Jogador.new(textura_sete)
	add_child(jogador)
	saida_atual = SAIDA_ERRADA.duplicate()
	_atualizar_barras()


func _criar_caminho(def: Dictionary) -> void:
	# A parada 8 volta à entrada da rede: a mesma imagem atravessa tudo de novo até a parada 9.
	var vias: Array[Dictionary] = [
		{"p": Vector3(-110, 0, 0), "e": 0},
		{"p": Vector3(-60, 0, 0), "e": 1},
		{"p": Vector3(-35, 0, 0), "e": 2},
		{"p": Vector3(25, 0, 0), "e": 3},
		{"p": Vector3(92, 0, 0), "e": 4},
		{"p": Vector3(128, 3, -18), "e": 5},
		{"p": Vector3(70, 6, -42)},
		{"p": Vector3(0, 6, -42), "e": 6},
		{"p": Vector3(-90, 5, -44)},
		{"p": Vector3(-140, -7, -46), "e": 7},
		{"p": Vector3(-178, 2, -22)},
		{"p": Vector3(-168, 1, -4), "e": 8},
		{"p": Vector3(-125, 0, 0)},
		{"p": Vector3(-60, 0, 0)},
		{"p": Vector3(30, 0, 0)},
		{"p": Vector3(92, 0, 0), "e": 9},
	]
	curva.bake_interval = 0.5
	var n := vias.size()
	var vistas: Array[Array] = [
		[Vector3(-110, 8, 46), Vector3(-104, 8, 0)],
		[Vector3(-50, 6, 54), Vector3(-62, 4, 0)],
		[Vector3(-42, 4, 46), Vector3(-40, 5, 0)],
		[Vector3(18, 10, 82), Vector3(22, 3, 0)],
		[Vector3(96, 0, 54), Vector3(90, 0, 0)],
		[Vector3(128, 6, 18), Vector3(128, 10, -24)],
		[Vector3(5, 12, -98), Vector3(5, 2, -20)],
		[Vector3(-140, 12, -6), Vector3(-140, 9, -58)],
		[Vector3(-186, 8, 34), Vector3(-158, 6, 0)],
		[Vector3(106, 0, 62), Vector3(106, 0, 0)],
	]
	var chegada: Array[float] = []
	for i in n:
		var ant: Vector3 = vias[maxi(i - 1, 0)]["p"]
		var seg: Vector3 = vias[mini(i + 1, n - 1)]["p"]
		var tan := (seg - ant) / 6.0
		curva.add_point(vias[i]["p"], -tan, tan)
		# Um segmento só depende das próprias alças, então o comprimento parcial já é o definitivo.
		if vias[i].has("e"):
			chegada.append(curva.get_baked_length())
	chegada[0] = 0.0
	for i in def["estacoes"].size():
		var e := {"s": chegada[i], "vista_abs": vistas[i][0], "olhar_abs": vistas[i][1]}
		if def["estacoes"][i].has("desafio"):
			e["desafio"] = def["estacoes"][i]["desafio"]
		estacoes.append(e)


## Tudo que for criado depois desta chamada pertence ao grupo.
func _abrir(nome: String) -> void:
	var g := Node3D.new()
	add_child(g)
	grupos[nome] = g
	_pai = g


func _placa(linhas: Array, largura: float, pos: Vector3, opcoes := {}) -> Placa:
	var p := Placa.new(linhas, largura, opcoes)
	p.position = pos
	_pai.add_child(p)
	return p


func _titulo(texto: String, largura: float, cor: Color, pos: Vector3) -> void:
	var r := Kit.rotulo(texto, largura, cor)
	r.position = pos
	_pai.add_child(r)


func _criar_imagem() -> void:
	_abrir("imagem")
	var forma := QuadMesh.new()
	forma.size = Vector2(26, 26)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = textura_sete
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_pai.add_child(Kit.malha(forma, m, Vector3(-112, 12, -14)))
	_placa([{"t": "Cada quadradinho é um pixel", "tam": 50, "forte": true}, {"t": "E cada pixel é um número: quanto maior, mais forte o traço.", "tam": 42}], 24.0, Vector3(-83, 14, -14), {"altura": 300})
	_pai = self

func _criar_rede() -> void:
	# Camada de entrada: um neurônio por pixel, com o desenho do 7 aceso.
	var entrada_acesa := []
	var entrada_apagada := []
	for y in 28:
		for x in 28:
			var pos := Vector3(X_ENTRADA, 13.5 - y, x - 13.5)
			(entrada_acesa if pixels[y * 28 + x] > 0.5 else entrada_apagada).append(Transform3D(Basis(), pos))
	var bolinha := SphereMesh.new()
	bolinha.radius = 0.3
	bolinha.height = 0.6
	bolinha.radial_segments = 8
	bolinha.rings = 4
	add_child(Kit.multidao(bolinha, Kit.luz(Color.WHITE, 1.5), entrada_acesa))
	add_child(Kit.multidao(bolinha, Kit.luz(Color("#46507a"), 0.8), entrada_apagada))
	_titulo("784 neurônios de entrada", 24.0, Color("#cdb8ff"), Vector3(X_ENTRADA, 19, 0))

	var oculta_1 := _camada(X_OCULTA_1)
	var oculta_2 := _camada(X_OCULTA_2)
	_titulo("Camadas ocultas", 20.0, Color("#cdb8ff"), Vector3((X_OCULTA_1 + X_OCULTA_2) / 2.0, 20, 0))

	var saida: Array[Vector3] = []
	for i in 10:
		saida.append(Vector3(X_SAIDA, 13.5 - i * 3.0, 0))

	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 9
	var mais := PackedVector3Array()
	var menos := PackedVector3Array()
	var ligar := func(a: Vector3, b: Vector3) -> void:
		var alvo := mais if sorteio.randf() > 0.42 else menos
		alvo.append(a)
		alvo.append(b)
		pontas.append(PackedVector3Array([a, b]))
	for i in 90:
		var y := sorteio.randi_range(0, 27)
		var x := sorteio.randi_range(0, 27)
		ligar.call(Vector3(X_ENTRADA, 13.5 - y, x - 13.5), oculta_1[sorteio.randi_range(0, oculta_1.size() - 1)])
	for a in oculta_1:
		for b in oculta_2:
			ligar.call(a, b)
	for a in oculta_2:
		for b in saida:
			ligar.call(a, b)
	linhas_positivas = Kit.segmentos(mais, AZUL, 0.16)
	linhas_negativas = Kit.segmentos(menos, LARANJA, 0.16)
	add_child(linhas_positivas)
	add_child(linhas_negativas)

	var forma := SphereMesh.new()
	forma.radius = 0.32
	forma.height = 0.64
	forma.radial_segments = 8
	forma.rings = 4
	var t := []
	sorteio.seed = 4
	for i in 80:
		t.append(Transform3D())
		fases_pulso.append(sorteio.randf())
	pulsos = Kit.multidao(forma, Kit.luz(Color.WHITE, 1.7), t)
	add_child(pulsos)


func _camada(x: float) -> Array[Vector3]:
	var lista: Array[Vector3] = []
	var material := Kit.luz(VIOLETA, 1.3)
	for linha in 5:
		for col in 3:
			var p := Vector3(x, 12 - linha * 6.0, -8 + col * 8.0)
			add_child(Kit.esfera(1.0, material, p, 16))
			lista.append(p)
	return lista


func _criar_estacao_pesos() -> void:
	_abrir("pesos")
	_placa([
		{"t": "Dentro de um neurônio (exemplo)", "cor": Color("#cdb8ff"), "tam": 42},
		{"t": "0,9 × 0,4 + 0,2 × (−0,7) = 0,22", "tam": 46, "codigo": true},
		{"t": "entrada × peso, somando tudo", "tam": 40, "cor": Color("#c9d0e6")},
	], 23.0, Vector3(-26, 15, 8), {"altura": 280})
	_pai = self

func _criar_saida() -> void:
	for i in 10:
		var y := 13.5 - i * 3.0
		add_child(Kit.esfera(1.0, Kit.luz(OURO, 1.2), Vector3(X_SAIDA, y, 0), 16))
		var d := Kit.rotulo(str(i), 1.7, Color.WHITE)
		d.position = Vector3(X_SAIDA - 2.2, y, 0.8)
		add_child(d)
		var material := Kit.solido(OURO, 0.8)
		var barra := Kit.caixa(1, 1.5, 1, material, Vector3(X_SAIDA + 2, y, 0))
		add_child(barra)
		barras.append(barra)
	placa_palpite = _placa([""], 24.0, Vector3(108, 9, 0), {"altura": 280, "centro": true})
	_titulo("Dez neurônios de saída", 20.0, Color("#ffe6a8"), Vector3(X_SAIDA + 5, 18.5, 0))


func _criar_perda() -> void:
	_abrir("perda")
	placa_perda = _placa([""], 25.0, Vector3(128, 13, -24), {"altura": 300, "centro": true, "borda": LARANJA})
	_titulo("Função de perda", 22.0, Color("#ffc9a0"), Vector3(128, 23, -24))
	_pai = self

func _criar_retro() -> void:
	_abrir("retro")
	_titulo("Retropropagação", 25.0, Color("#ffc9a0"), Vector3(0, 25, -42))
	_placa([{"t": "Quanto cada peso contribuiu para o erro?", "tam": 48, "forte": true}, {"t": "O cálculo vai da saída para a entrada, camada por camada.", "tam": 40}], 28.0, Vector3(0, 17, -42), {"altura": 270})
	var valores: Array[String] = ["+0,12", "−0,03", "+0,27", "−0,18", "+0,05"]
	for i in valores.size():
		var r := Kit.rotulo(valores[i], 5.0, LARANJA)
		r.position = Vector3(-26 + i * 13.0, 10 + (i % 2) * 2.0, -30)
		_pai.add_child(r)


## O vale: o erro em função de um único peso. Uma parábola, para mostrar a ideia.
	_pai = self

func _altura_vale(p: float) -> float:
	return CENTRO_VALE.y + ALTURA_VALE * p * p


func _criar_vale() -> void:
	_abrir("vale")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var divisoes := 70
	for i in divisoes + 1:
		var p := -1.0 + 2.0 * i / divisoes
		var x := CENTRO_VALE.x + p * LARGURA_VALE
		var y := _altura_vale(p)
		st.set_color(Color("#3ddc84").lerp(Color("#d9542b"), absf(p)))
		st.add_vertex(Vector3(x, y, CENTRO_VALE.z - 8))
		st.add_vertex(Vector3(x, y, CENTRO_VALE.z + 8))
	for i in divisoes:
		var a := i * 2
		for v in [a, a + 1, a + 2, a + 2, a + 1, a + 3]:
			st.add_index(v)
	st.generate_normals()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pai.add_child(Kit.malha(st.commit(), material))
	bola = Kit.esfera(1.9, Kit.luz(Color.WHITE, 1.6))
	_pai.add_child(bola)
	luz_bola = Kit.brilho(13.0, Color.WHITE, 0.5)
	_pai.add_child(luz_bola)
	placa_vale = _placa([""], 27.0, CENTRO_VALE + Vector3(0, 15, 0), {"altura": 270, "centro": true})
	_titulo("Erro maior", 13.0, LARANJA, CENTRO_VALE + Vector3(-LARGURA_VALE + 3, ALTURA_VALE + 6, 0))
	_titulo("Erro maior", 13.0, LARANJA, CENTRO_VALE + Vector3(LARGURA_VALE - 3, ALTURA_VALE + 6, 0))
	_titulo("Erro menor", 12.0, VERDE, CENTRO_VALE + Vector3(0, -3.5, 9))
	_posicionar_bola()
	_pai = self

func _posicionar_bola() -> void:
	var pos := Vector3(CENTRO_VALE.x + peso * LARGURA_VALE, _altura_vale(peso) + 1.9, CENTRO_VALE.z)
	bola.position = pos
	luz_bola.position = pos
	if absf(peso - _ultimo_peso) < 0.005:
		return
	_ultimo_peso = peso
	if not resolvido:
		placa_vale.escrever([
			{"t": "Peso: %s     Erro: %s" % [_decimal(peso), _decimal(peso * peso)], "tam": 58, "forte": true, "codigo": true},
			{"t": "Exemplo com um só peso. Uma rede real ajusta muitos ao mesmo tempo.", "tam": 36, "cor": Color("#c9d0e6")},
		])


static func _decimal(v: float) -> String:
	return ("%.2f" % v).replace(".", ",").replace("-", "−")


## Chamado pelo motor enquanto o desafio da estação não foi resolvido. Devolve true ao resolver.
func avancar_desafio(dt: float, direcao: float) -> bool:
	peso = clampf(peso + direcao * dt * 0.42, -1.0, 1.0)
	_posicionar_bola()
	if absf(peso) < ACERTO_PESO:
		resolvido = true
		placa_vale.escrever([
			{"t": "Erro quase zero!", "tam": 64, "forte": true, "cor": VERDE},
			{"t": "Este é o ajuste que o treino faz em cada peso, passo a passo.", "tam": 38},
		])
		explosao.position = bola.position
		explosao.restart()
		return true
	return false


func _criar_explosao() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3.UP
	m.spread = 180.0
	m.initial_velocity_min = 9.0
	m.initial_velocity_max = 20.0
	m.gravity = Vector3(0, -14, 0)
	p.process_material = m
	var forma := SphereMesh.new()
	forma.radius = 0.24
	forma.height = 0.48
	forma.radial_segments = 6
	forma.rings = 3
	forma.material = Kit.luz(VERDE, 2.0)
	p.draw_pass_1 = forma
	p.amount = 90
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = 1.3
	p.emitting = false
	return p


func _criar_repeticao() -> void:
	_abrir("repeticao")
	var forma := QuadMesh.new()
	forma.size = Vector2(2.4, 2.4)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = textura_sete
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var t := []
	for i in 46:
		t.append(Transform3D())
	folhas = Kit.multidao(forma, m, t)
	_pai.add_child(folhas)
	_titulo("Milhares de exemplos", 24.0, Color("#b6e8ff"), Vector3(-158, 26, -4))
	_placa([{"t": "Perda ao longo do treino (ilustrativo)", "tam": 40, "cor": Color("#c9d0e6")}], 22.0, Vector3(-132, 20, -4), {"altura": 110, "centro": true})
	var pontos := PackedVector3Array()
	for i in 41:
		var u := i / 40.0
		pontos.append(Vector3(-143 + u * 22, 4 + 13 * exp(-u * 3.6) + sin(u * 40.0) * 0.3 * (1.0 - u), -4))
	_pai.add_child(Kit.tubo(pontos, 0.2, Kit.luz(VERDE, 1.5)))
	_pai = self

func _atualizar_barras() -> void:
	for i in 10:
		var v := saida_atual[i]
		barras[i].scale.x = 1.0 + v * 15.0
		barras[i].position.x = X_SAIDA + 1.2 + barras[i].scale.x / 2.0


func _definir_textos(treinada: bool) -> void:
	var chave := "treinada" if treinada else "inicial"
	if estado_placas == chave:
		return
	estado_placas = chave
	if treinada:
		placa_palpite.escrever([{"t": "Palpite: 7", "tam": 70, "forte": true, "cor": VERDE}, {"t": "Acertou! A perda caiu de 2,30 para 0,07.", "tam": 42}])
		placa_perda.escrever([{"t": "Perda (exemplo)", "tam": 42, "cor": Color("#c9d0e6")}, {"t": "0,07", "tam": 110, "forte": true, "cor": VERDE}])
	else:
		placa_palpite.escrever([{"t": "Palpite: 3", "tam": 70, "forte": true, "cor": LARANJA}, {"t": "Errou! A imagem é um 7.", "tam": 44}])
		placa_perda.escrever([{"t": "Perda (exemplo)", "tam": 42, "cor": Color("#c9d0e6")}, {"t": "2,30", "tam": 110, "forte": true, "cor": LARANJA}])


func atualizar(dt: float, t: float, jornada: Node) -> void:
	var i: int = jornada.indice
	var andando: bool = absf(jornada.v) > 0.5
	for nome in CENAS:
		var c: Dictionary = CENAS[nome]
		grupos[nome].visible = c["em"].has(i) or (andando and c.has("saindo") and c["saindo"] == i)
	var treinada: bool = i >= 8
	_definir_textos(treinada)
	placa_palpite.visible = i == 4 or i == 9
	var alvo: Array[float] = SAIDA_CERTA if treinada else SAIDA_ERRADA
	for k in 10:
		saida_atual[k] = lerpf(saida_atual[k], alvo[k], minf(1.0, dt * 3.0))
	_atualizar_barras()

	# Na volta (perda, retropropagação e descida), o sinal corre da saída para a entrada, em laranja.
	var voltando: bool = i >= 5 and i <= 7
	var material: StandardMaterial3D = pulsos.material_override
	material.albedo_color = (LARANJA if voltando else Color.WHITE) * 1.7
	material.emission = LARANJA if voltando else Color.WHITE
	for k in pulsos.multimesh.instance_count:
		var ponta: PackedVector3Array = pontas[k * 37 % pontas.size()]
		var u := fposmod(fases_pulso[k] + t * 0.55, 1.0)
		if voltando:
			u = 1.0 - u
		pulsos.multimesh.set_instance_transform(k, Transform3D(Basis(), ponta[0].lerp(ponta[1], u)))
	var forca := 0.32 if treinada else (0.3 if voltando else 0.16)
	(linhas_positivas.material_override as StandardMaterial3D).albedo_color.a = forca
	(linhas_negativas.material_override as StandardMaterial3D).albedo_color.a = forca

	folhas.visible = i == 8 or (i == 7 and andando)
	for k in folhas.multimesh.instance_count:
		var u := fposmod(k / 46.0 + t * 0.12, 1.0)
		var pos := Vector3(lerpf(-195.0, -66.0, u), sin(k * 7.0) * 9.0 + 7.0, cos(k * 3.0) * 11.0)
		folhas.multimesh.set_instance_transform(k, Transform3D(Basis(), pos))

	chip.animar(t)

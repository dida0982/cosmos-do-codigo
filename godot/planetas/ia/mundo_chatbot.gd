class_name MundoChatbot
extends Node3D
## Planeta IA, tema "A viagem de uma mensagem": a mensagem atravessa um chatbot com RAG e volta ao cliente.
## A loja, os documentos e os números dos vetores são exemplos fictícios.

const COR := Color("#ff4d6d")
const AZUL := Color("#4cc9ff")
const VERDE := Color("#45e08a")
const OURO := Color("#f2c14e")
const VIOLETA := Color("#b388ff")
const PERGUNTA := "Qual é o prazo para trocar um produto?"
const RESPOSTA := "Você pode trocar em até 30 dias, com a nota fiscal."
const TOKENS: Array[String] = ["Você", "pode", "trocar", "em", "até", "30", "dias", ",", "com", "a", "nota", "fiscal", "."]
const RAIO_ANEL := 245.0

const SHADER_CHAO := """
shader_type spatial;
render_mode unshaded;
uniform vec3 linha = vec3(0.5, 0.17, 0.26);
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 g = abs(fract(mundo.xz / 16.0 - 0.5) - 0.5) / fwidth(mundo.xz / 16.0);
	float l = 1.0 - min(min(g.x, g.y), 1.0);
	float d = smoothstep(900.0, 160.0, length(mundo - CAMERA_POSITION_WORLD));
	ALBEDO = mix(vec3(0.012, 0.01, 0.02), linha, l * d);
}
"""


## O jogador: uma forma diferente para cada coisa em que a mensagem se transforma.
class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var mensagem := Node3D.new()
		mensagem.add_child(Kit.esfera(1.5, Kit.luz(MundoChatbot.COR, 1.6)))
		mensagem.add_child(Kit.anel(2.3, 0.1, Kit.luz(Color.WHITE, 1.0), Vector3.ZERO, 48))
		formas["mensagem"] = mensagem

		var cifrada := Node3D.new()
		cifrada.add_child(Kit.caixa(2.8, 2.3, 1.5, Kit.solido(MundoChatbot.VERDE, 0.9)))
		var arco := Kit.anel(0.9, 0.22, Kit.solido(Color("#e6edf7"), 0.0, 0.25, 0.9), Vector3(0, 1.15, 0), 24)
		cifrada.add_child(arco)
		formas["cifrada"] = cifrada

		var pacotes := Node3D.new()
		var material_pacote := Kit.solido(MundoChatbot.AZUL, 1.3)
		for i in 14:
			pacotes.add_child(Kit.caixa(0.8, 0.8, 0.8, material_pacote))
		formas["pacotes"] = pacotes

		var json := Node3D.new()
		json.add_child(Kit.caixa(2.8, 2.8, 2.8, Kit.solido(MundoChatbot.OURO, 0.55)))
		var chaves := Kit.rotulo("{ }", 2.4, Color("#201400"))
		chaves.no_depth_test = true
		chaves.outline_size = 0
		json.add_child(chaves)
		formas["json"] = json

		var vetor := Node3D.new()
		var material_vetor := Kit.solido(MundoChatbot.VIOLETA, 1.2)
		var alturas: Array[float] = [0.5, 1.6, 2.6, 0.9, 2.1, 1.3, 2.9, 0.7]
		for i in alturas.size():
			vetor.add_child(Kit.caixa(0.42, alturas[i], 0.42, material_vetor, Vector3((i - 3.5) * 0.62, alturas[i] / 2.0 - 1.2, 0)))
		formas["vetor"] = vetor

		var prompt := Node3D.new()
		var cores: Array[Color] = [MundoChatbot.COR, MundoChatbot.VERDE, MundoChatbot.OURO]
		for i in 3:
			prompt.add_child(Kit.caixa(3.6, 0.34, 2.6, Kit.solido(cores[i], 1.0), Vector3(0, (i - 1) * 0.85, 0)))
		formas["prompt"] = prompt

		var tokens := Node3D.new()
		var material_token := Kit.luz(MundoChatbot.COR, 1.5)
		for i in 9:
			var c := Kit.capsula(0.34, 0.75, material_token)
			c.rotation.x = PI / 2.0
			tokens.add_child(c)
		formas["tokens"] = tokens

		for f in formas.values():
			f.visible = false
			add_child(f)
		add_child(Kit.brilho(11.0, MundoChatbot.COR, 0.6))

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
			"mensagem":
				f.get_child(1).rotation = Vector3(t * 1.2, t * 0.8, 0)
			"pacotes":
				for i in f.get_child_count():
					var a := TAU * i / 14.0 + t * 1.7
					var c: Node3D = f.get_child(i)
					c.position = Vector3(cos(a) * 2.6, sin(a * 2.0) * 1.3, sin(a) * 2.6 + sin(t + i) * 0.4)
					c.rotation = Vector3(t + i, t * 0.7, 0)
			"tokens":
				for i in f.get_child_count():
					f.get_child(i).position = Vector3(sin(t * 2.4 + i * 0.8) * 0.9, cos(t * 2.0 + i * 0.6) * 0.6, -i * 1.25 + 4.0)
			_:
				f.rotation.y = t * 0.6


## A tela do celular é uma interface de verdade, desenhada em uma textura.
class Celular:
	extends Node3D
	var tela := SubViewport.new()
	var balao_resposta: Control
	var material := StandardMaterial3D.new()

	func _init() -> void:
		add_child(Kit.caixa(27, 50, 2.4, Kit.solido(Color("#20263a"), 0.0, 0.3, 0.75), Vector3(0, 10, -2.2)))
		tela.size = Vector2i(720, 1350)
		tela.disable_3d = true
		tela.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(tela)
		var fundo := ColorRect.new()
		fundo.color = Color("#0e1120")
		fundo.size = Vector2(720, 1350)
		tela.add_child(fundo)
		var coluna := VBoxContainer.new()
		coluna.size = Vector2(720, 1350)
		coluna.add_theme_constant_override("separation", 36)
		tela.add_child(coluna)
		var topo := Label.new()
		topo.text = "Chat da loja"
		topo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		topo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		topo.custom_minimum_size.y = 130
		topo.add_theme_font_override("font", Kit.fonte(true))
		topo.add_theme_font_size_override("font_size", 56)
		var estilo_topo := StyleBoxFlat.new()
		estilo_topo.bg_color = Color("#1b2036")
		topo.add_theme_stylebox_override("normal", estilo_topo)
		coluna.add_child(topo)
		coluna.add_child(_balao(MundoChatbot.PERGUNTA, Color("#c7264a"), true))
		balao_resposta = _balao(MundoChatbot.RESPOSTA, Color("#30395c"), false)
		coluna.add_child(balao_resposta)
		var forma := QuadMesh.new()
		forma.size = Vector2(24.8, 46.4)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		add_child(Kit.malha(forma, material, Vector3(0, 10, -0.95)))
		mostrar(false)

	func _ready() -> void:
		material.albedo_texture = tela.get_texture()

	func _balao(texto: String, cor: Color, direita: bool) -> Control:
		var linha := MarginContainer.new()
		linha.add_theme_constant_override("margin_left", 124 if direita else 34)
		linha.add_theme_constant_override("margin_right", 34 if direita else 124)
		var painel := PanelContainer.new()
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = cor
		estilo.set_corner_radius_all(34)
		estilo.set_content_margin_all(30)
		painel.add_theme_stylebox_override("panel", estilo)
		var l := Label.new()
		l.text = texto
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_override("font", Kit.fonte())
		l.add_theme_font_size_override("font_size", 50)
		painel.add_child(l)
		linha.add_child(painel)
		return linha

	func mostrar(com_resposta: bool) -> void:
		balao_resposta.visible = com_resposta
		tela.render_target_update_mode = SubViewport.UPDATE_ONCE


var curva := Curve3D.new()
var estacoes: Array[Dictionary] = []
var jogador := Jogador.new()
var celular := Celular.new()
var leds: Array[MeshInstance3D] = []
var pulsos: MultiMeshInstance3D
var pacotes: MultiMeshInstance3D
var dados_pacotes: Array[Dictionary] = []
var trechos: Array[Array] = []
var total := 0.0
var achados: Array[Dictionary] = []
var secoes_rag: Array[Dictionary] = []
var nos_rede: Array[MeshInstance3D] = []
var saida_tokens: Placa
var tokens_mostrados := -1


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(COR, 0.13, 0.65))
	add_child(Kit.sol(Vector3(-60, 25, 0), 1.3))
	var chao_forma := PlaneMesh.new()
	chao_forma.size = Vector2(3000, 3000)
	var chao_shader := Shader.new()
	chao_shader.code = SHADER_CHAO
	var chao_material := ShaderMaterial.new()
	chao_material.shader = chao_shader
	add_child(Kit.malha(chao_forma, chao_material, Vector3(0, -48, 0)))

	# Um anel fechado: a viagem termina no mesmo celular em que começou.
	var n: int = def["estacoes"].size() - 1
	var alturas: Array[float] = [0.0, 7.0, -5.0, 9.0, 2.0, 10.0, -3.0, 11.0, 3.0, -4.0]
	var pts: Array[Vector3] = []
	for i in n:
		var a := TAU * i / n
		pts.append(Vector3(cos(a), 0, sin(a)) * RAIO_ANEL + Vector3.UP * alturas[i])
	curva.bake_interval = 0.5
	for i in n + 1:
		var anterior := pts[posmod(i - 1, n)]
		var seguinte := pts[(i + 1) % n]
		var tangente := (seguinte - anterior) / 6.0
		curva.add_point(pts[i % n], -tangente, tangente)
	total = curva.get_baked_length()

	var posicoes: Array[float] = []
	for i in n:
		posicoes.append(curva.get_closest_offset(pts[i]))
	posicoes[0] = 0.0
	posicoes.append(total)

	var linha_trilho := PackedVector3Array()
	for i in 901:
		linha_trilho.append(curva.sample_baked(total * i / 900.0, true))
	add_child(Kit.tubo(linha_trilho, 0.09, Kit.luz(COR, 0.8)))

	_criar_pulsos()
	trechos = [
		[posicoes[1] + 0.015 * total, posicoes[2] - 0.035 * total],
		[posicoes[2] + 0.035 * total, posicoes[3] - 0.025 * total],
		[posicoes[8] + 0.025 * total, posicoes[9] - 0.035 * total],
		[posicoes[9] + 0.035 * total, total * 0.982],
	]
	_criar_tuneis()

	_ancorar(celular, 0.0)
	_ancorar(_criar_tls(), posicoes[1])
	_ancorar(_criar_internet("Internet", "Roteadores encaminham cada pacote"), posicoes[2])
	_ancorar(_criar_servidor(), posicoes[3])
	_ancorar(_criar_embedding(), posicoes[4])
	_ancorar(_criar_vetorial(), posicoes[5])
	_ancorar(_criar_rag(), posicoes[6])
	_ancorar(_criar_llm(), posicoes[7])
	_ancorar(_criar_sql(), posicoes[8])
	_ancorar(_criar_internet("Volta pela internet", "Os tokens chegam aos poucos"), posicoes[9])
	add_child(jogador)

	# A vista é (lado, altura, frente) em relação à estação. O olhar usa as mesmas direções.
	var cenas: Array[Dictionary] = [
		{"vista": Vector3(0, 2, 68), "olhar": Vector3(0, 8, 0), "ao_chegar": func(): celular.mostrar(false)},
		{"vista": Vector3(5, 2, -38), "olhar": Vector3(0, 7, 0)},
		{"vista": Vector3(9, 2, -36), "olhar": Vector3(0, 7, 4)},
		{"vista": Vector3(0, 2, -27), "olhar": Vector3(0, 9, 16)},
		{"vista": Vector3(4, 2, -36), "olhar": Vector3(0, 6, 0)},
		{"vista": Vector3(0, 2, -28), "olhar": Vector3(0, 11, 12)},
		{"vista": Vector3(0, 2, -26), "olhar": Vector3(0, 13, 14)},
		{"vista": Vector3(0, 2, -34), "olhar": Vector3(0, 13, 12)},
		{"vista": Vector3(4, 2, -31), "olhar": Vector3(0, 9, 10)},
		{"vista": Vector3(9, 2, -36), "olhar": Vector3(0, 7, 4)},
		{"vista": Vector3(0, 2, 68), "olhar": Vector3(0, 8, 0), "ao_chegar": func(): celular.mostrar(true)},
	]
	for i in cenas.size():
		var e: Dictionary = cenas[i]
		e["s"] = posicoes[i]
		estacoes.append(e)


func _ancorar(objeto: Node3D, pos_s: float) -> void:
	var pos := curva.sample_baked(fposmod(pos_s, total), true)
	var a := curva.sample_baked(fposmod(pos_s + 0.6, total), true)
	var b := curva.sample_baked(fposmod(pos_s - 0.6, total), true)
	objeto.position = pos
	objeto.basis = Kit.base_olhando(a - b)
	add_child(objeto)


func _criar_pulsos() -> void:
	var forma := SphereMesh.new()
	forma.radius = 0.3
	forma.height = 0.6
	forma.radial_segments = 8
	forma.rings = 4
	var t := []
	t.resize(46)
	t.fill(Transform3D())
	pulsos = Kit.multidao(forma, Kit.luz(Color.WHITE, 1.5), t)
	add_child(pulsos)


## Túneis de fibra nos trechos de internet, com pacotes passando. Não há túnel em volta das paradas.
func _criar_tuneis() -> void:
	var fortes := []
	var fracos := []
	for trecho in trechos:
		var comprimento: float = trecho[1] - trecho[0]
		var aneis := int(comprimento / 13.0)
		for i in aneis + 1:
			var u: float = trecho[0] + comprimento * i / aneis
			var pos := curva.sample_baked(u, true)
			var tan := (curva.sample_baked(u + 0.6, true) - curva.sample_baked(u - 0.6, true)).normalized()
			var b := Kit.base_olhando(tan) * Basis(Vector3.RIGHT, PI / 2.0)
			(fortes if i % 4 == 0 else fracos).append(Transform3D(b, pos))
	var forma := TorusMesh.new()
	forma.inner_radius = 9.84
	forma.outer_radius = 10.16
	forma.rings = 48
	forma.ring_segments = 8
	add_child(Kit.multidao(forma, Kit.luz(AZUL, 1.5), fortes))
	add_child(Kit.multidao(forma, Kit.luz(AZUL, 0.55), fracos))

	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 5
	var forma_pacote := BoxMesh.new()
	forma_pacote.size = Vector3.ONE * 0.7
	var t := []
	for i in 90:
		t.append(Transform3D())
		dados_pacotes.append({
			"trecho": i % trechos.size(), "f": sorteio.randf(), "vel": sorteio.randf_range(0.05, 0.12),
			"ax": sorteio.randf_range(-6.5, 6.5), "ay": sorteio.randf_range(-6.5, 6.5),
		})
	pacotes = Kit.multidao(forma_pacote, Kit.luz(AZUL, 1.5), t)
	add_child(pacotes)


func _placa(no: Node3D, linhas: Array, largura: float, pos: Vector3, opcoes := {}) -> Placa:
	var p := Placa.new(linhas, largura, opcoes)
	p.position = pos
	no.add_child(p)
	return p


func _titulo(no: Node3D, texto: String, largura: float, cor: Color, pos: Vector3) -> void:
	var r := Kit.rotulo(texto, largura, cor)
	r.position = pos
	no.add_child(r)


func _criar_tls() -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.anel(12.0, 0.55, Kit.luz(VERDE, 1.6), Vector3.ZERO, 96))
	_titulo(g, "TLS", 8.0, Color("#9ff5c4"), Vector3(0, 15.5, 0))
	# Quem olha por trás vê +x à esquerda: a leitura vai do antes (esquerda) para o depois (direita).
	_placa(g, [{"t": "Antes: legível", "cor": Color("#aeb6cf"), "tam": 42}, {"t": PERGUNTA, "tam": 50}], 17.0, Vector3(20, 7, -2))
	_placa(g, [{"t": "Depois: cifrado", "cor": Color("#9ff5c4"), "tam": 42}, {"t": "7f 3a c9 e1 04 b8 5d 92 a6 1c f0 3e 8b d7 26", "tam": 50, "codigo": true}], 17.0, Vector3(-20, 7, -2), {})
	return g


func _criar_roteador() -> Node3D:
	var r := Node3D.new()
	r.add_child(Kit.caixa(8, 2.4, 5, Kit.solido(Color("#1c2336"), 0.1, 0.45, 0.35, AZUL)))
	for x in [-3.0, 3.0]:
		r.add_child(Kit.caixa(0.3, 5, 0.3, Kit.solido(Color("#aab4cc")), Vector3(x, 3.4, -1.6)))
	for i in 5:
		r.add_child(Kit.esfera(0.22, Kit.luz(VERDE if i % 2 else AZUL, 2.0), Vector3(-2.8 + i * 1.4, 0.2, 2.55), 8))
	return r


func _criar_internet(titulo: String, legenda: String) -> Node3D:
	var g := Node3D.new()
	var lugares: Array[Vector3] = [Vector3(-24, -7, -12), Vector3(24, -9, -2), Vector3(-20, -8, 16), Vector3(22, -7, 20), Vector3(0, -14, 32)]
	for p in lugares:
		var r := _criar_roteador()
		r.position = p
		var para_centro := Vector3(-p.x, 0, -p.z)
		r.basis = Kit.base_olhando(para_centro)
		g.add_child(r)
	_titulo(g, titulo, 19.0, Color("#b6e8ff"), Vector3(0, 18, 4))
	_placa(g, [{"t": legenda, "tam": 50}], 22.0, Vector3(0, 12, 4), {"altura": 200, "centro": true})
	return g


func _criar_servidor() -> Node3D:
	var g := Node3D.new()
	var racks: Array[Vector2] = [Vector2(-27, 4), Vector2(-17, 12), Vector2(17, 12), Vector2(27, 4)]
	var material_rack := Kit.solido(Color("#2c3654"), 0.0, 0.5, 0.4)
	var verde := Kit.luz(VERDE, 1.8)
	var ouro := Kit.luz(OURO, 1.0)
	for r in racks:
		g.add_child(Kit.caixa(9, 34, 9, material_rack, Vector3(r.x, 5, r.y)))
		for linha in 11:
			for col in 3:
				var ligado := posmod(linha * 3 + col + int(r.x) + int(r.y), 4) != 0
				var led := Kit.esfera(0.2, verde if ligado else ouro, Vector3(r.x - 2.4 + col * 2.4, -9 + linha * 3, r.y - 4.65), 8)
				led.set_meta("fase", float(linha * col))
				g.add_child(led)
				leds.append(led)
	_placa(g, [
		{"t": "@app.post(\"/chat\")", "cor": Color("#ffd479"), "codigo": true},
		{"t": "async def chat(pedido: Pedido):", "codigo": true},
		{"t": "    trechos = buscar(pedido.texto)", "codigo": true},
		{"t": "    return gerar(pedido.texto, trechos)", "codigo": true},
	], 24.0, Vector3(0, 13, 16), {"altura": 300, "tam": 46})
	_titulo(g, "Servidor Python", 22.0, Color("#ffd479"), Vector3(0, 21.5, 16))
	return g


func _criar_embedding() -> Node3D:
	var g := Node3D.new()
	var material := Kit.solido(Color(VIOLETA, 0.28), 0.3, 0.45, 0.2, Color("#7040d0"))
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var forma := CylinderMesh.new()
	forma.top_radius = 7.5
	forma.bottom_radius = 2.4
	forma.height = 15.0
	forma.cap_top = false
	forma.cap_bottom = false
	forma.radial_segments = 40
	var funil := Kit.malha(forma, material, Vector3(0, 0, -3))
	funil.rotation.x = -PI / 2.0
	g.add_child(funil)
	_placa(g, [{"t": "Texto", "cor": Color("#aeb6cf"), "tam": 40}, {"t": PERGUNTA, "tam": 48}], 17.0, Vector3(20, 8, -4))
	_placa(g, [{"t": "Vetor (exemplo)", "cor": Color("#cdb8ff"), "tam": 40}, {"t": "[0.12, -0.48, 0.91, 0.03, -0.27, ...]", "tam": 46, "codigo": true}], 17.0, Vector3(-20, 8, 4))
	_titulo(g, "Embeddings", 17.0, Color("#cdb8ff"), Vector3(0, 16, 0))
	return g


func _criar_vetorial() -> Node3D:
	var g := Node3D.new()
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 3
	var t := []
	while t.size() < 420:
		var v := Vector3(sorteio.randf_range(-45, 45), sorteio.randf_range(-45, 45), sorteio.randf_range(-45, 45))
		if v.length() < 22.0 or v.z < -6.0:
			continue
		t.append(Transform3D(Basis(), Vector3(v.x, v.y * 0.55 + 10.0, v.z + 12.0)))
	var forma := SphereMesh.new()
	forma.radius = 0.34
	forma.height = 0.68
	forma.radial_segments = 10
	forma.rings = 5
	g.add_child(Kit.multidao(forma, Kit.luz(Color("#8aa0ff"), 1.1), t))
	_titulo(g, "Banco vetorial", 25.0, Color("#c6d2ff"), Vector3(0, 26, 14))
	var lista: Array[Array] = [
		[Vector3(-15, 7, 11), "Trocas: até 30 dias, com nota fiscal."],
		[Vector3(15, 8, 10), "Para trocar, leve o produto a uma das lojas."],
		[Vector3(0, 15, 13), "Produtos em promoção também podem ser trocados."],
	]
	for item in lista:
		var pos: Vector3 = item[0]
		var ponto := Kit.esfera(1.1, Kit.luz(OURO, 1.9), pos)
		var halo := Kit.brilho(9.0, OURO, 0.8)
		halo.position = pos
		var rotulo_trecho := _placa(g, [{"t": item[1], "tam": 54}], 15.5, pos + Vector3(0, 5.2, 0), {"altura": 240, "centro": true, "borda": OURO})
		var l := Kit.linha(PackedVector3Array([Vector3.ZERO, pos]), OURO, 0.9)
		g.add_child(ponto)
		g.add_child(halo)
		g.add_child(l)
		achados.append({"ponto": ponto, "halo": halo, "placa": rotulo_trecho, "linha": l})
	return g


func _criar_rag() -> Node3D:
	var g := Node3D.new()
	var dados: Array[Array] = [
		[22.5, -32.0, [{"t": "Instruções", "cor": Color("#ff9fb2"), "tam": 44}, {"t": "Responda usando os documentos da loja.", "tam": 44}]],
		[15.0, 32.0, [{"t": "Trechos encontrados", "cor": OURO, "tam": 44}, {"t": "Trocas: até 30 dias, com nota fiscal. Para trocar, leve o produto a uma das lojas.", "tam": 40}]],
		[7.5, -32.0, [{"t": "Pergunta", "cor": Color("#9ff5c4"), "tam": 44}, {"t": PERGUNTA, "tam": 44}]],
	]
	for d in dados:
		var p := _placa(g, d[2], 28.0, Vector3.ZERO, {"altura": 240})
		secoes_rag.append({"y": d[0], "x": d[1], "placa": p})
	_titulo(g, "Prompt", 13.0, Color.WHITE, Vector3(0, 29, 14))
	return g


func _criar_llm() -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.caixa(56, 3, 44, Kit.solido(Color("#12182a"), 0.12, 0.45, 0.35, COR), Vector3(0, -6, 14)))
	var material_pino := Kit.solido(OURO, 0.35)
	for i in 18:
		for lado in [-1.0, 1.0]:
			g.add_child(Kit.caixa(1.1, 0.7, 3, material_pino, Vector3(-25.5 + i * 3, -6, 14 + lado * 23.4)))
	var camadas: Array[int] = [5, 7, 7, 5]
	var posicoes_camadas: Array = []
	var segmentos := PackedVector3Array()
	for c in camadas.size():
		var atuais: Array[Vector3] = []
		for i in camadas[c]:
			var p := Vector3(-21 + c * 14, 7 + (i - (camadas[c] - 1) / 2.0) * 2.6, 18)
			var material := Kit.luz(COR, 1.4)
			var no := Kit.esfera(0.8, material, p, 16)
			no.set_meta("fase", c * 1.4 + i * 0.6)
			g.add_child(no)
			nos_rede.append(no)
			atuais.append(p)
			if c > 0:
				for anterior in posicoes_camadas[c - 1]:
					segmentos.append(anterior)
					segmentos.append(p)
		posicoes_camadas.append(atuais)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = segmentos
	var forma_linhas := ArrayMesh.new()
	forma_linhas.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	var material_linhas := StandardMaterial3D.new()
	material_linhas.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_linhas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_linhas.albedo_color = Color(COR, 0.22)
	g.add_child(Kit.malha(forma_linhas, material_linhas))
	_titulo(g, "Modelo de linguagem", 27.0, Color("#ffd2da"), Vector3(0, 32, 14))
	saida_tokens = _placa(g, [{"t": "Cada pedaço é um token", "cor": Color("#ffb3c1"), "tam": 42}], 33.0, Vector3(0, 24, 14), {"altura": 230})
	return g


func _criar_sql() -> Node3D:
	var g := Node3D.new()
	var material := Kit.solido(Color("#24406b"), 0.16, 0.35, 0.5, AZUL)
	for i in 3:
		g.add_child(Kit.cilindro(7.0, 7.0, 4.2, material, Vector3(-16, 2 + i * 5.2, 10)))
	_titulo(g, "Banco de dados", 22.0, Color("#b6e8ff"), Vector3(0, 23, 10))
	_placa(g, [
		{"t": "conversas", "cor": Color("#b6e8ff"), "tam": 40, "forte": true},
		{"t": "cliente: " + PERGUNTA, "tam": 38},
		{"t": "chatbot: " + RESPOSTA, "tam": 38},
	], 29.0, Vector3(10, 11, 10), {"altura": 340})
	return g


func atualizar(dt: float, t: float, jornada: Node) -> void:
	for i in pulsos.multimesh.instance_count:
		var u := fposmod(float(i) / pulsos.multimesh.instance_count + t * 0.012, 1.0) * total
		pulsos.multimesh.set_instance_transform(i, Transform3D(Basis(), curva.sample_baked(u, true)))

	for i in dados_pacotes.size():
		var d: Dictionary = dados_pacotes[i]
		d["f"] = fmod(d["f"] + d["vel"] * dt, 1.0)
		var trecho: Array = trechos[d["trecho"]]
		var u: float = lerpf(trecho[0], trecho[1], d["f"])
		var p := curva.sample_baked(u, true)
		var tan := curva.sample_baked(u + 0.6, true) - curva.sample_baked(u - 0.6, true)
		var lado := Vector3.UP.cross(tan).normalized()
		pacotes.multimesh.set_instance_transform(i, Transform3D(Basis(), p + lado * d["ax"] + Vector3.UP * d["ay"]))

	for led in leds:
		led.visible = sin(t * 3.0 + led.get_meta("fase")) > -0.6

	# Cenas que acontecem enquanto você está parado nelas. Longe delas, voltam ao início.
	var na_vetorial: float = jornada.tempo_na_estacao if jornada.indice == 5 else 0.0
	for i in achados.size():
		var a: Dictionary = achados[i]
		var k := smoothstep(0.0, 1.0, (na_vetorial - 0.6 - i * 0.5) / 0.5)
		a["ponto"].scale = Vector3.ONE * maxf(k, 0.001)
		a["halo"].visible = k > 0.01
		a["halo"].scale = Vector3.ONE * maxf(k, 0.001)
		a["placa"].modulate.a = k
		a["placa"].visible = k > 0.01
		a["linha"].visible = k > 0.5

	var no_rag: float = jornada.tempo_na_estacao if jornada.indice == 6 else 0.0
	for i in secoes_rag.size():
		var s: Dictionary = secoes_rag[i]
		var k := smoothstep(0.0, 1.0, (no_rag - 0.3 - i * 1.4) / 0.9)
		s["placa"].position = Vector3(s["x"] * (1.0 - k), s["y"], 14)
		s["placa"].modulate.a = k
		s["placa"].visible = k > 0.01

	for no in nos_rede:
		var material: StandardMaterial3D = no.material_override
		material.emission_energy_multiplier = 1.0 + 1.8 * maxf(0.0, sin(t * 4.0 - no.get_meta("fase")))
	var tempo_tokens: float = jornada.tempo_na_estacao if jornada.indice == 7 else (99.0 if jornada.indice > 7 else 0.0)
	var n := mini(TOKENS.size(), int(maxf(tempo_tokens - 0.8, 0.0) / 0.42))
	if n != tokens_mostrados:
		tokens_mostrados = n
		var texto := " | ".join(TOKENS.slice(0, n))
		saida_tokens.escrever([
			{"t": "Cada pedaço é um token", "cor": Color("#ffb3c1"), "tam": 40},
			{"t": texto if texto != "" else " ", "tam": 44},
		])

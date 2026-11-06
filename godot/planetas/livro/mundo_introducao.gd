class_name MundoIntroducao
extends Node3D
## Planeta do livro, portal 1: você começa como a pergunta "o que é IA?" e termina como um agente.
## A altura do trilho na parte da história é ilustrativa. As fontes estão no arquivo .fontes.md.

signal efeito(nome: String)

const OURO := Color("#d8a76a")
const ROSA := Color("#ff6fa8")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const CLARO := Color("#c9d0e6")
const PASSOS_DESAFIO := 12
const ESTACAO_SALAS := 1
const ESTACAO_EXPLOSAO := 11
const NOMES_SALAS := [["Pensar como um humano", "Pensar racionalmente"], ["Agir como um humano", "Agir racionalmente"]]
## O que cada sala estuda, para explicar uma escolha errada.
const SOBRE_SALAS := [["imitar os passos da mente de uma pessoa, como faz a ciência cognitiva", "chegar a conclusões certas usando as regras da lógica"],
	["se comportar como gente, a ponto de enganar quem conversa com a máquina", "fazer a melhor ação possível, com o que o agente sabe"]]
const CORES_SALAS: Array = [[AZUL, VIOLETA], [ROSA, AMARELO]]
const FRASES: Array[Dictionary] = [
	{"t": "Passar por humano em uma conversa escrita", "lin": 1, "col": 0},
	{"t": "Tirar conclusões corretas usando regras de lógica", "lin": 0, "col": 1},
	{"t": "Buscar o melhor resultado possível", "lin": 1, "col": 1},
	{"t": "Reproduzir os passos mentais de uma pessoa", "lin": 0, "col": 0},
]


## O jogador muda de forma. O agente vai sendo montado com uma peça de cada área.
class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0
	var pecas: Array[Node3D] = []
	var carrinho: Node3D
	var anel_final: MeshInstance3D

	func _init() -> void:
		var pergunta := Node3D.new()
		pergunta.add_child(Kit.esfera(1.7, Kit.luz(MundoIntroducao.OURO, 1.5)))
		var sinal := Kit.rotulo("?", 1.8, Color("#201400"))
		sinal.no_depth_test = true
		sinal.outline_size = 0
		pergunta.add_child(sinal)
		formas["pergunta"] = pergunta

		var mensagem := Node3D.new()
		mensagem.add_child(Kit.caixa(3.6, 2.4, 0.2, Kit.solido(Color("#efe8d6"), 0.5, 0.8, 0.0)))
		for i in 3:
			mensagem.add_child(Kit.caixa(2.6, 0.14, 0.1, Kit.solido(Color("#3a3a4a")), Vector3(0, 0.6 - i * 0.55, 0.16)))
		formas["mensagem"] = mensagem

		var pensamento := Node3D.new()
		var material_nuvem := Kit.luz(MundoIntroducao.AZUL, 1.2)
		var bolhas: Array[Vector3] = [Vector3.ZERO, Vector3(1.4, 0.4, 0), Vector3(-1.3, 0.3, 0.3), Vector3(0.2, 1.2, 0), Vector3(-1.9, -1.8, 0), Vector3(-2.6, -2.6, 0)]
		var tamanhos: Array[float] = [1.3, 1.0, 1.0, 0.9, 0.4, 0.25]
		for i in bolhas.size():
			pensamento.add_child(Kit.esfera(tamanhos[i], material_nuvem, bolhas[i], 12))
		formas["pensamento"] = pensamento

		var silogismo := Node3D.new()
		var cores: Array[Color] = [MundoIntroducao.VIOLETA, MundoIntroducao.AZUL, MundoIntroducao.VERDE]
		for i in 3:
			silogismo.add_child(Kit.caixa(3.4, 0.5, 2.4, Kit.solido(cores[i], 1.0), Vector3(0, (1 - i) * 1.1, 0)))
		formas["silogismo"] = silogismo

		var robo := _criar_robo()
		for nome in ["agente-rascunho", "viajante", "agente"]:
			formas[nome] = robo
		add_child(pergunta)
		add_child(mensagem)
		add_child(pensamento)
		add_child(silogismo)
		add_child(robo)
		for f in [pergunta, mensagem, pensamento, silogismo, robo]:
			f.visible = false
		add_child(Kit.brilho(9.0, MundoIntroducao.OURO, 0.4))

	func _criar_robo() -> Node3D:
		var r := Node3D.new()
		var nucleo := Kit.esfera(0.7, Kit.luz(MundoIntroducao.OURO, 1.6), Vector3(0, -0.3, 0), 12)
		r.add_child(nucleo)
		var metal := Kit.solido(Color("#b9c3d9"), 0.0, 0.3, 0.6)
		# 0 Filosofia, 1 Matemática, 2 Economia, 3 Neurociência, 4 Psicologia, 5 Computadores, 6 Controle, 7 Linguagem
		var filosofia := Kit.esfera(1.15, metal, Vector3(0, 2.1, 0), 18)
		var matematica := Kit.caixa(1.6, 1.1, 0.2, Kit.solido(MundoIntroducao.VIOLETA, 0.9), Vector3(0, 0, -1.02))
		var economia := Kit.capsula(0.28, 1.5, Kit.solido(MundoIntroducao.AMARELO, 0.5), Vector3(-1.75, 0.1, 0))
		var neuro := Kit.esfera(0.75, Kit.luz(MundoIntroducao.ROSA, 1.5), Vector3(0, 2.65, 0), 12)
		var psicologia := Node3D.new()
		for x in [-0.42, 0.42]:
			psicologia.add_child(Kit.esfera(0.24, Kit.luz(MundoIntroducao.AZUL, 1.8), Vector3(x, 2.15, -1.02), 8))
		var computadores := Kit.caixa(2.7, 2.8, 1.9, Kit.solido(Color("#475272"), 0.0, 0.4, 0.5), Vector3(0, -0.1, 0))
		var controle := Kit.cilindro(1.35, 1.35, 0.6, Kit.solido(MundoIntroducao.VERDE, 0.5), Vector3(0, -2.0, 0), 20)
		var linguagem := Node3D.new()
		linguagem.add_child(Kit.capsula(0.28, 1.5, Kit.solido(MundoIntroducao.LARANJA, 0.5), Vector3(1.75, 0.1, 0)))
		linguagem.add_child(Kit.cilindro(0.05, 0.05, 1.1, metal, Vector3(0.5, 3.5, 0), 6))
		linguagem.add_child(Kit.esfera(0.18, Kit.luz(MundoIntroducao.LARANJA, 2.0), Vector3(0.5, 4.1, 0), 8))
		for p in [filosofia, matematica, economia, neuro, psicologia, computadores, controle, linguagem]:
			r.add_child(p)
			pecas.append(p)
		carrinho = Node3D.new()
		carrinho.add_child(Kit.caixa(5.0, 0.5, 3.2, Kit.solido(Color("#39425f"), 0.15, 0.5, 0.4, MundoIntroducao.OURO), Vector3(0, -2.65, 0)))
		r.add_child(carrinho)
		anel_final = Kit.anel(4.6, 0.12, Kit.luz(MundoIntroducao.OURO, 1.9), Vector3(0, 0.2, 0), 64)
		anel_final.rotation = Vector3.ZERO
		r.add_child(anel_final)
		return r

	func mostrar_pecas(n: int) -> void:
		for i in pecas.size():
			pecas[i].visible = i < n

	func mudar_forma(nome: String) -> void:
		if atual == nome:
			return
		var anterior: Node3D = formas.get(atual)
		var novo: Node3D = formas[nome]
		if anterior != null and anterior != novo:
			anterior.visible = false
		if anterior != novo:
			pop = 0.0
		novo.visible = true
		atual = nome
		carrinho.visible = nome == "viajante"
		anel_final.visible = nome == "agente"

	func atualizar(dt: float, t: float) -> void:
		pop = minf(1.0, pop + dt * 2.6)
		var f: Node3D = formas[atual]
		var tamanho := 1.5 if f == formas["agente"] else 1.0
		f.scale = Vector3.ONE * tamanho * (0.2 + 0.8 * smoothstep(0.0, 1.0, pop))
		if atual == "pensamento" or atual == "silogismo" or atual == "mensagem":
			f.rotation.y = sin(t * 1.2) * 0.5
		if atual == "agente":
			anel_final.rotation.y = t * 1.2


var curva := Curve3D.new()
var estacoes: Array[Dictionary] = []
var jogador := Jogador.new()
var grupos: Array[Node3D] = []
var _pai: Node3D = self
var _indice := 0
var sel_lin := 0
var sel_col := 0
var acertos := 0
var _aviso_sala := ""
var _molduras: Array = [[], []]
var _salas_prontas: Array = []
var passos := 0.0
var _passos_mostrados := -1
var _placa_explosao: Placa
var _arvore: Array[Node3D] = []
var _papel: MeshInstance3D
var _silogismo: Array[Placa] = []
var _obstaculos: Array[Placa] = []
var _neuronios: Array[StandardMaterial3D] = []
var _mao: MeshInstance3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)
	_criar_caminho(def)
	_criar_trilho()
	_criar_marcos_da_historia()

	_criar_pergunta()
	_criar_salas()
	_criar_turing()
	_criar_mente()
	_criar_logica()
	_criar_agente()
	_abrir(6)
	_pilar("Filosofia", "Como o conhecimento leva à ação?", -19, ROSA)
	_pilar("Matemática", "Lógica, computação e probabilidade", 19, VIOLETA)
	_abrir(7)
	_pilar("Economia", "Como decidir pelo melhor resultado?", -29, AMARELO)
	_pilar("Neurociência", "Como o cérebro processa informação?", 0, ROSA)
	_pilar("Psicologia", "Como humanos e animais pensam e agem?", 29, AZUL)
	_abrir(8)
	_pilar("Computadores", "Como construir a máquina?", -29, CLARO)
	_pilar("Controle", "Como agir sozinho, reduzindo o erro?", 0, VERDE)
	_pilar("Linguística", "Como a linguagem se liga ao pensamento?", 29, LARANJA)
	_criar_nascimento()
	_criar_entusiasmo()
	_criar_explosao()
	_criar_industria()
	_criar_ciencia()
	_criar_estado_da_arte()
	_criar_fim()
	_pai = self
	add_child(jogador)


func _criar_caminho(def: Dictionary) -> void:
	var vias: Array[Dictionary] = [
		{"p": Vector3(-320, 0, 0), "e": 0}, {"p": Vector3(-255, 0, 0), "e": 1}, {"p": Vector3(-190, 0, 0), "e": 2},
		{"p": Vector3(-125, 0, 0), "e": 3}, {"p": Vector3(-60, 0, 0), "e": 4}, {"p": Vector3(5, 0, 0), "e": 5},
		{"p": Vector3(70, 0, 0), "e": 6}, {"p": Vector3(135, 0, 0), "e": 7}, {"p": Vector3(200, 0, 0), "e": 8},
		{"p": Vector3(265, 8, 0), "e": 9}, {"p": Vector3(298, 15, 0)}, {"p": Vector3(340, 34, 0), "e": 10},
		{"p": Vector3(368, 40, 0)}, {"p": Vector3(392, 24, 0)}, {"p": Vector3(425, 4, 0), "e": 11},
		{"p": Vector3(458, 8, 0)}, {"p": Vector3(500, 34, 0), "e": 12}, {"p": Vector3(528, 38, 0)},
		{"p": Vector3(558, 12, 0)}, {"p": Vector3(583, 8, 0)}, {"p": Vector3(632, 24, 0), "e": 13},
		{"p": Vector3(672, 34, 0)}, {"p": Vector3(716, 42, 0), "e": 14}, {"p": Vector3(782, 46, 0), "e": 15},
	]
	curva.bake_interval = 0.5
	var chegada: Array[float] = []
	var pontos: Array[Vector3] = []
	var n := vias.size()
	for i in n:
		var ant: Vector3 = vias[maxi(i - 1, 0)]["p"]
		var seg: Vector3 = vias[mini(i + 1, n - 1)]["p"]
		var tan := (seg - ant) / 6.0
		curva.add_point(vias[i]["p"], -tan, tan)
		if vias[i].has("e"):
			chegada.append(curva.get_baked_length())
			pontos.append(vias[i]["p"])
	chegada[0] = 0.0
	# Distância da câmera por estação: as cenas com mais objetos pedem uma vista mais aberta.
	var recuo: Array[float] = [46, 52, 40, 40, 40, 40, 40, 42, 42, 40, 40, 44, 40, 40, 42, 40]
	for i in pontos.size():
		var p := pontos[i]
		var e := {"s": chegada[i], "vista_abs": p + Vector3(0, 6, recuo[i]), "olhar_abs": p + Vector3(0, 12 if i == ESTACAO_SALAS else 9, -8)}
		if def["estacoes"][i].has("desafio"):
			e["desafio"] = def["estacoes"][i]["desafio"]
		estacoes.append(e)
		var g := Node3D.new()
		g.position = p
		add_child(g)
		grupos.append(g)


func _criar_trilho() -> void:
	var total := curva.get_baked_length()
	var pontos := PackedVector3Array()
	for i in 1401:
		pontos.append(curva.sample_baked(total * i / 1400.0, true))
	add_child(Kit.tubo(pontos, 0.13, Kit.luz(OURO, 1.0)))


## Postes do chão ao trilho: na história, o trilho vira um gráfico.
func _criar_marcos_da_historia() -> void:
	var total := curva.get_baked_length()
	var postes := []
	var s := estacoes[9]["s"] as float
	while s < total:
		var p := curva.sample_baked(s, true)
		var altura := p.y + 40.0
		postes.append(Transform3D(Basis().scaled(Vector3(1, altura, 1)), Vector3(p.x, -40.0 + altura / 2.0, -2)))
		s += 11.0
	var forma := CylinderMesh.new()
	forma.top_radius = 0.1
	forma.bottom_radius = 0.1
	forma.height = 1.0
	forma.radial_segments = 6
	add_child(Kit.multidao(forma, Kit.luz(Color("#6d5433"), 0.8), postes))
	var marcos: Array[Array] = [
		["Grandes expectativas", Vector3(368, 62, -3)],
		["Sistemas especialistas", Vector3(528, 66, -3)], ["Inverno da IA", Vector3(570, 20, -3)],
		["Redes, ciência e dados", Vector3(652, 56, -3)],
	]
	for m in marcos:
		var r := Kit.rotulo_de_tela(m[0], Color("#ffe6c0"))
		r.position = m[1]
		add_child(r)
	# Neve no inverno da IA: o marco visual da queda de verbas e de interesse.
	var neve := GPUParticles3D.new()
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	material.emission_box_extents = Vector3(32, 2, 18)
	material.direction = Vector3.DOWN
	material.initial_velocity_min = 2.0
	material.initial_velocity_max = 4.0
	material.gravity = Vector3(0, -1.5, 0)
	neve.process_material = material
	var floco := SphereMesh.new()
	floco.radius = 0.16
	floco.height = 0.32
	floco.radial_segments = 6
	floco.rings = 3
	floco.material = Kit.luz(Color("#dfeaff"), 1.2)
	neve.draw_pass_1 = floco
	neve.amount = 260
	neve.lifetime = 9.0
	neve.preprocess = 9.0
	neve.position = Vector3(570, 40, 0)
	neve.visibility_aabb = AABB(Vector3(-40, -60, -25), Vector3(80, 70, 50))
	add_child(neve)


func _abrir(indice: int) -> void:
	_pai = grupos[indice]


func _placa(linhas: Array, largura: float, pos: Vector3, opcoes := {}) -> Placa:
	var p := Placa.new(linhas, largura, opcoes)
	p.position = pos
	_pai.add_child(p)
	return p


func _titulo(texto: String, largura: float, pos: Vector3, cor := Color("#ffe6c0")) -> void:
	var r := Kit.rotulo(texto, largura, cor)
	r.position = pos
	_pai.add_child(r)


func _objeto(no: Node3D) -> Node3D:
	_pai.add_child(no)
	return no


func _criar_pergunta() -> void:
	_abrir(0)
	var capa := Kit.solido(Color("#7d3535"), 0.0, 0.7, 0.05)
	var folhas := Kit.solido(Color("#e9dfc8"), 0.0, 0.9, 0.0)
	for lado in [-1.0, 1.0]:
		var c := _objeto(Kit.caixa(30, 1.0, 34, capa, Vector3(lado * 15.5, -7.5, -6)))
		c.rotation.z = lado * 0.08
		var f := _objeto(Kit.caixa(28.5, 1.6, 32.5, folhas, Vector3(lado * 15, -6.4, -6)))
		f.rotation.z = lado * 0.08
	_placa([{"t": "O que é inteligência artificial?", "tam": 70, "forte": true}, {"t": "Capítulo 1 do livro", "tam": 40, "cor": CLARO}], 38.0, Vector3(0, 19, -8), {"altura": 280, "centro": true, "borda": OURO})


func _criar_salas() -> void:
	_abrir(ESTACAO_SALAS)
	_titulo("Como um humano", 15.0, Vector3(-15, 28, -8), CLARO)
	_titulo("Racionalmente", 14.0, Vector3(15, 28, -8), CLARO)
	_titulo("Pensar", 8.0, Vector3(-36, 20, -8), CLARO)
	_titulo("Agir", 6.0, Vector3(-36, 8, -8), CLARO)
	for lin in 2:
		_salas_prontas.append([false, false])
		for col in 2:
			var cor: Color = CORES_SALAS[lin][col]
			var y := 20.0 - lin * 12.0
			var x := -15.0 + col * 30.0
			var moldura := Kit.solido(cor, 0.25, 0.5, 0.3)
			_objeto(Kit.caixa(28, 11, 0.5, moldura, Vector3(x, y, -11)))
			_molduras[lin].append(moldura)
			_placa([{"t": NOMES_SALAS[lin][col], "tam": 56, "forte": true}], 24.0, Vector3(x, y, -9.5), {"altura": 330, "centro": true, "borda": cor})
	_realcar_sala()


## A frase fica no painel do alto da tela, que a legenda não cobre.
func texto_desafio(indice: int) -> String:
	if indice != ESTACAO_SALAS or acertos >= FRASES.size():
		return ""
	var fim := _aviso_sala if _aviso_sala != "" else "Escolha a sala com as setas e confirme com Enter."
	return "Frase %d de %d: \"%s\"\n%s" % [acertos + 1, FRASES.size(), FRASES[acertos]["t"], fim]


func _realcar_sala() -> void:
	for lin in 2:
		for col in 2:
			var m: StandardMaterial3D = _molduras[lin][col]
			var selecionada: bool = lin == sel_lin and col == sel_col and acertos < FRASES.size()
			m.emission = VERDE if _salas_prontas[lin][col] else CORES_SALAS[lin][col]
			m.albedo_color = m.emission
			m.emission_energy_multiplier = 2.4 if selecionada else (1.2 if _salas_prontas[lin][col] else 0.2)


func frase_atual() -> Dictionary:
	return FRASES[acertos]


## Teclas do desafio das salas. Devolve true ao resolver.
func tecla_desafio(tecla: Key) -> bool:
	if _indice != ESTACAO_SALAS or acertos >= FRASES.size():
		return false
	match tecla:
		KEY_LEFT, KEY_A:
			sel_col = 0
		KEY_RIGHT, KEY_D:
			sel_col = 1
		KEY_UP, KEY_W:
			sel_lin = 0
		KEY_DOWN, KEY_S:
			sel_lin = 1
		KEY_ENTER, KEY_KP_ENTER:
			var f: Dictionary = FRASES[acertos]
			if f["lin"] == sel_lin and f["col"] == sel_col:
				_salas_prontas[sel_lin][sel_col] = true
				acertos += 1
				_aviso_sala = ""
				_realcar_sala()
				if acertos >= FRASES.size():
					return true
				efeito.emit("acerto")
			else:
				efeito.emit("erro")
				_aviso_sala = Idioma.t("Ainda não. A sala \"%s\" é sobre %s. Tente outra sala.") % [Idioma.t(NOMES_SALAS[sel_lin][sel_col]), Idioma.t(SOBRE_SALAS[sel_lin][sel_col])]
	_realcar_sala()
	return false


## Chamado pelo motor a cada quadro durante um desafio. Devolve true ao resolver.
func avancar_desafio(dt: float, direcao: float) -> bool:
	if _indice != ESTACAO_EXPLOSAO:
		return false
	if direcao > 0.0:
		passos = minf(passos + dt * 2.6, PASSOS_DESAFIO)
	_atualizar_explosao()
	return passos >= PASSOS_DESAFIO


func _criar_turing() -> void:
	_abrir(2)
	_titulo("Agir como um humano: o teste de Turing", 44.0, Vector3(0, 31, -10))
	_objeto(Kit.capsula(1.6, 3.2, Kit.solido(ROSA, 0.15), Vector3(-29, 3, -8)))
	_objeto(Kit.esfera(1.5, Kit.solido(ROSA, 0.15), Vector3(-29, 8, -8)))
	_objeto(Kit.caixa(12, 0.7, 7, Kit.solido(Color("#3a3f58")), Vector3(-20, 1, -8)))
	_objeto(Kit.caixa(1, 18, 16, Kit.solido(Color("#2c3654")), Vector3(-12, 6, -8)))
	_objeto(Kit.capsula(1.6, 3.2, Kit.solido(AZUL, 0.15), Vector3(-3, 3, -14)))
	_objeto(Kit.esfera(1.5, Kit.solido(AZUL, 0.15), Vector3(-3, 8, -14)))
	_objeto(Kit.caixa(6, 7, 4, Kit.solido(Color("#475272"), 0.25, 0.4, 0.5, AZUL), Vector3(-3, 2.5, -2)))
	_papel = _objeto(Kit.caixa(2.2, 1.4, 0.1, Kit.solido(Color("#efe8d6"), 0.8, 0.8, 0.0))) as MeshInstance3D
	_placa([
		{"t": "Para passar, o computador precisaria de:", "tam": 36, "cor": CLARO},
		{"t": "linguagem, conhecimento, raciocínio e aprendizado", "tam": 40, "forte": true},
	], 25.0, Vector3(20, 21, -8), {"altura": 300})
	_placa([
		{"t": "Hoje: um estudo de 2025", "tam": 38, "forte": true, "cor": VERDE},
		{"t": "O GPT-4.5, com instruções para agir como uma pessoa, foi apontado como humano em 73% das conversas curtas.", "tam": 35},
	], 25.0, Vector3(20, 7, -8), {"altura": 340, "borda": VERDE})


func _criar_mente() -> void:
	_abrir(3)
	_titulo("Pensar como um humano", 28.0, Vector3(0, 31, -10))
	var vidro := Kit.solido(Color(VIOLETA, 0.22), 0.25, 0.3, 0.1)
	vidro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_objeto(Kit.esfera(11.0, vidro, Vector3(0, 13, -12), 32))
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 17
	var pontos: Array[Vector3] = []
	for i in 22:
		var material := Kit.luz(AZUL, 1.2)
		_neuronios.append(material)
		var p := Vector3(sorteio.randf_range(-7, 7), 13 + sorteio.randf_range(-7, 7), -12 + sorteio.randf_range(-7, 7))
		pontos.append(p)
		_objeto(Kit.esfera(0.5, material, p, 8))
	var linhas := PackedVector3Array()
	for i in pontos.size() - 1:
		linhas.append(pontos[i])
		linhas.append(pontos[i + 1])
	_objeto(Kit.segmentos(linhas, AZUL, 0.3))
	var dados: Array[Array] = [
		["Observar os próprios pensamentos", Vector3(-29, 22, -8)], ["Fazer experimentos psicológicos", Vector3(-29, 8, -8)],
		["Ver o cérebro em ação", Vector3(29, 22, -8)],
	]
	for d in dados:
		_placa([{"t": d[0], "tam": 48, "forte": true}], 22.0, d[1], {"altura": 280, "centro": true, "borda": AZUL})
	_placa([{"t": "A teoria vira programa, e comparamos os passos dele com os de uma pessoa.", "tam": 40}], 22.0, Vector3(29, 8, -8), {"altura": 300, "centro": true})


func _criar_logica() -> void:
	_abrir(4)
	_titulo("Pensar racionalmente: as regras da lógica", 44.0, Vector3(0, 31, -10))
	var textos: Array[String] = ["Sócrates é um homem.", "Todos os homens são mortais.", "Logo, Sócrates é mortal."]
	for i in 3:
		var p := _placa([{"t": textos[i], "tam": 56, "forte": true, "cor": VERDE if i == 2 else Color.WHITE}], 26.0, Vector3(-30 + i * 30, 20, -8), {"altura": 280, "centro": true, "borda": VIOLETA})
		_silogismo.append(p)
	var obstaculos: Array[String] = ["Obstáculo 1: nem todo conhecimento cabe em lógica com certeza total", "Obstáculo 2: resolver em princípio é diferente de resolver na prática"]
	for i in 2:
		_obstaculos.append(_placa([{"t": obstaculos[i], "tam": 40}], 28.0, Vector3(-24 + i * 48, 4, -8), {"altura": 270, "centro": true, "borda": LARANJA}))
	for x in [-46.0, 46.0]:
		_objeto(Kit.cilindro(2.2, 2.6, 34, Kit.solido(Color("#a9a08c"), 0.0, 0.8, 0.0), Vector3(x, 8, -14)))


func _criar_agente() -> void:
	_abrir(5)
	_titulo("Agir racionalmente: o agente", 34.0, Vector3(0, 31, -10))
	_placa([{"t": "Um agente racional busca o melhor resultado ou, com incerteza, o melhor resultado esperado.", "tam": 42}], 34.0, Vector3(0, 20, -8), {"altura": 270, "centro": true, "borda": AMARELO})
	var anel := Kit.anel(9.5, 0.2, Kit.luz(AMARELO, 1.2), Vector3(0, 2, -5), 64)
	_objeto(anel)
	_titulo("Percebe", 9.0, Vector3(-14, 2, -5), AZUL)
	_titulo("Age", 5.0, Vector3(13, 2, -5), VERDE)
	_objeto(Kit.caixa(13, 7, 8, Kit.solido(Color("#3a3f58")), Vector3(31, -2, -8)))
	_objeto(Kit.cilindro(3.2, 3.2, 0.3, Kit.luz(Color("#ff5a30"), 2.2), Vector3(31, 1.65, -8), 28))
	_mao = _objeto(Kit.esfera(1.3, Kit.solido(Color("#b9c3d9"), 0.0, 0.3, 0.6), Vector3(31, 5, -8))) as MeshInstance3D
	_placa([{"t": "Tirar a mão do fogão quente é um reflexo: nem sempre agir bem exige pensar.", "tam": 38}], 25.0, Vector3(31, 11, -8), {"altura": 270, "centro": true})
	_placa([{"t": "É a sala escolhida pelo livro: mais geral e com definição matemática clara.", "tam": 38}], 25.0, Vector3(-31, 8, -8), {"altura": 270, "centro": true})


func _pilar(nome: String, pergunta: String, x: float, cor: Color) -> void:
	_objeto(Kit.cilindro(3.0, 3.6, 22, Kit.solido(Color("#a9a08c"), 0.0, 0.8, 0.0), Vector3(x, 0, -10)))
	_objeto(Kit.esfera(2.3, Kit.luz(cor, 1.6), Vector3(x, 13, -10), 16))
	_placa([{"t": nome, "tam": 58, "forte": true, "cor": cor}, {"t": pergunta, "tam": 38}], 24.0, Vector3(x, 22, -8), {"altura": 290, "centro": true, "borda": cor})


func _criar_nascimento() -> void:
	_abrir(9)
	var p1 := _placa([{"t": "1943", "tam": 62, "forte": true, "cor": AMARELO}, {"t": "McCulloch e Pitts: neurônios artificiais que ligam e desligam", "tam": 38}], 26.0, Vector3(-27, 13, -8), {"altura": 340, "centro": true})
	p1.name = "P1943"
	_placa([{"t": "1956", "tam": 62, "forte": true, "cor": AMARELO}, {"t": "Seminário de Dartmouth. O nome já aparece na proposta de 1955.", "tam": 38}], 26.0, Vector3(27, 13, -8), {"altura": 340, "centro": true})


func _criar_entusiasmo() -> void:
	_abrir(10)
	_placa([{"t": "Um programa de damas aprende a jogar melhor do que o criador", "tam": 40}], 25.0, Vector3(-31, 15, -8), {"altura": 270, "centro": true})
	_placa([{"t": "Previsão de 1957", "tam": 40, "cor": AMARELO, "forte": true}, {"t": "Campeão de xadrez em 10 anos. Na prática, cerca de 40.", "tam": 40}], 25.0, Vector3(31, 15, -8), {"altura": 320, "centro": true})
	_placa([{"t": "1958: nasce a linguagem Lisp", "tam": 46, "forte": true}], 24.0, Vector3(0, 21, -8), {"altura": 150, "centro": true})
	var claro := Kit.solido(Color("#e4d4b5"), 0.0, 0.7, 0.0)
	var escuro := Kit.solido(Color("#4a3423"), 0.0, 0.7, 0.0)
	for y in 8:
		for x in 8:
			_objeto(Kit.caixa(1.5, 0.3, 1.5, claro if (x + y) % 2 == 0 else escuro, Vector3(-36 + x * 1.5, 1, -9 + y * 1.5)))
			if (x + y) % 2 == 1 and (y < 2 or y > 5):
				_objeto(Kit.cilindro(0.6, 0.6, 0.4, Kit.solido(ROSA if y < 2 else CLARO, 0.2), Vector3(-36 + x * 1.5, 1.35, -9 + y * 1.5), 14))


## Uma árvore de escolhas que cresce a cada passo. Desenha 3 ramos por nó, e a placa conta 10 por passo.
func _criar_explosao() -> void:
	_abrir(ESTACAO_EXPLOSAO)
	var forma := SphereMesh.new()
	forma.radius = 0.32
	forma.height = 0.64
	forma.radial_segments = 6
	forma.rings = 3
	var material := Kit.luz(LARANJA, 1.1)
	var anteriores: Array[Vector3] = [Vector3(-8, 28, -18)]
	for profundidade in range(1, 7):
		var n := int(pow(3, profundidade))
		var atuais: Array[Vector3] = []
		var transformacoes := []
		var linhas := PackedVector3Array()
		for i in n:
			var p := Vector3(-8 + (i - (n - 1) / 2.0) * (50.0 / n), 28 - profundidade * 4.5, -18)
			atuais.append(p)
			transformacoes.append(Transform3D(Basis().scaled(Vector3.ONE * (1.0 - profundidade * 0.13)), p))
			linhas.append(anteriores[int(i / 3)])
			linhas.append(p)
		var g := Node3D.new()
		g.add_child(Kit.segmentos(linhas, LARANJA, 0.4))
		g.add_child(Kit.multidao(forma, material, transformacoes))
		g.visible = false
		_objeto(g)
		_arvore.append(g)
		anteriores = atuais
	_placa_explosao = _placa([""], 24.0, Vector3(30, 22, -8), {"altura": 440, "centro": true, "borda": LARANJA})
	_atualizar_explosao()


static func _milhar(n: int) -> String:
	var s := str(n)
	var saida := ""
	while s.length() > 3:
		saida = "." + s.substr(s.length() - 3) + saida
		s = s.substr(0, s.length() - 3)
	return s + saida


func _atualizar_explosao() -> void:
	var n := int(passos)
	if n == _passos_mostrados:
		return
	_passos_mostrados = n
	for i in _arvore.size():
		_arvore[i].visible = i < n
	var linhas: Array = [
		{"t": "A explosão combinatória", "tam": 40, "forte": true, "cor": Color("#ffb38a")},
		{"t": "Passos: %d" % n, "tam": 50, "forte": true},
		{"t": "Com 10 escolhas por passo (exemplo):", "tam": 32, "cor": CLARO},
		{"t": _milhar(int(pow(10, n))) + " combinações", "tam": 42, "forte": true, "cor": LARANJA},
	]
	if n >= PASSOS_DESAFIO:
		linhas.append({"t": "Um computador mil vezes mais rápido só alcança 3 passos a mais.", "tam": 32})
	_placa_explosao.escrever(linhas)


func _criar_industria() -> void:
	_abrir(12)
	_placa([{"t": "SE o exame mostra A", "tam": 42, "codigo": true}, {"t": "E o sintoma é B", "tam": 42, "codigo": true}, {"t": "ENTÃO é provável C", "tam": 42, "codigo": true, "cor": VERDE}, {"t": "Regra de exemplo", "tam": 28, "cor": CLARO}], 25.0, Vector3(-31, 16, -8), {"altura": 340})
	_placa([{"t": "MYCIN", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "cerca de 450 regras para infecções no sangue", "tam": 38}], 25.0, Vector3(31, 22, -8), {"altura": 280, "centro": true})
	_placa([{"t": "R1", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "cerca de 40 milhões de dólares por ano economizados em 1986", "tam": 38}], 25.0, Vector3(31, 8, -8), {"altura": 280, "centro": true})


func _criar_ciencia() -> void:
	_abrir(13)
	var img := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	var pixels := MundoRedeNeural.desenhar_sete()
	for y in 28:
		for x in 28:
			img.set_pixel(x, y, Color(0.04, 0.05, 0.1, 1.0).lerp(Color.WHITE, pixels[y * 28 + x]))
	var quadro := QuadMesh.new()
	quadro.size = Vector2(12, 12)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = ImageTexture.create_from_image(img)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_objeto(Kit.malha(quadro, material, Vector3(-31, 7, -8)))
	_titulo("Lembra do seu sete?", 22.0, Vector3(-31, 15, -8))
	_placa([{"t": "Experimentos rigorosos e probabilidade", "tam": 48, "forte": true}], 24.0, Vector3(0, 21, -8), {"altura": 260, "centro": true})
	_titulo("Mais dados", 13.0, Vector3(31, 22, -8), VERDE)
	var alturas: Array[float] = [3.0, 6.0, 10.0, 15.0]
	for i in 4:
		_objeto(Kit.caixa(3.5, alturas[i], 3.5, Kit.solido(VERDE, 0.7), Vector3(23 + i * 5.4, alturas[i] / 2.0, -8)))


func _criar_estado_da_arte() -> void:
	_abrir(14)
	_titulo("O que a IA já fazia", 24.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(11, 3.2, 6, Kit.solido(Color("#7f8faf"), 0.0, 0.4, 0.5), Vector3(-34, 3.2, -8)))
	_objeto(Kit.caixa(6, 2.4, 5.4, Kit.solido(Color("#1b2a4a"), 0.0, 0.1, 0.8), Vector3(-34, 6, -8)))
	for x in [-38.0, -30.0]:
		for z in [-11.0, -5.0]:
			var r := Kit.cilindro(1.4, 1.4, 1, Kit.solido(Color("#16181f")), Vector3(x, 1.4, z), 14)
			r.rotation.x = PI / 2.0
			_objeto(r)
	_titulo("2005: 212 km no deserto", 21.0, Vector3(-34, 12, -8), AMARELO)
	var pedra := Kit.solido(Color("#e4d4b5"), 0.0, 0.6, 0.0)
	_objeto(Kit.cilindro(2.2, 3.4, 1.4, pedra, Vector3(31, 1, -8), 18))
	_objeto(Kit.cilindro(1.0, 1.9, 8, pedra, Vector3(31, 5.5, -8), 18))
	_objeto(Kit.esfera(1.6, pedra, Vector3(31, 10, -8), 16))
	_objeto(Kit.caixa(0.5, 2.6, 0.5, pedra, Vector3(31, 12.4, -8)))
	_objeto(Kit.caixa(1.8, 0.5, 0.5, pedra, Vector3(31, 12.7, -8)))
	_titulo("1997: Deep Blue vence Kasparov", 26.0, Vector3(31, 17, -8), AMARELO)
	var chip := ChipRede.new()
	chip.position = Vector3(0, 11, -32)
	chip.scale = Vector3.ONE * 0.42
	_objeto(chip)
	_titulo("Lembra? Este modelo só viria depois", 28.0, Vector3(0, 23, -22), Color("#ffd2da"))


func _criar_fim() -> void:
	_abrir(15)
	_placa([{"t": "Para este livro:", "tam": 38, "cor": CLARO}, {"t": "IA é construir agentes que agem racionalmente", "tam": 50, "forte": true}], 26.0, Vector3(-32, 3, -8), {"altura": 320, "centro": true, "borda": OURO})
	_objeto(Kit.anel(8.0, 0.5, Kit.solido(OURO, 1.2, 0.35, 0.5), Vector3(32, 2, -8)))
	_titulo("Próximo: portal 2", 16.0, Vector3(32, 13, -8), OURO)


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	var i: int = jornada.indice
	_indice = i
	var andando: bool = absf(jornada.v) > 0.5
	for k in grupos.size():
		grupos[k].visible = k == i or (andando and absi(k - i) == 1)

	# O agente ganha peças nos pilares. Antes deles, é só o núcleo.
	jogador.mostrar_pecas(0 if i < 6 else (2 if i == 6 else (5 if i == 7 else 8)))

	var na: float = jornada.tempo_na_estacao
	var u := fposmod(t * 0.4, 1.0)
	_papel.position = Vector3(-20, 3.2, -8).lerp(Vector3(-13, 3.2, -8), minf(u * 2.0, 1.0))
	_papel.visible = u < 0.5
	for k in _neuronios.size():
		_neuronios[k].emission_energy_multiplier = 0.8 + 1.8 * maxf(0.0, sin(t * 3.0 + k * 1.3))
	for k in _silogismo.size():
		var a := smoothstep(0.0, 1.0, ((na if i == 4 else 0.0) - 1.5 - k * 2.2) / 0.6)
		_silogismo[k].modulate.a = a
		_silogismo[k].visible = a > 0.01
	for k in _obstaculos.size():
		var a := smoothstep(0.0, 1.0, ((na if i == 4 else 0.0) - 9.0 - k * 2.0) / 0.6)
		_obstaculos[k].modulate.a = a
		_obstaculos[k].visible = a > 0.01
	_mao.position.y = 5.0 + 3.5 * maxf(0.0, sin(t * 2.2))
	if i == ESTACAO_EXPLOSAO:
		_atualizar_explosao()

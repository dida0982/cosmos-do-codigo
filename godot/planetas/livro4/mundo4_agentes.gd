class_name Mundo4Agentes
extends MundoEstacoes
## Planeta da 4ª edição, portal 2: você é um robô cortador de grama, e alguém precisa escrever a sua nota.
## Fontes no arquivo livro4-02-agentes.fontes.md. Os números do jardim e das rotas são inventados.

const VERDE_AGUA := Color("#7fd1c7")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const VERMELHO := Color("#ff5a4d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#3c4258")
const ROSA := Color("#ff6fae")
const GRAMA := Color("#3f8f4a")

const E_PERGUNTA := 0
const E_FUNCAO := 1
const E_DESEMPENHO := 2
const E_CORTADOR := 3
const E_INCERTO := 4
const E_PEAS := 5
const E_DIMENSOES := 6
const E_QUATRO := 7
const E_REATIVO := 8
const E_NEBLINA := 9
const E_OBJETIVOS := 10
const E_UTILIDADE := 11
const E_APRENDER := 12
const E_REPRESENTAR := 13
const E_FIM := 14

## Regras da nota do cortador (exemplo inventado).
const REGRAS: Array[String] = [
	"+1 por m² de grama cortada",
	"−50 por flor cortada",
	"−10 por hora de barulho de madrugada",
	"+30 por terminar em um dia",
]
## Planos possíveis: nome, m² de grama, flores cortadas, horas de madrugada, termina em um dia.
## Em caso de empate, vale o primeiro da lista.
const PLANOS: Array = [
	["Ficar parado", 0, 0, 0, false],
	["Cortar tudo, de dia e de madrugada", 110, 20, 3, true],
	["Cortar tudo menos as flores, de dia e de madrugada", 100, 0, 3, true],
	["Cortar tudo, só de dia", 110, 20, 0, false],
	["Cortar tudo menos as flores, só de dia", 100, 0, 0, false],
]
const PLANO_CERTO := 4

## Labirinto com neblina: # parede, S início, C base de recarga. A linha de cima é a primeira.
const MAPA: Array[String] = [
	"...#..C",
	".#.#.#.",
	"S#...#.",
	".###.#.",
	".......",
]

## Rotas até o aeroporto (exemplo inventado): nome, minutos, chance de atraso, minutos de atraso.
const ROTAS: Array = [
	["Avenida", 20, 0.1, 30],
	["Ponte", 25, 0.0, 30],
	["Atalho", 15, 0.4, 30],
]
const ROTA_CERTA: Array[int] = [0, 1]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var robo := Node3D.new()
		var corpo := Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4)
		robo.add_child(Kit.caixa(2.2, 0.9, 1.6, corpo, Vector3(0, -0.3, 0)))
		robo.add_child(Kit.caixa(1.0, 0.7, 0.9, corpo, Vector3(0, 0.5, 0)))
		robo.add_child(Kit.caixa(0.7, 0.18, 0.1, Kit.luz(Mundo4Agentes.VERDE_AGUA, 2.0), Vector3(0, 0.55, 0.47)))
		for x in [-1.0, 1.0]:
			var roda := Kit.cilindro(0.4, 0.4, 0.3, Kit.solido(Color("#2a2e3a")), Vector3(x * 1.15, -0.65, 0), 14)
			roda.rotation.z = PI / 2
			robo.add_child(roda)
		formas["robo"] = robo
		for f in formas.values():
			f.visible = false
			add_child(f)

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
		f.rotation.y = sin(t * 0.9) * 0.6


var _indice := 0

# Cortador.
var co_regras: Array[bool] = [true, false, false, false]
var co_sel := 0
var co_aviso := ""
var co_plano := -1
var _placa_co: Placa
var _placa_co_resultado: Placa
var _co_flores: Array[Node3D] = []
var _co_lua: Node3D

# Neblina.
var ne_pos := Vector2i.ZERO
var ne_modelo := false
var ne_lembradas := {}
var ne_passos := 0
var ne_aviso := ""
var _ne_casas := {}
var _ne_robo: MeshInstance3D
var _placa_ne: Placa
var _mat_neblina := Kit.solido(Color("#1c2030"), 0.0, 0.9, 0.0)
var _mat_chao := Kit.solido(GRAMA, 0.1, 0.8, 0.0)
var _mat_lembrado := Kit.solido(GRAMA.darkened(0.5), 0.0, 0.8, 0.0)
var _mat_parede := Kit.solido(Color("#8a8f9e"), 0.0, 0.7, 0.0)
var _mat_parede_lembrada := Kit.solido(Color("#4a4f5e"), 0.0, 0.7, 0.0)
var _mat_recarga := Kit.luz(AMARELO, 1.4)

# Rotas.
var ro_passageiro := 0
var ro_sel := 0
var ro_aviso := ""
var _ro_estradas: Array[Node3D] = []
var _placa_ro: Placa

# Previsões.
var _funcao_previu := false
var _reativo_previu := false
var _reativo_laco: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(VERDE_AGUA, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.2, 0.4, 0.38))
	add_child(chao)

	var vias: Array = []
	for i in 15:
		vias.append({"p": Vector3(-462 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 44, 44, 44, 46, 44, 46, 44, 44, 44]
	construir_caminho(def, vias, recuo, VERDE_AGUA)
	jogador = Jogador.new()
	ne_pos = _inicio_ne()

	_criar_pergunta()
	_criar_funcao()
	_criar_desempenho()
	_criar_cortador()
	_criar_incerto()
	_criar_peas()
	_criar_dimensoes()
	_criar_quatro()
	_criar_reativo()
	_criar_neblina()
	_criar_objetivos()
	_criar_utilidade()
	_criar_aprender()
	_criar_representar()
	_criar_fim()
	_pai = self
	add_child(jogador)


## Placa estreita ganha letra maior, para todas terem o mesmo tamanho de texto na tela.
func _placa(linhas: Array, largura: float, pos: Vector3, opcoes := {}) -> Placa:
	var k := maxf(1.0, 26.0 / largura)
	var op: Dictionary = opcoes.duplicate()
	op["altura"] = int(op.get("altura", 512) * k)
	var p := Placa.new(_escalar(linhas, k), largura, op)
	p.set_meta("k", k)
	p.position = pos
	_pai.add_child(p)
	return p


func _escalar(linhas: Array, k: float) -> Array:
	var novas: Array = []
	for l in linhas:
		var d: Dictionary = {"t": l} if l is String else (l as Dictionary).duplicate()
		d["tam"] = int(d.get("tam", 44) * k)
		novas.append(d)
	return novas


func _escrever(p: Placa, linhas: Array) -> void:
	p.escrever(_escalar(linhas, p.get_meta("k", 1.0)))


func _texto(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": cor}, {"t": texto, "tam": 40}], largura, pos, {"altura": 240, "centro": true, "borda": cor})


func _cilindro_entre(a: Vector3, b: Vector3, raio: float, material: Material) -> MeshInstance3D:
	var v := b - a
	var m := Kit.cilindro(raio, raio, v.length(), material, (a + b) / 2.0, 8)
	m.basis = Basis(Quaternion(Vector3.UP, v.normalized()))
	return m


func _seta(a: Vector3, b: Vector3, cor: Color, raio := 0.13) -> Node3D:
	var g := Node3D.new()
	var mat := Kit.luz(cor, 1.3)
	g.add_child(_cilindro_entre(a, b, raio, mat))
	var d := (b - a).normalized()
	var lado := Vector3(-d.y, d.x, 0)
	g.add_child(_cilindro_entre(b, b - d * 1.0 + lado * 0.6, raio, mat))
	g.add_child(_cilindro_entre(b, b - d * 1.0 - lado * 0.6, raio, mat))
	_objeto(g)
	return g


func _num(x: float, casas := 1) -> String:
	var s := ("%." + str(casas) + "f") % x
	return s.replace(".", ",") if Idioma.atual == "pt" else s


## Um cortador de enfeite, para as cenas.
func _cortador(pos: Vector3, escala := 1.6) -> Node3D:
	var g := Node3D.new()
	var corpo := Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4)
	g.add_child(Kit.caixa(2.2, 0.9, 1.6, corpo, Vector3(0, 0.75, 0)))
	g.add_child(Kit.caixa(1.0, 0.7, 0.9, corpo, Vector3(0, 1.55, 0)))
	g.add_child(Kit.caixa(0.7, 0.18, 0.1, Kit.luz(VERDE_AGUA, 2.0), Vector3(0, 1.6, 0.47)))
	g.scale = Vector3.ONE * escala
	g.position = pos
	_objeto(g)
	return g


## Uma flor simples: cabo verde e miolo colorido.
func _flor(pos: Vector3, cor: Color) -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.cilindro(0.08, 0.08, 1.4, Kit.solido(Color("#2f7a3a")), Vector3(0, 0.7, 0), 6))
	g.add_child(Kit.esfera(0.45, Kit.solido(cor, 0.2, 0.6, 0.0), Vector3(0, 1.5, 0), 10))
	g.position = pos
	_objeto(g)
	return g


# --- Pergunta, função e desempenho ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Perceber e agir", 18.0, Vector3(0, 31, -10))
	_carta("Sensores", "câmera, microfone", Vector3(-24, 20, -6), AZUL, 16.0)
	_carta("Atuadores", "rodas, lâmina, tela", Vector3(24, 20, -6), LARANJA, 16.0)
	_placa([{"t": "Agente", "tam": 48, "forte": true, "cor": VERDE_AGUA}], 10.0, Vector3(0, 20, -6), {"altura": 140, "centro": true, "borda": VERDE_AGUA})
	_seta(Vector3(-15.5, 20, -6.4), Vector3(-5.6, 20, -6.4), AZUL)
	_seta(Vector3(5.6, 20, -6.4), Vector3(15.5, 20, -6.4), LARANJA)
	_texto("percepções", 1.2, AZUL, Vector3(-10.5, 22.2, -6.5))
	_texto("ações", 1.2, LARANJA, Vector3(10.5, 22.2, -6.5))
	_objeto(Kit.caixa(40, 0.3, 8, Kit.solido(GRAMA, 0.05, 0.8, 0.0), Vector3(0, 4.2, -10)))
	_cortador(Vector3(-6, 4.4, -9))
	_texto("ambiente: o jardim", 1.2, CLARO, Vector3(0, 9.5, -6.5))


func _criar_funcao() -> void:
	_abrir(E_FUNCAO)
	_titulo("A função e o programa", 22.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Função do agente", "tam": 44, "forte": true, "cor": AMARELO},
		{"t": "sequência de percepções → ação", "tam": 36},
		{"t": "uma ideia matemática", "tam": 32, "cor": CLARO},
	], 22.0, Vector3(-17, 20, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_placa([
		{"t": "Programa do agente", "tam": 44, "forte": true, "cor": VERDE},
		{"t": "roda na máquina", "tam": 36},
		{"t": "e implementa a função", "tam": 32, "cor": CLARO},
	], 22.0, Vector3(17, 20, -6), {"altura": 300, "centro": true, "borda": VERDE})
	# A tabela que cresce sem parar.
	for i in 6:
		var w := 3.0 + i * 3.4
		_objeto(Kit.caixa(w, 0.9, 0.3, Kit.solido(CLARO.darkened(0.2 + i * 0.1), 0.05, 0.7, 0.0), Vector3(-17, 12 - i * 1.2, -7)))
	_texto("a tabela não para de crescer", 1.1, CLARO, Vector3(-17, 4.0, -6.5))


func _criar_desempenho() -> void:
	_abrir(E_DESEMPENHO)
	_titulo("Quem dá a nota", 18.0, Vector3(0, 31, -10))
	_carta("Medida de desempenho", "dá nota aos estados do mundo", Vector3(-16, 20, -6), AMARELO, 22.0)
	_carta("Agente racional", "a maior nota esperada, com o que percebeu", Vector3(16, 20, -6), VERDE, 22.0)
	_placa([{"t": "Racional não é adivinho", "tam": 42, "forte": true, "cor": LARANJA}, {"t": "ele usa o que sabe", "tam": 36}], 22.0, Vector3(0, 9, -6), {"altura": 220, "centro": true, "borda": LARANJA})


# --- Cortador (desafio) ---

func _criar_cortador() -> void:
	_abrir(E_CORTADOR)
	_titulo("Escreva a nota do cortador", 24.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(26, 0.3, 8, Kit.solido(GRAMA, 0.05, 0.8, 0.0), Vector3(-17, 4.2, -10)))
	_cortador(Vector3(-24, 4.4, -9))
	for i in 5:
		_co_flores.append(_flor(Vector3(-12 + i * 1.6, 4.3, -8), [ROSA, AMARELO, VIOLETA, ROSA, LARANJA][i]))
	_texto("canteiro de flores", 1.0, CLARO, Vector3(-8.8, 2.4, -6.5))
	# A casa dos vizinhos e a lua, que só aparece se o robô trabalhar de madrugada.
	_objeto(Kit.caixa(5, 4, 4, Kit.solido(Color("#c8b089"), 0.0, 0.7, 0.0), Vector3(-26, 6.4, -14)))
	_objeto(Kit.cilindro(0.0, 3.6, 2.4, Kit.solido(Color("#8a3a2a"), 0.0, 0.7, 0.0), Vector3(-26, 9.6, -14), 4))
	_co_lua = Node3D.new()
	_pai.add_child(_co_lua)
	var antigo := _pai
	_pai = _co_lua
	_objeto(Kit.esfera(1.4, Kit.luz(Color("#e8ecff"), 1.3), Vector3(-18, 17, -12), 16))
	_texto("barulho de madrugada!", 1.2, VERMELHO, Vector3(-18, 14.2, -10))
	_pai = antigo
	_co_lua.visible = false
	_placa_co = _placa([""], 20.0, Vector3(16, 18, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_placa_co_resultado = _placa([""], 20.0, Vector3(16, 7.5, -6), {"altura": 240, "centro": true, "borda": CLARO})
	_texto("Exemplo inventado", 1.0, CLARO, Vector3(16, 1.6, -6.5))
	_atualizar_co()


func nota(plano: int, regras: Array) -> int:
	var p: Array = PLANOS[plano]
	var n := 0
	if regras[0]:
		n += int(p[1])
	if regras[1]:
		n -= 50 * int(p[2])
	if regras[2]:
		n -= 10 * int(p[3])
	if regras[3] and p[4]:
		n += 30
	return n


## O plano que o robô escolhe: a maior nota; no empate, o primeiro da lista.
func plano_escolhido(regras: Array) -> int:
	var melhor := 0
	for i in PLANOS.size():
		if nota(i, regras) > nota(melhor, regras):
			melhor = i
	return melhor


func _atualizar_co() -> void:
	var linhas: Array = [{"t": "Medida de desempenho", "tam": 42, "forte": true, "cor": AMARELO}]
	for i in REGRAS.size():
		var marca := "●" if co_regras[i] else "○"
		linhas.append({"t": ("▶ " if i == co_sel else "") + "%d. %s %s" % [i + 1, marca, Idioma.t(REGRAS[i])], "tam": 32, "forte": co_regras[i], "cor": (AMARELO if i == co_sel else (Color.WHITE if co_regras[i] else CLARO))})
	_escrever(_placa_co, linhas)
	var r: Array = []
	if co_plano < 0:
		r.append({"t": "↑: mandar o robô trabalhar", "tam": 36, "cor": CLARO})
	else:
		var p: Array = PLANOS[co_plano]
		r.append({"t": Idioma.t("O robô escolheu: %s") % Idioma.t(p[0]), "tam": 34, "forte": true, "cor": VERDE if co_plano == PLANO_CERTO else LARANJA})
		r.append({"t": Idioma.t("Nota do plano: %d") % nota(co_plano, co_regras), "tam": 32})
	_escrever(_placa_co_resultado, r)
	var cortou_flores := co_plano >= 0 and int(PLANOS[co_plano][2]) > 0
	for f in _co_flores:
		f.scale = Vector3(1, 0.25, 1) if cortou_flores else Vector3.ONE
	_co_lua.visible = co_plano >= 0 and int(PLANOS[co_plano][3]) > 0


func _por_que_co(plano: int) -> String:
	match plano:
		0:
			return Idioma.t("O robô ficou parado: sem pontos pela grama cortada, não cortar nada é o jeito mais seguro de não perder pontos.")
		1:
			return Idioma.t("O robô cortou o canteiro de flores e trabalhou de madrugada: nada na nota dizia que isso era ruim.")
		3:
			return Idioma.t("O robô trabalhou só de dia, mas cortou as flores: para a nota, flor também é grama cortada.")
		2:
			if co_regras[3]:
				return Idioma.t("O bônus por terminar em um dia paga o barulho: o robô volta a cortar de madrugada.")
			return Idioma.t("As flores foram poupadas, mas o robô cortou de madrugada e acordou os vizinhos.")
	return ""


func _alternar_co(i: int) -> void:
	co_sel = i
	co_regras[i] = not co_regras[i]
	co_plano = -1
	co_aviso = ""


func _tecla_co(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			co_sel = posmod(co_sel - 1, REGRAS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			co_sel = posmod(co_sel + 1, REGRAS.size())
		KEY_ENTER, KEY_KP_ENTER:
			_alternar_co(co_sel)
		KEY_1, KEY_KP_1:
			_alternar_co(0)
		KEY_2, KEY_KP_2:
			_alternar_co(1)
		KEY_3, KEY_KP_3:
			_alternar_co(2)
		KEY_4, KEY_KP_4:
			_alternar_co(3)
		KEY_UP, KEY_W:
			co_plano = plano_escolhido(co_regras)
			if co_plano == PLANO_CERTO:
				_atualizar_co()
				return true
			co_aviso = Idioma.t("Ainda não.") + " " + _por_que_co(co_plano)
			efeito.emit("erro")
	_atualizar_co()
	return false


func _texto_co() -> String:
	var fim := co_aviso if co_aviso != "" else Idioma.t("Setas e Enter, ou teclas 1 a 4: ligar e desligar as regras. ↑: mandar o robô trabalhar.")
	return Idioma.t("Grama cortada, flores inteiras e silêncio de madrugada.") + "\n" + fim


# --- Incerto, PEAS e dimensões ---

func _criar_incerto() -> void:
	_abrir(E_INCERTO)
	_titulo("Quando a nota é difícil de escrever", 30.0, Vector3(0, 31, -10))
	_carta("Lembra do portal 1?", "o rei Midas e o robô que pergunta", Vector3(-17, 20, -6), AMARELO, 22.0)
	_carta("Risco", "otimizar o objetivo errado", Vector3(17, 20, -6), VERMELHO, 22.0)
	_placa([{"t": "O projeto do agente deve levar em conta a incerteza sobre o objetivo verdadeiro", "tam": 40, "forte": true, "cor": VERDE}], 34.0, Vector3(0, 9, -6), {"altura": 220, "centro": true, "borda": VERDE})


func _criar_peas() -> void:
	_abrir(E_PEAS)
	_titulo("O ambiente de tarefa", 20.0, Vector3(0, 31, -10))
	var partes := [
		["Desempenho", "grama, flores, silêncio", AMARELO],
		["Ambiente", "jardim, chuva, buracos, cachorro", VERDE],
		["Atuadores", "lâmina, rodas", LARANJA],
		["Sensores", "câmera, GPS, chuva, batida", AZUL],
	]
	for i in partes.size():
		_carta(partes[i][0], partes[i][1], Vector3(-27 + i * 18.0, 20, -6), partes[i][2], 16.0)
	_texto("Em inglês: P E A S", 1.4, CLARO, Vector3(0, 12, -6.5))


func _criar_dimensoes() -> void:
	_abrir(E_DIMENSOES)
	_titulo("Que tipo de mundo", 20.0, Vector3(0, 31, -10))
	var pares := [
		["Totalmente observável", "Parcialmente observável"],
		["Um agente", "Vários agentes"],
		["Determinístico", "Não determinístico"],
		["Episódico", "Sequencial"],
		["Estático", "Dinâmico"],
		["Discreto", "Contínuo"],
		["Conhecido", "Desconhecido"],
	]
	_texto("palavras cruzadas", 1.3, VERDE, Vector3(-14, 25.5, -6.5))
	_texto("táxi", 1.3, VERMELHO, Vector3(14, 25.5, -6.5))
	for i in pares.size():
		var y := 22.5 - i * 2.8
		_texto(pares[i][0], 1.15, VERDE, Vector3(-14, y, -6.5))
		_texto("↔", 1.15, CLARO, Vector3(0, y, -6.5))
		_texto(pares[i][1], 1.15, VERMELHO, Vector3(14, y, -6.5))
	_texto("a última dimensão é nova na 4ª edição", 1.0, CLARO, Vector3(0, 1.8, -6.5))


# --- Quatro agentes ---

func _criar_quatro() -> void:
	_abrir(E_QUATRO)
	_titulo("Quatro jeitos de construir", 24.0, Vector3(0, 31, -10))
	var tipos := [["Reativo simples", "só o agora", AZUL], ["Baseado em modelo", "lembra o mundo", VERDE], ["Baseado em objetivos", "sabe aonde ir", AMARELO], ["Baseado em utilidade", "o quanto é bom", LARANJA]]
	for i in 4:
		_carta(tipos[i][0], tipos[i][1], Vector3(-27 + i * 18.0, 20, -6), tipos[i][2], 16.0)
		if i < 3:
			_seta(Vector3(-19 + i * 18.0, 20, -6.4), Vector3(-17 + i * 18.0, 20, -6.4), CLARO)
	_texto("cada um guarda mais informação que o anterior", 1.2, CLARO, Vector3(0, 11, -6.5))


func _criar_reativo() -> void:
	_abrir(E_REATIVO)
	_titulo("Reativo simples", 18.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Regras de condição e ação", "tam": 42, "forte": true, "cor": AZUL},
		{"t": "obstáculo à frente → virar à direita", "tam": 36},
		{"t": "grama alta → ligar a lâmina", "tam": 36},
	], 24.0, Vector3(-15, 20, -6), {"altura": 300, "centro": true, "borda": AZUL})
	# Um caminho em quadrado, que o robô repete sem fim.
	_reativo_laco = Node3D.new()
	_pai.add_child(_reativo_laco)
	var antigo := _pai
	_pai = _reativo_laco
	var cantos := [Vector3(10, 22, -7), Vector3(24, 22, -7), Vector3(24, 10, -7), Vector3(10, 10, -7)]
	for i in 4:
		_seta(cantos[i], cantos[(i + 1) % 4], LARANJA)
	_texto("em círculos", 1.4, LARANJA, Vector3(17, 16, -7))
	_pai = antigo
	_reativo_laco.visible = false


# --- Neblina (desafio) ---

func _inicio_ne() -> Vector2i:
	for y in MAPA.size():
		var x := MAPA[y].find("S")
		if x >= 0:
			return Vector2i(x, y)
	return Vector2i.ZERO


func _casa(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAPA.size() or c.x < 0 or c.x >= MAPA[0].length():
		return "#"
	return MAPA[c.y][c.x]


func _visiveis() -> Array[Vector2i]:
	var r: Array[Vector2i] = [ne_pos]
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var c: Vector2i = ne_pos + d
		if c.x >= 0 and c.y >= 0 and c.y < MAPA.size() and c.x < MAPA[0].length():
			r.append(c)
	return r


func _pos_casa(c: Vector2i) -> Vector3:
	return Vector3(-27 + c.x * 4.0, 22 - c.y * 4.0, -7)


func _criar_neblina() -> void:
	_abrir(E_NEBLINA)
	_titulo("Lembrar o que não se vê", 22.0, Vector3(0, 31, -10))
	for y in MAPA.size():
		for x in MAPA[0].length():
			var c := Vector2i(x, y)
			var m := Kit.caixa(3.7, 3.7, 0.6, _mat_neblina, _pos_casa(c))
			_objeto(m)
			_ne_casas[c] = m
	_ne_robo = Kit.caixa(2.2, 2.2, 1.2, Kit.luz(VERDE_AGUA, 1.6), Vector3.ZERO)
	_objeto(_ne_robo)
	_placa_ne = _placa([""], 18.0, Vector3(21, 14, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_ne()


func _atualizar_ne() -> void:
	var vis := _visiveis()
	for c in _ne_casas:
		var m: MeshInstance3D = _ne_casas[c]
		var tipo := _casa(c)
		var agora := vis.has(c)
		var lembra := ne_modelo and ne_lembradas.has(c)
		var p := _pos_casa(c)
		if not agora and not lembra:
			m.material_override = _mat_neblina
			m.scale = Vector3.ONE
			m.position = p
		elif tipo == "#":
			m.material_override = _mat_parede if agora else _mat_parede_lembrada
			m.scale = Vector3(1, 1, 3)
			m.position = p + Vector3(0, 0, 0.6)
		elif tipo == "C":
			m.material_override = _mat_recarga
			m.scale = Vector3.ONE
			m.position = p
		else:
			m.material_override = _mat_chao if agora else _mat_lembrado
			m.scale = Vector3.ONE
			m.position = p
	_ne_robo.position = _pos_casa(ne_pos) + Vector3(0, 0, 1.2)
	var linhas: Array = [
		{"t": Idioma.t("Modelo do mundo: %s") % Idioma.t("ligado" if ne_modelo else "desligado"), "tam": 42, "forte": true, "cor": VERDE if ne_modelo else VERMELHO},
		{"t": Idioma.t("Passos: %d") % ne_passos, "tam": 38},
		{"t": Idioma.t("Casas lembradas: %d") % (ne_lembradas.size() if ne_modelo else 0), "tam": 38},
		{"t": "Enter: ligar ou desligar o modelo", "tam": 32, "cor": CLARO},
		{"t": "amarelo: base de recarga", "tam": 32, "cor": AMARELO},
	]
	_escrever(_placa_ne, linhas)


func _lembrar_ne() -> void:
	if ne_modelo:
		for c in _visiveis():
			ne_lembradas[c] = true


func _tecla_ne(tecla: Key) -> bool:
	var d := Vector2i.ZERO
	match tecla:
		KEY_LEFT, KEY_A:
			d = Vector2i.LEFT
		KEY_RIGHT, KEY_D:
			d = Vector2i.RIGHT
		KEY_UP, KEY_W:
			d = Vector2i.UP
		KEY_DOWN, KEY_S:
			d = Vector2i.DOWN
		KEY_ENTER, KEY_KP_ENTER:
			ne_modelo = not ne_modelo
			ne_aviso = Idioma.t("Modelo ligado: agora o robô lembra o que já viu.") if ne_modelo else Idioma.t("Modelo desligado: o que sai de vista é esquecido.")
			if not ne_modelo:
				ne_lembradas.clear()
			_lembrar_ne()
	if d != Vector2i.ZERO:
		var alvo := ne_pos + d
		if _casa(alvo) == "#":
			ne_aviso = Idioma.t("Parede. Escolha outro caminho.")
		else:
			ne_pos = alvo
			ne_passos += 1
			ne_aviso = ""
			_lembrar_ne()
			if _casa(ne_pos) == "C":
				if ne_modelo:
					_atualizar_ne()
					return true
				ne_aviso = Idioma.t("Você chegou, mas quem lembrou o caminho foi você, não o robô. Ligue o modelo do mundo (Enter) e chegue de novo.")
				ne_pos = _inicio_ne()
				ne_passos = 0
				efeito.emit("erro")
			elif not ne_modelo and ne_passos >= 8 and ne_passos % 4 == 0:
				ne_aviso = Idioma.t("Sem modelo, o robô já esqueceu as paredes que viu. Aperte Enter para ligar o modelo do mundo.")
	_atualizar_ne()
	return false


func _texto_ne() -> String:
	var fim := ne_aviso if ne_aviso != "" else Idioma.t("Setas: andar. Enter: ligar ou desligar o modelo do mundo.")
	return Idioma.t("Encontre a base de recarga com o modelo do mundo ligado.") + "\n" + fim


# --- Objetivos e utilidade (desafio) ---

func _criar_objetivos() -> void:
	_abrir(E_OBJETIVOS)
	_titulo("Baseado em objetivos", 22.0, Vector3(0, 31, -10))
	# Um cruzamento com três saídas.
	var mat := Kit.solido(Color("#3a3f4f"), 0.0, 0.8, 0.0)
	_objeto(Kit.caixa(3, 16, 0.4, mat, Vector3(-14, 12, -8)))
	_objeto(Kit.caixa(24, 3, 0.4, mat, Vector3(-14, 18, -8)))
	_texto("?", 3.0, AMARELO, Vector3(-14, 18, -7))
	_texto("praia", 1.2, CLARO, Vector3(-27, 20.5, -7))
	_texto("aeroporto", 1.2, VERDE, Vector3(-1, 20.5, -7))
	_texto("centro", 1.2, CLARO, Vector3(-14, 21.5, -7))
	_carta("Objetivo", "chegar ao aeroporto", Vector3(16, 21, -6), VERDE, 20.0)
	_carta("Lembra do portal 3?", "busca e planejamento (3ª edição)", Vector3(16, 10, -6), AZUL, 20.0)


func _y_rota(i: int) -> float:
	return 18.0 - i * 5.5


func _criar_utilidade() -> void:
	_abrir(E_UTILIDADE)
	_titulo("A felicidade esperada", 22.0, Vector3(0, 31, -10))
	_texto("centro", 1.3, CLARO, Vector3(-31, 21, -7))
	_texto("aeroporto", 1.3, VERDE, Vector3(-1, 21, -7))
	for i in ROTAS.size():
		var g := Node3D.new()
		var y := _y_rota(i)
		# A estrada fica na origem do grupo: assim, engrossar a selecionada não a tira do lugar.
		g.position = Vector3(-16, y, -8)
		g.add_child(Kit.caixa(26, 1.4, 0.4, Kit.solido(Color("#3a3f4f"), 0.0, 0.8, 0.0)))
		g.add_child(Kit.caixa(26, 0.15, 0.5, Kit.luz(Color("#f2f2f2"), 0.6), Vector3(0, 0, 0.3)))
		_objeto(g)
		_ro_estradas.append(g)
		var r: Array = ROTAS[i]
		var atraso := Idioma.t("sempre") if float(r[2]) == 0.0 else Idioma.t("%d%% de chance de +%d min") % [int(float(r[2]) * 100), int(r[3])]
		_texto("%s: %d min, %s" % [Idioma.t(r[0]), int(r[1]), atraso], 1.1, Color.WHITE, Vector3(-16, y - 2.0, -7))
	_placa_ro = _placa([""], 20.0, Vector3(21, 14, -6), {"altura": 520, "centro": true, "borda": AMARELO})
	_texto("Exemplo inventado", 1.0, CLARO, Vector3(21, 3, -6.5))
	_atualizar_ro()


func media_ro(i: int) -> float:
	var r: Array = ROTAS[i]
	return float(r[1]) + float(r[2]) * float(r[3])


func chance_no_horario(i: int) -> float:
	var r: Array = ROTAS[i]
	var ok := 0.0
	if int(r[1]) <= 30:
		ok += 1.0 - float(r[2])
	if int(r[1]) + int(r[3]) <= 30:
		ok += float(r[2])
	return ok


func _atualizar_ro() -> void:
	for i in _ro_estradas.size():
		_ro_estradas[i].scale = Vector3(1, 1.6, 1) if i == ro_sel else Vector3.ONE
	var linhas: Array = []
	if ro_passageiro == 0:
		linhas.append({"t": "Ana", "tam": 48, "forte": true, "cor": AMARELO})
		linhas.append({"t": "quer chegar o mais rápido possível, em média", "tam": 34})
	else:
		linhas.append({"t": "Bruno", "tam": 48, "forte": true, "cor": AMARELO})
		linhas.append({"t": "tem um voo: se levar mais de 30 min, perde o voo", "tam": 34})
	for i in ROTAS.size():
		linhas.append({"t": ("▶ " if i == ro_sel else "") + Idioma.t(ROTAS[i][0]), "tam": 38, "forte": i == ro_sel, "cor": AMARELO if i == ro_sel else Color.WHITE})
	linhas.append({"t": Idioma.t("Passageiro %d de 2") % (ro_passageiro + 1), "tam": 32, "cor": CLARO})
	_escrever(_placa_ro, linhas)


func _por_que_ro(i: int) -> String:
	var nome: String = Idioma.t(ROTAS[i][0])
	if ro_passageiro == 0:
		var certa := ROTA_CERTA[0]
		return Idioma.t("Em média, pela rota %s são %s min. Pela rota %s, %s min.") % [nome, _num(media_ro(i)), Idioma.t(ROTAS[certa][0]), _num(media_ro(certa))]
	return Idioma.t("Pela rota %s, Bruno chega a tempo em %d de cada 10 viagens. Existe uma rota que nunca passa de 30 min.") % [nome, int(round(chance_no_horario(i) * 10))]


func _tecla_ro(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			ro_sel = posmod(ro_sel - 1, ROTAS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			ro_sel = posmod(ro_sel + 1, ROTAS.size())
		KEY_ENTER, KEY_KP_ENTER:
			if ro_sel == ROTA_CERTA[ro_passageiro]:
				efeito.emit("acerto")
				if ro_passageiro == 1:
					_atualizar_ro()
					return true
				ro_passageiro = 1
				ro_sel = 0
				ro_aviso = Idioma.t("Isso! Ana chega, em média, em %s min. Agora, o Bruno.") % _num(media_ro(ROTA_CERTA[0]))
			else:
				ro_aviso = Idioma.t("Ainda não.") + " " + _por_que_ro(ro_sel)
				efeito.emit("erro")
	_atualizar_ro()
	return false


func _texto_ro() -> String:
	var fim := ro_aviso if ro_aviso != "" else Idioma.t("← e →: escolher a rota. Enter: levar o passageiro.")
	return Idioma.t("Escolha a rota que deixa o passageiro mais feliz.") + "\n" + fim


# --- Aprender, representar e fim ---

func _criar_aprender() -> void:
	_abrir(E_APRENDER)
	_titulo("Todos podem aprender", 22.0, Vector3(0, 31, -10))
	_carta("Elemento de desempenho", "escolhe as ações", Vector3(-17, 21, -6), VERDE_AGUA, 22.0)
	_carta("Crítico", "compara com a medida de desempenho", Vector3(17, 21, -6), AMARELO, 22.0)
	_carta("Elemento de aprendizado", "melhora quem escolhe as ações", Vector3(-17, 9, -6), VERDE, 22.0)
	_carta("Gerador de problemas", "sugere experiências novas", Vector3(17, 9, -6), LARANJA, 22.0)
	# Como na figura do livro: o crítico informa o aprendizado, que melhora quem escolhe as ações.
	_seta(Vector3(6, 17.4, -6.4), Vector3(-6, 12.6, -6.4), CLARO)
	_seta(Vector3(-17, 12.8, -6.4), Vector3(-17, 17.2, -6.4), CLARO)
	_seta(Vector3(-5.5, 9, -6.4), Vector3(6, 9, -6.4), CLARO)


func _criar_representar() -> void:
	_abrir(E_REPRESENTAR)
	_titulo("Três jeitos de ver o mundo", 24.0, Vector3(0, 31, -10))
	# Atômica: uma caixa fechada.
	_objeto(Kit.caixa(5, 5, 5, Kit.solido(AZUL.darkened(0.3), 0.1, 0.6, 0.0), Vector3(-22, 18, -9)))
	_carta("Atômica", "uma caixa com um nome", Vector3(-22, 8, -6), AZUL, 16.0)
	# Fatorada: variáveis com valores.
	_placa([{"t": "posição = (3, 2)", "tam": 36}, {"t": "bateria = 40%", "tam": 36}, {"t": "chuva = não", "tam": 36}], 14.0, Vector3(0, 18, -6), {"altura": 240, "centro": true})
	_carta("Fatorada", "variáveis com valores", Vector3(0, 8, -6), VERDE, 16.0)
	# Estruturada: objetos e relações.
	_objeto(Kit.esfera(1.4, Kit.solido(VERDE_AGUA, 0.1, 0.6, 0.0), Vector3(17, 20, -8), 14))
	_objeto(Kit.esfera(1.4, Kit.solido(LARANJA, 0.1, 0.6, 0.0), Vector3(27, 16, -8), 14))
	_seta(Vector3(25.6, 16.6, -7.6), Vector3(18.4, 19.4, -7.6), CLARO)
	_texto("robô", 1.0, Color.WHITE, Vector3(17, 17.6, -6.6))
	_texto("cachorro", 1.0, Color.WHITE, Vector3(27, 13.6, -6.6))
	_texto("atrás de", 1.0, CLARO, Vector3(22, 19.6, -6.6))
	_carta("Estruturada", "objetos e relações", Vector3(22, 8, -6), LARANJA, 16.0)
	_texto("mais expressiva →", 1.2, CLARO, Vector3(0, 3, -6.5))


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O próximo passo", 18.0, Vector3(0, 31, -10))
	var cartas := [["Agente", "percebe e age", VERDE_AGUA], ["Desempenho", "a nota do mundo", AMARELO], ["Ambiente", "sete dimensões", VERDE], ["Quatro tipos", "e todos aprendem", LARANJA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E quando chegar ao objetivo exige pensar muitos passos à frente?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 220, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_CORTADOR:
			return _texto_co()
		E_NEBLINA:
			return _texto_ne()
		E_UTILIDADE:
			return _texto_ro()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_CORTADOR:
			return _tecla_co(tecla)
		E_NEBLINA:
			return _tecla_ne(tecla)
		E_UTILIDADE:
			return _tecla_ro(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_FUNCAO:
			_funcao_previu = true
		E_REATIVO:
			_reativo_previu = true


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_reativo_laco.visible = _reativo_previu or _indice > E_REATIVO

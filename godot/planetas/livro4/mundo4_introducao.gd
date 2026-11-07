class_name Mundo4Introducao
extends MundoEstacoes
## Planeta da 4ª edição, portal 1: você é um robô recém-ligado, e o objetivo que recebeu pode estar errado.
## Fontes no arquivo livro4-01-introducao.fontes.md. Os números da entrega são inventados.

const VERDE_AGUA := Color("#7fd1c7")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const VERMELHO := Color("#ff5a4d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#3c4258")
const OURO := Color("#e8b84a")

const E_PERGUNTA := 0
const E_CAMINHOS := 1
const E_PADRAO := 2
const E_PENSAR := 3
const E_MIDAS := 4
const E_XADREZ := 5
const E_DUVIDA := 6
const E_DESLIGAR := 7
const E_FUNDAMENTOS := 8
const E_CICLOS := 9
const E_LINHA := 10
const E_VIRADA := 11
const E_HOJE := 12
const E_RISCOS := 13
const E_FIM := 14

## Entrega (exemplo inventado): minutos de estrada depois de pensar t minutos na rota.
const MAX_PENSAR := 10

## Sala: nome, chance de ser lixo (%), ação certa (0 jogar fora, 1 guardar, 2 perguntar),
## resposta do dono e destino depois da pergunta (0 lixo, 1 mesa).
const OBJETOS: Array = [
	["Papel de bala", 98, 0, "", 0],
	["Chaves de casa", 1, 1, "", 1],
	["Desenho amassado", 50, 2, "É da minha filha! Guarde, por favor.", 1],
	["Casca de banana", 97, 0, "", 0],
	["Folha com números", 45, 2, "Pode jogar fora, é rascunho velho.", 0],
]
const ACOES: Array[String] = ["Jogar fora", "Guardar na mesa", "Perguntar ao dono"]

## Linha do tempo: ano e texto de cada ficha, na ordem certa.
const FICHAS: Array = [
	[1943, "Primeiro neurônio artificial"],
	[1950, "Turing propõe o jogo da imitação"],
	[1956, "Encontro de Dartmouth: nasce a área"],
	[1973, "Relatório Lighthill corta verbas"],
	[1986, "Retropropagação treina redes"],
	[1997, "Deep Blue vence Kasparov"],
	[2012, "AlexNet: aprendizado profundo"],
	[2022, "ChatGPT é lançado"],
]
const ORDEM_INICIAL: Array[int] = [5, 1, 6, 0, 4, 7, 2, 3]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var robo := Node3D.new()
		robo.add_child(Kit.caixa(1.6, 1.8, 1.2, Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4), Vector3(0, -0.2, 0)))
		robo.add_child(Kit.caixa(1.2, 0.9, 1.0, Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4), Vector3(0, 1.3, 0)))
		robo.add_child(Kit.caixa(0.8, 0.22, 0.1, Kit.luz(Mundo4Introducao.VERDE_AGUA, 2.0), Vector3(0, 1.35, 0.52)))
		robo.add_child(Kit.cilindro(0.05, 0.05, 0.6, Kit.solido(CLARO_ROBO), Vector3(0, 2.05, 0), 6))
		robo.add_child(Kit.esfera(0.14, Kit.luz(Mundo4Introducao.VERMELHO, 1.8), Vector3(0, 2.4, 0), 8))
		formas["robo"] = robo
		var moeda := Node3D.new()
		var disco := Kit.cilindro(1.1, 1.1, 0.25, Kit.solido(Mundo4Introducao.OURO, 0.35, 0.25, 0.9), Vector3.ZERO, 28)
		disco.rotation.x = PI / 2
		moeda.add_child(disco)
		formas["moeda"] = moeda
		var ficha := Node3D.new()
		ficha.add_child(Kit.caixa(1.6, 2.2, 0.12, Kit.solido(Color("#f4ecd8"), 0.1, 0.7, 0.0)))
		ficha.add_child(Kit.caixa(1.2, 0.14, 0.14, Kit.luz(Mundo4Introducao.VERDE_AGUA, 1.4), Vector3(0, 0.6, 0.08)))
		ficha.add_child(Kit.caixa(1.2, 0.1, 0.14, Kit.luz(Color("#8a8f9e"), 0.6), Vector3(0, 0.1, 0.08)))
		ficha.add_child(Kit.caixa(1.0, 0.1, 0.14, Kit.luz(Color("#8a8f9e"), 0.6), Vector3(0, -0.3, 0.08)))
		formas["ficha"] = ficha
		for f in formas.values():
			f.visible = false
			add_child(f)

	const CLARO_ROBO := Color("#9aa3b8")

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

# Pensar.
var pe_t := 0
var pe_tentados := {}
var pe_aviso := ""
var _pe_barras := {}
var _pe_cursor: MeshInstance3D
var _placa_pe: Placa

# Dúvida.
var du_estado: Array[int] = [-1, -1, -1, -1, -1]
var du_sel := 0
var du_acao := 0
var du_aviso := ""
var _du_objetos: Array[Node3D] = []
var _du_rotulos: Array[Label3D] = []
var _placa_du: Placa

# Linha do tempo.
var li_ordem: Array[int] = []
var li_cursor := 0
var li_segurando := false
var li_revelados := {}
var li_aviso := ""
var _li_fichas: Array[Placa] = []
var _li_invernos: Node3D
var _li_marca: MeshInstance3D
var li_alvo := -1
var _li_alvo_marca: Node3D
var _mat_marca := Kit.luz(AMARELO, 1.6)
var _mat_marca_mao := Kit.luz(VERDE, 1.6)

# Previsões.
var _caminhos_previu := false
var _midas_previu := false
var _desligar_previu := false
var _caminho_certo: Placa
var _midas_botoes: Node3D
var _desligar_resposta: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(VERDE_AGUA, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.2, 0.4, 0.38))
	add_child(chao)

	var vias: Array = []
	for i in 15:
		vias.append({"p": Vector3(-462 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 46, 44, 44, 44, 46, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, VERDE_AGUA)
	jogador = Jogador.new()
	li_ordem.assign(ORDEM_INICIAL)

	_criar_pergunta()
	_criar_caminhos()
	_criar_padrao()
	_criar_pensar()
	_criar_midas()
	_criar_xadrez()
	_criar_duvida()
	_criar_desligar()
	_criar_fundamentos()
	_criar_ciclos()
	_criar_linha()
	_criar_virada()
	_criar_hoje()
	_criar_riscos()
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


## Um robozinho de enfeite, para as cenas.
func _robozinho(pos: Vector3, cor_olho: Color, escala := 1.0) -> Node3D:
	var g := Node3D.new()
	var corpo := Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4)
	g.add_child(Kit.caixa(1.6, 1.8, 1.2, corpo, Vector3(0, 0.9, 0)))
	g.add_child(Kit.caixa(1.2, 0.9, 1.0, corpo, Vector3(0, 2.4, 0)))
	g.add_child(Kit.caixa(0.8, 0.22, 0.1, Kit.luz(cor_olho, 2.0), Vector3(0, 2.45, 0.52)))
	g.scale = Vector3.ONE * escala
	g.position = pos
	_objeto(g)
	return g


# --- Pergunta, caminhos e modelo padrão ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("A mesma pergunta, outro livro", 28.0, Vector3(0, 31, -10))
	var salas := [["Pensar como um humano", VIOLETA], ["Agir como um humano", AZUL], ["Pensar racionalmente", AMARELO], ["Agir racionalmente", VERDE]]
	for i in 4:
		_placa([{"t": salas[i][0], "tam": 38, "forte": true, "cor": salas[i][1]}], 13.0, Vector3(-27 + (i % 2) * 14.0, 21 - int(i / 2.0) * 7.0, -6), {"altura": 150, "centro": true, "borda": salas[i][1]})
	_texto("Lembra das quatro salas da 3ª edição?", 1.1, CLARO, Vector3(-20, 8.4, -6.5))
	_placa([{"t": "E se a máquina fizer exatamente o que pedimos, e isso não for o que queríamos?", "tam": 40, "forte": true, "cor": VERMELHO}], 26.0, Vector3(16, 17, -6), {"altura": 300, "centro": true, "borda": VERMELHO})


func _criar_caminhos() -> void:
	_abrir(E_CAMINHOS)
	_titulo("Duas perguntas, quatro caminhos", 28.0, Vector3(0, 31, -10))
	_texto("imitar humanos", 1.3, CLARO, Vector3(-9, 25.5, -6.5))
	_texto("buscar o melhor (racional)", 1.3, CLARO, Vector3(9, 25.5, -6.5))
	_texto("raciocínio", 1.3, CLARO, Vector3(-23, 20, -6.5))
	_texto("comportamento", 1.3, CLARO, Vector3(-23, 12, -6.5))
	var celulas := [["Pensar como um humano", VIOLETA, Vector2(-9, 20)], ["Pensar racionalmente", AMARELO, Vector2(9, 20)], ["Agir como um humano", AZUL, Vector2(-9, 12)], ["Agir racionalmente", VERDE, Vector2(9, 12)]]
	for c in celulas:
		var p := _placa([{"t": c[0], "tam": 40, "forte": true, "cor": c[1]}], 16.0, Vector3(c[2].x, c[2].y, -6), {"altura": 190, "centro": true, "borda": c[1]})
		if c[0] == "Agir racionalmente":
			_caminho_certo = p
	_placa([{"t": "Aplicativo de mapas", "tam": 40, "forte": true, "cor": AMARELO}, {"t": "a rota mais rápida", "tam": 36}], 14.0, Vector3(27, 16, -6), {"altura": 220, "centro": true})


func _criar_padrao() -> void:
	_abrir(E_PADRAO)
	_titulo("O modelo padrão", 18.0, Vector3(0, 31, -10))
	_carta("Objetivo", "definido por nós", Vector3(-24, 21, -6), AMARELO, 14.0)
	_carta("Agente", "escolhe", Vector3(-4, 21, -6), VERDE_AGUA, 14.0)
	_carta("Ação", "melhor resultado esperado", Vector3(16, 21, -6), VERDE, 14.0)
	_seta(Vector3(-16.6, 21, -6.4), Vector3(-11.6, 21, -6.4), CLARO)
	_seta(Vector3(3.4, 21, -6.4), Vector3(8.4, 21, -6.4), CLARO)
	_carta("Controle", "diminuir o custo", Vector3(-22, 11, -6), AZUL, 14.0)
	_carta("Estatística", "diminuir a perda", Vector3(-6, 11, -6), VIOLETA, 14.0)
	_carta("Economia", "aumentar a utilidade", Vector3(10, 11, -6), LARANJA, 14.0)
	_placa([{"t": "Lembra do portal 13 da 3ª edição?", "tam": 38, "forte": true, "cor": AZUL}, {"t": "a ação de maior utilidade esperada", "tam": 34}], 16.0, Vector3(28, 11, -6), {"altura": 240, "centro": true, "borda": AZUL})


# --- Pensar (desafio) ---

func estrada(t: int) -> float:
	return 10.0 + 20.0 * exp(-t / 2.0)


func total_pe(t: int) -> float:
	return t + estrada(t)


func _melhor_total() -> float:
	var m := INF
	for t in MAX_PENSAR + 1:
		m = minf(m, total_pe(t))
	return m


func _criar_pensar() -> void:
	_abrir(E_PENSAR)
	_titulo("Pensar custa tempo", 20.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(36, 0.15, 0.15, Kit.luz(CLARO, 0.8), Vector3(-15, 4, -8)))
	for t in MAX_PENSAR + 1:
		var x := -31.0 + t * 3.2
		_texto(str(t), 1.0, CLARO, Vector3(x, 2.8, -7.5))
		var g := Node3D.new()
		var pensar := Kit.caixa(2.2, 1, 0.6, Kit.solido(AMARELO.darkened(0.25), 0.12, 0.6, 0.0), Vector3.ZERO)
		var est := Kit.caixa(2.2, 1, 0.6, Kit.solido(AZUL.darkened(0.35), 0.12, 0.6, 0.0), Vector3.ZERO)
		g.add_child(pensar)
		g.add_child(est)
		var h1 := t * 0.6
		var h2 := estrada(t) * 0.6
		pensar.scale = Vector3(1, maxf(0.01, h1), 1)
		pensar.position = Vector3(x, 4.1 + h1 / 2.0, -8)
		est.scale = Vector3(1, h2, 1)
		est.position = Vector3(x, 4.1 + h1 + h2 / 2.0, -8)
		var r := Kit.rotulo(_num(total_pe(t)), 1.0, Color.WHITE)
		r.pixel_size = 0.9 / 96.0
		r.position = Vector3(x, 5.0 + h1 + h2, -7.5)
		g.add_child(r)
		g.visible = false
		_objeto(g)
		_pe_barras[t] = g
	_texto("minutos pensando", 1.1, CLARO, Vector3(-15, 1.4, -7.5))
	_pe_cursor = Kit.caixa(2.6, 0.3, 0.8, Kit.luz(VERDE, 2.0), Vector3(-31, 3.6, -7.6))
	_objeto(_pe_cursor)
	_placa_pe = _placa([""], 20.0, Vector3(23, 14, -6), {"altura": 500, "centro": true, "borda": AMARELO})
	_texto("Exemplo inventado", 1.0, CLARO, Vector3(23, 3, -7))
	_atualizar_pe()


func _atualizar_pe() -> void:
	_pe_cursor.position.x = -31.0 + pe_t * 3.2
	for t in _pe_barras:
		_pe_barras[t].visible = pe_tentados.has(t)
	var linhas: Array = [
		{"t": Idioma.t("Pensar: %d min") % pe_t, "tam": 46, "forte": true, "cor": AMARELO},
	]
	if pe_tentados.has(pe_t):
		linhas.append({"t": Idioma.t("Estrada: %s min") % _num(estrada(pe_t)), "tam": 40, "cor": AZUL})
		linhas.append({"t": Idioma.t("Cliente espera: %s min") % _num(total_pe(pe_t)), "tam": 42, "forte": true})
	else:
		linhas.append({"t": "Enter: sair para entregar", "tam": 38, "cor": CLARO})
	linhas.append({"t": Idioma.t("Tentativas: %d") % pe_tentados.size(), "tam": 36, "cor": CLARO})
	linhas.append({"t": "amarelo: pensando", "tam": 32, "cor": AMARELO})
	linhas.append({"t": "azul: na estrada", "tam": 32, "cor": AZUL})
	_escrever(_placa_pe, linhas)


func _tecla_pe(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			pe_t = maxi(0, pe_t - 1)
			pe_aviso = ""
		KEY_RIGHT, KEY_D:
			pe_t = mini(MAX_PENSAR, pe_t + 1)
			pe_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			pe_tentados[pe_t] = true
			var total := total_pe(pe_t)
			if total <= _melhor_total() + 0.15:
				_atualizar_pe()
				return true
			if pe_t < 4:
				pe_aviso = Idioma.t("Pensou pouco: com %d min pensando, a rota levou %s min de estrada. O cliente esperou %s min. Pensar mais um pouco encurta bem a rota.") % [pe_t, _num(estrada(pe_t)), _num(total)]
			else:
				pe_aviso = Idioma.t("Pensou demais: o último minuto pensando economizou só %s min de estrada. O cliente esperou %s min.") % [_num(estrada(pe_t - 1) - estrada(pe_t)), _num(total)]
			efeito.emit("erro")
	_atualizar_pe()
	return false


func _texto_pe() -> String:
	var fim := pe_aviso if pe_aviso != "" else Idioma.t("← e →: minutos pensando. Enter: sair para entregar.")
	return Idioma.t("Faça o pedido chegar o quanto antes.") + "\n" + fim


# --- Midas e xadrez ---

func _criar_midas() -> void:
	_abrir(E_MIDAS)
	_titulo("O desejo do rei Midas", 22.0, Vector3(0, 31, -10))
	var ouro := Kit.solido(OURO, 0.35, 0.25, 0.9)
	_objeto(Kit.caixa(9, 0.6, 5, Kit.solido(Color("#6b4a2e"), 0.0, 0.7, 0.0), Vector3(-18, 8, -8)))
	_objeto(Kit.capsula(1.2, 4.4, ouro, Vector3(-21, 9.6, -8))).rotation.z = PI / 2
	_objeto(Kit.cilindro(0.9, 0.5, 2.6, ouro, Vector3(-15, 9.6, -8), 20))
	_objeto(Kit.cilindro(0.15, 0.15, 1.6, ouro, Vector3(-15, 11.6, -8), 8))
	_texto("o pão e o vinho viraram ouro", 1.1, OURO, Vector3(-18, 5.6, -6.5))
	_placa([{"t": "Alinhamento de valores", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "o objetivo da máquina precisa ser o que nós realmente queremos", "tam": 36}], 24.0, Vector3(12, 21, -6), {"altura": 280, "centro": true, "borda": AMARELO})
	_midas_botoes = Node3D.new()
	_pai.add_child(_midas_botoes)
	var antigo := _pai
	_pai = _midas_botoes
	_carta("Desfazer", "voltar atrás", Vector3(4, 9, -6), VERDE, 12.0)
	_carta("Pausar", "parar para pensar", Vector3(20, 9, -6), AZUL, 12.0)
	_pai = antigo


func _criar_xadrez() -> void:
	_abrir(E_XADREZ)
	_titulo("A máquina que não pode perder", 26.0, Vector3(0, 31, -10))
	for i in 8:
		for k in 8:
			var cor := Color("#e8dcc0") if (i + k) % 2 == 0 else Color("#5a4632")
			_objeto(Kit.caixa(1.6, 0.3, 1.6, Kit.solido(cor, 0.0, 0.6, 0.0), Vector3(-30 + i * 1.6, 5, -14 + k * 1.6)))
	_robozinho(Vector3(-24.4, 5.2, -15.5), VERMELHO, 1.6)
	_placa([{"t": "Objetivo: vencer", "tam": 46, "forte": true, "cor": VERMELHO}], 16.0, Vector3(-24, 21, -6), {"altura": 140, "centro": true, "borda": VERMELHO})
	_carta("Tomar mais computadores", "nada no objetivo proíbe", Vector3(-2, 22, -6), LARANJA, 18.0)
	_carta("Atrapalhar o adversário", "nada no objetivo proíbe", Vector3(-2, 14, -6), LARANJA, 18.0)
	_carta("Não ser desligada", "desligada, não vence", Vector3(-2, 6, -6), VERMELHO, 18.0)
	_placa([{"t": "\"Não dá para buscar o café se você estiver morto.\"", "tam": 40, "forte": true}, {"t": "Stuart Russell", "tam": 36, "cor": CLARO}], 18.0, Vector3(22, 14, -6), {"altura": 300, "centro": true, "borda": CLARO})


# --- Dúvida (desafio) ---

func _criar_duvida() -> void:
	_abrir(E_DUVIDA)
	_titulo("Na dúvida, pergunte", 20.0, Vector3(0, 31, -10))
	# Lixeira à esquerda, mesa à direita, objetos no meio.
	_objeto(Kit.cilindro(1.8, 1.4, 3.6, Kit.solido(Color("#4a5368"), 0.0, 0.6, 0.3), Vector3(-30, 6.8, -8), 20))
	_texto("lixeira", 1.0, CLARO, Vector3(-30, 4, -6.5))
	_objeto(Kit.caixa(8, 0.5, 4, Kit.solido(Color("#6b4a2e"), 0.0, 0.7, 0.0), Vector3(-2, 9, -8)))
	_objeto(Kit.caixa(0.4, 4, 0.4, Kit.solido(Color("#6b4a2e")), Vector3(-5.6, 7, -8)))
	_objeto(Kit.caixa(0.4, 4, 0.4, Kit.solido(Color("#6b4a2e")), Vector3(1.6, 7, -8)))
	_texto("mesa", 1.0, CLARO, Vector3(-2, 4, -6.5))
	# O dono, ao fundo.
	_objeto(Kit.capsula(1.0, 4.2, Kit.solido(Color("#8a6ad0"), 0.1, 0.6, 0.0), Vector3(8, 8.2, -10)))
	_objeto(Kit.esfera(0.9, Kit.solido(Color("#e0b48c"), 0.0, 0.6, 0.0), Vector3(8, 11.4, -10), 16))
	_texto("dono", 1.0, CLARO, Vector3(8, 4, -6.5))
	var cores := [Color("#ff6fae"), Color("#c8ccd6"), Color("#f4ecd8"), Color("#f2d24e"), Color("#f4f4f4")]
	for i in OBJETOS.size():
		var g := Node3D.new()
		var forma: MeshInstance3D
		match i:
			1:
				forma = Kit.anel(0.6, 0.15, Kit.solido(cores[i], 0.2, 0.2, 0.9))
				forma.rotation.x = PI / 2
			3:
				forma = Kit.capsula(0.35, 2.2, Kit.solido(cores[i], 0.1, 0.6, 0.0))
				forma.rotation.z = PI / 2.6
			_:
				forma = Kit.caixa(1.6, 1.2, 0.15, Kit.solido(cores[i], 0.1, 0.7, 0.0))
				forma.rotation.z = 0.25 * (i - 2)
		g.add_child(forma)
		_objeto(g)
		_du_objetos.append(g)
		var r := _texto("", 0.95, Color.WHITE, Vector3.ZERO)
		_du_rotulos.append(r)
	_placa_du = _placa([""], 18.0, Vector3(25, 14, -6), {"altura": 600, "centro": true, "borda": AMARELO})
	_atualizar_du()


func _pos_objeto(i: int) -> Vector3:
	match du_estado[i]:
		0:
			return Vector3(-30 + (i % 2) * 0.6, 9.2 + i * 0.25, -8)
		1:
			return Vector3(-4.6 + i * 1.3, 9.8, -8)
	return Vector3(-26 + i * 7.0, 14.5 + (i % 2) * 5.0, -6.8)


func _atualizar_du() -> void:
	for i in OBJETOS.size():
		var p := _pos_objeto(i)
		_du_objetos[i].position = p
		_du_objetos[i].scale = Vector3.ONE * (1.35 if i == du_sel and du_estado[i] < 0 else 1.0)
		_du_rotulos[i].visible = du_estado[i] < 0
		_du_rotulos[i].position = p + Vector3(0, 2.0, 0.4)
		_du_rotulos[i].text = "%s\n%s" % [Idioma.t(OBJETOS[i][0]), Idioma.t("lixo? %d%%") % OBJETOS[i][1]]
		_du_rotulos[i].modulate = AMARELO if i == du_sel else Color.WHITE
	var linhas: Array = []
	if du_estado[du_sel] < 0:
		linhas.append({"t": Idioma.t(OBJETOS[du_sel][0]), "tam": 46, "forte": true, "cor": AMARELO})
		linhas.append({"t": Idioma.t("Chance de ser lixo: %d%%") % OBJETOS[du_sel][1], "tam": 38})
		for k in ACOES.size():
			linhas.append({"t": ("▶ " if k == du_acao else "") + "%d. %s" % [k + 1, Idioma.t(ACOES[k])], "tam": 38, "forte": k == du_acao, "cor": AMARELO if k == du_acao else Color.WHITE})
	else:
		linhas.append({"t": "Resolvido", "tam": 44, "forte": true, "cor": VERDE})
	var feitos := du_estado.filter(func(x): return x >= 0).size()
	linhas.append({"t": Idioma.t("Arrumados: %d de %d") % [feitos, OBJETOS.size()], "tam": 38, "forte": true, "cor": VERDE})
	_escrever(_placa_du, linhas)


func _erro_du(i: int, acao: int) -> String:
	var chance: int = OBJETOS[i][1]
	var certa: int = OBJETOS[i][2]
	if certa == 2:
		if acao == 0:
			return Idioma.t("Ainda não. Você tinha só %d%% de certeza de que era lixo. Se fosse importante, não teria volta. Na dúvida, pergunte.") % chance
		return Idioma.t("Ainda não. Guardar também é um palpite: com %d%%, você não sabe o que o dono quer. Pergunte.") % chance
	if acao == 2:
		var certeza := chance if certa == 0 else 100 - chance
		return Idioma.t("Ainda não. Você tinha %d%% de certeza. Perguntar sobre tudo cansa o dono: com certeza alta, é só agir.") % certeza
	if certa == 0:
		return Idioma.t("Ainda não. Com %d%% de chance de ser lixo, guardar isso na mesa só bagunça a mesa.") % chance
	return Idioma.t("Ainda não. Só %d%% de chance de ser lixo: jogar fora as chaves seria um desastre.") % chance


func _fazer_du(acao: int) -> bool:
	var i := du_sel
	if du_estado[i] >= 0:
		return false
	if acao != OBJETOS[i][2]:
		du_aviso = _erro_du(i, acao)
		efeito.emit("erro")
		return false
	if acao == 2:
		du_estado[i] = OBJETOS[i][4]
		du_aviso = Idioma.t("O dono responde: \"%s\"") % Idioma.t(OBJETOS[i][3])
	else:
		du_estado[i] = acao
		du_aviso = ""
	efeito.emit("acerto")
	if not du_estado.has(-1):
		return true
	# Vai para o próximo objeto que falta.
	for k in OBJETOS.size():
		var j := (i + 1 + k) % OBJETOS.size()
		if du_estado[j] < 0:
			du_sel = j
			break
	du_acao = 0
	return false


func _tecla_du(tecla: Key) -> bool:
	var resolveu := false
	match tecla:
		KEY_LEFT, KEY_A:
			du_sel = posmod(du_sel - 1, OBJETOS.size())
			du_acao = 0
		KEY_RIGHT, KEY_D:
			du_sel = posmod(du_sel + 1, OBJETOS.size())
			du_acao = 0
		KEY_UP, KEY_W:
			du_acao = posmod(du_acao - 1, ACOES.size())
		KEY_DOWN, KEY_S:
			du_acao = posmod(du_acao + 1, ACOES.size())
		KEY_ENTER, KEY_KP_ENTER:
			resolveu = _fazer_du(du_acao)
		KEY_1, KEY_KP_1:
			resolveu = _fazer_du(0)
		KEY_2, KEY_KP_2:
			resolveu = _fazer_du(1)
		KEY_3, KEY_KP_3:
			resolveu = _fazer_du(2)
	_atualizar_du()
	return resolveu


func _texto_du() -> String:
	var fim := du_aviso if du_aviso != "" else Idioma.t("← e →: escolher o objeto. ↑ e ↓: escolher a ação. Enter: fazer. Ou teclas 1, 2 e 3.")
	return Idioma.t("Arrume a sala sem jogar fora o que importa.") + "\n" + fim


# --- Desligar e fundamentos ---

func _criar_desligar() -> void:
	_abrir(E_DESLIGAR)
	_titulo("O botão de desligar", 20.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(5, 5, 1.2, Kit.solido(ESCURO, 0.0, 0.6, 0.3), Vector3(0, 14, -9)))
	_objeto(Kit.cilindro(1.6, 1.6, 0.8, Kit.luz(VERMELHO, 1.6), Vector3(0, 14, -8.2), 24)).rotation.x = PI / 2
	_texto("desligar", 1.2, Color.WHITE, Vector3(0, 10.4, -7.5))
	_robozinho(Vector3(-22, 4, -8), VERMELHO, 1.6)
	_placa([{"t": "Certeza total", "tam": 44, "forte": true, "cor": VERMELHO}, {"t": "\"meu objetivo está certo\"", "tam": 36}], 16.0, Vector3(-22, 21, -6), {"altura": 220, "centro": true, "borda": VERMELHO})
	_robozinho(Vector3(22, 4, -8), VERDE_AGUA, 1.6)
	_placa([{"t": "Em dúvida", "tam": 44, "forte": true, "cor": VERDE_AGUA}, {"t": "\"talvez eu esteja errado\"", "tam": 36}], 16.0, Vector3(22, 21, -6), {"altura": 220, "centro": true, "borda": VERDE_AGUA})
	_desligar_resposta = Node3D.new()
	_pai.add_child(_desligar_resposta)
	var antigo := _pai
	_pai = _desligar_resposta
	_texto("tenta impedir", 1.5, VERMELHO, Vector3(-22, 14, -6))
	_texto("deixa desligar", 1.5, VERDE, Vector3(22, 14, -6))
	_pai = antigo
	_texto("Capítulos 16, 18 e 22", 1.1, CLARO, Vector3(0, 4, -6.5))


func _criar_fundamentos() -> void:
	_abrir(E_FUNDAMENTOS)
	_titulo("De onde vieram as ideias", 24.0, Vector3(0, 31, -10))
	var areas := [
		["Filosofia", "a mente como máquina", VIOLETA], ["Matemática", "lógica, probabilidade, algoritmo", AZUL],
		["Economia", "a maior utilidade esperada", LARANJA], ["Neurociência", "como o cérebro funciona", VERMELHO],
		["Psicologia", "processar informação", VERDE], ["Computação", "as máquinas", AMARELO],
		["Controle", "agir com o retorno do ambiente", VERDE_AGUA], ["Linguística", "a linguagem no modelo", CLARO],
	]
	for i in areas.size():
		_carta(areas[i][0], areas[i][1], Vector3(-27 + (i % 4) * 18.0, 21 - int(i / 4.0) * 10.0, -6), areas[i][2], 16.0)


# --- Ciclos e linha do tempo (desafio) ---

func _criar_ciclos() -> void:
	_abrir(E_CICLOS)
	_titulo("Euforia e inverno", 20.0, Vector3(0, 31, -10))
	# Curva do entusiasmo: sobe, cai, sobe, cai, sobe.
	var alturas := [3.0, 9.0, 15.0, 6.0, 13.0, 5.0, 9.0, 13.0, 18.0, 21.0]
	var pts := PackedVector3Array()
	for i in alturas.size():
		pts.append(Vector3(-30 + i * 5.0, 4 + alturas[i], -8))
	_objeto(Kit.tubo(pts, 0.25, Kit.luz(AMARELO, 1.6)))
	_texto("inverno", 1.3, AZUL, Vector3(-15, 7.5, -7))
	_texto("inverno", 1.3, AZUL, Vector3(-5, 6.5, -7))
	_texto("entusiasmo e dinheiro", 1.0, CLARO, Vector3(-30, 25, -7))
	_placa([{"t": "Herbert Simon, 1957", "tam": 40, "forte": true, "cor": AMARELO}, {"t": "\"já existem máquinas que pensam, aprendem e criam\"", "tam": 36}], 18.0, Vector3(25, 14, -6), {"altura": 300, "centro": true, "borda": AMARELO})


func _criar_linha() -> void:
	_abrir(E_LINHA)
	_titulo("Monte a linha do tempo", 22.0, Vector3(0, 31, -10))
	for k in FICHAS.size():
		var p := _placa([""], 7.4, Vector3.ZERO, {"altura": 330, "centro": true, "borda": CLARO})
		_li_fichas.append(p)
	_li_invernos = Node3D.new()
	_pai.add_child(_li_invernos)
	var antigo := _pai
	_pai = _li_invernos
	_texto("inverno", 1.3, AZUL, Vector3(_x_ficha(3) + 4.1, 5.5, -6))
	_texto("inverno", 1.3, AZUL, Vector3(_x_ficha(4) + 4.1, 5.5, -6))
	_pai = antigo
	_li_invernos.visible = false
	_li_marca = Kit.caixa(6.4, 0.4, 0.4, Kit.luz(AMARELO, 1.6), Vector3(0, 8.6, -6))
	_objeto(_li_marca)
	# Mostra onde vai a ficha que está fora do lugar.
	_li_alvo_marca = Node3D.new()
	_pai.add_child(_li_alvo_marca)
	_pai = _li_alvo_marca
	_texto("vai aqui ↓", 1.3, VERDE, Vector3(0, 19.6, -6))
	_objeto(Kit.caixa(6.4, 0.4, 0.4, Kit.luz(VERDE, 1.6), Vector3(0, 18.2, -6)))
	_pai = antigo
	_li_alvo_marca.visible = false
	_texto("mais antiga", 1.1, CLARO, Vector3(_x_ficha(0), 22, -6.5))
	_texto("mais nova", 1.1, CLARO, Vector3(_x_ficha(7), 22, -6.5))
	_atualizar_li()


func _x_ficha(pos: int) -> float:
	return -28.7 + pos * 8.2


func linha_certa() -> bool:
	for i in li_ordem.size():
		if li_ordem[i] != i:
			return false
	return true


func _atualizar_li() -> void:
	for pos in li_ordem.size():
		var c: int = li_ordem[pos]
		var p := _li_fichas[c]
		var no_cursor := pos == li_cursor
		p.position = Vector3(_x_ficha(pos), 13.0 + (2.5 if no_cursor and li_segurando else 0.0), -6)
		var ano := str(FICHAS[c][0]) if li_revelados.has(c) else "????"
		var cor := AMARELO if no_cursor else Color.WHITE
		if li_revelados.has(c):
			cor = VERDE if c == pos else LARANJA
		_escrever(p, [{"t": ano, "tam": 46, "forte": true, "cor": cor}, {"t": FICHAS[c][1], "tam": 30, "cor": Color.WHITE}])
		p.modulate = Color(1.4, 1.4, 1.0) if no_cursor else Color.WHITE
	_li_marca.position = Vector3(_x_ficha(li_cursor), 8.6 + (2.5 if li_segurando else 0.0), -6)
	_li_marca.material_override = _mat_marca_mao if li_segurando else _mat_marca
	_li_marca.visible = not linha_certa() or not li_revelados.has(7)
	_li_alvo_marca.visible = li_alvo >= 0
	if li_alvo >= 0:
		_li_alvo_marca.position = Vector3(_x_ficha(li_alvo), 0, 0)


func _tecla_li(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			if li_cursor > 0:
				if li_segurando:
					var tmp := li_ordem[li_cursor]
					li_ordem[li_cursor] = li_ordem[li_cursor - 1]
					li_ordem[li_cursor - 1] = tmp
				li_cursor -= 1
		KEY_RIGHT, KEY_D:
			if li_cursor < li_ordem.size() - 1:
				if li_segurando:
					var tmp := li_ordem[li_cursor]
					li_ordem[li_cursor] = li_ordem[li_cursor + 1]
					li_ordem[li_cursor + 1] = tmp
				li_cursor += 1
		KEY_ENTER, KEY_KP_ENTER:
			li_segurando = not li_segurando
			if li_segurando:
				li_aviso = Idioma.t("Ficha na mão: leve com ← ou → e solte com Enter.")
			elif li_alvo >= 0 and li_ordem[li_alvo] == li_alvo:
				li_aviso = Idioma.t("Isso! \"%s\" está no lugar certo. Aperte ↑ para conferir o resto.") % Idioma.t(FICHAS[li_alvo][1])
				li_alvo = -1
				_revelar_certas()
				efeito.emit("acerto")
			elif li_alvo >= 0:
				li_aviso = Idioma.t("Ainda não: a ficha \"%s\" vai onde está escrito \"vai aqui\".") % Idioma.t(FICHAS[li_alvo][1])
			else:
				li_aviso = ""
		KEY_UP, KEY_W:
			li_segurando = false
			_revelar_certas()
			for pos in li_ordem.size():
				if li_ordem[pos] != pos:
					# A ficha que vai nesta posição está mais à direita: o cursor pula para ela.
					li_revelados[pos] = true
					li_alvo = pos
					li_cursor = li_ordem.find(pos)
					li_aviso = Idioma.t("Ainda não. \"%s\" é de %d e vai onde está escrito \"vai aqui\". O cursor já está nela: Enter pega, ← leva, Enter solta.") % [Idioma.t(FICHAS[pos][1]), FICHAS[pos][0]]
					efeito.emit("erro")
					_atualizar_li()
					return false
			_li_invernos.visible = true
			_atualizar_li()
			return true
	_atualizar_li()
	return false


## Mostra o ano das fichas que já estão certas, a partir da mais antiga.
func _revelar_certas() -> void:
	for pos in li_ordem.size():
		if li_ordem[pos] != pos:
			return
		li_revelados[pos] = true


func _texto_li() -> String:
	var fim := li_aviso if li_aviso != "" else Idioma.t("← e →: andar pelas fichas. Enter: pegar ou soltar. Com a ficha na mão, ← e → a levam junto. ↑: conferir.")
	var mao := Idioma.t("Ficha na mão.") + " " if li_segurando else ""
	return Idioma.t("Da mais antiga para a mais nova.") + " " + mao + "\n" + fim


# --- Virada, hoje, riscos e fim ---

func _criar_virada() -> void:
	_abrir(E_VIRADA)
	_titulo("Das regras aos dados", 20.0, Vector3(0, 31, -10))
	_carta("Lógica", "verdadeiro ou falso", Vector3(-20, 21, -6), VIOLETA, 16.0)
	_carta("Probabilidade", "graus de crença", Vector3(14, 21, -6), AZUL, 16.0)
	_seta(Vector3(-11, 21, -6.4), Vector3(5, 21, -6.4), CLARO)
	_carta("Regras à mão", "uma por uma", Vector3(-20, 11, -6), LARANJA, 16.0)
	_carta("Aprender com dados", "aprendizado de máquina", Vector3(14, 11, -6), VERDE, 16.0)
	_seta(Vector3(-11, 11, -6.4), Vector3(5, 11, -6.4), CLARO)
	_titulo("Lembra dos portais 7 e 13 da 3ª edição?", 30.0, Vector3(0, 4, -7), CLARO)


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_carta("2022: ChatGPT", "grandes modelos de linguagem", Vector3(-22, 21, -6), VERDE_AGUA, 20.0)
	_carta("Nobel de Física, 2024", "Hopfield e Hinton: redes neurais", Vector3(0, 21, -6), AZUL, 20.0)
	_carta("Nobel de Química, 2024", "Hassabis e Jumper: AlphaFold", Vector3(22, 21, -6), VERDE, 20.0)
	_placa([{"t": "Lembra do chatbot, no planeta da IA?", "tam": 40, "forte": true, "cor": AMARELO}, {"t": "você foi a mensagem", "tam": 36}], 26.0, Vector3(0, 9, -6), {"altura": 220, "centro": true, "borda": AMARELO})


func _criar_riscos() -> void:
	_abrir(E_RISCOS)
	_titulo("Riscos e benefícios", 20.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Benefícios", "tam": 46, "forte": true, "cor": VERDE},
		{"t": "diagnósticos melhores", "tam": 36}, {"t": "ciência mais rápida", "tam": 36}, {"t": "menos trabalho pesado", "tam": 36},
	], 16.0, Vector3(-24, 17, -6), {"altura": 400, "centro": true, "borda": VERDE})
	_placa([
		{"t": "Riscos", "tam": 46, "forte": true, "cor": VERMELHO},
		{"t": "armas autônomas", "tam": 34}, {"t": "vigilância em massa", "tam": 34}, {"t": "decisões enviesadas", "tam": 34},
		{"t": "mudanças no emprego", "tam": 34}, {"t": "falhas em sistemas críticos", "tam": 34}, {"t": "ataques digitais", "tam": 34},
	], 18.0, Vector3(-3, 17, -6), {"altura": 560, "centro": true, "borda": VERMELHO})
	_carta("A longo prazo", "controlar sistemas mais inteligentes que nós", Vector3(20, 21, -6), LARANJA, 18.0)
	_carta("Lei europeia de IA, 2024", "regras conforme o risco de cada uso", Vector3(20, 11, -6), AZUL, 18.0)


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("A pergunta seguinte", 20.0, Vector3(0, 31, -10))
	var cartas := [["Modelo padrão", "o melhor para o objetivo", VERDE], ["Racionalidade limitada", "pensar o suficiente", AMARELO], ["Alinhamento", "o objetivo certo", OURO], ["Desligável", "a máquina em dúvida", VERDE_AGUA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "O que é um agente, e em que tipo de mundo ele vive?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_PENSAR:
			return _texto_pe()
		E_DUVIDA:
			return _texto_du()
		E_LINHA:
			return _texto_li()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_PENSAR:
			return _tecla_pe(tecla)
		E_DUVIDA:
			return _tecla_du(tecla)
		E_LINHA:
			return _tecla_li(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_CAMINHOS:
			_caminhos_previu = true
		E_MIDAS:
			_midas_previu = true
		E_DESLIGAR:
			_desligar_previu = true


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_midas_botoes.visible = _midas_previu or _indice > E_MIDAS
	_desligar_resposta.visible = _desligar_previu or _indice > E_DESLIGAR
	var brilho := _caminhos_previu or _indice > E_CAMINHOS
	_caminho_certo.scale = Vector3.ONE * (1.0 + 0.07 * (0.5 + 0.5 * sin(t * 3.0))) if brilho else Vector3.ONE

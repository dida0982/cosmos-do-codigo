class_name MundoPrimeiraOrdem
extends MundoEstacoes
## Planeta do livro, portal 8: você é um objeto que ganha nome, relações e regras para todos.
## As contas, as simulações e as simplificações estão no arquivo .fontes.md da jornada.

const OURO := Color("#d8a76a")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const VERMELHO := Color("#ff5a4d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#3c4258")

const E_OBJETOS := 0
const E_LINGUAGENS := 1
const E_PENSAMENTO := 2
const E_COMPROMISSOS := 3
const E_MODELO := 4
const E_SIMBOLOS := 5
const E_PARA_TODO := 6
const E_EXISTE := 7
const E_IGUALDADE := 8
const E_PERGUNTAR := 9
const E_FAMILIA := 10
const E_NUMEROS := 11
const E_CAVERNA := 12
const E_ENGENHARIA := 13
const E_CIRCUITO := 14
const E_DEPURAR := 15
const E_HOJE := 16
const E_FIM := 17

## Os cinco objetos do exemplo do livro, na ordem em que a regra os visita.
const OBJETOS: Array[String] = ["Ricardo", "João", "Perna de Ricardo", "Perna de João", "Coroa"]
const REI: Array[bool] = [false, true, false, false, false]
const PESSOA: Array[bool] = [true, true, false, false, false]
const POS_OBJETOS: Array[Vector3] = [Vector3(-26, 13, -8), Vector3(-12, 13, -8), Vector3(-26, 4.5, -8), Vector3(-12, 4.5, -8), Vector3(-12, 22.5, -8)]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var objeto := Node3D.new()
		objeto.add_child(Kit.caixa(1.6, 1.6, 1.6, Kit.solido(MundoPrimeiraOrdem.CLARO, 0.3, 0.4, 0.2)))
		formas["objeto"] = objeto
		var relacao := Node3D.new()
		relacao.add_child(Kit.esfera(0.7, Kit.luz(MundoPrimeiraOrdem.AZUL, 1.6), Vector3(-1.0, 0, 0), 12))
		relacao.add_child(Kit.esfera(0.7, Kit.luz(MundoPrimeiraOrdem.VIOLETA, 1.6), Vector3(1.0, 0, 0), 12))
		relacao.add_child(Kit.caixa(1.4, 0.15, 0.15, Kit.luz(Color.WHITE, 1.2)))
		formas["relacao"] = relacao
		var regra := Node3D.new()
		regra.add_child(Kit.caixa(2.6, 1.6, 0.3, Kit.luz(MundoPrimeiraOrdem.AMARELO, 1.5)))
		var simbolo := Kit.rotulo("∀", 1.2, Color("#1a1d29"))
		simbolo.position = Vector3(0, 0, 0.3)
		regra.add_child(simbolo)
		formas["regra"] = regra
		var sinal := Node3D.new()
		sinal.add_child(Kit.esfera(0.9, Kit.luz(MundoPrimeiraOrdem.VERDE, 1.9)))
		sinal.add_child(Kit.anel(1.4, 0.08, Kit.luz(Color.WHITE, 1.2), Vector3.ZERO, 32))
		formas["sinal"] = sinal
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
		f.rotation.y = sin(t * 0.9) * 0.5


var _indice := 0
var _jornada: Node
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Para todo.
var pt_fase := 0
var pt_obj := 0
var pt_aviso := ""
var _pt_marcas: Array[Label3D] = []
var _pt_seletor: MeshInstance3D
var _pt_placa: Placa

# Pensamento.
var _placa_carros: Placa

# Caverna.
var _cav_regras: Array[Node3D] = []

# Circuito.
var entradas: Array[int] = [0, 0, 0]
var ci_sel := 0
var ci_aviso := ""
var achadas: Array[String] = []
var _fios := {}
var _ci_entradas: Array[Label3D] = []
var _ci_saidas: Array[Label3D] = []
var _ci_seletor: MeshInstance3D
var _placa_achadas: Placa


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 18:
		vias.append({"p": Vector3(-560 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 44, 46, 44, 44, 44, 44, 44, 46, 44, 44, 46, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_objetos()
	_criar_linguagens()
	_criar_pensamento()
	_criar_compromissos()
	_criar_modelo(E_MODELO)
	_criar_simbolos()
	_criar_para_todo()
	_criar_existe()
	_criar_igualdade()
	_criar_perguntar()
	_criar_familia()
	_criar_numeros()
	_criar_caverna()
	_criar_engenharia()
	_criar_circuito()
	_criar_depurar()
	_criar_hoje()
	_criar_fim()
	_pai = self
	add_child(jogador)


func _revelavel(no: Node3D, estacao: int, inicio: float) -> void:
	_revelar.append({"no": no, "estacao": estacao, "inicio": inicio})
	no.visible = false


func _cilindro_entre(a: Vector3, b: Vector3, raio: float, material: Material) -> MeshInstance3D:
	var v := b - a
	var m := Kit.cilindro(raio, raio, v.length(), material, (a + b) / 2.0, 8)
	m.basis = Basis(Quaternion(Vector3.UP, v.normalized()))
	return m


func _texto(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


# --- Objetos do exemplo do livro ---

func _pessoa(cor: Color, com_coroa: bool) -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.cilindro(1.0, 1.5, 3.4, Kit.solido(cor, 0.35, 0.5, 0.1), Vector3(0, -0.6, 0), 16))
	g.add_child(Kit.esfera(1.1, Kit.solido(Color("#e8c9a8"), 0.2, 0.6, 0), Vector3(0, 1.9, 0), 14))
	if com_coroa:
		g.add_child(_coroa(0.8, Vector3(0, 3.1, 0)))
	return g


func _coroa(escala: float, pos: Vector3) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	g.scale = Vector3.ONE * escala
	g.add_child(Kit.cilindro(1.0, 1.0, 0.7, Kit.luz(AMARELO, 1.5), Vector3.ZERO, 16))
	for i in 5:
		var a := i * TAU / 5.0
		g.add_child(Kit.esfera(0.25, Kit.luz(AMARELO, 1.8), Vector3(cos(a), 0.6, sin(a)) * Vector3(1, 1, 1), 8))
	return g


func _perna() -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.caixa(0.8, 3.4, 0.8, Kit.solido(Color("#e8c9a8"), 0.2, 0.6, 0), Vector3(0, 0.4, 0)))
	g.add_child(Kit.caixa(1.6, 0.6, 1.0, Kit.solido(Color("#5a3a28"), 0.1), Vector3(0.4, -1.5, 0)))
	return g


func _cena_objetos(com_nomes := true) -> void:
	var nos: Array[Node3D] = [_pessoa(AZUL, false), _pessoa(VIOLETA, false), _perna(), _perna(), _coroa(1.6, Vector3.ZERO)]
	for i in 5:
		nos[i].position = POS_OBJETOS[i]
		_objeto(nos[i])
		if com_nomes:
			_texto(OBJETOS[i], 1.2, CLARO, POS_OBJETOS[i] + Vector3(0, -3.0, 1.0))
	# Irmãos.
	_objeto(_cilindro_entre(POS_OBJETOS[0] + Vector3(2, 0.5, 0), POS_OBJETOS[1] + Vector3(-2, 0.5, 0), 0.12, Kit.luz(AZUL, 1.2)))
	_texto("irmãos", 1.0, AZUL, (POS_OBJETOS[0] + POS_OBJETOS[1]) / 2.0 + Vector3(0, 1.4, 0.5))
	# Coroa na cabeça de João.
	_objeto(_cilindro_entre(POS_OBJETOS[4] + Vector3(0, -1.2, 0), POS_OBJETOS[1] + Vector3(0, 3.2, 0), 0.12, Kit.luz(AMARELO, 1.2)))
	_texto("na cabeça", 1.0, AMARELO, POS_OBJETOS[4] + Vector3(4.5, -2.6, 0.5))
	# Função perna esquerda.
	for k in 2:
		_objeto(_cilindro_entre(POS_OBJETOS[k] + Vector3(0, -2.4, 0), POS_OBJETOS[k + 2] + Vector3(0, 2.4, 0), 0.1, Kit.luz(VERDE, 1.0)))
	_texto("perna esquerda", 1.0, VERDE, (POS_OBJETOS[0] + POS_OBJETOS[2]) / 2.0 + Vector3(-5.5, 0, 0.5))


# --- Para toda sala ---

func _criar_objetos() -> void:
	_abrir(E_OBJETOS)
	_titulo("Para toda sala", 18.0, Vector3(0, 31, -10))
	_placa([{"t": "Portal 7", "tam": 46, "cor": CLARO}, {"t": "\"Há poço em [2,2]\"", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "Um bloco fechado", "tam": 44}], 22.0, Vector3(-22, 17, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	var pos := [Vector3(10, 21, -8), Vector3(24, 21, -8), Vector3(17, 11, -8)]
	var nomes := ["Sala [2,2]", "Sala [2,1]", "Poço"]
	for i in 3:
		_objeto(Kit.esfera(1.6, Kit.luz([AZUL, AZUL, VIOLETA][i], 1.4), pos[i], 14))
		_texto(nomes[i], 1.3, Color.WHITE, pos[i] + Vector3(0, 2.6, 0.5))
	_objeto(_cilindro_entre(pos[0], pos[1], 0.12, Kit.luz(CLARO, 1.0)))
	_texto("vizinha de", 1.1, CLARO, (pos[0] + pos[1]) / 2.0 + Vector3(0, 1.0, 0.5))
	_objeto(_cilindro_entre(pos[0], pos[2], 0.12, Kit.luz(CLARO, 1.0)))
	_texto("tem", 1.1, CLARO, (pos[0] + pos[2]) / 2.0 + Vector3(-1.6, 0, 0.5))
	_titulo("Agora: objetos e relações", 19.0, Vector3(17, 5.5, -7), VERDE)


# --- Por que não português? ---

func _criar_linguagens() -> void:
	_abrir(E_LINGUAGENS)
	_titulo("Por que não português?", 24.0, Vector3(0, 31, -10))
	_placa([{"t": "\"Olhe!\"", "tam": 66, "forte": true, "cor": AMARELO}, {"t": "Olhar o quê? Depende do contexto.", "tam": 44}], 21.0, Vector3(-24, 21, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_placa([{"t": "\"Bomba\"", "tam": 66, "forte": true, "cor": LARANJA}, {"t": "Explosivo, doce ou aparelho de puxar água?", "tam": 44}], 21.0, Vector3(-24, 9, -6), {"altura": 260, "centro": true, "borda": LARANJA})
	_placa([{"t": "Da lógica", "tam": 56, "forte": true, "cor": AZUL}, {"t": "Significado preciso, montado a partir das partes", "tam": 44}], 21.0, Vector3(22, 21, -6), {"altura": 260, "centro": true, "borda": AZUL})
	_placa([{"t": "Da língua natural", "tam": 56, "forte": true, "cor": VERDE}, {"t": "Objetos e relações", "tam": 44}], 21.0, Vector3(22, 9, -6), {"altura": 230, "centro": true, "borda": VERDE})


# --- A língua muda o pensamento? ---

func _criar_pensamento() -> void:
	_abrir(E_PENSAMENTO)
	_titulo("A língua muda o pensamento?", 28.0, Vector3(0, 31, -10))
	var centro := Vector3(-22, 15, -8)
	_objeto(Kit.anel(6.0, 0.2, Kit.luz(CLARO, 1.0), centro, 48))
	for d in [["N", Vector3(0, 7.5, 0)], ["S", Vector3(0, -7.5, 0)], ["L", Vector3(7.5, 0, 0)], ["O", Vector3(-7.5, 0, 0)]]:
		_texto(d[0], 2.2, AMARELO, centro + d[1] + Vector3(0, 0, 0.5))
	_titulo("Guugu yimithirr: norte, sul, leste e oeste no lugar de esquerda e direita", 44.0, Vector3(-6, 4.5, -7), CLARO)
	for i in 2:
		var carro := Kit.caixa(5, 2, 2.4, Kit.solido([AZUL, LARANJA][i], 0.3), Vector3(12 + i * 7.0, 15, -8))
		_objeto(carro)
	_placa_carros = _placa([{"t": "Mesmo filme. Uma palavra diferente na pergunta.", "tam": 44, "cor": CLARO}], 22.0, Vector3(20, 23, -6), {"altura": 200, "centro": true})


# --- Compromissos ---

func _criar_compromissos() -> void:
	_abrir(E_COMPROMISSOS)
	_titulo("O que existe no mundo", 22.0, Vector3(0, 31, -10))
	var itens := [
		["Proposicional", "Fatos", "Verdadeiro, falso ou desconhecido", CLARO],
		["Primeira ordem", "Objetos, relações e funções", "Verdadeiro, falso ou desconhecido", VERDE],
		["Probabilidade", "Fatos", "Grau de crença, de 0 a 1", AZUL],
		["Difusa", "Fatos com grau de verdade", "Intervalo de valores", VIOLETA],
	]
	for i in itens.size():
		var x := -30 + (i % 2) * 34.0
		var y := 22.0 if i < 2 else 9.5
		_placa([{"t": itens[i][0], "tam": 56, "forte": true, "cor": itens[i][3]}, {"t": "Existe: " + itens[i][1], "tam": 44}, {"t": "O agente sabe: " + itens[i][2], "tam": 40, "cor": CLARO}], 27.0, Vector3(x + 13, y, -6), {"altura": 300, "centro": true, "borda": itens[i][3]})


# --- Um mundo com cinco objetos ---

func _criar_modelo(estacao: int) -> void:
	_abrir(estacao)
	_titulo("Um mundo com cinco objetos", 26.0, Vector3(0, 31, -10))
	_cena_objetos()
	_placa([{"t": "Exemplo do livro", "tam": 42, "cor": CLARO}, {"t": "Ricardo Coração de Leão, rei de 1189 a 1199", "tam": 42}, {"t": "João, rei de 1199 a 1216", "tam": 42, "forte": true, "cor": VIOLETA}, {"t": "O livro diz 1215: João reinou até morrer, em 1216", "tam": 38, "cor": LARANJA}], 24.0, Vector3(20, 17, -6), {"altura": 420, "centro": true, "borda": AMARELO})


# --- Nomes, relações e funções ---

func _criar_simbolos() -> void:
	_abrir(E_SIMBOLOS)
	_titulo("Nomes, relações e funções", 26.0, Vector3(0, 31, -10))
	_cena_objetos(false)
	for k in 2:
		_texto(["Ricardo", "João"][k], 2.0, AMARELO, POS_OBJETOS[k] + Vector3(-5.5 if k == 0 else 5.5, 4.5, 1.0))
		_objeto(_cilindro_entre(POS_OBJETOS[k] + Vector3(-3.6 if k == 0 else 3.6, 3.9, 1.0), POS_OBJETOS[k] + Vector3(-1.2 if k == 0 else 1.2, 2.2, 1.0), 0.12, Kit.luz(AMARELO, 1.4)))
	_placa([{"t": "Constantes: Ricardo, João", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "Predicado: Irmão, NaCabeça, Rei", "tam": 44, "forte": true, "cor": AZUL}, {"t": "Função: PernaEsquerda", "tam": 44, "forte": true, "cor": VERDE}], 24.0, Vector3(20, 22, -6), {"altura": 300, "centro": true})
	_placa([{"t": "Mundos com até 6 objetos", "tam": 44, "forte": true, "cor": LARANJA}, {"t": "Livro: mais de 100 bilhões", "tam": 42}, {"t": "Pela definição do livro: mais de 2 trilhões", "tam": 42, "forte": true}], 24.0, Vector3(20, 10, -6), {"altura": 300, "centro": true, "borda": LARANJA})


# --- Para todo ---

func _criar_para_todo() -> void:
	_abrir(E_PARA_TODO)
	_titulo("Para todo", 14.0, Vector3(0, 31, -10))
	_cena_objetos()
	for i in 5:
		_pt_marcas.append(_texto("", 1.6, VERDE, POS_OBJETOS[i] + Vector3(0, 4.6 if i < 2 else 2.8, 1.2)))
	_pt_seletor = Kit.anel(3.6, 0.2, Kit.luz(AMARELO, 2.0))
	_objeto(_pt_seletor)
	_pt_placa = _placa([""], 25.0, Vector3(20, 17, -6), {"altura": 420, "centro": true, "borda": AMARELO})
	_atualizar_para_todo()


static func formula(fase: int) -> String:
	return "∀x Rei(x) ⇒ Pessoa(x)" if fase == 0 else "∀x Rei(x) ∧ Pessoa(x)"


static func vale(fase: int, i: int) -> bool:
	if fase == 0:
		return not REI[i] or PESSOA[i]
	return REI[i] and PESSOA[i]


func _atualizar_para_todo() -> void:
	if pt_obj < 5:
		_pt_seletor.position = POS_OBJETOS[pt_obj] + Vector3(0, 0.5, 1.5)
		_pt_seletor.visible = true
	else:
		_pt_seletor.visible = false
	var linhas: Array = [
		{"t": "Versão %d de 2" % (pt_fase + 1), "tam": 42, "cor": CLARO},
		{"t": formula(mini(pt_fase, 1)), "tam": 62, "forte": true, "cor": AMARELO},
	]
	if pt_obj < 5:
		linhas.append({"t": "Agora: %s" % OBJETOS[pt_obj], "tam": 48, "forte": true})
		linhas.append({"t": "É rei? %s. É pessoa? %s." % ["Sim" if REI[pt_obj] else "Não", "Sim" if PESSOA[pt_obj] else "Não"], "tam": 42, "cor": CLARO})
	_pt_placa.escrever(linhas)


func _tecla_para_todo(tecla: Key) -> bool:
	var resposta := -1
	match tecla:
		KEY_UP, KEY_W:
			resposta = 1
		KEY_DOWN, KEY_S:
			resposta = 0
		_:
			return false
	var certo := vale(pt_fase, pt_obj)
	if (resposta == 1) != certo:
		var o: String = OBJETOS[pt_obj]
		if pt_fase == 0:
			if not REI[pt_obj]:
				pt_aviso = "%s não é rei. Com o implica, se a primeira parte é falsa, a regra vale ali." % o
			else:
				pt_aviso = "%s é rei e é pessoa: a regra vale ali." % o
		else:
			if REI[pt_obj]:
				pt_aviso = "%s é rei e é pessoa: com o e, as duas partes são verdadeiras." % o
			else:
				pt_aviso = "%s não é rei, então \"é rei e é pessoa\" é falso ali." % o
		efeito.emit("erro")
		return false
	pt_aviso = ""
	_pt_marcas[pt_obj].text = "vale" if certo else "não vale"
	_pt_marcas[pt_obj].modulate = VERDE if certo else VERMELHO
	efeito.emit("acerto")
	pt_obj += 1
	if pt_obj == 5:
		if pt_fase == 0:
			pt_fase = 1
			pt_obj = 0
			pt_aviso = "Vale para todos: a regra é verdadeira neste mundo. Agora, a versão com o e."
			for m in _pt_marcas:
				m.text = ""
		else:
			pt_fase = 2
			_atualizar_para_todo()
			return true
	_atualizar_para_todo()
	return false


func _texto_para_todo() -> String:
	var fim := pt_aviso if pt_aviso != "" else "↑: a regra vale neste objeto. ↓: não vale."
	return "%s\n%s" % [formula(mini(pt_fase, 1)), fim]


# --- Existe ---

func _criar_existe() -> void:
	_abrir(E_EXISTE)
	_titulo("Existe", 10.0, Vector3(0, 31, -10))
	for lado in 2:
		var base := Vector3(-24 + lado * 34.0, 15, -8)
		var pos: Array[Vector3] = []
		for i in 4:
			var a := i * TAU / 4.0 + PI / 4.0
			pos.append(base + Vector3(cos(a), sin(a), 0) * 7.0)
			_objeto(Kit.esfera(1.3, Kit.luz([AZUL, VIOLETA, VERDE, LARANJA][i], 1.4), pos[i], 12))
		for i in 4:
			var alvo: Vector3 = pos[(i + 1) % 4] if lado == 0 else pos[0]
			if lado == 1 and i == 0:
				continue
			_objeto(_cilindro_entre(pos[i], pos[i].lerp(alvo, 0.85), 0.12, Kit.luz(VERMELHO, 1.2)))
			_objeto(Kit.esfera(0.4, Kit.luz(VERMELHO, 1.8), pos[i].lerp(alvo, 0.85), 8))
		_titulo(["Todo mundo ama alguém", "Existe alguém que todo mundo ama"][lado], [17.0, 24.0][lado], base + Vector3(0, -10.5, 1), CLARO)
	_placa([{"t": "∀ combina com ⇒", "tam": 50, "forte": true, "cor": AMARELO}, {"t": "∃ combina com ∧", "tam": 50, "forte": true, "cor": VERDE}], 15.0, Vector3(-4, 24, -6), {"altura": 220, "centro": true})


# --- Quantos irmãos? ---

func _criar_igualdade() -> void:
	_abrir(E_IGUALDADE)
	_titulo("Quantos irmãos?", 18.0, Vector3(0, 31, -10))
	var joao := _pessoa(VIOLETA, true)
	joao.position = Vector3(-18, 13, -8)
	_objeto(joao)
	_placa([{"t": "x", "tam": 560, "forte": true, "cor": AMARELO}], 5.0, Vector3(-24, 21, -6), {"altura": 900, "centro": true, "borda": AMARELO})
	_placa([{"t": "y", "tam": 560, "forte": true, "cor": AMARELO}], 5.0, Vector3(-12, 21, -6), {"altura": 900, "centro": true, "borda": AMARELO})
	_titulo("x e y podem ser o mesmo João", 20.0, Vector3(-18, 5, -7), LARANJA)
	_placa([{"t": "Falta dizer: x ≠ y", "tam": 56, "forte": true, "cor": VERDE}], 22.0, Vector3(20, 22, -6), {"altura": 150, "centro": true, "borda": VERDE})
	_placa([{"t": "Convenção dos bancos de dados", "tam": 44, "forte": true, "cor": AZUL}, {"t": "Cada nome é um objeto diferente", "tam": 40}, {"t": "O que não está escrito é falso", "tam": 40}, {"t": "2 nomes, 1 relação: 16 mundos", "tam": 44, "forte": true}], 22.0, Vector3(20, 10, -6), {"altura": 360, "centro": true, "borda": AZUL})


# --- Perguntar quem ---

func _criar_perguntar() -> void:
	_abrir(E_PERGUNTAR)
	_titulo("Perguntar quem", 18.0, Vector3(0, 31, -10))
	_placa([{"t": "Informar", "tam": 52, "forte": true, "cor": AZUL}, {"t": "João é rei", "tam": 44}, {"t": "Ricardo é pessoa", "tam": 44}, {"t": "Todo rei é pessoa", "tam": 44}], 20.0, Vector3(-24, 17, -6), {"altura": 380, "centro": true, "borda": AZUL})
	_placa([{"t": "Existe alguma pessoa?", "tam": 48, "forte": true, "cor": CLARO}, {"t": "Sim.", "tam": 56, "forte": true, "cor": LARANJA}, {"t": "Útil como \"sim\" para \"você sabe que horas são?\"", "tam": 38, "cor": CLARO}], 22.0, Vector3(2, 21, -6), {"altura": 300, "centro": true})
	_placa([{"t": "Quem é pessoa?", "tam": 48, "forte": true, "cor": CLARO}, {"t": "x = João", "tam": 56, "forte": true, "cor": VERDE}, {"t": "x = Ricardo", "tam": 56, "forte": true, "cor": VERDE}], 20.0, Vector3(26, 21, -6), {"altura": 300, "centro": true, "borda": VERDE})
	_titulo("A resposta com valores se chama substituição", 30.0, Vector3(12, 9, -7), CLARO)


# --- Família ---

func _criar_familia() -> void:
	_abrir(E_FAMILIA)
	_titulo("Definições em cadeia", 22.0, Vector3(0, 31, -10))
	var pos := {"Rosa": Vector3(-18, 24, -8), "Paulo": Vector3(-26, 15, -8), "Lia": Vector3(-10, 15, -8), "Ana": Vector3(-15, 6, -8), "Bia": Vector3(-5, 6, -8)}
	for par in [["Rosa", "Paulo"], ["Rosa", "Lia"], ["Lia", "Ana"], ["Lia", "Bia"]]:
		_objeto(_cilindro_entre(pos[par[0]], pos[par[1]], 0.12, Kit.luz(CLARO, 0.9)))
	for n in pos:
		_objeto(Kit.esfera(1.4, Kit.luz(VIOLETA, 1.3), pos[n], 12))
		_texto(n, 1.4, Color.WHITE, pos[n] + Vector3(0, 2.3, 0.5))
	var avo := _objeto(_cilindro_entre(pos["Rosa"] + Vector3(1.5, 0, 0.5), pos["Ana"] + Vector3(0.5, 1.5, 0.5), 0.14, Kit.luz(VERDE, 1.4)))
	_revelavel(avo, E_FAMILIA, 3.0)
	_titulo("Família inventada", 12.0, Vector3(-15, 2.4, -7), CLARO)
	_placa([{"t": "Axioma", "tam": 48, "forte": true, "cor": AMARELO}, {"t": "Avó: mãe do pai ou da mãe", "tam": 42}, {"t": "Rosa é avó de Ana", "tam": 44, "forte": true, "cor": VERDE}], 23.0, Vector3(20, 21, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_placa([{"t": "Teorema", "tam": 48, "forte": true, "cor": AZUL}, {"t": "Se Ana é irmã de Bia, Bia é irmã de Ana", "tam": 42}, {"t": "Decorre dos axiomas", "tam": 38, "cor": CLARO}], 23.0, Vector3(20, 9, -6), {"altura": 300, "centro": true, "borda": AZUL})


# --- Números ---

func _criar_numeros() -> void:
	_abrir(E_NUMEROS)
	_titulo("Os números a partir do zero", 26.0, Vector3(0, 31, -10))
	var nomes := ["0", "S(0)", "S(S(0))", "S(S(S(0)))"]
	for i in 4:
		var p := Vector3(-30 + i * 11.0, 17, -8)
		_objeto(Kit.esfera(2.0, Kit.luz(AMARELO, 1.3), p, 14))
		_texto(str(i), 2.2, Color("#1a1d29"), p + Vector3(0, 0, 2.1))
		_texto(nomes[i], 1.3, CLARO, p + Vector3(0, -3.3, 0.5))
		if i > 0:
			_objeto(_cilindro_entre(p + Vector3(-9, 0, 0), p + Vector3(-2, 0, 0), 0.15, Kit.luz(CLARO, 1.0)))
	_placa([
		{"t": "Quatro axiomas", "tam": 50, "forte": true, "cor": AMARELO},
		{"t": "0 é um número", "tam": 42},
		{"t": "O sucessor de um número é um número", "tam": 42},
		{"t": "0 não é sucessor de ninguém", "tam": 42},
		{"t": "Números diferentes, sucessores diferentes", "tam": 42},
		{"t": "A indução fica de fora: é de segunda ordem", "tam": 36, "cor": CLARO},
	], 26.0, Vector3(22, 15, -6), {"altura": 500, "centro": true, "borda": AMARELO})


# --- Lembra da caverna? ---

func _criar_caverna() -> void:
	_abrir(E_CAVERNA)
	_titulo("Lembra da caverna?", 20.0, Vector3(0, 31, -10))
	# Igual à caverna do portal 7: mesmas cores e mesmo tamanho de sala.
	var centro := Vector3(-12, 14.5, -8)
	var casa := 4.6
	for x in range(1, 5):
		for y in range(1, 5):
			var p := centro + Vector3((x - 2.5) * casa, (y - 2.5) * casa, 0)
			_objeto(Kit.caixa(casa * 0.94, casa * 0.94, 0.4, Kit.solido(Color("#1c2033"), 0.2, 0.7, 0.05), p))
			var nome := _texto("%d,%d" % [x, y], 0.8, Color(1, 1, 1, 0.45), p + Vector3(-1.5, 1.6, 0.5))
			nome.modulate = Color(1, 1, 1, 0.45)
			var regra := _texto("brisa ⇔\npoço ao lado", 0.75, LARANJA, p + Vector3(0, -0.4, 0.6))
			_cav_regras.append(regra)
	var unica := _placa([{"t": "Uma regra só, para toda sala s", "tam": 46, "forte": true, "cor": VERDE}, {"t": "Brisa(s) ⇔ ∃r Vizinha(r, s) ∧ Poço(r)", "tam": 50, "forte": true, "cor": AMARELO}], 26.0, Vector3(20, 17, -6), {"altura": 270, "centro": true, "borda": VERDE})
	_revelavel(unica, E_CAVERNA, 3.0)
	_titulo("16 regras, uma por sala", 15.0, Vector3(-12, 3.2, -7), LARANJA)


# --- Engenharia ---

func _criar_engenharia() -> void:
	_abrir(E_ENGENHARIA)
	_titulo("Engenharia de conhecimento", 26.0, Vector3(0, 31, -10))
	var passos := ["Definir a tarefa", "Reunir o conhecimento", "Escolher o vocabulário (ontologia)", "Escrever as regras gerais", "Descrever o caso", "Perguntar", "Depurar"]
	for i in passos.size():
		var x := -30 + (i % 4) * 20.0
		var y := 21.0 if i < 4 else 10.0
		_placa([{"t": str(i + 1), "tam": 64, "forte": true, "cor": AMARELO}, {"t": passos[i], "tam": 42}], 17.0, Vector3(x + 9, y, -6), {"altura": 260, "centro": true})


# --- Circuito ---

const POS_ENTRADAS: Array[Vector3] = [Vector3(-34, 22, -8), Vector3(-34, 16, -8), Vector3(-34, 8, -8)]
const PORTAS: Dictionary = {
	"X1": [Vector3(-20, 19, -8), "OU exclusivo"], "E1": [Vector3(-20, 10, -8), "E"],
	"X2": [Vector3(-4, 16, -8), "OU exclusivo"], "E2": [Vector3(-4, 6, -8), "E"],
	"OU": [Vector3(10, 8, -8), "OU"],
}


static func calcular(e: Array) -> Dictionary:
	var a: int = e[0]
	var b: int = e[1]
	var c: int = e[2]
	var x1 := a ^ b
	var e1 := a & b
	var soma := x1 ^ c
	var e2 := x1 & c
	return {"A": a, "B": b, "C": c, "X1": x1, "E1": e1, "X2": soma, "E2": e2, "OU": e1 | e2}


func _fio(nome: String, de: Vector3, para: Vector3, sinal: String) -> void:
	var m := _cilindro_entre(de, para, 0.18, Kit.luz(ESCURO, 1.0))
	_objeto(m)
	if not _fios.has(sinal):
		_fios[sinal] = []
	_fios[sinal].append(m)
	m.set_meta("nome", nome)


func _criar_circuito() -> void:
	_abrir(E_CIRCUITO)
	_titulo("Um circuito que soma", 22.0, Vector3(0, 31, -10))
	for i in 3:
		_objeto(Kit.caixa(3, 3, 0.6, Kit.solido(Color("#2d3550"), 0.2), POS_ENTRADAS[i]))
		_ci_entradas.append(_texto("0", 2.2, Color.WHITE, POS_ENTRADAS[i] + Vector3(0, 0, 0.6)))
		_texto("ABC"[i], 1.4, CLARO, POS_ENTRADAS[i] + Vector3(-3.0, 0, 0.5))
	for p in PORTAS:
		var pos: Vector3 = PORTAS[p][0]
		_objeto(Kit.caixa(7.4, 4, 1, Kit.solido(Color("#3a3360"), 0.25), pos))
		_texto(PORTAS[p][1], 1.0 if PORTAS[p][1].length() > 3 else 1.6, Color.WHITE, pos + Vector3(0, 0, 0.7))
	var lado := Vector3(-3, 0, 0)
	_fio("A-X1", POS_ENTRADAS[0], PORTAS["X1"][0] + lado + Vector3(0, 1, 0), "A")
	_fio("B-X1", POS_ENTRADAS[1], PORTAS["X1"][0] + lado + Vector3(0, -1, 0), "B")
	_fio("A-E1", POS_ENTRADAS[0], PORTAS["E1"][0] + lado + Vector3(0, 1, 0), "A")
	_fio("B-E1", POS_ENTRADAS[1], PORTAS["E1"][0] + lado + Vector3(0, -1, 0), "B")
	_fio("X1-X2", PORTAS["X1"][0] - lado, PORTAS["X2"][0] + lado + Vector3(0, 1, 0), "X1")
	_fio("C-X2", POS_ENTRADAS[2], PORTAS["X2"][0] + lado + Vector3(0, -1, 0), "C")
	_fio("X1-E2", PORTAS["X1"][0] - lado, PORTAS["E2"][0] + lado + Vector3(0, 1, 0), "X1")
	_fio("C-E2", POS_ENTRADAS[2], PORTAS["E2"][0] + lado + Vector3(0, -1, 0), "C")
	_fio("E1-OU", PORTAS["E1"][0] - lado, PORTAS["OU"][0] + lado + Vector3(0, 1, 0), "E1")
	_fio("E2-OU", PORTAS["E2"][0] - lado, PORTAS["OU"][0] + lado + Vector3(0, -1, 0), "E2")
	_fio("X2-soma", PORTAS["X2"][0] - lado, Vector3(14, 16, -8), "X2")
	_fio("OU-vai", PORTAS["OU"][0] - lado, Vector3(20, 8, -8), "OU")
	_ci_saidas.append(_texto("Soma: 0", 1.6, Color.WHITE, Vector3(17.5, 17.6, -7)))
	_ci_saidas.append(_texto("Vai-um: 0", 1.6, Color.WHITE, Vector3(23, 9.6, -7)))
	_ci_seletor = Kit.anel(2.4, 0.16, Kit.luz(AMARELO, 2.0))
	_objeto(_ci_seletor)
	_placa_achadas = _placa([""], 16.0, Vector3(32, 19, -6), {"altura": 600, "centro": true, "borda": VERDE})
	_titulo("Fio verde: sinal 1", 12.0, Vector3(-4, 1.5, -7), VERDE)
	_atualizar_circuito()


func _atualizar_circuito() -> void:
	var s := calcular(entradas)
	for sinal in _fios:
		for m in _fios[sinal]:
			var mat: StandardMaterial3D = (m as MeshInstance3D).material_override
			var ligado: bool = s[sinal] == 1
			mat.albedo_color = VERDE * 1.4 if ligado else ESCURO
			mat.emission = VERDE if ligado else ESCURO
			mat.emission_energy_multiplier = 1.4 if ligado else 0.4
	for i in 3:
		_ci_entradas[i].text = str(entradas[i])
	_ci_saidas[0].text = Idioma.t("Soma: %d") % s["X2"]
	_ci_saidas[1].text = Idioma.t("Vai-um: %d") % s["OU"]
	_ci_saidas[0].modulate = VERDE if s["X2"] == 1 else Color.WHITE
	_ci_saidas[1].modulate = VERDE if s["OU"] == 1 else Color.WHITE
	_ci_seletor.position = POS_ENTRADAS[ci_sel] + Vector3(0, 0, 0.9)
	var linhas: Array = [{"t": "Soma 0 e vai-um 1", "tam": 50, "forte": true, "cor": AMARELO}, {"t": "Achadas: %d de 3" % achadas.size(), "tam": 46}]
	for a in achadas:
		linhas.append({"t": a, "tam": 60, "forte": true, "cor": VERDE})
	_placa_achadas.escrever(linhas)


func _tecla_circuito(tecla: Key) -> bool:
	match tecla:
		KEY_UP, KEY_W, KEY_LEFT, KEY_A:
			ci_sel = posmod(ci_sel - 1, 3)
		KEY_DOWN, KEY_S, KEY_RIGHT, KEY_D:
			ci_sel = posmod(ci_sel + 1, 3)
		KEY_ENTER, KEY_KP_ENTER:
			entradas[ci_sel] = 1 - entradas[ci_sel]
			var s := calcular(entradas)
			var chave := "%d %d %d" % [entradas[0], entradas[1], entradas[2]]
			ci_aviso = ""
			if s["X2"] == 0 and s["OU"] == 1:
				if achadas.has(chave):
					ci_aviso = "Essa resposta já foi encontrada. Procure outra."
				else:
					achadas.append(chave)
					efeito.emit("acerto")
					_atualizar_circuito()
					return achadas.size() == 3
		_:
			return false
	_atualizar_circuito()
	return false


func _texto_circuito() -> String:
	var s := calcular(entradas)
	var fim := ci_aviso if ci_aviso != "" else "← e →: escolher a entrada. Enter: trocar 0 e 1."
	return "Entradas %d %d %d: soma %d, vai-um %d.\n%s" % [entradas[0], entradas[1], entradas[2], s["X2"], s["OU"], fim]


# --- Depurar ---

func _criar_depurar() -> void:
	_abrir(E_DEPURAR)
	_titulo("Depurar a base", 18.0, Vector3(0, 31, -10))
	_placa([{"t": "Faltou um axioma", "tam": 50, "forte": true, "cor": LARANJA}, {"t": "Sem \"1 ≠ 0\", a base só prova a saída para 2 das 8 entradas", "tam": 42}], 24.0, Vector3(-22, 20, -6), {"altura": 300, "centro": true, "borda": LARANJA})
	var mesa := Node3D.new()
	mesa.position = Vector3(18, 12, -8)
	mesa.add_child(Kit.caixa(9, 0.8, 4, Kit.solido(Color("#8a5a3a"), 0.2), Vector3(0, 3, 0)))
	for p in [Vector3(-4, 0, -1.5), Vector3(4, 0, -1.5), Vector3(-4, 0, 1.5), Vector3(4, 0, 1.5)]:
		mesa.add_child(Kit.caixa(0.6, 5.4, 0.6, Kit.solido(Color("#6a4028"), 0.2), p + Vector3(0, 0.3, 0)))
	_objeto(mesa)
	_placa([{"t": "Quatro pernas ⇒ mamífero?", "tam": 48, "forte": true, "cor": VERMELHO}, {"t": "E a mesa?", "tam": 52, "forte": true}], 20.0, Vector3(18, 23, -6), {"altura": 220, "centro": true, "borda": VERMELHO})
	_titulo("Cada regra pode ser conferida sozinha", 26.0, Vector3(-22, 8, -7), VERDE)


# --- Hoje ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Amazon, 2022", "tam": 56, "forte": true, "cor": AZUL}, {"t": "Cerca de 1 bilhão de consultas de lógica por dia para conferir quem acessa o quê", "tam": 38}], 23.0, Vector3(-26, 19, -6), {"altura": 360, "centro": true, "borda": AZUL})
	_placa([{"t": "Goldbach", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "Todo par maior que 2 é soma de dois primos? Ainda sem prova", "tam": 38}], 23.0, Vector3(0, 19, -6), {"altura": 360, "centro": true, "borda": AMARELO})
	_placa([{"t": "Correções", "tam": 56, "forte": true, "cor": LARANJA}, {"t": "João reinou até 1216. Os mundos com até 6 objetos passam de 2 trilhões.", "tam": 38}], 23.0, Vector3(26, 19, -6), {"altura": 360, "centro": true, "borda": LARANJA})


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("Um objeto com relações", 24.0, Vector3(0, 31, -10))
	_cena_objetos()
	_placa([{"t": "Como o computador prova sozinho, a partir de regras gerais?", "tam": 48, "forte": true, "cor": VERMELHO}], 24.0, Vector3(20, 15, -6), {"altura": 250, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_PENSAMENTO:
		_placa_carros.escrever([
			{"t": "\"Se tocaram\": 51 km/h", "tam": 50, "forte": true, "cor": AZUL},
			{"t": "\"Se espatifaram\": 66 km/h", "tam": 50, "forte": true, "cor": LARANJA},
			{"t": "Loftus e Palmer, 1974", "tam": 38, "cor": CLARO},
		])


func texto_desafio(indice: int) -> String:
	match indice:
		E_PARA_TODO:
			return _texto_para_todo()
		E_CIRCUITO:
			return _texto_circuito()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_PARA_TODO:
			return _tecla_para_todo(tecla)
		E_CIRCUITO:
			return _tecla_circuito(tecla)
	return false


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	_jornada = jornada
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	if _dica_suja:
		_dica_suja = false
		if jornada.em_desafio():
			jornada._avisar_desafio()
	if _indice == E_CAVERNA:
		for r in _cav_regras:
			r.visible = na < 2.5

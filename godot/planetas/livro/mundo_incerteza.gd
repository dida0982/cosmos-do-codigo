class_name MundoIncerteza
extends MundoEstacoes
## Planeta do livro, portal 13: você é um dado ainda rolando. Cada frase ganha um grau de crença.
## As contas estão no arquivo .fontes.md da jornada e em contas_cap13.py.

const OURO := Color("#d8a76a")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const VERMELHO := Color("#ff5a4d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#3c4258")
const ROSA := Color("#ff6fae")

const E_PERGUNTA := 0
const E_QUALIFICACAO := 1
const E_DENTE := 2
const E_CRENCA := 3
const E_DECISAO := 4
const E_MUNDOS := 5
const E_CONDICIONAL := 6
const E_AXIOMAS := 7
const E_APOSTAS := 8
const E_TABELA := 9
const E_INDEPENDENCIA := 10
const E_BAYES := 11
const E_EXAME := 12
const E_INGENUO := 13
const E_WUMPUS := 14
const E_HOJE := 15
const E_FIM := 16

## Apostas (figura 13.2 do livro): crenças do agente 1.
const CRENCAS: Array[Dictionary] = [
	{"nome": "a", "neg": "não a", "q": 0.4},
	{"nome": "b", "neg": "não b", "q": 0.3},
	{"nome": "a ou b", "neg": "não (a ou b)", "q": 0.8},
]
const MUNDOS_AB: Array = [[true, true], [true, false], [false, true], [false, false]]

## A tabela do dentista (figura 13.3). Cada caixa: cárie, dor de dente, boticão, chance.
const CAIXAS: Array[Dictionary] = [
	{"c": true, "d": true, "b": true, "p": 0.108},
	{"c": true, "d": true, "b": false, "p": 0.012},
	{"c": true, "d": false, "b": true, "p": 0.072},
	{"c": true, "d": false, "b": false, "p": 0.008},
	{"c": false, "d": true, "b": true, "p": 0.016},
	{"c": false, "d": true, "b": false, "p": 0.064},
	{"c": false, "d": false, "b": true, "p": 0.144},
	{"c": false, "d": false, "b": false, "p": 0.576},
]

## O exame (exemplo inventado): acerta 90% dos doentes e erra em 9% dos saudáveis.
const SENSIBILIDADE := 0.9
const FALSO_POSITIVO := 0.09
const META_PREVALENCIA := 10
const LADO_MULTIDAO := 20


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var dado := Node3D.new()
		dado.add_child(Kit.caixa(1.8, 1.8, 1.8, Kit.solido(Color("#f2f2f2"), 0.3, 0.4, 0.0)))
		for p in [Vector3(0, 0, 0.92), Vector3(-0.5, 0.5, 0.92), Vector3(0.5, -0.5, 0.92), Vector3(0.92, 0, 0), Vector3(0, 0.92, 0)]:
			dado.add_child(Kit.esfera(0.17, Kit.solido(Color("#1a1d29")), p, 8))
		formas["dado"] = dado
		var moeda := Node3D.new()
		var disco := Kit.cilindro(1.2, 1.2, 0.25, Kit.solido(MundoIncerteza.AMARELO, 0.4, 0.3, 0.8))
		disco.rotation.x = PI / 2.0
		moeda.add_child(disco)
		formas["moeda"] = moeda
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
		f.rotation.y = t * 0.8
		f.rotation.x = sin(t * 0.7) * 0.4


var _indice := 0
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Apostas: true = aposta que a frase acontece; false = que não acontece.
var ap_lados: Array[bool] = [false, false, false]
var ap_aviso := ""
var ap_sel := 0
var _placa_ap: Placa

# Tabela.
var tb_pergunta := 0
var tb_sel := 0
var tb_marcadas: Array[int] = []
var tb_aviso := ""
var _tb_caixas: Array[Node3D] = []
var _tb_anel: Node3D
var _placa_tb: Placa

# Exame.
var ex_prev := 1
var ex_aviso := ""
var _pessoas: Array[MeshInstance3D] = []
var _mat_pessoa: Array[Material] = []
var _placa_ex: Placa

# Animações.
var _wumpus_rotulos: Array[Label3D] = []
var _wumpus_previu := false
var _bayes_previu := false
var _crenca_marca: Node3D
var _dados_soltos: Array[Node3D] = []


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.75) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 44, 44, 44, 44, 44, 46, 46, 44, 44, 46, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_qualificacao()
	_criar_dente()
	_criar_crenca()
	_criar_decisao()
	_criar_mundos()
	_criar_condicional()
	_criar_axiomas()
	_criar_apostas()
	_criar_tabela()
	_criar_independencia()
	_criar_bayes()
	_criar_exame()
	_criar_ingenuo()
	_criar_wumpus()
	_criar_hoje()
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


func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": CLARO}, {"t": texto, "tam": 44, "forte": true, "cor": cor}], largura, pos, {"altura": 240, "centro": true})


func _num(x: float, casas := 2) -> String:
	var s := ("%." + str(casas) + "f") % x
	return s.replace(".", ",") if Idioma.atual == "pt" else s


func _barra_chance(p: float, pos: Vector3, cor: Color, altura_max := 12.0) -> void:
	var h := maxf(0.15, p * altura_max)
	_objeto(Kit.caixa(3.0, h, 1.2, Kit.solido(cor, 0.5, 0.5, 0.2), pos + Vector3(0, h / 2.0, 0)))


# --- Pergunta e qualificação ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Quase sempre", 18.0, Vector3(0, 31, -10))
	for i in 3:
		var d := Node3D.new()
		d.add_child(Kit.caixa(2.6, 2.6, 2.6, Kit.solido(Color("#f2f2f2"), 0.2, 0.4, 0.0)))
		d.add_child(Kit.esfera(0.3, Kit.solido(Color("#1a1d29")), Vector3(0, 0, 1.32), 8))
		d.position = Vector3(-26 + i * 7.0, 16, -8)
		_objeto(d)
		_dados_soltos.append(d)
	_objeto(Kit.caixa(30, 0.3, 0.3, Kit.luz(CLARO, 0.9), Vector3(-10, 7, -8)))
	_texto("0: falso", 1.3, VERMELHO, Vector3(-25, 5.4, -7.5))
	_texto("1: verdadeiro", 1.3, VERDE, Vector3(5, 5.4, -7.5))
	_texto("0,8", 1.3, AMARELO, Vector3(-10 + 30 * 0.3, 8.6, -7.5))
	_objeto(Kit.caixa(0.25, 2.0, 0.4, Kit.luz(AMARELO, 1.6), Vector3(-10 + 30 * 0.3, 7, -7.6)))
	_placa([{"t": "E se o agente não tiver certeza de nada, e precisar raciocinar com chances?", "tam": 40, "forte": true, "cor": VERMELHO}], 24.0, Vector3(24, 15, -6), {"altura": 300, "centro": true, "borda": VERMELHO})


func _criar_qualificacao() -> void:
	_abrir(E_QUALIFICACAO)
	_titulo("Sair 90 minutos antes", 22.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(5, 2.2, 2.6, Kit.solido(AMARELO, 0.2, 0.4, 0.3), Vector3(-26, 6, -9)))
	_objeto(Kit.caixa(3, 1.4, 2.4, Kit.solido(AMARELO, 0.2, 0.4, 0.3), Vector3(-26.5, 7.7, -9)))
	_texto("Táxi", 1.3, Color.WHITE, Vector3(-26, 10.4, -8))
	_placa([{"t": "Funciona se...", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "o carro não quebrar", "tam": 38}, {"t": "não faltar combustível", "tam": 38}, {"t": "não houver acidente na ponte", "tam": 38}, {"t": "o voo não sair mais cedo", "tam": 38}, {"t": "nenhum meteorito cair no carro", "tam": 38}, {"t": "...", "tam": 46, "forte": true, "cor": VERMELHO}], 26.0, Vector3(4, 15, -6), {"altura": 560, "centro": true, "borda": AMARELO})
	_placa([{"t": "Problema da qualificação", "tam": 42, "forte": true, "cor": VERMELHO}, {"t": "a lista não acaba", "tam": 38}], 16.0, Vector3(29, 15, -6), {"altura": 230, "centro": true, "borda": VERMELHO})


func _criar_dente() -> void:
	_abrir(E_DENTE)
	_titulo("Dor de dente", 18.0, Vector3(0, 31, -10))
	_objeto(Kit.capsula(2.4, 6.0, Kit.solido(Color("#f4f1e8"), 0.1, 0.3, 0.0), Vector3(-26, 11, -9)))
	_objeto(Kit.esfera(0.8, Kit.solido(Color("#3a2a20")), Vector3(-25.2, 12.5, -7), 10))
	_placa([{"t": "Dor de dente ⇒ Cárie?", "tam": 42, "forte": true, "cor": VERMELHO}, {"t": "às vezes é gengivite", "tam": 36}], 18.0, Vector3(-8, 22, -6), {"altura": 220, "centro": true, "borda": VERMELHO})
	_placa([{"t": "Cárie ⇒ Dor de dente?", "tam": 42, "forte": true, "cor": VERMELHO}, {"t": "nem toda cárie dói", "tam": 36}], 18.0, Vector3(14, 22, -6), {"altura": 220, "centro": true, "borda": VERMELHO})
	var motivos := [["Preguiça", "listar tudo dá trabalho demais", AZUL], ["Ignorância teórica", "não há teoria completa", VERDE], ["Ignorância prática", "nem todo exame foi feito", AMARELO]]
	for i in 3:
		_carta(motivos[i][0], motivos[i][1], Vector3(-13 + i * 15.0, 10, -6), motivos[i][2], 14.5)


func _criar_crenca() -> void:
	_abrir(E_CRENCA)
	_titulo("Um grau de crença", 20.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(40, 0.3, 0.3, Kit.luz(CLARO, 0.9), Vector3(-2, 7, -8)))
	_texto("0", 1.3, CLARO, Vector3(-22, 5.4, -7.5))
	_texto("1", 1.3, CLARO, Vector3(18, 5.4, -7.5))
	var passos := [[0.8, "com dor de dente", 0.0], [0.4, "e problema na gengiva", 4.0], [0.03, "depois de um bom exame", 8.0]]
	for i in 3:
		var x: float = -22 + passos[i][0] * 40.0
		var g := Node3D.new()
		g.add_child(Kit.caixa(0.3, 2.0, 0.4, Kit.luz(AMARELO, 1.6), Vector3(x, 7, -7.6)))
		var r := Kit.rotulo(_num(passos[i][0], 1) if passos[i][0] > 0.05 else Idioma.t("quase 0"), 1.0, AMARELO)
		r.pixel_size = 1.3 / 96.0
		r.position = Vector3(x, 9.0, -7.5)
		g.add_child(r)
		_objeto(g)
		_revelavel(g, E_CRENCA, passos[i][2])
		var p := _placa([{"t": passos[i][1], "tam": 40, "forte": true}], 14.0, Vector3(x, 13.5 + i * 4.0, -6), {"altura": 150, "centro": true})
		_revelavel(p, E_CRENCA, passos[i][2])
	_placa([{"t": "A dúvida está no que o agente sabe, não no mundo", "tam": 40, "forte": true, "cor": VERDE}], 22.0, Vector3(27, 15, -6), {"altura": 220, "centro": true, "borda": VERDE})


func _criar_decisao() -> void:
	_abrir(E_DECISAO)
	_titulo("Decidir com chances", 22.0, Vector3(0, 31, -10))
	var planos := [["Sair 90 min antes", 0.97, "espera curta", AMARELO], ["Sair 180 min antes", 0.99, "espera longa", AZUL], ["Sair 24 h antes", 0.9999, "espera de um dia", VERMELHO]]
	for i in 3:
		var x := -26 + i * 13.0
		_barra_chance(planos[i][1], Vector3(x, 4, -8), planos[i][3], 12.0)
		_texto(planos[i][0], 1.0, Color.WHITE, Vector3(x, 2.8, -7))
		_texto(planos[i][2], 0.95, CLARO, Vector3(x, 17.6, -7))
	_texto("chance de pegar o voo (exemplo)", 1.0, CLARO, Vector3(-13, 19.6, -7))
	_placa([{"t": "Teoria da decisão", "tam": 44, "forte": true, "cor": VERDE}, {"t": "= probabilidade + utilidade", "tam": 40, "forte": true}, {"t": "Escolha a ação de maior utilidade esperada", "tam": 36, "cor": CLARO}], 22.0, Vector3(25, 14, -6), {"altura": 320, "centro": true, "borda": VERDE})


# --- Mundos, condicional e axiomas ---

func _grade_dados(base: Vector3, destaque: Callable, apagar: Callable) -> void:
	for i in 6:
		for j in 6:
			var a := i + 1
			var b := j + 1
			var acende: bool = destaque.call(a, b)
			var some: bool = apagar.call(a, b)
			var cor := VERDE if acende else (ESCURO if some else CLARO)
			_objeto(Kit.caixa(2.1, 2.1, 0.4, Kit.luz(cor, 0.9 if acende else 0.35), base + Vector3(j * 2.5, -i * 2.5, 0)))
			var r := Kit.rotulo("%d,%d" % [a, b], 1.0, Color("#10131d") if acende or not some else Color("#55607a"))
			r.pixel_size = 0.75 / 96.0
			r.position = base + Vector3(j * 2.5, -i * 2.5, 0.3)
			_pai.add_child(r)
	_texto("1º dado ↓   2º dado →", 1.0, CLARO, base + Vector3(6.25, 2.2, 0))


func _criar_mundos() -> void:
	_abrir(E_MUNDOS)
	_titulo("Mundos com peso", 20.0, Vector3(0, 31, -10))
	_grade_dados(Vector3(-28, 20, -8), func(a, b): return a + b == 11, func(_a, _b): return false)
	_placa([{"t": "36 mundos, cada um com 1/36", "tam": 42, "forte": true}, {"t": "Soma 11: (5,6) e (6,5)", "tam": 42, "forte": true, "cor": VERDE}, {"t": "2/36 = 1/18", "tam": 50, "forte": true, "cor": AMARELO}], 22.0, Vector3(18, 15, -6), {"altura": 330, "centro": true, "borda": VERDE})


func _criar_condicional() -> void:
	_abrir(E_CONDICIONAL)
	_titulo("Dado que", 14.0, Vector3(0, 31, -10))
	_grade_dados(Vector3(-28, 20, -8), func(a, b): return a == 5 and b == 5, func(a, _b): return a != 5)
	_placa([{"t": "P(par | 1º dado = 5)", "tam": 44, "forte": true}, {"t": "1/6", "tam": 54, "forte": true, "cor": AMARELO}], 22.0, Vector3(18, 21, -6), {"altura": 240, "centro": true, "borda": AMARELO})
	_placa([{"t": "No dentista (livro)", "tam": 38, "cor": CLARO}, {"t": "P(cárie) = 0,2", "tam": 44, "forte": true}, {"t": "P(cárie | dor de dente) = 0,6", "tam": 44, "forte": true, "cor": VERDE}], 22.0, Vector3(18, 10, -6), {"altura": 280, "centro": true, "borda": VERDE})


func _criar_axiomas() -> void:
	_abrir(E_AXIOMAS)
	_titulo("As regras do jogo", 20.0, Vector3(0, 31, -10))
	var regras := ["0 ≤ P(a) ≤ 1", "P(não a) = 1 − P(a)", "P(a ou b) = P(a) + P(b) − P(a e b)"]
	for i in 3:
		_placa([{"t": regras[i], "tam": 44, "forte": true, "cor": AMARELO}], 26.0, Vector3(-16, 22 - i * 6.0, -6), {"altura": 170, "centro": true})
	for i in 2:
		var c := Kit.cilindro(4.0, 4.0, 0.2, Kit.luz([AZUL, ROSA][i], 0.45), Vector3(16 + i * 5.0, 13, -9 - i * 0.05), 40)
		c.rotation.x = PI / 2.0
		_objeto(c)
	_texto("a", 1.6, Color.WHITE, Vector3(13.5, 13, -8.5))
	_texto("b", 1.6, Color.WHITE, Vector3(23.5, 13, -8.5))
	_texto("a e b: contado duas vezes", 1.0, Color.WHITE, Vector3(18.5, 7.2, -8.5))
	_placa([{"t": "Kolmogorov, 1933", "tam": 40, "forte": true, "cor": CLARO}, {"t": "de Finetti, 1931: quem desobedece perde apostas", "tam": 36}], 30.0, Vector3(-4, 5.5, -6), {"altura": 180, "centro": true})


# --- Apostas (desafio) ---

func _criar_apostas() -> void:
	_abrir(E_APOSTAS)
	_titulo("A aposta que não perde", 22.0, Vector3(0, 31, -10))
	var linhas: Array = [{"t": "Crenças do agente", "tam": 44, "forte": true, "cor": CLARO}]
	for c in CRENCAS:
		linhas.append({"t": "P(%s) = %s" % [c["nome"], _num(c["q"], 1)], "tam": 44, "forte": true})
	linhas.append({"t": "Mas P(a ou b) não passa de 0,4 + 0,3 = 0,7", "tam": 34, "cor": VERMELHO})
	_placa(linhas, 18.0, Vector3(-27, 15, -6), {"altura": 420, "centro": true, "borda": VERMELHO})
	_placa_ap = _placa([""], 36.0, Vector3(10, 14.5, -6), {"altura": 640, "centro": true, "borda": AMARELO})
	_atualizar_ap()


## Quanto você ganha em cada mundo (a, b), apostando 10 no preço que o agente acha justo.
func ganhos_ap() -> Array[float]:
	var r: Array[float] = []
	for m in MUNDOS_AB:
		var a: bool = m[0]
		var b: bool = m[1]
		var g := 0.0
		for i in CRENCAS.size():
			var q: float = CRENCAS[i]["q"]
			var v: bool = [a, b, a or b][i]
			if ap_lados[i]:
				g += 10.0 * (1.0 - q) if v else -10.0 * q
			else:
				g += 10.0 * q if not v else -10.0 * (1.0 - q)
		r.append(snappedf(g, 0.1))
	return r


func _nome_mundo(i: int) -> String:
	var m: Array = MUNDOS_AB[i]
	return Idioma.t("%s, %s") % [Idioma.t("a") if m[0] else Idioma.t("não a"), Idioma.t("b") if m[1] else Idioma.t("não b")]


func _atualizar_ap() -> void:
	var linhas: Array = [{"t": "Suas apostas", "tam": 36, "forte": true, "cor": AMARELO}]
	for i in CRENCAS.size():
		var c: Dictionary = CRENCAS[i]
		linhas.append({"t": ("▶ " if i == ap_sel else "") + "%d. %s: %s" % [i + 1, Idioma.t("apostar em"), Idioma.t(c["nome"]) if ap_lados[i] else Idioma.t(c["neg"])], "tam": 32, "forte": true})
	linhas.append({"t": "Seu ganho em cada mundo", "tam": 32, "forte": true, "cor": CLARO})
	var g := ganhos_ap()
	for i in 4:
		var sinal := "+" if g[i] > 0 else ""
		linhas.append({"t": "%s: %s%s" % [_nome_mundo(i), sinal, _num(g[i], 0)], "tam": 32, "cor": VERDE if g[i] > 0 else VERMELHO})
	_escrever(_placa_ap, linhas)


func _tecla_ap(tecla: Key) -> bool:
	var i := -1
	match tecla:
		KEY_1, KEY_KP_1:
			i = 0
		KEY_2, KEY_KP_2:
			i = 1
		KEY_3, KEY_KP_3:
			i = 2
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			ap_sel = posmod(ap_sel - 1, CRENCAS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			ap_sel = posmod(ap_sel + 1, CRENCAS.size())
		KEY_ENTER, KEY_KP_ENTER:
			i = ap_sel
	if i >= 0:
		ap_sel = i
		ap_lados[i] = not ap_lados[i]
		var g := ganhos_ap()
		var pior := 0
		for k in 4:
			if g[k] < g[pior]:
				pior = k
		if g[pior] > 0:
			_atualizar_ap()
			return true
		ap_aviso = Idioma.t("Ainda não. No mundo %s, você perde %s. Troque o lado de alguma aposta.") % [_nome_mundo(pior), _num(-g[pior], 0)]
	_atualizar_ap()
	return false


func _texto_ap() -> String:
	var fim := ap_aviso if ap_aviso != "" else Idioma.t("Setas: escolher a aposta. Enter: trocar o lado dela.")
	return Idioma.t("Ganhe nos quatro mundos.") + "\n" + fim


# --- Tabela (desafio) ---

func _nome_caixa(i: int) -> String:
	var c: Dictionary = CAIXAS[i]
	return "%s, %s, %s" % [Idioma.t("cárie") if c["c"] else Idioma.t("sem cárie"), Idioma.t("dor") if c["d"] else Idioma.t("sem dor"), Idioma.t("boticão") if c["b"] else Idioma.t("sem boticão")]


func alvo_tb() -> Array[int]:
	var r: Array[int] = []
	for i in CAIXAS.size():
		var c: Dictionary = CAIXAS[i]
		if (tb_pergunta == 0 and (c["c"] or c["d"])) or (tb_pergunta == 1 and c["c"] and c["d"]):
			r.append(i)
	return r


func _pos_caixa(i: int) -> Vector3:
	return Vector3(-27 + (i % 4) * 9.0, 15.5 - int(i / 4.0) * 9.0, -8)


func _criar_tabela() -> void:
	_abrir(E_TABELA)
	_titulo("Somar mundos", 20.0, Vector3(0, 31, -10))
	for i in CAIXAS.size():
		var g := Node3D.new()
		var c: Dictionary = CAIXAS[i]
		g.add_child(Kit.caixa(7.6, 7.0, 0.4, Kit.solido(Color("#3a2a5e") if c["c"] else Color("#1e3a5a"), 0.0, 0.9, 0.0), Vector3(0, 0, -0.3)))
		var r := Kit.rotulo(_nome_caixa(i), 1.0, Color.WHITE)
		r.pixel_size = 0.8 / 96.0
		r.width = 900
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.position = Vector3(0, 1.4, 0)
		g.add_child(r)
		var v := Kit.rotulo(_num(c["p"], 3), 1.0, AMARELO)
		v.pixel_size = 1.5 / 96.0
		v.position = Vector3(0, -1.6, 0)
		g.add_child(v)
		g.position = _pos_caixa(i)
		_objeto(g)
		_tb_caixas.append(g)
	_tb_anel = Node3D.new()
	_tb_anel.add_child(Kit.caixa(8.2, 0.25, 0.3, Kit.luz(AMARELO, 2.0), Vector3(0, 3.7, 0)))
	_tb_anel.add_child(Kit.caixa(8.2, 0.25, 0.3, Kit.luz(AMARELO, 2.0), Vector3(0, -3.7, 0)))
	_objeto(_tb_anel)
	_placa_tb = _placa([""], 18.0, Vector3(29, 11, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_tb()


func _soma_marcada() -> float:
	var s := 0.0
	for i in tb_marcadas:
		s += CAIXAS[i]["p"]
	return s


func _atualizar_tb() -> void:
	_tb_anel.position = _pos_caixa(tb_sel) + Vector3(0, 0, 0.3)
	for i in CAIXAS.size():
		var fora: bool = tb_pergunta == 1 and not CAIXAS[i]["d"]
		var marcada := tb_marcadas.has(i)
		_tb_caixas[i].scale = Vector3.ONE * (1.08 if marcada else 1.0)
		var m := (_tb_caixas[i].get_child(0) as MeshInstance3D)
		m.transparency = 0.75 if fora else 0.0
		m.material_override = Kit.solido(Color("#1d5e3a") if marcada else (Color("#3a2a5e") if CAIXAS[i]["c"] else Color("#1e3a5a")), 0.0, 0.9, 0.0)
	var linhas: Array = []
	if tb_pergunta == 0:
		linhas.append({"t": "P(cárie ou dor de dente)", "tam": 42, "forte": true, "cor": AMARELO})
		linhas.append({"t": Idioma.t("Soma marcada: %s") % _num(_soma_marcada(), 3), "tam": 40, "forte": true})
	else:
		linhas.append({"t": "P(cárie | dor de dente)", "tam": 42, "forte": true, "cor": AMARELO})
		linhas.append({"t": Idioma.t("Mundos com dor de dente: %s") % _num(0.2, 3), "tam": 36})
		linhas.append({"t": Idioma.t("Soma marcada: %s") % _num(_soma_marcada(), 3), "tam": 40, "forte": true})
		linhas.append({"t": Idioma.t("Dividida pelo total: %s") % _num(_soma_marcada() / 0.2, 2), "tam": 40, "forte": true, "cor": VERDE})
	_escrever(_placa_tb, linhas)


func _tecla_tb(tecla: Key) -> bool:
	if tb_pergunta >= 2:
		return false
	match tecla:
		KEY_LEFT, KEY_A:
			tb_sel = posmod(tb_sel - 1, CAIXAS.size())
		KEY_RIGHT, KEY_D:
			tb_sel = posmod(tb_sel + 1, CAIXAS.size())
		KEY_ENTER, KEY_KP_ENTER:
			if tb_marcadas.has(tb_sel):
				tb_marcadas.erase(tb_sel)
			elif tb_pergunta == 1 and not CAIXAS[tb_sel]["d"]:
				tb_aviso = Idioma.t("Esse mundo não tem dor de dente. Dado que há dor de dente, ele já ficou de fora.")
				efeito.emit("erro")
			else:
				tb_marcadas.append(tb_sel)
		KEY_UP, KEY_W:
			var alvo := alvo_tb()
			var faltam: Array[int] = []
			var sobram: Array[int] = []
			for i in alvo:
				if not tb_marcadas.has(i):
					faltam.append(i)
			for i in tb_marcadas:
				if not alvo.has(i):
					sobram.append(i)
			if faltam.is_empty() and sobram.is_empty():
				tb_pergunta += 1
				tb_marcadas.clear()
				tb_aviso = ""
				efeito.emit("acerto")
				if tb_pergunta >= 2:
					_atualizar_tb()
					return true
			elif not sobram.is_empty():
				tb_aviso = Idioma.t("Ainda não. O mundo \"%s\" não responde à pergunta: desmarque.") % _nome_caixa(sobram[0])
				efeito.emit("erro")
			else:
				tb_aviso = Idioma.t("Ainda não. Falta somar o mundo \"%s\".") % _nome_caixa(faltam[0])
				efeito.emit("erro")
	if tecla != KEY_UP and tecla != KEY_W and tecla != KEY_ENTER and tecla != KEY_KP_ENTER:
		tb_aviso = ""
	_atualizar_tb()
	return false


func _texto_tb() -> String:
	if tb_pergunta >= 2:
		return ""
	var base := Idioma.t("Pergunta %d de 2. Caixa: %s.") % [tb_pergunta + 1, _nome_caixa(tb_sel)]
	var fim := tb_aviso if tb_aviso != "" else Idioma.t("← e →: escolher a caixa. Enter: marcar ou desmarcar. ↑: conferir a soma.")
	return base + "\n" + fim


# --- Independência ---

func _criar_independencia() -> void:
	_abrir(E_INDEPENDENCIA)
	_titulo("O tempo não liga para dentes", 26.0, Vector3(0, 31, -10))
	for i in 32:
		_objeto(Kit.caixa(1.5, 1.5, 0.3, Kit.luz(Color.from_hsv(0.6 + (i % 8) * 0.02, 0.4, 0.9), 0.5), Vector3(-30 + (i % 8) * 1.9, 20 - int(i / 8.0) * 1.9, -8)))
	_texto("32 caixas", 1.4, CLARO, Vector3(-23.4, 11.5, -7))
	_texto("=", 3.0, Color.WHITE, Vector3(-11, 17, -7))
	for i in 8:
		_objeto(Kit.caixa(1.5, 1.5, 0.3, Kit.luz(VIOLETA, 0.6), Vector3(-6 + (i % 4) * 1.9, 19 - int(i / 4.0) * 1.9, -8)))
	_texto("dentes: 8", 1.2, VIOLETA, Vector3(-3.2, 14.6, -7))
	_texto("×", 3.0, Color.WHITE, Vector3(4, 17, -7))
	for i in 4:
		_objeto(Kit.caixa(1.5, 1.5, 0.3, Kit.luz(AMARELO, 0.6), Vector3(8 + i * 1.9, 18, -8)))
	_texto("tempo: 4", 1.2, AMARELO, Vector3(10.9, 14.6, -7))
	_placa([{"t": "100 moedas", "tam": 44, "forte": true, "cor": VERDE}, {"t": "100 números, e não 2 elevado a 100", "tam": 36}], 20.0, Vector3(27, 17, -6), {"altura": 220, "centro": true, "borda": VERDE})


# --- Bayes ---

func _criar_bayes() -> void:
	_abrir(E_BAYES)
	_titulo("A regra de Bayes", 20.0, Vector3(0, 31, -10))
	_placa([{"t": "P(causa | efeito) =", "tam": 44, "forte": true}, {"t": "P(efeito | causa) × P(causa) / P(efeito)", "tam": 40, "forte": true, "cor": AMARELO}], 30.0, Vector3(-12, 22, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	var dados := [["Rigidez, se há meningite", "0,7"], ["Meningite", "1 em 50.000"], ["Rigidez no pescoço", "1 em 100"]]
	for i in 3:
		_carta(dados[i][0], dados[i][1], Vector3(-24 + i * 16.0, 12, -6), CLARO, 15.0)
	var resp := _placa([{"t": "Meningite, dado rigidez", "tam": 42, "forte": true, "cor": VERDE}, {"t": "cerca de 1 em 714", "tam": 46, "forte": true}, {"t": "A tradução diz 1 em 5.000: número de outra edição", "tam": 32, "cor": VERMELHO}], 20.0, Vector3(25, 13, -6), {"altura": 330, "centro": true, "borda": VERDE})
	_pai.set_meta("bayes_resp", resp)


# --- Exame (desafio) ---

func _criar_exame() -> void:
	_abrir(E_EXAME)
	_titulo("O exame positivo", 20.0, Vector3(0, 31, -10))
	_mat_pessoa = [Kit.solido(Color("#5a6178"), 0.0, 0.8, 0.0), Kit.luz(AMARELO, 1.2), Kit.solido(Color("#8a2a2a"), 0.1, 0.7, 0.0), Kit.luz(VERMELHO, 1.6)]
	for i in LADO_MULTIDAO * LADO_MULTIDAO:
		var m := Kit.caixa(0.8, 0.8, 0.3, _mat_pessoa[0], Vector3(-30 + (i % LADO_MULTIDAO) * 1.05, 23 - int(i / float(LADO_MULTIDAO)) * 1.05, -8))
		_objeto(m)
		_pessoas.append(m)
	_placa([{"t": "Cinza: saudável", "tam": 34}, {"t": "Amarelo: saudável, mas positivo", "tam": 34, "cor": AMARELO}, {"t": "Vermelho escuro: doente, negativo", "tam": 34, "cor": Color("#c05050")}, {"t": "Vermelho: doente e positivo", "tam": 34, "cor": VERMELHO}], 20.0, Vector3(1.5, 6, -6), {"altura": 280, "centro": true})
	_placa_ex = _placa([""], 20.0, Vector3(23, 15, -6), {"altura": 470, "centro": true, "borda": VERMELHO})
	_atualizar_ex()


func chance_ex(prev: int) -> float:
	var p := prev / 100.0
	return SENSIBILIDADE * p / (SENSIBILIDADE * p + FALSO_POSITIVO * (1.0 - p))


func _atualizar_ex() -> void:
	var total := _pessoas.size()
	var doentes := roundi(total * ex_prev / 100.0)
	var doentes_pos := roundi(doentes * SENSIBILIDADE)
	var saudaveis_pos := roundi((total - doentes) * FALSO_POSITIVO)
	# Espalha os doentes e os positivos pela multidão, sempre na mesma ordem.
	var ordem: Array[int] = []
	for i in total:
		ordem.append((i * 37) % total)
	for k in total:
		var i: int = ordem[k]
		var estado := 0
		if k < doentes:
			estado = 3 if k < doentes_pos else 2
		elif k < doentes + saudaveis_pos:
			estado = 1
		_pessoas[i].material_override = _mat_pessoa[estado]
	var chance := chance_ex(ex_prev)
	_escrever(_placa_ex, [
		{"t": Idioma.t("Doentes: %d%%") % ex_prev, "tam": 48, "forte": true, "cor": VERMELHO},
		{"t": Idioma.t("Positivos: %d") % (doentes_pos + saudaveis_pos), "tam": 40},
		{"t": Idioma.t("Doentes entre eles: %d") % doentes_pos, "tam": 40},
		{"t": Idioma.t("Positivo e doente: %s%%") % _num(chance * 100.0, 1), "tam": 46, "forte": true, "cor": VERDE if chance > 0.5 else AMARELO},
		{"t": "exemplo inventado: acerta 90%, engana 9%", "tam": 30, "cor": CLARO},
	])


func _tecla_ex(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			ex_prev = maxi(1, ex_prev - 1)
			ex_aviso = ""
		KEY_RIGHT, KEY_D:
			ex_prev = mini(30, ex_prev + 1)
			ex_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var c := chance_ex(ex_prev) * 100.0
			if ex_prev == META_PREVALENCIA:
				_atualizar_ex()
				return true
			if c <= 50.0:
				ex_aviso = Idioma.t("Ainda não. Com %d%% de doentes, só %s%% dos positivos estão doentes: menos da metade. Os enganos nos saudáveis ainda são maioria.") % [ex_prev, _num(c, 1)]
			else:
				ex_aviso = Idioma.t("Com %d%% de doentes, já passa da metade (%s%%), mas dá para menos. Procure a menor parcela.") % [ex_prev, _num(c, 1)]
			efeito.emit("erro")
	_atualizar_ex()
	return false


func _texto_ex() -> String:
	var fim := ex_aviso if ex_aviso != "" else Idioma.t("← e →: mudar quantas pessoas têm a doença. Enter: conferir.")
	return Idioma.t("Doentes: %d%%. Positivo e doente: %s%%.") % [ex_prev, _num(chance_ex(ex_prev) * 100.0, 1)] + "\n" + fim


# --- Bayes ingênuo ---

func _criar_ingenuo() -> void:
	_abrir(E_INGENUO)
	_titulo("Bayes ingênuo", 18.0, Vector3(0, 31, -10))
	var causa := Vector3(-12, 21, -7)
	_placa([{"t": "Cárie", "tam": 50, "forte": true, "cor": VIOLETA}], 10.0, causa, {"altura": 170, "centro": true, "borda": VIOLETA})
	var efeitos := ["Dor de dente", "Boticão prende", "Raio X"]
	for i in 3:
		var p := Vector3(-26 + i * 14.0, 10, -7)
		_objeto(_cilindro_entre(causa + Vector3(0, -2, -0.5), p + Vector3(0, 1.8, -0.5), 0.1, Kit.luz(CLARO, 0.9)))
		_placa([{"t": efeitos[i], "tam": 44, "forte": true, "cor": AZUL}], 12.0, p, {"altura": 170, "centro": true, "borda": AZUL})
	_texto("sabendo a cárie, um sintoma não diz nada sobre o outro", 1.0, CLARO, Vector3(-12, 5.4, -7))
	_placa([{"t": "100 sintomas", "tam": 44, "forte": true, "cor": VERDE}, {"t": "100 tabelinhas", "tam": 40, "forte": true}, {"t": "e não 2 elevado a 100 caixas", "tam": 34, "cor": CLARO}], 18.0, Vector3(25, 15, -6), {"altura": 300, "centro": true, "borda": VERDE})


# --- Wumpus ---

func _criar_wumpus() -> void:
	_abrir(E_WUMPUS)
	_titulo("De volta à caverna", 22.0, Vector3(0, 31, -10))
	var x0 := -28.0
	var y0 := 4.5
	var lado := 5.0
	for x in 4:
		for y in 4:
			var sala := Vector2i(x + 1, y + 1)
			var visitada := sala in [Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 1)]
			var fronteira := sala in [Vector2i(1, 3), Vector2i(2, 2), Vector2i(3, 1)]
			var cor := VERDE if visitada else (AMARELO if fronteira else ESCURO)
			var pos := Vector3(x0 + x * lado, y0 + y * lado, -9)
			_objeto(Kit.caixa(lado - 0.4, lado - 0.4, 0.3, Kit.solido(cor, 0.4 if visitada or fronteira else 0.05, 0.7, 0.1), pos))
			_texto("[%d,%d]" % [sala.x, sala.y], 0.8, Color("#10131d") if visitada or fronteira else CLARO, pos + Vector3(-1.4, 1.7, 0.3))
			if sala in [Vector2i(1, 2), Vector2i(2, 1)]:
				_texto("brisa", 1.0, Color("#10131d"), pos + Vector3(0, -0.4, 0.3))
			if fronteira:
				var r := _texto("?", 1.8, Color("#10131d"), pos + Vector3(0, -0.4, 0.3))
				r.set_meta("sala", sala)
				_wumpus_rotulos.append(r)
	_placa([{"t": "Lembra do portal 7?", "tam": 42, "forte": true, "cor": AZUL}, {"t": "A lógica dizia só: não sei", "tam": 38}], 20.0, Vector3(22, 22, -6), {"altura": 220, "centro": true, "borda": AZUL})
	var r := _placa([{"t": "Chance de poço", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "[1,3]: 31%   [3,1]: 31%", "tam": 40, "forte": true}, {"t": "[2,2]: 86%", "tam": 46, "forte": true, "cor": VERMELHO}, {"t": "números do livro", "tam": 30, "cor": CLARO}], 20.0, Vector3(22, 11, -6), {"altura": 330, "centro": true, "borda": AMARELO})
	_pai.set_meta("wumpus_resp", r)


func _mostrar_wumpus() -> void:
	for r in _wumpus_rotulos:
		var s: Vector2i = r.get_meta("sala")
		r.text = "86%" if s == Vector2i(2, 2) else "31%"


# --- Hoje e fim ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_texto("O gato subiu no ...", 1.6, Color.WHITE, Vector3(-18, 23, -7))
	var palavras := [["telhado", 0.46], ["muro", 0.23], ["sofá", 0.14], ["armário", 0.09], ["outras", 0.08]]
	for i in palavras.size():
		var y := 19.0 - i * 3.0
		var w: float = palavras[i][1] * 30.0
		_objeto(Kit.caixa(w, 2.2, 0.4, Kit.solido(AZUL if i == 0 else CLARO, 0.4, 0.5, 0.1), Vector3(-24 + w / 2.0, y, -8)))
		_texto("%s  %s" % [Idioma.t(palavras[i][0]), _num(palavras[i][1], 2)], 1.1, Color.WHITE, Vector3(-24 + w + 5.0, y, -7.6))
	_texto("chances inventadas, para mostrar a ideia", 1.0, CLARO, Vector3(-16, 3.6, -7))
	var marcos := [["1654", "Pascal e Fermat"], ["1763", "regra de Bayes"], ["1933", "Kolmogorov"]]
	for i in 3:
		_carta(marcos[i][0], marcos[i][1], Vector3(16, 23 - i * 6.5, -6), AMARELO, 20.0)
	_placa([{"t": "Erro da tradução", "tam": 40, "forte": true, "cor": VERMELHO}, {"t": "dos anos 1970 a meados dos 80, a probabilidade saiu de moda na IA", "tam": 32}], 22.0, Vector3(16, 4.5, -6), {"altura": 210, "centro": true, "borda": VERMELHO})


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("Um mundo de chances", 22.0, Vector3(0, 31, -10))
	var cartas := [["Mundos", "com peso", AMARELO], ["Condicional", "dado que...", AZUL], ["Bayes", "do efeito à causa", VERDE], ["Independência", "tabelas menores", ROSA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E se, em vez de uma tabela gigante, o agente desenhar quem causa o quê?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 230, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_APOSTAS:
			return _texto_ap()
		E_TABELA:
			return _texto_tb()
		E_EXAME:
			return _texto_ex()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_APOSTAS:
			return _tecla_ap(tecla)
		E_TABELA:
			return _tecla_tb(tecla)
		E_EXAME:
			return _tecla_ex(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_WUMPUS:
		_wumpus_previu = true
		_mostrar_wumpus()
	if indice == E_BAYES:
		_bayes_previu = true


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	var bayes: Node3D = grupos[E_BAYES].get_meta("bayes_resp")
	bayes.visible = _bayes_previu or _indice > E_BAYES
	var wump: Node3D = grupos[E_WUMPUS].get_meta("wumpus_resp")
	wump.visible = _wumpus_previu or _indice > E_WUMPUS
	if (_wumpus_previu or _indice > E_WUMPUS) and _wumpus_rotulos[0].text == "?":
		_mostrar_wumpus()
	if _dica_suja:
		_dica_suja = false
		if jornada.em_desafio():
			jornada._avisar_desafio()
	if _indice == E_PERGUNTA:
		for i in _dados_soltos.size():
			_dados_soltos[i].rotation = Vector3(t * (0.9 + i * 0.3), t * (1.1 + i * 0.2), 0)

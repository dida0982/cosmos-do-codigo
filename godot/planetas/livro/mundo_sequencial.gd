class_name MundoSequencial
extends MundoEstacoes
## Planeta do livro, portal 17: você é um robô no mundo 4 por 3, decidindo passo a passo.
## As contas estão no arquivo .fontes.md da jornada.

const OURO := Color("#d8a76a")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const VERMELHO := Color("#ff5a4d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#3c4258")

const E_PERGUNTA := 0
const E_MUNDO := 1
const E_POLITICA := 2
const E_CUSTO := 3
const E_DESCONTO := 4
const E_BELLMAN := 5
const E_ITERACAO := 6
const E_POLITICAS := 7
const E_POMDP := 8
const E_AGENTE := 9
const E_JOGOS := 10
const E_PRISIONEIRO := 11
const E_REPETIDO := 12
const E_LEILOES := 13
const E_MECANISMOS := 14
const E_HOJE := 15
const E_FIM := 16

## O mundo 4 por 3 (figura 17.1 do livro). A casa (2,2) é parede.
const SAIDAS := {Vector2i(4, 3): 1.0, Vector2i(4, 2): -1.0}
const ACOES := {"C": Vector2i(0, 1), "B": Vector2i(0, -1), "E": Vector2i(-1, 0), "D": Vector2i(1, 0)}
const LADOS := {"C": ["E", "D"], "B": ["E", "D"], "E": ["C", "B"], "D": ["C", "B"]}
const SETAS := {"C": "↑", "B": "↓", "E": "←", "D": "→"}

## Custos de viver que o jogador pode escolher.
const RECOMPENSAS: Array[float] = [-2.0, -1.0, -0.5, -0.3, -0.1, -0.04, -0.01, 0.1]
const TAREFAS: Array[String] = ["pular", "atalho", "feliz"]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var robo := Node3D.new()
		var corpo := Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4)
		robo.add_child(Kit.caixa(1.6, 1.6, 1.2, corpo, Vector3(0, -0.3, 0)))
		robo.add_child(Kit.caixa(1.1, 0.8, 0.9, corpo, Vector3(0, 0.95, 0)))
		robo.add_child(Kit.caixa(0.7, 0.2, 0.1, Kit.luz(Color("#7fd1c7"), 2.0), Vector3(0, 1.0, 0.47)))
		formas["robo"] = robo
		var moeda := Node3D.new()
		var disco := Kit.cilindro(1.0, 1.0, 0.22, Kit.solido(Color("#e8b84a"), 0.3, 0.25, 0.9), Vector3.ZERO, 28)
		disco.rotation.x = PI / 2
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
		f.rotation.y = sin(t * 0.9) * 0.6


var _indice := 0

# Custo de viver.
var cu_indice := 5
var cu_feitas := {}
var cu_aviso := ""
var _cu_tab := {}
var _placa_cu: Placa

# Iteração de valor.
var it_U := {}
var it_rodada := 0
var it_aviso := ""
var _it_tab := {}
var _placa_it: Placa

# Jogo repetido.
var re_rodada := 0
var re_alice := 0
var re_bob := 0
var re_ultima := 0
var re_sel := 0
var re_hist: Array[Vector2i] = []
var re_aviso := ""
var _placa_re: Placa

# Previsões.
var _politica_previu := false
var _prisioneiro_previu := false
var _leiloes_previu := false
var _politica_depois: Node3D
var _prisioneiro_depois: Node3D
var _leiloes_depois: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 46, 44, 44, 44, 44, 44, 46, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()
	it_U = _utilidades_iniciais()

	_criar_pergunta()
	_criar_mundo()
	_criar_politica()
	_criar_custo()
	_criar_desconto()
	_criar_bellman()
	_criar_iteracao()
	_criar_politicas()
	_criar_pomdp()
	_criar_agente()
	_criar_jogos()
	_criar_prisioneiro()
	_criar_repetido()
	_criar_leiloes()
	_criar_mecanismos()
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


func _texto(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": cor}, {"t": texto, "tam": 40}], largura, pos, {"altura": 240, "centro": true, "borda": cor})


func _num(x: float, casas := 1) -> String:
	var s := ("%." + str(casas) + "f") % x
	return s.replace(".", ",") if Idioma.atual == "pt" else s


func _escondido() -> Node3D:
	var g := Node3D.new()
	_pai.add_child(g)
	return g


# --- O modelo do mundo 4 por 3 ---

func casas() -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for x in range(1, 5):
		for y in range(1, 4):
			if Vector2i(x, y) != Vector2i(2, 2):
				r.append(Vector2i(x, y))
	return r


func _mover(s: Vector2i, a: String) -> Vector2i:
	var n: Vector2i = s + ACOES[a]
	return n if casas().has(n) else s


## Para onde a ação leva: 80% para onde se quer, 10% para cada lado.
func _resultados(s: Vector2i, a: String) -> Dictionary:
	var r := {}
	for par in [[a, 0.8], [LADOS[a][0], 0.1], [LADOS[a][1], 0.1]]:
		var n := _mover(s, par[0])
		r[n] = r.get(n, 0.0) + float(par[1])
	return r


func _esperado(U: Dictionary, s: Vector2i, a: String) -> float:
	var t := 0.0
	var res := _resultados(s, a)
	for n in res:
		t += res[n] * float(U[n])
	return t


func _utilidades_iniciais() -> Dictionary:
	var U := {}
	for s in casas():
		U[s] = SAIDAS.get(s, 0.0)
	return U


## Uma rodada da atualização de Bellman em todas as casas.
func bellman(U: Dictionary, R: float, g: float) -> Dictionary:
	var N := {}
	for s in casas():
		if SAIDAS.has(s):
			N[s] = SAIDAS[s]
			continue
		var melhor := -INF
		for a in ACOES:
			melhor = maxf(melhor, _esperado(U, s, a))
		N[s] = R + g * melhor
	return N


func utilidades(R: float, rodadas := 400) -> Dictionary:
	var g := 1.0 if R < 0.0 else 0.9
	var U := _utilidades_iniciais()
	for i in rodadas:
		U = bellman(U, R, g)
	return U


func politica(U: Dictionary) -> Dictionary:
	var p := {}
	for s in casas():
		if SAIDAS.has(s):
			continue
		var melhor := ""
		var mv := -INF
		for a in ["C", "B", "E", "D"]:
			var v := _esperado(U, s, a)
			if v > mv + 1e-9:
				mv = v
				melhor = a
		p[s] = melhor
	return p


func _pos_casa(o: Vector3, s: Vector2i) -> Vector3:
	return o + Vector3((s.x - 1) * 5.4, (s.y - 1) * 5.4, 0)


## Desenha o tabuleiro e devolve os rótulos de seta e de número de cada casa.
func _tabuleiro(o: Vector3) -> Dictionary:
	var rotulos := {}
	for x in range(1, 5):
		for y in range(1, 4):
			var s := Vector2i(x, y)
			var p := _pos_casa(o, s)
			var cor := Color("#2a3142")
			if s == Vector2i(2, 2):
				cor = Color("#6b6f7e")
			elif SAIDAS.has(s):
				cor = VERDE.darkened(0.35) if SAIDAS[s] > 0 else VERMELHO.darkened(0.35)
			_objeto(Kit.caixa(5.1, 5.1, 0.4, Kit.solido(cor, 0.05, 0.8, 0.0), p))
			if SAIDAS.has(s):
				_texto("+1" if SAIDAS[s] > 0 else "−1", 2.2, Color.WHITE, p + Vector3(0, 0, 0.4))
			elif s != Vector2i(2, 2):
				var seta := _texto("", 2.6, AMARELO, p + Vector3(0, 0.6, 0.4))
				var num := _texto("", 0.95, CLARO, p + Vector3(0, -1.6, 0.4))
				rotulos[s] = [seta, num]
	return rotulos


func _pintar(rotulos: Dictionary, U: Dictionary, numeros: bool) -> void:
	var p := politica(U)
	for s in rotulos:
		rotulos[s][0].text = SETAS[p[s]]
		rotulos[s][1].text = _num(U[s], 3) if numeros else ""


# --- Pergunta, mundo e política ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Decidir hoje, de novo amanhã", 26.0, Vector3(0, 31, -10))
	for i in 5:
		var x := -26.0 + i * 9.0
		_placa([{"t": Idioma.t("decisão %d") % (i + 1), "tam": 38, "forte": true, "cor": AMARELO}], 7.6, Vector3(x, 18, -6), {"altura": 140, "centro": true, "borda": AMARELO})
		if i < 4:
			_texto("→", 2.0, CLARO, Vector3(x + 4.5, 18, -6))
	_placa([{"t": "E quando a decisão de hoje muda as decisões de amanhã?", "tam": 40, "forte": true, "cor": VERMELHO}], 30.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


func _criar_mundo() -> void:
	_abrir(E_MUNDO)
	_titulo("O mundo 4 por 3", 18.0, Vector3(0, 31, -10))
	_tabuleiro(Vector3(-28, 9, -8))
	_texto("início", 1.0, Color.WHITE, Vector3(-28, 7.2, -7.3))
	_placa([
		{"t": "O robô escorrega", "tam": 42, "forte": true, "cor": LARANJA},
		{"t": "80%: para onde quer", "tam": 36},
		{"t": "10%: para cada lado", "tam": 36},
		{"t": "cada passo: −0,04", "tam": 36, "cor": AMARELO},
	], 18.0, Vector3(16, 20, -6), {"altura": 320, "centro": true, "borda": LARANJA})
	_carta("Plano fixo", "chega ao +1 em 33% das vezes", Vector3(16, 8, -6), VERMELHO, 18.0)
	_texto("Exemplo do livro", 1.0, CLARO, Vector3(-20, 4, -7))


func _criar_politica() -> void:
	_abrir(E_POLITICA)
	_titulo("Uma política, não um plano", 24.0, Vector3(0, 31, -10))
	var o := Vector3(-28, 9, -8)
	var rot := _tabuleiro(o)
	_politica_depois = _escondido()
	_pintar(rot, utilidades(-0.04), false)
	for s in rot:
		rot[s][0].visible = false
	# As setas aparecem depois da previsão; até lá, só a casa da pergunta fica marcada.
	var antigo := _pai
	_pai = _politica_depois
	var p := politica(utilidades(-0.04))
	for s in rot:
		_texto(SETAS[p[s]], 2.6, AMARELO, _pos_casa(o, s) + Vector3(0, 0.6, 0.45))
	_pai = antigo
	_objeto(Kit.anel(3.0, 0.2, Kit.luz(VERMELHO, 1.6), _pos_casa(o, Vector2i(3, 1)) + Vector3(0, 0, 0.5))).rotation.x = PI / 2
	_politica_depois.visible = false
	_carta("Política", "uma seta em cada casa", Vector3(16, 20, -6), AMARELO, 18.0)
	_carta("Processo de decisão de Markov", "escorregões, recompensas, estado visível", Vector3(16, 9, -6), AZUL, 18.0)


# --- Custo de viver (desafio) ---

func _criar_custo() -> void:
	_abrir(E_CUSTO)
	_titulo("O custo de viver", 18.0, Vector3(0, 31, -10))
	_cu_tab = _tabuleiro(Vector3(-28, 9, -8))
	_placa_cu = _placa([""], 18.0, Vector3(16, 15, -6), {"altura": 520, "centro": true, "borda": AMARELO})
	_atualizar_cu()


func _tarefas_cumpridas(p: Dictionary) -> Array[String]:
	var r: Array[String] = []
	if p[Vector2i(3, 2)] == "D":
		r.append("pular")
	if p[Vector2i(3, 1)] == "C" and p[Vector2i(3, 2)] == "C":
		r.append("atalho")
	if p[Vector2i(3, 3)] == "C":
		r.append("feliz")
	return r


func _atualizar_cu() -> void:
	var U := utilidades(RECOMPENSAS[cu_indice])
	_pintar(_cu_tab, U, false)
	var nomes := {"pular": "Pular no −1 de propósito", "atalho": "Pegar o atalho perigoso", "feliz": "Nunca querer sair"}
	var linhas: Array = [{"t": Idioma.t("Cada passo: %s") % _num(RECOMPENSAS[cu_indice], 2), "tam": 46, "forte": true, "cor": AMARELO}]
	for t in TAREFAS:
		var feita := cu_feitas.has(t)
		linhas.append({"t": ("● " if feita else "○ ") + Idioma.t(nomes[t]), "tam": 36, "forte": feita, "cor": VERDE if feita else Color.WHITE})
	linhas.append({"t": "← mais caro   mais barato →", "tam": 32, "cor": CLARO})
	_escrever(_placa_cu, linhas)


func _tecla_cu(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A, KEY_DOWN, KEY_S:
			cu_indice = maxi(0, cu_indice - 1)
		KEY_RIGHT, KEY_D, KEY_UP, KEY_W:
			cu_indice = mini(RECOMPENSAS.size() - 1, cu_indice + 1)
		_:
			return false
	var p := politica(utilidades(RECOMPENSAS[cu_indice]))
	var novas := 0
	for t in _tarefas_cumpridas(p):
		if not cu_feitas.has(t):
			cu_feitas[t] = true
			novas += 1
	if novas > 0:
		efeito.emit("acerto")
	var r := RECOMPENSAS[cu_indice]
	if r <= -1.6:
		cu_aviso = Idioma.t("A vida está tão ruim que qualquer saída serve, até o −1.")
	elif r < -0.08:
		cu_aviso = Idioma.t("A vida está ruim: o robô arrisca o atalho para sair logo.")
	elif r < 0.0:
		cu_aviso = Idioma.t("A vida está só um pouco ruim: o robô não arrisca nada.")
	else:
		cu_aviso = Idioma.t("A vida está boa: o robô bate na parede para nunca sair.")
	_atualizar_cu()
	return cu_feitas.size() >= TAREFAS.size()


func _texto_cu() -> String:
	var fim := cu_aviso if cu_aviso != "" else Idioma.t("← e →: mudar a recompensa de cada passo. Siga as tarefas do painel.")
	return Idioma.t("Faça as três tarefas mudando o custo de viver.") + "\n" + fim


# --- Desconto e Bellman ---

func _criar_desconto() -> void:
	_abrir(E_DESCONTO)
	_titulo("Hoje vale mais que amanhã", 24.0, Vector3(0, 31, -10))
	for i in 8:
		var h := 12.0 * pow(0.9, i)
		_objeto(Kit.caixa(2.4, h, 0.6, Kit.solido(AMARELO.darkened(0.25), 0.1, 0.6, 0.0), Vector3(-28 + i * 3.2, 5 + h / 2.0, -8)))
		_texto(_num(pow(0.9, i), 2), 0.9, Color.WHITE, Vector3(-28 + i * 3.2, 6 + h, -7.5))
	_texto("o mesmo prêmio, um passo mais tarde de cada vez", 1.0, CLARO, Vector3(-17, 2.6, -7))
	_carta("Fator de desconto 0,9", "como juros de cerca de 11%", Vector3(16, 20, -6), AMARELO, 20.0)
	_carta("Sem desconto", "um caminho infinito pode somar infinito", Vector3(16, 9, -6), LARANJA, 20.0)


func _criar_bellman() -> void:
	_abrir(E_BELLMAN)
	_titulo("A equação de Bellman", 22.0, Vector3(0, 31, -10))
	var rot := _tabuleiro(Vector3(-28, 9, -8))
	_pintar(rot, utilidades(-0.04), true)
	_placa([
		{"t": "U(casa) =", "tam": 40, "forte": true, "cor": AMARELO},
		{"t": "recompensa + melhor próxima esperada", "tam": 36},
	], 20.0, Vector3(16, 20, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	_carta("Richard Bellman", "1957, programação dinâmica", Vector3(16, 9, -6), AZUL, 20.0)


# --- Iteração de valor (desafio) ---

func _criar_iteracao() -> void:
	_abrir(E_ITERACAO)
	_titulo("A iteração de valor", 20.0, Vector3(0, 31, -10))
	_it_tab = _tabuleiro(Vector3(-28, 9, -8))
	_placa_it = _placa([""], 18.0, Vector3(16, 15, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_it()


func _atualizar_it() -> void:
	_pintar(_it_tab, it_U, true)
	_escrever(_placa_it, [
		{"t": Idioma.t("Rodada: %d") % it_rodada, "tam": 46, "forte": true, "cor": AMARELO},
		{"t": "Enter: mais uma rodada", "tam": 36},
		{"t": "↑: parar, as setas já estão certas", "tam": 36},
	])


func _tecla_it(tecla: Key) -> bool:
	match tecla:
		KEY_ENTER, KEY_KP_ENTER:
			it_U = bellman(it_U, -0.04, 1.0)
			it_rodada += 1
			it_aviso = ""
		KEY_UP, KEY_W:
			var otima := politica(utilidades(-0.04))
			var agora := politica(it_U)
			if agora == otima:
				_atualizar_it()
				return true
			for s in casas():
				if otima.has(s) and agora[s] != otima[s]:
					it_aviso = Idioma.t("Ainda não: a seta da casa (%d,%d) ainda vai mudar. Faça mais rodadas.") % [s.x, s.y]
					break
			efeito.emit("erro")
		_:
			return false
	_atualizar_it()
	return false


func _texto_it() -> String:
	var fim := it_aviso if it_aviso != "" else Idioma.t("Enter: mais uma rodada. ↑: parar, as setas já estão certas.")
	return Idioma.t("Pare quando as setas não forem mais mudar.") + "\n" + fim


# --- Políticas, POMDP e agente ---

func _criar_politicas() -> void:
	_abrir(E_POLITICAS)
	_titulo("A iteração de política", 22.0, Vector3(0, 31, -10))
	_carta("Avaliar", "quanto vale esta política?", Vector3(-17, 20, -6), AZUL, 20.0)
	_carta("Melhorar", "trocar cada seta pela melhor", Vector3(17, 20, -6), VERDE, 20.0)
	_texto("repetir", 1.4, CLARO, Vector3(0, 20, -6))
	_placa([{"t": "Quem não pretende pular do penhasco não precisa calcular o valor exato de cair", "tam": 38, "forte": true, "cor": AMARELO}], 32.0, Vector3(0, 8, -6), {"altura": 220, "centro": true, "borda": AMARELO})


func _criar_pomdp() -> void:
	_abrir(E_POMDP)
	_titulo("Sem saber onde está", 20.0, Vector3(0, 31, -10))
	# Um tabuleiro com discos: a crença do robô em cada casa.
	var o := Vector3(-28, 9, -8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for s in casas():
		var p := _pos_casa(o, s)
		_objeto(Kit.caixa(5.1, 5.1, 0.4, Kit.solido(Color("#2a3142"), 0.05, 0.8, 0.0), p))
		if not SAIDAS.has(s):
			var r := 0.4 + 1.6 * pow(rng.randf(), 2)
			var d := Kit.cilindro(r, r, 0.2, Kit.solido(AZUL, 0.2, 0.6, 0.0), p + Vector3(0, 0, 0.4), 18)
			d.rotation.x = PI / 2
			_objeto(d)
	_objeto(Kit.caixa(5.1, 5.1, 0.4, Kit.solido(Color("#6b6f7e")), _pos_casa(o, Vector2i(2, 2))))
	_texto("disco: chance de estar ali", 1.0, CLARO, Vector3(-20, 4.6, -7))
	_carta("Lembra do guarda?", "portal 15: estado de crença", Vector3(16, 21, -6), AZUL, 18.0)
	_carta("Às vezes, olhar", "é a melhor ação", Vector3(16, 10, -6), VERDE, 18.0)


func _criar_agente() -> void:
	_abrir(E_AGENTE)
	_titulo("Olhar alguns passos à frente", 26.0, Vector3(0, 31, -10))
	# Uma árvore pequena: decisões (triângulos) e chances (círculos).
	var raiz := Vector3(-14, 24, -8)
	_objeto(Kit.cilindro(0.0, 1.4, 1.6, Kit.solido(AMARELO), raiz, 3))
	for i in 2:
		var c := raiz + Vector3(-7 + i * 14, -7, 0)
		_objeto(Kit.esfera(1.0, Kit.solido(AZUL), c, 12))
		for k in 2:
			var f := c + Vector3(-3.5 + k * 7, -7, 0)
			_objeto(Kit.cilindro(0.0, 1.0, 1.2, Kit.solido(AMARELO), f, 3))
	_texto("máximo nas decisões, média nas chances", 1.1, CLARO, Vector3(-14, 4, -7))
	_carta("Lembra do portal 5?", "o expectiminimax", Vector3(16, 21, -6), LARANJA, 18.0)
	_carta("Rede de decisão dinâmica", "portais 15 e 16 juntos", Vector3(16, 10, -6), VERDE, 18.0)


# --- Jogos, prisioneiro e repetido (desafio) ---

func _criar_jogos() -> void:
	_abrir(E_JOGOS)
	_titulo("Quando há outros agentes", 24.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Par ou ímpar do livro", "tam": 42, "forte": true, "cor": AMARELO},
		{"t": "1 dedo e 1 dedo: par ganha 2", "tam": 34},
		{"t": "1 e 2: ímpar ganha 3", "tam": 34},
		{"t": "2 e 2: par ganha 4", "tam": 34},
	], 22.0, Vector3(-16, 18, -6), {"altura": 320, "centro": true, "borda": AMARELO})
	_carta("Estratégia mista", "1 dedo com chance de 7 em 12", Vector3(16, 21, -6), VERDE, 20.0)
	_carta("Valor do jogo", "o par perde 1/12 por partida", Vector3(16, 10, -6), LARANJA, 20.0)


func _criar_prisioneiro() -> void:
	_abrir(E_PRISIONEIRO)
	_titulo("O dilema do prisioneiro", 22.0, Vector3(0, 31, -10))
	var celulas := [
		["Os dois testemunham", "5 e 5 anos", Vector2(-20, 20)], ["Alice testemunha", "Alice 0, Bob 10", Vector2(-2, 20)],
		["Bob testemunha", "Alice 10, Bob 0", Vector2(-20, 10)], ["Os dois calados", "1 e 1 ano", Vector2(-2, 10)],
	]
	var placas: Array[Placa] = []
	for c in celulas:
		placas.append(_carta(c[0], c[1], Vector3(c[2].x, c[2].y, -6), CLARO, 16.0))
	_prisioneiro_depois = _escondido()
	var antigo := _pai
	_pai = _prisioneiro_depois
	var anel := Kit.anel(8.6, 0.12, Kit.luz(VERMELHO, 0.9), Vector3(-20, 20, -5.6))
	anel.rotation.x = PI / 2
	anel.scale = Vector3(1.0, 1.0, 0.42)
	_objeto(anel)
	_carta("Equilíbrio de Nash", "testemunhar é dominante", Vector3(21, 20, -6), VERMELHO, 18.0)
	_carta("Melhor para os dois", "ficar calado, mas não se sustenta", Vector3(21, 10, -6), VERDE, 18.0)
	_pai = antigo
	_prisioneiro_depois.visible = false


func _criar_repetido() -> void:
	_abrir(E_REPETIDO)
	_titulo("O jogo repetido", 18.0, Vector3(0, 31, -10))
	_placa_re = _placa([""], 34.0, Vector3(-2, 15, -6), {"altura": 480, "centro": true, "borda": AMARELO})
	_atualizar_re()


## Anos de prisão para Alice e Bob: 0 = calado, 1 = testemunha.
func anos(a: int, b: int) -> Vector2i:
	if a == 1 and b == 1:
		return Vector2i(5, 5)
	if a == 1:
		return Vector2i(0, 10)
	if b == 1:
		return Vector2i(10, 0)
	return Vector2i(1, 1)


func _atualizar_re() -> void:
	var linhas: Array = [{"t": Idioma.t("Rodada %d de 6") % mini(re_rodada + 1, 6), "tam": 44, "forte": true, "cor": AMARELO}]
	var hist_a := ""
	var hist_b := ""
	for h in re_hist:
		hist_a += ("T " if h.x == 1 else "C ")
		hist_b += ("T " if h.y == 1 else "C ")
	linhas.append({"t": Idioma.t("Alice: %s") % (hist_a if hist_a != "" else "—"), "tam": 38})
	linhas.append({"t": Idioma.t("Bob: %s") % (hist_b if hist_b != "" else "—"), "tam": 38})
	linhas.append({"t": "C = calado   T = testemunhou", "tam": 30, "cor": CLARO})
	linhas.append({"t": Idioma.t("Anos de Alice: %d (máximo 6)") % re_alice, "tam": 40, "forte": true, "cor": VERDE if re_alice <= 6 else VERMELHO})
	for k in 2:
		var nome := "1. Ficar calada" if k == 0 else "2. Testemunhar"
		linhas.append({"t": ("▶ " if k == re_sel else "") + Idioma.t(nome), "tam": 38, "forte": k == re_sel, "cor": AMARELO if k == re_sel else Color.WHITE})
	_escrever(_placa_re, linhas)


func _jogar_re(a: int) -> bool:
	var b := re_ultima
	var r := anos(a, b)
	re_alice += r.x
	re_bob += r.y
	re_hist.append(Vector2i(a, b))
	re_ultima = a
	re_rodada += 1
	if re_alice > 6:
		re_aviso = Idioma.t("Ainda não: Alice já tem %d anos. Bob copia o que você fez na rodada anterior: depois de uma traição, ele também trai. Recomeçando.") % re_alice
		re_rodada = 0
		re_alice = 0
		re_bob = 0
		re_ultima = 0
		re_hist.clear()
		efeito.emit("erro")
		return false
	if re_rodada >= 6:
		return true
	re_aviso = Idioma.t("Bob ficou calado.") if b == 0 else Idioma.t("Bob testemunhou, como você na rodada anterior.")
	return false


func _tecla_re(tecla: Key) -> bool:
	var r := false
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W, KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			re_sel = 1 - re_sel
		KEY_ENTER, KEY_KP_ENTER:
			r = _jogar_re(re_sel)
		KEY_1, KEY_KP_1:
			re_sel = 0
			r = _jogar_re(0)
		KEY_2, KEY_KP_2:
			re_sel = 1
			r = _jogar_re(1)
	_atualizar_re()
	return r


func _texto_re() -> String:
	var fim := re_aviso if re_aviso != "" else Idioma.t("Tecla 1: ficar calada. Tecla 2: testemunhar. Ou setas e Enter.")
	return Idioma.t("Seis rodadas contra o olho por olho, com no máximo seis anos.") + "\n" + fim


# --- Leilões, mecanismos, hoje e fim ---

func _criar_leiloes() -> void:
	_abrir(E_LEILOES)
	_titulo("Leilões", 14.0, Vector3(0, 31, -10))
	var lances := [["Ana", 100], ["Bia", 80], ["Caio", 60]]
	for i in 3:
		var h: float = lances[i][1] * 0.15
		_objeto(Kit.caixa(3.0, h, 0.6, Kit.solido(AMARELO.darkened(0.2) if i == 0 else AZUL.darkened(0.35), 0.1, 0.6, 0.0), Vector3(-26 + i * 6.0, 5 + h / 2.0, -8)))
		_texto("%s: %d" % [lances[i][0], lances[i][1]], 1.0, Color.WHITE, Vector3(-26 + i * 6.0, 6 + h, -7.5))
	_texto("Ana ganha e paga 80, o segundo lance", 1.1, AMARELO, Vector3(-20, 2.6, -7))
	_carta("Leilão inglês", "os lances sobem até sobrar um", Vector3(14, 22, -6), AZUL, 22.0)
	_leiloes_depois = _escondido()
	var antigo := _pai
	_pai = _leiloes_depois
	_carta("Vickrey: dizer a verdade", "é a estratégia dominante", Vector3(14, 11, -6), VERDE, 22.0)
	_pai = antigo
	_leiloes_depois.visible = false


func _criar_mecanismos() -> void:
	_abrir(E_MECANISMOS)
	_titulo("Regras mal feitas", 20.0, Vector3(0, 31, -10))
	_carta("Alemanha, 1999", "18,18 milhões + 10% = 20: um recado", Vector3(-17, 21, -6), LARANJA, 22.0)
	_carta("Tragédia dos bens comuns", "todos poluem: −104; ninguém: −10", Vector3(17, 21, -6), VERMELHO, 22.0)
	_carta("Imposto sobre o carbono", "cobrar pelo uso do bem comum", Vector3(17, 10, -6), VERDE, 22.0)
	_carta("Vickrey-Clarke-Groves", "cada um paga o que tira dos outros", Vector3(-17, 10, -6), AZUL, 22.0)


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_carta("Libratus, 2017", "vence profissionais de pôquer a dois", Vector3(-22, 21, -6), AZUL, 18.0)
	_carta("Pluribus, 2019", "vence em mesas de seis", Vector3(0, 21, -6), VIOLETA, 18.0)
	_carta("Nobel de 2020", "Milgrom e Wilson: leilões", Vector3(22, 21, -6), AMARELO, 18.0)
	_carta("Processos de decisão de Markov", "a base do aprendizado por reforço (capítulo 21)", Vector3(0, 9, -6), VERDE, 30.0)


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O próximo passo", 18.0, Vector3(0, 31, -10))
	var cartas := [["Política", "uma seta por casa", AMARELO], ["Bellman", "utilidades que se espalham", AZUL], ["Crenças", "agir sem ver tudo", VERDE], ["Jogos", "equilíbrios e regras", LARANJA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E se o agente precisar aprender com exemplos?", "tam": 42, "forte": true, "cor": VERMELHO}], 30.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_CUSTO:
			return _texto_cu()
		E_ITERACAO:
			return _texto_it()
		E_REPETIDO:
			return _texto_re()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_CUSTO:
			return _tecla_cu(tecla)
		E_ITERACAO:
			return _tecla_it(tecla)
		E_REPETIDO:
			return _tecla_re(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_POLITICA:
			_politica_previu = true
		E_PRISIONEIRO:
			_prisioneiro_previu = true
		E_LEILOES:
			_leiloes_previu = true


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_politica_depois.visible = _politica_previu or _indice > E_POLITICA
	_prisioneiro_depois.visible = _prisioneiro_previu or _indice > E_PRISIONEIRO
	_leiloes_depois.visible = _leiloes_previu or _indice > E_LEILOES

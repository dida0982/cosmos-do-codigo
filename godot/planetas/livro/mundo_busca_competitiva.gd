class_name MundoBuscaCompetitiva
extends MundoEstacoes
## Planeta do livro, portal 5: pela primeira vez, alguém joga contra você.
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
const CREME := Color("#efe3c8")

const E_ADVERSARIO := 0
const E_PARTIDA := 1
const E_JOGO := 2
const E_EOU := 3
const E_MINIMAX := 4
const E_MINIMAX_NOME := 5
const E_TESOURA := 6
const E_ALFABETA := 7
const E_TRANSPOSICAO := 8
const E_HORIZONTE := 9
const E_ALEM := 10
const E_REVANCHE := 11
const E_TABELAS := 12
const E_DADOS := 13
const E_NEBLINA := 14
const E_HOJE := 15
const E_FIM := 16

## A árvore própria do minimax e da tesoura. A simulação está nas fontes: minimax 6, alfa-beta com 7 folhas.
const FOLHAS: Array[Array] = [[7, 11, 6], [3, 9, 10], [9, 12, 4]]
## O mesmo jogo, com a melhor resposta do terceiro caminho em primeiro lugar: 5 folhas.
const FOLHAS_ORDENADAS: Array[Array] = [[7, 11, 6], [3, 9, 10], [4, 9, 12]]
const LINHAS: Array[Array] = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]]
## Profundidade da IA: 9 enxerga a partida inteira. 1 olha só a própria jogada e usa a avaliação.
const PROF_COMPLETA := 9
const PROF_MIOPE := 1
const ESPERA_NOVA_PARTIDA := 2.4

static var _memo_completo := {}
static var _memo_revanche := {}


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var posicao := Node3D.new()
		for i in 9:
			var x := (i % 3 - 1) * 0.95
			var y := (1 - int(i / 3.0)) * 0.95
			var cor := MundoBuscaCompetitiva.AZUL if i == 4 else (MundoBuscaCompetitiva.LARANJA if i == 0 else MundoBuscaCompetitiva.CLARO)
			posicao.add_child(Kit.caixa(0.8, 0.8, 0.3, Kit.luz(cor, 1.3), Vector3(x, y + 1.0, 0)))
		formas["posicao"] = posicao
		var arvore := Node3D.new()
		arvore.add_child(Kit.cilindro(0.0, 1.0, 1.6, Kit.luz(MundoBuscaCompetitiva.AZUL, 1.6), Vector3(0, 0.9, 0), 16))
		arvore.add_child(Kit.cilindro(0.7, 0.0, 1.1, Kit.luz(MundoBuscaCompetitiva.VIOLETA, 1.6), Vector3(-1.1, -0.6, 0), 16))
		arvore.add_child(Kit.cilindro(0.7, 0.0, 1.1, Kit.luz(MundoBuscaCompetitiva.VIOLETA, 1.6), Vector3(1.1, -0.6, 0), 16))
		formas["arvore"] = arvore
		var valor := Node3D.new()
		valor.add_child(Kit.esfera(1.1, Kit.luz(MundoBuscaCompetitiva.AMARELO, 1.7)))
		valor.add_child(Kit.anel(1.7, 0.08, Kit.luz(Color.WHITE, 1.2), Vector3.ZERO, 40))
		formas["valor"] = valor
		var peca := Node3D.new()
		peca.add_child(Kit.cilindro(0.5, 1.0, 1.4, Kit.solido(MundoBuscaCompetitiva.CREME, 0.4), Vector3(0, 0.2, 0), 16))
		peca.add_child(Kit.esfera(0.62, Kit.luz(Color.WHITE, 1.3), Vector3(0, 1.3, 0), 12))
		formas["tabuleiro"] = peca
		var dado := Node3D.new()
		dado.add_child(Kit.caixa(1.8, 1.8, 1.8, Kit.solido(Color.WHITE, 0.3, 0.4, 0.1), Vector3(0, 0.5, 0)))
		for p in [Vector3(-0.45, 0.95, 0.91), Vector3(0.45, 0.05, 0.91), Vector3(0, 0.5, 0.91)]:
			dado.add_child(Kit.esfera(0.18, Kit.luz(MundoBuscaCompetitiva.VERMELHO, 1.4), p, 8))
		formas["dados"] = dado
		# Igual ao jogador dos oito fantasmas do portal 4: o objeto volta igual.
		var fantasma := Kit.esfera(1.4, Kit.solido(Color(MundoBuscaCompetitiva.VIOLETA, 0.55), 0.6))
		(fantasma.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		formas["fantasmas"] = fantasma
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
		if atual == "valor":
			f.get_child(1).rotation = Vector3(t * 1.3, t * 0.8, 0)
		if atual == "dados":
			f.rotation = Vector3(t * 0.7, t * 1.1, 0)


## Um tabuleiro de jogo da velha com uma IA do outro lado.
class Velha:
	extends RefCounted
	var t: Array = []
	var cursor := 4
	var prof := 9
	var derrotas := 0
	var empates := 0
	var espera := 0.0
	var aviso := ""
	var dica := ""
	var dica_casa := -1
	var casas: Array[MeshInstance3D] = []
	var marcas: Array[Node3D] = []
	var centro := Vector3.ZERO
	var tam := 5.0
	var vitorias := 0

	func limpar() -> void:
		t = ["", "", "", "", "", "", "", "", ""]
		cursor = 4


var _indice := 0
var _jornada: Node
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Partida e revanche.
var partida: Velha
var revanche: Velha
var _placa_partida: Placa
var _placa_revanche: Placa

# Minimax.
var mm_etapa := 0
var mm_sel := 0
var mm_aviso := ""
var _arvore_mm: Dictionary
var _seletor: MeshInstance3D

# Tesoura.
var te_caminho := 0
var te_folha := 0
var te_sel := 0
var _te_cursor: Node3D
var te_vistos := 0
var te_alfa := -1000
var te_min := 1000
var te_cortou := false
var te_aviso := ""
var te_espera := 0.0
var te_estado: Array = []
var _arvore_te: Dictionary
var _placa_tesoura: Placa

# Horizonte.
var _torre: Node3D
var _peao: Node3D
var _bispo: Node3D
var _torre_alem: Node3D
var _bispo_alem: Node3D
var _placa_alem: Placa

# Dados.
var dados_trocado := false
var _rotulo_quatro: Label3D
var _placa_dados: Placa
var _setas_dados: Array[MeshInstance3D] = []
var _dados_nos: Array[Node3D] = []

# Neblina.
var _fantasmas: Array[MeshInstance3D] = []


func _init(def: Dictionary) -> void:
	_memo_completo.clear()
	_memo_revanche.clear()
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 40, 46, 46, 44, 44, 44, 46, 46, 44, 44, 40, 44, 46, 46, 46, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_adversario()
	_criar_partida()
	_criar_jogo()
	_criar_e_ou()
	_criar_minimax()
	_criar_minimax_nome()
	_criar_tesoura()
	_criar_alfa_beta()
	_criar_transposicao()
	_criar_horizonte()
	_criar_alem()
	_criar_revanche()
	_criar_tabelas()
	_criar_dados()
	_criar_neblina()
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


## Texto com altura fixa no mundo, para poder trocar o conteúdo sem mudar o tamanho das letras.
func _numero(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


# --- Regras do jogo da velha ---

static func vencedor(t: Array) -> String:
	for l in LINHAS:
		if t[l[0]] != "" and t[l[0]] == t[l[1]] and t[l[1]] == t[l[2]]:
			return t[l[0]]
	return ""


static func cheio(t: Array) -> bool:
	return not t.has("")


static func colocar(t: Array, casa: int, peca: String) -> Array:
	var novo := t.duplicate()
	novo[casa] = peca
	return novo


## A função de avaliação do exercício 5.9: 3·X2 + X1 − (3·O2 + O1).
static func avaliar(t: Array) -> int:
	var total := 0
	for l in LINHAS:
		var x := 0
		var o := 0
		for c in l:
			if t[c] == "X":
				x += 1
			elif t[c] == "O":
				o += 1
		if o == 0 and x > 0 and x < 3:
			total += 3 if x == 2 else 1
		if x == 0 and o > 0 and o < 3:
			total -= 3 if o == 2 else 1
	return total


## Vitória vale mais quanto mais cedo ela vem. Assim, a IA não demora para vencer.
static func _valor_final(t: Array) -> Variant:
	var w := vencedor(t)
	var n := 9 - t.count("")
	if w == "X":
		return 100 - n
	if w == "O":
		return -(100 - n)
	if cheio(t):
		return 0
	return null


## O minimax completo, com memória: X é MAX, a bolinha é MIN.
static func valor_completo(t: Array, vez: String) -> int:
	var chave := ",".join(PackedStringArray(t)) + vez
	if _memo_completo.has(chave):
		return _memo_completo[chave]
	var fim: Variant = _valor_final(t)
	var v: int
	if fim != null:
		v = fim
	else:
		v = -1000 if vez == "X" else 1000
		for i in 9:
			if t[i] == "":
				var filho := valor_completo(colocar(t, i, vez), "O" if vez == "X" else "X")
				v = maxi(v, filho) if vez == "X" else mini(v, filho)
	_memo_completo[chave] = v
	return v


## O minimax com corte: na profundidade 0, usa a função de avaliação no lugar do fim da partida.
static func valor_limitado(t: Array, vez: String, prof: int) -> int:
	var fim: Variant = _valor_final(t)
	if fim != null:
		return fim
	if prof == 0:
		return avaliar(t)
	var v := -1000 if vez == "X" else 1000
	for i in 9:
		if t[i] == "":
			var filho := valor_limitado(colocar(t, i, vez), "O" if vez == "X" else "X", prof - 1)
			v = maxi(v, filho) if vez == "X" else mini(v, filho)
	return v


## A jogada da IA: o menor valor. Em empate, a primeira casa livre. As simulações das fontes usam a mesma regra.
static func jogada_ia(t: Array, prof: int) -> int:
	var melhor := 100000
	var casa := -1
	for i in 9:
		if t[i] == "":
			var depois := colocar(t, i, "O")
			var v := valor_completo(depois, "X") if prof >= PROF_COMPLETA else valor_limitado(depois, "X", prof - 1)
			if v < melhor:
				melhor = v
				casa = i
	return casa


## Contra a IA míope, o melhor que X consegue garantir: 1 vence, 0 empata, -1 perde.
static func resultado_revanche(t: Array) -> int:
	var chave := ",".join(PackedStringArray(t))
	if _memo_revanche.has(chave):
		return _memo_revanche[chave]
	var w := vencedor(t)
	var r := -2
	if w == "X":
		r = 1
	elif w == "O":
		r = -1
	elif cheio(t):
		r = 0
	else:
		for i in 9:
			if t[i] != "":
				continue
			var depois := colocar(t, i, "X")
			var res := 0
			if vencedor(depois) == "X":
				res = 1
			elif not cheio(depois):
				res = resultado_revanche(colocar(depois, jogada_ia(depois, PROF_MIOPE), "O"))
			r = maxi(r, res)
	_memo_revanche[chave] = r
	return r


## A casa que leva à vitória contra a IA míope, ou -1. É a dica do terceiro degrau.
static func casa_vencedora(t: Array) -> int:
	for i in 9:
		if t[i] != "":
			continue
		var depois := colocar(t, i, "X")
		if vencedor(depois) == "X":
			return i
		if cheio(depois):
			continue
		if resultado_revanche(colocar(depois, jogada_ia(depois, PROF_MIOPE), "O")) == 1:
			return i
	return -1


## Para o teste automático: a casa que garante ao menos o empate contra a IA completa.
static func casa_segura(t: Array) -> int:
	var melhor := -100000
	var casa := -1
	for i in 9:
		if t[i] == "":
			var v := valor_completo(colocar(t, i, "X"), "O")
			if v > melhor:
				melhor = v
				casa = i
	return casa


# --- Desenho do jogo da velha ---

func _marca(peca: String, tam: float) -> Node3D:
	var g := Node3D.new()
	if peca == "X":
		for angulo in [PI / 4.0, -PI / 4.0]:
			var barra := Kit.caixa(tam * 0.78, tam * 0.15, 0.5, Kit.luz(AZUL, 1.7))
			barra.rotation.z = angulo
			g.add_child(barra)
	elif peca == "O":
		g.add_child(Kit.anel(tam * 0.3, tam * 0.065, Kit.luz(LARANJA, 1.7), Vector3.ZERO, 40))
	return g


func _pos_casa(centro: Vector3, tam: float, i: int) -> Vector3:
	return centro + Vector3((i % 3 - 1) * tam, (1 - int(i / 3.0)) * tam, 0)


## Um tabuleiro pequeno e fixo, para árvores e exemplos.
func _mini_velha(centro: Vector3, tam: float, t: Array, destaque := -1) -> Node3D:
	var g := Node3D.new()
	g.position = centro
	for i in 9:
		var cor := Color("#2d3550") if i != destaque else Color("#5a4a1c")
		g.add_child(Kit.caixa(tam * 0.92, tam * 0.92, 0.3, Kit.solido(cor, 0.2, 0.7, 0.05), _pos_casa(Vector3.ZERO, tam, i)))
		if t[i] != "":
			var m := _marca(t[i], tam)
			m.position = _pos_casa(Vector3.ZERO, tam, i) + Vector3(0, 0, 0.4)
			g.add_child(m)
	_objeto(g)
	return g


func _velha_nova(centro: Vector3, tam: float, prof: int) -> Velha:
	var v := Velha.new()
	v.centro = centro
	v.tam = tam
	v.prof = prof
	v.limpar()
	for i in 9:
		var casa := Kit.caixa(tam * 0.92, tam * 0.92, 0.4, Kit.solido(Color("#2d3550"), 0.2, 0.7, 0.05), _pos_casa(centro, tam, i))
		_objeto(casa)
		v.casas.append(casa)
		var m := Node3D.new()
		m.position = _pos_casa(centro, tam, i) + Vector3(0, 0, 0.5)
		_objeto(m)
		v.marcas.append(m)
	_velha_desenhar(v)
	return v


func _velha_desenhar(v: Velha) -> void:
	for i in 9:
		var material: StandardMaterial3D = v.casas[i].material_override
		var cor := Color("#2d3550")
		if i == v.dica_casa:
			cor = Color("#1f6b45")
		if i == v.cursor and v.espera <= 0.0:
			cor = Color("#7a6222")
		material.albedo_color = cor
		material.emission = cor
		for f in v.marcas[i].get_children():
			v.marcas[i].remove_child(f)
			f.queue_free()
		if v.t[i] != "":
			v.marcas[i].add_child(_marca(v.t[i], v.tam))


func _tecla_velha(v: Velha, tecla: Key) -> bool:
	if v.espera > 0.0:
		return false
	var linha := int(v.cursor / 3.0)
	var coluna := v.cursor % 3
	match tecla:
		KEY_LEFT, KEY_A:
			coluna = maxi(0, coluna - 1)
		KEY_RIGHT, KEY_D:
			coluna = mini(2, coluna + 1)
		KEY_UP, KEY_W:
			linha = maxi(0, linha - 1)
		KEY_DOWN, KEY_S:
			linha = mini(2, linha + 1)
		KEY_ENTER, KEY_KP_ENTER:
			return _jogar_x(v)
		_:
			return false
	v.cursor = linha * 3 + coluna
	_velha_desenhar(v)
	return false


func _jogar_x(v: Velha) -> bool:
	if v.t[v.cursor] != "":
		v.aviso = "Essa casa já está ocupada. Escolha outra."
		efeito.emit("erro")
		return false
	v.aviso = ""
	v.t[v.cursor] = "X"
	if vencedor(v.t) == "X":
		return _velha_fim(v, "X")
	if cheio(v.t):
		return _velha_fim(v, "empate")
	v.t[jogada_ia(v.t, v.prof)] = "O"
	if vencedor(v.t) == "O":
		return _velha_fim(v, "O")
	if cheio(v.t):
		return _velha_fim(v, "empate")
	if v.prof == PROF_MIOPE and v.derrotas + v.empates >= 3:
		v.dica_casa = casa_vencedora(v.t)
	_velha_desenhar(v)
	return false


func _velha_fim(v: Velha, resultado: String) -> bool:
	v.dica_casa = -1
	var venceu := resultado == "X" or (v.prof == PROF_COMPLETA and resultado == "empate")
	if venceu:
		if resultado == "X":
			v.vitorias += 1
		v.cursor = -1
		_velha_desenhar(v)
		return true
	if resultado == "O":
		v.derrotas += 1
	else:
		v.empates += 1
	efeito.emit("erro")
	v.espera = ESPERA_NOVA_PARTIDA
	if v.prof == PROF_COMPLETA:
		v.aviso = "A IA venceu: ela olhou todas as partidas possíveis. Um tabuleiro novo já vem."
		if v.derrotas >= 2:
			v.dica = "Dica: quando a IA tiver duas em linha, bloqueie a terceira casa."
	else:
		var falhas := v.derrotas + v.empates
		v.aviso = ("Empate. " if resultado == "empate" else "A IA venceu. ") + "Um tabuleiro novo já vem."
		# A dica fica na tela também na partida seguinte.
		if falhas == 1:
			v.dica = "Dica: duas ameaças ao mesmo tempo. A IA só consegue bloquear uma."
		elif falhas == 2:
			v.dica = "Dica: comece por um canto e procure montar duas linhas com dois X."
		else:
			v.dica = "Dica: siga as casas verdes. Elas levam à vitória contra esta IA."
	_velha_desenhar(v)
	return false


func _velha_tempo(v: Velha, dt: float) -> void:
	if v.espera <= 0.0:
		return
	v.espera -= dt
	if v.espera <= 0.0:
		v.espera = 0.0
		v.limpar()
		v.aviso = ""
		if v.prof == PROF_MIOPE and v.derrotas + v.empates >= 3:
			v.dica_casa = casa_vencedora(v.t)
		_velha_desenhar(v)
		_dica_suja = true


func _texto_velha(v: Velha, padrao: String) -> String:
	var placar := "Derrotas: %d" % v.derrotas if v.prof == PROF_COMPLETA else "Derrotas: %d. Empates: %d" % [v.derrotas, v.empates]
	var texto := "%s\n%s" % [placar, v.aviso if v.aviso != "" else padrao]
	return texto + ("\n" + v.dica if v.dica != "" else "")


# --- Alguém do outro lado ---

func _criar_adversario() -> void:
	_abrir(E_ADVERSARIO)
	_titulo("Alguém do outro lado", 26.0, Vector3(0, 30, -10))
	_mini_velha(Vector3(0, 15, -8), 4.2, ["", "", "", "", "", "", "", "", ""])
	_placa([{"t": "Até o portal 4", "tam": 58, "forte": true, "cor": CLARO}, {"t": "O mundo escolhia ao acaso.", "tam": 50}], 24.0, Vector3(-26, 16, -6), {"altura": 280, "centro": true})
	_placa([{"t": "Agora", "tam": 62, "forte": true, "cor": VERMELHO}, {"t": "Um adversário escolhe o pior para você, de propósito.", "tam": 50}], 24.0, Vector3(26, 16, -6), {"altura": 330, "centro": true, "borda": VERMELHO})


func _criar_partida() -> void:
	_abrir(E_PARTIDA)
	_titulo("Você contra a IA", 22.0, Vector3(0, 31, -10))
	partida = _velha_nova(Vector3(-4, 12, -8), 5.4, PROF_COMPLETA)
	_placa([{"t": "Você: X", "tam": 60, "forte": true, "cor": AZUL}, {"t": "IA: bolinha", "tam": 60, "forte": true, "cor": LARANJA}], 18.0, Vector3(-28, 21, -6), {"altura": 260, "centro": true})
	_placa_partida = _placa([{"t": "A IA enxerga a partida inteira", "tam": 52, "forte": true, "cor": VIOLETA}, {"t": "Para seguir: não perder", "tam": 50}], 22.0, Vector3(23, 21, -6), {"altura": 280, "centro": true, "borda": VIOLETA})


# --- O que é um jogo ---

func _criar_jogo() -> void:
	_abrir(E_JOGO)
	_titulo("Uma árvore de jogo", 22.0, Vector3(-12, 31, -10))
	var vazio: Array = ["", "", "", "", "", "", "", "", ""]
	var raiz := Vector3(-12, 24, -8)
	_mini_velha(raiz, 1.6, vazio)
	_titulo("Vez de MAX: X", 10.0, Vector3(-38, 15, -8), AZUL)
	_titulo("Vez de MIN: bolinha", 12.0, Vector3(-41, 6.5, -8), VIOLETA)
	var filhos := [[0, Vector3(-24, 15, -8)], [1, Vector3(-12, 15, -8)], [4, Vector3(0, 15, -8)]]
	for f in filhos:
		_objeto(_cilindro_entre(raiz + Vector3(0, -2.6, 0), f[1] + Vector3(0, 2.6, 0), 0.12, Kit.luz(AZUL, 0.9)))
		_mini_velha(f[1], 1.6, colocar(vazio, f[0], "X"))
	var primeiro := colocar(vazio, 0, "X")
	for k in 3:
		var casa: int = [1, 4, 8][k]
		var pos := Vector3(-31 + k * 7.0, 6.5, -8)
		_objeto(_cilindro_entre(Vector3(-24, 12.4, -8), pos + Vector3(0, 2.6, 0), 0.1, Kit.luz(VIOLETA, 0.9)))
		_mini_velha(pos, 1.3, colocar(primeiro, casa, "O"))
	_titulo("Por simetria, 3 primeiras jogadas bastam para desenhar", 30.0, Vector3(-12, 2.5, -7), CLARO)
	_placa([
		{"t": "Um jogo tem", "tam": 54, "forte": true, "cor": AMARELO},
		{"t": "Estado inicial", "tam": 44},
		{"t": "De quem é a vez", "tam": 44},
		{"t": "Jogadas válidas e resultado de cada uma", "tam": 44},
		{"t": "Teste de fim", "tam": 44},
		{"t": "Pontuação no fim", "tam": 44},
	], 22.0, Vector3(24, 21, -6), {"altura": 470, "centro": true, "borda": AMARELO})
	_placa([{"t": "Jogo da velha", "tam": 50, "forte": true, "cor": VERDE}, {"t": "255.168 partidas possíveis", "tam": 48}], 22.0, Vector3(24, 7, -6), {"altura": 220, "centro": true, "borda": VERDE})


# --- Lembra do plano com "e se"? ---

func _plano_portal_4() -> Dictionary:
	# O plano que resolve o desafio do portal 4, montado com as mesmas regras do aspirador com defeito.
	var raiz := {"e": MundoAlemDaBusca.estado_inicial(), "acao": "Aspirar", "filhos": []}
	for r in MundoAlemDaBusca.resultados(raiz["e"], "Aspirar"):
		var no := {"e": r, "acao": "", "filhos": []}
		if not MundoAlemDaBusca.limpo(r):
			no["acao"] = "Direita"
			var depois: Dictionary = MundoAlemDaBusca.resultados(r, "Direita")[0]
			var no2 := {"e": depois, "acao": "Aspirar", "filhos": []}
			for r2 in MundoAlemDaBusca.resultados(depois, "Aspirar"):
				no2["filhos"].append({"e": r2, "acao": "", "filhos": []})
			no["filhos"].append(no2)
		raiz["filhos"].append(no)
	return raiz


func _folhas_plano(no: Dictionary) -> int:
	if no["filhos"].is_empty():
		return 1
	var n := 0
	for f in no["filhos"]:
		n += _folhas_plano(f)
	return n


## Desenha a árvore do plano do portal 4, no mesmo estilo. Com `jogo`, os rótulos viram MAX e MIN.
func _desenhar_plano(no: Dictionary, nivel: int, x0: float, largura: float, jogo: bool) -> Vector3:
	var pos := Vector3(x0 + largura / 2.0, 26.0 - nivel * 6.6, -9)
	var final_limpo := MundoAlemDaBusca.limpo(no["e"])
	var cor := VERDE if final_limpo else AZUL
	if jogo and not final_limpo:
		_objeto(Kit.cilindro(0.0, 1.2, 1.9, Kit.luz(AZUL, 1.5), pos, 16))
	else:
		_objeto(Kit.esfera(0.9, Kit.luz(cor, 1.6), pos, 12))
	if not jogo:
		var r := Kit.rotulo(MundoAlemDaBusca.descrever(no["e"]), 11.0, cor.lerp(Color.WHITE, 0.4))
		r.position = pos + Vector3(0, 1.6, 0.6)
		_objeto(r)
	elif final_limpo:
		var fim := Kit.rotulo("vitória", 4.5, VERDE)
		fim.position = pos + Vector3(0, -1.7, 0.6)
		_objeto(fim)
	var n: int = no["filhos"].size()
	if n > 0:
		var total := float(_folhas_plano(no))
		var x := x0
		for f in no["filhos"]:
			var parte := largura * _folhas_plano(f) / total
			var pf := _desenhar_plano(f, nivel + 1, x, parte, jogo)
			_objeto(_cilindro_entre(pos, pf, 0.1, Kit.luz(VIOLETA if n > 1 else CLARO, 1.0)))
			x += parte
		var texto: String = no["acao"] + (" (o mundo escolhe)" if n > 1 else "")
		if jogo:
			texto = "MIN responde" if n > 1 else "MAX joga"
		var acao := Kit.rotulo(texto, (9.0 if jogo else 10.0) if n > 1 else 4.5, VIOLETA.lerp(Color.WHITE, 0.5))
		acao.position = pos + Vector3(0, -2.0, 0.6)
		_objeto(acao)
	return pos


func _criar_e_ou() -> void:
	_abrir(E_EOU)
	_titulo("Lembra do plano com e se?", 25.0, Vector3(0, 31.5, -10))
	var plano := _plano_portal_4()
	_desenhar_plano(plano, 0, -42.0, 36.0, false)
	_titulo("Portal 4: o mundo escolhia ao acaso", 25.0, Vector3(-24, 2.6, -7), CLARO)
	_desenhar_plano(plano, 0, 6.0, 36.0, true)
	_titulo("Agora: o adversário escolhe o pior", 25.0, Vector3(24, 2.6, -7), VERMELHO)
	_placa([{"t": "Nó OU = MAX", "tam": 64, "forte": true, "cor": AZUL}, {"t": "Nó E = MIN", "tam": 64, "forte": true, "cor": VIOLETA}], 17.0, Vector3(0, 15, -4), {"altura": 250, "centro": true})


# --- A árvore do minimax ---

## Monta a árvore de 2 jogadas. `estados` diz, para cada folha: 0 escondida, 1 vista, 2 cortada.
func _arvore(origem: Vector3, escala: float, folhas: Array, estados: Array, rotulos_min: Array, rotulo_raiz: String) -> Dictionary:
	var d := {"min": [], "folhas": [], "rot_folhas": [], "rot_min": [], "arestas_min": [], "arestas_folhas": [], "pos_min": [], "pos_folhas": []}
	var raiz := origem + Vector3(0, 18, 0) * escala
	d["pos_raiz"] = raiz
	d["raiz"] = _objeto(Kit.cilindro(0.0, 1.8 * escala, 2.8 * escala, Kit.luz(AZUL, 1.5), raiz, 16))
	d["rot_raiz"] = _numero(rotulo_raiz, 3.0 * escala, AMARELO, raiz + Vector3(3.6, 0, 0.6) * escala)
	for c in 3:
		var pm := origem + Vector3((c - 1) * 18.0, 9.0, 0) * escala
		d["pos_min"].append(pm)
		d["arestas_min"].append(_objeto(_cilindro_entre(raiz, pm, 0.14 * escala, Kit.luz(CLARO, 0.7))))
		d["min"].append(_objeto(Kit.cilindro(1.6 * escala, 0.0, 2.6 * escala, Kit.luz(VIOLETA, 1.5), pm, 16)))
		d["rot_min"].append(_numero(rotulos_min[c], 2.6 * escala, AMARELO, pm + Vector3(3.6, 0, 0.6) * escala))
		var lista_f: Array = []
		var lista_r: Array = []
		var lista_a: Array = []
		var lista_p: Array = []
		for k in 3:
			var pf := origem + Vector3((c - 1) * 18.0 + (k - 1) * 5.4, 0, 0) * escala
			lista_p.append(pf)
			lista_a.append(_objeto(_cilindro_entre(pm, pf + Vector3(0, 1.6, 0) * escala, 0.1 * escala, Kit.luz(CLARO, 0.6))))
			var caixa := Kit.caixa(3.6 * escala, 3.2 * escala, 0.6, Kit.solido(Color("#2d3550"), 0.2, 0.7, 0.05), pf)
			_objeto(caixa)
			lista_f.append(caixa)
			lista_r.append(_numero("", 2.4 * escala, Color.WHITE, pf + Vector3(0, 0, 0.6)))
		d["folhas"].append(lista_f)
		d["rot_folhas"].append(lista_r)
		d["arestas_folhas"].append(lista_a)
		d["pos_folhas"].append(lista_p)
	for c in 3:
		for k in 3:
			_folha_estado(d, c, k, folhas[c][k], estados[c][k])
	return d


func _folha_estado(d: Dictionary, c: int, k: int, valor: int, estado: int) -> void:
	var r: Label3D = d["rot_folhas"][c][k]
	var m: StandardMaterial3D = d["folhas"][c][k].material_override
	match estado:
		0:
			r.text = "?"
			r.modulate = CLARO
			m.albedo_color = Color("#2d3550")
			m.emission = Color("#2d3550")
		1:
			r.text = str(valor)
			r.modulate = Color.WHITE
			m.albedo_color = Color("#3d4a6e")
			m.emission = Color("#3d4a6e")
		2:
			r.text = "cortada"
			r.modulate = LARANJA
			r.pixel_size *= 0.55 if not r.has_meta("cortada") else 1.0
			r.set_meta("cortada", true)
			m.albedo_color = Color("#1a1d29")
			m.emission = Color("#1a1d29")
			var a: MeshInstance3D = d["arestas_folhas"][c][k]
			a.visible = false


func _acender(aresta: MeshInstance3D) -> void:
	var m: StandardMaterial3D = aresta.material_override
	m.albedo_color = AMARELO * 1.4
	m.emission = AMARELO
	m.emission_energy_multiplier = 1.5


static func todos(valor: int) -> Array:
	return [[valor, valor, valor], [valor, valor, valor], [valor, valor, valor]]


func _criar_minimax() -> void:
	_abrir(E_MINIMAX)
	_titulo("O valor sobe pela árvore", 26.0, Vector3(0, 31.5, -10))
	_arvore_mm = _arvore(Vector3(-4, 5, -8), 1.0, FOLHAS, todos(1), ["", "", ""], "")
	_seletor = Kit.anel(2.6, 0.2, Kit.luz(AMARELO, 2.0))
	_objeto(_seletor)
	_titulo("Você: MAX, quer o maior", 14.0, Vector3(-37, 24, -7), AZUL)
	_titulo("Adversário: MIN, quer o menor", 14.0, Vector3(-38, 14.5, -7), VIOLETA)
	_titulo("Pontuação no fim, para você", 17.0, Vector3(-30, 2.2, -7), CLARO)
	_mover_seletor()


func _candidatos_mm() -> Array:
	if mm_etapa < 3:
		return FOLHAS[mm_etapa]
	return [_minimo(FOLHAS[0]), _minimo(FOLHAS[1]), _minimo(FOLHAS[2])]


static func _minimo(lista: Array) -> int:
	var m: int = lista[0]
	for v in lista:
		m = mini(m, v)
	return m


func indice_certo_minimax() -> int:
	var c := _candidatos_mm()
	var alvo: int = c.min() if mm_etapa < 3 else c.max()
	return c.find(alvo)


func _mover_seletor() -> void:
	if mm_etapa >= 4:
		_seletor.visible = false
		return
	var pos: Vector3 = _arvore_mm["pos_folhas"][mm_etapa][mm_sel] if mm_etapa < 3 else _arvore_mm["pos_min"][mm_sel]
	_seletor.position = pos + Vector3(0, 0, 0.9)


func _tecla_minimax(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			mm_sel = posmod(mm_sel - 1, 3)
			mm_aviso = ""
		KEY_RIGHT, KEY_D:
			mm_sel = posmod(mm_sel + 1, 3)
			mm_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var c := _candidatos_mm()
			if mm_sel != indice_certo_minimax():
				if mm_etapa < 3:
					mm_aviso = "O adversário não deixaria o %d subir. Ele escolhe o menor valor, o pior para você." % c[mm_sel]
				else:
					mm_aviso = "No topo, a vez é sua: escolha o maior valor que você consegue garantir."
				efeito.emit("erro")
				return false
			mm_aviso = ""
			if mm_etapa < 3:
				(_arvore_mm["rot_min"][mm_etapa] as Label3D).text = str(c[mm_sel])
				_acender(_arvore_mm["arestas_folhas"][mm_etapa][mm_sel])
			else:
				(_arvore_mm["rot_raiz"] as Label3D).text = str(c[mm_sel])
				_acender(_arvore_mm["arestas_min"][mm_sel])
			mm_etapa += 1
			mm_sel = 0
			_mover_seletor()
			if mm_etapa == 4:
				return true
			efeito.emit("acerto")
		_:
			return false
	_mover_seletor()
	return false


func _texto_minimax() -> String:
	var c := _candidatos_mm()
	var partes: PackedStringArray = []
	for k in 3:
		partes.append("[ %d ]" % c[k] if k == mm_sel else str(c[k]))
	var onde := "Nó do adversário %d de 3: qual valor sobe?" % (mm_etapa + 1) if mm_etapa < 3 else "Topo, a sua vez: qual valor sobe?"
	var fim := mm_aviso if mm_aviso != "" else "Escolha com ← e → e confirme com Enter."
	return "%s\n%s\n%s" % [onde, "   ".join(partes), fim]


func _criar_minimax_nome() -> void:
	_abrir(E_MINIMAX_NOME)
	_titulo("Minimax", 14.0, Vector3(-14, 31, -10))
	var d := _arvore(Vector3(-14, 7, -8), 0.75, FOLHAS, todos(1), ["6", "3", "4"], "6")
	_acender(d["arestas_min"][0])
	_acender(d["arestas_folhas"][0][2])
	_placa([{"t": "Supõe um adversário perfeito", "tam": 52, "forte": true, "cor": VIOLETA}, {"t": "Se ele errar, você só pode ganhar mais.", "tam": 46}], 25.0, Vector3(26, 24, -6), {"altura": 280, "centro": true, "borda": VIOLETA})
	_placa([{"t": "O problema: o tamanho", "tam": 52, "forte": true, "cor": LARANJA}, {"t": "Xadrez: cerca de 35 jogadas por vez", "tam": 46}, {"t": "Árvore de uma partida: perto de 10¹⁵⁴ nós", "tam": 46, "forte": true}], 25.0, Vector3(26, 11, -6), {"altura": 340, "centro": true, "borda": LARANJA})


# --- A tesoura ---

func _criar_tesoura() -> void:
	_abrir(E_TESOURA)
	_titulo("A tesoura", 14.0, Vector3(-4, 31.5, -10))
	_arvore_te = _arvore(Vector3(-4, 5, -8), 1.0, FOLHAS, todos(0), ["", "", ""], "")
	_placa_tesoura = _placa([""], 20.0, Vector3(-33, 17, -6), {"altura": 420, "centro": true, "borda": AMARELO})
	# A moldura amarela mostra a folha escolhida com ← e →.
	_te_cursor = Node3D.new()
	_te_cursor.add_child(Kit.caixa(4.6, 4.2, 0.3, Kit.luz(AMARELO, 1.6), Vector3(0, 0, -0.5)))
	var seta := Kit.rotulo("▼", 1.0, AMARELO)
	seta.pixel_size = 2.4 / 96.0
	seta.position = Vector3(0, 3.4, 0.6)
	_te_cursor.add_child(seta)
	_objeto(_te_cursor)
	_tesoura_reiniciar()


func _tesoura_reiniciar() -> void:
	te_caminho = 0
	te_folha = 0
	te_sel = 0
	te_vistos = 0
	te_alfa = -1000
	te_min = 1000
	te_cortou = false
	te_estado = todos(0)
	for c in 3:
		(_arvore_te["rot_min"][c] as Label3D).text = ""
		for k in 3:
			var r: Label3D = _arvore_te["rot_folhas"][c][k]
			if r.has_meta("cortada"):
				r.pixel_size /= 0.55
				r.remove_meta("cortada")
			(_arvore_te["arestas_folhas"][c][k] as MeshInstance3D).visible = true
			_folha_estado(_arvore_te, c, k, FOLHAS[c][k], 0)
	(_arvore_te["rot_raiz"] as Label3D).text = ""
	_escrever_tesoura()


func _escrever_tesoura() -> void:
	var alfa := "ainda nada" if te_alfa <= -1000 else str(te_alfa)
	var linhas: Array = [
		{"t": "Melhor garantido: %s" % alfa, "tam": 50, "forte": true, "cor": AZUL},
		{"t": "Folhas descobertas: %d de 9" % te_vistos, "tam": 48},
	]
	if te_caminho < 3 and te_folha > 0:
		linhas.append({"t": "Caminho %d: no máximo %d" % [te_caminho + 1, te_min], "tam": 48, "cor": VIOLETA})
	_placa_tesoura.escrever(linhas)
	_te_cursor.visible = te_caminho < 3
	if te_caminho < 3:
		_te_cursor.position = _arvore_te["pos_folhas"][te_caminho][te_sel]


## A primeira folha ainda escondida do caminho atual, a partir de "inicio", no sentido "passo".
func _te_proxima(inicio: int, passo: int) -> int:
	for n in 3:
		var k := posmod(inicio + passo * n, 3)
		if te_estado[te_caminho][k] == 0:
			return k
	return te_sel


func _tecla_tesoura(tecla: Key) -> bool:
	if te_espera > 0.0 or te_caminho >= 3:
		return false
	if tecla == KEY_LEFT or tecla == KEY_A or tecla == KEY_RIGHT or tecla == KEY_D:
		var passo := -1 if tecla == KEY_LEFT or tecla == KEY_A else 1
		te_sel = _te_proxima(te_sel + passo, passo)
		_escrever_tesoura()
		return false
	if tecla == KEY_ENTER or tecla == KEY_KP_ENTER:
		te_aviso = ""
		var valor: int = FOLHAS[te_caminho][te_sel]
		te_estado[te_caminho][te_sel] = 1
		_folha_estado(_arvore_te, te_caminho, te_sel, valor, 1)
		te_vistos += 1
		te_min = mini(te_min, valor)
		te_folha += 1
		if te_folha < 3:
			te_sel = _te_proxima(te_sel, 1)
		(_arvore_te["rot_min"][te_caminho] as Label3D).text = ("≤ %d" % te_min) if te_folha < 3 else str(te_min)
		var pronto := false
		if te_folha == 3:
			pronto = _fechar_caminho()
		_escrever_tesoura()
		return pronto
	if tecla == KEY_C or tecla == KEY_DOWN or tecla == KEY_S:
		if te_folha == 0:
			te_aviso = "Descubra ao menos uma folha deste caminho antes de cortar."
		elif te_alfa <= -1000:
			te_aviso = "Ainda não há nada garantido: este é o primeiro caminho. Sem saber quanto ele vale, não dá para cortar."
		elif te_min > te_alfa:
			te_aviso = "Ainda não. Este caminho vale no máximo %d, mais que os %d que você já garantiu. Ele ainda pode ser o melhor." % [te_min, te_alfa]
		else:
			te_aviso = ""
			for k in 3:
				if te_estado[te_caminho][k] == 0:
					te_estado[te_caminho][k] = 2
					_folha_estado(_arvore_te, te_caminho, k, FOLHAS[te_caminho][k], 2)
			(_arvore_te["rot_min"][te_caminho] as Label3D).text = "≤ %d" % te_min
			te_cortou = true
			efeito.emit("acerto")
			var pronto := _fechar_caminho()
			_escrever_tesoura()
			return pronto
		efeito.emit("erro")
	return false


func _fechar_caminho() -> bool:
	te_alfa = maxi(te_alfa, te_min)
	te_caminho += 1
	te_folha = 0
	te_sel = 0
	te_min = 1000
	if te_caminho < 3:
		return false
	(_arvore_te["rot_raiz"] as Label3D).text = str(te_alfa)
	if te_vistos <= 7:
		return true
	te_aviso = "A resposta é %d, mas você descobriu %d folhas, e 7 bastavam. Um tabuleiro novo já vem: use C ou ↓ quando um caminho já não puder ganhar." % [te_alfa, te_vistos]
	te_espera = 3.5
	efeito.emit("erro")
	return false


func _texto_tesoura() -> String:
	var onde := "Caminho %d, folha %d." % [te_caminho + 1, te_folha + 1] if te_caminho < 3 else "Árvore completa."
	var fim := te_aviso if te_aviso != "" else "← e →: escolher a folha. Enter: descobrir. C ou ↓: cortar o resto do caminho."
	return "%s\n%s" % [onde, fim]


# --- Poda alfa-beta ---

func _criar_alfa_beta() -> void:
	_abrir(E_ALFABETA)
	_titulo("Poda alfa-beta", 18.0, Vector3(0, 31.5, -10))
	var estados_a := todos(1)
	estados_a[1][1] = 2
	estados_a[1][2] = 2
	_arvore(Vector3(-21, 9, -8), 0.62, FOLHAS, estados_a, ["6", "≤ 3", "4"], "6")
	_titulo("Na ordem do desafio: 7 folhas", 19.0, Vector3(-21, 5.0, -7), CLARO)
	var estados_b := todos(1)
	estados_b[1][1] = 2
	estados_b[1][2] = 2
	estados_b[2][1] = 2
	estados_b[2][2] = 2
	_arvore(Vector3(21, 9, -8), 0.62, FOLHAS_ORDENADAS, estados_b, ["6", "≤ 3", "≤ 4"], "6")
	_titulo("Melhor resposta primeiro: 5 folhas", 21.0, Vector3(21, 5.0, -7), VERDE)
	_placa([{"t": "Alfa: o melhor que você já garantiu", "tam": 42, "forte": true, "cor": AZUL}, {"t": "Beta: o melhor que o adversário já garantiu", "tam": 42, "forte": true, "cor": VIOLETA}], 30.0, Vector3(-21, 23.6, -6), {"altura": 200, "centro": true})
	_placa([{"t": "Ordem ideal, no xadrez", "tam": 48, "forte": true, "cor": VERDE}, {"t": "Como se fossem 6 jogadas por vez, e não 35", "tam": 44}], 30.0, Vector3(21, 23.6, -6), {"altura": 200, "centro": true, "borda": VERDE})


# --- Transposição ---

func _criar_transposicao() -> void:
	_abrir(E_TRANSPOSICAO)
	_titulo("Caminhos diferentes, mesma posição", 32.0, Vector3(-6, 31.5, -10))
	var vazio: Array = ["", "", "", "", "", "", "", "", ""]
	var ordens := [[4, 0, 8], [8, 0, 4]]
	for linha in 2:
		var t := vazio.duplicate()
		var y := 22.0 if linha == 0 else 9.0
		for passo in 3:
			t = colocar(t, ordens[linha][passo], "X" if passo != 1 else "O")
			var pos := Vector3(-36 + passo * 9.5, y, -8)
			_mini_velha(pos, 2.2, t)
			if passo < 2:
				_objeto(_cilindro_entre(pos + Vector3(3.6, 0, 0), pos + Vector3(5.9, 0, 0), 0.15, Kit.luz(CLARO, 0.8)))
		_objeto(_cilindro_entre(Vector3(-13.4, y, -8), Vector3(-2, 15.5, -8), 0.15, Kit.luz(AZUL, 1.0)))
	_mini_velha(Vector3(2, 15.5, -8), 2.4, ["O", "", "", "", "X", "", "", "", "X"])
	_titulo("Centro, canto, canto", 13.0, Vector3(-26.5, 26.6, -7), CLARO)
	_titulo("Canto, canto, centro", 13.0, Vector3(-26.5, 4.4, -7), CLARO)
	_placa([
		{"t": "Tabela de transposição", "tam": 52, "forte": true, "cor": AZUL},
		{"t": "Esta posição: valor já calculado", "tam": 44},
		{"t": "Lembra do portal 3? Azul: já expandido. É o mesmo conjunto explorado.", "tam": 40, "cor": CLARO},
	], 24.0, Vector3(25, 20, -6), {"altura": 400, "centro": true, "borda": AZUL})
	_placa([{"t": "No xadrez", "tam": 48, "forte": true, "cor": VERDE}, {"t": "Pode até dobrar a profundidade da busca", "tam": 44}], 24.0, Vector3(25, 7, -6), {"altura": 230, "centro": true, "borda": VERDE})


# --- Horizonte ---

const XADREZ_N := 6
const XADREZ_CASA := 3.4


func _pos_xadrez(origem: Vector3, col: int, lin: int) -> Vector3:
	return origem + Vector3((col - (XADREZ_N - 1) / 2.0) * XADREZ_CASA, (lin - (XADREZ_N - 1) / 2.0) * XADREZ_CASA, 0.6)


func _pedaco_de_tabuleiro(origem: Vector3) -> void:
	for lin in XADREZ_N:
		for col in XADREZ_N:
			var claro: bool = (lin + col) % 2 == 1
			_objeto(Kit.caixa(XADREZ_CASA, XADREZ_CASA, 0.4, Kit.solido(Color("#b39d78") if claro else Color("#4a3423"), 0, 0.7, 0), _pos_xadrez(origem, col, lin) - Vector3(0, 0, 0.6)))


## Peças simples, com o valor do livro embaixo: peão 1, bispo 3, torre 5.
func _peca(tipo: String, branca: bool) -> Node3D:
	var g := Node3D.new()
	var corpo := Kit.solido(CREME, 0.35, 0.5, 0.1) if branca else Kit.solido(Color("#262330"), 0.15, 0.4, 0.3)
	var detalhe := Kit.luz(AZUL if branca else VERMELHO, 1.5)
	match tipo:
		"torre":
			g.add_child(Kit.caixa(1.9, 2.0, 1.2, corpo, Vector3(0, -0.2, 0)))
			for x in [-0.65, 0.65]:
				g.add_child(Kit.caixa(0.5, 0.6, 1.2, corpo, Vector3(x, 1.1, 0)))
		"peao":
			g.add_child(Kit.cilindro(0.35, 0.8, 1.3, corpo, Vector3(0, -0.5, 0), 14))
			g.add_child(Kit.esfera(0.55, corpo, Vector3(0, 0.55, 0), 12))
		"bispo":
			g.add_child(Kit.cilindro(0.3, 0.9, 2.0, corpo, Vector3(0, -0.4, 0), 14))
			g.add_child(Kit.esfera(0.55, corpo, Vector3(0, 1.0, 0), 12))
	# Um anel colorido atrás da peça: azul para as suas, vermelho para as do adversário.
	g.add_child(Kit.anel(1.45, 0.14, detalhe, Vector3(0, 0.1, -0.7), 32))
	var nome: String = {"torre": "Torre 5", "peao": "Peão 1", "bispo": "Bispo 3"}[tipo]
	var r := Kit.rotulo(nome, 2.6, AZUL.lerp(Color.WHITE, 0.4) if branca else VERMELHO.lerp(Color.WHITE, 0.3))
	r.position = Vector3(2.9, 0.2, 1.4)
	g.add_child(r)
	g.scale = Vector3.ONE * 1.25
	return g


func _criar_horizonte() -> void:
	_abrir(E_HORIZONTE)
	_titulo("Até onde a vista alcança", 26.0, Vector3(0, 31.5, -10))
	var origem := Vector3(-14, 14, -8)
	_pedaco_de_tabuleiro(origem)
	_torre = _objeto(_peca("torre", true))
	_torre.position = _pos_xadrez(origem, 1, 0)
	_peao = _objeto(_peca("peao", false))
	_peao.position = _pos_xadrez(origem, 1, 4)
	_bispo = _objeto(_peca("bispo", false))
	_bispo.position = _pos_xadrez(origem, 3, 2)
	_objeto(_cilindro_entre(_pos_xadrez(origem, 1, 0) + Vector3(0, 1.4, 1.2), _pos_xadrez(origem, 1, 4) + Vector3(0, -1.4, 1.2), 0.2, Kit.luz(AMARELO, 1.4)))
	_titulo("Parte de um tabuleiro. Exemplo inventado.", 22.0, Vector3(-14, 2.5, -7), CLARO)
	_placa([{"t": "Valor das peças", "tam": 52, "forte": true, "cor": AMARELO}, {"t": "Peão 1. Cavalo e bispo 3.", "tam": 46}, {"t": "Torre 5. Dama 9.", "tam": 46}], 22.0, Vector3(23, 23, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_placa([{"t": "Olhando 1 jogada à frente", "tam": 48, "cor": CLARO}, {"t": "Capturar o peão: +1", "tam": 60, "forte": true, "cor": VERDE}], 22.0, Vector3(23, 10, -6), {"altura": 260, "centro": true, "borda": VERDE})


func _criar_alem() -> void:
	_abrir(E_ALEM)
	_titulo("Além do horizonte", 21.0, Vector3(0, 31.5, -10))
	var origem := Vector3(-14, 14, -8)
	_pedaco_de_tabuleiro(origem)
	_torre_alem = _objeto(_peca("torre", true))
	_torre_alem.position = _pos_xadrez(origem, 1, 4)
	_bispo_alem = _objeto(_peca("bispo", false))
	_bispo_alem.position = _pos_xadrez(origem, 3, 2)
	_bispo_alem.set_meta("de", _pos_xadrez(origem, 3, 2))
	_bispo_alem.set_meta("para", _pos_xadrez(origem, 1, 4))
	_placa_alem = _placa([""], 22.0, Vector3(23, 24, -6), {"altura": 300, "centro": true, "borda": VERMELHO})
	_placa([{"t": "Busca de quiescência", "tam": 48, "forte": true, "cor": AZUL}, {"t": "Continua enquanto houver capturas no ar", "tam": 42}], 22.0, Vector3(23, 15, -6), {"altura": 230, "centro": true, "borda": AZUL})
	_placa([{"t": "Efeito de horizonte", "tam": 48, "forte": true, "cor": LARANJA}, {"t": "Adiar uma perda inevitável para onde a busca não vê", "tam": 42}], 22.0, Vector3(23, 7, -6), {"altura": 230, "centro": true, "borda": LARANJA})


func _animar_alem(na: float) -> void:
	var k := smoothstep(1.5, 3.0, na)
	var de: Vector3 = _bispo_alem.get_meta("de")
	var para: Vector3 = _bispo_alem.get_meta("para")
	_bispo_alem.position = de.lerp(para, k)
	_torre_alem.visible = k < 0.95
	var marca := 1 if k >= 0.95 else 0
	if _placa_alem.has_meta("marca") and _placa_alem.get_meta("marca") == marca:
		return
	_placa_alem.set_meta("marca", marca)
	if marca == 0:
		_placa_alem.escrever([{"t": "Uma jogada além...", "tam": 56, "forte": true, "cor": CLARO}])
	else:
		_placa_alem.escrever([{"t": "O bispo captura a torre", "tam": 50, "forte": true, "cor": VERMELHO}, {"t": "Saldo: +1 − 5 = −4", "tam": 60, "forte": true, "cor": VERMELHO}])


# --- Revanche ---

func _criar_revanche() -> void:
	_abrir(E_REVANCHE)
	_titulo("Revanche", 15.0, Vector3(0, 31, -10))
	revanche = _velha_nova(Vector3(-4, 12, -8), 5.4, PROF_MIOPE)
	_placa([{"t": "Você: X", "tam": 60, "forte": true, "cor": AZUL}, {"t": "IA: bolinha", "tam": 60, "forte": true, "cor": LARANJA}], 18.0, Vector3(-28, 21, -6), {"altura": 260, "centro": true})
	_placa_revanche = _placa([{"t": "A mesma IA", "tam": 52, "forte": true, "cor": VIOLETA}, {"t": "Agora ela só enxerga 1 jogada à frente e usa uma avaliação", "tam": 44}, {"t": "Para seguir: vencer", "tam": 50, "forte": true, "cor": VERDE}], 22.0, Vector3(23, 21, -6), {"altura": 380, "centro": true, "borda": VIOLETA})
	_placa([{"t": "Avaliação do exercício 5.9 do livro", "tam": 42, "cor": CLARO}, {"t": "Linhas com 2 marcas valem 3, com 1 marca valem 1", "tam": 42}], 22.0, Vector3(23, 8, -6), {"altura": 230, "centro": true})


# --- Tabelas ---

func _criar_tabelas() -> void:
	_abrir(E_TABELAS)
	_titulo("Quando a busca vira consulta", 30.0, Vector3(0, 31.5, -10))
	_placa([{"t": "Aberturas", "tam": 56, "forte": true, "cor": AZUL}, {"t": "Vêm da experiência de pessoas", "tam": 46}], 24.0, Vector3(-26, 22, -6), {"altura": 250, "centro": true, "borda": AZUL})
	_placa([{"t": "Finais", "tam": 56, "forte": true, "cor": VIOLETA}, {"t": "Resolvidos de trás para a frente, a partir dos xeques-mates", "tam": 44}], 24.0, Vector3(-26, 10, -6), {"altura": 280, "centro": true, "borda": VIOLETA})
	_placa([
		{"t": "Resolvidos por computador", "tam": 52, "forte": true, "cor": AMARELO},
		{"t": "Finais de xadrez com até 7 peças (2012). Um deles: mate em 549 lances", "tam": 42},
		{"t": "Damas, 2007: empate", "tam": 46, "forte": true, "cor": VERDE},
		{"t": "Othello, 2023: empate", "tam": 46, "forte": true, "cor": VERDE},
		{"t": "Jogo da velha: empate", "tam": 46, "forte": true, "cor": VERDE},
		{"t": "Com jogo perfeito dos dois lados", "tam": 40, "cor": CLARO},
	], 28.0, Vector3(12, 16, -6), {"altura": 600, "centro": true, "borda": AMARELO})
	_mini_velha(Vector3(36, 16, -8), 1.8, ["X", "O", "X", "X", "O", "O", "O", "X", "X"])


# --- Dados ---

func _criar_dados() -> void:
	_abrir(E_DADOS)
	_titulo("Quando os dados decidem", 26.0, Vector3(0, 31.5, -10))
	for i in 2:
		var dado := Node3D.new()
		dado.position = Vector3(-34 + i * 7.0, 25, -8)
		dado.add_child(Kit.caixa(4.0, 4.0, 4.0, Kit.solido(Color.WHITE, 0.25, 0.4, 0.1)))
		var r := Kit.rotulo(str([6, 5][i]), 1.6, VERMELHO)
		r.position = Vector3(0, 0, 2.1)
		dado.add_child(r)
		_objeto(dado)
		_dados_nos.append(dado)
	_placa([{"t": "Dois dados", "tam": 50, "forte": true, "cor": AMARELO}, {"t": "21 resultados diferentes", "tam": 44}, {"t": "Duplo: 1 em 36. Outros: 1 em 18.", "tam": 44}], 21.0, Vector3(-30, 15.5, -6), {"altura": 330, "centro": true, "borda": AMARELO})
	# Árvore: você escolhe a jogada, e o acaso decide entre dois resultados, metade a metade.
	var raiz := Vector3(10, 21, -8)
	_objeto(Kit.cilindro(0.0, 1.6, 2.6, Kit.luz(AZUL, 1.5), raiz, 16))
	var folhas := [[3, 3], [1, 4]]
	for j in 2:
		var acaso := Vector3(-1 + j * 22.0, 13, -8)
		var seta := _cilindro_entre(raiz, acaso, 0.16, Kit.luz(CLARO, 0.7))
		_objeto(seta)
		_setas_dados.append(seta)
		_objeto(Kit.esfera(1.5, Kit.luz(AMARELO, 1.4), acaso, 16))
		_titulo("Jogada %d" % (j + 1), 7.0, acaso + Vector3(-4.5, 3.3, 1), AZUL)
		for k in 2:
			var pf := acaso + Vector3((k - 0.5) * 9.0, -9.0, 0)
			_objeto(_cilindro_entre(acaso, pf + Vector3(0, 1.6, 0), 0.1, Kit.luz(AMARELO, 0.8)))
			_titulo("1/2", 2.6, (acaso + pf) / 2.0 + Vector3((k - 0.5) * 2.6, 0, 1), AMARELO)
			_objeto(Kit.caixa(3.6, 3.2, 0.6, Kit.solido(Color("#3d4a6e"), 0.2, 0.7, 0.05), pf))
			var r := _numero(str(folhas[j][k]), 2.4, Color.WHITE, pf + Vector3(0, 0, 0.6))
			if j == 1 and k == 1:
				_rotulo_quatro = r
	_placa_dados = _placa([""], 21.0, Vector3(-30, 7.5, -6), {"altura": 230, "centro": true, "borda": VERDE})
	_escrever_dados()


func _escrever_dados() -> void:
	var a2 := 20.5 if dados_trocado else 2.5
	var escolhe_2 := dados_trocado
	_placa_dados.escrever([
		{"t": "Médias: jogada 1 = 3, jogada 2 = %s" % str(a2).replace(".", ","), "tam": 44, "forte": true},
		{"t": "Escolha: jogada %d" % (2 if escolhe_2 else 1), "tam": 50, "forte": true, "cor": VERDE},
		{"t": "Exemplo inventado, com duas chances iguais", "tam": 34, "cor": CLARO},
	])
	for j in 2:
		var m: StandardMaterial3D = _setas_dados[j].material_override
		var acesa := (j == 1) == escolhe_2
		m.albedo_color = AMARELO * 1.4 if acesa else CLARO * 0.7
		m.emission = AMARELO if acesa else CLARO
	if _rotulo_quatro != null:
		_rotulo_quatro.text = "40" if dados_trocado else "4"
		_rotulo_quatro.modulate = LARANJA if dados_trocado else Color.WHITE


# --- Neblina ---

func _criar_neblina() -> void:
	_abrir(E_NEBLINA)
	_titulo("Jogar sem ver", 16.0, Vector3(-18, 31.5, -10))
	var origem := Vector3(-24, 15, -8)
	for lin in 4:
		for col in 4:
			var claro: bool = (lin + col) % 2 == 1
			_objeto(Kit.caixa(4.0, 4.0, 0.4, Kit.solido(Color("#b39d78") if claro else Color("#4a3423"), 0, 0.7, 0), origem + Vector3((col - 1.5) * 4.0, (lin - 1.5) * 4.0, -0.6)))
	var rei := Node3D.new()
	rei.add_child(Kit.cilindro(0.5, 1.0, 2.2, Kit.solido(CREME, 0.35, 0.5, 0.1), Vector3.ZERO, 14))
	rei.add_child(Kit.caixa(0.3, 1.0, 0.3, Kit.solido(CREME, 0.35), Vector3(0, 1.5, 0)))
	rei.add_child(Kit.caixa(0.8, 0.3, 0.3, Kit.solido(CREME, 0.35), Vector3(0, 1.6, 0)))
	rei.position = origem + Vector3(-6, -6, 0.8)
	_objeto(rei)
	var torre := _peca("torre", true)
	torre.position = origem + Vector3(6, -6, 0.8)
	_objeto(torre)
	# Iguais aos fantasmas do portal 4: cada um é um lugar onde o rei adversário pode estar.
	for p in [Vector3(-2, 6, 1.4), Vector3(2, 6, 1.4), Vector3(6, 2, 1.4)]:
		var material := Kit.solido(Color(VIOLETA, 0.75), 0.9)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var f := Kit.esfera(1.3, material, origem + p, 12)
		_objeto(f)
		_fantasmas.append(f)
	_titulo("Estado de crença: 3 lugares possíveis do rei adversário", 34.0, Vector3(-20, 4.5, -7), VIOLETA)
	# As duas estradas.
	var inicio := Vector3(14, 4, -8)
	var fim_a := Vector3(14, 12, -8)
	var bifurca := Vector3(30, 8, -8)
	_objeto(_cilindro_entre(inicio, fim_a, 0.5, Kit.solido(Color("#6b6f80"), 0.1)))
	_objeto(_cilindro_entre(inicio, bifurca, 0.5, Kit.solido(Color("#6b6f80"), 0.1)))
	for i in 3:
		_objeto(Kit.esfera(0.7, Kit.luz(AMARELO, 1.6), fim_a + Vector3(-0.8 + i * 0.8, 1.2, 0), 10))
	_titulo("A: pouco ouro", 9.0, fim_a + Vector3(0, 3.4, 0.5), AMARELO)
	_titulo("B", 2.0, (inicio + bifurca) / 2.0 + Vector3(0, -1.8, 0.5), CLARO)
	for lado in 2:
		var ponta := bifurca + Vector3(-4 + lado * 8.0, 9.0, 0)
		_objeto(_cilindro_entre(bifurca, ponta, 0.45, Kit.solido(Color("#6b6f80"), 0.1)))
		var duvida := Kit.rotulo("?", 1.8, CLARO)
		duvida.position = (bifurca + ponta) / 2.0 + Vector3(-1.6 + lado * 3.2, 0, 0.6)
		_objeto(duvida)
	var ouro := Node3D.new()
	for i in 7:
		ouro.add_child(Kit.esfera(0.75, Kit.luz(AMARELO, 1.6), Vector3(-1.5 + (i % 4) * 1.0, 0.8 * int(i / 4.0), 0), 10))
	ouro.position = bifurca + Vector3(-4, 10.8, 0)
	_objeto(ouro)
	var onibus := Node3D.new()
	onibus.add_child(Kit.caixa(5.0, 2.4, 1.6, Kit.solido(LARANJA, 0.3), Vector3.ZERO))
	for i in 3:
		onibus.add_child(Kit.caixa(1.0, 0.8, 0.2, Kit.luz(AZUL, 1.2), Vector3(-1.5 + i * 1.5, 0.4, 0.85)))
	onibus.position = bifurca + Vector3(4, 10.8, 0)
	_objeto(onibus)
	_titulo("Você não sabe qual lado é qual", 17.0, Vector3(30, 23.5, -8), CLARO)


# --- O que mudou desde o livro ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31.5, -10))
	var itens := [
		["1997", "Deep Blue vence Kasparov no xadrez", CLARO],
		["2007", "Damas resolvidas: empate", CLARO],
		["2016", "AlphaGo vence Lee Sedol no Go, 4 a 1: busca de Monte Carlo e redes neurais", VERDE],
		["2019", "Pluribus vence profissionais de pôquer em mesas de seis", VERDE],
		["2022", "Cicero chega ao nível humano no Diplomacy, um jogo de alianças", VERDE],
		["2023", "Um amador vence uma IA de Go sobre-humana explorando um ponto cego", LARANJA],
	]
	for i in itens.size():
		var x := -26.0 + (i % 3) * 26.0
		var y := 22.0 if i < 3 else 10.5
		_placa([{"t": itens[i][0], "tam": 64, "forte": true, "cor": itens[i][2]}, {"t": itens[i][1], "tam": 42}], 23.0, Vector3(x, y, -6), {"altura": 330, "centro": true, "borda": itens[i][2]})
	_titulo("Verde: o livro dizia que os humanos ainda venciam", 32.0, Vector3(0, 3.6, -6), CLARO)


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("A jogada escolhida", 22.0, Vector3(-14, 31.5, -10))
	var d := _arvore(Vector3(-14, 7, -8), 0.75, FOLHAS, todos(1), ["6", "3", "4"], "6")
	_acender(d["arestas_min"][0])
	_acender(d["arestas_folhas"][0][2])
	_objeto(Kit.anel(2.8, 0.2, Kit.luz(AMARELO, 2.0), d["pos_raiz"] + Vector3(0, 0, 0.8)))
	_placa([{"t": "Você foi", "tam": 50, "forte": true, "cor": AMARELO}, {"t": "Um tabuleiro vazio, um valor que sobe pela árvore e a jogada escolhida", "tam": 42}], 25.0, Vector3(26, 22, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_placa([{"t": "E se o problema for obedecer a muitas regras ao mesmo tempo?", "tam": 48, "forte": true, "cor": VERMELHO}], 25.0, Vector3(26, 9, -6), {"altura": 250, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_DADOS:
		dados_trocado = true
		_escrever_dados()


func texto_desafio(indice: int) -> String:
	match indice:
		E_PARTIDA:
			return _texto_velha(partida, "Setas: escolher a casa. Enter: marcar o X. Para seguir, não perca.")
		E_MINIMAX:
			return _texto_minimax()
		E_TESOURA:
			return _texto_tesoura()
		E_REVANCHE:
			return _texto_velha(revanche, "Setas: escolher a casa. Enter: marcar o X. Desta vez, vença a IA.")
	return ""


func tecla_desafio(tecla: Key) -> bool:
	var resolvido := false
	match _indice:
		E_PARTIDA:
			resolvido = _tecla_velha(partida, tecla)
		E_MINIMAX:
			resolvido = _tecla_minimax(tecla)
		E_TESOURA:
			resolvido = _tecla_tesoura(tecla)
		E_REVANCHE:
			resolvido = _tecla_velha(revanche, tecla)
	return resolvido


func atualizar(dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	_jornada = jornada
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])

	_velha_tempo(partida, dt)
	_velha_tempo(revanche, dt)
	if te_espera > 0.0:
		te_espera -= dt
		if te_espera <= 0.0:
			te_espera = 0.0
			te_aviso = "Tente de novo. Use C quando um caminho já não puder ganhar."
			_tesoura_reiniciar()
			_dica_suja = true

	if _dica_suja:
		_dica_suja = false
		if jornada.em_desafio():
			jornada._avisar_desafio()

	match _indice:
		E_ALEM:
			_animar_alem(na)
		E_DADOS:
			for i in _dados_nos.size():
				_dados_nos[i].rotation = Vector3(sin(t * 0.8 + i) * 0.15, sin(t * 0.6 + i) * 0.35, 0)
		E_NEBLINA:
			for i in _fantasmas.size():
				_fantasmas[i].position.z = -6.6 + sin(t * 2.0 + i) * 0.4

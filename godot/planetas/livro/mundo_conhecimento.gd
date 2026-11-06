class_name MundoConhecimento
extends MundoEstacoes
## Planeta do livro, portal 12: você é um fato em busca do seu lugar no conhecimento do agente.
## As contas e as simplificações estão no arquivo .fontes.md da jornada.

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
const E_ONTOLOGIA := 1
const E_CATEGORIAS := 2
const E_CLASSIFICAR := 3
const E_PARTICAO := 4
const E_PARTES := 5
const E_MATERIAL := 6
const E_EVENTOS := 7
const E_INTERVALOS := 8
const E_PRESIDENTE := 9
const E_CRENCAS := 10
const E_REDES := 11
const E_DEFAULT := 12
const E_COMPRAS := 13
const E_HOJE := 14
const E_FIM := 15

## A árvore do desafio: uma versão simplificada da figura 12.1 do livro.
const ARVORE := {
	"Qualquer coisa": {"filhos": ["Objetos abstratos", "Eventos generalizados"], "pos": Vector2(0, 20.5), "herda": "existe"},
	"Objetos abstratos": {"filhos": ["Conjuntos", "Números", "Representações"], "pos": Vector2(-19, 15.5), "herda": "fora do tempo e do espaço"},
	"Eventos generalizados": {"filhos": ["Intervalos", "Processos", "Objetos físicos"], "pos": Vector2(15, 15.5), "herda": "ocupa um pedaço do tempo"},
	"Conjuntos": {"filhos": [], "pos": Vector2(-31, 10), "herda": "tem elementos"},
	"Números": {"filhos": [], "pos": Vector2(-20, 10), "herda": "pode ser comparado e somado"},
	"Representações": {"filhos": [], "pos": Vector2(-9, 10), "herda": "fala de outra coisa"},
	"Intervalos": {"filhos": [], "pos": Vector2(2, 10), "herda": "tem começo e fim"},
	"Processos": {"filhos": [], "pos": Vector2(13, 10), "herda": "qualquer pedaço ainda é o mesmo processo"},
	"Objetos físicos": {"filhos": ["Coisas", "Materiais"], "pos": Vector2(25, 10), "herda": "tem massa e ocupa lugar"},
	"Coisas": {"filhos": [], "pos": Vector2(19, 4.5), "herda": "cortada ao meio, não vira duas"},
	"Materiais": {"filhos": [], "pos": Vector2(31, 4.5), "herda": "metade continua sendo o mesmo material"},
}
const ITENS: Array[Dictionary] = [
	{"nome": "um tamanduá", "destino": "Coisas", "erros": {
		"Objetos abstratos": "O tamanduá tem massa e ocupa lugar: não é abstrato.",
		"Intervalos": "Um intervalo é só um pedaço de tempo. O tamanduá é feito de matéria.",
		"Processos": "Um processo acontece ao longo do tempo, como um voo. O tamanduá é um objeto.",
		"Materiais": "Cortado ao meio, um tamanduá não vira dois tamanduás. Então ele é uma coisa, não um material."}},
	{"nome": "um pedaço de manteiga", "destino": "Materiais", "erros": {
		"Objetos abstratos": "A manteiga tem massa e ocupa lugar: não é abstrata.",
		"Intervalos": "Um intervalo é só um pedaço de tempo. A manteiga é feita de matéria.",
		"Processos": "A manteiga não acontece: ela está ali. É um objeto físico.",
		"Coisas": "Metade de um pedaço de manteiga ainda é manteiga. Isso faz dela um material, não uma coisa."}},
	{"nome": "o voo de Shankar", "destino": "Processos", "erros": {
		"Objetos abstratos": "O voo acontece num lugar e num momento: não é abstrato.",
		"Intervalos": "O voo ocupa um intervalo, mas é mais que isso: é algo acontecendo nele.",
		"Objetos físicos": "Ninguém pesa um voo: ele é algo que acontece, não um objeto."}},
	{"nome": "o número 7", "destino": "Números", "erros": {
		"Eventos generalizados": "O número 7 não está em nenhum lugar nem em nenhum momento: ele é abstrato.",
		"Conjuntos": "Um conjunto tem elementos. O 7 é um número.",
		"Representações": "Uma representação é um símbolo que fala de outra coisa, como uma frase. O 7 é o próprio número."}},
]

## Intervalo A, fixo, e as três relações pedidas (Allen, 1983).
const A_INI := 4
const A_FIM := 12
const RELACOES: Array[String] = ["Encontram(A, B)", "Durante(B, A)", "Sobrepõe(A, B)"]
const T_ESCALA := 2.8
const T_X0 := -30.0

const FATOS: Array[String] = ["Pássaro(Tweety)", "Pinguim(Tweety)", "Quacre(Nixon)", "Republicano(Nixon)"]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0
	var ponteiro: Node3D

	func _init() -> void:
		var fato := Node3D.new()
		fato.add_child(Kit.caixa(2.4, 1.6, 0.3, Kit.luz(MundoConhecimento.AMARELO, 1.4)))
		var marca := Kit.rotulo("!", 1.2, Color("#1a1d29"))
		marca.position = Vector3(0, 0, 0.3)
		fato.add_child(marca)
		formas["fato"] = fato
		var faca := Node3D.new()
		faca.add_child(Kit.caixa(2.6, 0.5, 0.1, Kit.solido(Color("#d9dde8"), 0.2, 0.3, 0.9), Vector3(0.6, 0, 0)))
		faca.add_child(Kit.caixa(1.2, 0.45, 0.35, Kit.solido(Color("#5a3a22"), 0.0, 0.8, 0.0), Vector3(-1.3, 0, 0)))
		formas["faca"] = faca
		var relogio := Node3D.new()
		var disco := Kit.cilindro(1.3, 1.3, 0.3, Kit.luz(MundoConhecimento.AZUL, 1.3))
		disco.rotation.x = PI / 2.0
		relogio.add_child(disco)
		ponteiro = Node3D.new()
		ponteiro.add_child(Kit.caixa(0.15, 1.0, 0.12, Kit.luz(Color("#1a1d29"), 1.0), Vector3(0, 0.45, 0.25)))
		relogio.add_child(ponteiro)
		formas["relogio"] = relogio
		var balao := Node3D.new()
		balao.add_child(Kit.esfera(1.1, Kit.luz(MundoConhecimento.ROSA, 1.2), Vector3(0, 0.3, 0), 16))
		balao.add_child(Kit.esfera(0.35, Kit.luz(MundoConhecimento.ROSA, 1.2), Vector3(-0.9, -0.9, 0), 8))
		formas["balao"] = balao
		var carrinho := Node3D.new()
		carrinho.add_child(Kit.caixa(2.4, 1.2, 1.4, Kit.luz(MundoConhecimento.VERDE, 1.1), Vector3(0, 0.3, 0)))
		for x in [-0.8, 0.8]:
			carrinho.add_child(Kit.esfera(0.3, Kit.solido(Color("#222222")), Vector3(x, -0.5, 0), 8))
		formas["carrinho"] = carrinho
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
		ponteiro.rotation.z = -t * 2.0


var _indice := 0
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Classificar.
var cl_item := 0
var cl_no := "Qualquer coisa"
var cl_sel := 0
var cl_aviso := ""
var cl_feitos: Array[String] = []
var _cl_placas := {}
var _cl_marca: Node3D
var _cl_rotulo: Label3D
var _placa_cl: Placa

# Intervalos.
var b_ini := 14
var b_fim := 18
var iv_passo := 0
var iv_aviso := ""
var _barra_b: MeshInstance3D
var _rot_b: Label3D
var _placa_iv: Placa

# Valores padrão.
var fatos_ligados: Array[bool] = [false, false, false, false]
var df_passo := 0
var df_sel := 0
var df_aviso := ""
var _df_antes: Array[String] = []
var _df_retiradas: Array[String] = []
var _placa_fatos: Placa
var _placa_conc: Placa

# Animações.
var _manteiga: Array[Node3D] = []
var _tamandua: Array[Node3D] = []
var _agua: MeshInstance3D
var _cheia: Label3D
var _compras_x: Node3D
var _compras_previu := false
var _grafo: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 16:
		vias.append({"p": Vector3(-495 + i * 66, sin(i * 0.7) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 44, 44, 46, 44, 44, 44, 46, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_ontologia()
	_criar_categorias()
	_criar_classificar()
	_criar_particao()
	_criar_partes()
	_criar_material()
	_criar_eventos()
	_criar_intervalos()
	_criar_presidente()
	_criar_crencas()
	_criar_redes()
	_criar_default()
	_criar_compras()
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


func _seta(a: Vector3, b: Vector3, cor: Color, raio := 0.12) -> Node3D:
	var g := Node3D.new()
	var mat := Kit.luz(cor, 1.3)
	g.add_child(_cilindro_entre(a, b, raio, mat))
	var d := (b - a).normalized()
	var lado := Vector3(-d.y, d.x, 0)
	g.add_child(_cilindro_entre(b, b - d * 0.9 + lado * 0.5, raio, mat))
	g.add_child(_cilindro_entre(b, b - d * 0.9 - lado * 0.5, raio, mat))
	_objeto(g)
	return g


func _texto(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": CLARO}, {"t": texto, "tam": 44, "forte": true, "cor": cor}], largura, pos, {"altura": 240, "centro": true})


# --- Pergunta ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Onde guardar o que se sabe", 26.0, Vector3(0, 31, -10))
	var soltos := ["tomates", "manteiga", "voos", "presidentes", "crenças", "lojas"]
	for i in soltos.size():
		var a := i * TAU / soltos.size()
		_placa([{"t": soltos[i], "tam": 48, "forte": true, "cor": [AMARELO, LARANJA, AZUL, VERDE, ROSA, VIOLETA][i]}], 10.0, Vector3(-14 + cos(a) * 15.0, 15 + sin(a) * 6.5, -7), {"altura": 170, "centro": true})
	_texto("?", 5.0, CLARO, Vector3(-14, 15, -7))
	_placa([{"t": "E como o agente organiza tudo o que sabe sobre o mundo, em categorias, objetos, eventos e tempo?", "tam": 40, "forte": true, "cor": VERMELHO}], 24.0, Vector3(24, 15, -6), {"altura": 330, "centro": true, "borda": VERMELHO})


# --- Ontologia e categorias ---

func _no(nome: String, pos: Vector3, cor: Color, largura := 11.0) -> Placa:
	return _placa([{"t": nome, "tam": 44, "forte": true, "cor": cor}], largura, pos, {"altura": 170, "centro": true, "borda": cor})


func _desenhar_arvore(cor_linha: Color) -> Dictionary:
	var placas := {}
	for nome in ARVORE:
		var p: Vector2 = ARVORE[nome]["pos"]
		placas[nome] = _no(nome, Vector3(p.x, p.y, -7), AMARELO if ARVORE[nome]["filhos"].size() > 0 else CLARO, 10.5)
		for f in ARVORE[nome]["filhos"]:
			var q: Vector2 = ARVORE[f]["pos"]
			_objeto(_cilindro_entre(Vector3(p.x, p.y - 1.0, -7.6), Vector3(q.x, q.y + 1.0, -7.6), 0.08, Kit.luz(cor_linha, 0.9)))
	return placas


func _criar_ontologia() -> void:
	_abrir(E_ONTOLOGIA)
	_titulo("Uma ontologia superior", 24.0, Vector3(0, 31, -10))
	_desenhar_arvore(CLARO)
	_texto("Versão simplificada da figura 12.1 do livro", 1.1, CLARO, Vector3(-19, 3.5, -7))


func _criar_categorias() -> void:
	_abrir(E_CATEGORIAS)
	_titulo("Categorias e herança", 22.0, Vector3(0, 31, -10))
	var niveis := [["Alimento", "comestível"], ["Fruta", "tem sementes"], ["Maçãs", "redonda"]]
	for i in 3:
		var y := 22.0 - i * 6.0
		_placa([{"t": niveis[i][0], "tam": 50, "forte": true, "cor": AMARELO}, {"t": niveis[i][1], "tam": 40, "cor": CLARO}], 14.0, Vector3(-24, y, -6), {"altura": 230, "centro": true})
		if i < 2:
			_seta(Vector3(-24, y - 2.4, -6.5), Vector3(-24, y - 3.6, -6.5), CLARO)
	_objeto(Kit.esfera(2.2, Kit.solido(Color("#d63a3a"), 0.2, 0.4, 0.1), Vector3(-6, 9, -8), 20))
	_objeto(Kit.caixa(0.25, 1.4, 0.25, Kit.solido(Color("#5a3a22")), Vector3(-6, 11.6, -8)))
	_texto("Maçã 1", 1.3, Color.WHITE, Vector3(-6, 5.8, -7))
	var herdou := _placa([{"t": "Maçã 1 herdou", "tam": 46, "forte": true, "cor": VERDE}, {"t": "comestível ✓", "tam": 44}, {"t": "tem sementes ✓", "tam": 44}, {"t": "redonda ✓", "tam": 44}], 16.0, Vector3(9, 15, -6), {"altura": 330, "centro": true, "borda": VERDE})
	_revelavel(herdou, E_CATEGORIAS, 5.0)
	_placa([{"t": "Lembra do portal 8?", "tam": 42, "forte": true, "cor": AZUL}, {"t": "∀x x ∈ Alimento ⇒ Comestível(x)", "tam": 40}], 18.0, Vector3(28, 15, -6), {"altura": 240, "centro": true, "borda": AZUL})


# --- Classificar (desafio) ---

func _criar_classificar() -> void:
	_abrir(E_CLASSIFICAR)
	_titulo("O lugar de cada coisa", 22.0, Vector3(0, 31, -10))
	_cl_placas = _desenhar_arvore(CLARO)
	_cl_marca = Node3D.new()
	var anel := Kit.anel(2.9, 0.16, Kit.luz(VERDE, 2.0))
	anel.scale = Vector3(1.9, 1.0, 1.0)
	_cl_marca.add_child(anel)
	_objeto(_cl_marca)
	_cl_rotulo = _texto("", 1.3, VERDE, Vector3.ZERO)
	_placa_cl = _placa([""], 22.0, Vector3(-22, 4.2, -5), {"altura": 230, "centro": true, "borda": VERDE})
	_atualizar_cl()


func opcoes_cl() -> Array:
	return ARVORE[cl_no]["filhos"]


func _caminho_ate(no: String) -> Array[String]:
	var r: Array[String] = [no]
	var achou := true
	while achou:
		achou = false
		for pai in ARVORE:
			if ARVORE[pai]["filhos"].has(r[0]):
				r.insert(0, pai)
				achou = true
				break
	return r


func _atualizar_cl() -> void:
	var p: Vector2 = ARVORE[cl_no]["pos"]
	_cl_marca.position = Vector3(p.x, p.y, -7.4)
	_cl_rotulo.position = Vector3(p.x, p.y + 3.4, -6.8)
	_cl_rotulo.text = Idioma.t(ITENS[cl_item]["nome"]) if cl_item < ITENS.size() else ""
	var ops := opcoes_cl()
	for nome in _cl_placas:
		var destaque: bool = not ops.is_empty() and ops[clampi(cl_sel, 0, ops.size() - 1)] == nome
		_cl_placas[nome].modulate = Color(1.6, 1.6, 0.8) if destaque else Color.WHITE
	var herdou: PackedStringArray = []
	for n in _caminho_ate(cl_no):
		herdou.append(Idioma.t(ARVORE[n]["herda"]))
	var linhas: Array = []
	if cl_item < ITENS.size():
		linhas.append({"t": Idioma.t("Herdou: ") + ", ".join(herdou.slice(1)) if herdou.size() > 1 else Idioma.t("Herdou: só existir"), "tam": 38, "forte": true, "cor": VERDE})
	var lugares: PackedStringArray = []
	for x in cl_feitos:
		lugares.append(Idioma.t(x))
	linhas.append({"t": Idioma.t("No lugar: ") + (", ".join(lugares) if not lugares.is_empty() else "—"), "tam": 36, "cor": CLARO})
	_escrever(_placa_cl, linhas)


func _tecla_cl(tecla: Key) -> bool:
	if cl_item >= ITENS.size():
		return false
	var ops := opcoes_cl()
	match tecla:
		KEY_LEFT, KEY_A:
			if not ops.is_empty():
				cl_sel = posmod(cl_sel - 1, ops.size())
		KEY_RIGHT, KEY_D:
			if not ops.is_empty():
				cl_sel = posmod(cl_sel + 1, ops.size())
		KEY_BACKSPACE:
			var c := _caminho_ate(cl_no)
			if c.size() > 1:
				cl_no = c[c.size() - 2]
				cl_sel = 0
				cl_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			if ops.is_empty():
				return false
			var escolha: String = ops[cl_sel]
			var item: Dictionary = ITENS[cl_item]
			var caminho := _caminho_ate(item["destino"])
			if not caminho.has(escolha):
				cl_aviso = Idioma.t("Esse galho não serve.") + " " + Idioma.t(item["erros"].get(escolha, "Esse galho não leva ao lugar dessa coisa."))
				efeito.emit("erro")
			else:
				cl_no = escolha
				cl_sel = 0
				cl_aviso = ""
				if escolha == item["destino"]:
					cl_feitos.append(item["nome"])
					cl_item += 1
					cl_no = "Qualquer coisa"
					efeito.emit("acerto")
					if cl_item >= ITENS.size():
						_atualizar_cl()
						return true
	_atualizar_cl()
	return false


func _texto_cl() -> String:
	if cl_item >= ITENS.size():
		return ""
	var ops := opcoes_cl()
	var partes: PackedStringArray = []
	for k in ops.size():
		partes.append(("▶ " if k == cl_sel else "") + Idioma.t(ops[k]))
	var base := Idioma.t("Coisa %d de 4: %s. Está em: %s.") % [cl_item + 1, Idioma.t(ITENS[cl_item]["nome"]), Idioma.t(cl_no)]
	var fim := cl_aviso if cl_aviso != "" else Idioma.t("Galhos: ") + "   ".join(partes)
	return base + "\n" + fim


# --- Partição ---

func _criar_particao() -> void:
	_abrir(E_PARTICAO)
	_titulo("Sem sobrar e sem repetir", 24.0, Vector3(0, 31, -10))
	# Disjuntas: dois círculos separados.
	for x in [-31.0, -23.0]:
		var c := Kit.cilindro(3.4, 3.4, 0.2, Kit.luz(AZUL if x < -27 else VERDE, 0.6), Vector3(x, 14, -9), 32)
		c.rotation.x = PI / 2.0
		_objeto(c)
	_texto("Animais", 1.1, Color.WHITE, Vector3(-31, 14, -8.5))
	_texto("Vegetais", 1.1, Color.WHITE, Vector3(-23, 14, -8.5))
	_carta("Disjuntas", "nada é as duas", Vector3(-27, 22, -6), AZUL, 18.0)
	# Exaustiva, com sobreposição.
	for i in 3:
		var c := Kit.cilindro(3.0, 3.0, 0.2, Kit.luz([LARANJA, ROSA, AMARELO][i], 0.45), Vector3(-3.5 + i * 3.5, 14, -9 - i * 0.05), 32)
		c.rotation.x = PI / 2.0
		_objeto(c)
	_texto("dupla cidadania", 1.0, Color.WHITE, Vector3(-1.75, 9.6, -8.5))
	_carta("Exaustiva", "ninguém sobra", Vector3(0, 22, -6), LARANJA, 18.0)
	# Partição: um círculo dividido ao meio.
	var m := Kit.cilindro(3.4, 3.4, 0.2, Kit.luz(VIOLETA, 0.6), Vector3(27, 14, -9), 32)
	m.rotation.x = PI / 2.0
	_objeto(m)
	_objeto(Kit.caixa(0.2, 6.8, 0.3, Kit.luz(Color.WHITE, 1.4), Vector3(27, 14, -8.7)))
	_texto("Machos", 1.0, Color.WHITE, Vector3(25.3, 14, -8.5))
	_texto("Fêmeas", 1.0, Color.WHITE, Vector3(28.7, 14, -8.5))
	_carta("Partição", "as duas coisas", Vector3(27, 22, -6), VIOLETA, 18.0)
	_titulo("Exemplos do livro: animais, norte-americanos, machos e fêmeas", 34.0, Vector3(0, 5, -7), CLARO)


# --- Partes ---

func _criar_partes() -> void:
	_abrir(E_PARTES)
	_titulo("Partes de partes", 18.0, Vector3(0, 31, -10))
	var nomes := ["Terra", "Europa", "Europa Oriental", "Romênia", "Bucareste"]
	for i in 5:
		var r := 9.5 - i * 1.9
		var d := Kit.cilindro(r, r, 0.2, Kit.luz(Color.from_hsv(0.08 + i * 0.12, 0.6, 0.9), 0.5 + i * 0.15), Vector3(-18, 14, -9 + i * 0.12), 40)
		d.rotation.x = PI / 2.0
		_objeto(d)
		_texto(nomes[i], 1.0, Color.WHITE, Vector3(-18, 14 + r - 0.9, -8.2 + i * 0.12))
	_placa([{"t": "ParteDe(Bucareste, Terra)", "tam": 42, "forte": true, "cor": VERDE}, {"t": "ninguém disse: decorre da regra", "tam": 36}], 20.0, Vector3(-18, 2.5, -5), {"altura": 200, "centro": true, "borda": VERDE})
	for i in 3:
		_objeto(Kit.esfera(1.4, Kit.solido(Color("#d63a3a"), 0.2, 0.4, 0.1), Vector3(12 + i * 3.2, 14, -8), 16))
	_objeto(Kit.caixa(11, 0.5, 4, Kit.solido(Color("#8a6a44")), Vector3(15.2, 12.3, -8)))
	_placa([{"t": "Grupo de maçãs", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "pesa 900 gramas", "tam": 40}], 15.0, Vector3(15, 21, -6), {"altura": 200, "centro": true, "borda": AMARELO})
	_placa([{"t": "Conjunto de maçãs", "tam": 44, "forte": true, "cor": CLARO}, {"t": "uma ideia: não pesa nada", "tam": 40}], 15.0, Vector3(15, 6.5, -6), {"altura": 200, "centro": true})


# --- Material ---

func _criar_material() -> void:
	_abrir(E_MATERIAL)
	_titulo("A manteiga e o tamanduá", 24.0, Vector3(0, 31, -10))
	for i in 2:
		var g := Node3D.new()
		g.add_child(Kit.caixa(3.2, 2.6, 3.2, Kit.solido(Color("#f5d76e"), 0.1, 0.6, 0.0)))
		var r := Kit.rotulo("manteiga", 1.0, Color("#3a2a10"))
		r.pixel_size = 0.9 / 96.0
		r.position = Vector3(0, 0, 1.7)
		g.add_child(r)
		g.position = Vector3(-24 + i * 3.2, 9, -8)
		_objeto(g)
		_manteiga.append(g)
	for i in 2:
		var g := Node3D.new()
		var corpo := Kit.capsula(1.3, 5.0, Kit.solido(Color("#8a6a55"), 0.0, 0.8, 0.0))
		corpo.rotation.z = PI / 2.0
		corpo.position = Vector3(1.25 if i == 1 else -1.25, 0, 0) * 0.0
		g.add_child(corpo)
		if i == 1:
			var focinho := Kit.cilindro(0.15, 0.5, 2.2, Kit.solido(Color("#8a6a55"), 0.0, 0.8, 0.0), Vector3(3.6, -0.3, 0), 8)
			focinho.rotation.z = PI / 2.0
			g.add_child(focinho)
		g.scale = Vector3(0.5, 1, 1)
		g.position = Vector3(-4 + i * 2.6, 9, -8)
		_objeto(g)
		_tamandua.append(g)
	_texto("cada metade: manteiga", 1.1, VERDE, Vector3(-22.4, 4.2, -7))
	_texto("cada metade: não é um tamanduá", 1.1, VERMELHO, Vector3(-1.4, 4.2, -7))
	_placa([{"t": "Intrínsecas", "tam": 44, "forte": true, "cor": VERDE}, {"t": "sobrevivem ao corte", "tam": 36, "cor": CLARO}, {"t": "sabor, cor, ponto de derretimento", "tam": 38}], 20.0, Vector3(25, 20, -6), {"altura": 270, "centro": true, "borda": VERDE})
	_placa([{"t": "Extrínsecas", "tam": 44, "forte": true, "cor": VERMELHO}, {"t": "não sobrevivem", "tam": 36, "cor": CLARO}, {"t": "peso, forma", "tam": 38}], 20.0, Vector3(25, 10, -6), {"altura": 270, "centro": true, "borda": VERMELHO})


# --- Eventos ---

func _criar_eventos() -> void:
	_abrir(E_EVENTOS)
	_titulo("Coisas que acontecem", 22.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(12, 0.6, 5, Kit.solido(Color("#e8e8ee"), 0.1, 0.3, 0.2), Vector3(-22, 5.3, -9)))
	for x in [-28.0, -16.0]:
		_objeto(Kit.caixa(0.6, 6, 5, Kit.solido(Color("#e8e8ee"), 0.1, 0.3, 0.2), Vector3(x, 8.3, -9)))
	_agua = Kit.caixa(11.2, 1.0, 4.4, Kit.luz(AZUL, 0.8), Vector3(-22, 6.1, -9))
	_objeto(_agua)
	_cheia = _texto("", 1.4, AZUL, Vector3(-22, 13, -8))
	# Linha do tempo com dois eventos ao mesmo tempo.
	_objeto(Kit.caixa(30, 0.12, 0.12, Kit.luz(CLARO, 0.8), Vector3(12, 8, -8)))
	var enche := Kit.caixa(20, 2.2, 0.5, Kit.solido(AZUL, 0.4, 0.5, 0.2), Vector3(9, 15, -8))
	_objeto(enche)
	_texto("Encher a banheira", 1.1, Color("#10131d"), Vector3(9, 15, -7.6))
	var escova := Kit.caixa(9, 2.2, 0.5, Kit.solido(VERDE, 0.4, 0.5, 0.2), Vector3(12, 11.5, -8))
	_objeto(escova)
	_texto("Escovar os dentes", 1.0, Color("#10131d"), Vector3(12, 11.5, -7.6))
	_texto("tempo →", 1.0, CLARO, Vector3(26, 7, -8))
	_placa([{"t": "Fluente", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "Cheia(Banheira): verdade em uns momentos, não em outros", "tam": 36}], 24.0, Vector3(12, 22.5, -6), {"altura": 230, "centro": true, "borda": AMARELO})


# --- Intervalos (desafio) ---

func _x_t(t: float) -> float:
	return T_X0 + t * T_ESCALA


func _criar_intervalos() -> void:
	_abrir(E_INTERVALOS)
	_titulo("Antes, durante, encontram", 24.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(20 * T_ESCALA, 0.12, 0.12, Kit.luz(CLARO, 0.8), Vector3(_x_t(10), 6.5, -8)))
	for m in range(0, 21, 2):
		_objeto(Kit.caixa(0.1, 0.6, 0.1, Kit.luz(CLARO, 0.8), Vector3(_x_t(m), 6.5, -8)))
		_texto(str(m), 0.9, CLARO, Vector3(_x_t(m), 5.3, -8))
	_objeto(Kit.caixa((A_FIM - A_INI) * T_ESCALA, 2.6, 0.5, Kit.solido(AZUL, 0.5, 0.5, 0.2), Vector3(_x_t((A_INI + A_FIM) / 2.0), 17, -8)))
	_texto("A", 1.6, Color("#10131d"), Vector3(_x_t((A_INI + A_FIM) / 2.0), 17, -7.6))
	_barra_b = Kit.caixa(1, 2.6, 0.5, Kit.solido(LARANJA, 0.5, 0.5, 0.2), Vector3.ZERO)
	_objeto(_barra_b)
	_rot_b = _texto("B", 1.6, Color("#10131d"), Vector3.ZERO)
	_placa_iv = _placa([""], 19.0, Vector3(30, 13, -6), {"altura": 470, "centro": true, "borda": LARANJA})
	_texto("Intervalos inventados para o exercício", 1.0, CLARO, Vector3(_x_t(10), 3.6, -7))
	_atualizar_iv()


func relacao_vale(i: int) -> bool:
	match i:
		0:
			return A_FIM == b_ini
		1:
			return A_INI < b_ini and b_fim < A_FIM
		2:
			return A_INI < b_ini and b_ini < A_FIM and A_FIM < b_fim
	return false


## Por que a relação ainda não vale, comparando começos e fins.
func _por_que_iv(i: int) -> String:
	match i:
		0:
			return Idioma.t("Para A e B se encontrarem, o fim de A (%d) precisa ser o começo de B. Agora B começa em %d.") % [A_FIM, b_ini]
		1:
			if b_ini <= A_INI:
				return Idioma.t("Para B acontecer durante A, B precisa começar depois de A (%d). Agora B começa em %d.") % [A_INI, b_ini]
			return Idioma.t("Para B acontecer durante A, B precisa terminar antes de A (%d). Agora B termina em %d.") % [A_FIM, b_fim]
		2:
			if b_ini <= A_INI:
				return Idioma.t("Para A se sobrepor a B, A precisa começar antes. Agora B começa em %d, e A em %d.") % [b_ini, A_INI]
			if b_ini >= A_FIM:
				return Idioma.t("Para A se sobrepor a B, B precisa começar antes do fim de A (%d). Agora B começa em %d.") % [A_FIM, b_ini]
			return Idioma.t("Para A se sobrepor a B, B precisa terminar depois de A (%d). Agora B termina em %d.") % [A_FIM, b_fim]
	return ""


func _atualizar_iv() -> void:
	var largura := float(b_fim - b_ini) * T_ESCALA
	_barra_b.scale = Vector3(largura, 1, 1)
	_barra_b.position = Vector3(_x_t((b_ini + b_fim) / 2.0), 11.5, -8)
	_rot_b.position = Vector3(_x_t((b_ini + b_fim) / 2.0), 11.5, -7.6)
	var linhas: Array = [{"t": Idioma.t("B: de %d a %d") % [b_ini, b_fim], "tam": 46, "forte": true, "cor": LARANJA}]
	for i in RELACOES.size():
		var feita := i < iv_passo
		var atual := i == iv_passo
		var marca := "✓ " if feita else ("▶ " if atual else "")
		var vale := Idioma.t("verdade") if relacao_vale(i) else Idioma.t("falso")
		var texto: String = ("✓ " + Idioma.t(RELACOES[i])) if feita else "%s%s: %s" % [marca, Idioma.t(RELACOES[i]), vale]
		linhas.append({"t": texto, "tam": 40, "forte": atual, "cor": VERDE if feita else (AMARELO if atual else CLARO)})
	_escrever(_placa_iv, linhas)


func _tecla_iv(tecla: Key) -> bool:
	if iv_passo >= RELACOES.size():
		return false
	match tecla:
		KEY_LEFT, KEY_A:
			if b_ini > 0:
				b_ini -= 1
				b_fim -= 1
		KEY_RIGHT, KEY_D:
			if b_fim < 20:
				b_ini += 1
				b_fim += 1
		KEY_UP, KEY_W:
			if b_fim < 20:
				b_fim += 1
		KEY_DOWN, KEY_S:
			if b_fim - b_ini > 1:
				b_fim -= 1
		KEY_ENTER, KEY_KP_ENTER:
			if relacao_vale(iv_passo):
				iv_passo += 1
				iv_aviso = ""
				efeito.emit("acerto")
				if iv_passo >= RELACOES.size():
					_atualizar_iv()
					return true
			else:
				iv_aviso = Idioma.t("Ainda não.") + " " + _por_que_iv(iv_passo)
				efeito.emit("erro")
	if tecla != KEY_ENTER and tecla != KEY_KP_ENTER:
		iv_aviso = ""
	_atualizar_iv()
	return false


func _texto_iv() -> String:
	if iv_passo >= RELACOES.size():
		return ""
	var base := Idioma.t("Relação %d de 3: %s.") % [iv_passo + 1, Idioma.t(RELACOES[iv_passo])]
	var fim := iv_aviso if iv_aviso != "" else Idioma.t("← e →: mover B. ↑ e ↓: esticar ou encolher. Enter: conferir.")
	return base + "\n" + fim


# --- Presidente ---

func _criar_presidente() -> void:
	_abrir(E_PRESIDENTE)
	_titulo("Um objeto feito de pessoas", 24.0, Vector3(0, 31, -10))
	var mandatos := [["George Washington", 1789, 1797, AZUL], ["John Adams", 1797, 1801, LARANJA], ["Thomas Jefferson", 1801, 1809, VERDE]]
	var x0 := -30.0
	var esc := 3.0
	for m in mandatos:
		var a: float = x0 + (m[1] - 1789) * esc
		var b: float = x0 + (m[2] - 1789) * esc
		_objeto(Kit.caixa(b - a - 0.2, 3.0, 0.5, Kit.solido(m[3], 0.5, 0.5, 0.2), Vector3((a + b) / 2.0, 15, -8)))
		_texto(m[0], 1.0, Color("#10131d"), Vector3((a + b) / 2.0, 15, -7.6))
		_texto(str(m[1]), 1.0, CLARO, Vector3(a, 12.4, -8))
	_texto("1809", 1.0, CLARO, Vector3(x0 + 20 * esc, 12.4, -8))
	_texto("Presidente(Estados Unidos)", 1.6, AMARELO, Vector3(0, 19.5, -8))
	_placa([{"t": "Um termo, um objeto", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "que muda de pessoa com o tempo", "tam": 38}], 24.0, Vector3(0, 7.5, -6), {"altura": 200, "centro": true, "borda": AMARELO})


# --- Crenças ---

func _criar_crencas() -> void:
	_abrir(E_CRENCAS)
	_titulo("O que Lois sabe", 18.0, Vector3(0, 31, -10))
	var mundos := [["w0", "Clark é o Super-Homem", VERDE], ["w1", "Clark é só um repórter", VERMELHO], ["w2", "Clark é o Super-Homem", VERDE], ["w3", "Clark é só um repórter", VERMELHO]]
	var lois := Vector3(-26, 13, -8)
	_objeto(Kit.cilindro(1.0, 1.4, 4.0, Kit.luz(ROSA, 1.1), lois + Vector3(0, -1, 0), 12))
	_objeto(Kit.esfera(1.0, Kit.luz(Color.WHITE, 1.1), lois + Vector3(0, 1.9, 0), 12))
	_texto("Lois", 1.3, ROSA, lois + Vector3(0, -4.0, 0.5))
	for i in 4:
		var p := Vector3(-10 + (i % 2) * 14.0, 19 - int(i / 2.0) * 9.0, -9)
		_objeto(Kit.esfera(2.0, Kit.luz(mundos[i][2], 0.7), p, 16))
		_texto(mundos[i][0], 1.3, Color.WHITE, p + Vector3(0, 0, 2.2))
		_texto(mundos[i][1], 1.0, Color.WHITE, p + Vector3(0, -2.9, 1))
		_seta(lois + Vector3(1.5, 0, 0.5), p + (lois - p).normalized() * 2.4, CLARO, 0.08)
	_placa([{"t": "Lois sabe P", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "quando P vale em todos os mundos que ela acha possíveis", "tam": 36}], 18.0, Vector3(28, 15, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_titulo("Exemplo do livro, com personagens de ficção", 24.0, Vector3(-6, 4.0, -7), CLARO)


# --- Redes semânticas ---

func _criar_redes() -> void:
	_abrir(E_REDES)
	_titulo("Bolhas e setas", 18.0, Vector3(0, 31, -10))
	var nos := {"Pessoas": Vector3(-6, 21, -7), "Pessoas femininas": Vector3(-20, 13, -7), "Pessoas masculinas": Vector3(8, 13, -7), "Maria": Vector3(-20, 5, -7), "João": Vector3(8, 5, -7)}
	for n in nos:
		var cor := AMARELO if n.begins_with("Pessoas") else AZUL
		_no(n, nos[n], cor, 12.0)
	_seta(nos["Pessoas femininas"] + Vector3(2, 1.4, 0), nos["Pessoas"] + Vector3(-2, -1.4, 0), CLARO)
	_seta(nos["Pessoas masculinas"] + Vector3(-2, 1.4, 0), nos["Pessoas"] + Vector3(2, -1.4, 0), CLARO)
	_seta(nos["Maria"] + Vector3(0, 1.4, 0), nos["Pessoas femininas"] + Vector3(0, -1.4, 0), CLARO)
	_seta(nos["João"] + Vector3(0, 1.4, 0), nos["Pessoas masculinas"] + Vector3(0, -1.4, 0), CLARO)
	_seta(nos["Maria"] + Vector3(6.2, 0, 0), nos["João"] + Vector3(-6.2, 0, 0), ROSA)
	_texto("SubconjuntoDe", 0.9, CLARO, Vector3(-15, 18, -6.5))
	_texto("ElementoDe", 0.9, CLARO, Vector3(-24.5, 9, -6.5))
	_texto("IrmãDe", 0.9, ROSA, Vector3(-6, 6.2, -6.5))
	_texto("Pernas: 2", 1.2, VERDE, nos["Pessoas"] + Vector3(9.5, 0, 0.5))
	_texto("Pernas: 1", 1.2, LARANJA, nos["João"] + Vector3(9.5, 0, 0.5))
	_placa([{"t": "O mais específico vence", "tam": 44, "forte": true, "cor": LARANJA}, {"t": "Duas pernas é só o valor padrão", "tam": 38}], 18.0, Vector3(28, 18, -6), {"altura": 250, "centro": true, "borda": LARANJA})
	_placa([{"t": "Porfírio, por volta de 300", "tam": 38}, {"t": "Peirce, 1909", "tam": 38}, {"t": "Quillian, 1961", "tam": 38}], 18.0, Vector3(28, 8, -6), {"altura": 250, "centro": true})


# --- Valores padrão (desafio) ---

func _criar_default() -> void:
	_abrir(E_DEFAULT)
	_titulo("Conclusões que podem cair", 24.0, Vector3(0, 31, -10))
	_placa_fatos = _placa([""], 22.0, Vector3(-22, 14, -6), {"altura": 470, "centro": true, "borda": AZUL})
	_placa_conc = _placa([""], 30.0, Vector3(13, 14, -6), {"altura": 470, "centro": true, "borda": VERDE})
	_placa([{"t": "Regras", "tam": 22, "forte": true, "cor": CLARO}, {"t": "Pássaros voam, por padrão · Pinguim é pássaro e não voa · Quacres são pacifistas, por padrão · Republicanos não são, por padrão", "tam": 19}], 50.0, Vector3(-4, 4.6, -6), {"altura": 160, "centro": true})
	_atualizar_df()


## O que o agente conclui com os fatos ligados, e por quê.
func conclusoes() -> Dictionary:
	var c := {}
	var passaro := fatos_ligados[0] or fatos_ligados[1]
	if fatos_ligados[1]:
		if not fatos_ligados[0]:
			c["Pássaro(Tweety)"] = Idioma.t("todo pinguim é pássaro")
		c["¬Voa(Tweety)"] = Idioma.t("pinguins não voam, e isso é mais específico que o padrão")
	elif passaro:
		c["Voa(Tweety)"] = Idioma.t("por padrão: pássaros voam, e nada diz o contrário")
	if fatos_ligados[2] and fatos_ligados[3]:
		c["Pacifista(Nixon)?"] = Idioma.t("os dois padrões empatam: nada se conclui")
	elif fatos_ligados[2]:
		c["Pacifista(Nixon)"] = Idioma.t("por padrão: quacres são pacifistas")
	elif fatos_ligados[3]:
		c["¬Pacifista(Nixon)"] = Idioma.t("por padrão: republicanos não são pacifistas")
	return c


func _atualizar_df() -> void:
	var fl: Array = [{"t": "Fatos", "tam": 46, "forte": true, "cor": AZUL}]
	for i in FATOS.size():
		fl.append({"t": ("▶ " if i == df_sel else "") + "%d. %s %s" % [i + 1, Idioma.t(FATOS[i]), "●" if fatos_ligados[i] else "○"], "tam": 42, "forte": fatos_ligados[i], "cor": Color.WHITE if fatos_ligados[i] else ESCURO * 2.0})
	_escrever(_placa_fatos, fl)
	var c := conclusoes()
	var cl: Array = [{"t": "Conclusões e motivos", "tam": 46, "forte": true, "cor": VERDE}]
	if c.is_empty():
		cl.append({"t": "nenhuma", "tam": 38, "cor": CLARO})
	for k in c:
		cl.append({"t": "%s ← %s" % [Idioma.t(k), c[k]], "tam": 34, "forte": true, "cor": AMARELO if k.ends_with("?") else Color.WHITE})
	for r in _df_retiradas:
		cl.append({"t": Idioma.t("retirada: %s") % Idioma.t(r), "tam": 32, "cor": VERMELHO})
	_escrever(_placa_conc, cl)


func _tecla_df(tecla: Key) -> bool:
	var i := -1
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			df_sel = posmod(df_sel - 1, FATOS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			df_sel = posmod(df_sel + 1, FATOS.size())
		KEY_ENTER, KEY_KP_ENTER:
			i = df_sel
		KEY_1, KEY_KP_1:
			i = 0
		KEY_2, KEY_KP_2:
			i = 1
		KEY_3, KEY_KP_3:
			i = 2
		KEY_4, KEY_KP_4:
			i = 3
	if i < 0:
		_atualizar_df()
		return false
	df_sel = i
	var antes := conclusoes()
	fatos_ligados[i] = not fatos_ligados[i]
	var depois := conclusoes()
	_df_retiradas.clear()
	for k in antes:
		if not depois.has(k):
			_df_retiradas.append(k)
	df_aviso = ""
	match df_passo:
		0:
			if depois.has("Voa(Tweety)"):
				df_passo = 1
				efeito.emit("acerto")
			elif fatos_ligados[1] and i == 1:
				df_aviso = Idioma.t("Com Pinguim ligado, o padrão não vale: pinguins não voam. Para ver o padrão funcionar, desligue Pinguim e ligue só Pássaro.")
		1:
			if antes.has("Voa(Tweety)") and not depois.has("Voa(Tweety)"):
				if fatos_ligados[0] and i == 1:
					df_passo = 2
					efeito.emit("acerto")
				else:
					df_aviso = Idioma.t("Desligar Pássaro também apaga a conclusão, mas isso a lógica comum já faz. Ligue Pássaro de novo e derrube a conclusão acrescentando um fato.")
					efeito.emit("erro")
		2:
			if fatos_ligados[2] and fatos_ligados[3]:
				_atualizar_df()
				return true
	_atualizar_df()
	return false


func _texto_df() -> String:
	var passos := [
		"Passo 1 de 3: faça o agente concluir que Tweety voa.",
		"Passo 2 de 3: derrube essa conclusão acrescentando um fato, sem desligar nenhum.",
		"Passo 3 de 3: Nixon era quacre e republicano. Ligue os dois fatos dele.",
	]
	var base: String = Idioma.t(passos[mini(df_passo, 2)])
	var fim := df_aviso if df_aviso != "" else Idioma.t("Setas: escolher o fato. Enter: ligar ou desligar.")
	return base + "\n" + fim


# --- Compras ---

func _criar_compras() -> void:
	_abrir(E_COMPRAS)
	_titulo("Um agente de compras", 22.0, Vector3(0, 31, -10))
	var ofertas := [["A", "1,4 GHz · 2 GB · 250 GB", "US$ 299"], ["B", "1,2 GHz · 4 GB · 350 GB", "US$ 500"], ["C", "1,2 GHz · 2 GB · 250 GB", "US$ 399"]]
	for i in 3:
		_placa([{"t": "Oferta " + ofertas[i][0], "tam": 50, "forte": true, "cor": AMARELO}, {"t": ofertas[i][1], "tam": 40}, {"t": ofertas[i][2], "tam": 46, "forte": true, "cor": VERDE}], 20.0, Vector3(-24 + i * 24.0, 15, -6), {"altura": 280, "centro": true})
	_compras_x = Node3D.new()
	_compras_x.add_child(_cilindro_entre(Vector3(-5, -3, 0), Vector3(5, 3, 0), 0.35, Kit.luz(VERMELHO, 2.0)))
	_compras_x.add_child(_cilindro_entre(Vector3(-5, 3, 0), Vector3(5, -3, 0), 0.35, Kit.luz(VERMELHO, 2.0)))
	_compras_x.position = Vector3(24, 15, -5)
	_objeto(_compras_x)
	_compras_x.visible = false
	var dom := _texto("A domina C: mais barata e mais rápida", 1.3, VERMELHO, Vector3(12, 7, -6))
	_compras_x.set_meta("rotulo", dom)
	_titulo("Exemplo do livro", 14.0, Vector3(0, 4.0, -7), CLARO)


# --- Hoje ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_grafo = Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var pontos: Array[Vector3] = []
	for i in 22:
		var p := Vector3(rng.randf_range(-9, 9), rng.randf_range(-6, 6), rng.randf_range(-3, 3))
		pontos.append(p)
		_grafo.add_child(Kit.esfera(0.45, Kit.luz(Color.from_hsv(rng.randf(), 0.5, 1.0), 1.4), p, 10))
	for i in pontos.size():
		for j in range(i + 1, pontos.size()):
			if pontos[i].distance_to(pontos[j]) < 5.2:
				_grafo.add_child(_cilindro_entre(pontos[i], pontos[j], 0.05, Kit.luz(CLARO, 0.6)))
	_grafo.position = Vector3(-22, 14, -9)
	_objeto(_grafo)
	_placa([{"t": "Wikidata, 2025", "tam": 44, "forte": true, "cor": AZUL}, {"t": "mais de 115 milhões de itens, livres", "tam": 38}], 26.0, Vector3(15, 24, -6), {"altura": 200, "centro": true, "borda": AZUL})
	_placa([{"t": "Grafo do Google, 2020", "tam": 44, "forte": true, "cor": VERDE}, {"t": "500 bilhões de fatos sobre 5 bilhões de entidades", "tam": 36}], 26.0, Vector3(15, 17.5, -6), {"altura": 200, "centro": true, "borda": VERDE})
	_placa([{"t": "GraphRAG, 2024", "tam": 44, "forte": true, "cor": ROSA}, {"t": "um modelo monta o grafo, e o RAG busca nele", "tam": 36}], 26.0, Vector3(15, 11, -6), {"altura": 200, "centro": true, "borda": ROSA})
	_placa([{"t": "Cyc, desde 1984", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "Douglas Lenat morreu em 2023", "tam": 36}], 26.0, Vector3(15, 4.5, -6), {"altura": 200, "centro": true, "borda": AMARELO})


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("Cada fato no seu lugar", 24.0, Vector3(0, 31, -10))
	var cartas := [["Categorias", "e herança", AMARELO], ["Partes", "e materiais", LARANJA], ["Eventos", "e tempo", AZUL], ["Crenças", "e padrões", ROSA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E se o agente não tiver certeza de nada, e precisar raciocinar com chances?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 230, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_CLASSIFICAR:
			return _texto_cl()
		E_INTERVALOS:
			return _texto_iv()
		E_DEFAULT:
			return _texto_df()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_CLASSIFICAR:
			return _tecla_cl(tecla)
		E_INTERVALOS:
			return _tecla_iv(tecla)
		E_DEFAULT:
			return _tecla_df(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_COMPRAS:
		_compras_previu = true


func atualizar(dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	if _dica_suja:
		_dica_suja = false
		if jornada.em_desafio():
			jornada._avisar_desafio()
	var mostrou := _compras_previu or _indice > E_COMPRAS
	_compras_x.visible = mostrou
	(_compras_x.get_meta("rotulo") as Node3D).visible = mostrou
	if _indice == E_MATERIAL:
		var f := smoothstep(0.2, 0.6, fposmod(t / 5.0, 1.0))
		_manteiga[0].position.x = -24.0 - f * 2.5
		_manteiga[1].position.x = -20.8 + f * 2.5
		_tamandua[0].position.x = -4.0 - f * 2.5
		_tamandua[1].position.x = -1.4 + f * 2.5
	if _indice == E_EVENTOS:
		var f := fposmod(t / 8.0, 1.0)
		var nivel := lerpf(0.3, 4.6, smoothstep(0.0, 0.8, f))
		_agua.scale = Vector3(1, nivel, 1)
		_agua.position.y = 5.6 + nivel / 2.0
		_cheia.text = "T(Cheia(Banheira), t) ✓" if f > 0.8 else "T(Cheia(Banheira), t) ✗"
		_cheia.modulate = VERDE if f > 0.8 else VERMELHO
	if _indice == E_HOJE:
		_grafo.rotation.y = t * 0.3

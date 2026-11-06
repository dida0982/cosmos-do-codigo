class_name MundoRag
extends MundoEstacoes
## Planeta IA, tema RAG: você é o trecho do manual que vira a fonte da resposta.
## O manual e as perguntas são inventados. Os vetores foram calculados de verdade
## (veja ferramentas/rag/calcular_vetores.py) e as notas da estação "pratica" são calculadas aqui, ao vivo.

const COR := Color("#ff4d6d")
const AZUL := Color("#4cc9ff")
const VERDE := Color("#45e08a")
const OURO := Color("#f2c14e")
const VIOLETA := Color("#b388ff")
const LARANJA := Color("#ff8a3d")
const VERMELHO := Color("#ff5a4d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#2d3550")

const E_LEMBRA := 0
const E_SEM_RAG := 1
const E_IDEIA := 2
const E_CORTAR := 3
const E_VETOR := 4
const E_ESTANTE := 5
const E_BUSCA := 6
const E_PROMPT := 7
const E_GERAR := 8
const E_TROCA := 9
const E_ORIGEM := 10
const E_EXPERIMENTO := 11
const E_PRATICA := 12
const E_CUIDADOS := 13
const E_FIM := 14

const PERGUNTA := "Qual é o prazo para trocar um produto?"
const NOMES: Array[String] = ["Entrega", "Pagamento", "Troca", "Reembolso", "Frete", "Garantia", "Atendimento", "Lojas"]
## As oito primeiras frases do manual, encurtadas para caber na tela do desafio do corte.
const FRASES_CORTE: Array[String] = [
	"Entregamos para todo o Brasil.",
	"O prazo de entrega é de 3 a 10 dias úteis.",
	"Aceitamos Pix, boleto e cartão em até 10 vezes.",
	"Pagamentos com Pix ganham 5% de desconto.",
	"Você pode trocar qualquer produto, na embalagem original.",
	"O prazo é de até 30 dias após o recebimento.",
	"Se preferir devolver, o dinheiro volta pela mesma forma.",
	"O reembolso aparece em até duas faturas do cartão.",
]
const TAMANHOS: Array[int] = [1, 2, 6]
const TAMANHO_CERTO := 1
const CORES_TRECHO: Array[Color] = [Color("#2d4a6e"), Color("#4a2d6e"), Color("#2d6e55"), Color("#6e4a2d")]
## Respostas escritas por nós, como exemplo do que um modelo diria com os trechos encontrados.
const RESPOSTAS: Array[Dictionary] = [
	{"r": "Você pode trocar em até 60 dias após o recebimento, na embalagem original.", "fonte": "Fonte: trecho 3 (Troca)", "nota": ""},
	{"r": "A entrega leva de 3 a 10 dias úteis, conforme a região.", "fonte": "Fonte: trecho 1 (Entrega)", "nota": ""},
	{"r": "Sim: no cartão de crédito, em até 10 vezes sem juros.", "fonte": "Fonte: trecho 2 (Pagamento)", "nota": "O primeiro lugar falou de cartão, mas de reembolso. O modelo leu os três e usou o certo."},
	{"r": "Sim: eletrônicos têm 12 meses de garantia. Envie a nota fiscal e uma foto.", "fonte": "Fonte: trecho 6 (Garantia)", "nota": ""},
	{"r": "Sim, temos loja em Brasília. Você pode até retirar lá o que comprar no site.", "fonte": "Fonte: trecho 8 (Lojas)", "nota": ""},
	{"r": "Não encontrei essa informação no manual. Fale com o atendimento para confirmar.", "fonte": "Sem fonte: nenhum trecho fala disso", "nota": "As notas foram baixas. A instrução manda dizer que não sabe."},
]
const PERGUNTA_SEM_RESPOSTA := 5
## Onde fica o nome de cada trecho no mapa, para pontos vizinhos não se cobrirem.
const ROTULO_MAPA: Array[Vector3] = [Vector3(3.6, 1.0, 0.5), Vector3(3.8, 1.3, 0.5), Vector3(3.2, 1.2, 0.5), Vector3(4.2, 0.9, 0.5), Vector3(-3.0, 1.4, 0.5), Vector3(3.8, 0.9, 0.5), Vector3(-5.2, 0.0, 0.5), Vector3(0, 1.7, 0.5)]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var trecho := Node3D.new()
		trecho.add_child(Kit.caixa(2.2, 2.8, 0.2, Kit.luz(MundoRag.OURO, 1.4)))
		for i in 3:
			trecho.add_child(Kit.caixa(1.6, 0.16, 0.1, Kit.luz(Color("#1a1d29"), 0.4), Vector3(0, 0.7 - i * 0.6, 0.15)))
		formas["trecho"] = trecho
		var vetor := Node3D.new()
		var alturas := [1.2, 2.2, 0.7, 1.8, 1.0]
		for i in alturas.size():
			vetor.add_child(Kit.caixa(0.4, alturas[i], 0.4, Kit.luz(MundoRag.VIOLETA, 1.5), Vector3(-1.0 + i * 0.5, alturas[i] / 2.0 - 1.0, 0)))
		formas["vetor"] = vetor
		var prompt := Node3D.new()
		var cores := [Color("#ff9fb2"), MundoRag.OURO, Color("#9ff5c4")]
		for i in 3:
			prompt.add_child(Kit.caixa(2.6, 0.7, 0.3, Kit.luz(cores[i], 1.4), Vector3(0, 0.9 - i * 0.9, 0)))
		formas["prompt"] = prompt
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
var _revelar: Array[Dictionary] = []
var dados := {}

# Corte.
var co_sel := 0
var co_aviso := ""
var _co_fundos: Array[MeshInstance3D] = []
var _co_rotulos: Array[Label3D] = []
var _placa_corte: Placa

# Busca.
var bu_sel := 0
var bu_marcados: Array[int] = []
var bu_aviso := ""
var _bu_pontos: Array[MeshInstance3D] = []
var _bu_cursor: Node3D
var _bu_notas: Array[Label3D] = []
var _bu_linhas: Array[Node3D] = []

# Troca.
var tr_passo := 0
var tr_aviso := ""
var _tr_velho: Placa
var _tr_novo: Placa
var _tr_resposta: Placa
var _tr_ponto: MeshInstance3D

# Prática.
var pr_sel := 0
var pr_feitas: Array[int] = []
var pr_aviso := ""
var _placa_perguntas: Placa
var _placa_notas: Placa
var _placa_resposta: Placa

# Previsão.
var _alucinacao: Node3D
var _previu := false


func _init(def: Dictionary) -> void:
	dados = JSON.parse_string(FileAccess.get_file_as_string("res://conteudo/jornadas/ia-rag.vetores.json"))
	add_child(Kit.ambiente(COR, 0.14, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.16, 0.24))
	add_child(chao)

	var vias: Array = []
	for i in 15:
		vias.append({"p": Vector3(-462 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 46, 44, 44, 46, 44, 44, 46, 44, 44]
	construir_caminho(def, vias, recuo, COR)
	jogador = Jogador.new()

	_criar_lembra()
	_criar_sem_rag()
	_criar_ideia()
	_criar_cortar()
	_criar_vetor()
	_criar_estante()
	_criar_busca()
	_criar_prompt()
	_criar_gerar()
	_criar_troca()
	_criar_origem()
	_criar_experimento()
	_criar_pratica()
	_criar_cuidados()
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


func _seta(a: Vector3, b: Vector3, cor: Color, raio := 0.15) -> Node3D:
	var g := Node3D.new()
	var mat := Kit.luz(cor, 1.3)
	g.add_child(_cilindro_entre(a, b, raio, mat))
	var d := (b - a).normalized()
	var lado := Vector3(-d.y, d.x, 0)
	g.add_child(_cilindro_entre(b, b - d * 1.0 + lado * 0.6, raio, mat))
	g.add_child(_cilindro_entre(b, b - d * 1.0 - lado * 0.6, raio, mat))
	_objeto(g)
	return g


func _texto(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


func _nota(x: float) -> String:
	return ("%.2f" % x).replace(".", ",")


## Produto escalar: os vetores já vêm normalizados, então isso é a similaridade de cosseno.
static func similaridade(a: Array, b: Array) -> float:
	var s := 0.0
	for i in a.size():
		s += float(a[i]) * float(b[i])
	return s


## Os trechos ordenados pela nota contra a pergunta "q". Com "nova", o trecho da troca já tem 60 dias.
func ranking(q: int, nova := true) -> Array:
	var vq: Array = dados["vetores_perguntas"][q]
	var lista: Array = []
	for i in 8:
		var vt: Array = dados["vetor_troca_nova"] if nova and i == 2 else dados["vetores_trechos"][i]
		lista.append([i, similaridade(vq, vt)])
	lista.sort_custom(func(a, b): return a[1] > b[1])
	return lista


func _pos_mapa(p: Array, centro: Vector3, escala: Vector2) -> Vector3:
	return centro + Vector3(float(p[0]) * escala.x, float(p[1]) * escala.y, 0)


## O mapa do significado: os 8 trechos na projeção 2D real. Devolve as esferas.
func _mapa(centro: Vector3, escala: Vector2) -> Array[MeshInstance3D]:
	var pontos: Array[MeshInstance3D] = []
	_objeto(Kit.caixa(escala.x * 2.0 + 10.0, escala.y * 2.0 + 7.0, 0.2, Kit.solido(Color("#141826"), 0.1, 0.9, 0.0), centro + Vector3(0, 0, -1.2)))
	for i in 8:
		var p := _pos_mapa(dados["mapa_trechos"][i], centro, escala)
		var esfera := Kit.esfera(0.9, Kit.luz(VIOLETA, 1.4), p, 12)
		_objeto(esfera)
		pontos.append(esfera)
		_texto(NOMES[i], 1.2, Color.WHITE, p + ROTULO_MAPA[i])
	return pontos


# --- Lembra e sem RAG ---

func _criar_lembra() -> void:
	_abrir(E_LEMBRA)
	_titulo("De volta ao chatbot", 22.0, Vector3(0, 31, -10))
	_placa([{"t": "A pergunta do chatbot", "tam": 44, "cor": Color("#ffb3c1")}, {"t": PERGUNTA, "tam": 52, "forte": true}], 22.0, Vector3(-22, 18, -6), {"altura": 300, "centro": true, "borda": COR})
	_placa([
		{"t": "Manual da loja (inventado)", "tam": 46, "forte": true, "cor": CLARO},
		{"t": "Entregamos para todo o Brasil...", "tam": 38, "cor": CLARO},
		{"t": "Aceitamos Pix, boleto e cartão...", "tam": 38, "cor": CLARO},
		{"t": "Você pode trocar qualquer produto...", "tam": 40, "forte": true, "cor": OURO},
		{"t": "O prazo é de até 30 dias após o recebimento.", "tam": 40, "forte": true, "cor": OURO},
		{"t": "Se preferir devolver o produto...", "tam": 38, "cor": CLARO},
	], 24.0, Vector3(18, 15, -6), {"altura": 430, "centro": true, "borda": OURO})
	_texto("você está aqui", 1.4, OURO, Vector3(18, 5.0, -5.5))


func _criar_sem_rag() -> void:
	_abrir(E_SEM_RAG)
	_titulo("O modelo sozinho", 18.0, Vector3(0, 31, -10))
	# A rede do modelo: o que ele leu no treino está nos pesos.
	var centro := Vector3(-18, 14, -9)
	var nos: Array[Vector3] = []
	for i in 12:
		var a := i * TAU / 12.0
		nos.append(centro + Vector3(cos(a) * 7.0, sin(a) * 6.0, 0))
	for i in nos.size():
		_objeto(Kit.esfera(0.6, Kit.luz(VIOLETA, 1.4), nos[i], 8))
		_objeto(_cilindro_entre(nos[i], nos[(i + 5) % nos.size()], 0.06, Kit.luz(AZUL, 0.8)))
	_texto("pesos: o que ele leu no treino", 1.3, CLARO, centro + Vector3(0, 7.8, 1))
	_placa([{"t": "Manual da loja", "tam": 60, "forte": true, "cor": OURO}, {"t": "nunca esteve no treino", "tam": 52}], 18.0, Vector3(21, 18, -6), {"altura": 220, "centro": true, "borda": OURO})
	_objeto(Kit.caixa(0.6, 16, 3, Kit.solido(VERMELHO, 0.4, 0.5, 0.2), Vector3(6, 12, -8)))
	_alucinacao = _placa([{"t": "\"O prazo de troca é de 7 dias!\"", "tam": 50, "forte": true, "cor": VERMELHO}, {"t": "Inventado, com toda a confiança", "tam": 42}], 22.0, Vector3(-18, 5.5, -5), {"altura": 200, "centro": true, "borda": VERMELHO})


func _criar_ideia() -> void:
	_abrir(E_IDEIA)
	_titulo("Prova com consulta", 20.0, Vector3(0, 31, -10))
	var passos := [["R", "Recuperar", "os trechos do assunto", AZUL], ["A", "Aumentar", "o pedido com eles", OURO], ["G", "Gerar", "a resposta", COR]]
	for i in passos.size():
		var x := -24 + i * 24.0
		var p := _placa([{"t": passos[i][0], "tam": 96, "forte": true, "cor": passos[i][3]}, {"t": passos[i][1], "tam": 54, "forte": true}, {"t": passos[i][2], "tam": 42, "cor": CLARO}], 18.0, Vector3(x, 16, -6), {"altura": 440, "centro": true, "borda": passos[i][3]})
		_revelavel(p, E_IDEIA, 2.0 + i * 2.5)
		if i < 2:
			var s := _seta(Vector3(x + 9.5, 16, -6.5), Vector3(x + 14.5, 16, -6.5), CLARO)
			_revelavel(s, E_IDEIA, 3.2 + i * 2.5)
	_titulo("Retrieval-Augmented Generation", 30.0, Vector3(0, 5, -7), CLARO)


# --- Cortar ---

func _criar_cortar() -> void:
	_abrir(E_CORTAR)
	_titulo("Cortar o manual", 18.0, Vector3(0, 31.5, -10))
	for i in FRASES_CORTE.size():
		var y := 22.0 - i * 2.2
		var fundo := Kit.caixa(32, 2.0, 0.3, Kit.solido(ESCURO, 0.2, 0.7, 0.05), Vector3(-12, y, -8.6))
		_objeto(fundo)
		_co_fundos.append(fundo)
		_texto(FRASES_CORTE[i], 1.15, Color.WHITE, Vector3(-12, y, -8.2))
		_co_rotulos.append(_texto("", 1.0, OURO, Vector3(-31.5, y, -8.2)))
	_placa_corte = _placa([""], 20.0, Vector3(25, 15, -6), {"altura": 420, "centro": true, "borda": OURO})
	_atualizar_corte()


func _trecho_da_frase(frase: int) -> int:
	return int(frase / TAMANHOS[co_sel])


func _atualizar_corte() -> void:
	var tamanho := TAMANHOS[co_sel]
	for i in FRASES_CORTE.size():
		var t := _trecho_da_frase(i)
		var mat: StandardMaterial3D = _co_fundos[i].material_override
		var cor := CORES_TRECHO[t % CORES_TRECHO.size()]
		mat.albedo_color = cor
		mat.emission = cor
		_co_rotulos[i].text = (Idioma.t("trecho %d") % (t + 1)) if i % tamanho == 0 else ""
	var nomes := ["Pequeno: 1 frase", "Médio: 2 frases", "Grande: 6 frases"]
	var linhas: Array = [{"t": "Tamanho do corte", "tam": 50, "forte": true, "cor": OURO}]
	for k in nomes.size():
		linhas.append({"t": ("▶ " if k == co_sel else "") + nomes[k], "tam": 46, "forte": k == co_sel, "cor": OURO if k == co_sel else Color.WHITE})
	var t30 := _trecho_da_frase(5)
	linhas.append({"t": "O \"30 dias\" ficou no trecho %d" % (t30 + 1), "tam": 40, "cor": CLARO})
	_placa_corte.escrever(linhas)


## O que dá errado em cada tamanho, ou "" se a regra de troca ficou inteira e sozinha.
func problema_do_corte(tamanho: int) -> String:
	match tamanho:
		1:
			return "O trecho \"O prazo é de até 30 dias\" perdeu o assunto: 30 dias para quê? A busca pela troca não acha esse trecho."
		6:
			return "Um trecho só mistura entrega, pagamento e troca, com dois prazos diferentes. O modelo pode confundir os 3 a 10 dias da entrega com os 30 dias da troca."
	return ""


func _tecla_cortar(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			co_sel = posmod(co_sel - 1, TAMANHOS.size())
			co_aviso = ""
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			co_sel = posmod(co_sel + 1, TAMANHOS.size())
			co_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var p := problema_do_corte(TAMANHOS[co_sel])
			if p != "":
				co_aviso = p
				efeito.emit("erro")
			else:
				co_aviso = ""
				efeito.emit("acerto")
				_atualizar_corte()
				return true
		_:
			return false
	_atualizar_corte()
	return false


func _texto_cortar() -> String:
	var fim := co_aviso if co_aviso != "" else "← e →: tamanho do corte. Enter: confirmar."
	return "Corte em trechos de %d frase%s.\n%s" % [TAMANHOS[co_sel], "" if TAMANHOS[co_sel] == 1 else "s", fim]


# --- Vetor e estante ---

func _criar_vetor() -> void:
	_abrir(E_VETOR)
	_titulo("O mapa do significado", 22.0, Vector3(0, 31, -10))
	var centro := Vector3(-8, 15, -9)
	var escala := Vector2(15, 9)
	_mapa(centro, escala)
	# Os três trechos de dinheiro ficam juntos.
	var dinheiro := Vector3.ZERO
	for i in [1, 3, 4]:
		dinheiro += _pos_mapa(dados["mapa_trechos"][i], centro, escala) / 3.0
	var anel := Kit.anel(6.5, 0.18, Kit.luz(OURO, 1.3), dinheiro + Vector3(0, 0.5, 0.3))
	_objeto(anel)
	_revelavel(anel, E_VETOR, 6.0)
	var rot := _texto("dinheiro", 1.4, OURO, dinheiro + Vector3(0, -3.2, 0.6))
	_revelavel(rot, E_VETOR, 6.0)
	_placa([{"t": "Vetores de verdade", "tam": 60, "forte": true, "cor": VIOLETA}, {"t": "768 números por trecho, achatados em 2 para caber na tela", "tam": 50}], 20.0, Vector3(28, 15, -6), {"altura": 380, "centro": true, "borda": VIOLETA})


func _criar_estante() -> void:
	_abrir(E_ESTANTE)
	_titulo("A estante de vetores", 22.0, Vector3(0, 31, -10))
	for prateleira in 2:
		var y := 9.0 + prateleira * 9.0
		_objeto(Kit.caixa(40, 0.6, 5, Kit.solido(Color("#4a3a2a"), 0.1, 0.8, 0.0), Vector3(-6, y - 0.5, -9)))
		for k in 4:
			var i := prateleira * 4 + k
			var x := -21 + k * 10.0
			var cor := OURO if i == 2 else VIOLETA
			for b in 5:
				var h := 1.2 + fposmod(sin(i * 3.1 + b * 1.7) * 3.0, 3.0)
				_objeto(Kit.caixa(0.6, h, 0.6, Kit.luz(cor, 1.2), Vector3(x - 1.6 + b * 0.8, y + h / 2.0, -9)))
			_texto(NOMES[i], 1.1, Color.WHITE, Vector3(x, y + 5.2, -8))
	_placa([{"t": "Indexar", "tam": 64, "forte": true, "cor": OURO}, {"t": "Cortar, virar vetor, guardar", "tam": 52}, {"t": "Antes de qualquer pergunta", "tam": 52, "forte": true, "cor": VERDE}], 20.0, Vector3(29, 14, -6), {"altura": 360, "centro": true, "borda": OURO})


# --- Busca ---

const BU_CENTRO := Vector3(-8, 14, -9)
const BU_ESCALA := Vector2(15, 8.5)


func _criar_busca() -> void:
	_abrir(E_BUSCA)
	_titulo("A busca pelo mais próximo", 24.0, Vector3(0, 31.5, -10))
	_bu_pontos = _mapa(BU_CENTRO, BU_ESCALA)
	var pq := _pos_mapa(dados["mapa_perguntas"][0], BU_CENTRO, BU_ESCALA)
	_objeto(Kit.esfera(1.1, Kit.luz(COR, 1.8), pq, 14))
	_texto("pergunta", 1.3, COR, pq + Vector3(-4.0, -1.4, 0.5))
	_bu_cursor = Node3D.new()
	_bu_cursor.add_child(Kit.anel(1.7, 0.16, Kit.luz(OURO, 1.6)))
	_objeto(_bu_cursor)
	for k in 3:
		var linha := Node3D.new()
		_objeto(linha)
		_bu_linhas.append(linha)
		var n := _texto("", 1.2, OURO, Vector3.ZERO)
		_bu_notas.append(n)
	_atualizar_busca()


## Os três trechos mais próximos da pergunta, na ordem certa (pela nota real).
func ordem_busca() -> Array[int]:
	var r: Array[int] = []
	for par in ranking(0, false).slice(0, 3):
		r.append(int(par[0]))
	return r


func _atualizar_busca() -> void:
	_bu_cursor.position = _bu_pontos[bu_sel].position + Vector3(0, 0, 0.4)
	var pq := _pos_mapa(dados["mapa_perguntas"][0], BU_CENTRO, BU_ESCALA)
	var notas := ranking(0, false)
	for k in 3:
		var linha := _bu_linhas[k]
		for c in linha.get_children():
			c.queue_free()
		_bu_notas[k].text = ""
		if k < bu_marcados.size():
			var i := bu_marcados[k]
			var p := _bu_pontos[i].position
			linha.add_child(_cilindro_entre(pq, p, 0.1, Kit.luz(OURO, 1.3)))
			var nota := 0.0
			for par in notas:
				if par[0] == i:
					nota = par[1]
			_bu_notas[k].text = "%dº  %s" % [k + 1, _nota(nota)]
			_bu_notas[k].position = p + Vector3(3.0, -1.6, 0.6)
	for i in 8:
		var mat: StandardMaterial3D = _bu_pontos[i].material_override
		var cor := OURO if bu_marcados.has(i) else VIOLETA
		mat.albedo_color = cor
		mat.emission = cor


func _tecla_busca(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			bu_sel = posmod(bu_sel - 1, 8)
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			bu_sel = posmod(bu_sel + 1, 8)
		KEY_ENTER, KEY_KP_ENTER:
			var certos := ordem_busca()
			if bu_marcados.has(bu_sel):
				bu_aviso = "Esse trecho já está marcado."
			elif bu_sel != certos[bu_marcados.size()]:
				var pq := _pos_mapa(dados["mapa_perguntas"][0], BU_CENTRO, BU_ESCALA)
				var esse := pq.distance_to(_bu_pontos[bu_sel].position)
				var certo := pq.distance_to(_bu_pontos[certos[bu_marcados.size()]].position)
				if esse > certo:
					bu_aviso = "%s não é o próximo mais perto. Há um ponto ainda mais perto da pergunta." % NOMES[bu_sel]
				else:
					bu_aviso = "%s está perto, mas falta marcar um mais perto antes." % NOMES[bu_sel]
				efeito.emit("erro")
			else:
				bu_marcados.append(bu_sel)
				bu_aviso = ""
				efeito.emit("acerto")
				_atualizar_busca()
				return bu_marcados.size() >= 3
		_:
			return false
	_atualizar_busca()
	return false


func _texto_busca() -> String:
	var fim := bu_aviso if bu_aviso != "" else "← e →: escolher um trecho. Enter: marcar."
	return "Escolhido: %s. Marcados: %d de 3.\n%s" % [NOMES[bu_sel], bu_marcados.size(), fim]


# --- Prompt e gerar ---

func _criar_prompt() -> void:
	_abrir(E_PROMPT)
	_titulo("O pedido aumentado", 22.0, Vector3(0, 31, -10))
	var partes := [
		["Instruções", "Responda só com base nos trechos. Se não estiver neles, diga que não sabe.", Color("#ff9fb2")],
		["Trechos encontrados", "Troca: até 30 dias. Entrega: 3 a 10 dias úteis. Garantia: 12 meses.", OURO],
		["Pergunta", PERGUNTA, Color("#9ff5c4")],
	]
	for i in partes.size():
		_placa([{"t": partes[i][0], "tam": 44, "cor": partes[i][2]}, {"t": partes[i][1], "tam": 42}], 30.0, Vector3(-12, 22.5 - i * 7.6, -6), {"altura": 280, "centro": true, "borda": partes[i][2]})
	# O formato do resultado de Liu et al.: mais acerto no começo e no fim.
	var alturas := [9.0, 6.5, 4.8, 4.3, 5.0, 6.8, 8.6]
	for i in alturas.size():
		var b := Kit.caixa(1.8, alturas[i], 1.2, Kit.solido(AZUL, 0.3, 0.5, 0.2), Vector3(17 + i * 2.4, 6 + alturas[i] / 2.0, -8))
		_objeto(b)
		_revelavel(b, E_PROMPT, 9.0)
	var leg := _placa([{"t": "Começo e fim: mais acertos", "tam": 58, "forte": true, "cor": AZUL}, {"t": "Desenho ilustrativo do resultado de 2023", "tam": 48, "cor": CLARO}], 20.0, Vector3(24.2, 21, -6), {"altura": 260, "centro": true})
	_revelavel(leg, E_PROMPT, 9.0)


func _criar_gerar() -> void:
	_abrir(E_GERAR)
	_titulo("A resposta com fonte", 22.0, Vector3(0, 31, -10))
	var tokens := ["You", "can", "exchange", "it", "within", "30", "days", "[3]"] if Idioma.atual == "en" else ["Você", "pode", "trocar", "em", "até", "30", "dias", "[3]"]
	for i in tokens.size():
		var cor := OURO if tokens[i] == "[3]" else COR
		var p := Vector3(-30 + i * 6.0, 18, -7)
		var caps := Kit.caixa(5.2, 2.6, 0.6, Kit.luz(cor * 0.6, 1.2), p)
		_objeto(caps)
		_revelavel(caps, E_GERAR, 1.0 + i * 0.6)
		var r := _texto(tokens[i], 1.3, Color.WHITE, p + Vector3(0, 0, 0.5))
		_revelavel(r, E_GERAR, 1.0 + i * 0.6)
	var fonte := _placa([{"t": "[3] Trecho 3 do manual", "tam": 46, "forte": true, "cor": OURO}, {"t": "\"...O prazo é de até 30 dias após o recebimento.\"", "tam": 40}], 26.0, Vector3(14, 8, -6), {"altura": 220, "centro": true, "borda": OURO})
	_revelavel(fonte, E_GERAR, 6.5)
	var liga := _cilindro_entre(Vector3(12, 16.6, -7), Vector3(14, 10.5, -7), 0.12, Kit.luz(OURO, 1.3))
	_objeto(liga)
	_revelavel(liga, E_GERAR, 6.5)


# --- Troca ---

func _criar_troca() -> void:
	_abrir(E_TROCA)
	_titulo("Trocar a estante, não o cérebro", 30.0, Vector3(0, 31.5, -10))
	_tr_velho = _placa([{"t": "Trecho 3, antigo", "tam": 54, "cor": CLARO}, {"t": "Prazo de até 30 dias", "tam": 64, "forte": true, "cor": OURO}], 20.0, Vector3(-22, 17, -6), {"altura": 200, "centro": true, "borda": OURO})
	_tr_novo = _placa([{"t": "Trecho 3, novo", "tam": 54, "cor": CLARO}, {"t": "Prazo de até 60 dias", "tam": 64, "forte": true, "cor": VERDE}], 20.0, Vector3(-22, 8, -6), {"altura": 200, "centro": true, "borda": VERDE})
	_placa([{"t": "Pesos da rede", "tam": 62, "forte": true, "cor": VIOLETA}, {"t": "Nenhum é alterado", "tam": 54}], 18.0, Vector3(27, 21, -6), {"altura": 240, "centro": true, "borda": VIOLETA})
	_tr_resposta = _placa([""], 26.0, Vector3(6, 10, -6), {"altura": 220, "centro": true, "borda": COR})
	_atualizar_troca()


func _atualizar_troca() -> void:
	_tr_velho.visible = tr_passo == 0
	_tr_novo.position = Vector3(-22, 17, -5.5) if tr_passo >= 1 else Vector3(-22, 8, -6)
	match tr_passo:
		0:
			_tr_resposta.escrever([{"t": "Resposta atual", "tam": 42, "cor": CLARO}, {"t": "Até 30 dias", "tam": 54, "forte": true, "cor": OURO}])
		1:
			_tr_resposta.escrever([{"t": "Estante atualizada", "tam": 42, "cor": VERDE}, {"t": "Aperte Enter para perguntar", "tam": 46}])
		_:
			var nota := similaridade(dados["vetores_perguntas"][0], dados["vetor_troca_nova"])
			_tr_resposta.escrever([{"t": "Nova resposta (nota %s)" % _nota(nota), "tam": 42, "cor": VERDE}, {"t": "Até 60 dias", "tam": 54, "forte": true, "cor": VERDE}])


func _tecla_troca(tecla: Key) -> bool:
	if tecla != KEY_ENTER and tecla != KEY_KP_ENTER:
		return false
	tr_passo += 1
	efeito.emit("acerto")
	_atualizar_troca()
	if tr_passo == 1:
		tr_aviso = "Trecho trocado e indexado de novo. Agora aperte Enter para perguntar."
		return false
	tr_aviso = ""
	return true


func _texto_troca() -> String:
	return "Pergunta: %s\n%s" % [PERGUNTA, tr_aviso if tr_aviso != "" else "Enter: trocar o trecho de 30 dias pelo de 60."]


# --- Origem e experimento ---

func _criar_origem() -> void:
	_abrir(E_ORIGEM)
	_titulo("De onde veio o RAG", 20.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(70, 0.3, 0.3, Kit.luz(CLARO, 0.9), Vector3(0, 10, -8)))
	var marcos := [
		[-26.0, "2017", "Facebook", "Ler a Wikipédia para responder", AZUL],
		[-2.0, "fev. 2020", "Google: REALM", "Buscar enquanto aprende", VERDE],
		[22.0, "maio 2020", "Lewis e colegas", "O nome RAG. 21 milhões de trechos de 100 palavras", OURO],
	]
	for m in marcos:
		_objeto(Kit.esfera(0.9, Kit.luz(m[4], 1.5), Vector3(m[0], 10, -7.8), 10))
		_placa([{"t": m[1], "tam": 60, "forte": true, "cor": m[4]}, {"t": m[2], "tam": 52, "forte": true}, {"t": m[3], "tam": 46, "cor": CLARO}], 21.0, Vector3(m[0], 18, -6), {"altura": 380, "centro": true, "borda": m[4]})
	var desculpa := _placa([{"t": "\"Ninguém teve uma ideia melhor de nome.\"", "tam": 42, "cor": CLARO}], 30.0, Vector3(10, 5, -6), {"altura": 140, "centro": true})
	_revelavel(desculpa, E_ORIGEM, 12.0)


func _criar_experimento() -> void:
	_abrir(E_EXPERIMENTO)
	_titulo("O teste dos líderes", 20.0, Vector3(0, 31, -10))
	var barras := [[70, "estante 2016,\nlíderes 2016", VERDE], [68, "estante 2018,\nlíderes 2018", VERDE], [12, "estante 2018,\nlíderes 2016", VERMELHO], [4, "estante 2016,\nlíderes 2018", VERMELHO]]
	for i in barras.size():
		var h: float = barras[i][0] * 0.22
		var x := -24 + i * 13.0
		var b := Kit.caixa(7, h, 2, Kit.solido(barras[i][2], 0.3, 0.5, 0.2), Vector3(x, 6 + h / 2.0, -8))
		_objeto(b)
		_texto("%d%%" % barras[i][0], 2.0, Color.WHITE, Vector3(x, 7.6 + h, -7))
		_texto(barras[i][1], 1.0, CLARO, Vector3(x, 3.6, -6.5))
	_placa([{"t": "82 líderes mundiais", "tam": 64, "forte": true, "cor": OURO}, {"t": "Artigo de 2020", "tam": 54, "cor": CLARO}], 18.0, Vector3(30, 19, -6), {"altura": 240, "centro": true, "borda": OURO})


# --- Prática ---

func _criar_pratica() -> void:
	_abrir(E_PRATICA)
	_titulo("RAG funcionando", 18.0, Vector3(0, 31.5, -10))
	_placa_perguntas = _placa([""], 24.0, Vector3(-28, 14, -6), {"altura": 560, "centro": true, "borda": COR})
	_placa_notas = _placa([""], 24.0, Vector3(-2, 14, -6), {"altura": 560, "centro": true, "borda": OURO})
	_placa_resposta = _placa([""], 24.0, Vector3(24, 14, -6), {"altura": 560, "centro": true, "borda": VERDE})
	_atualizar_pratica(-1)


func _atualizar_pratica(feita: int) -> void:
	var linhas: Array = [{"t": "Perguntas", "tam": 62, "forte": true, "cor": COR}]
	var perguntas: Array = dados["perguntas"]
	for k in perguntas.size():
		var marca := "✓ " if pr_feitas.has(k) else ""
		linhas.append({"t": ("▶ " if k == pr_sel else "") + marca + perguntas[k], "tam": 49, "forte": k == pr_sel, "cor": OURO if k == pr_sel else Color.WHITE})
	_placa_perguntas.escrever(linhas)
	if feita < 0:
		_placa_notas.escrever([{"t": "Notas de proximidade", "tam": 59, "forte": true, "cor": OURO}, {"t": "Escolha uma pergunta e aperte Enter", "tam": 52, "cor": CLARO}])
		_placa_resposta.escrever([{"t": "Resposta", "tam": 59, "forte": true, "cor": VERDE}, {"t": "...", "tam": 57}])
		return
	var r := ranking(feita)
	var notas: Array = [{"t": "Notas de proximidade", "tam": 59, "forte": true, "cor": OURO}, {"t": "calculadas agora, nos 8 trechos", "tam": 44, "cor": CLARO}]
	for k in 3:
		var i: int = r[k][0]
		notas.append({"t": "%dº  trecho %d (%s): %s" % [k + 1, i + 1, NOMES[i], _nota(r[k][1])], "tam": 52, "forte": k == 0, "cor": OURO if k == 0 else Color.WHITE})
	notas.append({"t": "Último lugar: %s, %s" % [NOMES[r[7][0]], _nota(r[7][1])], "tam": 44, "cor": CLARO})
	notas.append({"t": "Prompt: instruções + 3 trechos + pergunta", "tam": 44, "cor": Color("#ff9fb2")})
	_placa_notas.escrever(notas)
	var resp: Dictionary = RESPOSTAS[feita]
	var lr: Array = [{"t": "Resposta (exemplo escrito por nós)", "tam": 46, "cor": CLARO}, {"t": resp["r"], "tam": 54, "forte": true}, {"t": resp["fonte"], "tam": 49, "cor": OURO}]
	if resp["nota"] != "":
		lr.append({"t": resp["nota"], "tam": 44, "cor": AZUL})
	_placa_resposta.escrever(lr)


func pratica_completa() -> bool:
	return pr_feitas.size() >= 3 and pr_feitas.has(PERGUNTA_SEM_RESPOSTA)


func _tecla_pratica(tecla: Key) -> bool:
	var n: int = dados["perguntas"].size()
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			pr_sel = posmod(pr_sel - 1, n)
			_atualizar_pratica(pr_feitas.back() if not pr_feitas.is_empty() else -1)
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			pr_sel = posmod(pr_sel + 1, n)
			_atualizar_pratica(pr_feitas.back() if not pr_feitas.is_empty() else -1)
		KEY_ENTER, KEY_KP_ENTER:
			pr_feitas.erase(pr_sel)
			pr_feitas.append(pr_sel)
			_atualizar_pratica(pr_sel)
			efeito.emit("acerto")
			if pratica_completa():
				pr_aviso = ""
				return true
			if pr_feitas.size() >= 3:
				pr_aviso = "Falta testar a pergunta que o manual não responde."
			else:
				pr_aviso = "Pergunta %d de 3 testada. Escolha outra." % pr_feitas.size()
		_:
			return false
	return false


func _texto_pratica() -> String:
	var fim := pr_aviso if pr_aviso != "" else "← e →: escolher a pergunta. Enter: buscar."
	return "Perguntas testadas: %d.\n%s" % [pr_feitas.size(), fim]


# --- Cuidados e fim ---

func _criar_cuidados() -> void:
	_abrir(E_CUIDADOS)
	_titulo("Onde o RAG tropeça", 20.0, Vector3(0, 31, -10))
	var cartas := [
		["Busca errada", "Trecho errado vira resposta errada, com confiança", VERMELHO],
		["Busca híbrida", "Significado + palavras exatas, como um código", AZUL],
		["Reordenar", "Um segundo modelo coloca os melhores trechos na frente", VERDE],
	]
	for i in cartas.size():
		_placa([{"t": cartas[i][0], "tam": 62, "forte": true, "cor": cartas[i][2]}, {"t": cartas[i][1], "tam": 52}], 21.0, Vector3(-24 + i * 24.0, 17, -6), {"altura": 340, "centro": true, "borda": cartas[i][2]})
	_titulo("Buscar o que importa: mais barato, mais rápido e fácil de conferir.", 40.0, Vector3(0, 6, -7), CLARO)


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("A fonte da resposta", 20.0, Vector3(0, 31, -10))
	_placa([{"t": "Resposta", "tam": 44, "cor": CLARO}, {"t": "Você pode trocar em até 30 dias [3]", "tam": 50, "forte": true, "cor": COR}], 26.0, Vector3(-14, 11, -6), {"altura": 220, "centro": true, "borda": COR})
	_placa([{"t": "[3] Você", "tam": 52, "forte": true, "cor": OURO}, {"t": "O trecho que virou a fonte", "tam": 42}], 18.0, Vector3(18, 11, -6), {"altura": 220, "centro": true, "borda": OURO})
	_objeto(_cilindro_entre(Vector3(-0.5, 11, -6.5), Vector3(8.5, 11, -6.5), 0.15, Kit.luz(OURO, 1.3)))
	_titulo("Recuperar, aumentar, gerar", 28.0, Vector3(0, 4.6, -7), OURO)


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_CORTAR:
			return _texto_cortar()
		E_BUSCA:
			return _texto_busca()
		E_TROCA:
			return _texto_troca()
		E_PRATICA:
			return _texto_pratica()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_CORTAR:
			return _tecla_cortar(tecla)
		E_BUSCA:
			return _tecla_busca(tecla)
		E_TROCA:
			return _tecla_troca(tecla)
		E_PRATICA:
			return _tecla_pratica(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_SEM_RAG:
		_previu = true


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	_alucinacao.visible = _indice > E_SEM_RAG or _previu
	if _indice == E_BUSCA:
		_bu_cursor.rotation.z = t * 1.5

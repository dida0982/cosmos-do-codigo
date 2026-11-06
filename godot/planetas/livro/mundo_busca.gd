class_name MundoBusca
extends MundoEstacoes
## Planeta do livro, portal 3: você é um nó de busca que vai de Arad até Bucareste.
## As contas da A* estão conferidas no arquivo .fontes.md. O mapa é um redesenho simplificado.

const OURO := Color("#d8a76a")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const CLARO := Color("#c9d0e6")
const ESCURO := Color("#3c4258")
const ESTACAO_A_ESTRELA := 11
const ESTACAO_PECAS := 13

const CIDADES := {
	"Arad": Vector2(-30, 19), "Zerind": Vector2(-26, 25), "Oradea": Vector2(-18, 28), "Timisoara": Vector2(-31, 9),
	"Sibiu": Vector2(-9, 17), "Fagaras": Vector2(7, 18), "Rimnicu Vilcea": Vector2(-7, 9), "Pitesti": Vector2(8, 8),
	"Craiova": Vector2(-6, 1), "Bucareste": Vector2(26, 4),
}
const ESTRADAS := [
	["Arad", "Zerind", 75], ["Zerind", "Oradea", 71], ["Oradea", "Sibiu", 151], ["Arad", "Sibiu", 140],
	["Arad", "Timisoara", 118], ["Sibiu", "Fagaras", 99], ["Sibiu", "Rimnicu Vilcea", 80], ["Rimnicu Vilcea", "Pitesti", 97],
	["Rimnicu Vilcea", "Craiova", 146], ["Pitesti", "Craiova", 138], ["Fagaras", "Bucareste", 211], ["Pitesti", "Bucareste", 101],
]
const LINHA_RETA := {
	"Arad": 366, "Zerind": 374, "Oradea": 380, "Timisoara": 329, "Sibiu": 253, "Fagaras": 176,
	"Rimnicu Vilcea": 193, "Pitesti": 100, "Craiova": 160, "Bucareste": 0,
}
## Em cada passo: a borda com f, na ordem da tela, e o nó certo. O texto aparece depois da escolha.
const PASSOS_A: Array[Dictionary] = [
	{"borda": [["Timisoara", 447], ["Sibiu", 393], ["Zerind", 449]], "certo": "Sibiu", "nota": ""},
	{"borda": [["Fagaras", 415], ["Timisoara", 447], ["Rimnicu Vilcea", 413], ["Zerind", 449]], "certo": "Rimnicu Vilcea", "nota": ""},
	{"borda": [["Pitesti", 417], ["Timisoara", 447], ["Fagaras", 415], ["Zerind", 449]], "certo": "Fagaras", "nota": "Fagaras tinha o menor f, mesmo sem ficar na rota final."},
	{"borda": [["Bucareste", 450], ["Timisoara", 447], ["Pitesti", 417], ["Zerind", 449]], "certo": "Pitesti", "nota": "Bucareste tem f 450, e Pitesti ainda pode dar um caminho melhor."},
	{"borda": [["Timisoara", 447], ["Bucareste", 418], ["Zerind", 449], ["Craiova", 526]], "certo": "Bucareste", "nota": ""},
]
const ROTA_OTIMA: Array[String] = ["Arad", "Sibiu", "Rimnicu Vilcea", "Pitesti", "Bucareste"]
const ROTA_GULOSA: Array[String] = ["Arad", "Sibiu", "Fagaras", "Bucareste"]
const PECAS_RESOLVIDAS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 0]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var no := Node3D.new()
		no.add_child(Kit.esfera(1.5, Kit.luz(MundoBusca.AZUL, 1.7)))
		no.add_child(Kit.anel(2.3, 0.1, Kit.luz(Color.WHITE, 1.2), Vector3.ZERO, 48))
		formas["no"] = no
		var pista := Node3D.new()
		pista.add_child(Kit.esfera(1.3, Kit.luz(MundoBusca.VERDE, 1.6)))
		var ponta := Kit.cilindro(0.0, 0.7, 2.0, Kit.luz(MundoBusca.AMARELO, 2.0), Vector3(2.4, 0, 0), 12)
		ponta.rotation.z = -PI / 2.0
		pista.add_child(ponta)
		formas["pista"] = pista
		for f in formas.values():
			f.visible = false
			add_child(f)
		add_child(Kit.brilho(9.0, MundoBusca.AZUL, 0.35))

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
		if atual == "no":
			f.get_child(1).rotation = Vector3(t * 1.3, t * 0.8, 0)


var _indice := 0
var passo_a := 0
var selecao := 0
var _aviso := ""
var _mapa_a: Dictionary
var _placa_a: Placa
var _expandidas: Array[String] = []
var pecas: Array[int] = PECAS_RESOLVIDAS.duplicate()
var _pecas_nos := {}
var _placa_pecas: Placa
var _revelar: Array[Dictionary] = []
var _arvores: Array[Dictionary] = []
var _bolhas: Array[MeshInstance3D] = []
var _cubo: Node3D
var _rota_custo: Array[Dictionary] = []


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 16:
		vias.append({"p": Vector3(-500 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 40, 42, 44, 40, 44, 44, 44, 44, 44, 44, 46, 42, 44, 40, 42]
	construir_caminho(def, vias, recuo, OURO, [ESTACAO_A_ESTRELA, ESTACAO_PECAS])
	jogador = Jogador.new()

	_criar_arad()
	_criar_problema()
	_criar_exemplos()
	_criar_arvore_nomeada()
	_criar_criterios()
	_criar_largura()
	_criar_custo_uniforme()
	_criar_profundidade()
	_criar_aprofundamento()
	_criar_heuristica()
	_criar_gulosa()
	_criar_a_estrela()
	_criar_otimista()
	_criar_pecas()
	_criar_hoje()
	_criar_chegada()
	_pai = self
	add_child(jogador)


## O mapa fica na parede do fundo da cena. Devolve os materiais, para acender cidades e estradas.
func _mapa(posicao: Vector3, distancias := false, escala := 1.0) -> Dictionary:
	var g := Node3D.new()
	g.position = posicao
	g.scale = Vector3.ONE * escala
	_objeto(g)
	var cidades := {}
	var estradas := {}
	for e in ESTRADAS:
		var a: Vector3 = _ponto(e[0])
		var b: Vector3 = _ponto(e[1])
		var material := Kit.solido(ESCURO, 0.5, 0.5, 0.2, ESCURO)
		g.add_child(_cilindro_entre(a, b, 0.22, material))
		estradas[_chave(e[0], e[1])] = material
		if distancias:
			var r := Kit.rotulo(str(e[2]), 2.5, CLARO)
			r.position = (a + b) / 2.0 + Vector3(0.9, 0.9, 0.6)
			g.add_child(r)
	for nome in CIDADES:
		var material := Kit.luz(CLARO, 1.0)
		g.add_child(Kit.esfera(1.0, material, _ponto(nome), 14))
		var r := Kit.rotulo(nome, nome.length() * 0.85, Color.WHITE)
		r.position = _ponto(nome) + Vector3(0, 1.9, 0.6)
		g.add_child(r)
		cidades[nome] = material
	return {"cidades": cidades, "estradas": estradas, "no": g}


func _ponto(nome: String) -> Vector3:
	var c: Vector2 = CIDADES[nome]
	return Vector3(c.x, c.y, 0)


static func _chave(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


func _cilindro_entre(a: Vector3, b: Vector3, raio: float, material: Material) -> MeshInstance3D:
	var v := b - a
	var m := Kit.cilindro(raio, raio, v.length(), material, (a + b) / 2.0, 8)
	m.basis = Basis(Quaternion(Vector3.UP, v.normalized()))
	return m


func _acender_cidade(mapa: Dictionary, nome: String, cor: Color, forca := 1.8) -> void:
	var m: StandardMaterial3D = mapa["cidades"][nome]
	m.albedo_color = cor * forca
	m.albedo_color.a = 1.0
	m.emission = cor
	m.emission_energy_multiplier = forca


func _acender_rota(mapa: Dictionary, rota: Array[String], cor: Color) -> void:
	for i in rota.size():
		_acender_cidade(mapa, rota[i], cor)
		if i > 0:
			var m: StandardMaterial3D = mapa["estradas"][_chave(rota[i - 1], rota[i])]
			m.albedo_color = cor
			m.emission = cor
			m.emission_energy_multiplier = 1.6


func _criar_arad() -> void:
	_abrir(0)
	var mapa := _mapa(Vector3(0, 0, -12), true)
	_acender_cidade(mapa, "Arad", AZUL)
	_acender_cidade(mapa, "Bucareste", VERDE)
	_placa([{"t": "Objetivo: chegar a Bucareste", "tam": 62, "forte": true, "cor": VERDE}, {"t": "Mapa simplificado. Distâncias em quilômetros.", "tam": 45, "cor": CLARO}], 25.0, Vector3(25, 24, -8), {"altura": 312, "centro": true, "borda": VERDE})


func _criar_problema() -> void:
	_abrir(1)
	_titulo("Cinco peças de um problema", 32.0, Vector3(0, 29, -10))
	var partes: Array[Array] = [
		["Estado inicial", "Em Arad"], ["Ações", "Ir para Sibiu, Timisoara ou Zerind"], ["Resultado", "Ir a Sibiu leva a Sibiu"],
		["Teste de objetivo", "Estou em Bucareste?"], ["Custo do caminho", "Soma dos quilômetros"],
	]
	var posicoes: Array[Vector3] = [Vector3(-27, 20, -8), Vector3(0, 20, -8), Vector3(27, 20, -8), Vector3(-14, 9, -8), Vector3(14, 9, -8)]
	for i in partes.size():
		_placa([{"t": partes[i][0], "tam": 62, "forte": true, "cor": AMARELO}, {"t": partes[i][1], "tam": 50}], 24.0, posicoes[i], {"altura": 338, "centro": true})
	_titulo("Abstração: o rádio e a paisagem ficam de fora", 34.0, Vector3(0, 1.5, -8), VERDE)


func _criar_exemplos() -> void:
	_abrir(2)
	_titulo("A mesma ideia em muitos mundos", 38.0, Vector3(0, 29, -10))
	for i in 2:
		_objeto(Kit.caixa(6.5, 0.5, 6, Kit.solido(Color("#51607f") if i == 0 else Color("#5f6e8e")), Vector3(-37 + i * 7, 8, -8)))
	_objeto(Kit.cilindro(1.6, 1.8, 1, Kit.solido(VIOLETA, 0.25), Vector3(-37, 8.8, -8), 18))
	_titulo("Aspirador: 8 estados", 19.0, Vector3(-33, 14, -8), AMARELO)
	for lin in 3:
		for col in 3:
			if lin == 2 and col == 2:
				continue
			_objeto(Kit.caixa(3, 3, 0.8, Kit.solido(Color("#b18d5f"), 0.1), Vector3(-15 + col * 3.3, 11 - lin * 3.3, -8)))
	_titulo("Oito peças", 12.0, Vector3(-11.7, 16, -8), AMARELO)
	for lin in 8:
		for col in 8:
			_objeto(Kit.caixa(1.1, 1.1, 0.4, Kit.solido(Color("#e4d4b5") if (lin + col) % 2 == 0 else Color("#4a3423"), 0, 0.7, 0), Vector3(4 + col * 1.1, 13 - lin * 1.1, -8)))
	_titulo("Oito rainhas", 13.0, Vector3(8, 16, -8), AMARELO)
	_placa([{"t": "Mundo real", "tam": 62, "forte": true, "cor": VERDE}, {"t": "Rotas, voos, desenho de chips e robôs", "tam": 50}], 22.0, Vector3(31, 11, -8), {"altura": 350, "centro": true, "borda": VERDE})


## Revela itens aos poucos, conforme o tempo parado na estação.
func _revelavel(no: Node3D, estacao: int, inicio: float) -> void:
	_revelar.append({"no": no, "estacao": estacao, "inicio": inicio})
	no.visible = false


func _no_nomeado(texto: String, pos: Vector3, cor: Color, estacao: int, inicio: float, pai := Vector3.INF) -> void:
	var g := Node3D.new()
	g.add_child(Kit.esfera(1.2, Kit.luz(cor, 1.5), pos, 14))
	var r := Kit.rotulo(texto, maxf(texto.length() * 0.85, 4.0), Color.WHITE)
	r.position = pos + Vector3(0, 2.1, 0.8)
	g.add_child(r)
	if pai != Vector3.INF:
		g.add_child(_cilindro_entre(pai, pos, 0.14, Kit.luz(CLARO, 0.7)))
	_objeto(g)
	_revelavel(g, estacao, inicio)


func _criar_arvore_nomeada() -> void:
	_abrir(3)
	_titulo("Uma árvore cresce sobre o mapa", 36.0, Vector3(0, 31.5, -10))
	var raiz := Vector3(-8, 24, -10)
	var sibiu := Vector3(-22, 16, -10)
	_no_nomeado("Arad", raiz, AZUL, 3, 0.8)
	_no_nomeado("Sibiu", sibiu, AZUL, 3, 2.0, raiz)
	_no_nomeado("Timisoara", Vector3(-8, 16, -10), AMARELO, 3, 2.0, raiz)
	_no_nomeado("Zerind", Vector3(8, 16, -10), AMARELO, 3, 2.0, raiz)
	_no_nomeado("Arad de novo", Vector3(-38, 6, -10), LARANJA, 3, 4.0, sibiu)
	_no_nomeado("Fagaras", Vector3(-26, 6, -10), AMARELO, 3, 4.0, sibiu)
	_no_nomeado("Oradea", Vector3(-16, 6, -10), AMARELO, 3, 4.0, sibiu)
	_no_nomeado("Rimnicu Vilcea", Vector3(-4, 6, -10), AMARELO, 3, 4.0, sibiu)
	_placa([{"t": "Borda: quem espera a vez", "tam": 55, "forte": true, "cor": AMARELO}, {"t": "Azul: já expandido", "tam": 50, "cor": AZUL}, {"t": "Laranja: estado repetido", "tam": 50, "cor": LARANJA}], 24.0, Vector3(29, 16, -8), {"altura": 400, "centro": true})


func _criar_criterios() -> void:
	_abrir(4)
	_titulo("Qual nó expandir em seguida?", 34.0, Vector3(0, 29, -10))
	var perguntas: Array[Array] = [
		["Completa", "Sempre encontra, se existir?", AZUL], ["Ótima", "A solução é a melhor?", VERDE],
		["Tempo", "Quanto demora?", AMARELO], ["Memória", "Quanto ocupa?", LARANJA],
	]
	for i in 4:
		var x := -21.0 if i % 2 == 0 else 21.0
		var y := 20.0 if i < 2 else 7.0
		_placa([{"t": perguntas[i][0], "tam": 75, "forte": true, "cor": perguntas[i][2]}, {"t": perguntas[i][1], "tam": 55}], 28.0, Vector3(x, y, -8), {"altura": 338, "centro": true, "borda": perguntas[i][2]})


## Árvore binária de 15 nós. A ordem de `visita` mostra como cada busca anda por ela.
func _arvore_binaria(estacao: int, centro: Vector3, ordem: Array) -> void:
	var posicoes: Array[Vector3] = []
	var materiais: Array[StandardMaterial3D] = []
	for i in 15:
		var nivel := 0
		while (1 << (nivel + 1)) - 1 <= i:
			nivel += 1
		var indice := i - ((1 << nivel) - 1)
		var x := (indice + 0.5) / float(1 << nivel) * 44.0 - 22.0
		var p := centro + Vector3(x, -nivel * 6.0, 0)
		posicoes.append(p)
		var material := Kit.luz(ESCURO, 1.0)
		materiais.append(material)
		_objeto(Kit.esfera(1.1, material, p, 12))
		if i > 0:
			_objeto(_cilindro_entre(posicoes[int((i - 1) / 2.0)], p, 0.1, Kit.luz(CLARO, 0.45)))
	_arvores.append({"estacao": estacao, "materiais": materiais, "ordem": ordem})


func _criar_largura() -> void:
	_abrir(5)
	_titulo("Busca em largura: uma fila", 28.0, Vector3(-12, 31, -10), AZUL)
	_arvore_binaria(5, Vector3(-12, 25, -10), [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14])
	_placa([{"t": "No exemplo do livro", "tam": 48, "cor": CLARO}, {"t": "Profundidade 12: 1 petabyte", "tam": 52, "forte": true}, {"t": "Profundidade 16: 350 anos", "tam": 52, "forte": true, "cor": LARANJA}], 23.0, Vector3(31, 19, -6), {"altura": 400, "centro": true, "borda": LARANJA})


func _criar_custo_uniforme() -> void:
	_abrir(6)
	_titulo("Custo uniforme: o menor g primeiro", 38.0, Vector3(0, 31, -10), AZUL)
	var sibiu := Vector3(-30, 14, -10)
	var rimnicu := Vector3(-12, 7, -10)
	var pitesti := Vector3(8, 7, -10)
	var fagaras := Vector3(-6, 21, -10)
	var bucareste := Vector3(30, 14, -10)
	var pedacos: Array[Array] = [
		[sibiu, fagaras, ESCURO, "99"], [fagaras, bucareste, ESCURO, "211"],
		[sibiu, rimnicu, ESCURO, "80"], [rimnicu, pitesti, ESCURO, "97"], [pitesti, bucareste, ESCURO, "101"],
	]
	for i in pedacos.size():
		var material := Kit.solido(ESCURO, 0.5, 0.5, 0.2, ESCURO)
		_objeto(_cilindro_entre(pedacos[i][0], pedacos[i][1], 0.32, material))
		_rota_custo.append({"material": material, "curta": i >= 2})
		_titulo(pedacos[i][3], 3.6, (pedacos[i][0] + pedacos[i][1]) / 2.0 + Vector3(0, 1.9, 1), CLARO)
	var nomes: Array[Array] = [["Sibiu", sibiu], ["Fagaras", fagaras], ["Rimnicu Vilcea", rimnicu], ["Pitesti", pitesti], ["Bucareste", bucareste]]
	for n in nomes:
		_objeto(Kit.esfera(1.3, Kit.luz(CLARO, 1.2), n[1], 14))
		_titulo(n[0], n[0].length() * 0.95, n[1] + Vector3(0, 2.6, 1), Color.WHITE)
	_titulo("310 km", 9.0, Vector3(9, 23, -8), LARANJA)
	_titulo("278 km", 9.0, Vector3(26, 5, -8), VERDE)


func _criar_profundidade() -> void:
	_abrir(7)
	_titulo("Busca em profundidade: uma pilha", 34.0, Vector3(-12, 31, -10), AZUL)
	_arvore_binaria(7, Vector3(-12, 25, -10), [0, 1, 3, 7, 8, 4, 9, 10, 2, 5, 11, 12, 6, 13, 14])
	_placa([{"t": "Memória no exemplo do livro", "tam": 45, "cor": CLARO}, {"t": "Em profundidade: 156 kilobytes", "tam": 50, "forte": true, "cor": VERDE}, {"t": "Em largura: 10 exabytes", "tam": 50, "forte": true, "cor": LARANJA}], 23.0, Vector3(31, 19, -6), {"altura": 400, "centro": true})


func _criar_aprofundamento() -> void:
	_abrir(8)
	_titulo("Limite crescente", 20.0, Vector3(-21, 31, -10), AZUL)
	var ordem: Array = [0, -1, 0, 1, 2, -1, 0, 1, 3, 4, 2, 5, 6, -1, 0, 1, 3, 7, 8, 4, 9, 10, 2, 5, 11, 12, 6, 13, 14]
	_arvore_binaria(8, Vector3(-19, 25, -10), ordem)
	_titulo("Busca dos dois lados", 22.0, Vector3(27, 26, -10), VERDE)
	for i in 2:
		var bolha := Kit.esfera(1.0, Kit.solido(Color(AZUL if i == 0 else VERDE, 0.45), 0.3), Vector3(14 + i * 26, 12, -10), 24)
		(bolha.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_objeto(bolha)
		_bolhas.append(bolha)


func _criar_heuristica() -> void:
	_abrir(9)
	var mapa := _mapa(Vector3(0, 0, -12))
	var destino := _ponto("Bucareste")
	for nome in ["Arad", "Sibiu", "Pitesti"]:
		var linha := Kit.linha(PackedVector3Array([_ponto(nome), destino]), VERDE, 0.9)
		mapa["no"].add_child(linha)
		_acender_cidade(mapa, nome, VERDE)
	_acender_cidade(mapa, "Bucareste", VERDE)
	_titulo("366", 5.0, Vector3(-1, 15, -9), VERDE)
	_placa([{"t": "h = estimativa do que falta", "tam": 60, "forte": true, "cor": VERDE}, {"t": "Aqui: a distância em linha reta", "tam": 50}], 26.0, Vector3(23, 25, -8), {"altura": 300, "centro": true, "borda": VERDE})


func _criar_gulosa() -> void:
	_abrir(10)
	var mapa := _mapa(Vector3(0, 0, -12), true)
	_acender_rota(mapa, ROTA_GULOSA, LARANJA)
	_placa([{"t": "Busca gulosa", "tam": 62, "forte": true, "cor": LARANJA}, {"t": "Arad, Sibiu, Fagaras, Bucareste: 450 km", "tam": 52}, {"t": "Existe uma rota 32 km mais curta.", "tam": 50, "cor": CLARO}], 26.0, Vector3(23, 26, -8), {"altura": 412, "centro": true, "borda": LARANJA})


func _criar_a_estrela() -> void:
	_abrir(ESTACAO_A_ESTRELA)
	_mapa_a = _mapa(Vector3(-7, 0, -12), true)
	_acender_cidade(_mapa_a, "Arad", AZUL)
	_placa_a = _placa([""], 21.0, Vector3(32, 16, -6), {"altura": 625, "centro": true, "borda": AMARELO})
	_atualizar_a()


func _atualizar_a() -> void:
	var linhas: Array = [{"t": "f = g + h", "tam": 78, "forte": true, "cor": AMARELO}, {"t": "g: o que já andei", "tam": 50}, {"t": "h: o que estimo faltar", "tam": 50}]
	if passo_a > 0 and PASSOS_A[passo_a - 1]["nota"] != "":
		linhas.append({"t": PASSOS_A[passo_a - 1]["nota"], "tam": 48, "cor": VERDE})
	_placa_a.escrever(linhas)


func _texto_opcoes() -> String:
	var partes: PackedStringArray = []
	var borda: Array = PASSOS_A[passo_a]["borda"]
	for i in borda.size():
		var t := "%s: %d" % [borda[i][0], borda[i][1]]
		partes.append("[ %s ]" % t if i == selecao else t)
	return "   ".join(partes)


func texto_desafio(indice: int) -> String:
	if indice == ESTACAO_A_ESTRELA and passo_a < PASSOS_A.size():
		var fim := _aviso if _aviso != "" else "Escolha o menor f com ← e → e confirme com Enter."
		return "Passo %d de %d. Borda:\n%s\n%s" % [passo_a + 1, PASSOS_A.size(), _texto_opcoes(), fim]
	if indice == ESTACAO_PECAS and pecas != PECAS_RESOLVIDAS:
		return "Peças fora do lugar: %d. Soma das distâncias: %d.\nUse as setas para deslizar uma peça até o espaço vazio." % [fora_do_lugar(), soma_distancias()]
	return ""


func indice_certo() -> int:
	var borda: Array = PASSOS_A[passo_a]["borda"]
	for i in borda.size():
		if borda[i][0] == PASSOS_A[passo_a]["certo"]:
			return i
	return 0


func tecla_desafio(tecla: Key) -> bool:
	if _indice == ESTACAO_A_ESTRELA:
		return _tecla_a(tecla)
	if _indice == ESTACAO_PECAS:
		return _tecla_pecas(tecla)
	return false


func _tecla_a(tecla: Key) -> bool:
	if passo_a >= PASSOS_A.size():
		return false
	var n: int = PASSOS_A[passo_a]["borda"].size()
	match tecla:
		KEY_LEFT, KEY_A:
			selecao = posmod(selecao - 1, n)
		KEY_RIGHT, KEY_D:
			selecao = posmod(selecao + 1, n)
		KEY_ENTER, KEY_KP_ENTER:
			if selecao != indice_certo():
				var borda: Array = PASSOS_A[passo_a]["borda"]
				var certo: Array = borda[indice_certo()]
				_aviso = Idioma.t("Ainda não. %s tem f = %d, mas %s tem f = %d, que é menor. A A* sempre abre o nó de menor f da borda.") % [borda[selecao][0], borda[selecao][1], certo[0], certo[1]]
				efeito.emit("erro")
				return false
			var nome: String = PASSOS_A[passo_a]["certo"]
			_expandidas.append(nome)
			_acender_cidade(_mapa_a, nome, AZUL if nome != "Bucareste" else VERDE)
			passo_a += 1
			selecao = 0
			_aviso = ""
			if passo_a >= PASSOS_A.size():
				_acender_rota(_mapa_a, ROTA_OTIMA, VERDE)
				_atualizar_a()
				return true
			_atualizar_a()
			efeito.emit("acerto")
	return false


func _criar_otimista() -> void:
	_abrir(12)
	_titulo("Por que dá certo: a pista otimista", 38.0, Vector3(0, 30, -10))
	_placa([{"t": "Bucareste: f 450", "tam": 65, "forte": true, "cor": LARANJA}, {"t": "Pitesti: f 417", "tam": 65, "forte": true, "cor": VERDE}, {"t": "Não pare em Bucareste ainda!", "tam": 50}], 26.0, Vector3(-24, 19, -8), {"altura": 425, "centro": true})
	_placa([{"t": "Admissível", "tam": 68, "forte": true, "cor": AMARELO}, {"t": "Nunca exagera o custo real. Nenhuma estrada é mais curta do que a linha reta.", "tam": 50}], 26.0, Vector3(24, 19, -8), {"altura": 425, "centro": true, "borda": AMARELO})
	_placa([{"t": "Falta memória? IDA* e SMA* gastam menos.", "tam": 55, "forte": true}], 34.0, Vector3(0, 6, -8), {"altura": 212, "centro": true})


func _posicao_peca(casa: int) -> Vector3:
	return Vector3(-19 + (casa % 3) * 7.4, 22 - int(casa / 3.0) * 7.4, -10)


func _criar_pecas() -> void:
	_abrir(ESTACAO_PECAS)
	# Sai do estado resolvido com movimentos válidos: assim o quebra-cabeça sempre tem solução.
	for movimento in [KEY_LEFT, KEY_UP, KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		var moveu := _mover_vazio(movimento)
		assert(moveu, "O embaralhamento precisa usar só movimentos válidos.")
	for valor in range(1, 9):
		var g := Node3D.new()
		g.add_child(Kit.caixa(7, 7, 1.4, Kit.solido(Color("#b18d5f"), 0.12, 0.6, 0.1)))
		var r := Kit.rotulo(str(valor), 2.8, Color.WHITE)
		r.position = Vector3(0, 0, 1.4)
		g.add_child(r)
		g.position = _posicao_peca(pecas.find(valor))
		_objeto(g)
		_pecas_nos[valor] = g
	_placa_pecas = _placa([""], 25.0, Vector3(21, 16, -6), {"altura": 500, "centro": true, "borda": VERDE})
	_atualizar_pecas()


func _atualizar_pecas() -> void:
	_placa_pecas.escrever([
		{"t": "Duas pistas", "tam": 62, "forte": true, "cor": VERDE},
		{"t": "Peças fora do lugar: %d" % fora_do_lugar(), "tam": 58},
		{"t": "Soma das distâncias: %d" % soma_distancias(), "tam": 58, "forte": true, "cor": AMARELO},
	])


func fora_do_lugar() -> int:
	var n := 0
	for i in 9:
		if pecas[i] != 0 and pecas[i] != PECAS_RESOLVIDAS[i]:
			n += 1
	return n


func soma_distancias() -> int:
	return _soma_de(pecas)


static func _soma_de(estado: Array) -> int:
	var soma := 0
	for i in 9:
		if estado[i] != 0:
			var alvo: int = estado[i] - 1
			soma += absi(i % 3 - alvo % 3) + absi(int(i / 3.0) - int(alvo / 3.0))
	return soma


## O vazio anda na direção indicada, trocando de lugar com a peça vizinha.
func _mover_vazio(direcao: Key) -> bool:
	var v := pecas.find(0)
	var alvo := -1
	match direcao:
		KEY_LEFT:
			if v % 3 > 0: alvo = v - 1
		KEY_RIGHT:
			if v % 3 < 2: alvo = v + 1
		KEY_UP:
			if v > 2: alvo = v - 3
		KEY_DOWN:
			if v < 6: alvo = v + 3
	if alvo < 0:
		return false
	pecas[v] = pecas[alvo]
	pecas[alvo] = 0
	return true


func _tecla_pecas(tecla: Key) -> bool:
	# A seta move a peça: apertar ← desliza para a esquerda a peça que está à direita do vazio.
	var oposta := {KEY_LEFT: KEY_RIGHT, KEY_RIGHT: KEY_LEFT, KEY_UP: KEY_DOWN, KEY_DOWN: KEY_UP}
	if not oposta.has(tecla):
		return false
	if not _mover_vazio(oposta[tecla]):
		return false
	_atualizar_pecas()
	return pecas == PECAS_RESOLVIDAS


## Para o teste automático: a seta que leva à solução, achada com uma busca em largura.
func proxima_tecla_pecas() -> Key:
	var inicio: Array[int] = pecas.duplicate()
	var fila: Array = [[inicio, KEY_NONE]]
	var vistos := {str(inicio): true}
	var deslocamentos := {KEY_LEFT: 1, KEY_RIGHT: -1, KEY_UP: 3, KEY_DOWN: -3}
	while not fila.is_empty():
		var atual: Array = fila.pop_front()
		var estado: Array = atual[0]
		if estado == PECAS_RESOLVIDAS:
			return atual[1]
		var v: int = estado.find(0)
		for seta in deslocamentos:
			var alvo: int = v + deslocamentos[seta]
			if alvo < 0 or alvo > 8 or (absi(deslocamentos[seta]) == 1 and int(alvo / 3.0) != int(v / 3.0)):
				continue
			var novo: Array = estado.duplicate()
			novo[v] = novo[alvo]
			novo[alvo] = 0
			if not vistos.has(str(novo)):
				vistos[str(novo)] = true
				fila.append([novo, atual[1] if atual[1] != KEY_NONE else seta])
	return KEY_NONE


func _criar_hoje() -> void:
	_abrir(14)
	_titulo("A busca hoje", 17.0, Vector3(0, 30, -10))
	_placa([{"t": "Mapas de um continente", "tam": 60, "forte": true, "cor": AZUL}, {"t": "Com preparo prévio, rotas em milissegundos ou menos", "tam": 50}], 28.0, Vector3(-21, 19, -8), {"altura": 350, "centro": true, "borda": AZUL})
	_placa([{"t": "2019: rede neural e busca", "tam": 60, "forte": true, "cor": VERDE}, {"t": "Juntas, resolvem o cubo mágico", "tam": 50}], 28.0, Vector3(21, 21, -8), {"altura": 312, "centro": true, "borda": VERDE})
	_cubo = Node3D.new()
	_cubo.position = Vector3(21, 7, -8)
	var cores: Array[Color] = [Color("#d94545"), Color("#3f9f58"), Color("#3f76d9"), Color("#e8c23c"), Color("#e8e8e8"), Color("#e87f2d")]
	for x in 3:
		for y in 3:
			for z in 3:
				var c := Kit.caixa(2.0, 2.0, 2.0, Kit.solido(cores[(x * 2 + y + z * 3) % 6], 0.1, 0.4, 0.1), Vector3(x - 1, y - 1, z - 1) * 2.15)
				_cubo.add_child(c)
	_objeto(_cubo)


func _criar_chegada() -> void:
	_abrir(15)
	_placa([{"t": "A solução", "tam": 55, "forte": true, "cor": VERDE}, {"t": "Arad, Sibiu, Rimnicu Vilcea, Pitesti, Bucareste", "tam": 50}, {"t": "418 km", "tam": 75, "forte": true, "cor": AMARELO}], 26.0, Vector3(-31, 6, -8), {"altura": 425, "centro": true, "borda": VERDE})
	_objeto(Kit.caixa(9, 1.2, 0.6, Kit.solido(LARANJA, 0.8), Vector3(32, 11, -8)))
	_titulo("E se a estrada estiver fechada?", 22.0, Vector3(31, 6, -8), LARANJA)
	_objeto(Kit.anel(5.0, 0.3, Kit.solido(OURO, 1.2, 0.35, 0.5), Vector3(36, -1, -12)))


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	for a in _arvores:
		if _indice != a["estacao"]:
			continue
		var ordem: Array = a["ordem"]
		var k := int(na / 0.55) % (ordem.size() + 6)
		var materiais: Array = a["materiais"]
		for m in materiais:
			m.albedo_color = ESCURO
			m.emission = ESCURO
		for j in mini(k, ordem.size()):
			if ordem[j] < 0:
				for m in materiais:
					m.albedo_color = ESCURO
					m.emission = ESCURO
				continue
			var cor := Color.WHITE * 1.5 if j == k - 1 else AZUL * 1.4
			materiais[ordem[j]].albedo_color = cor
			materiais[ordem[j]].emission = AZUL
	if _indice == 6:
		for r in _rota_custo:
			var aceso: bool = (na > 2.0 and not r["curta"]) or (na > 5.0 and r["curta"])
			var cor: Color = ESCURO if not aceso else (VERDE if r["curta"] else LARANJA)
			r["material"].albedo_color = cor
			r["material"].emission = cor
	var abre := 2.0 + 10.0 * fposmod(t * 0.14, 1.0)
	for b in _bolhas:
		b.scale = Vector3.ONE * abre
	for v in _pecas_nos:
		var g: Node3D = _pecas_nos[v]
		g.position = g.position.lerp(_posicao_peca(pecas.find(v)), 0.25)
	_cubo.rotation = Vector3(t * 0.3, t * 0.5, 0)

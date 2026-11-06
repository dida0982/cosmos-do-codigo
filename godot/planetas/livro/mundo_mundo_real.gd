class_name MundoMundoReal
extends MundoEstacoes
## Planeta do livro, portal 11: o plano encontra o relógio, os recursos, os níveis de detalhe,
## as surpresas e os outros agentes. As contas estão no arquivo .fontes.md da jornada.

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
const E_DURACAO := 1
const E_CRITICO := 2
const E_RECURSOS := 3
const E_ESCALONAR := 4
const E_DIFICIL := 5
const E_HIERARQUIA := 6
const E_REFINAR := 7
const E_PROMESSAS := 8
const E_INCERTEZA := 9
const E_MONITORAR := 10
const E_MULTIAGENTE := 11
const E_BANDO := 12
const E_HOJE := 13
const E_FIM := 14

## As tarefas dos dois carros (figura 11.1 do livro). Cada carro faz as três na ordem.
const TAREFAS := {
	"M1": {"nome": "Motor 1", "dur": 30, "rec": "guincho", "carro": 0, "passo": 0},
	"R1": {"nome": "Rodas 1", "dur": 30, "rec": "estacao", "carro": 0, "passo": 1},
	"I1": {"nome": "Inspeção 1", "dur": 10, "rec": "inspetor", "carro": 0, "passo": 2},
	"M2": {"nome": "Motor 2", "dur": 60, "rec": "guincho", "carro": 1, "passo": 0},
	"R2": {"nome": "Rodas 2", "dur": 15, "rec": "estacao", "carro": 1, "passo": 1},
	"I2": {"nome": "Inspeção 2", "dur": 10, "rec": "inspetor", "carro": 1, "passo": 2},
}
const ORDEM_CARRO := [["M1", "R1", "I1"], ["M2", "R2", "I2"]]
const CAPACIDADE := {"guincho": 1, "estacao": 1, "inspetor": 2}
const META_MINUTOS := 115
const ESCALA := 0.34  # unidades de mundo por minuto, na linha do tempo
const X0 := -33.0
const FAIXAS_Y := {"guincho": 20.0, "estacao": 15.0, "inspetor": 10.0}

## O desafio de refinamento: cada etapa é uma ação de alto nível com refinamentos. Exemplo inventado.
const ETAPAS_REFINO: Array[Dictionary] = [
	{"acao": "Ir(Casa, Aeroporto)", "opcoes": [
		{"t": "Dirigir(Casa, Aeroporto)", "falha": "O carro está na oficina: a precondição Tem(Carro) falta."},
		{"t": "Táxi(Casa, Aeroporto)", "falha": "O táxi até o aeroporto custa 60 reais, e a carteira tem só 20."},
		{"t": "Ir(Casa, Ponto) + Ônibus(Ponto, Aeroporto)", "falha": ""},
	]},
	{"acao": "Ir(Casa, Ponto)", "opcoes": [
		{"t": "Bicicleta(Casa, Ponto)", "falha": "Não há bicicleta nesta casa: a precondição Tem(Bicicleta) falta."},
		{"t": "Andar(Casa, Ponto)", "falha": ""},
		{"t": "Táxi(Casa, Ponto)", "falha": "Até o ponto, o táxi custa 15 reais. Sobrariam 5, e a passagem do ônibus custa 6."},
	]},
	{"acao": "Ônibus(Ponto, Aeroporto)", "opcoes": [
		{"t": "Pagar(6) + Embarcar + Descer(Aeroporto)", "falha": ""},
		{"t": "Embarcar + Descer(Aeroporto)", "falha": "Embarcar exige a passagem paga: a precondição Pago(Passagem) falta."},
		{"t": "PassarCartão + Embarcar + Descer(Aeroporto)", "falha": "Não há cartão de transporte na carteira."},
	]},
]
const PLANO_FINAL: Array[String] = ["Andar(Casa, Ponto)", "Pagar(6)", "Embarcar", "Descer(Aeroporto)"]

const N_PASSAROS := 36
const REGRAS: Array[String] = ["Separação", "Alinhamento", "Coesão"]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0
	var ponteiro: Node3D

	func _init() -> void:
		var tarefa := Node3D.new()
		var disco := Kit.cilindro(1.4, 1.4, 0.3, Kit.luz(MundoMundoReal.AMARELO, 1.3))
		disco.rotation.x = PI / 2.0
		tarefa.add_child(disco)
		ponteiro = Node3D.new()
		ponteiro.add_child(Kit.caixa(0.16, 1.1, 0.12, Kit.luz(Color("#1a1d29"), 1.0), Vector3(0, 0.5, 0.25)))
		tarefa.add_child(ponteiro)
		formas["tarefa"] = tarefa
		var acao := Node3D.new()
		acao.add_child(Kit.caixa(2.6, 1.6, 0.3, Kit.luz(MundoMundoReal.AZUL, 1.5)))
		var seta := Kit.rotulo("→", 1.2, Color("#1a1d29"))
		seta.position = Vector3(0, 0, 0.3)
		acao.add_child(seta)
		formas["acao"] = acao
		var lata := Node3D.new()
		lata.add_child(Kit.cilindro(0.9, 0.9, 1.8, Kit.solido(MundoMundoReal.CLARO, 0.1, 0.4, 0.7)))
		lata.add_child(Kit.cilindro(0.92, 0.92, 0.5, Kit.luz(MundoMundoReal.ROSA, 1.2), Vector3(0, 0.2, 0)))
		formas["lata"] = lata
		var agente := Node3D.new()
		agente.add_child(Kit.caixa(1.4, 1.4, 1.0, Kit.luz(MundoMundoReal.VERDE, 1.2)))
		agente.add_child(Kit.esfera(0.5, Kit.luz(Color.WHITE, 1.2), Vector3(0, 1.1, 0), 12))
		formas["agente"] = agente
		var passaro := Node3D.new()
		var corpo := Kit.cilindro(0.0, 0.7, 2.2, Kit.luz(MundoMundoReal.AZUL, 1.4), Vector3.ZERO, 6)
		corpo.rotation.z = -PI / 2.0
		passaro.add_child(corpo)
		formas["passaro"] = passaro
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

# Escalonamento.
var es_ordem: Array[String] = []
var es_inicio := {}
var es_sel := 0
var es_aviso := ""
var es_tentativas := 0
var _es_blocos := {}
var _placa_es: Placa
var _es_linha_fim: Node3D
var _es_rotulo_fim: Label3D

# Refinamento.
var rf_etapa := 0
var rf_sel := 0
var rf_aviso := ""
var _placa_rf: Placa
var _placa_rf_arvore: Placa

# Incerteza e monitoramento.
var _pintura_previu := false
var _cadeira: MeshInstance3D
var _mesa: MeshInstance3D
var _mon_cadeira: MeshInstance3D
var _mon_braco: Node3D
var _mon_rotulo: Label3D

# Multiagente.
var _tenista: Array[Node3D] = []
var _bola: MeshInstance3D
var _tenis_rotulo: Label3D

# Bando.
var regras_ligadas: Array[bool] = [true, true, true]
var regras_testadas: Array[bool] = [false, false, false]
var bd_sel := 0
var _passaros: Array[Node3D] = []
var _pos_p: Array[Vector3] = []
var _vel_p: Array[Vector3] = []
var _bando_ok := 0.0
var bando_ordem := 0.0
var _placa_bando: Placa
var _robos: Array[Node3D] = []


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 15:
		vias.append({"p": Vector3(-462 + i * 66, sin(i * 0.8) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 44, 46, 44, 44, 46, 44, 44, 44, 44, 46, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_duracao()
	_criar_critico()
	_criar_recursos()
	_criar_escalonar()
	_criar_dificil()
	_criar_hierarquia()
	_criar_refinar()
	_criar_promessas()
	_criar_incerteza()
	_criar_monitorar()
	_criar_multiagente()
	_criar_bando()
	_criar_hoje()
	_criar_fim()
	_pai = self
	add_child(jogador)


## Placa estreita ganha letra maior, para todas terem o mesmo tamanho de texto na tela.
func _placa(linhas: Array, largura: float, pos: Vector3, opcoes := {}) -> Placa:
	var k := maxf(1.0, 26.0 / largura)
	var novas: Array = []
	for l in linhas:
		var d: Dictionary = {"t": l} if l is String else (l as Dictionary).duplicate()
		d["tam"] = int(d.get("tam", 44) * k)
		novas.append(d)
	var op: Dictionary = opcoes.duplicate()
	op["altura"] = int(op.get("altura", 512) * k)
	var p := Placa.new(novas, largura, op)
	p.set_meta("k", k)
	p.position = pos
	_pai.add_child(p)
	return p


## Reescreve uma placa criada por _placa, com a mesma escala de letra.
func _escrever(p: Placa, linhas: Array) -> void:
	var k: float = p.get_meta("k", 1.0)
	var novas: Array = []
	for l in linhas:
		var d: Dictionary = {"t": l} if l is String else (l as Dictionary).duplicate()
		d["tam"] = int(d.get("tam", 44) * k)
		novas.append(d)
	p.escrever(novas)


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


func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": CLARO}, {"t": texto, "tam": 48, "forte": true, "cor": cor}], largura, pos, {"altura": 240, "centro": true})


func _cor_carro(carro: int) -> Color:
	return AZUL if carro == 0 else LARANJA


## Uma barra de tarefa na linha do tempo: começa em `inicio` minutos, na altura y.
func _barra(id: String, inicio: float, y: float, alfa := 1.0) -> Node3D:
	var t: Dictionary = TAREFAS[id]
	var g := Node3D.new()
	var largura: float = t["dur"] * ESCALA
	var cor := _cor_carro(t["carro"])
	g.add_child(Kit.caixa(largura - 0.2, 3.2, 0.6, Kit.solido(cor * Color(1, 1, 1, alfa), 0.45, 0.5, 0.2)))
	var curta: bool = t["dur"] < 30
	var rotulo := ("%s
%d" % [id, t["dur"]]) if curta else ("%s · %d" % [Idioma.t(t["nome"]), t["dur"]])
	var r := Kit.rotulo(rotulo, 1.0, Color("#10131d"))
	r.pixel_size = (0.95 if curta else 1.05) / 96.0
	r.position = Vector3(0, 0, 0.4)
	g.add_child(r)
	g.position = Vector3(X0 + (inicio + t["dur"] / 2.0) * ESCALA, y, -8)
	_objeto(g)
	return g


func _eixo_tempo(y: float, ate: int) -> void:
	_objeto(Kit.caixa(ate * ESCALA, 0.12, 0.12, Kit.luz(CLARO, 0.8), Vector3(X0 + ate * ESCALA / 2.0, y, -8)))
	for m in range(0, ate + 1, 15):
		_objeto(Kit.caixa(0.1, 0.7, 0.1, Kit.luz(CLARO, 0.8), Vector3(X0 + m * ESCALA, y, -8)))
		_texto(str(m), 0.9, CLARO, Vector3(X0 + m * ESCALA, y - 1.2, -8))
	_texto("minutos", 0.9, CLARO, Vector3(X0 + ate * ESCALA + 4.0, y, -8))


# --- Pergunta ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("O plano encontra o relógio", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "E se as ações tiverem duração, gastarem recursos, ou o mundo não sair como previsto?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 22, -6), {"altura": 230, "centro": true, "borda": VERMELHO})
	var perguntas := [["Quando?", "tempo e escalonamento", AMARELO], ["Como?", "do grande ao detalhe", AZUL], ["E se der errado?", "vigiar e refazer", ROSA], ["Com quem?", "vários agentes", VERDE]]
	for i in 4:
		_carta(perguntas[i][0], perguntas[i][1], Vector3(-27 + i * 18.0, 10, -6), perguntas[i][2], 16.0)


# --- Duração ---

func _criar_duracao() -> void:
	_abrir(E_DURACAO)
	_titulo("Ações com duração", 22.0, Vector3(0, 31, -10))
	for carro in 2:
		var y := 20.0 if carro == 0 else 13.0
		_texto(Idioma.t("Carro %d") % (carro + 1), 1.4, _cor_carro(carro), Vector3(X0 - 5.0, y, -8))
		var inicio := 0.0
		for id in ORDEM_CARRO[carro]:
			_barra(id, inicio, y)
			inicio += TAREFAS[id]["dur"] + 4.0
	_eixo_tempo(9.0, 105)
	_texto("R: rodas · I: inspeção", 1.0, CLARO, Vector3(X0 + 15.0, 6.6, -7.8))
	_placa([{"t": "Planejar primeiro.", "tam": 48, "forte": true, "cor": AMARELO}, {"t": "Escalonar depois.", "tam": 48, "forte": true, "cor": VERDE}], 16.0, Vector3(30, 17, -6), {"altura": 230, "centro": true, "borda": AMARELO})
	_titulo("Exemplo do livro: dois carros na fábrica", 26.0, Vector3(-4, 4.5, -7), CLARO)


# --- Caminho crítico ---

func _criar_critico() -> void:
	_abrir(E_CRITICO)
	_titulo("O caminho crítico", 20.0, Vector3(0, 31, -10))
	# Sem recursos: cada carro começa no zero.
	var y2 := 20.0
	var y1 := 14.0
	_texto("Carro 2", 1.4, LARANJA, Vector3(X0 - 5.0, y2, -8))
	_texto("Carro 1", 1.4, AZUL, Vector3(X0 - 5.0, y1, -8))
	var t := 0.0
	for id in ORDEM_CARRO[1]:
		_barra(id, t, y2)
		t += TAREFAS[id]["dur"]
	t = 0.0
	for id in ORDEM_CARRO[0]:
		_barra(id, t, y1)
		t += TAREFAS[id]["dur"]
	var folga := Kit.caixa(15 * ESCALA, 3.2, 0.3, Kit.luz(VERDE, 0.5), Vector3(X0 + (70 + 7.5) * ESCALA, y1, -8.4))
	_objeto(folga)
	_revelavel(folga, E_CRITICO, 6.0)
	var rf := _texto("folga: 15", 1.2, VERDE, Vector3(X0 + 77.5 * ESCALA, y1 + 2.6, -8))
	_revelavel(rf, E_CRITICO, 6.0)
	_objeto(Kit.caixa(0.2, 12, 0.2, Kit.luz(VERMELHO, 1.6), Vector3(X0 + 85 * ESCALA, 15, -7.6)))
	_eixo_tempo(9.0, 90)
	_texto("R: rodas · I: inspeção", 1.0, CLARO, Vector3(X0 + 15.0, 6.6, -7.8))
	_placa([{"t": "Caminho crítico", "tam": 50, "forte": true, "cor": VERMELHO}, {"t": "60 + 15 + 10 = 85 minutos", "tam": 44, "forte": true}, {"t": "Sem folga nenhuma", "tam": 40, "cor": CLARO}], 18.0, Vector3(29, 18, -6), {"altura": 300, "centro": true, "borda": VERMELHO})
	_titulo("Com máquinas de sobra", 18.0, Vector3(-10, 4.5, -7), CLARO)


# --- Recursos ---

func _criar_recursos() -> void:
	_abrir(E_RECURSOS)
	_titulo("O que se gasta e o que volta", 26.0, Vector3(0, 31, -10))
	# Guincho.
	var g := Vector3(-28, 6, -9)
	_objeto(Kit.caixa(0.8, 12, 0.8, Kit.solido(AMARELO, 0.3, 0.5, 0.5), g + Vector3(0, 6, 0)))
	_objeto(Kit.caixa(9, 0.8, 0.8, Kit.solido(AMARELO, 0.3, 0.5, 0.5), g + Vector3(3.5, 12, 0)))
	_objeto(_cilindro_entre(g + Vector3(7.5, 12, 0), g + Vector3(7.5, 7.5, 0), 0.08, Kit.luz(CLARO, 1.0)))
	_objeto(Kit.caixa(3, 2, 2, Kit.solido(ESCURO, 0.2, 0.5, 0.6), g + Vector3(7.5, 6.5, 0)))
	_texto("1 guincho", 1.5, AMARELO, Vector3(-24, 3.5, -7))
	# Estação de rodas.
	var roda := Kit.cilindro(2.6, 2.6, 1.2, Kit.solido(Color("#2a2a2a"), 0, 0.9, 0), Vector3(-6, 11, -9), 20)
	roda.rotation.x = PI / 2.0
	_objeto(roda)
	var aro := Kit.cilindro(1.2, 1.2, 1.3, Kit.solido(CLARO, 0.4, 0.4, 0.5), Vector3(-6, 11, -9), 14)
	aro.rotation.x = PI / 2.0
	_objeto(aro)
	_texto("1 estação de rodas", 1.5, AZUL, Vector3(-6, 3.5, -7))
	# Inspetores.
	for i in 2:
		var p := Vector3(9 + i * 5.0, 6, -9)
		_objeto(Kit.cilindro(0.9, 1.3, 4.0, Kit.luz(VERDE, 1.0), p + Vector3(0, 2, 0), 12))
		_objeto(Kit.esfera(0.9, Kit.luz(Color.WHITE, 1.1), p + Vector3(0, 4.8, 0), 12))
	_texto("2 inspetores", 1.5, VERDE, Vector3(11.5, 3.5, -7))
	_placa([{"t": "Voltam ao terminar", "tam": 44, "forte": true, "cor": VERDE}, {"t": "guincho, estação, inspetores", "tam": 38}], 26.0, Vector3(-8, 21, -6), {"altura": 200, "centro": true, "borda": VERDE})
	_placa([{"t": "Se gastam", "tam": 44, "forte": true, "cor": LARANJA}, {"t": "porcas: 500 no estoque", "tam": 38}, {"t": "20 por jogo de rodas", "tam": 38}], 16.0, Vector3(29, 16, -6), {"altura": 280, "centro": true, "borda": LARANJA})


# --- Escalonar (desafio) ---

func _criar_escalonar() -> void:
	_abrir(E_ESCALONAR)
	_titulo("A linha do tempo", 18.0, Vector3(0, 31, -10))
	var nomes := {"guincho": "Guincho", "estacao": "Estação de rodas", "inspetor": "Inspetores"}
	for r in FAIXAS_Y:
		var y: float = FAIXAS_Y[r]
		var altura := 3.6 if r != "inspetor" else 7.6
		var cy := y if r != "inspetor" else y - 2.0
		_objeto(Kit.caixa(150 * ESCALA, altura, 0.2, Kit.solido(ESCURO, 0.05, 0.8, 0.1), Vector3(X0 + 75 * ESCALA, cy, -8.6)))
		_texto(nomes[r], 1.2, CLARO, Vector3(X0 - 5.5, y, -8))
	_eixo_tempo(4.0, 150)
	var meta := Kit.caixa(0.18, 20, 0.18, Kit.luz(VERDE, 1.4), Vector3(X0 + META_MINUTOS * ESCALA, 13, -7.8))
	_objeto(meta)
	_texto("meta: 115", 1.1, VERDE, Vector3(X0 + META_MINUTOS * ESCALA, 0.6, -7.8))
	_texto("R: rodas · I: inspeção", 1.0, CLARO, Vector3(X0 + 20.0, 0.6, -7.8))
	_es_linha_fim = Kit.caixa(0.22, 20, 0.22, Kit.luz(AMARELO, 1.8), Vector3(X0, 13, -7.6))
	_objeto(_es_linha_fim)
	_es_linha_fim.visible = false
	_es_rotulo_fim = _texto("", 1.2, AMARELO, Vector3(X0, 2.0, -7.6))
	_placa_es = _placa([""], 19.0, Vector3(31, 14, -6), {"altura": 520, "centro": true, "borda": AMARELO})
	_atualizar_es()


## As tarefas que já podem entrar na linha do tempo: a anterior do mesmo carro já entrou.
func opcoes_es() -> Array[String]:
	var r: Array[String] = []
	for carro in 2:
		for id in ORDEM_CARRO[carro]:
			if not es_ordem.has(id):
				r.append(id)
				break
	return r


## Põe as tarefas na ordem dada, cada uma o mais cedo possível. Devolve {inicio, fim}.
func escalonar(ordem: Array) -> Dictionary:
	var fim_carro := [0, 0]
	var livre := {"guincho": [0], "estacao": [0], "inspetor": [0, 0]}
	var inicio := {}
	var vaga := {}
	for id in ordem:
		var t: Dictionary = TAREFAS[id]
		var filas: Array = livre[t["rec"]]
		var u := 0
		for i in filas.size():
			if filas[i] < filas[u]:
				u = i
		var s: int = maxi(fim_carro[t["carro"]], filas[u])
		filas[u] = s + t["dur"]
		fim_carro[t["carro"]] = s + t["dur"]
		inicio[id] = s
		vaga[id] = u
	return {"inicio": inicio, "vaga": vaga, "fim": maxi(fim_carro[0], fim_carro[1])}


func _atualizar_es() -> void:
	for id in _es_blocos:
		_es_blocos[id].queue_free()
	_es_blocos.clear()
	var r := escalonar(es_ordem)
	es_inicio = r["inicio"]
	_pai = grupos[E_ESCALONAR]
	for id in es_ordem:
		var t: Dictionary = TAREFAS[id]
		var y: float = FAIXAS_Y[t["rec"]]
		if t["rec"] == "inspetor":
			y -= 4.0 * r["vaga"][id]
		_es_blocos[id] = _barra(id, es_inicio[id], y)
	_pai = self
	var ops := opcoes_es()
	es_sel = clampi(es_sel, 0, maxi(0, ops.size() - 1))
	var linhas: Array = [{"t": "Próxima tarefa", "tam": 46, "forte": true, "cor": AMARELO}]
	if ops.is_empty():
		linhas.append({"t": "Todas na linha do tempo", "tam": 40, "cor": CLARO})
	for k in ops.size():
		var t: Dictionary = TAREFAS[ops[k]]
		linhas.append({"t": ("▶ " if k == es_sel else "") + "%s · %d min" % [t["nome"], t["dur"]], "tam": 44, "forte": k == es_sel, "cor": _cor_carro(t["carro"]) if k == es_sel else Color.WHITE})
	linhas.append({"t": "Tempo total: %d min" % r["fim"], "tam": 42, "forte": true, "cor": VERDE if r["fim"] <= META_MINUTOS else Color.WHITE})
	_escrever(_placa_es, linhas)
	_es_linha_fim.visible = not es_ordem.is_empty()
	_es_linha_fim.position.x = X0 + r["fim"] * ESCALA
	_es_rotulo_fim.text = Idioma.t("fim: %d") % r["fim"] if not es_ordem.is_empty() else ""
	_es_rotulo_fim.position.x = X0 + r["fim"] * ESCALA


## Por que um escalonamento completo passou da meta.
func _por_que_es(fim: int) -> String:
	var primeira_no_guincho := ""
	var menor := 9999
	for id in ["M1", "M2"]:
		if es_inicio[id] < menor:
			menor = es_inicio[id]
			primeira_no_guincho = id
	var texto := ""
	if primeira_no_guincho == "M2":
		texto = Idioma.t("Terminou em %d minutos. O motor de 60 segurou o guincho, e o carro 1 ficou parado esperando até os 60 minutos.") % fim
	else:
		texto = Idioma.t("Terminou em %d minutos. As rodas do carro 1 ficaram prontas para começar aos 30 minutos, mas esperaram na fila da estação atrás das rodas do carro 2.") % fim
	if es_tentativas >= 2:
		texto += " " + Idioma.t("Dica: o motor curto passa primeiro pelo guincho, e as rodas do carro 1 entram na estação logo depois dele.")
	return texto + " " + Idioma.t("Backspace desfaz, R recomeça.")


func _tecla_es(tecla: Key) -> bool:
	var ops := opcoes_es()
	match tecla:
		KEY_LEFT, KEY_A:
			if not ops.is_empty():
				es_sel = posmod(es_sel - 1, ops.size())
		KEY_RIGHT, KEY_D:
			if not ops.is_empty():
				es_sel = posmod(es_sel + 1, ops.size())
		KEY_BACKSPACE, KEY_DELETE:
			if not es_ordem.is_empty():
				es_ordem.pop_back()
				es_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			if ops.is_empty():
				return false
			es_ordem.append(ops[es_sel])
			es_sel = 0
			es_aviso = ""
			if es_ordem.size() == TAREFAS.size():
				var fim: int = escalonar(es_ordem)["fim"]
				_atualizar_es()
				if fim <= META_MINUTOS:
					return true
				es_tentativas += 1
				es_aviso = _por_que_es(fim)
				efeito.emit("erro")
				return false
			efeito.emit("acerto")
	_atualizar_es()
	return false


func _texto_es() -> String:
	var r := escalonar(es_ordem)
	var base := Idioma.t("Tarefas na linha do tempo: %d de 6. Tempo total: %d min. Meta: 115.") % [es_ordem.size(), r["fim"]]
	var fim := es_aviso if es_aviso != "" else Idioma.t("← e →: escolher a tarefa. Enter: pôr na linha do tempo. Backspace: desfazer.")
	return base + "\n" + fim


# --- Por que é difícil ---

func _criar_dificil() -> void:
	_abrir(E_DIFICIL)
	_titulo("Por que escalonar é difícil", 26.0, Vector3(0, 31, -10))
	for i in 10:
		for j in 10:
			var cor := Color.from_hsv(fposmod(i * 0.1 + j * 0.037, 1.0), 0.55, 0.9)
			_objeto(Kit.caixa(1.3, 1.3, 0.4, Kit.luz(cor, 0.9), Vector3(-34 + j * 1.6, 7 + i * 1.6, -8)))
	_texto("10 serviços × 10 máquinas = 100 tarefas", 1.2, CLARO, Vector3(-26.8, 4.2, -7))
	var marcos := [["1963", "Fisher e Thompson publicam o problema", CLARO], ["1989", "Carlier e Pinson provam o ótimo: 930", AMARELO], ["Hoje", "Resolvido em segundos, de graça", VERDE]]
	for i in 3:
		_placa([{"t": marcos[i][0], "tam": 44, "forte": true, "cor": CLARO}, {"t": marcos[i][1], "tam": 46, "forte": true, "cor": marcos[i][2]}], 30.0, Vector3(12, 23.6 - i * 6.4, -6), {"altura": 170, "centro": true})
	_placa([{"t": "Correção", "tam": 40, "forte": true, "cor": VERMELHO}, {"t": "O livro diz 100 tarefas por serviço: são 10", "tam": 40}], 30.0, Vector3(12, 4.4, -6), {"altura": 170, "centro": true, "borda": VERMELHO})


# --- Hierarquia ---

func _criar_hierarquia() -> void:
	_abrir(E_HIERARQUIA)
	_titulo("Ações de alto nível", 22.0, Vector3(0, 31, -10))
	var raiz := Vector3(-6, 23, -7)
	_carta("Ação de alto nível", "Férias", raiz, AMARELO, 14.0)
	var meio := ["Ir ao aeroporto", "Voar", "Hotel"]
	for i in 3:
		var p := Vector3(-24 + i * 18.0, 15, -7)
		_objeto(_cilindro_entre(raiz + Vector3(0, -2.4, 0), p + Vector3(0, 2.4, 0), 0.1, Kit.luz(CLARO, 0.9)))
		_carta("Refinamento", meio[i], p, AZUL, 14.0)
	var folhas := ["Andar", "Pagar", "Embarcar"]
	for i in 3:
		var p := Vector3(-34 + i * 10.0, 7, -7)
		_objeto(_cilindro_entre(Vector3(-24, 12.6, -7), p + Vector3(0, 1.6, 0), 0.08, Kit.luz(CLARO, 0.8)))
		_placa([{"t": folhas[i], "tam": 48, "forte": true, "cor": VERDE}], 8.0, p, {"altura": 200, "centro": true, "borda": VERDE})
	_placa([{"t": "Uma vida em músculos", "tam": 44, "forte": true, "cor": ROSA}, {"t": "cerca de 600 músculos", "tam": 38}, {"t": "10 vezes por segundo", "tam": 38}, {"t": "trilhões de ações", "tam": 44, "forte": true, "cor": ROSA}], 16.0, Vector3(29, 10, -6), {"altura": 340, "centro": true, "borda": ROSA})


# --- Refinar (desafio) ---

func _criar_refinar() -> void:
	_abrir(E_REFINAR)
	_titulo("Refinar até chegar", 20.0, Vector3(0, 31, -10))
	_placa([{"t": "Exemplo inventado", "tam": 36, "cor": CLARO}, {"t": "Carro: na oficina", "tam": 42, "forte": true, "cor": VERMELHO}, {"t": "Carteira: 20 reais", "tam": 42, "forte": true, "cor": AMARELO}, {"t": "Passagem de ônibus: 6 reais", "tam": 38}], 17.0, Vector3(-29, 15, -6), {"altura": 380, "centro": true, "borda": AMARELO})
	_placa_rf_arvore = _placa([""], 22.0, Vector3(-4, 15, -6), {"altura": 560, "centro": true, "borda": AZUL})
	_placa_rf = _placa([""], 22.0, Vector3(23, 15, -6), {"altura": 560, "centro": true, "borda": AMARELO})
	_atualizar_rf()


func _atualizar_rf() -> void:
	var arvore: Array = [{"t": "Plano até agora", "tam": 46, "forte": true, "cor": AZUL}]
	if rf_etapa == 0:
		arvore.append({"t": "Ir(Casa, Aeroporto)", "tam": 40, "forte": true, "cor": AMARELO})
	else:
		if rf_etapa <= 1:
			arvore.append({"t": "Ir(Casa, Ponto)", "tam": 40, "forte": true, "cor": AMARELO})
		else:
			arvore.append({"t": "Andar(Casa, Ponto)", "tam": 40, "forte": true, "cor": VERDE})
		if rf_etapa <= 2:
			arvore.append({"t": "Ônibus(Ponto, Aeroporto)", "tam": 40, "forte": true, "cor": AMARELO if rf_etapa == 2 else CLARO})
		else:
			for a in PLANO_FINAL.slice(1):
				arvore.append({"t": a, "tam": 40, "forte": true, "cor": VERDE})
	arvore.append({"t": "Amarelo: alto nível. Verde: simples.", "tam": 32, "cor": CLARO})
	_escrever(_placa_rf_arvore, arvore)
	var linhas: Array = []
	if rf_etapa < ETAPAS_REFINO.size():
		var e: Dictionary = ETAPAS_REFINO[rf_etapa]
		linhas.append({"t": "Refinar", "tam": 40, "cor": CLARO})
		linhas.append({"t": e["acao"], "tam": 44, "forte": true, "cor": AMARELO})
		for k in e["opcoes"].size():
			linhas.append({"t": ("▶ " if k == rf_sel else "") + e["opcoes"][k]["t"], "tam": 36, "forte": k == rf_sel, "cor": AMARELO if k == rf_sel else Color.WHITE})
	else:
		linhas.append({"t": "Plano pronto", "tam": 48, "forte": true, "cor": VERDE})
		for a in PLANO_FINAL:
			linhas.append({"t": a, "tam": 38, "cor": VERDE})
	_escrever(_placa_rf, linhas)


func _tecla_rf(tecla: Key) -> bool:
	if rf_etapa >= ETAPAS_REFINO.size():
		return false
	var ops: Array = ETAPAS_REFINO[rf_etapa]["opcoes"]
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			rf_sel = posmod(rf_sel - 1, ops.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			rf_sel = posmod(rf_sel + 1, ops.size())
		KEY_ENTER, KEY_KP_ENTER:
			var o: Dictionary = ops[rf_sel]
			if o["falha"] != "":
				rf_aviso = Idioma.t("Esse refinamento não funciona neste mundo.") + " " + Idioma.t(o["falha"])
				efeito.emit("erro")
			else:
				rf_etapa += 1
				rf_sel = 0
				rf_aviso = ""
				_atualizar_rf()
				if rf_etapa >= ETAPAS_REFINO.size():
					return true
				efeito.emit("acerto")
	_atualizar_rf()
	return false


func _texto_rf() -> String:
	var base := Idioma.t("Refinamentos feitos: %d de 3.") % rf_etapa
	var fim := rf_aviso if rf_aviso != "" else Idioma.t("← e →: escolher o refinamento. Enter: confirmar.")
	return base + "\n" + fim


# --- Promessas ---

func _criar_promessas() -> void:
	_abrir(E_PROMESSAS)
	_titulo("Prometer sem detalhar", 24.0, Vector3(0, 31, -10))
	var casos := [["Até o pior caso chega", "O plano já vale", VERDE], ["Nem o melhor caso chega", "Descarte de cara", VERMELHO], ["Depende", "Refine para saber", AMARELO]]
	for i in 3:
		_carta(casos[i][0], casos[i][1], Vector3(-25 + i * 25.0, 18, -6), casos[i][2], 22.0)
	_placa([{"t": "Fábrica da Hitachi, anos 1990", "tam": 42, "forte": true, "cor": AZUL}, {"t": "350 produtos, 35 máquinas, mais de 2.000 operações", "tam": 36}, {"t": "Plano montado com o O-PLAN, hierárquico", "tam": 36, "cor": CLARO}], 34.0, Vector3(0, 7, -6), {"altura": 260, "centro": true, "borda": AZUL})


# --- Incerteza ---

func _criar_incerteza() -> void:
	_abrir(E_INCERTEZA)
	_titulo("Quando o mundo não obedece", 26.0, Vector3(0, 31, -10))
	_cadeira = Kit.caixa(3.0, 4.0, 3.0, Kit.solido(Color("#9a9a9a"), 0.0, 0.7, 0.1), Vector3(-30, 6, -9))
	_objeto(_cadeira)
	_objeto(Kit.caixa(3.0, 4.0, 0.5, Kit.solido(Color("#9a9a9a"), 0.0, 0.7, 0.1), Vector3(-30, 10, -10.3)))
	_mesa = Kit.caixa(8.0, 0.8, 5.0, Kit.solido(Color("#9a9a9a"), 0.0, 0.7, 0.1), Vector3(-19, 8, -9))
	_objeto(_mesa)
	for x in [-22.5, -15.5]:
		_objeto(Kit.caixa(0.6, 4, 0.6, Kit.solido(Color("#777777")), Vector3(x, 5.8, -9)))
	for i in 2:
		var p := Vector3(-30 + i * 6.0, 18, -9)
		_objeto(Kit.cilindro(1.4, 1.4, 2.6, Kit.solido(CLARO, 0.1, 0.4, 0.7), p, 16))
		_texto("?", 2.2, Color("#10131d"), p + Vector3(0, 0, 1.5))
	_texto("Mesma cor?", 1.6, AMARELO, Vector3(-24, 23, -8))
	var estrategias := [["Sem sensores", "Pintar as duas com a mesma lata", AZUL], ["Plano contingente", "Olhar a cor e decidir", VERDE], ["Replanejar", "Refazer quando algo sai errado", ROSA]]
	for i in 3:
		_carta(estrategias[i][0], estrategias[i][1], Vector3(16, 23 - i * 7.5, -6), estrategias[i][2], 26.0)


func _pintar_iguais() -> void:
	var cor := Color("#d0508a")
	for m in [_cadeira, _mesa]:
		m.material_override = Kit.solido(cor, 0.3, 0.6, 0.1)


# --- Monitorar ---

func _criar_monitorar() -> void:
	_abrir(E_MONITORAR)
	_titulo("Vigiar o plano", 18.0, Vector3(0, 31, -10))
	_mon_cadeira = Kit.caixa(4.0, 5.0, 3.0, Kit.solido(Color("#9a9a9a"), 0.0, 0.7, 0.1), Vector3(-24, 7, -9))
	_objeto(_mon_cadeira)
	_mon_braco = Node3D.new()
	_mon_braco.add_child(Kit.caixa(0.6, 6, 0.6, Kit.solido(CLARO, 0.1, 0.4, 0.7), Vector3(0, -3, 0)))
	_mon_braco.add_child(Kit.cilindro(0.7, 0.7, 1.2, Kit.luz(ROSA, 1.4), Vector3(0, -6.4, 0), 12))
	_mon_braco.position = Vector3(-24, 18, -8)
	_objeto(_mon_braco)
	_mon_rotulo = _texto("", 1.5, AMARELO, Vector3(-24, 21.5, -8))
	var vigias := [["Vigiar a ação", "Ela ainda pode acontecer?"], ["Vigiar o plano", "O resto ainda chega lá?"], ["Vigiar o objetivo", "Há um atalho melhor agora?"]]
	for i in 3:
		_carta(vigias[i][0], vigias[i][1], Vector3(14, 23 - i * 7.5, -6), [AZUL, VERDE, AMARELO][i], 26.0)


# --- Multiagente ---

func _criar_multiagente() -> void:
	_abrir(E_MULTIAGENTE)
	_titulo("Dois jogadores, uma bola", 24.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(40, 0.3, 14, Kit.solido(Color("#2f6b4a"), 0.05, 0.9, 0), Vector3(-8, 2.2, -12)))
	_objeto(Kit.caixa(40, 0.1, 0.3, Kit.luz(Color.WHITE, 1.0), Vector3(-8, 2.45, -12)))
	_objeto(Kit.caixa(0.3, 0.1, 14, Kit.luz(Color.WHITE, 1.0), Vector3(-8, 2.45, -12)))
	for i in 2:
		var j := Node3D.new()
		j.add_child(Kit.cilindro(0.8, 1.1, 3.6, Kit.luz([AZUL, LARANJA][i], 1.2), Vector3(0, 1.8, 0), 12))
		j.add_child(Kit.esfera(0.8, Kit.luz(Color.WHITE, 1.1), Vector3(0, 4.2, 0), 12))
		_objeto(j)
		_tenista.append(j)
	_bola = Kit.esfera(0.6, Kit.luz(AMARELO, 2.0), Vector3(-8, 8, -12), 12)
	_objeto(_bola)
	_tenis_rotulo = _texto("", 1.8, VERMELHO, Vector3(-8, 13, -9))
	var jeitos := [["Convenção", "Cada um no seu lado", AZUL], ["Comunicação", "Gritar \"minha!\"", VERDE], ["Reconhecer o plano", "Ler o movimento do outro", AMARELO]]
	for i in 3:
		_carta(jeitos[i][0], jeitos[i][1], Vector3(26, 23 - i * 7.5, -6), jeitos[i][2], 20.0)


# --- Bando (desafio) ---

func _criar_bando() -> void:
	_abrir(E_BANDO)
	_titulo("Um bando sem chefe", 22.0, Vector3(0, 31, -10))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in N_PASSAROS:
		var p := Node3D.new()
		var corpo := Kit.cilindro(0.0, 0.45, 1.5, Kit.luz(Color.from_hsv(0.55 + rng.randf() * 0.12, 0.6, 1.0), 1.3), Vector3.ZERO, 5)
		corpo.rotation.z = -PI / 2.0
		p.add_child(corpo)
		_objeto(p)
		_passaros.append(p)
		_pos_p.append(Vector3(rng.randf_range(-34, 6), rng.randf_range(6, 24), -9))
		var ang := rng.randf() * TAU
		_vel_p.append(Vector3(cos(ang), sin(ang), 0) * 6.0)
	_placa_bando = _placa([""], 20.0, Vector3(28, 15, -6), {"altura": 560, "centro": true, "borda": AZUL})
	_atualizar_bando_placa()


func _atualizar_bando_placa() -> void:
	var linhas: Array = [{"t": "Regras de cada pássaro", "tam": 42, "forte": true, "cor": AZUL}]
	for i in 3:
		var marca := "✓" if regras_testadas[i] else "·"
		linhas.append({"t": ("▶ " if i == bd_sel else "") + "%d. %s: %s %s" % [i + 1, Idioma.t(REGRAS[i]), Idioma.t("ligada") if regras_ligadas[i] else Idioma.t("desligada"), marca], "tam": 38, "forte": true, "cor": VERDE if regras_ligadas[i] else VERMELHO})
	linhas.append({"t": _efeito_regras(), "tam": 34, "cor": CLARO})
	linhas.append({"t": "Alinhamento do bando: %d%%" % roundi(bando_ordem * 100.0), "tam": 36, "forte": true, "cor": AMARELO})
	_escrever(_placa_bando, linhas)


## O que se vê com as regras de agora: explica cada regra desligada.
func _efeito_regras() -> String:
	if not regras_ligadas[0]:
		return Idioma.t("Sem separação, os pássaros se amontoam uns sobre os outros.")
	if not regras_ligadas[2]:
		return Idioma.t("Sem coesão, o bando se parte em grupinhos que se afastam.")
	if not regras_ligadas[1]:
		return Idioma.t("Sem alinhamento, cada um voa para um lado, mesmo perto dos outros.")
	return Idioma.t("Com as três regras, o bando voa junto.")


func _simular_bando(dt: float) -> void:
	var n := _pos_p.size()
	var novas: Array[Vector3] = []
	for i in n:
		var sep := Vector3.ZERO
		var ali := Vector3.ZERO
		var coe := Vector3.ZERO
		var vizinhos := 0
		for j in n:
			if i == j:
				continue
			var d := _pos_p[j] - _pos_p[i]
			var dist := d.length()
			if dist < 9.0:
				vizinhos += 1
				ali += _vel_p[j]
				coe += _pos_p[j]
				if dist < 2.4 and dist > 0.001:
					sep -= d / (dist * dist)
		var acel := Vector3.ZERO
		if vizinhos > 0:
			if regras_ligadas[0]:
				acel += sep * 26.0
			if regras_ligadas[1]:
				acel += (ali / vizinhos - _vel_p[i]) * 1.6
			if regras_ligadas[2]:
				acel += (coe / vizinhos - _pos_p[i]) * 0.9
		# Paredes invisíveis mantêm o bando à vista.
		var p := _pos_p[i]
		if p.x < -36: acel.x += 12
		if p.x > 8: acel.x -= 12
		if p.y < 6: acel.y += 12
		if p.y > 25: acel.y -= 12
		var v := _vel_p[i] + acel * dt
		var vel := v.length()
		if vel > 9.0:
			v = v / vel * 9.0
		elif vel < 4.0 and vel > 0.001:
			v = v / vel * 4.0
		v.z = 0
		novas.append(v)
	var soma := Vector3.ZERO
	for i in n:
		_vel_p[i] = novas[i]
		_pos_p[i] += _vel_p[i] * dt
		_pos_p[i].z = -9
		soma += _vel_p[i].normalized()
		_passaros[i].position = _pos_p[i]
		_passaros[i].rotation.z = atan2(_vel_p[i].y, _vel_p[i].x)
	bando_ordem = soma.length() / n


func _tecla_bando(tecla: Key) -> bool:
	var i := -1
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			bd_sel = posmod(bd_sel - 1, 3)
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			bd_sel = posmod(bd_sel + 1, 3)
		KEY_ENTER, KEY_KP_ENTER:
			i = bd_sel
		KEY_1, KEY_KP_1:
			i = 0
		KEY_2, KEY_KP_2:
			i = 1
		KEY_3, KEY_KP_3:
			i = 2
	if i < 0:
		_atualizar_bando_placa()
		return false
	if i >= 0:
		bd_sel = i
		regras_ligadas[i] = not regras_ligadas[i]
		if not regras_ligadas[i]:
			regras_testadas[i] = true
		_bando_ok = 0.0
		_atualizar_bando_placa()
	return false


func bando_pronto() -> bool:
	return regras_testadas.count(true) == 3 and regras_ligadas.count(true) == 3


func avancar_desafio(dt: float, _direcao: float) -> bool:
	if _indice != E_BANDO:
		return false
	if bando_pronto() and bando_ordem > 0.85:
		_bando_ok += dt
	else:
		_bando_ok = 0.0
	return _bando_ok > 2.0


func _texto_bando() -> String:
	var faltam: PackedStringArray = []
	for i in 3:
		if not regras_testadas[i]:
			faltam.append(Idioma.t(REGRAS[i]))
	var fim := ""
	if not faltam.is_empty():
		fim = Idioma.t("Ainda falta desligar: %s.") % ", ".join(faltam)
	elif regras_ligadas.count(true) < 3:
		fim = Idioma.t("Agora ligue as três regras de novo e espere o bando se formar.")
	else:
		fim = Idioma.t("As três estão ligadas. Espere o bando se alinhar.")
	return _efeito_regras() + "\n" + fim


# --- Hoje ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(36, 0.3, 16, Kit.solido(Color("#4a4f63"), 0.05, 0.9, 0), Vector3(-16, 2.2, -12)))
	for i in 5:
		_objeto(Kit.caixa(0.15, 0.05, 16, Kit.luz(AMARELO, 0.6), Vector3(-30 + i * 7.0, 2.4, -12)))
	for i in 8:
		var r := Node3D.new()
		r.add_child(Kit.caixa(2.0, 0.9, 2.0, Kit.solido(Color("#e07a2e"), 0.2, 0.5, 0.3), Vector3(0, 0.45, 0)))
		r.add_child(Kit.esfera(0.25, Kit.luz(AZUL, 2.0), Vector3(0, 1.0, 0), 8))
		_objeto(r)
		_robos.append(r)
	_placa([{"t": "Amazon, 2025", "tam": 44, "forte": true, "cor": LARANJA}, {"t": "1 milhão de robôs nos armazéns", "tam": 40, "forte": true}, {"t": "DeepFleet: cerca de 10% menos tempo de viagem", "tam": 36}, {"t": "estimativa da própria empresa", "tam": 32, "cor": CLARO}], 24.0, Vector3(-16, 19, -6), {"altura": 340, "centro": true, "borda": LARANJA})
	_placa([{"t": "SPIKE, citado no livro", "tam": 44, "forte": true, "cor": AZUL}, {"t": "Ainda monta o plano de longo prazo do Hubble", "tam": 38}], 22.0, Vector3(22, 20, -6), {"altura": 240, "centro": true, "borda": AZUL})
	_placa([{"t": "Problema de 1963", "tam": 44, "forte": true, "cor": VERDE}, {"t": "Hoje resolvido em segundos", "tam": 38}], 22.0, Vector3(22, 10, -6), {"altura": 220, "centro": true, "borda": VERDE})


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O plano no mundo real", 24.0, Vector3(0, 31, -10))
	var cartas := [["Quando", "escalonamento", AMARELO], ["Como", "refinamento", AZUL], ["E se", "monitoramento", ROSA], ["Com quem", "coordenação", VERDE]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E como o agente organiza tudo o que sabe sobre o mundo, em categorias, objetos, eventos e tempo?", "tam": 40, "forte": true, "cor": VERMELHO}], 36.0, Vector3(0, 8, -6), {"altura": 230, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_ESCALONAR:
			return _texto_es()
		E_REFINAR:
			return _texto_rf()
		E_BANDO:
			return _texto_bando()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_ESCALONAR:
			return _tecla_es(tecla)
		E_REFINAR:
			return _tecla_rf(tecla)
		E_BANDO:
			return _tecla_bando(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_INCERTEZA:
		_pintura_previu = true
		_pintar_iguais()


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
	if _indice > E_INCERTEZA and not _pintura_previu:
		_pintura_previu = true
		_pintar_iguais()
	if _indice == E_MONITORAR:
		_animar_monitor(t)
	if _indice == E_MULTIAGENTE:
		_animar_tenis(t)
	if _indice == E_BANDO:
		_simular_bando(dt)
		if fmod(t, 0.25) < dt:
			_atualizar_bando_placa()
			if jornada.em_desafio():
				jornada._avisar_desafio()
	if _indice == E_HOJE:
		for i in _robos.size():
			var f := fposmod(t * 0.08 + i * 0.37, 1.0)
			var faixa := i % 4
			_robos[i].position = Vector3(-30 + faixa * 7.0 + (3.5 if i >= 4 else 0.0), 2.4, lerpf(-4.5, -19.5, f) if i % 2 == 0 else lerpf(-19.5, -4.5, f))


## A cadeira é pintada, a tinta não cobre tudo, o agente confere e pinta de novo.
func _animar_monitor(t: float) -> void:
	var f := fposmod(t / 8.0, 1.0)
	_mon_braco.position.x = -24.0 + sin(f * TAU * 2.0) * 2.0
	var cinza := Color("#9a9a9a")
	var rosa := Color("#d0508a")
	var mat := _mon_cadeira.material_override as StandardMaterial3D
	if mat == null:
		mat = Kit.solido(cinza, 0.0, 0.7, 0.1)
		_mon_cadeira.material_override = mat
	if f < 0.35:
		mat.albedo_color = cinza.lerp(rosa, f / 0.35 * 0.55)
		_mon_rotulo.text = Idioma.t("Pintar")
	elif f < 0.5:
		_mon_rotulo.text = Idioma.t("Cobriu? Não.")
		_mon_rotulo.modulate = VERMELHO
	elif f < 0.85:
		mat.albedo_color = cinza.lerp(rosa, 0.55 + (f - 0.5) / 0.35 * 0.45)
		_mon_rotulo.text = Idioma.t("Pintar de novo")
		_mon_rotulo.modulate = AMARELO
	else:
		mat.albedo_color = rosa
		_mon_rotulo.text = Idioma.t("Cobriu? Sim.")
		_mon_rotulo.modulate = VERDE


## Primeiro, os dois correm para a mesma bola. Depois, cada um cuida do seu lado.
func _animar_tenis(t: float) -> void:
	var f := fposmod(t / 10.0, 1.0)
	var alvo := Vector3(-8, 2.4, -12)
	if f < 0.45:
		var k := smoothstep(0.0, 0.4, f)
		_tenista[0].position = Vector3(-22, 2.4, -14).lerp(alvo + Vector3(-1.2, 0, 0), k)
		_tenista[1].position = Vector3(6, 2.4, -14).lerp(alvo + Vector3(1.2, 0, 0), k)
		_bola.position = Vector3(-8, 8.0 - k * 3.0, -12)
		_tenis_rotulo.text = Idioma.t("Bum!") if f > 0.38 else ""
		_tenis_rotulo.modulate = VERMELHO
	else:
		var k := smoothstep(0.45, 0.75, f)
		_tenista[0].position = (alvo + Vector3(-1.2, 0, 0)).lerp(Vector3(-8, 2.4, -14), k)
		_tenista[1].position = (alvo + Vector3(1.2, 0, 0)).lerp(Vector3(10, 2.4, -10), k)
		_bola.position = Vector3(-8, 5.0 + sin(k * PI) * 2.0, -12)
		_tenis_rotulo.text = Idioma.t("Minha!") if f > 0.5 else ""
		_tenis_rotulo.modulate = VERDE

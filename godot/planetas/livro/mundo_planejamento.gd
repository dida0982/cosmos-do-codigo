class_name MundoPlanejamento
extends MundoEstacoes
## Planeta do livro, portal 10: você é um plano, que começa vazio e termina levando o mundo ao objetivo.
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
const BORRACHA := Color("#2a2a2a")

const E_PERGUNTA := 0
const E_ESTADO := 1
const E_ESQUEMA := 2
const E_PNEU := 3
const E_CARGA := 4
const E_FRENTE := 5
const E_TRAS := 6
const E_HEURISTICA := 7
const E_EXCLUSOES := 8
const E_BOLO := 9
const E_GRAPHPLAN := 10
const E_SUSSMAN := 11
const E_OUTROS := 12
const E_ORDEM := 13
const E_HOJE := 14
const E_FIM := 15

## As ações do pneu, já instanciadas: precondições positivas, negativas, o que acrescenta e o que apaga.
const ACOES_PNEU: Array[Dictionary] = [
	{"nome": "Remover(Furado, Eixo)", "pos": ["Furado:Eixo"], "neg": [], "add": ["Furado:Chão"], "del": ["Furado:Eixo"]},
	{"nome": "Remover(Bom, PortaMalas)", "pos": ["Bom:PortaMalas"], "neg": [], "add": ["Bom:Chão"], "del": ["Bom:PortaMalas"]},
	{"nome": "Colocar(Bom, Eixo)", "pos": ["Bom:Chão"], "neg": ["Furado:Eixo"], "add": ["Bom:Eixo"], "del": ["Bom:Chão"]},
	{"nome": "DeixarANoiteToda", "pos": [], "neg": [], "add": [], "del": ["Bom:Chão", "Bom:Eixo", "Bom:PortaMalas", "Furado:Chão", "Furado:Eixo", "Furado:PortaMalas"]},
]
const PNEU_INICIO: Array[String] = ["Furado:Eixo", "Bom:PortaMalas"]
const PNEU_OBJETIVO := "Bom:Eixo"
const MAX_PASSOS := 5
const BLOCOS: Array[String] = ["A", "B", "C"]
const COLUNAS_X: Array[float] = [-26.0, -16.0, -6.0]
const LADO := 4.6


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var plano := Node3D.new()
		for i in 3:
			plano.add_child(Kit.caixa(0.8, 1.6, 0.2, Kit.luz(MundoPlanejamento.AMARELO, 1.4), Vector3(-1.2 + i * 1.2, 0, 0)))
		plano.add_child(Kit.caixa(3.4, 0.12, 0.12, Kit.luz(Color.WHITE, 1.2), Vector3(0, -1.0, 0)))
		formas["plano"] = plano
		var acao := Node3D.new()
		acao.add_child(Kit.caixa(2.6, 1.6, 0.3, Kit.luz(MundoPlanejamento.AZUL, 1.5)))
		var seta := Kit.rotulo("→", 1.2, Color("#1a1d29"))
		seta.position = Vector3(0, 0, 0.3)
		acao.add_child(seta)
		formas["acao"] = acao
		var bloco := Node3D.new()
		bloco.add_child(Kit.caixa(1.8, 1.8, 1.8, Kit.luz(MundoPlanejamento.LARANJA, 1.3)))
		formas["bloco"] = bloco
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
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Pneu.
var pn_sel := 0
var pn_plano: Array[int] = []
var pn_estado: Array[String] = PNEU_INICIO.duplicate()
var pn_aviso := ""
var pn_marcas: Array[String] = []
var _placa_acoes: Placa
var _placa_plano: Placa
var _placa_fatos: Placa
var _pneu_furado: Node3D
var _pneu_bom: Node3D
var _pneu_alvo := {}

# Sussman.
var ss_sobre := {"A": "Mesa", "B": "Mesa", "C": "A"}
var ss_coluna := {"A": 0, "B": 1, "C": 0}
var ss_sel := 0
var ss_segurando := ""
var ss_movimentos := 0
var ss_longas := 0
var ss_aviso := ""
var _ss_nos := {}
var _garra: Node3D
var _placa_ss: Placa

# Animações.
var _aviao_esquema: Node3D
var _bolo_s2: Array[Node3D] = []
var _bolo_previu := false
var _rover: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 16:
		vias.append({"p": Vector3(-495 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 44, 44, 44, 44, 44, 46, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_estado()
	_criar_esquema()
	_criar_pneu()
	_criar_carga()
	_criar_frente()
	_criar_tras()
	_criar_heuristica()
	_criar_exclusoes()
	_criar_bolo()
	_criar_graphplan()
	_criar_sussman()
	_criar_outros()
	_criar_ordem()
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


## Uma seta: haste e duas pontas, no plano da tela.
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
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": CLARO}, {"t": texto, "tam": 50, "forte": true, "cor": cor}], largura, pos, {"altura": 240, "centro": true})


func _pneu(cor_marca: Color) -> Node3D:
	var g := Node3D.new()
	var roda := Kit.cilindro(1.9, 1.9, 1.2, Kit.solido(BORRACHA, 0, 0.9, 0), Vector3.ZERO, 20)
	roda.rotation.x = PI / 2.0
	g.add_child(roda)
	var aro := Kit.cilindro(0.9, 0.9, 1.3, Kit.solido(cor_marca, 0.6, 0.4, 0.4), Vector3.ZERO, 14)
	aro.rotation.x = PI / 2.0
	g.add_child(aro)
	return g


# --- Pergunta e estado ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Um plano antes de agir", 24.0, Vector3(0, 31, -10))
	for i in 5:
		var p := Vector3(-28 + i * 10.0, 15, -8)
		_objeto(Kit.caixa(7, 9, 0.3, Kit.solido(ESCURO, 0.2, 0.6, 0.1), p))
		_texto("?", 3.0, CLARO, p + Vector3(0, 0, 0.5))
		if i < 4:
			_seta(p + Vector3(3.8, 0, 0), p + Vector3(6.2, 0, 0), CLARO, 0.12)
	_placa([{"t": "Objetivo", "tam": 50, "cor": CLARO}, {"t": "o mundo como queremos", "tam": 44, "forte": true, "cor": VERDE}], 14.0, Vector3(30, 15, -6), {"altura": 220, "centro": true, "borda": VERDE})
	_titulo("Primeiro planejar. Depois agir.", 22.0, Vector3(0, 5, -7), AMARELO)


func _criar_estado() -> void:
	_abrir(E_ESTADO)
	_titulo("O mundo em fatos", 20.0, Vector3(0, 31, -10))
	_carta("Fato", "Em(Furado, Eixo)", Vector3(-22, 21, -6), VERDE)
	_carta("Fato", "Em(Bom, PortaMalas)", Vector3(-22, 12, -6), VERDE)
	var falso := _placa([{"t": "Não está na lista", "tam": 46, "forte": true, "cor": CLARO}, {"t": "Em(Bom, Eixo)", "tam": 50, "forte": true, "cor": ESCURO * 2.0}, {"t": "Então é falso", "tam": 44, "cor": VERMELHO}], 20.0, Vector3(4, 16, -6), {"altura": 280, "centro": true, "borda": VERMELHO})
	_revelavel(falso, E_ESTADO, 3.0)
	_placa([{"t": "Como no Prolog", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "portal 9", "tam": 40, "cor": CLARO}], 13.0, Vector3(29, 16, -6), {"altura": 200, "centro": true, "borda": AMARELO})


# --- Esquema de ação ---

func _criar_esquema() -> void:
	_abrir(E_ESQUEMA)
	_titulo("Precondição e efeito", 22.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Voar(p, de, para)", "tam": 60, "forte": true, "cor": AZUL},
		{"t": "Precondição: Em(p, de), Avião(p)", "tam": 42, "cor": AMARELO},
		{"t": "Apaga: Em(p, de)", "tam": 44, "forte": true, "cor": VERMELHO},
		{"t": "Acrescenta: Em(p, para)", "tam": 44, "forte": true, "cor": VERDE},
		{"t": "O resto fica igual, sem ser dito", "tam": 38, "cor": CLARO},
	], 30.0, Vector3(-16, 15, -6), {"altura": 420, "centro": true, "borda": AZUL})
	for i in 2:
		var p := Vector3(14 + i * 18.0, 5, -9)
		_objeto(Kit.cilindro(4.0, 4.0, 0.6, Kit.solido(ESCURO, 0.1, 0.8, 0.1), p, 20))
		_texto(["SFO", "JFK"][i], 1.8, Color.WHITE, p + Vector3(0, 2.5, 3))
	_aviao_esquema = _aviao(AZUL)
	_objeto(_aviao_esquema)


func _aviao(cor: Color) -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.caixa(4.0, 0.9, 0.9, Kit.solido(Color("#e6e9f2"), 0.1, 0.4, 0.4)))
	g.add_child(Kit.caixa(1.2, 0.2, 4.6, Kit.solido(cor, 0.3, 0.5, 0.3)))
	g.add_child(Kit.caixa(0.6, 1.2, 0.2, Kit.solido(cor, 0.3, 0.5, 0.3), Vector3(-1.8, 0.7, 0)))
	return g


# --- Pneu ---

func _criar_pneu() -> void:
	_abrir(E_PNEU)
	_titulo("Trocar o pneu", 16.0, Vector3(0, 31.5, -10))
	# O carro, de lado: o eixo fica na roda da frente, o porta-malas atrás.
	_objeto(Kit.caixa(18, 4.0, 3.0, Kit.solido(Color("#596a8a"), 0.2, 0.5, 0.3), Vector3(-25, 6.5, -10)))
	_objeto(Kit.caixa(9, 3.0, 2.8, Kit.solido(Color("#6f80a3"), 0.2, 0.5, 0.3), Vector3(-26, 10, -10)))
	var traseira := Kit.cilindro(1.9, 1.9, 1.2, Kit.solido(BORRACHA, 0, 0.9, 0), Vector3(-31, 4.2, -8.5), 20)
	traseira.rotation.x = PI / 2.0
	_objeto(traseira)
	_objeto(Kit.cilindro(0.35, 0.35, 1.6, Kit.solido(CLARO), Vector3(-19, 4.2, -8.6), 8)).rotation.x = PI / 2.0
	_texto("eixo", 1.2, CLARO, Vector3(-19, 1.4, -7))
	_texto("porta-malas", 1.2, CLARO, Vector3(-32, 13, -7))
	_texto("chão", 1.2, CLARO, Vector3(-9, 1.0, -7))
	_pneu_furado = _pneu(VERMELHO)
	_pneu_bom = _pneu(VERDE)
	_objeto(_pneu_furado)
	_objeto(_pneu_bom)
	_pneu_alvo = {
		"Furado:Eixo": Vector3(-19, 4.2, -8.0), "Bom:PortaMalas": Vector3(-32, 9.5, -8.0),
		"Furado:Chão": Vector3(-12, 2.2, -6.5), "Bom:Chão": Vector3(-7, 2.2, -6.5), "Bom:Eixo": Vector3(-19, 4.2, -8.0),
	}
	_placa_fatos = _placa([""], 22.0, Vector3(-22, 19.5, -6), {"altura": 330, "centro": true, "borda": VERDE})
	_placa_acoes = _placa([""], 25.0, Vector3(18, 20.5, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_placa_plano = _placa([""], 25.0, Vector3(18, 8.5, -6), {"altura": 400, "centro": true, "borda": AZUL})
	_atualizar_pneu()
	_posicionar_pneus(true)


func _tem(estado: Array[String], fato: String) -> bool:
	return estado.has(fato)


## Executa o plano a partir do início. Devolve o índice do passo que falhou (ou -1) e o motivo.
func executar_pneu(plano: Array) -> Dictionary:
	var s: Array[String] = PNEU_INICIO.duplicate()
	for i in plano.size():
		var a: Dictionary = ACOES_PNEU[plano[i]]
		for f in a["pos"]:
			if not s.has(f):
				return {"falhou": i, "estado": s, "motivo": _falta(f)}
		for f in a["neg"]:
			if s.has(f):
				return {"falhou": i, "estado": s, "motivo": "o eixo precisa estar vazio, e o pneu furado ainda está nele"}
		for f in a["del"]:
			s.erase(f)
		for f in a["add"]:
			if not s.has(f):
				s.append(f)
	return {"falhou": -1, "estado": s, "motivo": ""}


func _falta(fato: String) -> String:
	match fato:
		"Furado:Eixo":
			return "o pneu furado precisa estar no eixo"
		"Bom:PortaMalas":
			return "o pneu bom precisa estar no porta-malas"
		"Bom:Chão":
			return "o pneu bom precisa estar no chão"
	return fato


func _fato_legivel(f: String) -> String:
	var p := f.split(":")
	return "Em(%s, %s)" % [p[0], p[1]]


func _atualizar_pneu() -> void:
	var fatos: Array = [{"t": "Fatos agora", "tam": 46, "forte": true, "cor": VERDE}]
	if pn_estado.is_empty():
		fatos.append({"t": "nenhum pneu: sumiram", "tam": 42, "cor": VERMELHO})
	for f in pn_estado:
		fatos.append({"t": _fato_legivel(f), "tam": 42, "cor": AMARELO if f == PNEU_OBJETIVO else Color.WHITE})
	_placa_fatos.escrever(fatos)
	var acoes: Array = [{"t": "Ações", "tam": 46, "forte": true, "cor": AMARELO}]
	for k in ACOES_PNEU.size():
		acoes.append({"t": ("▶ " if k == pn_sel else "") + ACOES_PNEU[k]["nome"], "tam": 40, "forte": k == pn_sel, "cor": AMARELO if k == pn_sel else Color.WHITE})
	_placa_acoes.escrever(acoes)
	var plano: Array = [{"t": "Seu plano", "tam": 46, "forte": true, "cor": AZUL}]
	if pn_plano.is_empty():
		plano.append({"t": "vazio", "tam": 40, "cor": CLARO})
	for i in pn_plano.size():
		var marca: String = pn_marcas[i] if i < pn_marcas.size() else ""
		var cor := Color.WHITE
		if marca == "✓":
			cor = VERDE
		elif marca == "✗":
			cor = VERMELHO
		plano.append({"t": "%d. %s %s" % [i + 1, ACOES_PNEU[pn_plano[i]]["nome"], marca], "tam": 40, "cor": cor})
	_placa_plano.escrever(plano)


func _posicionar_pneus(imediato := false) -> void:
	for par in [["Furado", _pneu_furado], ["Bom", _pneu_bom]]:
		var no: Node3D = par[1]
		var achou := false
		for f in pn_estado:
			if f.begins_with(par[0] + ":"):
				no.set_meta("alvo", _pneu_alvo[f])
				achou = true
		no.visible = achou or no.visible
		if not achou:
			no.set_meta("alvo", null)
		if imediato and achou:
			no.position = no.get_meta("alvo")


func _tecla_pneu(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			pn_sel = posmod(pn_sel - 1, ACOES_PNEU.size())
		KEY_RIGHT, KEY_D:
			pn_sel = posmod(pn_sel + 1, ACOES_PNEU.size())
		KEY_ENTER, KEY_KP_ENTER:
			if pn_plano.size() >= MAX_PASSOS:
				pn_aviso = "O plano já tem %d passos. Tire um com Backspace." % MAX_PASSOS
			else:
				pn_plano.append(pn_sel)
				pn_aviso = ""
				_voltar_ao_inicio()
		KEY_BACKSPACE:
			if not pn_plano.is_empty():
				pn_plano.pop_back()
			pn_aviso = ""
			_voltar_ao_inicio()
		KEY_UP, KEY_W:
			if pn_plano.is_empty():
				pn_aviso = "O plano está vazio. Escolha uma ação e aperte Enter."
			else:
				return _executar_plano()
		_:
			return false
	_atualizar_pneu()
	return false


func _voltar_ao_inicio() -> void:
	pn_marcas.clear()
	pn_estado = PNEU_INICIO.duplicate()
	_posicionar_pneus()


func _executar_plano() -> bool:
	var r := executar_pneu(pn_plano)
	pn_estado = r["estado"]
	pn_marcas.clear()
	var falhou: int = r["falhou"]
	for i in pn_plano.size():
		pn_marcas.append("✓" if falhou < 0 or i < falhou else ("✗" if i == falhou else ""))
	_posicionar_pneus()
	_atualizar_pneu()
	if falhou >= 0:
		pn_aviso = "O passo %d parou: %s. Backspace tira passos." % [falhou + 1, r["motivo"]]
		efeito.emit("erro")
		return false
	if pn_estado.has(PNEU_OBJETIVO):
		pn_aviso = ""
		efeito.emit("acerto")
		return true
	efeito.emit("erro")
	if pn_plano.has(3):
		pn_aviso = "Deixar o carro a noite toda fez os pneus sumirem. Tire essa ação."
	else:
		pn_aviso = "O plano rodou inteiro, mas o pneu bom não chegou ao eixo. Falta algum passo."
	return false


func _texto_pneu() -> String:
	var fim := pn_aviso if pn_aviso != "" else "← e →: ação. Enter: pôr no plano. Backspace: tirar. ↑: executar."
	return "Objetivo: Em(Bom, Eixo). Plano com %d passo%s.\n%s" % [pn_plano.size(), "" if pn_plano.size() == 1 else "s", fim]


# --- Carga aérea ---

func _criar_carga() -> void:
	_abrir(E_CARGA)
	_titulo("Carga aérea", 16.0, Vector3(0, 31, -10))
	for i in 2:
		var p := Vector3(-28 + i * 26.0, 4, -9)
		_objeto(Kit.cilindro(6.0, 6.0, 0.6, Kit.solido(ESCURO, 0.1, 0.8, 0.1), p, 20))
		_texto(["SFO", "JFK"][i], 1.8, Color.WHITE, p + Vector3(0, 1.8, 6.5))
		var aviao := _aviao([AZUL, LARANJA][i])
		aviao.position = p + Vector3(-1, 1.6, 0)
		_objeto(aviao)
		_objeto(Kit.caixa(1.6, 1.6, 1.6, Kit.solido(AMARELO, 0.2, 0.6, 0.2), p + Vector3(3.5, 1.3, 2)))
		_texto(["C1", "C2"][i], 1.2, Color.WHITE, p + Vector3(3.5, 3.3, 2.5))
	_placa([
		{"t": "Um plano", "tam": 48, "forte": true, "cor": AMARELO},
		{"t": "Carregar(C1, P1, SFO)", "tam": 36}, {"t": "Voar(P1, SFO, JFK)", "tam": 36}, {"t": "Descarregar(C1, P1, JFK)", "tam": 36},
		{"t": "Carregar(C2, P2, JFK)", "tam": 36}, {"t": "Voar(P2, JFK, SFO)", "tam": 36}, {"t": "Descarregar(C2, P2, SFO)", "tam": 36},
	], 20.0, Vector3(-15, 19, -6), {"altura": 470, "centro": true, "borda": AMARELO})
	_placa([{"t": "Dentro do avião", "tam": 46, "forte": true, "cor": LARANJA}, {"t": "a carga não está Em lugar nenhum", "tam": 40}, {"t": "e viaja junto", "tam": 40}], 20.0, Vector3(25, 18, -6), {"altura": 280, "centro": true, "borda": LARANJA})


# --- Para a frente ---

func _criar_frente() -> void:
	_abrir(E_FRENTE)
	_titulo("Para a frente: ações demais", 26.0, Vector3(0, 31, -10))
	var raiz := Vector3(-30, 13, -8)
	_objeto(Kit.esfera(1.4, Kit.luz(AMARELO, 1.5), raiz, 12))
	_texto("início", 1.3, Color.WHITE, raiz + Vector3(0, 2.4, 0.5))
	for i in 40:
		var y := 3.0 + i * 0.52
		var fim := Vector3(-6, y, -8)
		_objeto(_cilindro_entre(raiz, fim, 0.05, Kit.luz(CLARO * 0.8, 1.0)))
		_objeto(Kit.esfera(0.25, Kit.luz(CLARO, 1.0), fim, 6))
	_texto("...", 2.0, CLARO, Vector3(-4, 1.5, -7))
	_placa([{"t": "Comprar(isbn)", "tam": 52, "forte": true, "cor": AZUL}, {"t": "10.000.000.000", "tam": 60, "forte": true, "cor": LARANJA}, {"t": "ações possíveis", "tam": 42}], 22.0, Vector3(20, 15, -6), {"altura": 300, "centro": true, "borda": LARANJA})


# --- Para trás ---

func _criar_tras() -> void:
	_abrir(E_TRAS)
	_titulo("Para trás: só o que importa", 26.0, Vector3(0, 31, -10))
	var passos := [
		["Objetivo", "Possui(0136042597)", VERDE],
		["Ação relevante", "Comprar(i) → Possui(i)", AZUL],
		["Encaixe", "{i/0136042597}", AMARELO],
		["Precisa antes", "ISBN(0136042597): já vale", VERDE],
	]
	for i in passos.size():
		var c := _carta(passos[i][0], passos[i][1], Vector3(-30 + i * 20.0, 22 - i * 4.5, -6), passos[i][2], 19.0)
		_revelavel(c, E_TRAS, 1.0 + i * 2.5)
		if i > 0:
			var s := _seta(Vector3(-30 + (i - 1) * 20.0 + 9.8, 20 - (i - 1) * 4.5, -6.5), Vector3(-30 + i * 20.0 - 9.8, 20 - i * 4.5, -6.5), CLARO, 0.12)
			_revelavel(s, E_TRAS, 1.0 + i * 2.5)
	_titulo("Hoje, a maioria busca para a frente, com boas pistas.", 34.0, Vector3(0, 5, -7), CLARO)


# --- Heurística: o quebra-cabeça do portal 3 ---

func _criar_heuristica() -> void:
	_abrir(E_HEURISTICA)
	_titulo("Pistas de graça", 18.0, Vector3(0, 31, -10))
	# As mesmas peças do portal 3, em um estado com solução.
	var pecas := [8, 1, 3, 4, 0, 2, 7, 6, 5]
	for casa in 9:
		if pecas[casa] == 0:
			continue
		var g := Node3D.new()
		g.add_child(Kit.caixa(7, 7, 1.4, Kit.solido(Color("#b18d5f"), 0.12, 0.6, 0.1)))
		var r := Kit.rotulo(str(pecas[casa]), 2.8, Color.WHITE)
		r.position = Vector3(0, 0, 1.4)
		g.add_child(r)
		g.position = Vector3(-24 + (casa % 3) * 7.4, 22 - int(casa / 3.0) * 7.4, -10)
		_objeto(g)
	_placa([{"t": "Sem \"vizinha\" e sem \"vazia\"", "tam": 44, "forte": true, "cor": AMARELO}, {"t": "Peças fora do lugar: 5", "tam": 50, "forte": true}], 26.0, Vector3(20, 20, -6), {"altura": 230, "centro": true, "borda": AMARELO})
	_placa([{"t": "Sem \"vazia\"", "tam": 44, "forte": true, "cor": VERDE}, {"t": "Soma das distâncias: 10", "tam": 50, "forte": true}], 26.0, Vector3(20, 10, -6), {"altura": 230, "centro": true, "borda": VERDE})
	_titulo("Lembra das peças do portal 3?", 20.0, Vector3(-16, 3.5, -7), CLARO)


# --- Sem apagar ---

func _criar_exclusoes() -> void:
	_abrir(E_EXCLUSOES)
	_titulo("Sem apagar nada", 18.0, Vector3(0, 31, -10))
	for i in 12:
		var h := 14.0 - i * 1.1
		var cor := VERDE if i == 11 else AZUL.lerp(VERDE, i / 11.0)
		_objeto(Kit.caixa(2.6, h, 2.6, Kit.solido(cor, 0.3, 0.6, 0.2), Vector3(-30 + i * 3.0, 2 + h / 2.0, -9)))
	var bola := Kit.esfera(1.0, Kit.luz(AMARELO, 1.6), Vector3(-30, 17.5, -8), 12)
	_objeto(bola)
	_titulo("objetivo", 6.0, Vector3(3, 4.5, -7), VERDE)
	_placa([{"t": "Sem picos falsos", "tam": 50, "forte": true, "cor": VERDE}, {"t": "Nada desfaz o progresso", "tam": 42}, {"t": "FF venceu a competição de 2000", "tam": 40, "cor": CLARO}], 22.0, Vector3(25, 16, -6), {"altura": 300, "centro": true, "borda": VERDE})


# --- Bolo: grafo de planejamento ---

func _criar_bolo() -> void:
	_abrir(E_BOLO)
	_titulo("Ter o bolo e comer o bolo", 24.0, Vector3(0, 31, -10))
	var colunas := [
		{"x": -32.0, "nome": "S0", "itens": [["Ter", VERDE], ["não Comido", CLARO]]},
		{"x": -20.0, "nome": "A0", "itens": [["Comer", AZUL]]},
		{"x": -8.0, "nome": "S1", "itens": [["Ter", VERDE], ["não Ter", CLARO], ["Comido", VERDE], ["não Comido", CLARO]]},
		{"x": 4.0, "nome": "A1", "itens": [["Comer", AZUL], ["Assar", AZUL]]},
		{"x": 16.0, "nome": "S2", "itens": [["Ter", VERDE], ["não Ter", CLARO], ["Comido", VERDE], ["não Comido", CLARO]]},
	]
	for k in colunas.size():
		var c: Dictionary = colunas[k]
		var nos: Array[Node3D] = []
		var titulo := _texto(c["nome"], 1.8, AMARELO, Vector3(c["x"], 23.5, -7))
		nos.append(titulo)
		for j in c["itens"].size():
			var y: float = 19.0 - j * 4.4
			var item: Array = c["itens"][j]
			var acao: bool = c["nome"].begins_with("A")
			var forma: MeshInstance3D = Kit.caixa(8.5, 2.6, 0.4, Kit.solido(item[1] * 0.45, 0.2, 0.6, 0.1), Vector3(c["x"], y, -8)) if acao else Kit.caixa(8.5, 2.6, 0.4, Kit.solido(ESCURO, 0.2, 0.6, 0.1), Vector3(c["x"], y, -8))
			_objeto(forma)
			nos.append(forma)
			nos.append(_texto(item[0], 1.3, item[1] if not acao else Color.WHITE, Vector3(c["x"], y, -7.5)))
		if k == 4:
			for n in nos:
				_bolo_s2.append(n)
	# Mutex em S1: Ter e Comido não podem vir juntos.
	var mutex := _cilindro_entre(Vector3(-3.6, 19, -7.3), Vector3(-3.6, 10.2, -7.3), 0.2, Kit.luz(VERMELHO, 1.4))
	_objeto(mutex)
	_texto("mutex", 1.2, VERMELHO, Vector3(-1.6, 14.6, -7))
	var livre := _texto("sem mutex", 1.2, VERDE, Vector3(23.5, 14.6, -7))
	_bolo_s2.append(livre)
	_placa([{"t": "Assar exige", "tam": 72, "cor": CLARO}, {"t": "não Ter o bolo", "tam": 78, "forte": true, "cor": AZUL}], 13.0, Vector3(33, 18, -6), {"altura": 260, "centro": true, "borda": AZUL})


# --- Graphplan ---

func _criar_graphplan() -> void:
	_abrir(E_GRAPHPLAN)
	_titulo("Graphplan", 14.0, Vector3(0, 31, -10))
	var niveis := [
		{"x": -30.0, "itens": ["Furado no eixo", "Bom no porta-malas"]},
		{"x": -16.0, "itens": ["Remover furado", "Remover bom", "Noite toda"]},
		{"x": -2.0, "itens": ["Furado no chão", "Bom no chão", "Eixo vazio"]},
		{"x": 12.0, "itens": ["Colocar bom"]},
		{"x": 26.0, "itens": ["Bom no eixo"]},
	]
	var escolhidos := ["Remover furado", "Remover bom", "Bom no chão", "Eixo vazio", "Colocar bom", "Bom no eixo", "Furado no eixo", "Bom no porta-malas"]
	for k in niveis.size():
		var n: Dictionary = niveis[k]
		_texto(["S0", "A0", "S1", "A1", "S2"][k], 1.8, AMARELO, Vector3(n["x"], 24, -7))
		for j in n["itens"].size():
			var nome: String = n["itens"][j]
			var y: float = 19.0 - j * 5.0
			var bom := escolhidos.has(nome)
			var placa := _placa([{"t": nome, "tam": 84, "forte": true, "cor": VERDE if bom else CLARO}], 13.0, Vector3(n["x"], y, -6), {"altura": 170, "centro": true, "borda": VERDE if bom else ESCURO})
			if k > 0:
				_revelavel(placa, E_GRAPHPLAN, k * 1.6)
	_titulo("Em verde, o plano que ele extrai.", 22.0, Vector3(0, 4, -7), VERDE)


# --- Sussman ---

func _criar_sussman() -> void:
	_abrir(E_SUSSMAN)
	_titulo("A anomalia de Sussman", 22.0, Vector3(0, 31.5, -10))
	_objeto(Kit.caixa(30, 1.0, 8, Kit.solido(Color("#6b4f33"), 0.1, 0.8, 0), Vector3(-16, 2.2, -9)))
	_texto("mesa", 1.3, CLARO, Vector3(-16, 1.0, -4.5))
	var cores := {"A": AZUL, "B": VERDE, "C": LARANJA}
	for b in BLOCOS:
		var g := Node3D.new()
		g.add_child(Kit.caixa(LADO, LADO, LADO, Kit.solido(cores[b], 0.3, 0.5, 0.2)))
		var r := Kit.rotulo(b, 2.6, Color.WHITE)
		r.position = Vector3(0, 0, LADO / 2.0 + 0.1)
		g.add_child(r)
		_objeto(g)
		_ss_nos[b] = g
	_garra = Node3D.new()
	_garra.add_child(Kit.cilindro(0.25, 0.25, 4.0, Kit.solido(CLARO, 0.6, 0.3, 0.6), Vector3(0, 2, 0), 8))
	_garra.add_child(Kit.caixa(5.4, 0.4, 0.8, Kit.solido(CLARO, 0.6, 0.3, 0.6)))
	_garra.add_child(Kit.caixa(0.4, 1.4, 0.8, Kit.solido(CLARO, 0.6, 0.3, 0.6), Vector3(-2.5, -0.7, 0)))
	_garra.add_child(Kit.caixa(0.4, 1.4, 0.8, Kit.solido(CLARO, 0.6, 0.3, 0.6), Vector3(2.5, -0.7, 0)))
	_objeto(_garra)
	_objeto(Kit.caixa(36, 0.5, 0.5, Kit.solido(ESCURO, 0.4, 0.5, 0.5), Vector3(-16, 24, -9)))
	_placa([{"t": "Objetivo", "tam": 70, "forte": true, "cor": VERDE}, {"t": "A sobre B", "tam": 74, "forte": true}, {"t": "B sobre C", "tam": 74, "forte": true}], 15.0, Vector3(28, 19, -6), {"altura": 360, "centro": true, "borda": VERDE})
	_placa_ss = _placa([""], 18.0, Vector3(28, 8, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_atualizar_sussman()
	_posicionar_blocos(true)


func _livre(b: String) -> bool:
	for x in BLOCOS:
		if ss_sobre[x] == b and x != ss_segurando:
			return false
	return true


func _altura(b: String) -> int:
	var n := 0
	var x: String = ss_sobre[b]
	while x != "Mesa":
		n += 1
		x = ss_sobre[x]
	return n


func _coluna_de(b: String) -> int:
	var x := b
	while ss_sobre[x] != "Mesa":
		x = ss_sobre[x]
	return ss_coluna[x]


func _alvo_bloco(b: String) -> Vector3:
	return Vector3(COLUNAS_X[_coluna_de(b)], 2.7 + LADO / 2.0 + _altura(b) * LADO, -9)


## As opções do cursor: blocos para pegar, ou destinos para soltar.
func opcoes_sussman() -> Array[String]:
	var r: Array[String] = []
	if ss_segurando == "":
		r.assign(BLOCOS)
	else:
		r.append("Mesa")
		for b in BLOCOS:
			if b != ss_segurando:
				r.append(b)
	return r


func _atualizar_sussman() -> void:
	var ops := opcoes_sussman()
	ss_sel = clampi(ss_sel, 0, ops.size() - 1)
	var linhas: Array = [{"t": "Movimentos: %d" % ss_movimentos, "tam": 64, "forte": true, "cor": AMARELO}]
	if ss_segurando == "":
		linhas.append({"t": "Pegar: " + ops[ss_sel], "tam": 60, "forte": true})
	else:
		linhas.append({"t": "%s sobre: %s" % [ss_segurando, ops[ss_sel]], "tam": 60, "forte": true, "cor": VERDE})
	_placa_ss.escrever(linhas)


func _posicionar_blocos(imediato := false) -> void:
	for b in BLOCOS:
		var alvo: Vector3
		if b == ss_segurando:
			alvo = Vector3(_x_cursor(), 18.5, -9)
		else:
			alvo = _alvo_bloco(b)
		_ss_nos[b].set_meta("alvo", alvo)
		if imediato:
			_ss_nos[b].position = alvo


func _x_cursor() -> float:
	var ops := opcoes_sussman()
	var o: String = ops[clampi(ss_sel, 0, ops.size() - 1)]
	if o == "Mesa":
		return COLUNAS_X[_coluna_vazia()]
	return COLUNAS_X[_coluna_de(o)]


func _coluna_vazia() -> int:
	for c in 3:
		var ocupada := false
		for b in BLOCOS:
			if b != ss_segurando and ss_sobre[b] == "Mesa" and ss_coluna[b] == c:
				ocupada = true
		if not ocupada:
			return c
	return 0


func objetivo_sussman() -> bool:
	return ss_sobre["A"] == "B" and ss_sobre["B"] == "C"


func _recomecar_sussman() -> void:
	ss_sobre = {"A": "Mesa", "B": "Mesa", "C": "A"}
	ss_coluna = {"A": 0, "B": 1, "C": 0}
	ss_segurando = ""
	ss_movimentos = 0
	ss_sel = 0


func _tecla_sussman(tecla: Key) -> bool:
	var ops := opcoes_sussman()
	match tecla:
		KEY_LEFT, KEY_A:
			ss_sel = posmod(ss_sel - 1, ops.size())
		KEY_RIGHT, KEY_D:
			ss_sel = posmod(ss_sel + 1, ops.size())
		KEY_R:
			_recomecar_sussman()
			ss_aviso = "Recomeçou: C está sobre A."
		KEY_ENTER, KEY_KP_ENTER:
			var o: String = ops[ss_sel]
			if ss_segurando == "":
				if objetivo_sussman():
					ss_aviso = "A torre já está pronta. Aperte R para tentar de novo."
				elif not _livre(o):
					ss_aviso = "Não dá: há um bloco sobre %s. A precondição Livre(%s) falta." % [o, o]
					efeito.emit("erro")
				else:
					ss_segurando = o
					ss_aviso = ""
					ss_sel = 0
			else:
				var b := ss_segurando
				if o != "Mesa" and not _livre(o):
					ss_aviso = "Não dá: há um bloco sobre %s. A precondição Livre(%s) falta." % [o, o]
					efeito.emit("erro")
				elif ss_sobre[b] == o:
					# Devolver ao mesmo lugar não conta como movimento.
					ss_segurando = ""
					ss_aviso = "%s voltou ao mesmo lugar." % b
				else:
					if o == "Mesa":
						ss_coluna[b] = _coluna_vazia()
					ss_sobre[b] = o
					ss_segurando = ""
					ss_movimentos += 1
					ss_aviso = ""
					ss_sel = 0
					if objetivo_sussman():
						if ss_movimentos <= 3:
							_posicionar_blocos()
							_atualizar_sussman()
							efeito.emit("acerto")
							return true
						ss_longas += 1
						efeito.emit("erro")
						ss_aviso = "Torre pronta em %d movimentos. Dá para fazer em 3. Aperte R." % ss_movimentos
						if ss_longas == 1:
							ss_aviso += " Dica: uma torre se monta de baixo para cima."
						elif ss_longas >= 2:
							ss_aviso += " Dica: tire C de A e ponha B sobre C."
		_:
			return false
	_posicionar_blocos()
	_atualizar_sussman()
	return false


func _texto_sussman() -> String:
	var fim := ss_aviso if ss_aviso != "" else "← e →: escolher. Enter: pegar ou soltar. R: recomeçar."
	return "Torre A sobre B sobre C. Movimentos: %d.\n%s" % [ss_movimentos, fim]


# --- Outros caminhos ---

func _criar_outros() -> void:
	_abrir(E_OUTROS)
	_titulo("Outros caminhos", 18.0, Vector3(0, 31, -10))
	_placa([{"t": "Satisfatibilidade", "tam": 50, "forte": true, "cor": VIOLETA}, {"t": "SATPLAN, do portal 7", "tam": 42}], 22.0, Vector3(-25, 18, -6), {"altura": 230, "centro": true, "borda": VIOLETA})
	_placa([{"t": "Restrições", "tam": 50, "forte": true, "cor": AZUL}, {"t": "como no portal 6", "tam": 42}], 22.0, Vector3(0, 18, -6), {"altura": 230, "centro": true, "borda": AZUL})
	_placa([{"t": "Cálculo de situações", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "cada sequência, uma situação", "tam": 40}], 22.0, Vector3(25, 18, -6), {"altura": 230, "centro": true, "borda": AMARELO})
	_titulo("Cada técnica vence em um tipo de problema.", 30.0, Vector3(0, 7, -7), CLARO)


# --- Ordem parcial ---

func _criar_ordem() -> void:
	_abrir(E_ORDEM)
	_titulo("Ordem parcial", 16.0, Vector3(0, 31, -10))
	_carta("", "Início", Vector3(-32, 15, -6), AMARELO, 10.0)
	_carta("", "Remover furado", Vector3(-16, 21, -6), Color.WHITE, 14.0)
	_carta("", "Remover bom", Vector3(-16, 9, -6), Color.WHITE, 14.0)
	_carta("", "Colocar bom", Vector3(0, 15, -6), VERDE, 13.0)
	_seta(Vector3(-27, 16, -6.5), Vector3(-23.2, 20, -6.5), CLARO)
	_seta(Vector3(-27, 14, -6.5), Vector3(-23.2, 10, -6.5), CLARO)
	_seta(Vector3(-8.8, 20, -6.5), Vector3(-6.7, 16.5, -6.5), CLARO)
	_seta(Vector3(-8.8, 10, -6.5), Vector3(-6.7, 13.5, -6.5), CLARO)
	_texto("qualquer ordem", 1.2, AMARELO, Vector3(-16, 15, -6))
	_placa([{"t": "Deep Space 1, 1999", "tam": 50, "forte": true, "cor": LARANJA}, {"t": "O Remote Agent, da NASA, comandou a sonda por alguns dias", "tam": 38}], 22.0, Vector3(24, 15, -6), {"altura": 300, "centro": true, "borda": LARANJA})


# --- Hoje: o robô em Marte do portal 4 volta ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(30, 0.8, 14, Kit.solido(Color("#8a4a2e"), 0.1, 0.95, 0), Vector3(-24, 1.0, -10)))
	_rover = Node3D.new()
	_rover.add_child(Kit.caixa(4.2, 1.2, 2.6, Kit.solido(Color("#d9d4c7"), 0.1, 0.5, 0.4), Vector3(0, 1.3, 0)))
	_rover.add_child(Kit.cilindro(0.15, 0.15, 2.2, Kit.solido(CLARO), Vector3(1.5, 2.8, 0), 8))
	_rover.add_child(Kit.caixa(0.9, 0.5, 0.5, Kit.luz(AZUL, 1.6), Vector3(1.5, 3.9, 0)))
	for x in [-1.6, 0.0, 1.6]:
		for z in [-1.5, 1.5]:
			var roda := Kit.cilindro(0.55, 0.55, 0.5, Kit.solido(BORRACHA), Vector3(x, 0.55, z), 10)
			roda.rotation.x = PI / 2.0
			_rover.add_child(roda)
	_rover.position = Vector3(-30, 1.4, -10)
	_objeto(_rover)
	_placa([{"t": "Perseverance, desde 2023", "tam": 48, "forte": true, "cor": LARANJA}, {"t": "Um planejador a bordo reorganiza as atividades do dia", "tam": 38}], 24.0, Vector3(-22, 14, -6), {"altura": 280, "centro": true, "borda": LARANJA})
	# Acertos no mundo dos blocos (PlanBench, 2024).
	var barras := [["o1, blocos", 97.8, AZUL], ["nomes trocados", 52.8, LARANJA], ["planos longos", 23.6, VERMELHO], ["Fast Downward", 100.0, VERDE]]
	for i in barras.size():
		var h: float = barras[i][1] * 0.17
		var x := 6.0 + i * 8.5
		_objeto(Kit.caixa(5.0, h, 1.5, Kit.solido(barras[i][2], 0.3, 0.5, 0.2), Vector3(x, 4.0 + h / 2.0, -8)))
		_texto(("%d%%" % int(barras[i][1])) if barras[i][1] == int(barras[i][1]) else ("%s%%" % str(barras[i][1]).replace(".", ",")), 1.4, Color.WHITE, Vector3(x, 5.2 + h, -7))
		_texto(barras[i][0], 1.0, CLARO, Vector3(x, 2.6, -6.5))
	_texto("Acertos no mundo dos blocos, 2024", 1.2, CLARO, Vector3(18.75, 25, -7))


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O plano pronto", 16.0, Vector3(0, 31, -10))
	var nomes := ["Remover furado", "Remover bom", "Colocar bom"]
	for i in 3:
		_carta("Passo %d" % (i + 1), nomes[i], Vector3(-26 + i * 17.0, 20, -6), VERDE, 15.0)
	_texto("✓", 4.0, VERDE, Vector3(26, 20, -6))
	_placa([{"t": "E se as ações tiverem duração, gastarem recursos, ou o mundo não sair como previsto?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(-2, 8, -6), {"altura": 230, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_PNEU:
			return _texto_pneu()
		E_SUSSMAN:
			return _texto_sussman()
	return ""


func tecla_propria(tecla: Key) -> bool:
	return _indice == E_SUSSMAN and tecla == KEY_R


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_PNEU:
			return _tecla_pneu(tecla)
		E_SUSSMAN:
			return _tecla_sussman(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_BOLO:
		_bolo_previu = true


func atualizar(dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	for n in _bolo_s2:
		n.visible = _indice > E_BOLO or _bolo_previu
	if _dica_suja:
		_dica_suja = false
		if jornada.em_desafio():
			jornada._avisar_desafio()
	var k := minf(1.0, dt * 6.0)
	if _indice == E_ESQUEMA:
		var f := fposmod(t * 0.15, 1.0)
		var x := lerpf(14.0, 32.0, smoothstep(0.1, 0.9, f))
		_aviao_esquema.position = Vector3(x, 7.0 + sin(f * PI) * 6.0, -9)
	if _indice == E_PNEU:
		for no in [_pneu_furado, _pneu_bom]:
			var alvo = no.get_meta("alvo") if no.has_meta("alvo") else null
			if alvo == null:
				no.scale = no.scale.lerp(Vector3.ONE * 0.01, k)
				if no.scale.x < 0.05:
					no.visible = false
			else:
				no.visible = true
				no.scale = no.scale.lerp(Vector3.ONE, k)
				no.position = no.position.lerp(alvo, k)
	if _indice == E_SUSSMAN:
		for b in BLOCOS:
			_ss_nos[b].position = _ss_nos[b].position.lerp(_ss_nos[b].get_meta("alvo"), k)
		var gx := _x_cursor()
		var gy := 21.5 if ss_segurando != "" else _alvo_garra_y()
		_garra.position = _garra.position.lerp(Vector3(gx, gy, -9), k)
	if _indice == E_HOJE:
		_rover.position.x = -32.0 + 16.0 * fposmod(t * 0.05, 1.0)


func _alvo_garra_y() -> float:
	var ops := opcoes_sussman()
	var o: String = ops[clampi(ss_sel, 0, ops.size() - 1)]
	if o == "Mesa":
		return 8.0
	var topo := o
	# A garra desce até o topo da pilha do bloco escolhido.
	var subiu := true
	while subiu:
		subiu = false
		for b in BLOCOS:
			if ss_sobre[b] == topo and b != ss_segurando:
				topo = b
				subiu = true
	return _alvo_bloco(topo).y + LADO / 2.0 + 1.6

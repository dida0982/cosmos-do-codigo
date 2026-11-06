class_name MundoAgentesLogicos
extends MundoEstacoes
## Planeta do livro, portal 7: você é uma percepção que vira sentença, mundo possível, cláusula e conclusão.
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

const E_FRASES := 0
const E_CAVERNA := 1
const E_EXPLORAR := 2
const E_DEDUCAO := 3
const E_BASE := 4
const E_MUNDOS := 5
const E_CONSEQUENCIA := 6
const E_CONECTIVOS := 7
const E_SAT := 8
const E_RESOLUCAO := 9
const E_HORN := 10
const E_DPLL := 11
const E_WALKSAT := 12
const E_LIMIAR := 13
const E_TEMPO := 14
const E_HIBRIDO := 15
const E_HOJE := 16
const E_FIM := 17

## A caverna do desafio, própria e conferida nas fontes. As salas vão de [1,1] a [4,4].
const POCOS: Array[Vector2i] = [Vector2i(1, 3), Vector2i(1, 4), Vector2i(2, 4)]
const WUMPUS := Vector2i(2, 2)
const OURO_SALA := Vector2i(3, 3)
const CAV_CASA := 4.6
const CAV_CENTRO := Vector3(-8, 13.5, -8)
## Cartas da resolução: cada carta é uma lista de literais. "-" na frente quer dizer "não".
const CARTAS_INICIO: Array[Array] = [["P11", "P22", "P13"], ["-P11"], ["-P22"], ["-P13"]]
## O mesmo Sudoku do portal 6.
const SUDOKU: Array[Array] = [[2, 0, 0, 3], [0, 3, 0, 0], [0, 0, 3, 0], [0, 2, 0, 1]]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var sentenca := Node3D.new()
		sentenca.add_child(Kit.caixa(2.8, 1.5, 0.3, Kit.luz(MundoAgentesLogicos.AMARELO, 1.5)))
		sentenca.add_child(Kit.caixa(2.0, 0.18, 0.1, Kit.luz(Color.WHITE, 1.3), Vector3(0, 0.25, 0.2)))
		sentenca.add_child(Kit.caixa(1.4, 0.18, 0.1, Kit.luz(Color.WHITE, 1.3), Vector3(-0.3, -0.2, 0.2)))
		formas["sentenca"] = sentenca
		var agente := Node3D.new()
		agente.add_child(Kit.esfera(1.0, Kit.luz(MundoAgentesLogicos.AZUL, 1.7)))
		agente.add_child(Kit.anel(1.6, 0.08, Kit.luz(Color.WHITE, 1.2), Vector3.ZERO, 40))
		formas["agente"] = agente
		var modelo := Node3D.new()
		for i in 4:
			var cor := MundoAgentesLogicos.VERDE if i != 2 else Color("#1a1d29")
			modelo.add_child(Kit.caixa(0.9, 0.9, 0.3, Kit.luz(cor, 1.3), Vector3((i % 2 - 0.5) * 1.0, (0.5 - int(i / 2.0)) * 1.0, 0)))
		formas["modelo"] = modelo
		var clausula := Node3D.new()
		clausula.add_child(Kit.caixa(1.6, 2.2, 0.2, Kit.luz(MundoAgentesLogicos.VIOLETA, 1.5)))
		clausula.add_child(Kit.caixa(1.1, 0.16, 0.1, Kit.luz(Color.WHITE, 1.3), Vector3(0, 0.4, 0.15)))
		clausula.add_child(Kit.caixa(1.1, 0.16, 0.1, Kit.luz(Color.WHITE, 1.3), Vector3(0, -0.1, 0.15)))
		formas["clausula"] = clausula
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
		if atual == "agente":
			f.get_child(1).rotation = Vector3(t * 1.3, t * 0.8, 0)
		else:
			f.rotation.y = sin(t * 0.9) * 0.4


var _indice := 0
var _jornada: Node
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Explorar.
var cav_pos := Vector2i(1, 1)
var visitadas: Array[Vector2i] = [Vector2i(1, 1)]
var percepcoes := {}
var cav_aviso := ""
var _cav_casas := {}
var _cav_marcas := {}
var _cav_agente: Node3D
var _cav_ouro: Node3D

# Mundos possíveis.
var mu_sel := 0
var mu_riscados: Array[bool] = [false, false, false, false, false, false, false, false]
var mu_aviso := ""
var _mu_cartoes: Array[Node3D] = []
var _mu_xis: Array[Node3D] = []
var _mu_seletor: MeshInstance3D

# Resolução.
var cartas: Array = []
var re_sel := 0
var re_marcada := -1
var re_aviso := ""
var _re_placas: Array[Placa] = []

# Encadeamento para a frente.
var _horn_nos := {}


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 18:
		vias.append({"p": Vector3(-560 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 46, 42, 44, 44, 44, 44, 46, 46, 44, 46, 44, 44, 46, 46, 44, 46, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()
	percepcoes[Vector2i(1, 1)] = percepcao(Vector2i(1, 1))
	for c in CARTAS_INICIO:
		cartas.append(c.duplicate())

	_criar_frases()
	_criar_caverna()
	_criar_explorar()
	_criar_deducao()
	_criar_base()
	_criar_mundos()
	_criar_consequencia()
	_criar_conectivos()
	_criar_sat()
	_criar_resolucao()
	_criar_horn()
	_criar_dpll()
	_criar_walksat()
	_criar_limiar()
	_criar_tempo()
	_criar_hibrido()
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


# --- Regras da caverna ---

static func dentro(c: Vector2i) -> bool:
	return c.x >= 1 and c.x <= 4 and c.y >= 1 and c.y <= 4


static func vizinhas(c: Vector2i) -> Array[Vector2i]:
	var lista: Array[Vector2i] = []
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n: Vector2i = c + d
		if dentro(n):
			lista.append(n)
	return lista


## [brisa, fedor, brilho] na sala.
static func percepcao(c: Vector2i) -> Array[bool]:
	var brisa := false
	var fedor := c == WUMPUS
	for v in vizinhas(c):
		if POCOS.has(v):
			brisa = true
		if v == WUMPUS:
			fedor = true
	return [brisa, fedor, c == OURO_SALA]


## Verificação de modelos sobre a fronteira. Devolve, para cada sala da fronteira, {poco: [nenhum, algum, todos], wumpus: [...]}.
func analisar() -> Dictionary:
	var fronteira: Array[Vector2i] = []
	for c in visitadas:
		for v in vizinhas(c):
			if not visitadas.has(v) and not fronteira.has(v):
				fronteira.append(v)
	var resto := 16 - visitadas.size() - fronteira.size()
	var opcoes_w: Array = []
	opcoes_w.append_array(fronteira)
	if resto > 0:
		opcoes_w.append(null)
	var contagem := {}
	for f in fronteira:
		contagem[f] = {"poco": 0, "wumpus": 0}
	var total := 0
	for bits in range(1 << fronteira.size()):
		for w in opcoes_w:
			if w != null and (bits >> fronteira.find(w)) & 1:
				continue
			var ok := true
			for c in visitadas:
				var p: Array = percepcoes[c]
				var tem_b := false
				var tem_s := false
				for v in vizinhas(c):
					var k := fronteira.find(v)
					if k >= 0 and (bits >> k) & 1:
						tem_b = true
					if w != null and v == w:
						tem_s = true
				if tem_b != p[0] or tem_s != p[1]:
					ok = false
					break
			if not ok:
				continue
			total += 1
			for k in fronteira.size():
				if (bits >> k) & 1:
					contagem[fronteira[k]]["poco"] += 1
			if w != null:
				contagem[w]["wumpus"] += 1
	return {"fronteira": fronteira, "contagem": contagem, "total": total}


func segura(c: Vector2i) -> bool:
	if visitadas.has(c):
		return true
	var a := analisar()
	if not a["contagem"].has(c):
		return false
	return a["contagem"][c]["poco"] == 0 and a["contagem"][c]["wumpus"] == 0


# --- Regras que são frases ---

func _criar_frases() -> void:
	_abrir(E_FRASES)
	_titulo("Regras que são frases", 24.0, Vector3(0, 31, -10))
	_placa([{"t": "Aqui tem uma brisa", "tam": 60, "forte": true, "cor": AMARELO}], 22.0, Vector3(-18, 16, -6), {"altura": 170, "centro": true, "borda": AMARELO})
	_placa([{"t": "Então há um poço ao lado", "tam": 56, "forte": true, "cor": LARANJA}], 22.0, Vector3(18, 16, -6), {"altura": 170, "centro": true, "borda": LARANJA})
	_objeto(_cilindro_entre(Vector3(-6, 16, -7), Vector3(6, 16, -7), 0.25, Kit.luz(CLARO, 1.2)))
	_titulo("Percepção", 9.0, Vector3(-18, 11.5, -6), CLARO)
	_titulo("Frase deduzida", 13.0, Vector3(18, 11.5, -6), CLARO)


# --- A caverna ---

func _icone_wumpus() -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.esfera(1.6, Kit.solido(Color("#7a2a3a"), 0.3)))
	for x in [-0.6, 0.6]:
		g.add_child(Kit.esfera(0.35, Kit.luz(AMARELO, 2.0), Vector3(x, 0.4, 1.4), 10))
	return g


func _icone_poco() -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.cilindro(1.6, 1.6, 0.3, Kit.solido(Color("#0b0c12"), 0, 0.9, 0)))
	g.add_child(Kit.anel(1.6, 0.12, Kit.luz(AZUL, 1.0), Vector3(0, 0, 0.2), 32))
	g.rotation.x = PI / 2.0
	return g


func _icone_ouro() -> Node3D:
	var g := Node3D.new()
	for i in 5:
		g.add_child(Kit.esfera(0.6, Kit.luz(AMARELO, 1.8), Vector3(-1.0 + (i % 3) * 1.0, int(i / 3.0) * 0.8, 0), 10))
	return g


func _criar_caverna() -> void:
	_abrir(E_CAVERNA)
	_titulo("A caverna do wumpus", 22.0, Vector3(0, 31, -10))
	var w := _icone_wumpus()
	w.position = Vector3(-26, 19, -8)
	_objeto(w)
	_titulo("Wumpus", 7.0, Vector3(-26, 15.5, -7), VERMELHO)
	var p := _icone_poco()
	p.position = Vector3(-13, 19, -8)
	_objeto(p)
	_titulo("Poço", 5.0, Vector3(-13, 15.5, -7), AZUL)
	var o := _icone_ouro()
	o.position = Vector3(0, 19, -8)
	_objeto(o)
	_titulo("Ouro", 5.0, Vector3(0, 15.5, -7), AMARELO)
	_placa([
		{"t": "O que o agente sente", "tam": 50, "forte": true, "cor": AMARELO},
		{"t": "Fedor: o wumpus está ao lado", "tam": 44, "cor": VERMELHO},
		{"t": "Brisa: há um poço ao lado", "tam": 44, "cor": AZUL},
		{"t": "Brilho: o ouro está aqui", "tam": 44, "cor": AMARELO},
	], 24.0, Vector3(25, 17, -6), {"altura": 400, "centro": true, "borda": AMARELO})
	_titulo("Caverna de 4 × 4 salas. O agente começa no canto de baixo, à esquerda.", 44.0, Vector3(-6, 7, -7), CLARO)


# --- Provar antes de pisar ---

func _pos_sala(centro: Vector3, casa: float, c: Vector2i) -> Vector3:
	return centro + Vector3((c.x - 2.5) * casa, (c.y - 2.5) * casa, 0)


func _criar_explorar() -> void:
	_abrir(E_EXPLORAR)
	_titulo("Provar antes de pisar", 24.0, Vector3(0, 31, -10))
	for x in range(1, 5):
		for y in range(1, 5):
			var c := Vector2i(x, y)
			var casa := Kit.caixa(CAV_CASA * 0.94, CAV_CASA * 0.94, 0.4, Kit.solido(Color("#1c2033"), 0.2, 0.7, 0.05), _pos_sala(CAV_CENTRO, CAV_CASA, c))
			_objeto(casa)
			_cav_casas[c] = casa
			_cav_marcas[c] = _texto("", 1.0, Color.WHITE, _pos_sala(CAV_CENTRO, CAV_CASA, c) + Vector3(0, -0.6, 0.6))
			var nome := _texto("%d,%d" % [x, y], 0.8, Color(1, 1, 1, 0.45), _pos_sala(CAV_CENTRO, CAV_CASA, c) + Vector3(-1.5, 1.6, 0.5))
			nome.modulate = Color(1, 1, 1, 0.45)
	_cav_agente = Node3D.new()
	_cav_agente.add_child(Kit.esfera(0.9, Kit.luz(AZUL, 1.8)))
	_objeto(_cav_agente)
	_cav_ouro = _icone_ouro()
	_cav_ouro.scale = Vector3.ONE * 0.7
	_cav_ouro.visible = false
	_objeto(_cav_ouro)
	_placa([
		{"t": "Marcas", "tam": 50, "forte": true, "cor": AMARELO},
		{"t": "OK: provado seguro", "tam": 42, "cor": VERDE},
		{"t": "P? e W?: pode haver poço ou wumpus", "tam": 42, "cor": LARANJA},
		{"t": "P! e W!: certeza", "tam": 42, "cor": VERMELHO},
	], 23.0, Vector3(25, 18, -6), {"altura": 400, "centro": true, "borda": AMARELO})
	_titulo("Caverna própria, diferente da do livro", 22.0, Vector3(25, 9, -6), CLARO)
	_atualizar_caverna()


func _atualizar_caverna() -> void:
	var a := analisar()
	for x in range(1, 5):
		for y in range(1, 5):
			var c := Vector2i(x, y)
			var material: StandardMaterial3D = (_cav_casas[c] as MeshInstance3D).material_override
			var marca: Label3D = _cav_marcas[c]
			var cor := Color("#1c2033")
			var texto := ""
			var cor_texto := Color.WHITE
			if visitadas.has(c):
				cor = Color("#3d4a6e")
				var p: Array = percepcoes[c]
				var partes: PackedStringArray = []
				if p[0]:
					partes.append("brisa")
				if p[1]:
					partes.append("fedor")
				if p[2]:
					partes.append("brilho")
				texto = "
".join(partes) if not partes.is_empty() else "nada"
				cor_texto = CLARO
			elif a["contagem"].has(c):
				var k: Dictionary = a["contagem"][c]
				var total: int = a["total"]
				if k["poco"] == 0 and k["wumpus"] == 0:
					texto = "OK"
					cor_texto = VERDE
					cor = Color("#1f4a36")
				else:
					var partes: PackedStringArray = []
					if k["poco"] == total:
						partes.append("P!")
					elif k["poco"] > 0:
						partes.append("P?")
					if k["wumpus"] == total:
						partes.append("W!")
					elif k["wumpus"] > 0:
						partes.append("W?")
					texto = " ".join(partes)
					cor_texto = VERMELHO if texto.contains("!") else LARANJA
			material.albedo_color = cor
			material.emission = cor
			marca.text = texto
			marca.modulate = cor_texto
	_cav_agente.position = _pos_sala(CAV_CENTRO, CAV_CASA, cav_pos) + Vector3(1.2, 0.9, 1.0)
	if visitadas.has(OURO_SALA):
		_cav_ouro.visible = true
		_cav_ouro.position = _pos_sala(CAV_CENTRO, CAV_CASA, OURO_SALA) + Vector3(0, 0.6, 0.8)


func _tecla_explorar(tecla: Key) -> bool:
	var d := Vector2i.ZERO
	match tecla:
		KEY_LEFT, KEY_A:
			d = Vector2i(-1, 0)
		KEY_RIGHT, KEY_D:
			d = Vector2i(1, 0)
		KEY_UP, KEY_W:
			d = Vector2i(0, 1)
		KEY_DOWN, KEY_S:
			d = Vector2i(0, -1)
		_:
			return false
	var alvo := cav_pos + d
	if not dentro(alvo):
		cav_aviso = "Parede: a caverna acaba aqui."
		return false
	if not visitadas.has(alvo):
		var a := analisar()
		var k: Dictionary = a["contagem"].get(alvo, {"poco": 1, "wumpus": 1})
		if k["poco"] > 0 or k["wumpus"] > 0:
			var motivo := ""
			if k["poco"] == a["total"]:
				motivo = "Há um poço provado ali."
			elif k["wumpus"] == a["total"]:
				motivo = "O wumpus está provado ali."
			elif k["poco"] > 0 and k["wumpus"] > 0:
				motivo = "Não dá para provar que é segura: pode haver poço ou wumpus."
			elif k["poco"] > 0:
				motivo = "Não dá para provar que é segura: pode haver um poço."
			else:
				motivo = "Não dá para provar que é segura: o wumpus pode estar ali."
			cav_aviso = motivo + " Procure outra sala."
			efeito.emit("erro")
			return false
		visitadas.append(alvo)
		percepcoes[alvo] = percepcao(alvo)
		efeito.emit("acerto")
	cav_pos = alvo
	cav_aviso = ""
	_atualizar_caverna()
	return cav_pos == OURO_SALA


func _texto_explorar() -> String:
	var p: Array = percepcoes[cav_pos]
	var sente: PackedStringArray = []
	if p[0]:
		sente.append("brisa")
	if p[1]:
		sente.append("fedor")
	var agora := "Você está em [%d,%d] e sente: %s." % [cav_pos.x, cav_pos.y, ", ".join(sente) if not sente.is_empty() else "nada"]
	var fim := cav_aviso if cav_aviso != "" else "Setas: andar. Só entram salas provadas seguras."
	return "%s\n%s" % [agora, fim]


## Para o teste automático: a seta do próximo passo até uma sala segura ainda não visitada (o ouro, se der).
func proxima_tecla_explorar() -> Key:
	var a := analisar()
	var alvos: Array[Vector2i] = []
	for f in a["fronteira"]:
		if a["contagem"][f]["poco"] == 0 and a["contagem"][f]["wumpus"] == 0:
			alvos.append(f)
	if alvos.has(OURO_SALA):
		alvos = [OURO_SALA]
	if alvos.is_empty():
		return KEY_NONE
	# Busca em largura pelas salas visitadas até a vizinha de um alvo.
	var pais := {cav_pos: cav_pos}
	var fila: Array[Vector2i] = [cav_pos]
	var achado := Vector2i(-1, -1)
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front()
		if alvos.has(c):
			achado = c
			break
		for v in vizinhas(c):
			if not pais.has(v) and (visitadas.has(v) or alvos.has(v)):
				pais[v] = c
				fila.append(v)
	if achado == Vector2i(-1, -1):
		return KEY_NONE
	var passo := achado
	while pais[passo] != cav_pos:
		passo = pais[passo]
	var d := passo - cav_pos
	if d.x > 0:
		return KEY_RIGHT
	if d.x < 0:
		return KEY_LEFT
	return KEY_UP if d.y > 0 else KEY_DOWN


# --- Como você soube? ---

func _criar_deducao() -> void:
	_abrir(E_DEDUCAO)
	_titulo("Como você soube?", 20.0, Vector3(0, 31, -10))
	var centro := Vector3(-10, 13.5, -8)
	for x in range(1, 5):
		for y in range(1, 5):
			var c := Vector2i(x, y)
			var cor := Color("#1c2033")
			if [Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 1)].has(c):
				cor = Color("#3d4a6e")
			if c == WUMPUS:
				cor = Color("#5a2030")
			_objeto(Kit.caixa(CAV_CASA * 0.94, CAV_CASA * 0.94, 0.4, Kit.solido(cor, 0.2, 0.7, 0.05), _pos_sala(centro, CAV_CASA, c)))
	_texto("fedor", 1.2, VERMELHO, _pos_sala(centro, CAV_CASA, Vector2i(1, 2)) + Vector3(0, -0.6, 0.6))
	_texto("fedor", 1.2, VERMELHO, _pos_sala(centro, CAV_CASA, Vector2i(2, 1)) + Vector3(0, -0.6, 0.6))
	_texto("W?", 1.4, LARANJA, _pos_sala(centro, CAV_CASA, Vector2i(1, 3)))
	_texto("W?", 1.4, LARANJA, _pos_sala(centro, CAV_CASA, Vector2i(3, 1)))
	var w := _texto("W!", 2.0, VERMELHO, _pos_sala(centro, CAV_CASA, WUMPUS) + Vector3(0, 0, 0.6))
	_revelavel(w, E_DEDUCAO, 2.5)
	for s in [Vector2i(1, 2), Vector2i(2, 1)]:
		var seta := _cilindro_entre(_pos_sala(centro, CAV_CASA, s) + Vector3(0, 0, 0.8), _pos_sala(centro, CAV_CASA, WUMPUS) + Vector3(0, 0, 0.8), 0.15, Kit.luz(VERMELHO, 1.2))
		_objeto(seta)
		_revelavel(seta, E_DEDUCAO, 1.5)
	_placa([{"t": "Duas pistas", "tam": 50, "forte": true, "cor": AMARELO}, {"t": "Fedor em [1,2]: wumpus em [1,3] ou [2,2]", "tam": 40}, {"t": "Fedor em [2,1]: wumpus em [2,2] ou [3,1]", "tam": 40}, {"t": "Só existe um: [2,2]", "tam": 46, "forte": true, "cor": VERMELHO}], 24.0, Vector3(24, 17, -6), {"altura": 420, "centro": true, "borda": AMARELO})


# --- A base de conhecimento ---

func _criar_base() -> void:
	_abrir(E_BASE)
	_titulo("A base de conhecimento", 24.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(16, 16, 4, Kit.solido(Color("#2d3550"), 0.2, 0.6, 0.2), Vector3(0, 14, -10)))
	var frases := ["Sem brisa em [1,1]", "Fedor em [1,2]", "Brisa ⇔ poço ao lado", "Só existe um wumpus"]
	for i in frases.size():
		_placa([{"t": frases[i], "tam": 50, "cor": AMARELO}], 13.0, Vector3(0, 19.5 - i * 3.6, -7.5), {"altura": 120, "centro": true})
	_placa([{"t": "Informar", "tam": 56, "forte": true, "cor": AZUL}, {"t": "O que percebi e o que fiz", "tam": 44}], 20.0, Vector3(-24, 18, -6), {"altura": 230, "centro": true, "borda": AZUL})
	_placa([{"t": "Perguntar", "tam": 56, "forte": true, "cor": VERDE}, {"t": "O que devo fazer agora?", "tam": 44}], 20.0, Vector3(24, 18, -6), {"altura": 230, "centro": true, "borda": VERDE})
	_titulo("Inferência: deduzir sentenças novas, sem inventar nada", 34.0, Vector3(0, 3.5, -7), CLARO)


# --- Mundos possíveis ---

## Mundo i: poço em [1,2] se i & 4, em [2,2] se i & 2, em [3,1] se i & 1.
static func mundo_combina(i: int) -> bool:
	var p12 := (i & 4) != 0
	var p22 := (i & 2) != 0
	var p31 := (i & 1) != 0
	return not p12 and (p22 or p31)


func _cartao_mundo(i: int, pos: Vector3, escala := 1.0) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	g.scale = Vector3.ONE * escala
	g.add_child(Kit.caixa(8.6, 6.4, 0.3, Kit.solido(Color("#141826"), 0.1, 0.8, 0.05)))
	var salas := {Vector2i(1, 1): false, Vector2i(2, 1): false, Vector2i(3, 1): (i & 1) != 0, Vector2i(1, 2): (i & 4) != 0, Vector2i(2, 2): (i & 2) != 0}
	for c in salas:
		var p := Vector3((c.x - 2) * 2.6, (c.y - 1.5) * 2.6, 0.3)
		g.add_child(Kit.caixa(2.4, 2.4, 0.2, Kit.solido(Color("#3d4a6e"), 0.2), p))
		if salas[c]:
			g.add_child(Kit.esfera(0.8, Kit.solido(Color("#05060a"), 0, 0.9, 0), p + Vector3(0, 0, 0.3), 12))
	var b := Kit.rotulo("B", 0.7, AZUL)
	b.position = Vector3(0.7, -1.9, 0.6)
	g.add_child(b)
	_objeto(g)
	return g


func _criar_mundos() -> void:
	_abrir(E_MUNDOS)
	_titulo("Mundos possíveis", 20.0, Vector3(0, 31, -10))
	for i in 8:
		var pos := Vector3(-30 + (i % 4) * 10.5, 19 - int(i / 4.0) * 8.4, -8)
		var cartao := _cartao_mundo(i, pos)
		_mu_cartoes.append(cartao)
		var xis := Node3D.new()
		xis.position = pos + Vector3(0, 0, 0.9)
		for ang in [PI / 4.0, -PI / 4.0]:
			var barra := Kit.caixa(9.5, 0.5, 0.2, Kit.luz(VERMELHO, 1.6))
			barra.rotation.z = ang
			xis.add_child(barra)
		xis.visible = false
		_objeto(xis)
		_mu_xis.append(xis)
	_mu_seletor = Kit.caixa(9.2, 7.0, 0.1, Kit.luz(AMARELO, 1.0), Vector3.ZERO)
	_objeto(_mu_seletor)
	_placa([
		{"t": "Pistas", "tam": 52, "forte": true, "cor": AMARELO},
		{"t": "Nada em [1,1]", "tam": 44},
		{"t": "Brisa em [2,1] (B)", "tam": 44, "cor": AZUL},
		{"t": "Esfera preta: poço", "tam": 40, "cor": CLARO},
		{"t": "Exemplo do livro", "tam": 36, "cor": CLARO},
	], 18.0, Vector3(29, 16, -6), {"altura": 470, "centro": true, "borda": AMARELO})
	_atualizar_mundos()


func _atualizar_mundos() -> void:
	_mu_seletor.position = _mu_cartoes[mu_sel].position + Vector3(0, 0, -0.3)
	for i in 8:
		_mu_xis[i].visible = mu_riscados[i]


func _tecla_mundos(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			mu_sel = posmod(mu_sel - 1, 8)
			mu_aviso = ""
		KEY_RIGHT, KEY_D:
			mu_sel = posmod(mu_sel + 1, 8)
			mu_aviso = ""
		KEY_UP, KEY_W:
			mu_sel = posmod(mu_sel - 4, 8)
			mu_aviso = ""
		KEY_DOWN, KEY_S:
			mu_sel = posmod(mu_sel + 4, 8)
			mu_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			if mu_riscados[mu_sel]:
				mu_aviso = "Esse mundo já está riscado."
			elif mundo_combina(mu_sel):
				mu_aviso = "Esse mundo combina com as pistas: [1,2] sem poço, que explica o nada em [1,1], e um poço ao lado de [2,1], que explica a brisa. Não risque."
				efeito.emit("erro")
			else:
				mu_riscados[mu_sel] = true
				mu_aviso = ""
				efeito.emit("acerto")
				_atualizar_mundos()
				var restam := 0
				for i in 8:
					if not mu_riscados[i]:
						restam += 1
				return restam == 3
		_:
			return false
	_atualizar_mundos()
	return false


func _texto_mundos() -> String:
	var restam := 0
	for i in 8:
		if not mu_riscados[i]:
			restam += 1
	var fim := mu_aviso if mu_aviso != "" else "Setas: escolher. Enter: riscar um mundo que contradiz as pistas."
	return "Mundos que sobram: %d de 8.\n%s" % [restam, fim]


# --- Consequência lógica ---

func _criar_consequencia() -> void:
	_abrir(E_CONSEQUENCIA)
	_titulo("Consequência lógica", 22.0, Vector3(0, 31, -10))
	var k := 0
	for i in 8:
		if mundo_combina(i):
			_cartao_mundo(i, Vector3(-24 + k * 11.0, 17, -8))
			k += 1
	_titulo("[1,2] sem poço nos três: consequência lógica", 30.0, Vector3(-13, 10.5, -7), VERDE)
	_titulo("[2,2]: com poço em dois, sem poço em um: nada se conclui", 36.0, Vector3(-13, 7.5, -7), LARANJA)
	_placa([{"t": "Verificação de modelos", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "Correta e completa. Mas os mundos dobram a cada símbolo novo.", "tam": 40}], 20.0, Vector3(27, 17, -6), {"altura": 300, "centro": true, "borda": AMARELO})


# --- Conectivos ---

func _criar_conectivos() -> void:
	_abrir(E_CONECTIVOS)
	_titulo("A lógica mais simples", 22.0, Vector3(0, 31, -10))
	var conectivos := [["¬", "não"], ["∧", "e"], ["∨", "ou"], ["⇒", "implica"], ["⇔", "se e somente se"]]
	for i in conectivos.size():
		_placa([{"t": conectivos[i][0], "tam": 80, "forte": true, "cor": AMARELO}, {"t": conectivos[i][1], "tam": 44}], 9.0, Vector3(-30 + i * 10.0, 22, -6), {"altura": 280, "centro": true})
	_placa([
		{"t": "P ⇒ Q", "tam": 56, "forte": true, "cor": AMARELO},
		{"t": "P verdadeiro, Q verdadeiro: verdadeiro", "tam": 40},
		{"t": "P verdadeiro, Q falso: FALSO", "tam": 42, "forte": true, "cor": VERMELHO},
		{"t": "P falso, Q verdadeiro: verdadeiro", "tam": 40},
		{"t": "P falso, Q falso: verdadeiro", "tam": 40},
	], 26.0, Vector3(-10, 9.5, -6), {"altura": 400, "centro": true, "borda": AMARELO})
	_placa([{"t": "Exemplo do livro", "tam": 40, "cor": CLARO}, {"t": "5 é ímpar implica que Tóquio é a capital do Japão: verdadeira", "tam": 42}], 20.0, Vector3(24, 9.5, -6), {"altura": 300, "centro": true})


# --- SAT ---

func _criar_sat() -> void:
	_abrir(E_SAT)
	_titulo("Válida, satisfatível, impossível", 30.0, Vector3(0, 31, -10))
	var itens := [
		["Válida", "Verdadeira em todos os mundos", "Chove ou não chove", VERDE],
		["Satisfatível", "Verdadeira em pelo menos um", "Chove", AMARELO],
		["Impossível", "Verdadeira em nenhum", "Chove e não chove", VERMELHO],
	]
	for i in itens.size():
		_placa([{"t": itens[i][0], "tam": 56, "forte": true, "cor": itens[i][3]}, {"t": itens[i][1], "tam": 42}, {"t": itens[i][2], "tam": 42, "cor": CLARO}], 21.0, Vector3(-24 + i * 24.0, 20, -6), {"altura": 320, "centro": true, "borda": itens[i][3]})
	_placa([{"t": "SAT: o primeiro problema provado NP-completo", "tam": 48, "forte": true, "cor": AZUL}, {"t": "Stephen Cook, 1971", "tam": 44}], 30.0, Vector3(-12, 8, -6), {"altura": 230, "centro": true, "borda": AZUL})
	_placa([{"t": "Prova por contradição", "tam": 46, "forte": true, "cor": VIOLETA}, {"t": "Suponha o contrário e chegue a um absurdo", "tam": 40}], 21.0, Vector3(24, 8, -6), {"altura": 230, "centro": true, "borda": VIOLETA})


# --- Resolução ---

static func _nome_literal(l: String) -> String:
	var neg := l.begins_with("-")
	var s := l.trim_prefix("-")
	return "%s poço em [%s,%s]" % ["sem" if neg else "há", s[1], s[2]]


static func texto_carta(c: Array) -> String:
	if c.is_empty():
		return "vazia: contradição!"
	var partes: PackedStringArray = []
	for l in c:
		partes.append(_nome_literal(l))
	return " ou ".join(partes)


static func oposto(l: String) -> String:
	return l.trim_prefix("-") if l.begins_with("-") else "-" + l


## O resolvente de duas cartas, ou null se elas não têm exatamente um par que se anula.
static func resolver(a: Array, b: Array) -> Variant:
	var pares := 0
	var corte := ""
	for l in a:
		if b.has(oposto(l)):
			pares += 1
			corte = l
	if pares != 1:
		return null
	var r: Array = []
	for l in a:
		if l != corte and not r.has(l):
			r.append(l)
	for l in b:
		if l != oposto(corte) and not r.has(l):
			r.append(l)
	return r


func _criar_resolucao() -> void:
	_abrir(E_RESOLUCAO)
	_titulo("Cartas que se anulam", 22.0, Vector3(0, 31, -10))
	for i in 9:
		var p := _placa([""], 20.0, Vector3(-28 + (i % 3) * 21.0, 21 - int(i / 3.0) * 7.6, -6), {"altura": 300, "centro": true})
		_re_placas.append(p)
	_atualizar_cartas()


func _atualizar_cartas() -> void:
	for i in _re_placas.size():
		var p := _re_placas[i]
		if i >= cartas.size():
			p.visible = false
			continue
		p.visible = true
		var cor := Color.WHITE
		var titulo := "Carta %d" % (i + 1)
		if i == 3:
			titulo = "Suposição: o contrário"
		if i >= CARTAS_INICIO.size():
			titulo = "Nova carta"
		if i == re_marcada:
			cor = VERDE
		var linhas: Array = [
			{"t": ("▶ " if i == re_sel else "") + titulo, "tam": 56, "forte": true, "cor": AMARELO if i == re_sel else CLARO},
			{"t": texto_carta(cartas[i]), "tam": 60, "forte": true, "cor": VERMELHO if (cartas[i] as Array).is_empty() else cor},
		]
		p.escrever(linhas)


func _tecla_resolucao(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			re_sel = posmod(re_sel - 1, cartas.size())
			re_aviso = ""
		KEY_RIGHT, KEY_D:
			re_sel = posmod(re_sel + 1, cartas.size())
			re_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			if re_marcada < 0:
				re_marcada = re_sel
				re_aviso = "Agora escolha a segunda carta."
			elif re_marcada == re_sel:
				re_marcada = -1
				re_aviso = "Carta desmarcada."
			else:
				var r: Variant = resolver(cartas[re_marcada], cartas[re_sel])
				if r == null:
					re_aviso = "Essas duas não têm um par que se anula: uma afirmação numa e o seu contrário na outra."
					efeito.emit("erro")
				else:
					var existe := false
					for c in cartas:
						if (c as Array).size() == (r as Array).size() and (r as Array).all(func(l): return (c as Array).has(l)):
							existe = true
					if existe and not (r as Array).is_empty():
						re_aviso = "Essa carta já existe. Tente outro par."
					else:
						cartas.append(r)
						re_aviso = ""
						efeito.emit("acerto")
						re_sel = cartas.size() - 1
						if (r as Array).is_empty():
							re_marcada = -1
							_atualizar_cartas()
							return true
				re_marcada = -1
		_:
			return false
	_atualizar_cartas()
	return false


func _texto_resolucao() -> String:
	var fim := re_aviso if re_aviso != "" else "← e →: escolher. Enter: marcar. Junte duas cartas com um par que se anula."
	return "Cartas: %d.\n%s" % [cartas.size(), fim]


# --- Cláusulas de Horn ---

func _criar_horn() -> void:
	_abrir(E_HORN)
	_titulo("Regras do tipo se, então", 26.0, Vector3(0, 31, -10))
	var pos := {
		"Nuvem": Vector3(-30, 7, -8), "Vento": Vector3(-18, 7, -8), "Frio": Vector3(-2, 7, -8),
		"Chuva": Vector3(-24, 15, -8), "Neve": Vector3(-8, 23, -8),
		"Chão molhado": Vector3(-24, 23, -8), "Escorrega": Vector3(-24, 29, -8),
	}
	var arestas := [["Nuvem", "Chuva"], ["Vento", "Chuva"], ["Chuva", "Chão molhado"], ["Chão molhado", "Escorrega"], ["Chuva", "Neve"], ["Frio", "Neve"]]
	for a in arestas:
		_objeto(_cilindro_entre(pos[a[0]], pos[a[1]], 0.14, Kit.luz(CLARO, 0.7)))
	# Arcos das conjunções, como na árvore E-OU do portal 4.
	_objeto(Kit.anel(2.6, 0.1, Kit.luz(VIOLETA, 1.2), pos["Chuva"] + Vector3(0, -2.2, 0), 32))
	_objeto(Kit.anel(2.6, 0.1, Kit.luz(VIOLETA, 1.2), pos["Neve"] + Vector3(0, -2.2, 0), 32))
	for n in pos:
		var esfera := Kit.esfera(1.3, Kit.solido(ESCURO, 0.2), pos[n], 14)
		_objeto(esfera)
		_horn_nos[n] = esfera
		_texto(n, 1.3, Color.WHITE, pos[n] + Vector3(0, -2.0, 0.5))
	_placa([
		{"t": "Fatos: Nuvem, Vento", "tam": 44, "forte": true, "cor": AMARELO},
		{"t": "Nuvem e Vento ⇒ Chuva", "tam": 40},
		{"t": "Chuva ⇒ Chão molhado", "tam": 40},
		{"t": "Chão molhado ⇒ Escorrega", "tam": 40},
		{"t": "Chuva e Frio ⇒ Neve", "tam": 40},
		{"t": "Exemplo inventado", "tam": 34, "cor": CLARO},
	], 22.0, Vector3(24, 17, -6), {"altura": 520, "centro": true, "borda": AMARELO})


func _animar_horn(na: float) -> void:
	var ordem := [["Nuvem", 0.5], ["Vento", 0.5], ["Chuva", 2.5], ["Chão molhado", 4.0], ["Escorrega", 5.5]]
	for item in ordem:
		var m: StandardMaterial3D = (_horn_nos[item[0]] as MeshInstance3D).material_override
		var aceso: bool = na >= item[1]
		m.albedo_color = VERDE if aceso else ESCURO
		m.emission = VERDE if aceso else ESCURO
		m.emission_energy_multiplier = 1.0 if aceso else 0.2


# --- Lembra do Sudoku? ---

func _criar_dpll() -> void:
	_abrir(E_DPLL)
	_titulo("Lembra do Sudoku?", 20.0, Vector3(0, 31, -10))
	# O mesmo Sudoku do portal 6, com as mesmas cores, na posição inicial.
	var unica := Vector2i(-1, -1)
	for y in 4:
		for x in 4:
			var c := Vector2i(x, y)
			var pos := Vector3(-14 + (x - 1.5) * 5.0, 14 + (1.5 - y) * 5.0, -8)
			var caixa_par := (int(x / 2.0) + int(y / 2.0)) % 2 == 0
			var cands := _candidatos_sudoku(c)
			var cor := Color("#2d3550") if caixa_par else Color("#3a3360")
			if cands.size() == 1 and unica == Vector2i(-1, -1):
				unica = c
				cor = Color("#1f6b45")
			_objeto(Kit.caixa(4.6, 4.6, 0.4, Kit.solido(cor, 0.2, 0.7, 0.05), pos))
			if SUDOKU[y][x] != 0:
				_texto(str(SUDOKU[y][x]), 3.6, Color.WHITE, pos + Vector3(0, 0, 0.6))
			else:
				for v in cands:
					_texto(str(v), 1.4, CLARO, pos + Vector3(((v - 1) % 2 - 0.5) * 2.0, (0.5 - int((v - 1) / 2.0)) * 2.0, 0.6))
	_titulo("Casa verde: um candidato só", 18.0, Vector3(-14, 2.6, -7), VERDE)
	_placa([{"t": "Cláusula unitária", "tam": 50, "forte": true, "cor": VERDE}, {"t": "Só sobrou uma opção: aplique sem chutar", "tam": 42}], 22.0, Vector3(24, 22, -6), {"altura": 240, "centro": true, "borda": VERDE})
	_placa([{"t": "DPLL", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "Retrocesso + parar cedo + cláusula unitária + aprender com erros", "tam": 40}], 22.0, Vector3(24, 10, -6), {"altura": 280, "centro": true, "borda": AMARELO})


func _candidatos_sudoku(c: Vector2i) -> Array[int]:
	var lista: Array[int] = []
	if SUDOKU[c.y][c.x] != 0:
		return lista
	for v in range(1, 5):
		var livre := true
		for k in 4:
			if SUDOKU[c.y][k] == v or SUDOKU[k][c.x] == v:
				livre = false
		var bx := int(c.x / 2.0) * 2
		var by := int(c.y / 2.0) * 2
		for i in 2:
			for j in 2:
				if SUDOKU[by + j][bx + i] == v:
					livre = false
		if livre:
			lista.append(v)
	return lista


# --- WALKSAT ---

func _criar_walksat() -> void:
	_abrir(E_WALKSAT)
	_titulo("Tentar sem garantia", 22.0, Vector3(0, 31, -10))
	for i in 8:
		var b := Kit.caixa(3.2, 3.2, 0.5, Kit.luz(VERDE if i % 3 != 0 else VERMELHO, 1.2), Vector3(-30 + i * 4.2, 18, -8))
		_objeto(b)
		_texto("V" if i % 3 != 0 else "F", 1.8, Color.WHITE, Vector3(-30 + i * 4.2, 18, -7.4))
	_titulo("Palpite: cada símbolo verdadeiro (V) ou falso (F)", 30.0, Vector3(-15, 13.5, -7), CLARO)
	_placa([{"t": "WALKSAT", "tam": 54, "forte": true, "cor": AMARELO}, {"t": "Troca um símbolo por vez. Às vezes, ao acaso.", "tam": 42}], 22.0, Vector3(24, 22, -6), {"altura": 250, "centro": true, "borda": AMARELO})
	_placa([{"t": "Lembra das rainhas?", "tam": 48, "forte": true, "cor": VERDE}, {"t": "São os conflitos mínimos do portal 6", "tam": 42}], 22.0, Vector3(24, 10, -6), {"altura": 230, "centro": true, "borda": VERDE})


# --- O limiar ---

func _criar_limiar() -> void:
	_abrir(E_LIMIAR)
	_titulo("Onde moram os problemas difíceis", 30.0, Vector3(0, 31, -10))
	var origem := Vector3(-30, 5, -8)
	_objeto(_cilindro_entre(origem, origem + Vector3(40, 0, 0), 0.12, Kit.luz(CLARO, 0.8)))
	_objeto(_cilindro_entre(origem, origem + Vector3(0, 20, 0), 0.12, Kit.luz(CLARO, 0.8)))
	var pontos_p := PackedVector3Array()
	var pontos_t := PackedVector3Array()
	for i in 81:
		var r := 2.0 + i * 0.05
		var p := 1.0 / (1.0 + exp((r - 4.3) * 6.0))
		var t := exp(-pow((r - 4.3) / 0.45, 2.0))
		var x := (r - 2.0) / 4.0 * 40.0
		pontos_p.append(origem + Vector3(x, p * 16.0, 0.2))
		pontos_t.append(origem + Vector3(x, 1.0 + t * 15.0, 0.4))
	_objeto(Kit.tubo(pontos_p, 0.22, Kit.luz(VERDE, 1.4)))
	_objeto(Kit.tubo(pontos_t, 0.22, Kit.luz(VERMELHO, 1.4)))
	_titulo("4,3", 3.0, origem + Vector3(23, -1.8, 0.5), AMARELO)
	_titulo("Cláusulas por variável", 16.0, origem + Vector3(20, -3.6, 0.5), CLARO)
	_titulo("Verde: chance de ter solução", 20.0, Vector3(-10, 25, -7), VERDE)
	_titulo("Vermelho: dificuldade (esquema)", 20.0, Vector3(-10, 22.5, -7), VERMELHO)
	_placa([{"t": "2014", "tam": 56, "forte": true, "cor": VERDE}, {"t": "Provado para cláusulas longas. Para 3 símbolos, ainda aberto.", "tam": 40}], 21.0, Vector3(25, 15, -6), {"altura": 270, "centro": true, "borda": VERDE})


# --- O mundo muda ---

func _criar_tempo() -> void:
	_abrir(E_TEMPO)
	_titulo("O mundo muda", 16.0, Vector3(0, 31, -10))
	for t in 3:
		var centro := Vector3(-28 + t * 13.0, 18, -8)
		for x in range(1, 4):
			for y in range(1, 3):
				_objeto(Kit.caixa(3.4, 3.4, 0.3, Kit.solido(Color("#2d3550"), 0.2), centro + Vector3((x - 2) * 3.6, (y - 1.5) * 3.6, 0)))
		var agente := Kit.esfera(1.0, Kit.luz(AZUL, 1.7), centro + Vector3((t - 1) * 3.6, -1.8, 0.8), 12)
		_objeto(agente)
		_texto("passo %d" % t, 1.4, CLARO, centro + Vector3(0, -5.4, 0.5))
	_placa([{"t": "Problema do quadro", "tam": 50, "forte": true, "cor": AMARELO}, {"t": "Como dizer tudo o que não muda? A flecha, o wumpus vivo...", "tam": 40}, {"t": "No livro: problema de persistência", "tam": 36, "cor": CLARO}], 23.0, Vector3(24, 18, -6), {"altura": 360, "centro": true, "borda": AMARELO})
	_titulo("Cada fato ganha um tempo: o agente está em [2,1] no passo 1", 38.0, Vector3(-4, 5.5, -7), CLARO)


# --- Lógica e mapa juntos ---

func _criar_hibrido() -> void:
	_abrir(E_HIBRIDO)
	_titulo("Lógica e mapa juntos", 22.0, Vector3(0, 31, -10))
	var centro := Vector3(-10, 13.5, -8)
	for x in range(1, 5):
		for y in range(1, 5):
			var c := Vector2i(x, y)
			var cor := Color("#3d4a6e") if [Vector2i(1, 1), Vector2i(1, 2)].has(c) else Color("#1c2033")
			_objeto(Kit.caixa(CAV_CASA * 0.94, CAV_CASA * 0.94, 0.4, Kit.solido(cor, 0.2, 0.7, 0.05), _pos_sala(centro, CAV_CASA, c)))
	# Iguais aos fantasmas do portal 4: os lugares onde o wumpus ainda pode estar.
	for c in [Vector2i(1, 3), Vector2i(2, 2)]:
		var material := Kit.solido(Color(VIOLETA, 0.75), 0.9)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_objeto(Kit.esfera(1.3, material, _pos_sala(centro, CAV_CASA, c) + Vector3(0, 0, 1.2), 12))
	# A rota da A* do portal 3, só por salas seguras.
	var rota := [Vector2i(1, 2), Vector2i(1, 1), Vector2i(2, 1)]
	for i in range(1, rota.size()):
		_objeto(_cilindro_entre(_pos_sala(centro, CAV_CASA, rota[i - 1]) + Vector3(0, 0, 1.0), _pos_sala(centro, CAV_CASA, rota[i]) + Vector3(0, 0, 1.0), 0.3, Kit.luz(VERDE, 1.2)))
	_titulo("Fantasmas: onde o wumpus pode estar", 24.0, Vector3(-10, 2.6, -7), VIOLETA)
	_placa([{"t": "Lógica", "tam": 52, "forte": true, "cor": AMARELO}, {"t": "Quais salas são seguras?", "tam": 42}], 21.0, Vector3(25, 22, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	_placa([{"t": "A* do portal 3", "tam": 52, "forte": true, "cor": VERDE}, {"t": "Qual rota até elas?", "tam": 42}], 21.0, Vector3(25, 12, -6), {"altura": 220, "centro": true, "borda": VERDE})


# --- O que mudou desde o livro ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "2016", "tam": 60, "forte": true, "cor": VERDE}, {"t": "Um solucionador SAT resolve uma pergunta sobre colorir os números de 1 a 7825. Prova: quase 200 terabytes.", "tam": 38}], 23.0, Vector3(-26, 19, -6), {"altura": 380, "centro": true, "borda": VERDE})
	_placa([{"t": "1973", "tam": 60, "forte": true, "cor": AMARELO}, {"t": "O jogo do wumpus original, com as salas nos vértices de um dodecaedro", "tam": 38}], 23.0, Vector3(0, 19, -6), {"altura": 380, "centro": true, "borda": AMARELO})
	_placa([{"t": "Mundos injustos", "tam": 50, "forte": true, "cor": LARANJA}, {"t": "Livro: cerca de 1 em 5. Nossa simulação, contando todo ouro bloqueado: mais de 1 em 4.", "tam": 38}], 23.0, Vector3(26, 19, -6), {"altura": 380, "centro": true, "borda": LARANJA})


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("De percepção a conclusão", 26.0, Vector3(0, 31, -10))
	var etapas := ["Percepção", "Sentença", "Mundo possível", "Cláusula", "Conclusão provada"]
	for i in etapas.size():
		_placa([{"t": etapas[i], "tam": 50, "forte": true, "cor": AMARELO if i < 4 else VERDE}], 12.0, Vector3(-32 + i * 13.0, 21, -6), {"altura": 140, "centro": true})
	_placa([{"t": "E se desse para dizer, de uma vez: para toda sala?", "tam": 50, "forte": true, "cor": VERMELHO}], 30.0, Vector3(0, 10, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_EXPLORAR:
			return _texto_explorar()
		E_MUNDOS:
			return _texto_mundos()
		E_RESOLUCAO:
			return _texto_resolucao()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_EXPLORAR:
			return _tecla_explorar(tecla)
		E_MUNDOS:
			return _tecla_mundos(tecla)
		E_RESOLUCAO:
			return _tecla_resolucao(tecla)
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
	if _indice == E_HORN:
		_animar_horn(na)

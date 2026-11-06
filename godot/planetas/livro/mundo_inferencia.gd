class_name MundoInferencia
extends MundoEstacoes
## Planeta do livro, portal 9: você é uma pergunta que desce pelas regras até os fatos e volta como resposta.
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

const E_PERGUNTA := 0
const E_CASO := 1
const E_INSTANCIAR := 2
const E_UNIFICAR := 3
const E_MODUS := 4
const E_FRENTE := 5
const E_PRODUCAO := 6
const E_TRAS := 7
const E_PROLOG := 8
const E_LACO := 9
const E_RESTRICOES := 10
const E_RESOLUCAO := 11
const E_GATO := 12
const E_GODEL := 13
const E_USOS := 14
const E_HOJE := 15
const E_FIM := 16

## Os passos do desafio de unificação: a primeira sentença é sempre Conhece(João, x).
const PASSOS_UNIFICAR: Array[Dictionary] = [
	{"b": "Conhece(João, Ana)", "opcoes": ["{x/Ana}", "{x/João}", "Não se encaixam"], "certa": 0,
		"erros": ["", "Com x = João, a primeira vira Conhece(João, João), e a segunda continua Conhece(João, Ana).", "Elas se encaixam: basta trocar x por Ana."]},
	{"b": "Conhece(y, Bia)", "opcoes": ["{x/Bia}", "{y/João, x/Bia}", "Não se encaixam"], "certa": 1,
		"erros": ["Falta trocar o y da segunda sentença: ele precisa virar João.", "", "Elas se encaixam: y vira João e x vira Bia."]},
	{"b": "Conhece(y, Mãe(y))", "opcoes": ["{y/João, x/Mãe(y)}", "{y/João, x/Mãe(João)}", "Não se encaixam"], "certa": 1,
		"erros": ["Quase: como y já é João, x precisa virar Mãe(João).", "", "Elas se encaixam: y vira João, e x vira a mãe de João."]},
	{"b": "Conhece(x, Ana)", "opcoes": ["{x/Ana}", "{x/João}", "Não se encaixam"], "certa": 2,
		"erros": ["Com x = Ana, a primeira vira Conhece(João, Ana), mas a segunda vira Conhece(Ana, Ana).", "Com x = João, a segunda vira Conhece(João, Ana), mas a primeira vira Conhece(João, João).", ""]},
	{"b": "Conhece(z, Ana)", "opcoes": ["{z/João, x/Ana}", "{z/Ana, x/João}", "Não se encaixam"], "certa": 0,
		"erros": ["", "Ao contrário: z ocupa o lugar de João, e x o lugar de Ana.", "Agora elas se encaixam: os dois x eram só nomes iguais por acaso."]},
]
## A prova de trás para a frente, na ordem da Figura 9.7 do livro.
const METAS: Array[Dictionary] = [
	{"meta": "Criminoso(x)", "pos": Vector3(-14, 23, -8), "pai": -1, "opcoes": ["Regra: Americano(x) ∧ Arma(y) ∧ Vende(x, y, z) ∧ Hostil(z) ⇒ Criminoso(x)", "Fato: Americano(West)", "Regra: Míssil(x) ⇒ Arma(x)"], "certa": 0, "liga": ""},
	{"meta": "Americano(West)", "pos": Vector3(-34, 16, -8), "pai": 0, "opcoes": ["Regra: Inimigo(x, América) ⇒ Hostil(x)", "Fato: Americano(West)", "Fato: Míssil(M1)"], "certa": 1, "liga": "{x/West}"},
	{"meta": "Arma(y)", "pos": Vector3(-22, 16, -8), "pai": 0, "opcoes": ["Fato: Possui(Nono, M1)", "Regra: Inimigo(x, América) ⇒ Hostil(x)", "Regra: Míssil(x) ⇒ Arma(x)"], "certa": 2, "liga": ""},
	{"meta": "Míssil(y)", "pos": Vector3(-22, 9, -8), "pai": 2, "opcoes": ["Fato: Míssil(M1)", "Fato: Americano(West)", "Regra: Míssil(x) ⇒ Arma(x)"], "certa": 0, "liga": "{y/M1}"},
	{"meta": "Vende(West, M1, z)", "pos": Vector3(-8, 16, -8), "pai": 0, "opcoes": ["Fato: Possui(Nono, M1)", "Regra: Míssil(x) ∧ Possui(Nono, x) ⇒ Vende(West, x, Nono)", "Regra: Míssil(x) ⇒ Arma(x)"], "certa": 1, "liga": "{z/Nono}"},
	{"meta": "Míssil(M1)", "pos": Vector3(-13, 9, -8), "pai": 4, "opcoes": ["Fato: Míssil(M1)", "Fato: Possui(Nono, M1)", "Fato: Inimigo(Nono, América)"], "certa": 0, "liga": ""},
	{"meta": "Possui(Nono, M1)", "pos": Vector3(-3, 9, -8), "pai": 4, "opcoes": ["Fato: Inimigo(Nono, América)", "Fato: Possui(Nono, M1)", "Fato: Americano(West)"], "certa": 1, "liga": ""},
	{"meta": "Hostil(Nono)", "pos": Vector3(6, 16, -8), "pai": 0, "opcoes": ["Fato: Inimigo(Nono, América)", "Regra: Míssil(x) ⇒ Arma(x)", "Regra: Inimigo(x, América) ⇒ Hostil(x)"], "certa": 2, "liga": ""},
	{"meta": "Inimigo(Nono, América)", "pos": Vector3(8, 9, -8), "pai": 7, "opcoes": ["Fato: Inimigo(Nono, América)", "Fato: Americano(West)", "Fato: Possui(Nono, M1)"], "certa": 0, "liga": ""},
]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var pergunta := Node3D.new()
		pergunta.add_child(Kit.esfera(1.1, Kit.luz(MundoInferencia.AMARELO, 1.6)))
		var sinal := Kit.rotulo("?", 1.1, Color("#1a1d29"))
		sinal.position = Vector3(0, 0, 1.2)
		pergunta.add_child(sinal)
		formas["pergunta"] = pergunta
		var regra := Node3D.new()
		regra.add_child(Kit.caixa(2.6, 1.6, 0.3, Kit.luz(MundoInferencia.AZUL, 1.5)))
		var seta := Kit.rotulo("⇒", 1.2, Color("#1a1d29"))
		seta.position = Vector3(0, 0, 0.3)
		regra.add_child(seta)
		formas["regra"] = regra
		var clausula := Node3D.new()
		clausula.add_child(Kit.caixa(1.6, 2.2, 0.2, Kit.luz(MundoInferencia.VIOLETA, 1.5)))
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
		f.rotation.y = sin(t * 0.9) * 0.5


var _indice := 0
var _jornada: Node
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Unificar.
var un_passo := 0
var un_sel := 0
var un_aviso := ""
var _placa_b: Placa
var _placa_opcoes: Placa
var _placa_feitos: Placa
var un_feitos: Array[String] = []

# De trás para a frente.
var tr_meta := 0
var tr_sel := 0
var tr_aviso := ""
var _tr_nos: Array[MeshInstance3D] = []
var _tr_ligas: Array[Label3D] = []
var _placa_tras: Placa

# Laço.
var _laco_nos: Array[Node3D] = []


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 44, 44, 44, 44, 46, 44, 44, 44, 44, 44, 44, 44, 46, 46]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_caso()
	_criar_instanciar()
	_criar_unificar()
	_criar_modus()
	_criar_frente()
	_criar_producao()
	_criar_tras()
	_criar_prolog()
	_criar_laco()
	_criar_restricoes()
	_criar_resolucao()
	_criar_gato()
	_criar_godel()
	_criar_usos()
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


## Uma carta no mesmo estilo das cartas da resolução do portal 7.
func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 50, "forte": true, "cor": CLARO}, {"t": texto, "tam": 54, "forte": true, "cor": cor}], largura, pos, {"altura": 260, "centro": true})


# --- Pergunta e caso ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Uma pergunta para provar", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Existe alguém que é criminoso?", "tam": 60, "forte": true, "cor": AMARELO}, {"t": "Criminoso(x)?", "tam": 56, "cor": CLARO}], 26.0, Vector3(-16, 19, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_objeto(_cilindro_entre(Vector3(-16, 13, -7), Vector3(-16, 6, -7), 0.2, Kit.luz(CLARO, 1.0)))
	_texto("regras", 1.4, AZUL, Vector3(-12, 9.5, -6.5))
	_placa([{"t": "Resposta", "tam": 50, "cor": CLARO}, {"t": "x = ?", "tam": 64, "forte": true, "cor": VERDE}], 16.0, Vector3(18, 12, -6), {"altura": 230, "centro": true, "borda": VERDE})


func _criar_caso() -> void:
	_abrir(E_CASO)
	_titulo("O caso do Coronel West", 24.0, Vector3(0, 31, -10))
	var frases := [
		["A lei", "Crime: americano vender armas a uma nação hostil", AMARELO],
		["Nono", "Inimiga da América. Tem alguns mísseis", LARANJA],
		["Coronel West", "Americano. Vendeu todos os mísseis de Nono", AZUL],
	]
	for i in frases.size():
		_placa([{"t": frases[i][0], "tam": 56, "forte": true, "cor": frases[i][2]}, {"t": frases[i][1], "tam": 44}], 22.0, Vector3(-26 + i * 26.0, 18, -6), {"altura": 300, "centro": true, "borda": frases[i][2]})
	_titulo("História inventada, do livro", 18.0, Vector3(0, 8, -7), CLARO)


# --- Instanciar ---

func _criar_instanciar() -> void:
	_abrir(E_INSTANCIAR)
	_titulo("Trocar a variável por um nome", 30.0, Vector3(0, 31, -10))
	var nomes := ["João", "Pai(João)", "Pai(Pai(João))", "Pai(Pai(Pai(João)))", "..."]
	for i in nomes.size():
		var p := Vector3(-30 + i * 10.0, 22 - i * 3.0, -8)
		_objeto(Kit.esfera(1.2, Kit.luz(VIOLETA, 1.3), p, 12))
		_texto(nomes[i], 1.3, Color.WHITE, p + Vector3(0, -2.2, 0.5))
	_placa([{"t": "Herbrand, 1930", "tam": 52, "forte": true, "cor": VERDE}, {"t": "Se a resposta é sim, uma parte finita basta", "tam": 42}], 23.0, Vector3(24, 18, -6), {"altura": 250, "centro": true, "borda": VERDE})
	_placa([{"t": "Turing e Church, 1936", "tam": 50, "forte": true, "cor": LARANJA}, {"t": "Se a resposta é não, a busca pode nunca terminar", "tam": 42}], 23.0, Vector3(24, 7, -6), {"altura": 250, "centro": true, "borda": LARANJA})


# --- Unificar ---

func _criar_unificar() -> void:
	_abrir(E_UNIFICAR)
	_titulo("Encaixar sentenças", 20.0, Vector3(0, 31, -10))
	_placa([{"t": "Conhece(João, x)", "tam": 64, "forte": true, "cor": AZUL}], 24.0, Vector3(-18, 21.5, -6), {"altura": 150, "centro": true, "borda": AZUL})
	_placa_b = _placa([""], 24.0, Vector3(-18, 15, -6), {"altura": 220, "centro": true, "borda": VIOLETA})
	_placa_opcoes = _placa([""], 24.0, Vector3(-18, 8, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_placa_feitos = _placa([""], 20.0, Vector3(22, 15, -6), {"altura": 440, "centro": true, "borda": VERDE})
	_atualizar_unificar()


func _atualizar_unificar() -> void:
	if un_passo >= PASSOS_UNIFICAR.size():
		return
	var p: Dictionary = PASSOS_UNIFICAR[un_passo]
	var titulo := "Par %d de 4" % mini(un_passo + 1, 4)
	if un_passo == 4:
		titulo = "Par 4, renomeando o x da segunda para z"
	_placa_b.escrever([{"t": titulo, "tam": 38, "cor": CLARO}, {"t": p["b"], "tam": 60, "forte": true, "cor": VIOLETA}])
	var linhas: Array = []
	for k in p["opcoes"].size():
		linhas.append({"t": ("▶ " if k == un_sel else "") + p["opcoes"][k], "tam": 50, "forte": k == un_sel, "cor": AMARELO if k == un_sel else Color.WHITE})
	_placa_opcoes.escrever(linhas)
	var feitos: Array = [{"t": "Encaixes", "tam": 50, "forte": true, "cor": VERDE}]
	for f in un_feitos:
		feitos.append({"t": f, "tam": 46})
	_placa_feitos.escrever(feitos)


func _tecla_unificar(tecla: Key) -> bool:
	var p: Dictionary = PASSOS_UNIFICAR[un_passo]
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			un_sel = posmod(un_sel - 1, p["opcoes"].size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			un_sel = posmod(un_sel + 1, p["opcoes"].size())
		KEY_ENTER, KEY_KP_ENTER:
			if un_sel != p["certa"]:
				un_aviso = p["erros"][un_sel]
				efeito.emit("erro")
				_atualizar_unificar()
				return false
			un_aviso = ""
			un_feitos.append("%s: %s" % [p["b"], p["opcoes"][un_sel]])
			efeito.emit("acerto")
			un_passo += 1
			un_sel = 0
			if un_passo >= PASSOS_UNIFICAR.size():
				_placa_feitos.escrever([{"t": "Encaixes", "tam": 50, "forte": true, "cor": VERDE}] + un_feitos.map(func(f): return {"t": f, "tam": 46}))
				return true
			if un_passo == 4:
				un_aviso = "Os dois x são só nomes iguais por acaso. Renomeando o da segunda para z, tente de novo."
		_:
			return false
	_atualizar_unificar()
	return false


func _texto_unificar() -> String:
	var fim := un_aviso if un_aviso != "" else "← e →: escolher. Enter: confirmar."
	return "Conhece(João, x) com %s\n%s" % [PASSOS_UNIFICAR[mini(un_passo, 4)]["b"], fim]


# --- Modus Ponens generalizado ---

func _criar_modus() -> void:
	_abrir(E_MODUS)
	_titulo("A regra que se eleva", 22.0, Vector3(0, 31, -10))
	_carta("Regra", "Rei(x) ∧ Ambicioso(x) ⇒ Perverso(x)", Vector3(-20, 22, -6), AZUL)
	_carta("Fatos", "Rei(João), Ambicioso(João)", Vector3(-20, 14, -6))
	var c := _carta("Encaixe {x/João}", "Perverso(João)", Vector3(-20, 6, -6), VERDE)
	_revelavel(c, E_MODUS, 2.5)
	_placa([{"t": "Cuidado", "tam": 52, "forte": true, "cor": LARANJA}, {"t": "x não se encaixa com S(x): ele estaria dentro de si mesmo", "tam": 42}, {"t": "O Prolog pula essa verificação", "tam": 40, "cor": CLARO}], 22.0, Vector3(22, 15, -6), {"altura": 330, "centro": true, "borda": LARANJA})


# --- Para a frente ---

func _criar_frente() -> void:
	_abrir(E_FRENTE)
	_titulo("Da base para a conclusão", 26.0, Vector3(0, 31, -10))
	var fatos := ["Americano(West)", "Míssil(M1)", "Possui(Nono, M1)", "Inimigo(Nono, América)"]
	for i in fatos.size():
		_carta("Fato", fatos[i], Vector3(-28.5 + i * 19.0, 7.5, -6), Color.WHITE, 18.0)
	var meio := ["Arma(M1)", "Vende(West, M1, Nono)", "Hostil(Nono)"]
	for i in meio.size():
		var c := _carta("Rodada 1", meio[i], Vector3(-19 + i * 19.0, 15, -6), AZUL, 18.0)
		_revelavel(c, E_FRENTE, 2.0)
	var topo := _carta("Rodada 2", "Criminoso(West)", Vector3(-6, 22.5, -6), VERDE, 18.0)
	_revelavel(topo, E_FRENTE, 4.5)
	var fixo := _placa([{"t": "Ponto fixo", "tam": 56, "forte": true, "cor": VERDE}, {"t": "Nada novo aparece", "tam": 50}], 18.0, Vector3(20, 22.5, -6), {"altura": 200, "centro": true, "borda": VERDE})
	_revelavel(fixo, E_FRENTE, 6.0)


# --- Sistemas de produção ---

func _criar_producao() -> void:
	_abrir(E_PRODUCAO)
	_titulo("Milhares de regras", 22.0, Vector3(0, 31, -10))
	_placa([{"t": "XCON", "tam": 60, "forte": true, "cor": AZUL}, {"t": "Configurava computadores da Digital. Milhares de regras.", "tam": 42}], 22.0, Vector3(-26, 21, -6), {"altura": 280, "centro": true, "borda": AZUL})
	_placa([{"t": "Rete", "tam": 60, "forte": true, "cor": VIOLETA}, {"t": "Guarda os encaixes pela metade. Em latim: rede.", "tam": 42}], 22.0, Vector3(-26, 9, -6), {"altura": 280, "centro": true, "borda": VIOLETA})
	# O mesmo mapa da Austrália do portal 6, em miniatura.
	var ret := {"AO": [-15, -6, -5, 6], "TN": [-5, 1, 2, 6], "Q": [2, 1, 10, 6], "AM": [-5, -6, 4, 1], "NGS": [4, -4, 10, 1], "V": [4, -7, 10, -4], "T": [6, -10, 9, -8]}
	var cores := {"AO": Color("#e5484d"), "TN": Color("#3ccf7a"), "Q": Color("#e5484d"), "AM": Color("#4c7dff"), "NGS": Color("#3ccf7a"), "V": Color("#e5484d"), "T": Color("#e5484d")}
	var origem := Vector3(12, 17, -8)
	for r in ret:
		var a: Array = ret[r]
		var c := origem + Vector3((a[0] + a[2]) / 2.0, (a[1] + a[3]) / 2.0, 0) * 0.85
		var m := Kit.solido(cores[r], 0.12, 0.7, 0.05)
		_objeto(Kit.caixa((a[2] - a[0]) * 0.85 - 0.3, (a[3] - a[1]) * 0.85 - 0.3, 0.5, m, c))
	_titulo("Lembra do mapa do portal 6? Pintá-lo cabe em uma única regra.", 34.0, Vector3(14, 4, -7), CLARO)


# --- Para trás ---

func _criar_tras() -> void:
	_abrir(E_TRAS)
	_titulo("Da pergunta para os fatos", 26.0, Vector3(0, 31.5, -10))
	for i in METAS.size():
		var m: Dictionary = METAS[i]
		if m["pai"] >= 0:
			var pai: Vector3 = METAS[m["pai"]]["pos"]
			# Arestas violeta, como os nós E da árvore E-OU do portal 4.
			_objeto(_cilindro_entre(pai + Vector3(0, -2.3, 0), m["pos"] + Vector3(0, 2.5, 0), 0.1, Kit.luz(VIOLETA, 1.0)))
		var no := Kit.esfera(0.9, Kit.luz(ESCURO, 1.0), m["pos"], 12)
		_objeto(no)
		_tr_nos.append(no)
		_texto(m["meta"], 1.0, Color.WHITE, m["pos"] + Vector3(0, 1.6, 0.5))
		_tr_ligas.append(_texto("", 0.9, VERDE, m["pos"] + Vector3(0, -1.6, 0.5)))
	_placa_tras = _placa([""], 23.0, Vector3(29, 15, -6), {"altura": 600, "centro": true, "borda": AMARELO})
	_atualizar_tras()


func _atualizar_tras() -> void:
	for i in _tr_nos.size():
		var mat: StandardMaterial3D = _tr_nos[i].material_override
		var cor := ESCURO
		if i < tr_meta:
			cor = VERDE
		elif i == tr_meta:
			cor = AMARELO
		mat.albedo_color = cor * 1.3
		mat.emission = cor
	if tr_meta >= METAS.size():
		_placa_tras.escrever([{"t": "Provado!", "tam": 64, "forte": true, "cor": VERDE}, {"t": "x = West", "tam": 60, "forte": true}])
		return
	var m: Dictionary = METAS[tr_meta]
	var linhas: Array = [{"t": "Provar: " + m["meta"], "tam": 58, "forte": true, "cor": AMARELO}]
	for k in m["opcoes"].size():
		linhas.append({"t": ("▶ " if k == tr_sel else "") + m["opcoes"][k], "tam": 48, "forte": k == tr_sel, "cor": AMARELO if k == tr_sel else Color.WHITE})
	_placa_tras.escrever(linhas)


func _tecla_tras(tecla: Key) -> bool:
	var m: Dictionary = METAS[tr_meta]
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			tr_sel = posmod(tr_sel - 1, m["opcoes"].size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			tr_sel = posmod(tr_sel + 1, m["opcoes"].size())
		KEY_ENTER, KEY_KP_ENTER:
			if tr_sel != m["certa"]:
				var escolha: String = m["opcoes"][tr_sel]
				if escolha.begins_with("Fato"):
					tr_aviso = "Esse fato não se encaixa em %s." % m["meta"]
				else:
					tr_aviso = "Essa regra não conclui %s: a conclusão dela é outra." % m["meta"]
				efeito.emit("erro")
				_atualizar_tras()
				return false
			tr_aviso = ""
			_tr_ligas[tr_meta].text = m["liga"] if m["liga"] != "" else ("fato" if (m["opcoes"][tr_sel] as String).begins_with("Fato") else "regra")
			efeito.emit("acerto")
			tr_meta += 1
			tr_sel = 0
			_atualizar_tras()
			return tr_meta >= METAS.size()
		_:
			return false
	_atualizar_tras()
	return false


func _texto_tras() -> String:
	var meta: String = METAS[mini(tr_meta, METAS.size() - 1)]["meta"]
	var fim := tr_aviso if tr_aviso != "" else "← e →: escolher o fato ou a regra. Enter: confirmar."
	return "Pergunta %d de 9: %s\n%s" % [mini(tr_meta + 1, 9), meta, fim]


# --- Prolog ---

func _criar_prolog() -> void:
	_abrir(E_PROLOG)
	_titulo("Prolog", 12.0, Vector3(0, 31, -10))
	_placa([
		{"t": "append([], Y, Y).", "tam": 50, "codigo": true, "cor": AMARELO},
		{"t": "append([A|X], Y, [A|Z]) :- append(X, Y, Z).", "tam": 38, "codigo": true, "cor": AMARELO},
	], 32.0, Vector3(-13, 22, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	_placa([
		{"t": "?- append(X, Y, [1, 2]).", "tam": 46, "codigo": true, "cor": AZUL},
		{"t": "X = [], Y = [1, 2]", "tam": 44, "codigo": true},
		{"t": "X = [1], Y = [2]", "tam": 44, "codigo": true},
		{"t": "X = [1, 2], Y = []", "tam": 44, "codigo": true},
	], 32.0, Vector3(-13, 10, -6), {"altura": 330, "centro": true, "borda": AZUL})
	_placa([{"t": "Atalhos práticos", "tam": 50, "forte": true, "cor": LARANJA}, {"t": "O que não está escrito é falso", "tam": 42}, {"t": "X is 4+3 dá 7, sem provar", "tam": 42}, {"t": "Criado na França, em 1972", "tam": 40, "cor": CLARO}], 20.0, Vector3(25, 16, -6), {"altura": 380, "centro": true, "borda": LARANJA})


# --- Laço ---

func _criar_laco() -> void:
	_abrir(E_LACO)
	_titulo("A ordem importa", 18.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Ordem boa", "tam": 46, "forte": true, "cor": VERDE},
		{"t": "caminho(X,Z) :- ligação(X,Z).", "tam": 40, "codigo": true},
		{"t": "caminho(X,Z) :- caminho(X,Y), ligação(Y,Z).", "tam": 36, "codigo": true},
	], 30.0, Vector3(-19, 18.5, -6), {"altura": 230, "centro": true, "borda": VERDE})
	_placa([
		{"t": "Ordem trocada", "tam": 46, "forte": true, "cor": VERMELHO},
		{"t": "caminho(X,Z) :- caminho(X,Y), ligação(Y,Z).", "tam": 36, "codigo": true},
		{"t": "caminho(X,Z) :- ligação(X,Z).", "tam": 40, "codigo": true},
	], 30.0, Vector3(19, 18.5, -6), {"altura": 230, "centro": true, "borda": VERMELHO})
	# À esquerda, a prova termina. À direita, ela desce para sempre.
	for i in 3:
		_objeto(Kit.esfera(0.9, Kit.luz(VERDE, 1.4), Vector3(-19, 13 - i * 3.5, -8), 10))
	for i in 12:
		var n := Kit.esfera(0.9, Kit.luz(VERMELHO, 1.4), Vector3(19 + sin(i * 1.3) * 2.0, 13 - i * 0.9, -8), 10)
		_objeto(n)
		_laco_nos.append(n)
	_titulo("Termina", 7.0, Vector3(-28, 6, -7), VERDE)
	_titulo("Sem fim", 7.0, Vector3(29, 6, -7), VERMELHO)


# --- Restrições ---

func _criar_restricoes() -> void:
	_abrir(E_RESTRICOES)
	_titulo("Regras com intervalos", 22.0, Vector3(0, 31, -10))
	var a := Vector3(-30, 6, -8)
	var b := Vector3(-18, 6, -8)
	var c := Vector3(-30, 15, -8)
	for par in [[a, b], [a, c]]:
		_objeto(_cilindro_entre(par[0], par[1], 0.25, Kit.luz(AZUL, 1.3)))
	_objeto(_cilindro_entre(b, c, 0.25, Kit.luz(LARANJA, 1.3)))
	_texto("4", 1.6, AZUL, Vector3(-24, 4.4, -7))
	_texto("3", 1.6, AZUL, Vector3(-32, 10.5, -7))
	_texto("z", 1.8, LARANJA, Vector3(-22.5, 11.5, -7))
	_placa([{"t": "?- triângulo(3, 4, Z).", "tam": 48, "codigo": true, "cor": AMARELO}, {"t": "Prolog comum: trava", "tam": 46, "cor": VERMELHO}, {"t": "Com restrições: 1 ≤ z ≤ 7", "tam": 52, "forte": true, "cor": VERDE}], 28.0, Vector3(14, 16, -6), {"altura": 330, "centro": true, "borda": AMARELO})


# --- Resolução ---

func _criar_resolucao() -> void:
	_abrir(E_RESOLUCAO)
	_titulo("Resolução com encaixe", 22.0, Vector3(0, 31, -10))
	# Mesmo estilo das cartas do portal 7.
	_carta("Carta", "Ama(G(x), x) ou ...", Vector3(-26, 22, -6))
	_carta("Carta", "não Ama(u, v) ou não Mata(u, v)", Vector3(-26, 14, -6))
	var nova := _carta("Encaixe {u/G(x), v/x}", "... ou não Mata(G(x), x)", Vector3(-26, 6, -6), VERDE)
	_revelavel(nova, E_RESOLUCAO, 3.0)
	_placa([{"t": "Skolemização", "tam": 52, "forte": true, "cor": VIOLETA}, {"t": "\"Existe alguém que ama x\" vira G(x): o amador de x", "tam": 42}], 23.0, Vector3(20, 18, -6), {"altura": 280, "centro": true, "borda": VIOLETA})


# --- O gato ---

func _criar_gato() -> void:
	_abrir(E_GATO)
	_titulo("Quem matou o gato?", 20.0, Vector3(0, 31, -10))
	var passos := [
		["Suposição", "A Curiosidade não matou Atum", LARANJA],
		["Então", "João matou Atum", Color.WHITE],
		["Atum é gato, gato é animal", "Ninguém ama João", Color.WHITE],
		["João ama todos os animais", "Alguém ama João", Color.WHITE],
		["Contradição!", "Foi a Curiosidade", VERDE],
	]
	for i in passos.size():
		var p := Vector3(-27 + (i % 3) * 27.0, 22 - int(i / 3.0) * 10.0, -6)
		var c := _carta(passos[i][0], passos[i][1], p, passos[i][2])
		_revelavel(c, E_GATO, 1.0 + i * 2.5)
	_titulo("História do livro: Atum é o nome do gato", 26.0, Vector3(0, 4, -7), CLARO)


# --- Gödel ---

func _criar_godel() -> void:
	_abrir(E_GODEL)
	_titulo("O que nunca se prova", 22.0, Vector3(0, 31, -10))
	_placa([{"t": "\"Eu não posso ser provada.\"", "tam": 64, "forte": true, "cor": AMARELO}], 30.0, Vector3(-10, 20, -6), {"altura": 180, "centro": true, "borda": AMARELO})
	_placa([{"t": "Se pudesse, seria falsa", "tam": 46, "cor": LARANJA}, {"t": "Então é verdadeira, e não tem prova", "tam": 48, "forte": true, "cor": VERDE}], 30.0, Vector3(-10, 10, -6), {"altura": 230, "centro": true})
	_placa([{"t": "Gödel, 1931", "tam": 56, "forte": true, "cor": VIOLETA}, {"t": "Números naturais com indução", "tam": 42}], 17.0, Vector3(26, 15, -6), {"altura": 230, "centro": true, "borda": VIOLETA})


# --- Usos ---

func _criar_usos() -> void:
	_abrir(E_USOS)
	_titulo("Provadores no trabalho", 24.0, Vector3(0, 31, -10))
	_placa([{"t": "Hardware", "tam": 56, "forte": true, "cor": AZUL}, {"t": "Processadores inteiros verificados", "tam": 42}], 21.0, Vector3(-26, 19, -6), {"altura": 250, "centro": true, "borda": AZUL})
	_placa([{"t": "Software", "tam": 56, "forte": true, "cor": VERDE}, {"t": "Programas de naves verificados antes do voo", "tam": 42}], 21.0, Vector3(0, 19, -6), {"altura": 250, "centro": true, "borda": VERDE})
	_placa([{"t": "Robbins", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "Pergunta de 1933. O EQP achou a prova em 1996, em 8 dias.", "tam": 40}], 21.0, Vector3(26, 19, -6), {"altura": 280, "centro": true, "borda": AMARELO})


# --- Hoje ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Vampire, 2025", "tam": 56, "forte": true, "cor": VIOLETA}, {"t": "Venceu as 8 categorias da competição mundial de provadores. Inédito.", "tam": 40}], 25.0, Vector3(-18, 19, -6), {"altura": 300, "centro": true, "borda": VIOLETA})
	_placa([{"t": "AlphaProof, 2024", "tam": 56, "forte": true, "cor": VERDE}, {"t": "Ajudou a resolver 4 dos 6 problemas da Olimpíada de Matemática. Provas conferidas pelo Lean. Enunciados traduzidos por pessoas.", "tam": 36}], 25.0, Vector3(18, 19, -6), {"altura": 340, "centro": true, "borda": VERDE})


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("A resposta", 14.0, Vector3(0, 31, -10))
	_placa([{"t": "Pergunta", "tam": 46, "cor": CLARO}, {"t": "Criminoso(x)?", "tam": 56, "forte": true, "cor": AMARELO}], 18.0, Vector3(-24, 20, -6), {"altura": 220, "centro": true})
	_objeto(_cilindro_entre(Vector3(-14, 20, -7), Vector3(-4, 20, -7), 0.2, Kit.luz(VERDE, 1.3)))
	_placa([{"t": "Resposta", "tam": 46, "cor": CLARO}, {"t": "x = West", "tam": 64, "forte": true, "cor": VERDE}], 18.0, Vector3(6, 20, -6), {"altura": 220, "centro": true, "borda": VERDE})
	_placa([{"t": "E se o agente precisar decidir o que fazer, montando uma sequência de ações?", "tam": 44, "forte": true, "cor": VERMELHO}], 30.0, Vector3(-6, 8, -6), {"altura": 220, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_UNIFICAR:
			return _texto_unificar()
		E_TRAS:
			return _texto_tras()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_UNIFICAR:
			return _tecla_unificar(tecla)
		E_TRAS:
			return _tecla_tras(tecla)
	return false


func atualizar(_dt: float, t: float, jornada: Node) -> void:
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
	if _indice == E_LACO:
		# A prova sem fim continua descendo: os nós aparecem um a um, em ciclo.
		var n := int(fposmod(t * 3.0, 14.0))
		for i in _laco_nos.size():
			_laco_nos[i].visible = i < n

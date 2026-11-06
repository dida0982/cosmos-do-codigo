class_name MundoRestricoes
extends MundoEstacoes
## Planeta do livro, portal 6: você é uma variável procurando um valor que respeite todas as regras.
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

const E_REGRAS := 0
const E_AUSTRALIA := 1
const E_PSR := 2
const E_PROPAGACAO := 3
const E_TIPOS := 4
const E_ARCO := 5
const E_CAMINHO := 6
const E_SUDOKU := 7
const E_SUDOKU_REAL := 8
const E_RETROCESSO := 9
const E_ORDEM := 10
const E_VOLTAR := 11
const E_RAINHAS := 12
const E_CONSERTAR := 13
const E_ESTRUTURA := 14
const E_HOJE := 15
const E_FIM := 16

## As cores do mapa: as três do livro.
const CORES: Array[Color] = [Color("#e5484d"), Color("#3ccf7a"), Color("#4c7dff")]
const NOMES_CORES: Array[String] = ["vermelho", "verde", "azul"]
## As sete regiões do livro. Retângulos em unidades do mapa: x0, y0, x1, y1. Desenho simplificado.
const REGIOES: Array[String] = ["AO", "TN", "Q", "AM", "NGS", "V", "T"]
const NOMES: Dictionary = {
	"AO": "Austrália Ocidental", "TN": "Território do Norte", "Q": "Queensland", "AM": "Austrália Meridional",
	"NGS": "Nova Gales do Sul", "V": "Vitória", "T": "Tasmânia",
}
const RETANGULOS: Dictionary = {
	"AO": [-15, -6, -5, 6], "TN": [-5, 1, 2, 6], "Q": [2, 1, 10, 6], "AM": [-5, -6, 4, 1],
	"NGS": [4, -4, 10, 1], "V": [4, -7, 10, -4], "T": [6, -10, 9, -8],
}
const VIZINHAS: Array[Array] = [["AO", "TN"], ["AO", "AM"], ["TN", "AM"], ["TN", "Q"], ["AM", "Q"], ["AM", "NGS"], ["AM", "V"], ["Q", "NGS"], ["NGS", "V"]]
## Uma solução, usada nas cenas prontas e no teste: 0 vermelho, 1 verde, 2 azul.
const SOLUCAO: Dictionary = {"AO": 0, "TN": 1, "Q": 0, "AM": 2, "NGS": 1, "V": 0, "T": 0}
## Sudoku 4 por 4 próprio, conferido nas fontes: solução única, resolvível só com casas de um candidato.
const SUDOKU: Array[Array] = [[2, 0, 0, 3], [0, 3, 0, 0], [0, 0, 3, 0], [0, 2, 0, 1]]
const SUDOKU_SOLUCAO: Array[Array] = [[2, 4, 1, 3], [1, 3, 2, 4], [4, 1, 3, 2], [3, 2, 4, 1]]
## Rainhas: estado inicial próprio, com 3 pares em ataque. A linha de cada coluna vai de 1 a 8.
const RAINHAS_INICIO: Array[int] = [1, 1, 2, 6, 3, 7, 2, 4]
## Retrocesso na Austrália, na ordem AO, TN, Q, AM, ... Cada passo: [região, cor, ou -1 para apagar].
const RETROCESSO: Array[Array] = [
	["AO", 0], ["TN", 1], ["Q", 2], ["AM", -2], ["Q", -1], ["Q", 0], ["AM", 2], ["NGS", 1], ["V", 0], ["T", 0],
]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var variavel := Node3D.new()
		variavel.add_child(Kit.caixa(1.6, 1.6, 1.6, Kit.solido(MundoRestricoes.CLARO, 0.3, 0.4, 0.2)))
		for i in 3:
			variavel.add_child(Kit.esfera(0.32, Kit.luz(MundoRestricoes.CORES[i], 1.8), Vector3(-0.6 + i * 0.6, 1.2, 0), 10))
		formas["variavel"] = variavel
		# Igual à forma das oito rainhas do portal 4: o objeto volta igual.
		var rainha := Node3D.new()
		rainha.add_child(Kit.cilindro(0.5, 1.1, 1.8, Kit.luz(MundoRestricoes.AMARELO, 1.5), Vector3.ZERO, 14))
		rainha.add_child(Kit.esfera(0.6, Kit.luz(Color.WHITE, 1.4), Vector3(0, 1.3, 0), 12))
		formas["rainha"] = rainha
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
		if atual == "variavel":
			f.rotation.y = t * 0.8


## Um mapa desenhado: blocos por região, rótulos e, se pedido, bolinhas do domínio.
class Mapa:
	extends RefCounted
	var blocos := {}
	var materiais := {}
	var dominios := {}
	var centros := {}
	var cores := {}


var _indice := 0
var _jornada: Node
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Pintar a Austrália.
var mapa_desafio: Mapa
var au_sel := 0
var au_cor := 0
var au_aviso := ""
var _au_seletor: MeshInstance3D

# Mapas animados.
var _mapa_prop: Mapa
var _mapa_retro: Mapa
var _mapa_ordem: Mapa
var _placa_retro: Placa
var ordem_vista := false
var _ordem_tempo := 0.0

# Consistência de arco.
var _arco_x: Array[MeshInstance3D] = []
var _arco_y: Array[MeshInstance3D] = []

# Sudoku.
var sudoku: Array = []
var su_cursor := Vector2i(0, 0)
var su_aviso := ""
var su_recusas := 0
var _su_casas: Array = []
var _su_numeros: Array = []
var _su_candidatos: Array = []

# Rainhas.
var rainhas: Array[int] = []
var ra_col := 0
var _ra_nos: Array[Node3D] = []
var _ra_numeros: Array[Label3D] = []
var _ra_seletor: MeshInstance3D
var _placa_rainhas: Placa
const RA_CENTRO := Vector3(-14, 13, -8)
const RA_CASA := 2.6


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 42, 46, 44, 46, 46, 44, 42, 44, 44, 44, 44, 42, 46, 46, 46, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_regras()
	_criar_australia()
	_criar_psr()
	_criar_propagacao()
	_criar_tipos()
	_criar_arco()
	_criar_caminho()
	_criar_sudoku()
	_criar_sudoku_real()
	_criar_retrocesso()
	_criar_ordem()
	_criar_voltar()
	_criar_rainhas()
	_criar_consertar()
	_criar_estrutura()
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


func _numero(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


# --- Regras do mapa ---

static func vizinhas_de(regiao: String) -> Array[String]:
	var lista: Array[String] = []
	for par in VIZINHAS:
		if par[0] == regiao:
			lista.append(par[1])
		elif par[1] == regiao:
			lista.append(par[0])
	return lista


## Uma cor é possível se nenhuma vizinha pintada já tiver essa cor.
static func cor_possivel(cores: Dictionary, regiao: String, cor: int) -> bool:
	for v in vizinhas_de(regiao):
		if cores.get(v, -1) == cor:
			return false
	return true


static func cores_possiveis(cores: Dictionary, regiao: String) -> Array[int]:
	var lista: Array[int] = []
	for c in 3:
		if cor_possivel(cores, regiao, c):
			lista.append(c)
	return lista


# --- Desenho do mapa ---

func _mapa(origem: Vector3, escala: float, com_dominios := false, rotulos := true) -> Mapa:
	var m := Mapa.new()
	for r in REGIOES:
		var ret: Array = RETANGULOS[r]
		var centro := origem + Vector3((ret[0] + ret[2]) / 2.0, (ret[1] + ret[3]) / 2.0, 0) * escala
		var tam := Vector3(ret[2] - ret[0], ret[3] - ret[1], 0) * escala
		var material := Kit.solido(ESCURO, 0.25, 0.7, 0.05)
		var bloco := Kit.caixa(tam.x - 0.35, tam.y - 0.35, 0.6, material, centro)
		_objeto(bloco)
		m.blocos[r] = bloco
		m.materiais[r] = material
		m.centros[r] = centro
		if rotulos:
			var nome := Kit.rotulo(r, 1.0, Color.WHITE)
			nome.pixel_size = 1.7 * escala / 96.0
			nome.position = centro + Vector3(0, 0.5 * escala, 0.5)
			_objeto(nome)
		if com_dominios:
			var bolas: Array = []
			for c in 3:
				var b := Kit.esfera(0.42 * escala, Kit.luz(CORES[c], 1.6), centro + Vector3((c - 1) * 1.0 * escala, -0.9 * escala, 0.6), 10)
				_objeto(b)
				bolas.append(b)
			m.dominios[r] = bolas
	return m


func _pintar(m: Mapa, regiao: String, cor: int) -> void:
	var material: StandardMaterial3D = m.materiais[regiao]
	var c := ESCURO if cor < 0 else CORES[cor]
	material.albedo_color = c
	material.emission = c
	material.emission_energy_multiplier = 0.25 if cor < 0 else 0.12
	if cor < 0:
		m.cores.erase(regiao)
	else:
		m.cores[regiao] = cor


## Atualiza as bolinhas: cada uma aparece só se a cor ainda é possível para a região sem cor.
func _atualizar_dominios(m: Mapa) -> void:
	for r in m.dominios:
		var bolas: Array = m.dominios[r]
		for c in 3:
			var visivel: bool = not m.cores.has(r) and cor_possivel(m.cores, r, c)
			(bolas[c] as Node3D).visible = visivel


func _pintar_tudo(m: Mapa, cores: Dictionary) -> void:
	for r in REGIOES:
		_pintar(m, r, cores.get(r, -1))


# --- Muitas regras ---

func _criar_regras() -> void:
	_abrir(E_REGRAS)
	_titulo("Muitas regras ao mesmo tempo", 30.0, Vector3(0, 31, -10))
	var caixa := Kit.caixa(7, 7, 7, Kit.solido(Color("#2d3550"), 0.2, 0.6, 0.2), Vector3(-18, 15, -8))
	_objeto(caixa)
	_titulo("Antes: uma caixa fechada", 17.0, Vector3(-18, 6.5, -7), CLARO)
	for i in 4:
		var peca := Kit.caixa(3, 3, 3, Kit.solido(CLARO, 0.25, 0.5, 0.2), Vector3(10 + (i % 2) * 7.0, 19 - int(i / 2.0) * 7.0, -8))
		_objeto(peca)
		for c in 3:
			_objeto(Kit.esfera(0.45, Kit.luz(CORES[c], 1.6), peca.position + Vector3(-1.0 + c * 1.0, 2.2, 0), 10))
	_titulo("Agora: variáveis com valores", 19.0, Vector3(13.5, 6.5, -7), VERDE)


# --- Pinte a Austrália ---

func _criar_australia() -> void:
	_abrir(E_AUSTRALIA)
	_titulo("Pinte a Austrália", 20.0, Vector3(0, 31, -10))
	mapa_desafio = _mapa(Vector3(-6, 17, -8), 1.25)
	_au_seletor = Kit.anel(2.2, 0.18, Kit.luz(AMARELO, 2.2))
	_objeto(_au_seletor)
	_placa([{"t": "Vermelho, verde e azul", "tam": 52, "forte": true, "cor": AMARELO}, {"t": "Vizinhas não podem ter a mesma cor", "tam": 46}], 22.0, Vector3(27, 21, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_placa([{"t": "Desenho simplificado", "tam": 42, "cor": CLARO}, {"t": "Sete regiões, como no livro", "tam": 44}], 22.0, Vector3(27, 9, -6), {"altura": 220, "centro": true})
	_atualizar_seletor_au()


func _atualizar_seletor_au() -> void:
	var r: String = REGIOES[au_sel]
	_au_seletor.position = mapa_desafio.centros[r] + Vector3(0, -1.0, 1.0)
	var m: StandardMaterial3D = _au_seletor.material_override
	m.albedo_color = CORES[au_cor] * 1.5
	m.emission = CORES[au_cor]


func _tecla_australia(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			au_sel = posmod(au_sel - 1, REGIOES.size())
			au_aviso = ""
		KEY_RIGHT, KEY_D:
			au_sel = posmod(au_sel + 1, REGIOES.size())
			au_aviso = ""
		KEY_UP, KEY_W:
			au_cor = posmod(au_cor + 1, 3)
		KEY_DOWN, KEY_S:
			au_cor = posmod(au_cor - 1, 3)
		KEY_BACKSPACE, KEY_DELETE:
			_pintar(mapa_desafio, REGIOES[au_sel], -1)
			au_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var r: String = REGIOES[au_sel]
			for v in vizinhas_de(r):
				if mapa_desafio.cores.get(v, -1) == au_cor:
					au_aviso = "Não dá: %s já é %s, e as duas são vizinhas." % [NOMES[v], NOMES_CORES[au_cor]]
					efeito.emit("erro")
					_atualizar_seletor_au()
					return false
			_pintar(mapa_desafio, r, au_cor)
			au_aviso = ""
			if mapa_desafio.cores.size() == REGIOES.size():
				_au_seletor.visible = false
				return true
			efeito.emit("acerto")
			# Avança para a próxima região sem cor.
			for k in REGIOES.size():
				var prox := posmod(au_sel + 1 + k, REGIOES.size())
				if not mapa_desafio.cores.has(REGIOES[prox]):
					au_sel = prox
					break
			for s in REGIOES:
				if not mapa_desafio.cores.has(s) and cores_possiveis(mapa_desafio.cores, s).is_empty():
					au_aviso = "%s ficou sem nenhuma cor possível. Apague uma vizinha com Backspace e tente outra cor." % NOMES[s]
		_:
			return false
	_atualizar_seletor_au()
	return false


func _texto_australia() -> String:
	var r: String = REGIOES[au_sel]
	var estado := "Região: %s. Cor: %s. Pintadas: %d de 7." % [NOMES[r], NOMES_CORES[au_cor], mapa_desafio.cores.size()]
	var fim := au_aviso if au_aviso != "" else "← e →: região. ↑ e ↓: cor. Enter: pintar. Backspace: apagar."
	return "%s\n%s" % [estado, fim]


# --- Um problema de restrições ---

func _grafo(origem: Vector3, escala: float, sem: Array = []) -> Dictionary:
	var pos := {}
	for r in REGIOES:
		var ret: Array = RETANGULOS[r]
		pos[r] = origem + Vector3((ret[0] + ret[2]) / 2.0, (ret[1] + ret[3]) / 2.0, 0) * escala
	for par in VIZINHAS:
		if sem.has(par[0]) or sem.has(par[1]):
			continue
		_objeto(_cilindro_entre(pos[par[0]], pos[par[1]], 0.16, Kit.luz(CLARO, 0.9)))
	for r in REGIOES:
		if sem.has(r):
			continue
		_objeto(Kit.esfera(1.3, Kit.luz(VIOLETA, 1.4), pos[r], 14))
		var n := Kit.rotulo(r, 1.0, Color.WHITE)
		n.pixel_size = 1.5 / 96.0
		n.position = pos[r] + Vector3(0, 2.1, 0.5)
		_objeto(n)
	return pos


func _criar_psr() -> void:
	_abrir(E_PSR)
	_titulo("Um problema de restrições", 28.0, Vector3(0, 31, -10))
	_grafo(Vector3(-14, 16, -8), 1.2)
	_titulo("Grafo de restrições: cada linha é uma regra", 26.0, Vector3(-14, 3.0, -7), CLARO)
	_placa([
		{"t": "Variáveis", "tam": 54, "forte": true, "cor": VIOLETA},
		{"t": "As 7 regiões", "tam": 46},
		{"t": "Domínios", "tam": 54, "forte": true, "cor": AMARELO},
		{"t": "Vermelho, verde, azul", "tam": 46},
		{"t": "Restrições", "tam": 54, "forte": true, "cor": VERDE},
		{"t": "9 pares de vizinhas com cores diferentes", "tam": 46},
	], 23.0, Vector3(25, 16, -6), {"altura": 560, "centro": true})


# --- Propagação ---

func _criar_propagacao() -> void:
	_abrir(E_PROPAGACAO)
	_titulo("Uma escolha apaga possibilidades", 30.0, Vector3(0, 31, -10))
	_mapa_prop = _mapa(Vector3(-8, 17, -8), 1.25, true)
	_atualizar_dominios(_mapa_prop)
	_placa([{"t": "Sem propagar", "tam": 50, "forte": true, "cor": LARANJA}, {"t": "3 × 3 × 3 × 3 × 3 = 243", "tam": 50}], 21.0, Vector3(27, 22, -6), {"altura": 230, "centro": true, "borda": LARANJA})
	_placa([{"t": "Propagando", "tam": 50, "forte": true, "cor": VERDE}, {"t": "2 × 2 × 2 × 2 × 2 = 32", "tam": 50}, {"t": "Quase 87% a menos", "tam": 46, "cor": CLARO}], 21.0, Vector3(27, 10, -6), {"altura": 290, "centro": true, "borda": VERDE})


func _animar_propagacao(na: float) -> void:
	var pintada := na >= 2.0
	if pintada == _mapa_prop.cores.has("AM"):
		return
	_pintar(_mapa_prop, "AM", 2 if pintada else -1)
	_atualizar_dominios(_mapa_prop)


# --- Tipos de regra ---

func _criar_tipos() -> void:
	_abrir(E_TIPOS)
	_titulo("Muitos tipos de regra", 24.0, Vector3(0, 31, -10))
	var itens := [
		["Unária", "Uma variável: esta região não pode ser verde", AZUL],
		["Binária", "Duas variáveis: vizinhas com cores diferentes", VIOLETA],
		["Global", "Várias variáveis: TodosDiferentes", AMARELO],
		["Preferência", "Não proíbe, só custa pontos", LARANJA],
	]
	for i in itens.size():
		_placa([{"t": itens[i][0], "tam": 54, "forte": true, "cor": itens[i][2]}, {"t": itens[i][1], "tam": 42}], 21.0, Vector3(-27, 25 - i * 6.5, -6), {"altura": 220, "centro": true, "borda": itens[i][2]})
	_titulo("TWO + TWO = FOUR", 24.0, Vector3(9, 23, -8), AMARELO)
	_titulo("734 + 734 = 1468", 22.0, Vector3(9, 18.5, -8), Color.WHITE)
	_titulo("Cada letra é um dígito diferente. 7 soluções; esta é uma delas.", 34.0, Vector3(9, 15, -8), CLARO)
	_placa([{"t": "Agendar uma fábrica", "tam": 50, "forte": true, "cor": VERDE}, {"t": "Montar um carro: 15 tarefas em até 30 minutos. Eixo antes da roda, roda antes da porca.", "tam": 40}], 30.0, Vector3(9, 6.5, -6), {"altura": 270, "centro": true, "borda": VERDE})


# --- Consistência de arco ---

func _criar_arco() -> void:
	_abrir(E_ARCO)
	_titulo("Consistência de arco: Y = X²", 28.0, Vector3(-6, 31, -10))
	for d in 10:
		var px := Vector3(-30 + d * 4.2, 22, -8)
		var py := Vector3(-30 + d * 4.2, 8, -8)
		var bx := Kit.esfera(1.3, Kit.luz(AZUL, 1.5), px, 14)
		var by := Kit.esfera(1.3, Kit.luz(VERDE, 1.5), py, 14)
		_objeto(bx)
		_objeto(by)
		_arco_x.append(bx)
		_arco_y.append(by)
		var rx := Kit.rotulo(str(d), 1.0, AZUL.lerp(Color.WHITE, 0.5))
		rx.position = px + Vector3(0, 2.4, 0.5)
		_objeto(rx)
		bx.set_meta("rotulo", rx)
		var ry := Kit.rotulo(str(d), 1.0, VERDE.lerp(Color.WHITE, 0.5))
		ry.position = py + Vector3(0, -2.4, 0.5)
		_objeto(ry)
		by.set_meta("rotulo", ry)
	for d in 4:
		_objeto(_cilindro_entre(Vector3(-30 + d * 4.2, 20.6, -8), Vector3(-30 + d * d * 4.2, 9.4, -8), 0.14, Kit.luz(AMARELO, 1.2)))
	_titulo("X", 3.0, Vector3(-35, 22, -8), AZUL)
	_titulo("Y", 3.0, Vector3(-35, 8, -8), VERDE)
	_placa([{"t": "AC-3", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "Uma fila de pares. Tira os valores sem par até nada mais mudar.", "tam": 42}], 18.0, Vector3(30, 15, -6), {"altura": 330, "centro": true, "borda": AMARELO})


func _animar_arco(na: float) -> void:
	for d in 10:
		var sai_x := d > 3 and na > 2.0 + d * 0.3
		var sai_y := not [0, 1, 4, 9].has(d) and na > 5.0 + d * 0.3
		_arco_x[d].visible = not sai_x
		(_arco_x[d].get_meta("rotulo") as Node3D).visible = not sai_x
		_arco_y[d].visible = not sai_y
		(_arco_y[d].get_meta("rotulo") as Node3D).visible = not sai_y


# --- Três de uma vez ---

func _criar_caminho() -> void:
	_abrir(E_CAMINHO)
	_titulo("Olhando três de uma vez", 24.0, Vector3(0, 31, -10))
	var pos := {"AO": Vector3(-24, 9, -8), "TN": Vector3(-12, 24, -8), "AM": Vector3(0, 9, -8)}
	for par in [["AO", "TN"], ["TN", "AM"], ["AO", "AM"]]:
		_objeto(_cilindro_entre(pos[par[0]], pos[par[1]], 0.2, Kit.luz(CLARO, 1.0)))
	_objeto(Kit.esfera(2.4, Kit.luz(CORES[0], 1.4), pos["AO"], 16))
	_objeto(Kit.esfera(2.4, Kit.luz(CORES[2], 1.4), pos["TN"], 16))
	_objeto(Kit.esfera(2.4, Kit.solido(ESCURO, 0.3), pos["AM"], 16))
	for r in pos:
		var n := Kit.rotulo(r, 2.6, Color.WHITE)
		n.position = pos[r] + Vector3(0, 0, 2.6)
		_objeto(n)
	_titulo("Nem vermelho, nem azul", 15.0, pos["AM"] + Vector3(0, -3.8, 1), VERMELHO)
	_placa([{"t": "Só duas cores", "tam": 52, "forte": true, "cor": LARANJA}, {"t": "Cada par sozinho funciona. O trio, não.", "tam": 44}], 23.0, Vector3(24, 22, -6), {"altura": 260, "centro": true, "borda": LARANJA})
	_placa([{"t": "Na prática", "tam": 52, "forte": true, "cor": VERDE}, {"t": "Quase sempre a consistência de arco. Às vezes, a de caminho.", "tam": 42}], 23.0, Vector3(24, 10, -6), {"altura": 280, "centro": true, "borda": VERDE})


# --- Sudoku ---

static func su_vizinhas(c: Vector2i) -> Array[Vector2i]:
	var lista: Array[Vector2i] = []
	for k in 4:
		if k != c.x:
			lista.append(Vector2i(k, c.y))
		if k != c.y:
			lista.append(Vector2i(c.x, k))
	var bx := int(c.x / 2.0) * 2
	var by := int(c.y / 2.0) * 2
	for i in 2:
		for j in 2:
			var o := Vector2i(bx + i, by + j)
			if o != c and not lista.has(o):
				lista.append(o)
	return lista


## Candidatos de uma casa: os números que ainda não aparecem na linha, na coluna nem na caixa.
## As casas são Vector2i(coluna, linha), e sudoku[linha][coluna] guarda o número.
func su_candidatos(c: Vector2i) -> Array[int]:
	var lista: Array[int] = []
	if sudoku[c.y][c.x] != 0:
		return lista
	for v in range(1, 5):
		var livre := true
		for o in su_vizinhas(c):
			if sudoku[o.y][o.x] == v:
				livre = false
		if livre:
			lista.append(v)
	return lista


func _su_pos(c: Vector2i) -> Vector3:
	return Vector3(-6 + (c.x - 1.5) * 5.0, 13.5 + (1.5 - c.y) * 5.0, -8)


func _criar_sudoku() -> void:
	_abrir(E_SUDOKU)
	_titulo("Um Sudoku que se resolve", 26.0, Vector3(0, 31, -10))
	sudoku = []
	for linha in SUDOKU:
		sudoku.append(linha.duplicate())
	for y in 4:
		var linha_casas: Array = []
		var linha_numeros: Array = []
		var linha_cand: Array = []
		for x in 4:
			var c := Vector2i(x, y)
			var caixa_par := (int(x / 2.0) + int(y / 2.0)) % 2 == 0
			var material := Kit.solido(Color("#2d3550") if caixa_par else Color("#3a3360"), 0.2, 0.7, 0.05)
			var casa := Kit.caixa(4.6, 4.6, 0.4, material, _su_pos(c))
			_objeto(casa)
			linha_casas.append(casa)
			var dada: bool = SUDOKU[y][x] != 0
			var n := _numero(str(SUDOKU[y][x]) if dada else "", 3.6, Color.WHITE if dada else AMARELO, _su_pos(c) + Vector3(0, 0, 0.6))
			linha_numeros.append(n)
			var cands: Array = []
			for v in 4:
				var p := _su_pos(c) + Vector3((v % 2 - 0.5) * 2.0, (0.5 - int(v / 2.0)) * 2.0, 0.6)
				cands.append(_numero(str(v + 1), 1.4, CLARO, p))
			linha_cand.append(cands)
		_su_casas.append(linha_casas)
		_su_numeros.append(linha_numeros)
		_su_candidatos.append(linha_cand)
	_placa([{"t": "Regras", "tam": 52, "forte": true, "cor": AMARELO}, {"t": "Linha, coluna e caixa 2 × 2: números diferentes, de 1 a 4", "tam": 42}], 21.0, Vector3(27, 21, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_placa([{"t": "Números pequenos", "tam": 50, "forte": true, "cor": CLARO}, {"t": "Os candidatos que ainda sobram", "tam": 44}], 21.0, Vector3(27, 9, -6), {"altura": 230, "centro": true})
	_atualizar_sudoku()


func _atualizar_sudoku() -> void:
	var dica := su_casa_unica() if su_recusas >= 2 else Vector2i(-1, -1)
	for y in 4:
		for x in 4:
			var c := Vector2i(x, y)
			var cands := su_candidatos(c)
			for v in 4:
				(_su_candidatos[y][x][v] as Node3D).visible = sudoku[y][x] == 0 and cands.has(v + 1)
			var n: Label3D = _su_numeros[y][x]
			if sudoku[y][x] != 0 and SUDOKU[y][x] == 0:
				n.text = str(sudoku[y][x])
			var material: StandardMaterial3D = (_su_casas[y][x] as MeshInstance3D).material_override
			var caixa_par := (int(x / 2.0) + int(y / 2.0)) % 2 == 0
			var cor := Color("#2d3550") if caixa_par else Color("#3a3360")
			if c == dica:
				cor = Color("#1f6b45")
			if c == su_cursor:
				cor = Color("#7a6222")
			material.albedo_color = cor
			material.emission = cor


## A primeira casa vazia com um só candidato, ou (-1, -1).
func su_casa_unica() -> Vector2i:
	for y in 4:
		for x in 4:
			if su_candidatos(Vector2i(x, y)).size() == 1:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func su_completo() -> bool:
	for y in 4:
		for x in 4:
			if sudoku[y][x] == 0:
				return false
	return true


func _tecla_sudoku(tecla: Key) -> bool:
	var numero := 0
	match tecla:
		KEY_LEFT, KEY_A:
			su_cursor.x = maxi(0, su_cursor.x - 1)
		KEY_RIGHT, KEY_D:
			su_cursor.x = mini(3, su_cursor.x + 1)
		KEY_UP, KEY_W:
			su_cursor.y = maxi(0, su_cursor.y - 1)
		KEY_DOWN, KEY_S:
			su_cursor.y = mini(3, su_cursor.y + 1)
		KEY_1, KEY_KP_1:
			numero = 1
		KEY_2, KEY_KP_2:
			numero = 2
		KEY_3, KEY_KP_3:
			numero = 3
		KEY_4, KEY_KP_4:
			numero = 4
		KEY_ENTER, KEY_KP_ENTER:
			# Enter preenche a casa escolhida quando sobra um candidato só.
			var cs := su_candidatos(su_cursor)
			if sudoku[su_cursor.y][su_cursor.x] != 0:
				su_aviso = "Essa casa já está preenchida."
				efeito.emit("erro")
				return false
			if cs.size() != 1:
				su_recusas += 1
				var lista: Array[String] = []
				for v in cs:
					lista.append(str(v))
				su_aviso = "Esta casa ainda tem %d candidatos (%s). Procure uma casa com um candidato só." % [cs.size(), " e ".join(lista)]
				if su_recusas >= 2:
					su_aviso += "\nDica: a casa verde tem um candidato só."
				efeito.emit("erro")
				_atualizar_sudoku()
				return false
			numero = cs[0]
		_:
			return false
	if numero == 0:
		su_aviso = ""
		_atualizar_sudoku()
		return false
	var c := su_cursor
	if sudoku[c.y][c.x] != 0:
		su_aviso = "Essa casa já está preenchida."
		efeito.emit("erro")
		return false
	if not su_candidatos(c).has(numero):
		su_recusas += 1
		su_aviso = "O %d não é mais candidato aqui: ele já está na mesma linha, coluna ou caixa." % numero
		if su_recusas >= 2:
			su_aviso += "\nDica: a casa verde tem um candidato só."
		efeito.emit("erro")
		_atualizar_sudoku()
		return false
	sudoku[c.y][c.x] = numero
	su_aviso = ""
	_atualizar_sudoku()
	if su_completo():
		return true
	efeito.emit("acerto")
	return false


func _texto_sudoku() -> String:
	var fim := su_aviso if su_aviso != "" else "Setas: escolher a casa. Enter: preencher a casa com um candidato só. Ou use 1 a 4."
	var faltam := 0
	for linha in sudoku:
		faltam += linha.count(0)
	return "Casas vazias: %d.\n%s" % [faltam, fim]


# --- O Sudoku de verdade ---

func _criar_sudoku_real() -> void:
	_abrir(E_SUDOKU_REAL)
	_titulo("O Sudoku de verdade", 22.0, Vector3(0, 31, -10))
	var origem := Vector3(-14, 15, -8)
	for y in 9:
		for x in 9:
			var cor := Color("#2d3550")
			if y == 1:
				cor = Color("#5a2d3a")
			if x == 6:
				cor = Color("#2d5a3a")
			if x < 3 and y >= 6:
				cor = Color("#5a4a1c")
			_objeto(Kit.caixa(2.3, 2.3, 0.3, Kit.solido(cor, 0.25, 0.7, 0.05), origem + Vector3((x - 4) * 2.45, (4 - y) * 2.45, 0)))
	_titulo("Uma linha, uma coluna e uma caixa: 3 das 27 restrições", 30.0, Vector3(-14, 2.6, -7), CLARO)
	_placa([{"t": "81 variáveis", "tam": 54, "forte": true, "cor": AMARELO}, {"t": "27 restrições TodosDiferentes", "tam": 46}], 22.0, Vector3(25, 23, -6), {"altura": 230, "centro": true, "borda": AMARELO})
	_placa([{"t": "Segundo o livro", "tam": 44, "cor": CLARO}, {"t": "Os mais difíceis: menos de 0,1 segundo", "tam": 46, "forte": true}], 22.0, Vector3(25, 14, -6), {"altura": 230, "centro": true})
	_placa([{"t": "2012", "tam": 56, "forte": true, "cor": VERDE}, {"t": "Solução única exige pelo menos 17 números já dados", "tam": 42}], 22.0, Vector3(25, 5, -6), {"altura": 250, "centro": true, "borda": VERDE})


# --- Retrocesso ---

func _criar_retrocesso() -> void:
	_abrir(E_RETROCESSO)
	_titulo("Quando é preciso chutar", 24.0, Vector3(0, 31, -10))
	_mapa_retro = _mapa(Vector3(-8, 17, -8), 1.25)
	_placa_retro = _placa([""], 22.0, Vector3(27, 21, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	_placa([{"t": "Uma variável por nível", "tam": 48, "forte": true, "cor": VERDE}, {"t": "Austrália: de 11 milhões de folhas para 2.187", "tam": 42}], 22.0, Vector3(27, 9, -6), {"altura": 250, "centro": true, "borda": VERDE})


func _animar_retrocesso(na: float) -> void:
	var passo := mini(int(na / 1.6), RETROCESSO.size())
	if _placa_retro.has_meta("passo") and _placa_retro.get_meta("passo") == passo:
		return
	_placa_retro.set_meta("passo", passo)
	var cores := {}
	var texto := "Começando"
	var cor_texto := CLARO
	for k in passo:
		var p: Array = RETROCESSO[k]
		if p[1] == -2:
			texto = "%s ficou sem cor: voltar" % NOMES[p[0]]
			cor_texto = VERMELHO
		elif p[1] == -1:
			cores.erase(p[0])
			texto = "Voltou: %s perde a cor" % NOMES[p[0]]
			cor_texto = LARANJA
		else:
			cores[p[0]] = p[1]
			texto = "%s = %s" % [NOMES[p[0]], NOMES_CORES[p[1]]]
			cor_texto = Color.WHITE
	_pintar_tudo(_mapa_retro, cores)
	if passo >= RETROCESSO.size():
		texto = "Solução!"
		cor_texto = VERDE
	_placa_retro.escrever([{"t": "Passo %d" % passo, "tam": 46, "cor": CLARO}, {"t": texto, "tam": 50, "forte": true, "cor": cor_texto}])


# --- Quem escolher primeiro ---

func _criar_ordem() -> void:
	_abrir(E_ORDEM)
	_titulo("Quem escolher primeiro", 24.0, Vector3(0, 31, -10))
	_mapa_ordem = _mapa(Vector3(-8, 17, -8), 1.25, true)
	_pintar_tudo(_mapa_ordem, {"AO": 0, "TN": 1})
	_atualizar_dominios(_mapa_ordem)
	_placa([{"t": "Menos valores sobrando", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "Decida primeiro: se não houver saída, você descobre logo", "tam": 38}], 22.0, Vector3(27, 23, -6), {"altura": 270, "centro": true, "borda": AMARELO})
	_placa([{"t": "Empate", "tam": 46, "forte": true, "cor": VIOLETA}, {"t": "A que tem mais vizinhas sem valor", "tam": 40}], 22.0, Vector3(27, 14, -6), {"altura": 210, "centro": true, "borda": VIOLETA})
	_placa([{"t": "Valor", "tam": 46, "forte": true, "cor": VERDE}, {"t": "O que menos atrapalha as vizinhas", "tam": 40}], 22.0, Vector3(27, 6, -6), {"altura": 210, "centro": true, "borda": VERDE})


func _animar_ordem(dt: float) -> void:
	if not ordem_vista:
		return
	_ordem_tempo += dt
	var ordem := ["AM", "Q", "NGS", "V", "T"]
	var n := mini(int(_ordem_tempo / 1.4) + 1, ordem.size())
	var cores := {"AO": 0, "TN": 1}
	for k in n:
		cores[ordem[k]] = SOLUCAO[ordem[k]]
	if cores.size() != _mapa_ordem.cores.size():
		_pintar_tudo(_mapa_ordem, cores)
		_atualizar_dominios(_mapa_ordem)


# --- Voltar para o lugar certo ---

func _criar_voltar() -> void:
	_abrir(E_VOLTAR)
	_titulo("Voltar para o lugar certo", 26.0, Vector3(0, 31, -10))
	var m := _mapa(Vector3(-8, 17, -8), 1.25)
	_pintar_tudo(m, {"Q": 0, "NGS": 1, "V": 2, "T": 0})
	var am: Vector3 = m.centros["AM"]
	_titulo("Sem cor!", 6.0, am + Vector3(0, -1.8, 1), VERMELHO)
	_objeto(_cilindro_entre(am + Vector3(1, -2, 1), m.centros["T"] + Vector3(0, 1.5, 1), 0.18, Kit.luz(VERMELHO, 1.2)))
	_titulo("Trocar a Tasmânia: não ajuda", 16.0, m.centros["T"] + Vector3(-9, -1, 1), VERMELHO)
	_objeto(_cilindro_entre(am + Vector3(1.5, 0, 1), m.centros["V"] + Vector3(0, 0, 1), 0.18, Kit.luz(VERDE, 1.2)))
	_placa([{"t": "Conjunto de conflito", "tam": 48, "forte": true, "cor": AMARELO}, {"t": "Q, NGS e V causaram o problema", "tam": 42}], 22.0, Vector3(27, 22, -6), {"altura": 230, "centro": true, "borda": AMARELO})
	_placa([{"t": "Aprender com o erro", "tam": 48, "forte": true, "cor": VERDE}, {"t": "Guardar a combinação que não funciona", "tam": 42}], 22.0, Vector3(27, 10, -6), {"altura": 230, "centro": true, "borda": VERDE})


# --- Lembra das oito rainhas? ---

## Igual ao tabuleiro do portal 4: as mesmas cores e as mesmas peças.
func _tabuleiro(centro: Vector3, casa: float) -> void:
	for lin in 8:
		for col in 8:
			var claro: bool = (lin + col) % 2 == 0
			_objeto(Kit.caixa(casa, casa, 0.4, Kit.solido(Color("#e4d4b5") if claro else Color("#4a3423"), 0, 0.7, 0), centro + Vector3((col - 3.5) * casa, (3.5 - lin) * casa, 0)))


func _peca_rainha(casa: float) -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.cilindro(0.2 * casa, 0.38 * casa, 0.6 * casa, Kit.solido(AMARELO, 0.7), Vector3(0, 0, 0.5), 12))
	g.add_child(Kit.esfera(0.2 * casa, Kit.luz(Color.WHITE, 1.3), Vector3(0, 0.42 * casa, 0.5), 10))
	return g


func _posicao_rainha(coluna: int, linha: int) -> Vector3:
	return RA_CENTRO + Vector3((coluna - 3.5) * RA_CASA, (linha - 4.5) * RA_CASA, 0)


static func ataques(estado: Array) -> int:
	var n := 0
	for a in estado.size():
		for b in range(a + 1, estado.size()):
			if estado[a] == estado[b] or absi(estado[a] - estado[b]) == b - a:
				n += 1
	return n


## Quantas rainhas atacariam a casa (coluna, linha), sem contar a da própria coluna.
static func conflitos(estado: Array, coluna: int, linha: int) -> int:
	var n := 0
	for b in estado.size():
		if b != coluna and (estado[b] == linha or absi(estado[b] - linha) == absi(b - coluna)):
			n += 1
	return n


func _criar_rainhas() -> void:
	_abrir(E_RAINHAS)
	_titulo("Lembra das oito rainhas?", 24.0, Vector3(0, 31, -10))
	_tabuleiro(RA_CENTRO, RA_CASA)
	rainhas.assign(RAINHAS_INICIO)
	for c in 8:
		var r := _peca_rainha(RA_CASA)
		_objeto(r)
		_ra_nos.append(r)
	for l in 8:
		var n := _numero("", 1.3, VERMELHO, Vector3.ZERO)
		_ra_numeros.append(n)
	_ra_seletor = Kit.caixa(RA_CASA, RA_CASA * 8, 0.2, Kit.luz(AMARELO, 0.6))
	(_ra_seletor.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	(_ra_seletor.material_override as StandardMaterial3D).albedo_color.a = 0.35
	_objeto(_ra_seletor)
	_placa_rainhas = _placa([""], 22.0, Vector3(25, 21, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_placa([{"t": "Conflitos mínimos", "tam": 50, "forte": true, "cor": VERDE}, {"t": "Escolha uma rainha em conflito e leve-a para a casa com menos ataques", "tam": 40}], 22.0, Vector3(25, 9, -6), {"altura": 280, "centro": true, "borda": VERDE})
	_atualizar_rainhas()


func _atualizar_rainhas() -> void:
	for c in 8:
		_ra_nos[c].position = _posicao_rainha(c, rainhas[c])
	_ra_seletor.position = RA_CENTRO + Vector3((ra_col - 3.5) * RA_CASA, 0, 0.35)
	for l in 8:
		var n := _ra_numeros[l]
		var linha := l + 1
		n.position = _posicao_rainha(ra_col, linha) + Vector3(0.9, -0.9, 0.9)
		n.text = str(conflitos(rainhas, ra_col, linha))
		n.modulate = VERDE if conflitos(rainhas, ra_col, linha) == 0 else VERMELHO
	var a := ataques(rainhas)
	_placa_rainhas.escrever([
		{"t": "Pares em ataque: %d" % a, "tam": 58, "forte": true, "cor": VERDE if a == 0 else VERMELHO},
		{"t": "Coluna %d: rainha na linha %d" % [ra_col + 1, rainhas[ra_col]], "tam": 46},
	])


func _tecla_rainhas(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			ra_col = posmod(ra_col - 1, 8)
		KEY_RIGHT, KEY_D:
			ra_col = posmod(ra_col + 1, 8)
		KEY_UP, KEY_W:
			rainhas[ra_col] = mini(8, rainhas[ra_col] + 1)
		KEY_DOWN, KEY_S:
			rainhas[ra_col] = maxi(1, rainhas[ra_col] - 1)
		_:
			return false
	_atualizar_rainhas()
	return ataques(rainhas) == 0


## Para o teste automático: o próximo movimento de conflito mínimo que leva a uma solução, como [coluna, linha].
func proximo_movimento_rainhas() -> Array:
	var caminho := _busca_min_conflitos(rainhas, 3)
	return caminho[0] if not caminho.is_empty() else []


func _busca_min_conflitos(estado: Array, prof: int) -> Array:
	if ataques(estado) == 0:
		return []
	if prof == 0:
		return [null]
	for col in 8:
		if conflitos(estado, col, estado[col]) == 0:
			continue
		var menor := 99
		for l in range(1, 9):
			menor = mini(menor, conflitos(estado, col, l))
		for l in range(1, 9):
			if l == estado[col] or conflitos(estado, col, l) != menor:
				continue
			var novo := estado.duplicate()
			novo[col] = l
			var resto := _busca_min_conflitos(novo, prof - 1)
			if resto.is_empty() or resto[0] != null:
				var r: Array = [[col, l]]
				r.append_array(resto)
				return r
	return [null]


# --- Consertar ---

func _criar_consertar() -> void:
	_abrir(E_CONSERTAR)
	_titulo("Consertar em vez de recomeçar", 30.0, Vector3(0, 31, -10))
	_placa([{"t": "1994", "tam": 60, "forte": true, "cor": AMARELO}, {"t": "3 milhões de rainhas em menos de um minuto", "tam": 44}], 23.0, Vector3(-26, 19, -6), {"altura": 260, "centro": true, "borda": AMARELO})
	_placa([{"t": "Telescópio Hubble", "tam": 52, "forte": true, "cor": AZUL}, {"t": "Segundo o livro, a técnica ajudou a programar as observações", "tam": 42}], 23.0, Vector3(0, 19, -6), {"altura": 280, "centro": true, "borda": AZUL})
	_placa([{"t": "Escala de voos", "tam": 52, "forte": true, "cor": VERDE}, {"t": "Uma tempestade? Conserte com poucas mudanças", "tam": 42}], 23.0, Vector3(26, 19, -6), {"altura": 260, "centro": true, "borda": VERDE})
	for i in 6:
		_objeto(Kit.caixa(5.0, 1.4, 0.6, Kit.solido(AZUL if i != 3 else LARANJA, 0.4), Vector3(14 + (i % 3) * 6.0, 7 + int(i / 3.0) * 2.5, -8)))


# --- A forma do problema ---

func _criar_estrutura() -> void:
	_abrir(E_ESTRUTURA)
	_titulo("A forma do problema", 22.0, Vector3(0, 31, -10))
	_grafo(Vector3(-22, 17, -8), 0.95)
	_titulo("Inteiro: a Tasmânia já está separada", 22.0, Vector3(-24, 4.5, -7), CLARO)
	_grafo(Vector3(10, 17, -8), 0.95, ["AM"])
	_titulo("Sem AM: virou uma árvore", 18.0, Vector3(8, 4.5, -7), VERDE)
	_placa([{"t": "80 variáveis de sim ou não", "tam": 52, "forte": true, "cor": AMARELO}, {"t": "Inteiras: mais que a idade do universo. Em 4 grupos: menos de 1 segundo", "tam": 44}], 22.0, Vector3(28, 25, -6), {"altura": 330, "centro": true, "borda": AMARELO})


# --- O que mudou desde o livro ---

func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Aprender com os erros", "tam": 52, "forte": true, "cor": VERDE}, {"t": "O coração dos solucionadores modernos de lógica", "tam": 42}], 23.0, Vector3(-26, 19, -6), {"altura": 260, "centro": true, "borda": VERDE})
	_placa([{"t": "OR-Tools, do Google", "tam": 52, "forte": true, "cor": AZUL}, {"t": "A maior parte dos ouros do MiniZinc Challenge nos últimos anos", "tam": 42}], 23.0, Vector3(0, 19, -6), {"altura": 280, "centro": true, "borda": AZUL})
	_placa([{"t": "Quatro cores", "tam": 52, "forte": true, "cor": AMARELO}, {"t": "Provado em 1976 com computador. Em 2005, prova conferida por um programa.", "tam": 40}], 23.0, Vector3(26, 19, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	var m := _mapa(Vector3(2, 9, -8), 0.55, false, false)
	_pintar_tudo(m, SOLUCAO)


# --- Fim ---

func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("Todas as regras cumpridas", 26.0, Vector3(0, 31, -10))
	var m := _mapa(Vector3(-8, 17, -8), 1.25)
	_pintar_tudo(m, SOLUCAO)
	_placa([{"t": "E se as variáveis forem só verdadeiro ou falso, e as regras forem frases?", "tam": 46, "forte": true, "cor": VERMELHO}], 22.0, Vector3(27, 15, -6), {"altura": 300, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_ORDEM:
		ordem_vista = true


func texto_desafio(indice: int) -> String:
	match indice:
		E_AUSTRALIA:
			return _texto_australia()
		E_SUDOKU:
			return _texto_sudoku()
		E_RAINHAS:
			return "Pares em ataque: %d. Coluna %d.\n← e →: coluna. ↑ e ↓: mover a rainha. Os números dizem quantas rainhas atacariam cada casa." % [ataques(rainhas), ra_col + 1]
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_AUSTRALIA:
			return _tecla_australia(tecla)
		E_SUDOKU:
			return _tecla_sudoku(tecla)
		E_RAINHAS:
			return _tecla_rainhas(tecla)
	return false


func atualizar(dt: float, _t: float, jornada: Node) -> void:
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
	match _indice:
		E_PROPAGACAO:
			_animar_propagacao(na)
		E_ARCO:
			_animar_arco(na)
		E_RETROCESSO:
			_animar_retrocesso(na)
		E_ORDEM:
			_animar_ordem(dt)

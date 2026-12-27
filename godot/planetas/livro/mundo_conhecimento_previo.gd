class_name MundoConhecimentoPrevio
extends MundoEstacoes
## Planeta do livro, portal 19: você é uma hipótese, que é esticada, cortada e testada.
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
const E_LOGICA := 1
const E_AJUSTAR := 2
const E_VERSOES := 3
const E_LIMITES := 4
const E_VIAJANTE := 5
const E_PAPEIS := 6
const E_EXPLICAR := 7
const E_CUSTO := 8
const E_RELEVANCIA := 9
const E_COBRE := 10
const E_RELACOES := 11
const E_AVO := 12
const E_INVERSA := 13
const E_DESCOBERTAS := 14
const E_HOJE := 15
const E_FIM := 16

## Esticar e cortar: os exemplos chegam nesta ordem, em um quadro de 8 por 6 (exemplo inventado).
const AJ_COLUNAS := 8
const AJ_LINHAS := 6
const AJ_EXEMPLOS: Array = [[Vector2i(2, 2), true], [Vector2i(5, 3), true], [Vector2i(4, 4), false], [Vector2i(1, 2), false], [Vector2i(3, 0), true]]
const AJ_LADOS: Array[String] = ["esquerdo", "direito", "de baixo", "de cima"]

## Espaço de versões: todos os retângulos de um quadro de 6 por 5. São 315, e 108 contêm o primeiro exemplo.
const VE_COLUNAS := 6
const VE_LINHAS := 5
const VE_INICIO := Vector2i(2, 2)
const VE_ALVO: Array[int] = [1, 3, 1, 3] ## x inicial, x final, y inicial, y final.

## As seis medições de condutância do livro. A sétima é inventada e só aparece para desfazer a coincidência.
const COLUNAS: Array[String] = ["Massa", "Temperatura", "Material", "Tamanho"]
const MEDICOES: Array = [
	["12", "26", "Cobre", "3", "0,59"],
	["12", "100", "Cobre", "3", "0,57"],
	["24", "26", "Cobre", "6", "0,59"],
	["12", "26", "Chumbo", "2", "0,05"],
	["12", "100", "Chumbo", "2", "0,04"],
	["24", "26", "Chumbo", "4", "0,05"],
]
const MEDICAO_NOVA: Array = ["18", "26", "Chumbo", "3", "0,05"]

## Família inventada de 20 pessoas, com a mesma forma da árvore do livro: [pai, mãe, filhos].
const FAMILIA: Array = [
	["Abel", "Bia", ["Elsa", "Lia"]],
	["Caio", "Dora", ["Gina"]],
	["Fred", "Elsa", ["Hugo", "Iara", "Leo", "Nilo"]],
	["Hugo", "Gina", ["Otto", "Rui"]],
	["João", "Iara", ["Téo", "Vera"]],
	["Leo", "Mel", ["Bela", "Zoe"]],
]
## Condições de cada passo: [relação, primeira pessoa, segunda pessoa].
const CONDICOES: Array = [
	[["mae", "x", "z"], ["pai", "x", "y"], ["pai_ou_mae", "x", "z"], ["pai", "x", "z"]],
	[["casado", "z", "y"], ["mae", "z", "y"], ["pai", "z", "y"], ["pai_ou_mae", "z", "y"]],
]
const BOAS: Array[int] = [3, 3]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		# Uma moldura elástica com um núcleo aceso: a hipótese e o que ela já sabe.
		var h := Node3D.new()
		var borda := Kit.luz(MundoConhecimentoPrevio.AMARELO, 1.3)
		for lado in [-1.0, 1.0]:
			h.add_child(Kit.caixa(0.18, 2.3, 0.18, borda, Vector3(lado * 1.2, 0, 0)))
			h.add_child(Kit.caixa(2.58, 0.18, 0.18, borda, Vector3(0, lado * 1.15, 0)))
		h.add_child(Kit.esfera(0.45, Kit.luz(MundoConhecimentoPrevio.VERDE, 1.6), Vector3.ZERO, 14))
		formas["hipotese"] = h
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
		var k := 0.2 + 0.8 * smoothstep(0.0, 1.0, pop)
		f.scale = Vector3(k * (1.0 + 0.14 * sin(t * 1.8)), k * (1.0 - 0.14 * sin(t * 1.8)), k)
		f.rotation.y = sin(t * 0.9) * 0.5


var _indice := 0

# Esticar e cortar.
var aj_ret: Array[int] = [1, 3, 1, 4] ## x inicial, x final, y inicial, y final.
var aj_vistos := 1
var aj_lado := 0
var aj_aviso := ""
var _aj_grupo: Node3D
var _placa_aj: Placa

# Espaço de versões.
var ve_hipoteses: Array = []
var ve_cursor := VE_INICIO
var ve_perguntas := {}
var ve_aviso := ""
var _ve_casas := {}
var _ve_materiais := {}
var _ve_mira: Node3D
var _ve_marcas: Node3D
var _placa_ve: Placa

# Cobre.
var co_ligadas: Array[bool] = [false, false, false, false]
var co_sel := 0
var co_nova := false
var co_aviso := ""
var _co_grupo: Node3D
var _placa_co: Placa

# Avô.
var av_passo := 0
var av_sel := 0
var av_aviso := ""
var _av_relacoes := {}
var _av_pessoas: Array[String] = []
var _av_grupo: Node3D
var _placa_av: Placa

# Previsões.
var _viajante_previu := false
var _custo_previu := false
var _viajante_depois: Node3D
var _custo_depois: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	var recuo: Array[float] = []
	for i in def["estacoes"].size():
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
		recuo.append(46.0 if i in [E_AJUSTAR, E_VERSOES, E_COBRE, E_AVO] else 44.0)
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()
	_preparar_versoes()
	_preparar_familia()

	_criar_pergunta()
	_criar_logica()
	_criar_ajustar()
	_criar_versoes()
	_criar_limites()
	_criar_viajante()
	_criar_papeis()
	_criar_explicar()
	_criar_custo()
	_criar_relevancia()
	_criar_cobre()
	_criar_relacoes()
	_criar_avo()
	_criar_inversa()
	_criar_descobertas()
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


func _cilindro_entre(a: Vector3, b: Vector3, raio: float, material: Material) -> MeshInstance3D:
	var v := b - a
	var m := Kit.cilindro(raio, raio, v.length(), material, (a + b) / 2.0, 8)
	m.basis = Basis(Quaternion(Vector3.UP, v.normalized()))
	return m


func _seta(a: Vector3, b: Vector3, cor: Color, raio := 0.13) -> Node3D:
	var g := Node3D.new()
	var mat := Kit.luz(cor, 1.3)
	g.add_child(_cilindro_entre(a, b, raio, mat))
	var d := (b - a).normalized()
	var lado := Vector3(-d.y, d.x, 0)
	g.add_child(_cilindro_entre(b, b - d * 1.0 + lado * 0.6, raio, mat))
	g.add_child(_cilindro_entre(b, b - d * 1.0 - lado * 0.6, raio, mat))
	_objeto(g)
	return g


func _escondido() -> Node3D:
	var g := Node3D.new()
	_pai.add_child(g)
	return g


func _limpar(g: Node3D) -> void:
	for c in g.get_children():
		g.remove_child(c)
		c.queue_free()


# --- Pergunta e lógica ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Aprender já sabendo", 22.0, Vector3(0, 31, -10))
	_carta("Até aqui", "começar do zero", Vector3(-20, 20, -6), CLARO, 18.0)
	_seta(Vector3(-9, 20, -6), Vector3(9, 20, -6), AMARELO)
	_carta("Neste portal", "somar o que já se sabe", Vector3(20, 20, -6), VERDE, 18.0)
	_placa([{"t": "E se o agente já souber alguma coisa antes de aprender?", "tam": 42, "forte": true, "cor": VERMELHO}], 32.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


func _criar_logica() -> void:
	_abrir(E_LOGICA)
	_titulo("Um palpite escrito em lógica", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Vou esperar ⇔ há alguns clientes", "tam": 46, "forte": true, "cor": AMARELO}], 34.0, Vector3(0, 23.5, -6), {"altura": 150, "centro": true, "borda": AMARELO})
	_carta("Falso negativo", "ela disse não, mas era sim", Vector3(-18, 15, -6), VERDE, 24.0)
	_carta("Falso positivo", "ela disse sim, mas era não", Vector3(18, 15, -6), VERMELHO, 24.0)
	_texto("conserto: aceitar mais", 1.2, VERDE, Vector3(-18, 8.5, -6.5))
	_texto("conserto: aceitar menos", 1.2, VERMELHO, Vector3(18, 8.5, -6.5))


# --- Esticar e cortar (desafio) ---

func dentro(r: Array, p: Vector2i) -> bool:
	return p.x >= r[0] and p.x <= r[1] and p.y >= r[2] and p.y <= r[3]


## O índice do primeiro exemplo já visto que a hipótese erra, ou -1.
func erro_do_ajuste() -> int:
	for i in aj_vistos:
		if dentro(aj_ret, AJ_EXEMPLOS[i][0]) != AJ_EXEMPLOS[i][1]:
			return i
	return -1


func _pos_aj(p: Vector2) -> Vector3:
	return Vector3(-26.0 + p.x * 2.8, 5.0 + p.y * 2.8, -8)


func _criar_ajustar() -> void:
	_abrir(E_AJUSTAR)
	_titulo("Esticar e cortar", 18.0, Vector3(0, 31, -10))
	var casas := []
	for x in AJ_COLUNAS:
		for y in AJ_LINHAS:
			casas.append(Transform3D(Basis(), _pos_aj(Vector2(x, y)) + Vector3(0, 0, -0.5)))
	var forma := BoxMesh.new()
	forma.size = Vector3(2.55, 2.55, 0.2)
	_objeto(Kit.multidao(forma, Kit.solido(ESCURO, 0.1, 0.8, 0.0), casas))
	_aj_grupo = Node3D.new()
	_pai.add_child(_aj_grupo)
	_placa_aj = _placa([""], 18.0, Vector3(22, 12.5, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_atualizar_aj()


func _atualizar_aj() -> void:
	_limpar(_aj_grupo)
	var a := _pos_aj(Vector2(aj_ret[0] - 0.5, aj_ret[2] - 0.5))
	var b := _pos_aj(Vector2(aj_ret[1] + 0.5, aj_ret[3] + 0.5))
	var meio := (a + b) / 2.0
	var tam := b - a
	var vidro := Kit.solido(Color(AMARELO, 0.22), 0.0, 0.6, 0.0)
	vidro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_aj_grupo.add_child(Kit.caixa(tam.x, tam.y, 0.1, vidro, meio + Vector3(0, 0, 0.1)))
	for lado in 4:
		var escolhido := lado == aj_lado
		var m := Kit.luz(Color.WHITE if escolhido else AMARELO, 2.0 if escolhido else 0.9)
		var e := 0.5 if escolhido else 0.25
		match lado:
			0, 1:
				_aj_grupo.add_child(Kit.caixa(e, tam.y + e, 0.4, m, Vector3(a.x if lado == 0 else b.x, meio.y, a.z + 0.3)))
			2, 3:
				_aj_grupo.add_child(Kit.caixa(tam.x + e, e, 0.4, m, Vector3(meio.x, a.y if lado == 2 else b.y, a.z + 0.3)))
	var errado := erro_do_ajuste()
	for i in aj_vistos:
		var sim: bool = AJ_EXEMPLOS[i][1]
		var p := _pos_aj(Vector2(AJ_EXEMPLOS[i][0])) + Vector3(0, 0, 0.9)
		_aj_grupo.add_child(Kit.esfera(0.85, Kit.solido((VERDE if sim else VERMELHO).darkened(0.35), 0.3, 0.5, 0.0), p, 14))
		var sinal := Kit.rotulo("SIM" if sim else "NÃO", 1.0, Color.WHITE)
		sinal.pixel_size = 0.8 / 96.0
		sinal.position = p + Vector3(0, 0, 1.1)
		_aj_grupo.add_child(sinal)
		if i == errado:
			_aj_grupo.add_child(Kit.anel(1.35, 0.14, Kit.luz(Color.WHITE, 1.8), p))
	_escrever(_placa_aj, [
		{"t": Idioma.t("Exemplo %d de %d") % [aj_vistos, AJ_EXEMPLOS.size()], "tam": 47, "forte": true, "cor": AMARELO},
		{"t": Idioma.t("Lado %s") % Idioma.t(AJ_LADOS[aj_lado]), "tam": 47, "forte": true},
		{"t": "verde: precisa ficar dentro", "tam": 38, "cor": VERDE},
		{"t": "vermelho: precisa ficar fora", "tam": 38, "cor": VERMELHO},
		{"t": "Exemplo inventado", "tam": 33, "cor": CLARO},
	])


func _mover_lado(estica: bool) -> void:
	var passo := 1 if estica else -1
	match aj_lado:
		0:
			aj_ret[0] = clampi(aj_ret[0] - passo, 0, aj_ret[1])
		1:
			aj_ret[1] = clampi(aj_ret[1] + passo, aj_ret[0], AJ_COLUNAS - 1)
		2:
			aj_ret[2] = clampi(aj_ret[2] - passo, 0, aj_ret[3])
		3:
			aj_ret[3] = clampi(aj_ret[3] + passo, aj_ret[2], AJ_LINHAS - 1)


func _tecla_aj(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			aj_lado = posmod(aj_lado - 1, 4)
		KEY_RIGHT, KEY_D:
			aj_lado = posmod(aj_lado + 1, 4)
		KEY_UP, KEY_W:
			_mover_lado(true)
		KEY_DOWN, KEY_S:
			_mover_lado(false)
		KEY_ENTER, KEY_KP_ENTER:
			var e := erro_do_ajuste()
			if e >= 0:
				aj_aviso = Idioma.t("Ainda não: o exemplo com o anel branco é um falso negativo. Estique a hipótese até ele.") if AJ_EXEMPLOS[e][1] else Idioma.t("Ainda não: o exemplo com o anel branco é um falso positivo. Corte a hipótese até ele ficar de fora.")
				efeito.emit("erro")
			else:
				if aj_vistos == AJ_EXEMPLOS.size():
					_atualizar_aj()
					return true
				aj_vistos += 1
				efeito.emit("acerto")
				if erro_do_ajuste() < 0:
					aj_aviso = Idioma.t("O exemplo novo já concorda com a hipótese: não é preciso mudar nada. Enter para o próximo.")
				elif AJ_EXEMPLOS[aj_vistos - 1][1]:
					aj_aviso = Idioma.t("Chegou um sim que ficou de fora. Generalize: estique um lado.")
				else:
					aj_aviso = Idioma.t("Chegou um não que ficou dentro. Especialize: corte um lado.")
		_:
			return false
	_atualizar_aj()
	return false


func _texto_aj() -> String:
	var fim := aj_aviso if aj_aviso != "" else Idioma.t("← e →: escolher o lado. ↑: esticar. ↓: cortar. Enter: testar.")
	return Idioma.t("Deixe os verdes dentro e os vermelhos fora. Enter testa e traz o próximo exemplo.") + "\n" + fim


# --- Espaço de versões (desafio) ---

func _preparar_versoes() -> void:
	for a in VE_COLUNAS:
		for b in range(a, VE_COLUNAS):
			for c in VE_LINHAS:
				for d in range(c, VE_LINHAS):
					if dentro([a, b, c, d], VE_INICIO):
						ve_hipoteses.append([a, b, c, d])
	ve_perguntas[VE_INICIO] = true


## Quantas das hipóteses que restam dizem sim para a casa.
func votos(p: Vector2i) -> int:
	var n := 0
	for h in ve_hipoteses:
		if dentro(h, p):
			n += 1
	return n


func _pos_ve(p: Vector2i) -> Vector3:
	return Vector3(-25.0 + p.x * 3.4, 5.0 + p.y * 3.4, -8)


func _criar_versoes() -> void:
	_abrir(E_VERSOES)
	_titulo("Guardar todas as hipóteses", 24.0, Vector3(0, 31, -10))
	for x in VE_COLUNAS:
		for y in VE_LINHAS:
			var p := Vector2i(x, y)
			var m := Kit.solido(ESCURO, 0.3, 0.7, 0.0)
			_ve_materiais[p] = m
			_ve_casas[p] = _objeto(Kit.caixa(3.15, 3.15, 0.5, m, _pos_ve(p)))
	_ve_marcas = Node3D.new()
	_pai.add_child(_ve_marcas)
	_ve_mira = Node3D.new()
	var branco := Kit.luz(Color.WHITE, 1.8)
	for lado in [-1.0, 1.0]:
		_ve_mira.add_child(Kit.caixa(0.3, 3.6, 0.3, branco, Vector3(lado * 1.7, 0, 0.5)))
		_ve_mira.add_child(Kit.caixa(3.6, 0.3, 0.3, branco, Vector3(0, lado * 1.7, 0.5)))
	_pai.add_child(_ve_mira)
	_placa_ve = _placa([""], 18.0, Vector3(22, 12.5, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_ve()


func _atualizar_ve() -> void:
	var total := ve_hipoteses.size()
	for p in _ve_materiais:
		var v := votos(p)
		var cor := ESCURO
		if v == total:
			cor = VERDE.darkened(0.45)
		elif v > 0:
			cor = AMARELO.darkened(0.65 - 0.4 * (1.0 - absf(2.0 * v / total - 1.0)))
		var m: StandardMaterial3D = _ve_materiais[p]
		m.albedo_color = cor
		m.emission = cor
	_ve_mira.position = _pos_ve(ve_cursor)
	_limpar(_ve_marcas)
	for p in ve_perguntas:
		var r := Kit.rotulo("SIM" if dentro(VE_ALVO, p) else "NÃO", 1.0, Color.WHITE)
		r.pixel_size = 1.3 / 96.0
		r.position = _pos_ve(p) + Vector3(0, 0, 0.8)
		_ve_marcas.add_child(r)
	_escrever(_placa_ve, [
		{"t": Idioma.t("Hipóteses vivas: %d") % total, "tam": 52, "forte": true, "cor": AMARELO},
		{"t": Idioma.t("Perguntas feitas: %d") % (ve_perguntas.size() - 1), "tam": 45},
		{"t": Idioma.t("Nesta casa: %d sim, %d não") % [votos(ve_cursor), total - votos(ve_cursor)], "tam": 42, "cor": CLARO},
		{"t": "verde: todas dizem sim", "tam": 35, "cor": VERDE},
		{"t": "amarelo: elas discordam", "tam": 35, "cor": AMARELO},
	])


func _tecla_ve(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			ve_cursor.x = maxi(0, ve_cursor.x - 1)
		KEY_RIGHT, KEY_D:
			ve_cursor.x = mini(VE_COLUNAS - 1, ve_cursor.x + 1)
		KEY_UP, KEY_W:
			ve_cursor.y = mini(VE_LINHAS - 1, ve_cursor.y + 1)
		KEY_DOWN, KEY_S:
			ve_cursor.y = maxi(0, ve_cursor.y - 1)
		KEY_ENTER, KEY_KP_ENTER:
			var antes := ve_hipoteses.size()
			var v := votos(ve_cursor)
			if v == antes or v == 0:
				ve_aviso = Idioma.t("Aqui todas já dizem sim: a pergunta não elimina ninguém. Procure uma casa amarela.") if v == antes else Idioma.t("Aqui todas já dizem não: a pergunta não elimina ninguém. Procure uma casa amarela.")
				efeito.emit("erro")
			else:
				var sim := dentro(VE_ALVO, ve_cursor)
				ve_perguntas[ve_cursor] = sim
				ve_hipoteses = ve_hipoteses.filter(func(h): return dentro(h, ve_cursor) == sim)
				ve_aviso = Idioma.t("A resposta foi %s: de %d hipóteses, sobraram %d.") % [Idioma.t("SIM" if sim else "NÃO"), antes, ve_hipoteses.size()]
				efeito.emit("acerto")
				if ve_hipoteses.size() == 1:
					_atualizar_ve()
					return true
		_:
			return false
	_atualizar_ve()
	return false


func _texto_ve() -> String:
	var fim := ve_aviso if ve_aviso != "" else Idioma.t("Setas: mover. Enter: perguntar esta casa.")
	return Idioma.t("Pergunte até sobrar uma hipótese só.") + "\n" + fim


# --- Limites, viajante e papéis ---

func _criar_limites() -> void:
	_abrir(E_LIMITES)
	_titulo("Dois limites e um defeito", 24.0, Vector3(0, 31, -10))
	# As mais gerais por fora, as mais específicas por dentro.
	for r in [[26.0, 18.0, AZUL], [20.0, 13.0, AMARELO], [15.0, 9.0, AMARELO], [9.0, 5.0, VERDE]]:
		var m := Kit.luz(r[2], 1.2 if r[2] != AMARELO else 0.5)
		for lado in [-1.0, 1.0]:
			_objeto(Kit.caixa(0.25, r[1], 0.25, m, Vector3(-16 + lado * r[0] / 2.0, 15, -8)))
			_objeto(Kit.caixa(r[0], 0.25, 0.25, m, Vector3(-16, 15 + lado * r[1] / 2.0, -8)))
	_texto("a mais geral", 1.1, AZUL, Vector3(-16, 22.6, -7.5))
	_texto("a mais específica", 1.0, VERDE, Vector3(-16, 15, -7.5))
	_carta("Meta-DENDRAL, 1978", "regras de química publicadas", Vector3(18, 21, -6), VERDE, 22.0)
	_carta("O ponto fraco", "um exemplo errado esvazia tudo", Vector3(18, 10, -6), VERMELHO, 22.0)


func _boneco(pos: Vector3, cor: Color, escala := 1.0) -> void:
	_objeto(Kit.capsula(0.9 * escala, 1.8 * escala, Kit.solido(cor, 0.15, 0.6, 0.0), pos))
	_objeto(Kit.esfera(0.85 * escala, Kit.solido(Color("#e8c9a8"), 0.1, 0.7, 0.0), pos + Vector3(0, 2.7 * escala, 0), 16))


func _criar_viajante() -> void:
	_abrir(E_VIAJANTE)
	_titulo("Um exemplo só", 16.0, Vector3(0, 31, -10))
	_boneco(Vector3(-24, 9, -8), AZUL, 1.5)
	_boneco(Vector3(-13, 9, -8), VERDE, 1.5)
	_texto("viajante", 1.1, CLARO, Vector3(-24, 4.2, -7.5))
	_texto("Fernando", 1.1, CLARO, Vector3(-13, 4.2, -7.5))
	_placa([{"t": "Oi! Eu sou o Fernando.", "tam": 44, "forte": true}], 18.0, Vector3(-13, 20.5, -6), {"altura": 170, "centro": true, "borda": VERDE})
	_viajante_depois = _escondido()
	var antigo := _pai
	_pai = _viajante_depois
	_carta("País determina língua", "dá para generalizar", Vector3(16, 21, -6), VERDE, 22.0)
	_carta("País não determina nome", "não dá para generalizar", Vector3(16, 11, -6), VERMELHO, 22.0)
	_pai = antigo
	_viajante_depois.visible = false


func _criar_papeis() -> void:
	_abrir(E_PAPEIS)
	_titulo("Três jeitos de usar o que já se sabe", 32.0, Vector3(0, 31, -10))
	var jeitos := [["1. Explicar", "Zog, o lagarto e o espeto", LARANJA], ["2. Apontar o que importa", "o viajante e a língua", AZUL], ["3. Completar", "o estudante e o remédio", VIOLETA]]
	for i in 3:
		_carta(jeitos[i][0], jeitos[i][1], Vector3(-24 + i * 24.0, 21, -6), jeitos[i][2], 21.0)
	# O espeto do Zog.
	_objeto(_cilindro_entre(Vector3(-31, 8, -8), Vector3(-19, 11.5, -8), 0.2, Kit.solido(Color("#8a5a34"), 0.1, 0.8, 0.0)))
	_objeto(Kit.capsula(0.55, 2.0, Kit.solido(VERDE.darkened(0.3), 0.1, 0.7, 0.0), Vector3(-20, 11.3, -8))).rotation.z = 1.3
	_objeto(Kit.brilho(6.0, LARANJA, 0.8)).position = Vector3(-20, 7, -8)
	_texto("a mão fica longe do fogo", 1.0, CLARO, Vector3(-24, 3.8, -7.5))
	_seta(Vector3(-5, 9, -8), Vector3(5, 9, -8), AZUL)
	_texto("nacionalidade", 1.0, CLARO, Vector3(-5, 11, -7.5))
	_texto("língua", 1.0, CLARO, Vector3(6, 11, -7.5))
	_texto("doença + remédio = regra nova", 1.0, CLARO, Vector3(24, 9, -7.5))


# --- Explicar, custo e relevância ---

func _criar_explicar() -> void:
	_abrir(E_EXPLICAR)
	_titulo("Entender uma vez, usar sempre", 28.0, Vector3(0, 31, -10))
	# 136 passos: os 99 becos sem saída em vermelho e os 37 úteis em verde.
	var becos := []
	var uteis := []
	for i in 136:
		var t := Transform3D(Basis(), Vector3(-29 + (i % 17) * 1.35, 21.5 - int(i / 17.0) * 1.35, -8))
		(uteis if i >= 99 else becos).append(t)
	var forma := BoxMesh.new()
	forma.size = Vector3(1.0, 1.0, 0.4)
	_objeto(Kit.multidao(forma, Kit.solido(VERMELHO.darkened(0.2), 0.3, 0.6, 0.0), becos))
	_objeto(Kit.multidao(forma, Kit.solido(VERDE, 0.4, 0.6, 0.0), uteis))
	_texto("136 passos: 99 em becos sem saída", 1.1, CLARO, Vector3(-18, 8.6, -7))
	_carta("Decorar", "a derivada de X² é 2X", Vector3(17, 21, -6), VERMELHO, 22.0)
	_carta("Generalizar", "para qualquer u, a de u² é 2u", Vector3(17, 11, -6), VERDE, 22.0)


func _criar_custo() -> void:
	_abrir(E_CUSTO)
	_titulo("Regras demais", 16.0, Vector3(0, 31, -10))
	var regras := []
	for i in 60:
		regras.append(Transform3D(Basis(), Vector3(-29 + (i % 15) * 1.6, 9 + int(i / 15.0) * 3.6, -8)))
	var forma := BoxMesh.new()
	forma.size = Vector3(1.1, 2.8, 1.6)
	_objeto(Kit.multidao(forma, Kit.solido(VIOLETA.darkened(0.25), 0.15, 0.7, 0.0), regras))
	for i in 4:
		_objeto(Kit.caixa(24.5, 0.3, 2.0, Kit.solido(Color("#6b4a32"), 0.0, 0.8, 0.0), Vector3(-17.8, 7.4 + i * 3.6, -8)))
	_texto("a estante de regras guardadas", 1.1, CLARO, Vector3(-17.8, 5, -7))
	_custo_depois = _escondido()
	var antigo := _pai
	_pai = _custo_depois
	_carta("Pode ficar mais lento", "cada regra guardada é testada", Vector3(17, 21, -6), VERMELHO, 22.0)
	_carta("Vale guardar", "a que serve para muitos casos", Vector3(17, 11, -6), VERDE, 22.0)
	_pai = antigo
	_custo_depois.visible = false


func _criar_relevancia() -> void:
	_abrir(E_RELEVANCIA)
	_titulo("Saber o que importa", 20.0, Vector3(0, 31, -10))
	_carta("16 atributos", "65.536 combinações", Vector3(-19, 20, -6), VERMELHO, 22.0)
	_carta("Só 5 importam", "32 combinações", Vector3(19, 20, -6), VERDE, 22.0)
	for i in 16:
		var importa := i in [1, 4, 7, 10, 13]
		_objeto(Kit.caixa(1.5, 4.0 if importa else 2.2, 0.6, Kit.solido(VERDE if importa else ESCURO, 0.4 if importa else 0.05, 0.6, 0.0), Vector3(-17.2 + i * 2.3, 8, -8)))
	_texto("acesos: os atributos que determinam a resposta", 1.1, CLARO, Vector3(0, 4, -7))


# --- Cobre (desafio) ---

func medicoes() -> Array:
	return MEDICOES + [MEDICAO_NOVA] if co_nova else MEDICOES


## O primeiro par de amostras iguais nas colunas ligadas, mas com condutância diferente. Vazio se não houver.
func conflito(ligadas: Array) -> Array:
	var lista := medicoes()
	for i in lista.size():
		for j in range(i + 1, lista.size()):
			var iguais := true
			for c in COLUNAS.size():
				if ligadas[c] and lista[i][c] != lista[j][c]:
					iguais = false
			if iguais and lista[i][4] != lista[j][4]:
				return [i, j]
	return []


func _criar_cobre() -> void:
	_abrir(E_COBRE)
	_titulo("O que determina a condutância?", 28.0, Vector3(0, 31, -10))
	_co_grupo = Node3D.new()
	_pai.add_child(_co_grupo)
	_placa_co = _placa([""], 17.0, Vector3(23.5, 12.5, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_atualizar_co()


func _x_co(c: int) -> float:
	return -28.0 + c * 7.8


func _atualizar_co() -> void:
	_limpar(_co_grupo)
	var antigo := _pai
	_pai = _co_grupo
	var par := conflito(co_ligadas)
	for c in 5:
		var ligada: bool = c < 4 and co_ligadas[c]
		var cor := VERDE if ligada else (AMARELO if c == 4 else CLARO)
		_texto(COLUNAS[c] if c < 4 else "Condutância", 1.15, cor, Vector3(_x_co(c), 20.5, -7))
		if ligada:
			_objeto(Kit.caixa(7.2, 19.0, 0.1, Kit.solido(VERDE.darkened(0.72), 0.25, 0.8, 0.0), Vector3(_x_co(c), 12.4, -8.6)))
		if c == co_sel:
			_objeto(Kit.caixa(6.6, 0.35, 0.3, Kit.luz(Color.WHITE, 1.8), Vector3(_x_co(c), 19.2, -7.4)))
	var lista := medicoes()
	for i in lista.size():
		var y := 17.4 - i * 2.2
		var errada := i in par
		if errada:
			_objeto(Kit.caixa(38.6, 1.95, 0.1, Kit.solido(VERMELHO.darkened(0.7), 0.3, 0.8, 0.0), Vector3(-12.4, y, -8.3)))
		for c in 5:
			var apagada: bool = c < 4 and not co_ligadas[c] and not errada
			_texto(_valor_co(lista[i][c]), 1.05, Color("#8d95ad") if apagada else Color.WHITE, Vector3(_x_co(c), y, -7))
	_pai = antigo
	var n := co_ligadas.count(true)
	_escrever(_placa_co, [
		{"t": Idioma.t("Colunas ligadas: %d") % n, "tam": 50, "forte": true, "cor": AMARELO},
		{"t": "Há conflito" if not par.is_empty() else "Nenhum conflito", "tam": 50, "forte": true, "cor": VERMELHO if not par.is_empty() else VERDE},
		{"t": "conflito: iguais nas colunas ligadas, com condutância diferente", "tam": 35, "cor": CLARO},
	])


## Números com vírgula viram ponto em inglês. As palavras passam pela tradução.
func _valor_co(v: String) -> String:
	if v.contains(",") and Idioma.atual != "pt":
		return v.replace(",", ".")
	return Idioma.t(v)


func _tecla_co(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			co_sel = posmod(co_sel - 1, 4)
		KEY_RIGHT, KEY_D:
			co_sel = posmod(co_sel + 1, 4)
		KEY_UP, KEY_W, KEY_DOWN, KEY_S:
			co_ligadas[co_sel] = not co_ligadas[co_sel]
			co_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var par := conflito(co_ligadas)
			if not par.is_empty():
				co_aviso = Idioma.t("Ainda não: as duas amostras em vermelho são iguais nas colunas ligadas, mas a condutância é diferente. Falta uma coluna.")
				efeito.emit("erro")
			elif co_ligadas == [false, true, true, false]:
				_atualizar_co()
				return true
			elif co_ligadas == [false, true, false, true]:
				# Só acontece com as seis medições do livro: a nova cria um conflito aqui.
				co_nova = true
				co_aviso = Idioma.t("Também explica as seis! Mas é coincidência, e o livro não comenta. Chegou uma sétima amostra, inventada: chumbo do tamanho 3. Veja o conflito.")
				efeito.emit("erro")
			else:
				co_aviso = Idioma.t("Não há conflito, mas dá para explicar com menos colunas. Desligue uma e veja.")
				efeito.emit("erro")
		_:
			return false
	_atualizar_co()
	return false


func _texto_co() -> String:
	var fim := co_aviso if co_aviso != "" else Idioma.t("← e →: escolher a coluna. ↑ ou ↓: ligar e desligar. Enter: responder.")
	return Idioma.t("Ligue o menor grupo de colunas que explica a condutância.") + "\n" + fim


# --- Relações e avô (desafio) ---

func _criar_relacoes() -> void:
	_abrir(E_RELACOES)
	_titulo("Quando colunas não bastam", 26.0, Vector3(0, 31, -10))
	var pessoas := [[Vector3(-26, 19, -8), "X", AZUL], [Vector3(-16, 12.5, -8), "Z", CLARO], [Vector3(-6, 6.5, -8), "Y", VERDE]]
	for p in pessoas:
		_boneco(p[0], p[2])
		_texto(p[1], 1.6, Color.WHITE, p[0] + Vector3(-2.4, 1, 0.5))
	_seta(Vector3(-24, 19, -8), Vector3(-18, 15.5, -8), AMARELO)
	_seta(Vector3(-14, 12.5, -8), Vector3(-8, 9.5, -8), AMARELO)
	_texto("pai", 1.1, AMARELO, Vector3(-19.4, 18.6, -7.5))
	_texto("pai ou mãe", 1.1, AMARELO, Vector3(-7.5, 12.6, -7.5))
	_carta("Coluna", "uma característica de uma pessoa", Vector3(18, 21, -6), VERMELHO, 23.0)
	_carta("Relação", "liga duas pessoas ou mais", Vector3(18, 11, -6), VERDE, 23.0)


func _preparar_familia() -> void:
	var pai := {}
	var mae := {}
	var casado := {}
	var vistos := {}
	for casal in FAMILIA:
		casado[casal[0] + ">" + casal[1]] = true
		casado[casal[1] + ">" + casal[0]] = true
		vistos[casal[0]] = true
		vistos[casal[1]] = true
		for f in casal[2]:
			pai[casal[0] + ">" + f] = true
			mae[casal[1] + ">" + f] = true
			vistos[f] = true
	var ambos := pai.duplicate()
	ambos.merge(mae)
	_av_relacoes = {"pai": pai, "mae": mae, "pai_ou_mae": ambos, "casado": casado}
	for v in vistos:
		_av_pessoas.append(v)


## Quantos pares certos e errados uma regra aceita. A regra é uma lista de condições sobre x, y e z.
func cobertura(regra: Array) -> Vector2i:
	var certos := 0
	var errados := 0
	for x in _av_pessoas:
		for y in _av_pessoas:
			var avo := false
			var aceita := false
			for z in _av_pessoas:
				avo = avo or (_av_relacoes["pai"].has(x + ">" + z) and _av_relacoes["pai_ou_mae"].has(z + ">" + y))
				var quem := {"x": x, "y": y, "z": z}
				var vale := true
				for c in regra:
					vale = vale and _av_relacoes[c[0]].has(quem[c[1]] + ">" + quem[c[2]])
				aceita = aceita or vale
			if aceita:
				certos += int(avo)
				errados += int(not avo)
	return Vector2i(certos, errados)


func _regra_av(com_a_vista: bool) -> Array:
	var r := []
	for i in av_passo:
		r.append(CONDICOES[i][BOAS[i]])
	if com_a_vista and av_passo < CONDICOES.size():
		r.append(CONDICOES[av_passo][av_sel])
	return r


func _condicao(c: Array) -> String:
	var modelos := {"pai": "%s é pai de %s", "mae": "%s é mãe de %s", "pai_ou_mae": "%s é pai ou mãe de %s", "casado": "%s é casado com %s"}
	return Idioma.t(modelos[c[0]]) % [str(c[1]).to_upper(), str(c[2]).to_upper()]


func _criar_avo() -> void:
	_abrir(E_AVO)
	_titulo("Ensine o que é um avô", 22.0, Vector3(0, 31, -10))
	_av_grupo = Node3D.new()
	_pai.add_child(_av_grupo)
	_placa_av = _placa([""], 25.0, Vector3(17.5, 12.5, -6), {"altura": 600, "centro": true, "borda": AMARELO})
	_atualizar_av()


func _atualizar_av() -> void:
	_limpar(_av_grupo)
	var c := cobertura(_regra_av(true))
	# Os 400 pares: verdes são os certos, vermelhos os errados que a regra ainda aceita, e escuros os recusados.
	var grupos := {"certo": [], "perdido": [], "errado": [], "fora": []}
	for i in 400:
		var t := Transform3D(Basis(), Vector3(-29 + (i % 25) * 0.98, 19.8 - int(i / 25.0) * 0.95, -8))
		if i < 12:
			grupos["certo" if i < c.x else "perdido"].append(t)
		else:
			grupos["errado" if i - 12 < c.y else "fora"].append(t)
	var cores := {"certo": VERDE, "perdido": Color("#1f5c3c"), "errado": VERMELHO, "fora": ESCURO.darkened(0.35)}
	var forma := BoxMesh.new()
	forma.size = Vector3(0.78, 0.76, 0.4)
	for g in grupos:
		if not grupos[g].is_empty():
			_av_grupo.add_child(Kit.multidao(forma, Kit.solido(cores[g], 0.6 if g in ["certo", "errado"] else 0.1, 0.6, 0.0), grupos[g]))
	var antigo := _pai
	_pai = _av_grupo
	_texto("400 pares: verdes são avô e neto", 1.05, CLARO, Vector3(-17.2, 3.6, -7))
	_pai = antigo
	var linhas: Array = [{"t": "X é avô de Y se", "tam": 54, "forte": true, "cor": AMARELO}]
	for i in av_passo:
		linhas.append({"t": _condicao(CONDICOES[i][BOAS[i]]) + (" " + Idioma.t("e") if i < CONDICOES.size() - 1 else ""), "tam": 50, "forte": true, "cor": VERDE})
	if av_passo < CONDICOES.size():
		linhas.append({"t": "◄ " + _condicao(CONDICOES[av_passo][av_sel]) + " ►", "tam": 50, "forte": true})
	linhas.append({"t": Idioma.t("certos: %d de 12") % c.x, "tam": 46, "cor": VERDE})
	linhas.append({"t": Idioma.t("errados aceitos: %d") % c.y, "tam": 46, "cor": VERMELHO})
	linhas.append({"t": "Família inventada", "tam": 34, "cor": CLARO})
	_escrever(_placa_av, linhas)


func _tecla_av(tecla: Key) -> bool:
	if av_passo >= CONDICOES.size():
		return false
	match tecla:
		KEY_LEFT, KEY_A:
			av_sel = posmod(av_sel - 1, 4)
		KEY_RIGHT, KEY_D:
			av_sel = posmod(av_sel + 1, 4)
		KEY_ENTER, KEY_KP_ENTER:
			var c := cobertura(_regra_av(true))
			if av_sel == BOAS[av_passo]:
				av_passo += 1
				av_sel = 0
				efeito.emit("acerto")
				if av_passo == CONDICOES.size():
					_atualizar_av()
					return true
				av_aviso = Idioma.t("Isso: os 12 certos continuam, e sobram só %d errados. Falta uma condição para tirar esses.") % c.y
			else:
				if c.x < 12:
					av_aviso = Idioma.t("Ainda não: essa condição perde pares certos. Ficaram só %d de 12.") % c.x
				else:
					av_aviso = Idioma.t("Quase: mantém os 12 certos, mas aceita %d errados. Existe uma que aceita menos.") % c.y
				efeito.emit("erro")
		_:
			return false
	_atualizar_av()
	return false


func _texto_av() -> String:
	var fim := av_aviso if av_aviso != "" else Idioma.t("← e →: ver cada condição. Enter: acrescentar.")
	return Idioma.t("Mantenha os 12 certos e tire o maior número de errados.") + "\n" + fim


# --- Inversa, descobertas, hoje e fim ---

func _criar_inversa() -> void:
	_abrir(E_INVERSA)
	_titulo("A prova de trás para a frente", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Abel é avô de Hugo", "tam": 42, "forte": true}], 20.0, Vector3(-17, 6.5, -6), {"altura": 150, "centro": true, "borda": VERDE})
	_placa([{"t": "Abel é pai de Elsa", "tam": 42}], 17.0, Vector3(-26, 21, -6), {"altura": 160, "centro": true, "borda": CLARO})
	_placa([{"t": "qual regra faltava?", "tam": 42, "forte": true, "cor": AMARELO}], 17.0, Vector3(-7, 21, -6), {"altura": 160, "centro": true, "borda": AMARELO})
	_seta(Vector3(-19, 9.5, -7), Vector3(-25, 17.5, -7), AMARELO)
	_seta(Vector3(-15, 9.5, -7), Vector3(-9, 17.5, -7), AMARELO)
	_texto("a seta sobe: da conclusão para as causas", 1.05, CLARO, Vector3(-17, 25.5, -7))
	_carta("Palavra nova", "o programa inventa P: pai ou mãe", Vector3(19, 21, -6), VIOLETA, 22.0)
	_carta("Lembra do portal 7?", "a resolução juntava duas cartas", Vector3(19, 11, -6), AZUL, 22.0)


func _criar_descobertas() -> void:
	_abrir(E_DESCOBERTAS)
	_titulo("Regras que viraram ciência", 26.0, Vector3(0, 31, -10))
	# Uma hélice, como as das proteínas.
	var fita := PackedVector3Array()
	for i in 90:
		fita.append(Vector3(-25 + cos(i * 0.42) * 3.0, 6 + i * 0.19, -9 + sin(i * 0.42) * 3.0))
	_objeto(Kit.tubo(fita, 0.4, Kit.solido(AZUL, 0.35, 0.4, 0.1), 8))
	# O robô cientista.
	var metal := Kit.solido(Color("#aeb8cc"), 0.05, 0.35, 0.6)
	_objeto(Kit.caixa(6, 1.2, 4, metal, Vector3(-9, 7, -8)))
	_objeto(_cilindro_entre(Vector3(-9, 7.5, -8), Vector3(-11, 14, -8), 0.6, metal))
	_objeto(_cilindro_entre(Vector3(-11, 14, -8), Vector3(-5, 17, -8), 0.5, metal))
	_objeto(_cilindro_entre(Vector3(-5, 17, -8), Vector3(-4.4, 12.5, -8), 0.25, Kit.luz(VERDE, 1.2)))
	for p in [Vector3(-11, 14, -8), Vector3(-5, 17, -8)]:
		_objeto(Kit.esfera(0.95, Kit.solido(LARANJA, 0.2, 0.4, 0.2), p, 16))
	for i in 4:
		_objeto(Kit.cilindro(0.5, 0.4, 1.6, Kit.solido(VERDE, 0.4, 0.3, 0.0), Vector3(-6.4 + i * 1.5, 9.5, -7), 12))
	_carta("PROGOL", "regras de dobra das proteínas", Vector3(18, 21, -6), AZUL, 22.0)
	_carta("Adam, 2009", "um robô que fez ciência", Vector3(18, 11, -6), VERDE, 22.0)


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_carta("Lógica indutiva", "viva, com regras que se leem", Vector3(-24, 21, -6), VIOLETA, 21.0)
	_carta("AlphaFold", "Nobel de Química de 2024", Vector3(0, 21, -6), AZUL, 21.0)
	_carta("GPT-3, 2020", "tarefa nova com poucos exemplos", Vector3(24, 21, -6), VERDE, 21.0)
	_texto("o conhecimento prévio agora mora nos pesos da rede", 1.3, AMARELO, Vector3(0, 11, -6.5))


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O próximo passo", 18.0, Vector3(0, 31, -10))
	var cartas := [["Consertar", "esticar e cortar", AMARELO], ["Guardar todas", "perguntar onde discordam", VERDE], ["Explicar", "um caso vira regra", LARANJA], ["Relacionar", "regras sobre pessoas", AZUL]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E se os dados tiverem ruído, e nenhuma hipótese for certeza?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_AJUSTAR:
			return _texto_aj()
		E_VERSOES:
			return _texto_ve()
		E_COBRE:
			return _texto_co()
		E_AVO:
			return _texto_av()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_AJUSTAR:
			return _tecla_aj(tecla)
		E_VERSOES:
			return _tecla_ve(tecla)
		E_COBRE:
			return _tecla_co(tecla)
		E_AVO:
			return _tecla_av(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_VIAJANTE:
			_viajante_previu = true
		E_CUSTO:
			_custo_previu = true


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_viajante_depois.visible = _viajante_previu or _indice > E_VIAJANTE
	_custo_depois.visible = _custo_previu or _indice > E_CUSTO

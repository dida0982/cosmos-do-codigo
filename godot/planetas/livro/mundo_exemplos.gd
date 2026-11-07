class_name MundoExemplos
extends MundoEstacoes
## Planeta do livro, portal 18: você é um exemplo de treino.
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
const E_FORMAS := 1
const E_SUPERVISIONADA := 2
const E_RESTAURANTE := 3
const E_EXPRESSIVIDADE := 4
const E_ENTROPIA := 5
const E_ARVORE := 6
const E_SUPERADAPTACAO := 7
const E_GRAU := 8
const E_VALIDACAO := 9
const E_LINEARES := 10
const E_SEPARAR := 11
const E_REDES := 12
const E_VIZINHOS := 13
const E_AGRUPAMENTO := 14
const E_PRATICA := 15
const E_HOJE := 16
const E_FIM := 17

## As 12 noites do restaurante (figura 18.3 do livro). A última coluna é a resposta: vamos esperar?
const ATRIBUTOS: Array[String] = ["Alternativa", "Bar", "Sex/Sáb", "Faminto", "Clientes", "Preço", "Chovendo", "Reserva", "Tipo", "Espera"]
const NOITES: Array = [
	["Sim", "Não", "Não", "Sim", "Alguns", "$$$", "Não", "Sim", "Francês", "0-10", true],
	["Sim", "Não", "Não", "Sim", "Cheio", "$", "Não", "Não", "Tailandês", "30-60", false],
	["Não", "Sim", "Não", "Não", "Alguns", "$", "Não", "Não", "Hambúrguer", "0-10", true],
	["Sim", "Não", "Sim", "Sim", "Cheio", "$", "Sim", "Não", "Tailandês", "10-30", true],
	["Sim", "Não", "Sim", "Não", "Cheio", "$$$", "Não", "Sim", "Francês", ">60", false],
	["Não", "Sim", "Não", "Sim", "Alguns", "$$", "Sim", "Sim", "Italiano", "0-10", true],
	["Não", "Sim", "Não", "Não", "Nenhum", "$", "Sim", "Não", "Hambúrguer", "0-10", false],
	["Não", "Não", "Não", "Sim", "Alguns", "$$", "Sim", "Sim", "Tailandês", "0-10", true],
	["Não", "Sim", "Sim", "Não", "Cheio", "$", "Sim", "Não", "Hambúrguer", ">60", false],
	["Sim", "Sim", "Sim", "Sim", "Cheio", "$$$", "Não", "Sim", "Italiano", "10-30", false],
	["Não", "Não", "Não", "Não", "Nenhum", "$", "Não", "Não", "Tailandês", "0-10", false],
	["Sim", "Sim", "Sim", "Sim", "Cheio", "$", "Não", "Não", "Hambúrguer", "30-60", true],
]
const CLIENTES := 4

## Polinômios ajustados a 7 pontos de treino (exemplo inventado; contas no arquivo de fontes).
## Coeficientes em u = x / 14, do maior grau para o menor; erros quadráticos médios no treino e na validação.
const X_TREINO: Array[float] = [0.5, 2, 4, 6, 8, 10, 12.5]
const Y_TREINO: Array[float] = [4.08, -0.08, 4.96, 5.07, 7.32, 7.39, 10.08]
const X_VALIDA: Array[float] = [1.2, 3, 5, 7, 9, 11, 13.5]
const Y_VALIDA: Array[float] = [2.63, 2.98, 5.08, 5.93, 6.14, 7.25, 9.47]
const POLINOMIOS: Array = [
	[5.545714],
	[8.988125, 1.601945],
	[4.654514, 4.725784, 2.194879],
	[-28.232807, 44.187515, -9.653056, 3.172138],
	[305.685325, -593.289768, 376.293893, -75.877923, 5.947962],
	[-1059.401431, 2701.080908, -2509.126604, 1020.325412, -158.238704, 8.424987],
	[9614.727105, -26658.826157, 28515.932595, -14780.075273, 3788.588221, -415.854242, 14.727981],
]
const ERRO_TREINO: Array[float] = [2.96, 1.47, 1.43, 1.36, 0.94, 0.72, 0.0]
const ERRO_VALIDA: Array[float] = [2.21, 0.81, 0.97, 1.02, 2.25, 1.46, 12.77]

## As quatro entradas de dois bits. O primeiro problema é o E; o segundo, o OU exclusivo.
const BITS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1)]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var exemplo := Node3D.new()
		exemplo.add_child(Kit.caixa(1.8, 2.3, 0.15, Kit.solido(Color("#f4ecd8"), 0.1, 0.7, 0.0)))
		exemplo.add_child(Kit.caixa(1.3, 0.12, 0.17, Kit.luz(Color("#8a8f9e"), 0.6), Vector3(0, 0.6, 0.02)))
		exemplo.add_child(Kit.caixa(1.3, 0.12, 0.17, Kit.luz(Color("#8a8f9e"), 0.6), Vector3(0, 0.25, 0.02)))
		exemplo.add_child(Kit.esfera(0.32, Kit.luz(MundoExemplos.VERDE, 1.6), Vector3(0, -0.5, 0.12), 12))
		formas["exemplo"] = exemplo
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
		f.rotation.y = sin(t * 0.9) * 0.6


var _indice := 0

# Árvore.
var ar_passo := 0
var ar_sel := 0
var ar_raiz := -1
var ar_aviso := ""
var _ar_grupo: Node3D
var _placa_ar: Placa

# Grau.
var gr_grau := 0
var gr_aviso := ""
var _gr_curva: Node3D
var _placa_gr: Placa

# Separar.
var se_fase := 0
var se_angulo := 0
var se_desloca := 0
var se_aviso := ""
var _se_linha: MeshInstance3D
var _se_pontos: Array[MeshInstance3D] = []
var _se_rotulo: Label3D
var _placa_se: Placa
var _mat_sim := Kit.luz(VERDE, 1.4)
var _mat_nao := Kit.luz(VERMELHO, 1.2)

# Previsões.
var _expressividade_previu := false
var _agrupamento_previu := false
var _pratica_previu := false
var _expressividade_depois: Node3D
var _agrupamento_depois: Node3D
var _pratica_depois: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 18:
		vias.append({"p": Vector3(-561 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 44, 44, 44, 46, 44, 46, 44, 44, 46, 44, 44, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_formas()
	_criar_supervisionada()
	_criar_restaurante()
	_criar_expressividade()
	_criar_entropia()
	_criar_arvore()
	_criar_superadaptacao()
	_criar_grau()
	_criar_validacao()
	_criar_lineares()
	_criar_separar()
	_criar_redes()
	_criar_vizinhos()
	_criar_agrupamento()
	_criar_pratica()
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


func _num(x: float, casas := 1) -> String:
	var s := ("%." + str(casas) + "f") % x
	return s.replace(".", ",") if Idioma.atual == "pt" else s


func _escondido() -> Node3D:
	var g := Node3D.new()
	_pai.add_child(g)
	return g


# --- Pergunta, formas e supervisionada ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Aprender com exemplos", 22.0, Vector3(0, 31, -10))
	var motivos := [["Situações novas", "ninguém prevê todas", AZUL], ["O mundo muda", "o que valia ontem não vale hoje", LARANJA], ["Não sabemos programar", "reconhecer o rosto da mãe", VIOLETA]]
	for i in 3:
		_carta(motivos[i][0], motivos[i][1], Vector3(-24 + i * 24.0, 20, -6), motivos[i][2], 20.0)
	_placa([{"t": "E se o agente precisar aprender com exemplos?", "tam": 42, "forte": true, "cor": VERMELHO}], 30.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


func _criar_formas() -> void:
	_abrir(E_FORMAS)
	_titulo("Três jeitos de aprender", 22.0, Vector3(0, 31, -10))
	_carta("Supervisionada", "cada exemplo vem com a resposta", Vector3(-24, 20, -6), VERDE, 20.0)
	_carta("Não supervisionada", "achar grupos sem resposta", Vector3(0, 20, -6), AZUL, 20.0)
	_carta("Por reforço", "prêmios e castigos", Vector3(24, 20, -6), LARANJA, 20.0)
	_texto("este portal: a primeira", 1.3, VERDE, Vector3(-24, 12.5, -6.5))


func _criar_supervisionada() -> void:
	_abrir(E_SUPERVISIONADA)
	_titulo("Uma função escondida", 22.0, Vector3(0, 31, -10))
	# Pontos quase em linha, com uma reta (simples) e uma curva cheia de voltas (complicada).
	var pts := [Vector2(-28, 8), Vector2(-24, 10.5), Vector2(-20, 11.5), Vector2(-16, 14.5), Vector2(-12, 15.5), Vector2(-8, 18.5), Vector2(-4, 19.5)]
	for p in pts:
		_objeto(Kit.esfera(0.55, Kit.solido(AZUL, 0.2, 0.5, 0.0), Vector3(p.x, p.y, -7.5), 10))
	_objeto(_cilindro_entre(Vector3(-30, 7.6, -7.8), Vector3(-2, 20.4, -7.8), 0.15, Kit.luz(VERDE, 1.4)))
	var onda := PackedVector3Array()
	for i in 57:
		var x := -28.0 + i * 0.43
		onda.append(Vector3(x, 8 + (x + 28) * 0.47 + sin(i * 0.75) * 2.2, -7.9))
	_objeto(Kit.tubo(onda, 0.1, Kit.luz(VERMELHO, 1.0)))
	_texto("verde: simples   vermelha: cheia de voltas", 1.0, CLARO, Vector3(-16, 4.5, -7))
	_carta("Navalha de Ockham", "prefira a hipótese mais simples", Vector3(18, 21, -6), VERDE, 22.0)
	_carta("Classificação ou regressão", "categoria ou número", Vector3(18, 10, -6), AZUL, 22.0)


# --- Restaurante, expressividade e entropia ---

func _criar_restaurante() -> void:
	_abrir(E_RESTAURANTE)
	_titulo("Esperar ou não esperar", 22.0, Vector3(0, 31, -10))
	var linhas: Array = [{"t": "Dez atributos", "tam": 42, "forte": true, "cor": AMARELO}]
	for i in 5:
		linhas.append({"t": "%s · %s" % [Idioma.t(ATRIBUTOS[i * 2]), Idioma.t(ATRIBUTOS[i * 2 + 1])], "tam": 34})
	_placa(linhas, 22.0, Vector3(-16, 17, -6), {"altura": 380, "centro": true, "borda": AMARELO})
	# As 12 noites, como fichas verdes (esperamos) e vermelhas (não esperamos).
	for i in 12:
		var cor := VERDE if NOITES[i][10] else VERMELHO
		_objeto(Kit.caixa(2.0, 2.6, 0.2, Kit.solido(cor.darkened(0.2), 0.1, 0.6, 0.0), Vector3(8 + (i % 6) * 3.0, 20 - int(i / 6.0) * 4.0, -7.5)))
		_texto(str(i + 1), 0.9, Color.WHITE, Vector3(8 + (i % 6) * 3.0, 20 - int(i / 6.0) * 4.0, -7.2))
	_texto("12 noites anotadas: 6 sim, 6 não", 1.1, CLARO, Vector3(15.5, 11.5, -7))
	_texto("Exemplo do livro", 1.0, CLARO, Vector3(15.5, 8.5, -7))


func _criar_expressividade() -> void:
	_abrir(E_EXPRESSIVIDADE)
	_titulo("Funções demais", 18.0, Vector3(0, 31, -10))
	_carta("10 atributos de sim ou não", "1.024 combinações", Vector3(-17, 20, -6), AZUL, 22.0)
	_expressividade_depois = _escondido()
	var antigo := _pai
	_pai = _expressividade_depois
	_carta("2 elevado a 1.024 funções", "cerca de 10 elevado a 308", Vector3(17, 20, -6), VERMELHO, 22.0)
	_texto("é preciso um jeito esperto de escolher", 1.2, AMARELO, Vector3(0, 10, -6.5))
	_pai = antigo
	_expressividade_depois.visible = false


func _criar_entropia() -> void:
	_abrir(E_ENTROPIA)
	_titulo("Medir a dúvida", 16.0, Vector3(0, 31, -10))
	var moedas := [["Moeda honesta", "1 bit", 1.0, AZUL], ["Moeda 99% cara", "0,08 bit", 0.08, LARANJA], ["As 12 noites", "1 bit (6 sim, 6 não)", 1.0, VERDE]]
	for i in 3:
		var h: float = moedas[i][2] * 12.0
		var x := -24.0 + i * 12.0
		_objeto(Kit.caixa(4, maxf(0.2, h), 0.6, Kit.solido((moedas[i][3] as Color).darkened(0.3), 0.1, 0.6, 0.0), Vector3(x, 5 + maxf(0.2, h) / 2.0, -8)))
		_texto(moedas[i][0], 1.0, Color.WHITE, Vector3(x, 3.2, -7.5))
		_texto(moedas[i][1], 1.1, moedas[i][3], Vector3(x, 6 + h, -7.5))
	_carta("Claude Shannon", "teoria da informação", Vector3(20, 21, -6), AZUL, 18.0)
	_carta("Ganho de informação", "quanto a pergunta reduz a dúvida", Vector3(20, 10, -6), VERDE, 18.0)


# --- Árvore (desafio) ---

func entropia(sim: int, nao: int) -> float:
	var t := sim + nao
	if t == 0 or sim == 0 or nao == 0:
		return 0.0
	var q := float(sim) / t
	return -(q * log(q) + (1.0 - q) * log(1.0 - q)) / log(2.0)


func noites_do_passo() -> Array:
	if ar_passo == 0:
		return NOITES
	return NOITES.filter(func(n): return n[CLIENTES] == "Cheio")


func ganho(atributo: int, noites: Array) -> float:
	var sim := noites.filter(func(n): return n[10]).size()
	var resto := 0.0
	var valores := {}
	for n in noites:
		valores[n[atributo]] = true
	for v in valores:
		var s := noites.filter(func(n): return n[atributo] == v)
		var ss := s.filter(func(n): return n[10]).size()
		resto += float(s.size()) / noites.size() * entropia(ss, s.size() - ss)
	return entropia(sim, noites.size() - sim) - resto


func _candidatos_ar() -> Array[int]:
	var r: Array[int] = []
	for i in ATRIBUTOS.size():
		if ar_passo == 1 and i == CLIENTES:
			continue
		r.append(i)
	return r


func _melhor_ganho() -> float:
	var m := -1.0
	for i in _candidatos_ar():
		m = maxf(m, ganho(i, noites_do_passo()))
	return m


func _criar_arvore() -> void:
	_abrir(E_ARVORE)
	_titulo("A melhor pergunta", 18.0, Vector3(0, 31, -10))
	_ar_grupo = Node3D.new()
	_pai.add_child(_ar_grupo)
	_placa_ar = _placa([""], 18.0, Vector3(22, 15, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_atualizar_ar()


func _atualizar_ar() -> void:
	for c in _ar_grupo.get_children():
		c.queue_free()
	var cand := _candidatos_ar()
	var atr: int = cand[ar_sel]
	var noites := noites_do_passo()
	var valores: Array = []
	for n in noites:
		if not valores.has(n[atr]):
			valores.append(n[atr])
	var antigo := _pai
	_pai = _ar_grupo
	var largura := 34.0 / maxf(1, valores.size())
	for k in valores.size():
		var x := -28.0 + largura * (k + 0.5)
		var grupo := noites.filter(func(n): return n[atr] == valores[k])
		_texto(Idioma.t(str(valores[k])), 1.1, AMARELO, Vector3(x, 22, -7))
		for j in grupo.size():
			var n: Array = grupo[j]
			_objeto(Kit.caixa(1.8, 1.8, 0.4, Kit.solido((VERDE if n[10] else VERMELHO).darkened(0.2), 0.1, 0.6, 0.0), Vector3(x + (j % 2) * 2.2 - 1.1, 18.5 - int(j / 2.0) * 2.3, -7.5)))
	_pai = antigo
	var titulo := "Pergunta da raiz" if ar_passo == 0 else "Ramo Cheio: 6 noites"
	_escrever(_placa_ar, [
		{"t": titulo, "tam": 40, "forte": true, "cor": CLARO},
		{"t": Idioma.t(ATRIBUTOS[atr]) + "?", "tam": 48, "forte": true, "cor": AMARELO},
		{"t": Idioma.t("Ganho: %s bit") % _num(ganho(atr, noites), 3), "tam": 40, "forte": true, "cor": VERDE},
		{"t": "verde: esperamos   vermelho: não", "tam": 30, "cor": CLARO},
	])


func _tecla_ar(tecla: Key) -> bool:
	var cand := _candidatos_ar()
	match tecla:
		KEY_LEFT, KEY_A:
			ar_sel = posmod(ar_sel - 1, cand.size())
		KEY_RIGHT, KEY_D:
			ar_sel = posmod(ar_sel + 1, cand.size())
		KEY_ENTER, KEY_KP_ENTER:
			var atr: int = cand[ar_sel]
			var g := ganho(atr, noites_do_passo())
			if g >= _melhor_ganho() - 1e-6:
				efeito.emit("acerto")
				if ar_passo == 1:
					_atualizar_ar()
					return true
				ar_raiz = atr
				ar_passo = 1
				ar_sel = 0
				ar_aviso = Idioma.t("Isso! Clientes ganha %s bit. Nenhum: não esperamos. Alguns: esperamos. Agora, o ramo Cheio, que ficou misturado.") % _num(g, 2)
			else:
				if g < 1e-6:
					ar_aviso = Idioma.t("Ainda não: %s deixa cada ramo meio a meio. Ganho zero.") % Idioma.t(ATRIBUTOS[atr])
				else:
					ar_aviso = Idioma.t("Ainda não: %s ganha só %s bit. Existe pergunta que separa melhor.") % [Idioma.t(ATRIBUTOS[atr]), _num(g, 3)]
				efeito.emit("erro")
		_:
			return false
	_atualizar_ar()
	return false


func _texto_ar() -> String:
	var fim := ar_aviso if ar_aviso != "" else Idioma.t("← e →: ver cada pergunta. Enter: escolher.")
	return Idioma.t("Escolha a pergunta de maior ganho de informação.") + "\n" + fim


# --- Superadaptação e grau (desafio) ---

func _criar_superadaptacao() -> void:
	_abrir(E_SUPERADAPTACAO)
	_titulo("Decorar não é aprender", 22.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(3, 3, 3, Kit.solido(AZUL.darkened(0.2), 0.1, 0.5, 0.0), Vector3(-22, 14, -9)))
	_texto("dado azul, 7 g, dedos cruzados: deu 6 duas vezes", 1.1, CLARO, Vector3(-16, 9, -7))
	_carta("Superadaptação", "decorar o acaso dos exemplos", Vector3(16, 21, -6), VERMELHO, 22.0)
	_carta("Poda", "cortar ramos que não passam no teste", Vector3(16, 10, -6), VERDE, 22.0)


func _x_gr(x: float) -> float:
	return -30.0 + x * 2.2


func _y_gr(y: float) -> float:
	return 5.0 + (clampf(y, -2.0, 14.0) + 2.0) * 1.15


func valor_polinomio(grau: int, x: float) -> float:
	var c: Array = POLINOMIOS[grau]
	var u := x / 14.0
	var v := 0.0
	for k in c.size():
		v = v * u + float(c[k])
	return v


func _criar_grau() -> void:
	_abrir(E_GRAU)
	_titulo("Simples, mas nem tanto", 22.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(32, 0.12, 0.12, Kit.luz(CLARO, 0.6), Vector3(_x_gr(7), _y_gr(-2), -8)))
	for i in X_TREINO.size():
		_objeto(Kit.esfera(0.6, Kit.solido(AZUL, 0.3, 0.5, 0.0), Vector3(_x_gr(X_TREINO[i]), _y_gr(Y_TREINO[i]), -7.4), 12))
		_objeto(Kit.esfera(0.6, Kit.solido(AMARELO, 0.3, 0.5, 0.0), Vector3(_x_gr(X_VALIDA[i]), _y_gr(Y_VALIDA[i]), -7.4), 12))
	_texto("azul: treino   amarelo: validação", 1.0, CLARO, Vector3(_x_gr(7), 3.4, -7))
	_texto("Exemplo inventado", 1.0, CLARO, Vector3(22, 3.4, -7))
	_gr_curva = Node3D.new()
	_pai.add_child(_gr_curva)
	_placa_gr = _placa([""], 18.0, Vector3(22, 15, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_atualizar_gr()


func _atualizar_gr() -> void:
	for c in _gr_curva.get_children():
		c.queue_free()
	var pts := PackedVector3Array()
	for i in 113:
		var x := i * 0.125
		pts.append(Vector3(_x_gr(x), _y_gr(valor_polinomio(gr_grau, x)), -7.8))
	_gr_curva.add_child(Kit.tubo(pts, 0.14, Kit.luz(VERDE if gr_grau == 1 else LARANJA, 1.3)))
	_escrever(_placa_gr, [
		{"t": Idioma.t("Grau %d") % gr_grau, "tam": 48, "forte": true, "cor": AMARELO},
		{"t": Idioma.t("Erro no treino: %s") % _num(ERRO_TREINO[gr_grau], 2), "tam": 38, "cor": AZUL},
		{"t": Idioma.t("Erro na validação: %s") % _num(ERRO_VALIDA[gr_grau], 2), "tam": 38, "forte": true, "cor": AMARELO},
		{"t": "← e →: grau   Enter: escolher", "tam": 30, "cor": CLARO},
	])


func _tecla_gr(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			gr_grau = maxi(0, gr_grau - 1)
			gr_aviso = ""
		KEY_RIGHT, KEY_D:
			gr_grau = mini(POLINOMIOS.size() - 1, gr_grau + 1)
			gr_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var melhor := ERRO_VALIDA.find(ERRO_VALIDA.min())
			if gr_grau == melhor:
				_atualizar_gr()
				return true
			if gr_grau < melhor:
				gr_aviso = Idioma.t("Ainda não: com grau %d, a curva nem acompanha os pontos. Erra no treino (%s) e na validação (%s).") % [gr_grau, _num(ERRO_TREINO[gr_grau], 2), _num(ERRO_VALIDA[gr_grau], 2)]
			else:
				gr_aviso = Idioma.t("Ainda não: com grau %d, o erro no treino caiu para %s, mas na validação subiu para %s. A curva começou a decorar o ruído.") % [gr_grau, _num(ERRO_TREINO[gr_grau], 2), _num(ERRO_VALIDA[gr_grau], 2)]
			efeito.emit("erro")
		_:
			return false
	_atualizar_gr()
	return false


func _texto_gr() -> String:
	var fim := gr_aviso if gr_aviso != "" else Idioma.t("← e →: mudar o grau. Enter: escolher este.")
	return Idioma.t("Escolha o grau com o menor erro na validação.") + "\n" + fim


# --- Validação e lineares ---

func _criar_validacao() -> void:
	_abrir(E_VALIDACAO)
	_titulo("Não espie a prova", 18.0, Vector3(0, 31, -10))
	for i in 5:
		var cor := AMARELO if i == 2 else AZUL.darkened(0.3)
		_objeto(Kit.caixa(5, 4, 0.5, Kit.solido(cor, 0.1, 0.6, 0.0), Vector3(-26 + i * 5.6, 20, -8)))
	_texto("5 partes: cada uma vira teste uma vez", 1.1, CLARO, Vector3(-14.8, 16.5, -7))
	_carta("Espiar o teste", "a nota deixa de valer", Vector3(17, 21, -6), VERMELHO, 20.0)
	_carta("Spam", "perder uma carta importante custa 10 vezes mais", Vector3(17, 10, -6), LARANJA, 20.0)


func _criar_lineares() -> void:
	_abrir(E_LINEARES)
	_titulo("Retas que aprendem", 20.0, Vector3(0, 31, -10))
	_carta("Casas em Berkeley, 2009", "preço = 0,232 × área + 246", Vector3(-20, 21, -6), AZUL, 22.0)
	_carta("Descida pelo gradiente", "descer o erro passo a passo", Vector3(-20, 10, -6), VERDE, 22.0)
	_carta("Terremoto ou explosão?", "uma reta separa as ondas", Vector3(20, 21, -6), LARANJA, 22.0)
	_carta("Regressão logística", "uma curva em S no lugar do degrau", Vector3(20, 10, -6), VIOLETA, 22.0)
	_texto("Lembra da subida de encosta, no portal 4?", 1.1, CLARO, Vector3(0, 3.4, -6.5))


# --- Separar (desafio) ---

func positivo(b: Vector2i) -> bool:
	if se_fase == 0:
		return b.x == 1 and b.y == 1
	return b.x != b.y


func _normal() -> Vector2:
	var a := deg_to_rad(se_angulo * 15.0)
	return Vector2(cos(a), sin(a))


## A linha separa os pontos sim dos pontos não (de qualquer lado).
func separa() -> bool:
	var n := _normal()
	var d := se_desloca * 0.25
	var lado_sim := 0
	var lado_nao := 0
	for b in BITS:
		var v := n.dot(Vector2(b.x - 0.5, b.y - 0.5)) - d
		if absf(v) < 1e-6:
			return false
		var s := 1 if v > 0 else -1
		if positivo(b):
			if lado_sim != 0 and s != lado_sim:
				return false
			lado_sim = s
		else:
			if lado_nao != 0 and s != lado_nao:
				return false
			lado_nao = s
	return lado_sim != lado_nao


func _pos_bit(b: Vector2i) -> Vector3:
	return Vector3(-20 + b.x * 12.0, 8 + b.y * 12.0, -7.4)


func _criar_separar() -> void:
	_abrir(E_SEPARAR)
	_titulo("Uma linha para separar", 22.0, Vector3(0, 31, -10))
	for b in BITS:
		var m := Kit.esfera(1.2, _mat_nao, _pos_bit(b), 14)
		_objeto(m)
		_se_pontos.append(m)
		_texto("%d %d" % [b.x, b.y], 1.0, Color.WHITE, _pos_bit(b) + Vector3(0, -2.2, 0.3))
	_se_linha = Kit.caixa(24, 0.3, 0.3, Kit.luz(AMARELO, 1.5), Vector3.ZERO)
	_objeto(_se_linha)
	_se_rotulo = _texto("", 1.3, AMARELO, Vector3(-14, 2.4, -7))
	_placa_se = _placa([""], 18.0, Vector3(22, 15, -6), {"altura": 420, "centro": true, "borda": AMARELO})
	_atualizar_se()


func _atualizar_se() -> void:
	for i in BITS.size():
		_se_pontos[i].material_override = _mat_sim if positivo(BITS[i]) else _mat_nao
	var n := _normal()
	var centro := Vector3(-14, 14, -7.6) + Vector3(n.x, n.y, 0) * se_desloca * 0.25 * 12.0
	_se_linha.position = centro
	_se_linha.rotation = Vector3(0, 0, deg_to_rad(se_angulo * 15.0) + PI / 2)
	_se_rotulo.text = Idioma.t("E de dois bits (o vai-um)") if se_fase == 0 else Idioma.t("OU exclusivo (a soma)")
	_escrever(_placa_se, [
		{"t": Idioma.t("Problema %d de 2") % (se_fase + 1), "tam": 42, "forte": true, "cor": AMARELO},
		{"t": "verde: responde 1   vermelho: 0", "tam": 32, "cor": CLARO},
		{"t": (Idioma.t("Separou!") if separa() else Idioma.t("Ainda misturado")), "tam": 40, "forte": true, "cor": VERDE if separa() else VERMELHO},
		{"t": "Enter: não existe linha", "tam": 32, "cor": CLARO},
	])


func _tecla_se(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			se_angulo = posmod(se_angulo - 1, 12)
		KEY_RIGHT, KEY_D:
			se_angulo = posmod(se_angulo + 1, 12)
		KEY_UP, KEY_W:
			se_desloca = mini(6, se_desloca + 1)
		KEY_DOWN, KEY_S:
			se_desloca = maxi(-6, se_desloca - 1)
		KEY_ENTER, KEY_KP_ENTER:
			if se_fase == 1:
				_atualizar_se()
				return true
			se_aviso = Idioma.t("Ainda não: para o E existe, sim, uma linha. Gire e mova até o ponto 1 1 ficar sozinho de um lado.")
			efeito.emit("erro")
			_atualizar_se()
			return false
		_:
			return false
	se_aviso = ""
	if se_fase == 0 and separa():
		se_fase = 1
		se_angulo = 0
		se_desloca = 0
		se_aviso = Idioma.t("Isso: o E se separa com uma linha. Agora o OU exclusivo: 1 quando os bits são diferentes.")
		efeito.emit("acerto")
	_atualizar_se()
	return false


func _texto_se() -> String:
	var fim := se_aviso if se_aviso != "" else Idioma.t("← e →: girar a linha. ↑ e ↓: mover a linha. Enter: não existe linha.")
	return Idioma.t("Separe os pontos de resposta 1 dos de resposta 0 com uma linha.") + "\n" + fim


# --- Redes, vizinhos, agrupamento, prática, hoje e fim ---

func _criar_redes() -> void:
	_abrir(E_REDES)
	_titulo("Redes com camadas", 20.0, Vector3(0, 31, -10))
	var camadas := [[Vector2(-28, 22), Vector2(-28, 12)], [Vector2(-16, 25), Vector2(-16, 17), Vector2(-16, 9)], [Vector2(-4, 17)]]
	for c in range(camadas.size() - 1):
		for a in camadas[c]:
			for b in camadas[c + 1]:
				_objeto(_cilindro_entre(Vector3(a.x, a.y, -8), Vector3(b.x, b.y, -8), 0.08, Kit.luz(CLARO, 0.6)))
	for c in camadas.size():
		for p in camadas[c]:
			_objeto(Kit.esfera(1.1, Kit.solido([AZUL, VIOLETA, VERDE][c], 0.2, 0.5, 0.0), Vector3(p.x, p.y, -7.6), 14))
	_seta(Vector3(-4, 13, -6), Vector3(-15, 7, -6), VERMELHO)
	_texto("o erro volta", 1.1, VERMELHO, Vector3(-9, 5.5, -6))
	_carta("Lembra do planeta da IA?", "o tema da rede neural", Vector3(17, 21, -6), AZUL, 20.0)
	_carta("Retropropagação", "famosa em 1986 (4ª edição)", Vector3(17, 10, -6), VERDE, 20.0)


func _criar_vizinhos() -> void:
	_abrir(E_VIZINHOS)
	_titulo("Perguntar aos vizinhos", 22.0, Vector3(0, 31, -10))
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	for i in 24:
		var p := Vector3(-28 + rng.randf() * 22, 6 + rng.randf() * 18, -8)
		var sim := p.x + p.y * 0.6 > -6
		_objeto(Kit.esfera(0.6, Kit.solido(VERDE if sim else VERMELHO, 0.15, 0.6, 0.0), p, 10))
	_objeto(Kit.esfera(0.9, Kit.luz(AMARELO, 1.6), Vector3(-17, 15, -7.6), 12))
	_objeto(Kit.anel(4.5, 0.12, Kit.luz(AMARELO, 0.9), Vector3(-17, 15, -7.8))).rotation.x = PI / 2
	_carta("Maldição da dimensionalidade", "em 17 dimensões, o vizinho fica longe", Vector3(17, 21, -6), LARANJA, 22.0)
	_carta("Vetores de suporte", "a linha com a maior folga", Vector3(17, 10, -6), VIOLETA, 22.0)


func _criar_agrupamento() -> void:
	_abrir(E_AGRUPAMENTO)
	_titulo("Muitos votando", 18.0, Vector3(0, 31, -10))
	for i in 5:
		_objeto(Kit.caixa(3, 4, 0.5, Kit.solido(AZUL.darkened(0.3), 0.1, 0.6, 0.0), Vector3(-26 + i * 5, 18, -8)))
		_texto(Idioma.t("modelo %d") % (i + 1), 0.9, Color.WHITE, Vector3(-26 + i * 5, 18, -7.6))
	_seta(Vector3(-16, 15, -7), Vector3(-16, 10, -7), CLARO)
	_texto("a maioria decide", 1.1, CLARO, Vector3(-16, 8, -7))
	_agrupamento_depois = _escondido()
	var antigo := _pai
	_pai = _agrupamento_depois
	_carta("Erro do grupo", "menos de 1 em 100", Vector3(17, 21, -6), VERDE, 18.0)
	_carta("Restaurante com reforço", "de 81% para 93% de acerto", Vector3(17, 10, -6), AZUL, 18.0)
	_pai = antigo
	_agrupamento_depois.visible = false


func _criar_pratica() -> void:
	_abrir(E_PRATICA)
	_titulo("Dígitos e dados", 18.0, Vector3(0, 31, -10))
	var metodos := [["3 vizinhos", 2.4], ["Rede, 1 camada", 1.6], ["LeNet", 0.9], ["Vetores de suporte", 0.56]]
	for i in metodos.size():
		var h: float = metodos[i][1] * 5.0
		var x := -27.0 + i * 6.5
		_objeto(Kit.caixa(4, h, 0.6, Kit.solido(LARANJA.darkened(0.25), 0.1, 0.6, 0.0), Vector3(x, 5 + h / 2.0, -8)))
		_texto("%s%%" % _num(metodos[i][1], 2 if metodos[i][1] < 1 else 1), 1.0, Color.WHITE, Vector3(x, 6 + h, -7.5))
		_texto(metodos[i][0], 0.9, CLARO, Vector3(x, 3.4, -7.5))
	_texto("erro em 60 mil dígitos escritos à mão", 1.0, CLARO, Vector3(-17, 22, -7))
	_pratica_depois = _escondido()
	var antigo := _pai
	_pai = _pratica_depois
	_carta("Banko e Brill, 2001", "mais dados venceram o melhor algoritmo", Vector3(18, 16, -6), VERDE, 22.0)
	_pai = antigo
	_pratica_depois.visible = false


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_carta("ImageNet, 2012", "uma rede profunda vence com folga", Vector3(-22, 21, -6), AZUL, 18.0)
	_carta("Prêmio Turing de 2018", "LeCun, Hinton e Bengio", Vector3(0, 21, -6), AMARELO, 18.0)
	_carta("Modelos de linguagem", "trilhões de palavras", Vector3(22, 21, -6), VERDE, 18.0)


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O próximo passo", 18.0, Vector3(0, 31, -10))
	var cartas := [["Árvores", "a pergunta de maior ganho", VERDE], ["Validação", "sem espiar a prova", AMARELO], ["Retas e redes", "descer o erro", AZUL], ["Comitês", "muitos votando", LARANJA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E se o agente já souber alguma coisa antes de aprender?", "tam": 42, "forte": true, "cor": VERMELHO}], 32.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_ARVORE:
			return _texto_ar()
		E_GRAU:
			return _texto_gr()
		E_SEPARAR:
			return _texto_se()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_ARVORE:
			return _tecla_ar(tecla)
		E_GRAU:
			return _tecla_gr(tecla)
		E_SEPARAR:
			return _tecla_se(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_EXPRESSIVIDADE:
			_expressividade_previu = true
		E_AGRUPAMENTO:
			_agrupamento_previu = true
		E_PRATICA:
			_pratica_previu = true


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_expressividade_depois.visible = _expressividade_previu or _indice > E_EXPRESSIVIDADE
	_agrupamento_depois.visible = _agrupamento_previu or _indice > E_AGRUPAMENTO
	_pratica_depois.visible = _pratica_previu or _indice > E_PRATICA

class_name MundoDecisoes
extends MundoEstacoes
## Planeta do livro, portal 16: você é uma decisão, com um prato de chances e outro de desejos.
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
const E_UME := 1
const E_LOTERIAS := 2
const E_BOMBA := 3
const E_UTILIDADE := 4
const E_VIDA := 5
const E_DINHEIRO := 6
const E_MALDICAO := 7
const E_ALLAIS := 8
const E_VIESES := 9
const E_MULTI := 10
const E_DOMINANCIA := 11
const E_REDE := 12
const E_INFORMACAO := 13
const E_ESPECIALISTAS := 14
const E_HOJE := 15
const E_FIM := 16

## Bomba de dinheiro (figura 16.1a do livro): para cada item, o item que o agente prefere a ele.
const ITENS: Array[String] = ["Bicicleta", "Patinete", "Skate"]
const PREFERE_A := {"Bicicleta": "Skate", "Skate": "Patinete", "Patinete": "Bicicleta"}

## Paradoxo de Allais (seção 16.3.4).
const LOTERIAS_ALLAIS: Array = [
	["A: 80% de chance de 4.000", "B: 3.000 com certeza"],
	["C: 20% de chance de 4.000", "D: 25% de chance de 3.000"],
]

## Locais do aeroporto (exemplo inventado): nome, custo em bilhões, vizinhos incomodados em milhares.
const LOCAIS: Array = [
	["S1", 3.0, 40], ["S2", 3.5, 20], ["S3", 4.2, 50],
	["S4", 4.5, 15], ["S5", 3.6, 45], ["S6", 5.0, 25],
]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var balanca := Node3D.new()
		var metal := Kit.solido(Color("#d8a76a"), 0.2, 0.3, 0.8)
		balanca.add_child(Kit.cilindro(0.1, 0.1, 2.2, metal, Vector3(0, 0, 0), 8))
		balanca.add_child(Kit.caixa(2.8, 0.12, 0.12, metal, Vector3(0, 1.05, 0)))
		balanca.add_child(Kit.cilindro(0.6, 0.45, 0.15, Kit.solido(MundoDecisoes.AZUL, 0.2, 0.5, 0.0), Vector3(-1.3, 0.55, 0), 16))
		balanca.add_child(Kit.cilindro(0.6, 0.45, 0.15, Kit.solido(MundoDecisoes.AMARELO, 0.2, 0.5, 0.0), Vector3(1.3, 0.55, 0), 16))
		balanca.add_child(Kit.cilindro(0.6, 0.7, 0.2, metal, Vector3(0, -1.1, 0), 16))
		formas["balanca"] = balanca
		var bilhete := Node3D.new()
		bilhete.add_child(Kit.caixa(2.4, 1.3, 0.1, Kit.solido(Color("#f2c14e"), 0.15, 0.6, 0.0)))
		bilhete.add_child(Kit.caixa(0.1, 1.1, 0.12, Kit.luz(Color("#ff5a4d"), 1.2), Vector3(-0.6, 0, 0.02)))
		formas["bilhete"] = bilhete
		var moeda := Node3D.new()
		var disco := Kit.cilindro(1.0, 1.0, 0.22, Kit.solido(Color("#e8b84a"), 0.3, 0.25, 0.9), Vector3.ZERO, 28)
		disco.rotation.x = PI / 2
		moeda.add_child(disco)
		formas["moeda"] = moeda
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

# Bomba de dinheiro.
var bo_item := "Bicicleta"
var bo_centavos := 0
var bo_sel := 0
var bo_aviso := ""
var _bo_item: Label3D
var _bo_moedas: Array[MeshInstance3D] = []
var _placa_bo: Placa

# Allais.
var al_passo := 0
var al_escolhas: Array[int] = []
var al_sel := 0
var al_aviso := ""
var _placa_al: Placa

# Dominância.
var do_descartados := {}
var do_sel := 0
var do_aviso := ""
var _do_pontos: Array[MeshInstance3D] = []
var _do_rotulos: Array[Label3D] = []
var _do_x: Array[Label3D] = []
var _placa_do: Placa
var _mat_ponto := Kit.solido(AZUL, 0.2, 0.5, 0.0)
var _mat_ponto_sel := Kit.luz(AMARELO, 1.6)
var _mat_ponto_fora := Kit.solido(ESCURO, 0.0, 0.8, 0.0)

# Previsões.
var _dinheiro_previu := false
var _maldicao_previu := false
var _informacao_previu := false
var _dinheiro_depois: Node3D
var _maldicao_depois: Node3D
var _informacao_depois: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 46, 44, 44, 44, 44, 46, 44, 44, 46, 44, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()

	_criar_pergunta()
	_criar_ume()
	_criar_loterias()
	_criar_bomba()
	_criar_utilidade()
	_criar_vida()
	_criar_dinheiro()
	_criar_maldicao()
	_criar_allais()
	_criar_vieses()
	_criar_multi()
	_criar_dominancia()
	_criar_rede()
	_criar_informacao()
	_criar_especialistas()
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


## Um grupo que só aparece depois da previsão da estação.
func _escondido() -> Node3D:
	var g := Node3D.new()
	_pai.add_child(g)
	return g


# --- Pergunta, utilidade esperada e loterias ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Crer e querer", 16.0, Vector3(0, 31, -10))
	_carta("Probabilidade", "no que acreditar", Vector3(-24, 20, -6), AZUL, 16.0)
	_carta("Utilidade", "o que querer", Vector3(0, 20, -6), AMARELO, 16.0)
	_carta("Decisão", "o que fazer", Vector3(24, 20, -6), VERDE, 16.0)
	_texto("+", 3.0, CLARO, Vector3(-12, 20, -6))
	_texto("=", 3.0, CLARO, Vector3(12, 20, -6))
	_placa([{"t": "Como decidir, pesando o que se ganha e o que se perde?", "tam": 40, "forte": true, "cor": VERMELHO}], 30.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


func _criar_ume() -> void:
	_abrir(E_UME)
	_titulo("A utilidade esperada", 22.0, Vector3(0, 31, -10))
	# Uma ação com três resultados, cada um com chance e utilidade.
	_placa([{"t": "Ação", "tam": 46, "forte": true, "cor": VERDE}], 10.0, Vector3(-24, 16, -6), {"altura": 140, "centro": true, "borda": VERDE})
	var res := [["70%", "utilidade 10", 22.0], ["20%", "utilidade 4", 15.0], ["10%", "utilidade 0", 8.0]]
	for r in res:
		_seta(Vector3(-18.6, 16, -6.4), Vector3(-9, r[2], -6.4), CLARO)
		_carta(r[0], r[1], Vector3(-2, r[2], -6), AZUL, 12.0)
	_placa([
		{"t": "0,7 × 10 + 0,2 × 4 + 0,1 × 0", "tam": 38},
		{"t": "= 7,8", "tam": 48, "forte": true, "cor": AMARELO},
	], 16.0, Vector3(22, 18, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	_texto("números de exemplo", 1.0, CLARO, Vector3(22, 12, -6.5))
	_texto("Lembra do voo, no portal 13?", 1.2, CLARO, Vector3(22, 6, -6.5))


func _criar_loterias() -> void:
	_abrir(E_LOTERIAS)
	_titulo("Escolher é sortear", 20.0, Vector3(0, 31, -10))
	_carta("Massa ou frango?", "cada prato é uma loteria", Vector3(-20, 21, -6), AMARELO, 20.0)
	var regras := ["Ordenabilidade", "Transitividade", "Continuidade", "Substitutibilidade", "Monotonicidade", "Decomponibilidade"]
	for i in regras.size():
		var destaque := i == 1
		_placa([{"t": regras[i], "tam": 36, "forte": destaque, "cor": VERDE if destaque else CLARO}], 13.0, Vector3(4 + (i % 2) * 14.0, 23 - int(i / 2.0) * 5.0, -6), {"altura": 120, "centro": true, "borda": VERDE if destaque else ESCURO})
	_texto("se A > B e B > C, então A > C", 1.2, VERDE, Vector3(11, 6.5, -6.5))


# --- Bomba de dinheiro (desafio) ---

func _criar_bomba() -> void:
	_abrir(E_BOMBA)
	_titulo("A bomba de dinheiro", 20.0, Vector3(0, 31, -10))
	# O círculo de preferências.
	var pos := {"Bicicleta": Vector3(-20, 24, -6), "Skate": Vector3(-10, 12, -6), "Patinete": Vector3(-30, 12, -6)}
	for n in pos:
		_placa([{"t": n, "tam": 42, "forte": true, "cor": AMARELO}], 9.0, pos[n], {"altura": 130, "centro": true, "borda": AMARELO})
	_seta(Vector3(-13, 14, -6.4), Vector3(-17.5, 21.5, -6.4), VERDE)
	_seta(Vector3(-25.5, 12, -6.4), Vector3(-14.5, 12, -6.4), VERDE)
	_seta(Vector3(-22.5, 21.5, -6.4), Vector3(-27, 14, -6.4), VERDE)
	_texto("a seta aponta para o preferido", 1.0, CLARO, Vector3(-20, 7.5, -6.5))
	# O agente, o item dele e as moedas que ele já pagou.
	_objeto(Kit.capsula(1.0, 4.0, Kit.solido(Color("#8a6ad0"), 0.1, 0.6, 0.0), Vector3(3, 9, -9)))
	_objeto(Kit.esfera(0.9, Kit.solido(Color("#e0b48c")), Vector3(3, 12.2, -9), 14))
	_bo_item = _texto("", 1.3, AMARELO, Vector3(3, 15, -8))
	for i in 3:
		var m := Kit.cilindro(0.8, 0.8, 0.2, Kit.solido(Color("#e8b84a"), 0.3, 0.25, 0.9), Vector3(9 + i * 2.0, 6, -8), 20)
		m.rotation.x = PI / 2
		_objeto(m)
		_bo_moedas.append(m)
	_texto("centavos que ele pagou", 1.0, CLARO, Vector3(11, 3.6, -6.5))
	_placa_bo = _placa([""], 16.0, Vector3(25, 15, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_bo()


func _atualizar_bo() -> void:
	_bo_item.text = Idioma.t("Tem: %s") % Idioma.t(bo_item)
	for i in 3:
		_bo_moedas[i].visible = i < bo_centavos
	var linhas: Array = [
		{"t": Idioma.t("O agente tem: %s") % Idioma.t(bo_item), "tam": 40, "forte": true, "cor": AMARELO},
		{"t": "Oferecer:", "tam": 36, "cor": CLARO},
	]
	for i in ITENS.size():
		linhas.append({"t": ("▶ " if i == bo_sel else "") + "%d. %s" % [i + 1, Idioma.t(ITENS[i])], "tam": 38, "forte": i == bo_sel, "cor": AMARELO if i == bo_sel else Color.WHITE})
	linhas.append({"t": Idioma.t("Centavos: %d de 3") % bo_centavos, "tam": 40, "forte": true, "cor": VERDE})
	_escrever(_placa_bo, linhas)


func _oferecer_bo(i: int) -> bool:
	bo_sel = i
	var oferta: String = ITENS[i]
	if oferta == bo_item:
		bo_aviso = Idioma.t("Ele já tem %s.") % Idioma.t(oferta)
		efeito.emit("erro")
		return false
	if PREFERE_A[bo_item] != oferta:
		bo_aviso = Idioma.t("Ele recusa: prefere %s a %s.") % [Idioma.t(bo_item), Idioma.t(oferta)]
		efeito.emit("erro")
		return false
	bo_item = oferta
	bo_centavos += 1
	bo_aviso = Idioma.t("Troca feita! Ele pagou mais um centavo e agora tem %s.") % Idioma.t(bo_item)
	efeito.emit("acerto")
	return bo_centavos >= 3 and bo_item == "Bicicleta"


func _tecla_bo(tecla: Key) -> bool:
	var r := false
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			bo_sel = posmod(bo_sel - 1, ITENS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			bo_sel = posmod(bo_sel + 1, ITENS.size())
		KEY_ENTER, KEY_KP_ENTER:
			r = _oferecer_bo(bo_sel)
		KEY_1, KEY_KP_1:
			r = _oferecer_bo(0)
		KEY_2, KEY_KP_2:
			r = _oferecer_bo(1)
		KEY_3, KEY_KP_3:
			r = _oferecer_bo(2)
	_atualizar_bo()
	return r


func _texto_bo() -> String:
	var fim := bo_aviso if bo_aviso != "" else Idioma.t("Setas e Enter, ou teclas 1, 2 e 3: oferecer um item.")
	return Idioma.t("Faça o agente dar a volta no círculo e pagar três centavos.") + "\n" + fim


# --- Utilidade, vida e dinheiro ---

func _criar_utilidade() -> void:
	_abrir(E_UTILIDADE)
	_titulo("Preferências viram números", 26.0, Vector3(0, 31, -10))
	_carta("von Neumann e Morgenstern", "1944: as regras garantem uma utilidade", Vector3(-17, 21, -6), AZUL, 24.0)
	# A régua: 0 no pior, 1 no melhor, e o prêmio no meio.
	_objeto(Kit.caixa(0.3, 16, 0.3, Kit.luz(CLARO, 0.8), Vector3(17, 15, -8)))
	_texto("1: o melhor", 1.1, VERDE, Vector3(22, 23, -7))
	_texto("0: o pior", 1.1, VERMELHO, Vector3(21.5, 7, -7))
	_objeto(Kit.caixa(1.6, 0.4, 0.5, Kit.luz(AMARELO, 1.6), Vector3(17, 7 + 0.7 * 16, -7.8)))
	_texto("prêmio: 0,7", 1.1, AMARELO, Vector3(22, 7 + 0.7 * 16, -7))
	_placa([{"t": "Com 70% de chance do melhor, tanto faz: o prêmio vale 0,7", "tam": 36}], 24.0, Vector3(-17, 10, -6), {"altura": 200, "centro": true, "borda": AMARELO})


func _criar_vida() -> void:
	_abrir(E_VIDA)
	_titulo("O preço de um risco", 20.0, Vector3(0, 31, -10))
	_carta("Micromorte", "1 chance em 1 milhão de morrer", Vector3(-17, 21, -6), VERMELHO, 22.0)
	_carta("370 km de carro", "cerca de 1 micromorte", Vector3(-17, 11, -6), LARANJA, 22.0)
	_carta("QALY", "1 ano de vida com saúde plena", Vector3(17, 21, -6), VERDE, 22.0)
	_carta("Pacientes renais", "2 anos de diálise valem 1 de saúde", Vector3(17, 11, -6), AZUL, 22.0)
	_texto("cerca de 50 dólares por micromorte, a preços de 2009", 1.0, CLARO, Vector3(0, 4, -6.5))


func _criar_dinheiro() -> void:
	_abrir(E_DINHEIRO)
	_titulo("A utilidade do dinheiro", 22.0, Vector3(0, 31, -10))
	_carta("Ficar com o milhão", "utilidade 8", Vector3(-20, 21, -6), VERDE, 18.0)
	_carta("Cara ou coroa", "(5 + 9) / 2 = 7", Vector3(-20, 11, -6), LARANJA, 18.0)
	# Curva côncava: a utilidade cresce mais devagar que o dinheiro.
	var pts := PackedVector3Array()
	for i in 41:
		var x := i / 40.0
		pts.append(Vector3(4 + x * 22.0, 6 + log(1.0 + 9.0 * x) / log(10.0) * 15.0, -8))
	_objeto(Kit.tubo(pts, 0.2, Kit.luz(AMARELO, 1.5)))
	_objeto(Kit.caixa(23, 0.12, 0.12, Kit.luz(CLARO, 0.6), Vector3(15.5, 6, -8)))
	_texto("dinheiro →", 1.0, CLARO, Vector3(24, 4.6, -7.5))
	_texto("utilidade", 1.0, CLARO, Vector3(4, 22.5, -7.5))
	_texto("Bernoulli, 1738", 1.1, AMARELO, Vector3(18, 23.5, -7.5))
	_dinheiro_depois = _escondido()
	var antigo := _pai
	_pai = _dinheiro_depois
	_texto("certo: 400 | média: 500 | seguro: 100", 1.1, VERDE, Vector3(15, 2.6, -7))
	_pai = antigo
	_dinheiro_depois.visible = false


func _criar_maldicao() -> void:
	_abrir(E_MALDICAO)
	_titulo("A maldição do otimizador", 24.0, Vector3(0, 31, -10))
	# Trinta barras de estimativa: todas valem o mesmo de verdade, mas o erro espalha as alturas.
	var rng := RandomNumberGenerator.new()
	rng.seed = 16
	var maior := -INF
	var alturas: Array[float] = []
	for i in 30:
		var h := 8.0 + rng.randfn(0.0, 1.0) * 3.0
		alturas.append(h)
		maior = maxf(maior, h)
	for i in 30:
		var h: float = alturas[i]
		var cor := AMARELO if h == maior else AZUL.darkened(0.35)
		_objeto(Kit.caixa(0.9, h, 0.5, Kit.solido(cor, 0.1, 0.6, 0.0), Vector3(-29 + i * 1.2, 4 + h / 2.0, -8)))
	_objeto(Kit.caixa(37, 0.12, 0.12, Kit.luz(CLARO, 0.8), Vector3(-11.5, 12, -7.6)))
	_texto("valor verdadeiro de todos", 1.0, CLARO, Vector3(12, 12, -7.3))
	_texto("a escolhida: a que errou mais para cima", 1.0, AMARELO, Vector3(-11.5, 25, -7.3))
	_maldicao_depois = _escondido()
	var antigo := _pai
	_pai = _maldicao_depois
	_placa([
		{"t": "Decepção média", "tam": 42, "forte": true, "cor": LARANJA},
		{"t": "3 opções: 0,85 desvio", "tam": 36},
		{"t": "10 opções: 1,5", "tam": 36},
		{"t": "30 opções: 2", "tam": 36},
	], 16.0, Vector3(23, 16, -6), {"altura": 320, "centro": true, "borda": LARANJA})
	_pai = antigo
	_maldicao_depois.visible = false


# --- Allais (desafio) ---

func _criar_allais() -> void:
	_abrir(E_ALLAIS)
	_titulo("A pegadinha de Allais", 22.0, Vector3(0, 31, -10))
	_placa_al = _placa([""], 30.0, Vector3(-4, 11.5, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_carta("Maurice Allais", "1953", Vector3(26, 13, -6), AZUL, 12.0)
	_texto("U(0) = 0", 1.1, CLARO, Vector3(26, 6, -6.5))
	_atualizar_al()


func coerente(escolhas: Array) -> bool:
	return escolhas == [0, 0] or escolhas == [1, 1]


func _atualizar_al() -> void:
	var linhas: Array = []
	for p in 2:
		var ativo := p == al_passo
		linhas.append({"t": Idioma.t("Escolha %d") % (p + 1), "tam": 40, "forte": true, "cor": AMARELO if ativo else CLARO})
		for k in 2:
			var marcado := p < al_escolhas.size() and al_escolhas[p] == k
			var sel := ativo and k == al_sel
			var marca := "● " if marcado else ("▶ " if sel else "  ")
			linhas.append({"t": marca + "%d. %s" % [k + 1, Idioma.t(LOTERIAS_ALLAIS[p][k])], "tam": 36, "forte": sel or marcado, "cor": VERDE if marcado else (AMARELO if sel else Color.WHITE)})
	_escrever(_placa_al, linhas)


func _escolher_al(k: int) -> bool:
	al_escolhas.append(k)
	if al_escolhas.size() < 2:
		al_passo = 1
		al_sel = 0
		al_aviso = Idioma.t("Agora, a segunda escolha.")
		return false
	if coerente(al_escolhas):
		return true
	if al_escolhas == [1, 0]:
		al_aviso = Idioma.t("Você escolheu B e C, como a maioria das pessoas. Mas B no lugar de A pede que U(3.000) seja maior que 0,8 × U(4.000), e C no lugar de D pede que seja menor. Nenhuma função utilidade faz as duas coisas. Tente de novo.")
	else:
		al_aviso = Idioma.t("Você escolheu A e D. A no lugar de B pede que U(3.000) seja menor que 0,8 × U(4.000), e D no lugar de C pede que seja maior. Nenhuma função utilidade faz as duas coisas. Tente de novo.")
	al_escolhas.clear()
	al_passo = 0
	al_sel = 0
	efeito.emit("erro")
	return false


func _tecla_al(tecla: Key) -> bool:
	var r := false
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W, KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			al_sel = 1 - al_sel
		KEY_ENTER, KEY_KP_ENTER:
			r = _escolher_al(al_sel)
		KEY_1, KEY_KP_1:
			r = _escolher_al(0)
		KEY_2, KEY_KP_2:
			r = _escolher_al(1)
	_atualizar_al()
	return r


func _texto_al() -> String:
	var fim := al_aviso if al_aviso != "" else Idioma.t("Teclas 1 e 2, ou setas e Enter: escolher.")
	return Idioma.t("Escolha do seu jeito. O jogo confere se existe uma utilidade que explique as duas escolhas.") + "\n" + fim


# --- Vieses e atributos ---

func _criar_vieses() -> void:
	_abrir(E_VIESES)
	_titulo("Previsivelmente irracionais", 26.0, Vector3(0, 31, -10))
	_carta("Ellsberg", "fugir das chances desconhecidas", Vector3(-24, 21, -6), AZUL, 18.0)
	_carta("Enquadramento", "90% vivos ou 10% mortos?", Vector3(0, 21, -6), LARANJA, 18.0)
	_carta("Ancoragem", "o vinho de 200 faz o de 55 parecer barato", Vector3(24, 21, -6), VIOLETA, 18.0)
	# Cem bonequinhos: 90 vivos e 10 não, como frequência.
	for i in 100:
		var p := Vector3(-14 + (i % 20) * 1.4, 4 + int(i / 20.0) * 1.5, -8)
		_objeto(Kit.esfera(0.45, Kit.solido(VERDE if i < 90 else VERMELHO, 0.1, 0.6, 0.0), p, 6))
	_texto("como frequência, a escolha melhora", 1.1, CLARO, Vector3(0, 12.5, -6.5))


func _criar_multi() -> void:
	_abrir(E_MULTI)
	_titulo("Muitos atributos", 18.0, Vector3(0, 31, -10))
	var atributos := [["Custo", AMARELO], ["Ruído", LARANJA], ["Segurança", VERDE]]
	for i in 3:
		_placa([{"t": atributos[i][0], "tam": 44, "forte": true, "cor": atributos[i][1]}], 12.0, Vector3(-24 + i * 14.0, 21, -6), {"altura": 130, "centro": true, "borda": atributos[i][1]})
	_carta("Dominância", "melhor em tudo: o outro sai", Vector3(-17, 9, -6), AZUL, 20.0)
	_carta("Dominância estocástica", "custo provável sempre abaixo", Vector3(17, 9, -6), VIOLETA, 20.0)


# --- Dominância (desafio) ---

func _pos_local(i: int) -> Vector3:
	var custo: float = LOCAIS[i][1]
	var ruido: float = LOCAIS[i][2]
	return Vector3(-30 + (custo - 2.5) * 12.0, 5 + ruido * 0.32, -7)


func dominado(i: int) -> bool:
	var a: Array = LOCAIS[i]
	for j in LOCAIS.size():
		if j == i:
			continue
		var b: Array = LOCAIS[j]
		if float(b[1]) <= float(a[1]) and int(b[2]) <= int(a[2]) and (float(b[1]) < float(a[1]) or int(b[2]) < int(a[2])):
			return true
	return false


func _quem_domina(i: int) -> String:
	var a: Array = LOCAIS[i]
	for j in LOCAIS.size():
		var b: Array = LOCAIS[j]
		if j != i and float(b[1]) <= float(a[1]) and int(b[2]) <= int(a[2]):
			return b[0]
	return ""


func _criar_dominancia() -> void:
	_abrir(E_DOMINANCIA)
	_titulo("Fora os dominados", 20.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(34, 0.15, 0.15, Kit.luz(CLARO, 0.8), Vector3(-13, 4, -8)))
	_objeto(Kit.caixa(0.15, 22, 0.15, Kit.luz(CLARO, 0.8), Vector3(-30, 15, -8)))
	_texto("custo →", 1.1, CLARO, Vector3(0, 2.6, -7.5))
	_texto("ruído ↑", 1.1, CLARO, Vector3(-30, 27, -7.5))
	_texto("melhor: embaixo e à esquerda", 1.0, VERDE, Vector3(-20, 1.2, -7.5))
	for i in LOCAIS.size():
		var p := _pos_local(i)
		var m := Kit.esfera(1.0, _mat_ponto, p, 14)
		_objeto(m)
		_do_pontos.append(m)
		var r := _texto("", 0.95, Color.WHITE, p + Vector3(0, 1.9, 0.3))
		_do_rotulos.append(r)
		var x := _texto("X", 2.2, VERMELHO, p + Vector3(0, 0, 0.8))
		x.visible = false
		_do_x.append(x)
	_placa_do = _placa([""], 16.0, Vector3(23, 15, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_texto("Exemplo inventado", 1.0, CLARO, Vector3(23, 4, -6.5))
	_atualizar_do()


func _atualizar_do() -> void:
	for i in LOCAIS.size():
		var fora := do_descartados.has(i)
		_do_pontos[i].material_override = _mat_ponto_fora if fora else (_mat_ponto_sel if i == do_sel else _mat_ponto)
		_do_x[i].visible = fora
		_do_rotulos[i].text = Idioma.t("%s: %s bi, %d mil") % [LOCAIS[i][0], _num(LOCAIS[i][1]), LOCAIS[i][2]]
		_do_rotulos[i].modulate = AMARELO if i == do_sel else Color.WHITE
	var a: Array = LOCAIS[do_sel]
	_escrever(_placa_do, [
		{"t": a[0], "tam": 48, "forte": true, "cor": AMARELO},
		{"t": Idioma.t("Custo: %s bilhões") % _num(a[1]), "tam": 36},
		{"t": Idioma.t("Vizinhos com ruído: %d mil") % a[2], "tam": 36},
		{"t": Idioma.t("Descartados: %d de 3") % do_descartados.size(), "tam": 38, "forte": true, "cor": VERDE},
	])


func _tecla_do(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			do_sel = posmod(do_sel - 1, LOCAIS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			do_sel = posmod(do_sel + 1, LOCAIS.size())
		KEY_ENTER, KEY_KP_ENTER:
			var nome: String = LOCAIS[do_sel][0]
			if do_descartados.has(do_sel):
				do_aviso = Idioma.t("%s já foi descartado.") % nome
			elif dominado(do_sel):
				do_descartados[do_sel] = true
				do_aviso = Idioma.t("Descartado: %s é mais barato e menos barulhento que %s.") % [_quem_domina(do_sel), nome]
				efeito.emit("acerto")
				if do_descartados.size() >= 3:
					_atualizar_do()
					return true
			else:
				do_aviso = Idioma.t("Ainda não: nenhum local é mais barato e menos barulhento que %s ao mesmo tempo. Ele fica.") % nome
				efeito.emit("erro")
	_atualizar_do()
	return false


func _texto_do() -> String:
	var fim := do_aviso if do_aviso != "" else Idioma.t("← e →: escolher o local. Enter: descartar.")
	return Idioma.t("Descarte os locais dominados.") + "\n" + fim


# --- Rede, informação, especialistas, hoje e fim ---

func _criar_rede() -> void:
	_abrir(E_REDE)
	_titulo("Redes de decisão", 18.0, Vector3(0, 31, -10))
	_placa([{"t": "Local do aeroporto", "tam": 38, "forte": true, "cor": AMARELO}], 14.0, Vector3(-22, 20, -6), {"altura": 140, "centro": true, "borda": AMARELO})
	_texto("decisão: retângulo", 1.0, AMARELO, Vector3(-22, 16.5, -6.5))
	var acaso := [["Tráfego", Vector2(-4, 24)], ["Custo da obra", Vector2(-4, 16)], ["Processos", Vector2(-4, 8)]]
	for a in acaso:
		var e := Kit.esfera(1.0, Kit.solido(AZUL.darkened(0.3), 0.1, 0.6, 0.0), Vector3(a[1].x, a[1].y, -7.5), 16)
		e.scale = Vector3(4.2, 1.6, 1)
		_objeto(e)
		_texto(a[0], 1.0, Color.WHITE, Vector3(a[1].x, a[1].y, -5.8))
	_texto("acaso: elipse", 1.0, AZUL, Vector3(-4, 4.5, -6.5))
	var los := Kit.caixa(4, 4, 0.5, Kit.solido(VERDE.darkened(0.3), 0.1, 0.6, 0.0), Vector3(16, 16, -7.5))
	los.rotation.z = PI / 4
	_objeto(los)
	_texto("U", 2.0, Color.WHITE, Vector3(16, 16, -6.8))
	_texto("utilidade: losango", 1.0, VERDE, Vector3(16, 11.5, -6.5))
	_seta(Vector3(-15, 20, -6.4), Vector3(13, 17, -6.4), CLARO)
	for a in acaso:
		_seta(Vector3(a[1].x + 4.4, a[1].y, -6.6), Vector3(13.2, 16, -6.6), CLARO, 0.09)
	_texto("Lembra das redes do portal 14?", 1.1, CLARO, Vector3(16, 24, -6.5))


func _criar_informacao() -> void:
	_abrir(E_INFORMACAO)
	_titulo("O valor da informação", 22.0, Vector3(0, 31, -10))
	for i in 10:
		var x := -28.0 + i * 4.0
		_objeto(Kit.caixa(3.4, 0.6, 3.4, Kit.solido(Color("#1d3b5a"), 0.1, 0.5, 0.0), Vector3(x, 8, -9)))
		_texto(str(i + 1), 1.1, Color.WHITE, Vector3(x, 9.6, -7.4))
	# A plataforma de sondagem sobre o bloco 3.
	_objeto(Kit.cilindro(0.2, 0.2, 7, Kit.solido(Color("#8a8f9e")), Vector3(-20, 12, -9), 8))
	_objeto(Kit.cilindro(0.0, 1.6, 2.4, Kit.solido(VERMELHO.darkened(0.2)), Vector3(-20, 16.5, -9), 4))
	_texto("sondagem do bloco 3", 1.1, AMARELO, Vector3(-20, 19.5, -8))
	_texto("só um bloco tem petróleo", 1.0, CLARO, Vector3(-10, 5, -7.5))
	_informacao_depois = _escondido()
	var antigo := _pai
	_pai = _informacao_depois
	_carta("A sondagem vale", "o mesmo que um bloco", Vector3(22, 20, -6), VERDE, 18.0)
	_carta("Sem mudar o plano", "a informação não vale nada", Vector3(22, 10, -6), LARANJA, 18.0)
	_pai = antigo
	_informacao_depois.visible = false


func _criar_especialistas() -> void:
	_abrir(E_ESPECIALISTAS)
	_titulo("Sistemas especialistas que decidem", 30.0, Vector3(0, 31, -10))
	_placa([
		{"t": "Do mais provável ao menos provável", "tam": 38, "forte": true, "cor": CLARO},
		{"t": "1. nada de errado", "tam": 36},
		{"t": "2. resfriado forte", "tam": 36},
		{"t": "3. câncer de pulmão", "tam": 36, "forte": true, "cor": VERMELHO},
	], 20.0, Vector3(-18, 18, -6), {"altura": 340, "centro": true, "borda": CLARO})
	_carta("Chance e importância", "a decisão pesa as duas", Vector3(16, 21, -6), VERDE, 20.0)
	_carta("Análise de sensibilidade", "a decisão muda com números parecidos?", Vector3(16, 10, -6), AZUL, 20.0)


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_carta("Kahneman, Nobel de 2002", "a teoria do prospecto", Vector3(-20, 20, -6), AZUL, 20.0)
	_carta("Thaler, Nobel de 2017", "um dos autores de Nudge", Vector3(4, 20, -6), LARANJA, 20.0)
	_carta("QALY como régua", "decidir o que o sistema público paga", Vector3(26, 20, -6), VERDE, 18.0)


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O próximo passo", 18.0, Vector3(0, 31, -10))
	var cartas := [["Utilidade esperada", "chances × desejos", AMARELO], ["Preferências", "regras contra a exploração", VERDE], ["Dominância", "descartar sem contas", AZUL], ["Informação", "quando perguntar", LARANJA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E quando a decisão de hoje muda as decisões de amanhã?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 200, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_BOMBA:
			return _texto_bo()
		E_ALLAIS:
			return _texto_al()
		E_DOMINANCIA:
			return _texto_do()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_BOMBA:
			return _tecla_bo(tecla)
		E_ALLAIS:
			return _tecla_al(tecla)
		E_DOMINANCIA:
			return _tecla_do(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_DINHEIRO:
			_dinheiro_previu = true
		E_MALDICAO:
			_maldicao_previu = true
		E_INFORMACAO:
			_informacao_previu = true


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_dinheiro_depois.visible = _dinheiro_previu or _indice > E_DINHEIRO
	_maldicao_depois.visible = _maldicao_previu or _indice > E_MALDICAO
	_informacao_depois.visible = _informacao_previu or _indice > E_INFORMACAO

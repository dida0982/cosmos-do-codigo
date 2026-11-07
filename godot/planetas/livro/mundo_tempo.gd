class_name MundoTempo
extends MundoEstacoes
## Planeta do livro, portal 15: você é a chuva lá fora, um estado escondido que muda com o tempo.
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
const VERDE_AGUA := Color("#7fd1c7")

const E_PERGUNTA := 0
const E_BUNKER := 1
const E_MARKOV := 2
const E_TAREFAS := 3
const E_GUARDA := 4
const E_PREVER := 5
const E_SUAVIZAR := 6
const E_VITERBI := 7
const E_MOM := 8
const E_KALMAN := 9
const E_PASSARO := 10
const E_DBN := 11
const E_BATERIA := 12
const E_PARTICULAS := 13
const E_ASSOCIACAO := 14
const E_HOJE := 15
const E_FIM := 16

## O mundo do guarda-chuva (figura 15.2 do livro).
const P_CONTINUA := 0.7
const P_COMECA := 0.3
const P_GC_CHUVA := 0.9
const P_GC_SOL := 0.2
const GUARDA_CHUVAS: Array[bool] = [true, true, false, true, true]
const MOTIVOS: Array[String] = [
	"Com guarda-chuva, a chuva fica 4,5 vezes mais provável que o sol.",
	"Ontem já era provável chover, a chuva costuma continuar, e o guarda-chuva apareceu de novo.",
	"Sem guarda-chuva, a chuva fica 8 vezes menos provável que o sol.",
	"O guarda-chuva voltou, mas ontem provavelmente não choveu, e isso também pesa.",
	"Dois dias seguidos de pistas de chuva: a chance sobe de novo.",
]

## Corredor das partículas: casas em volta (a última encosta na primeira) e portas.
const CASAS := 14
const PORTAS: Array[int] = [1, 2, 5, 9]
const INICIO_ROBO := 10
const N_PARTICULAS := 300
const SENSOR_ACERTA := 0.9


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var nuvem := Node3D.new()
		var branco := Kit.solido(Color("#dfe6f2"), 0.15, 0.6, 0.0)
		for p in [Vector3(-0.8, 0, 0), Vector3(0.1, 0.35, 0), Vector3(0.9, 0, 0), Vector3(0, -0.15, 0.3)]:
			nuvem.add_child(Kit.esfera(0.75, branco, p, 12))
		for x in [-0.6, 0.0, 0.6]:
			nuvem.add_child(Kit.cilindro(0.06, 0.06, 0.6, Kit.luz(MundoTempo.AZUL, 1.4), Vector3(x, -1.0, 0), 6))
		formas["nuvem"] = nuvem
		var guarda := Node3D.new()
		guarda.add_child(Kit.capsula(0.6, 2.2, Kit.solido(Color("#3a4a7a"), 0.0, 0.6, 0.0), Vector3(0, -0.2, 0)))
		guarda.add_child(Kit.esfera(0.5, Kit.solido(Color("#e0b48c"), 0.0, 0.6, 0.0), Vector3(0, 1.3, 0), 12))
		guarda.add_child(Kit.cilindro(0.55, 0.55, 0.2, Kit.solido(Color("#1a1d29")), Vector3(0, 1.7, 0), 14))
		formas["guarda"] = guarda
		var passaro := Node3D.new()
		var penas := Kit.solido(Color("#ff8a3d"), 0.1, 0.6, 0.0)
		passaro.add_child(Kit.esfera(0.6, penas, Vector3.ZERO, 12))
		passaro.add_child(Kit.esfera(0.4, penas, Vector3(0.6, 0.35, 0), 10))
		passaro.add_child(Kit.cilindro(0.0, 0.15, 0.4, Kit.solido(Color("#f2c14e")), Vector3(1.05, 0.35, 0), 8))
		var asa := Kit.caixa(0.9, 0.1, 1.6, penas, Vector3(-0.1, 0.3, 0))
		passaro.add_child(asa)
		formas["passaro"] = passaro
		var robo := Node3D.new()
		var corpo := Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4)
		robo.add_child(Kit.caixa(1.6, 1.6, 1.2, corpo, Vector3(0, -0.3, 0)))
		robo.add_child(Kit.caixa(1.1, 0.8, 0.9, corpo, Vector3(0, 0.95, 0)))
		robo.add_child(Kit.caixa(0.7, 0.2, 0.1, Kit.luz(MundoTempo.VERDE_AGUA, 2.0), Vector3(0, 1.0, 0.47)))
		formas["robo"] = robo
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

# Guarda.
var gu_dia := 0
var gu_palpite := 50
var gu_aviso := ""
var _gu_barras: Array[MeshInstance3D] = []
var _gu_valores: Array[Label3D] = []
var _gu_palpite: MeshInstance3D
var _placa_gu: Placa

# Viterbi.
var vi_caminho: Array[int] = []
var vi_aviso := ""
var _vi_traco: Node3D
var _vi_nos := {}
var _placa_vi: Placa

# Partículas.
var pa_robo := INICIO_ROBO
var pa_particulas: Array[int] = []
var pa_passos := 0
var pa_leitura := false
var pa_aviso := ""
var _rng := RandomNumberGenerator.new()
var _pa_colunas: Array[MeshInstance3D] = []
var _pa_robo: Node3D
var _placa_pa: Placa

# Previsões.
var _prever_previu := false
var _kalman_previu := false
var _bateria_previu := false
var _prever_curva: Node3D
var _kalman_depois: Node3D
var _bateria_curva: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 17:
		vias.append({"p": Vector3(-528 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 44, 46, 44, 44, 46, 44, 44, 44, 44, 44, 46, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()
	_rng.seed = 15
	for i in N_PARTICULAS:
		pa_particulas.append(_rng.randi_range(0, CASAS - 1))

	_criar_pergunta()
	_criar_bunker()
	_criar_markov()
	_criar_tarefas()
	_criar_guarda()
	_criar_prever()
	_criar_suavizar()
	_criar_viterbi()
	_criar_mom()
	_criar_kalman()
	_criar_passaro()
	_criar_dbn()
	_criar_bateria()
	_criar_particulas()
	_criar_associacao()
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


## Um guarda-chuva aberto (ou só o cabo, se fechado).
func _guarda_chuva(pos: Vector3, aberto: bool, escala := 1.0) -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.cilindro(0.08, 0.08, 2.2, Kit.solido(Color("#2a2e3a")), Vector3(0, 0, 0), 6))
	if aberto:
		g.add_child(Kit.cilindro(0.05, 1.5, 0.8, Kit.solido(VERMELHO.darkened(0.15), 0.1, 0.6, 0.0), Vector3(0, 1.3, 0), 16))
	else:
		g.add_child(Kit.cilindro(0.05, 0.25, 1.4, Kit.solido(VERMELHO.darkened(0.4), 0.0, 0.6, 0.0), Vector3(0, 0.6, 0), 8))
	g.position = pos
	g.scale = Vector3.ONE * escala
	_objeto(g)
	return g


## Uma curva em forma de sino, de largura sigma, centrada em media.
func _sino(media: float, sigma: float, escala_x: float, origem: Vector3, altura: float, cor: Color) -> MeshInstance3D:
	var pts := PackedVector3Array()
	for i in 111:
		var x := -5.0 + i * 0.1
		var y := exp(-0.5 * pow((x - media) / sigma, 2)) / sigma
		pts.append(origem + Vector3(x * escala_x, y * altura, 0))
	var m := Kit.tubo(pts, 0.15, Kit.luz(cor, 1.4))
	_objeto(m)
	return m


# --- Pergunta, bunker, Markov e tarefas ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("O mundo não para", 20.0, Vector3(0, 31, -10))
	_carta("Portal 14", "um mundo parado", Vector3(-22, 20, -6), AZUL, 16.0)
	_carta("Portal 15", "um mundo que muda", Vector3(0, 20, -6), AMARELO, 16.0)
	_seta(Vector3(-13.5, 20, -6.4), Vector3(-8.5, 20, -6.4), CLARO)
	_placa([{"t": "E se as coisas mudarem com o tempo, e o agente precisar acompanhar?", "tam": 40, "forte": true, "cor": VERMELHO}], 22.0, Vector3(22, 17, -6), {"altura": 300, "centro": true, "borda": VERMELHO})
	_texto("açúcar no sangue, hora a hora", 1.1, CLARO, Vector3(0, 12, -6.5))


func _criar_bunker() -> void:
	_abrir(E_BUNKER)
	_titulo("O guarda no bunker", 20.0, Vector3(0, 31, -10))
	# O bunker: uma caixa escura abaixo da linha do chão, com o guarda dentro.
	_objeto(Kit.caixa(14, 7, 4, Kit.solido(Color("#2a2e3a"), 0.0, 0.8, 0.0), Vector3(-20, 6, -10)))
	_objeto(Kit.capsula(0.6, 2.2, Kit.solido(Color("#3a4a7a"), 0.0, 0.6, 0.0), Vector3(-23, 6, -7.6)))
	_objeto(Kit.esfera(0.5, Kit.solido(Color("#e0b48c")), Vector3(-23, 7.6, -7.6), 12))
	_guarda_chuva(Vector3(-16, 6, -7.6), true, 0.9)
	_texto("guarda   diretor", 1.0, CLARO, Vector3(-20, 2, -6.5))
	_placa([
		{"t": "Transição", "tam": 44, "forte": true, "cor": AZUL},
		{"t": "choveu ontem: 70% de chuva", "tam": 34},
		{"t": "não choveu: 30%", "tam": 34},
	], 18.0, Vector3(4, 20, -6), {"altura": 260, "centro": true, "borda": AZUL})
	_placa([
		{"t": "Sensor", "tam": 44, "forte": true, "cor": VERMELHO},
		{"t": "com chuva: guarda-chuva 90%", "tam": 34},
		{"t": "sem chuva: guarda-chuva 20%", "tam": 34},
	], 18.0, Vector3(24, 20, -6), {"altura": 260, "centro": true, "borda": VERMELHO})
	_carta("Escondido", "a chuva", Vector3(4, 9, -6), AZUL, 14.0)
	_carta("Visível", "o guarda-chuva", Vector3(24, 9, -6), VERMELHO, 14.0)
	_texto("Exemplo do livro", 1.0, CLARO, Vector3(14, 3, -6.5))


func _criar_markov() -> void:
	_abrir(E_MARKOV)
	_titulo("Só o ontem importa", 20.0, Vector3(0, 31, -10))
	for i in 5:
		var x := -26.0 + i * 9.0
		_placa([{"t": "Chuva %d" % i, "tam": 40, "forte": true, "cor": AZUL}], 7.0, Vector3(x, 20, -6), {"altura": 140, "centro": true, "borda": AZUL})
		if i < 4:
			_seta(Vector3(x + 3.9, 20, -6.4), Vector3(x + 5.1, 20, -6.4), CLARO)
	_carta("Markov", "o hoje depende só do ontem", Vector3(-12, 9, -6), AMARELO, 20.0)
	_carta("Estacionário", "as regras não mudam com os dias", Vector3(12, 9, -6), VERDE, 20.0)
	_texto("Andrei Markov, 1913: letras de um poema de Púchkin", 1.0, CLARO, Vector3(0, 3, -6.5))


func _criar_tarefas() -> void:
	_abrir(E_TAREFAS)
	_titulo("Quatro perguntas sobre o tempo", 28.0, Vector3(0, 31, -10))
	var t := [["Filtragem", "chove hoje?", AZUL], ["Previsão", "vai chover?", VERDE], ["Suavização", "choveu na quarta?", AMARELO], ["Mais provável", "qual a história?", LARANJA]]
	for i in 4:
		_carta(t[i][0], t[i][1], Vector3(-27 + i * 18.0, 20, -6), t[i][2], 16.0)
	_texto("cada uma custa contas proporcionais ao número de dias", 1.1, CLARO, Vector3(0, 11, -6.5))


# --- Guarda (desafio) ---

## P(chuva no dia d | guarda-chuvas até d), pela filtragem do livro, começando em 50%.
func filtragem() -> Array[float]:
	var r: Array[float] = []
	var f := 0.5
	for e in GUARDA_CHUVAS:
		var p := f * P_CONTINUA + (1.0 - f) * P_COMECA
		var a := p * (P_GC_CHUVA if e else 1.0 - P_GC_CHUVA)
		var b := (1.0 - p) * (P_GC_SOL if e else 1.0 - P_GC_SOL)
		f = a / (a + b)
		r.append(f)
	return r


func _x_dia(d: int) -> float:
	return -27.0 + d * 7.0


func _criar_guarda() -> void:
	_abrir(E_GUARDA)
	_titulo("Você é o guarda", 18.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(36, 0.15, 0.15, Kit.luz(CLARO, 0.8), Vector3(-13, 7, -8)))
	for d in 5:
		var x := _x_dia(d)
		_guarda_chuva(Vector3(x, 4.2, -7), GUARDA_CHUVAS[d], 0.7)
		_texto(Idioma.t("dia %d") % (d + 1), 1.0, CLARO, Vector3(x, 2.2, -6.5))
		var b := Kit.caixa(3.0, 1, 0.6, Kit.solido(AZUL.darkened(0.45), 0.05, 0.7, 0.0), Vector3(x, 7, -8))
		b.visible = false
		_objeto(b)
		_gu_barras.append(b)
		var r := _texto("", 1.0, Color.WHITE, Vector3(x, 5, -7.5))
		_gu_valores.append(r)
	_texto("chance de chuva", 1.0, CLARO, Vector3(-13, 24, -7))
	_gu_palpite = Kit.caixa(3.6, 0.35, 0.8, Kit.luz(AMARELO, 1.6), Vector3.ZERO)
	_objeto(_gu_palpite)
	_placa_gu = _placa([""], 18.0, Vector3(23, 13, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_gu()


func _atualizar_gu() -> void:
	var f := filtragem()
	for d in 5:
		var feito := d < gu_dia
		_gu_barras[d].visible = feito
		var h := maxf(0.1, f[d] * 15.0)
		_gu_barras[d].scale = Vector3(1, h, 1)
		_gu_barras[d].position.y = 7.0 + h / 2.0
		_gu_valores[d].text = ("%d%%" % int(round(f[d] * 100))) if feito else ""
		_gu_valores[d].position.y = 8.0 + h
	_gu_palpite.visible = gu_dia < 5
	if gu_dia < 5:
		_gu_palpite.position = Vector3(_x_dia(gu_dia), 7.0 + gu_palpite / 100.0 * 15.0, -7.4)
	var linhas: Array = []
	if gu_dia < 5:
		linhas.append({"t": Idioma.t("Manhã %d de 5") % (gu_dia + 1), "tam": 44, "forte": true, "cor": AMARELO})
		linhas.append({"t": "O diretor trouxe o guarda-chuva." if GUARDA_CHUVAS[gu_dia] else "O diretor veio sem guarda-chuva.", "tam": 36})
		linhas.append({"t": Idioma.t("Seu palpite: %d%%") % gu_palpite, "tam": 44, "forte": true})
	else:
		linhas.append({"t": "Cinco manhãs", "tam": 44, "forte": true, "cor": VERDE})
	_escrever(_placa_gu, linhas)


func _tecla_gu(tecla: Key) -> bool:
	if gu_dia >= 5:
		return false
	match tecla:
		KEY_LEFT, KEY_A, KEY_DOWN, KEY_S:
			gu_palpite = maxi(0, gu_palpite - 10)
		KEY_RIGHT, KEY_D, KEY_UP, KEY_W:
			gu_palpite = mini(100, gu_palpite + 10)
		KEY_ENTER, KEY_KP_ENTER:
			var certo := filtragem()[gu_dia] * 100.0
			if absf(gu_palpite - certo) <= 10.0:
				gu_aviso = Idioma.t("Isso! A conta deu %d%%.") % int(round(certo))
				gu_dia += 1
				efeito.emit("acerto")
				if gu_dia >= 5:
					_atualizar_gu()
					return true
			else:
				var lado := Idioma.t("mais alta") if certo > gu_palpite else Idioma.t("mais baixa")
				gu_aviso = Idioma.t("Ainda não: a chance é %s.") % lado + " " + Idioma.t(MOTIVOS[gu_dia])
				efeito.emit("erro")
	_atualizar_gu()
	return false


func _texto_gu() -> String:
	var fim := gu_aviso if gu_aviso != "" else Idioma.t("← e →: mudar o palpite. Enter: confirmar.")
	return Idioma.t("Qual a chance de estar chovendo?") + "\n" + fim


# --- Prever e suavizar ---

func _criar_prever() -> void:
	_abrir(E_PREVER)
	_titulo("Olhar para o futuro", 20.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(42, 0.15, 0.15, Kit.luz(CLARO, 0.8), Vector3(-6, 4, -8)))
	_objeto(Kit.caixa(42, 0.08, 0.08, Kit.luz(CLARO, 0.4), Vector3(-6, 4 + 0.5 * 18.0, -8)))
	_texto("50%", 1.0, CLARO, Vector3(-28.5, 4 + 0.5 * 18.0, -7.5))
	_prever_curva = Node3D.new()
	_pai.add_child(_prever_curva)
	var antigo := _pai
	_pai = _prever_curva
	var p := filtragem()[1]
	var pts := PackedVector3Array()
	for k in 21:
		pts.append(Vector3(-27 + k * 2.0, 4 + p * 18.0, -7.6))
		p = p * P_CONTINUA + (1.0 - p) * P_COMECA
	_objeto(Kit.tubo(pts, 0.2, Kit.luz(AMARELO, 1.6)))
	_texto("dias sem evidência →", 1.1, CLARO, Vector3(-6, 2.2, -7))
	_pai = antigo
	_prever_curva.visible = false
	_placa([{"t": "Dia 2", "tam": 44, "forte": true, "cor": AZUL}, {"t": "88% de chuva", "tam": 40}], 14.0, Vector3(26, 21, -6), {"altura": 220, "centro": true, "borda": AZUL})


func _criar_suavizar() -> void:
	_abrir(E_SUAVIZAR)
	_titulo("Olhar para trás", 20.0, Vector3(0, 31, -10))
	_carta("Dia 1, filtragem", "82% de chuva", Vector3(-20, 20, -6), AZUL, 18.0)
	_carta("Dia 1, suavização", "88% de chuva", Vector3(20, 20, -6), VERDE, 18.0)
	_seta(Vector3(-10.5, 20, -6.4), Vector3(10.5, 20, -6.4), CLARO)
	_texto("+ o guarda-chuva do dia 2", 1.2, AMARELO, Vector3(0, 22, -6.5))
	_carta("Para a frente", "a mensagem do começo", Vector3(-12, 9, -6), AZUL, 18.0)
	_carta("Para trás", "a mensagem do fim", Vector3(12, 9, -6), LARANJA, 18.0)


# --- Viterbi (desafio) ---

## Chance conjunta de uma sequência de chuva (1) e sol (0) com os cinco guarda-chuvas.
func chance_caminho(c: Array) -> float:
	var p := 0.5
	for i in c.size():
		var s: int = c[i]
		if i > 0:
			var pc := P_CONTINUA if c[i - 1] == 1 else P_COMECA
			p *= pc if s == 1 else 1.0 - pc
		var e: bool = GUARDA_CHUVAS[i]
		if s == 1:
			p *= P_GC_CHUVA if e else 1.0 - P_GC_CHUVA
		else:
			p *= P_GC_SOL if e else 1.0 - P_GC_SOL
	return p


func melhor_caminho() -> Array[int]:
	var melhor: Array[int] = []
	var mp := -1.0
	for n in 32:
		var c: Array[int] = []
		for i in 5:
			c.append((n >> (4 - i)) & 1)
		var p := chance_caminho(c)
		if p > mp:
			mp = p
			melhor = c
	return melhor


func _pos_vi(dia: int, chuva: int) -> Vector3:
	return Vector3(-27 + dia * 8.0, 19.0 if chuva == 1 else 10.0, -6.5)


func _criar_viterbi() -> void:
	_abrir(E_VITERBI)
	_titulo("A história mais provável", 24.0, Vector3(0, 31, -10))
	for d in 5:
		_guarda_chuva(Vector3(-27 + d * 8.0, 23.5, -7), GUARDA_CHUVAS[d], 0.7)
		for s in 2:
			var n := Kit.esfera(1.0, Kit.solido(AZUL if s == 1 else AMARELO, 0.1, 0.6, 0.0), _pos_vi(d, s), 12)
			_objeto(n)
			_vi_nos[Vector2i(d, s)] = n
		_texto(Idioma.t("dia %d") % (d + 1), 1.0, CLARO, Vector3(-27 + d * 8.0, 6.8, -6.5))
	_texto("chuva", 1.2, AZUL, Vector3(-32.5, 19, -6.5))
	_texto("sol", 1.2, AMARELO, Vector3(-32.5, 10, -6.5))
	_vi_traco = Node3D.new()
	_pai.add_child(_vi_traco)
	_placa_vi = _placa([""], 18.0, Vector3(23, 14, -6), {"altura": 440, "centro": true, "borda": AMARELO})
	_atualizar_vi()


func _atualizar_vi() -> void:
	for c in _vi_traco.get_children():
		c.queue_free()
	var mat := Kit.luz(VERDE, 1.6)
	for i in vi_caminho.size():
		var a := _pos_vi(i, vi_caminho[i])
		var marca := Kit.esfera(1.35, Kit.luz(VERDE, 0.9), a + Vector3(0, 0, -0.4), 12)
		_vi_traco.add_child(marca)
		if i > 0:
			_vi_traco.add_child(_cilindro_entre(_pos_vi(i - 1, vi_caminho[i - 1]), a, 0.2, mat))
	var linhas: Array = [{"t": Idioma.t("Dias escolhidos: %d de 5") % vi_caminho.size(), "tam": 40, "forte": true, "cor": AMARELO}]
	if vi_caminho.size() == 5:
		var r := chance_caminho(melhor_caminho()) / chance_caminho(vi_caminho)
		linhas.append({"t": Idioma.t("Chance do seu caminho: %s em 1.000") % _num(chance_caminho(vi_caminho) * 1000.0, 1), "tam": 34})
		if r > 1.0001:
			linhas.append({"t": Idioma.t("Existe um caminho %s vezes mais provável.") % _num(r, 1), "tam": 34, "cor": LARANJA})
	linhas.append({"t": "↑ chuva   ↓ sem chuva   ← desfazer", "tam": 32, "cor": CLARO})
	_escrever(_placa_vi, linhas)


func _tecla_vi(tecla: Key) -> bool:
	match tecla:
		KEY_UP, KEY_W:
			if vi_caminho.size() < 5:
				vi_caminho.append(1)
		KEY_DOWN, KEY_S:
			if vi_caminho.size() < 5:
				vi_caminho.append(0)
		KEY_LEFT, KEY_A, KEY_BACKSPACE:
			if not vi_caminho.is_empty():
				vi_caminho.pop_back()
			vi_aviso = ""
	if vi_caminho.size() == 5 and (tecla == KEY_UP or tecla == KEY_W or tecla == KEY_DOWN or tecla == KEY_S):
		var melhor := melhor_caminho()
		if vi_caminho == melhor:
			_atualizar_vi()
			return true
		var dia := 0
		while vi_caminho[dia] == melhor[dia]:
			dia += 1
		var pista := Idioma.t("No dia %d, o diretor trouxe o guarda-chuva.") % (dia + 1) if GUARDA_CHUVAS[dia] else Idioma.t("No dia %d, o diretor veio sem guarda-chuva.") % (dia + 1)
		vi_aviso = Idioma.t("Ainda não: existe uma história mais provável.") + " " + pista + " " + Idioma.t("Use ← para desfazer.")
		efeito.emit("erro")
	_atualizar_vi()
	return false


func _texto_vi() -> String:
	var fim := vi_aviso if vi_aviso != "" else Idioma.t("↑: chuva. ↓: sem chuva. ←: desfazer o último dia.")
	return Idioma.t("Monte a história do tempo nos cinco dias.") + "\n" + fim


# --- MOM, Kalman e pássaro ---

func _criar_mom() -> void:
	_abrir(E_MOM)
	_titulo("Modelos ocultos de Markov", 26.0, Vector3(0, 31, -10))
	# Um labirinto pequeno, com discos do tamanho da chance de o robô estar em cada casa.
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for y in 4:
		for x in 8:
			var p := Vector3(-30 + x * 3.2, 9 + y * 3.2, -8)
			if rng.randf() < 0.18:
				_objeto(Kit.caixa(3.0, 3.0, 1.0, Kit.solido(ESCURO, 0.0, 0.7, 0.0), p))
			else:
				var r := 0.15 + 0.9 * pow(rng.randf(), 4)
				var d := Kit.cilindro(r, r, 0.2, Kit.solido(AZUL, 0.2, 0.6, 0.0), p + Vector3(0, 0, 0.5), 16)
				d.rotation.x = PI / 2
				_objeto(d)
	_texto("tamanho do disco: chance de o robô estar ali", 1.0, CLARO, Vector3(-19, 6.4, -6.5))
	_carta("Sensores com 20% de erro", "erram algo em 59% das leituras", Vector3(16, 21, -6), VERMELHO, 22.0)
	_carta("Depois de 25 passos", "erro de até duas casas", Vector3(16, 11, -6), VERDE, 22.0)


func _criar_kalman() -> void:
	_abrir(E_KALMAN)
	_titulo("O filtro de Kalman", 20.0, Vector3(0, 31, -10))
	var origem := Vector3(-12, 5, -7.5)
	_objeto(Kit.caixa(36, 0.12, 0.12, Kit.luz(CLARO, 0.6), origem + Vector3(1.6, 0, 0)))
	_sino(0.0, sqrt(5.0), 3.2, origem, 14.0, AZUL)
	_sino(2.5, 1.0, 3.2, origem, 14.0, VERMELHO)
	_texto("previsão: 0", 1.1, AZUL, origem + Vector3(-8, 8, 0.3))
	_texto("sensor: 2,5", 1.1, VERMELHO, origem + Vector3(12.5, 14.5, 0.3))
	_kalman_depois = Node3D.new()
	_pai.add_child(_kalman_depois)
	var antigo := _pai
	_pai = _kalman_depois
	_sino(2.5 * 5.0 / 6.0, sqrt(5.0 / 6.0), 3.2, origem, 14.0, VERDE)
	_texto("nova estimativa: 2,08", 1.2, VERDE, origem + Vector3(4.5, 17.5, 0.3))
	_pai = antigo
	_kalman_depois.visible = false
	_carta("Apollo", "o filtro ajudou a navegação", Vector3(25, 20, -6), AMARELO, 16.0)
	_texto("Exemplo do livro", 1.0, CLARO, Vector3(25, 12, -6.5))


func _criar_passaro() -> void:
	_abrir(E_PASSARO)
	_titulo("Quando o sino não basta", 24.0, Vector3(0, 31, -10))
	_objeto(Kit.cilindro(1.6, 2.0, 18, Kit.solido(Color("#6b4a2e"), 0.0, 0.8, 0.0), Vector3(-10, 10, -9), 14))
	_objeto(Kit.esfera(5, Kit.solido(Color("#2f7a3a"), 0.0, 0.8, 0.0), Vector3(-10, 21, -9), 14))
	_seta(Vector3(-28, 12, -6), Vector3(-14, 12, -6), LARANJA)
	_texto("Kalman: o centro fica no tronco", 1.1, VERMELHO, Vector3(-10, 3, -6))
	_seta(Vector3(-14, 12, -5), Vector3(-6, 17, -5), VERDE)
	_seta(Vector3(-14, 12, -5), Vector3(-6, 6, -5), VERDE)
	_carta("Filtro de comutação", "um filtro para cada manobra", Vector3(18, 19, -6), VERDE, 22.0)
	_carta("Pesos", "quem explica melhor as medidas", Vector3(18, 9, -6), AMARELO, 22.0)


# --- DBN e bateria ---

func _criar_dbn() -> void:
	_abrir(E_DBN)
	_titulo("Redes bayesianas dinâmicas", 26.0, Vector3(0, 31, -10))
	for f in 3:
		var x := -26.0 + f * 12.0
		_placa([{"t": Idioma.t("Chuva %d") % f, "tam": 38, "forte": true, "cor": AZUL}], 9.0, Vector3(x, 21, -6), {"altura": 140, "centro": true, "borda": AZUL})
		_placa([{"t": Idioma.t("Guarda-chuva %d") % f, "tam": 34, "forte": true, "cor": VERMELHO}], 9.0, Vector3(x, 12, -6), {"altura": 140, "centro": true, "borda": VERMELHO})
		_seta(Vector3(x, 18.6, -6.4), Vector3(x, 14.4, -6.4), CLARO)
		if f < 2:
			_seta(Vector3(x + 4.7, 21, -6.4), Vector3(x + 7.3, 21, -6.4), CLARO)
	_texto("uma fatia por dia, copiada", 1.1, CLARO, Vector3(-14, 6.5, -6.5))
	_carta("Rede dinâmica", "160 números", Vector3(20, 21, -6), VERDE, 18.0)
	_carta("Modelo oculto de Markov", "cerca de 1 trilhão", Vector3(20, 11, -6), VERMELHO, 18.0)
	_texto("20 variáveis de sim ou não, 3 pais cada", 1.0, CLARO, Vector3(20, 5.5, -6.5))


func _criar_bateria() -> void:
	_abrir(E_BATERIA)
	_titulo("O sensor que mente", 20.0, Vector3(0, 31, -10))
	# Leituras: vinte vezes 5 e depois zeros.
	var origem := Vector3(-30, 5, -7.5)
	for t in 24:
		var v := 5 if t < 20 else 0
		_objeto(Kit.esfera(0.35, Kit.luz(VERMELHO if v == 0 else CLARO, 1.2), origem + Vector3(t * 1.4, v * 3.0, 0), 8))
	_texto("leituras do medidor", 1.0, CLARO, origem + Vector3(16, 18.5, 0))
	_bateria_curva = Node3D.new()
	_pai.add_child(_bateria_curva)
	var antigo := _pai
	_pai = _bateria_curva
	var pts := PackedVector3Array()
	for t in 24:
		# Como na figura 15.14: a crença cai com o primeiro zero e despenca com o segundo.
		var crenca := 5.0 if t < 20 else (2.5 if t == 20 else 0.3)
		pts.append(origem + Vector3(t * 1.4, crenca * 3.0 + 1.3, 0.4))
	_objeto(Kit.tubo(pts, 0.18, Kit.luz(AMARELO, 1.5)))
	_texto("crença do robô: a bateria acabou!", 1.1, AMARELO, origem + Vector3(36, 5.5, 0.5))
	_pai = antigo
	_bateria_curva.visible = false
	_carta("Falha passageira", "3% de chance de marcar 0 por engano", Vector3(23, 20, -6), VERDE, 20.0)
	_carta("Falha que dura", "variável nova: medidor quebrado", Vector3(23, 10, -6), LARANJA, 20.0)


# --- Partículas (desafio) ---

func _x_casa(c: int) -> float:
	return -30.0 + c * 3.0


func _criar_particulas() -> void:
	_abrir(E_PARTICULAS)
	_titulo("Uma nuvem de palpites", 22.0, Vector3(0, 31, -10))
	for c in CASAS:
		var x := _x_casa(c)
		_objeto(Kit.caixa(2.8, 0.4, 2.0, Kit.solido(ESCURO, 0.0, 0.7, 0.0), Vector3(x, 4, -8)))
		if PORTAS.has(c):
			_objeto(Kit.caixa(2.0, 3.6, 0.3, Kit.solido(Color("#8a5a3a"), 0.0, 0.7, 0.0), Vector3(x, 6.2, -9.2)))
		var col := Kit.caixa(1.6, 1, 0.8, Kit.solido(AZUL.darkened(0.4), 0.05, 0.7, 0.0), Vector3(x, 4.5, -7.4))
		_objeto(col)
		_pa_colunas.append(col)
	_texto("altura: quantas partículas acham que o robô está ali", 1.0, CLARO, Vector3(-10.5, 1.6, -6.5))
	_pa_robo = Node3D.new()
	var corpo := Kit.solido(Color("#dfe6f2"), 0.1, 0.35, 0.4)
	_pa_robo.add_child(Kit.caixa(1.6, 1.6, 1.2, corpo, Vector3(0, 0, 0)))
	_pa_robo.add_child(Kit.caixa(0.7, 0.2, 0.1, Kit.luz(VERDE_AGUA, 2.0), Vector3(0, 0.3, 0.62)))
	_objeto(_pa_robo)
	_placa_pa = _placa([""], 16.0, Vector3(25, 14, -6), {"altura": 460, "centro": true, "borda": AMARELO})
	_atualizar_pa()


func perto_do_robo() -> float:
	var n := 0
	for q in pa_particulas:
		var d := absi(q - pa_robo)
		if mini(d, CASAS - d) <= 1:
			n += 1
	return float(n) / pa_particulas.size()


func _atualizar_pa() -> void:
	var cont: Array[int] = []
	cont.resize(CASAS)
	cont.fill(0)
	for q in pa_particulas:
		cont[q] += 1
	for c in CASAS:
		var h := maxf(0.05, cont[c] / float(N_PARTICULAS) * 22.0)
		_pa_colunas[c].scale = Vector3(1, h, 1)
		_pa_colunas[c].position.y = 4.3 + h / 2.0
	_pa_robo.position = Vector3(_x_casa(pa_robo), 2.2, -6.2)
	var linhas: Array = [
		{"t": Idioma.t("Passos: %d") % pa_passos, "tam": 40, "forte": true},
		{"t": (Idioma.t("Sensor: porta!") if pa_leitura else Idioma.t("Sensor: parede")) if pa_passos > 0 else Idioma.t("Sensor: ainda não leu"), "tam": 38, "cor": AMARELO},
		{"t": Idioma.t("Perto do robô: %d%%") % int(round(perto_do_robo() * 100)), "tam": 40, "forte": true, "cor": VERDE},
		{"t": "meta: 80%", "tam": 32, "cor": CLARO},
	]
	_escrever(_placa_pa, linhas)


func _passo_pa(d: int) -> void:
	pa_robo = posmod(pa_robo + d, CASAS)
	pa_passos += 1
	pa_leitura = PORTAS.has(pa_robo)
	# 1. Cada partícula anda como o robô, com um pouco de erro.
	var novas: Array[int] = []
	var pesos: Array[float] = []
	for q in pa_particulas:
		var u := _rng.randf()
		var anda := d if u < 0.9 else (0 if u < 0.95 else 2 * d)
		var n := posmod(q + anda, CASAS)
		novas.append(n)
		# 2. Peso: o quanto a partícula combina com a leitura do sensor.
		pesos.append(SENSOR_ACERTA if PORTAS.has(n) == pa_leitura else 1.0 - SENSOR_ACERTA)
	# 3. Novo sorteio, copiando mais as partículas pesadas.
	var total := 0.0
	for w in pesos:
		total += w
	var sorteadas: Array[int] = []
	for i in N_PARTICULAS:
		var alvo := _rng.randf() * total
		var acum := 0.0
		for k in novas.size():
			acum += pesos[k]
			if acum >= alvo:
				sorteadas.append(novas[k])
				break
	pa_particulas = sorteadas


func _tecla_pa(tecla: Key) -> bool:
	match tecla:
		KEY_RIGHT, KEY_D:
			_passo_pa(1)
		KEY_LEFT, KEY_A:
			_passo_pa(-1)
		_:
			return false
	if pa_passos >= 3 and perto_do_robo() >= 0.8:
		_atualizar_pa()
		return true
	pa_aviso = Idioma.t("Porta à vista: os palpites sem porta perdem peso.") if pa_leitura else Idioma.t("Sem porta: os palpites em frente a portas perdem peso.")
	_atualizar_pa()
	return false


func _texto_pa() -> String:
	var fim := pa_aviso if pa_aviso != "" else Idioma.t("→ e ←: andar. O sensor diz se há porta. R recomeça.")
	return Idioma.t("Ande até a nuvem de palpites encontrar o robô.") + "\n" + fim


# --- Associação, hoje e fim ---

func _criar_associacao() -> void:
	_abrir(E_ASSOCIACAO)
	_titulo("Quem é quem", 18.0, Vector3(0, 31, -10))
	# Tela de radar com dois pontos por volta, sem nome.
	_objeto(Kit.cilindro(9, 9, 0.3, Kit.solido(Color("#0f2a1c"), 0.1, 0.8, 0.0), Vector3(-16, 15, -9), 40)).rotation.x = PI / 2
	_objeto(Kit.anel(9, 0.2, Kit.luz(VERDE, 1.0), Vector3(-16, 15, -8.7))).rotation.x = PI / 2
	var pontos := [[Vector2(-22, 9), Vector2(-20, 21)], [Vector2(-19, 11), Vector2(-18, 19)], [Vector2(-16, 13), Vector2(-16, 17)], [Vector2(-13, 15.5), Vector2(-14, 14.5)], [Vector2(-10, 18), Vector2(-11, 12)]]
	for t in pontos.size():
		for p in pontos[t]:
			_objeto(Kit.esfera(0.45, Kit.luz(VERDE, 1.4 + t * 0.2), Vector3(p.x, p.y, -8.4), 8))
			_texto(str(t + 1), 0.8, Color.WHITE, Vector3(p.x + 0.8, p.y + 0.6, -8.2))
	_carta("2 aviões, 5 voltas", "32 formas de ligar os pontos", Vector3(16, 21, -6), AMARELO, 22.0)
	_carta("O mais próximo", "funciona se estão longe", Vector3(16, 11, -6), VERDE, 22.0)
	_texto("o mesmo carro em duas câmeras, a cerca de 3 km", 1.0, CLARO, Vector3(16, 5, -6.5))


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_carta("Filtro de Kalman", "GPS, drones e carros", Vector3(-20, 20, -6), AZUL, 18.0)
	_carta("Reconhecimento de fala", "dos modelos de Markov às redes neurais", Vector3(0, 20, -6), VIOLETA, 18.0)
	_carta("Partículas", "robôs descobrindo onde estão", Vector3(20, 20, -6), VERDE, 18.0)


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("O próximo passo", 18.0, Vector3(0, 31, -10))
	var cartas := [["Filtrar", "o presente", AZUL], ["Prever", "o futuro", VERDE], ["Suavizar", "o passado", AMARELO], ["Viterbi", "a história", LARANJA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "Como decidir o que fazer, pesando o que se ganha e o que se perde?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 220, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_GUARDA:
			return _texto_gu()
		E_VITERBI:
			return _texto_vi()
		E_PARTICULAS:
			return _texto_pa()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_GUARDA:
			return _tecla_gu(tecla)
		E_VITERBI:
			return _tecla_vi(tecla)
		E_PARTICULAS:
			return _tecla_pa(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	match indice:
		E_PREVER:
			_prever_previu = true
		E_KALMAN:
			_kalman_previu = true
		E_BATERIA:
			_bateria_previu = true


func atualizar(_dt: float, _t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	_prever_curva.visible = _prever_previu or _indice > E_PREVER
	_kalman_depois.visible = _kalman_previu or _indice > E_KALMAN
	_bateria_curva.visible = _bateria_previu or _indice > E_BATERIA

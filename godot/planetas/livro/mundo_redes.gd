class_name MundoRedes
extends MundoEstacoes
## Planeta do livro, portal 14: você é uma bolha numa rede bayesiana.
## As contas estão no arquivo .fontes.md da jornada e em contas_cap14.py.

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
const E_REDE := 1
const E_ALARME := 2
const E_TABELAS := 3
const E_MONTAR := 4
const E_ORDEM := 5
const E_COMPACTA := 6
const E_RUIDOSO := 7
const E_EVIDENCIA := 8
const E_EXPLICAR := 9
const E_ELIMINACAO := 10
const E_AMOSTRAS := 11
const E_GIBBS := 12
const E_ALTERNATIVAS := 13
const E_HOJE := 14
const E_FIM := 15

## A rede do alarme (figura 14.2 do livro).
const NOS: Array[String] = ["Roubo", "Terremoto", "Alarme", "JoãoLiga", "MariaLiga"]
const POS_NOS := {"Roubo": Vector2(-15, 21), "Terremoto": Vector2(5, 21), "Alarme": Vector2(-5, 14.5), "JoãoLiga": Vector2(-15, 8), "MariaLiga": Vector2(5, 8)}
const PAIS_CERTOS := {"Roubo": [], "Terremoto": [], "Alarme": ["Roubo", "Terremoto"], "JoãoLiga": ["Alarme"], "MariaLiga": ["Alarme"]}
const P_R := 0.001
const P_T := 0.002
const P_A := {"11": 0.95, "10": 0.94, "01": 0.29, "00": 0.001}
const P_J := {1: 0.90, 0: 0.05}
const P_M := {1: 0.70, 0: 0.01}

## Pistas do desafio da evidência, na ordem das teclas 1 a 4.
const PISTAS: Array[String] = ["JoãoLiga", "MariaLiga", "Alarme", "Terremoto"]

## A rede do irrigador (figura 14.12).
const P_S := {1: 0.1, 0: 0.5}
const P_CH := {1: 0.8, 0: 0.2}
const P_G := {"11": 0.99, "10": 0.90, "01": 0.90, "00": 0.0}
const META_ACEITOS := 1000


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var no := Node3D.new()
		no.add_child(Kit.esfera(1.1, Kit.luz(MundoRedes.AZUL, 1.4), Vector3.ZERO, 16))
		no.add_child(Kit.caixa(1.6, 0.12, 0.12, Kit.luz(Color.WHITE, 1.2), Vector3(1.4, 0, 0)))
		formas["no"] = no
		var gota := Node3D.new()
		gota.add_child(Kit.esfera(0.9, Kit.luz(MundoRedes.AZUL, 1.3), Vector3(0, -0.2, 0), 14))
		gota.add_child(Kit.cilindro(0.0, 0.7, 1.2, Kit.luz(MundoRedes.AZUL, 1.3), Vector3(0, 0.7, 0), 12))
		formas["gota"] = gota
		var dado := Node3D.new()
		dado.add_child(Kit.caixa(1.6, 1.6, 1.6, Kit.solido(Color("#f2f2f2"), 0.3, 0.4, 0.0)))
		dado.add_child(Kit.esfera(0.16, Kit.solido(Color("#1a1d29")), Vector3(0, 0, 0.82), 8))
		formas["dado"] = dado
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
var _dica_suja := false
var _revelar: Array[Dictionary] = []

# Montar.
var mt_no := 0
var mt_sel := 0
var mt_marcados: Array[String] = []
var mt_pais := {}
var mt_aviso := ""
var _mt_nos := {}
var _mt_setas: Array[Node3D] = []
var _mt_marcas: Array[Node3D] = []
var _placa_mt: Placa

# Evidência.
var ev_ligadas: Array[bool] = [false, false, false, false]
var ev_passo := 0
var ev_sel := 0
var ev_aviso := ""
var _ev_barra: MeshInstance3D
var _ev_rotulo: Label3D
var _ev_nos := {}
var _placa_ev: Placa

# Amostras.
var am_total := 0
var am_aceitos := 0
var am_chuva := 0
var am_aviso := ""
var _rng := RandomNumberGenerator.new()
var _am_barra: MeshInstance3D
var _am_pontos: Array[MeshInstance3D] = []
var _placa_am: Placa

# Animações e revelações.
var _ordem_previu := false
var _explicar_previu := false
var _ordem_ruim: Node3D
var _explicar_depois: Node3D
var _gibbs_nos := {}


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.4, 0.34, 0.2))
	add_child(chao)

	var vias: Array = []
	for i in 16:
		vias.append({"p": Vector3(-495 + i * 66, sin(i * 0.65) * 3.0, 0), "e": i})
	var recuo: Array[float] = [44, 44, 44, 44, 46, 44, 44, 44, 46, 44, 44, 46, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO)
	jogador = Jogador.new()
	_rng.seed = 14

	_criar_pergunta()
	_criar_rede()
	_criar_alarme()
	_criar_tabelas()
	_criar_montar()
	_criar_ordem()
	_criar_compacta()
	_criar_ruidoso()
	_criar_evidencia()
	_criar_explicar()
	_criar_eliminacao()
	_criar_amostras()
	_criar_gibbs()
	_criar_alternativas()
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


func _revelavel(no: Node3D, estacao: int, inicio: float) -> void:
	_revelar.append({"no": no, "estacao": estacao, "inicio": inicio})
	no.visible = false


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


func _texto(texto: String, altura: float, cor: Color, pos: Vector3) -> Label3D:
	var r := Kit.rotulo(texto, 1.0, cor)
	r.pixel_size = altura / 96.0
	r.position = pos
	_objeto(r)
	return r


func _carta(titulo: String, texto: String, pos: Vector3, cor := Color.WHITE, largura := 20.0) -> Placa:
	return _placa([{"t": titulo, "tam": 46, "forte": true, "cor": CLARO}, {"t": texto, "tam": 44, "forte": true, "cor": cor}], largura, pos, {"altura": 240, "centro": true})


func _num(x: float, casas := 1) -> String:
	var s := ("%." + str(casas) + "f") % x
	return s.replace(".", ",") if Idioma.atual == "pt" else s


func _bolha(nome: String, pos: Vector3, cor: Color, largura := 9.0) -> Placa:
	return _placa([{"t": nome, "tam": 44, "forte": true, "cor": cor}], largura, pos, {"altura": 150, "centro": true, "borda": cor})


## Seta entre duas bolhas, saindo da borda de uma e chegando à borda da outra.
func _seta_bolhas(a: Vector2, b: Vector2, cor: Color) -> Node3D:
	var pa := Vector3(a.x, a.y, -6.6)
	var pb := Vector3(b.x, b.y, -6.6)
	var d := (pb - pa).normalized()
	return _seta(pa + d * Vector3(4.6, 1.8, 1).length() * 0.62, pb - d * Vector3(4.6, 1.8, 1).length() * 0.62, cor)


func _desenhar_alarme(deslocamento: Vector2, cor_seta := CLARO) -> Dictionary:
	var bolhas := {}
	for n in NOS:
		var p: Vector2 = POS_NOS[n] + deslocamento
		bolhas[n] = _bolha(n, Vector3(p.x, p.y, -6), AMARELO if n == "Alarme" else AZUL)
	for n in NOS:
		for pai in PAIS_CERTOS[n]:
			_seta_bolhas(POS_NOS[pai] + deslocamento, POS_NOS[n] + deslocamento, cor_seta)
	return bolhas


# --- Pergunta e rede ---

func _criar_pergunta() -> void:
	_abrir(E_PERGUNTA)
	_titulo("Quem causa o quê", 20.0, Vector3(0, 31, -10))
	var a := _bolha("causa", Vector3(-22, 20, -6), AMARELO)
	var b := _bolha("efeito", Vector3(-22, 9, -6), AZUL)
	_seta(Vector3(-22, 17.4, -6.6), Vector3(-22, 11.8, -6.6), CLARO)
	a.visible = true
	b.visible = true
	_placa([{"t": "E se, em vez de uma tabela gigante, o agente desenhar quem causa o quê?", "tam": 40, "forte": true, "cor": VERMELHO}], 26.0, Vector3(14, 15, -6), {"altura": 280, "centro": true, "borda": VERMELHO})


func _criar_rede() -> void:
	_abrir(E_REDE)
	_titulo("Bolhas, setas e tabelas", 24.0, Vector3(0, 31, -10))
	var pos := {"Cárie": Vector2(-12, 20), "Dor de dente": Vector2(-20, 9), "Boticão": Vector2(-4, 9), "Tempo": Vector2(14, 20)}
	for n in pos:
		var p: Vector2 = pos[n]
		_bolha(n, Vector3(p.x, p.y, -6), AMARELO if n == "Cárie" else (CLARO if n == "Tempo" else AZUL), 11.0)
	_seta_bolhas(pos["Cárie"], pos["Dor de dente"], CLARO)
	_seta_bolhas(pos["Cárie"], pos["Boticão"], CLARO)
	_texto("sem seta: sabendo da cárie, um não diz nada do outro", 1.0, CLARO, Vector3(-12, 4.6, -6.5))
	_texto("sozinho: não liga para dentes", 1.0, CLARO, Vector3(14, 16.4, -6.5))
	_placa([{"t": "Lembra do portal 13?", "tam": 42, "forte": true, "cor": AZUL}, {"t": "o dentista virou desenho", "tam": 38}], 18.0, Vector3(26, 8, -6), {"altura": 220, "centro": true, "borda": AZUL})


func _criar_alarme() -> void:
	_abrir(E_ALARME)
	_titulo("O alarme de Pearl", 18.0, Vector3(0, 31, -10))
	_desenhar_alarme(Vector2(-6, 0))
	_objeto(Kit.caixa(5, 4, 4, Kit.solido(Color("#c8b089"), 0.1, 0.7, 0.0), Vector3(22, 5, -9)))
	_objeto(Kit.cilindro(0.0, 3.6, 2.4, Kit.solido(Color("#8a3a2a"), 0.1, 0.7, 0.0), Vector3(22, 8.2, -9), 4))
	_texto("Exemplo do livro", 1.1, CLARO, Vector3(22, 2.3, -7))
	_placa([{"t": "Os dois vizinhos ligaram.", "tam": 42, "forte": true}, {"t": "Houve roubo?", "tam": 48, "forte": true, "cor": AMARELO}], 18.0, Vector3(22, 18, -6), {"altura": 240, "centro": true, "borda": AMARELO})


func _criar_tabelas() -> void:
	_abrir(E_TABELAS)
	_titulo("Uma tabela por bolha", 22.0, Vector3(0, 31, -10))
	_desenhar_alarme(Vector2(-10, 0))
	var tab := {
		"Roubo": ["P = 0,001"], "Terremoto": ["P = 0,002"],
		"Alarme": ["R e T: 0,95", "R: 0,94", "T: 0,29", "nenhum: 0,001"],
		"JoãoLiga": ["alarme: 0,90", "sem: 0,05"], "MariaLiga": ["alarme: 0,70", "sem: 0,01"],
	}
	var lados := {"Roubo": Vector2(-11, 0), "Terremoto": Vector2(9, 0), "Alarme": Vector2(10, 0), "JoãoLiga": Vector2(-10, 0), "MariaLiga": Vector2(10, 0)}
	for n in tab:
		var p: Vector2 = POS_NOS[n] + Vector2(-10, 0) + lados[n]
		var linhas: Array = []
		for l in tab[n]:
			linhas.append({"t": l, "tam": 36})
		_placa(linhas, 9.0, Vector3(p.x, p.y, -6.2), {"altura": 60 + 52 * linhas.size(), "centro": true})
	_placa([{"t": "10 números", "tam": 50, "forte": true, "cor": VERDE}, {"t": "a tabela inteira: 31", "tam": 40}], 16.0, Vector3(29, 6, -6), {"altura": 220, "centro": true, "borda": VERDE})


# --- Montar (desafio) ---

func _criar_montar() -> void:
	_abrir(E_MONTAR)
	_titulo("Montar a rede", 18.0, Vector3(0, 31, -10))
	for n in NOS:
		var p: Vector2 = POS_NOS[n] + Vector2(-8, 0)
		var b := _bolha(n, Vector3(p.x, p.y, -6), AZUL)
		_mt_nos[n] = b
		b.visible = false
	_placa_mt = _placa([""], 20.0, Vector3(25, 14, -6), {"altura": 520, "centro": true, "borda": AMARELO})
	_atualizar_mt()


func numeros_mt() -> int:
	var t := 0
	for n in mt_pais:
		t += int(pow(2, mt_pais[n].size()))
	return t


func _candidatos_mt() -> Array[String]:
	var r: Array[String] = []
	for i in mt_no:
		r.append(NOS[i])
	return r


func _atualizar_mt() -> void:
	for i in NOS.size():
		var n := NOS[i]
		_mt_nos[n].visible = i <= mt_no
		_mt_nos[n].modulate = Color(1.5, 1.5, 0.7) if i == mt_no else Color.WHITE
	for s in _mt_setas:
		s.queue_free()
	_mt_setas.clear()
	_pai = grupos[E_MONTAR]
	for n in mt_pais:
		for p in mt_pais[n]:
			_mt_setas.append(_seta_bolhas(POS_NOS[p] + Vector2(-8, 0), POS_NOS[n] + Vector2(-8, 0), VERDE))
	if mt_no < NOS.size():
		for p in mt_marcados:
			_mt_setas.append(_seta_bolhas(POS_NOS[p] + Vector2(-8, 0), POS_NOS[NOS[mt_no]] + Vector2(-8, 0), AMARELO))
	_pai = self
	var linhas: Array = []
	if mt_no < NOS.size():
		linhas.append({"t": Idioma.t("Bolha nova: %s") % Idioma.t(NOS[mt_no]), "tam": 44, "forte": true, "cor": AMARELO})
		var cand := _candidatos_mt()
		if cand.is_empty():
			linhas.append({"t": "Não há bolhas antes dela.", "tam": 36, "cor": CLARO})
		for k in cand.size():
			var marca := "● " if mt_marcados.has(cand[k]) else "○ "
			linhas.append({"t": ("▶ " if k == mt_sel else "") + marca + Idioma.t(cand[k]), "tam": 38, "forte": k == mt_sel, "cor": AMARELO if k == mt_sel else Color.WHITE})
	else:
		linhas.append({"t": "Rede pronta", "tam": 48, "forte": true, "cor": VERDE})
	linhas.append({"t": Idioma.t("Números até agora: %d") % numeros_mt(), "tam": 40, "forte": true, "cor": VERDE})
	_escrever(_placa_mt, linhas)


## Por que um pai sobra ou falta.
func _por_que_mt(no: String, sobra: Array, falta: Array) -> String:
	if not sobra.is_empty():
		var p: String = sobra[0]
		if no == "Terremoto":
			return Idioma.t("Roubo e terremoto não influenciam um ao outro: um ladrão não causa tremor.")
		if p == "JoãoLiga" or p == "MariaLiga":
			return Idioma.t("João e Maria não combinam as ligações: sabendo do alarme, a ligação de um não muda a do outro.")
		return Idioma.t("%s não vê o roubo nem sente o tremor: só ouve o alarme. Sabendo do alarme, %s não muda nada.") % [Idioma.t(no), Idioma.t(p)]
	var f: String = falta[0]
	if no == "Alarme":
		return Idioma.t("Falta %s: ele também dispara o alarme.") % Idioma.t(f)
	return Idioma.t("Falta o alarme: é ele que faz o vizinho ligar.")


func _tecla_mt(tecla: Key) -> bool:
	if mt_no >= NOS.size():
		return false
	var cand := _candidatos_mt()
	match tecla:
		KEY_LEFT, KEY_A:
			if not cand.is_empty():
				mt_sel = posmod(mt_sel - 1, cand.size())
		KEY_RIGHT, KEY_D:
			if not cand.is_empty():
				mt_sel = posmod(mt_sel + 1, cand.size())
		KEY_ENTER, KEY_KP_ENTER:
			if not cand.is_empty():
				var c: String = cand[mt_sel]
				if mt_marcados.has(c):
					mt_marcados.erase(c)
				else:
					mt_marcados.append(c)
			mt_aviso = ""
		KEY_UP, KEY_W:
			var no: String = NOS[mt_no]
			var certos: Array = PAIS_CERTOS[no]
			var sobra := mt_marcados.filter(func(x): return not certos.has(x))
			var falta := certos.filter(func(x): return not mt_marcados.has(x))
			if sobra.is_empty() and falta.is_empty():
				mt_pais[no] = mt_marcados.duplicate()
				mt_marcados.clear()
				mt_no += 1
				mt_sel = 0
				mt_aviso = ""
				efeito.emit("acerto")
				if mt_no >= NOS.size():
					_atualizar_mt()
					return true
			else:
				mt_aviso = Idioma.t("Ainda não.") + " " + _por_que_mt(no, sobra, falta)
				efeito.emit("erro")
	_atualizar_mt()
	return false


func _texto_mt() -> String:
	if mt_no >= NOS.size():
		return ""
	var fim := mt_aviso if mt_aviso != "" else Idioma.t("← e →: escolher uma bolha anterior. Enter: ligar ou desligar a seta. ↑: confirmar os pais.")
	return Idioma.t("Quais bolhas influenciam %s diretamente?") % Idioma.t(NOS[mt_no]) + "\n" + fim


# --- Ordem ---

func _criar_ordem() -> void:
	_abrir(E_ORDEM)
	_titulo("A ordem importa", 18.0, Vector3(0, 31, -10))
	_desenhar_alarme(Vector2(-12, 0))
	_texto("Das causas para os efeitos: 10 números", 1.2, VERDE, Vector3(-17, 3.6, -6.5))
	_ordem_ruim = Node3D.new()
	_pai.add_child(_ordem_ruim)
	var antigo := _pai
	_pai = _ordem_ruim
	var pos := {"MariaLiga": Vector2(26, 23), "JoãoLiga": Vector2(16, 18), "Alarme": Vector2(26, 13.5), "Roubo": Vector2(16, 8), "Terremoto": Vector2(28, 5.5)}
	for n in pos:
		var p: Vector2 = pos[n]
		_bolha(n, Vector3(p.x, p.y, -6), AZUL, 8.0)
	for par in [["MariaLiga", "JoãoLiga"], ["MariaLiga", "Alarme"], ["JoãoLiga", "Alarme"], ["Alarme", "Roubo"], ["Alarme", "Terremoto"], ["Roubo", "Terremoto"]]:
		_seta_bolhas(pos[par[0]], pos[par[1]], LARANJA)
	_texto("Começando pelos telefonemas: 13 números", 1.2, LARANJA, Vector3(22, 1.6, -6.5))
	_pai = antigo


# --- Compacta e ruidoso ---

func _criar_compacta() -> void:
	_abrir(E_COMPACTA)
	_titulo("Trinta bolhas", 18.0, Vector3(0, 31, -10))
	var rng := RandomNumberGenerator.new()
	rng.seed = 30
	var pontos: Array[Vector3] = []
	for i in 30:
		var p := Vector3(-30 + (i % 6) * 4.4 + rng.randf_range(-0.8, 0.8), 22 - int(i / 6.0) * 3.8 + rng.randf_range(-0.6, 0.6), -8)
		pontos.append(p)
		_objeto(Kit.esfera(0.7, Kit.luz(AZUL, 1.2), p, 10))
	for i in range(6, 30):
		for k in 2:
			var j := rng.randi_range(maxi(0, i - 8), i - 1)
			_objeto(_cilindro_entre(pontos[j], pontos[i], 0.06, Kit.luz(CLARO, 0.6)))
	_placa([{"t": "Rede", "tam": 44, "forte": true, "cor": VERDE}, {"t": "960 números", "tam": 50, "forte": true}], 16.0, Vector3(12, 19, -6), {"altura": 220, "centro": true, "borda": VERDE})
	_placa([{"t": "Tabela inteira", "tam": 44, "forte": true, "cor": VERMELHO}, {"t": "mais de 1 bilhão", "tam": 50, "forte": true}], 16.0, Vector3(12, 9, -6), {"altura": 220, "centro": true, "borda": VERMELHO})
	_placa([{"t": "30 perguntas", "tam": 40, "forte": true}, {"t": "cada uma com até 5 pais", "tam": 36}], 16.0, Vector3(30, 14, -6), {"altura": 220, "centro": true})


func _criar_ruidoso() -> void:
	_abrir(E_RUIDOSO)
	_titulo("O ou ruidoso", 18.0, Vector3(0, 31, -10))
	var causas := [["Resfriado", "falha 0,6"], ["Gripe", "falha 0,2"], ["Malária", "falha 0,1"]]
	for i in 3:
		var p := Vector2(-28 + i * 11.0, 21)
		_placa([{"t": causas[i][0], "tam": 42, "forte": true, "cor": AZUL}, {"t": causas[i][1], "tam": 36}], 10.0, Vector3(p.x, p.y, -6), {"altura": 200, "centro": true, "borda": AZUL})
		_seta_bolhas(p, Vector2(-17, 9), CLARO)
	_bolha("Febre", Vector3(-17, 9, -6), VERMELHO)
	_placa([{"t": "Gripe e malária juntas", "tam": 40, "forte": true}, {"t": "sem febre: 0,2 × 0,1 = 0,02", "tam": 38, "cor": AMARELO}], 22.0, Vector3(15, 20, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	_placa([{"t": "Rede médica CPCS", "tam": 40, "forte": true, "cor": VERDE}, {"t": "448 bolhas", "tam": 36}, {"t": "8.254 números em vez de 133.931.430", "tam": 34}], 22.0, Vector3(15, 9, -6), {"altura": 260, "centro": true, "borda": VERDE})


# --- Evidência (desafio) ---

func _criar_evidencia() -> void:
	_abrir(E_EVIDENCIA)
	_titulo("A evidência se espalha", 24.0, Vector3(0, 31, -10))
	_ev_nos = _desenhar_alarme(Vector2(-12, 0))
	_objeto(Kit.caixa(3.2, 14, 0.4, Kit.solido(ESCURO, 0.05, 0.8, 0.1), Vector3(9, 13, -8.6)))
	_ev_barra = Kit.caixa(2.8, 1, 0.5, Kit.luz(VERMELHO, 1.4), Vector3(9, 6, -8.2))
	_objeto(_ev_barra)
	_ev_rotulo = _texto("", 1.4, Color.WHITE, Vector3(9, 21.5, -7.5))
	_texto("chance de roubo", 1.0, CLARO, Vector3(9, 4.6, -7.5))
	_placa_ev = _placa([""], 20.0, Vector3(27, 14, -6), {"altura": 480, "centro": true, "borda": AMARELO})
	_atualizar_ev()


## P(Roubo | pistas ligadas), somando os mundos da rede (enumeração, como no livro).
func chance_roubo(ligadas: Array) -> float:
	var ev := {}
	for i in PISTAS.size():
		if ligadas[i]:
			ev[PISTAS[i]] = 1
	var soma := [0.0, 0.0]
	for r in 2:
		for t in 2:
			for a in 2:
				for j in 2:
					for m in 2:
						var w := {"Roubo": r, "Terremoto": t, "Alarme": a, "JoãoLiga": j, "MariaLiga": m}
						var ok := true
						for k in ev:
							if w[k] != ev[k]:
								ok = false
						if not ok:
							continue
						var p: float = (P_R if r else 1.0 - P_R) * (P_T if t else 1.0 - P_T)
						var pa: float = P_A["%d%d" % [r, t]]
						p *= pa if a else 1.0 - pa
						p *= P_J[a] if j else 1.0 - P_J[a]
						p *= P_M[a] if m else 1.0 - P_M[a]
						soma[r] += p
	return soma[1] / (soma[0] + soma[1])


func _passo_ev_ok() -> bool:
	var l := ev_ligadas
	match ev_passo:
		0:
			return l[0] and l[1] and not l[2] and not l[3]
		1:
			return l[2] and not l[0] and not l[1] and not l[3]
		2:
			return l[2] and l[3] and not l[0] and not l[1]
	return false


func _atualizar_ev() -> void:
	var c := chance_roubo(ev_ligadas)
	var h := maxf(0.08, c * 13.0)
	_ev_barra.scale = Vector3(1, h, 1)
	_ev_barra.position.y = 6.0 + h / 2.0
	_ev_rotulo.text = "%s%%" % _num(c * 100.0, 1)
	for i in PISTAS.size():
		_ev_nos[PISTAS[i]].modulate = Color(0.7, 1.6, 0.8) if ev_ligadas[i] else Color.WHITE
	var linhas: Array = [{"t": "Pistas", "tam": 44, "forte": true, "cor": AMARELO}]
	for i in PISTAS.size():
		linhas.append({"t": ("▶ " if i == ev_sel else "") + "%d. %s %s" % [i + 1, Idioma.t(PISTAS[i]), "●" if ev_ligadas[i] else "○"], "tam": 38, "forte": ev_ligadas[i], "cor": Color.WHITE if ev_ligadas[i] else CLARO})
	linhas.append({"t": Idioma.t("Chance de roubo: %s%%") % _num(c * 100.0, 1), "tam": 42, "forte": true, "cor": VERMELHO})
	_escrever(_placa_ev, linhas)


func _tecla_ev(tecla: Key) -> bool:
	var i := -1
	match tecla:
		KEY_LEFT, KEY_A, KEY_UP, KEY_W:
			ev_sel = posmod(ev_sel - 1, PISTAS.size())
		KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S:
			ev_sel = posmod(ev_sel + 1, PISTAS.size())
		KEY_ENTER, KEY_KP_ENTER:
			i = ev_sel
		KEY_1, KEY_KP_1:
			i = 0
		KEY_2, KEY_KP_2:
			i = 1
		KEY_3, KEY_KP_3:
			i = 2
		KEY_4, KEY_KP_4:
			i = 3
	if i < 0:
		_atualizar_ev()
		return false
	ev_sel = i
	var antes := chance_roubo(ev_ligadas)
	ev_ligadas[i] = not ev_ligadas[i]
	var depois := chance_roubo(ev_ligadas)
	ev_aviso = Idioma.t("A chance de roubo foi de %s%% para %s%%.") % [_num(antes * 100.0, 1), _num(depois * 100.0, 1)]
	if _passo_ev_ok():
		ev_passo += 1
		efeito.emit("acerto")
		if ev_passo >= 3:
			_atualizar_ev()
			return true
	_atualizar_ev()
	return false


func _texto_ev() -> String:
	var passos := [
		"Passo 1 de 3: os dois vizinhos ligaram. Ligue só as duas ligações.",
		"Passo 2 de 3: agora você sabe só que o alarme tocou. Deixe só o alarme ligado.",
		"Passo 3 de 3: o alarme tocou. Que outra pista faz a chance de roubo despencar?",
	]
	var base: String = Idioma.t(passos[mini(ev_passo, 2)])
	return base + "\n" + (ev_aviso if ev_aviso != "" else Idioma.t("Setas: escolher a pista. Enter: ligar ou desligar."))


# --- Explicar ---

func _criar_explicar() -> void:
	_abrir(E_EXPLICAR)
	_titulo("Uma causa explica a outra", 26.0, Vector3(0, 31, -10))
	var pos := {"Nublado": Vector2(-18, 22), "Irrigador": Vector2(-27, 14.5), "Chuva": Vector2(-9, 14.5), "Grama molhada": Vector2(-18, 7)}
	for n in pos:
		var p: Vector2 = pos[n]
		_bolha(n, Vector3(p.x, p.y, -6), VERDE if n == "Grama molhada" else AZUL, 10.0)
	for par in [["Nublado", "Irrigador"], ["Nublado", "Chuva"], ["Irrigador", "Grama molhada"], ["Chuva", "Grama molhada"]]:
		_seta_bolhas(pos[par[0]], pos[par[1]], CLARO)
	var antes := Node3D.new()
	_pai.add_child(antes)
	_objeto(Kit.caixa(3.2, 0.71 * 13.0, 1.2, Kit.solido(AZUL, 0.5, 0.5, 0.2), Vector3(6, 4.6 + 0.71 * 6.5, -8)))
	_texto("grama molhada: 71%", 1.0, Color.WHITE, Vector3(6, 2.8, -7))
	_explicar_depois = Node3D.new()
	_pai.add_child(_explicar_depois)
	_explicar_depois.add_child(Kit.caixa(3.2, 0.32 * 13.0, 1.2, Kit.solido(LARANJA, 0.5, 0.5, 0.2), Vector3(16, 4.6 + 0.32 * 6.5, -8)))
	var r := Kit.rotulo("+ irrigador ligado: 32%", 1.0, Color.WHITE)
	r.pixel_size = 1.0 / 96.0
	r.position = Vector3(16, 2.8, -7)
	_explicar_depois.add_child(r)
	_texto("chance de ter chovido", 1.1, CLARO, Vector3(11, 16.5, -7))
	_texto("Exemplo do livro", 1.0, CLARO, Vector3(27, 4, -7))


# --- Eliminação ---

func _criar_eliminacao() -> void:
	_abrir(E_ELIMINACAO)
	_titulo("Não refazer contas", 20.0, Vector3(0, 31, -10))
	_carta("Eliminação de variáveis", "cada conta uma vez, guardada", Vector3(-20, 21, -6), VERDE, 24.0)
	_carta("Bolhas que não importam", "para João, dado roubo: Maria fica fora", Vector3(-20, 13, -6), AZUL, 24.0)
	_carta("Sem caminhos duplicados", "rápido: cresce com o tamanho da rede", Vector3(10, 21, -6), AMARELO, 24.0)
	_carta("Caso geral", "mais difícil que os problemas NP", Vector3(10, 13, -6), VERMELHO, 24.0)
	_titulo("Lembra do portal 7? Lá estavam os problemas NP", 30.0, Vector3(-5, 6, -7), CLARO)


# --- Amostras (desafio) ---

func _criar_amostras() -> void:
	_abrir(E_AMOSTRAS)
	_titulo("Sortear mundos", 18.0, Vector3(0, 31, -10))
	_objeto(Kit.caixa(30, 0.15, 0.15, Kit.luz(CLARO, 0.8), Vector3(-14, 6, -8)))
	_objeto(Kit.caixa(0.2, 12, 0.3, Kit.luz(VERDE, 1.6), Vector3(-29 + 0.3 * 30, 12, -7.8)))
	_texto("exato: 0,3", 1.2, VERDE, Vector3(-29 + 0.3 * 30, 19, -7.5))
	_texto("0", 1.0, CLARO, Vector3(-29, 4.8, -7.5))
	_texto("1", 1.0, CLARO, Vector3(1, 4.8, -7.5))
	_am_barra = Kit.caixa(0.5, 9, 0.4, Kit.luz(AMARELO, 2.0), Vector3(-29, 11, -7.6))
	_objeto(_am_barra)
	for i in 60:
		var m := Kit.esfera(0.35, Kit.luz(ESCURO, 0.5), Vector3(-28 + (i % 20) * 1.4, 2.6 - int(i / 20.0) * 0.9 + 20, -8), 6)
		_objeto(m)
		_am_pontos.append(m)
	_placa_am = _placa([""], 20.0, Vector3(23, 13, -6), {"altura": 480, "centro": true, "borda": AMARELO})
	_atualizar_am()


## Sorteia um mundo da rede do irrigador, seguindo as setas.
func _sortear() -> Array[bool]:
	var c := _rng.randf() < 0.5
	var s: bool = _rng.randf() < P_S[int(c)]
	var r: bool = _rng.randf() < P_CH[int(c)]
	var g: bool = _rng.randf() < P_G["%d%d" % [int(s), int(r)]]
	return [c, s, r, g]


func estimativa_am() -> float:
	return float(am_chuva) / am_aceitos if am_aceitos > 0 else 0.0


func _atualizar_am() -> void:
	var est := estimativa_am()
	_am_barra.visible = am_aceitos > 0
	_am_barra.position.x = -29 + est * 30.0
	var linhas: Array = [
		{"t": Idioma.t("Mundos sorteados: %d") % am_total, "tam": 40, "forte": true},
		{"t": Idioma.t("Jogados fora (irrigador desligado): %d") % (am_total - am_aceitos), "tam": 34, "cor": VERMELHO},
		{"t": Idioma.t("Com irrigador: %d, com chuva: %d") % [am_aceitos, am_chuva], "tam": 34},
		{"t": Idioma.t("Estimativa: %s") % (_num(est, 3) if am_aceitos > 0 else "—"), "tam": 46, "forte": true, "cor": AMARELO},
		{"t": "Resposta exata: 0,3", "tam": 36, "cor": VERDE},
	]
	_escrever(_placa_am, linhas)


func _tecla_am(tecla: Key) -> bool:
	if tecla != KEY_ENTER and tecla != KEY_KP_ENTER:
		return false
	var ultimos: Array = []
	for k in 1000:
		var w := _sortear()
		am_total += 1
		if w[1]:
			am_aceitos += 1
			if w[2]:
				am_chuva += 1
		if k < _am_pontos.size():
			ultimos.append(w)
	for i in _am_pontos.size():
		var w: Array = ultimos[i]
		_am_pontos[i].material_override = Kit.luz(ESCURO, 0.4) if not w[1] else Kit.luz(AZUL if w[2] else Color.WHITE, 1.4)
	var est := estimativa_am()
	if am_aceitos >= META_ACEITOS and absf(est - 0.3) < 0.03:
		_atualizar_am()
		return true
	if am_aceitos < META_ACEITOS:
		am_aviso = Idioma.t("Ainda poucos: só %d mundos tinham o irrigador ligado. Os outros %d foram jogados fora. Sorteie mais.") % [am_aceitos, am_total - am_aceitos]
	else:
		am_aviso = Idioma.t("A estimativa está em %s, ainda longe de 0,3. Sorteie mais.") % _num(est, 3)
	_atualizar_am()
	return false


func _texto_am() -> String:
	var fim := am_aviso if am_aviso != "" else Idioma.t("Enter: sortear mais 1.000 mundos. R recomeça.")
	return Idioma.t("Estime P(Chuva | Irrigador) com pelo menos 1.000 mundos que sirvam.") + "\n" + fim


# --- Gibbs, alternativas, hoje e fim ---

func _criar_gibbs() -> void:
	_abrir(E_GIBBS)
	_titulo("Passear entre mundos", 24.0, Vector3(0, 31, -10))
	var pos := {"Nublado": Vector2(-18, 22), "Irrigador": Vector2(-27, 14.5), "Chuva": Vector2(-9, 14.5), "Grama molhada": Vector2(-18, 7)}
	for n in pos:
		var p: Vector2 = pos[n]
		_gibbs_nos[n] = _bolha(n, Vector3(p.x, p.y, -6), AZUL, 10.0)
	for par in [["Nublado", "Irrigador"], ["Nublado", "Chuva"], ["Irrigador", "Grama molhada"], ["Chuva", "Grama molhada"]]:
		_seta_bolhas(pos[par[0]], pos[par[1]], CLARO)
	_placa([{"t": "Uma bolha por vez", "tam": 42, "forte": true, "cor": AMARELO}, {"t": "sorteada a partir das vizinhas", "tam": 36}], 22.0, Vector3(16, 20, -6), {"altura": 220, "centro": true, "borda": AMARELO})
	_placa([{"t": "Mesma família", "tam": 42, "forte": true, "cor": VERDE}, {"t": "têmpera simulada (portal 4)", "tam": 36}, {"t": "WalkSAT (portal 7)", "tam": 36}], 22.0, Vector3(16, 9, -6), {"altura": 260, "centro": true, "borda": VERDE})


func _criar_alternativas() -> void:
	_abrir(E_ALTERNATIVAS)
	_titulo("Outros caminhos", 20.0, Vector3(0, 31, -10))
	_carta("Fatores de certeza", "MYCIN, anos 1970", Vector3(-24, 20, -6), AZUL, 20.0)
	_carta("Lógica difusa", "alto e não alto: 0,4?", Vector3(0, 20, -6), LARANJA, 20.0)
	_carta("Dempster e Shafer", "a moeda do mágico", Vector3(24, 20, -6), VIOLETA, 20.0)
	_placa([{"t": "Tropeçavam quando uma causa explica a outra", "tam": 40, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 9, -6), {"altura": 170, "centro": true, "borda": VERMELHO})


func _criar_hoje() -> void:
	_abrir(E_HOJE)
	_titulo("O que mudou desde o livro", 26.0, Vector3(0, 31, -10))
	_placa([{"t": "Judea Pearl", "tam": 46, "forte": true, "cor": AMARELO}, {"t": "Prêmio Turing de 2011", "tam": 40, "forte": true}, {"t": "raciocínio com chances e com causas", "tam": 34}], 22.0, Vector3(-20, 19, -6), {"altura": 300, "centro": true, "borda": AMARELO})
	# Um clipe de papel, feito de três voltas.
	var clipe := Node3D.new()
	var mat := Kit.solido(Color("#c8ccd6"), 0.3, 0.2, 0.9)
	clipe.add_child(_cilindro_entre(Vector3(-1.5, -3, 0), Vector3(-1.5, 3, 0), 0.18, mat))
	clipe.add_child(_cilindro_entre(Vector3(1.5, -3, 0), Vector3(1.5, 2.2, 0), 0.18, mat))
	clipe.add_child(_cilindro_entre(Vector3(-0.6, -2, 0), Vector3(-0.6, 2.2, 0), 0.18, mat))
	clipe.add_child(_cilindro_entre(Vector3(-1.5, 3, 0), Vector3(1.5, 2.2, 0), 0.18, mat))
	clipe.add_child(_cilindro_entre(Vector3(-1.5, -3, 0), Vector3(1.5, -3, 0), 0.18, mat))
	clipe.position = Vector3(6, 14, -8)
	_objeto(clipe)
	_placa([{"t": "Office 97", "tam": 44, "forte": true, "cor": AZUL}, {"t": "o clipe veio de um projeto com redes bayesianas", "tam": 34}], 20.0, Vector3(6, 6, -6), {"altura": 230, "centro": true, "borda": AZUL})
	_placa([{"t": "Medicina", "tam": 44, "forte": true, "cor": VERDE}, {"t": "apoio ao diagnóstico, mostrando de onde vem cada conclusão", "tam": 34}], 20.0, Vector3(28, 15, -6), {"altura": 260, "centro": true, "borda": VERDE})


func _criar_fim() -> void:
	_abrir(E_FIM)
	_titulo("A rede pronta", 16.0, Vector3(0, 31, -10))
	var cartas := [["Bolhas", "e setas", AZUL], ["Tabelas", "pequenas", AMARELO], ["Evidência", "que se espalha", VERDE], ["Sorteios", "quando pesa", ROSA]]
	for i in 4:
		_carta(cartas[i][0], cartas[i][1], Vector3(-27 + i * 18.0, 20, -6), cartas[i][2], 16.0)
	_placa([{"t": "E se as coisas mudarem com o tempo, e o agente precisar acompanhar?", "tam": 42, "forte": true, "cor": VERMELHO}], 34.0, Vector3(0, 8, -6), {"altura": 230, "centro": true, "borda": VERMELHO})


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	match indice:
		E_MONTAR:
			return _texto_mt()
		E_EVIDENCIA:
			return _texto_ev()
		E_AMOSTRAS:
			return _texto_am()
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_MONTAR:
			return _tecla_mt(tecla)
		E_EVIDENCIA:
			return _tecla_ev(tecla)
		E_AMOSTRAS:
			return _tecla_am(tecla)
	return false


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_ORDEM:
		_ordem_previu = true
	if indice == E_EXPLICAR:
		_explicar_previu = true


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)
	var na: float = jornada.tempo_na_estacao
	for r in _revelar:
		r["no"].visible = _indice > r["estacao"] or (_indice == r["estacao"] and na >= r["inicio"])
	_ordem_ruim.visible = _ordem_previu or _indice > E_ORDEM
	_explicar_depois.visible = _explicar_previu or _indice > E_EXPLICAR
	if _dica_suja:
		_dica_suja = false
		if jornada.em_desafio():
			jornada._avisar_desafio()
	if _indice == E_GIBBS:
		var nomes := ["Nublado", "Chuva"]
		var vez: int = int(t / 1.2) % 2
		for k in 2:
			_gibbs_nos[nomes[k]].modulate = Color(1.6, 1.6, 0.6) if k == vez else Color.WHITE

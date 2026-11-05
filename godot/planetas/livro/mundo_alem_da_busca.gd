class_name MundoAlemDaBusca
extends MundoEstacoes
## Planeta do livro, portal 4: você é um estado que perde as certezas, uma por vez.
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

const E_NEVOA := 2
const E_REVELACAO := 3
const E_RAINHAS := 4
const E_AGITAR := 5
const E_RECOZIMENTO := 6
const E_POPULACAO := 7
const E_VALE := 8
const E_DEFEITO := 9
const E_PLANO := 10
const E_FANTASMAS := 12
const E_LABIRINTO := 13
const E_PRECO := 14
const E_MARTE := 15

## Montanha: 41 estados em uma fila. Há um pico menor, um platô e o pico mais alto.
const MONTANHA_N := 41
const MONTANHA_INICIO := 5
const MONTANHA_LARGURA := 1.72
## Terreno da temperatura. A simulação nas fontes mostra que esfriar devagar acerta mais.
const TERRENO_N := 23
const TERRENO_FUNDO := 17
const TERRENO_INICIO := 4
const TERRENO_LARGURA := 2.8
const TEMPERATURA_MAX := 6.0
const AQUECE_POR_SEGUNDO := 3.0
const ESFRIA_POR_SEGUNDO := 0.6
const PASSOS_POR_SEGUNDO := 40.0
## Oito rainhas: uma solução válida, conferida pelo teste.
const RAINHAS_SOLUCAO: Array[int] = [1, 5, 8, 6, 3, 7, 2, 4]
## Algoritmo genético: dois pais e um corte. Só exemplo: as notas são calculadas com as regras reais.
const PAI_A: Array[int] = [1, 6, 2, 5, 7, 4, 8, 3]
const PAI_B: Array[int] = [5, 7, 1, 3, 8, 6, 2, 2]
const CORTE := 3
## Estado do aspirador: { p: 0 em A e 1 em B, a: A sujo, b: B sujo }.
const ACOES: Array[String] = ["Aspirar", "Direita", "Esquerda"]
## Rodadas do plano fixo: em cada Aspirar, o índice do resultado que acontece.
## A segunda sempre falha, de propósito, e a tela avisa isso.
const RODADAS: Array[Array] = [[0, 0], [1, 1]]
## Labirinto próprio, 7 por 5, gerado uma vez e conferido nas fontes. Cada par liga duas casas vizinhas.
const LAB_L := 7
const LAB_A := 5
const LAB_TAM := 4.6
const LAB_FIM := Vector2i(6, 4)
const LAB_ABERTAS: Array[Array] = [
	[Vector2i(0, 0), Vector2i(0, 1)], [Vector2i(0, 1), Vector2i(0, 2)], [Vector2i(0, 2), Vector2i(0, 3)], [Vector2i(0, 3), Vector2i(1, 3)],
	[Vector2i(0, 4), Vector2i(1, 4)], [Vector2i(1, 0), Vector2i(2, 0)], [Vector2i(1, 1), Vector2i(1, 2)], [Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(1, 2), Vector2i(2, 2)], [Vector2i(1, 3), Vector2i(2, 3)], [Vector2i(1, 4), Vector2i(2, 4)], [Vector2i(2, 0), Vector2i(2, 1)],
	[Vector2i(2, 0), Vector2i(3, 0)], [Vector2i(2, 1), Vector2i(3, 1)], [Vector2i(2, 2), Vector2i(2, 3)], [Vector2i(2, 4), Vector2i(3, 4)],
	[Vector2i(3, 0), Vector2i(4, 0)], [Vector2i(3, 1), Vector2i(3, 2)], [Vector2i(3, 1), Vector2i(4, 1)], [Vector2i(3, 2), Vector2i(4, 2)],
	[Vector2i(3, 3), Vector2i(3, 4)], [Vector2i(3, 4), Vector2i(4, 4)], [Vector2i(4, 0), Vector2i(5, 0)], [Vector2i(4, 1), Vector2i(5, 1)],
	[Vector2i(4, 2), Vector2i(4, 3)], [Vector2i(4, 2), Vector2i(5, 2)], [Vector2i(4, 3), Vector2i(4, 4)], [Vector2i(4, 3), Vector2i(5, 3)],
	[Vector2i(4, 4), Vector2i(5, 4)], [Vector2i(5, 0), Vector2i(5, 1)], [Vector2i(5, 2), Vector2i(6, 2)], [Vector2i(5, 3), Vector2i(6, 3)],
	[Vector2i(5, 4), Vector2i(6, 4)], [Vector2i(6, 0), Vector2i(6, 1)], [Vector2i(6, 1), Vector2i(6, 2)], [Vector2i(6, 2), Vector2i(6, 3)],
]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var estado := Node3D.new()
		estado.add_child(Kit.esfera(1.1, Kit.luz(MundoAlemDaBusca.AZUL, 1.7)))
		estado.add_child(Kit.anel(1.7, 0.08, Kit.luz(Color.WHITE, 1.2), Vector3.ZERO, 40))
		formas["estado"] = estado
		var rainha := Node3D.new()
		rainha.add_child(Kit.cilindro(0.5, 1.1, 1.8, Kit.luz(MundoAlemDaBusca.AMARELO, 1.5), Vector3.ZERO, 14))
		rainha.add_child(Kit.esfera(0.6, Kit.luz(Color.WHITE, 1.4), Vector3(0, 1.3, 0), 12))
		formas["rainhas"] = rainha
		formas["bola"] = Kit.esfera(1.15, Kit.luz(Color.WHITE, 1.6))
		var populacao := Node3D.new()
		for i in 3:
			populacao.add_child(Kit.esfera(0.8, Kit.luz(MundoAlemDaBusca.VERDE if i == 0 else MundoAlemDaBusca.AZUL, 1.6), Vector3(cos(i * TAU / 3.0), sin(i * TAU / 3.0), 0) * 1.1, 12))
		formas["populacao"] = populacao
		# Igual ao peso do vale da rede neural: o objeto volta igual.
		formas["vale"] = Kit.esfera(1.9, Kit.luz(Color.WHITE, 1.6))
		formas["aspirador"] = MundoAlemDaBusca.aspirador_novo()
		var fantasma := Kit.esfera(1.4, Kit.solido(Color(MundoAlemDaBusca.VIOLETA, 0.55), 0.6))
		(fantasma.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		formas["fantasmas"] = fantasma
		formas["labirinto"] = Kit.esfera(1.0, Kit.luz(MundoAlemDaBusca.AZUL, 1.8))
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
		if atual == "estado":
			f.get_child(1).rotation = Vector3(t * 1.3, t * 0.8, 0)
		if atual == "populacao":
			f.rotation.z = t * 0.9


var _indice := 0
var _jornada: Node
var _solto := false
var _revelar: Array[Dictionary] = []

# Montanha na névoa.
var montanha_pos := MONTANHA_INICIO
var bandeira := -1
var _montanha_espera := 0.0
var _montanha_aviso := ""
var _colunas_nevoa: Array[MeshInstance3D] = []
var _nuvens: Array[MeshInstance3D] = []
var _bandeira_nevoa: Node3D
var _bandeira_revelada: Node3D
var _placa_altura: Placa
var _dica_suja := false

# Oito rainhas: a subida de encosta de verdade, em um tabuleiro que recomeça ao ficar preso.
var _rng := RandomNumberGenerator.new()
var rainhas_estado: Array[int] = []
var _rainhas_nos: Array[Node3D] = []
var _rainhas_tempo := 0.0
var _rainhas_tentativa := 1
var _rainhas_pausa := 0.0
var _placa_rainhas: Placa

# Temperatura.
var temperatura := 0.0
var bola_pos := TERRENO_INICIO
var _bola_visual := Vector3.ZERO
var _bola_acum := 0.0
var _bola_parada := 0.0
var _terreno: Array[float] = []
var _colunas_terreno: Array[StandardMaterial3D] = []
var _termometro: MeshInstance3D
var _placa_temperatura: Placa
var _temp_aviso := ""
var _temp_mostrada := -1.0

# Recozimento e vale.
var _atomos: Array[MeshInstance3D] = []
var _passos_vale: Array[Dictionary] = []

# Aspirador com defeito e plano com "e se".
var previsao_vista := false
var rodadas_vistas := 0
var _rodada_tempo := 0.0
var _mini_defeito: Dictionary
var _placa_rodada: Placa
var _arvore_raiz: Dictionary
var _abertos: Array[Dictionary] = []
var selecao := 0
var plano_aviso := ""
var plano_pronto := false
var _mini_plano: Dictionary
var _ramos: Array = []
var _ramo_tempo := 0.0
var _no_arvore: Node3D

# Oito fantasmas.
var _fantasmas: Array[Dictionary] = []
var _placa_crenca: Placa
var _crenca_passo := -1

# Labirinto.
var lab_pos := Vector2i.ZERO
var lab_passos := 0
var lab_visitadas := {Vector2i.ZERO: true}
var _lab_rastro: Array[Vector2i] = [Vector2i.ZERO]
var _lab_aberta := {}
var _lab_nos := {}
var _lab_paredes: Array[Dictionary] = []
var _lab_aviso := ""
var _placa_preco: Placa
var _rastro_preco: Node3D
var _lab_origem := Vector3.ZERO

# Marte.
var _rover: Node3D
var _casas_marte: Array[Dictionary] = []


func _init(def: Dictionary) -> void:
	_rng.seed = 40
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	for i in 16:
		vias.append({"p": Vector3(-500 + i * 66, sin(i * 0.9) * 3.0, 0), "e": i})
	var recuo: Array[float] = [42, 44, 50, 44, 42, 46, 42, 44, 44, 40, 46, 42, 44, 44, 44, 44]
	construir_caminho(def, vias, recuo, OURO, [E_NEVOA, E_PLANO])
	jogador = Jogador.new()

	for par in LAB_ABERTAS:
		_lab_aberta[_chave_lab(par[0], par[1])] = true
	for i in TERRENO_N:
		_terreno.append(altura_terreno(i))

	_criar_inicio()
	_criar_paisagem()
	_criar_nevoa()
	_criar_revelacao()
	_criar_rainhas()
	_criar_agitar()
	_criar_recozimento()
	_criar_populacao()
	_criar_vale()
	_criar_defeito()
	_criar_plano()
	_criar_tentar()
	_criar_fantasmas()
	_criar_labirinto()
	_criar_preco()
	_criar_marte()
	_pai = self
	add_child(jogador)
	estacoes[E_REVELACAO]["ao_chegar"] = _mostrar_bandeira
	estacoes[E_PRECO]["ao_chegar"] = _atualizar_preco


static func aspirador_novo() -> Node3D:
	# Igual ao aspirador do portal 2: o objeto volta igual.
	var n := Node3D.new()
	n.add_child(Kit.cilindro(2.2, 2.4, 1.3, Kit.solido(VIOLETA, 0.25, 0.4, 0.4), Vector3(0, 1.0, 0), 22))
	n.add_child(Kit.esfera(0.45, Kit.luz(AZUL, 2.0), Vector3(0, 1.9, 0), 8))
	return n


func _revelavel(no: Node3D, estacao: int, inicio: float) -> void:
	_revelar.append({"no": no, "estacao": estacao, "inicio": inicio})
	no.visible = false


func _cilindro_entre(a: Vector3, b: Vector3, raio: float, material: Material) -> MeshInstance3D:
	var v := b - a
	var m := Kit.cilindro(raio, raio, v.length(), material, (a + b) / 2.0, 8)
	m.basis = Basis(Quaternion(Vector3.UP, v.normalized()))
	return m


# --- Início e paisagem ---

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


func _posicao_rainha(centro: Vector3, casa: float, coluna: int, linha: int) -> Vector3:
	return centro + Vector3((coluna - 3.5) * casa, (linha - 4.5) * casa, 0)


func _criar_inicio() -> void:
	_abrir(0)
	_titulo("Onde o mapa acaba", 24.0, Vector3(0, 30, -10))
	var centro := Vector3(-18, 15, -10)
	_tabuleiro(centro, 2.7)
	for c in 8:
		var r := _peca_rainha(2.7)
		r.position = _posicao_rainha(centro, 2.7, c, RAINHAS_SOLUCAO[c])
		_objeto(r)
	_placa([{"t": "Só importa o estado final", "tam": 62, "forte": true, "cor": VERDE}, {"t": "A ordem das jogadas não muda a resposta.", "tam": 50}], 28.0, Vector3(21, 21, -8), {"altura": 325, "centro": true, "borda": VERDE})
	_placa([{"t": "Memória: quase nada", "tam": 62, "forte": true, "cor": AZUL}, {"t": "Você guarda o estado atual e olha os vizinhos.", "tam": 50}], 28.0, Vector3(21, 9, -8), {"altura": 325, "centro": true, "borda": AZUL})


## A altura de cada estado da montanha.
static func altura_montanha(i: int) -> float:
	var pico := 11.0 * exp(-pow((i - 10.0) / 4.5, 2.0))
	var alto := 20.0 * exp(-pow((i - 30.0) / 5.0, 2.0))
	return maxf(4.0, 2.0 + pico + alto)


func _x_montanha(i: int) -> float:
	return (i - (MONTANHA_N - 1) / 2.0) * MONTANHA_LARGURA


func _colunas_montanha(cor: Color) -> Array[MeshInstance3D]:
	var lista: Array[MeshInstance3D] = []
	for i in MONTANHA_N:
		var h := altura_montanha(i)
		var c := cor.lerp(Color.WHITE, h / 30.0)
		var col := Kit.caixa(MONTANHA_LARGURA * 0.9, h, 3.0, Kit.solido(c, 0.25, 0.7, 0.05), Vector3(_x_montanha(i), h / 2.0 + 1.0, -8))
		_objeto(col)
		lista.append(col)
	return lista


func _criar_paisagem() -> void:
	_abrir(1)
	_colunas_montanha(Color("#3f8f6b"))
	_titulo("Uma paisagem de estados", 30.0, Vector3(0, 31, -10))
	_placa([{"t": "Cada lugar: um estado", "tam": 52, "forte": true, "cor": AZUL}, {"t": "Altura: o quanto ele é bom", "tam": 52, "forte": true, "cor": VERDE}], 25.0, Vector3(-22, 21, -6), {"altura": 280, "centro": true})
	_titulo("Simplificação: a paisagem real tem muito mais dimensões", 40.0, Vector3(0, 27.5, -10), CLARO)


func _bandeira_nova(altura: float) -> Node3D:
	var g := Node3D.new()
	g.add_child(Kit.cilindro(0.1, 0.1, altura, Kit.luz(Color.WHITE, 1.0), Vector3(0, altura / 2.0, 0), 8))
	g.add_child(Kit.caixa(2.2, 1.2, 0.1, Kit.luz(VERMELHO, 1.6), Vector3(1.1, altura - 0.6, 0)))
	return g


func _topo_montanha(i: int) -> Vector3:
	return Vector3(_x_montanha(i), altura_montanha(i) + 2.0, -8)


# --- Montanha na névoa ---

func _criar_nevoa() -> void:
	_abrir(E_NEVOA)
	_colunas_nevoa = _colunas_montanha(Color("#3f8f6b"))
	for i in 44:
		var nuvem := Kit.brilho(30.0, Color(0.82, 0.86, 0.95), 0.3)
		nuvem.position = Vector3(-46 + i * 2.15, 3.0 + 7.5 * ((i * 7) % 4), -3.5)
		_objeto(nuvem)
		_nuvens.append(nuvem)
	_bandeira_nevoa = _bandeira_nova(4.5)
	_bandeira_nevoa.visible = false
	_objeto(_bandeira_nevoa)
	_placa_altura = _placa([""], 21.0, Vector3(22, 13, -1), {"altura": 230, "centro": true})
	_atualizar_nevoa()


func _atualizar_nevoa() -> void:
	for i in MONTANHA_N:
		_colunas_nevoa[i].visible = absi(i - montanha_pos) <= 1
	var a := altura_montanha(montanha_pos)
	var e := altura_montanha(montanha_pos - 1) if montanha_pos > 0 else -1.0
	var d := altura_montanha(montanha_pos + 1) if montanha_pos < MONTANHA_N - 1 else -1.0
	_placa_altura.escrever([
		{"t": "Altura aqui: %d" % roundi(a * 10.0), "tam": 58, "forte": true, "cor": AMARELO},
		{"t": "← %s     → %s" % [str(roundi(e * 10.0)) if e >= 0.0 else "fim", str(roundi(d * 10.0)) if d >= 0.0 else "fim"], "tam": 52},
	])
	# A placa fica do lado oposto, para não cobrir a coluna em que você está.
	_placa_altura.position.x = -22.0 if _x_montanha(montanha_pos) > 0.0 else 22.0
	# As nuvens abrem um buraco só em volta de você.
	for n in _nuvens:
		n.visible = absf(n.position.x - _x_montanha(montanha_pos)) > 13.0


func e_pico(i: int) -> bool:
	return i > 0 and i < MONTANHA_N - 1 and altura_montanha(i) > altura_montanha(i - 1) and altura_montanha(i) > altura_montanha(i + 1)


func _tecla_nevoa(tecla: Key) -> bool:
	if tecla != KEY_ENTER and tecla != KEY_KP_ENTER:
		return false
	if not e_pico(montanha_pos):
		_montanha_aviso = "Daqui ainda dá para subir, ou o terreno está plano. Procure um topo."
		efeito.emit("erro")
		return false
	bandeira = montanha_pos
	var topo := _topo_montanha(bandeira)
	_bandeira_nevoa.position = topo
	_bandeira_nevoa.visible = true
	return true


func _avancar_nevoa(dt: float, direcao: float) -> void:
	_montanha_espera = maxf(0.0, _montanha_espera - dt)
	if direcao == 0.0 or _montanha_espera > 0.0:
		return
	var novo := clampi(montanha_pos + int(signf(direcao)), 0, MONTANHA_N - 1)
	_montanha_espera = 0.17
	if novo == montanha_pos:
		return
	montanha_pos = novo
	_montanha_aviso = ""
	_atualizar_nevoa()
	_dica_suja = true


# --- A névoa se abre ---

func _criar_revelacao() -> void:
	_abrir(E_REVELACAO)
	_colunas_montanha(Color("#3f8f6b"))
	_bandeira_revelada = _bandeira_nova(4.5)
	_bandeira_revelada.visible = false
	_objeto(_bandeira_revelada)
	_titulo("Máximo local", 15.0, _topo_montanha(10) + Vector3(0, 6.0, 2), LARANJA)
	_titulo("Máximo global", 16.0, _topo_montanha(30) + Vector3(0, 6.0, 2), VERDE)
	_titulo("Platô", 7.0, _topo_montanha(20) + Vector3(0, 2.0, 2), AMARELO)
	_placa([{"t": "Cordilheira: picos em sequência, sem ligação direta", "tam": 50, "forte": true}], 27.0, Vector3(-21, 28, -6), {"altura": 225, "centro": true})


func _mostrar_bandeira() -> void:
	if bandeira < 0:
		return
	_bandeira_revelada.position = _topo_montanha(bandeira)
	_bandeira_revelada.visible = true


# --- Oito rainhas ---

static func ataques(estado: Array) -> int:
	var n := 0
	for a in estado.size():
		for b in range(a + 1, estado.size()):
			if estado[a] == estado[b] or absi(estado[a] - estado[b]) == b - a:
				n += 1
	return n


func _criar_rainhas() -> void:
	_abrir(E_RAINHAS)
	var centro := Vector3(-19, 13, -10)
	_tabuleiro(centro, 3.0)
	for c in 8:
		var r := _peca_rainha(3.0)
		_objeto(r)
		_rainhas_nos.append(r)
	_placa_rainhas = _placa([""], 18.0, Vector3(-19, 28, -6), {"altura": 280, "centro": true})
	_placa([
		{"t": "Números do livro", "tam": 45, "cor": CLARO},
		{"t": "Cerca de 17 milhões de estados", "tam": 50, "forte": true},
		{"t": "Subida simples: 14% resolvidos", "tam": 50, "cor": LARANJA},
		{"t": "Com passos no plano: 94%", "tam": 50, "cor": VERDE},
		{"t": "Recomeçar: umas 7 tentativas", "tam": 50, "cor": AZUL},
	], 30.0, Vector3(22, 15, -8), {"altura": 560, "centro": true})
	_rainhas_sortear()


func _rainhas_sortear() -> void:
	rainhas_estado.clear()
	for c in 8:
		rainhas_estado.append(_rng.randi_range(1, 8))
	_rainhas_escrever("Subindo")


func _rainhas_escrever(fase: String) -> void:
	_placa_rainhas.escrever([
		{"t": "Tentativa %d: %s" % [_rainhas_tentativa, fase], "tam": 52, "forte": true, "cor": AMARELO},
		{"t": "Pares em ataque: %d" % ataques(rainhas_estado), "tam": 56},
	])


## Um passo da subida de encosta: o melhor vizinho, se ele for melhor.
static func melhor_vizinho(estado: Array) -> Array:
	var melhor := ataques(estado)
	var resposta: Array = []
	for c in estado.size():
		for v in range(1, 9):
			if v == estado[c]:
				continue
			var novo: Array = estado.duplicate()
			novo[c] = v
			var h := ataques(novo)
			if h < melhor:
				melhor = h
				resposta = novo
	return resposta


func _animar_rainhas(dt: float) -> void:
	var centro := Vector3(-19, 13, -10)
	for c in 8:
		var alvo := _posicao_rainha(centro, 3.0, c, rainhas_estado[c])
		_rainhas_nos[c].position = _rainhas_nos[c].position.lerp(alvo, minf(1.0, dt * 8.0))
	_rainhas_tempo -= dt
	if _rainhas_tempo > 0.0:
		return
	_rainhas_tempo = 0.9
	if _rainhas_pausa > 0.0:
		_rainhas_pausa = 0.0
		_rainhas_tentativa += 1
		_rainhas_sortear()
		return
	var vizinho := melhor_vizinho(rainhas_estado)
	if vizinho.is_empty():
		_rainhas_escrever("Resolvido!" if ataques(rainhas_estado) == 0 else "Presa. Vai recomeçar")
		_rainhas_pausa = 1.0
		_rainhas_tempo = 2.2
		return
	rainhas_estado.assign(vizinho)
	_rainhas_escrever("Subindo")


# --- Temperatura ---

## O custo de cada posição: três buracos, e o mais fundo fica na posição TERRENO_FUNDO.
static func altura_terreno(i: int) -> float:
	var buracos: Array[Array] = [[4.0, 4.5, 1.8], [11.0, 3.5, 1.6], [17.0, 9.0, 2.6]]
	var h := 12.0
	for b in buracos:
		h -= b[1] * exp(-pow((i - b[0]) / b[2], 2.0))
	return h


func _x_terreno(i: int) -> float:
	return (i - (TERRENO_N - 1) / 2.0) * TERRENO_LARGURA - 7.0


func _criar_agitar() -> void:
	_abrir(E_AGITAR)
	for i in TERRENO_N:
		var h := _terreno[i] * 1.5
		var material := Kit.solido(Color("#51607f"), 0.25, 0.7, 0.05)
		_objeto(Kit.caixa(TERRENO_LARGURA * 0.92, h, 4.0, material, Vector3(_x_terreno(i), h / 2.0 + 1.0, -8)))
		_colunas_terreno.append(material)
	_titulo("Mais fundo", 11.0, Vector3(_x_terreno(TERRENO_FUNDO), 14.0, -7), VERDE)
	_termometro = Kit.caixa(2.6, 1.0, 1.6, Kit.luz(AZUL, 1.8), Vector3(36, 2.0, -6))
	_objeto(_termometro)
	_objeto(Kit.caixa(3.4, 26.0, 0.5, Kit.solido(ESCURO, 0.1), Vector3(36, 14.0, -7)))
	_titulo("Frio", 6.0, Vector3(36, -0.6, -5), AZUL)
	_titulo("Quente", 8.0, Vector3(36, 28.8, -5), VERMELHO)
	_placa_temperatura = _placa([""], 22.0, Vector3(-22, 24.5, -6), {"altura": 230, "centro": true})
	_atualizar_temperatura()


func _atualizar_temperatura() -> void:
	if absf(temperatura - _temp_mostrada) < 0.05:
		return
	_temp_mostrada = temperatura
	_placa_temperatura.escrever([{"t": "Temperatura: %.1f" % temperatura, "tam": 62, "forte": true, "cor": _cor_temperatura()}, {"t": "Quente: a bola salta. Frio: ela fica.", "tam": 46}])
	var k := temperatura / TEMPERATURA_MAX
	var altura := 1.0 + 25.0 * k
	_termometro.scale = Vector3(1, altura, 1)
	_termometro.position.y = 1.0 + altura / 2.0
	var m: StandardMaterial3D = _termometro.material_override
	m.albedo_color = _cor_temperatura() * 1.6
	m.albedo_color.a = 1.0
	m.emission = _cor_temperatura()


func _cor_temperatura() -> Color:
	return AZUL.lerp(VERMELHO, temperatura / TEMPERATURA_MAX)


## O passo do recozimento: sorteia um vizinho, aceita se melhorar e, se piorar, talvez.
func passo_recozimento() -> void:
	var novo := bola_pos + (1 if _rng.randf() < 0.5 else -1)
	if novo < 0 or novo >= TERRENO_N:
		return
	var delta: float = _terreno[bola_pos] - _terreno[novo]
	if delta > 0.0 or (temperatura > 0.0 and _rng.randf() < exp(delta / temperatura)):
		bola_pos = novo


func _avancar_temperatura(dt: float, direcao: float) -> bool:
	if direcao > 0.0:
		temperatura = minf(TEMPERATURA_MAX, temperatura + AQUECE_POR_SEGUNDO * dt)
	elif direcao < 0.0:
		temperatura = maxf(0.0, temperatura - ESFRIA_POR_SEGUNDO * dt)
	_atualizar_temperatura()
	_bola_acum += dt * PASSOS_POR_SEGUNDO
	while _bola_acum >= 1.0:
		_bola_acum -= 1.0
		passo_recozimento()
	var aviso := _temp_aviso
	if temperatura < 0.1:
		_bola_parada += dt
	else:
		_bola_parada = 0.0
		_temp_aviso = ""
	if _bola_parada > 0.8:
		if bola_pos == TERRENO_FUNDO:
			return true
		_temp_aviso = "A bola ficou presa em um buraco mais raso. Esquente de novo."
	if aviso != _temp_aviso:
		_dica_suja = true
	return false


# --- Recozimento ---

func _criar_recozimento() -> void:
	_abrir(E_RECOZIMENTO)
	_titulo("Recozimento simulado", 27.0, Vector3(0, 31, -10))
	_titulo("No livro: têmpera simulada", 22.0, Vector3(0, 27.8, -10), CLARO)
	for x in 7:
		for y in 6:
			var a := Kit.esfera(0.95, Kit.luz(LARANJA, 1.4), Vector3(-34 + x * 3.6, 6 + y * 3.6, -9), 10)
			a.set_meta("base", a.position)
			_objeto(a)
			_atomos.append(a)
	_titulo("Metal esfriando devagar", 22.0, Vector3(-23, 2.4, -7), LARANJA)
	_placa([
		{"t": "A regra", "tam": 58, "forte": true, "cor": AMARELO},
		{"t": "Sorteie um vizinho.", "tam": 50},
		{"t": "Melhor? Vá.", "tam": 50, "cor": VERDE},
		{"t": "Pior? Talvez. A chance cai quanto pior ele for e quanto mais frio estiver.", "tam": 50, "cor": LARANJA},
	], 30.0, Vector3(19, 15, -8), {"altura": 560, "centro": true, "borda": AMARELO})


# --- População ---

func _fita(valores: Array, y: float, cor_a: Color, cor_b: Color, corte := 8) -> Node3D:
	var g := Node3D.new()
	g.position = Vector3(-36, y, -8)
	for i in valores.size():
		var cor := cor_a if i < corte else cor_b
		g.add_child(Kit.caixa(3.2, 3.2, 0.8, Kit.solido(cor, 0.35, 0.6, 0.1), Vector3(i * 3.5, 0, 0)))
		var r := Kit.rotulo(str(valores[i]), 2.2, Color.WHITE)
		r.position = Vector3(i * 3.5, 0, 0.8)
		g.add_child(r)
	_objeto(g)
	return g


## A nota do algoritmo genético nas oito rainhas: pares de rainhas que não se atacam.
static func nota(estado: Array) -> int:
	return 28 - ataques(estado)


## Uma mutação ao acaso pode piorar. Aqui, para o exemplo, mostramos uma que melhora a nota.
static func melhor_mutacao(estado: Array) -> Array:
	var melhor: Array = estado
	for c in estado.size():
		for v in range(1, 9):
			var novo: Array = estado.duplicate()
			novo[c] = v
			if nota(novo) > nota(melhor):
				melhor = novo
	return melhor


static func filho() -> Array:
	var f: Array = PAI_A.slice(0, CORTE)
	f.append_array(PAI_B.slice(CORTE))
	return f


func _criar_populacao() -> void:
	_abrir(E_POPULACAO)
	_titulo("Algoritmo genético", 24.0, Vector3(-23, 31, -10), VERDE)
	_fita(PAI_A, 25, AZUL, AZUL)
	_titulo("Pai 1: nota %d" % nota(PAI_A), 12.0, Vector3(-3, 25, -7), AZUL)
	_fita(PAI_B, 20, VIOLETA, VIOLETA)
	_titulo("Pai 2: nota %d" % nota(PAI_B), 12.0, Vector3(-3, 20, -7), VIOLETA)
	var f := filho()
	var g := _fita(f, 13, AZUL, VIOLETA, CORTE)
	_revelavel(g, E_POPULACAO, 2.5)
	var r := _titulo("Filho: nota %d" % nota(f), 12.0, Vector3(-3, 13, -7), Color.WHITE)
	_revelavel(r, E_POPULACAO, 2.5)
	var mutado := melhor_mutacao(f)
	var g2 := _fita(mutado, 7, AZUL, VIOLETA, CORTE)
	_revelavel(g2, E_POPULACAO, 5.0)
	var r2 := _titulo("Mutação: nota %d" % nota(mutado), 13.0, Vector3(-3, 7, -7), VERDE)
	_revelavel(r2, E_POPULACAO, 5.0)
	_titulo("Exemplo inventado, com uma mutação que ajudou. Ela também pode piorar. Nota máxima: 28.", 44.0, Vector3(-16, 2.2, -7), CLARO)
	_placa([{"t": "Busca em feixe", "tam": 54, "forte": true, "cor": AZUL}, {"t": "Vários estados juntos. Os melhores atraem os outros.", "tam": 46}], 25.0, Vector3(25, 26, -6), {"altura": 320, "centro": true})
	_placa([{"t": "2006: no espaço", "tam": 54, "forte": true, "cor": VERDE}, {"t": "Antena criada por evolução em computador, em três satélites da NASA", "tam": 46}], 25.0, Vector3(25, 15, -6), {"altura": 360, "centro": true, "borda": VERDE})
	_placa([{"t": "Comparações citadas no livro", "tam": 46, "cor": CLARO}, {"t": "Costuma chegar mais devagar", "tam": 50, "forte": true, "cor": LARANJA}], 25.0, Vector3(25, 4.5, -6), {"altura": 270, "centro": true})


# --- Vale ---

const VALE_LARGURA := 24.0
const VALE_ALTURA := 15.0
const VALE_BASE := Vector3(-11, 3, -8)


func _ponto_vale(p: float) -> Vector3:
	return VALE_BASE + Vector3(p * VALE_LARGURA, VALE_ALTURA * p * p + 1.5, 0)


func _criar_vale() -> void:
	_abrir(E_VALE)
	# O mesmo vale da rede neural: as mesmas cores e a mesma parábola.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var divisoes := 70
	for i in divisoes + 1:
		var p := -1.0 + 2.0 * i / divisoes
		var x := VALE_BASE.x + p * VALE_LARGURA
		var y := VALE_BASE.y + VALE_ALTURA * p * p
		st.set_color(Color("#3ddc84").lerp(Color("#d9542b"), absf(p)))
		st.add_vertex(Vector3(x, y, VALE_BASE.z - 6))
		st.add_vertex(Vector3(x, y, VALE_BASE.z + 6))
	for i in divisoes:
		var a := i * 2
		for v in [a, a + 1, a + 2, a + 2, a + 1, a + 3]:
			st.add_index(v)
	st.generate_normals()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_objeto(Kit.malha(st.commit(), material))
	_titulo("Lembra do vale?", 20.0, Vector3(-11, 28, -10))
	_passos_vale = [
		{"bola": _objeto(Kit.esfera(1.4, Kit.luz(AZUL, 1.7))), "alfa": 0.05, "inicio": -0.85},
		{"bola": _objeto(Kit.esfera(1.4, Kit.luz(LARANJA, 1.7))), "alfa": 0.97, "inicio": -0.8},
	]
	_placa([{"t": "Passo pequeno", "tam": 54, "forte": true, "cor": AZUL}, {"t": "Chega, mas demora muito.", "tam": 48}], 24.0, Vector3(27, 25, -6), {"altura": 280, "centro": true, "borda": AZUL})
	_placa([{"t": "Passo grande", "tam": 54, "forte": true, "cor": LARANJA}, {"t": "Pula de um lado para o outro do vale.", "tam": 48}], 24.0, Vector3(27, 14, -6), {"altura": 280, "centro": true, "borda": LARANJA})
	_placa([{"t": "Redes com muitos pesos", "tam": 50, "forte": true, "cor": VERDE}, {"t": "Pontos de sela e platôs podem atrapalhar mais que mínimos locais (Dauphin e outros, 2014).", "tam": 42}], 24.0, Vector3(27, 3, -6), {"altura": 340, "centro": true, "borda": VERDE})


func _animar_vale(t: float) -> void:
	for b in _passos_vale:
		var n := int(t * 2.0) % 40
		var x: float = b["inicio"]
		for _k in n:
			x -= float(b["alfa"]) * 2.0 * x
		b["bola"].position = _ponto_vale(x)


# --- Aspirador ---

static func estado_inicial() -> Dictionary:
	return {"p": 0, "a": true, "b": true}


static func limpo(e: Dictionary) -> bool:
	return not e["a"] and not e["b"]


## O mundo do aspirador defeituoso: devolve todos os resultados possíveis de uma ação.
static func resultados(e: Dictionary, acao: String) -> Array[Dictionary]:
	if acao == "Direita":
		return [{"p": 1, "a": e["a"], "b": e["b"]}]
	if acao == "Esquerda":
		return [{"p": 0, "a": e["a"], "b": e["b"]}]
	var aqui := "a" if e["p"] == 0 else "b"
	var la := "b" if e["p"] == 0 else "a"
	if e[aqui]:
		var so_aqui := e.duplicate()
		so_aqui[aqui] = false
		var lista: Array[Dictionary] = [so_aqui]
		if e[la]:
			var os_dois := so_aqui.duplicate()
			os_dois[la] = false
			lista.append(os_dois)
		return lista
	var sujou := e.duplicate()
	sujou[aqui] = true
	return [e.duplicate(), sujou]


static func descrever(e: Dictionary) -> String:
	return "Em %s. A %s, B %s." % ["A" if e["p"] == 0 else "B", "sujo" if e["a"] else "limpo", "sujo" if e["b"] else "limpo"]


static func estado_igual(x: Dictionary, y: Dictionary) -> bool:
	return x["p"] == y["p"] and x["a"] == y["a"] and x["b"] == y["b"]


func _mini_mundo(centro: Vector3, escala := 1.0) -> Dictionary:
	var g := Node3D.new()
	g.position = centro
	g.scale = Vector3.ONE * escala
	# Inclinado para a câmera, para o chão aparecer de cima.
	g.rotation.x = deg_to_rad(55.0)
	_objeto(g)
	var sujeiras: Array[MeshInstance3D] = []
	for i in 2:
		var x := -7.5 + i * 15.0
		# Iguais aos quadrados do portal 2.
		g.add_child(Kit.caixa(14, 0.6, 12, Kit.solido(Color("#51607f") if i == 0 else Color("#5f6e8e")), Vector3(x, 0, 0)))
		var r := Kit.rotulo("AB"[i], 3.5, Color.WHITE)
		r.position = Vector3(x, 1.8, -5.5)
		g.add_child(r)
		var sujeira := Kit.esfera(1.1, Kit.solido(Color("#3a2a1c"), 0.0, 0.9, 0.0), Vector3(x + 2.5, 1.0, 2), 10)
		g.add_child(sujeira)
		sujeiras.append(sujeira)
	var a := aspirador_novo()
	g.add_child(a)
	return {"no": g, "sujeiras": sujeiras, "aspirador": a}


func _mini_aplicar(mini: Dictionary, e: Dictionary) -> void:
	mini["sujeiras"][0].visible = e["a"]
	mini["sujeiras"][1].visible = e["b"]
	mini["aspirador"].position = Vector3(-7.5 if e["p"] == 0 else 7.5, 0, 0)


func _criar_defeito() -> void:
	_abrir(E_DEFEITO)
	_mini_defeito = _mini_mundo(Vector3(-16, 8, -8))
	_mini_aplicar(_mini_defeito, estado_inicial())
	_placa_rodada = _placa([{"t": "Plano: Aspirar, Direita, Aspirar", "tam": 56, "forte": true, "cor": AMARELO}], 29.0, Vector3(19, 22, -6), {"altura": 400, "centro": true, "borda": AMARELO})
	_placa([
		{"t": "O defeito", "tam": 54, "forte": true, "cor": LARANJA},
		{"t": "Em chão sujo: limpa, e às vezes limpa o vizinho.", "tam": 44},
		{"t": "Em chão limpo: às vezes suja.", "tam": 44},
		{"t": "A rodada 2 foi escolhida para mostrar a falha. No modelo, ela só pode falhar.", "tam": 38, "cor": CLARO},
	], 29.0, Vector3(19, 7.5, -6), {"altura": 450, "centro": true, "borda": LARANJA})


## Devolve o estado de cada momento de uma rodada, com o resultado escolhido em cada Aspirar.
static func simular_rodada(indice_rodada: int) -> Array[Dictionary]:
	var e := estado_inicial()
	var linha: Array[Dictionary] = [{"e": e, "acao": "Início"}]
	var k := 0
	for acao in ["Aspirar", "Direita", "Aspirar"]:
		var r := resultados(e, acao)
		if acao == "Aspirar":
			e = r[mini(RODADAS[indice_rodada][k], r.size() - 1)]
			k += 1
		else:
			e = r[0]
		linha.append({"e": e, "acao": acao})
	return linha


func _animar_rodadas(dt: float) -> void:
	if not previsao_vista:
		return
	_rodada_tempo += dt
	var tempo_passo := 1.5
	var duracao := tempo_passo * 4.0 + 2.5
	var total := duracao * 2.0
	var ciclo := fposmod(_rodada_tempo, total)
	var r := 0 if ciclo < duracao else 1
	var passo := mini(int((ciclo - duracao * r) / tempo_passo), 3)
	if _rodada_tempo >= duracao:
		rodadas_vistas = maxi(rodadas_vistas, 1)
	if _rodada_tempo >= total:
		rodadas_vistas = 2
	var linha := simular_rodada(r)
	var e: Dictionary = linha[passo]["e"]
	_mini_aplicar(_mini_defeito, e)
	var marca := "%d|%d" % [r, passo]
	if _placa_rodada.has_meta("marca") and _placa_rodada.get_meta("marca") == marca:
		return
	_placa_rodada.set_meta("marca", marca)
	var linhas: Array = [
		{"t": "Rodada %d" % (r + 1), "tam": 56, "forte": true, "cor": AMARELO},
		{"t": "Passo: %s" % linha[passo]["acao"], "tam": 50},
	]
	if passo == 3:
		linhas.append({"t": "Tudo limpo!" if limpo(e) else "Sobrou sujeira: o plano falhou.", "tam": 54, "forte": true, "cor": VERDE if limpo(e) else VERMELHO})
	_placa_rodada.escrever(linhas)


func previsao_respondida(indice: int, _opcao: int) -> void:
	if indice == E_DEFEITO:
		previsao_vista = true


# --- Plano com "e se" ---

func _criar_plano() -> void:
	_abrir(E_PLANO)
	_mini_plano = _mini_mundo(Vector3(-27, 13, -8), 0.85)
	_no_arvore = Node3D.new()
	_objeto(_no_arvore)
	_arvore_raiz = _no_plano(estado_inicial(), [])
	_atualizar_abertos()
	_desenhar_arvore()


func _no_plano(e: Dictionary, antes: Array) -> Dictionary:
	return {"e": e, "antes": antes, "acao": "", "filhos": []}


func _atualizar_abertos() -> void:
	_abertos.clear()
	_coletar_abertos(_arvore_raiz)
	if not _abertos.is_empty():
		_mini_aplicar(_mini_plano, _abertos[0]["e"])


func _coletar_abertos(no: Dictionary) -> void:
	if limpo(no["e"]):
		return
	if no["acao"] == "":
		_abertos.append(no)
		return
	for f in no["filhos"]:
		_coletar_abertos(f)


## O mesmo cuidado da busca E-OU do livro: uma ação que pode repetir uma situação do ramo é recusada.
func acao_valida(no: Dictionary, acao: String) -> bool:
	var repetidos: Array = no["antes"].duplicate()
	repetidos.append(no["e"])
	for r in resultados(no["e"], acao):
		for a in repetidos:
			if estado_igual(r, a):
				return false
	return true


func indice_acao_util() -> int:
	if _abertos.is_empty():
		return 0
	for i in ACOES.size():
		if acao_valida(_abertos[0], ACOES[i]):
			return i
	return 0


func _tecla_plano(tecla: Key) -> bool:
	match tecla:
		KEY_LEFT, KEY_A:
			selecao = posmod(selecao - 1, ACOES.size())
			plano_aviso = ""
		KEY_RIGHT, KEY_D:
			selecao = posmod(selecao + 1, ACOES.size())
			plano_aviso = ""
		KEY_ENTER, KEY_KP_ENTER:
			var no: Dictionary = _abertos[0]
			var acao: String = ACOES[selecao]
			if not acao_valida(no, acao):
				plano_aviso = "Essa ação pode voltar a uma situação em que você já esteve. Escolha outra."
				efeito.emit("erro")
				return false
			no["acao"] = acao
			var antes: Array = no["antes"].duplicate()
			antes.append(no["e"])
			for r in resultados(no["e"], acao):
				no["filhos"].append(_no_plano(r, antes))
			plano_aviso = ""
			selecao = 0
			_atualizar_abertos()
			_desenhar_arvore()
			if _abertos.is_empty():
				plano_pronto = true
				_ramos = []
				_coletar_ramos(_arvore_raiz, [])
				return true
			efeito.emit("acerto")
	return false


func _coletar_ramos(no: Dictionary, caminho: Array) -> void:
	var novo := caminho.duplicate()
	novo.append(no["e"])
	if no["filhos"].is_empty():
		_ramos.append(novo)
	for f in no["filhos"]:
		_coletar_ramos(f, novo)


func _folhas(no: Dictionary) -> int:
	if no["filhos"].is_empty():
		return 1
	var n := 0
	for f in no["filhos"]:
		n += _folhas(f)
	return n


func _desenhar_arvore() -> void:
	for f in _no_arvore.get_children():
		_no_arvore.remove_child(f)
		f.queue_free()
	_desenhar_no(_arvore_raiz, 0, -6.0, 40.0)


func _desenhar_no(no: Dictionary, nivel: int, x0: float, largura: float) -> Vector3:
	var pos := Vector3(x0 + largura / 2.0, 22.0 - nivel * 6.0, -9)
	var aberto: bool = no["acao"] == "" and not limpo(no["e"])
	var e_foco: bool = not _abertos.is_empty() and is_same(no, _abertos[0])
	var cor := VERDE if limpo(no["e"]) else (AMARELO if e_foco else (LARANJA if aberto else AZUL))
	_no_arvore.add_child(Kit.esfera(0.9, Kit.luz(cor, 1.6), pos, 12))
	var r := Kit.rotulo(descrever(no["e"]), 15.0, cor.lerp(Color.WHITE, 0.4))
	r.position = pos + Vector3(0, 1.7, 0.6)
	_no_arvore.add_child(r)
	var n: int = no["filhos"].size()
	if n > 0:
		var total := float(_folhas(no))
		var x := x0
		for f in no["filhos"]:
			var parte := largura * _folhas(f) / total
			var pf := _desenhar_no(f, nivel + 1, x, parte)
			_no_arvore.add_child(_cilindro_entre(pos, pf, 0.1, Kit.luz(VIOLETA if n > 1 else CLARO, 1.0)))
			x += parte
		var acao := Kit.rotulo(no["acao"] + (" (o mundo escolhe)" if n > 1 else ""), 16.0 if n > 1 else 5.5, VIOLETA.lerp(Color.WHITE, 0.5))
		acao.position = pos + Vector3(0, -2.0, 0.6)
		_no_arvore.add_child(acao)
	return pos


func _texto_opcoes_plano() -> String:
	var partes: PackedStringArray = []
	for k in ACOES.size():
		partes.append("[ %s ]" % ACOES[k] if k == selecao else ACOES[k])
	return "   ".join(partes)


func _animar_ramos(dt: float) -> void:
	if not plano_pronto or _ramos.is_empty():
		return
	_ramo_tempo += dt
	var total := 0
	for ramo in _ramos:
		total += ramo.size() + 1
	var k := int(_ramo_tempo / 1.0) % total
	for ramo in _ramos:
		if k < ramo.size():
			_mini_aplicar(_mini_plano, ramo[k])
			return
		k -= ramo.size() + 1
		if k < 0:
			return


# --- Árvores e novas tentativas ---

func _criar_tentar() -> void:
	_abrir(11)
	_titulo("Uma árvore E-OU", 20.0, Vector3(0, 31, -10))
	_placa([{"t": "Nó OU", "tam": 66, "forte": true, "cor": AZUL}, {"t": "Você escolhe. Basta uma ação que funcione.", "tam": 50}], 27.0, Vector3(-22, 21, -8), {"altura": 350, "centro": true, "borda": AZUL})
	_placa([{"t": "Nó E", "tam": 66, "forte": true, "cor": VIOLETA}, {"t": "O mundo escolhe. Todos os resultados precisam ter solução.", "tam": 50}], 27.0, Vector3(22, 21, -8), {"altura": 350, "centro": true, "borda": VIOLETA})
	_placa([{"t": "Laço", "tam": 66, "forte": true, "cor": AMARELO}, {"t": "Falhou? Tente de novo.", "tam": 50}], 27.0, Vector3(-22, 7.5, -8), {"altura": 290, "centro": true, "borda": AMARELO})
	_placa([{"t": "E se nunca funcionar?", "tam": 58, "forte": true, "cor": LARANJA}, {"t": "O cartão do hotel pode estar errado: o modelo do mundo também falha.", "tam": 46}], 27.0, Vector3(22, 7.5, -8), {"altura": 340, "centro": true, "borda": LARANJA})


# --- Oito fantasmas ---

## O conjunto de estados possíveis depois de cada ação, sem sensor e sem defeito.
static func crenca_depois(crenca: Array, acao: String) -> Array:
	var novo: Array = []
	for e in crenca:
		var r: Dictionary = e.duplicate()
		if acao == "Direita":
			r["p"] = 1
		elif acao == "Esquerda":
			r["p"] = 0
		else:
			r["a" if r["p"] == 0 else "b"] = false
		var existe := false
		for n in novo:
			if estado_igual(n, r):
				existe = true
		if not existe:
			novo.append(r)
	return novo


static func todos_os_estados() -> Array:
	var lista: Array = []
	for a in [true, false]:
		for b in [true, false]:
			for p in 2:
				lista.append({"p": p, "a": a, "b": b})
	return lista


const SEQUENCIA_CEGA: Array[String] = ["Direita", "Aspirar", "Esquerda", "Aspirar"]


func _criar_fantasmas() -> void:
	_abrir(E_FANTASMAS)
	var estados := todos_os_estados()
	for i in 8:
		var e: Dictionary = estados[i]
		var centro := Vector3(-30 + (i % 4) * 13.0, 22 - int(i / 4.0) * 11.0, -8)
		var g := Node3D.new()
		g.position = centro
		g.rotation.x = deg_to_rad(55.0)
		for q in 2:
			g.add_child(Kit.caixa(5.4, 0.4, 3, Kit.solido(Color("#51607f") if q == 0 else Color("#5f6e8e")), Vector3(-2.8 + q * 5.6, 0, 0)))
		var suja_a := Kit.esfera(0.6, Kit.solido(Color("#3a2a1c"), 0.0, 0.9, 0.0), Vector3(-1.8, 0.7, 0.6), 8)
		suja_a.visible = e["a"]
		g.add_child(suja_a)
		var suja_b := Kit.esfera(0.6, Kit.solido(Color("#3a2a1c"), 0.0, 0.9, 0.0), Vector3(3.8, 0.7, 0.6), 8)
		suja_b.visible = e["b"]
		g.add_child(suja_b)
		var material := Kit.solido(Color(VIOLETA, 0.75), 0.9)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var fantasma := Kit.esfera(1.3, material, Vector3(-2.8 if e["p"] == 0 else 2.8, 1.5, 0), 12)
		g.add_child(fantasma)
		_objeto(g)
		_fantasmas.append({"e": e, "no": g, "fantasma": fantasma})
	_placa_crenca = _placa([""], 25.0, Vector3(29, 14, -6), {"altura": 620, "centro": true, "borda": VIOLETA})
	_titulo("Estado de crença: os lugares onde você pode estar", 40.0, Vector3(-10, 30, -10), VIOLETA)
	_titulo("Agir pode espalhar a dúvida. Perceber reduz a dúvida.", 38.0, Vector3(-10, 4.0, -7), CLARO)


func _animar_fantasmas(na: float) -> void:
	var total := SEQUENCIA_CEGA.size() + 1
	var passo := mini(int(fposmod(na, (total + 1) * 2.4) / 2.4), total - 1)
	if passo == _crenca_passo:
		return
	_crenca_passo = passo
	var crenca := todos_os_estados()
	for k in passo:
		crenca = crenca_depois(crenca, SEQUENCIA_CEGA[k])
	for f in _fantasmas:
		var aceso := false
		for c in crenca:
			if estado_igual(c, f["e"]):
				aceso = true
		f["fantasma"].visible = aceso
		f["no"].scale = Vector3.ONE * (1.0 if aceso else 0.82)
	var acoes: String = "Sem sensor nenhum" if passo == 0 else ", ".join(PackedStringArray(SEQUENCIA_CEGA.slice(0, passo)))
	var linhas: Array = [
		{"t": "Possibilidades: %d" % crenca.size(), "tam": 64, "forte": true, "cor": VIOLETA},
		{"t": acoes, "tam": 50},
	]
	if crenca.size() == 1 and limpo(crenca[0]):
		linhas.append({"t": "Tudo limpo, sem nunca olhar!", "tam": 52, "forte": true, "cor": VERDE})
	_placa_crenca.escrever(linhas)


# --- Labirinto ---

static func _chave_lab(a: Vector2i, b: Vector2i) -> String:
	if a.x < b.x or (a.x == b.x and a.y < b.y):
		return "%d,%d|%d,%d" % [a.x, a.y, b.x, b.y]
	return "%d,%d|%d,%d" % [b.x, b.y, a.x, a.y]


func lab_aberto(a: Vector2i, b: Vector2i) -> bool:
	return _lab_aberta.has(_chave_lab(a, b))


func _posicao_casa(c: Vector2i, origem: Vector3, tam: float) -> Vector3:
	return origem + Vector3(c.x * tam, c.y * tam, 0)


func _desenhar_labirinto(origem: Vector3, tam: float, tudo_visivel: bool) -> void:
	for x in LAB_L:
		for y in LAB_A:
			var c := Vector2i(x, y)
			var material := Kit.luz(VERDE if c == LAB_FIM else Color("#2d3550"), 1.0)
			var casa := Kit.caixa(tam * 0.94, tam * 0.94, 0.3, material, _posicao_casa(c, origem, tam) + Vector3(0, 0, -0.6))
			_objeto(casa)
			casa.visible = tudo_visivel
			if not tudo_visivel:
				_lab_nos[c] = casa
	var parede := func(a: Vector2i, b: Vector2i) -> void:
		var pa := _posicao_casa(a, origem, tam)
		var meio := pa + Vector3((b.x - a.x) * tam / 2.0, (b.y - a.y) * tam / 2.0, 0)
		var horizontal := a.y != b.y
		var p := Kit.caixa(tam + 0.3 if horizontal else 0.42, 0.42 if horizontal else tam + 0.3, 1.2, Kit.luz(CLARO, 1.0), meio)
		_objeto(p)
		p.visible = tudo_visivel
		if not tudo_visivel:
			_lab_paredes.append({"no": p, "a": a, "b": b})
	for x in LAB_L:
		for y in LAB_A:
			var c := Vector2i(x, y)
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				var n: Vector2i = c + d
				if n.x < LAB_L and n.y < LAB_A and not lab_aberto(c, n):
					parede.call(c, n)
			if x == 0:
				parede.call(c, c + Vector2i(-1, 0))
			if x == LAB_L - 1:
				parede.call(c, c + Vector2i(1, 0))
			if y == 0:
				parede.call(c, c + Vector2i(0, -1))
			if y == LAB_A - 1:
				parede.call(c, c + Vector2i(0, 1))


func _criar_labirinto() -> void:
	_abrir(E_LABIRINTO)
	_lab_origem = Vector3(-(LAB_L - 1) * LAB_TAM / 2.0, 4.0, -8)
	_desenhar_labirinto(_lab_origem, LAB_TAM, false)
	_placa([{"t": "Sem mapa", "tam": 58, "forte": true, "cor": AZUL}, {"t": "Agir, observar e só então decidir.", "tam": 48}], 23.0, Vector3(30, 22, -6), {"altura": 330, "centro": true, "borda": AZUL})
	_atualizar_labirinto()


func _atualizar_labirinto() -> void:
	for c in _lab_nos:
		_lab_nos[c].visible = lab_visitadas.has(c)
	for p in _lab_paredes:
		p["no"].visible = lab_visitadas.has(p["a"]) or lab_visitadas.has(p["b"])


func _tecla_labirinto(tecla: Key) -> bool:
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
	var novo := lab_pos + d
	if not lab_aberto(lab_pos, novo):
		_lab_aviso = "Parede! Agora ela está no seu mapa."
		efeito.emit("erro")
		return false
	_lab_aviso = ""
	lab_pos = novo
	lab_passos += 1
	lab_visitadas[novo] = true
	_lab_rastro.append(novo)
	_atualizar_labirinto()
	return novo == LAB_FIM


## O caminho mais curto, calculado com o labirinto inteiro: é o que o jogador não sabia.
func caminho_mais_curto(de := Vector2i.ZERO) -> Array[Vector2i]:
	var pais := {de: de}
	var fila: Array[Vector2i] = [de]
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front()
		if c == LAB_FIM:
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if lab_aberto(c, n) and not pais.has(n):
				pais[n] = c
				fila.append(n)
	var caminho: Array[Vector2i] = [LAB_FIM]
	while caminho[0] != de:
		caminho.push_front(pais[caminho[0]])
	return caminho


## Para o teste automático: a seta do próximo passo até a saída.
func proxima_tecla_labirinto() -> Key:
	var c := caminho_mais_curto(lab_pos)
	if c.size() < 2:
		return KEY_NONE
	var d: Vector2i = c[1] - c[0]
	if d.x > 0:
		return KEY_RIGHT
	if d.x < 0:
		return KEY_LEFT
	return KEY_UP if d.y > 0 else KEY_DOWN


func razao_competitiva() -> float:
	return float(lab_passos) / float(caminho_mais_curto().size() - 1)


func _criar_preco() -> void:
	_abrir(E_PRECO)
	var origem := Vector3(-34, 6.0, -8)
	_desenhar_labirinto(origem, 3.9, true)
	var curto := caminho_mais_curto()
	for i in range(1, curto.size()):
		_objeto(_cilindro_entre(_posicao_casa(curto[i - 1], origem, 3.9) + Vector3(0, 0, 0.9), _posicao_casa(curto[i], origem, 3.9) + Vector3(0, 0, 0.9), 0.32, Kit.luz(VERDE, 0.9)))
	_rastro_preco = Node3D.new()
	_rastro_preco.set_meta("origem", origem)
	_objeto(_rastro_preco)
	_titulo("Verde: o mais curto. Laranja: o seu caminho.", 28.0, Vector3(-22, 1.4, -6), CLARO)
	_placa_preco = _placa([""], 25.0, Vector3(24, 26, -6), {"altura": 400, "centro": true, "borda": AMARELO})
	_placa([{"t": "Ação sem volta", "tam": 52, "forte": true, "cor": LARANJA}, {"t": "Pode prender você para sempre.", "tam": 46}], 25.0, Vector3(24, 17, -6), {"altura": 240, "centro": true, "borda": LARANJA})
	_placa([{"t": "LRTA*", "tam": 52, "forte": true, "cor": VERDE}, {"t": "Corrige as estimativas a cada lugar visitado e explora o que ainda não testou.", "tam": 42}], 25.0, Vector3(24, 9, -6), {"altura": 320, "centro": true, "borda": VERDE})
	_atualizar_preco()


func _atualizar_preco() -> void:
	if lab_passos == 0 or lab_pos != LAB_FIM:
		_placa_preco.escrever([{"t": "Razão competitiva", "tam": 56, "forte": true, "cor": AMARELO}, {"t": "Seu caminho dividido pelo melhor caminho", "tam": 48}])
		return
	var melhor := caminho_mais_curto().size() - 1
	_placa_preco.escrever([
		{"t": "Razão competitiva", "tam": 54, "forte": true, "cor": AMARELO},
		{"t": "Você: %d passos" % lab_passos, "tam": 52, "cor": LARANJA},
		{"t": "O mais curto: %d passos" % melhor, "tam": 52, "cor": VERDE},
		{"t": "Razão: %.2f" % razao_competitiva(), "tam": 62, "forte": true},
	])
	for f in _rastro_preco.get_children():
		_rastro_preco.remove_child(f)
		f.queue_free()
	var origem: Vector3 = _rastro_preco.get_meta("origem")
	var deslocamento := Vector3(0.45, 0.45, 1.2)
	for i in range(1, _lab_rastro.size()):
		var a := _posicao_casa(_lab_rastro[i - 1], origem, 3.9) + deslocamento
		var b := _posicao_casa(_lab_rastro[i], origem, 3.9) + deslocamento
		_rastro_preco.add_child(_cilindro_entre(a, b, 0.2, Kit.luz(LARANJA, 0.9)))


# --- Marte ---

func _criar_marte() -> void:
	_abrir(E_MARTE)
	_objeto(Kit.caixa(70, 0.8, 22, Kit.solido(Color("#8a4a2e"), 0.1, 0.95, 0), Vector3(-6, 1.0, -10)))
	for i in 10:
		for j in 3:
			var material := Kit.luz(AZUL, 1.3)
			var casa := Kit.caixa(3.4, 0.2, 3.4, material, Vector3(-33 + i * 3.8, 1.55, -14 + j * 3.8))
			casa.visible = false
			_objeto(casa)
			_casas_marte.append({"no": casa, "i": i})
	for r in [[-8, -12], [8, -6], [-22, -7], [16, -14]]:
		_objeto(Kit.esfera(1.6, Kit.solido(Color("#5e3a28"), 0, 0.95, 0), Vector3(r[0], 2.2, r[1]), 8))
	_rover = Node3D.new()
	_rover.add_child(Kit.caixa(4.2, 1.2, 2.6, Kit.solido(Color("#d9d4c7"), 0.1, 0.5, 0.4), Vector3(0, 1.3, 0)))
	_rover.add_child(Kit.cilindro(0.15, 0.15, 2.2, Kit.solido(CLARO), Vector3(1.5, 2.8, 0), 8))
	_rover.add_child(Kit.caixa(0.9, 0.5, 0.5, Kit.luz(AZUL, 1.6), Vector3(1.5, 3.9, 0)))
	for x in [-1.6, 0.0, 1.6]:
		for z in [-1.5, 1.5]:
			var roda := Kit.cilindro(0.55, 0.55, 0.5, Kit.solido(Color("#2a2a2a")), Vector3(x, 0.55, z), 10)
			roda.rotation.x = PI / 2.0
			_rover.add_child(roda)
	_rover.position = Vector3(-33, 1.4, -10)
	_objeto(_rover)
	_placa([{"t": "Perseverance, em Marte", "tam": 54, "forte": true, "cor": LARANJA}, {"t": "Monta o mapa com as câmeras e escolhe como chegar, pensando enquanto dirige.", "tam": 40}, {"t": "As pessoas definem as paradas.", "tam": 40, "cor": CLARO}], 27.0, Vector3(-22, 9.8, -9), {"altura": 360, "centro": true, "borda": LARANJA})
	_placa([{"t": "E se houver alguém tentando fazer você perder?", "tam": 50, "forte": true, "cor": VERMELHO}], 24.0, Vector3(14, 10.2, -9), {"altura": 240, "centro": true, "borda": VERMELHO})
	_objeto(Kit.anel(5.0, 0.3, Kit.solido(OURO, 1.2, 0.35, 0.5), Vector3(37, 9, -12)))


func _animar_marte(t: float) -> void:
	var k := fposmod(t * 0.05, 1.0)
	var x := -33.0 + 42.0 * k
	_rover.position = Vector3(x, 1.4, -10.0 + sin(x * 0.35) * 2.0)
	for c in _casas_marte:
		c["no"].visible = float(c["i"]) * 3.8 - 33.0 < x + 5.0


# --- O que o motor chama ---

func texto_desafio(indice: int) -> String:
	if indice == E_NEVOA:
		var fim := _montanha_aviso if _montanha_aviso != "" else "Use ← e → para andar. Quando achar que chegou ao topo, finque a bandeira com Enter."
		return fim
	if indice == E_AGITAR:
		return _temp_aviso if _temp_aviso != "" else "Segure → para esquentar e ← para esfriar. Com o terreno frio, a bola precisa parar no buraco mais fundo."
	if indice == E_PLANO and not _abertos.is_empty():
		var fim := plano_aviso if plano_aviso != "" else "Escolha com ← e → e confirme com Enter. O mundo escolhe o resultado."
		return "Situações em aberto: %d. Agora: %s\n%s\n%s" % [_abertos.size(), descrever(_abertos[0]["e"]), _texto_opcoes_plano(), fim]
	if indice == E_LABIRINTO:
		var fim := _lab_aviso if _lab_aviso != "" else "Use as setas para explorar até encontrar a saída."
		return "Passos: %d.\n%s" % [lab_passos, fim]
	return ""


func tecla_desafio(tecla: Key) -> bool:
	match _indice:
		E_NEVOA:
			return _tecla_nevoa(tecla)
		E_PLANO:
			return _tecla_plano(tecla)
		E_LABIRINTO:
			return _tecla_labirinto(tecla)
	return false


func avancar_desafio(dt: float, direcao: float) -> bool:
	# Quem chega segurando a seta precisa soltar antes, para não andar sem querer.
	if direcao == 0.0:
		_solto = true
	if not _solto:
		direcao = 0.0
	if _indice == E_NEVOA:
		_avancar_nevoa(dt, direcao)
		return false
	if _indice == E_AGITAR:
		return _avancar_temperatura(dt, direcao)
	return false


func _colar_jogador(jornada: Node, estacao: int, alvo: Vector3) -> void:
	var d: float = absf(jornada.s - jornada.pontos[estacao])
	if d > 34.0:
		return
	var k := 1.0 - smoothstep(0.0, 34.0, d)
	jogador.position = jogador.position.lerp(grupos[estacao].position + alvo, k)


func atualizar(dt: float, t: float, jornada: Node) -> void:
	if _indice != jornada.indice:
		_solto = false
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
		E_RAINHAS:
			_animar_rainhas(dt)
		E_RECOZIMENTO:
			var agitacao := 1.1 * maxf(0.0, 1.0 - fposmod(na, 9.0) / 7.0)
			for a in _atomos:
				var base: Vector3 = a.get_meta("base")
				a.position = base + Vector3(sin(t * 31.0 + base.x), cos(t * 27.0 + base.y), 0) * agitacao
		E_VALE:
			_animar_vale(t)
		E_DEFEITO:
			_animar_rodadas(dt)
		E_PLANO:
			_animar_ramos(dt)
		E_FANTASMAS:
			_animar_fantasmas(na)
		E_MARTE:
			_animar_marte(t)

	# Nos desafios, você é a peça que se move na cena.
	var indice_perto := -1
	for i in [E_NEVOA, E_AGITAR, E_LABIRINTO]:
		if absf(jornada.s - jornada.pontos[i]) < 34.0:
			indice_perto = i
	if indice_perto == E_NEVOA:
		_colar_jogador(jornada, E_NEVOA, _topo_montanha(montanha_pos) + Vector3(0, 1.2, 0))
	elif indice_perto == E_AGITAR:
		var chacoalho := Vector3(sin(t * 40.0), absf(cos(t * 33.0)), 0) * temperatura * 0.14
		var alvo := Vector3(_x_terreno(bola_pos), _terreno[bola_pos] * 1.5 + 2.2, -5.2)
		_bola_visual = _bola_visual.lerp(alvo, minf(1.0, dt * 16.0)) if _bola_visual != Vector3.ZERO else alvo
		_colar_jogador(jornada, E_AGITAR, _bola_visual + chacoalho)
		for material in _colunas_terreno:
			material.emission = _cor_temperatura()
			material.emission_energy_multiplier = 0.08 + temperatura * 0.035
	elif indice_perto == E_LABIRINTO:
		_colar_jogador(jornada, E_LABIRINTO, _posicao_casa(lab_pos, _lab_origem, LAB_TAM) + Vector3(0, 0, 0.8))

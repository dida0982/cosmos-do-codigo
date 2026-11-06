class_name MundoAgentes
extends MundoEstacoes
## Planeta do livro, portal 2: você é a percepção de uma luz de freio e sai do agente como o comando "frear".
## As fontes e as simplificações estão no arquivo .fontes.md.

const OURO := Color("#d8a76a")
const VERMELHO := Color("#ff3b3b")
const AZUL := Color("#4cc9ff")
const VIOLETA := Color("#b388ff")
const AMARELO := Color("#f2c14e")
const VERDE := Color("#45e08a")
const LARANJA := Color("#ff8a3d")
const CLARO := Color("#c9d0e6")
const ESTACAO_ASPIRADOR := 1
const ESTACAO_AMBIENTES := 6
const ACOES: Array[String] = ["Esquerda", "Aspirar", "Direita"]
const LINHAS_TABELA: Array[Dictionary] = [
	{"lugar": "A", "estado": "Sujo", "certa": 1},
	{"lugar": "A", "estado": "Limpo", "certa": 2},
	{"lugar": "B", "estado": "Sujo", "certa": 1},
	{"lugar": "B", "estado": "Limpo", "certa": 0},
]
## A resposta certa está em "certa": 0 é a primeira opção, e 1, a segunda.
const PERGUNTAS: Array[Dictionary] = [
	{"nome": "O que ele vê", "p": "O táxi vê o mundo inteiro?", "op": ["Completamente observável", "Parcialmente observável"], "certa": 1, "dica": "Ele não sabe o que os outros motoristas pensam."},
	{"nome": "Quem mais age", "p": "Ele está sozinho no trânsito?", "op": ["Multiagente", "Agente único"], "certa": 0, "dica": "Há outros carros tomando decisões."},
	{"nome": "O acaso", "p": "O próximo estado é certo?", "op": ["Determinístico", "Estocástico"], "certa": 1, "dica": "Um pneu pode estourar sem aviso."},
	{"nome": "As decisões", "p": "Uma decisão afeta as próximas?", "op": ["Sequencial", "Episódico"], "certa": 0, "dica": "Uma manobra agora muda o que vem depois."},
	{"nome": "O tempo", "p": "O mundo muda enquanto ele pensa?", "op": ["Dinâmico", "Estático"], "certa": 0, "dica": "Os carros continuam andando."},
	{"nome": "As ações", "p": "As ações são passos separados?", "op": ["Discreto", "Contínuo"], "certa": 1, "dica": "O volante gira em qualquer ângulo."},
]


class Jogador:
	extends Node3D
	var formas := {}
	var atual := ""
	var pop := 1.0

	func _init() -> void:
		var percepcao := Node3D.new()
		percepcao.add_child(Kit.esfera(1.5, Kit.luz(MundoAgentes.VERMELHO, 1.9)))
		for i in 8:
			var raio := Kit.caixa(0.14, 1.5, 0.14, Kit.luz(Color("#ffb0a0"), 1.5))
			var a := TAU * i / 8.0
			raio.position = Vector3(cos(a), sin(a), 0) * 2.5
			raio.rotation.z = a - PI / 2.0
			percepcao.add_child(raio)
		formas["percepcao"] = percepcao

		var regra := Node3D.new()
		regra.add_child(Kit.caixa(4.4, 2.8, 0.4, Kit.solido(Color("#29324f"), 0.25, 0.4, 0.3, MundoAgentes.AZUL)))
		var se := Kit.rotulo("SE?", 3.2, Color("#b6e8ff"))
		se.no_depth_test = true
		regra.add_child(se)
		formas["regra"] = regra

		var acao := Node3D.new()
		var ponta := Kit.cilindro(0.0, 1.7, 3.2, Kit.luz(MundoAgentes.VERDE, 1.6), Vector3.ZERO, 16)
		ponta.rotation.x = PI / 2.0
		acao.add_child(ponta)
		acao.add_child(Kit.anel(2.5, 0.12, Kit.luz(Color.WHITE, 1.3), Vector3.ZERO, 48))
		formas["acao"] = acao

		for f in formas.values():
			f.visible = false
			add_child(f)
		add_child(Kit.brilho(9.0, MundoAgentes.VERMELHO, 0.35))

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
		if atual == "percepcao":
			f.rotation.z = t * 0.8
		elif atual == "regra":
			f.rotation.y = sin(t * 1.3) * 0.5
		else:
			f.get_child(1).rotation = Vector3(t * 1.4, t * 0.9, 0)


var _indice := 0
var linha_atual := 0
var selecao := 1
var _aviso := ""
var _placa_tabela: Placa
var _pergunta_atual := 0
var _resposta := 1
var _placas_ambiente: Array[Placa] = []
var _aspirador: Node3D
var _sujeiras: Array[MeshInstance3D] = []
var _aspirador2: Node3D
var _sujeira_volta: MeshInstance3D
var _vespa: Node3D
var _maquinas: Array[Dictionary] = []
var _balanca: Node3D
var _pedal: MeshInstance3D
var _taxi_final: Node3D


func _init(def: Dictionary) -> void:
	add_child(Kit.ambiente(OURO, 0.16, 0.7))
	add_child(Kit.sol(Vector3(-55, 25, 0), 1.3))
	var chao := Kit.chao_em_grade(Vector3(0, -40, 0))
	(chao.material_override as ShaderMaterial).set_shader_parameter("linha", Vector3(0.45, 0.32, 0.17))
	add_child(chao)

	var vias: Array = []
	var alturas: Array[float] = [0, 0, 4, 2, 6, 3, 0, 8, 2, 4, 6, 8, 4, 2, 0]
	for i in 15:
		vias.append({"p": Vector3(-450 + i * 66, alturas[i], 0), "e": i})
	var recuo: Array[float] = [40, 44, 42, 40, 40, 42, 44, 40, 42, 42, 42, 42, 40, 40, 40]
	construir_caminho(def, vias, recuo, OURO, [ESTACAO_ASPIRADOR, ESTACAO_AMBIENTES])
	jogador = Jogador.new()

	_criar_percepcao()
	_criar_aspirador()
	_criar_desempenho()
	_criar_racional()
	_criar_autonomia()
	_criar_peas()
	_criar_ambientes()
	_criar_tabela()
	_criar_agente(8, "Agente 1: reativo simples", 1)
	_criar_agente(9, "Agente 2: baseado em modelo", 2)
	_criar_agente(10, "Agente 3: baseado em objetivos", 3)
	_criar_agente(11, "Agente 4: baseado em utilidade", 4)
	_criar_aprendizagem()
	_criar_representacao()
	_criar_acao()
	_pai = self
	add_child(jogador)


func _carro(cor: Color) -> Node3D:
	var c := Node3D.new()
	c.add_child(Kit.caixa(10, 3, 6, Kit.solido(cor, 0.0, 0.35, 0.45), Vector3(0, 2.6, 0)))
	c.add_child(Kit.caixa(6, 2.4, 5.4, Kit.solido(Color("#1b2a4a"), 0.0, 0.1, 0.8), Vector3(0, 5.2, 0)))
	for x in [-3.2, 3.2]:
		for z in [-3.0, 3.0]:
			var r := Kit.cilindro(1.3, 1.3, 1, Kit.solido(Color("#16181f")), Vector3(x, 1.2, z), 14)
			r.rotation.x = PI / 2.0
			c.add_child(r)
	return c


func _criar_percepcao() -> void:
	_abrir(0)
	var carro := _carro(Color("#7f8faf"))
	carro.position = Vector3(-27, -3, -8)
	_objeto(carro)
	for x in [-37.4, -37.4]:
		_objeto(Kit.esfera(0.85, Kit.luz(VERMELHO, 2.4), Vector3(x + 5.0, 0, -5.2), 12))
		_objeto(Kit.esfera(0.85, Kit.luz(VERMELHO, 2.4), Vector3(x + 5.0, 0, -10.8), 12))
	var lente := Kit.cilindro(3.6, 3.6, 3.0, Kit.solido(Color("#20263a"), 0.0, 0.2, 0.8), Vector3(24, 2, -8), 28)
	lente.rotation.z = PI / 2.0
	_objeto(lente)
	_titulo("Câmera do táxi", 14.0, Vector3(24, 9, -8), AZUL)
	_placa([{"t": "Agente", "tam": 60, "forte": true, "cor": AMARELO}, {"t": "Percebe por sensores e age por atuadores", "tam": 44}], 34.0, Vector3(0, 21, -8), {"altura": 270, "centro": true, "borda": OURO})


func _criar_aspirador() -> void:
	_abrir(ESTACAO_ASPIRADOR)
	for i in 2:
		var x := 13.0 + i * 15.0
		_objeto(Kit.caixa(14, 0.6, 12, Kit.solido(Color("#51607f") if i == 0 else Color("#5f6e8e")), Vector3(x, 0, -8)))
		_titulo("AB"[i], 3.5, Vector3(x, 1.8, -13.5), Color.WHITE)
		var sujeira := Kit.esfera(1.1, Kit.solido(Color("#3a2a1c"), 0.0, 0.9, 0.0), Vector3(x + 2.5, 1.0, -6), 10)
		_objeto(sujeira)
		_sujeiras.append(sujeira)
	_aspirador = _aspirador_novo()
	_objeto(_aspirador)
	_placa_tabela = _placa([""], 32.0, Vector3(-21, 12, -8), {"altura": 480, "borda": OURO})
	_placa([{"t": "Função do agente: o que fazer", "tam": 40, "forte": true}, {"t": "Programa do agente: o código que faz", "tam": 40}], 25.0, Vector3(23, 15, -8), {"altura": 230, "centro": true})
	_atualizar_tabela()


func _aspirador_novo() -> Node3D:
	var n := Node3D.new()
	n.add_child(Kit.cilindro(2.2, 2.4, 1.3, Kit.solido(VIOLETA, 0.25, 0.4, 0.4), Vector3(0, 1.0, 0), 22))
	n.add_child(Kit.esfera(0.45, Kit.luz(AZUL, 2.0), Vector3(0, 1.9, 0), 8))
	return n


func _texto_opcao(i: int) -> String:
	var partes: PackedStringArray = []
	for k in ACOES.size():
		partes.append("[ %s ]" % ACOES[k] if k == i else ACOES[k])
	return "   ".join(partes)


func texto_desafio(indice: int) -> String:
	var fim := _aviso if _aviso != "" else "Escolha com ← e → e confirme com Enter."
	if indice == ESTACAO_ASPIRADOR and linha_atual < LINHAS_TABELA.size():
		var l: Dictionary = LINHAS_TABELA[linha_atual]
		return "Linha %d de 4: no quadrado %s, %s.\n%s\n%s" % [linha_atual + 1, l["lugar"], str(l["estado"]).to_lower(), _texto_opcao(selecao), fim]
	if indice == ESTACAO_AMBIENTES and _pergunta_atual < PERGUNTAS.size():
		var p: Dictionary = PERGUNTAS[_pergunta_atual]
		var a: String = ("[ %s ]" % p["op"][0]) if _resposta == 0 else p["op"][0]
		var b: String = ("[ %s ]" % p["op"][1]) if _resposta == 1 else p["op"][1]
		return "%s\n%s   ou   %s\n%s" % [p["p"], a, b, fim]
	return ""


func _atualizar_tabela() -> void:
	var linhas: Array = [{"t": "Tabela do aspirador", "tam": 54, "forte": true, "cor": AMARELO}]
	for i in LINHAS_TABELA.size():
		var l: Dictionary = LINHAS_TABELA[i]
		var acao: String = ACOES[l["certa"]] if i < linha_atual else ("?" if i == linha_atual else "")
		linhas.append({"t": "%s, %s  →  %s" % [l["lugar"], l["estado"], acao], "tam": 56, "codigo": true, "cor": VERDE if i < linha_atual else Color.WHITE})
	_placa_tabela.escrever(linhas)


## Para o teste automático: a resposta certa do desafio atual.
func resposta_certa() -> int:
	if _indice == ESTACAO_ASPIRADOR:
		return LINHAS_TABELA[linha_atual]["certa"]
	return PERGUNTAS[_pergunta_atual]["certa"]


func selecao_atual() -> int:
	return selecao if _indice == ESTACAO_ASPIRADOR else _resposta


func tecla_desafio(tecla: Key) -> bool:
	if _indice == ESTACAO_ASPIRADOR:
		return _tecla_aspirador(tecla)
	if _indice == ESTACAO_AMBIENTES:
		return _tecla_ambientes(tecla)
	return false


func _tecla_aspirador(tecla: Key) -> bool:
	if linha_atual >= LINHAS_TABELA.size():
		return false
	match tecla:
		KEY_LEFT, KEY_A:
			selecao = posmod(selecao - 1, ACOES.size())
		KEY_RIGHT, KEY_D:
			selecao = posmod(selecao + 1, ACOES.size())
		KEY_ENTER, KEY_KP_ENTER:
			if selecao == LINHAS_TABELA[linha_atual]["certa"]:
				linha_atual += 1
				_aviso = ""
				selecao = 1
				_atualizar_tabela()
				if linha_atual >= LINHAS_TABELA.size():
					return true
				efeito.emit("acerto")
			else:
				_aviso = _por_que_acao_errada(LINHAS_TABELA[linha_atual], selecao)
				efeito.emit("erro")
	return false


func _criar_desempenho() -> void:
	_abrir(2)
	_titulo("Cuidado com o que você pede", 32.0, Vector3(0, 29, -10))
	_objeto(Kit.caixa(22, 0.6, 12, Kit.solido(Color("#51607f")), Vector3(-26, 0, -8)))
	_aspirador2 = _aspirador_novo()
	_objeto(_aspirador2)
	_sujeira_volta = _objeto(Kit.esfera(1.1, Kit.solido(Color("#3a2a1c"), 0.0, 0.9, 0.0), Vector3(-26, 1, -7), 10)) as MeshInstance3D
	_placa([{"t": "Prêmio: sujeira aspirada", "tam": 44, "forte": true, "cor": LARANJA}, {"t": "Ele suja o chão para aspirar de novo.", "tam": 38}], 25.0, Vector3(-26, 12, -8), {"altura": 280, "centro": true, "borda": LARANJA})
	_objeto(Kit.caixa(6, 3.2, 4, Kit.solido(AZUL, 0.25), Vector3(26, 1.8, -8)))
	var vermelho := Kit.caixa(6, 3.2, 4, Kit.solido(VERMELHO, 0.25), Vector3(36, 3.4, -8))
	vermelho.rotation.z = PI
	_objeto(vermelho)
	_objeto(Kit.caixa(12, 0.3, 3, Kit.solido(CLARO), Vector3(28, 9.5, -8)))
	_placa([{"t": "Hoje: burlar a especificação", "tam": 44, "forte": true, "cor": VERDE}, {"t": "O braço virou o bloco em vez de empilhá-lo, e ganhou pontos pela altura.", "tam": 36}], 25.0, Vector3(26, 17, -8), {"altura": 300, "centro": true, "borda": VERDE})


func _criar_racional() -> void:
	_abrir(3)
	_titulo("Racional não é perfeito", 29.0, Vector3(0, 29, -10))
	var fatores: Array[Array] = [
		["A medida de desempenho", Vector3(-31, 19, -8)], ["O que ele já sabe", Vector3(-10, 19, -8)],
		["As ações possíveis", Vector3(11, 19, -8)], ["Tudo o que já percebeu", Vector3(32, 19, -8)],
	]
	for f in fatores:
		_placa([{"t": f[0], "tam": 58, "forte": true}], 19.0, f[1], {"altura": 300, "centro": true, "borda": AMARELO})
	_objeto(Kit.caixa(70, 0.4, 13, Kit.solido(Color("#2a2d38")), Vector3(0, -1.5, -8)))
	for i in 7:
		_objeto(Kit.caixa(5, 0.1, 0.5, Kit.solido(Color("#e8e0c8")), Vector3(-30 + i * 10, -1.25, -8)))
	_objeto(Kit.capsula(1.2, 2.4, Kit.solido(ROSA_PESSOA, 0.15), Vector3(-30, 1.5, -3)))
	_placa([{"t": "Olhar para os lados também é uma ação", "tam": 46, "forte": true, "cor": VERDE}], 25.0, Vector3(26, 7, -8), {"altura": 240, "centro": true})


const ROSA_PESSOA := Color("#ff6fa8")


func _criar_autonomia() -> void:
	_abrir(4)
	_titulo("Aprender para ter autonomia", 34.0, Vector3(0, 29, -10))
	_vespa = Node3D.new()
	var corpo := Kit.esfera(1.0, Kit.solido(Color("#27211a"), 0.15, 0.4, 0.4, AMARELO), Vector3.ZERO, 14)
	corpo.scale = Vector3(1, 0.7, 2.1)
	_vespa.add_child(corpo)
	var asa := Kit.solido(Color(0.8, 0.9, 1.0, 0.45), 0.1, 0.2, 0.1)
	asa.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for lado in [-1.0, 1.0]:
		_vespa.add_child(Kit.caixa(3.2, 0.06, 1.3, asa, Vector3(lado * 1.9, 0.6, 0.2)))
	_objeto(_vespa)
	_objeto(Kit.anel(8.0, 0.1, Kit.luz(AMARELO, 0.9), Vector3(-26, 9, -8), 64))
	_placa([{"t": "A história da vespa é contestada", "tam": 46, "forte": true, "cor": LARANJA}, {"t": "Revisão de 2013: a repetição sem fim não é o padrão.", "tam": 38}], 26.0, Vector3(21, 18, -8), {"altura": 300, "centro": true, "borda": LARANJA})
	_placa([{"t": "O princípio continua: um agente autônomo aprende com a própria experiência.", "tam": 40}], 26.0, Vector3(21, 6, -8), {"altura": 270, "centro": true, "borda": VERDE})


func _criar_peas() -> void:
	_abrir(5)
	var taxi := _carro(AMARELO)
	taxi.position = Vector3(0, 1, -12)
	taxi.scale = Vector3.ONE * 1.5
	_objeto(taxi)
	var dados: Array[Array] = [
		["Desempenho", "Segura, rápida e dentro da lei", Vector3(-31, 21, -8), VERDE],
		["Ambiente", "Ruas, pedestres e outros carros", Vector3(-31, 7, -8), AZUL],
		["Atuadores", "Volante, acelerador e freio", Vector3(31, 21, -8), LARANJA],
		["Sensores", "Câmeras, GPS e velocímetro", Vector3(31, 7, -8), VIOLETA],
	]
	for d in dados:
		_placa([{"t": d[0], "tam": 52, "forte": true, "cor": d[3]}, {"t": d[1], "tam": 38}], 25.0, d[2], {"altura": 280, "centro": true, "borda": d[3]})
	_placa([{"t": "Hoje: corridas sem motorista já existem", "tam": 40, "forte": true, "cor": VERDE}], 25.0, Vector3(0, 21, -8), {"altura": 170, "centro": true, "borda": VERDE})


func _criar_ambientes() -> void:
	_abrir(ESTACAO_AMBIENTES)
	for i in PERGUNTAS.size():
		var col := i % 3
		var lin := int(i / 3.0)
		_placas_ambiente.append(_placa([{"t": PERGUNTAS[i]["nome"], "tam": 62, "forte": true}, {"t": "?", "tam": 64}], 24.0, Vector3(-27 + col * 27, 19 - lin * 11, -9), {"altura": 290, "centro": true}))


## Por que a ação escolhida na tabela do aspirador está errada.
func _por_que_acao_errada(linha: Dictionary, escolhida: int) -> String:
	var lugar: String = linha["lugar"]
	if linha["estado"] == "Sujo":
		return Idioma.t("Ainda não. O quadrado %s está sujo: se ele sair agora, a sujeira fica para trás. Primeiro, aspirar.") % lugar
	if ACOES[escolhida] == "Aspirar":
		return Idioma.t("Ainda não. O quadrado %s já está limpo: aspirar de novo não muda nada. Ele precisa ir para o outro quadrado.") % lugar
	if lugar == "A":
		return Idioma.t("Ainda não. O A é o quadrado da esquerda: à esquerda dele há só parede. O B fica à direita.")
	return Idioma.t("Ainda não. O B é o quadrado da direita: à direita dele há só parede. O A fica à esquerda.")


func _tecla_ambientes(tecla: Key) -> bool:
	if _pergunta_atual >= PERGUNTAS.size():
		return false
	match tecla:
		KEY_LEFT, KEY_A:
			_resposta = 0
		KEY_RIGHT, KEY_D:
			_resposta = 1
		KEY_ENTER, KEY_KP_ENTER:
			var p: Dictionary = PERGUNTAS[_pergunta_atual]
			if _resposta == p["certa"]:
				_placas_ambiente[_pergunta_atual].escrever([{"t": p["nome"], "tam": 62, "forte": true}, {"t": p["op"][_resposta], "tam": 58, "cor": VERDE}])
				_pergunta_atual += 1
				_aviso = ""
				_resposta = 0
				if _pergunta_atual >= PERGUNTAS.size():
					return true
				efeito.emit("acerto")
			else:
				_aviso = "Ainda não. %s" % p["dica"]
				efeito.emit("erro")
	return false


func _criar_tabela() -> void:
	_abrir(7)
	_titulo("A tabela que não cabe no universo", 40.0, Vector3(9, 29, -10))
	_objeto(Kit.caixa(16, 260, 10, Kit.solido(Color("#e9dfc8"), 0.0, 0.9, 0.0), Vector3(-35, 120, -12)))
	for i in 60:
		_objeto(Kit.caixa(16.2, 0.12, 10.2, Kit.solido(Color("#8b836e")), Vector3(-35, -8 + i * 2.0, -12)))
	_placa([{"t": "Xadrez: pelo menos 10^150 linhas", "tam": 46, "forte": true, "cor": LARANJA}, {"t": "Átomos no universo observável: cerca de 10^80", "tam": 40}], 28.0, Vector3(8, 18, -8), {"altura": 300, "centro": true, "borda": LARANJA})
	_placa([{"t": "O desafio: um programa pequeno no lugar da tabela", "tam": 44, "forte": true, "cor": VERDE}], 26.0, Vector3(23, 6, -8), {"altura": 240, "centro": true, "borda": VERDE})


## A mesma máquina em cada estação, ganhando peças. Assim dá para ver o que cada tipo de agente acrescenta.
func _criar_agente(indice: int, titulo: String, nivel: int) -> void:
	_abrir(indice)
	_titulo(titulo, 36.0, Vector3(0, 30, -10))
	var caixas: Array[Array] = [
		["Sensores", Vector3(-30, 7, -8), 1, AZUL], ["Regras: se, então", Vector3(0, 7, -8), 1, AMARELO], ["Atuadores", Vector3(30, 7, -8), 1, VERDE],
		["Estado interno", Vector3(-11, 20, -8), 2, VIOLETA], ["Modelo do mundo", Vector3(11, 20, -8), 2, VIOLETA],
		["Objetivos", Vector3(31, 20, -8), 3, LARANJA], ["Utilidade", Vector3(-31, 20, -8), 4, Color("#ff6fa8")],
	]
	for c in caixas:
		if c[2] > nivel:
			continue
		var nova: bool = c[2] == nivel
		_placa([{"t": c[0], "tam": 56, "forte": true, "cor": c[3] if nova else Color.WHITE}], 19.0, c[1], {"altura": 260, "centro": true, "borda": c[3] if nova else Color(1, 1, 1, 0.25)})
	_objeto(Kit.segmentos(PackedVector3Array([Vector3(-20, 7, -9), Vector3(-10, 7, -9), Vector3(10, 7, -9), Vector3(20, 7, -9)]), OURO, 0.8))
	match nivel:
		1:
			_placa([{"t": "se carro-da-frente-freando", "tam": 40, "codigo": true}, {"t": "então começar-a-frear", "tam": 40, "codigo": true, "cor": VERDE}], 25.0, Vector3(0, 20, -8), {"altura": 220})
		2:
			var caminhao := Kit.caixa(11, 8, 6, Kit.solido(Color("#6d7690")), Vector3(-17, -1.5, -10))
			_objeto(caminhao)
			_titulo("O que há atrás?", 13.0, Vector3(-33, -1, -8), LARANJA)
		3:
			_titulo("Para onde ir?", 14.0, Vector3(-31, 23, -8), LARANJA)
			var seta_a := Kit.caixa(7, 0.5, 1.2, Kit.solido(LARANJA, 0.5), Vector3(-36, 19, -8))
			var seta_b := Kit.caixa(7, 0.5, 1.2, Kit.solido(LARANJA, 0.5), Vector3(-26, 19, -8))
			_objeto(seta_a)
			_objeto(seta_b)
			_objeto(Kit.caixa(0.5, 7, 0.5, Kit.solido(CLARO), Vector3(-31, 15.5, -8)))
		4:
			_balanca = Node3D.new()
			_balanca.position = Vector3(23, -1, -6)
			var travessa := Kit.caixa(14, 0.4, 0.8, Kit.solido(CLARO))
			_balanca.add_child(travessa)
			_balanca.add_child(Kit.caixa(4, 0.6, 4, Kit.solido(VERDE, 0.3), Vector3(-6.2, -0.7, 0)))
			_balanca.add_child(Kit.caixa(4, 0.6, 4, Kit.solido(LARANJA, 0.3), Vector3(6.2, -0.7, 0)))
			_objeto(_balanca)
			_titulo("Segurança ou velocidade?", 19.0, Vector3(23, 2.5, -6), Color("#ffb0d0"))


func _criar_aprendizagem() -> void:
	_abrir(12)
	_titulo("Qualquer um deles pode aprender", 38.0, Vector3(0, 29, -10))
	var dados: Array[Array] = [
		["Elemento de desempenho", "escolhe as ações", Vector3(-22, 20, -8), AZUL],
		["Crítico", "avalia o resultado", Vector3(22, 20, -8), LARANJA],
		["Elemento de aprendizado", "muda o agente", Vector3(-22, 7, -8), VERDE],
		["Gerador de problemas", "propõe experiências", Vector3(22, 7, -8), VIOLETA],
	]
	for d in dados:
		_placa([{"t": d[0], "tam": 46, "forte": true, "cor": d[3]}, {"t": d[1], "tam": 38}], 26.0, d[2], {"altura": 260, "centro": true, "borda": d[3]})
	_objeto(Kit.anel(8.5, 0.12, Kit.luz(OURO, 1.0), Vector3(0, 13, -10), 64))
	_titulo("Lembra da rede neural?", 14.0, Vector3(0, 13, -9), Color("#ffd2da"))


func _criar_representacao() -> void:
	_abrir(13)
	_titulo("Três formas de guardar o mundo", 38.0, Vector3(0, 29, -10))
	_objeto(Kit.caixa(9, 9, 9, Kit.solido(Color("#15171f"), 0.0, 0.4, 0.4), Vector3(-29, 9, -10)))
	_titulo("Atômica", 11.0, Vector3(-29, 19, -8), AZUL)
	_titulo("Caixa fechada", 11.0, Vector3(-29, 2.5, -6), CLARO)
	var atributos: Array[String] = ["Posição", "Gasolina", "Óleo", "Rádio"]
	for i in atributos.size():
		_objeto(Kit.caixa(16, 2.6, 2, Kit.solido(VERDE, 0.35), Vector3(0, 14 - i * 3.5, -10)))
		var r := _titulo(atributos[i], atributos[i].length() * 1.1, Vector3(0, 14 - i * 3.5, -8.5), Color("#0d2a1a"))
		r.outline_size = 0
		r.no_depth_test = true
	_titulo("Fatorada", 11.0, Vector3(0, 19, -8), VERDE)
	_objeto(Kit.esfera(2.8, Kit.solido(CLARO, 0.1), Vector3(22, 13, -10), 16))
	_objeto(Kit.esfera(2.8, Kit.solido(LARANJA, 0.2), Vector3(36, 5, -10), 16))
	_objeto(Kit.segmentos(PackedVector3Array([Vector3(22, 13, -9), Vector3(36, 5, -9)]), Color.WHITE, 0.9))
	_titulo("Vaca", 5.0, Vector3(21, 8.8, -8), Color.WHITE)
	_titulo("Caminhão", 10.0, Vector3(36, 0.8, -8), Color.WHITE)
	_titulo("bloqueia", 7.0, Vector3(31, 11.5, -8), Color.WHITE)
	_titulo("Estruturada", 15.0, Vector3(29, 19, -8), VIOLETA)


func _criar_acao() -> void:
	_abrir(14)
	_taxi_final = _carro(AMARELO)
	_taxi_final.position = Vector3(-28, -3, -10)
	_objeto(_taxi_final)
	_pedal = _objeto(Kit.caixa(5, 1.2, 7, Kit.solido(VERDE, 1.3), Vector3(28, 0, -8))) as MeshInstance3D
	_titulo("Frear", 8.0, Vector3(28, 5, -8), VERDE)
	_placa([{"t": "Perceber, decidir, agir. O mundo muda, e o ciclo recomeça.", "tam": 40}], 25.0, Vector3(-28, 8, -8), {"altura": 230, "centro": true, "borda": OURO})
	_objeto(Kit.anel(5.0, 0.3, Kit.solido(OURO, 1.2, 0.35, 0.5), Vector3(36, 12, -10)))
	_titulo("Próximo: portal 3", 12.0, Vector3(36, 19, -10), OURO)


func atualizar(_dt: float, t: float, jornada: Node) -> void:
	_indice = jornada.indice
	mostrar_cenas(jornada)

	# O aspirador faz o que a tabela manda, indo e voltando entre A e B.
	var fase := fposmod(t * 0.22, 1.0)
	_aspirador.position = Vector3(13.0 + 15.0 * smoothstep(0.0, 1.0, 1.0 - absf(fase * 2.0 - 1.0)), 0, -8)
	_sujeiras[0].visible = fase > 0.92 or fase < 0.05
	_sujeiras[1].visible = fase < 0.45
	var u := fposmod(t * 0.35, 1.0)
	_aspirador2.position = Vector3(-26 + sin(t * 1.2) * 8.0, 0, -8)
	_sujeira_volta.visible = u < 0.5
	_vespa.position = Vector3(-26 + cos(t * 1.1) * 8.0, 9 + sin(t * 1.1) * 8.0, -8)
	_vespa.rotation.z = t * 1.1
	if _balanca != null:
		_balanca.rotation.z = sin(t * 1.4) * 0.14
	_pedal.position.y = -0.3 + maxf(0.0, sin(t * 3.0)) * 0.7

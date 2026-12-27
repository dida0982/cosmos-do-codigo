extends Node
## Liga tudo: teclado, som, progresso e os três níveis do jogo: Cosmos, superfície do planeta e tema.

## Para adicionar um planeta: crie conteudo/planetas/<nome>.json com a lista de temas e registre aqui.
const PLANETAS_JOGAVEIS := {
	14: "res://conteudo/planetas/ia.json",
	15: "res://conteudo/planetas/livro-ia.json",
	16: "res://conteudo/planetas/livro-ia-4.json",
}
## Para adicionar um tema: crie a jornada e o mundo, registre aqui e aponte para ela no JSON do planeta.
const MUNDOS := {
	"ia-chatbot": preload("res://planetas/ia/mundo_chatbot.gd"),
	"ia-rede-neural": preload("res://planetas/ia/mundo_rede_neural.gd"),
	"ia-rag": preload("res://planetas/ia/mundo_rag.gd"),
	"livro-ia-01-introducao": preload("res://planetas/livro/mundo_introducao.gd"),
	"livro-ia-02-agentes": preload("res://planetas/livro/mundo_agentes.gd"),
	"livro-ia-03-busca": preload("res://planetas/livro/mundo_busca.gd"),
	"livro-ia-04-alem-da-busca": preload("res://planetas/livro/mundo_alem_da_busca.gd"),
	"livro-ia-05-busca-competitiva": preload("res://planetas/livro/mundo_busca_competitiva.gd"),
	"livro-ia-06-restricoes": preload("res://planetas/livro/mundo_restricoes.gd"),
	"livro-ia-07-agentes-logicos": preload("res://planetas/livro/mundo_agentes_logicos.gd"),
	"livro-ia-08-primeira-ordem": preload("res://planetas/livro/mundo_primeira_ordem.gd"),
	"livro-ia-09-inferencia": preload("res://planetas/livro/mundo_inferencia.gd"),
	"livro-ia-10-planejamento": preload("res://planetas/livro/mundo_planejamento.gd"),
	"livro-ia-11-mundo-real": preload("res://planetas/livro/mundo_mundo_real.gd"),
	"livro-ia-12-conhecimento": preload("res://planetas/livro/mundo_conhecimento.gd"),
	"livro-ia-13-incerteza": preload("res://planetas/livro/mundo_incerteza.gd"),
	"livro-ia-14-redes": preload("res://planetas/livro/mundo_redes.gd"),
	"livro-ia-15-tempo": preload("res://planetas/livro/mundo_tempo.gd"),
	"livro-ia-16-decisoes": preload("res://planetas/livro/mundo_decisoes.gd"),
	"livro-ia-17-sequencial": preload("res://planetas/livro/mundo_sequencial.gd"),
	"livro-ia-18-exemplos": preload("res://planetas/livro/mundo_exemplos.gd"),
	"livro-ia-19-conhecimento": preload("res://planetas/livro/mundo_conhecimento_previo.gd"),
	"livro4-01-introducao": preload("res://planetas/livro4/mundo4_introducao.gd"),
	"livro4-02-agentes": preload("res://planetas/livro4/mundo4_agentes.gd"),
}
const VOLUME_MUSICA_DB := -3.0

## O teste automático usa outro arquivo, para não mexer no progresso de quem joga.
var arquivo_progresso := "user://progresso.json"
var arquivo_opcoes := "user://opcoes.json"
var menu := MenuOpcoes.new()
var assistente := Assistente.new()
var planetas: Array = []
var construidos := {}
var jornadas := {}
var temas_feitos: Array = []
var estado := "abertura" ## abertura, cosmos, superficie, jornada ou transicao
var cosmos: Cosmos
var superficie: Superficie
var jornada: Jornada
var cena_atual: Node
var id_planeta_atual := -1
var tema_atual: Dictionary = {}
var som_ligado := true
var hud := Hud.new()
var narrador := AudioStreamPlayer.new()
var musica := AudioStreamPlayer.new()
var musica_tocando := false
## As músicas se revezam: cada faixa toca duas vezes e passa a vez à próxima. Dentro dos portais, nada toca.
const MUSICAS := {
	"espaco": ["res://conteudo/musica/espaco.ogg", "res://conteudo/musica/espaco2.ogg", "res://conteudo/musica/espaco3.ogg", "res://conteudo/musica/espaco4.ogg"],
	"superficie": ["res://conteudo/musica/superficie1.ogg", "res://conteudo/musica/superficie2.ogg"],
}
const SUPERFICIE_MAIS_BAIXA_DB := -4.0
var lista_musica := ""
var faixa_indice := 0
var faixa_repeticoes := 0
## Onde cada lista parou, para voltar do mesmo ponto: {lista: {indice, pos}}.
var memoria_musica := {}
var tween_musica: Tween
var efeitos := AudioStreamPlayer.new()
var quiz_tentados: Array = []
## "quiz" ou "revisao": a pergunta da vez na última estação.
var quiz_etapa := "quiz"
## A pergunta da estação espera a voz terminar, para não disputar a atenção com a explicação.
var pergunta_adiada := Callable()
## O teste automático desliga essa espera para não ficar ouvindo cada narração.
var perguntas_esperam_voz := true
## A estação mudou com o som desligado: a narração dela ainda não foi ouvida.
var narracao_pendente := false


## Os níveis fora da tela não pertencem à árvore, então precisam ser liberados à mão ao fechar o jogo.
func _exit_tree() -> void:
	for nivel in [cosmos, superficie, jornada]:
		if is_instance_valid(nivel) and not nivel.is_inside_tree():
			nivel.free()


func ler_json(caminho: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(caminho))


func _ready() -> void:
	Idioma.definir("pt")
	planetas = ler_json("res://conteudo/planetas.json")
	for id in PLANETAS_JOGAVEIS:
		construidos[id] = ler_json(PLANETAS_JOGAVEIS[id])
	carregar_progresso()

	add_child(hud)
	add_child(menu)
	add_child(assistente)
	assistente.contexto = _contexto_assistente
	assistente.mudou_aberto.connect(_ao_abrir_assistente)
	menu.abrir_pedido.connect(abrir_menu)
	menu.fechar_pedido.connect(fechar_menu)
	menu.mudou.connect(_ao_mudar_opcoes)
	menu.idioma_pedido.connect(mudar_idioma)
	hud.opcao_escolhida.connect(_ao_escolher_opcao)
	add_child(narrador)
	narrador.finished.connect(_proxima_fala)
	add_child(musica)
	add_child(efeitos)
	musica.volume_db = -60.0
	musica.finished.connect(_ao_terminar_faixa)
	carregar_opcoes()
	_carregar_jornadas()

	cosmos = Cosmos.new(planetas, construidos)
	cosmos.aplicar_progresso(planetas_concluidos())
	cosmos.posicionar_perto(14)
	mostrar_cena(cosmos, cosmos.camera)
	hud.mostrar("abertura")
	_tratar_argumentos()


func _tratar_argumentos() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var partes := a.trim_prefix("--").split("=", true, 1)
		args[partes[0]] = partes[1] if partes.size() > 1 else ""
	if args.has("teste"):
		arquivo_progresso = "user://progresso_teste.json"
		arquivo_opcoes = "user://opcoes_teste.json"
		assistente.pode_ligar = false
		temas_feitos = []
		menu.carregar(true, 1.0)
		Idioma.definir("pt")
		_carregar_jornadas()
		menu._atualizar()
		cosmos.aplicar_progresso(planetas_concluidos())
	if args.has("jornada"):
		for id in construidos:
			for tema in construidos[id]["temas"]:
				if tema["jornada"] == args["jornada"]:
					pousar(cosmos.planeta_por_id(id))
					entrar_no_tema(tema, int(args.get("estacao", "0")))
	elif args.has("pousar"):
		pousar(cosmos.planeta_por_id(int(args["pousar"])))
	if args.has("teste"):
		var teste: Node = load("res://testes/teste_jogo.gd").new()
		teste.configurar(self, args["teste"], args.has("so-estacoes"))
		add_child(teste)


## As jornadas no idioma atual (as que ainda não foram traduzidas ficam em português).
func _carregar_jornadas() -> void:
	jornadas.clear()
	for id in construidos:
		for tema in construidos[id]["temas"]:
			if tema["jornada"] != null:
				jornadas[tema["jornada"]] = ler_json(Idioma.caminho_jornada(tema["jornada"]))


## Troca o idioma. Dentro de um tema, ele é aberto de novo na mesma estação, já traduzido.
func mudar_idioma(codigo: String) -> void:
	Idioma.definir(codigo)
	_carregar_jornadas()
	menu._atualizar()
	salvar_opcoes()
	if estado == "jornada" and jornada != null:
		var tema := tema_atual
		var indice: int = jornada.indice
		voltar_do_tema(false)
		entrar_no_tema(tema, indice)
		narrador.stream_paused = true
	elif estado == "superficie":
		_montar_lista()

## R: o exercício da estação atual volta ao começo. O tema é aberto de novo na mesma estação,
## e só o desafio desta estação deixa de contar como feito.
func recomecar_exercicio() -> void:
	if jornada == null or not jornada.mundo.estacoes[jornada.indice].has("desafio"):
		hud.avisar(Idioma.t("Esta estação não tem exercício para recomeçar."))
		return
	var tema := tema_atual
	var indice: int = jornada.indice
	var feitos: Dictionary = jornada.desafios_feitos.duplicate()
	var quiz: bool = jornada.quiz_pendente
	feitos.erase(indice)
	voltar_do_tema(false)
	entrar_no_tema(tema, indice)
	jornada.desafios_feitos = feitos
	jornada.quiz_pendente = quiz
	narrador.stream_paused = true
	hud.avisar(Idioma.t("Exercício recomeçado. Espaço ouve a explicação de novo."))


func carregar_progresso() -> void:
	if not FileAccess.file_exists(arquivo_progresso):
		return
	var salvo = ler_json(arquivo_progresso)
	if salvo is Dictionary and salvo.has("temas"):
		temas_feitos = salvo["temas"]


func carregar_opcoes() -> void:
	if not FileAccess.file_exists(arquivo_opcoes):
		return
	var salvo = ler_json(arquivo_opcoes)
	if salvo is Dictionary and salvo.has("musica_volume"):
		menu.carregar(salvo.get("musica_ligada", true), float(salvo["musica_volume"]))
	if salvo is Dictionary and salvo.has("idioma"):
		Idioma.definir(str(salvo["idioma"]))
		menu._atualizar()


func salvar_opcoes() -> void:
	var f := FileAccess.open(arquivo_opcoes, FileAccess.WRITE)
	f.store_string(JSON.stringify({"versao": 1, "musica_ligada": menu.ligada, "musica_volume": menu.volume, "idioma": Idioma.atual}))


## F5 fecha e abre o jogo de novo, e assim ele carrega o que mudou nos arquivos.
func reiniciar_jogo() -> void:
	salvar_opcoes()
	# Sem os argumentos, o Godot não saberia qual projeto abrir.
	var argumentos := OS.get_cmdline_args()
	var do_jogo := OS.get_cmdline_user_args()
	if not do_jogo.is_empty():
		argumentos.append("--")
		argumentos.append_array(do_jogo)
	OS.set_restart_on_exit(true, argumentos)
	get_tree().quit()


## O que o assistente precisa saber de onde o jogador está.
func _contexto_assistente() -> Dictionary:
	if estado == "jornada" and jornada != null:
		return {"jornada": tema_atual["jornada"], "estacao": jornada.indice}
	if superficie != null and estado == "superficie":
		return {"lugar": Idioma.t("na superfície do planeta %s") % Idioma.t(superficie.planeta["nome"])}
	return {"lugar": Idioma.t("pilotando a nave no espaço")}


func _ao_abrir_assistente(aberto: bool) -> void:
	if aberto:
		narrador.stream_paused = true
	elif not menu.aberto:
		narrador.stream_paused = not som_ligado


func abrir_menu() -> void:
	if estado == "transicao" or menu.aberto or assistente.aberto:
		return
	narrador.stream_paused = true
	menu.mostrar(true, som_ligado)


func fechar_menu() -> void:
	menu.mostrar(false, som_ligado)
	narrador.stream_paused = not som_ligado
	salvar_opcoes()


func _ao_mudar_opcoes(_ligada: bool, _volume: float) -> void:
	# Volume novo vale na hora, para ouvir a diferença enquanto arrasta.
	if musica_tocando and menu.ligada and menu.volume > 0.0:
		if tween_musica != null:
			tween_musica.kill()
		musica.volume_db = _volume_musica_db()


func _volume_musica_db() -> float:
	var extra := SUPERFICIE_MAIS_BAIXA_DB if lista_musica == "superficie" else 0.0
	return VOLUME_MUSICA_DB + extra + linear_to_db(maxf(menu.volume, 0.001))


func salvar_progresso() -> void:
	var f := FileAccess.open(arquivo_progresso, FileAccess.WRITE)
	f.store_string(JSON.stringify({"versao": 1, "temas": temas_feitos}))


func tema_feito(id_planeta: int, id_tema: String) -> bool:
	return temas_feitos.has("%d:%s" % [id_planeta, id_tema])


## Um planeta está concluído quando todos os temas já construídos nele foram concluídos.
## Com "exige_todos" no JSON, os temas ainda não construídos também contam.
func planetas_concluidos() -> Array:
	var lista := []
	for id in construidos:
		var todos := true
		var prontos := 0
		for tema in construidos[id]["temas"]:
			if tema["jornada"] != null:
				prontos += 1
				if not tema_feito(id, tema["id"]):
					todos = false
			elif construidos[id].get("exige_todos", false):
				todos = false
		if todos and prontos > 0:
			lista.append(id)
	return lista


func mostrar_cena(cena: Node, camera: Camera3D) -> void:
	if cena_atual != null:
		remove_child(cena_atual)
	cena_atual = cena
	add_child(cena)
	move_child(cena, 0)
	camera.make_current()


func pousar(info: Dictionary) -> void:
	id_planeta_atual = info["id"]
	var id: int = info["id"]
	superficie = Superficie.new(info, construidos[id], func(id_tema: String) -> bool: return tema_feito(id, id_tema))
	mostrar_cena(superficie, superficie.camera)
	hud.mostrar("superficie")
	_montar_lista()
	estado = "superficie"


func _montar_lista() -> void:
	var id := id_planeta_atual
	hud.montar_lista(superficie.planeta["nome"], superficie.temas, superficie.i_alvo, func(id_tema: String) -> bool: return tema_feito(id, id_tema))


func entrar_no_tema(tema: Dictionary, indice := 0) -> void:
	var def: Dictionary = jornadas[tema["jornada"]]
	tema_atual = tema
	hud.montar_trilha(def["estacoes"].size())
	jornada = Jornada.new(def, MUNDOS[tema["jornada"]])
	jornada.estacao_mudou.connect(_ao_mudar_estacao)
	jornada.pediu_saida.connect(func(): transicao(superficie.planeta["cor"], voltar_do_tema.bind(true)))
	jornada.desafio_mudou.connect(func(texto: String): hud.mostrar_dica(texto))
	jornada.desafio_resolvido.connect(_ao_resolver_desafio)
	jornada.efeito_pedido.connect(tocar_efeito)
	jornada.quiz_pendente = def.has("quiz")
	quiz_tentados = []
	quiz_etapa = "quiz"
	mostrar_cena(jornada, jornada.camera)
	hud.mostrar("jornada")
	estado = "jornada"
	jornada.ir_para(indice)


func _ao_mudar_estacao(indice: int) -> void:
	var def: Dictionary = jornada.definicao
	hud.mostrar_estacao(indice, def["estacoes"][indice])
	falar(def, indice)
	pergunta_adiada = Callable()
	if jornada.quiz_pendente and indice == def["estacoes"].size() - 1:
		pergunta_adiada = func():
			hud.mostrar_quiz(def[quiz_etapa], "", Color.WHITE, quiz_tentados)
			falar_falas(["%s__pergunta" % quiz_etapa])
	elif jornada.previsao_pendente():
		var previsao: Dictionary = def["estacoes"][indice]["previsao"]
		var id_estacao: String = def["estacoes"][indice]["id"]
		pergunta_adiada = func():
			hud.mostrar_previsao(previsao)
			falar_falas([id_estacao + "__pergunta"])


func _ao_resolver_desafio(texto: String) -> void:
	tocar_efeito("acerto")
	if jornada.definicao["estacoes"][jornada.indice].has("previsao") and not jornada.previsoes_feitas.has(jornada.indice):
		var previsao: Dictionary = jornada.definicao["estacoes"][jornada.indice]["previsao"]
		var id_estacao: String = jornada.definicao["estacoes"][jornada.indice]["id"]
		pergunta_adiada = func():
			hud.mostrar_previsao(previsao)
			falar_falas([id_estacao + "__pergunta"])
		return
	hud.mostrar_dica(texto, Color("#9ff5c4"))


func tocar_efeito(nome: String) -> void:
	if not som_ligado:
		return
	efeitos.stream = load("res://conteudo/efeitos/%s.wav" % nome)
	efeitos.play()


func _responder_quiz(opcao: int) -> void:
	var quiz: Dictionary = jornada.definicao[quiz_etapa]
	if opcao >= quiz["opcoes"].size():
		return
	if opcao == int(quiz["correta"]):
		tocar_efeito("acerto")
		# A revisão é uma segunda pergunta, sobre um portal anterior.
		if quiz_etapa == "quiz" and jornada.definicao.has("revisao"):
			quiz_etapa = "revisao"
			quiz_tentados = []
			hud.mostrar_quiz(jornada.definicao["revisao"], quiz["acerto"], Color("#9ff5c4"), quiz_tentados)
			falar_falas(["quiz__acerto", "revisao__pergunta"])
			return
		jornada.quiz_pendente = false
		hud.mostrar_retorno(quiz["acerto"])
		falar_falas(["%s__acerto" % quiz_etapa])
	else:
		if not quiz_tentados.has(opcao):
			quiz_tentados.append(opcao)
		tocar_efeito("erro")
		hud.mostrar_quiz(quiz, explicar_erro(quiz, opcao), Color("#ffb38a"), quiz_tentados)


## Por que a opção escolhida está errada. Sem explicação própria, usa a dica geral da pergunta.
func explicar_erro(quiz: Dictionary, opcao: int) -> String:
	var por_que: Array = quiz.get("por_que", [])
	if opcao < por_que.size() and str(por_que[opcao]) != "":
		return Idioma.t("Ainda não.") + " " + str(por_que[opcao]) + " " + Idioma.t("Tente outra opção.")
	return quiz["erro"]


func falar(def: Dictionary, indice: int) -> void:
	narrador.stop()
	narrador.stream_paused = false
	falas_na_fila.clear()
	narracao_pendente = not som_ligado
	if not som_ligado:
		return
	narrador.stream = load(Idioma.caminho_audio(def["id"], def["estacoes"][indice]["id"]))
	narrador.play()


## A voz lê as perguntas e, quando a pessoa acerta, a resposta (pedido do Guilherme, 06/11/2026).
## Toca as falas em sequência, no lugar da narração. Falas sem gravação são puladas.
var falas_na_fila: Array[String] = []


func falar_falas(nomes: Array) -> void:
	falas_na_fila.clear()
	if not som_ligado or jornada == null:
		return
	for n in nomes:
		var caminho := Idioma.caminho_audio(jornada.definicao["id"], n)
		if ResourceLoader.exists(caminho):
			falas_na_fila.append(caminho)
	_proxima_fala()


func _proxima_fala() -> void:
	if falas_na_fila.is_empty():
		return
	narrador.stop()
	narrador.stream_paused = false
	narrador.stream = load(falas_na_fila.pop_front())
	narrador.play()


## Desligar pausa a narração. Ligar continua de onde parou ou toca a da estação atual, se ela ficou para trás.
func alternar_som() -> void:
	som_ligado = not som_ligado
	if not som_ligado:
		narrador.stream_paused = true
	elif narracao_pendente and jornada != null:
		falar(jornada.definicao, jornada.indice)
	else:
		narrador.stream_paused = false


func _responder_previsao(opcao: int) -> void:
	var previsao: Dictionary = jornada.definicao["estacoes"][jornada.indice]["previsao"]
	if opcao >= previsao["opcoes"].size():
		return
	var id_estacao: String = jornada.definicao["estacoes"][jornada.indice]["id"]
	jornada.responder_previsao(opcao)
	hud.mostrar_retorno(Idioma.t("%s Segure → para continuar.") % previsao["comentario"])
	falar_falas([id_estacao + "__comentario"])


func _ao_escolher_opcao(indice: int) -> void:
	# Uma pergunta que ainda não apareceu não pode ser respondida às cegas.
	if pergunta_adiada.is_valid():
		return
	if estado == "jornada" and jornada.previsao_pendente():
		_responder_previsao(indice)
	elif estado == "jornada" and jornada.quiz_pendente and jornada.indice == jornada.pontos.size() - 1:
		_responder_quiz(indice)


func voltar_do_tema(terminou: bool) -> void:
	narrador.stop()
	narrador.stream_paused = false
	narracao_pendente = false
	var tema := tema_atual
	if terminou:
		var chave := "%d:%s" % [id_planeta_atual, tema["id"]]
		if not temas_feitos.has(chave):
			temas_feitos.append(chave)
		salvar_progresso()
		cosmos.aplicar_progresso(planetas_concluidos())
	jornada.queue_free()
	mostrar_cena(superficie, superficie.camera)
	jornada = null
	tema_atual = {}
	superficie.voltar_do_tema(tema["id"])
	hud.mostrar("superficie")
	_montar_lista()
	estado = "superficie"
	if terminou:
		hud.avisar(Idioma.t("Tema concluído: %s. Escolha outro portal ou volte à nave.") % Idioma.t(tema["titulo"]), 7.0)


func decolar() -> void:
	var id := id_planeta_atual
	var def: Dictionary = construidos[id]
	var proximo: int = int(def["saida"]["proximo"]) if planetas_concluidos().has(id) and def.has("saida") else -1
	mostrar_cena(cosmos, cosmos.camera)
	superficie.queue_free()
	superficie = null
	id_planeta_atual = -1
	cosmos.posicionar_perto(id, proximo)
	hud.mostrar("cosmos")
	estado = "cosmos"
	if proximo >= 0:
		hud.avisar(Idioma.t("A ponte até %s: %s") % [Idioma.t(cosmos.planeta_por_id(proximo)["nome"]), Idioma.t(def["saida"]["ponte"])], 9.0)


func transicao(cor: Color, meio: Callable) -> void:
	estado = "transicao"
	hud.transicao(cor, meio)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and jornada != null:
		jornada.arrastando = event.pressed
	if event is InputEventMouseMotion and jornada != null and jornada.arrastando:
		jornada.olhar_yaw -= event.relative.x * 0.004
		jornada.olhar_pitch = clampf(jornada.olhar_pitch - event.relative.y * 0.003, -0.6, 0.6)
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var tecla: Key = event.physical_keycode
	if tecla == KEY_F5:
		reiniciar_jogo()
		return
	if assistente.aberto:
		return
	if menu.aberto:
		menu.tecla(tecla)
		return
	if tecla == KEY_O:
		abrir_menu()
		return
	if estado == "abertura":
		if tecla == KEY_ENTER or tecla == KEY_KP_ENTER:
			hud.mostrar("cosmos")
			estado = "cosmos"
		return
	if estado == "transicao":
		return
	if tecla == KEY_M:
		alternar_som()
	match estado:
		"cosmos":
			if tecla == KEY_TAB:
				cosmos.trocar_alvo(-1 if event.shift_pressed else 1)
			if (tecla == KEY_ENTER or tecla == KEY_KP_ENTER) and cosmos.perto != null:
				var p: Dictionary = cosmos.perto
				if p["pronto"]:
					transicao(p["cor"], pousar.bind(p))
				else:
					hud.avisar(Idioma.t("%s ainda não foi construído. Escolha este assunto em uma próxima sessão.") % Idioma.t(p["nome"]))
		"superficie":
			if tecla == KEY_TAB:
				superficie.trocar_alvo(-1 if event.shift_pressed else 1)
				_montar_lista()
			if tecla == KEY_ENTER or tecla == KEY_KP_ENTER:
				_interagir()
			if tecla == KEY_ESCAPE:
				transicao(Color("#05040c"), decolar)
			if tecla == KEY_SPACE:
				superficie.pular()
		"jornada":
			if tecla == KEY_ESCAPE:
				transicao(superficie.planeta["cor"], voltar_do_tema.bind(false))
			if (tecla == KEY_ENTER or tecla == KEY_KP_ENTER) and pergunta_adiada.is_valid():
				_mostrar_pergunta_adiada()
				return
			if tecla == KEY_R and not (jornada.em_desafio() and jornada.mundo.tecla_propria(tecla)):
				recomecar_exercicio()
				return
			jornada.tecla_desafio(tecla)
			if tecla == KEY_SPACE:
				falar(jornada.definicao, jornada.indice)
			if tecla >= KEY_1 and tecla <= KEY_9:
				_ao_escolher_opcao(tecla - KEY_1)
			elif tecla >= KEY_KP_1 and tecla <= KEY_KP_9:
				_ao_escolher_opcao(tecla - KEY_KP_1)


func _mostrar_pergunta_adiada() -> void:
	var mostrar := pergunta_adiada
	pergunta_adiada = Callable()
	mostrar.call()


func _interagir() -> void:
	var alvo = superficie.perto
	if alvo == null:
		return
	if alvo["id"] == "nave":
		transicao(Color("#05040c"), decolar)
	elif alvo["jornada"] != null:
		transicao(superficie.planeta["cor"], entrar_no_tema.bind(alvo))
	else:
		hud.avisar(Idioma.t("%s: este tema ainda vai ser construído.") % Idioma.t(alvo["titulo"]))


## Qual lista deve tocar agora: a do espaço (também na abertura), a da superfície, ou nenhuma (dentro dos temas).
## Com o menu aberto, toca a lista do lugar, para ouvir o ajuste do volume.
func _lista_desejada() -> String:
	if not (som_ligado and menu.ligada and menu.volume > 0.0):
		return ""
	match estado:
		"abertura", "cosmos":
			return "espaco"
		"superficie":
			return "superficie"
		"transicao":
			return lista_musica
	if menu.aberto:
		return "superficie" if superficie != null else "espaco"
	return ""


func _atualizar_musica() -> void:
	var lista := _lista_desejada()
	if lista == lista_musica:
		return
	var antiga := lista_musica
	if antiga != "" and musica.stream != null:
		memoria_musica[antiga] = {"indice": faixa_indice, "pos": musica.get_playback_position(), "rep": faixa_repeticoes}
	lista_musica = lista
	musica_tocando = lista != ""
	if tween_musica != null:
		tween_musica.kill()
	tween_musica = create_tween()
	if antiga != "" and musica.playing and not musica.stream_paused:
		tween_musica.tween_property(musica, "volume_db", -60.0, 0.9)
	if lista == "":
		tween_musica.tween_callback(func(): musica.stream_paused = true)
		return
	tween_musica.tween_callback(_tocar_lista.bind(lista))
	tween_musica.tween_property(musica, "volume_db", _volume_musica_db(), 1.6)


## Toca a lista de onde ela parou da última vez.
func _tocar_lista(lista: String) -> void:
	var m: Dictionary = memoria_musica.get(lista, {"indice": 0, "pos": 0.0, "rep": 0})
	faixa_indice = int(m["indice"]) % MUSICAS[lista].size()
	faixa_repeticoes = int(m.get("rep", 0))
	var trilha: AudioStream = load(MUSICAS[lista][faixa_indice])
	if "loop" in trilha:
		trilha.loop = false
	if musica.stream != trilha:
		musica.stream = trilha
	musica.stream_paused = false
	musica.play(float(m["pos"]))


func _ao_terminar_faixa() -> void:
	if lista_musica == "":
		return
	faixa_repeticoes += 1
	if faixa_repeticoes >= 2:
		faixa_repeticoes = 0
		faixa_indice = (faixa_indice + 1) % MUSICAS[lista_musica].size()
	memoria_musica[lista_musica] = {"indice": faixa_indice, "pos": 0.0, "rep": faixa_repeticoes}
	_tocar_lista(lista_musica)


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_atualizar_musica()
	if jornada != null:
		jornada.atualizar(dt, estado == "jornada" and not menu.aberto and not assistente.aberto)
		hud.apagar_legenda(absf(jornada.v) > 2.0)
		if pergunta_adiada.is_valid() and estado == "jornada":
			var falando := som_ligado and narrador.playing
			if not perguntas_esperam_voz or not falando:
				_mostrar_pergunta_adiada()
			else:
				hud.avisar_pergunta(true)
	elif superficie != null:
		superficie.atualizar(dt, estado == "superficie" and not menu.aberto and not assistente.aberto)
		_hud_superficie()
	else:
		cosmos.atualizar(dt, estado == "cosmos" and not menu.aberto and not assistente.aberto)
		if estado != "abertura":
			_hud_cosmos()


func _hud_cosmos() -> void:
	var concluidos := planetas_concluidos()
	hud.contagem.text = Idioma.t("%d de %d planetas concluídos") % [concluidos.size(), planetas.size()]
	var alvo := cosmos.alvo()
	var dist := roundi(cosmos.nave.position.distance_to(alvo["pos"]))
	var situacao: String = Idioma.t("concluído") if concluidos.has(alvo["id"]) else (Idioma.t("pronto para pousar") if alvo["pronto"] else Idioma.t("ainda não construído"))
	hud.destino(alvo["nome"], Idioma.t("%d de distância · %s") % [dist, situacao])
	hud.marcar(cosmos.camera, alvo["pos"], alvo["nome"])
	var p = cosmos.perto
	if p == null:
		hud.aviso_de_lugar("")
	elif p["pronto"]:
		hud.aviso_de_lugar(Idioma.t("Aperte Enter para pousar em %s") % Idioma.t(p["nome"]))
	else:
		hud.aviso_de_lugar(Idioma.t("%s: ainda não construído") % Idioma.t(p["nome"]))


func _hud_superficie() -> void:
	var prontos := 0
	var feitos := 0
	for t in superficie.temas:
		if t["jornada"] != null:
			prontos += 1
			if tema_feito(id_planeta_atual, t["id"]):
				feitos += 1
	hud.contagem.text = Idioma.t("%d de %d temas prontos concluídos · %d em breve") % [feitos, prontos, superficie.temas.size() - prontos]
	var alvo := superficie.alvo()
	hud.destino(alvo["titulo"], "para voltar ao espaço" if alvo["id"] == "nave" else alvo["subtitulo"])
	hud.marcar(superficie.camera, alvo["pos"], alvo["titulo"])
	var p = superficie.perto
	if p == null:
		hud.aviso_de_lugar("")
	elif p["id"] == "nave":
		hud.aviso_de_lugar("Aperte Enter para decolar")
	elif p["jornada"] != null:
		hud.aviso_de_lugar(Idioma.t("Aperte Enter para entrar em: %s") % Idioma.t(p["titulo"]))
	else:
		hud.aviso_de_lugar(Idioma.t("%s: em breve") % Idioma.t(p["titulo"]))


## Usado pelo teste automático.
func estado_do_jogo() -> Dictionary:
	return {
		"estado": estado,
		"indice": jornada.indice if jornada != null else -1,
		"v": jornada.v if jornada != null else 0.0,
		"altura": superficie.altura if superficie != null else 0.0,
		"alvo": cosmos.alvo()["nome"],
		"perto": cosmos.perto["nome"] if cosmos.perto != null else "",
		"distancia": cosmos.nave.position.distance_to(cosmos.alvo()["pos"]),
		"concluidos": planetas_concluidos(),
		"temas_feitos": temas_feitos,
		"alvo_superficie": superficie.alvo()["id"] if superficie != null else "",
		"perto_superficie": superficie.perto["id"] if superficie != null and superficie.perto != null else "",
		"aviso": hud.texto_do_aviso(),
		"n_temas": superficie.temas.size() if superficie != null else 0,
		"dica": hud.texto_da_dica(),
		"narrador_tocando": narrador.playing and not narrador.stream_paused,
		"fala": narrador.stream.resource_path if narrador.stream != null else "",
		"quiz_pendente": jornada.quiz_pendente if jornada != null else false,
		"em_desafio": jornada.em_desafio() if jornada != null else false,
		"tema": tema_atual.get("id", ""),
		"musica": musica_tocando,
		"faixa": musica.stream.resource_path if musica.stream != null and musica_tocando else "",
		"menu_aberto": menu.aberto,
		"musica_ligada": menu.ligada,
		"musica_volume": menu.volume,
		"musica_db": musica.volume_db,
	}

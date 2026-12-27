extends Node
## Joga de verdade, com teclas simuladas: decola, pilota, pousa, anda, entra no tema, percorre e volta.
## Uso: Godot_console.exe --path godot -- --teste=<pasta das capturas>
## Com --so-estacoes, tira uma captura de cada estação. Com --so-livro4, joga só o planeta da 4ª edição (rápido).

var jogo: Node
var pasta := ""
var so_estacoes := false
var falhas := 0
var segurando := {}


func configurar(principal: Node, caminho: String, estacoes: bool) -> void:
	jogo = principal
	pasta = caminho
	so_estacoes = estacoes


## O F5 fecha o jogo e abre outro processo. O arquivo marca que a primeira vez já aconteceu.
func _testar_f5() -> void:
	var marca := pasta.path_join("f5_apertado.txt")
	if FileAccess.file_exists(marca):
		FileAccess.open(pasta.path_join("f5_reiniciou.txt"), FileAccess.WRITE).store_string("ok")
		get_tree().quit(0)
		return
	FileAccess.open(marca, FileAccess.WRITE).store_string("ok")
	await espera(1.0)
	tecla(KEY_F5, true)
	tecla(KEY_F5, false)


func _ready() -> void:
	if "--teste-f5" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute(pasta)
		await _testar_f5()
		return
	# A janela do teste não pega o foco. Assim, o que alguém digita em outro programa não entra no jogo.
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	DirAccess.make_dir_recursive_absolute(pasta)
	await espera(0.5)
	if so_estacoes:
		await _capturar_estacoes()
	elif "--so-livro3" in OS.get_cmdline_user_args():
		# Só o portal mais novo da 3ª edição, entrando direto nele (rápido).
		jogo.perguntas_esperam_voz = false
		await toque(KEY_ENTER)
		await ate_que(func(e): return e["estado"] == "cosmos")
		await espera(1.0)
		jogo.pousar(jogo.cosmos.planeta_por_id(15))
		await espera(1.5)
		# Os portais mais novos, entrando direto em cada um.
		for par in [["cap19", _percorrer_portal_19]]:
			for tema in jogo.construidos[15]["temas"]:
				if tema["id"] == par[0]:
					jogo.entrar_no_tema(tema, 0)
			await espera(1.5)
			await par[1].call()
	elif "--so-livro4" in OS.get_cmdline_user_args():
		jogo.perguntas_esperam_voz = false
		await toque(KEY_ENTER)
		await ate_que(func(e): return e["estado"] == "cosmos")
		await espera(1.0)
		await _visitar_livro_4()
	else:
		await _jogar()
	print("FALHAS=%d" % falhas)
	get_tree().quit(1 if falhas > 0 else 0)


var _proximo_log := 0.0


func _process(_delta: float) -> void:
	# Se o sistema soltar uma tecla simulada, ela volta a ser apertada.
	for codigo in segurando:
		if not Input.is_physical_key_pressed(codigo):
			tecla(codigo, true)
	var agora := Time.get_ticks_msec() / 1000.0
	if agora >= _proximo_log and jogo != null:
		_proximo_log = agora + 2.0
		print("DESEMPENHO estado=%s fps=%d quadro_cpu=%.1fms desenho=%d objetos=%d" % [
			jogo.estado, Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])


func espera(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout


func tecla(codigo: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = apertada
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	if apertada:
		segurando[codigo] = true
	else:
		segurando.erase(codigo)


func toque(codigo: Key) -> void:
	tecla(codigo, true)
	await espera(0.1)
	tecla(codigo, false)
	await espera(0.1)


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(pasta.path_join(nome + ".png"))


func conferir(ok: bool, texto: String) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", texto])
	if not ok:
		falhas += 1


func ate_que(condicao: Callable, limite := 60.0) -> bool:
	var fim := Time.get_ticks_msec() + int(limite * 1000)
	while Time.get_ticks_msec() < fim:
		if condicao.call(jogo.estado_do_jogo()):
			return true
		await espera(0.05)
	print("tempo esgotado. Estado: ", jogo.estado_do_jogo())
	return false


func _capturar_estacoes() -> void:
	# A estação inicial já vem de --jornada. Daqui, o teste avança segurando a seta.
	for i in 11:
		await ate_que(func(e): return e["indice"] == i, 90.0)
		tecla(KEY_RIGHT, false)
		await espera(7.0 if i == 7 else (5.5 if i == 6 else (3.0 if i == 5 else 1.8)))
		await foto("estacao_%02d" % i)
		if i < 10:
			tecla(KEY_RIGHT, true)


func _jogar_rede_neural() -> void:
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "rede-neural", 40.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "o personagem chega ao portal da rede neural")
	await espera(0.4)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "rede-neural" and e["estado"] == "jornada", 10.0), "o portal abre o tema da rede neural")
	await espera(1.2)
	await foto("r00")

	# Som: desligar pausa a voz, e ligar precisa trazê-la de volta. Mesmo se a estação mudou no meio.
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração toca ao entrar no tema")
	await toque(KEY_O)
	conferir(not jogo.estado_do_jogo()["narrador_tocando"], "o menu pausa a narração")
	await toque(KEY_O)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "fechar o menu retoma a narração")
	await toque(KEY_M)
	conferir(not jogo.estado_do_jogo()["narrador_tocando"], "M pausa a narração")
	await toque(KEY_M)
	await espera(0.2)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "M de novo traz a voz de volta")
	await toque(KEY_M)

	# Avança até o desafio.
	for i in range(1, 8):
		tecla(KEY_RIGHT, true)
		await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		await espera(1.6 if i != 7 else 0.8)
		await foto("r%02d" % i)
		if i == 1:
			# A estação mudou com o som desligado: ao ligar, a voz é a da estação atual.
			await toque(KEY_M)
			await espera(0.2)
			conferir(jogo.estado_do_jogo()["narrador_tocando"], "ligar o som depois de mudar de estação toca a voz atual")
	conferir(jogo.estado_do_jogo()["em_desafio"], "o desafio começa na descida do gradiente")
	conferir("vale" in jogo.estado_do_jogo()["dica"], "a instrução do desafio aparece na tela")

	# Empurrar para o lado errado não resolve nem deixa sair da estação.
	tecla(KEY_LEFT, true)
	await espera(0.6)
	tecla(KEY_LEFT, false)
	var e1: Dictionary = jogo.estado_do_jogo()
	conferir(e1["indice"] == 7 and e1["em_desafio"], "a seta errada não resolve o desafio")

	tecla(KEY_RIGHT, true)
	var resolveu := await ate_que(func(e): return not e["em_desafio"], 12.0)
	tecla(KEY_RIGHT, false)
	conferir(resolveu and jogo.estado_do_jogo()["indice"] == 7, "levar o peso ao fundo do vale resolve o desafio")
	await espera(0.35)
	await foto("r07b_resolvido")
	await espera(0.5)

	for i in range(8, 10):
		tecla(KEY_RIGHT, true)
		await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		await espera(1.8)
		await foto("r%02d" % i)
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "o quiz fica pendente na última estação")
	var dica: String = jogo.estado_do_jogo()["dica"]
	conferir("retropropagação" in dica and "Quanto cada peso" in dica, "a pergunta e as opções aparecem na tela")

	# Sem responder, não sai. Resposta errada avisa e continua. A certa libera.
	tecla(KEY_RIGHT, true)
	await espera(1.0)
	tecla(KEY_RIGHT, false)
	conferir(jogo.estado_do_jogo()["estado"] == "jornada", "sem responder ao quiz, não dá para sair")
	await toque(_tecla_quiz(false))
	await espera(0.2)
	await foto("r10_quiz_errado")
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz")
	conferir("Quanto cada peso" in jogo.estado_do_jogo()["dica"], "depois do erro, as opções continuam na tela")
	conferir("ordem das imagens" in jogo.estado_do_jogo()["dica"], "a resposta errada mostra por que ela está errada")
	await toque(KEY_KP_3)
	await espera(0.2)
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "o teclado numérico também responde")
	conferir("O palpite é calculado na ida" in jogo.estado_do_jogo()["dica"], "cada opção errada tem a sua explicação")
	jogo.hud.clicar_opcao(int(jogo.jornada.definicao["quiz"]["correta"]))
	await espera(0.2)
	await foto("r11_quiz_certo")
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "clicar na resposta certa libera a saída")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("14:rede-neural"), "ao terminar, o tema da rede neural fica concluído")
	await espera(1.0)


func _jogar_rag() -> void:
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "rag", 40.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "o personagem chega ao portal do RAG")
	await espera(0.4)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "rag" and e["estado"] == "jornada", 10.0), "o portal abre o tema do RAG")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do RAG toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(Array(mundo.ordem_busca()) == [2, 0, 5], "com os vetores reais, os mais próximos da pergunta são troca, entrega e garantia")
	var r: Array = mundo.ranking(1)
	conferir(r[0][0] == 0, "a pergunta da entrega acha o trecho de entrega em primeiro")
	conferir(mundo.problema_do_corte(1) != "" and mundo.problema_do_corte(6) != "" and mundo.problema_do_corte(2) == "", "só o corte de 2 frases deixa a regra de troca inteira e sozinha")
	await foto("g00")
	# Na previsão da estação 1, a espera pela voz fica ligada: o teste confere esse comportamento.
	jogo.perguntas_esperam_voz = true

	for i in range(1, 15):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do RAG" % i)
		await espera(1.0)
		match i:
			1:
				await _testar_espera_da_pergunta()
				conferir("sem o manual" in jogo.estado_do_jogo()["dica"], "a previsão do modelo sozinho aparece")
				conferir(not mundo._alucinacao.visible, "a resposta inventada só aparece depois da previsão")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._alucinacao.visible, "depois da previsão, aparece a resposta inventada")
			3:
				await _jogar_corte(mundo)
			6:
				await _jogar_busca_rag(mundo)
			9:
				await _jogar_troca_rag(mundo)
			12:
				await _jogar_pratica_rag(mundo)
			2, 7, 8, 10:
				await espera(9.0)
			4:
				await espera(6.5)
			5, 11, 13, 14:
				await espera(2.0)
		await espera(0.8)
		await foto("g%02d" % i)
	conferir("mudou o prazo de troca" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do RAG aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do RAG")
	await toque(_tecla_quiz(true))
	conferir("tema da rede neural" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão da rede neural")
	await foto("g14_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do RAG")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("14:rag"), "ao terminar, o tema do RAG fica concluído")
	await espera(1.0)


func _testar_espera_da_pergunta() -> void:
	# A espera foi ligada antes de chegar aqui: a previsão aguarda a voz.
	conferir(jogo.estado_do_jogo()["narrador_tocando"] and not ("sem o manual" in jogo.estado_do_jogo()["dica"]) and jogo.hud.aviso_pergunta.visible, "enquanto a voz fala, a previsão espera e um aviso aparece")
	await toque(KEY_2)
	conferir(not mundo_previu(), "apertar um número antes da pergunta aparecer não responde")
	await foto("g01_espera")
	await toque(KEY_ENTER)
	conferir("sem o manual" in jogo.estado_do_jogo()["dica"] and jogo.hud.painel_pergunta.visible and not jogo.hud.legenda.visible, "Enter mostra a pergunta embaixo, no lugar da legenda")
	jogo.perguntas_esperam_voz = false


func mundo_previu() -> bool:
	return jogo.jornada.previsoes_feitas.has(1)

func _jogar_corte(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.co_sel == 0, "o corte começa no tamanho pequeno")
	await foto("g03_pequeno")
	await toque(KEY_ENTER)
	conferir("para quê" in jogo.estado_do_jogo()["dica"], "o corte pequeno é recusado: o prazo perde o assunto")
	await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir("dois prazos" in jogo.estado_do_jogo()["dica"], "o corte grande é recusado: mistura dois prazos")
	await foto("g03_grande")
	await toque(KEY_RIGHT)
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "o corte de 2 frases resolve o desafio")


func _marcar_trecho(mundo: Node, i: int) -> void:
	for _n in 8:
		if mundo.bu_sel == i:
			break
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)


func _jogar_busca_rag(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "a busca começa como desafio")
	await foto("g06_inicio")
	await _marcar_trecho(mundo, 0)
	conferir(mundo.bu_marcados.is_empty() and "Entrega" in jogo.estado_do_jogo()["dica"], "marcar a entrega primeiro é recusado")
	for i in mundo.ordem_busca():
		await _marcar_trecho(mundo, i)
		if mundo.bu_marcados.size() == 2:
			await foto("g06_meio")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.bu_marcados.size() == 3, "marcando troca, entrega e garantia, a busca termina")


func _jogar_troca_rag(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.tr_passo == 0, "a troca começa com o trecho de 30 dias")
	await toque(KEY_ENTER)
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.tr_passo == 1, "o primeiro Enter troca o trecho e espera a pergunta")
	await foto("g09_trocado")
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "perguntar de novo dá 60 dias e resolve o desafio")


func _jogar_pratica_rag(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "a prática começa como desafio")
	await toque(KEY_ENTER)
	await foto("g12_troca")
	await toque(KEY_RIGHT)
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	await foto("g12_cartao")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "não responde" in jogo.estado_do_jogo()["dica"], "três perguntas sem a do manual mudo não bastam")
	for _n in 6:
		if mundo.pr_sel == 5:
			break
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	await foto("g12_bicicleta")
	conferir(not jogo.estado_do_jogo()["em_desafio"], "testar a pergunta sem resposta completa a prática")


func _testar_menu() -> void:
	conferir(jogo.estado_do_jogo()["musica_volume"] == 1.0, "o volume começa em 100%")
	var pico_cheio := await _medir_musica(2.0)
	await toque(KEY_O)
	await espera(0.2)
	conferir(jogo.estado_do_jogo()["menu_aberto"], "a tecla O abre o menu")
	await foto("02b_menu")

	# Com o menu aberto, a nave não anda e as teclas só mexem no menu.
	var parada: float = jogo.estado_do_jogo()["distancia"]
	tecla(KEY_SHIFT, true)
	await espera(0.5)
	tecla(KEY_SHIFT, false)
	conferir(is_equal_approx(jogo.estado_do_jogo()["distancia"], parada), "com o menu aberto, a nave não anda")

	for _i in 15:
		await toque(KEY_LEFT)
	conferir(is_equal_approx(jogo.estado_do_jogo()["musica_volume"], 0.25), "a seta para a esquerda abaixa até 25%")
	var pico_baixo := await _medir_musica(2.0)
	conferir(pico_baixo < pico_cheio - 6.0, "a música soa mais baixa de verdade (%.1f dB para %.1f dB)" % [pico_cheio, pico_baixo])
	await toque(KEY_RIGHT)
	var depois_direita: float = jogo.estado_do_jogo()["musica_volume"]
	conferir(is_equal_approx(depois_direita, 0.3), "a seta para a direita aumenta (agora %.17f)" % depois_direita)

	jogo.menu._slider.value = 0.5
	await espera(0.1)
	conferir(is_equal_approx(jogo.estado_do_jogo()["musica_volume"], 0.5), "o controle deslizante muda o volume")

	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["musica_ligada"], "Enter desliga a música")
	await espera(1.5)
	await foto("02c_menu_sem_musica")
	var sem_musica := await _medir_musica(0.4)
	conferir(sem_musica < -40.0, "desligada, a música fica muda (pico %.1f dB)" % sem_musica)
	await toque(KEY_ESCAPE)
	await espera(0.2)
	conferir(not jogo.estado_do_jogo()["menu_aberto"], "Esc fecha o menu")
	conferir(not jogo.estado_do_jogo()["musica"], "desligada no menu, a música continua desligada no espaço")
	await toque(KEY_M)
	await toque(KEY_M)
	await espera(0.2)
	conferir(not jogo.estado_do_jogo()["musica"], "a tecla M não religa a música desligada no menu")

	var salvo = JSON.parse_string(FileAccess.get_file_as_string("user://opcoes_teste.json"))
	conferir(salvo["musica_ligada"] == false and is_equal_approx(salvo["musica_volume"], 0.5), "a escolha fica salva")
	jogo.menu.carregar(true, 0.9)
	jogo.carregar_opcoes()
	conferir(not jogo.menu.ligada and is_equal_approx(jogo.menu.volume, 0.5), "a escolha salva é carregada de volta")

	await toque(KEY_O)
	await toque(KEY_ENTER)
	for _i in 10:
		await toque(KEY_RIGHT)
	await toque(KEY_O)
	await espera(1.8)
	var religada: Dictionary = jogo.estado_do_jogo()
	conferir(religada["musica"] and is_equal_approx(religada["musica_volume"], 1.0), "ligar de novo traz a música a 100%")


func _ir_para_sala(lin: int, col: int) -> void:
	await toque(KEY_LEFT if col == 0 else KEY_RIGHT)
	await toque(KEY_UP if lin == 0 else KEY_DOWN)


func _jogar_portal_1() -> void:
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap01" and e["estado"] == "jornada", 10.0), "o portal 1 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 1 toca")
	await foto("l00")

	tecla(KEY_RIGHT, true)
	await ate_que(func(e): return e["indice"] == 1, 30.0)
	tecla(KEY_RIGHT, false)
	await espera(0.8)
	conferir(jogo.estado_do_jogo()["em_desafio"], "o desafio das salas começa")
	var dica_sala: String = jogo.estado_do_jogo()["dica"]
	conferir(jogo.jornada.mundo.frase_atual()["t"] in dica_sala, "a frase do desafio aparece no painel, visível na tela")
	await foto("l01")
	var mundo: Node = jogo.jornada.mundo
	var f: Dictionary = mundo.frase_atual()
	await _ir_para_sala(1 - f["lin"], 1 - f["col"])
	await toque(KEY_ENTER)
	conferir(mundo.acertos == 0 and jogo.estado_do_jogo()["em_desafio"], "a sala errada não conta")
	conferir("é sobre" in jogo.estado_do_jogo()["dica"], "a sala errada explica do que ela trata")
	await foto("l01b_errada")
	for _n in 4:
		f = mundo.frase_atual()
		await _ir_para_sala(f["lin"], f["col"])
		await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "levar as 4 frases às salas certas resolve o desafio")
	await espera(0.3)
	await foto("l01c_resolvido")

	for i in range(2, 16):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 1" % i)
		await espera(0.6)
		if i == 11:
			conferir(jogo.estado_do_jogo()["em_desafio"], "o desafio da explosão começa")
			await foto("l11_inicio")
			tecla(KEY_RIGHT, true)
			var fim_explosao := await ate_que(func(e): return not e["em_desafio"], 15.0)
			tecla(KEY_RIGHT, false)
			conferir(fim_explosao, "segurar a seta resolve o desafio da explosão")
		await espera(13.5 if i == 4 else 1.2)
		await foto("l%02d" % i)
	var dica: String = jogo.estado_do_jogo()["dica"]
	conferir("agentes" in dica and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 1 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 1")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 1")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap01"), "ao terminar, o portal 1 fica concluído")
	conferir(not jogo.estado_do_jogo()["concluidos"].has(15), "com portais por fazer, o planeta do livro não conta como concluído")
	await espera(1.0)
	await foto("l16_superficie")


func _responder_desafio_portal_2(mundo: Node) -> void:
	# Aperta a seta até a opção certa ficar selecionada e confirma.
	for _i in 4:
		if mundo.selecao_atual() == mundo.resposta_certa():
			break
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)


func _jogar_portal_2() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap02", "depois do portal 1, o destino é o portal 2")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap02", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 2")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap02" and e["estado"] == "jornada", 10.0), "o portal 2 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 2 toca")
	await foto("m00")
	var mundo: Node = jogo.jornada.mundo

	tecla(KEY_RIGHT, true)
	await ate_que(func(e): return e["indice"] == 1, 30.0)
	tecla(KEY_RIGHT, false)
	await espera(0.8)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "Linha 1" in jogo.estado_do_jogo()["dica"], "a tabela do aspirador aparece na tela")
	await foto("m01")
	if mundo.selecao_atual() == mundo.resposta_certa():
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(mundo.linha_atual == 0 and "o quadrado" in jogo.estado_do_jogo()["dica"].to_lower(), "a ação errada não conta e explica por quê")
	await foto("m01b_errada")
	for _n in 4:
		await _responder_desafio_portal_2(mundo)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "preencher as 4 linhas resolve o desafio do aspirador")
	await espera(0.3)
	await foto("m01c_resolvido")

	for i in range(2, 15):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 2" % i)
		await espera(0.8)
		if i == 6:
			conferir(jogo.estado_do_jogo()["em_desafio"] and "táxi" in jogo.estado_do_jogo()["dica"], "as perguntas do ambiente aparecem na tela")
			await foto("m06_inicio")
			if mundo.selecao_atual() == mundo.resposta_certa():
				await toque(KEY_RIGHT if mundo.resposta_certa() == 0 else KEY_LEFT)
			await toque(KEY_ENTER)
			conferir("Ainda não" in jogo.estado_do_jogo()["dica"], "a resposta errada sobre o ambiente mostra uma dica")
			for _n in 6:
				await _responder_desafio_portal_2(mundo)
			conferir(not jogo.estado_do_jogo()["em_desafio"], "responder às 6 perguntas resolve o desafio do ambiente")
			await espera(0.3)
		await espera(0.8)
		await foto("m%02d" % i)
	conferir("cruzamento" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 2 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 2")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 2")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap02"), "ao terminar, o portal 2 fica concluído")
	await espera(1.0)


func _jogar_portal_3() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap03", "depois do portal 2, o destino é o portal 3")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap03", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 3")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap03" and e["estado"] == "jornada", 10.0), "o portal 3 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 3 toca")
	await foto("n00")
	var mundo: Node = jogo.jornada.mundo

	# Parar quase em cima de uma estação não pode fazer o jogador pulá-la.
	jogo.jornada.s = jogo.jornada.pontos[1] - 0.0005
	jogo.jornada.trava = false
	tecla(KEY_RIGHT, true)
	await espera(0.4)
	tecla(KEY_RIGHT, false)
	conferir(jogo.estado_do_jogo()["indice"] == 1, "estar a menos de um milésimo de uma estação não a pula")
	await espera(0.8)
	await foto("n01")

	for i in range(2, 16):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 3" % i)
		await espera(0.8)
		if i == 3:
			await espera(4.0)
		if i == 5 or i == 7 or i == 8:
			await espera(3.0)
		if i == 6:
			await espera(5.0)
		if i == 11:
			conferir(jogo.estado_do_jogo()["em_desafio"] and "Borda" in jogo.estado_do_jogo()["dica"], "a borda da A* aparece na tela")
			await foto("n11_inicio")
			if mundo.selecao == mundo.indice_certo():
				await toque(KEY_RIGHT)
			await toque(KEY_ENTER)
			conferir(mundo.passo_a == 0 and "tem f =" in jogo.estado_do_jogo()["dica"], "o nó errado na A* não conta e compara os valores de f")
			for _n in 5:
				for _k in 5:
					if mundo.selecao == mundo.indice_certo():
						break
					await toque(KEY_RIGHT)
				await toque(KEY_ENTER)
			conferir(not jogo.estado_do_jogo()["em_desafio"], "seguir o menor f resolve o desafio da A*")
			conferir(mundo._expandidas == ["Sibiu", "Rimnicu Vilcea", "Fagaras", "Pitesti", "Bucareste"], "a A* expande as cidades na ordem certa")
			await espera(0.5)
		if i == 13:
			conferir(jogo.estado_do_jogo()["em_desafio"] and "Soma das distâncias" in jogo.estado_do_jogo()["dica"], "o quebra-cabeça aparece com as duas pistas")
			conferir(mundo.soma_distancias() >= 3, "o quebra-cabeça começa embaralhado de verdade (soma %d)" % mundo.soma_distancias())
			await foto("n13_inicio")
			for _n in 40:
				if not jogo.estado_do_jogo()["em_desafio"]:
					break
				await toque(mundo.proxima_tecla_pecas())
			conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.soma_distancias() == 0, "as setas resolvem o quebra-cabeça, e a soma chega a zero")
			await espera(0.5)
		await espera(0.8)
		await foto("n%02d" % i)
	conferir("A*" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 3 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 3")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 3")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap03"), "ao terminar, o portal 3 fica concluído")
	await espera(1.0)


func _jogar_portal_4() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap04", "depois do portal 3, o destino é o portal 4")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap04", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 4")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap04" and e["estado"] == "jornada", 10.0), "o portal 4 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 4 toca")
	await foto("p00")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.ataques(mundo.RAINHAS_SOLUCAO) == 0, "as oito rainhas da primeira cena são uma solução de verdade")
	conferir(mundo.nota(mundo.PAI_A) < 28 and mundo.nota(mundo.PAI_B) < 28, "os pais do algoritmo genético não são soluções prontas")

	for i in range(1, 16):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 4" % i)
		await espera(1.0)
		match i:
			2:
				await _jogar_nevoa(mundo)
			3:
				await espera(1.5)
				conferir(mundo._bandeira_revelada.visible, "a bandeira fincada aparece quando a névoa abre")
			4:
				await espera(5.0)
				conferir(mundo.ataques(mundo.rainhas_estado) >= 0 and mundo._rainhas_tentativa >= 1, "a subida de encosta anima as oito rainhas")
			5:
				await _jogar_temperatura(mundo)
			6, 7:
				await espera(6.0)
			8:
				await espera(5.0)
			9:
				await _jogar_rodadas(mundo)
			10:
				await _jogar_plano(mundo)
			12:
				await espera(11.0)
				conferir(mundo._crenca_passo == 4, "sem sensor, a sequência deixa um só fantasma")
			13:
				await _jogar_labirinto(mundo)
			14:
				await espera(1.0)
				conferir(mundo.razao_competitiva() >= 1.0, "a razão competitiva nunca fica abaixo de 1")
			15:
				await espera(4.0)
		await espera(0.8)
		await foto("p%02d" % i)
	conferir("subida de encosta" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 4 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "subida de encosta" in jogo.estado_do_jogo()["dica"], "a resposta errada mantém o quiz do portal 4")
	await toque(_tecla_quiz(true))
	conferir("A*" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 3")
	await foto("p15_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 4")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap04"), "ao terminar, o portal 4 fica concluído")
	await espera(1.0)


func _jogar_nevoa(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "a montanha na névoa começa como desafio")
	var visiveis := 0
	for c in mundo._colunas_nevoa:
		if c.visible:
			visiveis += 1
	conferir(visiveis == 3, "na névoa, só se veem o estado atual e os dois vizinhos")
	await foto("p02_inicio")
	await toque(KEY_ENTER)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "Procure um topo" in jogo.estado_do_jogo()["dica"], "fincar a bandeira na encosta não vale e mostra uma dica")
	tecla(KEY_RIGHT, true)
	await ate_que(func(_e): return mundo.montanha_pos >= 10, 10.0)
	tecla(KEY_RIGHT, false)
	await espera(0.3)
	conferir(mundo.montanha_pos == 10 or mundo.montanha_pos == 11, "segurar a seta sobe a encosta (posição %d)" % mundo.montanha_pos)
	while mundo.montanha_pos > 10:
		await toque(KEY_LEFT)
		await espera(0.2)
	await foto("p02_topo")
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.bandeira == 10, "a bandeira fica no pico menor")
	conferir("ponto mais alto" in jogo.estado_do_jogo()["dica"], "a pergunta de previsão aparece depois de fincar a bandeira")
	await foto("p02_previsao")
	tecla(KEY_RIGHT, true)
	await espera(0.6)
	tecla(KEY_RIGHT, false)
	conferir(jogo.estado_do_jogo()["indice"] == 2, "sem responder à previsão, o jogador não sai da parada")
	await toque(KEY_1)
	conferir("Segure" in jogo.estado_do_jogo()["dica"], "qualquer resposta da previsão é aceita")


func _jogar_temperatura(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.temperatura == 0.0, "o desafio da temperatura começa frio")
	var inicio: int = mundo.bola_pos
	await espera(1.0)
	conferir(mundo.bola_pos == inicio, "com o terreno frio, a bola fica presa no buraco")
	await foto("p05_inicio")
	var tentativas := 0
	while jogo.estado_do_jogo()["em_desafio"] and tentativas < 10:
		tentativas += 1
		tecla(KEY_RIGHT, true)
		await espera(2.2)
		tecla(KEY_RIGHT, false)
		if tentativas == 1:
			conferir(mundo.temperatura > 5.0, "segurar → esquenta o terreno (%.1f)" % mundo.temperatura)
			await foto("p05_quente")
		tecla(KEY_LEFT, true)
		await ate_que(func(_e): return mundo.temperatura <= 0.0, 15.0)
		tecla(KEY_LEFT, false)
		await espera(1.3)
		if jogo.estado_do_jogo()["em_desafio"]:
			conferir("Esquente de novo" in jogo.estado_do_jogo()["dica"], "se a bola ficar presa em outro buraco, uma dica aparece")
			await espera(0.2)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.bola_pos == mundo.TERRENO_FUNDO, "esfriando devagar, a bola para no buraco mais fundo (%d tentativas)" % tentativas)
	await espera(0.5)


func _jogar_rodadas(mundo: Node) -> void:
	conferir("sempre deixa tudo limpo" in jogo.estado_do_jogo()["dica"], "a previsão do aspirador aparece ao chegar")
	var r1: Array = mundo.simular_rodada(0)
	var r2: Array = mundo.simular_rodada(1)
	conferir(mundo.limpo(r1[3]["e"]) and not mundo.limpo(r2[3]["e"]), "a primeira rodada limpa, e a segunda falha")
	await toque(KEY_2)
	conferir(mundo.previsao_vista, "responder à previsão começa as rodadas")
	await ate_que(func(_e): return mundo.rodadas_vistas >= 1, 12.0)
	await foto("p09_rodada1")
	await ate_que(func(_e): return mundo._rodada_tempo > 15.0, 12.0)
	await foto("p09_rodada2")


func _jogar_plano(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and "Situações em aberto: 1" in jogo.estado_do_jogo()["dica"], "o plano começa com uma situação em aberto")
	await foto("p10_inicio")
	# Esquerda, estando em A, repete a situação: o editor recusa.
	await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir("Escolha outra" in jogo.estado_do_jogo()["dica"], "uma ação que repete a situação é recusada")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir("Situações em aberto: 1" in jogo.estado_do_jogo()["dica"], "Aspirar abre os dois resultados, e um deles já está limpo")
	await foto("p10_meio")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	await foto("p10_quase")
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.plano_pronto, "Aspirar e, se sobrar B, Direita e Aspirar resolve o desafio")
	conferir(mundo._ramos.size() == 2, "o plano cobre os dois resultados")
	var todos_limpos := true
	for ramo in mundo._ramos:
		if not mundo.limpo(ramo[ramo.size() - 1]):
			todos_limpos = false
	conferir(todos_limpos, "todos os ramos terminam limpos")
	await espera(1.2)


func _jogar_labirinto(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.lab_visitadas.size() == 1, "o labirinto começa só com a casa inicial")
	var escondidas := 0
	for c in mundo._lab_nos:
		if not mundo._lab_nos[c].visible:
			escondidas += 1
	conferir(escondidas == 34, "as outras 34 casas estão escondidas")
	await foto("p13_inicio")
	await toque(KEY_LEFT)
	conferir(mundo.lab_passos == 0 and "Parede" in jogo.estado_do_jogo()["dica"], "bater na parede não conta passo e avisa")
	for _n in 8:
		await toque(mundo.proxima_tecla_labirinto())
	await foto("p13_meio")
	for _n in 40:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		await toque(mundo.proxima_tecla_labirinto())
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.lab_pos == mundo.LAB_FIM, "as setas levam até a saída do labirinto")
	conferir(mundo.lab_passos == 16 and is_equal_approx(mundo.razao_competitiva(), 1.0), "pelo caminho mais curto, são 16 passos e razão 1")
	await espera(0.5)


func _jogar_portal_5() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap05", "depois do portal 4, o destino é o portal 5")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap05", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 5")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap05" and e["estado"] == "jornada", 10.0), "o portal 5 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 5 toca")
	var mundo: Node = jogo.jornada.mundo
	var vazio: Array = ["", "", "", "", "", "", "", "", ""]
	conferir(mundo.valor_completo(vazio, "X") == 0, "com jogo perfeito, o jogo da velha empata")
	conferir(mundo.resultado_revanche(vazio) == 1, "a IA que enxerga 1 jogada pode ser vencida")
	conferir(mundo.avaliar(["X", "", "", "", "O", "", "", "", ""]) == -1, "a avaliação do exercício 5.9 dá -1 para X no canto e bolinha no centro")
	conferir("jogo da velha contra uma IA" in jogo.estado_do_jogo()["dica"], "a previsão da partida aparece ao chegar")
	await foto("q00")
	await toque(KEY_2)

	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 5" % i)
		await espera(1.0)
		match i:
			1:
				await _jogar_partida(mundo)
			4:
				await _jogar_minimax(mundo)
			6:
				await _jogar_tesoura(mundo)
			9:
				conferir("uma jogada além" in jogo.estado_do_jogo()["dica"], "a previsão do horizonte aparece")
				await foto("q09_previsao")
				await toque(KEY_2)
			10:
				await espera(3.5)
				conferir(not mundo._torre_alem.visible, "uma jogada além, o bispo captura a torre")
			11:
				await _jogar_revanche(mundo)
			13:
				conferir("A escolha muda" in jogo.estado_do_jogo()["dica"], "a previsão dos dados aparece")
				await toque(KEY_1)
				conferir(mundo.dados_trocado and mundo._rotulo_quatro.text == "40", "depois da previsão, o 4 vira 40")
				await espera(0.5)
			14:
				conferir("qual estrada" in jogo.estado_do_jogo()["dica"], "a previsão das estradas aparece")
				await toque(KEY_1)
			2, 3, 5, 7, 8, 12, 15, 16:
				await espera(2.0)
		await espera(0.8)
		await foto("q%02d" % i)
	conferir("poda alfa-beta" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 5 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "poda alfa-beta" in jogo.estado_do_jogo()["dica"], "a resposta errada mantém o quiz do portal 5")
	await toque(_tecla_quiz(true))
	conferir("heurística da A*" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 3")
	await foto("q16_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 5")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap05"), "ao terminar, o portal 5 fica concluído")
	await espera(1.0)


## Leva o cursor do tabuleiro até a casa e marca o X.
func _marcar_casa(velha: Object, casa: int) -> void:
	for _n in 6:
		if velha.cursor == casa:
			break
		var lin: int = int(velha.cursor / 3.0)
		var col: int = velha.cursor % 3
		if col < casa % 3:
			await toque(KEY_RIGHT)
		elif col > casa % 3:
			await toque(KEY_LEFT)
		elif lin < int(casa / 3.0):
			await toque(KEY_DOWN)
		else:
			await toque(KEY_UP)
	await toque(KEY_ENTER)


## Joga sempre na primeira casa livre. As fontes mostram que as duas IAs vencem essa estratégia.
func _perder_de_proposito(velha: Object) -> void:
	for _n in 5:
		if velha.espera > 0.0 or not jogo.estado_do_jogo()["em_desafio"]:
			break
		await _marcar_casa(velha, velha.t.find(""))


func _jogar_partida(mundo: Node) -> void:
	var velha: Object = mundo.partida
	conferir(jogo.estado_do_jogo()["em_desafio"] and velha.t.count("") == 9, "a partida começa com o tabuleiro vazio")
	await foto("q01_inicio")
	await _perder_de_proposito(velha)
	conferir(velha.derrotas == 1 and "A IA venceu" in jogo.estado_do_jogo()["dica"], "jogando mal, a IA vence e avisa")
	await foto("q01_derrota")
	await ate_que(func(_e): return velha.espera <= 0.0, 6.0)
	await espera(0.3)
	conferir(velha.t.count("") == 9, "depois da derrota, o tabuleiro se limpa")
	await _marcar_casa(velha, 4)
	await toque(KEY_ENTER)
	conferir("ocupada" in jogo.estado_do_jogo()["dica"], "uma casa ocupada é recusada")
	for _n in 5:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		await _marcar_casa(velha, mundo.casa_segura(velha.t))
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.vencedor(velha.t) == "" and velha.derrotas == 1, "jogando bem, a partida termina empatada e o desafio se resolve")
	await foto("q01_empate")


func _jogar_minimax(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and "Nó do adversário 1" in jogo.estado_do_jogo()["dica"], "o minimax começa no primeiro nó do adversário")
	await foto("q04_inicio")
	await toque(KEY_ENTER)
	conferir("não deixaria o 7 subir" in jogo.estado_do_jogo()["dica"], "escolher um valor que não é o menor mostra por quê")
	for _etapa in 4:
		for _n in 3:
			if mundo.mm_sel == mundo.indice_certo_minimax():
				break
			await toque(KEY_RIGHT)
		if mundo.mm_etapa == 2:
			await foto("q04_meio")
		await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo._arvore_mm["rot_raiz"].text == "6", "os valores sobem e o topo vale 6")
	conferir("Quantas você precisa" in jogo.estado_do_jogo()["dica"], "depois do minimax, vem a previsão da tesoura")
	await toque(KEY_2)


func _jogar_tesoura(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.te_vistos == 0, "a tesoura começa com as folhas escondidas")
	await foto("q06_inicio")
	await toque(KEY_C)
	conferir("ao menos uma folha" in jogo.estado_do_jogo()["dica"], "não dá para cortar sem ver nada")
	await toque(KEY_ENTER)
	await toque(KEY_C)
	conferir("primeiro caminho" in jogo.estado_do_jogo()["dica"], "o primeiro caminho não pode ser cortado")
	await toque(KEY_ENTER)
	await toque(KEY_ENTER)
	conferir(mundo.te_alfa == 6, "o primeiro caminho garante 6")
	await toque(KEY_ENTER)
	await foto("q06_antes_do_corte")
	await toque(KEY_C)
	conferir(mundo.te_cortou and mundo.te_caminho == 2, "com um 3 no segundo caminho, o corte vale")
	await toque(KEY_ENTER)
	await toque(KEY_C)
	conferir("Ainda não" in jogo.estado_do_jogo()["dica"], "um caminho que ainda pode ganhar não é cortado")
	await toque(KEY_ENTER)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.te_vistos == 7, "a tesoura acha a resposta com 7 folhas")
	await foto("q06_fim")


func _jogar_revanche(mundo: Node) -> void:
	var velha: Object = mundo.revanche
	conferir(jogo.estado_do_jogo()["em_desafio"], "a revanche começa como desafio")
	await _perder_de_proposito(velha)
	conferir(velha.derrotas + velha.empates == 1 and "duas ameaças" in jogo.estado_do_jogo()["dica"], "depois da primeira falha, vem a primeira dica")
	await foto("q11_dica")
	await ate_que(func(_e): return velha.espera <= 0.0, 6.0)
	await espera(0.3)
	for _n in 5:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		await _marcar_casa(velha, mundo.casa_vencedora(velha.t))
		if _n == 1:
			await foto("q11_armadilha")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and velha.vitorias == 1, "com duas ameaças, o jogador vence a IA míope")
	await foto("q11_vitoria")


func _jogar_portal_6() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap06", "depois do portal 5, o destino é o portal 6")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap06", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 6")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap06" and e["estado"] == "jornada", 10.0), "o portal 6 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 6 toca")
	var mundo: Node = jogo.jornada.mundo
	var sol: Dictionary = mundo.SOLUCAO
	var valida := true
	for par in mundo.VIZINHAS:
		if sol[par[0]] == sol[par[1]]:
			valida = false
	conferir(valida, "a solução usada nas cenas respeita as 9 regras")
	conferir(mundo.ataques(mundo.RAINHAS_INICIO) == 3, "as rainhas começam com 3 pares em ataque")
	conferir("Quantas cores bastam" in jogo.estado_do_jogo()["dica"], "a previsão das cores aparece ao chegar")
	await foto("r00")
	await toque(KEY_2)

	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 6" % i)
		await espera(1.0)
		match i:
			1:
				await _jogar_australia(mundo)
			3:
				await espera(2.0)
				conferir(mundo._mapa_prop.cores.get("AM", -1) == 2 and not mundo._mapa_prop.dominios["NGS"][2].visible, "com a Austrália Meridional azul, o azul some das vizinhas")
			5:
				await espera(5.0)
				conferir(not mundo._arco_x[5].visible and mundo._arco_x[3].visible, "na consistência de arco, o 5 sai do X e o 3 fica")
				conferir("duas cores" in jogo.estado_do_jogo()["dica"], "a previsão das duas cores aparece")
				await toque(KEY_2)
			7:
				await _jogar_sudoku(mundo)
			9:
				await espera(8.0)
				conferir(not mundo._mapa_retro.cores.has("Q") or mundo._mapa_retro.cores["Q"] == 0, "no retrocesso, Queensland volta e troca de cor")
			10:
				conferir("qual região você decide" in jogo.estado_do_jogo()["dica"], "a previsão da ordem aparece")
				await toque(KEY_1)
				await espera(3.0)
				conferir(mundo._mapa_ordem.cores.get("AM", -1) == 2, "depois da previsão, a Austrália Meridional recebe o azul")
			12:
				await _jogar_rainhas(mundo)
			2, 4, 6, 8, 11, 13, 14, 15, 16:
				await espera(2.0)
		await espera(0.8)
		await foto("r%02d" % i)
	conferir("menos valores sobrando" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 6 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 6")
	await toque(_tecla_quiz(true))
	conferir("subida de encosta" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 4")
	await foto("r16_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 6")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap06"), "ao terminar, o portal 6 fica concluído")
	await espera(1.0)


func _jogar_australia(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.mapa_desafio.cores.is_empty(), "o mapa começa sem cor")
	await foto("r01_inicio")
	# AO vermelho; depois TN vermelho deve ser recusado.
	await toque(KEY_ENTER)
	conferir(mundo.mapa_desafio.cores.get("AO", -1) == 0, "Enter pinta a Austrália Ocidental de vermelho")
	conferir(mundo.au_sel == 1, "depois de pintar, a seleção vai para a próxima região")
	await toque(KEY_ENTER)
	conferir("são vizinhas" in jogo.estado_do_jogo()["dica"] and not mundo.mapa_desafio.cores.has("TN"), "pintar uma vizinha com a mesma cor é recusado")
	await foto("r01_recusa")
	var ordem: Array = ["TN", "Q", "AM", "NGS", "V", "T"]
	for r in ordem:
		var alvo: int = mundo.REGIOES.find(r)
		for _n in 8:
			if mundo.au_sel == alvo:
				break
			await toque(KEY_RIGHT)
		for _n in 3:
			if mundo.au_cor == mundo.SOLUCAO[r]:
				break
			await toque(KEY_UP)
		await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.mapa_desafio.cores.size() == 7, "o mapa fica todo pintado e o desafio se resolve")


func _jogar_sudoku(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "o Sudoku começa como desafio")
	await foto("r07_inicio")
	# Na primeira casa vazia, um número que não é candidato.
	await toque(KEY_RIGHT)
	await toque(KEY_2)
	conferir("não é mais candidato" in jogo.estado_do_jogo()["dica"], "um número que não é candidato é recusado")
	await toque(KEY_3)
	conferir("casa verde" in jogo.estado_do_jogo()["dica"], "depois de duas recusas, aparece a dica da casa verde")
	await foto("r07_dica")
	# Enter numa casa com dois candidatos explica o motivo e não preenche.
	await toque(KEY_ENTER)
	conferir("candidatos (" in jogo.estado_do_jogo()["dica"] and mundo.sudoku[mundo.su_cursor.y][mundo.su_cursor.x] == 0, "Enter numa casa com vários candidatos explica e não preenche")
	for _n in 12:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		var alvo: Vector2i = mundo.su_casa_unica()
		for _k in 8:
			if mundo.su_cursor == alvo:
				break
			if mundo.su_cursor.x < alvo.x:
				await toque(KEY_RIGHT)
			elif mundo.su_cursor.x > alvo.x:
				await toque(KEY_LEFT)
			elif mundo.su_cursor.y < alvo.y:
				await toque(KEY_DOWN)
			else:
				await toque(KEY_UP)
		# Metade das casas com Enter, metade com o número.
		if _n % 2 == 0:
			await toque(KEY_ENTER)
		else:
			var numero: int = mundo.su_candidatos(alvo)[0]
			await toque((KEY_1 + numero - 1) as Key)
		if _n == 4:
			await foto("r07_meio")
	var certo := true
	for y in 4:
		for x in 4:
			if mundo.sudoku[y][x] != mundo.SUDOKU_SOLUCAO[y][x]:
				certo = false
	conferir(not jogo.estado_do_jogo()["em_desafio"] and certo, "só com casas de um candidato, o Sudoku chega à solução")


func _jogar_rainhas(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ataques(mundo.rainhas) == 3, "as rainhas começam com 3 pares em ataque")
	await foto("r12_inicio")
	for _m in 4:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		var mov: Array = mundo.proximo_movimento_rainhas()
		if mov.is_empty():
			break
		for _n in 8:
			if mundo.ra_col == mov[0]:
				break
			await toque(KEY_RIGHT)
		for _n in 8:
			if mundo.rainhas[mov[0]] == mov[1]:
				break
			await toque(KEY_UP if mundo.rainhas[mov[0]] < mov[1] else KEY_DOWN)
		await foto("r12_passo%d" % _m)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.ataques(mundo.rainhas) == 0, "com conflitos mínimos, as rainhas chegam a uma solução")


func _jogar_portal_7() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap07", "depois do portal 6, o destino é o portal 7")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap07", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 7")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap07" and e["estado"] == "jornada", 10.0), "o portal 7 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 7 toca")
	var mundo: Node = jogo.jornada.mundo
	var combinam := 0
	for i in 8:
		if mundo.mundo_combina(i):
			combinam += 1
	conferir(combinam == 3, "com as pistas do livro, 3 dos 8 mundos combinam")
	conferir(mundo.resolver(["P11", "P22", "P13"], ["-P11"]) == ["P22", "P13"], "a resolução corta o par que se anula")
	conferir(mundo.resolver(["-P11"], ["-P22"]) == null, "duas cartas sem par que se anula não se resolvem")
	await foto("s00")

	for i in range(1, 18):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 7" % i)
		await espera(1.0)
		match i:
			1:
				conferir("salas vizinhas" in jogo.estado_do_jogo()["dica"], "a previsão das salas vizinhas aparece")
				await toque(KEY_1)
			2:
				await _jogar_caverna(mundo)
			3:
				await espera(3.0)
			5:
				await _jogar_mundos(mundo)
			6:
				conferir("sala na diagonal" in jogo.estado_do_jogo()["dica"], "a previsão da sala na diagonal aparece")
				await toque(KEY_3)
			7:
				conferir("Sam é inteligente" in jogo.estado_do_jogo()["dica"], "a previsão do implica aparece")
				await toque(KEY_2)
			9:
				await _jogar_resolucao(mundo)
			10:
				await espera(6.0)
				conferir(mundo._horn_nos["Escorrega"].material_override.albedo_color == mundo.VERDE and mundo._horn_nos["Neve"].material_override.albedo_color != mundo.VERDE, "o encadeamento para a frente chega a Escorrega, mas não a Neve")
			12:
				conferir("WALKSAT procurou" in jogo.estado_do_jogo()["dica"], "a previsão do WALKSAT aparece")
				await toque(KEY_1)
			4, 8, 11, 13, 14, 15, 16, 17:
				await espera(2.0)
		await espera(0.8)
		await foto("s%02d" % i)
	conferir("provou ser segura" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 7 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 7")
	await toque(_tecla_quiz(true))
	conferir("Sudoku do portal 6" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 6")
	await foto("s17_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 7")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap07"), "ao terminar, o portal 7 fica concluído")
	await espera(1.0)


func _jogar_caverna(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.cav_pos == Vector2i(1, 1), "a caverna começa em [1,1]")
	conferir(mundo.segura(Vector2i(1, 2)) and mundo.segura(Vector2i(2, 1)), "sem nada em [1,1], as duas vizinhas estão provadas seguras")
	await foto("s02_inicio")
	await toque(KEY_UP)
	conferir(mundo.cav_pos == Vector2i(1, 2), "o agente entra em [1,2], provada segura")
	await toque(KEY_UP)
	conferir(mundo.cav_pos == Vector2i(1, 2) and "Não dá para provar" in jogo.estado_do_jogo()["dica"], "entrar em [1,3], sem prova, é recusado")
	await foto("s02_recusa")
	for _n in 20:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		var t: Key = mundo.proxima_tecla_explorar()
		if t == KEY_NONE:
			break
		await toque(t)
		if mundo.visitadas.has(Vector2i(2, 1)) and mundo.visitadas.size() == 3:
			await foto("s02_wumpus")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.cav_pos == mundo.OURO_SALA, "só por salas provadas seguras, o agente chega ao ouro")
	conferir(not mundo.visitadas.has(mundo.WUMPUS) and not mundo.visitadas.any(func(c): return mundo.POCOS.has(c)), "o agente nunca entra no wumpus nem em um poço")


func _jogar_mundos(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "os mundos possíveis começam como desafio")
	await foto("s05_inicio")
	for _n in 8:
		if mundo.mu_sel == 2:
			break
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir("combina com as pistas" in jogo.estado_do_jogo()["dica"] and not mundo.mu_riscados[2], "riscar um mundo que combina com as pistas é recusado")
	for i in 8:
		if mundo.mundo_combina(i):
			continue
		for _n in 8:
			if mundo.mu_sel == i:
				break
			await toque(KEY_RIGHT)
		await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "riscando os 5 mundos que contradizem as pistas, o desafio se resolve")


func _jogar_resolucao(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.cartas.size() == 4, "a resolução começa com 4 cartas")
	await foto("s09_inicio")
	# Cartas 2 e 3: sem par que se anula.
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir("não têm um par" in jogo.estado_do_jogo()["dica"] and mundo.cartas.size() == 4, "duas cartas sem par que se anula são recusadas")
	# Carta 1 com a 2, depois a nova com a 3, depois a nova com a 4.
	var pares := [[0, 1], [4, 2], [5, 3]]
	for par in pares:
		for k in par:
			for _n in 10:
				if mundo.re_sel == k:
					break
				await toque(KEY_RIGHT)
			await toque(KEY_ENTER)
		await foto("s09_par%d" % par[0])
	conferir(not jogo.estado_do_jogo()["em_desafio"] and (mundo.cartas[mundo.cartas.size() - 1] as Array).is_empty(), "três resoluções chegam à carta vazia")


func _jogar_portal_8() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap08", "depois do portal 7, o destino é o portal 8")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap08", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 8")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap08" and e["estado"] == "jornada", 10.0), "o portal 8 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 8 toca")
	var mundo: Node = jogo.jornada.mundo
	var respostas := 0
	for i in 8:
		var s: Dictionary = mundo.calcular([(i >> 2) & 1, (i >> 1) & 1, i & 1])
		if s["X2"] == 0 and s["OU"] == 1:
			respostas += 1
	conferir(respostas == 3, "o somador tem 3 entradas com soma 0 e vai-um 1")
	var todas_valem := true
	for i in 5:
		if not mundo.vale(0, i):
			todas_valem = false
	conferir(todas_valem and not mundo.vale(1, 4), "a regra com implica vale em todos, e a com e falha na coroa")
	await foto("t00")

	for i in range(1, 18):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 8" % i)
		await espera(1.0)
		match i:
			2:
				conferir("se espatifaram" in jogo.estado_do_jogo()["dica"], "a previsão dos carros aparece")
				await toque(KEY_2)
				await espera(0.5)
			6:
				await _jogar_para_todo(mundo)
			7:
				conferir("Todo mundo ama alguém" in jogo.estado_do_jogo()["dica"], "a previsão dos quantificadores aparece")
				await toque(KEY_2)
			12:
				await espera(3.5)
				conferir(not mundo._cav_regras[0].visible, "as 16 regras de brisa somem e fica uma só")
			14:
				await _jogar_circuito(mundo)
			1, 3, 4, 5, 8, 9, 10, 11, 13, 15, 16, 17:
				await espera(2.0)
		await espera(0.8)
		await foto("t%02d" % i)
	conferir("x é rei e x é pessoa" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 8 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 8")
	await toque(_tecla_quiz(true))
	conferir("caverna do portal 7" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 7")
	await foto("t17_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 8")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap08"), "ao terminar, o portal 8 fica concluído")
	await espera(1.0)


func _jogar_portal_9() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap09", "depois do portal 8, o destino é o portal 9")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap09", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 9")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap09" and e["estado"] == "jornada", 10.0), "o portal 9 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 9 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.PASSOS_UNIFICAR.size() == 5 and mundo.PASSOS_UNIFICAR[3]["certa"] == 2, "a unificação tem 4 pares, e o quarto só encaixa depois de renomear")
	conferir(mundo.METAS.size() == 9, "a prova de trás para a frente tem 9 perguntas")
	await foto("u00")

	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 9" % i)
		await espera(1.0)
		match i:
			2:
				conferir("procura para sempre" in jogo.estado_do_jogo()["dica"] or "dizer que não dá" in jogo.estado_do_jogo()["dica"], "a previsão sobre a resposta não aparece")
				await toque(KEY_2)
				await espera(0.5)
			3:
				await _jogar_unificar(mundo)
			7:
				await _jogar_tras(mundo)
			9:
				conferir("ordem dessas duas regras" in jogo.estado_do_jogo()["dica"], "a previsão sobre a ordem das regras aparece")
				await toque(KEY_2)
			4, 5, 11, 12:
				await espera(5.0)
			1, 6, 8, 10, 13, 14, 15, 16:
				await espera(2.0)
		await espera(0.8)
		await foto("u%02d" % i)
	conferir("unificação deixa a prova" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 9 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 9")
	await toque(_tecla_quiz(true))
	conferir("cartas que se anulam" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 7")
	await foto("u16_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 9")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap09"), "ao terminar, o portal 9 fica concluído")
	await espera(1.0)


func _jogar_portal_10() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap10", "depois do portal 9, o destino é o portal 10")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap10", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 10")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap10" and e["estado"] == "jornada", 10.0), "o portal 10 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 10 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.executar_pneu([0, 1, 2])["falhou"] == -1 and mundo.executar_pneu([1, 0, 2])["falhou"] == -1, "os dois planos de 3 passos trocam o pneu")
	conferir(mundo.executar_pneu([2])["falhou"] == 0 and mundo.executar_pneu([3, 0])["falhou"] == 1, "colocar antes de remover e remover depois da noite falham")
	await foto("v00")

	for i in range(1, 16):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 10" % i)
		await espera(1.0)
		match i:
			3:
				await _jogar_pneu(mundo)
			5:
				conferir("ISBN conhecido" in jogo.estado_do_jogo()["dica"], "a previsão do ISBN aparece")
				await toque(KEY_2)
			9:
				conferir("ter comido o bolo" in jogo.estado_do_jogo()["dica"], "a previsão do bolo aparece")
				conferir(not mundo._bolo_s2[0].visible, "o nível 2 do grafo fica escondido até a previsão")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._bolo_s2[0].visible, "depois da previsão, o nível 2 aparece")
			11:
				await _jogar_sussman(mundo)
			1, 6, 10:
				await espera(5.0)
			2, 4, 7, 8, 12, 13, 14, 15:
				await espera(2.0)
		await espera(0.8)
		await foto("v%02d" % i)
	conferir("apagar precondições" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 10 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém o quiz do portal 10")
	await toque(_tecla_quiz(true))
	conferir("unificação do portal 9" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 9")
	await foto("v15_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 10")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap10"), "ao terminar, o portal 10 fica concluído")
	await espera(1.0)


func _jogar_portal_11() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap11", "depois do portal 10, o destino é o portal 11")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap11", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 11")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap11" and e["estado"] == "jornada", 10.0), "o portal 11 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 11 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.escalonar(["M1", "R1", "I1", "M2", "R2", "I2"])["fim"] == 115, "o escalonamento bom termina em 115 minutos")
	conferir(mundo.escalonar(["M2", "M1", "R2", "R1", "I1", "I2"])["fim"] == 130, "começar pelo motor de 60 termina em 130 minutos")
	await foto("w00")

	for i in range(1, 15):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 11" % i)
		await espera(1.0)
		match i:
			3:
				conferir("caminho crítico" in jogo.estado_do_jogo()["dica"], "a previsão do guincho aparece")
				await toque(KEY_2)
			4:
				await _jogar_escalonar(mundo)
			7:
				await _jogar_refinar(mundo)
			9:
				conferir("mesma cor" in jogo.estado_do_jogo()["dica"], "a previsão das latas aparece")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._cadeira.material_override != null, "depois da previsão, a cadeira e a mesa ficam da mesma cor")
			12:
				await _jogar_bando(mundo)
			2, 10, 11:
				await espera(5.0)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("w%02d" % i)
	conferir("guincho só" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 11 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 11 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("pneu do portal 10" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 10")
	await foto("w14_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 11")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap11"), "ao terminar, o portal 11 fica concluído")
	await espera(1.0)


func _jogar_portal_12() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap12", "depois do portal 11, o destino é o portal 12")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap12", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 12")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap12" and e["estado"] == "jornada", 10.0), "o portal 12 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 12 toca")
	var mundo: Node = jogo.jornada.mundo
	await foto("x00")
	for i in range(1, 16):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 12" % i)
		await espera(1.0)
		match i:
			3:
				await _jogar_classificar(mundo)
			6:
				conferir("250 gramas" in jogo.estado_do_jogo()["dica"], "a previsão da manteiga aparece")
				await toque(KEY_2)
			8:
				await _jogar_intervalos(mundo)
			10:
				conferir("Clark voa" in jogo.estado_do_jogo()["dica"], "a previsão de Lois aparece")
				await toque(KEY_2)
			12:
				await _jogar_padroes(mundo)
			13:
				conferir("descartar" in jogo.estado_do_jogo()["dica"], "a previsão das ofertas aparece")
				conferir(not mundo._compras_x.visible, "o X da oferta dominada fica escondido até a previsão")
				await toque(KEY_3)
				await espera(0.5)
				conferir(mundo._compras_x.visible, "depois da previsão, a oferta C aparece riscada")
			7, 14:
				await espera(5.0)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("x%02d" % i)
	conferir("não monotônico" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 12 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 12 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("refinamento hierárquico do portal 11" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 11")
	await foto("x15_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 12")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap12"), "ao terminar, o portal 12 fica concluído")
	await espera(1.0)


func _jogar_portal_13() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap13", "depois do portal 12, o destino é o portal 13")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap13", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 13")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap13" and e["estado"] == "jornada", 10.0), "o portal 13 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 13 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(absf(mundo.chance_ex(10) - 0.526) < 0.001 and mundo.chance_ex(9) < 0.5, "no exame, a chance passa de 50% em 10% de doentes")
	await foto("y00")
	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 13" % i)
		await espera(1.0)
		match i:
			8:
				await _jogar_apostas(mundo)
			9:
				await _jogar_tabela(mundo)
			11:
				conferir("rigidez no pescoço" in jogo.estado_do_jogo()["dica"], "a previsão da meningite aparece")
				conferir("bayes__pergunta" in jogo.estado_do_jogo()["fala"], "a voz lê a pergunta da previsão")
				await toque(KEY_2)
				await espera(0.2)
				conferir("bayes__comentario" in jogo.estado_do_jogo()["fala"], "depois da resposta, a voz lê o comentário")
			12:
				await _jogar_exame(mundo)
			14:
				conferir("mais perigosa" in jogo.estado_do_jogo()["dica"], "a previsão do wumpus aparece")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._wumpus_rotulos.any(func(r): return r.text == "86%"), "depois da previsão, a sala do meio mostra 86%")
			3, 13:
				await espera(5.0)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("y%02d" % i)
	conferir("1 pessoa em 1.000" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 13 aparece na tela")
	conferir("quiz__pergunta" in jogo.estado_do_jogo()["fala"], "a voz lê a pergunta do quiz")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 13 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("Tweety, no portal 12" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 12")
	conferir("quiz__acerto" in jogo.estado_do_jogo()["fala"], "ao acertar o quiz, a voz lê a resposta")
	await foto("y16_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 13")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap13"), "ao terminar, o portal 13 fica concluído")
	await espera(1.0)


func _jogar_portal_14() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap14", "depois do portal 13, o destino é o portal 14")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap14", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 14")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap14" and e["estado"] == "jornada", 10.0), "o portal 14 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 14 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(absf(mundo.chance_roubo([true, true, false, false]) - 0.284) < 0.001, "com João e Maria ligando, a chance de roubo é 28,4%, como no livro")
	conferir(mundo.chance_roubo([false, false, true, true]) < 0.01, "com alarme e terremoto, a chance de roubo despenca")
	await foto("z00")
	for i in range(1, 16):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 14" % i)
		await espera(1.0)
		match i:
			4:
				await _jogar_montar(mundo)
			5:
				conferir("telefonemas" in jogo.estado_do_jogo()["dica"], "a previsão da ordem aparece")
				conferir(not mundo._ordem_ruim.visible, "a rede na ordem ruim fica escondida até a previsão")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._ordem_ruim.visible, "depois da previsão, a rede na ordem ruim aparece")
			8:
				await _jogar_evidencia(mundo)
			9:
				conferir("irrigador estava ligado" in jogo.estado_do_jogo()["dica"], "a previsão do irrigador aparece")
				await toque(KEY_2)
			11:
				await _jogar_amostras(mundo)
			2, 7:
				await espera(5.0)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("z%02d" % i)
	conferir("terremoto faz a chance de roubo despencar" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 14 aparece na tela")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 14 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("tabela do dentista, no portal 13" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 13")
	await foto("z15_revisao")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"], "a resposta errada mantém a revisão")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 14")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap14"), "ao terminar, o portal 14 fica concluído")
	await espera(1.0)


func _jogar_montar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.mt_no == 0, "a montagem começa pelo roubo")
	await toque(KEY_UP)
	conferir(mundo.mt_no == 1, "o roubo não tem pais")
	# Erro de propósito: o terremoto não depende do roubo.
	await toque(KEY_ENTER)
	await toque(KEY_UP)
	conferir(mundo.mt_no == 1 and "não causa tremor" in jogo.estado_do_jogo()["dica"], "pôr o roubo como pai do terremoto não vale e explica por quê")
	await foto("z04_falha")
	await toque(KEY_ENTER)
	await toque(KEY_UP)
	for n in ["Alarme", "JoãoLiga", "MariaLiga"]:
		var certos: Array = mundo.PAIS_CERTOS[n]
		var cand: Array = mundo._candidatos_mt()
		for k in cand.size():
			while mundo.mt_sel != k:
				await toque(KEY_RIGHT)
			if certos.has(cand[k]):
				await toque(KEY_ENTER)
		if n == "Alarme":
			await foto("z04_meio")
		await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.numeros_mt() == 10, "a rede montada na ordem das causas usa 10 números")
	await espera(0.8)
	await foto("z04_fim")


func _jogar_evidencia(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ev_passo == 0, "o desafio da evidência começa")
	await toque(KEY_1)
	await toque(KEY_2)
	conferir(mundo.ev_passo == 1, "com as duas ligações, o primeiro passo se completa")
	await foto("z08_ligacoes")
	await toque(KEY_1)
	await toque(KEY_2)
	await toque(KEY_3)
	conferir(mundo.ev_passo == 2 and "37,4" in jogo.estado_do_jogo()["dica"], "só com o alarme, a chance de roubo é 37,4%")
	await toque(KEY_4)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "o terremoto explica o alarme e resolve o desafio")
	await espera(0.8)
	await foto("z08_fim")


func _jogar_amostras(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.am_total == 0, "o sorteio começa vazio")
	await toque(KEY_ENTER)
	conferir("jogados fora" in jogo.estado_do_jogo()["dica"], "com poucos mundos, o jogo explica quantos foram jogados fora")
	await foto("z11_poucos")
	var guarda := 0
	while jogo.estado_do_jogo()["em_desafio"] and guarda < 20:
		await toque(KEY_ENTER)
		guarda += 1
	conferir(not jogo.estado_do_jogo()["em_desafio"] and absf(mundo.estimativa_am() - 0.3) < 0.03, "com mundos suficientes, a estimativa chega perto de 0,3")
	await espera(0.8)
	await foto("z11_fim")


func _jogar_apostas(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "o desafio das apostas começa")
	await foto("y08_inicio")
	await toque(KEY_ENTER)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "você perde" in jogo.estado_do_jogo()["dica"], "com Enter, a aposta escolhida troca de lado, e o jogo diz onde ainda se perde")
	await foto("y08_perde")
	await toque(KEY_2)
	var g: Array = mundo.ganhos_ap()
	conferir(g.all(func(x): return x > 0), "apostar em a, em b e em não (a ou b) ganha nos quatro mundos")
	conferir(not jogo.estado_do_jogo()["em_desafio"], "a aposta que não perde resolve o desafio")
	await espera(0.5)
	await foto("y08_ganha")
	await espera(0.8)


func _ir_caixa(mundo: Node, alvo: int) -> void:
	var guarda := 0
	while mundo.tb_sel != alvo and guarda < 9:
		await toque(KEY_RIGHT)
		guarda += 1


func _jogar_tabela(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.tb_pergunta == 0, "a tabela começa na primeira pergunta")
	await toque(KEY_UP)
	conferir(mundo.tb_pergunta == 0 and "Falta somar" in jogo.estado_do_jogo()["dica"], "conferir sem marcar diz que mundo falta")
	for k in mundo.alvo_tb():
		await _ir_caixa(mundo, k)
		await toque(KEY_ENTER)
	await foto("y09_meio")
	await toque(KEY_UP)
	conferir(mundo.tb_pergunta == 1, "somar os seis mundos responde P(cárie ou dor de dente)")
	await _ir_caixa(mundo, 2)
	await toque(KEY_ENTER)
	conferir("não tem dor de dente" in jogo.estado_do_jogo()["dica"], "marcar um mundo sem dor de dente explica que ele ficou de fora")
	for k in mundo.alvo_tb():
		await _ir_caixa(mundo, k)
		await toque(KEY_ENTER)
	await foto("y09_condicional")
	await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "as duas somas resolvem o desafio da tabela")
	await espera(0.8)


func _jogar_exame(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ex_prev == 1, "a multidão começa com 1% de doentes")
	await foto("y12_inicio")
	await toque(KEY_ENTER)
	conferir("menos da metade" in jogo.estado_do_jogo()["dica"], "com 1% de doentes, o jogo explica que os enganos são maioria")
	for _k in 9:
		await toque(KEY_RIGHT)
	await foto("y12_dez")
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "10% de doentes resolve o desafio do exame")
	await espera(0.8)


func _jogar_classificar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.cl_item == 0, "a árvore começa com o tamanduá")
	await foto("x03_inicio")
	# Primeiro, um galho errado de propósito: o tamanduá não é abstrato.
	await toque(KEY_ENTER)
	conferir(mundo.cl_no == "Qualquer coisa" and "não é abstrato" in jogo.estado_do_jogo()["dica"], "o galho errado não desce e explica por quê")
	await foto("x03_falha")
	for k in 4:
		var item: Dictionary = mundo.ITENS[k]
		var caminho: Array = mundo._caminho_ate(item["destino"])
		for passo in range(1, caminho.size()):
			var guarda := 0
			while mundo.opcoes_cl()[mundo.cl_sel] != caminho[passo] and guarda < 4:
				await toque(KEY_RIGHT)
				guarda += 1
			await toque(KEY_ENTER)
		if k == 1:
			await foto("x03_meio")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.cl_feitos.size() == 4, "as quatro coisas no lugar resolvem o desafio")
	await espera(0.8)
	await foto("x03_fim")


func _jogar_intervalos(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.iv_passo == 0, "o desafio dos intervalos começa em Encontram")
	await toque(KEY_ENTER)
	conferir(mundo.iv_passo == 0 and "precisa ser o começo de B" in jogo.estado_do_jogo()["dica"], "conferir antes da hora explica o que falta")
	await foto("x08_falha")
	for _k in 2:
		await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir(mundo.iv_passo == 1, "B começando no fim de A: os dois se encontram")
	for _k in 6:
		await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir(mundo.iv_passo == 2, "B inteiro dentro de A: durante")
	for _k in 3:
		await toque(KEY_RIGHT)
	await foto("x08_meio")
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "as três relações resolvem o desafio dos intervalos")
	await espera(0.8)
	await foto("x08_fim")


func _jogar_padroes(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.df_passo == 0, "o desafio dos padrões começa")
	await toque(KEY_RIGHT)
	conferir(mundo.df_sel == 1 and mundo.fatos_ligados.count(true) == 0, "as setas escolhem o fato sem ligar nada")
	await toque(KEY_ENTER)
	conferir(mundo.fatos_ligados[1], "Enter liga o fato escolhido")
	conferir("pinguins não voam" in jogo.estado_do_jogo()["dica"], "ligar Pinguim primeiro explica por que o padrão não vale")
	await toque(KEY_2)
	await toque(KEY_1)
	conferir(mundo.df_passo == 1 and mundo.conclusoes().has("Voa(Tweety)"), "com Pássaro, o agente conclui que Tweety voa")
	await foto("x12_voa")
	await toque(KEY_1)
	conferir(mundo.df_passo == 1 and "Desligar Pássaro" in jogo.estado_do_jogo()["dica"], "desligar o fato não vale e explica por quê")
	await toque(KEY_1)
	await toque(KEY_2)
	conferir(mundo.df_passo == 2 and not mundo.conclusoes().has("Voa(Tweety)"), "acrescentar Pinguim derruba a conclusão")
	await foto("x12_caiu")
	await toque(KEY_3)
	await toque(KEY_4)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.conclusoes().has("Pacifista(Nixon)?"), "Nixon quacre e republicano: nada se conclui, e o desafio termina")
	await espera(0.8)
	await foto("x12_fim")


func _escolher_es(mundo: Node, id: String) -> void:
	var guarda := 0
	while mundo.opcoes_es()[mundo.es_sel] != id and guarda < 4:
		await toque(KEY_RIGHT)
		guarda += 1
	await toque(KEY_ENTER)


func _jogar_escalonar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.es_ordem.is_empty(), "a linha do tempo começa vazia")
	await foto("w04_inicio")
	for id in ["M2", "M1", "R2", "R1", "I1", "I2"]:
		await _escolher_es(mundo, id)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "segurou o guincho" in jogo.estado_do_jogo()["dica"], "começar pelo motor de 60 dá 130 minutos e explica por quê")
	await foto("w04_130")
	for _k in 6:
		await toque(KEY_BACKSPACE)
	conferir(mundo.es_ordem.is_empty(), "Backspace desfaz as tarefas")
	for id in ["M1", "R1", "I1", "M2", "R2", "I2"]:
		await _escolher_es(mundo, id)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "terminar em 115 minutos resolve o escalonamento")
	await espera(0.8)
	await foto("w04_fim")


func _jogar_refinar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.rf_etapa == 0, "o refinamento começa em Ir(Casa, Aeroporto)")
	await toque(KEY_ENTER)
	conferir(mundo.rf_etapa == 0 and "oficina" in jogo.estado_do_jogo()["dica"], "dirigir com o carro na oficina não serve e explica por quê")
	await foto("w07_falha")
	for etapa in 3:
		var ops: Array = mundo.ETAPAS_REFINO[etapa]["opcoes"]
		var certo := 0
		for k in ops.size():
			if ops[k]["falha"] == "":
				certo = k
		while mundo.rf_sel != certo:
			await toque(KEY_RIGHT)
		await toque(KEY_ENTER)
		if etapa == 1:
			await foto("w07_meio")
	conferir(not jogo.estado_do_jogo()["em_desafio"], "refinar até as ações simples resolve o desafio")
	await espera(0.8)
	await foto("w07_fim")


func _jogar_bando(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "o desafio do bando começa")
	await foto("w12_inicio")
	await toque(KEY_1)
	await espera(2.5)
	conferir("amontoam" in jogo.estado_do_jogo()["dica"], "sem separação, a dica explica o que acontece")
	await foto("w12_sem_separacao")
	await toque(KEY_1)
	await toque(KEY_2)
	await espera(2.0)
	await toque(KEY_2)
	await toque(KEY_3)
	await espera(2.5)
	conferir("grupinhos" in jogo.estado_do_jogo()["dica"], "sem coesão, a dica explica o que acontece")
	await foto("w12_sem_coesao")
	await toque(KEY_3)
	var formou := await ate_que(func(e): return not e["em_desafio"], 30.0)
	conferir(formou, "com as três regras de volta, o bando se forma e o desafio termina")
	await espera(0.5)
	await foto("w12_fim")


func _escolher_pneu(mundo: Node, acao: int) -> void:
	while mundo.pn_sel != acao:
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)


func _jogar_pneu(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.pn_plano.is_empty(), "o plano do pneu começa vazio")
	await foto("v03_inicio")
	await _escolher_pneu(mundo, 2)
	await toque(KEY_UP)
	conferir("passo 1 parou" in jogo.estado_do_jogo()["dica"] and "chão" in jogo.estado_do_jogo()["dica"], "colocar o pneu antes de tirá-lo para no passo 1, com a precondição que falta")
	await foto("v03_falha")
	await toque(KEY_BACKSPACE)
	await _escolher_pneu(mundo, 3)
	await toque(KEY_UP)
	conferir("sumirem" in jogo.estado_do_jogo()["dica"], "deixar a noite toda faz os pneus sumirem")
	await espera(0.8)
	await foto("v03_noite")
	await toque(KEY_BACKSPACE)
	for a in [0, 1]:
		await _escolher_pneu(mundo, a)
	await _escolher_pneu(mundo, 2)
	await foto("v03_plano")
	await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.pn_estado.has("Bom:Eixo"), "o plano certo leva o pneu bom ao eixo")
	await espera(0.8)
	await foto("v03_fim")


func _mover_bloco(mundo: Node, bloco: String, destino: String) -> void:
	for alvo in [bloco, destino]:
		for _n in 5:
			if mundo.opcoes_sussman()[mundo.ss_sel] == alvo:
				break
			await toque(KEY_RIGHT)
		await toque(KEY_ENTER)


func _jogar_sussman(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ss_sobre["C"] == "A", "o desafio começa com C sobre A")
	await foto("v11_inicio")
	await toque(KEY_ENTER)
	conferir("Livre(A)" in jogo.estado_do_jogo()["dica"] and mundo.ss_segurando == "", "pegar A, com C em cima, é recusado")
	# Um objetivo de cada vez: primeiro A sobre B, depois B sobre C.
	await _mover_bloco(mundo, "C", "Mesa")
	await _mover_bloco(mundo, "A", "B")
	await foto("v11_meio")
	await _mover_bloco(mundo, "A", "Mesa")
	await _mover_bloco(mundo, "B", "C")
	await _mover_bloco(mundo, "A", "B")
	conferir(mundo.objetivo_sussman() and jogo.estado_do_jogo()["em_desafio"] and "em 3" in jogo.estado_do_jogo()["dica"], "a torre em 5 movimentos pede outra tentativa")
	await foto("v11_longa")
	await toque(KEY_R)
	await _mover_bloco(mundo, "C", "Mesa")
	await _mover_bloco(mundo, "B", "C")
	await _mover_bloco(mundo, "A", "B")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.ss_movimentos == 3, "a torre em 3 movimentos resolve a anomalia de Sussman")
	await espera(0.8)
	await foto("v11_fim")


func _jogar_unificar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.un_passo == 0, "a unificação começa pelo primeiro par")
	await foto("u03_inicio")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir("Conhece(João, João)" in jogo.estado_do_jogo()["dica"] and mundo.un_passo == 0, "a substituição errada é recusada, com o motivo")
	await foto("u03_erro")
	for _n in 20:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		var certa: int = mundo.PASSOS_UNIFICAR[mundo.un_passo]["certa"]
		while mundo.un_sel != certa:
			await toque(KEY_RIGHT)
		await toque(KEY_ENTER)
		if mundo.un_passo == 4:
			conferir("enomeando" in jogo.estado_do_jogo()["dica"], "depois de não encaixar, o jogo renomeia a variável")
			await foto("u03_renomear")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.un_feitos.size() == 5, "o jogador encaixa os quatro pares")


func _jogar_tras(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.tr_meta == 0, "a prova começa pela pergunta Criminoso(x)")
	await foto("u07_inicio")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir("não se encaixa" in jogo.estado_do_jogo()["dica"] and mundo.tr_meta == 0, "o fato errado é recusado, com o motivo")
	for _n in 40:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		var certa: int = mundo.METAS[mundo.tr_meta]["certa"]
		while mundo.tr_sel != certa:
			await toque(KEY_RIGHT)
		await toque(KEY_ENTER)
		if mundo.tr_meta == 5:
			await foto("u07_meio")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.tr_meta == 9, "o jogador prova as 9 perguntas, até os fatos")


func _jogar_para_todo(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.pt_obj == 0, "a regra começa pelo primeiro objeto")
	await foto("t06_inicio")
	await toque(KEY_DOWN)
	conferir("não é rei" in jogo.estado_do_jogo()["dica"] and mundo.pt_obj == 0, "dizer que a regra com implica falha em Ricardo é recusado, com o motivo")
	for _n in 12:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		var fase: int = mini(mundo.pt_fase, 1)
		await toque(KEY_UP if mundo.vale(fase, mundo.pt_obj) else KEY_DOWN)
		if mundo.pt_fase == 1 and mundo.pt_obj == 2:
			await foto("t06_versao2")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.pt_fase == 2, "as duas versões da regra são avaliadas em todos os objetos")


func _jogar_circuito(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.entradas == [0, 0, 0], "o circuito começa com as entradas em 0")
	await foto("t14_inicio")
	var passos: Array = [KEY_RIGHT, KEY_ENTER, KEY_RIGHT, KEY_ENTER, KEY_RIGHT, KEY_ENTER, KEY_RIGHT, KEY_ENTER, KEY_RIGHT, KEY_ENTER, KEY_LEFT, KEY_ENTER]
	for k in passos:
		if not jogo.estado_do_jogo()["em_desafio"]:
			break
		await toque(k)
		if mundo.achadas.size() == 1 and mundo.entradas == [0, 1, 1]:
			await foto("t14_primeira")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.achadas.size() == 3, "trocando as entradas, o jogador acha as três respostas")


func _visitar_livro() -> void:
	for _i in 15:
		if "Livro" in jogo.estado_do_jogo()["alvo"]:
			break
		await toque(KEY_TAB)
	conferir("Livro" in jogo.estado_do_jogo()["alvo"], "Tab encontra o planeta do livro")
	tecla(KEY_F, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return "Livro" in e["perto"], 40.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_F, false)
	conferir(chegou, "pilotando, a nave chega ao planeta do livro")
	await espera(0.6)
	await foto("13_planeta_do_livro")
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["estado"] == "superficie", 10.0), "dá para pousar no planeta do livro")
	await espera(1.2)
	var e3: Dictionary = jogo.estado_do_jogo()
	conferir(e3["n_temas"] == 27, "o planeta do livro tem os 27 portais")
	conferir(e3["alvo_superficie"] == "cap01", "o primeiro destino é o capítulo 1")
	conferir(not e3["concluidos"].has(15), "um planeta sem tema pronto não conta como concluído")
	await foto("14_livro_superficie")
	tecla(KEY_F, true)
	await espera(0.7)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	var no_portal := await ate_que(func(e): return e["perto_superficie"] == "cap01", 20.0)
	await espera(0.1)
	tecla(KEY_UP, false)
	conferir(no_portal, "andando pela trilha, o personagem chega ao portal do capítulo 1")
	await _jogar_portal_1()
	await _jogar_portal_2()
	await _jogar_portal_3()
	await _jogar_portal_4()
	await _jogar_portal_5()
	await _jogar_portal_6()
	await _jogar_portal_7()
	await _jogar_portal_8()
	await _jogar_portal_9()
	await _jogar_portal_10()
	await _jogar_portal_11()
	await _jogar_portal_12()
	await _jogar_portal_13()
	await _jogar_portal_14()
	await _jogar_portal_15()
	await _jogar_portal_16()
	await _jogar_portal_17()
	await _jogar_portal_18()
	await _jogar_portal_19()
	await toque(KEY_ESCAPE)
	conferir(await ate_que(func(e): return e["estado"] == "cosmos", 10.0), "Esc decola do planeta do livro")
	await espera(0.5)


func _medir_musica(segundos: float) -> float:
	var maior := -200.0
	var fim := Time.get_ticks_msec() + int(segundos * 1000)
	while Time.get_ticks_msec() < fim:
		maior = maxf(maior, AudioServer.get_bus_peak_volume_left_db(0, 0))
		await espera(0.05)
	return maior


func _jogar() -> void:
	# As perguntas esperariam cada narração terminar. No teste, elas aparecem na hora (o RAG testa a espera).
	jogo.perguntas_esperam_voz = false
	conferir(FileAccess.get_file_as_string("res://conteudo/planetas.json").strip_edges() != "", "os dados dos planetas foram carregados")
	conferir(jogo.construidos.has(16) and jogo.construidos[16]["temas"].size() == 28, "o planeta da 4ª edição existe, com 28 portais")
	conferir(not jogo.cosmos.planeta_por_id(16).is_empty(), "o planeta da 4ª edição aparece no cosmos")
	conferir(jogo.estado_do_jogo()["estado"] == "abertura", "o jogo começa na abertura")
	await espera(1.0)
	conferir(jogo.estado_do_jogo()["musica"] and "espaco" in jogo.estado_do_jogo()["faixa"], "a música calma do espaço já toca na abertura")
	await foto("01_abertura")
	await toque(KEY_ENTER)
	await ate_que(func(e): return e["estado"] == "cosmos")
	await espera(1.5)
	await foto("02_cosmos")

	var nivel := await _medir_musica(3.0)
	conferir(jogo.estado_do_jogo()["musica"] and nivel > -40.0, "a música toca no espaço (pico %.1f dB)" % nivel)
	conferir(nivel < -0.5, "a música não satura")
	var primeira: String = jogo.estado_do_jogo()["faixa"]
	jogo._ao_terminar_faixa()
	jogo._ao_terminar_faixa()
	await espera(0.3)
	conferir(jogo.estado_do_jogo()["faixa"] != primeira and jogo.estado_do_jogo()["musica"], "depois de tocar duas vezes, a faixa passa a vez à próxima")
	await toque(KEY_M)
	await espera(1.5)
	var sem_som := await _medir_musica(0.4)
	conferir(not jogo.estado_do_jogo()["musica"] and sem_som < -40.0, "M desliga a música (pico %.1f dB)" % sem_som)
	await toque(KEY_M)
	await espera(1.8)

	await _testar_menu()

	var antes: float = jogo.estado_do_jogo()["distancia"]
	tecla(KEY_F, true)
	await espera(1.0)
	tecla(KEY_F, false)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto"] == "Inteligência Artificial", 30.0)
	tecla(KEY_SHIFT, false)
	conferir(chegou, "pilotando, a nave chega ao planeta IA (distância inicial %.0f)" % antes)
	await espera(0.3)
	await foto("03_perto_do_planeta")

	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["estado"] == "superficie", 10.0), "Enter perto do planeta pousa na superfície")
	await espera(1.2)
	var pousou: Dictionary = jogo.estado_do_jogo()
	conferir(pousou["musica"] and "superficie" in pousou["faixa"], "ao pousar, entra a música calma da superfície")
	await foto("04_superficie")

	# Com o menu aberto na superfície, a música toca para ouvir o ajuste, e Esc não decola.
	await toque(KEY_O)
	await espera(0.1)
	conferir(jogo.estado_do_jogo()["menu_aberto"] and jogo.estado_do_jogo()["musica"], "na superfície, o menu abre e toca a música")
	await toque(KEY_ESCAPE)
	await espera(0.4)
	var depois_do_menu: Dictionary = jogo.estado_do_jogo()
	conferir(not depois_do_menu["menu_aberto"] and depois_do_menu["estado"] == "superficie", "Esc fecha o menu sem decolar")
	conferir(depois_do_menu["musica"] and "superficie" in depois_do_menu["faixa"], "fechado o menu, a música da superfície continua")

	await toque(KEY_SPACE)
	await espera(0.15)
	var no_ar: float = jogo.estado_do_jogo()["altura"]
	await foto("04b_pulando")
	conferir(no_ar > 1.0, "Espaço faz o personagem pular (altura %.1f)" % no_ar)
	await espera(1.2)
	conferir(jogo.estado_do_jogo()["altura"] == 0.0, "o personagem volta ao chão")

	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "chatbot", "o primeiro destino a pé é o tema pronto")
	tecla(KEY_F, true)
	await espera(0.7)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	await espera(1.5)
	await foto("05_andando")
	var no_portal := await ate_que(func(e): return e["perto_superficie"] == "chatbot", 30.0)
	tecla(KEY_UP, false)
	conferir(no_portal, "andando, o personagem chega ao portal do chatbot")
	await espera(0.5)
	await foto("06_no_portal")
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["estado"] == "jornada", 10.0), "Enter no portal abre o tema")
	conferir(not jogo.estado_do_jogo()["musica"], "dentro do tema não toca música, só a narração")
	await espera(1.5)
	await foto("07_dentro_do_tema")

	var ordem_ok := true
	for i in range(1, 11):
		tecla(KEY_RIGHT, true)
		if i == 2:
			await espera(1.2)
			await foto("08_viajando")
		ordem_ok = await ate_que(func(e): return e["indice"] == i, 30.0) and ordem_ok
		await espera(0.4)
		var parado: Dictionary = jogo.estado_do_jogo()
		if parado["indice"] != i or parado["v"] != 0.0:
			ordem_ok = false
			print("não parou: ", parado)
		tecla(KEY_RIGHT, false)
		await espera(0.2)
	conferir(ordem_ok, "segurar a seta passa pelas 11 estações, na ordem, e para em cada uma")

	tecla(KEY_LEFT, true)
	await ate_que(func(e): return e["indice"] == 9, 30.0)
	tecla(KEY_LEFT, false)
	await espera(0.2)
	conferir(jogo.estado_do_jogo()["indice"] == 9, "a seta para a esquerda volta uma estação")
	tecla(KEY_RIGHT, true)
	await ate_que(func(e): return e["indice"] == 10, 30.0)
	tecla(KEY_RIGHT, false)
	await espera(1.5)
	await foto("09_resposta_na_tela")

	tecla(KEY_RIGHT, true)
	await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	await espera(1.2)
	var e2: Dictionary = jogo.estado_do_jogo()
	conferir(e2["temas_feitos"].has("14:chatbot"), "ao terminar, o tema fica concluído e você volta à superfície")
	await foto("10_de_volta_a_superficie")

	conferir(e2["alvo_superficie"] == "rede-neural", "o próximo destino a pé é o tema seguinte")
	await _jogar_rede_neural()
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "rag", "depois da rede neural, o destino é o RAG")
	await _jogar_rag()

	e2 = jogo.estado_do_jogo()
	conferir(e2["alvo_superficie"] == "nave", "sem outros temas prontos, o destino passa a ser a nave")
	await toque(KEY_TAB)
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "chatbot", "Tab troca o destino")
	for _i in 3:
		await toque(KEY_TAB)
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "visao", "Tab chega a um tema em breve")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var no_em_breve := await ate_que(func(e): return e["perto_superficie"] == "visao", 40.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(no_em_breve, "o personagem chega ao portal de um tema em breve")
	await espera(0.6)
	await foto("11_tema_em_breve")
	await toque(KEY_ENTER)
	await espera(0.5)
	e2 = jogo.estado_do_jogo()
	conferir(e2["estado"] == "superficie" and "construído" in e2["aviso"], "um tema em breve avisa e não abre")

	for _i in 6:
		if jogo.estado_do_jogo()["alvo_superficie"] == "nave":
			break
		await toque(KEY_TAB)
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var na_nave := await ate_que(func(e): return e["perto_superficie"] == "nave", 40.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(na_nave, "o personagem volta a pé até a nave")
	await toque(KEY_ENTER)
	await ate_que(func(e): return e["estado"] == "cosmos", 15.0)
	await espera(1.5)
	var fim: Dictionary = jogo.estado_do_jogo()
	conferir(fim["concluidos"].has(14), "com os três temas prontos feitos, o planeta conta como concluído")
	conferir(fim["alvo"] == "Python", "o próximo destino é Python (agora: %s)" % fim["alvo"])
	conferir(fim["musica"] and "espaco" in fim["faixa"], "a música do espaço volta ao decolar")
	await foto("12_de_volta_ao_cosmos")

	await _visitar_livro()
	await _testar_ingles()
	await _visitar_livro_4()

	var salvo = JSON.parse_string(FileAccess.get_file_as_string("user://progresso_teste.json"))
	conferir(salvo is Dictionary and salvo["temas"].has("14:chatbot") and salvo["versao"] == 1, "o progresso fica salvo em arquivo")


## O idioma inglês: troca pelo menu, abre o tema RAG traduzido e volta ao português.
func _testar_ingles() -> void:
	conferir(TranslationServer.translate("Opções (O)") == "Opções (O)" and TranslationServer.translate("Você agora é: %s") == "Você agora é: %s", "em português, nenhum texto cai no inglês")
	await toque(KEY_O)
	conferir(jogo.menu.aberto, "O abre o menu de opções")
	await toque(KEY_UP)
	conferir(Idioma.atual == "en", "↑ no menu troca o idioma para inglês")
	await espera(0.3)
	await foto("en_menu")
	await toque(KEY_O)
	conferir(TranslationServer.translate("Opções (O)") == "Options (O)", "a tradução para o inglês está carregada")
	conferir(jogo.jornadas["ia-rag"]["titulo"] == "RAG: the open-book exam", "as jornadas passam a vir em inglês")
	conferir(Idioma.traduzir("Movimentos: 3") == "Moves: 3", "textos montados com números também são traduzidos")
	await espera(0.5)
	await foto("en_cosmos")
	jogo.pousar(jogo.cosmos.planeta_por_id(14))
	await espera(1.2)
	await foto("en_superficie")
	var tema: Dictionary = {}
	for t in jogo.construidos[14]["temas"]:
		if t["id"] == "rag":
			tema = t
	jogo.entrar_no_tema(tema, 0)
	await espera(1.5)
	conferir(jogo.narrador.stream != null and "/en/" in jogo.narrador.stream.resource_path, "a narração em inglês toca")
	await foto("en_rag_00")
	for i in range(1, 4):
		tecla(KEY_RIGHT, true)
		await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		await espera(1.0)
		if i == 1:
			conferir("without the manual" in jogo.estado_do_jogo()["dica"], "a previsão aparece em inglês")
			await foto("en_rag_01_previsao")
			await toque(KEY_2)
		if i == 3:
			conferir("Cut into passages" in jogo.estado_do_jogo()["dica"], "a dica do desafio aparece em inglês")
		await espera(2.5)
		await foto("en_rag_%02d" % i)
	jogo.mudar_idioma("pt")
	await espera(1.0)
	conferir(Idioma.atual == "pt" and jogo.jornadas["ia-rag"]["titulo"] == "RAG: a prova com consulta", "voltar ao português restaura os textos")
	await foto("pt_de_volta")
	await _testar_recomecar_e_assistente()


## R recomeça o exercício da estação. F1 abre o assistente, e com ele aberto o jogo não anda.
func _testar_recomecar_e_assistente() -> void:
	var mundo: Node = jogo.jornada.mundo
	var inicial: int = mundo.co_sel
	await toque(KEY_RIGHT if inicial == 0 else KEY_LEFT)
	conferir(mundo.co_sel != inicial, "no corte, as setas trocam o tamanho escolhido")
	await toque(KEY_R)
	await espera(1.0)
	mundo = jogo.jornada.mundo
	conferir(jogo.jornada.indice == 3 and mundo.co_sel == inicial, "R recomeça o exercício na mesma estação")
	conferir(jogo.jornada.em_desafio(), "depois do R, o desafio está valendo de novo")
	await foto("pt_recomecado")
	await toque(KEY_F1)
	conferir(jogo.assistente.aberto, "F1 abre o assistente")
	await espera(0.5)
	tecla(KEY_RIGHT, true)
	await espera(1.0)
	tecla(KEY_RIGHT, false)
	conferir(jogo.jornada.indice == 3 and jogo.jornada.mundo.co_sel == inicial, "com o assistente aberto, as teclas não mexem no jogo")
	await foto("assistente")
	await toque(KEY_F1)
	conferir(not jogo.assistente.aberto, "F1 fecha o assistente")


## A tecla da resposta certa, ou de uma errada, do quiz (ou da revisão) que está na tela.
func _tecla_quiz(certa: bool) -> Key:
	var q: Dictionary = jogo.jornada.definicao[jogo.quiz_etapa]
	var c: int = int(q["correta"])
	var indice: int = c if certa else (c + 1) % q["opcoes"].size()
	return (KEY_1 + indice) as Key


## O planeta da 4ª edição: pousa, confere os 28 portais e joga o portal 1 inteiro.
func _visitar_livro_4() -> void:
	if jogo.estado == "jornada":
		jogo.voltar_do_tema(false)
	if jogo.estado == "superficie":
		jogo.decolar()
	await espera(0.5)
	jogo.pousar(jogo.cosmos.planeta_por_id(16))
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["estado"] == "superficie" and jogo.superficie.temas.size() == 28, "pousa no planeta da 4ª edição, com 28 portais")
	await foto("livro4_superficie")
	await _jogar_livro4_portal_1()
	await _jogar_livro4_portal_2()
	await toque(KEY_ESCAPE)
	conferir(await ate_que(func(e): return e["estado"] == "cosmos", 10.0), "decola do planeta da 4ª edição")


func _jogar_livro4_portal_1() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap01", "na 4ª edição, o destino é o portal 1")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap01", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 1 da 4ª edição")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap01" and e["estado"] == "jornada", 10.0), "o portal 1 da 4ª edição abre")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 1 da 4ª edição toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(absf(mundo.total_pe(5) - 16.64) < 0.01 and absf(mundo.total_pe(4) - 16.71) < 0.01, "na entrega, pensar 4 ou 5 minutos dá a menor espera")
	await foto("q00")
	for i in range(1, 15):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 1 da 4ª edição" % i)
		await espera(1.0)
		match i:
			1:
				conferir("aplicativo de mapas" in jogo.estado_do_jogo()["dica"], "a previsão do aplicativo de mapas aparece")
				await toque(KEY_4)
			3:
				await _jogar_pensar(mundo)
			4:
				conferir("rodapé" in jogo.estado_do_jogo()["dica"] and not mundo._midas_botoes.visible, "a previsão de Midas aparece, com os botões escondidos")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._midas_botoes.visible, "depois da previsão, os botões de desfazer e pausar aparecem")
			6:
				await _jogar_duvida(mundo)
			7:
				conferir("certeza absoluta" in jogo.estado_do_jogo()["dica"], "a previsão do botão de desligar aparece")
				await toque(KEY_2)
			10:
				await _jogar_linha(mundo)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("q%02d" % i)
	conferir("modelo padrão precisa mudar" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 1 da 4ª edição aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada explica o erro")
	await toque(_tecla_quiz(true))
	conferir("quatro salas" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão das quatro salas da 3ª edição")
	await foto("q14_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 1 da 4ª edição")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("16:cap01"), "ao terminar, o portal 1 da 4ª edição fica concluído")
	await espera(1.0)
	await foto("q_superficie")


func _jogar_pensar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.pe_t == 0, "a entrega começa com 0 minutos pensando")
	await toque(KEY_ENTER)
	conferir("Pensou pouco" in jogo.estado_do_jogo()["dica"], "sem pensar, o jogo explica que a rota ficou longa")
	for k in 7:
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(mundo.pe_t == 7 and "Pensou demais" in jogo.estado_do_jogo()["dica"], "pensando 7 minutos, o jogo explica que pensou demais")
	await foto("q03_demais")
	await toque(KEY_LEFT)
	await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "pensando 5 minutos, a entrega é a mais rápida")
	await espera(0.8)
	await foto("q03_fim")


func _jogar_duvida(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.du_sel == 0, "a sala começa pelo papel de bala")
	await toque(KEY_3)
	conferir("cansa o dono" in jogo.estado_do_jogo()["dica"], "perguntar sobre o papel de bala explica que cansa o dono")
	await toque(KEY_1)
	conferir(mundo.du_estado[0] == 0 and mundo.du_sel == 1, "o papel de bala vai para o lixo")
	await toque(KEY_DOWN)
	await toque(KEY_ENTER)
	conferir(mundo.du_estado[1] == 1, "com ↓ e Enter, as chaves vão para a mesa")
	await toque(KEY_1)
	conferir(mundo.du_estado[2] == -1 and "Na dúvida, pergunte" in jogo.estado_do_jogo()["dica"], "jogar fora o desenho não vale e explica por quê")
	await foto("q06_erro")
	await toque(KEY_3)
	conferir(mundo.du_estado[2] == 1 and "minha filha" in jogo.estado_do_jogo()["dica"], "perguntando, o dono pede para guardar o desenho")
	await toque(KEY_1)
	await toque(KEY_3)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "com a sala arrumada, o desafio termina")
	await espera(0.8)
	await foto("q06_fim")


func _jogar_linha(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and not mundo.linha_certa(), "a linha do tempo começa fora de ordem")
	await toque(KEY_UP)
	conferir("1943" in jogo.estado_do_jogo()["dica"] and "vai aqui" in jogo.estado_do_jogo()["dica"], "conferir cedo mostra a ficha mais antiga fora do lugar, o ano dela e onde ela vai")
	conferir(mundo.li_cursor == mundo.li_ordem.find(0) and mundo._li_alvo_marca.visible, "o cursor pula para a ficha fora do lugar, e a marca mostra o destino")
	await foto("q10_inicio")
	for alvo in mundo.li_ordem.size():
		var p: int = mundo.li_ordem.find(alvo)
		while mundo.li_cursor != p:
			await toque(KEY_RIGHT if mundo.li_cursor < p else KEY_LEFT)
		await toque(KEY_ENTER)
		while mundo.li_cursor > alvo:
			await toque(KEY_LEFT)
		await toque(KEY_ENTER)
		if alvo == 0:
			conferir("lugar certo" in jogo.estado_do_jogo()["dica"] and not mundo._li_alvo_marca.visible, "soltando a ficha no destino, o jogo confirma e o ano aparece")
		if alvo == 3:
			await foto("q10_meio")
	conferir(mundo.linha_certa(), "as fichas ficam em ordem, de 1943 a 2022")
	await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "conferindo a linha certa, o desafio termina")
	await espera(0.8)
	await foto("q10_fim")


## Portal 2 da 4ª edição: o cortador de grama, a neblina e as rotas.
func _jogar_livro4_portal_2() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap02", "depois do portal 1, o destino é o portal 2 da 4ª edição")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap02", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 2 da 4ª edição")
	await espera(0.3)
	await toque(KEY_ENTER)
	conferir(await ate_que(func(e): return e["tema"] == "cap02" and e["estado"] == "jornada", 10.0), "o portal 2 da 4ª edição abre")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 2 da 4ª edição toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.plano_escolhido([true, true, true, false]) == mundo.PLANO_CERTO and mundo.plano_escolhido([true, true, true, true]) != mundo.PLANO_CERTO, "só a nota sem o bônus leva o cortador ao plano certo")
	conferir(absf(mundo.media_ro(0) - 23.0) < 0.01 and absf(mundo.chance_no_horario(1) - 1.0) < 0.01, "a avenida tem média de 23 min, e a ponte sempre chega a tempo")
	await foto("r00")
	for i in range(1, 15):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 2 da 4ª edição" % i)
		await espera(1.0)
		match i:
			1:
				conferir("câmera de um carro" in jogo.estado_do_jogo()["dica"], "a previsão da tabela aparece")
				await toque(KEY_3)
			3:
				await _jogar_cortador(mundo)
			5:
				conferir("primeiro passo" in jogo.estado_do_jogo()["dica"], "a previsão do primeiro passo aparece")
				await toque(KEY_2)
			8:
				conferir("cantos parecem iguais" in jogo.estado_do_jogo()["dica"] and not mundo._reativo_laco.visible, "a previsão do robô reativo aparece, com o círculo escondido")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._reativo_laco.visible, "depois da previsão, o caminho em círculos aparece")
			9:
				await _jogar_neblina(mundo)
			11:
				await _jogar_rotas(mundo)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("r%02d" % i)
	conferir("de madrugada" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 2 da 4ª edição aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 2 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("rei Midas" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do rei Midas")
	await foto("r14_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 2 da 4ª edição")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("16:cap02"), "ao terminar, o portal 2 da 4ª edição fica concluído")
	await espera(1.0)


func _jogar_cortador(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.co_regras == [true, false, false, false], "a nota do cortador começa só com a grama")
	await toque(KEY_UP)
	conferir(mundo.co_plano == 1 and "canteiro" in jogo.estado_do_jogo()["dica"], "só com a grama, o robô corta as flores e trabalha de madrugada")
	await foto("r03_flores")
	await toque(KEY_2)
	await toque(KEY_3)
	await toque(KEY_4)
	await toque(KEY_UP)
	conferir(mundo.co_plano == 2 and "bônus" in jogo.estado_do_jogo()["dica"], "com o bônus por terminar logo, o robô volta à madrugada")
	await foto("r03_bonus")
	# Desliga o bônus pelas setas e pelo Enter.
	while mundo.co_sel != 3:
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.co_plano == mundo.PLANO_CERTO, "sem o bônus, o robô corta tudo menos as flores, só de dia")
	await espera(0.8)
	await foto("r03_fim")


func _jogar_neblina(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and not mundo.ne_modelo, "a neblina começa com o modelo desligado")
	var caminho: Array[Key] = [KEY_UP, KEY_UP, KEY_RIGHT, KEY_RIGHT, KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_RIGHT, KEY_UP, KEY_UP, KEY_RIGHT, KEY_RIGHT]
	for k in 5:
		await toque(caminho[k])
	await foto("r09_sem_modelo")
	for k in range(5, caminho.size()):
		await toque(caminho[k])
	conferir(jogo.estado_do_jogo()["em_desafio"] and "quem lembrou o caminho foi você" in jogo.estado_do_jogo()["dica"] and mundo.ne_passos == 0, "chegar sem o modelo não vale e explica por quê")
	await toque(KEY_ENTER)
	conferir(mundo.ne_modelo, "Enter liga o modelo do mundo")
	for k in 7:
		await toque(caminho[k])
	conferir(mundo.ne_lembradas.size() > 8, "com o modelo, o robô lembra as casas que viu")
	await foto("r09_modelo")
	for k in range(7, caminho.size()):
		await toque(caminho[k])
	conferir(not jogo.estado_do_jogo()["em_desafio"], "com o modelo ligado, chegar à recarga resolve o desafio")
	await espera(0.8)
	await foto("r09_fim")


func _jogar_rotas(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ro_passageiro == 0, "as rotas começam com a Ana")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(mundo.ro_passageiro == 0 and "23" in jogo.estado_do_jogo()["dica"], "a ponte para a Ana não vale e mostra a média da avenida")
	await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir(mundo.ro_passageiro == 1, "a avenida é a melhor para a Ana")
	await toque(KEY_ENTER)
	conferir(mundo.ro_passageiro == 1 and "9 de cada 10" in jogo.estado_do_jogo()["dica"], "a avenida para o Bruno não vale: ele perde o voo 1 vez em 10")
	await foto("r11_bruno")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "a ponte é a melhor para o Bruno")
	await espera(0.8)
	await foto("r11_fim")


## Portal 15 da 3ª edição: o guarda-chuva, Viterbi e as partículas.
func _jogar_portal_15() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap15", "depois do portal 14, o destino é o portal 15")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap15", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 15")
	await espera(0.3)
	await toque(KEY_ENTER)
	await _percorrer_portal_15()


func _percorrer_portal_15() -> void:
	conferir(await ate_que(func(e): return e["tema"] == "cap15" and e["estado"] == "jornada", 10.0), "o portal 15 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 15 toca")
	var mundo: Node = jogo.jornada.mundo
	var f: Array = mundo.filtragem()
	conferir(absf(f[0] - 0.818) < 0.001 and absf(f[1] - 0.883) < 0.001, "a filtragem dá 0,818 e 0,883, como no livro")
	conferir(mundo.melhor_caminho() == [1, 1, 0, 1, 1], "Viterbi: chuva, chuva, sem chuva, chuva, chuva")
	await foto("v00")
	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 15" % i)
		await espera(1.0)
		match i:
			4:
				await _jogar_guarda(mundo)
			5:
				conferir("daqui a 20 dias" in jogo.estado_do_jogo()["dica"] and not mundo._prever_curva.visible, "a previsão do futuro aparece, com a curva escondida")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._prever_curva.visible, "depois da previsão, a curva que vai para 50% aparece")
			7:
				await _jogar_viterbi(mundo)
			9:
				conferir("sensor, mais confiável" in jogo.estado_do_jogo()["dica"], "a previsão do filtro de Kalman aparece")
				await toque(KEY_2)
			12:
				conferir("duas leituras zero" in jogo.estado_do_jogo()["dica"], "a previsão do sensor que mente aparece")
				await toque(KEY_1)
			13:
				await _jogar_particulas(mundo)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("v%02d" % i)
	conferir("choveu no dia 1" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 15 aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 15 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("portal 14" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 14")
	await foto("v16_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 15")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap15"), "ao terminar, o portal 15 fica concluído")
	await espera(1.0)


func _jogar_guarda(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.gu_dia == 0 and mundo.gu_palpite == 50, "o guarda começa no dia 1, com palpite de 50%")
	await toque(KEY_ENTER)
	conferir(mundo.gu_dia == 0 and "4,5 vezes" in jogo.estado_do_jogo()["dica"], "50% no dia 1 não vale e explica o peso do guarda-chuva")
	await foto("v04_erro")
	var alvos := [80, 90, 20, 70, 90]
	for d in 5:
		while mundo.gu_palpite != alvos[d]:
			await toque(KEY_RIGHT if mundo.gu_palpite < alvos[d] else KEY_LEFT)
		await toque(KEY_ENTER)
		if d == 2:
			await foto("v04_meio")
	conferir(not jogo.estado_do_jogo()["em_desafio"], "com palpites perto da conta nos cinco dias, o desafio termina")
	await espera(0.8)
	await foto("v04_fim")


func _jogar_viterbi(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.vi_caminho.is_empty(), "a história começa vazia")
	for k in 5:
		await toque(KEY_UP)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "dia 3" in jogo.estado_do_jogo()["dica"], "chuva todos os dias não é a mais provável, e a pista aponta o dia 3")
	await foto("v07_erro")
	for k in 3:
		await toque(KEY_LEFT)
	await toque(KEY_DOWN)
	await toque(KEY_UP)
	await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "chuva, chuva, sem chuva, chuva, chuva resolve o desafio")
	await espera(0.8)
	await foto("v07_fim")


func _jogar_particulas(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.pa_passos == 0, "as partículas começam espalhadas")
	await foto("v13_inicio")
	var guarda := 0
	while jogo.estado_do_jogo()["em_desafio"] and guarda < 25:
		await toque(KEY_RIGHT)
		guarda += 1
		if guarda == 2:
			await foto("v13_meio")
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.perto_do_robo() >= 0.8, "andando, a nuvem de partículas encontra o robô (%d passos)" % mundo.pa_passos)
	await espera(0.8)
	await foto("v13_fim")


## Portal 16 da 3ª edição: a bomba de dinheiro, Allais e a dominância.
func _jogar_portal_16() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap16", "depois do portal 15, o destino é o portal 16")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap16", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 16")
	await espera(0.3)
	await toque(KEY_ENTER)
	await _percorrer_portal_16()


func _percorrer_portal_16() -> void:
	conferir(await ate_que(func(e): return e["tema"] == "cap16" and e["estado"] == "jornada", 10.0), "o portal 16 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 16 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.coerente([0, 0]) and mundo.coerente([1, 1]) and not mundo.coerente([1, 0]), "Allais: só A com C ou B com D são coerentes")
	conferir(mundo.dominado(2) and mundo.dominado(4) and mundo.dominado(5) and not mundo.dominado(0), "os locais S3, S5 e S6 são dominados, e S1 não")
	await foto("u00")
	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 16" % i)
		await espera(1.0)
		match i:
			3:
				await _jogar_bomba(mundo)
			6:
				conferir("mil dólares na metade" in jogo.estado_do_jogo()["dica"] and not mundo._dinheiro_depois.visible, "a previsão do equivalente de certeza aparece")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._dinheiro_depois.visible, "depois da previsão, aparece o prêmio de seguro")
			7:
				conferir("30 fundos" in jogo.estado_do_jogo()["dica"], "a previsão da maldição do otimizador aparece")
				await toque(KEY_2)
			8:
				await _jogar_allais(mundo)
			11:
				await _jogar_dominancia(mundo)
			13:
				conferir("sondagem do bloco 3" in jogo.estado_do_jogo()["dica"], "a previsão do valor da informação aparece")
				await toque(KEY_2)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("u%02d" % i)
	conferir("paradoxo de Allais" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 16 aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 16 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("portal 15" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 15")
	await foto("u16_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 16")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap16"), "ao terminar, o portal 16 fica concluído")
	await espera(1.0)


func _jogar_bomba(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.bo_item == "Bicicleta" and mundo.bo_centavos == 0, "o agente começa com a bicicleta e sem pagar nada")
	await toque(KEY_2)
	conferir(mundo.bo_centavos == 0 and "recusa" in jogo.estado_do_jogo()["dica"], "oferecer o patinete primeiro é recusado e explica a preferência")
	await foto("u03_recusa")
	await toque(KEY_3)
	await toque(KEY_2)
	conferir(mundo.bo_centavos == 2 and mundo.bo_item == "Patinete", "skate e depois patinete: dois centavos")
	# A última troca, pelas setas e Enter.
	while mundo.bo_sel != 0:
		await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.bo_centavos == 3, "de volta à bicicleta, o agente pagou três centavos")
	await espera(0.8)
	await foto("u03_fim")


func _jogar_allais(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.al_passo == 0, "Allais começa na primeira escolha")
	await toque(KEY_2)
	await toque(KEY_1)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "como a maioria das pessoas" in jogo.estado_do_jogo()["dica"], "B e C não são coerentes, e o jogo explica por quê")
	await foto("u08_erro")
	await toque(KEY_DOWN)
	await toque(KEY_ENTER)
	await toque(KEY_2)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "B e D são coerentes e resolvem o desafio")
	await espera(0.8)
	await foto("u08_fim")


func _jogar_dominancia(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.do_sel == 0, "a dominância começa no S1")
	await toque(KEY_ENTER)
	conferir(mundo.do_descartados.is_empty() and "Ele fica" in jogo.estado_do_jogo()["dica"], "descartar o S1 não vale e explica por quê")
	await foto("u11_erro")
	for alvo in [2, 4, 5]:
		while mundo.do_sel != alvo:
			await toque(KEY_RIGHT)
		await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.do_descartados.size() == 3, "descartando S3, S5 e S6, sobra a fronteira")
	await espera(0.8)
	await foto("u11_fim")


## Portal 17 da 3ª edição: o custo de viver, a iteração de valor e o jogo repetido.
func _jogar_portal_17() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap17", "depois do portal 16, o destino é o portal 17")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap17", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 17")
	await espera(0.3)
	await toque(KEY_ENTER)
	await _percorrer_portal_17()


func _percorrer_portal_17() -> void:
	conferir(await ate_que(func(e): return e["tema"] == "cap17" and e["estado"] == "jornada", 10.0), "o portal 17 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 17 toca")
	var mundo: Node = jogo.jornada.mundo
	var U: Dictionary = mundo.utilidades(-0.04)
	conferir(absf(U[Vector2i(1, 1)] - 0.705) < 0.001 and absf(U[Vector2i(3, 3)] - 0.918) < 0.001, "as utilidades do mundo 4 por 3 batem com o livro (0,705 e 0,918)")
	conferir(mundo.politica(U)[Vector2i(3, 1)] == "E", "com −0,04, a política dá a volta longa em (3,1)")
	await foto("t00")
	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 17" % i)
		await espera(1.0)
		match i:
			2:
				conferir("Cada passo custa só 0,04" in jogo.estado_do_jogo()["dica"] and not mundo._politica_depois.visible, "a previsão da política aparece, com as setas escondidas")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._politica_depois.visible, "depois da previsão, as setas da política aparecem")
			3:
				await _jogar_custo(mundo)
			6:
				await _jogar_iteracao(mundo)
			11:
				conferir("Alice só pensa" in jogo.estado_do_jogo()["dica"], "a previsão do dilema do prisioneiro aparece")
				await toque(KEY_2)
			12:
				await _jogar_repetido(mundo)
			13:
				conferir("segundo preço" in jogo.estado_do_jogo()["dica"], "a previsão do leilão de Vickrey aparece")
				await toque(KEY_2)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("t%02d" % i)
	conferir("volta longa" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 17 aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 17 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("portal 16" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 16")
	await foto("t16_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 17")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap17"), "ao terminar, o portal 17 fica concluído")
	await espera(1.0)


func _jogar_custo(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.cu_feitas.is_empty(), "o custo de viver começa em −0,04, sem tarefas feitas")
	for k in 2:
		await toque(KEY_LEFT)
	conferir(mundo.cu_feitas.has("atalho"), "com o passo mais caro, o robô pega o atalho")
	await foto("t03_atalho")
	while mundo.cu_indice > 0:
		await toque(KEY_LEFT)
	conferir(mundo.cu_feitas.has("pular"), "com a vida muito ruim, o robô pula no −1")
	await foto("t03_pular")
	while jogo.estado_do_jogo()["em_desafio"] and mundo.cu_indice < mundo.RECOMPENSAS.size() - 1:
		await toque(KEY_RIGHT)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.cu_feitas.has("feliz"), "com a vida boa, o robô nunca sai, e as três tarefas terminam o desafio")
	await espera(0.8)
	await foto("t03_fim")


func _jogar_iteracao(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.it_rodada == 0, "a iteração de valor começa na rodada 0")
	for k in 3:
		await toque(KEY_ENTER)
	await toque(KEY_UP)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "ainda vai mudar" in jogo.estado_do_jogo()["dica"], "parar cedo demais não vale e aponta a seta que vai mudar")
	await foto("t06_cedo")
	var guarda := 0
	while mundo.politica(mundo.it_U) != mundo.politica(mundo.utilidades(-0.04)) and guarda < 40:
		await toque(KEY_ENTER)
		guarda += 1
	conferir(mundo.it_rodada == 12, "a política fica ótima na rodada 12 (%d)" % mundo.it_rodada)
	await toque(KEY_UP)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "parar com as setas certas resolve o desafio")
	await espera(0.8)
	await foto("t06_fim")


func _jogar_repetido(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.re_rodada == 0, "o jogo repetido começa na rodada 1")
	await toque(KEY_2)
	await toque(KEY_1)
	conferir(mundo.re_rodada == 0 and "Recomeçando" in jogo.estado_do_jogo()["dica"], "trair cedo e voltar a cooperar passa de 6 anos, e o jogo explica o olho por olho")
	await foto("t12_erro")
	for k in 5:
		await toque(KEY_1)
	await foto("t12_meio")
	await toque(KEY_DOWN)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.re_alice == 5, "cinco rodadas caladas e a traição na última dão 5 anos")
	await espera(0.8)
	await foto("t12_fim")


## Portal 18 da 3ª edição: a árvore de decisão, o grau do polinômio e a linha do perceptron.
func _jogar_portal_18() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap18", "depois do portal 17, o destino é o portal 18")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap18", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 18")
	await espera(0.3)
	await toque(KEY_ENTER)
	await _percorrer_portal_18()


func _percorrer_portal_18() -> void:
	conferir(await ate_que(func(e): return e["tema"] == "cap18" and e["estado"] == "jornada", 10.0), "o portal 18 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 18 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(absf(mundo.ganho(mundo.CLIENTES, mundo.NOITES) - 0.541) < 0.001 and mundo.ganho(8, mundo.NOITES) < 0.001, "o ganho de Clientes é 0,541 e o de Tipo é zero, como no livro")
	await foto("s00")
	for i in range(1, 18):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 18" % i)
		await espera(1.0)
		match i:
			4:
				conferir("10 atributos de sim ou não" in jogo.estado_do_jogo()["dica"] and not mundo._expressividade_depois.visible, "a previsão das funções aparece, com a resposta escondida")
				await toque(KEY_3)
				await espera(0.5)
				conferir(mundo._expressividade_depois.visible, "depois da previsão, aparece o 10 elevado a 308")
			6:
				await _jogar_arvore(mundo)
			8:
				await _jogar_grau(mundo)
			11:
				await _jogar_separar(mundo)
			14:
				conferir("Cinco classificadores" in jogo.estado_do_jogo()["dica"], "a previsão do comitê aparece")
				await toque(KEY_2)
			15:
				conferir("10 milhões de palavras" in jogo.estado_do_jogo()["dica"], "a previsão dos dados aparece")
				await toque(KEY_2)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("s%02d" % i)
	conferir("grau 6" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 18 aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 18 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("portal 17" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 17")
	await foto("s17_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 18")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap18"), "ao terminar, o portal 18 fica concluído")
	await espera(1.0)


func _jogar_arvore(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ar_passo == 0, "a árvore começa pela pergunta da raiz")
	while mundo._candidatos_ar()[mundo.ar_sel] != 8:
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(mundo.ar_passo == 0 and "meio a meio" in jogo.estado_do_jogo()["dica"], "Tipo na raiz não vale: ganho zero")
	await foto("s06_tipo")
	while mundo._candidatos_ar()[mundo.ar_sel] != mundo.CLIENTES:
		await toque(KEY_LEFT)
	await foto("s06_clientes")
	await toque(KEY_ENTER)
	conferir(mundo.ar_passo == 1, "Clientes na raiz vale, e vem o ramo Cheio")
	while mundo._candidatos_ar()[mundo.ar_sel] != 3:
		await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "Faminto no ramo Cheio termina a árvore")
	await espera(0.8)
	await foto("s06_fim")


func _jogar_grau(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.gr_grau == 0, "o polinômio começa no grau 0")
	for k in 6:
		await toque(KEY_RIGHT)
	await foto("s08_grau6")
	await toque(KEY_ENTER)
	conferir(mundo.gr_grau == 6 and "decorar o ruído" in jogo.estado_do_jogo()["dica"], "o grau 6 não vale e explica a superadaptação")
	for k in 5:
		await toque(KEY_LEFT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.gr_grau == 1, "o grau 1 tem o menor erro na validação")
	await espera(0.8)
	await foto("s08_fim")


func _jogar_separar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.se_fase == 0, "a linha começa no problema do E")
	await toque(KEY_ENTER)
	conferir(mundo.se_fase == 0 and "existe, sim, uma linha" in jogo.estado_do_jogo()["dica"], "dizer que não existe linha para o E não vale")
	for k in 3:
		await toque(KEY_RIGHT)
	await toque(KEY_UP)
	conferir(mundo.se_fase == 1, "girando 45 graus e movendo a linha, o E se separa")
	await foto("s11_xor")
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "para o OU exclusivo, não existe linha, e o desafio termina")
	await espera(0.8)
	await foto("s11_fim")


func _jogar_portal_19() -> void:
	conferir(jogo.estado_do_jogo()["alvo_superficie"] == "cap19", "depois do portal 18, o destino é o portal 19")
	tecla(KEY_F, true)
	await espera(0.8)
	tecla(KEY_F, false)
	tecla(KEY_UP, true)
	tecla(KEY_SHIFT, true)
	var chegou := await ate_que(func(e): return e["perto_superficie"] == "cap19", 30.0)
	tecla(KEY_SHIFT, false)
	tecla(KEY_UP, false)
	conferir(chegou, "seguindo a trilha, o personagem chega ao portal 19")
	await espera(0.3)
	await toque(KEY_ENTER)
	await _percorrer_portal_19()


func _percorrer_portal_19() -> void:
	conferir(await ate_que(func(e): return e["tema"] == "cap19" and e["estado"] == "jornada", 10.0), "o portal 19 abre o capítulo do livro")
	await espera(1.5)
	conferir(jogo.estado_do_jogo()["narrador_tocando"], "a narração do portal 19 toca")
	var mundo: Node = jogo.jornada.mundo
	conferir(mundo.cobertura([]) == Vector2i(12, 388), "a família tem 12 pares de avô e 388 errados, como no livro")
	await foto("t00")
	for i in range(1, 17):
		tecla(KEY_RIGHT, true)
		var chegou_parada := await ate_que(func(e): return e["indice"] == i, 40.0)
		tecla(KEY_RIGHT, false)
		if not chegou_parada:
			conferir(false, "o jogador chega à parada %d do portal 19" % i)
		await espera(1.0)
		match i:
			2:
				await _jogar_esticar(mundo)
			3:
				await _jogar_versoes(mundo)
			5:
				conferir("viajante conclui" in jogo.estado_do_jogo()["dica"] and not mundo._viajante_depois.visible, "a previsão do viajante aparece, com a resposta escondida")
				await toque(KEY_2)
				await espera(0.5)
				conferir(mundo._viajante_depois.visible, "depois da previsão, aparece o que o país determina")
			8:
				conferir("velocidade" in jogo.estado_do_jogo()["dica"] and not mundo._custo_depois.visible, "a previsão das regras aparece, com a resposta escondida")
				await toque(KEY_2)
			10:
				await _jogar_cobre(mundo)
			12:
				await _jogar_avo(mundo)
			_:
				await espera(2.0)
		await espera(0.8)
		await foto("t%02d" % i)
	conferir("casa verde" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "o quiz do portal 19 aparece")
	await toque(_tecla_quiz(false))
	conferir(jogo.estado_do_jogo()["quiz_pendente"] and "Ainda não." in jogo.estado_do_jogo()["dica"], "a resposta errada do portal 19 explica o erro")
	await toque(_tecla_quiz(true))
	conferir("portal 18" in jogo.estado_do_jogo()["dica"] and jogo.estado_do_jogo()["quiz_pendente"], "depois do quiz, vem a revisão do portal 18")
	await foto("t16_revisao")
	await toque(_tecla_quiz(true))
	conferir(not jogo.estado_do_jogo()["quiz_pendente"], "a resposta certa libera a saída do portal 19")
	await espera(0.3)
	tecla(KEY_RIGHT, true)
	var voltou := await ate_que(func(e): return e["estado"] == "superficie", 15.0)
	tecla(KEY_RIGHT, false)
	conferir(voltou and jogo.estado_do_jogo()["temas_feitos"].has("15:cap19"), "ao terminar, o portal 19 fica concluído")
	await espera(1.0)


func _toques(codigo: Key, vezes: int) -> void:
	for _i in vezes:
		await toque(codigo)


func _jogar_esticar(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.aj_vistos == 1, "a hipótese começa com um exemplo")
	await toque(KEY_ENTER)
	conferir(mundo.aj_vistos == 2 and "Generalize" in jogo.estado_do_jogo()["dica"], "chega um falso negativo")
	await toque(KEY_ENTER)
	conferir(mundo.aj_vistos == 2 and "falso negativo" in jogo.estado_do_jogo()["dica"], "sem consertar, o teste explica o falso negativo")
	await foto("t02_falso_negativo")
	await toque(KEY_RIGHT)
	await _toques(KEY_UP, 2)
	await toque(KEY_ENTER)
	conferir(mundo.aj_vistos == 3 and "Especialize" in jogo.estado_do_jogo()["dica"], "esticando a direita, chega um falso positivo")
	await _toques(KEY_RIGHT, 2)
	await toque(KEY_DOWN)
	await toque(KEY_ENTER)
	conferir(mundo.aj_vistos == 4, "cortando em cima, o falso positivo sai")
	await toque(KEY_RIGHT)
	await toque(KEY_DOWN)
	await toque(KEY_ENTER)
	conferir(mundo.aj_vistos == 5, "cortando a esquerda, chega o último exemplo")
	await _toques(KEY_RIGHT, 2)
	await toque(KEY_UP)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.aj_ret == [2, 5, 0, 3], "a hipótese final concorda com os cinco exemplos")


func _perguntar_casa(mundo: Node, casa: Vector2i) -> void:
	while mundo.ve_cursor.x != casa.x:
		await toque(KEY_RIGHT if mundo.ve_cursor.x < casa.x else KEY_LEFT)
	while mundo.ve_cursor.y != casa.y:
		await toque(KEY_UP if mundo.ve_cursor.y < casa.y else KEY_DOWN)
	await toque(KEY_ENTER)


func _jogar_versoes(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.ve_hipoteses.size() == 108, "o espaço de versões começa com 108 retângulos")
	await foto("t03_inicio")
	await toque(KEY_ENTER)
	conferir(mundo.ve_hipoteses.size() == 108 and "todas já dizem sim" in jogo.estado_do_jogo()["dica"], "perguntar uma casa verde não elimina nada")
	await _perguntar_casa(mundo, Vector2i(3, 1))
	conferir(mundo.ve_hipoteses.size() == 54, "uma boa pergunta corta o espaço ao meio")
	await _perguntar_casa(mundo, Vector2i(2, 0))
	await _perguntar_casa(mundo, Vector2i(1, 3))
	await foto("t03_meio")
	await _perguntar_casa(mundo, Vector2i(0, 1))
	await _perguntar_casa(mundo, Vector2i(1, 4))
	conferir(jogo.estado_do_jogo()["em_desafio"], "com 3 hipóteses, o desafio continua")
	await _perguntar_casa(mundo, Vector2i(4, 1))
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.ve_hipoteses == [[1, 3, 1, 3]], "seis boas perguntas acham a hipótese certa")


func _jogar_cobre(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"], "o desafio do cobre começa")
	await toque(KEY_RIGHT)
	await toque(KEY_UP)
	await toque(KEY_ENTER)
	conferir("Falta uma coluna" in jogo.estado_do_jogo()["dica"], "só a temperatura deixa um conflito")
	await foto("t10_conflito")
	await _toques(KEY_RIGHT, 2)
	await toque(KEY_UP)
	await toque(KEY_ENTER)
	conferir(mundo.co_nova and "coincidência" in jogo.estado_do_jogo()["dica"], "tamanho e temperatura explicam as seis, e a sétima amostra desfaz a coincidência")
	await foto("t10_coincidencia")
	await toque(KEY_LEFT)
	await toque(KEY_UP)
	await toque(KEY_ENTER)
	conferir(jogo.estado_do_jogo()["em_desafio"] and "menos colunas" in jogo.estado_do_jogo()["dica"], "três colunas explicam, mas não são o menor grupo")
	await toque(KEY_RIGHT)
	await toque(KEY_UP)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"], "material e temperatura resolvem o desafio")


func _jogar_avo(mundo: Node) -> void:
	conferir(jogo.estado_do_jogo()["em_desafio"] and mundo.av_passo == 0, "a regra do avô começa vazia")
	await toque(KEY_ENTER)
	conferir(mundo.av_passo == 0 and "perde pares certos" in jogo.estado_do_jogo()["dica"], "ser mãe perde os pares certos")
	await _toques(KEY_RIGHT, 2)
	await toque(KEY_ENTER)
	conferir(mundo.av_passo == 0 and "228" in jogo.estado_do_jogo()["dica"], "pai ou mãe aceita 228 errados, e existe condição melhor")
	await foto("t12_quase")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(mundo.av_passo == 1 and "108" in jogo.estado_do_jogo()["dica"], "ser pai de Z deixa 108 errados")
	await _toques(KEY_RIGHT, 2)
	await toque(KEY_ENTER)
	conferir(mundo.av_passo == 1 and "4 de 12" in jogo.estado_do_jogo()["dica"], "só o pai na segunda condição perde avôs")
	await toque(KEY_RIGHT)
	await toque(KEY_ENTER)
	conferir(not jogo.estado_do_jogo()["em_desafio"] and mundo.cobertura(mundo._regra_av(false)) == Vector2i(12, 0), "a regra final aceita os 12 avôs e nenhum errado")

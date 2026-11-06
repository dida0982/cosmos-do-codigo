class_name Assistente
extends CanvasLayer
## Chat de ajuda: a pessoa pergunta por texto ou pela voz e o assistente responde por texto.
## O botão de alto-falante lê a resposta em voz alta. No modo conversa, ele fala e volta a ouvir sozinho.
## Quem responde é o servidor local em ferramentas/assistente (Ollama, Whisper e Kokoro, todos gratuitos).

signal mudou_aberto(aberto: bool)

const SERVIDOR := "http://127.0.0.1:8765"
const LIMIAR_VOZ := 0.025       # volume que conta como fala
const SILENCIO_FIM := 1.3       # segundos de silêncio depois da fala para encerrar
const ESPERA_MAXIMA := 8.0      # no modo conversa, desiste de ouvir se ninguém falar
const FALA_MAXIMA := 25.0

var aberto := false
var pode_ligar := true     # o teste automático não liga o servidor
var contexto := Callable()      # devolve {jornada, estacao} ou {lugar}
var _botao_abrir := Button.new()
var _painel := PanelContainer.new()
var _lista := VBoxContainer.new()
var _rolagem := ScrollContainer.new()
var _entrada := LineEdit.new()
var _botao_mic := Button.new()
var _botao_enviar := Button.new()
var _botao_conversa := Button.new()
var _situacao: Label
var _historico: Array = []
var _ocupado := false
var _conversa := false
var _servidor_ok := false
var _tentou_ligar := false
var _consultando := false
var _ultima_consulta := -10.0

# Microfone
var _mic := AudioStreamPlayer.new()
var _captura: AudioEffectCapture
var _gravando := false
var _audio := PackedByteArray()
var _ouviu_fala := false
var _silencio := 0.0
var _tempo_gravando := 0.0

# Voz
var _voz := AudioStreamPlayer.new()
var _falando_botao: Button


func _ready() -> void:
	layer = 6
	_montar_botao()
	_montar_painel()
	_preparar_microfone()
	add_child(_voz)
	_voz.finished.connect(_ao_terminar_de_falar)
	_painel.visible = false


func _estilo(cor: Color, borda := Color(1, 1, 1, 0.3), raio := 10, margem := 10) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = cor
	e.border_color = borda
	e.set_border_width_all(1)
	e.set_corner_radius_all(raio)
	e.set_content_margin_all(margem)
	return e


func _estilizar(b: Button, tamanho := 16) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", Kit.fonte(true))
	b.add_theme_font_size_override("font_size", tamanho)
	b.add_theme_stylebox_override("normal", _estilo(Color(0.1, 0.13, 0.25, 0.92), Color(1, 1, 1, 0.3), 8, 8))
	b.add_theme_stylebox_override("hover", _estilo(Color(0.2, 0.25, 0.42, 0.95), Color(1, 1, 1, 0.3), 8, 8))
	b.add_theme_stylebox_override("pressed", _estilo(Color(0.2, 0.25, 0.42, 0.95), Color(1, 1, 1, 0.3), 8, 8))
	b.add_theme_stylebox_override("disabled", _estilo(Color(0.07, 0.08, 0.14, 0.8), Color(1, 1, 1, 0.12), 8, 8))


func _texto(tamanho: int, cor := Color.WHITE, forte := false) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Kit.fonte(forte))
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _montar_botao() -> void:
	_estilizar(_botao_abrir, 15)
	_botao_abrir.text = "Assistente (F1)"
	_botao_abrir.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_botao_abrir.offset_left = -160
	_botao_abrir.offset_right = -18
	_botao_abrir.offset_top = -142
	_botao_abrir.offset_bottom = -100
	_botao_abrir.pressed.connect(func(): mostrar(true))
	add_child(_botao_abrir)


func _montar_painel() -> void:
	_painel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_painel.offset_left = -440
	_painel.offset_right = -14
	_painel.offset_top = 70
	_painel.offset_bottom = -110
	_painel.add_theme_stylebox_override("panel", _estilo(Color(0.03, 0.04, 0.11, 0.95), Color("#8fe3ff"), 14, 14))
	_painel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	_painel.add_child(coluna)

	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var titulo := _texto(22, Color.WHITE, true)
	titulo.text = "Assistente"
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	var fechar := Button.new()
	_estilizar(fechar, 15)
	fechar.text = "✕"
	fechar.tooltip_text = "Fechar (F1 ou Esc)"
	fechar.pressed.connect(func(): mostrar(false))
	topo.add_child(fechar)

	_situacao = _texto(14, Color("#c9d0e6"))
	coluna.add_child(_situacao)

	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(_rolagem)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 10)
	_rolagem.add_child(_lista)

	_entrada.placeholder_text = "Escreva sua dúvida e aperte Enter"
	_entrada.add_theme_font_override("font", Kit.fonte(false))
	_entrada.add_theme_font_size_override("font_size", 16)
	_entrada.add_theme_stylebox_override("normal", _estilo(Color(0.06, 0.08, 0.17, 1), Color(1, 1, 1, 0.3), 8, 8))
	_entrada.add_theme_stylebox_override("focus", _estilo(Color(0.06, 0.08, 0.17, 1), Color("#8fe3ff"), 8, 8))
	_entrada.max_length = 500
	_entrada.text_submitted.connect(func(_t: String): _enviar())
	coluna.add_child(_entrada)

	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	coluna.add_child(botoes)
	_estilizar(_botao_mic)
	_botao_mic.pressed.connect(_alternar_microfone)
	botoes.add_child(_botao_mic)
	_estilizar(_botao_conversa)
	_botao_conversa.tooltip_text = "Fala a resposta e volta a ouvir sozinho"
	_botao_conversa.pressed.connect(_alternar_conversa)
	botoes.add_child(_botao_conversa)
	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	botoes.add_child(espaco)
	_estilizar(_botao_enviar)
	_botao_enviar.text = "Enviar"
	_botao_enviar.pressed.connect(_enviar)
	botoes.add_child(_botao_enviar)
	_atualizar_botoes()


func _atualizar_botoes() -> void:
	_botao_mic.text = Idioma.t("■ Parar") if _gravando else Idioma.t("🎤 Falar")
	_botao_conversa.text = Idioma.t("Conversa por voz: ligada") if _conversa else Idioma.t("Conversa por voz: desligada")
	_botao_enviar.disabled = _ocupado
	_botao_mic.disabled = _ocupado and not _gravando


func mostrar(abrir: bool) -> void:
	if abrir == aberto:
		return
	aberto = abrir
	_painel.visible = abrir
	_botao_abrir.visible = not abrir
	if abrir:
		_entrada.grab_focus()
		if _lista.get_child_count() == 0:
			_mensagem("assistente", Idioma.t("Oi! Pergunte o que quiser sobre o jogo: os controles, um tema, uma estação ou um conceito que ficou difícil. Pode escrever ou falar."), false)
		_consultar_servidor()
	else:
		_entrada.release_focus()
		_parar_microfone(false)
		_conversa = false
		_voz.stop()
		_atualizar_botoes()
	mudou_aberto.emit(abrir)


func esconder_botao(esconder: bool) -> void:
	_botao_abrir.visible = not esconder and not aberto


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_F1:
		mostrar(not aberto)
		get_viewport().set_input_as_handled()
	elif aberto and event.physical_keycode == KEY_ESCAPE:
		mostrar(false)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	# Com o chat aberto, as teclas não chegam ao jogo.
	if aberto and event is InputEventKey:
		get_viewport().set_input_as_handled()


# ---------- Mensagens ----------

func _mensagem(papel: String, texto: String, guardar := true, fontes: Array = []) -> void:
	var caixa := PanelContainer.new()
	var minha := papel == "voce"
	caixa.add_theme_stylebox_override("panel", _estilo(Color(0.13, 0.17, 0.33, 0.95) if minha else Color(0.06, 0.09, 0.16, 0.95),
		Color(1, 1, 1, 0.18) if minha else Color("#8fe3ff", 0.4), 10, 10))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 6)
	caixa.add_child(coluna)
	var corpo := _texto(16, Color.WHITE)
	corpo.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	corpo.text = texto
	coluna.add_child(corpo)
	if not minha:
		var rodape := HBoxContainer.new()
		coluna.add_child(rodape)
		if not fontes.is_empty():
			var origem := _texto(12, Color("#9aa6c8"))
			origem.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			origem.text = Idioma.t("Fonte: ") + ", ".join(fontes)
			origem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rodape.add_child(origem)
		else:
			var espaco := Control.new()
			espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rodape.add_child(espaco)
		var ouvir := Button.new()
		_estilizar(ouvir, 14)
		ouvir.text = "🔊"
		ouvir.tooltip_text = Idioma.t("Ler em voz alta")
		ouvir.pressed.connect(_falar.bind(texto, ouvir))
		rodape.add_child(ouvir)
	_lista.add_child(caixa)
	if guardar:
		_historico.append({"papel": "assistente" if not minha else "voce", "texto": texto})
	await get_tree().process_frame
	_rolagem.scroll_vertical = int(_rolagem.get_v_scroll_bar().max_value)


func _avisar(texto: String) -> void:
	_situacao.text = texto


# ---------- Servidor ----------

func _consultar_servidor() -> void:
	if _consultando:
		return
	_consultando = true
	_ultima_consulta = Time.get_ticks_msec() / 1000.0
	var pedido := HTTPRequest.new()
	pedido.timeout = 3.0
	add_child(pedido)
	pedido.request_completed.connect(func(resultado: int, codigo: int, _h: PackedStringArray, corpo: PackedByteArray):
		pedido.queue_free()
		_consultando = false
		if resultado == HTTPRequest.RESULT_SUCCESS and codigo == 200:
			var d = JSON.parse_string(corpo.get_string_from_utf8())
			_servidor_ok = d is Dictionary and d.get("pronto", false)
			if _servidor_ok:
				_avisar(Idioma.t("Pronto. Tudo roda neste computador."))
			else:
				_avisar(Idioma.t("Preparando o assistente: ") + str(d.get("fase", "") if d is Dictionary else ""))
		else:
			_servidor_ok = false
			if not _tentou_ligar:
				_ligar_servidor()
			else:
				_avisar(Idioma.t("Ligando o assistente. Na primeira vez, ele baixa os modelos e pode levar alguns minutos."))
	)
	pedido.request(SERVIDOR + "/estado")


func _ligar_servidor() -> void:
	_tentou_ligar = true
	if not pode_ligar:
		_avisar(Idioma.t("Assistente desligado."))
		return
	var bat := ProjectSettings.globalize_path("res://").path_join("../ferramentas/assistente/iniciar.bat").simplify_path()
	if FileAccess.file_exists(bat):
		OS.create_process("cmd.exe", ["/c", "start", "\"Assistente\"", "/min", bat])
		_avisar(Idioma.t("Ligando o assistente. Na primeira vez, ele baixa os modelos e pode levar alguns minutos."))
	else:
		_avisar(Idioma.t("Não achei ferramentas/assistente/iniciar.bat."))


func _process(delta: float) -> void:
	if aberto and not _servidor_ok and Time.get_ticks_msec() / 1000.0 - _ultima_consulta > 2.0:
		_consultar_servidor()
	if _gravando:
		_ler_microfone(delta)


func _enviar(texto := "") -> void:
	var pergunta := texto if texto != "" else _entrada.text.strip_edges()
	if pergunta == "" or _ocupado:
		return
	_entrada.text = ""
	_mensagem("voce", pergunta)
	if not _servidor_ok:
		_mensagem("assistente", Idioma.t("O assistente ainda está ligando. Espere a mensagem \"Pronto\" no alto deste painel e pergunte de novo."), false)
		return
	_ocupado = true
	_atualizar_botoes()
	_avisar(Idioma.t("Pensando..."))
	var dados := {"pergunta": pergunta, "idioma": Idioma.atual, "historico": _historico.slice(maxi(0, _historico.size() - 7), _historico.size() - 1)}
	if contexto.is_valid():
		dados.merge(contexto.call())
	var pedido := HTTPRequest.new()
	pedido.timeout = 240.0
	add_child(pedido)
	pedido.request_completed.connect(func(resultado: int, codigo: int, _h: PackedStringArray, corpo: PackedByteArray):
		pedido.queue_free()
		_ocupado = false
		_atualizar_botoes()
		var d = JSON.parse_string(corpo.get_string_from_utf8()) if resultado == HTTPRequest.RESULT_SUCCESS else null
		if d is Dictionary and codigo == 200:
			_avisar(Idioma.t("Pronto. Tudo roda neste computador."))
			_mensagem("assistente", d.get("resposta", ""), true, d.get("fontes", []))
			if _conversa:
				_falar(d.get("resposta", ""), null)
		else:
			_avisar(Idioma.t("Não consegui resposta do assistente."))
			_mensagem("assistente", Idioma.t("Não consegui responder agora. Tente de novo em alguns segundos."), false)
			_servidor_ok = false
	)
	pedido.request(SERVIDOR + "/perguntar", ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(dados))


# ---------- Falar a resposta ----------

func _falar(texto: String, botao: Button) -> void:
	if _voz.playing and _falando_botao == botao and botao != null:
		_voz.stop()
		_falando_botao = null
		return
	_voz.stop()
	_falando_botao = botao
	if botao:
		botao.text = "…"
	var pedido := HTTPRequest.new()
	pedido.timeout = 120.0
	add_child(pedido)
	pedido.request_completed.connect(func(resultado: int, codigo: int, _h: PackedStringArray, corpo: PackedByteArray):
		pedido.queue_free()
		if botao:
			botao.text = "🔊"
		if resultado != HTTPRequest.RESULT_SUCCESS or codigo != 200 or corpo.is_empty():
			_avisar(Idioma.t("Não consegui gerar a voz."))
			return
		var som := AudioStreamWAV.new()
		som.format = AudioStreamWAV.FORMAT_16_BITS
		som.mix_rate = 24000
		som.stereo = false
		som.data = corpo
		_voz.stream = som
		_voz.play()
		if botao:
			botao.text = "■"
	)
	pedido.request(SERVIDOR + "/falar", ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify({"texto": texto, "idioma": Idioma.atual}))


func _ao_terminar_de_falar() -> void:
	if _falando_botao and is_instance_valid(_falando_botao):
		_falando_botao.text = "🔊"
	_falando_botao = null
	if _conversa and aberto:
		_comecar_a_ouvir()


func esta_falando() -> bool:
	return _voz.playing


# ---------- Ouvir a pergunta ----------

func _preparar_microfone() -> void:
	var bus := AudioServer.bus_count
	AudioServer.add_bus(bus)
	AudioServer.set_bus_name(bus, "Microfone")
	AudioServer.set_bus_mute(bus, true)
	_captura = AudioEffectCapture.new()
	_captura.buffer_length = 1.0
	AudioServer.add_bus_effect(bus, _captura)
	_mic.bus = "Microfone"
	add_child(_mic)


func _alternar_microfone() -> void:
	if _gravando:
		_parar_microfone(true)
	else:
		_comecar_a_ouvir()


func _alternar_conversa() -> void:
	_conversa = not _conversa
	_atualizar_botoes()
	if _conversa and not _gravando and not _ocupado and not _voz.playing:
		_comecar_a_ouvir()
	elif not _conversa:
		_parar_microfone(false)


func _comecar_a_ouvir() -> void:
	if _gravando or _ocupado:
		return
	if not ProjectSettings.get_setting("audio/driver/enable_input", false):
		_avisar(Idioma.t("O microfone está desligado nas configurações do projeto."))
		return
	_voz.stop()
	_mic.stream = AudioStreamMicrophone.new()
	_mic.play()
	_captura.clear_buffer()
	_audio = PackedByteArray()
	_gravando = true
	_ouviu_fala = false
	_silencio = 0.0
	_tempo_gravando = 0.0
	_avisar(Idioma.t("Ouvindo... fale a sua pergunta."))
	_atualizar_botoes()


func _ler_microfone(delta: float) -> void:
	_tempo_gravando += delta
	var quadros := _captura.get_frames_available()
	if quadros > 0:
		var amostras := _captura.get_buffer(quadros)
		var soma := 0.0
		var inicio := _audio.size()
		_audio.resize(inicio + amostras.size() * 2)
		for i in amostras.size():
			var v := clampf((amostras[i].x + amostras[i].y) * 0.5, -1.0, 1.0)
			soma += v * v
			_audio.encode_s16(inicio + i * 2, int(v * 32767.0))
		var volume := sqrt(soma / amostras.size())
		if volume > LIMIAR_VOZ:
			_ouviu_fala = true
			_silencio = 0.0
		else:
			_silencio += float(quadros) / AudioServer.get_mix_rate()
	if _ouviu_fala and _silencio > SILENCIO_FIM:
		_parar_microfone(true)
	elif not _ouviu_fala and _tempo_gravando > ESPERA_MAXIMA:
		_parar_microfone(false)
		_avisar(Idioma.t("Não ouvi nada. Aperte Falar para tentar de novo."))
		_conversa = false
		_atualizar_botoes()
	elif _tempo_gravando > FALA_MAXIMA:
		_parar_microfone(true)


func _parar_microfone(enviar: bool) -> void:
	if not _gravando:
		return
	_gravando = false
	_mic.stop()
	_atualizar_botoes()
	if not enviar or _audio.size() < 4000:
		return
	if not _servidor_ok:
		_avisar(Idioma.t("O assistente ainda está ligando."))
		return
	_ocupado = true
	_atualizar_botoes()
	_avisar(Idioma.t("Entendendo o que você falou..."))
	var pedido := HTTPRequest.new()
	pedido.timeout = 120.0
	add_child(pedido)
	pedido.request_completed.connect(func(resultado: int, codigo: int, _h: PackedStringArray, corpo: PackedByteArray):
		pedido.queue_free()
		_ocupado = false
		_atualizar_botoes()
		var d = JSON.parse_string(corpo.get_string_from_utf8()) if resultado == HTTPRequest.RESULT_SUCCESS else null
		var texto: String = d.get("texto", "") if d is Dictionary and codigo == 200 else ""
		if texto.strip_edges() == "":
			_avisar(Idioma.t("Não entendi. Tente falar de novo, mais perto do microfone."))
			if _conversa:
				_comecar_a_ouvir()
			return
		_enviar(texto)
	)
	var url := "%s/ouvir?taxa=%d&idioma=%s" % [SERVIDOR, int(AudioServer.get_mix_rate()), Idioma.atual]
	pedido.request_raw(url, ["Content-Type: application/octet-stream"], HTTPClient.METHOD_POST, _audio)

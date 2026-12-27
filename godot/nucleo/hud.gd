class_name Hud
extends CanvasLayer
## Tudo que aparece por cima do 3D: destino, avisos, lista de temas, legenda e ajuda.

const AJUDA_COSMOS := "Shift acelerar (segure para o turbo)   ← → ou A D virar   ↑ ↓ ou W S subir e descer   Tab trocar destino   F apontar para o destino   Enter pousar   M som   O opções   F5 reiniciar"
const AJUDA_SUPERFICIE := "↑ andar   ↓ recuar   ← → virar   Espaço pular   Shift correr   Tab trocar destino   F olhar para o destino   Enter entrar no portal   Esc decolar   M som   O opções   F5 reiniciar"
const AJUDA_JORNADA := "→ segure para avançar   ← voltar   Espaço ouvir de novo   R recomeçar o exercício   M som   O opções   arraste o mouse para olhar   Esc sair do tema   F5 reiniciar"
const COR_DESTAQUE := Color("#ffd2da")

signal opcao_escolhida(indice: int)

var raiz := Control.new()
var abertura := Control.new()
var contagem: Label
var destino_nome: Label
var destino_detalhe: Label
var destino_pequeno: Label
var marcador := VBoxContainer.new()
var seta: Label
var marcador_texto: Label
var aviso_painel: PanelContainer
var aviso_texto: Label
var aviso_fixo_ate := 0.0
var lista: PanelContainer
var lista_coluna: VBoxContainer
var ajuda: Label
var trilha: HBoxContainer
var voce: Label
var legenda: PanelContainer
var legenda_titulo: Label
var legenda_texto: Label
var painel_dica: PanelContainer
var dica_coluna: VBoxContainer
var cortina := ColorRect.new()
var painel_pergunta: PanelContainer
var pergunta_coluna: VBoxContainer
var aviso_pergunta: Label


func _texto(tamanho: int, cor := Color.WHITE, forte := false) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Kit.fonte(forte))
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_y", 1)
	# O contorno mantém o texto legível sobre os céus claros da superfície.
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 0.75))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _painel(fundo: Color, borda: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var e := StyleBoxFlat.new()
	e.bg_color = fundo
	e.border_color = borda
	e.set_border_width_all(1)
	e.set_corner_radius_all(11)
	e.content_margin_left = 20
	e.content_margin_right = 20
	e.content_margin_top = 12
	e.content_margin_bottom = 12
	p.add_theme_stylebox_override("panel", e)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _ready() -> void:
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)

	contagem = _texto(17)
	contagem.position = Vector2(22, 16)
	raiz.add_child(contagem)

	var caixa_destino := VBoxContainer.new()
	caixa_destino.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	caixa_destino.offset_left = -620
	caixa_destino.offset_right = -22
	caixa_destino.offset_top = 12
	caixa_destino.add_theme_constant_override("separation", 0)
	caixa_destino.mouse_filter = Control.MOUSE_FILTER_IGNORE
	destino_pequeno = _texto(14, Color("#dfe5f5"))
	destino_pequeno.text = "Destino"
	destino_nome = _texto(22, Color.WHITE, true)
	destino_detalhe = _texto(14, Color("#dfe5f5"))
	for l in [destino_pequeno, destino_nome, destino_detalhe]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		caixa_destino.add_child(l)
	raiz.add_child(caixa_destino)

	marcador.alignment = BoxContainer.ALIGNMENT_CENTER
	marcador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seta = _texto(22)
	seta.text = "▼"
	seta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marcador_texto = _texto(15, Color.WHITE, true)
	marcador_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marcador.add_child(seta)
	marcador.add_child(marcador_texto)
	raiz.add_child(marcador)

	aviso_painel = _painel(Color(0.02, 0.03, 0.086, 0.85), Color(1, 1, 1, 0.22))
	aviso_painel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	aviso_painel.offset_left = -340
	aviso_painel.offset_right = 340
	aviso_painel.offset_top = -190
	aviso_painel.offset_bottom = -110
	aviso_painel.grow_vertical = Control.GROW_DIRECTION_BOTH
	aviso_texto = _texto(19)
	aviso_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	aviso_painel.add_child(aviso_texto)
	aviso_painel.visible = false
	raiz.add_child(aviso_painel)

	lista = _painel(Color(0.02, 0.03, 0.086, 0.74), Color(1, 1, 1, 0.14))
	lista.position = Vector2(22, 54)
	lista.custom_minimum_size.x = 360
	lista_coluna = VBoxContainer.new()
	lista_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lista.add_child(lista_coluna)
	raiz.add_child(lista)

	ajuda = _texto(15, Color.WHITE)
	ajuda.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	ajuda.add_theme_constant_override("outline_size", 5)
	ajuda.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ajuda.offset_top = -34
	ajuda.offset_bottom = -10
	ajuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz.add_child(ajuda)

	trilha = HBoxContainer.new()
	trilha.set_anchors_preset(Control.PRESET_CENTER_TOP)
	trilha.offset_top = 18
	trilha.grow_horizontal = Control.GROW_DIRECTION_BOTH
	trilha.alignment = BoxContainer.ALIGNMENT_CENTER
	trilha.add_theme_constant_override("separation", 26)
	trilha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(trilha)

	voce = _texto(17)
	voce.set_anchors_preset(Control.PRESET_CENTER_TOP)
	voce.offset_top = 40
	voce.grow_horizontal = Control.GROW_DIRECTION_BOTH
	voce.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz.add_child(voce)

	legenda = _painel(Color(0.02, 0.03, 0.086, 0.86), Color(1, 1, 1, 0.16))
	legenda.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	legenda.offset_bottom = -44
	legenda.offset_top = -44
	legenda.grow_horizontal = Control.GROW_DIRECTION_BOTH
	legenda.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var coluna_legenda := VBoxContainer.new()
	coluna_legenda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legenda_titulo = _texto(19, COR_DESTAQUE, true)
	legenda_texto = _texto(17)
	legenda_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legenda_texto.custom_minimum_size.x = 1040
	coluna_legenda.add_child(legenda_titulo)
	coluna_legenda.add_child(legenda_texto)
	legenda.add_child(coluna_legenda)
	raiz.add_child(legenda)

	painel_dica = _painel(Color(0.02, 0.03, 0.086, 0.92), Color(1, 1, 1, 0.35))
	painel_dica.set_anchors_preset(Control.PRESET_CENTER_TOP)
	painel_dica.offset_top = 74
	painel_dica.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dica_coluna = VBoxContainer.new()
	dica_coluna.add_theme_constant_override("separation", 8)
	dica_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel_dica.add_child(dica_coluna)
	painel_dica.visible = false
	raiz.add_child(painel_dica)

	# Perguntas (previsão, quiz e revisão) ficam embaixo, no lugar da legenda, sobre o chão vazio.
	# Assim, nunca cobrem a animação, que fica do horizonte para cima.
	painel_pergunta = _painel(Color(0.02, 0.03, 0.086, 0.94), Color("#ffd2da", 0.55))
	painel_pergunta.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	painel_pergunta.offset_bottom = -44
	painel_pergunta.offset_top = -44
	painel_pergunta.grow_horizontal = Control.GROW_DIRECTION_BOTH
	painel_pergunta.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pergunta_coluna = VBoxContainer.new()
	pergunta_coluna.add_theme_constant_override("separation", 10)
	pergunta_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel_pergunta.add_child(pergunta_coluna)
	painel_pergunta.visible = false
	raiz.add_child(painel_pergunta)

	# Aviso discreto de que há uma pergunta esperando a voz terminar.
	aviso_pergunta = _texto(17, COR_DESTAQUE, true)
	aviso_pergunta.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	aviso_pergunta.add_theme_constant_override("outline_size", 6)
	aviso_pergunta.text = "Uma pergunta aparece quando a voz terminar.   Enter: ver agora"
	aviso_pergunta.visible = false
	raiz.add_child(aviso_pergunta)

	_criar_abertura()

	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.color = Color(1, 1, 1, 0)
	cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cortina)
	mostrar("nada")


func _criar_abertura() -> void:
	abertura.set_anchors_preset(Control.PRESET_FULL_RECT)
	abertura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := ColorRect.new()
	fundo.color = Color(0.012, 0.016, 0.047, 0.55)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	abertura.add_child(fundo)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 22)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titulo := _texto(78, Color.WHITE, true)
	titulo.text = "Cosmos do Código"
	var frase := _texto(21, Color("#c9d0e6"))
	frase.text = "Pilote pelo universo da computação. Pouse em um planeta, escolha um tema e vire parte da explicação."
	var tecla := _texto(23)
	tecla.text = "Aperte Enter para decolar"
	for l in [titulo, frase, tecla]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(l)
	abertura.add_child(coluna)
	raiz.add_child(abertura)


func mostrar(qual: String) -> void:
	abertura.visible = qual == "abertura"
	var espaco := qual == "cosmos" or qual == "superficie"
	contagem.visible = espaco
	destino_pequeno.get_parent().visible = espaco
	marcador.visible = espaco
	lista.visible = qual == "superficie"
	aviso_painel.visible = false
	aviso_fixo_ate = 0.0
	var jornada := qual == "jornada"
	trilha.visible = jornada
	voce.visible = jornada
	legenda.visible = jornada
	ajuda.visible = espaco or jornada
	painel_dica.visible = false
	painel_pergunta.visible = false
	aviso_pergunta.visible = false
	match qual:
		"cosmos":
			ajuda.text = AJUDA_COSMOS
		"superficie":
			ajuda.text = AJUDA_SUPERFICIE
		"jornada":
			ajuda.text = AJUDA_JORNADA


func destino(nome: String, detalhe: String) -> void:
	destino_nome.text = nome
	destino_detalhe.text = detalhe


## A marca segue o destino na tela. Se ele sair do quadro, fica na borda apontando para ele.
func marcar(camera: Camera3D, posicao: Vector3, nome: String) -> void:
	var tela := raiz.get_viewport_rect().size
	var centro := tela / 2.0
	var atras := camera.is_position_behind(posicao)
	var p := camera.unproject_position(posicao)
	var r := (p - centro) / (centro * Vector2(0.92, 0.84))
	if atras:
		r = -r if r.length() > 0.001 else Vector2(0, 1)
	var fora := atras or absf(r.x) > 1.0 or absf(r.y) > 1.0
	if fora:
		r /= maxf(maxf(absf(r.x), absf(r.y)), 0.001)
	var final := centro + r * (centro * Vector2(0.92, 0.84))
	marcador_texto.text = nome if fora else ""
	seta.pivot_offset = seta.size / 2.0
	seta.rotation = (atan2(r.y, r.x) - PI / 2.0) if fora else 0.0
	marcador.reset_size()
	marcador.position = final - marcador.size / 2.0


func avisar(texto: String, segundos := 7.0) -> void:
	aviso_texto.text = texto
	aviso_painel.visible = true
	aviso_fixo_ate = Time.get_ticks_msec() / 1000.0 + segundos


## Aviso que depende de onde você está. Não apaga um aviso fixo que ainda está na tela.
func aviso_de_lugar(texto: String) -> void:
	if Time.get_ticks_msec() / 1000.0 < aviso_fixo_ate:
		return
	aviso_painel.visible = texto != ""
	if texto != "":
		aviso_texto.text = texto


func texto_do_aviso() -> String:
	return aviso_texto.text if aviso_painel.visible else ""


func montar_lista(nome_planeta: String, temas: Array, selecionado: int, feito: Callable) -> void:
	for f in lista_coluna.get_children():
		lista_coluna.remove_child(f)
		f.queue_free()
	var titulo := _texto(16, COR_DESTAQUE, true)
	titulo.text = Idioma.t("Temas de %s") % Idioma.t(nome_planeta)
	lista_coluna.add_child(titulo)
	# Em planetas com muitos temas, a lista mostra só os vizinhos do destino.
	var inicio := 0
	var fim := temas.size()
	if temas.size() > 9:
		inicio = clampi(selecionado - 4, 0, temas.size() - 9)
		fim = inicio + 9
		titulo.text += Idioma.t(" (%d a %d de %d)") % [inicio + 1, fim, temas.size()]
	for i in range(inicio, fim):
		var t: Dictionary = temas[i]
		var pronto: bool = t["jornada"] != null
		var linha := _texto(15, Color.WHITE if pronto else Color("#9aa3bb"))
		var marca := "✓" if feito.call(t["id"]) else ("●" if pronto else "○")
		linha.text = "%s  %s%s" % [marca, Idioma.t(t["titulo"]), "" if pronto else Idioma.t(" (em breve)")]
		linha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		linha.custom_minimum_size.x = 320
		if i == selecionado:
			var e := StyleBoxFlat.new()
			e.bg_color = Color(1, 1, 1, 0.15)
			e.set_corner_radius_all(6)
			linha.add_theme_stylebox_override("normal", e)
		lista_coluna.add_child(linha)
	lista.reset_size()


func montar_trilha(quantidade: int) -> void:
	for f in trilha.get_children():
		trilha.remove_child(f)
		f.queue_free()
	for i in quantidade:
		var bolinha := Panel.new()
		bolinha.custom_minimum_size = Vector2(13, 13)
		bolinha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		trilha.add_child(bolinha)


func mostrar_estacao(indice: int, e: Dictionary) -> void:
	for i in trilha.get_child_count():
		var estilo := StyleBoxFlat.new()
		estilo.set_corner_radius_all(7)
		if i == indice:
			estilo.bg_color = Color.WHITE
		elif i < indice:
			estilo.bg_color = Color("#ff4d6d")
		else:
			estilo.bg_color = Color(1, 1, 1, 0.25)
		trilha.get_child(i).add_theme_stylebox_override("panel", estilo)
	voce.text = Idioma.t("Você agora é: %s") % e["voce"]
	legenda_titulo.text = e["titulo"]
	legenda_texto.text = e["narracao"]
	legenda.offset_top = legenda.offset_bottom
	fechar_pergunta()


func _linha_dica(texto: String, tamanho: int, cor: Color, forte := false) -> void:
	var l := _texto(tamanho, cor, forte)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.text = Idioma.traduzir(texto)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 720
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica_coluna.add_child(l)


func _limpar_dica() -> void:
	for f in dica_coluna.get_children():
		dica_coluna.remove_child(f)
		f.queue_free()
	painel_dica.offset_bottom = painel_dica.offset_top


## Mensagem curta no alto da tela. Sem texto, ela some.
func mostrar_dica(texto: String, cor := Color.WHITE) -> void:
	_limpar_dica()
	painel_dica.visible = texto != ""
	if texto != "":
		_linha_dica(texto, 22, cor, true)


func _linha_pergunta(texto: String, tamanho: int, cor: Color, forte := false) -> void:
	var l := _texto(tamanho, cor, forte)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.text = Idioma.traduzir(texto)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 1040
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pergunta_coluna.add_child(l)


func _limpar_pergunta_coluna() -> void:
	for f in pergunta_coluna.get_children():
		pergunta_coluna.remove_child(f)
		f.queue_free()
	painel_pergunta.offset_top = painel_pergunta.offset_bottom


## Abre o painel de baixo no lugar da legenda. A dica do alto some, para não cobrir a cena.
func _abrir_pergunta() -> void:
	_limpar_pergunta_coluna()
	painel_dica.visible = false
	painel_pergunta.visible = true
	legenda.visible = false
	aviso_pergunta.visible = false


func _opcoes(opcoes: Array, tentados: Array) -> void:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 12)
	var largura := (1040 - 12 * (opcoes.size() - 1)) / opcoes.size()
	for i in opcoes.size():
		var b := _botao_de_opcao(i, opcoes[i], tentados.has(i))
		b.custom_minimum_size = Vector2(largura, 54)
		linha.add_child(b)
	pergunta_coluna.add_child(linha)


func mostrar_quiz(quiz: Dictionary, retorno := "", cor_retorno := Color.WHITE, tentados := []) -> void:
	_abrir_pergunta()
	if retorno != "":
		_linha_pergunta(retorno, 18, cor_retorno, true)
	_linha_pergunta(quiz["pergunta"], 23, COR_DESTAQUE, true)
	_opcoes(quiz["opcoes"], tentados)
	_linha_pergunta("Aperte 1, 2 ou 3 no teclado, ou clique na resposta.", 16, Color("#aeb6cf"))


## Pergunta antes de uma revelação: nenhuma resposta está errada.
func mostrar_previsao(previsao: Dictionary) -> void:
	_abrir_pergunta()
	_linha_pergunta(previsao["pergunta"], 23, COR_DESTAQUE, true)
	_opcoes(previsao["opcoes"], [])
	_linha_pergunta("O que você acha? Aperte o número no teclado, ou clique na resposta.", 16, Color("#aeb6cf"))


## O comentário depois de uma resposta, no mesmo lugar da pergunta.
func mostrar_retorno(texto: String, cor := Color("#9ff5c4")) -> void:
	_abrir_pergunta()
	_linha_pergunta(texto, 20, cor, true)


## Ao trocar de estação, a legenda volta e o painel de perguntas some.
func fechar_pergunta() -> void:
	_limpar_pergunta_coluna()
	painel_pergunta.visible = false
	legenda.visible = true
	aviso_pergunta.visible = false


## O aviso de pergunta esperando fica logo acima da legenda.
func avisar_pergunta(visivel: bool) -> void:
	aviso_pergunta.visible = visivel
	if visivel:
		aviso_pergunta.position = Vector2(legenda.position.x + legenda.size.x - aviso_pergunta.size.x, legenda.position.y - aviso_pergunta.size.y - 6)


func _botao_de_opcao(i: int, texto: String, tentada: bool) -> Button:
	var b := Button.new()
	b.text = "%d   %s" % [i + 1, texto]
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(720, 44)
	b.add_theme_font_override("font", Kit.fonte())
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_color_override("font_color", Color("#7f8799") if tentada else Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 0.08)
	normal.set_corner_radius_all(8)
	var sobre := StyleBoxFlat.new()
	sobre.bg_color = Color(1, 1, 1, 0.22)
	sobre.set_corner_radius_all(8)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", sobre)
	b.add_theme_stylebox_override("pressed", sobre)
	b.pressed.connect(func(): opcao_escolhida.emit(i))
	return b


## Usado pelo teste automático.
func texto_da_dica() -> String:
	var partes: PackedStringArray = []
	if painel_dica.visible:
		for f in dica_coluna.get_children():
			partes.append(f.text)
	if painel_pergunta.visible:
		for f in pergunta_coluna.get_children():
			if f is Label:
				partes.append(f.text)
			else:
				for b in f.get_children():
					partes.append(b.text)
	return " | ".join(partes)


## Usado pelo teste automático: aperta a opção como um clique faria.
func clicar_opcao(i: int) -> void:
	for f in pergunta_coluna.get_children():
		if f is HBoxContainer:
			f.get_child(i).pressed.emit()
			return


func apagar_legenda(apagada: bool) -> void:
	legenda.modulate.a = move_toward(legenda.modulate.a, 0.0 if apagada else 1.0, 0.12)


## Cobre a tela, troca o que estiver por trás e descobre de novo.
func transicao(cor: Color, meio: Callable) -> void:
	cortina.color = Color(cor.r, cor.g, cor.b, 0.0)
	var t := create_tween()
	t.tween_property(cortina, "color:a", 1.0, 0.55)
	t.tween_callback(meio)
	t.tween_interval(0.12)
	t.tween_property(cortina, "color:a", 0.0, 0.55)

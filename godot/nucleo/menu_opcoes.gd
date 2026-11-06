class_name MenuOpcoes
extends CanvasLayer
## Menu de opções: idioma e música (liga, desliga e volume). Abre com a tecla O ou com o botão na tela.

signal abrir_pedido
signal fechar_pedido
signal mudou(ligada: bool, volume: float)
signal idioma_pedido(codigo: String)

const PASSO := 0.05

var aberto := false
var ligada := true
var volume := 1.0
var _botao_abrir := Button.new()
var _fundo := ColorRect.new()
var _slider := HSlider.new()
var _rotulo_volume: Label
var _botao_ligar := Button.new()
var _aviso_som: Label
var _botao_idioma := Button.new()


func _texto(tamanho: int, cor := Color.WHITE, forte := false) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Kit.fonte(forte))
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _estilizar(b: Button, tamanho: int) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", Kit.fonte(true))
	b.add_theme_font_size_override("font_size", tamanho)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.1, 0.13, 0.25, 0.92)
	normal.border_color = Color(1, 1, 1, 0.3)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.set_content_margin_all(10)
	var sobre := normal.duplicate()
	sobre.bg_color = Color(0.2, 0.25, 0.42, 0.95)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", sobre)
	b.add_theme_stylebox_override("pressed", sobre)


func _ready() -> void:
	layer = 5
	_estilizar(_botao_abrir, 15)
	_botao_abrir.text = "Opções (O)"
	_botao_abrir.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_botao_abrir.offset_left = -130
	_botao_abrir.offset_right = -18
	_botao_abrir.offset_top = -92
	_botao_abrir.offset_bottom = -50
	_botao_abrir.pressed.connect(func(): abrir_pedido.emit())
	add_child(_botao_abrir)

	_fundo.color = Color(0.008, 0.012, 0.04, 0.72)
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(centro)
	var painel := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.03, 0.04, 0.11, 0.97)
	estilo.border_color = Color(1, 1, 1, 0.3)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(14)
	estilo.set_content_margin_all(30)
	painel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(painel)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 520
	coluna.add_theme_constant_override("separation", 16)
	painel.add_child(coluna)

	var titulo := _texto(34, Color.WHITE, true)
	titulo.text = "Opções"
	coluna.add_child(titulo)
	var idioma := _texto(21, Color("#ffd2da"), true)
	idioma.text = "Idioma / Language"
	idioma.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	coluna.add_child(idioma)
	_estilizar(_botao_idioma, 19)
	_botao_idioma.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_botao_idioma.pressed.connect(func(): idioma_pedido.emit(Idioma.proximo()))
	coluna.add_child(_botao_idioma)
	var musica := _texto(21, Color("#ffd2da"), true)
	musica.text = "Música (espaço e planetas)"
	coluna.add_child(musica)
	_rotulo_volume = _texto(20)
	coluna.add_child(_rotulo_volume)

	_slider.min_value = 0.0
	_slider.max_value = 1.0
	_slider.step = PASSO
	_slider.focus_mode = Control.FOCUS_NONE
	_slider.custom_minimum_size.y = 30
	_slider.value_changed.connect(func(v: float): definir(ligada, v))
	coluna.add_child(_slider)

	_estilizar(_botao_ligar, 19)
	_botao_ligar.pressed.connect(func(): definir(not ligada, volume))
	coluna.add_child(_botao_ligar)

	_aviso_som = _texto(16, Color("#ffb38a"))
	_aviso_som.text = "O som geral está desligado. Aperte M, fora deste menu, para ligar."
	_aviso_som.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(_aviso_som)

	var ajuda := _texto(16, Color("#c9d0e6"))
	ajuda.text = "↑ ↓ idioma   ← → volume   Enter ligar ou desligar   O ou Esc fechar"
	coluna.add_child(ajuda)
	var fechar := Button.new()
	_estilizar(fechar, 19)
	fechar.text = "Fechar"
	fechar.pressed.connect(func(): fechar_pedido.emit())
	coluna.add_child(fechar)
	mostrar(false, true)
	_atualizar()


func mostrar(abrir: bool, som_geral: bool) -> void:
	aberto = abrir
	_fundo.visible = abrir
	_botao_abrir.visible = not abrir
	_aviso_som.visible = not som_geral


func definir(nova_ligada: bool, novo_volume: float) -> void:
	var v := clampf(snappedf(novo_volume, PASSO), 0.0, 1.0)
	if nova_ligada == ligada and is_equal_approx(v, volume):
		return
	ligada = nova_ligada
	volume = v
	_atualizar()
	mudou.emit(ligada, volume)


## Aplica o que foi salvo, sem avisar ninguém.
func carregar(nova_ligada: bool, novo_volume: float) -> void:
	ligada = nova_ligada
	volume = clampf(novo_volume, 0.0, 1.0)
	_atualizar()


func _atualizar() -> void:
	_slider.set_value_no_signal(volume)
	_rotulo_volume.text = Idioma.t("Volume: %d%%") % roundi(volume * 100.0)
	_botao_idioma.text = "●  Português       ○  English" if Idioma.atual == "pt" else "○  Português       ●  English"
	_rotulo_volume.modulate.a = 1.0 if ligada else 0.5
	_botao_ligar.text = Idioma.t("Música ligada (clique para desligar)") if ligada else Idioma.t("Música desligada (clique para ligar)")


func tecla(codigo: Key) -> void:
	match codigo:
		KEY_UP, KEY_DOWN:
			idioma_pedido.emit(Idioma.proximo())
		KEY_LEFT:
			definir(ligada, volume - PASSO)
		KEY_RIGHT:
			definir(ligada, volume + PASSO)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			definir(not ligada, volume)
		KEY_O, KEY_ESCAPE:
			fechar_pedido.emit()

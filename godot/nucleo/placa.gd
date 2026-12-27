class_name Placa
extends Sprite3D
## Placa de texto que sempre olha para a câmera. O texto é uma interface comum desenhada em uma textura.
##
## Cada linha é um Dictionary: { t, cor, tam, forte, codigo }.

const LARGURA_PIXELS := 1024

var _tela: SubViewport
var _caixa: VBoxContainer
var _opcoes: Dictionary


func _init(linhas: Array, largura: float, opcoes := {}) -> void:
	_opcoes = opcoes
	var altura_pixels: int = opcoes.get("altura", 512)
	_tela = SubViewport.new()
	_tela.size = Vector2i(LARGURA_PIXELS, altura_pixels)
	_tela.transparent_bg = true
	_tela.disable_3d = true
	_tela.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_tela)

	var painel := PanelContainer.new()
	painel.size = Vector2(LARGURA_PIXELS, altura_pixels)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.024, 0.035, 0.094, opcoes.get("fundo", 0.93))
	estilo.border_color = opcoes.get("borda", Color(1, 1, 1, 0.35))
	estilo.set_border_width_all(4)
	estilo.set_corner_radius_all(26)
	estilo.set_content_margin_all(34)
	painel.add_theme_stylebox_override("panel", estilo)
	_tela.add_child(painel)

	_caixa = VBoxContainer.new()
	_caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	_caixa.add_theme_constant_override("separation", 6)
	painel.add_child(_caixa)
	_montar(linhas)

	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	shaded = false
	transparent = true
	double_sided = true
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	pixel_size = largura / LARGURA_PIXELS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ready() -> void:
	texture = _tela.get_texture()


func escrever(linhas: Array) -> void:
	_montar(linhas)
	_tela.render_target_update_mode = SubViewport.UPDATE_ONCE


func _montar(linhas: Array) -> void:
	for filho in _caixa.get_children():
		_caixa.remove_child(filho)
		filho.queue_free()
	var centro: bool = _opcoes.get("centro", false)
	for item in linhas:
		var l: Dictionary = {"t": item} if item is String else item
		var rotulo_linha := Label.new()
		rotulo_linha.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		rotulo_linha.text = Idioma.traduzir(l["t"])
		rotulo_linha.autowrap_mode = TextServer.AUTOWRAP_OFF if l.get("codigo", false) else TextServer.AUTOWRAP_WORD_SMART
		rotulo_linha.custom_minimum_size.x = LARGURA_PIXELS - 76
		rotulo_linha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centro else HORIZONTAL_ALIGNMENT_LEFT
		var f: Font = Kit.fonte_codigo() if l.get("codigo", false) else Kit.fonte(l.get("forte", false))
		rotulo_linha.add_theme_font_override("font", f)
		rotulo_linha.add_theme_font_size_override("font_size", l.get("tam", _opcoes.get("tam", 44)))
		rotulo_linha.add_theme_color_override("font_color", l.get("cor", Kit.COR_TEXTO))
		_caixa.add_child(rotulo_linha)

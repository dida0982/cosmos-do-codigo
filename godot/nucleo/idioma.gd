class_name Idioma
## O idioma do jogo: português (padrão) ou inglês.
##
## Os textos do código continuam em português. A tradução fica em res://conteudo/idioma/en.po,
## em que cada texto em português (msgid) tem a versão em inglês (msgstr). Os Labels, Label3D
## e placas se traduzem sozinhos. Textos montados com % precisam passar por Idioma.t() antes.
## As narrações em inglês ficam em conteudo/jornadas/en/ e a voz em conteudo/audio/<jornada>/en/.

const IDIOMAS: Array[String] = ["pt", "en"]
const NOMES := {"pt": "Português", "en": "English"}

static var atual := "pt"
static var _carregado := false


static func carregar_traducoes() -> void:
	if _carregado:
		return
	_carregado = true
	if ResourceLoader.exists("res://conteudo/idioma/en.po"):
		var t: Translation = load("res://conteudo/idioma/en.po")
		if t != null:
			TranslationServer.add_translation(t)


static func definir(codigo: String) -> void:
	carregar_traducoes()
	atual = codigo if IDIOMAS.has(codigo) else "pt"
	# Sem isto, em português o Godot usaria o inglês como reserva (o padrão do fallback é "en").
	ProjectSettings.set_setting("internationalization/locale/fallback", "pt")
	TranslationServer.set_locale(atual)
	_moldes.clear()


## Traduz um texto do código (em português) para o idioma atual.
static func t(texto: String) -> String:
	if atual == "pt":
		return texto
	return TranslationServer.translate(texto)


static var _moldes: Array = []


## Os textos com %d, %s ou %.2f viram moldes: "Movimentos: 3" é reconhecido por "Movimentos: %d".
static func _montar_moldes() -> void:
	_moldes.clear()
	if not ResourceLoader.exists("res://conteudo/idioma/en.po"):
		return
	var traducao: Translation = load("res://conteudo/idioma/en.po")
	var marca := RegEx.create_from_string("%(\\.\\d+)?[dsf]|%%")
	for msgid in traducao.get_message_list():
		if not "%" in msgid:
			continue
		var padrao := "^"
		var tipos: Array[String] = []
		var pos := 0
		for m in marca.search_all(msgid):
			padrao += _escapar(msgid.substr(pos, m.get_start() - pos))
			var achado := m.get_string()
			if achado == "%%":
				padrao += "%"
			elif achado.ends_with("s"):
				padrao += "(.*?)"
				tipos.append("s")
			else:
				padrao += "(-?[\\d.,]+)"
				tipos.append("n")
			pos = m.get_end()
		padrao += _escapar(msgid.substr(pos)) + "$"
		if tipos.is_empty():
			continue
		var re := RegEx.create_from_string("(?s)" + padrao)
		if re != null and re.is_valid():
			_moldes.append({"re": re, "en": traducao.get_message(msgid), "tipos": tipos, "tamanho": msgid.length()})
	_moldes.sort_custom(func(a, b): return a["tamanho"] > b["tamanho"])


static func _escapar(s: String) -> String:
	var r := ""
	for c in s:
		r += ("\\" + c) if "\\^$.|?*+()[]{}".contains(c) else c
	return r


## Traduz também textos montados com %: acha o molde e traduz os pedaços de texto dentro dele.
static func traduzir(texto: String) -> String:
	if atual == "pt" or texto == "":
		return texto
	var exato := TranslationServer.translate(texto)
	if exato != texto:
		return exato
	# Marcas no começo ("▶ ", "✓ ") ficam, e o resto é traduzido.
	var prefixo := RegEx.create_from_string("^([▶✓✗•→] *)+")
	var marca_ini := prefixo.search(texto)
	if marca_ini != null and marca_ini.get_end() < texto.length():
		return marca_ini.get_string() + traduzir(texto.substr(marca_ini.get_end()))
	if _moldes.is_empty():
		_montar_moldes()
	for m in _moldes:
		var achou: RegExMatch = m["re"].search(texto)
		if achou == null:
			continue
		var partes: Array = []
		for i in m["tipos"].size():
			var pedaco := achou.get_string(i + 1)
			partes.append(traduzir(pedaco) if m["tipos"][i] == "s" else pedaco)
		var en: String = m["en"]
		var saida := ""
		var k := 0
		var marca := RegEx.create_from_string("%(\\.\\d+)?[dsf]|%%")
		var pos := 0
		for mm in marca.search_all(en):
			saida += en.substr(pos, mm.get_start() - pos)
			if mm.get_string() == "%%":
				saida += "%"
			else:
				saida += str(partes[k]) if k < partes.size() else ""
				k += 1
			pos = mm.get_end()
		return saida + en.substr(pos)
	# Várias linhas: traduz cada uma.
	if "\n" in texto:
		var linhas := texto.split("\n")
		for i in linhas.size():
			linhas[i] = traduzir(linhas[i])
		return "\n".join(linhas)
	return texto


static func proximo() -> String:
	return IDIOMAS[(IDIOMAS.find(atual) + 1) % IDIOMAS.size()]


## A jornada no idioma atual. Sem tradução, fica a de português.
static func caminho_jornada(id: String) -> String:
	if atual != "pt":
		var c := "res://conteudo/jornadas/%s/%s.json" % [atual, id]
		if FileAccess.file_exists(c):
			return c
	return "res://conteudo/jornadas/%s.json" % id


## A narração no idioma atual. Sem gravação, fica a de português.
static func caminho_audio(jornada: String, estacao: String) -> String:
	if atual != "pt":
		var c := "res://conteudo/audio/%s/%s/%s.mp3" % [jornada, atual, estacao]
		if ResourceLoader.exists(c):
			return c
	return "res://conteudo/audio/%s/%s.mp3" % [jornada, estacao]

class_name Jornada
extends Node3D
## O motor dos temas: você percorre um caminho e para em cada estação.
## O conteúdo de cada tema fica em planetas/<planeta>/. Este arquivo não sabe nada sobre chatbots.
##
## Um mundo precisa oferecer: curva (Curve3D fechada ou aberta), estacoes (Array de Dictionary com
## s, vista e olhar locais ou vista_abs e olhar_abs no mundo e, se quiser, ao_chegar e desafio), jogador
## (com mudar_forma e atualizar) e atualizar(dt, t, jornada). Quem tem desafio oferece avancar_desafio(dt, direcao).

signal estacao_mudou(indice: int)
signal pediu_saida
signal desafio_mudou(texto: String)
signal desafio_resolvido(texto: String)
signal efeito_pedido(nome: String)

const VELOCIDADE := 42.0

var definicao: Dictionary
var mundo: Node3D
var camera := Camera3D.new()
var curva: Curve3D
var total := 0.0
var pontos: Array[float] = []
var s := 0.0
var v := 0.0
var indice := 0
var trava := true
var tempo := 0.0
var tempo_na_estacao := 0.0
var cam_pos := Vector3.ZERO
var cam_olhar := Vector3.ZERO
var alvo_pos := Vector3.ZERO
var alvo_olhar := Vector3.ZERO
var olhar_yaw := 0.0
var olhar_pitch := 0.0
var arrastando := false
var desafios_feitos := {}
## Quando verdadeiro, a última estação ainda não deixa sair: falta responder ao quiz.
var quiz_pendente := false
## Estações em que o jogador já respondeu à pergunta de previsão.
var previsoes_feitas := {}


func _init(def: Dictionary, script_mundo: Script) -> void:
	definicao = def
	camera.fov = 55.0
	camera.far = 4000.0
	add_child(camera)
	mundo = script_mundo.new(def)
	add_child(mundo)
	if mundo.has_signal("efeito"):
		mundo.efeito.connect(func(nome: String): efeito_pedido.emit(nome))
	curva = mundo.curva
	total = curva.get_baked_length()
	for e in mundo.estacoes:
		pontos.append(e["s"])


func ir_para(i: int) -> void:
	s = pontos[i]
	v = 0.0
	trava = true
	_chegar(i)
	_calcular_alvos()
	cam_pos = alvo_pos
	cam_olhar = alvo_olhar
	_aplicar_jogador(0.0)
	_aplicar_camera()


func _chegar(i: int) -> void:
	indice = i
	tempo_na_estacao = 0.0
	var e: Dictionary = mundo.estacoes[i]
	if e.has("ao_chegar"):
		e["ao_chegar"].call()
	mundo.jogador.mudar_forma(definicao["estacoes"][i]["forma"])
	if em_desafio():
		_avisar_desafio()
	else:
		desafio_mudou.emit("")
	# Por último: quem ouve este sinal pode colocar algo novo na tela, como o quiz.
	estacao_mudou.emit(i)


## O mundo pode trocar o texto da instrução, por exemplo para mostrar a frase da vez.
func _avisar_desafio() -> void:
	var texto := ""
	if mundo.has_method("texto_desafio"):
		texto = mundo.texto_desafio(indice)
	desafio_mudou.emit(texto if texto != "" else mundo.estacoes[indice]["desafio"]["instrucao"])


func _resolver_desafio() -> void:
	desafios_feitos[indice] = true
	trava = true
	desafio_resolvido.emit(mundo.estacoes[indice]["desafio"]["sucesso"])


## Para desafios de escolha: o mundo recebe cada tecla apertada.
func tecla_desafio(tecla: Key) -> void:
	if not em_desafio() or not mundo.has_method("tecla_desafio"):
		return
	if mundo.tecla_desafio(tecla):
		_resolver_desafio()
	else:
		_avisar_desafio()


func em_desafio() -> bool:
	return mundo.estacoes[indice].has("desafio") and not desafios_feitos.has(indice) and absf(s - pontos[indice]) < 0.01


## Uma estação pode perguntar o que o jogador acha que vai acontecer. Nenhuma resposta é punida.
func previsao_pendente() -> bool:
	var e: Dictionary = definicao["estacoes"][indice]
	return e.has("previsao") and not previsoes_feitas.has(indice) and not em_desafio() and absf(s - pontos[indice]) < 0.01


func responder_previsao(opcao: int) -> void:
	previsoes_feitas[indice] = opcao
	trava = true
	if mundo.has_method("previsao_respondida"):
		mundo.previsao_respondida(indice, opcao)


func quadro_em(pos_s: float) -> Dictionary:
	var pos := curva.sample_baked(clampf(pos_s, 0.0, total), true)
	var a := curva.sample_baked(clampf(pos_s + 0.6, 0.0, total), true)
	var b := curva.sample_baked(clampf(pos_s - 0.6, 0.0, total), true)
	if curva.get_point_position(0).is_equal_approx(curva.get_point_position(curva.point_count - 1)):
		a = curva.sample_baked(fposmod(pos_s + 0.6, total), true)
		b = curva.sample_baked(fposmod(pos_s - 0.6, total), true)
	return {"pos": pos, "tan": (a - b).normalized()}


func _proximo(sentido: int) -> float:
	if sentido > 0:
		for p in pontos:
			if p > s + 0.0001:
				return p
	else:
		for i in range(pontos.size() - 1, -1, -1):
			if pontos[i] < s - 0.0001:
				return pontos[i]
	return NAN


func atualizar(dt: float, ativo: bool) -> void:
	tempo += dt
	tempo_na_estacao += dt
	var frente := ativo and (Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_W))
	var tras := ativo and (Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_S))
	if not frente and not tras:
		trava = false

	if em_desafio():
		# As setas movem o desafio em vez do jogador, até ele ser resolvido.
		var direita := ativo and (Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))
		var esquerda := ativo and (Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
		if mundo.avancar_desafio(dt, float(direita) - float(esquerda)):
			_resolver_desafio()
		frente = false
		tras = false
	elif previsao_pendente():
		frente = false
		tras = false

	var ultimo: float = pontos[pontos.size() - 1]
	if ativo and not trava and frente and not quiz_pendente and s >= ultimo - 0.001:
		trava = true
		pediu_saida.emit()

	var turbo := 2.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0
	var vel_alvo := 0.0
	if not trava and frente and s < ultimo:
		vel_alvo = VELOCIDADE * turbo
	if not trava and tras and s > 0.0:
		vel_alvo = -VELOCIDADE * turbo

	# Desacelera ao se aproximar da próxima estação, para a chegada ser suave.
	var adiante := _proximo(1)
	var atras := _proximo(-1)
	if vel_alvo > 0.0 and not is_nan(adiante):
		vel_alvo = minf(vel_alvo, maxf(9.0, (adiante - s) * 1.7))
	if vel_alvo < 0.0 and not is_nan(atras):
		vel_alvo = maxf(vel_alvo, -maxf(9.0, (s - atras) * 1.7))
	v += (vel_alvo - v) * minf(1.0, dt * 5.0)
	if absf(v) < 0.02 and vel_alvo == 0.0:
		v = 0.0

	var novo := s + v * dt
	# A folga precisa ser maior que a de _proximo. Senão, parar quase em cima de uma estação faz pulá-la.
	if v > 0.0 and not is_nan(adiante) and novo >= adiante - 0.01:
		s = adiante
		v = 0.0
		trava = true
		_chegar(pontos.find(adiante))
	elif v < 0.0 and not is_nan(atras) and novo <= atras + 0.01:
		s = atras
		v = 0.0
		trava = true
		_chegar(pontos.find(atras))
	else:
		s = clampf(novo, 0.0, ultimo)

	_aplicar_jogador(dt)
	mundo.atualizar(dt, tempo, self)
	_calcular_alvos()
	cam_pos = cam_pos.lerp(alvo_pos, minf(1.0, dt * 3.2))
	cam_olhar = cam_olhar.lerp(alvo_olhar, minf(1.0, dt * 3.6))
	if not arrastando:
		olhar_yaw *= maxf(0.0, 1.0 - dt * 1.5)
		olhar_pitch *= maxf(0.0, 1.0 - dt * 1.5)
	_aplicar_camera()


func _aplicar_jogador(dt: float) -> void:
	var q := quadro_em(s)
	mundo.jogador.position = q["pos"]
	mundo.jogador.basis = Kit.base_olhando(q["tan"])
	mundo.jogador.atualizar(dt, tempo)


func _calcular_alvos() -> void:
	var q := quadro_em(s)
	var pos: Vector3 = q["pos"]
	var tan: Vector3 = q["tan"]
	var viagem_pos := pos - tan * 17.0 + Vector3.UP * 5.5
	var viagem_olhar := pos + tan * 12.0

	# Perto de uma estação, a câmera abre para a vista planejada daquela cena.
	var mais_perto := 0
	var menor := INF
	for i in pontos.size():
		var d := absf(pontos[i] - s)
		if d < menor:
			menor = d
			mais_perto = i
	var e: Dictionary = mundo.estacoes[mais_perto]
	var qe := quadro_em(pontos[mais_perto])
	var base := Kit.base_olhando(qe["tan"])
	var vista: Vector3 = e["vista_abs"] if e.has("vista_abs") else qe["pos"] + base * (e["vista"] as Vector3)
	var olhar: Vector3 = e["olhar_abs"] if e.has("olhar_abs") else qe["pos"] + base * (e["olhar"] as Vector3)
	var k := 1.0 - smoothstep(0.0, 1.0, menor / 34.0)
	alvo_pos = viagem_pos.lerp(vista, k)
	alvo_olhar = viagem_olhar.lerp(olhar, k)


func _aplicar_camera() -> void:
	var r := cam_pos - cam_olhar
	r = r.rotated(Vector3.UP, olhar_yaw)
	var lado := Vector3.UP.cross(r).normalized()
	r = r.rotated(lado, olhar_pitch)
	camera.look_at_from_position(cam_olhar + r, cam_olhar, Vector3.UP)

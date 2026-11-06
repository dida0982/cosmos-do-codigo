class_name Cosmos
extends Node3D
## O espaço: você pilota uma nave entre os 14 planetas. Planetas concluídos acendem e ligam as pontes.

const ESCALA_ORBITA := 12.0
const ESCALA_RAIO := 6.0
const VELOCIDADE := 70.0
const TURBO := 3.0

var camera := Camera3D.new()
var nave: Node3D
var motor: MeshInstance3D
var planetas: Array[Dictionary] = []
var pontes: Array[Dictionary] = []
var i_alvo := 0
var perto = null
var rumo := 0.0
var inclinacao := 0.0
var vel := 0.0
var tempo_acelerando := 0.0
var cam_pos := Vector3.ZERO
var cam_olhar := Vector3.ZERO


static func posicao_planeta(indice: int, total: int) -> Vector3:
	var angulo := float(indice) / total * TAU * 1.15
	var raio := (15.0 + indice * 1.55) * ESCALA_ORBITA
	return Vector3(cos(angulo) * raio, sin(indice * 1.4) * 3.2 * ESCALA_ORBITA, sin(angulo) * raio)


static func material_planeta(cor: Color, semente: int) -> StandardMaterial3D:
	var ruido := FastNoiseLite.new()
	ruido.seed = semente * 37
	ruido.frequency = 0.012
	ruido.fractal_octaves = 5
	var g := Gradient.new()
	g.set_color(0, cor * 0.42)
	g.set_color(1, cor.lightened(0.28))
	g.add_point(0.5, cor)
	var t := NoiseTexture2D.new()
	t.width = 1024
	t.height = 512
	t.seamless = true
	t.noise = ruido
	t.color_ramp = g
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.roughness = 0.85
	m.metallic = 0.0
	return m


static func criar_nave() -> Node3D:
	var n := Node3D.new()
	var corpo := Kit.cilindro(0.0, 1.1, 5.4, Kit.solido(Color("#dfe6f5"), 0.0, 0.3, 0.6), Vector3.ZERO, 16)
	corpo.rotation.x = PI / 2.0
	n.add_child(corpo)
	n.add_child(Kit.caixa(6.2, 0.14, 1.7, Kit.solido(Color("#8fa3c9"), 0.0, 0.4, 0.5), Vector3(0, 0, -1.3)))
	var cabine := Kit.esfera(0.55, Kit.solido(Color("#1b2a4a"), 0.0, 0.1, 0.9), Vector3(0, 0.5, 0.2), 16)
	cabine.scale = Vector3(1, 0.7, 1.6)
	n.add_child(cabine)
	var luz_motor := Kit.brilho(3.2, Color("#66ccff"))
	luz_motor.position.z = -3.0
	luz_motor.name = "Motor"
	n.add_child(luz_motor)
	return n


func _init(lista: Array, prontos: Dictionary) -> void:
	add_child(Kit.ambiente(Color("#25305a"), 0.12, 0.45))
	add_child(Kit.sol(Vector3(-40, 60, 0), 2.0))
	camera.fov = 55.0
	camera.far = 7000.0
	add_child(camera)

	for i in lista.size():
		var p: Dictionary = lista[i]
		var pos := posicao_planeta(i, lista.size())
		var raio: float = p["raio"] * ESCALA_RAIO
		var cor := Color(p["cor"])
		var pronto := prontos.has(int(p["id"]))
		var material := material_planeta(cor, int(p["id"]))
		var malha := Kit.esfera(raio, material, pos, 64)
		add_child(malha)
		var halo := Kit.brilho(raio * 3.4, cor, 0.55 if pronto else 0.12)
		halo.position = pos
		add_child(halo)
		var nome := Kit.rotulo_de_tela(p["nome"], Color("#cfd5e6"))
		nome.position = pos + Vector3(0, raio + 5.0, 0)
		add_child(nome)
		planetas.append({
			"id": int(p["id"]), "nome": p["nome"], "cor": cor, "pos": pos, "raio": raio, "conecta": p["conecta"],
			"malha": malha, "material": material, "halo": halo, "rotulo": nome, "pronto": pronto,
		})

	var vistos := {}
	var por_id := {}
	for p in planetas:
		por_id[p["id"]] = p
	for p in planetas:
		for outro in p["conecta"]:
			var a: int = p["id"]
			var b := int(outro)
			var chave := "%d-%d" % [min(a, b), max(a, b)]
			if vistos.has(chave):
				continue
			vistos[chave] = true
			var l := Kit.linha(PackedVector3Array([p["pos"], por_id[b]["pos"]]), p["cor"], 0.05)
			add_child(l)
			pontes.append({"a": a, "b": b, "linha": l})

	nave = criar_nave()
	motor = nave.get_node("Motor")
	add_child(nave)
	for i in planetas.size():
		if planetas[i]["pronto"]:
			i_alvo = i
			break


func aplicar_progresso(concluidos: Array) -> void:
	for p in planetas:
		var feito: bool = concluidos.has(p["id"])
		var m: StandardMaterial3D = p["material"]
		m.albedo_color = Color.WHITE * (1.0 if feito or p["pronto"] else 0.32)
		m.albedo_color.a = 1.0
		m.emission_enabled = feito or p["pronto"]
		m.emission = p["cor"]
		m.emission_energy_multiplier = 0.4 if feito else 0.1
		var cor_halo: StandardMaterial3D = p["halo"].material_override
		cor_halo.albedo_color.a = 0.85 if feito else (0.55 if p["pronto"] else 0.12)
	for ponte in pontes:
		var n := int(concluidos.has(ponte["a"])) + int(concluidos.has(ponte["b"]))
		var m: StandardMaterial3D = ponte["linha"].material_override
		m.albedo_color.a = [0.05, 0.22, 0.9][n]


func planeta_por_id(id: int) -> Dictionary:
	for p in planetas:
		if p["id"] == id:
			return p
	return {}


## Coloca a nave fora do planeta, de frente para o destino.
func posicionar_perto(id_planeta: int, id_alvo := -1) -> void:
	var p := planeta_por_id(id_planeta)
	var mirar := id_alvo if id_alvo >= 0 else id_planeta
	for i in planetas.size():
		if planetas[i]["id"] == mirar:
			i_alvo = i
	var alvo_pos: Vector3 = planetas[i_alvo]["pos"]
	var outro := id_alvo >= 0 and id_alvo != id_planeta
	var direcao: Vector3
	if outro:
		direcao = (alvo_pos - p["pos"]).normalized() * p["raio"] * 2.6
	else:
		var fora: Vector3 = p["pos"]
		fora.y = 0.0
		direcao = fora.normalized() * p["raio"] * 10.0
	nave.position = p["pos"] + direcao
	apontar_para(alvo_pos, 1.0)
	vel = 0.0
	cam_pos = nave.position + Vector3(0, 7, 0) - frente() * 24.0
	cam_olhar = nave.position + frente() * 30.0
	_aplicar_camera()


func frente() -> Vector3:
	return Vector3(sin(rumo) * cos(inclinacao), sin(inclinacao), cos(rumo) * cos(inclinacao))


func apontar_para(ponto: Vector3, forca: float) -> void:
	var d := (ponto - nave.position).normalized()
	rumo += wrapf(atan2(d.x, d.z) - rumo, -PI, PI) * forca
	inclinacao += (asin(clampf(d.y, -1.0, 1.0)) - inclinacao) * forca


func trocar_alvo(passo: int) -> void:
	i_alvo = posmod(i_alvo + passo, planetas.size())


func alvo() -> Dictionary:
	return planetas[i_alvo]


func atualizar(dt: float, ativo: bool) -> void:
	var esquerda := ativo and (Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	var direita := ativo and (Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))
	var giro := 1.5 * dt
	if esquerda:
		rumo += giro
	if direita:
		rumo -= giro
	# As setas fazem o mesmo que W, A, S e D: ← → viram, ↑ ↓ sobem e descem.
	if ativo and (Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)):
		inclinacao = minf(inclinacao + giro * 0.7, 1.2)
	if ativo and (Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)):
		inclinacao = maxf(inclinacao - giro * 0.7, -1.2)
	if ativo and Input.is_physical_key_pressed(KEY_F):
		apontar_para(alvo()["pos"], minf(1.0, dt * 3.0))

	# Shift é o acelerador. Segurando por mais de um segundo, a nave ganha velocidade até o turbo.
	# Soltando, ela desacelera até parar.
	var vel_alvo := 0.0
	if ativo and Input.is_physical_key_pressed(KEY_SHIFT):
		tempo_acelerando += dt
		vel_alvo = VELOCIDADE * lerpf(1.0, TURBO, clampf((tempo_acelerando - 1.0) / 1.5, 0.0, 1.0))
	else:
		tempo_acelerando = 0.0
	vel += (vel_alvo - vel) * minf(1.0, dt * 2.2)

	var f := frente()
	nave.position += f * vel * dt
	nave.rotation = Vector3(-inclinacao, rumo, -(float(esquerda) - float(direita)) * 0.35)
	motor.scale = Vector3.ONE * (0.6 + absf(vel) / VELOCIDADE * 0.7)

	perto = null
	var menor := INF
	for p in planetas:
		p["malha"].rotation.y += dt * 0.05
		var d: float = nave.position.distance_to(p["pos"])
		p["rotulo"].modulate.a = 1.0 if p == alvo() else clampf(1.15 - d / 420.0, 0.22, 1.0)
		# A nave contorna o planeta em vez de atravessá-lo.
		if d < p["raio"] + 4.0:
			nave.position = p["pos"] + (nave.position - p["pos"]).normalized() * (p["raio"] + 4.0)
			vel *= 0.4
		if d < p["raio"] * 2.4 + 34.0 and d < menor:
			menor = d
			perto = p

	cam_pos = cam_pos.lerp(nave.position - f * 24.0 + Vector3(0, 7, 0), minf(1.0, dt * 4.0))
	cam_olhar = cam_olhar.lerp(nave.position + f * 30.0, minf(1.0, dt * 5.0))
	_aplicar_camera()


func _aplicar_camera() -> void:
	camera.position = cam_pos
	camera.look_at_from_position(cam_pos, cam_olhar, Vector3.UP)

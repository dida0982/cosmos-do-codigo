class_name Superficie
extends Node3D
## A superfície de um planeta: você pousa, anda a pé e escolhe um tema em um dos portais.
## A lista de temas vem de conteudo/planetas/<planeta>.json. Este arquivo serve para qualquer planeta.

const RAIO := 80.0
const VELOCIDADE := 17.0
const CORRIDA := 2.0
const ALCANCE := 0.17 ## Distância, em radianos, para interagir com um portal ou com a nave.
const IMPULSO_PULO := 15.0
const GRAVIDADE := 38.0
const OURO := Color("#f2c14e")
const CINZA := Color("#4c5268")

const SHADER_PORTAL := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 cor = vec3(1.0);
uniform float forca = 1.0;
uniform float giro = 0.6;
void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p) * 2.0;
	float a = atan(p.y, p.x);
	float s = 0.5 + 0.5 * sin(a * 6.0 - r * 14.0 + TIME * giro * 5.0);
	vec3 c = mix(cor * 0.25, mix(cor, vec3(1.0), 0.55), clamp(1.0 - r + 0.28 * s, 0.0, 1.0));
	ALBEDO = c * forca;
	EMISSION = c * forca * 0.6;
	ALPHA = smoothstep(1.0, 0.97, r) * (0.55 + 0.4 * forca);
}
"""

var planeta: Dictionary
var definicao: Dictionary
var tema_concluido: Callable
var camera := Camera3D.new()
var personagem: Node3D
var pernas: Array[Node3D] = []
var bracos: Array[Node3D] = []
var fase_passo := 0.0
var temas: Array[Dictionary] = []
var ponto_nave: Dictionary
var i_alvo := 0
var perto = null
var cima := Vector3.UP
var frente := Vector3.BACK
var vel := 0.0
var altura := 0.0 ## Altura do pulo acima do chão.
var vel_altura := 0.0
var tempo := 0.0
var cam_pos := Vector3.ZERO
var cam_olhar := Vector3.ZERO
var cam_cima := Vector3.UP
var ligacoes: Array[Dictionary] = []
var pulsos: MultiMeshInstance3D
var pontos_trilha: Array[Vector3] = []


static func direcao_do_polo(azimute_graus: float, distancia: float) -> Vector3:
	var a := deg_to_rad(azimute_graus)
	return Vector3(sin(distancia) * sin(a), cos(distancia), sin(distancia) * cos(a))


static func tangente(de: Vector3, para: Vector3) -> Vector3:
	return (para - de * para.dot(de)).normalized()


func _init(info_planeta: Dictionary, def: Dictionary, concluido: Callable) -> void:
	planeta = info_planeta
	definicao = def
	tema_concluido = concluido
	var cor: Color = planeta["cor"]

	add_child(Kit.ambiente(cor, 0.16, 0.5))
	add_child(Kit.sol(Vector3(-50, 30, 0), 1.6))
	camera.fov = 55.0
	camera.far = 6000.0
	add_child(camera)

	var material_chao := Cosmos.material_planeta(cor, planeta["id"])
	material_chao.albedo_color = Color(0.36, 0.36, 0.38)
	add_child(Kit.esfera(RAIO, material_chao, Vector3.ZERO, 128))
	add_child(Kit.brilho(RAIO * 3.5, cor, 0.16))

	var nave := Cosmos.criar_nave()
	nave.scale = Vector3.ONE * 1.7
	nave.position = Vector3(0, RAIO + 1.8, 0)
	add_child(nave)
	add_child(Kit.cilindro(9.0, 10.0, 1.0, Kit.solido(Color("#20253a"), 0.0, 0.7, 0.2), Vector3(0, RAIO, 0), 48))
	ponto_nave = {"id": "nave", "titulo": "Sua nave", "direcao": Vector3.UP, "pos": Vector3(0, RAIO, 0)}

	for tema in definicao["temas"]:
		var direcao := direcao_do_polo(tema["azimute"], tema["distancia"])
		var portal := _criar_portal(tema, Color(tema["cor"]) if tema.has("cor") else cor)
		portal.position = direcao * RAIO
		var z := tangente(direcao, Vector3.UP)
		portal.basis = Basis(direcao.cross(z).normalized(), direcao, z)
		add_child(portal)
		var item: Dictionary = tema.duplicate()
		item["direcao"] = direcao
		item["portal"] = portal
		item["pos"] = portal.position
		temas.append(item)
	for t in temas:
		_concluir_portal(t)

	_criar_caminhos(cor)
	match definicao.get("cenario", ""):
		"neuronios":
			_criar_neuronios(cor)
		"livros":
			_criar_livros(cor)
	_criar_personagem(cor)
	pousar()


func _criar_portal(tema: Dictionary, cor_planeta: Color) -> Node3D:
	var pronto: bool = tema["jornada"] != null
	var g := Node3D.new()
	var cor_anel := cor_planeta if pronto or tema.has("cor") else CINZA
	var material_anel := Kit.solido(cor_anel, 1.4 if pronto else 0.25, 0.35, 0.5)
	g.add_child(Kit.anel(7.2, 0.55, material_anel, Vector3(0, 8, 0)))

	var shader := Shader.new()
	shader.code = SHADER_PORTAL
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("cor", cor_planeta if pronto else Color("#4a4f66"))
	m.set_shader_parameter("forca", 1.0 if pronto else 0.3)
	m.set_shader_parameter("giro", 0.6 if pronto else 0.12)
	var disco := QuadMesh.new()
	disco.size = Vector2(13.8, 13.8)
	g.add_child(Kit.malha(disco, m, Vector3(0, 8, 0)))

	g.add_child(Kit.cilindro(6.0, 7.0, 1.0, Kit.solido(Color("#20253a"), 0.0, 0.7, 0.2), Vector3(0, 0.3, 0)))
	var luz := Kit.brilho(26.0, cor_planeta if pronto else CINZA, 0.3 if pronto else 0.08)
	luz.position.y = 8.0
	g.add_child(luz)

	var sinal := Placa.new(_linhas_do_sinal(tema, false), 21.0, {"altura": 330, "centro": true, "borda": Color(1, 1, 1, 0.55 if pronto else 0.2)})
	sinal.position.y = 19.5
	sinal.name = "Sinal"
	g.add_child(sinal)
	g.set_meta("anel", material_anel)
	return g


func _linhas_do_sinal(tema: Dictionary, feito: bool) -> Array:
	var pronto: bool = tema["jornada"] != null
	var situacao := "✓ Concluído" if feito else ("Pronto para explorar" if pronto else "Em breve")
	var cor_situacao := OURO if feito else (Color("#9ff5c4") if pronto else Color("#8b93aa"))
	return [
		{"t": tema["titulo"], "tam": 58, "forte": true, "cor": Color.WHITE if pronto else Color("#aeb6cf")},
		{"t": tema["subtitulo"], "tam": 40, "cor": Color("#c9d0e6")},
		{"t": situacao, "tam": 38, "forte": true, "cor": cor_situacao},
	]


func _concluir_portal(t: Dictionary) -> void:
	var feito: bool = tema_concluido.call(t["id"])
	var portal: Node3D = t["portal"]
	var sinal: Placa = portal.get_node("Sinal")
	sinal.escrever(_linhas_do_sinal(t, feito))
	if feito:
		var m: StandardMaterial3D = portal.get_meta("anel")
		m.albedo_color = OURO
		m.emission = OURO


## Pontos de luz no chão, da nave até cada portal. Os temas prontos ficam acesos.
func _criar_caminhos(cor: Color) -> void:
	var acesos := []
	var apagados := []
	if definicao.get("trilha", false):
		# Uma única trilha liga os portais, na ordem: o planeta se percorre como um livro.
		var anterior := Vector3.UP
		for t in temas:
			var d: Vector3 = t["direcao"]
			var passos := maxi(int(anterior.angle_to(d) * RAIO / 3.0), 2)
			for i in range(3, passos - 2):
				var ponto := anterior.slerp(d, float(i) / passos)
				pontos_trilha.append(ponto)
				(acesos if t["jornada"] != null else apagados).append(Transform3D(Basis(), ponto * (RAIO + 0.08)))
			anterior = d
	else:
		for t in temas:
			var passos := int(t["distancia"] * RAIO / 3.0)
			for i in range(3, passos - 1):
				var p := direcao_do_polo(t["azimute"], t["distancia"] * i / passos) * (RAIO + 0.08)
				(acesos if t["jornada"] != null else apagados).append(Transform3D(Basis(), p))
	var forma := SphereMesh.new()
	forma.radius = 0.26
	forma.height = 0.52
	forma.radial_segments = 10
	forma.rings = 5
	if not acesos.is_empty():
		add_child(Kit.multidao(forma, Kit.luz(cor, 1.6), acesos))
	if not apagados.is_empty():
		add_child(Kit.multidao(forma, Kit.luz(CINZA, 1.0), apagados))


func _distante_do_caminho(d: Vector3, t: Dictionary) -> bool:
	for i in 13:
		if d.angle_to(direcao_do_polo(t["azimute"], t["distancia"] * i / 12.0)) < 0.11:
			return false
	return true


## O planeta do livro tem pilhas de livros gigantes, longe da trilha e dos portais.
func _criar_livros(cor: Color) -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 23
	var capas: Array[Color] = [cor.darkened(0.25), Color("#7d3535"), Color("#2f5d73"), Color("#3f6b4a")]
	var por_capa: Array[Array] = [[], [], [], []]
	var miolos := []
	var pilhas := 0
	var tentativas := 0
	while pilhas < 64 and tentativas < 2500:
		tentativas += 1
		var d := Vector3(sorteio.randf_range(-1, 1), sorteio.randf_range(-1, 1), sorteio.randf_range(-1, 1)).normalized()
		var livre := d.angle_to(Vector3.UP) > 0.3
		for t in temas:
			livre = livre and d.angle_to(t["direcao"]) > 0.24
		for ponto in pontos_trilha:
			livre = livre and d.angle_to(ponto) > 0.1
		if not livre:
			continue
		pilhas += 1
		var altura := 0.0
		for _n in sorteio.randi_range(2, 7):
			var x := tangente(d, Vector3(0.3, 0.8, 0.5)).rotated(d, sorteio.randf_range(0.0, TAU))
			var z := x.cross(d).normalized()
			var largura := sorteio.randf_range(7.0, 11.0)
			var fundo := sorteio.randf_range(5.0, 8.0)
			var alto := sorteio.randf_range(1.0, 1.9)
			var centro := d * (RAIO + altura + alto / 2.0)
			por_capa[sorteio.randi_range(0, 3)].append(Transform3D(Basis(x * largura, d * alto, z * fundo), centro))
			miolos.append(Transform3D(Basis(x * largura * 0.97, d * alto * 0.72, z * (fundo + 0.08)), centro))
			altura += alto
	var forma := BoxMesh.new()
	for i in 4:
		if not por_capa[i].is_empty():
			add_child(Kit.multidao(forma, Kit.solido(capas[i], 0.0, 0.75, 0.05), por_capa[i]))
	add_child(Kit.multidao(forma, Kit.solido(Color("#e9dfc8"), 0.0, 0.9, 0.0), miolos))


## O planeta IA é coberto de neurônios luminosos, como o mapa descreve. Ficam longe dos caminhos.
func _criar_neuronios(cor: Color) -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 11
	var direcoes: Array[Vector3] = []
	var tentativas := 0
	while direcoes.size() < 42 and tentativas < 3000:
		tentativas += 1
		var d := Vector3(sorteio.randf_range(-1, 1), sorteio.randf_range(-1, 1), sorteio.randf_range(-1, 1)).normalized()
		if d.angle_to(Vector3.UP) <= 0.32:
			continue
		var livre := true
		for t in temas:
			if d.angle_to(t["direcao"]) <= 0.3 or not _distante_do_caminho(d, t):
				livre = false
				break
		if livre:
			direcoes.append(d)

	var somas := []
	var hastes := []
	var topos: Array[Vector3] = []
	for d in direcoes:
		var altura := sorteio.randf_range(5.0, 9.5)
		var topo := d * (RAIO + altura)
		var tam := sorteio.randf_range(0.7, 1.25)
		somas.append(Transform3D(Basis().scaled(Vector3.ONE * tam), topo))
		var halo := Kit.brilho(tam * 7.0, cor, 0.4)
		halo.position = topo
		add_child(halo)
		topos.append(topo)
		for _h in 5:
			var lado := Vector3(sorteio.randf_range(-1, 1), sorteio.randf_range(-1, 1), sorteio.randf_range(-1, 1))
			lado = (lado - d * lado.dot(d)).normalized()
			var pe := d * RAIO + lado * sorteio.randf_range(2.0, 5.5)
			var v := topo - pe
			var b := Basis(Quaternion(Vector3.UP, v.normalized())) * Basis().scaled(Vector3(1, v.length(), 1))
			hastes.append(Transform3D(b, (pe + topo) * 0.5))
	var forma_soma := SphereMesh.new()
	forma_soma.radial_segments = 18
	forma_soma.rings = 9
	forma_soma.radius = 1.0
	forma_soma.height = 2.0
	add_child(Kit.multidao(forma_soma, Kit.luz(cor, 1.5), somas))
	var forma_haste := CylinderMesh.new()
	forma_haste.top_radius = 0.09
	forma_haste.bottom_radius = 0.22
	forma_haste.height = 1.0
	forma_haste.radial_segments = 6
	add_child(Kit.multidao(forma_haste, Kit.solido(cor * 0.55, 0.35, 0.5, 0.1, cor), hastes))

	# Ligações entre neurônios vizinhos, com um pulso de luz correndo por cada uma.
	for i in topos.size():
		var vizinhos := []
		for j in range(i + 1, topos.size()):
			var dist := topos[i].distance_to(topos[j])
			if dist < 62.0:
				vizinhos.append([dist, j])
		vizinhos.sort()
		for par in vizinhos.slice(0, 2):
			var a := topos[i]
			var b := topos[par[1]]
			var pontos := PackedVector3Array()
			for k in 21:
				var t := k / 20.0
				pontos.append(a.lerp(b, t).normalized() * (lerpf(a.length(), b.length(), t) + sin(t * PI) * 6.0))
			add_child(Kit.linha(pontos, cor, 0.45))
			ligacoes.append({"pontos": pontos, "fase": sorteio.randf(), "vel": sorteio.randf_range(0.12, 0.28)})
	var forma_pulso := SphereMesh.new()
	forma_pulso.radius = 0.34
	forma_pulso.height = 0.68
	forma_pulso.radial_segments = 8
	forma_pulso.rings = 4
	var transformacoes := []
	for _l in ligacoes:
		transformacoes.append(Transform3D())
	pulsos = Kit.multidao(forma_pulso, Kit.luz(Color.WHITE, 1.6), transformacoes)
	add_child(pulsos)


func _criar_personagem(cor: Color) -> void:
	personagem = Node3D.new()
	var branco := Kit.solido(Color("#e8ecf5"), 0.0, 0.4, 0.2)
	var destaque := Kit.solido(cor, 0.35, 0.4, 0.2)
	personagem.add_child(Kit.capsula(0.62, 0.9, branco, Vector3(0, 1.95, 0)))
	personagem.add_child(Kit.esfera(0.62, branco, Vector3(0, 3.3, 0)))
	var viseira := Kit.esfera(0.45, Kit.solido(Color("#0c1830"), 0.35, 0.08, 0.9, Color("#2a6cff")), Vector3(0, 3.34, 0.36))
	viseira.scale = Vector3(1, 0.72, 0.7)
	personagem.add_child(viseira)
	personagem.add_child(Kit.caixa(0.85, 1.05, 0.42, destaque, Vector3(0, 2.1, -0.68)))
	for lado in [-1.0, 1.0]:
		pernas.append(_membro(personagem, lado * 0.3, 1.3, 0.72, branco))
		bracos.append(_membro(personagem, lado * 0.8, 2.5, 0.62, destaque))
	add_child(personagem)


func _membro(pai: Node3D, x: float, y: float, altura: float, material: Material) -> Node3D:
	var pivo := Node3D.new()
	pivo.position = Vector3(x, y, 0)
	pivo.add_child(Kit.capsula(0.2, altura, material, Vector3(0, -altura / 2.0 - 0.1, 0)))
	pai.add_child(pivo)
	return pivo


func destinos() -> Array:
	return temas + [ponto_nave]


func alvo() -> Dictionary:
	return destinos()[i_alvo]


func trocar_alvo(passo: int) -> void:
	i_alvo = posmod(i_alvo + passo, destinos().size())


func _proximo_tema() -> int:
	for i in temas.size():
		if temas[i]["jornada"] != null and not tema_concluido.call(temas[i]["id"]):
			return i
	return -1


func pular() -> void:
	if altura <= 0.0:
		vel_altura = IMPULSO_PULO


func _colocar(novo_cima: Vector3, nova_frente: Vector3) -> void:
	cima = novo_cima.normalized()
	frente = tangente(cima, nova_frente)
	vel = 0.0
	altura = 0.0
	vel_altura = 0.0
	cam_pos = cima * (RAIO + 7.5) - frente * 15.0
	cam_olhar = cima * (RAIO + 2.5) + frente * 8.0
	cam_cima = cima
	_aplicar_personagem()
	_aplicar_camera()


## Ao lado da nave, olhando para o primeiro tema ainda não concluído.
func pousar() -> void:
	var i := _proximo_tema()
	i_alvo = i if i >= 0 else 0
	var d: Vector3 = temas[i_alvo]["direcao"]
	var inicio := Vector3.UP.rotated(Vector3.UP.cross(d).normalized(), 0.15)
	_colocar(inicio, d)


## Depois de um tema, você reaparece em frente ao portal, voltado para a nave.
func voltar_do_tema(id_tema: String) -> void:
	var tema: Dictionary = {}
	for t in temas:
		_concluir_portal(t)
		if t["id"] == id_tema:
			tema = t
	var d: Vector3 = tema["direcao"]
	var inicio := d.rotated(d.cross(Vector3.UP).normalized(), 0.27)
	var i := _proximo_tema()
	i_alvo = i if i >= 0 else destinos().size() - 1
	_colocar(inicio, Vector3.UP)


func _aplicar_personagem() -> void:
	personagem.position = cima * (RAIO + altura)
	personagem.basis = Basis(cima.cross(frente).normalized(), cima, frente)


func _aplicar_camera() -> void:
	camera.look_at_from_position(cam_pos, cam_olhar, cam_cima)


func atualizar(dt: float, ativo: bool) -> void:
	tempo += dt
	var giro := 2.0 * dt
	if ativo and (Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A)):
		frente = frente.rotated(cima, giro)
	if ativo and (Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)):
		frente = frente.rotated(cima, -giro)
	if ativo and Input.is_physical_key_pressed(KEY_F):
		frente = frente.lerp(tangente(cima, alvo()["direcao"]), minf(1.0, dt * 6.0)).normalized()

	var corrida := CORRIDA if ativo and Input.is_physical_key_pressed(KEY_SHIFT) else 1.0
	var vel_alvo := 0.0
	if ativo and (Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W)):
		vel_alvo = VELOCIDADE * corrida
	if ativo and (Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S)):
		vel_alvo = -VELOCIDADE * 0.6
	vel += (vel_alvo - vel) * minf(1.0, dt * 7.0)

	if absf(vel) > 0.01:
		# Andar em uma esfera é girar a posição e a direção em torno do mesmo eixo.
		var eixo := cima.cross(frente).normalized()
		var angulo := vel * dt / RAIO
		cima = cima.rotated(eixo, angulo).normalized()
		frente = frente.rotated(eixo, angulo)
	frente = (frente - cima * frente.dot(cima)).normalized()
	if altura > 0.0 or vel_altura > 0.0:
		altura += vel_altura * dt
		vel_altura -= GRAVIDADE * dt
		if altura <= 0.0:
			altura = 0.0
			vel_altura = 0.0
	_aplicar_personagem()

	fase_passo += dt * 9.0 * absf(vel / VELOCIDADE)
	var ang := sin(fase_passo) * 0.75 * minf(1.0, absf(vel / VELOCIDADE))
	if altura > 0.0:
		# No ar: pernas encolhidas e braços abertos para cima.
		pernas[0].rotation.x = 0.55
		pernas[1].rotation.x = -0.25
		bracos[0].rotation.x = -2.3
		bracos[1].rotation.x = -2.3
	else:
		pernas[0].rotation.x = ang
		pernas[1].rotation.x = -ang
		bracos[0].rotation.x = -ang * 0.8
		bracos[1].rotation.x = ang * 0.8

	perto = null
	var menor := ALCANCE
	for d in destinos():
		var a: float = cima.angle_to(d["direcao"])
		if a < menor:
			menor = a
			perto = d

	for i in ligacoes.size():
		var l: Dictionary = ligacoes[i]
		var pontos: PackedVector3Array = l["pontos"]
		var u: float = fmod(l["fase"] + tempo * l["vel"], 1.0) * (pontos.size() - 1)
		var k := mini(int(u), pontos.size() - 2)
		pulsos.multimesh.set_instance_transform(i, Transform3D(Basis(), pontos[k].lerp(pontos[k + 1], u - k)))

	cam_pos = cam_pos.lerp(cima * (RAIO + 7.5) - frente * 15.0, minf(1.0, dt * 5.0))
	cam_olhar = cam_olhar.lerp(cima * (RAIO + 2.5) + frente * 8.0, minf(1.0, dt * 6.0))
	cam_cima = cam_cima.lerp(cima, minf(1.0, dt * 5.0)).normalized()
	_aplicar_camera()

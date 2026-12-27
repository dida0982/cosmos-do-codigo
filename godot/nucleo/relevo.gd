class_name Relevo
extends RefCounted
## O relevo de um planeta: colinas e montanhas longe dos caminhos, e chão plano nos portais e nas trilhas.
## A mesma conta serve para a malha e para os pés do personagem.

const CELA := 6.0 ## Divisões da grade que acha rápido os pontos planos vizinhos.
const LADO := 88 ## Quadrados por lado em cada uma das 6 faces.

var raio: float
var colinas := FastNoiseLite.new()
var montanhas := FastNoiseLite.new()
var _perto := {}
## Dados da malha, usados para espalhar capim e plantas sem refazer a conta.
var pontos := PackedVector3Array()
var livres := PackedFloat32Array()
var normais := PackedVector3Array()


func _init(raio_planeta: float, semente: int) -> void:
	raio = raio_planeta
	colinas.seed = semente * 13 + 5
	colinas.frequency = 0.022
	colinas.fractal_octaves = 3
	montanhas.seed = semente * 29 + 3
	montanhas.frequency = 0.014
	montanhas.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	montanhas.fractal_octaves = 4


## Em volta de `d`, o chão é plano até `dentro` e volta ao relevo normal em `fora` (distâncias no mundo).
func aplainar(d: Vector3, dentro: float, fora: float) -> void:
	var item := [d, dentro / raio, fora / raio]
	var alcance := int(ceil(fora / raio * CELA))
	var c := Vector3i((d * CELA).floor())
	for x in range(-alcance, alcance + 1):
		for y in range(-alcance, alcance + 1):
			for z in range(-alcance, alcance + 1):
				var k := c + Vector3i(x, y, z)
				if not _perto.has(k):
					_perto[k] = []
				_perto[k].append(item)


## 0 no caminho e nos portais, 1 no terreno livre.
func liberdade(d: Vector3) -> float:
	var livre := 1.0
	for item in _perto.get(Vector3i((d * CELA).floor()), []):
		var dist: float = d.distance_to(item[0])
		if dist < item[2]:
			livre = minf(livre, smoothstep(item[1], item[2], dist))
			if livre <= 0.0:
				return 0.0
	return livre


func _altura(d: Vector3, livre: float) -> float:
	if livre <= 0.0:
		return 0.0
	var p := d * raio
	var h := (colinas.get_noise_3dv(p) * 0.5 + 0.5) * 7.0
	var m := montanhas.get_noise_3dv(p) * 0.5 + 0.5
	return h * livre + pow(m, 3.0) * 25.0 * livre * livre


func altura(d: Vector3) -> float:
	return _altura(d, liberdade(d))


func criar_malha() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := LADO + 1
	var faces := [
		[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD],
		[Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT],
		[Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT],
	]
	pontos.resize(6 * n * n)
	livres.resize(6 * n * n)
	normais.resize(6 * n * n)
	var i := 0
	for f in faces:
		for a in n:
			for b in n:
				# A tangente deixa os quadrados com tamanho quase igual em toda a esfera.
				var u := tan((float(a) / LADO * 2.0 - 1.0) * PI / 4.0)
				var v := tan((float(b) / LADO * 2.0 - 1.0) * PI / 4.0)
				var d: Vector3 = (f[0] + f[1] * u + f[2] * v).normalized()
				var livre := liberdade(d)
				pontos[i] = d * (raio + _altura(d, livre))
				livres[i] = livre
				i += 1
	var indices := PackedInt32Array()
	for f in 6:
		for a in LADO:
			for b in LADO:
				var k: int = f * n * n + a * n + b
				var t := [k, k + n, k + 1, k + 1, k + n, k + n + 1]
				# O Godot mostra os triângulos no sentido horário, vistos de fora.
				var normal := (pontos[t[1]] - pontos[t[0]]).cross(pontos[t[2]] - pontos[t[0]])
				if normal.dot(pontos[k]) > 0.0:
					t = [k, k + 1, k + n, k + 1, k + n + 1, k + n]
				indices.append_array(PackedInt32Array(t))
				normal = normal if normal.dot(pontos[k]) > 0.0 else -normal
				for c in [k, k + 1, k + n, k + n + 1]:
					normais[c] += normal
	# Nas emendas entre as faces, a normal é a soma dos dois lados.
	var somas := {}
	for k in pontos.size():
		var a := (k / n) % n
		var b := k % n
		if a == 0 or b == 0 or a == LADO or b == LADO:
			var chave := Vector3i((pontos[k] * 50.0).round())
			somas[chave] = somas.get(chave, Vector3.ZERO) + normais[k]
	var cores := PackedColorArray()
	cores.resize(pontos.size())
	for k in pontos.size():
		var a := (k / n) % n
		var b := k % n
		if a == 0 or b == 0 or a == LADO or b == LADO:
			normais[k] = somas[Vector3i((pontos[k] * 50.0).round())]
		normais[k] = normais[k].normalized()
		cores[k] = Color(livres[k], 0, 0)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pontos
	arrays[Mesh.ARRAY_NORMAL] = normais
	arrays[Mesh.ARRAY_COLOR] = cores
	arrays[Mesh.ARRAY_INDEX] = indices
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return malha


## Um lugar sorteado na superfície: { pos, normal, livre }.
func sortear(sorteio: RandomNumberGenerator) -> Dictionary:
	var n := LADO + 1
	var k := sorteio.randi_range(0, 5) * n * n + sorteio.randi_range(0, LADO - 1) * n + sorteio.randi_range(0, LADO - 1)
	var u := sorteio.randf()
	var v := sorteio.randf()
	if u + v > 1.0:
		u = 1.0 - u
		v = 1.0 - v
	return {
		"pos": pontos[k] + (pontos[k + 1] - pontos[k]) * u + (pontos[k + n] - pontos[k]) * v,
		"normal": normais[k], "livre": livres[k],
	}

class_name ChipRede
extends Node3D
## O chip com rede de neurônios do modelo de linguagem. Volta igual sempre que o conceito reaparecer.

const COR := Color("#ff4d6d")
const OURO := Color("#f2c14e")

var nos: Array[MeshInstance3D] = []


func _init() -> void:
	add_child(Kit.caixa(56, 3, 44, Kit.solido(Color("#12182a"), 0.12, 0.45, 0.35, COR), Vector3(0, -6, 14)))
	var material_pino := Kit.solido(OURO, 0.35)
	for i in 18:
		for lado in [-1.0, 1.0]:
			add_child(Kit.caixa(1.1, 0.7, 3, material_pino, Vector3(-25.5 + i * 3, -6, 14 + lado * 23.4)))
	var camadas: Array[int] = [5, 7, 7, 5]
	var anteriores: Array[Vector3] = []
	var segmentos := PackedVector3Array()
	for c in camadas.size():
		var atuais: Array[Vector3] = []
		for i in camadas[c]:
			var p := Vector3(-21 + c * 14, 7 + (i - (camadas[c] - 1) / 2.0) * 2.6, 18)
			var no := Kit.esfera(0.8, Kit.luz(COR, 1.4), p, 16)
			no.set_meta("fase", c * 1.4 + i * 0.6)
			add_child(no)
			nos.append(no)
			atuais.append(p)
			for a in anteriores:
				segmentos.append(a)
				segmentos.append(p)
		anteriores = atuais
	add_child(Kit.segmentos(segmentos, COR, 0.22))


func animar(t: float) -> void:
	for no in nos:
		var m: StandardMaterial3D = no.material_override
		m.emission_energy_multiplier = 1.0 + 1.8 * maxf(0.0, sin(t * 4.0 - no.get_meta("fase")))

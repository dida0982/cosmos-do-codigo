class_name MundoEstacoes
extends Node3D
## Base para os mundos em que cada estação tem a sua cena, ao longo de um único trilho.
## Cada mundo só precisa criar o jogador, chamar construir_caminho e montar as cenas com _abrir, _placa e _titulo.

signal efeito(nome: String)

var curva := Curve3D.new()
var estacoes: Array[Dictionary] = []
var grupos: Array[Node3D] = []
var jogador: Node3D
var _pai: Node3D = self


## `vias` é uma lista de { p, e }: e é o número da estação, e pontos sem e só desenham a curva.
## `recuo` é a distância da câmera em cada estação. Em `olhar_alto`, a câmera mira mais acima.
func construir_caminho(def: Dictionary, vias: Array, recuo: Array, cor: Color, olhar_alto := []) -> void:
	curva.bake_interval = 0.5
	var chegada: Array[float] = []
	var pontos: Array[Vector3] = []
	var n := vias.size()
	for i in n:
		var ant: Vector3 = vias[maxi(i - 1, 0)]["p"]
		var seg: Vector3 = vias[mini(i + 1, n - 1)]["p"]
		var tan := (seg - ant) / 6.0
		curva.add_point(vias[i]["p"], -tan, tan)
		if vias[i].has("e"):
			chegada.append(curva.get_baked_length())
			pontos.append(vias[i]["p"])
	chegada[0] = 0.0
	for i in pontos.size():
		var p := pontos[i]
		var e := {
			"s": chegada[i],
			"vista_abs": p + Vector3(0, 6, recuo[i]),
			"olhar_abs": p + Vector3(0, 12.0 if olhar_alto.has(i) else 9.0, -8),
		}
		if def["estacoes"][i].has("desafio"):
			e["desafio"] = def["estacoes"][i]["desafio"]
		estacoes.append(e)
		var g := Node3D.new()
		g.position = p
		add_child(g)
		grupos.append(g)
	var total := curva.get_baked_length()
	var trilho := PackedVector3Array()
	for i in 1401:
		trilho.append(curva.sample_baked(total * i / 1400.0, true))
	add_child(Kit.tubo(trilho, 0.13, Kit.luz(cor, 1.0)))


## Tudo que for criado depois desta chamada pertence à cena da estação.
func _abrir(indice: int) -> void:
	_pai = grupos[indice]


func _placa(linhas: Array, largura: float, pos: Vector3, opcoes := {}) -> Placa:
	var p := Placa.new(linhas, largura, opcoes)
	p.position = pos
	_pai.add_child(p)
	return p


func _titulo(texto: String, largura: float, pos: Vector3, cor := Color("#ffe6c0")) -> Label3D:
	var r := Kit.rotulo(texto, largura, cor)
	r.position = pos
	_pai.add_child(r)
	return r


func _objeto(no: Node3D) -> Node3D:
	_pai.add_child(no)
	return no


## Mostra só a cena da estação atual e, em movimento, também as vizinhas.
func mostrar_cenas(jornada: Node) -> void:
	var i: int = jornada.indice
	var andando: bool = absf(jornada.v) > 0.5
	for k in grupos.size():
		grupos[k].visible = k == i or (andando and absi(k - i) == 1)


## Um mundo que usa uma tecla do jogo (como o R) no seu desafio devolve true aqui, e a tecla fica com ele.
func tecla_propria(_tecla: Key) -> bool:
	return false


## Mundos sem desafio contínuo não precisam reescrever isto.
func avancar_desafio(_dt: float, _direcao: float) -> bool:
	return false

class_name Kit
extends RefCounted
## Peças pequenas usadas em todos os níveis: materiais, formas, brilhos, textos e céu.

const COR_TEXTO := Color("#e8ecf5")

static var _fonte: SystemFont
static var _fonte_forte: SystemFont
static var _fonte_codigo: SystemFont
static var _textura_brilho: GradientTexture2D


static func fonte(forte := false) -> Font:
	if _fonte == null:
		_fonte = SystemFont.new()
		_fonte.font_names = PackedStringArray(["Segoe UI", "Arial"])
		_fonte_forte = SystemFont.new()
		_fonte_forte.font_names = PackedStringArray(["Segoe UI", "Arial"])
		_fonte_forte.font_weight = 700
	return _fonte_forte if forte else _fonte


static func fonte_codigo() -> Font:
	if _fonte_codigo == null:
		_fonte_codigo = SystemFont.new()
		_fonte_codigo.font_names = PackedStringArray(["Consolas", "Courier New"])
	return _fonte_codigo


static func solido(cor: Color, emissao := 0.0, rugosidade := 0.45, metalico := 0.35, cor_emissao = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = rugosidade
	m.metallic = metalico
	if emissao > 0.0:
		m.emission_enabled = true
		m.emission = cor if cor_emissao == null else cor_emissao
		m.emission_energy_multiplier = emissao
	return m


## Material que só emite luz. Acima de 1, ele ganha brilho (glow).
static func luz(cor: Color, energia := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = cor * energia
	m.albedo_color.a = 1.0
	m.emission_enabled = true
	m.emission = cor
	m.emission_energy_multiplier = energia
	return m


static func malha(forma: Mesh, material: Material, pos := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = forma
	m.material_override = material
	m.position = pos
	return m


static func caixa(l: float, a: float, p: float, material: Material, pos := Vector3.ZERO) -> MeshInstance3D:
	var forma := BoxMesh.new()
	forma.size = Vector3(l, a, p)
	return malha(forma, material, pos)


static func esfera(raio: float, material: Material, pos := Vector3.ZERO, detalhe := 24) -> MeshInstance3D:
	var forma := SphereMesh.new()
	forma.radius = raio
	forma.height = raio * 2.0
	forma.radial_segments = detalhe
	forma.rings = int(detalhe / 2.0)
	return malha(forma, material, pos)


static func cilindro(raio_topo: float, raio_base: float, altura: float, material: Material, pos := Vector3.ZERO, lados := 40) -> MeshInstance3D:
	var forma := CylinderMesh.new()
	forma.top_radius = raio_topo
	forma.bottom_radius = raio_base
	forma.height = altura
	forma.radial_segments = lados
	return malha(forma, material, pos)


static func capsula(raio: float, comprimento: float, material: Material, pos := Vector3.ZERO) -> MeshInstance3D:
	var forma := CapsuleMesh.new()
	forma.radius = raio
	forma.height = comprimento + raio * 2.0
	forma.radial_segments = 12
	forma.rings = 4
	return malha(forma, material, pos)


## Anel em pé, com o furo voltado para a frente (eixo Z).
static func anel(raio: float, espessura: float, material: Material, pos := Vector3.ZERO, lados := 72) -> MeshInstance3D:
	var forma := TorusMesh.new()
	forma.inner_radius = raio - espessura
	forma.outer_radius = raio + espessura
	forma.rings = lados
	forma.ring_segments = 12
	var m := malha(forma, material, pos)
	m.rotation.x = PI / 2.0
	return m


static func brilho(tamanho: float, cor: Color, opacidade := 1.0) -> MeshInstance3D:
	if _textura_brilho == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.25, Color(1, 1, 1, 0.45))
		_textura_brilho = GradientTexture2D.new()
		_textura_brilho.gradient = g
		_textura_brilho.fill = GradientTexture2D.FILL_RADIAL
		_textura_brilho.fill_from = Vector2(0.5, 0.5)
		_textura_brilho.fill_to = Vector2(1.0, 0.5)
		_textura_brilho.width = 128
		_textura_brilho.height = 128
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = _textura_brilho
	m.albedo_color = Color(cor.r, cor.g, cor.b, opacidade)
	m.no_depth_test = false
	var forma := QuadMesh.new()
	forma.size = Vector2.ONE * tamanho
	var q := malha(forma, m)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return q


## Título sem fundo, sempre de frente para a câmera. `largura` é o tamanho no mundo 3D.
static func rotulo(texto: String, largura: float, cor := Color.WHITE) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = fonte(true)
	r.font_size = 96
	r.outline_size = 8
	r.outline_modulate = Color(0, 0, 0, 0.55)
	r.modulate = cor
	r.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r.pixel_size = largura / max(fonte(true).get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x, 1.0)
	r.shaded = false
	return r


## Título com o mesmo tamanho na tela, perto ou longe.
static func rotulo_de_tela(texto: String, cor := Color.WHITE) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = fonte(true)
	r.font_size = 34
	r.outline_size = 8
	r.outline_modulate = Color(0, 0, 0, 0.7)
	r.modulate = cor
	r.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r.fixed_size = true
	r.pixel_size = 0.0009
	r.shaded = false
	return r


## Linha fina entre pontos.
static func linha(pontos: PackedVector3Array, cor: Color, alfa := 1.0) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pontos
	var forma := ArrayMesh.new()
	forma.add_surface_from_arrays(Mesh.PRIMITIVE_LINE_STRIP, arrays)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(cor.r, cor.g, cor.b, alfa)
	var l := malha(forma, m)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return l


## Muitas linhas soltas: cada par de pontos é uma linha.
static func segmentos(pontos: PackedVector3Array, cor: Color, alfa := 1.0) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pontos
	var forma := ArrayMesh.new()
	forma.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(cor.r, cor.g, cor.b, alfa)
	var l := malha(forma, m)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return l


## Chão escuro com grade, usado dentro dos temas.
static func chao_em_grade(pos: Vector3) -> MeshInstance3D:
	var forma := PlaneMesh.new()
	forma.size = Vector2(3000, 3000)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded;
uniform vec3 linha = vec3(0.5, 0.17, 0.26);
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 g = abs(fract(mundo.xz / 16.0 - 0.5) - 0.5) / fwidth(mundo.xz / 16.0);
	float l = 1.0 - min(min(g.x, g.y), 1.0);
	float d = smoothstep(900.0, 160.0, length(mundo - CAMERA_POSITION_WORLD));
	ALBEDO = mix(vec3(0.012, 0.01, 0.02), linha, l * d);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return malha(forma, material, pos)


## Tubo fino ao longo de pontos, para trilhos de luz.
static func tubo(pontos: PackedVector3Array, raio: float, material: Material, lados := 6) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pontos.size()
	for i in n:
		var tan := (pontos[(i + 1) % n] - pontos[(i - 1 + n) % n]).normalized()
		var lado := Vector3.UP.cross(tan).normalized()
		var cima := tan.cross(lado).normalized()
		for k in lados:
			var a := TAU * k / lados
			st.add_vertex(pontos[i] + (lado * cos(a) + cima * sin(a)) * raio)
	for i in n - 1:
		for k in lados:
			var a := i * lados + k
			var b := i * lados + (k + 1) % lados
			var c := (i + 1) * lados + k
			var d := (i + 1) * lados + (k + 1) % lados
			for v in [a, c, b, b, c, d]:
				st.add_index(v)
	st.generate_normals()
	var m := malha(st.commit(), material)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## Muitos objetos iguais em uma só chamada de desenho.
static func multidao(forma: Mesh, material: Material, transformacoes: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = forma
	mm.instance_count = transformacoes.size()
	for i in transformacoes.size():
		mm.set_instance_transform(i, transformacoes[i])
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = material
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return inst


## Base com z na direção `frente` e y o mais perto possível de `cima`. Quem olha por trás vê +x à esquerda.
static func base_olhando(frente: Vector3, cima := Vector3.UP) -> Basis:
	var z := frente.normalized()
	var x := cima.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z)


static func ambiente(cor_horizonte: Color, forca_horizonte := 0.2, luz_ambiente := 0.5) -> WorldEnvironment:
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """
shader_type sky;
uniform vec3 horizonte = vec3(0.1);
void sky() {
	vec3 d = normalize(EYEDIR);
	float h = pow(1.0 - abs(d.y), 7.0);
	vec3 cor = mix(vec3(0.004, 0.005, 0.016), horizonte, h);
	vec3 c = floor(d * 240.0);
	float r = fract(sin(dot(c, vec3(12.9898, 78.233, 45.164))) * 43758.5453);
	if (r > 0.9965) {
		vec3 centro = (c + 0.5) / 240.0;
		float brilho = fract(r * 97.0);
		cor += vec3(smoothstep(0.0035, 0.0, distance(d, normalize(centro)))) * (0.8 + 2.2 * brilho);
	}
	COLOR = cor;
}
"""
	material.shader = shader
	material.set_shader_parameter("horizonte", Vector3(cor_horizonte.r, cor_horizonte.g, cor_horizonte.b) * forca_horizonte)
	var ceu := Sky.new()
	ceu.sky_material = material
	var amb := Environment.new()
	amb.background_mode = Environment.BG_SKY
	amb.sky = ceu
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(0.8, 0.85, 1.0)
	amb.ambient_light_energy = luz_ambiente
	amb.tonemap_mode = Environment.TONE_MAPPER_ACES
	amb.glow_enabled = true
	amb.glow_intensity = 0.8
	amb.glow_bloom = 0.0
	amb.glow_hdr_threshold = 1.05
	amb.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	amb.ssao_enabled = true
	amb.ssao_intensity = 1.5
	var w := WorldEnvironment.new()
	w.environment = amb
	return w


static func sol(direcao := Vector3(-55, 35, 0), energia := 1.5) -> DirectionalLight3D:
	var s := DirectionalLight3D.new()
	s.rotation_degrees = direcao
	s.light_energy = energia
	s.shadow_enabled = true
	return s

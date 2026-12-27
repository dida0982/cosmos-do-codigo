class_name Visual
extends RefCounted
## O visual do universo: nebulosas, atmosferas, terreno, capim, plantas e a nave.
## A inspiração são as capas de ficção científica dos anos 70, com cores vivas e nada de espaço preto.
## Tudo é feito por código, com formas próprias. Nenhum modelo ou textura vem de outro jogo.

static var _ruido: NoiseTexture2D

## As cores de cada planeta em que dá para pousar. As plantas contrastam com o chão, e o céu contrasta com os dois.
const PALETAS := {
	14: {"zenite": "#0a86ad", "horizonte": "#ffd8c8", "capim": "#d23a5e", "capim2": "#ff8a7a", "terra": "#a5606a", "rocha": "#5b4a63", "copa": "#1fa79a", "copa2": "#7de0c0", "tronco": "#5a3a55", "brilho": "#ffd257", "planeta": "#e8875a", "lua": "#8fb7d8", "sol": "#fff0d6"},
	15: {"zenite": "#1f74c4", "horizonte": "#fbe9cf", "capim": "#c98f2f", "capim2": "#f2cf6b", "terra": "#b98a58", "rocha": "#7a6250", "copa": "#c2452f", "copa2": "#f08a4b", "tronco": "#5b4030", "brilho": "#4fe3d0", "planeta": "#5fb6a8", "lua": "#d98a7a", "sol": "#fff2d0"},
	16: {"zenite": "#5a3f9e", "horizonte": "#ffd3dc", "capim": "#1f9e8c", "capim2": "#7fe0b8", "terra": "#8c7f86", "rocha": "#4c5470", "copa": "#c04a9a", "copa2": "#ff9ac0", "tronco": "#3f3a5c", "brilho": "#ffe06b", "planeta": "#e0a05a", "lua": "#9fd8e0", "sol": "#ffeadc"},
}


static func paleta(id: int, cor: Color) -> Dictionary:
	var p := {}
	if PALETAS.has(id):
		for k in PALETAS[id]:
			p[k] = Color(PALETAS[id][k])
		return p
	# Planetas novos ganham uma paleta calculada a partir da cor deles, até alguém escolher a definitiva.
	var h := cor.h
	return {
		"zenite": Color.from_hsv(fposmod(h + 0.5, 1.0), 0.7, 0.62), "horizonte": Color.from_hsv(fposmod(h + 0.05, 1.0), 0.28, 1.0),
		"capim": Color.from_hsv(h, 0.7, 0.75), "capim2": Color.from_hsv(h, 0.5, 0.98), "terra": Color.from_hsv(h, 0.35, 0.6),
		"rocha": Color.from_hsv(h, 0.25, 0.38), "copa": Color.from_hsv(fposmod(h + 0.45, 1.0), 0.7, 0.7),
		"copa2": Color.from_hsv(fposmod(h + 0.45, 1.0), 0.45, 0.95), "tronco": Color.from_hsv(h, 0.4, 0.3), "brilho": Color("#ffe06b"),
		"planeta": Color.from_hsv(fposmod(h + 0.12, 1.0), 0.6, 0.85), "lua": Color.from_hsv(fposmod(h + 0.6, 1.0), 0.35, 0.85), "sol": Color("#fff0d6"),
	}


## Uma única textura de ruído serve para nuvens, chão e planetas.
static func ruido() -> NoiseTexture2D:
	if _ruido == null:
		var r := FastNoiseLite.new()
		r.seed = 7
		r.frequency = 0.008
		r.fractal_octaves = 6
		_ruido = NoiseTexture2D.new()
		_ruido.width = 512
		_ruido.height = 512
		_ruido.seamless = true
		_ruido.seamless_blend_skirt = 0.4
		_ruido.generate_mipmaps = true
		_ruido.noise = r
	return _ruido


static func _material(codigo: String, valores := {}) -> ShaderMaterial:
	var s := Shader.new()
	s.code = codigo
	var m := ShaderMaterial.new()
	m.shader = s
	for k in valores:
		m.set_shader_parameter(k, valores[k])
	return m


# ---------------------------------------------------------------- espaço

## A nebulosa é calculada uma vez e guardada no cubo do céu. A cada quadro, só as estrelas custam algo.
const CEU := """
shader_type sky;
uniform vec3 cor_a : source_color;
uniform vec3 cor_b : source_color;
uniform vec3 cor_c : source_color;
uniform vec3 fundo : source_color;
uniform float forca = 1.0;
uniform float serras = 0.0;
uniform vec3 horizonte : source_color;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 6; i++) { s += a * vn(p); p = p * 2.03 + 17.1; a *= 0.5; } return s; }

vec3 nebulosa(vec3 d) {
	vec3 q = d * 1.7 + 4.0;
	float dobra = fbm(q);
	float n = fbm(q + dobra * 2.2);
	float m = fbm(q * 1.3 + 9.0 - dobra * 1.6);
	float nuvem = smoothstep(0.36, 0.78, n);
	float poeira = smoothstep(0.42, 0.72, fbm(q * 2.4 + n * 2.0 + 21.0));
	vec3 c = mix(cor_a, cor_b, smoothstep(0.32, 0.62, m));
	c = mix(c, cor_c, pow(nuvem, 3.0) * 0.8);
	return fundo + c * nuvem * mix(1.0, 0.25, poeira) * forca;
}

float estrelas(vec3 d, float escala, float corte) {
	vec3 a = abs(d);
	vec2 uv; float face;
	if (a.x > a.y && a.x > a.z) { uv = d.yz / a.x; face = sign(d.x); }
	else if (a.y > a.z) { uv = d.xz / a.y; face = 3.0 * sign(d.y); }
	else { uv = d.xy / a.z; face = 5.0 * sign(d.z); }
	vec2 g = uv * escala; vec2 c = floor(g);
	float r = h3(vec3(c, face * 7.0 + 50.0));
	if (r < corte) { return 0.0; }
	vec2 alvo = vec2(0.3) + 0.4 * vec2(h3(vec3(c, face + 11.0)), h3(vec3(c, face + 23.0)));
	float brilho = h3(vec3(c, face + 31.0));
	return smoothstep(0.05 + 0.13 * brilho, 0.0, distance(fract(g), alvo)) * (0.25 + brilho * brilho * 2.6);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	if (AT_CUBEMAP_PASS) {
		COLOR = nebulosa(d);
	} else {
		vec3 cor = textureLod(RADIANCE, d, 0.0).rgb;
		cor += vec3(0.85, 0.92, 1.0) * estrelas(d, 90.0, 0.93) + vec3(1.0, 0.9, 0.8) * estrelas(d, 38.0, 0.965);
		if (serras > 0.0) {
			// Dentro dos temas: serras ao longe, com névoa, em vez de um horizonte reto.
			float ang = atan(d.x, d.z);
			cor = mix(cor, horizonte, pow(1.0 - clamp(abs(d.y), 0.0, 1.0), 9.0) * 0.75);
			for (int i = 0; i < 3; i++) {
				float k = float(i);
				vec3 p = vec3(cos(ang), sin(ang), 0.0) * (5.0 - k * 1.1) + k * 13.0;
				float topo = 0.085 - k * 0.028 + (fbm(p * 1.6) - 0.5) * (0.13 - k * 0.025);
				vec3 tom = mix(horizonte * 0.62, fundo * 0.9, (k + 1.0) / 3.2);
				cor = mix(cor, tom, smoothstep(0.0, 0.0025, topo - d.y));
			}
		}
		COLOR = cor;
	}
}
"""


static func _ambiente_com_ceu(material: ShaderMaterial, luz_ambiente: float, cor_luz: Color) -> WorldEnvironment:
	var ceu := Sky.new()
	ceu.sky_material = material
	ceu.radiance_size = Sky.RADIANCE_SIZE_512
	ceu.process_mode = Sky.PROCESS_MODE_QUALITY
	var amb := Environment.new()
	amb.background_mode = Environment.BG_SKY
	amb.sky = ceu
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = cor_luz
	amb.ambient_light_energy = luz_ambiente
	amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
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


static func ambiente_espacial() -> WorldEnvironment:
	return _ambiente_com_ceu(_material(CEU, {
		"cor_a": Color("#138a96"), "cor_b": Color("#c23a6b"), "cor_c": Color("#ffb060"), "fundo": Color("#0a1f38"), "forca": 1.15,
	}), 0.55, Color("#9fc4e8"))


## Dentro dos temas, o céu é mais escuro: os textos e as placas precisam continuar fáceis de ler.
static func ambiente_de_tema(cor: Color, luz_ambiente: float) -> WorldEnvironment:
	# Rosa com azul, ocre com azul, verde-água com ameixa: nada de vermelho com verde.
	var matiz := 0.86 if cor.h > 0.35 and cor.h < 0.6 else fposmod(cor.h + 0.62, 1.0)
	var oposta := Color.from_hsv(matiz, 0.75, 0.55)
	return _ambiente_com_ceu(_material(CEU, {
		"cor_a": oposta, "cor_b": Color.from_hsv(cor.h, minf(cor.s + 0.2, 1.0), 0.6), "cor_c": cor.lightened(0.2),
		"fundo": Color.from_hsv(matiz, 0.7, 0.13), "forca": 0.34, "serras": 1.0,
		"horizonte": Color.from_hsv(cor.h, cor.s * 0.8, 0.5),
	}), luz_ambiente, Color(0.8, 0.85, 1.0))


const PLANETA := """
shader_type spatial;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 mar : source_color;
uniform vec3 terra : source_color;
uniform vec3 alto : source_color;
uniform vec3 ar : source_color;
uniform float semente = 0.0;
uniform float vivo = 1.0;
uniform float aceso = 0.0;
varying vec3 local;
void vertex() { local = normalize(VERTEX); }
float amostra(vec3 p, vec3 w, float e) {
	return texture(ruido, p.yz * e + semente).r * w.x + texture(ruido, p.xz * e + semente * 1.7).r * w.y + texture(ruido, p.xy * e - semente).r * w.z;
}
void fragment() {
	vec3 p = normalize(local);
	vec3 w = pow(abs(p), vec3(5.0)); w /= w.x + w.y + w.z;
	float a = amostra(p, w, 0.32);
	float b = amostra(p + a * 0.12, w, 0.95);
	float h = a * 0.68 + b * 0.32;
	vec3 c = mix(mar * 0.7, mar, smoothstep(0.3, 0.48, h));
	float seco = smoothstep(0.49, 0.505, h);
	c = mix(c, mix(terra, alto, smoothstep(0.52, 0.7, h + (b - 0.5) * 0.25)), seco);
	c = mix(c, vec3(0.95), smoothstep(0.8, 0.9, abs(p.y) + (b - 0.5) * 0.3) * 0.8);
	vec3 pn = p; pn.xz = mat2(vec2(cos(TIME * 0.012), sin(TIME * 0.012)), vec2(-sin(TIME * 0.012), cos(TIME * 0.012))) * pn.xz;
	float nuvens = smoothstep(0.52, 0.72, amostra(pn * vec3(1.0, 1.5, 1.0) + b * 0.1 + 3.0, w, 0.5));
	c = mix(c, vec3(1.0, 0.97, 0.95), nuvens * 0.75);
	float cinza = dot(c, vec3(0.3, 0.5, 0.2));
	c = mix(mix(vec3(cinza), c, 0.55) * 0.55, c, vivo);
	float borda = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	ALBEDO = mix(c, ar, borda * 0.6);
	ROUGHNESS = mix(0.45, 0.95, max(seco, nuvens));
	SPECULAR = 0.35;
	EMISSION = ar * borda * mix(0.18, 0.75, vivo) + c * (0.05 * vivo + 0.35 * aceso);
}
"""

static func material_planeta(cor: Color, id: int) -> ShaderMaterial:
	return _material(PLANETA, {
		"ruido": ruido(), "mar": Color.from_hsv(fposmod(cor.h + 0.55, 1.0), 0.7, 0.48), "terra": cor.darkened(0.12),
		"alto": cor.lightened(0.35), "ar": cor.lerp(Color("#bfe8ff"), 0.45), "semente": fposmod(id * 0.37, 1.0),
	})


const ANEIS := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D ruido : repeat_enable;
uniform vec3 cor : source_color;
uniform float forca = 1.0;
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float faixas = texture(ruido, vec2(r * 1.7, 0.31)).r * 0.6 + texture(ruido, vec2(r * 6.0, 0.77)).r * 0.4;
	float a = smoothstep(0.58, 0.61, r) * smoothstep(1.0, 0.96, r) * smoothstep(0.32, 0.6, faixas);
	a *= 1.0 - 0.8 * smoothstep(0.012, 0.0, abs(r - 0.83));
	ALBEDO = mix(cor, vec3(1.0, 0.95, 0.88), faixas * 0.6) * 0.85;
	ALPHA = a * 0.8 * forca;
}
"""

static func aneis(raio: float, cor: Color) -> MeshInstance3D:
	var forma := PlaneMesh.new()
	forma.size = Vector2.ONE * raio * 4.4
	var m := Kit.malha(forma, _material(ANEIS, {"ruido": ruido(), "cor": cor.lightened(0.25)}))
	m.rotation = Vector3(0.35, 0.0, 0.28)
	return m


## Poeira espacial em volta da nave. Ela vira riscos de luz quando a velocidade sobe.
const POEIRA := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled;
uniform vec3 nave;
uniform vec3 rumo;
uniform float vel = 0.0;
varying float a;
void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 p = mod(base - nave, vec3(160.0)) - 80.0;
	vec3 centro = nave + p;
	vec3 olho = normalize(CAMERA_POSITION_WORLD - centro);
	vec3 lado = normalize(cross(rumo, olho));
	float comprido = 0.09 + vel * 0.045;
	vec3 mundo = centro + rumo * VERTEX.y * comprido + lado * VERTEX.x * 0.09;
	a = smoothstep(80.0, 45.0, length(p)) * smoothstep(9.0, 20.0, length(p));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(mundo, 1.0);
}
void fragment() { ALBEDO = vec3(0.7, 0.9, 1.0); ALPHA = a * (0.25 + 0.5 * clamp(vel / 200.0, 0.0, 1.0)); }
"""

static func poeira() -> MultiMeshInstance3D:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 5
	var t := []
	for _i in 420:
		t.append(Transform3D(Basis(), Vector3(sorteio.randf(), sorteio.randf(), sorteio.randf()) * 160.0))
	var forma := QuadMesh.new()
	forma.size = Vector2(1, 1)
	var m := Kit.multidao(forma, _material(POEIRA), t)
	m.custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	return m


static func pedra(semente: int, detalhe := 16) -> ArrayMesh:
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = detalhe
	esfera.rings = int(detalhe / 2.0)
	var r := FastNoiseLite.new()
	r.seed = semente
	r.frequency = 0.8
	r.noise_type = FastNoiseLite.TYPE_CELLULAR
	r.fractal_octaves = 2
	var st := SurfaceTool.new()
	st.create_from(esfera, 0)
	var arrays := st.commit_to_arrays()
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in v.size():
		v[i] *= 0.95 + r.get_noise_3dv(v[i].snapped(Vector3.ONE * 0.001)) * 0.55
	var limpo := []
	limpo.resize(Mesh.ARRAY_MAX)
	limpo[Mesh.ARRAY_VERTEX] = v
	limpo[Mesh.ARRAY_INDEX] = arrays[Mesh.ARRAY_INDEX]
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, limpo)
	st.clear()
	st.create_from(malha, 0)
	st.deindex()
	st.set_smooth_group(-1)
	st.generate_normals()
	return st.commit()


static func asteroides(planetas: Array) -> Array[MultiMeshInstance3D]:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 77
	var grupos: Array[Array] = [[], []]
	var tentativas := 0
	while grupos[0].size() + grupos[1].size() < 420 and tentativas < 3000:
		tentativas += 1
		var a := sorteio.randf_range(0.0, TAU)
		var r := sorteio.randf_range(150.0, 520.0)
		var p := Vector3(cos(a) * r, sorteio.randfn(0.0, 26.0), sin(a) * r)
		var livre := true
		for pl in planetas:
			livre = livre and p.distance_to(pl["pos"]) > pl["raio"] * 3.0
		if livre:
			var tam := pow(sorteio.randf(), 3.0) * 3.6 + 0.4
			var b := Basis.from_euler(Vector3(sorteio.randf(), sorteio.randf(), sorteio.randf()) * TAU).scaled(Vector3(tam, tam * sorteio.randf_range(0.6, 1.0), tam))
			grupos[sorteio.randi_range(0, 1)].append(Transform3D(b, p))
	var saida: Array[MultiMeshInstance3D] = []
	for i in 2:
		saida.append(Kit.multidao(pedra(i + 3, 12), Kit.solido(Color("#8b6f73"), 0.0, 0.95, 0.0), grupos[i]))
	return saida


# ---------------------------------------------------------------- superfície

## O céu da superfície é uma cúpula que acompanha a câmera. Os planetas do horizonte são desenhados nela.
const CUPULA := """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 zenite : source_color;
uniform vec3 horizonte : source_color;
uniform vec3 cor_sol : source_color;
uniform vec3 cor_planeta : source_color;
uniform vec3 cor_lua : source_color;
uniform vec3 sol = vec3(0.0, 1.0, 0.0);
varying vec3 dir;
void vertex() { dir = VERTEX; }

vec3 astro(vec3 ceu, vec3 d, vec3 c, float raio, vec3 cor, float anel) {
	c = normalize(c);
	float frente = dot(d, c);
	if (frente < 0.3) { return ceu; }
	vec3 lado = normalize(cross(vec3(0.0, 1.0, 0.0), c));
	vec3 cima = cross(c, lado);
	vec2 p = vec2(dot(d, lado), dot(d, cima)) / frente / raio;
	float r = length(p);
	float af = fwidth(r) * 1.5;
	vec3 saida = ceu;
	vec2 q = mat2(vec2(0.93, 0.37), vec2(-0.37, 0.93)) * p;
	float ra = length(vec2(q.x, q.y * 4.2));
	float faixa = texture(ruido, vec2(ra * 0.55, 0.4)).r;
	float a_anel = anel * smoothstep(1.35, 1.42, ra) * smoothstep(2.35, 2.25, ra) * smoothstep(0.3, 0.55, faixa) * 0.75;
	vec3 c_anel = mix(cor, vec3(1.0), 0.45) * (0.75 + 0.5 * faixa);
	if (q.y > 0.0) { saida = mix(saida, c_anel, a_anel); }
	if (r < 1.0 + af) {
		float z = sqrt(max(1.0 - r * r, 0.0));
		vec3 n = lado * p.x + cima * p.y - c * z;
		float luz = smoothstep(-0.25, 0.85, dot(n, sol));
		float t = texture(ruido, vec2(q.x * 0.16, q.y * 0.75) + 0.2).r * 0.6 + texture(ruido, q * 0.45 + n.z * 0.1).r * 0.4;
		vec3 s = mix(cor * 0.55, mix(cor, vec3(1.0), 0.35), smoothstep(0.32, 0.66, t));
		// Como todo astro visto de dia: a parte escura some no azul do céu.
		s = mix(ceu * 0.94, s, luz * 0.85) + ceu * 0.12;
		s += horizonte * pow(r, 7.0) * 0.35 * luz;
		saida = mix(saida, s, smoothstep(1.0 + af, 1.0 - af, r));
	}
	if (q.y <= 0.0) { saida = mix(saida, c_anel, a_anel); }
	return saida;
}

void fragment() {
	vec3 d = normalize(dir);
	float h = clamp(d.y, 0.0, 1.0);
	float ao_sol = max(dot(d, sol), 0.0);
	vec3 base = mix(horizonte, zenite, 1.0 - exp(-h * 6.5));
	vec3 cor = base;
	cor = astro(cor, d, vec3(-0.62, 0.30, 0.9), 0.085, cor_lua, 0.0);
	cor = astro(cor, d, vec3(0.52, 0.33, 0.9), 0.29, cor_planeta, 1.0);
	cor = astro(cor, d, vec3(-0.2, 0.42, -0.9), 0.20, cor_lua, 0.0);
	cor = mix(cor, horizonte, exp(-h * 15.0) * 0.8);
	cor += cor_sol * (pow(ao_sol, 900.0) * 6.0 + pow(ao_sol, 40.0) * 0.35 + pow(ao_sol, 5.0) * 0.08);
	if (d.y > 0.0) {
		vec2 uv = d.xz / (d.y + 0.22) * 0.17 + vec2(TIME * 0.0012, 0.0);
		float grande = texture(ruido, uv).r;
		float fino = texture(ruido, uv * 3.7 + 0.3).r;
		float dens = smoothstep(0.55, 0.70, grande * 0.72 + fino * 0.28);
		float sombra = texture(ruido, uv + sol.xz * 0.018).r;
		vec3 nuvem = mix(mix(horizonte, vec3(1.0), 0.75), mix(zenite, horizonte, 0.6) * 0.95, smoothstep(0.52, 0.78, sombra) * 0.7);
		cor = mix(cor, nuvem, dens * smoothstep(0.03, 0.22, d.y) * 0.88);
	}
	ALBEDO = cor;
}
"""

static func cupula(p: Dictionary, sol_local: Vector3) -> MeshInstance3D:
	var forma := SphereMesh.new()
	forma.radius = 3000.0
	forma.height = 6000.0
	forma.radial_segments = 48
	forma.rings = 24
	var m := Kit.malha(forma, _material(CUPULA, {
		"ruido": ruido(), "zenite": p["zenite"], "horizonte": p["horizonte"], "cor_sol": p["sol"],
		"cor_planeta": p["planeta"], "cor_lua": p["lua"], "sol": sol_local,
	}))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(m.material_override as ShaderMaterial).render_priority = -100
	return m


static func ambiente_de_superficie(p: Dictionary) -> WorldEnvironment:
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = p["horizonte"]
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = (p["zenite"] as Color).lerp(p["horizonte"], 0.65)
	amb.ambient_light_energy = 0.75
	amb.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	amb.tonemap_white = 1.6
	amb.glow_enabled = true
	amb.glow_intensity = 0.55
	amb.glow_bloom = 0.02
	amb.glow_hdr_threshold = 1.1
	amb.ssao_enabled = true
	amb.ssao_intensity = 2.0
	# A névoa dá distância às montanhas e esconde a curva do planeta pequeno.
	amb.fog_enabled = true
	amb.fog_mode = Environment.FOG_MODE_DEPTH
	amb.fog_light_color = p["horizonte"]
	amb.fog_light_energy = 1.0
	amb.fog_sun_scatter = 0.12
	amb.fog_density = 0.85
	amb.fog_depth_begin = 75.0
	amb.fog_depth_end = 300.0
	amb.fog_depth_curve = 0.85
	amb.adjustment_enabled = true
	amb.adjustment_saturation = 1.12
	var w := WorldEnvironment.new()
	w.environment = amb
	return w


const TERRENO := """
shader_type spatial;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 capim : source_color;
uniform vec3 capim2 : source_color;
uniform vec3 terra : source_color;
uniform vec3 rocha : source_color;
uniform float raio = 80.0;
varying vec3 local;
varying vec3 normal_local;
void vertex() { local = VERTEX; normal_local = NORMAL; }
float amostra(vec3 p, vec3 w, float e) {
	return texture(ruido, p.yz * e).r * w.x + texture(ruido, p.xz * e).r * w.y + texture(ruido, p.xy * e).r * w.z;
}
void fragment() {
	vec3 d = normalize(local);
	vec3 w = pow(abs(d), vec3(4.0)); w /= w.x + w.y + w.z;
	float a = amostra(local, w, 0.011);
	float b = amostra(local, w, 0.09);
	float ladeira = 1.0 - dot(normalize(normal_local), d);
	float altura = length(local) - raio;
	vec3 c = mix(capim * 0.55, mix(capim, capim2, 0.35) * 0.8, smoothstep(0.35, 0.65, a * 0.6 + b * 0.4));
	c = mix(c, terra * (0.72 + 0.5 * b), smoothstep(0.24, 0.05, COLOR.r + (b - 0.5) * 0.35));
	// Camadas de rocha: faixas que seguem a altura, quebradas pelo ruído.
	float faixa = texture(ruido, vec2(altura * 0.045 + a * 0.5, 0.37)).r;
	vec3 pedra = rocha * (0.45 + 0.75 * faixa + 0.55 * (b - 0.3));
	c = mix(c, pedra, smoothstep(0.10, 0.22, ladeira + (b - 0.5) * 0.12));
	c = mix(c, mix(rocha, vec3(1.0), 0.72), smoothstep(17.0, 23.0, altura + (b - 0.5) * 9.0) * smoothstep(0.42, 0.2, ladeira));
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
"""

static func terreno(relevo: Relevo, p: Dictionary) -> MeshInstance3D:
	return Kit.malha(relevo.criar_malha(), _material(TERRENO, {
		"ruido": ruido(), "capim": p["capim"], "capim2": p["capim2"], "terra": p["terra"], "rocha": p["rocha"], "raio": relevo.raio,
	}))


const CAPIM := """
shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 capim : source_color;
uniform vec3 capim2 : source_color;
uniform float vento = 1.0;
varying float alto;
varying float tom;
void vertex() {
	vec3 raiz = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	alto = UV.y;
	tom = fract(sin(dot(raiz, vec3(12.98, 78.23, 37.71))) * 43758.5);
	float onda = sin(TIME * 1.7 + dot(raiz, vec3(0.16, 0.11, 0.14))) + 0.5 * sin(TIME * 3.9 + dot(raiz, vec3(0.6, 0.5, 0.7)));
	VERTEX.xz += vec2(0.16, 0.09) * onda * alto * alto * vento;
	// Com a normal para cima, a luz do capim combina com a do chão.
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	// Folhas coladas na câmera somem, como as copas.
	if (smoothstep(3.5, 9.0, length(VERTEX)) < fract(52.9829 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711, 0.00584))))) { discard; }
	vec3 c = mix(capim * 0.42, mix(capim, capim2, 0.3 + 0.7 * tom), smoothstep(0.0, 0.95, alto));
	ALBEDO = c * (0.85 + 0.3 * tom);
	ROUGHNESS = 0.9;
	BACKLIGHT = c * 0.35;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
"""

## Um tufo com folhas curvas. `folhas` e `abertura` mudam o capim em samambaia.
static func _tufo(folhas: int, altura: float, largura: float, abertura: float, semente: int) -> ArrayMesh:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in folhas:
		var a := TAU * i / folhas + sorteio.randf_range(-0.4, 0.4)
		var fora := Vector3(cos(a), 0, sin(a))
		var lado := Vector3(-sin(a), 0, cos(a))
		var h := altura * sorteio.randf_range(0.6, 1.1)
		var ab := abertura * sorteio.randf_range(0.5, 1.2)
		var pe := fora * sorteio.randf_range(0.05, 0.45)
		var k := v.size()
		for passo in 3:
			var t := passo / 3.0
			var centro := pe + fora * ab * t * t + Vector3(0, h * (t - 0.25 * t * t * ab), 0)
			var meia := largura * (1.0 - t * 0.55) * 0.5
			v.append(centro - lado * meia)
			v.append(centro + lado * meia)
			uv.append(Vector2(0, t))
			uv.append(Vector2(1, t))
		v.append(pe + fora * ab + Vector3(0, h * (1.0 - 0.25 * ab), 0))
		uv.append(Vector2(0.5, 1))
		for _j in 7:
			n.append(Vector3.UP)
		for q in [0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4, 4, 5, 6]:
			idx.append(k + q)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


static func _em_pe(pos: Vector3, cima: Vector3, giro: float, tam: Vector3) -> Transform3D:
	var lado := cima.cross(Vector3(0.31, 0.77, 0.55)).normalized().rotated(cima, giro)
	return Transform3D(Basis(lado * tam.x, cima * tam.y, lado.cross(cima) * tam.z), pos)


## Divide as plantas em blocos. Só os blocos perto da câmera são desenhados, e o PC trabalha pouco.
static func _em_blocos(pai: Node3D, forma: Mesh, material: Material, lista: Array, alcance: float, sombra: bool) -> void:
	var blocos := {}
	for t in lista:
		var chave := Vector3i((t.origin.normalized() * 4.0).floor())
		if not blocos.has(chave):
			blocos[chave] = []
		blocos[chave].append(t)
	for chave in blocos:
		var centro := Vector3.ZERO
		for t in blocos[chave]:
			centro += t.origin
		centro /= blocos[chave].size()
		var locais := []
		for t in blocos[chave]:
			locais.append(Transform3D(t.basis, t.origin - centro))
		var m := Kit.multidao(forma, material, locais)
		m.position = centro
		m.visibility_range_end = alcance
		if sombra:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		pai.add_child(m)


static func _tubo_curvo(st: SurfaceTool, pontos: Array, raios: Array, lados := 7) -> void:
	var aneis_v := []
	for i in pontos.size():
		var tan: Vector3 = (pontos[mini(i + 1, pontos.size() - 1)] - pontos[maxi(i - 1, 0)]).normalized()
		var lado := tan.cross(Vector3.BACK).normalized()
		var outro := lado.cross(tan)
		var anel := []
		for k in lados:
			var a := TAU * k / lados
			anel.append(pontos[i] + (lado * cos(a) + outro * sin(a)) * raios[i])
		aneis_v.append(anel)
	for i in pontos.size() - 1:
		for k in lados:
			var j := (k + 1) % lados
			for q in [aneis_v[i][k], aneis_v[i][j], aneis_v[i + 1][k], aneis_v[i][j], aneis_v[i + 1][j], aneis_v[i + 1][k]]:
				st.add_vertex(q)


static func _bola(st: SurfaceTool, pos: Vector3, tam: Vector3, detalhe := 14) -> void:
	var e := SphereMesh.new()
	e.radius = 1.0
	e.height = 2.0
	e.radial_segments = detalhe
	e.rings = int(detalhe / 2.0)
	st.append_from(e, 0, Transform3D(Basis().scaled(tam), pos))


const COPA := """
shader_type spatial;
uniform vec3 baixo : source_color;
uniform vec3 cima : source_color;
varying float h;
void vertex() { h = NORMAL.y * 0.5 + 0.5; }
void fragment() {
	// Copas coladas na câmera somem em pontinhos, para nunca tapar o personagem.
	float perto = smoothstep(9.0, 17.0, length(VERTEX));
	if (perto < fract(52.9829 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711, 0.00584))))) { discard; }
	ALBEDO = mix(baixo * 0.7, cima, smoothstep(0.25, 1.0, h));
	ROUGHNESS = 0.8;
	EMISSION = cima * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * 0.18;
}
"""

## Árvore alienígena: tronco curvo e copas achatadas em andares.
static func _arvore(p: Dictionary, semente: int) -> ArrayMesh:
	var s := RandomNumberGenerator.new()
	s.seed = semente
	var alto := s.randf_range(9.0, 14.0)
	var curva := s.randf_range(-2.2, 2.2)
	var pontos := []
	var raios := []
	for i in 8:
		var t := i / 7.0
		pontos.append(Vector3(curva * t * t, alto * t - 0.8, sin(t * 3.0) * 0.6))
		raios.append(lerpf(0.75, 0.2, sqrt(t)))
	var tronco := SurfaceTool.new()
	tronco.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo_curvo(tronco, pontos, raios)
	var copa := SurfaceTool.new()
	copa.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bola(copa, pontos[7], Vector3(4.2, 1.5, 4.2), 18)
	for i in 3:
		var base: Vector3 = pontos[4 + i]
		var a := s.randf_range(0, TAU)
		var ponta := base + Vector3(cos(a) * 3.2, 1.2, sin(a) * 3.2)
		_tubo_curvo(tronco, [base, base.lerp(ponta, 0.5) + Vector3(0, -0.2, 0), ponta], [0.22, 0.15, 0.1], 5)
		_bola(copa, ponta, Vector3(2.3, 0.85, 2.3) * s.randf_range(0.8, 1.15), 14)
	tronco.generate_normals()
	var m := tronco.commit()
	copa.commit(m)
	m.surface_set_material(0, Kit.solido(p["tronco"], 0.0, 0.85, 0.0))
	m.surface_set_material(1, _material(COPA, {"baixo": p["copa"], "cima": p["copa2"]}))
	return m


## Hastes finas com uma ponta que brilha.
static func _hastes(p: Dictionary) -> ArrayMesh:
	var s := RandomNumberGenerator.new()
	s.seed = 31
	var haste := SurfaceTool.new()
	haste.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ponta := SurfaceTool.new()
	ponta.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := TAU * i / 5.0
		var h := s.randf_range(1.8, 4.2)
		var fim := Vector3(cos(a) * h * 0.35, h, sin(a) * h * 0.35)
		_tubo_curvo(haste, [Vector3(0, -0.3, 0), Vector3(fim.x * 0.3, h * 0.55, fim.z * 0.3), fim], [0.13, 0.09, 0.06], 5)
		_bola(ponta, fim, Vector3(0.32, 0.42, 0.32), 10)
	haste.generate_normals()
	var m := haste.commit()
	ponta.commit(m)
	m.surface_set_material(0, Kit.solido((p["copa"] as Color).darkened(0.3), 0.0, 0.8, 0.0))
	m.surface_set_material(1, Kit.luz(p["brilho"], 1.25))
	return m


static func _cristal() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s := RandomNumberGenerator.new()
	s.seed = 9
	for i in 6:
		var c := CylinderMesh.new()
		c.top_radius = 0.0
		c.bottom_radius = 0.45
		c.height = s.randf_range(1.6, 4.0)
		c.radial_segments = 5
		c.rings = 1
		var b := Basis.from_euler(Vector3(s.randf_range(-0.55, 0.55), s.randf() * TAU, s.randf_range(-0.55, 0.55)))
		st.append_from(c, 0, Transform3D(b, b * Vector3(0, c.height * 0.4, 0)))
	st.deindex()
	st.set_smooth_group(-1)
	st.generate_normals()
	return st.commit()


## Espalha a vida do planeta. Perto dos portais e nas trilhas, o chão fica limpo.
static func vegetacao(pai: Node3D, relevo: Relevo, p: Dictionary, semente: int) -> void:
	var s := RandomNumberGenerator.new()
	s.seed = semente * 101
	var manchas := FastNoiseLite.new()
	manchas.seed = semente
	manchas.frequency = 0.03
	var capins := []
	for _i in 100000:
		var l := relevo.sortear(s)
		var cima: Vector3 = (l["pos"] as Vector3).normalized()
		if l["livre"] < 0.05 or cima.dot(l["normal"]) < 0.88:
			continue
		var densidade := manchas.get_noise_3dv(l["pos"]) + 0.55
		if s.randf() > densidade * 1.5:
			continue
		var tam := s.randf_range(0.75, 1.35) * lerpf(0.45, 1.0, minf(l["livre"] * 3.0, 1.0))
		capins.append(_em_pe(l["pos"], (cima + l["normal"]).normalized(), s.randf() * TAU, Vector3(1.35, tam, 1.35)))
	_em_blocos(pai, _tufo(16, 1.5, 0.1, 0.8, 1), _material(CAPIM, {"capim": p["capim"], "capim2": p["capim2"]}), capins, 80.0, false)

	var especies := [
		[_tufo(11, 2.6, 0.5, 2.0, 4), _material(CAPIM, {"capim": p["copa"], "capim2": p["copa2"], "vento": 0.5}), 850, 0.22, 0.8, 1.5, 130.0, 0.86],
		[_hastes(p), null, 300, 0.25, 0.7, 1.3, 150.0, 0.86],
		[pedra(1), Kit.solido(p["rocha"], 0.0, 0.95, 0.0), 260, 0.2, 0.5, 2.8, 260.0, 0.0],
		[pedra(2), Kit.solido((p["rocha"] as Color).lightened(0.12), 0.0, 0.95, 0.0), 200, 0.35, 0.4, 3.6, 260.0, 0.0],
		[_cristal(), Kit.solido(p["brilho"], 0.55, 0.15, 0.1), 60, 0.3, 0.8, 1.7, 200.0, 0.0],
		[_arvore(p, 1), null, 95, 0.55, 0.75, 1.35, 400.0, 0.9],
		[_arvore(p, 2), null, 95, 0.55, 0.7, 1.25, 400.0, 0.9],
		[_arvore(p, 5), null, 70, 0.55, 0.8, 1.5, 400.0, 0.9],
	]
	for e in especies:
		var lista := []
		var tentativas := 0
		while lista.size() < e[2] and tentativas < e[2] * 12:
			tentativas += 1
			var l := relevo.sortear(s)
			var cima: Vector3 = (l["pos"] as Vector3).normalized()
			if l["livre"] < e[3] or cima.dot(l["normal"]) < e[7]:
				continue
			var t := lerpf(e[4], e[5], pow(s.randf(), 2.0))
			lista.append(_em_pe(l["pos"] - cima * 0.15, cima, s.randf() * TAU, Vector3.ONE * t))
		_em_blocos(pai, e[0], e[1], lista, e[6], true)


# ---------------------------------------------------------------- nave

## Casco feito de seções ovais: cada item é [z, meia largura, meia altura, y].
static func _casco(secoes: Array, lados := 18) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var aneis_v := []
	for s in secoes:
		var anel := []
		for k in lados:
			var a := TAU * k / lados
			# Uma oval um pouco quadrada lembra painel de metal.
			var c := signf(cos(a)) * pow(absf(cos(a)), 0.75)
			var e := signf(sin(a)) * pow(absf(sin(a)), 0.75)
			anel.append(Vector3(c * s[1], s[3] + e * s[2], s[0]))
		aneis_v.append(anel)
	for i in secoes.size() - 1:
		for k in lados:
			var j := (k + 1) % lados
			for q in [aneis_v[i][k], aneis_v[i + 1][k], aneis_v[i][j], aneis_v[i][j], aneis_v[i + 1][k], aneis_v[i + 1][j]]:
				st.add_vertex(q)
	st.generate_normals()
	return st.commit()


## Asa: contorno visto de cima, com espessura que afina na ponta. `x` cresce para fora.
static func _asa(contorno: Array, lado: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var n := contorno.size()
	for face in [1.0, -1.0]:
		for i in range(1, n - 1):
			var tri := [contorno[0], contorno[i], contorno[i + 1]]
			if face * lado > 0.0:
				tri.reverse()
			for c in tri:
				st.add_vertex(Vector3(c.x * lado, c.y + c.w * face, c.z))
	for i in n:
		var a: Vector4 = contorno[i]
		var b: Vector4 = contorno[(i + 1) % n]
		var q := [Vector3(a.x * lado, a.y + a.w, a.z), Vector3(b.x * lado, b.y + b.w, b.z), Vector3(b.x * lado, b.y - b.w, b.z), Vector3(a.x * lado, a.y - a.w, a.z)]
		for k in ([0, 1, 2, 0, 2, 3] if lado > 0.0 else [0, 2, 1, 0, 3, 2]):
			st.add_vertex(q[k])
	st.generate_normals()
	return st.commit()


static func nave() -> Node3D:
	var n := Node3D.new()
	var claro := Kit.solido(Color("#eee6d8"), 0.0, 0.38, 0.15)
	var laranja := Kit.solido(Color("#e8642c"), 0.0, 0.4, 0.1)
	var escuro := Kit.solido(Color("#2b3345"), 0.0, 0.5, 0.5)
	for m in [claro, laranja, escuro]:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.add_child(Kit.malha(_casco([[-2.7, 0.55, 0.5, 0.1], [-2.2, 0.95, 0.72, 0.1], [-0.8, 1.05, 0.78, 0.08], [0.6, 0.85, 0.62, 0.02], [2.0, 0.55, 0.4, -0.08]]), claro))
	n.add_child(Kit.malha(_casco([[1.98, 0.56, 0.41, -0.08], [2.9, 0.33, 0.24, -0.14], [3.5, 0.04, 0.03, -0.18]]), laranja))
	n.add_child(Kit.malha(_casco([[-1.75, 1.09, 0.78, 0.09], [-1.35, 1.1, 0.79, 0.09]]), laranja))
	n.add_child(Kit.malha(_casco([[-2.4, 0.6, 0.26, -0.55], [0.4, 0.7, 0.3, -0.52], [1.7, 0.3, 0.15, -0.42]]), escuro))
	var cabine := Kit.esfera(0.56, Kit.solido(Color("#123a5c"), 0.25, 0.05, 0.7, Color("#3fb4ff")), Vector3(0, 0.52, 0.75), 24)
	cabine.scale = Vector3(1.0, 0.72, 1.75)
	n.add_child(cabine)
	for lado in [-1.0, 1.0]:
		# x para fora, y altura, z para a frente, w meia espessura.
		n.add_child(Kit.malha(_asa([Vector4(0.7, 0, 0.7, 0.13), Vector4(3.9, -0.5, -1.5, 0.05), Vector4(4.1, -0.5, -2.5, 0.05), Vector4(2.4, -0.25, -2.2, 0.08), Vector4(0.7, 0, -2.1, 0.13)], lado), claro))
		n.add_child(Kit.malha(_asa([Vector4(2.9, -0.34, -0.8, 0.09), Vector4(3.95, -0.5, -1.52, 0.075), Vector4(4.15, -0.5, -2.53, 0.075), Vector4(3.1, -0.36, -2.36, 0.09)], lado), laranja))
		var aleta := Kit.malha(_asa([Vector4(0, 0, 0.5, 0.07), Vector4(1.5, 0, -0.7, 0.03), Vector4(1.55, 0, -1.2, 0.03), Vector4(0, 0, -0.9, 0.07)], lado), laranja)
		aleta.position = Vector3(lado * 0.75, 0.55, -1.7)
		aleta.rotation.z = lado * 1.05
		n.add_child(aleta)
		var motor := Kit.malha(_casco([[-3.1, 0.36, 0.36, 0], [-2.5, 0.46, 0.46, 0], [-1.1, 0.4, 0.4, 0], [-0.5, 0.18, 0.2, 0]], 14), escuro)
		motor.position = Vector3(lado * 1.35, -0.12, 0)
		n.add_child(motor)
		var bocal := Kit.esfera(0.3, Kit.luz(Color("#8fe6ff"), 2.2), Vector3(lado * 1.35, -0.12, -3.05), 12)
		bocal.scale.z = 0.35
		n.add_child(bocal)
	var luz_motor := Kit.brilho(4.6, Color("#66ccff"), 0.8)
	luz_motor.position.z = -3.6
	luz_motor.name = "Motor"
	n.add_child(luz_motor)
	return n

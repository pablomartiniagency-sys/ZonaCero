extends RefCounted
## Hoja VFX de combate unificada en pixel-art NEAREST (Fase 9).
## vfx_combate.png (512x256 = 8x4 celdas de 64x64):
## - Fila 0: 6 fogonazos por clase (cols 0..5) + 2 chispas metálicas de Blindado (cols 6..7)
## - Fila 1: Explosión granada/obús 6f (cols 0..5) + Onda expansiva 2f (cols 6..7)
## - Fila 2: Llama persistente Napalm 4f (cols 0..3) + Ácido tóxico/charco 4f (cols 4..7)
## - Fila 3: Onda subida de nivel/evo 4f (cols 0..3) + Destello de sellado 4f (cols 4..7)

const VFX_TEX := preload("res://arte/vfx/vfx_combate.png")

# Un solo lote de siluetas de fondo. La perspectiva, la marcha y la respuesta
# a las cuatro salvas se animan en la GPU con el reloj de la partida.
const HORIZONTE := """
shader_type canvas_item;
render_mode unshaded;
uniform float reloj;
uniform float densidad;
uniform vec4 impactos;
varying vec4 tono;
void vertex() {
	float z = INSTANCE_CUSTOM.y;
	float k = INSTANCE_CUSTOM.z;
	float v = (0.62 + k*.7) * (19.0 + 83.0 * z);
	float x = mod(INSTANCE_CUSTOM.x * 1390.0 - reloj * v, 1390.0);
	float fase = reloj * (5.0 + 6.0*k) + 71.0*k;
	float y = 282.0 + z*112.0 + (10.0-z*6.0)*sin(x*.016 + z*6.0);
	float tam = (12.0 + 53.0*z*z) * (.86 + .32*k);
	int zona = clamp(int((x - 190.0)/274.0), 0, 3);
	vec2 centro = vec2(327.0 + 274.0*float(zona), 349.0);
	vec2 radial = vec2(x,y) - centro;
	float pulso = impactos[zona] * (1.0-smoothstep(12.0,126.0,length(radial)));
	float borde = smoothstep(25.0,230.0,x)*(1.0-smoothstep(1170.0,1350.0,x));
	float a = borde * smoothstep(INSTANCE_CUSTOM.w*.82, INSTANCE_CUSTOM.w*.82+.18, densidad);
	vec2 pie = vec2(x, y - abs(sin(fase*1.57))*z*2.7);
	pie += vec2(sign(radial.x)*23.0, -31.0) * pulso;
	UV = (VERTEX + vec2(.5) + vec2(mod(floor(fase),4.0),floor(INSTANCE_CUSTOM.w*1.35))) / vec2(4.,3.);
	VERTEX = (VERTEX - vec2(0.,.43)) * tam + pie - INSTANCE_CUSTOM.xy*vec2(1390.0,112.0) - vec2(0.,282.);
	tono = vec4(z, pulso, k, a * (1.0 - pulso*.65));
}
void fragment() {
	vec4 tex = texture(TEXTURE,UV);
	vec3 bruma = mix(vec3(.50,.25,.24),vec3(.035,.044,.086),tono.x);
	vec3 luz = vec3(.98,.48,.19) * (.35 + .65*tono.z);
	vec3 col = bruma + tex.rgb * (.05+.45*tono.x*tono.x) + luz * (tex.r*.16 + tono.y);
	COLOR = vec4(col, smoothstep(.18,.62,tex.a) * tono.a);
}
"""

static func crear_horizonte(textura: Texture2D, cantidad: int) -> MultiMeshInstance2D:
	var nodo := MultiMeshInstance2D.new()
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = HORIZONTE
	nodo.material = material
	nodo.texture = textura
	nodo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_2D
	lote.use_custom_data = true
	var plano := QuadMesh.new()
	plano.size = Vector2.ONE
	lote.mesh = plano
	lote.instance_count = cantidad
	var azar := RandomNumberGenerator.new()
	azar.seed = 5729
	# Muchas más siluetas pequeñas en la lejanía. Dibujar de atrás hacia
	# delante para que el horizonte nunca se superponga a los corredores.
	for i in lote.instance_count:
		var x := azar.randf()
		var z := pow(float(i) / cantidad, 3.4)
		lote.set_instance_transform_2d(i, Transform2D(0., Vector2(x*1390., 282. + z*112.)))
		lote.set_instance_custom_data(i, Color(x, z, azar.randf(), azar.randf()))
	nodo.multimesh = lote
	return nodo

static func _celda(col: int, fila: int) -> Rect2:
	return Rect2(float(clampi(col, 0, 7)) * 64.0, float(clampi(fila, 0, 3)) * 64.0, 64.0, 64.0)

static func fogonazo(canvas: CanvasItem, boca: Vector2, clase_idx: int, tam: float = 48.0, tint: Color = Color.WHITE) -> void:
	var dst := Rect2(boca.x - tam * 0.14, boca.y - tam * 0.5, tam, tam)
	canvas.draw_texture_rect_region(VFX_TEX, dst, _celda(clampi(clase_idx, 0, 5), 0), tint)

static func chispa_escudo(canvas: CanvasItem, pos: Vector2, u: float, tam: float = 44.0) -> void:
	var f := 0 if u < 0.45 else 1
	var a := clampf(1.0 - u, 0.0, 1.0)
	var s := tam * (0.75 + 0.45 * u)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(pos - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(6 + f, 0), Color(1.0, 1.0, 1.0, a))

static func explosion(canvas: CanvasItem, centro: Vector2, u: float, tam: float = 160.0, con_onda: bool = true) -> void:
	var uf := clampf(u, 0.0, 0.999)
	var f := clampi(int(floor(uf * 6.0)), 0, 5)
	var s := tam * (0.55 + 0.65 * sqrt(uf))
	var a := 1.0 - smoothstep(0.70, 1.0, uf)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(f, 1), Color(1.0, 1.0, 1.0, a))
	if con_onda and uf < 0.55:
		var sw_f := 0 if uf < 0.25 else 1
		var sw_s := tam * (0.60 + 0.85 * (uf / 0.55))
		canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(sw_s * 0.5, sw_s * 0.5), Vector2(sw_s, sw_s)), _celda(6 + sw_f, 1), Color(1.0, 1.0, 1.0, (1.0 - uf / 0.55) * 0.82))

static func llama_napalm(canvas: CanvasItem, pie: Vector2, t_anim: float, tam: float = 42.0, tint: Color = Color.WHITE) -> void:
	var f := int(floor(t_anim * 10.0)) % 4
	var dst := Rect2(pie.x - tam * 0.5, pie.y - tam * 0.92, tam, tam)
	canvas.draw_texture_rect_region(VFX_TEX, dst, _celda(f, 2), tint)

static func acido(canvas: CanvasItem, pos: Vector2, t_anim: float, tam: float = 44.0, es_charco: bool = false, tint: Color = Color.WHITE) -> void:
	var f := (2 + (int(floor(t_anim * 6.0)) % 2)) if es_charco else (int(floor(t_anim * 8.0)) % 2)
	var dst := Rect2(pos.x - tam * 0.5, pos.y - tam * (0.72 if es_charco else 0.5), tam, tam)
	canvas.draw_texture_rect_region(VFX_TEX, dst, _celda(4 + f, 2), tint)

static func subida_nivel(canvas: CanvasItem, centro: Vector2, u: float, tam: float = 96.0) -> void:
	var uf := clampf(u, 0.0, 0.999)
	var f := clampi(int(floor(uf * 4.0)), 0, 3)
	var s := tam * (0.72 + 0.45 * uf)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(f, 3), Color(1.0, 1.0, 1.0, 1.0 - uf * 0.4))

static func sello_destello(canvas: CanvasItem, centro: Vector2, u: float, tam: float = 110.0) -> void:
	var uf := clampf(u, 0.0, 0.999)
	var f := clampi(int(floor(uf * 4.0)), 0, 3)
	var s := tam * (0.65 + 0.65 * uf)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(4 + f, 3), Color(1.0, 1.0, 1.0, 1.0 - uf * 0.45))

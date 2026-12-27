extends RefCounted
## Renderizador unificado de los 4 Jefes Regionales (Fase 7).
## Combina la marcha 4f de jefes.png (4x4) con sus 4 hojas de acción dedicadas 4x1
## (Telegrafía, Ataque, Cambio de Fase / Furia, Derrota), VFX característicos por jefe
## y sus 4 retratos 64x64 (retratos_jefes.png).

const Art := preload("res://datos/manifiesto_arte.gd")
const JEFES_WALK := preload("res://arte/jefes.png")
const ACC_LENADOR := preload("res://arte/jefes/lenador_acciones.png")
const ACC_INCENDIARIO := preload("res://arte/jefes/incendiario_acciones.png")
const ACC_ALCAIDE := preload("res://arte/jefes/alcaide_acciones.png")
const ACC_REINA := preload("res://arte/jefes/reina_acciones.png")
const RETRATOS := preload("res://arte/jefes/retratos_jefes.png")
const MINI_ESCUDERO := preload("res://arte/jefes/escudero_acciones.png")
const MINI_CARNICERO := preload("res://arte/jefes/carnicero_acciones.png")
const MINI_ACECHADOR := preload("res://arte/jefes/acechador_acciones.png")
const MINI_CIRUJANO := preload("res://arte/jefes/cirujano_acciones.png")
const MINI_COLOSO := preload("res://arte/jefes/coloso_acciones.png")
const MINI_MATRIARCA := preload("res://arte/jefes/matriarca_acciones.png")
const RETRATOS_MINI := preload("res://arte/jefes/retratos_minijefes.png")

const MARCHA := 0
const TELEGRAFIA := 1
const ATAQUE := 2
const FASE := 3
const DERROTA := 4

const NOMBRES := ["El Leñador", "El Incendiario", "El Alcaide", "La Reina"]
const REGIONES := ["Aldeas · Z03", "Pueblos · Z06", "Ciudades · Z09", "Metrópolis · Z12"]
const COLORES := [
	Color("ff5c3a"),
	Color("ff8c26"),
	Color("47b8ff"),
	Color("ff44b8"),
]

const MINI_NOMBRES := ["El Escudero", "El Carnicero", "El Acechador", "El Cirujano", "El Coloso", "La Matriarca"]
const MINI_REGIONES := ["Pueblos · Z04", "Pueblos · Z05", "Ciudades · Z07", "Ciudades · Z08", "Metrópolis · Z10", "Metrópolis · Z11"]
const MINI_COLORES := [
	Color("69b6ff"),
	Color("f05454"),
	Color("4de1c1"),
	Color("79ff9e"),
	Color("c786ff"),
	Color("ff5cc8"),
]

static func indice_regional(zona: int) -> int:
	match zona:
		2: return 0
		5: return 1
		8: return 2
		11: return 3
	return -1

static func indice_minijefe(zona: int) -> int:
	match zona:
		3: return 0
		4: return 1
		6: return 2
		7: return 3
		9: return 4
		10: return 5
	return -1

static func color_jefe_zona(zona: int) -> Color:
	var r := indice_regional(zona)
	if r >= 0: return COLORES[r]
	var m := indice_minijefe(zona)
	if m >= 0: return MINI_COLORES[m]
	return Color("ff7966")

static func tex_minijefe(mini_idx: int) -> Texture2D:
	match clampi(mini_idx, 0, 5):
		0: return MINI_ESCUDERO
		1: return MINI_CARNICERO
		2: return MINI_ACECHADOR
		3: return MINI_CIRUJANO
		4: return MINI_COLOSO
		_: return MINI_MATRIARCA

static func dibujar_retrato_minijefe(canvas: CanvasItem, rect: Rect2, mini_idx: int, tint: Color = Color.WHITE) -> void:
	if mini_idx < 0 or mini_idx > 5:
		return
	canvas.draw_texture_rect_region(RETRATOS_MINI, rect, Art.rect_retrato_minijefe(mini_idx), tint)

static func dibujar_retrato_zona(canvas: CanvasItem, rect: Rect2, zona: int, tint: Color = Color.WHITE) -> bool:
	var r := indice_regional(zona)
	if r >= 0:
		dibujar_retrato(canvas, rect, r, tint)
		return true
	var m := indice_minijefe(zona)
	if m >= 0:
		dibujar_retrato_minijefe(canvas, rect, m, tint)
		return true
	return false

static var _glow_tex: ImageTexture = null

static func _glow() -> ImageTexture:
	if _glow_tex == null:
		var s := 128
		var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
		var c := float(s - 1) * 0.5
		for y in s:
			for x in s:
				var dx := (float(x) - c) / c
				var dy := (float(y) - c) / c
				var r := sqrt(dx * dx + dy * dy)
				var a := pow(clampf(1.0 - r, 0.0, 1.0), 2.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex

## Dibuja cualquiera de los 6 Minijefes (Z04–Z11) desde su hoja 4x1 (0=Marcha, 1=Telegrafía, 2=Ataque, 3=Derrota).
static func dibujar_minijefe(canvas: CanvasItem, mini_idx: int, pie: Vector2, alto: float, giro: float,
		modo: int, t_anim: float, tinta: Color, reducido: bool = false) -> void:
	var m := clampi(mini_idx, 0, 5)
	var col_m: Color = MINI_COLORES[m]
	var col_idx := 3 if modo == DERROTA else (2 if modo == ATAQUE else (1 if modo in [TELEGRAFIA, FASE] else 0))
	var g := _glow()
	canvas.draw_texture_rect(g, Rect2(pie.x - alto * 0.42, pie.y - alto * 0.09, alto * 0.84, alto * 0.18), false, Color(0.03, 0.03, 0.06, 0.45 * tinta.a))
	if modo != DERROTA and not reducido:
		var pulso := 0.5 + 0.5 * sin(t_anim * 6.0)
		var base_a := 0.24 if modo in [TELEGRAFIA, ATAQUE] else 0.14
		var rg := alto * (0.52 + 0.07 * pulso)
		canvas.draw_texture_rect(g, Rect2(pie.x - rg, pie.y - alto * 0.50 - rg, rg * 2.0, rg * 2.0), false, Color(col_m.r, col_m.g, col_m.b, base_a * tinta.a))
	var bob := (sin(t_anim * 8.0) * 4.5) if modo == MARCHA else 0.0
	var h_draw := alto * 1.22
	var w_draw := h_draw
	var tex_m := tex_minijefe(m)
	canvas.draw_set_transform(pie + Vector2(0.0, bob), giro, Vector2.ONE)
	var dst := Rect2(-w_draw * 0.5, -h_draw * 0.953, w_draw, h_draw)
	canvas.draw_texture_rect_region(tex_m, dst, Art.rect_celda(tex_m, col_idx, 0, 4, 1), tinta)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if not reducido and modo == ATAQUE:
		canvas.draw_set_transform(pie + Vector2(-alto * 0.24, -2.0), 0.0, Vector2(1.0, 0.20))
		canvas.draw_arc(Vector2.ZERO, alto * 0.40, 0.0, TAU, 24, Color(col_m.r, col_m.g, col_m.b, 0.72 * tinta.a), 4.0)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

static func tex_acciones(reg_idx: int) -> Texture2D:
	match clampi(reg_idx, 0, 3):
		0: return ACC_LENADOR
		1: return ACC_INCENDIARIO
		2: return ACC_ALCAIDE
		_: return ACC_REINA

static func dibujar_retrato(canvas: CanvasItem, rect: Rect2, reg_idx: int, tint: Color = Color.WHITE) -> void:
	if reg_idx < 0 or reg_idx > 3:
		return
	canvas.draw_texture_rect_region(RETRATOS, rect, Art.rect_retrato_jefe(reg_idx), tint)

## Dibuja un Jefe Regional completo con pies exactos en `pie` y altura visual `alto`.
## `modo`: MARCHA (0), TELEGRAFIA (1), ATAQUE (2), FASE (3), DERROTA (4)
## `etapa`: fase de combate 0 (100-66%), 1 (66-33%), 2 (<33% Furia)
static func dibujar(canvas: CanvasItem, reg_idx: int, pie: Vector2, alto: float, giro: float,
		modo: int, frame_marcha: int, etapa: int, t_anim: float, tinta: Color, reducido: bool = false) -> void:
	var r := clampi(reg_idx, 0, 3)
	var col_j: Color = COLORES[r]

	# 1. Sombra de contacto + aura radial suave trasera de fase y furia
	var g := _glow()
	canvas.draw_texture_rect(g, Rect2(pie.x - alto * 0.44, pie.y - alto * 0.09, alto * 0.88, alto * 0.18), false, Color(0.03, 0.03, 0.06, 0.48 * tinta.a))
	if modo != DERROTA and not reducido:
		var pulso := 0.5 + 0.5 * sin(t_anim * 6.5)
		var base_a := 0.16 if etapa == 0 else (0.24 if etapa == 1 else 0.34)
		if modo == FASE or modo == TELEGRAFIA:
			base_a += 0.10
		var centro := pie + Vector2(0.0, -alto * 0.52)
		var rg := alto * (0.58 + 0.08 * pulso)
		canvas.draw_texture_rect(g, Rect2(centro.x - rg, centro.y - rg, rg * 2.0, rg * 2.0), false, Color(col_j.r, col_j.g, col_j.b, base_a * tinta.a))
		if etapa >= 2 or modo == FASE:
			canvas.draw_arc(centro, alto * (0.48 + 0.08 * pulso), 0.0, TAU, 28, Color(col_j.r, col_j.g, col_j.b, 0.42 * tinta.a), 2.5)

	# 2. Sprite principal (marcha 4f de jefes.png o acción 4x1)
	var h_draw := alto * (1.16 if modo == MARCHA else 1.24)
	var w_draw := h_draw
	var tint_final := tinta
	if etapa >= 2 and modo != DERROTA:
		tint_final = tint_final.lerp(Color(minf(1.0, col_j.r + 0.25), minf(1.0, col_j.g + 0.15), minf(1.0, col_j.b + 0.15), tinta.a), 0.18)

	# Ancla de pies: en jefes.png la planta está en ~96% y en *_acciones.png en 244/256 (~95.3%)
	var pies_frac := 0.96 if modo == MARCHA else 0.953
	canvas.draw_set_transform(pie, giro, Vector2.ONE)
	var dst := Rect2(-w_draw * 0.5, -h_draw * pies_frac, w_draw, h_draw)
	if modo == MARCHA:
		var src := Art.rect_celda(JEFES_WALK, frame_marcha % 4, r, 4, 4)
		canvas.draw_texture_rect_region(JEFES_WALK, dst, src, tint_final)
	else:
		var acc_t := tex_acciones(r)
		var col_acc := clampi(modo - 1, 0, 3)
		var src := Art.rect_celda(acc_t, col_acc, 0, 4, 1)
		canvas.draw_texture_rect_region(acc_t, dst, src, tint_final)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

	# 3. VFX delanteros característicos por jefe (sin saturar la silueta)
	if reducido or modo == DERROTA:
		return
	var alpha := tinta.a
	if r == 0:
		# El Leñador: brasas en Fase 3 y arco de hacha al golpear
		if etapa >= 2 or modo == FASE:
			for i in 18:
				var v := fposmod(t_anim * 0.9 + float(i) * 0.173, 1.0)
				var br := pie + Vector2(sin(float(i) * 43.0) * alto * 0.44, -v * alto * 1.08)
				canvas.draw_rect(Rect2(br, Vector2(5.0, 10.0)), Color(1.0, 0.38, 0.16, (1.0 - v) * alpha))
		if modo == ATAQUE:
			for j in 3:
				canvas.draw_arc(pie + Vector2(-alto * 0.24, -alto * 0.44), alto * (0.48 + float(j) * 0.03), PI * 0.72, PI * 1.48, 22, Color(1.0, 0.78 if j else 0.95, 0.45 if j else 0.85, 0.72 * alpha), 5.0 - float(j))
	elif r == 1:
		# El Incendiario: chorro de fuego extendido en Ataque y halo de brasas en Fase 3
		if modo == ATAQUE:
			for k in 5:
				var frac := float(k) / 4.0
				var p_f := pie + Vector2(-alto * (0.46 + frac * 0.42), -alto * (0.46 + sin(t_anim * 18.0 + float(k)) * 0.04))
				var rad_f := alto * (0.09 + frac * 0.08)
				canvas.draw_circle(p_f, rad_f, Color(1.0, 0.36 + 0.12 * (1.0 - frac), 0.06, (0.68 - frac * 0.28) * alpha))
				canvas.draw_circle(p_f, rad_f * 0.52, Color(1.0, 0.90, 0.38, (0.80 - frac * 0.35) * alpha))
		elif etapa >= 1 or modo == FASE:
			for i in 14:
				var v := fposmod(t_anim * 1.2 + float(i) * 0.21, 1.0)
				var fl := pie + Vector2(cos(float(i) * 29.0) * alto * 0.36, -alto * 0.15 - v * alto * 0.95)
				canvas.draw_rect(Rect2(fl, Vector2(6.0, 9.0)), Color(1.0, 0.62, 0.14, (1.0 - v) * 0.85 * alpha))
	elif r == 2:
		# El Alcaide: chispas voltaicas compactas alrededor de guanteletes y anillo de impacto en el suelo
		if modo in [TELEGRAFIA, ATAQUE, FASE] or etapa >= 2:
			var n_ch := 8 if modo in [ATAQUE, FASE] else 4
			for k in n_ch:
				var ang := float(k) * (TAU / float(n_ch)) + t_anim * 5.2
				var rad_c := alto * (0.34 + 0.06 * sin(t_anim * 11.0 + float(k)))
				var p0 := pie + Vector2(cos(ang) * rad_c, -alto * 0.54 + sin(ang) * rad_c * 0.75)
				canvas.draw_rect(Rect2(p0 - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(0.55, 0.94, 1.0, 0.85 * alpha))
				canvas.draw_rect(Rect2(p0 - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color(1.0, 1.0, 1.0, 0.95 * alpha))
		if modo == ATAQUE:
			canvas.draw_set_transform(pie + Vector2(-alto * 0.24, -2.0), 0.0, Vector2(1.0, 0.20))
			canvas.draw_arc(Vector2.ZERO, alto * 0.44, 0.0, TAU, 28, Color(0.48, 0.92, 1.0, 0.78 * alpha), 4.5)
			canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		# La Reina: esquirlas cristalinas orbitando en Fase 2/3 y ráfaga de lanzas en Ataque
		var n_es := 6 if (etapa >= 1 or modo in [TELEGRAFIA, FASE]) else 3
		for k in n_es:
			var ang := float(k) * (TAU / float(n_es)) + t_anim * (2.6 if etapa < 2 else 4.2)
			var cen := pie + Vector2(0.0, -alto * 0.58)
			var cr := cen + Vector2(cos(ang) * alto * 0.46, sin(ang) * alto * 0.32)
			var pts := PackedVector2Array([cr + Vector2(-8, 0), cr + Vector2(0, -4), cr + Vector2(10, 0), cr + Vector2(0, 4)])
			canvas.draw_colored_polygon(pts, Color(1.0, 0.35, 0.82, 0.82 * alpha))
		if modo == ATAQUE:
			for s_i in 3:
				var sy := pie.y - alto * (0.44 + float(s_i) * 0.14)
				var sx := pie.x - alto * (0.42 + float(s_i) * 0.12)
				var lance := PackedVector2Array([Vector2(sx - 28, sy), Vector2(sx + 8, sy - 6), Vector2(sx + 18, sy), Vector2(sx + 8, sy + 6)])
				canvas.draw_colored_polygon(lance, Color(1.0, 0.45, 0.92, 0.92 * alpha))
				canvas.draw_polyline(lance, Color(1.0, 0.92, 0.98, 0.90 * alpha), 1.5)

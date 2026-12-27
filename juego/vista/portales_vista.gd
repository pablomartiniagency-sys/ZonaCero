extends RefCounted
## Renderizador unificado de los 12 Portales/Focos, laterales regionales y atmósfera por subzona (Fase 8).
## Usa portales_12.png (4x3 celdas Z01..Z12) y laterales.png (4 filas regionales).

const Art := preload("res://datos/manifiesto_arte.gd")
const PORTALES_12 := preload("res://arte/escenarios/portales_12.png")
const LATERALES := preload("res://arte/escenarios/laterales.png")

static var _glow_tex: ImageTexture = null

static func glow_tex() -> ImageTexture:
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

static func dibujar_sombra_contacto(canvas: CanvasItem, centro: Vector2, ancho: float, alto: float, alpha: float = 0.42) -> void:
	canvas.draw_texture_rect(glow_tex(), Rect2(centro.x - ancho * 0.5, centro.y - alto * 0.5, ancho, alto), false, Color(0.03, 0.03, 0.06, alpha))

const NOMBRES_FOCOS := [
	"Z01 · Aserradero", "Z02 · Granero", "Z03 · Mina",
	"Z04 · Puerta de la Villa", "Z05 · Mercado", "Z06 · Almacén del Muelle",
	"Z07 · Paso del Puente", "Z08 · Urgencias", "Z09 · Aparcamiento",
	"Z10 · Metro", "Z11 · Estación Central", "Z12 · Búnker",
]

## Perfil atmosférico único por cada una de las 12 zonas (diferencia las 3 subzonas de cada región).
const PERFIL_ZONA := [
	# Aldeas (Z01-Z03)
	{"tinte": Color("f6e4d8"), "foco": Color("ff7a33"), "clima": "brasas", "luz_sup": Color("ff9f4d18")},
	{"tinte": Color("f8e9cf"), "foco": Color("ff9e38"), "clima": "polvo", "luz_sup": Color("ffc5631c")},
	{"tinte": Color("e5d5d8"), "foco": Color("ff4b2b"), "clima": "brasas", "luz_sup": Color("ff5c3a22")},
	# Pueblos (Z04-Z06)
	{"tinte": Color("e2d8d0"), "foco": Color("ff923c"), "clima": "niebla", "luz_sup": Color("9cb7cf1c")},
	{"tinte": Color("f4d8be"), "foco": Color("ff7a2e"), "clima": "ceniza", "luz_sup": Color("ffaa4f20")},
	{"tinte": Color("e6c8c0"), "foco": Color("ff5522"), "clima": "tormenta_fuego", "luz_sup": Color("ff652c28")},
	# Ciudades (Z07-Z09)
	{"tinte": Color("cadcf0"), "foco": Color("58c8ff"), "clima": "lluvia", "luz_sup": Color("67b5e81e")},
	{"tinte": Color("c4e8dc"), "foco": Color("52ffaa"), "clima": "lluvia_verde", "luz_sup": Color("54f0aa22")},
	{"tinte": Color("bfd0e8"), "foco": Color("3aa6ff"), "clima": "tormenta_elec", "luz_sup": Color("54a8ff28")},
	# Metrópolis (Z10-Z12)
	{"tinte": Color("d5d0e8"), "foco": Color("79ffd0"), "clima": "ceniza_violeta", "luz_sup": Color("68f0be20")},
	{"tinte": Color("e4cfe0"), "foco": Color("ff7ae0"), "clima": "ceniza_violeta", "luz_sup": Color("d96cff24")},
	{"tinte": Color("f0c6d2"), "foco": Color("ff3b9a"), "clima": "carmesi", "luz_sup": Color("ff3d822c")},
]

static func perfil(zona: int) -> Dictionary:
	return PERFIL_ZONA[clampi(zona, 0, 11)]

static func _dibujar_persiana(canvas: CanvasItem, boca: Rect2, sellado: float, tinte: Color) -> void:
	if sellado <= 0.01:
		return
	var h_sh := boca.size.y * clampf(sellado, 0.0, 1.0)
	var r_sh := Rect2(boca.position.x, boca.position.y, boca.size.x, h_sh)
	canvas.draw_rect(r_sh, Color("2e3d4c", tinte.a))
	var n_lamas := maxi(2, int(h_sh / 9.0))
	var lh := h_sh / float(n_lamas)
	for li in n_lamas:
		var ly := r_sh.position.y + float(li) * lh
		canvas.draw_rect(Rect2(r_sh.position.x + 2.0, ly, r_sh.size.x - 4.0, maxf(1.0, lh - 2.0)), Color("4a5d6e", tinte.a))
		canvas.draw_rect(Rect2(r_sh.position.x + 2.0, ly, r_sh.size.x - 4.0, 1.5), Color("8aa1b0", tinte.a))
	if h_sh > 12.0:
		var by := r_sh.end.y - 7.0
		canvas.draw_rect(Rect2(r_sh.position.x, by, r_sh.size.x, 7.0), Color("221e28", tinte.a))
		var fx := r_sh.position.x + 2.0
		while fx < r_sh.end.x - 6.0:
			canvas.draw_rect(Rect2(fx, by + 1.0, 7.0, 5.0), Color("e5a33a", tinte.a))
			fx += 14.0
	if sellado >= 0.94:
		var cen := boca.get_center()
		var sz := minf(24.0, minf(boca.size.x * 0.34, boca.size.y * 0.68))
		var hs := sz * 0.5
		canvas.draw_rect(Rect2(cen.x - hs - 2.0, cen.y - hs - 2.0, sz + 4.0, sz + 4.0), Color("111b28", tinte.a))
		canvas.draw_rect(Rect2(cen.x - hs, cen.y - hs, sz, sz), Color("79ffbb", tinte.a), false, 2.0)
		canvas.draw_rect(Rect2(cen.x - hs * 0.48, cen.y - hs * 0.12, sz * 0.48, sz * 0.38), Color("79ffbb", tinte.a))
		canvas.draw_arc(cen + Vector2(0.0, -hs * 0.16), hs * 0.38, PI, TAU, 10, Color("79ffbb", tinte.a), 2.0)

## Dibuja cualquiera de los 12 Portales/Focos dentro de `rect`, con boca oscura,
## resplandor de amenaza y persiana metálica animada (`sellado` entre 0.0 abierto y 1.0 sellado).
static func dibujar_portal(canvas: CanvasItem, zona: int, rect: Rect2, sellado: float = 0.0,
		amenaza: float = 0.5, t_anim: float = 0.0, tinte: Color = Color.WHITE) -> void:
	var z := clampi(zona, 0, 11)
	var col_f: Color = PERFIL_ZONA[z].foco
	var es_bajo := z in [0, 2, 7] # Z01 Aserradero, Z03 Mina, Z08 Urgencias (boca más baja y ancha)
	var boca := Rect2(
		rect.position.x + rect.size.x * (0.26 if z != 7 else 0.21),
		rect.position.y + rect.size.y * (0.64 if z != 7 else 0.69),
		rect.size.x * (0.48 if z != 7 else 0.58),
		rect.size.y * (0.33 if z != 7 else 0.28)
	) if es_bajo else Rect2(
		rect.position.x + rect.size.x * 0.24,
		rect.position.y + rect.size.y * 0.38,
		rect.size.x * 0.52,
		rect.size.y * 0.60
	)
	var apertura := clampf(1.0 - sellado, 0.0, 1.0)
	# Sombra elíptica suave de contacto para asentar el portal en el suelo.
	dibujar_sombra_contacto(canvas, Vector2(rect.get_center().x, rect.end.y - rect.size.y * 0.03), rect.size.x * 0.96, rect.size.y * 0.16, 0.48 * tinte.a)
	if not es_bajo:
		# Portales con boca transparente: caverna + amenaza + persiana detrás del arco
		canvas.draw_rect(boca, Color("0d0c16", tinte.a))
		if apertura > 0.02:
			var pulso := 0.78 + 0.22 * sin(t_anim * 4.2)
			var g := glow_tex()
			var r_g := boca.size.x * 0.95
			var c_boca := boca.get_center()
			canvas.draw_texture_rect(g, Rect2(c_boca.x - r_g * 0.5, c_boca.y - boca.size.y * 0.55, r_g, boca.size.y * 1.1), false,
				Color(col_f.r, col_f.g, col_f.b, (0.20 + 0.34 * amenaza) * pulso * apertura * tinte.a))
		_dibujar_persiana(canvas, boca, sellado, tinte)
		canvas.draw_texture_rect_region(PORTALES_12, rect, Art.rect_portal_12(PORTALES_12, z), tinte)
	else:
		# Accesos bajos con boca opaca en el sprite: dibujar fachada primero y resplandor/persiana dentro de la boca exacta
		canvas.draw_texture_rect_region(PORTALES_12, rect, Art.rect_portal_12(PORTALES_12, z), tinte)
		if apertura > 0.02:
			var pulso := 0.78 + 0.22 * sin(t_anim * 4.2)
			var g := glow_tex()
			var c_boca := boca.get_center()
			canvas.draw_texture_rect(g, Rect2(boca.position.x, boca.position.y, boca.size.x, boca.size.y), false,
				Color(col_f.r, col_f.g, col_f.b, (0.18 + 0.30 * amenaza) * pulso * apertura * tinte.a))
		_dibujar_persiana(canvas, boca, sellado, tinte)

## Dibuja los edificios laterales regionales de laterales.png pegados al margen exterior real.
static func dibujar_laterales(canvas: CanvasItem, zona: int, tinte: Color = Color.WHITE, suelo: float = 540.) -> void:
	var reg := clampi(zona / 3, 0, 3)
	var tw := float(LATERALES.get_width())
	var fh := float(LATERALES.get_height()) / 4.0
	var sub := zona % 3
	# Borde exterior real (sin efecto fantasma semitransparente encima de edificios centrales)
	var src_izq := Rect2(0.0, float(reg) * fh, tw * 0.26, fh)
	var src_der := Rect2(tw * 0.74, float(reg) * fh, tw * 0.26, fh)
	var op_lat := 0.96
	var c_lat := Color(tinte.r, tinte.g, tinte.b, tinte.a * op_lat)
	var h_lat := minf(312. if reg < 2 else 356., suelo * .62)
	var y_lat := suelo - h_lat
	dibujar_sombra_contacto(canvas, Vector2(-36.0, suelo + 4.0), 290.0, 44.0, 0.42 * tinte.a)
	canvas.draw_texture_rect_region(LATERALES, Rect2(-164.0, y_lat, 248.0, h_lat), src_izq, c_lat)
	if sub >= 1:
		dibujar_sombra_contacto(canvas, Vector2(1660.0, suelo - 12.0), 290.0, 44.0, 0.42 * tinte.a)
		canvas.draw_texture_rect_region(LATERALES, Rect2(1542.0, y_lat - 18.0, 248.0, h_lat), src_der, c_lat)

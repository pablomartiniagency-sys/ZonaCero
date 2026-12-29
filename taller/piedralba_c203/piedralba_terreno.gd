extends RefCounted
## Piedralba (Zona 2) · Propuesta de terreno en campo abierto.
## Misma escala y contrato que pruebas/c20_pinar_terreno.gd:
##   1 px = 3 unidades de mundo · lienzo 640×360 -> 1920×1080 en ORIGEN (0, 170).
##   Izquierda reservada para fortificación: x < 515 (px < 172).
##   Centro libre para el combate: x: 520..1920, y: 410..1030 (px y: 80..286).
##   Identidad propia: sillares calizos, ruinas con hiedra, muralla almenada,
##   medallón de plaza a ras de suelo y Puerta de la Villa en el margen noreste.

const PORTALES := preload("res://arte/escenarios/portales_12.png")
const LATERALES := preload("res://arte/escenarios/laterales.png")
const TORRE := preload("res://arte/biblioteca/estructuras/torre.png")
const CAMION := preload("res://arte/biblioteca/estructuras/camion.png")
const FAROL := preload("res://arte/biblioteca/pinar/farol.png")
const CAJA := preload("res://arte/biblioteca/pinar/caja.png")
const ALAMBRADA := preload("res://arte/biblioteca/pinar/alambrada.png")
const PELIGRO := preload("res://arte/biblioteca/pinar/peligro.png")
const BARRIL := preload("res://arte/biblioteca/pinar/barril.png")
const NEUMATICOS := preload("res://arte/biblioteca/pinar/neumaticos.png")
const SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")

const W := 640
const H := 360
const ORIGEN := Vector2(0, 170)

# Recortes exactos medidos sobre portales_12.png (1536×864) y laterales.png (1024×682)
const REC_PUERTA_VILLA := Rect2(1158, 43, 372, 241)
const REC_RUINA_HIEDRA := Rect2(714, 178, 310, 158)

# Paleta sobria de piedra caliza y pizarra (bajo contraste para leer enemigos y balas)
const CALIZA := [Color("4b5058"), Color("54585f"), Color("5d6065"), Color("656668"), Color("6d6c6a")]
const CALZADA := [Color("444952"), Color("4c5058"), Color("55585f"), Color("5e5f64"), Color("666667")]
const MURO := [Color("272d38"), Color("383f49"), Color("50545a"), Color("6e6d68"), Color("8b8374")]
const MUSGO := [Color("2a3a35"), Color("354739"), Color("43553e"), Color("566644")]
const CIPRES := [
	[Color("1a2a33"), Color("23373d"), Color("304847"), Color("455e50")],
	[Color("121f29"), Color("182c32"), Color("253f3a"), Color("3a5343")],
]

var _azar := RandomNumberGenerator.new()
var _fondo: ImageTexture
var _halo: GradientTexture2D

func _asegurar_recursos() -> void:
	if _fondo == null:
		_azar.seed = 44209
		var img := Image.create_empty(W, H, false, Image.FORMAT_RGB8)
		_cielo_horizonte(img)
		_terraza_izquierda(img)
		_plaza_empedrada(img)
		_medallon_plaza(img)
		_muralla_norte(img)
		_pretil_sur(img)
		_vegetacion_margenes(img)
		_fondo = ImageTexture.create_from_image(img)
	if _halo == null:
		_halo = GradientTexture2D.new()
		_halo.width = 96
		_halo.height = 96
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.30, 0.65, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.44), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.0)])
		_halo.gradient = g

func dibujar(n: Node2D) -> void:
	_asegurar_recursos()
	n.draw_texture_rect(_fondo, Rect2(ORIGEN, Vector2(W, H) * 3.0), false)

	# --- Puntos reconocibles en el margen NORTE (fuera del corredor y >= 410) ---
	_prop_pie(n, TORRE, Vector2(785, 444), 210.0, Color("d4cec4"))
	_prop_region(n, LATERALES, REC_RUINA_HIEDRA, Vector2(1210, 446), 315.0, Color("ccc8be"))
	_prop_region(n, PORTALES, REC_PUERTA_VILLA, Vector2(1690, 446), 360.0, Color("dfd7c6"))
	# Luz cálida de las antorchas de la Puerta de la Villa
	_luz(n, Vector2(1596, 360), 68.0, Color("ffb85c", 0.36))
	_luz(n, Vector2(1782, 360), 68.0, Color("ffb85c", 0.36))

	# Detalles bajos pegados a la muralla norte (no invaden el claro de combate)
	_prop_pie(n, ALAMBRADA, Vector2(616, 440), 108.0, Color("b8b8b8"))
	_prop_pie(n, FAROL, Vector2(968, 438), 72.0, Color("dcd2c0"))
	_luz(n, Vector2(986, 394), 66.0, Color("ffbe63", 0.38))
	_prop_pie(n, CAJA, Vector2(1018, 442), 56.0, Color("c8beae"))
	_prop_pie(n, SACOS, Vector2(1414, 446), 88.0, Color("bfb8aa"))
	_prop_pie(n, FAROL, Vector2(1480, 440), 68.0, Color("dcd2c0"))
	_luz(n, Vector2(1497, 398), 60.0, Color("ffbe63", 0.34))

	# --- Puntos reconocibles en el margen SUR (fuera del corredor y <= 1030) ---
	_prop_pie(n, NEUMATICOS, Vector2(702, 1118), 78.0, Color("aeb0b4"))
	_prop_pie(n, BARRIL, Vector2(772, 1114), 56.0, Color("b8a89d"))
	_prop_pie(n, PELIGRO, Vector2(1062, 1118), 68.0, Color("c8c0b2"))
	_prop_pie(n, CAMION, Vector2(1505, 1126), 278.0, Color("c4bfb5"))
	_prop_pie(n, SACOS, Vector2(1748, 1116), 92.0, Color("b6afa2"))

func _luz(n: Node2D, p: Vector2, r: float, col: Color) -> void:
	n.draw_texture_rect(_halo, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2.0), false, col)

func _sombra(n: Node2D, pie: Vector2, ancho: float) -> void:
	n.draw_set_transform(pie, 0.0, Vector2(1.0, 0.17))
	n.draw_circle(Vector2.ZERO, ancho * 0.50, Color("0b121c96"))
	n.draw_set_transform_matrix(Transform2D.IDENTITY)

func _prop_pie(n: Node2D, tex: Texture2D, pie: Vector2, ancho: float, tint: Color) -> void:
	var tam := tex.get_size() * (ancho / maxf(1.0, tex.get_width()))
	_sombra(n, pie, ancho)
	n.draw_texture_rect(tex, Rect2(pie - Vector2(tam.x * 0.5, tam.y), tam), false, tint)

func _prop_region(n: Node2D, tex: Texture2D, src: Rect2, pie: Vector2, ancho: float, tint: Color) -> void:
	var alto := ancho * (src.size.y / maxf(1.0, src.size.x))
	_sombra(n, pie, ancho)
	n.draw_texture_rect_region(tex, Rect2(pie - Vector2(ancho * 0.5, alto), Vector2(ancho, alto)), src, tint)

func _cielo_horizonte(img: Image) -> void:
	for y in 74:
		var t := float(y) / 74.0
		var col := Color("1a2436").lerp(Color("423b4a"), t).lerp(Color("664f4b"), pow(t, 2.2) * 0.55)
		img.fill_rect(Rect2i(0, y, W, 1), col)
	# Perfil suave de lomas y tejados serranos al fondo
	for x in W:
		var h := roundi(42.0 + 9.0 * sin(x * 0.017) + 4.0 * sin(x * 0.053 + 1.2))
		img.fill_rect(Rect2i(x, h, 1, 74 - h), Color("1f2836"))

func _terraza_izquierda(img: Image) -> void:
	# Zona reservada para la fortificación (px x: 0..172 -> mundo 0..516)
	for y in range(62, H):
		var fila := (y - 62) / 11
		var offset := (fila % 2) * 12
		for x in range(0, 174):
			var col_i := (x + offset) / 24
			var base: Color = CALIZA[(fila * 3 + col_i * 5) % 3].darkened(0.14)
			var junta_h := (y - 62) % 11 == 0
			var junta_v := (x + offset) % 24 == 0
			if junta_h or junta_v:
				base = base.darkened(0.32)
			elif (y - 62) % 11 == 1:
				base = base.lightened(0.08)
			var sombra_bord := smoothstep(145.0, 200.0, absf(float(y) - 180.0))
			img.set_pixel(x, y, base.lerp(Color("14212e"), sombra_bord * 0.65))
	# Bordillo de sillería que separa la terraza de la plaza (x = 169..174)
	for y in range(74, 294):
		img.fill_rect(Rect2i(169, y, 2, 1), Color("888378"))
		img.fill_rect(Rect2i(171, y, 2, 1), Color("363a42"))
		img.fill_rect(Rect2i(173, y, 2, 1), Color("18202c"))

func _plaza_empedrada(img: Image) -> void:
	var ruido := FastNoiseLite.new()
	ruido.seed = 9012
	ruido.frequency = 0.045
	ruido.fractal_octaves = 3
	var grava := FastNoiseLite.new()
	grava.seed = 4118
	grava.frequency = 0.16
	for y in range(74, 296):
		var fila := (y - 74) / 10
		var des := (fila % 2) * 11
		for x in range(174, W):
			var n := ruido.get_noise_2d(x, y * 1.4)
			var g := grava.get_noise_2d(x * 1.8, y * 2.2)
			var idx := clampi(roundi(2.0 + n * 2.6 + g * 1.1), 0, 4)
			var c: Color = CALZADA[idx]
			# Ligero cambio tonal a calzada central más transitada
			var dist_centro := absf(float(y) - 184.0)
			if dist_centro < 46.0:
				c = c.lerp(CALIZA[idx], 0.52)
			# Rodera tenue doble hacia la Puerta de la Villa
			var rodera := absf(dist_centro - 28.0 + n * 3.0)
			if rodera < 3.5 and g > -0.25:
				c = c.darkened(0.11)
			# Juntas de losas suaves (bajo contraste para no competir con los sprites)
			var jh := (y - 74) % 10 == 0
			var jv := (x + des) % 22 == 0
			if jh or jv:
				c = c.darkened(0.14 if g > -0.15 else 0.08)
			elif (y - 74) % 10 == 1 and n > -0.1:
				c = c.lightened(0.045)
			# Polvo y musgo únicamente pegados a los bordes norte y sur
			if dist_centro > 84.0:
				var factor := clampf((dist_centro - 84.0) / 28.0, 0.0, 1.0)
				if n > 0.12:
					c = c.lerp(MUSGO[clampi(int(idx * 0.7), 0, 3)], factor * 0.55)
				c = c.lerp(Color("16222f"), factor * 0.62)
			img.set_pixel(x, y, c)
	# Algunas losas agrietadas o con polvo claro en el claro central (muy sutil)
	for i in 120:
		var lx := _azar.randi_range(188, W - 18)
		var ly := _azar.randi_range(86, 282)
		var col_b := img.get_pixel(lx, ly)
		var largo := _azar.randi_range(2, 6)
		img.fill_rect(Rect2i(lx, ly, largo, 1), col_b.darkened(0.12))
		if i % 3 == 0:
			img.fill_rect(Rect2i(lx, ly - 1, maxi(1, largo - 1), 1), col_b.lightened(0.06))

func _medallon_plaza(img: Image) -> void:
	# Emblema de piedra gastada a ras de suelo en el centro de la plaza (identidad Piedralba)
	var cx := 358
	var cy := 184
	for dy in range(-44, 45):
		for dx in range(-72, 73):
			var nx := float(dx) / 70.0
			var ny := float(dy) / 40.0
			var r := sqrt(nx * nx + ny * ny)
			if r > 1.0: continue
			var px := cx + dx
			var py := cy + dy
			if px < 176 or px >= W or py < 80 or py >= 288: continue
			var c := img.get_pixel(px, py)
			if (r > 0.90 and r < 0.98) or (r > 0.62 and r < 0.68):
				img.set_pixel(px, py, c.lerp(Color("8a8272"), 0.35))
			elif r > 0.84 and r <= 0.90:
				img.set_pixel(px, py, c.darkened(0.12))
			elif r < 0.62:
				var ang := atan2(ny, nx)
				var rayo := absf(sin(ang * 4.0))
				if rayo < 0.14 or (absf(nx) < 0.06 or absf(ny) < 0.09):
					img.set_pixel(px, py, c.lerp(Color("918673"), 0.24))
				else:
					img.set_pixel(px, py, c.lerp(Color("4f545e"), 0.20))

func _muralla_norte(img: Image) -> void:
	# Muralla baja de piedra con almenas irregulares y brechas (y: 52..82, fuera del combate)
	for x in range(170, W):
		var seccion := (x / 18) % 5
		var derruida := (x > 290 and x < 332) or (x > 465 and x < 502)
		var tope := 64 if derruida else (50 if seccion % 2 == 0 else 56)
		if derruida:
			tope += roundi(4.0 * sin(x * 0.27))
		for y in range(tope, 84):
			var fila := y / 7
			var off := (fila % 2) * 8
			var base: Color = MURO[2] if y < 60 else (MURO[1] if y < 74 else MURO[0])
			if y == tope: base = MURO[4]
			elif y == tope + 1: base = MURO[3]
			elif (y % 7 == 0) or ((x + off) % 16 == 0): base = base.darkened(0.32)
			else: base = base.lightened((_azar.randf() - 0.5) * 0.05)
			img.set_pixel(x, y, base)
	# Sombra proyectada de la muralla sobre el margen norte
	for x in range(170, W):
		for y in range(84, 92):
			var c := img.get_pixel(x, y)
			var f := 1.0 - float(y - 84) / 8.0
			img.set_pixel(x, y, c.lerp(Color("121b26"), f * 0.45))

func _pretil_sur(img: Image) -> void:
	# Pretil bajo de piedra desmoronada y escombros en el margen sur (y: 288..360)
	for y in range(288, H):
		for x in range(170, W):
			var f := clampf(float(y - 288) / 22.0, 0.0, 1.0)
			var base: Color = MURO[1].lerp(Color("141d28"), f * 0.72)
			if y < 296:
				var off := ((y / 6) % 2) * 10
				base = MURO[3] if y == 288 else (MURO[2] if y < 293 else MURO[1])
				if (x + off) % 20 == 0 or y == 293: base = base.darkened(0.35)
			elif y > 312:
				var off2 := ((y / 9) % 2) * 12
				if y % 9 == 0 or (x + off2) % 24 == 0: base = base.darkened(0.22)
			img.set_pixel(x, y, base)
	# Bloques de piedra caídos en el borde inferior
	for i in 22:
		var bx := _azar.randi_range(180, W - 26)
		var by := _azar.randi_range(296, 336)
		var bw := _azar.randi_range(8, 18)
		var bh := _azar.randi_range(5, 9)
		img.fill_rect(Rect2i(bx, by, bw, bh), MURO[0])
		img.fill_rect(Rect2i(bx + 1, by, bw - 2, bh - 2), MURO[2].lightened(_azar.randf() * 0.08))
		img.fill_rect(Rect2i(bx + 1, by, bw - 2, 1), MURO[4])

func _vegetacion_margenes(img: Image) -> void:
	# Cipreses y pinos serranos solo en extremos norte y sur (deja centro libre)
	for x in [188, 224, 342, 456, 514, 622]:
		_cipres(img, x, 72, _azar.randi_range(34, 52), 0)
	for x in [190, 228, 294, 594, 624]:
		_cipres(img, x, 354, _azar.randi_range(44, 68), 1)
	# Hierba y hiedra en grietas de la muralla norte
	for i in 55:
		var hx := _azar.randi_range(176, W - 8)
		var hy := _azar.randi_range(76, 90)
		var h := _azar.randi_range(2, 5)
		img.fill_rect(Rect2i(hx, hy - h, 2, h), MUSGO[_azar.randi_range(0, 3)])

func _cipres(img: Image, cx: int, base_y: int, alto: int, plano: int) -> void:
	var p: Array = CIPRES[plano]
	var max_r := maxi(4, roundi(alto * 0.16))
	for j in alto:
		var t := float(j) / maxf(1.0, float(alto))
		var r := maxi(1, roundi(sin(pow(t, 0.72) * PI) * max_r))
		var y := base_y - alto + j
		if y < 0 or y >= H: continue
		for u in range(-r, r + 1):
			var x := cx + u
			if x < 0 or x >= W: continue
			var lvl := 1
			if u < -r * 0.3: lvl = 3 if (j % 3 == 0) else 2
			elif u > r * 0.35: lvl = 0
			img.set_pixel(x, y, p[lvl])

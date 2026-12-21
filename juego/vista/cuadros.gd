extends RefCounted
## Renderizado por fotogramas en pixel art para el frente de campaña.
## Reemplaza los recortables procedurales por hojas completas con anclaje de suelo y cañón.
const Anatomia := preload("res://simulacion/anatomia.gd")
const RODILLA := preload("res://arte/brigada/voluntario_rodilla.png")
const VOLUNTARIO := preload("res://arte/brigada/voluntario.png")
const EXPLORADORA := preload("res://arte/brigada/exploradora.png")
const BRECHADOR := preload("res://arte/brigada/brechador.png")
const ZOMBIS := preload("res://arte/zombis.png")
const CAIDAS := preload("res://arte/caidas.png")
const Z_SIN_BRAZO := preload("res://arte/zombis/sin_brazo.png")
const Z_SIN_BRAZOS := preload("res://arte/zombis/sin_brazos.png")
const Z_UNA_PIERNA := preload("res://arte/zombis/una_pierna.png")
const Z_ARRASTRE := preload("res://arte/zombis/arrastre.png")
const Z_DECAPITADO := preload("res://arte/zombis/decapitado.png")
const Z_RESTOS := preload("res://arte/zombis/restos.png")

const CELDA_R := Vector2(448., 448.)
const ANCLA_R := Vector2(224., 424.)
const ESCALA_R := 0.54
const ESCALA_PIE := 0.48

# Posición exacta de la boca del cañón respecto al ancla de cada fotograma (fila, col).
const BOCA_R := [
	[Vector2(158., -271.), Vector2(134., -319.), Vector2(132., -272.), Vector2(119., -285.)],
	[Vector2(194., -257.), Vector2(178., -305.), Vector2(160., -292.), Vector2(161., -304.)],
]
const VAINA_R := [
	[Vector2(126., -274.), Vector2(106., -308.), Vector2(112., -268.), Vector2(102., -280.)],
	[Vector2(108., -255.), Vector2(96., -290.), Vector2(98., -278.), Vector2(100., -288.)],
]
const BOCA_PIE := [
	Vector2(125., -352.), Vector2(180., -344.), Vector2(138., -352.),
	Vector2(165., -352.), Vector2(184., -344.), Vector2(204., -336.),
]

static func _col_rodilla(tiro: float, recarga: bool, intervalo: float, rifle: bool) -> int:
	if recarga:
		var espera := minf(.075, intervalo * .19)
		var fase := clampf((tiro - espera) / maxf(.08, intervalo - espera - .01), 0., 1.)
		if fase >= .14 and fase < .58: return 2
		if fase >= .58 and fase < .92: return 3
	if tiro < (.11 if rifle else .13): return 1
	return 0

static func _variante_pie(rifle: bool, talentos: Array) -> int:
	if "centinela" in talentos: return 5
	if "placas" in talentos and rifle: return 4
	if "blindaje" in talentos: return 2
	if ("letal" in talentos or "punta" in talentos) and not rifle: return 3
	if rifle: return 1
	return 0

static func anclas_defensor(pie: Vector2, tam: float, clase: int, rodilla: bool, protegido: bool,
		rifle: bool, talentos: Array, tiro: float, recarga: bool, intervalo: float, reducido: bool) -> Dictionary:
	var k := ESCALA_R * tam if (rodilla and clase == 0 and "centinela" not in talentos) else ESCALA_PIE * tam
	if rodilla and clase == 0 and "centinela" not in talentos:
		var fila := 1 if rifle else 0
		var col := _col_rodilla(tiro, recarga, intervalo, rifle)
		var emp := Vector2(-7., 0.) * (1. - smoothstep(0., .12, tiro)) if col == 1 and not reducido else Vector2.ZERO
		if protegido and col >= 2:
			emp += Vector2(-10., 4.)
		var base := pie + emp * tam
		var boca_off: Vector2 = BOCA_R[fila][col] * k
		var vaina_off: Vector2 = VAINA_R[fila][col] * k
		var dir := Vector2.from_angle(-.22 if col == 1 and not rifle else -.10 if col == 1 else 0.)
		return {"boca": base + boca_off, "casquillo": base + vaina_off, "dir": dir, "fila": fila, "col": col, "emp": emp}
	var var_i := 0 if clase in [1, 2] else _variante_pie(rifle, talentos)
	var retro := Vector2(-6., 0.) * (1. - smoothstep(0., .12, tiro)) if tiro < .12 and not reducido else Vector2.ZERO
	var base := pie + retro * tam
	var off: Vector2 = (Vector2(170., -334.) if clase == 1 else (Vector2(168., -310.) if clase == 2 else BOCA_PIE[var_i])) * k
	return {"boca": base + off, "casquillo": base + off - Vector2(52., 4.) * k, "dir": Vector2.RIGHT, "fila": var_i / 3, "col": var_i % 3, "emp": retro}

static func dibujar_defensor(capa: CanvasItem, pie: Vector2, tam: float, clase: int, rodilla: bool,
		protegido: bool, rifle: bool, talentos: Array, tiro: float, recarga: bool, intervalo: float,
		t: float, golpe: float, color: Color, fogonazo: float, reducido: bool) -> void:
	var ancla := anclas_defensor(pie, tam, clase, rodilla, protegido, rifle, talentos, tiro, recarga, intervalo, reducido)
	var resp := 0. if reducido else sin(t * 2.8) * 1.4
	var sac := Vector2(-10., 0.) * (1. - smoothstep(0., .22, golpe)) if golpe < .22 and not reducido else Vector2.ZERO
	var pos: Vector2 = pie + ancla.emp * tam + sac + Vector2(0., resp)
	var tinta := color + Color(.24, .13, .04, 0.) * fogonazo
	capa.draw_set_transform_matrix(Transform2D.IDENTITY)
	if rodilla and clase == 0 and "centinela" not in talentos:
		var k := ESCALA_R * tam
		var src := Rect2(Vector2(ancla.col * CELDA_R.x, ancla.fila * CELDA_R.y), CELDA_R)
		var dst := Rect2(pos - ANCLA_R * k, CELDA_R * k)
		capa.draw_texture_rect_region(RODILLA, dst, src, tinta)
		return
	var tex: Texture2D = BRECHADOR if clase == 2 else (EXPLORADORA if clase == 1 else VOLUNTARIO)
	var k := ESCALA_PIE * tam
	var celda := Vector2(512., 512.)
	var ancla_pie := Vector2(256., 495.)
	var src := Rect2(Vector2(ancla.col * 512., ancla.fila * 512.), celda)
	var dst := Rect2(pos - ancla_pie * k, celda * k)
	capa.draw_texture_rect_region(tex, dst, src, tinta)

static func dibujar_caminante(capa: CanvasItem, pie: Vector2, alto: float, id_z: int, avance: float,
		quieto: bool, golpe: float, herida: float, muerte: float, fuerza: float, color: Color,
		reducido: bool, faltan: int = 0, heridas: int = 0, derribo_edad: float = 99., carabina_mortal: bool = false) -> void:
	var fila := posmod(id_z, 4)
	capa.draw_set_transform_matrix(Transform2D.IDENTITY)
	if muerte >= 0.:
		var k := alto / 245.
		var es_decap := (faltan & Anatomia.CABEZA) != 0
		var fuerte := carabina_mortal or fuerza >= 1.05
		var estilo := posmod(id_z, 3) # 0: derrumbe clásico, 1: empujón violento, 2: rodillas y desplome
		if Anatomia.arrastra(faltan):
			var jolt := Vector2(24. * smoothstep(.0, .28, muerte), 0.)
			var sac_m := 0. if (reducido or muerte > .18) else -4.5 * sin(PI * clampf(muerte / .18, 0., 1.))
			var aplasta := 1. - .34 * smoothstep(.08, .48, muerte)
			var src_a := Rect2(2. * 384., fila * 256., 384., 256.)
			var tam_a := Vector2(384. * k, 256. * k * aplasta)
			var dst_a := Rect2(pie + jolt + Vector2(0., sac_m) - Vector2(192. * k, 246. * k * aplasta), tam_a)
			capa.draw_texture_rect_region(Z_ARRASTRE, dst_a, src_a, color)
			return
		# Ritmo y física variados según arma, decapitación y tipo de derrumbe
		var col: int
		var dist_emp: float
		var giro_m := 0.
		var rebote_y := 0.
		if es_decap:
			# Decapitación: latigazo inicial + breve tambaleo mientras brota la fuente + desplome pesado con rebote
			col = 0 if muerte < .17 else 1 if muerte < .35 else 2 if muerte < .54 else 3
			dist_emp = (58. if fuerte else 46.) + 10. * (id_z % 3)
			if not reducido:
				if muerte < .22:
					giro_m = 0.11 * sin(PI * clampf(muerte / .22, 0., 1.))
				elif muerte >= .54 and muerte < .70:
					rebote_y = -6.5 * sin(PI * clampf((muerte - .54) / .16, 0., 1.))
		elif fuerte or estilo == 1:
			# Empujón violento de Carabina / impacto pesado: despegue hacia atrás y golpe seco en tierra
			col = 0 if muerte < .11 else 1 if muerte < .26 else 2 if muerte < .46 else 3
			dist_emp = (72. if carabina_mortal else 56.) + 12. * (id_z % 3)
			if not reducido:
				if muerte >= .12 and muerte < .46:
					var u_v := (muerte - .12) / .34
					rebote_y = -11. * sin(PI * u_v)
					giro_m = 0.14 * sin(PI * u_v)
				elif muerte >= .46 and muerte < .62:
					rebote_y = -7.5 * sin(PI * clampf((muerte - .46) / .16, 0., 1.))
		elif estilo == 2:
			# Caída dramática de rodillas y desplome tardío (da mucha variedad visual a la horda)
			col = 0 if muerte < .22 else 1 if muerte < .46 else 2 if muerte < .64 else 3
			dist_emp = 32. + 8. * (id_z % 3)
			if not reducido and muerte >= .22 and muerte < .46:
				giro_m = -0.07 * sin(PI * clampf((muerte - .22) / .24, 0., 1.))
				rebote_y = 4. * smoothstep(.22, .42, muerte)
			elif not reducido and muerte >= .64 and muerte < .78:
				rebote_y = -4.5 * sin(PI * clampf((muerte - .64) / .14, 0., 1.))
		else:
			col = 0 if muerte < .15 else 1 if muerte < .34 else 2 if muerte < .56 else 3
			dist_emp = 42. + 10. * (id_z % 3)
			if not reducido and muerte >= .56 and muerte < .70:
				rebote_y = -5. * sin(PI * clampf((muerte - .56) / .14, 0., 1.))
		var emp := Vector2(dist_emp * smoothstep(.02, .62, muerte), rebote_y)
		var tex_m: Texture2D = Z_DECAPITADO if es_decap else CAIDAS
		var src := Rect2(col * 384., fila * 256., 384., 256.)
		var base_m := pie + emp
		if absf(giro_m) > 0.002:
			capa.draw_set_transform(base_m, giro_m, Vector2.ONE)
			capa.draw_texture_rect_region(tex_m, Rect2(-Vector2(192., 247.) * k, Vector2(384., 256.) * k), src, color)
			capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		else:
			var dst := Rect2(base_m - Vector2(192., 247.) * k, Vector2(384., 256.) * k)
			capa.draw_texture_rect_region(tex_m, dst, src, color)
		return
	if Anatomia.arrastra(faltan):
		var col_a := 0 if quieto else posmod(floori(avance * 3.2), 4)
		var emp_a := Vector2(10. * fuerza * (1. - smoothstep(.02, .14, herida)), 0.) if herida < .14 and not reducido else Vector2.ZERO
		var atq_a := -10. * sin(PI * clampf(golpe / .34, 0., 1.)) if golpe < .34 else 0.
		var tiron := 0. if (quieto or reducido) else -3.5 * sin(avance * 3.2 * PI * .5)
		var caida_piernas := 0. if (reducido or derribo_edad >= .24) else -28. * pow(1. - clampf(derribo_edad / .24, 0., 1.), 2.)
		var k_a := alto / 245.
		var src_a := Rect2(col_a * 384., fila * 256., 384., 256.)
		var dst_a := Rect2(pie + emp_a + Vector2(atq_a + tiron, caida_piernas) - Vector2(192., 246.) * k_a, Vector2(384., 256.) * k_a)
		capa.draw_texture_rect_region(Z_ARRASTRE, dst_a, src_a, color)
		return
	if herida < .14 and not reducido and faltan == 0:
		var k := alto / 245.
		var emp := Vector2(10. * fuerza * (1. - smoothstep(.015, .14, herida)), 0.)
		var src := Rect2(0., fila * 256., 384., 256.)
		var dst := Rect2(pie + emp - Vector2(192., 247.) * k, Vector2(384., 256.) * k)
		capa.draw_texture_rect_region(CAIDAS, dst, src, color)
		return
	var col := 0 if quieto else posmod(floori(avance * 2.2), 4)
	var sin_b := Anatomia.sin_brazos(faltan)
	var cojea := Anatomia.cojea(faltan)
	var ataque := 0.
	var giro := 0.
	if golpe < .34:
		var f_atq := sin(PI * clampf(golpe / .34, 0., 1.))
		ataque = (-15. if sin_b else -12.) * f_atq
		giro = (-0.11 if sin_b else -0.07) * f_atq if not reducido else 0.
		col = 0
	var emp_z := Vector2.ZERO
	if herida < .14 and not reducido:
		var f_h := 1. - smoothstep(.015, .14, herida)
		emp_z = Vector2(11. * fuerza * f_h, 0.)
		giro += 0.08 * minf(1.2, fuerza) * f_h
	var salto_cojo := Vector2.ZERO
	if cojea and not quieto and not reducido:
		var hop := absf(sin(avance * 2.2 * PI * .5))
		salto_cojo = Vector2(0., -6.5 * hop)
		giro += -0.045 * hop
	var tex: Texture2D = Z_UNA_PIERNA if cojea else Z_SIN_BRAZOS if sin_b else Z_SIN_BRAZO if Anatomia.un_brazo(faltan) else ZOMBIS
	var k := alto / 285.
	var cw := 1254. / 4.
	var src := Rect2(col * cw, fila * cw, cw, cw)
	var pos_z := pie + emp_z + salto_cojo + Vector2(ataque, 0.)
	if absf(giro) > 0.002:
		capa.draw_set_transform(pos_z, giro, Vector2.ONE)
		capa.draw_texture_rect_region(tex, Rect2(-Vector2(cw * .5, 305.) * k, Vector2(cw, cw) * k), src, color)
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		var dst := Rect2(pos_z - Vector2(cw * .5, 305.) * k, Vector2(cw, cw) * k)
		capa.draw_texture_rect_region(tex, dst, src, color)
	if heridas != 0:
		_marca_herida(capa, pos_z, alto, heridas, color.a)

static func _marca_herida(capa: CanvasItem, pie: Vector2, alto: float, heridas: int, alfa: float) -> void:
	var seca := Color(.22, .03, .05, .90 * alfa)
	var osc := Color(.42, .06, .09, .92 * alfa)
	var viv := Color(.68, .11, .14, .94 * alfa)
	if (heridas & Anatomia.TORSO) != 0:
		var p := pie + Vector2(-4., -alto * .58)
		capa.draw_rect(Rect2(roundf(p.x - 6), roundf(p.y - 4), 12, 8), seca)
		capa.draw_rect(Rect2(roundf(p.x - 4), roundf(p.y - 3), 8, 6), osc)
		capa.draw_rect(Rect2(roundf(p.x - 2), roundf(p.y - 1), 4, 3), viv)
		# Escurrimiento vertical sobre la camisa
		capa.draw_rect(Rect2(roundf(p.x - 1), roundf(p.y + 4), 3, 10), osc)
		capa.draw_rect(Rect2(roundf(p.x + 2), roundf(p.y + 4), 2, 6), seca)
	if (heridas & Anatomia.BRAZOS) != 0:
		var p := pie + Vector2(-22. if (heridas & Anatomia.BRAZO_I) != 0 else 10., -alto * .63)
		capa.draw_rect(Rect2(roundf(p.x - 5), roundf(p.y - 3), 10, 6), seca)
		capa.draw_rect(Rect2(roundf(p.x - 3), roundf(p.y - 2), 6, 4), viv)
		capa.draw_rect(Rect2(roundf(p.x - 1), roundf(p.y + 3), 2, 7), osc)
	if (heridas & Anatomia.PIERNAS) != 0:
		var p := pie + Vector2(-8. if (heridas & Anatomia.PIERNA_I) != 0 else 10., -alto * .30)
		capa.draw_rect(Rect2(roundf(p.x - 5), roundf(p.y - 4), 10, 8), seca)
		capa.draw_rect(Rect2(roundf(p.x - 3), roundf(p.y - 2), 6, 5), viv)
		capa.draw_rect(Rect2(roundf(p.x), roundf(p.y + 4), 2, 8), osc)

static func dibujar_resto(capa: CanvasItem, pos: Vector2, alto: float, id_z: int, parte: int, rot: float, color: Color) -> void:
	var fila := posmod(id_z, 4)
	var col := 0 if parte == Anatomia.CABEZA else 1 if parte == Anatomia.BRAZO_I else 2 if parte == Anatomia.BRAZO_D else 3
	var div := 355. if parte == Anatomia.CABEZA else 315. if (parte == Anatomia.BRAZO_I or parte == Anatomia.BRAZO_D) else 265.
	var k := alto / div
	var tam := Vector2(96., 96.) * k
	capa.draw_set_transform(pos, rot, Vector2.ONE)
	capa.draw_texture_rect_region(Z_RESTOS, Rect2(-tam * .5, tam), Rect2(col * 96., fila * 96., 96., 96.), color)
	capa.draw_set_transform_matrix(Transform2D.IDENTITY)

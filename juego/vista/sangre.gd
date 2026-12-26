extends RefCounted
## Sistema de sangre y gore en pixel art para el campo de batalla ("Masacre zombi").
## Todo es determinista a partir del paso/id/bala y se desactiva en modo reducido.
## - Charcos orgánicos punteados absorbidos en la tierra (sin bandas horizontales).
## - Estela continua de sangre arrastrada bajo zombis sin piernas y goteo de cojos/heridos.
## - Chorros balísticos en impacto/amputación, fuentes arteriales pulsantes al decapitar,
##   trozos de carne/hueso (gibs) con rebote y salpicaduras en barricadas.

const SANGRE_SECA := Color("27060a")
const SANGRE_OSC  := Color("4c0b13")
const SANGRE_MED  := Color("7d141d")
const SANGRE_VIVA := Color("a81d25")
const SANGRE_BRIL := Color("c92b30")
const HUESO       := Color("d8ccb2")
const CONTORNO    := Color("180608")

const MAX_MANCHAS := 240
const MAX_CHARCOS := 60
const MAX_CHORROS := 56
const MAX_TROZOS  := 64
const MAX_FUENTES := 16
const TONOS := [SANGRE_OSC, SANGRE_MED, SANGRE_VIVA, SANGRE_BRIL]
const CHORROS_PANORAMICA := 18

var manchas: Array[Dictionary] = []
var charcos: Array[Dictionary] = []
var chorros: Array[Dictionary] = []
var trozos: Array[Dictionary] = []
var fuentes: Array[Dictionary] = []
var salpicaduras_muro: Array[Array] = [[], [], [], [], [], [], [], []]
var _ultimo_rastro := {}
# En los planos de dos a cuatro carriles cada enemigo ocupa muchos menos píxeles.
var panoramica := false
var graficos_bajos := false

func limpiar() -> void:
	manchas.clear()
	charcos.clear()
	chorros.clear()
	trozos.clear()
	fuentes.clear()
	for lista in salpicaduras_muro:
		lista.clear()
	_ultimo_rastro.clear()

func _azar(sem: int) -> int:
	return abs((sem * 1103515 + 12345) ^ (sem >> 3))

func registrar_impacto(paso: int, id_z: int, bala: int, origen: Vector2, piso: float,
		dir: Vector2, fuerza: float, amputado: bool, cabeza: bool, mortal: bool) -> void:
	if graficos_bajos: return
	var sem := paso * 31 + id_z * 97 + bala * 53 + (701 if amputado else 0)
	var cant := 24 if cabeza else 16 if amputado else 12 if mortal else 6
	if panoramica: cant = mini(cant, 4 if mortal else 2)
	var gotas: Array[Dictionary] = []
	var n := dir.orthogonal()
	for i in cant:
		var s := _azar(sem + i * 73)
		var vx: float = (105. + float(s % 230) + (110. if cabeza else 55. if amputado else 0.)) * clampf(fuerza, .75, 1.45)
		var vy: float = (-175. - float((s / 7) % 190) - (100. if cabeza else 40. if amputado else 0.)) * clampf(fuerza, .8, 1.35)
		if i % 5 == 0:
			vx *= -0.38
		var vel := dir * vx + n * (float((s / 13) % 140) - 70.)
		vel.y += vy * 0.58
		var tam := 2. + float(s % 3) + (1.5 if cabeza and i % 3 == 0 else 1. if amputado and i % 3 == 0 else 0.)
		gotas.append({"v": vel, "tam": tam, "tono": s % 4})
	chorros.append({
		"paso": paso, "origen": origen, "piso": piso, "gotas": gotas,
		"niebla": cabeza or amputado or mortal, "cabeza": cabeza, "dir": dir, "fuerza": fuerza,
	})
	while chorros.size() > (CHORROS_PANORAMICA if panoramica else MAX_CHORROS):
		chorros.pop_front()

	# Trozos de carne y esquirlas de hueso (gibs) al decapitar, amputar o rematar con carabina
	if cabeza or amputado or (mortal and fuerza >= 1.0):
		var n_gibs := 9 if cabeza else 5 if amputado else 4
		if panoramica: n_gibs = 2
		for k in n_gibs:
			var sg := _azar(sem + 900 + k * 89)
			var gvx := (85. + float(sg % 210) + (70. if cabeza else 0.)) * clampf(fuerza, .8, 1.35)
			if k % 4 == 0:
				gvx *= -0.45
			var gvy := (-180. - float((sg / 5) % 185) - (75. if cabeza else 0.))
			var es_hueso := (cabeza and k % 3 == 0) or (amputado and k == 0)
			trozos.append({
				"paso": paso,
				"origen": origen + Vector2(float((sg % 11) - 5), float(((sg / 7) % 11) - 5)),
				"piso": piso - 2. + float((sg / 13) % 7),
				"v": Vector2(dir.x * gvx, gvy),
				"tam": Vector2(4. + float(sg % 3), 2. + float((sg / 3) % 2)) if es_hueso else Vector2(4. + float(sg % 4), 3. + float((sg / 3) % 3)),
				"hueso": es_hueso,
				"giro": (9. + float(sg % 9)) * (-1. if sg % 2 == 0 else 1.),
				"sem": sg,
			})
		while trozos.size() > (16 if panoramica else MAX_TROZOS):
			trozos.pop_front()

	# Salpicaduras irregulares que aterrizan en la tierra tras el impacto
	var n_suelo := 9 if cabeza else 5 if amputado else 3 if mortal else 2
	if panoramica: n_suelo = 1
	for j in n_suelo:
		var s := _azar(sem + 300 + j * 41)
		var dist := 18. + float(s % (125 if cabeza else 96 if amputado else 60)) * clampf(fuerza, .8, 1.35)
		var off_y := float((s / 11) % 23) - 11.
		_agregar_mancha(Vector2(origen.x + dir.x * dist, piso + off_y),
			Vector2(4. + float(s % 9) + (4. if cabeza else 3. if amputado else 0.), 2. + float((s / 5) % 3)),
			s % 3, paso)

func registrar_fuente_cuello(paso: int, id_z: int, pie: Vector2, alto: float, fuerza: float) -> void:
	fuentes.append({
		"paso": paso, "id": id_z, "pie": pie, "alto": alto,
		"fuerza": clampf(fuerza, .8, 1.4), "sem": paso * 43 + id_z * 67,
	})
	while fuentes.size() > MAX_FUENTES:
		fuentes.pop_front()

func registrar_golpe_suelo(paso: int, id_z: int, pie: Vector2, decapitado: bool) -> void:
	# Salpicadura baja al estrellarse el cadáver contra la tierra
	var sem := _azar(paso * 59 + id_z * 101)
	var gotas: Array[Dictionary] = []
	var n_g := 10 if decapitado else 6
	if panoramica: n_g = 3
	for i in n_g:
		var s := _azar(sem + i * 47)
		var lado := -1. if i % 2 == 0 else 1.
		var vx := lado * (45. + float(s % 95))
		var vy := -75. - float((s / 7) % 90)
		gotas.append({"v": Vector2(vx, vy), "tam": 2. + float(s % 2), "tono": s % 3})
	chorros.append({
		"paso": paso, "origen": pie + Vector2(34. if decapitado else 26., -6.),
		"piso": pie.y + 1., "gotas": gotas, "niebla": false, "cabeza": false,
		"dir": Vector2.RIGHT, "fuerza": 1.0,
	})
	while chorros.size() > (CHORROS_PANORAMICA if panoramica else MAX_CHORROS):
		chorros.pop_front()
	for j in (4 if decapitado else 2):
		var s := _azar(sem + 200 + j * 31)
		_agregar_mancha(pie + Vector2(20. + float(s % 52), float((s / 7) % 13) - 6.),
			Vector2(6. + float(s % 7), 2. + float((s / 5) % 3)), s % 2, paso)

func registrar_salpicadura_muro(tramo: int, paso: int, id_z: int, altura_rel: float) -> void:
	var lista: Array = salpicaduras_muro[tramo]
	if lista.size() >= (4 if graficos_bajos else 16):
		return
	var sem := _azar(paso * 23 + id_z * 71 + tramo * 19)
	var px := 12. + float(sem % 44)
	var py := -clampf(altura_rel, 0.15, 0.85)
	lista.append({
		"x": px, "y_rel": py,
		"w": 4. + float((sem / 7) % 7),
		"h": 3. + float((sem / 13) % 6),
		"goteo": 4. + float((sem / 17) % 10),
		"tono": sem % 2,
	})

func registrar_baja(paso: int, id_z: int, pie: Vector2, decapitado: bool) -> void:
	_ultimo_rastro.erase(id_z)
	var sem := paso * 19 + id_z * 83
	var centro := pie + Vector2(40. if decapitado else 28., -1.)
	if graficos_bajos:
		_agregar_mancha(centro, Vector2(20. + sem % 12, 5.), 1, paso)
		return
	var lobulos: Array[Dictionary] = []
	var rx := (32. if decapitado else 22.) + float(sem % 11)
	var ry := (7.0 if decapitado else 5.2) + float((sem / 7) % 3)
	var n_lob := 12 if decapitado else 8
	if panoramica: n_lob = 5
	for i in n_lob:
		var s := _azar(sem + i * 67)
		var ang := (float(i) / float(n_lob)) * TAU + float(s % 10) * 0.06
		var dist := (0.18 + float((s / 5) % 62) * 0.01)
		var ox := cos(ang) * rx * dist
		var oy := sin(ang) * ry * dist
		var lw := roundf(rx * (0.48 + float((s / 11) % 38) * 0.01))
		var lh := roundf(maxf(3., ry * (0.55 + float((s / 17) % 45) * 0.01)))
		lobulos.append({"ox": ox, "oy": oy, "w": lw, "h": lh, "interno": i < 4})
	var gotas_borde: Array[Dictionary] = []
	for g in (7 if decapitado else 4):
		var sg := _azar(sem + 500 + g * 37)
		var ang := float(sg % 628) * 0.01
		var gx := cos(ang) * rx * (1.02 + float((sg / 7) % 48) * 0.01)
		var gy := sin(ang) * ry * (0.95 + float((sg / 13) % 48) * 0.01)
		gotas_borde.append({"ox": gx, "oy": gy, "w": 2. + float(sg % 4), "h": 2.})
	charcos.append({
		"paso": paso,
		"pos": centro,
		"lobulos": lobulos,
		"gotas": gotas_borde,
		"sem": sem,
		"decapitado": decapitado,
	})
	while charcos.size() > (32 if panoramica else MAX_CHARCOS):
		charcos.pop_front()

func registrar_rastro(paso: int, id_z: int, pie: Vector2, arrastra: bool, cojea: bool) -> void:
	var prev: Vector2 = _ultimo_rastro.get(id_z, Vector2(-9999., -9999.))
	var paso_min := 10. if arrastra else 26.
	if pie.distance_to(prev) < paso_min:
		return
	_ultimo_rastro[id_z] = pie
	var sem := _azar(paso * 13 + id_z * 61)
	if arrastra:
		_agregar_mancha(pie + Vector2(18. + float(sem % 8), float((sem / 5) % 5) - 2.),
			Vector2(13. + float(sem % 8), 3. + float((sem / 11) % 3)), 0, paso)
		if sem % 2 == 0:
			_agregar_mancha(pie + Vector2(24. + float(sem % 10), float((sem / 7) % 7) - 3.),
				Vector2(7. + float(sem % 5), 2.), 1, paso)
	elif cojea:
		_agregar_mancha(pie + Vector2(8. + float(sem % 10), float((sem / 7) % 5) - 2.),
			Vector2(4. + float(sem % 4), 2.), sem % 2, paso)

func registrar_gota_resto(paso: int, id_z: int, pos_suelo: Vector2, sem: int) -> void:
	_agregar_mancha(pos_suelo, Vector2(6. + float(sem % 6), 2. + float((sem / 3) % 3)), 1, paso)

func _agregar_mancha(pos: Vector2, tam: Vector2, tono: int, paso: int) -> void:
	manchas.append({"pos": pos, "tam": tam, "tono": tono, "paso": paso})
	while manchas.size() > (32 if graficos_bajos else 96 if panoramica else MAX_MANCHAS):
		manchas.pop_front()

func podar(paso_actual: int, hz: int) -> void:
	while not chorros.is_empty() and float(paso_actual - chorros[0].paso) / float(hz) > 0.72:
		chorros.pop_front()
	while not trozos.is_empty() and float(paso_actual - trozos[0].paso) / float(hz) > 2.6:
		trozos.pop_front()
	while not fuentes.is_empty() and float(paso_actual - fuentes[0].paso) / float(hz) > 0.65:
		fuentes.pop_front()

# Dibuja charcos orgánicos, rastros y salpicaduras asentadas en la tierra (bajo personajes).
func dibujar_suelo(capa: CanvasItem, paso_actual: int, hz: int, fin: float, reducido: bool) -> void:
	var total_m := manchas.size()
	for i in total_m:
		var m: Dictionary = manchas[i]
		var edad := float(paso_actual - m.paso) / float(hz) + fin
		var fresca := 1. - smoothstep(0.4, 3.2, edad)
		var borde_vida := 1.0 if i > 20 or total_m < MAX_MANCHAS - 12 else clampf(float(i) / 20.0, 0.25, 1.0)
		var col := SANGRE_SECA.lerp(SANGRE_OSC if m.tono == 0 else SANGRE_MED, .24 + .52 * fresca)
		col.a = (.66 if m.tono == 0 else .58) * borde_vida
		var p: Vector2 = m.pos
		var t: Vector2 = m.tam
		capa.draw_rect(Rect2(roundf(p.x - t.x * .5), roundf(p.y - t.y * .5), roundf(t.x), roundf(t.y)), col)
		if t.x >= 8.:
			var col2 := SANGRE_SECA
			col2.a = col.a * .80
			capa.draw_rect(Rect2(roundf(p.x - t.x * .25), roundf(p.y - t.y * .5 + 1.), roundf(t.x * .5), maxf(1., roundf(t.y - 1.))), col2)

	for c in charcos:
		var edad := float(paso_actual - c.paso) / float(hz) + fin
		var crecimiento := smoothstep(0.08, 1.15, edad) if not reducido else 1.0
		if crecimiento <= 0.03:
			continue
		var fresca := 1. - smoothstep(0.8, 5.2, edad)
		var p: Vector2 = c.pos
		var col_borde := SANGRE_SECA
		col_borde.a = .62 + .10 * fresca
		var col_ext := SANGRE_SECA.lerp(SANGRE_OSC, .26 + .48 * fresca)
		col_ext.a = .78
		var col_int := SANGRE_OSC.lerp(SANGRE_MED, .20 + .55 * fresca)
		col_int.a = .85
		for lob in c.lobulos:
			var lw := maxf(3., roundf(float(lob.w) * crecimiento))
			var lh := maxf(2., roundf(float(lob.h) * crecimiento))
			var lx := roundf(p.x + float(lob.ox) * crecimiento - lw * .5)
			var ly := roundf(p.y + float(lob.oy) * crecimiento - lh * .5)
			capa.draw_rect(Rect2(lx - 2., ly - 1., lw + 4., lh + 2.), col_borde)
		for lob in c.lobulos:
			var lw := maxf(3., roundf(float(lob.w) * crecimiento))
			var lh := maxf(2., roundf(float(lob.h) * crecimiento))
			var lx := roundf(p.x + float(lob.ox) * crecimiento - lw * .5)
			var ly := roundf(p.y + float(lob.oy) * crecimiento - lh * .5)
			capa.draw_rect(Rect2(lx, ly, lw, lh), col_int if lob.interno else col_ext)
		if fresca > 0.35:
			var brillo := SANGRE_VIVA
			brillo.a = 0.45 * fresca
			capa.draw_rect(Rect2(roundf(p.x - 4.), roundf(p.y - 1.), 5., 2.), brillo)
		if crecimiento > 0.45:
			for g in c.gotas:
				var gx := roundf(p.x + float(g.ox) * crecimiento)
				var gy := roundf(p.y + float(g.oy) * crecimiento)
				capa.draw_rect(Rect2(gx, gy, float(g.w), float(g.h)), col_ext)

func dibujar_en_muro(capa: CanvasItem, tramo: int, alto_muro: float, salud: float) -> void:
	if salud <= 0.0:
		return
	var lista: Array = salpicaduras_muro[tramo]
	for s in lista:
		var sy := roundf(float(s.y_rel) * alto_muro)
		if sy < -alto_muro + 6.:
			continue
		var col := SANGRE_SECA if int(s.tono) == 0 else SANGRE_OSC
		col.a = 0.82
		capa.draw_rect(Rect2(roundf(float(s.x)), sy, float(s.w), float(s.h)), col)
		capa.draw_rect(Rect2(roundf(float(s.x) + 1.), sy + float(s.h), 2., minf(float(s.goteo), -sy)), SANGRE_SECA)

# Dibuja chorros arteriales, fuentes de cuello decapitado y trozos de carne/hueso (gibs).
func dibujar_aire(capa: CanvasItem, paso_actual: int, hz: int, fin: float, reducido: bool) -> void:
	if reducido:
		return
	var g := 760.
	# 1. Fuentes arteriales pulsantes brotando del cuello al decapitar
	for fn in fuentes:
		var t_fn := float(paso_actual - fn.paso) / float(hz) + fin
		if t_fn < 0.0 or t_fn > 0.60:
			continue
		var emp_x := (48. + 12. * (int(fn.id) % 3)) * smoothstep(0.02, 0.58, t_fn)
		var caida_y := float(fn.alto) * (0.78 * (1. - smoothstep(0.14, 0.58, t_fn)) + 0.14)
		var cuello := Vector2(fn.pie.x + emp_x + 12., fn.pie.y - caida_y)
		# 3 pulsos rítmicos de chorro arterial en arco hacia arriba-derecha
		for pulso in 3:
			var t0 := float(pulso) * 0.13
			var dt := t_fn - t0
			if dt < 0.0 or dt > 0.34:
				continue
			var u := dt / 0.34
			for j in 5:
				var s := _azar(int(fn.sem) + pulso * 97 + j * 31)
				var vx := (45. + float(s % 95)) * (1. - 0.15 * float(pulso))
				var vy := (-215. - float((s / 7) % 105)) * (1. - 0.18 * float(pulso))
				var pos := cuello + Vector2(vx * dt, vy * dt + 0.5 * 880. * dt * dt)
				if pos.y > fn.pie.y + 1.:
					continue
				var col: Color = SANGRE_BRIL if j == 0 else SANGRE_VIVA if j < 3 else SANGRE_MED
				col.a = (1. - u * u) * 0.94
				var tam := 3. if j < 2 else 2.
				capa.draw_rect(Rect2(roundf(pos.x), roundf(pos.y), tam, tam), col)

	# 2. Chorros balísticos + niebla carmesí al impactar / amputar / decapitar
	for ch in chorros:
		var t := float(paso_actual - ch.paso) / float(hz) + fin
		if t < 0.0 or t > 0.68:
			continue
		var u := t / 0.68
		if ch.niebla and t < 0.20:
			var m_u := t / 0.20
			var alfa := (1. - m_u) * (.76 if ch.cabeza else .52)
			var base: Vector2 = ch.origen + ch.dir * (14. * m_u)
			for k in (9 if ch.cabeza else 5):
				var ang := float(k) * 1.05 - 0.9
				var r := (6. + 30. * m_u) * (0.65 + 0.15 * float(k % 3))
				var q := base + Vector2(cos(ang) * r * 1.4, sin(ang) * r * 0.85)
				var s := roundf((8. if ch.cabeza else 5.) * (1. - m_u * .45))
				var col_n := SANGRE_VIVA if k % 2 == 0 else SANGRE_OSC
				col_n.a = alfa
				capa.draw_rect(Rect2(roundf(q.x - s * .5), roundf(q.y - s * .5), s, s), col_n)
		for gota in ch.gotas:
			var vel: Vector2 = gota.v
			var pos: Vector2 = ch.origen + vel * t + Vector2(0., 0.5 * g * t * t)
			if pos.y > ch.piso + 2.:
				continue
			var col: Color = TONOS[int(gota.tono)]
			col.a = 1. - u * u
			var tam := roundf(float(gota.tam) * (1. - u * 0.35))
			var v_inst := vel + Vector2(0., g * t)
			var paso_cola := v_inst.normalized() * minf(v_inst.length() * 0.024, 9. * (1. - u))
			capa.draw_rect(Rect2(roundf(pos.x), roundf(pos.y), maxf(2., tam), maxf(2., tam)), col)
			if paso_cola.length() > 2.2:
				var col_c: Color = col
				col_c.a *= 0.65
				capa.draw_rect(Rect2(roundf(pos.x - paso_cola.x), roundf(pos.y - paso_cola.y), maxf(2., tam - 1.), maxf(2., tam - 1.)), col_c)

	# 3. Trozos de carne y esquirlas de hueso (gibs) con rebote en tierra
	var gg := 940.
	for tr in trozos:
		var t_tr := float(paso_actual - tr.paso) / float(hz) + fin
		if t_tr < 0.0 or t_tr > 2.5:
			continue
		var v: Vector2 = tr.v
		var dy: float = maxf(6., float(tr.piso) - tr.origen.y)
		var t_fin: float = (-v.y + sqrt(maxf(0., v.y * v.y + 2. * gg * dy))) / gg
		var pos: Vector2
		var rot: float
		if t_tr < t_fin:
			pos = tr.origen + Vector2(v.x * t_tr, v.y * t_tr + 0.5 * gg * t_tr * t_tr)
			rot = float(tr.giro) * t_tr
		else:
			var reb := minf(0.18, t_tr - t_fin)
			var y_reb := dy + reb * (gg * reb - 170.)
			pos = tr.origen + Vector2(v.x * (t_fin + reb * 0.45), minf(dy, y_reb))
			rot = float(tr.giro) * (t_fin + reb * 0.35)
		var alfa := 1. - smoothstep(1.85, 2.5, t_tr)
		var tam: Vector2 = tr.tam
		var col_c: Color = HUESO if tr.hueso else (SANGRE_MED if int(tr.sem) % 2 == 0 else SANGRE_OSC)
		col_c.a = alfa
		var col_b := CONTORNO
		col_b.a = alfa * 0.9
		capa.draw_set_transform(pos, rot, Vector2.ONE)
		capa.draw_rect(Rect2(-tam * .5 - Vector2(1, 1), tam + Vector2(2, 2)), col_b)
		capa.draw_rect(Rect2(-tam * .5, tam), col_c)
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)

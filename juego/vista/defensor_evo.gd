extends RefCounted
## Fase 3 · Renderizador unificado de Defensores (Capa A: Evoluciones + Capa B: Complementos anclados).
## Calibrado con anclas verificadas (anclas_defensores.json) para Voluntario (Centinela) y Exploradora (Lince),
## extensible limpiamente a las 6 clases en Fases 4 y 5.

const Art := preload("res://datos/manifiesto_arte.gd")
const COMPLEMENTOS_F3 := preload("res://arte/defensores/complementos_f3.png")
const COMPLEMENTOS_F4 := preload("res://arte/defensores/complementos_f4.png")
const COMPLEMENTOS_F5 := preload("res://arte/defensores/complementos_f5.png")
const VEHICULOS_TEX := preload("res://arte/defensores/evoluciones/vehiculos.png")
const ANCLAS_RUTA := "res://datos/anclas_defensores.json"

const CLASES_ACT := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"]
const CLASES_F3 := CLASES_ACT
const ORDEN_COMP := ["arma1", "armadura", "punteria", "arma2", "cadencia", "dispersion", "quemadura", "combo"]

const COLOR_ANCLA := {
	"pies": Color("84e7bf"),
	"cabeza": Color("72dcff"),
	"hombro": Color("ffbf54"),
	"pecho": Color("ff9466"),
	"espalda": Color("c9a0ff"),
	"mano_pri": Color("ffe985"),
	"mira": Color("ff5c77"),
	"canon": Color("ff4444"),
	"vaina": Color("ffcf5c"),
	"rodilla": Color("69ecff"),
	"rotor": Color("72dcff"),
	"cola": Color("84e7bf"),
	"secundario": Color("ffbf54"),
	"escape": Color("ff9466"),
}

static var _anclas_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}

static func _anclas() -> Dictionary:
	if _anclas_cache.is_empty():
		var f := FileAccess.open(ANCLAS_RUTA, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_anclas_cache = parsed
	return _anclas_cache

static func _tex_evo(evo_id: String) -> Texture2D:
	if _tex_cache.has(evo_id):
		return _tex_cache[evo_id]
	for ev in Art.EVOLUCIONES:
		if str(ev.id) == evo_id:
			var t: Texture2D = load(str(ev.ruta))
			_tex_cache[evo_id] = t
			return t
	var base_t: Texture2D = load(str(Art.EVOLUCIONES[0].ruta))
	_tex_cache[evo_id] = base_t
	return base_t

static func soporta_clase(clase_id: String) -> bool:
	return clase_id in CLASES_ACT

static func ficha_anclas(clase_id: String, evo_id: String) -> Dictionary:
	var datos := _anclas()
	var cl_d: Dictionary = datos.get("clases", {}).get(clase_id, {})
	if cl_d.has(evo_id):
		return cl_d[evo_id]
	return cl_d.get("base", {})

static func ficha_vehiculo(veh_id: String) -> Dictionary:
	var datos := _anclas()
	return datos.get("vehiculos", {}).get(veh_id, {})

static func resolver_vehiculo(clase_id: String, eq_vis: Dictionary, talentos_cl: Array = []) -> String:
	if clase_id != "francotiradora" and clase_id != "comando":
		return ""
	var piezas: Array = eq_vis.get("piezas", [])
	var rama: String = str(eq_vis.get("rama", ""))
	var def_flag: bool = bool(eq_vis.get("definitivo", false))
	var tiene_6_base := true
	for p_req in ["arma1", "armadura", "punteria", "arma2", "cadencia", "dispersion"]:
		if p_req not in piezas:
			tiene_6_base = false
			break
	if clase_id == "francotiradora":
		if (tiene_6_base and "quemadura" in piezas) or not rama.is_empty() or "fra_evo" in talentos_cl or def_flag:
			return "heli_infernal"
		if tiene_6_base:
			return "heli_base"
	elif clase_id == "comando":
		if (tiene_6_base and "quemadura" in piezas) or not rama.is_empty() or "com_evo" in talentos_cl or def_flag:
			return "tanque_infernal"
		if tiene_6_base:
			return "tanque_base"
	return ""

static func resolver_etapa(clase_id: String, eq_vis: Dictionary, talentos_vol: Array = [], talentos_cl: Array = []) -> String:
	var piezas: Array = eq_vis.get("piezas", [])
	var rama: String = str(eq_vis.get("rama", ""))
	var def_flag: bool = bool(eq_vis.get("definitivo", false))
	if rama == "rafaga":
		return "tormenta"
	if rama == "perforante":
		return "plasma"
	if rama == "napalm":
		return "infernal"
	if def_flag or (clase_id == "voluntario" and "centinela" in talentos_vol) or (clase_id == "exploradora" and "exp_evo" in talentos_cl) or (clase_id == "cazador" and "caz_evo" in talentos_cl) or (clase_id == "soldado" and "sol_evo" in talentos_cl) or (clase_id == "francotiradora" and "fra_evo" in talentos_cl) or (clase_id == "comando" and "com_evo" in talentos_cl):
		return "solar"
	if piezas.size() >= 6:
		return "escarlata"
	if piezas.size() >= 4 or "arma2" in piezas or (clase_id == "voluntario" and "placas" in talentos_vol and "fusil" in talentos_vol) or (clase_id == "cazador" and "caz_z2" in talentos_cl) or (clase_id == "soldado" and "sol_s2" in talentos_cl) or (clase_id == "francotiradora" and "fra_b2" in talentos_cl) or (clase_id == "comando" and "com_a2" in talentos_cl):
		return "acero"
	if piezas.size() >= 2 or "armadura" in piezas or (clase_id == "voluntario" and "blindaje" in talentos_vol) or (clase_id == "exploradora" and ("exp_p1" in talentos_cl or "exp_r1" in talentos_cl)) or (clase_id == "cazador" and ("caz_z1" in talentos_cl or "caz_c1" in talentos_cl)) or (clase_id == "soldado" and ("sol_b1" in talentos_cl or "sol_s1" in talentos_cl)) or (clase_id == "francotiradora" and ("fra_o1" in talentos_cl or "fra_b1" in talentos_cl)) or (clase_id == "comando" and ("com_a1" in talentos_cl or "com_b1" in talentos_cl)):
		return "bosque"
	return "base"

static func complementos_activos(clase_id: String, eq_vis: Dictionary, talentos_vol: Array = [], talentos_cl: Array = []) -> Array:
	var piezas: Array = eq_vis.get("piezas", [])
	var out: Array = []
	if clase_id == "voluntario":
		if "arma1" in piezas or "fusil" in talentos_vol: out.append("arma1")
		if "armadura" in piezas or "blindaje" in talentos_vol: out.append("armadura")
		if "punteria" in piezas or "mira" in talentos_vol: out.append("punteria")
		if "arma2" in piezas or "tungsteno" in talentos_vol: out.append("arma2")
		if "cadencia" in piezas or "pulso" in talentos_vol or "ritmo" in talentos_vol: out.append("cadencia")
		if "dispersion" in piezas or "bastion" in talentos_vol or "esquirlas" in talentos_vol: out.append("dispersion")
		if "quemadura" in piezas: out.append("quemadura")
		if bool(eq_vis.get("combo", false)) or "centinela" in talentos_vol: out.append("combo")
	elif clase_id == "exploradora":
		if "arma1" in piezas or "exp_p1" in talentos_cl: out.append("arma1")
		if "armadura" in piezas or "exp_m2" in talentos_cl: out.append("armadura")
		if "punteria" in piezas or "exp_r1" in talentos_cl: out.append("punteria")
		if "arma2" in piezas or "exp_r2" in talentos_cl: out.append("arma2")
		if "cadencia" in piezas or "exp_m1" in talentos_cl or "exp_m3" in talentos_cl: out.append("cadencia")
		if "dispersion" in piezas or "exp_p2" in talentos_cl: out.append("dispersion")
		if "quemadura" in piezas or "exp_r3" in talentos_cl: out.append("quemadura")
		if bool(eq_vis.get("combo", false)) or "exp_evo" in talentos_cl: out.append("combo")
	elif clase_id == "cazador":
		if "arma1" in piezas or "caz_c1" in talentos_cl: out.append("arma1")
		if "armadura" in piezas or "caz_z1" in talentos_cl or "caz_z3" in talentos_cl: out.append("armadura")
		if "punteria" in piezas or "caz_b2" in talentos_cl: out.append("punteria")
		if "arma2" in piezas or "caz_c3" in talentos_cl: out.append("arma2")
		if "cadencia" in piezas or "caz_b1" in talentos_cl: out.append("cadencia")
		if "dispersion" in piezas or "caz_c2" in talentos_cl: out.append("dispersion")
		if "quemadura" in piezas or "caz_b3" in talentos_cl: out.append("quemadura")
		if bool(eq_vis.get("combo", false)) or "caz_evo" in talentos_cl: out.append("combo")
	elif clase_id == "soldado":
		if "arma1" in piezas or "sol_s1" in talentos_cl: out.append("arma1")
		if "armadura" in piezas or "sol_b1" in talentos_cl: out.append("armadura")
		if "punteria" in piezas or "sol_b2" in talentos_cl: out.append("punteria")
		if "arma2" in piezas or "sol_s3" in talentos_cl: out.append("arma2")
		if "cadencia" in piezas or "sol_k1" in talentos_cl or "sol_k2" in talentos_cl: out.append("cadencia")
		if "dispersion" in piezas or "sol_s2" in talentos_cl or "sol_k3" in talentos_cl: out.append("dispersion")
		if "quemadura" in piezas or "sol_b3" in talentos_cl: out.append("quemadura")
		if bool(eq_vis.get("combo", false)) or "sol_evo" in talentos_cl: out.append("combo")
	elif clase_id == "francotiradora":
		if "arma1" in piezas or "fra_o1" in talentos_cl: out.append("arma1")
		if "armadura" in piezas or "fra_a3" in talentos_cl: out.append("armadura")
		if "punteria" in piezas or "fra_o2" in talentos_cl: out.append("punteria")
		if "arma2" in piezas or "fra_b2" in talentos_cl: out.append("arma2")
		if "cadencia" in piezas or "fra_a1" in talentos_cl: out.append("cadencia")
		if "dispersion" in piezas or "fra_b1" in talentos_cl or "fra_a2" in talentos_cl: out.append("dispersion")
		if "quemadura" in piezas or "fra_b3" in talentos_cl or "fra_o3" in talentos_cl: out.append("quemadura")
		if bool(eq_vis.get("combo", false)) or "fra_evo" in talentos_cl: out.append("combo")
	elif clase_id == "comando":
		if "arma1" in piezas or "com_a1" in talentos_cl: out.append("arma1")
		if "armadura" in piezas or "com_b1" in talentos_cl: out.append("armadura")
		if "punteria" in piezas or "com_d2" in talentos_cl: out.append("punteria")
		if "arma2" in piezas or "com_a3" in talentos_cl: out.append("arma2")
		if "cadencia" in piezas or "com_b2" in talentos_cl: out.append("cadencia")
		if "dispersion" in piezas or "com_a2" in talentos_cl or "com_b3" in talentos_cl: out.append("dispersion")
		if "quemadura" in piezas or "com_d1" in talentos_cl or "com_d3" in talentos_cl: out.append("quemadura")
		if bool(eq_vis.get("combo", false)) or "com_evo" in talentos_cl: out.append("combo")
	return out

static func _pose_xform(pie: Vector2, altura: float, tiro: float, recarga: bool, intervalo: float, golpe: float, muerte: float, t: float, reducido: bool) -> Dictionary:
	var rot := 0.0
	var dx := 0.0
	var dy := 0.0
	var fase_rec := 0.0
	if muerte >= 0.0:
		var u_m := clampf(muerte / 0.52, 0.0, 1.0)
		rot = -1.42 * smoothstep(0.0, 1.0, u_m)
		dx = -16.0 * smoothstep(0.0, 0.65, u_m)
		dy = 5.0 * smoothstep(0.3, 1.0, u_m)
	else:
		if not reducido:
			dy += sin(t * 2.8) * 1.4
		if golpe < 0.22 and not reducido:
			var f_g := 1.0 - smoothstep(0.0, 0.22, golpe)
			dx -= 9.5 * f_g
			rot -= 0.08 * f_g
		if recarga:
			var espera := minf(0.075, intervalo * 0.18)
			fase_rec = clampf((tiro - espera) / maxf(0.10, intervalo - espera), 0.0, 1.0)
			var gesto := sin(PI * fase_rec)
			rot += 0.16 * gesto
			dy += 4.5 * gesto
			dx -= 3.0 * gesto
		elif tiro < 0.14 and not reducido:
			var f_t := 1.0 - smoothstep(0.0, 0.14, tiro)
			dx -= 7.5 * (altura / 195.0) * f_t
			rot -= 0.055 * f_t
	return {"tf": Transform2D(rot, pie + Vector2(dx, dy)), "rot": rot, "fase_rec": fase_rec}

static func anclas_en_mundo(clase_id: String, evo_id: String, pie: Vector2, altura_visual: float,
		tiro: float, recarga: bool, intervalo: float, golpe: float, muerte: float, t: float,
		reducido: bool, comps: Array = []) -> Dictionary:
	var ficha := ficha_anclas(clase_id, evo_id)
	var bbox: Array = ficha.get("bbox", [40, 10, 240, 304])
	var pies_loc: Array = ficha.get("pies", [156, 310])
	var anc_loc: Dictionary = ficha.get("anclas", {})
	var k := altura_visual / maxf(1.0, float(bbox[3]))
	var pose := _pose_xform(pie, altura_visual, tiro, recarga, intervalo, golpe, muerte, t, reducido)
	var tf: Transform2D = pose.tf
	var p_pies := Vector2(float(pies_loc[0]), float(pies_loc[1]))
	var mundo := {}
	for nombre in anc_loc:
		var pt: Array = anc_loc[nombre]
		var rel := (Vector2(float(pt[0]), float(pt[1])) - p_pies) * k
		mundo[nombre] = tf * rel
	mundo["pies"] = tf.origin
	# Si lleva complemento de boca (arma1/arma2/quemadura), extender ligeramente el punto de fogonazo
	var ext := 0.0
	if "quemadura" in comps: ext = 14.0
	elif "arma2" in comps: ext = 18.0
	elif "arma1" in comps: ext = 12.0
	var dir := Vector2.from_angle(float(pose.rot))
	var boca: Vector2 = mundo.get("canon", pie + Vector2(altura_visual * 0.45, -altura_visual * 0.78)) + dir * (ext * (altura_visual / 195.0))
	var vaina: Vector2 = mundo.get("vaina", boca - dir * (altura_visual * 0.16))
	return {
		"boca": boca,
		"casquillo": vaina,
		"dir": dir,
		"puntos": mundo,
		"k": k,
		"tf": tf,
		"fase_rec": float(pose.fase_rec),
		"pies_loc": p_pies,
		"celda": ficha.get("celda", [320, 320]),
	}

static func _dibujar_comp(capa: CanvasItem, hoja: Texture2D, fila: int, col: int, pos_local: Vector2, tam_px: float, color: Color) -> void:
	var src := Rect2(float(col) * 128.0, float(fila) * 128.0, 128.0, 128.0)
	var r := Rect2(pos_local - Vector2(tam_px * 0.5, tam_px * 0.5), Vector2(tam_px, tam_px))
	capa.draw_texture_rect_region(hoja, r, src, color)

static func dibujar(capa: CanvasItem, clase_id: String, evo_id: String, pie: Vector2, altura_visual: float,
		comps: Array, tiro: float, recarga: bool, intervalo: float, t: float, golpe: float, muerte: float,
		color: Color, fogonazo: float, reducido: bool, definitivo_extra: bool = false, mostrar_guias: bool = false) -> Dictionary:
	var info := anclas_en_mundo(clase_id, evo_id, pie, altura_visual, tiro, recarga, intervalo, golpe, muerte, t, reducido, comps)
	var k: float = float(info.k)
	var tf: Transform2D = info.tf
	var p_pies: Vector2 = info.pies_loc
	var celda: Array = info.celda
	var cw := float(celda[0])
	var ch := float(celda[1])
	var cl_idx := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"].find(clase_id)
	if cl_idx < 0: cl_idx = 0
	var tex := _tex_evo(evo_id)
	var src := Art.rect_celda(tex, cl_idx % 3, cl_idx / 3, 3, 2)
	var tinta := color + Color(0.24, 0.13, 0.04, 0.0) * fogonazo
	var ficha := ficha_anclas(clase_id, evo_id)
	var anc_loc: Dictionary = ficha.get("anclas", {})
	var loc := func(nombre: String) -> Vector2:
		var pt: Array = anc_loc.get(nombre, [p_pies.x, p_pies.y - ch * 0.5])
		return (Vector2(float(pt[0]), float(pt[1])) - p_pies) * k
	var s_unit := altura_visual / 195.0

	# Halo solar sutil si tiene Especialidad + Evolución Definitiva simultáneas
	if definitivo_extra and muerte < 0.0:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var centro_h := pie + Vector2(0.0, -altura_visual * 0.52)
		var pulso := 0.11 + 0.05 * sin(t * 4.5)
		capa.draw_circle(centro_h, altura_visual * 0.36, Color(1.0, 0.84, 0.34, pulso))

	capa.draw_set_transform_matrix(tf)

	# 1. Capa B trasera (detrás del cuerpo): mochila blindada (Vol), capa ligera (Exp), radio (Sol), capa térmica (Fra), batería+cohetes (Com)
	if cl_idx == 0 and "dispersion" in comps:
		_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 5, loc.call("espalda") + Vector2(-4.0, -2.0) * s_unit, 56.0 * s_unit, tinta)
	elif cl_idx == 1 and "armadura" in comps:
		_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 1, loc.call("espalda") + Vector2(6.0, -6.0) * s_unit, 54.0 * s_unit, tinta)
	elif cl_idx == 3 and "dispersion" in comps:
		_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 5, loc.call("espalda") + Vector2(-4.0, -6.0) * s_unit, 58.0 * s_unit, tinta)
	elif cl_idx == 4 and "armadura" in comps:
		_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 1, loc.call("espalda") + Vector2(4.0, -4.0) * s_unit, 58.0 * s_unit, tinta)
	elif cl_idx == 5:
		if "cadencia" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 4, loc.call("espalda") + Vector2(-2.0, 2.0) * s_unit, 54.0 * s_unit, tinta)
		if "dispersion" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 5, loc.call("espalda") + Vector2(6.0, -26.0) * s_unit, 44.0 * s_unit, tinta)

	# 2. Capa A principal: sprite de evolución completo con pies en (0, 0) local
	var dst := Rect2(-p_pies * k, Vector2(cw, ch) * k)
	capa.draw_texture_rect_region(tex, dst, src, tinta)

	# 3. Capa B delantera (complementos tácticos anclados al cuerpo y arma)
	if cl_idx == 0:
		if "armadura" in comps and evo_id == "base":
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 1, loc.call("pecho") + Vector2(-2.0, 4.0) * s_unit, 44.0 * s_unit, tinta)
		if "cadencia" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 4, loc.call("mano_pri") + Vector2(-10.0, 4.0) * s_unit, 26.0 * s_unit, tinta)
		if "combo" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 7, loc.call("hombro") + Vector2(2.0, 2.0) * s_unit, 32.0 * s_unit, tinta)
		if "punteria" in comps:
			var p_mira: Vector2 = loc.call("mira") + Vector2(-2.0, -4.0) * s_unit
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 2, p_mira, 28.0 * s_unit, tinta)
			if muerte < 0.0 and not recarga and not reducido:
				var p_can: Vector2 = loc.call("canon")
				capa.draw_line(p_mira + Vector2(10.0 * s_unit, 0.0), p_can + Vector2(56.0 * s_unit, -2.0 * s_unit), Color("ff444455"), 1.6)
		if "quemadura" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 6, loc.call("canon") + Vector2(6.0, 0.0) * s_unit, 34.0 * s_unit, tinta)
		elif "arma2" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 3, loc.call("canon") + Vector2(9.0, 0.0) * s_unit, 36.0 * s_unit, tinta)
		elif "arma1" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 0, 0, loc.call("canon") + Vector2(6.0, 0.0) * s_unit, 30.0 * s_unit, tinta)
	elif cl_idx == 1:
		if "cadencia" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 4, loc.call("rodilla") + Vector2(-8.0, -14.0) * s_unit, 34.0 * s_unit, tinta)
		if "combo" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 7, loc.call("hombro") + Vector2(2.0, 2.0) * s_unit, 30.0 * s_unit, tinta)
		if "dispersion" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 5, loc.call("cabeza") + Vector2(12.0, 0.0) * s_unit, 24.0 * s_unit, tinta)
		if "punteria" in comps:
			var p_mira_e: Vector2 = loc.call("mira") + Vector2(-2.0, -4.0) * s_unit
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 2, p_mira_e, 28.0 * s_unit, tinta)
			if muerte < 0.0 and not recarga and not reducido:
				var p_can_e: Vector2 = loc.call("canon")
				capa.draw_line(p_mira_e + Vector2(10.0 * s_unit, 0.0), p_can_e + Vector2(68.0 * s_unit, -1.0 * s_unit), Color("50ffb455"), 1.6)
		if "quemadura" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 6, loc.call("canon") + Vector2(6.0, 0.0) * s_unit, 34.0 * s_unit, tinta)
		elif "arma2" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 3, loc.call("canon") + Vector2(10.0, 0.0) * s_unit, 38.0 * s_unit, tinta)
		elif "arma1" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F3, 1, 0, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 34.0 * s_unit, tinta)
	elif cl_idx == 2:
		# Cazador (Muralla)
		if "armadura" in comps and evo_id == "base":
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 1, loc.call("pecho") + Vector2(-2.0, 6.0) * s_unit, 46.0 * s_unit, tinta)
		if "cadencia" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 4, loc.call("pecho") + Vector2(-4.0, 18.0) * s_unit, 38.0 * s_unit, tinta)
		if "combo" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 7, loc.call("hombro") + Vector2(2.0, 2.0) * s_unit, 34.0 * s_unit, tinta)
		if "punteria" in comps:
			var p_mira_c: Vector2 = loc.call("mira") + Vector2(0.0, -4.0) * s_unit
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 2, p_mira_c, 28.0 * s_unit, tinta)
			if muerte < 0.0 and not recarga and not reducido:
				var p_can_c: Vector2 = loc.call("canon")
				capa.draw_line(p_mira_c + Vector2(10.0 * s_unit, 0.0), p_can_c + Vector2(54.0 * s_unit, -1.0 * s_unit), Color("ff9e4255"), 1.6)
		if "quemadura" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 6, loc.call("canon") + Vector2(7.0, 0.0) * s_unit, 36.0 * s_unit, tinta)
		elif "dispersion" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 5, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 38.0 * s_unit, tinta)
		elif "arma2" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 3, loc.call("canon") + Vector2(9.0, 0.0) * s_unit, 38.0 * s_unit, tinta)
		elif "arma1" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 0, 0, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 36.0 * s_unit, tinta)
	elif cl_idx == 3:
		# Soldado (Bastión)
		if "armadura" in comps and evo_id == "base":
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 1, loc.call("pecho") + Vector2(-2.0, 5.0) * s_unit, 46.0 * s_unit, tinta)
		if "cadencia" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 4, loc.call("mano_pri") + Vector2(-8.0, 12.0) * s_unit, 36.0 * s_unit, tinta)
		if "combo" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 7, loc.call("hombro") + Vector2(2.0, 2.0) * s_unit, 34.0 * s_unit, tinta)
		if "punteria" in comps:
			var p_mira_s: Vector2 = loc.call("mira") + Vector2(-2.0, -5.0) * s_unit
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 2, p_mira_s, 30.0 * s_unit, tinta)
			if muerte < 0.0 and not recarga and not reducido:
				var p_can_s: Vector2 = loc.call("canon")
				capa.draw_line(p_mira_s + Vector2(10.0 * s_unit, 0.0), p_can_s + Vector2(64.0 * s_unit, -1.0 * s_unit), Color("66e0ff55"), 1.6)
		if "quemadura" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 6, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 36.0 * s_unit, tinta)
		elif "arma2" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 3, loc.call("canon") + Vector2(10.0, 0.0) * s_unit, 38.0 * s_unit, tinta)
		elif "arma1" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F4, 1, 0, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 34.0 * s_unit, tinta)
	elif cl_idx == 4:
		# Francotiradora (Halcón)
		if "cadencia" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 4, loc.call("rodilla") + Vector2(-10.0, -14.0) * s_unit, 34.0 * s_unit, tinta)
		if "combo" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 7, loc.call("hombro") + Vector2(2.0, 2.0) * s_unit, 30.0 * s_unit, tinta)
		if "dispersion" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 5, loc.call("cabeza") + Vector2(10.0, 0.0) * s_unit, 24.0 * s_unit, tinta)
		if "punteria" in comps:
			var p_mira_f: Vector2 = loc.call("mira") + Vector2(-2.0, -4.0) * s_unit
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 2, p_mira_f, 34.0 * s_unit, tinta)
			if muerte < 0.0 and not recarga and not reducido:
				var p_can_f: Vector2 = loc.call("canon")
				capa.draw_line(p_mira_f + Vector2(12.0 * s_unit, 0.0), p_can_f + Vector2(88.0 * s_unit, 0.0), Color("66e0ff66"), 1.6)
		if "quemadura" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 6, loc.call("canon") + Vector2(6.0, 0.0) * s_unit, 34.0 * s_unit, tinta)
		elif "arma2" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 3, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 38.0 * s_unit, tinta)
		elif "arma1" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 0, 0, loc.call("canon") + Vector2(7.0, 0.0) * s_unit, 34.0 * s_unit, tinta)
	elif cl_idx == 5:
		# Comando (Titán)
		if "armadura" in comps and evo_id == "base":
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 1, loc.call("pecho") + Vector2(-2.0, 6.0) * s_unit, 48.0 * s_unit, tinta)
		if "combo" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 7, loc.call("hombro") + Vector2(2.0, 2.0) * s_unit, 36.0 * s_unit, tinta)
		if "punteria" in comps:
			var p_mira_m: Vector2 = loc.call("mira") + Vector2(-2.0, -5.0) * s_unit
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 2, p_mira_m, 30.0 * s_unit, tinta)
			if muerte < 0.0 and not recarga and not reducido:
				var p_can_m: Vector2 = loc.call("canon")
				capa.draw_line(p_mira_m + Vector2(10.0 * s_unit, 0.0), p_can_m + Vector2(62.0 * s_unit, 0.0), Color("ff9e4255"), 1.6)
		if "quemadura" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 6, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 38.0 * s_unit, tinta)
		elif "arma2" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 3, loc.call("canon") + Vector2(9.0, 0.0) * s_unit, 40.0 * s_unit, tinta)
		elif "arma1" in comps:
			_dibujar_comp(capa, COMPLEMENTOS_F5, 1, 0, loc.call("canon") + Vector2(8.0, 0.0) * s_unit, 36.0 * s_unit, tinta)

	# 4. Cargador animado durante recarga
	if recarga and muerte < 0.0:
		var fr: float = float(info.fase_rec)
		if fr > 0.18 and fr < 0.82:
			var p_clip: Vector2 = loc.call("vaina") + Vector2(-2.0, 14.0 + sin(PI * ((fr - 0.18) / 0.64)) * 22.0) * s_unit
			capa.draw_rect(Rect2(p_clip - Vector2(4.0, 8.0) * s_unit, Vector2(8.0, 16.0) * s_unit), Color("0e121b"))
			capa.draw_rect(Rect2(p_clip - Vector2(3.0, 7.0) * s_unit, Vector2(6.0, 14.0) * s_unit), Color("586478"))
			capa.draw_rect(Rect2(p_clip - Vector2(2.0, 7.0) * s_unit, Vector2(4.0, 3.0) * s_unit), Color("ffcf5c"))

	capa.draw_set_transform_matrix(Transform2D.IDENTITY)

	# 5. Guías de anclaje opcionales (Escaparate --taller)
	if mostrar_guias:
		var pts: Dictionary = info.puntos
		for nom in pts:
			var p_m: Vector2 = pts[nom]
			var c_a: Color = COLOR_ANCLA.get(nom, Color.WHITE)
			capa.draw_line(p_m + Vector2(-7, 0), p_m + Vector2(7, 0), c_a, 1.8)
			capa.draw_line(p_m + Vector2(0, -7), p_m + Vector2(0, 7), c_a, 1.8)
			capa.draw_circle(p_m, 2.5, c_a)
	return info

## --- Vehículos clímax animados (Fase 5): Helicóptero (Francotiradora) y Tanque (Comando) ---

static func anclas_vehiculo(veh_id: String, pie: Vector2, altura_defensor: float,
		tiro: float, t: float, muerte: float, reducido: bool) -> Dictionary:
	var ficha := ficha_vehiculo(veh_id)
	var es_heli := veh_id.begins_with("heli")
	var bbox: Array = ficha.get("bbox", [10, 40, 450, 200])
	var pies_loc: Array = ficha.get("pies", [240, 250])
	var anc_loc: Dictionary = ficha.get("anclas", {})
	var alto_obj := altura_defensor * (0.94 if es_heli else 1.05)
	var k := alto_obj / maxf(1.0, float(bbox[3]))
	var dx := 0.0
	var dy := 0.0
	var rot := 0.0
	if es_heli:
		dy = -altura_defensor * 0.44 + (0.0 if reducido else sin(t * 3.8) * 6.5)
		rot = 0.04 if reducido else (0.045 + sin(t * 2.1) * 0.02)
		if tiro < 0.16 and not reducido:
			var f_t := 1.0 - smoothstep(0.0, 0.16, tiro)
			dx -= 7.0 * (altura_defensor / 195.0) * f_t
			rot -= 0.06 * f_t
		if muerte >= 0.0:
			var u_m := clampf(muerte / 0.65, 0.0, 1.0)
			dy = lerpf(dy, 8.0, u_m * u_m)
			rot += 0.42 * u_m
	else:
		# Tanque pesado en tierra con leve vibración de motor y retroceso al disparar
		dy = 0.0 if reducido else sin(t * 14.0) * 0.7
		if tiro < 0.22 and not reducido:
			var f_tk := 1.0 - smoothstep(0.0, 0.22, tiro)
			dx -= 11.0 * (altura_defensor / 195.0) * f_tk
			rot -= 0.035 * f_tk
		if muerte >= 0.0:
			var u_mt := clampf(muerte / 0.6, 0.0, 1.0)
			rot -= 0.16 * u_mt
	var tf := Transform2D(rot, pie + Vector2(dx, dy))
	var p_pies := Vector2(float(pies_loc[0]), float(pies_loc[1]))
	var mundo := {}
	for nom in anc_loc:
		var pt: Array = anc_loc[nom]
		mundo[nom] = tf * ((Vector2(float(pt[0]), float(pt[1])) - p_pies) * k)
	mundo["pies"] = tf.origin
	var dir := Vector2.from_angle(rot)
	var boca: Vector2 = mundo.get("canon", tf.origin + Vector2(altura_defensor * 0.8, -altura_defensor * 0.4))
	return {
		"boca": boca,
		"casquillo": boca - dir * (altura_defensor * 0.3),
		"dir": dir,
		"puntos": mundo,
		"k": k,
		"tf": tf,
		"pies_loc": p_pies,
		"ficha": ficha,
		"es_heli": es_heli,
	}

static func dibujar_vehiculo(capa: CanvasItem, veh_id: String, pie: Vector2, altura_defensor: float,
		tiro: float, t: float, golpe: float, muerte: float, color: Color, fogonazo: float,
		reducido: bool, mostrar_guias: bool = false) -> Dictionary:
	var info := anclas_vehiculo(veh_id, pie, altura_defensor, tiro, t, muerte, reducido)
	var ficha: Dictionary = info.ficha
	var es_heli: bool = bool(info.es_heli)
	var es_inf := veh_id.ends_with("infernal")
	var k: float = float(info.k)
	var tf: Transform2D = info.tf
	var p_pies: Vector2 = info.pies_loc
	var celda: Array = ficha.get("celda", [480, 320])
	var cw := float(celda[0])
	var ch := float(celda[1])
	var vcol: int = int(ficha.get("col", 1 if es_inf else 0))
	var vrow: int = int(ficha.get("fila", 0 if es_heli else 1))
	var src := Art.rect_celda(VEHICULOS_TEX, vcol, vrow, 2, 2)
	var tinta := color + Color(0.28, 0.14, 0.05, 0.0) * fogonazo
	if golpe < 0.22:
		tinta += Color(0.45, -0.25, -0.25, 0.0) * (1.0 - smoothstep(0.0, 0.22, golpe))

	# Sombra proyectada en el suelo bajo el helicóptero
	if es_heli and muerte < 0.0:
		capa.draw_set_transform(pie + Vector2(0.0, 2.0), 0.0, Vector2(1.0, 0.16))
		capa.draw_circle(Vector2.ZERO, altura_defensor * 0.62, Color(0.02, 0.03, 0.07, 0.38))
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)

	var anc_loc: Dictionary = ficha.get("anclas", {})
	var loc := func(nombre: String) -> Vector2:
		var pt: Array = anc_loc.get(nombre, [p_pies.x, p_pies.y - ch * 0.5])
		return (Vector2(float(pt[0]), float(pt[1])) - p_pies) * k

	capa.draw_set_transform_matrix(tf)

	# Humo de escape del tanque (detrás del chasis)
	if not es_heli and not reducido and muerte < 0.0:
		var pe: Vector2 = loc.call("escape")
		for j in 3:
			var f_h := fposmod(t * 2.4 + float(j) * 0.33, 1.0)
			var ph := pe + Vector2(-14.0 * f_h - float(j) * 4.0, -24.0 * f_h) * (altura_defensor / 195.0)
			var r_h := (4.0 + 7.0 * f_h) * (altura_defensor / 195.0)
			var col_h := Color(1.0, 0.45, 0.14, 0.35 * (1.0 - f_h)) if es_inf else Color(0.55, 0.60, 0.66, 0.30 * (1.0 - f_h))
			capa.draw_circle(ph, r_h, col_h)

	# Sprite principal del vehículo
	var dst := Rect2(-p_pies * k, Vector2(cw, ch) * k)
	capa.draw_texture_rect_region(VEHICULOS_TEX, dst, src, tinta)

	# Animaciones vivas por vehículo
	var s_u := altura_defensor / 195.0
	if es_heli:
		# Palas de rotor principal girando a alta velocidad + estela
		var pr: Vector2 = loc.call("rotor") + Vector2(0.0, -2.0 * s_u)
		var ancho_pala := 118.0 * s_u
		var giro := sin(t * 42.0)
		var w_act := maxf(18.0 * s_u, absf(giro) * ancho_pala)
		capa.draw_rect(Rect2(pr.x - ancho_pala, pr.y - 2.5 * s_u, ancho_pala * 2.0, 5.0 * s_u), Color(0.82, 0.90, 0.98, 0.24))
		capa.draw_rect(Rect2(pr.x - w_act, pr.y - 3.0 * s_u, w_act * 2.0, 5.5 * s_u), Color("0d121c"))
		capa.draw_rect(Rect2(pr.x - w_act + 2.0 * s_u, pr.y - 2.0 * s_u, maxf(2.0, w_act * 2.0 - 4.0 * s_u), 2.5 * s_u), Color("ffb84d") if es_inf else Color("dce8f2"))
		# Rotor de cola girando
		var pc: Vector2 = loc.call("cola")
		var r_cola := 16.0 * s_u
		var ang_c := t * 32.0
		capa.draw_circle(pc, r_cola, Color(0.75, 0.84, 0.92, 0.20))
		for bi in 2:
			var v := Vector2.from_angle(ang_c + float(bi) * PI * 0.5) * r_cola
			capa.draw_line(pc - v, pc + v, Color("ff7838") if es_inf else Color("d0dde8"), 2.6 * s_u)
		# Brillo de propulsor / cohete en Infernal
		if es_inf and not reducido:
			var psec: Vector2 = loc.call("secundario")
			capa.draw_circle(psec + Vector2(-14.0 * s_u, 0.0), (5.0 + 2.0 * sin(t * 24.0)) * s_u, Color(1.0, 0.50, 0.14, 0.55))
	else:
		# Orugas animadas (brillos rodantes sobre la cadena inferior)
		if not reducido and muerte < 0.0:
			var fase_o := fposmod(t * 6.0, 1.0)
			for oi in 6:
				var ox := (-74.0 + float(oi) * 28.0 + fase_o * 14.0) * s_u
				capa.draw_rect(Rect2(ox, -9.0 * s_u, 6.0 * s_u, 3.0 * s_u), Color("ff9d42aa") if es_inf else Color("c8d4e088"))

	capa.draw_set_transform_matrix(Transform2D.IDENTITY)

	if mostrar_guias:
		var pts: Dictionary = info.puntos
		for nom in pts:
			var p_m: Vector2 = pts[nom]
			var c_a: Color = COLOR_ANCLA.get(nom, Color.WHITE)
			capa.draw_line(p_m + Vector2(-8, 0), p_m + Vector2(8, 0), c_a, 2.0)
			capa.draw_line(p_m + Vector2(0, -8), p_m + Vector2(0, 8), c_a, 2.0)
			capa.draw_circle(p_m, 3.0, c_a)
	return info

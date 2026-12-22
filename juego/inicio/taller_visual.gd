extends Node2D
## Escaparate Visual Interactivo de Zona Cero (--taller).
## Permite inspeccionar y validar lote a lote todos los sprites, evoluciones, animaciones,
## iconos, portales, 24 lugares (Ruinas vs Reconstruido) y HUD antes y después de integrarlos.
## Controles: 1-6 pestañas · ←/→ cambiar elemento · Espacio pausa · Z zoom · G guías/anclas · Esc salir.

const Art := preload("res://datos/manifiesto_arte.gd")
const Eq := preload("res://datos/equipo.gd")
const HabCl := preload("res://datos/habilidades_clases.gd")
const Mundo := preload("res://datos/campana_mundial.gd")
const Mando := preload("res://datos/mando.gd")
const Parapeto := preload("res://vista/parapeto.gd")
const DefEvo := preload("res://vista/defensor_evo.gd")
const UiEra := preload("res://vista/ui_era.gd")
const JefesVista := preload("res://vista/jefes_vista.gd")
const PortalesVista := preload("res://vista/portales_vista.gd")
const VfxCombate := preload("res://vista/vfx_combate.gd")

const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const NEGRO := Color("08111c")
const PANEL := Color("0f1d2e")
const BORDE := Color("3b5870")
const ORO := Color("ffbf54")
const CIELO := Color("72dcff")
const VERDE := Color("84e7bf")
const PAPEL := Color("fff3db")
const NUBE := Color("a8bfce")
const ROJO := Color("ff7966")

const TABS := [
	"1 · Defensores y Evoluciones",
	"2 · Horda y VFX",
	"3 · 10 Jefes y Minijefes",
	"4 · Iconos Equipo y H",
	"5 · 12 Portales y 24 Lugares",
	"6 · Taller, Rangos y Eras",
]

var tab := 0
var clase_idx := 0
var evo_idx := 0
var veh_modo := 0 # 0=Infantería, 1=Vehículo Base, 2=Vehículo Infernal ★ (en Francotiradora y Comando)
var def_pose := 0 # 0=Guardia, 1=Disparo, 2=Recarga, 3=Caída
var comps_activos := {"arma1": true, "punteria": true, "combo": true}
var horda_modo := 0 # 0=Marcha 4f, 1=Ataque, 2=Daño/Escudo, 3=Caída/Muerte
var horda_vfx := false
var jefe_modo := 0 # 0=Marcha 4f, 1=Telegrafía, 2=Ataque, 3=Fase 3 Furia, 4=Derrota
var jefe_grupo := 0 # 0=4 Jefes Regionales, 1=6 Minijefes (Z04-Z11)
var region_viaje := 1
var era_ui := 0
var mostrar_libre := false
var portales_sellados := false
var tab5_modo := 0 # 0=12 Portales + 24 Lugares, 1=Barricadas 4x4 + Laterales
var pausa := false
var zoom_2x := false
var guias := true
var lento := false
var _tiempo := 0.0
var _tex := {}

func _t(ruta: String) -> Texture2D:
	if not _tex.has(ruta):
		_tex[ruta] = load(ruta)
	return _tex[ruta]

func _ready() -> void:
	name = "TallerVisual"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	get_window().title = "Zona Cero · Escaparate Visual (--taller)"
	queue_redraw()

func _process(delta: float) -> void:
	if not pausa:
		_tiempo += delta * (0.25 if lento else 1.0)
		if tab in [0, 1, 2]:
			queue_redraw()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode >= KEY_1 and e.keycode <= KEY_6:
			tab = e.keycode - KEY_1
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		match e.keycode:
			KEY_LEFT:
				if tab == 0: evo_idx = (evo_idx + Art.EVOLUCIONES.size() - 1) % Art.EVOLUCIONES.size()
				elif tab == 2: jefe_modo = (jefe_modo + 4) % 5
				elif tab == 3: clase_idx = (clase_idx + 5) % 6
				elif tab == 4: region_viaje = (region_viaje + 3) % 4
				elif tab == 5: era_ui = (era_ui + 3) % 4
				queue_redraw()
			KEY_RIGHT:
				if tab == 0: evo_idx = (evo_idx + 1) % Art.EVOLUCIONES.size()
				elif tab == 2: jefe_modo = (jefe_modo + 1) % 5
				elif tab == 3: clase_idx = (clase_idx + 1) % 6
				elif tab == 4: region_viaje = (region_viaje + 1) % 4
				elif tab == 5: era_ui = (era_ui + 1) % 4
				queue_redraw()
			KEY_UP:
				if tab == 0: clase_idx = (clase_idx + 5) % 6
				elif tab == 2: jefe_grupo = 1 - jefe_grupo
				queue_redraw()
			KEY_DOWN:
				if tab == 0: clase_idx = (clase_idx + 1) % 6
				elif tab == 2: jefe_grupo = 1 - jefe_grupo
				queue_redraw()
			KEY_SPACE:
				pausa = not pausa
				queue_redraw()
			KEY_Z:
				zoom_2x = not zoom_2x
				queue_redraw()
			KEY_G:
				guias = not guias
				queue_redraw()
			KEY_V:
				lento = not lento
				queue_redraw()
			KEY_R:
				mostrar_libre = not mostrar_libre
				queue_redraw()
			KEY_S:
				if tab == 4:
					portales_sellados = not portales_sellados
					queue_redraw()
			KEY_ESCAPE:
				get_tree().quit()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = get_local_mouse_position()
		for i in TABS.size():
			if Rect2(20 + i * 260, 62, 252, 40).has_point(pos):
				tab = i
				queue_redraw()
				return
		if Rect2(1418, 12, 162, 40).has_point(pos):
			get_tree().quit()
			return
		# Controles específicos por pestaña
		if tab == 0:
			for ci in 6:
				if Rect2(32 + ci * 150, 124, 142, 38).has_point(pos):
					clase_idx = ci
					if clase_idx < 4:
						veh_modo = 0
					queue_redraw()
					return
			for ei in Art.EVOLUCIONES.size():
				if Rect2(32, 182 + ei * 56, 260, 48).has_point(pos):
					evo_idx = ei
					veh_modo = 0
					queue_redraw()
					return
			if Rect2(950, 124, 92, 38).has_point(pos):
				pausa = not pausa
				queue_redraw()
				return
			if Rect2(1048, 124, 94, 38).has_point(pos):
				lento = not lento
				queue_redraw()
				return
			if Rect2(1150, 124, 140, 38).has_point(pos):
				zoom_2x = not zoom_2x
				queue_redraw()
				return
			if Rect2(1300, 124, 140, 38).has_point(pos):
				guias = not guias
				queue_redraw()
				return
			# Botones de pose en la base del visor central
			for pi in 4:
				if Rect2(334 + pi * 196, 782, 186, 36).has_point(pos):
					def_pose = pi
					queue_redraw()
					return
			# Clic sobre cualquiera de los 8 complementos del panel derecho para activar/desactivar en vivo
			for ci_p in 8:
				var cx := 1172.0 + float(ci_p % 2) * 194.0
				var cy := 376.0 + float(ci_p / 2) * 62.0
				if Rect2(cx, cy, 186, 54).has_point(pos):
					var k_c: String = DefEvo.ORDEN_COMP[ci_p]
					comps_activos[k_c] = not bool(comps_activos.get(k_c, false))
					queue_redraw()
					return
			if Rect2(1172, 628, 186, 32).has_point(pos):
				for k_c in DefEvo.ORDEN_COMP:
					comps_activos[k_c] = true
				queue_redraw()
				return
			if Rect2(1366, 628, 186, 32).has_point(pos):
				comps_activos.clear()
				queue_redraw()
				return
			# Clic en tarjetas de Vehículo Clímax (Base / Infernal ★) para probar Helicóptero / Tanque en vivo
			for vi in 2:
				if Rect2(1170 + vi * 198, 686, 188, 126).has_point(pos):
					if clase_idx < 4:
						clase_idx = 4
					veh_modo = 0 if veh_modo == vi + 1 else (vi + 1)
					queue_redraw()
					return
		elif tab in [1, 2]:
			if Rect2(32, 124, 150, 38).has_point(pos):
				pausa = not pausa
				queue_redraw()
				return
			if Rect2(194, 124, 170, 38).has_point(pos):
				lento = not lento
				queue_redraw()
				return
			if Rect2(376, 124, 150, 38).has_point(pos):
				zoom_2x = not zoom_2x
				queue_redraw()
				return
			if Rect2(538, 124, 160, 38).has_point(pos):
				guias = not guias
				queue_redraw()
				return
			if tab == 1:
				for mi in 4:
					if Rect2(720 + mi * 158, 124, 150, 38).has_point(pos):
						horda_modo = mi
						horda_vfx = false
						queue_redraw()
						return
				if Rect2(1360, 124, 208, 38).has_point(pos):
					horda_vfx = not horda_vfx
					queue_redraw()
					return
			elif tab == 2:
				if Rect2(560, 124, 210, 38).has_point(pos):
					jefe_grupo = 1 - jefe_grupo
					queue_redraw()
					return
				for jmi in 5:
					if Rect2(782 + jmi * 158, 124, 150, 38).has_point(pos):
						jefe_modo = jmi
						queue_redraw()
						return
		elif tab == 3:
			for ci in 6:
				if Rect2(32 + ci * 158, 124, 150, 38).has_point(pos):
					clase_idx = ci
					queue_redraw()
					return
		elif tab == 4:
			for ri in 4:
				if Rect2(32 + ri * 170, 124, 160, 38).has_point(pos):
					region_viaje = ri
					queue_redraw()
					return
			if Rect2(724, 124, 224, 38).has_point(pos):
				portales_sellados = not portales_sellados
				queue_redraw()
				return
			if Rect2(958, 124, 250, 38).has_point(pos):
				mostrar_libre = not mostrar_libre
				queue_redraw()
				return
			if Rect2(1218, 124, 260, 38).has_point(pos):
				tab5_modo = 1 - tab5_modo
				queue_redraw()
				return
		elif tab == 5:
			for ei in 4:
				if Rect2(32 + ei * 190, 124, 180, 38).has_point(pos):
					era_ui = ei
					queue_redraw()
					return

func _txt(s: String, x: float, y: float, tam: int, col: Color, f: Font = TEXTO, w: float = -1.0, cen := false) -> void:
	var sz := tam
	if w > 0.0:
		while sz > 10 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
			sz -= 1
	draw_string(f, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER if cen else HORIZONTAL_ALIGNMENT_LEFT, w, sz, col)

func _btn(r: Rect2, label: String, act: bool, col := ORO) -> void:
	draw_rect(r, col if act else Color("142638"))
	draw_rect(r, PAPEL if act else BORDE, false, 2.0 if act else 1.5)
	_txt(label, r.position.x + 6, r.position.y + r.size.y * 0.66, 16, NEGRO if act else PAPEL, TEXTO, r.size.x - 12, true)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1600, 900), NEGRO)
	# Cabecera fija
	draw_rect(Rect2(0, 0, 1600, 110), Color("0b1725"))
	draw_rect(Rect2(0, 108, 1600, 2), ORO)
	_txt("ZONA CERO · ESCAPARATE VISUAL Y VALIDACIÓN DE SPRITES (--taller)", 24, 42, 34, ORO, TITULO, 1020)
	_txt("Fase 0–9 · 100 % Plan Visual OK", 1070, 38, 15, VERDE, MONO, 330, true)
	_btn(Rect2(1418, 12, 162, 40), "Salir (Esc)", false, ROJO)
	for i in TABS.size():
		_btn(Rect2(20 + i * 260, 62, 252, 40), TABS[i], tab == i, ORO)

	match tab:
		0: _draw_defensores()
		1: _draw_horda()
		2: _draw_jefes()
		3: _draw_iconos()
		4: _draw_portales_viaje()
		5: _draw_taller_hud()

	draw_rect(Rect2(0, 862, 1600, 38), Color("0a1522"))
	draw_rect(Rect2(0, 862, 1600, 2), BORDE)
	_txt("Teclas: 1–6 Pestañas · ←/→/↑/↓ Navegar · Espacio Pausa · V Cámara lenta · Z Zoom 2× · G Guías de anclaje · R Ruinas/Reconstruido · Esc Salir", 20, 886, 14, NUBE, MONO, 1560, true)

func _draw_defensores() -> void:
	var cl_id: String = Eq.CLASES[clase_idx]
	for ci in 6:
		_btn(Rect2(32 + ci * 150, 124, 142, 38), Eq.NOMBRES[Eq.CLASES[ci]], ci == clase_idx, ORO)
	_btn(Rect2(950, 124, 92, 38), "Play" if pausa else "Pausa", pausa, ORO)
	_btn(Rect2(1048, 124, 94, 38), "0,25×" if lento else "1×", lento, CIELO)
	_btn(Rect2(1150, 124, 140, 38), "Zoom: 2×" if zoom_2x else "Zoom: 1×", zoom_2x, CIELO)
	_btn(Rect2(1300, 124, 140, 38), "Guías: ON" if guias else "Guías: OFF", guias, VERDE)

	# Lista vertical de las 8 evoluciones
	for ei in Art.EVOLUCIONES.size():
		var ev: Dictionary = Art.EVOLUCIONES[ei]
		_btn(Rect2(32, 182 + ei * 56, 260, 48), "%d · %s" % [ei + 1, str(ev.nombre)], ei == evo_idx, ORO)

	# Escenario de validación con fondo del Taller
	var caja := Rect2(316, 182, 820, 650)
	draw_texture_rect(_t(Art.TALLER_FONDO), caja, false, Color(0.52, 0.55, 0.62, 1.0))
	draw_rect(caja, BORDE, false, 2.0)

	var suelo_y := 676.0
	if guias:
		draw_line(Vector2(caja.position.x + 20, suelo_y), Vector2(caja.end.x - 20, suelo_y), Color("84e7bfaa"), 2.0)
		_txt("LÍNEA BASE DE PIES (Y fija) · Cruces = anclas JSON verificadas", caja.position.x + 28, suelo_y + 20, 13, VERDE, MONO)

	var h_spr := 330.0 if zoom_2x else 228.0
	# Referencia izquierda (Voluntario Base sin complementos)
	DefEvo.dibujar(self, "voluntario", "base", Vector2(465.0, suelo_y), h_spr, [], 9.0, false, 0.75, _tiempo, 9.0, -1.0, Color(0.92, 0.95, 1.0), 0.0, false, false, false)
	_txt("Referencia · Voluntario Base", 345.0, suelo_y + 42, 14, NUBE, MONO, 240.0, true)

	# Personaje principal a la derecha: Fase 3 completa (DefEvo + complementos + pose viva) o vista previa para clases 2..5
	var ev_sel: Dictionary = Art.EVOLUCIONES[evo_idx]
	var evo_id: String = str(ev_sel.id)
	var lista_comps: Array = []
	for k_c in DefEvo.ORDEN_COMP:
		if bool(comps_activos.get(k_c, false)):
			lista_comps.append(k_c)

	var ciclo := fmod(_tiempo, 1.2)
	var tiro_s := fmod(_tiempo, 0.42) if def_pose == 1 else (ciclo if def_pose == 2 else 9.0)
	var rec_s := def_pose == 2
	var muer_s := fmod(_tiempo, 1.4) if def_pose == 3 else -1.0
	var fog_s := (1.0 - smoothstep(0.0, 0.11, tiro_s)) if def_pose == 1 else 0.0

	if clase_idx in [4, 5] and veh_modo > 0:
		var veh_id := ("heli_" if clase_idx == 4 else "tanque_") + ("base" if veh_modo == 1 else "infernal")
		var v_pie := Vector2(835.0, suelo_y - (18.0 if clase_idx == 4 else 0.0))
		var v_alt := 260.0 if zoom_2x else 198.0
		var v_info := DefEvo.dibujar_vehiculo(self, veh_id, v_pie, v_alt, tiro_s, _tiempo, 9.0, muer_s, Color.WHITE, fog_s, false, guias)
		if def_pose == 1 and fog_s > 0.05:
			var pb_v: Vector2 = v_info.boca
			var dir_v: Vector2 = v_info.dir
			var k_fv := (32.0 if zoom_2x else 24.0) * fog_s
			draw_circle(pb_v, k_fv * 1.3, Color(1.0, 0.55, 0.16, 0.42 * fog_s))
			draw_circle(pb_v + dir_v * (k_fv * 0.4), k_fv * 0.72, Color(1.0, 0.94, 0.65, 0.95 * fog_s))
			draw_line(pb_v, pb_v + dir_v * (k_fv * 2.4), Color(1.0, 0.88, 0.45, 0.9 * fog_s), 4.0)
		var v_nom := ("Helicóptero" if clase_idx == 4 else "Tanque") + (" Base" if veh_modo == 1 else " Dragón Infernal ★")
		_txt("%s · %s (Animado · Fase 5 ✓)" % [Eq.NOMBRES[cl_id], v_nom], 590.0, suelo_y + 42, 16, ORO, TEXTO, 500.0, true)
	elif DefEvo.soporta_clase(cl_id):
		var ancla_info := DefEvo.dibujar(self, cl_id, evo_id, Vector2(840.0, suelo_y), h_spr, lista_comps,
			tiro_s, rec_s, 1.2, _tiempo, 9.0, muer_s, Color.WHITE, fog_s, false, evo_id == "solar", guias)
		if def_pose == 1 and fog_s > 0.05:
			var pb: Vector2 = ancla_info.boca
			var dir: Vector2 = ancla_info.dir
			var k_f := (24.0 if zoom_2x else 17.0) * fog_s
			draw_circle(pb, k_f * 1.15, Color(1.0, 0.65, 0.2, 0.35 * fog_s))
			draw_circle(pb + dir * (k_f * 0.4), k_f * 0.65, Color(1.0, 0.94, 0.65, 0.9 * fog_s))
			draw_line(pb, pb + dir * (k_f * 2.1), Color(1.0, 0.92, 0.55, 0.85 * fog_s), 3.0)
		var f_num := 3 if clase_idx < 2 else (4 if clase_idx < 4 else 5)
		_txt("%s · %s (%d complementos activos · Fase %d ✓)" % [Eq.NOMBRES[cl_id], str(ev_sel.nombre), lista_comps.size(), f_num], 590.0, suelo_y + 42, 16, ORO, TEXTO, 500.0, true)
	else:
		var tex_ev := _t(ev_sel.ruta)
		var src_ev := Art.rect_celda(tex_ev, clase_idx % 3, clase_idx / 3, 3, 2)
		var r_ev := Rect2(840.0 - h_spr * 0.5, suelo_y - h_spr, h_spr, h_spr)
		draw_texture_rect_region(tex_ev, r_ev, src_ev)
		if guias:
			draw_rect(r_ev, Color("72dcff66"), false, 1.5)
		_txt("%s · %s (Complementos en Fase %d)" % [Eq.NOMBRES[cl_id], str(ev_sel.nombre), 4 if clase_idx in [2, 3] else 5], 590.0, suelo_y + 42, 16, ORO, TEXTO, 500.0, true)
	_txt(str(ev_sel.desc), caja.position.x + 24, caja.position.y + 34, 18, PAPEL, TEXTO, caja.size.x - 48)

	# Selector de Pose viva abajo del escenario central
	var poses_lbl := ["Guardia", "Disparo + Fogonazo", "Recarga", "Caída / Muerte"]
	for pi in 4:
		_btn(Rect2(334 + pi * 196, 782, 186, 36), poses_lbl[pi], def_pose == pi, ROJO if pi == 3 else (CIELO if pi == 2 else ORO))

	# Panel derecho: Banner + 8 complementos clickeables en vivo + Vehículos clímax
	var der := Rect2(1154, 182, 418, 650)
	draw_rect(der, PANEL)
	draw_rect(der, BORDE, false, 2.0)
	var ban := _t(Art.BANNERS_EQUIPO[cl_id])
	draw_texture_rect(ban, Rect2(der.position.x + 16, der.position.y + 14, 386, 140), false)
	draw_rect(Rect2(der.position.x + 16, der.position.y + 14, 386, 140), ORO, false, 1.5)
	_txt("COMPLEMENTOS (CLIC PARA PROBAR EN VIVO)" if DefEvo.soporta_clase(cl_id) else "COMPLEMENTOS DE %s (7 + COMBO)" % Eq.NOMBRES[cl_id].to_upper(), der.position.x + 16, der.position.y + 180, 14, VERDE if DefEvo.soporta_clase(cl_id) else CIELO, MONO, 386)
	var eq_tex := _t(Art.ICONOS_EQUIPO)
	var kit: Dictionary = Eq.KITS[cl_id]
	for pi in 8:
		var cx := der.position.x + 18.0 + float(pi % 2) * 194.0
		var cy := der.position.y + 194.0 + float(pi / 2) * 62.0
		var k_c: String = DefEvo.ORDEN_COMP[pi]
		var on_c := DefEvo.soporta_clase(cl_id) and bool(comps_activos.get(k_c, false))
		draw_rect(Rect2(cx, cy, 186, 54), Color("1f3b4d") if on_c else Color("15283a"))
		draw_rect(Rect2(cx, cy, 186, 54), VERDE if on_c else (ORO if pi == 7 else BORDE), false, 2.0 if on_c else 1.5)
		draw_texture_rect_region(eq_tex, Rect2(cx + 4, cy + 5, 44, 44), Art.rect_equipo(clase_idx, pi))
		var nom_p := "◆ " + str(Eq.COMBOS[cl_id].nombre) if pi == 7 else str(kit[Eq.PIEZAS[pi]].nombre)
		_txt(nom_p, cx + 54, cy + 25, 13, ORO if pi == 7 else PAPEL, TEXTO, 126)
		if DefEvo.soporta_clase(cl_id):
			_txt("ACTIVO ✓" if on_c else "inactivo", cx + 54, cy + 44, 11, VERDE if on_c else NUBE, MONO, 126)
	_btn(Rect2(1172, 628, 186, 32), "Activar todos (8)", false, VERDE)
	_btn(Rect2(1366, 628, 186, 32), "Limpiar complementos", false, ROJO)

	# Miniatura clickeable de Vehículos clímax abajo (Helicóptero / Tanque)
	_txt("VEHÍCULOS CLÍMAX (CLIC PARA PROBAR EN VIVO)" if clase_idx in [4, 5] else "VEHÍCULOS CLÍMAX (Clic abre Helicóptero / Tanque)", der.position.x + 16, der.position.y + 494, 12, VERDE if clase_idx in [4, 5] else ORO, MONO, 386)
	var v_tex := _t(Art.VEHICULOS)
	var v_row := 1 if cl_id == "comando" else 0
	for vi in 2:
		var vr := Rect2(der.position.x + 16 + vi * 198, der.position.y + 504, 188, 126)
		var v_act := clase_idx in [4, 5] and veh_modo == vi + 1
		draw_rect(vr, Color("1f3b4d") if v_act else Color("0a1521"))
		draw_texture_rect_region(v_tex, vr.grow(-6), Art.rect_celda(v_tex, vi, v_row, 2, 2))
		draw_rect(vr, VERDE if v_act else (ORO if vi == 1 else BORDE), false, 2.5 if v_act else 1.5)
		var v_lbl := ("Base ✓" if v_act else "Base") if vi == 0 else ("Infernal ★ ✓" if v_act else "Infernal ★")
		_txt(v_lbl, vr.position.x + 4, vr.end.y - 6, 12, VERDE if v_act else (ORO if vi == 1 else NUBE), MONO, vr.size.x - 8, true)

func _draw_horda() -> void:
	_btn(Rect2(32, 124, 150, 38), "Reanudar" if pausa else "Pausa (Esp)", pausa, ORO)
	_btn(Rect2(194, 124, 170, 38), "Lento 0,25×" if lento else "Normal 1× (V)", lento, CIELO)
	_btn(Rect2(376, 124, 150, 38), "Escala 2×" if zoom_2x else "Escala 1× (Z)", zoom_2x, VERDE)
	_btn(Rect2(538, 124, 160, 38), "Guías: ON" if guias else "Guías: OFF", guias, ORO)
	var modos_h := ["Marcha (4f)", "Ataque (2f)", "Daño / Escudo", "Caída / Muerte"]
	for mi in 4:
		_btn(Rect2(720 + mi * 158, 124, 150, 38), modos_h[mi], (not horda_vfx) and horda_modo == mi, ROJO if mi == 3 else (CIELO if mi == 2 else ORO))
	_btn(Rect2(1360, 124, 208, 38), "Vista: Hoja VFX ✓" if horda_vfx else "Ver VFX Combate (32f)", horda_vfx, VERDE)

	if horda_vfx:
		UiEra.panel(self, Rect2(32, 180, 1536, 656), era_ui, UiEra.PRINCIPAL, 12.0)
		_txt("HOJA VFX DE COMBATE UNIFICADA (vfx_combate.png · 32 celdas pixel-art 64×64 en vivo)", 56, 214, 24, ORO, TITULO, 1480)
		var u_cyc := fmod(_tiempo * 1.15, 1.0)
		var demos := [
			["Fogonazos (6 clases)", "F0 · cols 0–5"],
			["Chispa Blindado (2f)", "F0 · cols 6–7"],
			["Explosión + Onda (6f)", "F1 · cols 0–7"],
			["Llama Napalm (4f)", "F2 · cols 0–3"],
			["Ácido y Charco (4f)", "F2 · cols 4–7"],
			["Subida de Nivel (4f)", "F3 · cols 0–3"],
			["Sellado de Foco (4f)", "F3 · cols 4–7"],
		]
		for di in 7:
			var rx := 52.0 + float(di) * 214.0
			UiEra.panel(self, Rect2(rx, 234, 204, 236), era_ui, UiEra.SECUNDARIA, 8.0)
			var cen := Vector2(rx + 102.0, 344.0)
			match di:
				0: VfxCombate.fogonazo(self, cen + Vector2(-28, 0), int(floor(_tiempo * 3.0)) % 6, 96.0)
				1: VfxCombate.chispa_escudo(self, cen, u_cyc, 96.0)
				2: VfxCombate.explosion(self, cen, u_cyc, 136.0)
				3: VfxCombate.llama_napalm(self, cen + Vector2(0, 44), _tiempo, 108.0)
				4:
					VfxCombate.acido(self, cen + Vector2(0, -28), _tiempo, 66.0, false)
					VfxCombate.acido(self, cen + Vector2(0, 38), _tiempo, 88.0, true)
				5: VfxCombate.subida_nivel(self, cen, u_cyc, 120.0)
				6: VfxCombate.sello_destello(self, cen, u_cyc, 120.0)
			_txt(str(demos[di][0]), rx + 6, 434, 14, PAPEL, TEXTO, 192, true)
			_txt(str(demos[di][1]), rx + 6, 456, 11, CIELO, MONO, 192, true)
		_txt("ATLAS COMPLETO vfx_combate.png (512×256 · 8 columnas × 4 filas)", 56, 502, 16, VERDE, MONO, 1480)
		var vfx_t := _t(Art.VFX_COMBATE)
		var nom_f := ["F0 · Fogonazos + Escudo", "F1 · Explosión + Onda", "F2 · Napalm + Ácido", "F3 · Nivel + Sellado"]
		for fy in 4:
			var ry := 516.0 + float(fy) * 76.0
			_txt(nom_f[fy], 56, ry + 42, 14, ORO, MONO, 230)
			for fx in 8:
				var rx := 304.0 + float(fx) * 154.0
				draw_rect(Rect2(rx, ry, 144, 68), Color("0b1521"))
				draw_texture_rect_region(vfx_t, Rect2(rx + 42, ry + 4, 60, 60), Art.rect_celda(vfx_t, fx, fy, 8, 4))
				draw_rect(Rect2(rx, ry, 144, 68), BORDE, false, 1.0)
		return

	var frame := int(floor(_tiempo * 7.0)) % 4
	var tex_z := _t("res://arte/zombis.png")
	var tex_caida := _t("res://arte/caidas.png")
	var tex_esp := _t(Art.ESPECIALES)
	var items := [
		{"nom": "Caminante (Ref.)", "tex": tex_z, "acc": tex_caida, "fila": 0, "cols": 4, "filas": 4, "h": 190.0, "est": "4f marcha + 6 estados anatómicos + 4f caída OK"},
		{"nom": "Corredor", "tex": tex_esp, "acc": _t(Art.ACC_CORREDOR), "fila": 0, "cols": 4, "filas": 3, "h": 182.0, "est": "8f completos: 4f sprint + 2f zarpazo + recoil + caída ✓"},
		{"nom": "Blindado", "tex": tex_esp, "acc": _t(Art.ACC_BLINDADO), "fila": 1, "cols": 4, "filas": 3, "h": 210.0, "est": "8f completos: 4f marcha + embestida + escudo roto + caída ✓"},
		{"nom": "Mutante", "tex": tex_esp, "acc": _t(Art.ACC_MUTANTE), "fila": 2, "cols": 4, "filas": 3, "h": 250.0, "est": "8f completos: 4f zancada + 2f golpe + colapso + cadáver ✓"},
	]
	var suelo := 612.0
	draw_rect(Rect2(32, 184, 1536, 650), Color("101b29"))
	draw_rect(Rect2(32, 184, 1536, 650), BORDE, false, 2.0)
	if guias:
		draw_line(Vector2(52, suelo), Vector2(1548, suelo), VERDE, 2.0)
	for i in items.size():
		var it: Dictionary = items[i]
		var cx := 224.0 + float(i) * 384.0
		var h: float = float(it.h) * (1.30 if zoom_2x else 1.0)
		var r := Rect2(cx - h * 0.5, suelo - h, h, h)
		var es_ref := i == 0
		if horda_modo == 0 or (es_ref and horda_modo < 3):
			draw_texture_rect_region(it.tex, r, Art.rect_celda(it.tex, frame, int(it.fila), int(it.cols), int(it.filas)))
		elif es_ref:
			draw_texture_rect_region(it.acc, r, Art.rect_celda(it.acc, frame, 0, 4, 4))
		else:
			var f_acc := (frame % 2) if horda_modo == 1 else ((1 if i == 2 else 2) if horda_modo == 2 else (2 + (frame / 2) % 2))
			draw_texture_rect_region(it.acc, r, Art.rect_celda(it.acc, f_acc, 0, 4, 1))
		if guias:
			draw_rect(r, Color("72dcff55"), false, 1.5)
		_txt("%s · %s" % [str(it.nom), modos_h[horda_modo]], cx - 175, suelo + 32, 21, ORO, TITULO, 350, true)
		_txt(str(it.est), cx - 175, suelo + 54, 12, VERDE if not es_ref else NUBE, TEXTO, 350, true)
		# Dos tiras de 4 fotogramas abajo: fila superior Marcha 4f, fila inferior Acciones/Muerte 4f
		for f_i in 4:
			var rf1 := Rect2(cx - 144.0 + float(f_i) * 74.0, suelo + 70.0, 66.0, 62.0)
			draw_rect(rf1, Color("1a2d40") if (horda_modo == 0 and f_i == frame) else Color("0b1520"))
			draw_texture_rect_region(it.tex, rf1.grow(-3), Art.rect_celda(it.tex, f_i, int(it.fila), int(it.cols), int(it.filas)))
			draw_rect(rf1, ORO if (horda_modo == 0 and f_i == frame) else BORDE, false, 1.5)

			var rf2 := Rect2(cx - 144.0 + float(f_i) * 74.0, suelo + 138.0, 66.0, 62.0)
			draw_rect(rf2, Color("2d1a26") if horda_modo > 0 else Color("0d1622"))
			draw_texture_rect_region(it.acc, rf2.grow(-3), Art.rect_celda(it.acc, f_i, 0, 4, 4 if es_ref else 1))
			draw_rect(rf2, ROJO if horda_modo == 3 else (CIELO if horda_modo > 0 else BORDE), false, 1.5)

func _draw_jefes() -> void:
	_btn(Rect2(32, 124, 126, 38), "Reanudar" if pausa else "Pausa", pausa, ORO)
	_btn(Rect2(166, 124, 134, 38), "0,25×" if lento else "1× (V)", lento, CIELO)
	_btn(Rect2(308, 124, 116, 38), "2×" if zoom_2x else "1× (Z)", zoom_2x, VERDE)
	_btn(Rect2(432, 124, 118, 38), "Guías: ON" if guias else "Guías: OFF", guias, ORO)
	_btn(Rect2(560, 124, 210, 38), "6 Minijefes (Z4–Z11)" if jefe_grupo == 1 else "4 Jefes Regionales", true, Color("c786ff") if jefe_grupo == 1 else ORO)
	var modos_j := ["Marcha 4f", "Telegrafía", "Ataque", "Fase 3 Furia", "Derrota"]
	var cols_mj := [VERDE, ORO, ROJO, Color("ff5cc8"), NUBE]
	for jmi in 5:
		_btn(Rect2(782 + jmi * 158, 124, 150, 38), modos_j[jmi], jefe_modo == jmi, cols_mj[jmi])

	var frame := int(floor(_tiempo * 5.0)) % 4
	var suelo := 612.0
	draw_rect(Rect2(32, 176, 1536, 666), Color("111422"))
	draw_rect(Rect2(32, 176, 1536, 666), BORDE, false, 2.0)
	if guias:
		draw_line(Vector2(52, suelo), Vector2(1548, suelo), ORO, 2.0)

	if jefe_grupo == 1:
		for mi in 6:
			var cx := 162.0 + float(mi) * 255.0
			var col_m: Color = JefesVista.MINI_COLORES[mi]
			var r_hud := Rect2(cx - 120.0, 192.0, 240.0, 68.0)
			UiEra.panel(self, r_hud, clampi(mi / 2 + 1, 0, 3), UiEra.PELIGRO, 8.0)
			JefesVista.dibujar_retrato_minijefe(self, Rect2(r_hud.position.x + 8.0, r_hud.position.y + 8.0, 52.0, 52.0), mi)
			_txt(JefesVista.MINI_NOMBRES[mi].to_upper(), r_hud.position.x + 66.0, r_hud.position.y + 28.0, 16, col_m, MONO, 166)
			_txt(JefesVista.MINI_REGIONES[mi], r_hud.position.x + 66.0, r_hud.position.y + 50.0, 12, NUBE, MONO, 166)
			var h_m := (248.0 if zoom_2x else 208.0) + (16.0 if mi >= 4 else 0.0)
			JefesVista.dibujar_minijefe(self, mi, Vector2(cx, suelo), h_m, 0.0, jefe_modo, _tiempo + float(mi) * 0.6, Color.WHITE, false)
			if guias:
				draw_rect(Rect2(cx - h_m * 0.56, suelo - h_m * 1.12, h_m * 1.12, h_m * 1.14), Color(col_m.r, col_m.g, col_m.b, 0.30), false, 1.5)
			_txt(JefesVista.MINI_NOMBRES[mi], cx - 120.0, suelo + 30.0, 19, ORO, TITULO, 240.0, true)
			_txt("Fase 9 · 4f + Retrato 64×64", cx - 120.0, suelo + 50.0, 11, VERDE, MONO, 240.0, true)
			var tex_m := JefesVista.tex_minijefe(mi)
			var act_c := 3 if jefe_modo == JefesVista.DERROTA else (2 if jefe_modo == JefesVista.ATAQUE else (1 if jefe_modo in [JefesVista.TELEGRAFIA, JefesVista.FASE] else 0))
			for f_i in 4:
				var rf := Rect2(cx - 114.0 + float(f_i) * 58.0, suelo + 70.0, 54.0, 54.0)
				draw_rect(rf, Color("29182c") if f_i == act_c else Color("0d1420"))
				draw_texture_rect_region(tex_m, rf.grow(-3), Art.rect_celda(tex_m, f_i, 0, 4, 1))
				draw_rect(rf, col_m if f_i == act_c else BORDE, false, 2.0 if f_i == act_c else 1.0)
		return

	var tex_j := _t(Art.JEFES)

	var etapa_vis := 2 if jefe_modo == JefesVista.FASE else (1 if jefe_modo == JefesVista.ATAQUE else 0)
	for i in 4:
		var cx := 224.0 + float(i) * 384.0
		var col_b: Color = JefesVista.COLORES[i]
		# Mini-barra de Jefe con Retrato 64x64 arriba de cada columna
		var r_hud := Rect2(cx - 178.0, 192.0, 356.0, 68.0)
		UiEra.panel(self, r_hud, i, UiEra.PELIGRO, 8.0)
		JefesVista.dibujar_retrato(self, Rect2(r_hud.position.x + 8.0, r_hud.position.y + 8.0, 52.0, 52.0), i)
		_txt("0%d · %s" % [i + 1, JefesVista.NOMBRES[i].to_upper()], r_hud.position.x + 68.0, r_hud.position.y + 27.0, 17, col_b, MONO, 174)
		_txt(JefesVista.REGIONES[i], r_hud.position.x + 242.0, r_hud.position.y + 26.0, 11, NUBE, MONO, 106, true)
		var hp_demo := 0.0 if jefe_modo == JefesVista.DERROTA else (0.28 if jefe_modo == JefesVista.FASE else (0.58 if jefe_modo == JefesVista.ATAQUE else 0.92))
		var r_bar := Rect2(r_hud.position.x + 68.0, r_hud.position.y + 39.0, 276.0, 16.0)
		draw_rect(r_bar, Color("190e1c"))
		draw_rect(Rect2(r_bar.position + Vector2(2, 2), Vector2((r_bar.size.x - 4.0) * hp_demo, 12.0)), col_b)
		for umb in [0.33, 0.66]:
			draw_rect(Rect2(r_bar.position.x + r_bar.size.x * umb - 1.0, r_bar.position.y, 2.0, r_bar.size.y), PAPEL)

		# Sprite animado completo del Jefe Regional (Marcha 4f o Acciones 4x1 + VFX)
		var h := (285.0 if zoom_2x else 242.0) + float(i) * 10.0
		var pie_j := Vector2(cx, suelo)
		JefesVista.dibujar(self, i, pie_j, h, 0.0, jefe_modo, frame, etapa_vis, _tiempo + float(i) * 0.7, Color.WHITE, false)
		if guias:
			draw_rect(Rect2(cx - h * 0.58, suelo - h * 1.15, h * 1.16, h * 1.18), Color(col_b.r, col_b.g, col_b.b, 0.32), false, 1.5)
		_txt("%s · %s" % [JefesVista.NOMBRES[i], modos_j[jefe_modo]], cx - 175, suelo + 30, 20, ORO, TITULO, 350, true)
		_txt("4f marcha + 4f acción/fases/derrota + retrato", cx - 175, suelo + 50, 11, VERDE, MONO, 350, true)

		# Dos tiras de 4 fotogramas abajo: arriba 4f Marcha, abajo 4f Acción/Fases/Derrota
		var acc_t := JefesVista.tex_acciones(i)
		for f_i in 4:
			var rf1 := Rect2(cx - 144.0 + float(f_i) * 74.0, suelo + 62.0, 68.0, 68.0)
			var act1 := jefe_modo == JefesVista.MARCHA and f_i == frame
			draw_rect(rf1, Color("29182c") if act1 else Color("0d1420"))
			draw_texture_rect_region(tex_j, rf1.grow(-4), Art.rect_celda(tex_j, f_i, i, 4, 4))
			draw_rect(rf1, ORO if act1 else BORDE, false, 2.0 if act1 else 1.0)

			var rf2 := Rect2(cx - 144.0 + float(f_i) * 74.0, suelo + 138.0, 68.0, 68.0)
			var act2 := jefe_modo > 0 and f_i == (jefe_modo - 1)
			draw_rect(rf2, Color("34192b") if act2 else Color("0d1420"))
			draw_texture_rect_region(acc_t, rf2.grow(-4), Art.rect_celda(acc_t, f_i, 0, 4, 1))
			draw_rect(rf2, col_b if act2 else BORDE, false, 2.0 if act2 else 1.0)

func _draw_iconos() -> void:
	for ci in 6:
		_btn(Rect2(32 + ci * 158, 124, 150, 38), Eq.NOMBRES[Eq.CLASES[ci]], ci == clase_idx, ORO)
	var cl_id: String = Eq.CLASES[clase_idx]

	# Izquierda: Equipo (8) + Especialidades (15)
	draw_rect(Rect2(32, 180, 754, 658), PANEL)
	draw_rect(Rect2(32, 180, 754, 658), BORDE, false, 2.0)
	_txt("EQUIPO DE %s (7 PIEZAS + COMBO)" % Eq.NOMBRES[cl_id].to_upper(), 50, 212, 22, ORO, TITULO, 700)
	var eq_tex := _t(Art.ICONOS_EQUIPO)
	var kit: Dictionary = Eq.KITS[cl_id]
	for pi in 8:
		var rx := 50.0 + float(pi % 4) * 182.0
		var ry := 228.0 + float(pi / 4) * 108.0
		draw_rect(Rect2(rx, ry, 172, 98), Color("16293c"))
		draw_rect(Rect2(rx, ry, 172, 98), ORO if pi == 7 else BORDE, false, 1.5)
		draw_texture_rect_region(eq_tex, Rect2(rx + 54, ry + 6, 64, 64), Art.rect_equipo(clase_idx, pi))
		var nom := "◆ " + str(Eq.COMBOS[cl_id].nombre) if pi == 7 else str(kit[Eq.PIEZAS[pi]].nombre)
		_txt(nom, rx + 6, ry + 88, 13, ORO if pi == 7 else PAPEL, TEXTO, 160, true)

	_txt("ESPECIALIDADES (RÁFAGA · PERFORANTE · NAPALM)", 50, 474, 22, CIELO, TITULO, 700)
	var esp_tex := _t(Art.ICONOS_ESPEC)
	for ri in 3:
		var rm: String = Eq.RAMAS_ESPEC[ri]
		var info: Dictionary = Eq.ESPECIALIDADES[rm]
		var by := 492.0 + float(ri) * 110.0
		draw_texture_rect(_t(Art.BANNERS_ESPEC[rm]), Rect2(50, by, 184, 92), false)
		draw_rect(Rect2(50, by, 184, 92), info.color, false, 2.0)
		for ni in 5:
			var nx := 248.0 + float(ni) * 104.0
			draw_rect(Rect2(nx, by, 96, 92), Color("132434"))
			draw_rect(Rect2(nx, by, 96, 92), info.color, false, 1.5)
			draw_texture_rect_region(esp_tex, Rect2(nx + 16, by + 6, 64, 64), Art.rect_espec(ri, ni))
			var n_nom := str(info.nombre) if ni == 0 else str(info.nodos[Eq.ORDEN_ESPEC[ni - 1]].nombre)
			_txt(n_nom, nx + 4, by + 84, 11, PAPEL, TEXTO, 88, true)

	# Derecha: Habilidades H (10 estrellas de las 5 clases avanzadas o 24 del Voluntario)
	draw_rect(Rect2(806, 180, 762, 658), PANEL)
	draw_rect(Rect2(806, 180, 762, 658), BORDE, false, 2.0)
	if clase_idx == 0:
		_txt("HABILIDADES H · VOLUNTARIO (24 ICONOS EN BIBLIOTECA)", 824, 212, 22, VERDE, TITULO, 720)
		var orden := preload("res://datos/voluntario.gd").ORDEN
		for idx in mini(orden.size(), 25):
			var nid: String = str(orden[idx])
			var rx := 824.0 + float(idx % 5) * 146.0
			var ry := 230.0 + float(idx / 5) * 116.0
			draw_rect(Rect2(rx, ry, 138, 106), Color("16293c"))
			draw_rect(Rect2(rx, ry, 138, 106), ORO if nid == "centinela" else BORDE, false, 1.5)
			var ruta_h := "res://arte/biblioteca/habilidades/%s.png" % nid
			if ResourceLoader.exists(ruta_h):
				draw_texture_rect(_t(ruta_h), Rect2(rx + 37, ry + 10, 64, 64), false)
			_txt(str(preload("res://datos/voluntario.gd").NODOS[nid][0]), rx + 4, ry + 94, 13, PAPEL, TEXTO, 130, true)
	else:
		var adv_i := clase_idx - 1
		var arb: Dictionary = HabCl.ARBOLES[cl_id]
		_txt("HABILIDADES H · %s (10 ESTRELLAS CON ICONOS REALES)" % str(arb.titulo).to_upper(), 824, 212, 22, VERDE, TITULO, 720)
		var hab_tex := _t(Art.ICONOS_HAB_CLASES)
		for ni in 10:
			var nd: Dictionary = arb.nodos[ni]
			var rx := 824.0 + float(ni % 2) * 366.0
			var ry := 232.0 + float(ni / 2) * 118.0
			draw_rect(Rect2(rx, ry, 354, 106), Color("16293c"))
			draw_rect(Rect2(rx, ry, 354, 106), HabCl.COLORES_RAMA[int(nd.rama)], false, 2.0)
			draw_texture_rect_region(hab_tex, Rect2(rx + 12, ry + 21, 64, 64), Art.rect_hab_clase(adv_i, ni))
			_txt(str(nd.nombre), rx + 88, ry + 40, 20, ORO if ni == 9 else PAPEL, TITULO, 254)
			_txt(str(nd.desc), rx + 88, ry + 68, 13, NUBE, TEXTO, 254)

func _draw_portales_viaje() -> void:
	for ri in 4:
		_btn(Rect2(32 + ri * 170, 124, 160, 38), str(Art.VIAJE_ATLAS[ri].region), ri == region_viaje, ORO)
	_btn(Rect2(724, 124, 224, 38), "Persiana: SELLADA ✓" if portales_sellados else "Persiana: ABIERTA (S)", portales_sellados, VERDE if portales_sellados else ROJO)
	_btn(Rect2(958, 124, 250, 38), "Lugares: RECONSTRUIDOS ✓" if mostrar_libre else "Lugares: EN RUINAS (R)", mostrar_libre, VERDE if mostrar_libre else ORO)
	_btn(Rect2(1218, 124, 260, 38), "Vista: Barricadas 4×4" if tab5_modo == 1 else "Ver Barricadas 4×4 + Lat.", tab5_modo == 1, CIELO)

	if tab5_modo == 1:
		# Matriz completa 4 Eras x 4 Estados de daño de Barricadas (100% / 65% / 30% / Brecha)
		UiEra.panel(self, Rect2(32, 180, 1536, 404), era_ui, UiEra.PRINCIPAL, 12.0)
		_txt("BARRICADAS · 4 ERAS × 4 ESTADOS DE DAÑO (parapetos.png · parapeto_operaciones.png · parapeto_mando.png)", 52, 210, 22, ORO, TITULO, 1490)
		var estados_b := [
			["100 % Entera", 1.0, VERDE],
			["65 % Dañada", 0.60, ORO],
			["30 % Crítica", 0.25, Color("ff9248")],
			["0 % Brecha", 0.0, ROJO],
		]
		for ei in 4:
			var era_b: Dictionary = Mando.ERAS[ei]
			var ry := 228.0 + float(ei) * 86.0
			_txt("%d · %s" % [ei + 1, str(era_b.nombre).to_upper()], 52, ry + 48, 19, era_b.color_acento, TITULO, 194)
			_txt("%d PV/tramo" % int(era_b.resistencia_base), 52, ry + 68, 12, NUBE, MONO, 194)
			for si in 4:
				var est_b: Array = estados_b[si]
				var rx := 260.0 + float(si) * 324.0
				UiEra.panel(self, Rect2(rx, ry, 310, 78), ei, UiEra.PELIGRO if si == 3 else UiEra.SECUNDARIA, 8.0)
				Parapeto.pintar_era(self, Vector2(rx + 84.0, ry + 70.0), Vector2(98.0, 62.0), float(est_b[1]), ei == 1, ei, 0.0)
				_txt(str(est_b[0]), rx + 144.0, ry + 42.0, 16, est_b[2], MONO, 158)
				_txt(str(era_b.material), rx + 144.0, ry + 62.0, 11, NUBE, TEXTO, 158)

		# 4 Pares de Edificios Laterales Regionales (laterales.png)
		UiEra.panel(self, Rect2(32, 598, 1536, 240), era_ui, UiEra.PRINCIPAL, 12.0)
		_txt("ARQUITECTURA LATERAL POR REGIÓN (laterales.png · Aldeas → Metrópolis)", 52, 628, 22, CIELO, TITULO, 1490)
		var l_tex := _t(Art.LATERALES)
		var l_tw := float(l_tex.get_width())
		var l_fh := float(l_tex.get_height()) / 4.0
		for ri in 4:
			var rx := 52.0 + float(ri) * 378.0
			var reg_l: Dictionary = Mundo.REGIONES[ri]
			UiEra.panel(self, Rect2(rx, 644, 362, 178), ri, UiEra.SECUNDARIA, 8.0)
			draw_texture_rect_region(l_tex, Rect2(rx + 10, 654, 158, 132), Rect2(0.0, float(ri) * l_fh, l_tw * 0.30, l_fh))
			draw_texture_rect_region(l_tex, Rect2(rx + 194, 654, 158, 132), Rect2(l_tw * 0.70, float(ri) * l_fh, l_tw * 0.30, l_fh))
			_txt("%s · Izq / Der" % str(reg_l.nombre).to_upper(), rx + 8, 812, 14, reg_l.color, MONO, 346, true)
		return

	# Izquierda: 12 Portales/Focos normalizados (portales_12.png) con persiana sellable en vivo
	UiEra.panel(self, Rect2(32, 180, 742, 658), era_ui, UiEra.PRINCIPAL, 12.0)
	_txt("LOS 12 PORTALES / FOCOS (portales_12.png · %s)" % ("PERSIANA SELLADA ✓" if portales_sellados else "ABIERTOS CON AMENAZA"), 48, 210, 22, VERDE if portales_sellados else ORO, TITULO, 710)
	var sell_v := 1.0 if portales_sellados else 0.0
	for fi in 12:
		var rx := 48.0 + float(fi % 3) * 238.0
		var ry := 228.0 + float(fi / 3) * 150.0
		draw_rect(Rect2(rx, ry, 226, 138), Color("0b1521"))
		PortalesVista.dibujar_portal(self, fi, Rect2(rx + 18, ry + 6, 190, 108), sell_v, 0.75, _tiempo)
		draw_rect(Rect2(rx, ry, 226, 138), VERDE if portales_sellados else BORDE, false, 1.5)
		_txt(PortalesVista.NOMBRES_FOCOS[fi], rx + 4, ry + 129, 12, VERDE if portales_sellados else PAPEL, MONO, 218, true)

	# Derecha: los 6 lugares de la región seleccionada (Ruinas vs Reconstruido)
	UiEra.panel(self, Rect2(790, 180, 778, 658), era_ui, UiEra.ACTIVA if mostrar_libre else UiEra.PRINCIPAL, 12.0)
	var v_info: Dictionary = Art.VIAJE_ATLAS[region_viaje]
	var v_tex := _t(v_info.libre if mostrar_libre else v_info.ruinas)
	_txt("6 LUGARES DE %s · %s" % [str(v_info.region).to_upper(), "RECONSTRUIDOS ✓" if mostrar_libre else "EN RUINAS"], 810, 210, 22, VERDE if mostrar_libre else ORO, TITULO, 740)
	for li in 6:
		var zi := region_viaje * 3 + (li / 2)
		var l_nom: String = str(Mundo.ZONAS[zi].lugares[li % 2])
		var ry := 228.0 + float(li) * 99.0
		draw_texture_rect_region(v_tex, Rect2(810, ry, 500, 88), Art.rect_lugar_viaje(v_tex, li))
		draw_rect(Rect2(810, ry, 500, 88), VERDE if mostrar_libre else BORDE, false, 1.5)
		_txt("Z%02d · %s" % [zi + 1, str(Mundo.ZONAS[zi].nombre)], 1324, ry + 34, 14, CIELO, MONO, 232)
		_txt(l_nom, 1324, ry + 62, 20, PAPEL, TITULO, 232)

func _draw_taller_hud() -> void:
	# Selector interactivo de Skin 9-slice por Era (Fase 6)
	for ei in 4:
		var era_b: Dictionary = Mando.ERAS[ei]
		_btn(Rect2(32 + ei * 190, 124, 180, 38), "Era %d · %s" % [ei + 1, str(era_b.nombre)], era_ui == ei, era_b.color_acento)
	_txt("Skin 9-slice activo: %s  (←/→ o clic para cambiar)" % str(Mando.ERAS[era_ui].nombre).to_upper(), 810, 149, 15, Mando.ERAS[era_ui].color_acento, MONO, 750)

	# Arriba izquierda: 4 Variantes 9-Slice + 8 Galones + Componente
	UiEra.panel(self, Rect2(32, 174, 748, 232), era_ui, UiEra.PRINCIPAL, 12.0)
	_txt("9-SLICE POR ERA (marcos_eras.png) · 8 GALONES Y DIVISAS", 50, 202, 22, ORO, TITULO, 710)
	var nom_var := ["Principal", "Secundaria", "Activa", "Peligro"]
	for vi in 4:
		var rv := Rect2(50 + vi * 116, 214, 108, 44)
		UiEra.panel(self, rv, era_ui, vi, 8.0)
		_txt(nom_var[vi], rv.position.x + 4, rv.position.y + 28, 13, PAPEL, MONO, 100, true)
	var g_tex := _t(Art.GALONES)
	for gi in 8:
		var rx := 50.0 + float(gi) * 60.0
		UiEra.panel(self, Rect2(rx, 268, 56, 76), era_ui, UiEra.SECUNDARIA, 6.0)
		draw_texture_rect_region(g_tex, Rect2(rx + 6, 274, 44, 44), Art.rect_galon(g_tex, gi))
		_txt(str(Mando.RANGOS[gi].insignia), rx + 2, 336, 11, PAPEL, MONO, 52, true)
	_txt("8 Galones de Rango (Recluta → Mariscal) · Divisas:", 50, 386, 14, NUBE, TEXTO, 470)
	UiEra.panel(self, Rect2(540, 214, 224, 176), era_ui, UiEra.SECUNDARIA, 10.0)
	draw_texture_rect(_t(Art.COMPONENTE), Rect2(558, 226, 56, 56), false)
	_txt("Comp.", 552, 298, 13, CIELO, MONO, 68, true)
	UiEra.icono_merito(self, Rect2(626, 226, 56, 56))
	_txt("Mérito", 620, 298, 13, VERDE, MONO, 68, true)
	UiEra.icono_xp(self, Rect2(694, 226, 56, 56))
	_txt("XP", 690, 298, 13, ORO, MONO, 64, true)
	_txt("Obras · Estrellas · Nivel", 548, 338, 13, NUBE, TEXTO, 208, true)
	_txt("crecimiento_f6.png", 548, 366, 12, CIELO, MONO, 208, true)

	# Arriba derecha: 6 Obras + 4 Doctrinas + 5 Estrellas + 3 Eventos de Oleada (crecimiento_f6.png)
	UiEra.panel(self, Rect2(800, 174, 768, 232), era_ui, UiEra.PRINCIPAL, 12.0)
	_txt("CRECIMIENTO, CONSTELACIÓN Y EVENTOS DE OLEADA (crecimiento_f6.png · 20 iconos)", 818, 202, 22, VERDE, TITULO, 732)
	var lab_f0 := ["Estacas", "Taller", "Almacén", "Puesto", "Operac.", "Mando", "Sanidad", "Balíst.", "Logíst.", "Táctica"]
	for ci in 10:
		var rx := 816.0 + float(ci) * 74.0
		UiEra.panel(self, Rect2(rx, 214, 68, 84), era_ui, UiEra.ACTIVA if ci < 6 else UiEra.SECUNDARIA, 6.0)
		UiEra.icono_crec(self, Rect2(rx + 8, 220, 52, 52), ci, 0)
		_txt(lab_f0[ci], rx + 2, 291, 11, VERDE if ci < 6 else CIELO, MONO, 64, true)
	var lab_f1 := ["Menor", "Mayor", "Puente", "Omega", "Hoguera", "Avalan.", "Estamp.", "Muro C.", "Mérito", "XP"]
	for ci in 10:
		var rx := 816.0 + float(ci) * 74.0
		var v_c := UiEra.PELIGRO if (ci >= 5 and ci <= 7) else UiEra.SECUNDARIA
		UiEra.panel(self, Rect2(rx, 308, 68, 84), era_ui, v_c, 6.0)
		UiEra.icono_crec(self, Rect2(rx + 8, 314, 52, 52), ci, 1)
		_txt(lab_f1[ci], rx + 2, 385, 11, ORO if ci < 5 else (ROJO if ci <= 7 else VERDE), MONO, 64, true)

	# Abajo izquierda: 16 Iconos HUD + Telescopio pixel-art + 12 Reliquias
	UiEra.panel(self, Rect2(32, 420, 748, 426), era_ui, UiEra.PRINCIPAL, 12.0)
	_txt("16 ICONOS HUD (hud_ui_f6.png) · TELESCOPIO · 12 RELIQUIAS", 50, 448, 22, CIELO, TITULO, 710)
	var hud_n := ["Bajas", "Reloj", "Estrella", "Pelotón", "Gráfica", "Lupa", "Pausa", "Play", "Sonido", "Mute", "Hoguera", "Candado", "Ajustes", "Paz", "Rápido", "Alerta"]
	for hi in 16:
		var rx := 50.0 + float(hi % 8) * 68.0
		var ry := 462.0 + float(hi / 8) * 64.0
		UiEra.panel(self, Rect2(rx, ry, 62, 56), era_ui, UiEra.SECUNDARIA, 6.0)
		UiEra.icono_hud(self, Rect2(rx + 15, ry + 5, 32, 32), hi)
		_txt(hud_n[hi], rx + 2, ry + 50, 10, PAPEL, MONO, 58, true)
	# Telescopio pixel-art dedicado (telescopio.png)
	UiEra.panel(self, Rect2(604, 462, 160, 120), era_ui, UiEra.ACTIVA, 8.0)
	draw_texture_rect(UiEra.TELESCOPIO, Rect2(634, 464, 96, 96), false)
	_txt("telescopio.png", 608, 574, 12, ORO, MONO, 152, true)
	# 12 Reliquias de zona (reliquias.png)
	_txt("12 Reliquias / Pasivas de Zona (reliquias.png)", 50, 610, 15, VERDE, MONO, 700)
	var rel_tex := _t(Art.RELIQUIAS)
	for ri in 12:
		var rx := 50.0 + float(ri % 6) * 119.0
		var ry := 622.0 + float(ri / 6) * 106.0
		UiEra.panel(self, Rect2(rx, ry, 112, 98), era_ui, UiEra.SECUNDARIA, 8.0)
		draw_texture_rect_region(rel_tex, Rect2(rx + 26, ry + 8, 60, 60), Art.rect_reliquia(rel_tex, ri))
		_txt("Z%02d" % (ri + 1), rx + 4, ry + 88, 12, VERDE, MONO, 104, true)

	# Abajo derecha: 4 Eras de Fortificación + Skin 9-slice comparativo sobre fondo Taller
	UiEra.panel(self, Rect2(800, 420, 768, 426), era_ui, UiEra.PRINCIPAL, 12.0)
	draw_texture_rect(_t(Art.TALLER_FONDO), Rect2(812, 432, 744, 402), false, Color(0.55, 0.55, 0.62, 0.55))
	_txt("4 ERAS DE FORTIFICACIÓN + 4 SKINS DE INTERFAZ (Refugio → Mando)", 818, 450, 22, ORO, TITULO, 730)
	for ei in 4:
		var era: Dictionary = Mando.ERAS[ei]
		var cx := 900.0 + float(ei) * 184.0
		var r_era_c := Rect2(cx - 82, 474, 164, 344)
		UiEra.panel(self, r_era_c, ei, UiEra.ACTIVA if ei == era_ui else UiEra.PRINCIPAL, 10.0)
		Parapeto.pintar_era(self, Vector2(cx, 668), Vector2(138, 108), 1.0, false, ei, 0.0)
		_txt(str(era.nombre), cx - 74, 718, 22, era.color_acento, TITULO, 148, true)
		_txt("%d PV/tramo" % int(era.resistencia_base), cx - 74, 746, 14, PAPEL, MONO, 148, true)
		_txt(str(era.material), cx - 74, 772, 11, NUBE, TEXTO, 148, true)
		_txt("Marco Era %d" % (ei + 1), cx - 74, 800, 12, ORO if ei == era_ui else CIELO, MONO, 148, true)

extends Control
## Centro de Mando unificado (progreso permanente y pelotón).
## Arquitectura modular preparada para conectarse también al futuro Campamento entre rondas:
## - Pestaña 0 (por defecto): 1 · Clases y Pelotón (descubrir con Componentes, reclutar con Monedas, Auto, Siguiente objetivo, Laboratorio)
## - Pestaña 1: 2 · Equipo y Especialidades (Monedas · +350 % daño y 3 ramas gratuitas)
## - Pestaña 2: 3 · Veteranía (Méritos permanentes por rondas)
## - Pestaña 3: 4 · Base y Tecnología (Componentes por liberar zonas · Evolución Refugio -> Mando + 43 tecnologías + Doctrinas)
## Pausa el combate y la automatización mientras permanece abierto.

signal cerrar
signal cambio_estado
signal simular_ausencia(segundos: float)

const Eq := preload("res://datos/equipo.gd")
const Vet := preload("res://datos/veterania.gd")
const Tec := preload("res://datos/tecnologia.gd")
const Mando := preload("res://datos/mando.gd")
const Parapeto := preload("res://vista/parapeto.gd")
const Iconos := preload("res://partida/iconos.gd")
const RETRATOS := preload("res://arte/equipo.png")
const Carta := preload("res://partida/carta.gd")
const TITULO := Carta.TITULO
const TEXTO := Carta.TEXTO
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const ORO := Color("ffbf54")
const PAPEL := Color("fff3db")
const VERDE := Color("84e7bf")
const CIELO := Color("72dcff")
const ROJO := Color("ff7966")
const NUBE := Color("baccda")
const NEGRO := Color("0b1724")
const AZUL := Color("162b3d")
const BORDE := Color("385265")

const TABS := ["1 · Clases", "2 · Equipo", "3 · Veteranía", "4 · Base y Tec."]
const SUB_TABS := ["Monedas / Comp.", "Monedas", "Méritos", "Componentes"]
const RAMAS_TEC := ["base", "sanidad", "balistica", "logistica", "tacticas"]
const NOMBRES_TEC := {"base": "Base (19)", "sanidad": "Sanidad (6)", "balistica": "Balística (6)", "logistica": "Logística (6)", "tacticas": "Tácticas (6)"}
const ROLES := {
	"voluntario": "Fuego equilibrado · Hasta 2 en puesto",
	"exploradora": "Prioriza Corredores rápidos con rifle",
	"cazador": "Escopeta de 5 postas en abanico",
	"soldado": "Ráfagas rápidas de 3 disparos",
	"francotiradora": "Ignora 100 % de coraza en Blindados",
	"comando": "Granadas parabólicas con daño en área",
}

var partida = null
var abierto := false
var es_ensayo := false
var tab := 0               # 0 Clases, 1 Equipo, 2 Veteranía, 3 Base y Tecnología
var clase_sel := "voluntario"
var rama_tec := "base"
var pag_base := 0          # 0 = Niveles 1..12, 1 = 7 Proyectos
var aviso := ""
var ultimo_ausente := {}
var _hover := Vector2(-1, -1)

func _ready() -> void:
	name = "EjercitoPanel"
	size = Vector2(1600, 900)
	z_index = 14
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func abrir_panel(p, tab_inicial: int = -1, ensayo_libre: bool = false) -> void:
	partida = p
	es_ensayo = ensayo_libre
	if tab_inicial >= 0 and tab_inicial < TABS.size():
		tab = tab_inicial
	abierto = true
	aviso = ""
	if partida != null and clase_sel not in partida.descubrimiento.conocidas:
		clase_sel = "voluntario"
	mouse_filter = Control.MOUSE_FILTER_STOP
	show()
	queue_redraw()

func cerrar_panel() -> void:
	abierto = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	queue_redraw()

func registrar_ausencia(inf: Dictionary) -> void:
	ultimo_ausente = inf
	aviso = "Ausencia simulada: %d s · +%d bajas · +%d monedas (%s)" % [
		int(round(float(inf.get("segundos_simulados", 0.0)))),
		int(inf.get("bajas_ganadas", 0)),
		int(inf.get("monedas_ganadas", 0)),
		str(inf.get("motivo_parada", "")),
	]
	queue_redraw()

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar := false) -> void:
	var s := tam
	if w > 0.0:
		while s > 11 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
			s -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)

func _rect_tab(i: int) -> Rect2:
	return Rect2(160 + i * 270, 122, 258, 50)

func _rect_cerrar() -> Rect2:
	return Rect2(1260, 122, 180, 50)

func _input(e: InputEvent) -> void:
	if not abierto or partida == null:
		return
	if e is InputEventMouseMotion:
		_hover = e.position
		queue_redraw()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_E]:
			cerrar.emit()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode >= KEY_1 and e.keycode <= KEY_4:
			tab = e.keycode - KEY_1
			aviso = ""
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode in [KEY_SPACE, KEY_R, KEY_C, KEY_H, KEY_D, KEY_S, KEY_U, KEY_B]:
			get_viewport().set_input_as_handled()
			return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_clic(e.position)
		get_viewport().set_input_as_handled()

func _clic(pos: Vector2) -> void:
	if _rect_cerrar().has_point(pos) or not Rect2(130, 52, 1340, 796).has_point(pos):
		cerrar.emit()
		return
	for i in TABS.size():
		if _rect_tab(i).has_point(pos):
			tab = i
			aviso = ""
			queue_redraw()
			return
	match tab:
		0: _clic_clases(pos)
		1: _clic_equipo(pos)
		2: _clic_veterania(pos)
		3: _clic_base_tecnologia(pos)
	queue_redraw()

func _clic_selector_clase(pos: Vector2) -> bool:
	var conocidas: Array = partida.descubrimiento.conocidas
	for i in conocidas.size():
		var r := Rect2(160 + i * 204, 192, 194, 42)
		if r.has_point(pos):
			clase_sel = str(conocidas[i])
			aviso = ""
			return true
	return false

func _clic_clases(pos: Vector2) -> void:
	var est: Dictionary = partida.estado_ejercito()
	var panel_c: Array = est.panel_clases
	var info_map: Dictionary = est.get("reclutas_info", {})
	for i in panel_c.size():
		var item: Dictionary = panel_c[i]
		var y := 196 + i * 90
		if not bool(item.oculta):
			var cl: String = str(item.clase)
			var btn_rec := Rect2(546, y + 15, 224, 50)
			var btn_auto := Rect2(780, y + 15, 138, 50)
			if btn_rec.has_point(pos):
				var info: Dictionary = info_map.get(cl, {})
				if partida.reclutar_clase_campana(cl, true):
					aviso = "¡%s desplegado en el frente! (-%d monedas)." % [str(item.nombre), int(info.get("coste", 0))]
					cambio_estado.emit()
				else:
					aviso = "No se puede reclutar %s: %s." % [str(item.nombre), str(info.get("motivo", "revisa saldo o ronda"))]
				return
			if btn_auto.has_point(pos):
				var nuevo := not bool(est.auto_reclutar.get(cl, false))
				partida.fijar_auto_campana(cl, nuevo)
				aviso = "Auto-reclutar %s (solo monedas): %s." % [str(item.nombre), "ACTIVO" if nuevo else "INACTIVO"]
				cambio_estado.emit()
				return
		elif bool(item.get("descubrible", false)):
			var btn_desc := Rect2(546, y + 15, 372, 50)
			if btn_desc.has_point(pos):
				var r: Dictionary = partida.descubrir_clase_campana()
				if r.ok:
					aviso = "¡Clase descubierta: %s! Ya puedes reclutarla con monedas ahora mismo o en la barra Unidades." % Eq.NOMBRES[r.clase]
					cambio_estado.emit()
				else:
					var falta: int = maxi(1, int(item.coste_componentes) - int(est.componentes))
					aviso = "Te falta %d Componente(s). Los Componentes se ganan al liberar zonas." % falta
				return

	# Tarjeta "Siguiente objetivo" (salta a su pestaña si es distinta de 0)
	if Rect2(950, 196, 480, 92).has_point(pos):
		var obj: Dictionary = est.get("siguiente_objetivo", {})
		var tab_obj: int = int(obj.get("tab", 0))
		if tab_obj != tab:
			tab = tab_obj
			aviso = ""
		return

	# Modo tranquilo y Tiempo ausente
	if Rect2(950, 304, 480, 44).has_point(pos):
		partida.tranquilo = not partida.tranquilo
		aviso = "Modo tranquilo: %s." % ("ACTIVO (0 daño a barricada y pelotón)" if partida.tranquilo else "INACTIVO (combate normal)")
		cambio_estado.emit()
		return
	if Rect2(950, 360, 234, 42).has_point(pos):
		simular_ausencia.emit(120.0)
		return
	if Rect2(1196, 360, 234, 42).has_point(pos):
		simular_ausencia.emit(600.0)
		return

	# Controles de laboratorio El Pinar (solo en ensayo sin guardado, como --primera-linea)
	if es_ensayo:
		var clases_ens := Eq.CLASES
		for ci in clases_ens.size():
			if Rect2(964 + ci * 76, 540, 70, 30).has_point(pos):
				var cl_e: String = clases_ens[ci]
				partida.probar_clase_sola(cl_e)
				aviso = "Ensayo 1 clase: %s en El Pinar. Pulsa E o Esc para verlo en acción." % Eq.NOMBRES[cl_e]
				cambio_estado.emit()
				return
		if Rect2(964, 578, 452, 34).has_point(pos):
			partida.desplegar_peloton_ensayo()
			aviso = "Asedio 6 clases: Caminantes, Corredores y Blindados contra tus defensas. Pulsa E o Esc."
			cambio_estado.emit()
			return
		for ei in 4:
			if Rect2(964 + ei * 114, 636, 110, 28).has_point(pos):
				partida.fijar_era_ensayo(ei)
				aviso = "Fortificación: %s (%d PV por tramo)." % [str(Mando.ERAS[ei].nombre), int(Mando.ERAS[ei].resistencia_base)]
				cambio_estado.emit()
				return
		var ramas_e := ["", "rafaga", "perforante", "napalm"]
		var nombres_r := ["Base", "Ráfaga", "Perforante", "Napalm"]
		for ri in 4:
			if Rect2(964 + ri * 114, 672, 110, 28).has_point(pos):
				partida.fijar_espec_ensayo(ramas_e[ri])
				aviso = "Especialidad de ensayo: %s aplicada al pelotón." % nombres_r[ri]
				cambio_estado.emit()
				return

func _clic_equipo(pos: Vector2) -> void:
	if _clic_selector_clase(pos):
		return
	var arm = partida.armamento
	var est: Dictionary = partida.estado_ejercito()
	for idx in Eq.PIEZAS.size():
		var r := Rect2(160 + (idx % 4) * 320, 286 + floori(float(idx) / 4.0) * 102, 306, 88)
		if r.has_point(pos):
			var pz: String = Eq.PIEZAS[idx]
			if partida.comprar_pieza_campana(clase_sel, pz):
				aviso = "Equipada pieza %s de %s." % [Eq.KITS[clase_sel][pz].nombre, Eq.NOMBRES[clase_sel]]
				cambio_estado.emit()
			elif pz in arm.compradas(clase_sel):
				aviso = "Esa pieza ya está equipada."
			else:
				var c := Eq.coste_pieza(clase_sel, pz)
				var r_min := Eq.ronda_pieza(clase_sel, pz)
				var falta_m := maxi(0, c - int(est.monedas))
				if int(est.ronda) < r_min:
					aviso = "Se desbloquea al llegar a la Ronda %d." % r_min
				elif falta_m > 0:
					aviso = "Te faltan %d monedas (cuesta %d m; las monedas se ganan eliminando zombis)." % [falta_m, c]
				else:
					aviso = "Requiere comprar antes: %s." % ", ".join(Eq.KITS[clase_sel][pz].req)
			return
	if arm.completo(clase_sel):
		for ri in Eq.RAMAS_ESPEC.size():
			var rm: String = Eq.RAMAS_ESPEC[ri]
			var rr := Rect2(160 + ri * 426, 514, 412, 46)
			if rr.has_point(pos):
				if partida.elegir_rama_campana(clase_sel, rm):
					aviso = "Especialidad cambiada gratis a %s (tus mejoras anteriores se conservan)." % Eq.ESPECIALIDADES[rm].nombre
					cambio_estado.emit()
				return
		var activa: String = str(arm.rama_activa[clase_sel])
		if not activa.is_empty():
			for ni in Eq.ORDEN_ESPEC.size():
				var nd: String = Eq.ORDEN_ESPEC[ni]
				var rn := Rect2(160 + ni * 320, 576, 306, 92)
				if rn.has_point(pos):
					if partida.comprar_espec_campana(clase_sel, nd):
						aviso = "Mejorado %s en %s." % [Eq.ESPECIALIDADES[activa].nodos[nd].nombre, Eq.ESPECIALIDADES[activa].nombre]
						cambio_estado.emit()
					else:
						var c_e := Eq.coste_especialidad(clase_sel, activa, nd)
						aviso = "Necesitas %d monedas o completar el nodo anterior." % c_e
					return

func _clic_veterania(pos: Vector2) -> void:
	if _clic_selector_clase(pos):
		return
	var ramas: Array = Vet.RAMAS[clase_sel]
	var est: Dictionary = partida.estado_ejercito()
	for ri in ramas.size():
		var rama: Dictionary = ramas[ri]
		var y := 284 + ri * 144
		var btn := Rect2(1196, y + 36, 232, 62)
		if btn.has_point(pos):
			var nv: int = partida.maestria.nivel_veterania(clase_sel, str(rama.id))
			if partida.comprar_veterania_campana(clase_sel, str(rama.id)):
				aviso = "Veteranía permanente subida en %s (%s Nv.%d)." % [Eq.NOMBRES[clase_sel], str(rama.nombre), nv + 1]
				cambio_estado.emit()
			elif nv >= 4:
				aviso = "Esta rama ya está al máximo (4/4)."
			else:
				var r_d := Vet.ronda_descubrimiento(clase_sel, nv)
				var c_m := Vet.coste_nivel(nv)
				if int(est.ronda_max) < r_d:
					aviso = "Se descubre al alcanzar la Ronda %d." % r_d
				else:
					aviso = "Faltan %d Mérito(s) (cuesta %d; se ganan al completar rondas)." % [maxi(1, c_m - int(est.meritos)), c_m]
			return

func _clic_base_tecnologia(pos: Vector2) -> void:
	for i in RAMAS_TEC.size():
		var r := Rect2(160 + i * 256, 276, 244, 38)
		if r.has_point(pos):
			rama_tec = RAMAS_TEC[i]
			aviso = ""
			return
	if rama_tec == "base":
		if Rect2(160, 322, 250, 32).has_point(pos):
			pag_base = 0
			return
		if Rect2(420, 322, 250, 32).has_point(pos):
			pag_base = 1
			return
	var ids := _ids_tec_visibles()
	var cols := 4
	var y_ini := 364 if rama_tec == "base" else 326
	var h_card := 88 if rama_tec == "base" else 98
	var gap_y := 96 if rama_tec == "base" else 108
	var est: Dictionary = partida.estado_ejercito()
	for idx in ids.size():
		var r := Rect2(160 + (idx % cols) * 320, y_ini + floori(float(idx) / float(cols)) * gap_y, 306, h_card)
		if r.has_point(pos):
			var id: String = ids[idx]
			if partida.investigar_tec_campana(id):
				aviso = "Tecnología permanente investigada: %s." % str(Tec.NODOS[id].nombre)
				cambio_estado.emit()
			elif id in partida.maestria.tecnologias:
				aviso = "Esa tecnología ya está investigada."
			else:
				var nodo: Dictionary = Tec.NODOS[id]
				if not partida.maestria.rama_tecnologia_abierta(rama_tec):
					aviso = "Esta rama se abre al liberar la Zona %d." % int(Tec.ZONA_REQUERIDA[rama_tec])
				elif not Tec.tiene_requisitos(id, partida.maestria.tecnologias):
					aviso = "Investiga primero: %s." % ", ".join(nodo.req)
				else:
					aviso = "Faltan %d Componente(s) (se ganan al liberar zonas)." % maxi(1, int(nodo.coste) - int(est.componentes))
			return
	var docs: Array = partida.maestria.doctrinas_investigadas()
	for di in docs.size():
		var rd := Rect2(360 + di * 260, 684, 246, 44)
		if rd.has_point(pos):
			if partida.elegir_doctrina_campana(str(docs[di])):
				aviso = "Doctrina activa cambiada gratis a %s." % str(Tec.DOCTRINAS[docs[di]].nombre)
				cambio_estado.emit()
			return

func _nombres_req_tec(reqs: Array) -> String:
	var out := PackedStringArray()
	for rid in reqs:
		out.append(str(Tec.NODOS[rid].nombre) if Tec.NODOS.has(rid) else str(rid))
	return ", ".join(out)

func _nombres_req_pieza(clase: String, reqs: Array) -> String:
	var out := PackedStringArray()
	var kit: Dictionary = Eq.KITS.get(clase, {})
	for rid in reqs:
		out.append(str(kit[rid].nombre) if kit.has(rid) else str(rid))
	return ", ".join(out)

func _ids_tec_visibles() -> Array:
	var todos := Tec.nodos_de_rama(rama_tec)
	if rama_tec != "base":
		return todos
	var out := []
	for id in todos:
		var es_rango: bool = Tec.NODOS[id].get("tipo", "") == "rango"
		if (pag_base == 0 and es_rango) or (pag_base == 1 and not es_rango):
			out.append(id)
	return out

func _icono_comp(centro: Vector2) -> void:
	draw_circle(centro, 10.0, Color("13384d"))
	draw_arc(centro, 10.0, 0.0, TAU, 8, CIELO, 2.5)
	draw_circle(centro, 4.0, CIELO)

func _icono_merito(centro: Vector2) -> void:
	var pts := PackedVector2Array([
		centro + Vector2(0, -10), centro + Vector2(9, -2),
		centro + Vector2(5, 9), centro + Vector2(-5, 9), centro + Vector2(-9, -2)
	])
	draw_colored_polygon(pts, VERDE)
	draw_polyline(pts + PackedVector2Array([pts[0]]), NEGRO, 1.5)

func _draw() -> void:
	if not abierto or partida == null:
		return
	var est: Dictionary = partida.estado_ejercito()
	var era: Dictionary = est.era
	var rango: Dictionary = est.rango
	var acento: Color = era.color_acento

	draw_rect(Rect2(0, 0, 1600, 900), Color("030912d0"))
	draw_rect(Rect2(130, 52, 1340, 796), NEGRO)
	draw_rect(Rect2(130, 52, 1340, 5), acento)
	draw_rect(Rect2(130, 52, 1340, 796), BORDE, false, 2.0)

	# Cabecera: 3 divisas con icono y origen explícito + Era/Rango
	var r_mon := Rect2(160, 66, 286, 46)
	draw_rect(r_mon, Color("132433"))
	draw_rect(r_mon, ORO, false, 1.5)
	Iconos.pintar(self, Iconos.MONEDA, Vector2(182, 89), 2)
	_texto("%d Monedas" % int(est.monedas), 202, 87, 19, ORO, MONO, 236)
	_texto("Combate · Reclutar y Equipo", 202, 105, 13, NUBE, TEXTO, 236)

	var r_comp := Rect2(458, 66, 306, 46)
	draw_rect(r_comp, Color("132433"))
	draw_rect(r_comp, CIELO, false, 1.5)
	_icono_comp(Vector2(480, 89))
	_texto("%d Componentes" % int(est.componentes), 500, 87, 19, CIELO, MONO, 256)
	_texto("Liberar zonas · Clases y Tec.", 500, 105, 13, NUBE, TEXTO, 256)

	var r_mer := Rect2(776, 66, 286, 46)
	draw_rect(r_mer, Color("132433"))
	draw_rect(r_mer, VERDE, false, 1.5)
	_icono_merito(Vector2(798, 89))
	_texto("%d Méritos" % int(est.meritos), 818, 87, 19, VERDE, MONO, 236)
	_texto("Rondas · Veteranía perm.", 818, 105, 13, NUBE, TEXTO, 236)

	var r_era := Rect2(1074, 66, 366, 46)
	draw_rect(r_era, Color("132433"))
	draw_rect(r_era, acento, false, 1.5)
	_texto("%s · [%s] %s" % [str(era.nombre).to_upper(), str(rango.insignia), str(rango.nombre)], 1088, 87, 18, acento, MONO, 340)
	_texto("Ronda %d · Lugares %d/24 · Progreso permanente" % [int(est.ronda), int(est.lugares)], 1088, 105, 13, NUBE, TEXTO, 340)

	# Pestañas con subtítulo de divisa + aviso de acciones disponibles
	var comp_disp: int = int(est.componentes)
	var mer_disp: int = int(est.meritos)
	var hay_desc := false
	for it in est.panel_clases:
		if bool(it.get("oculta", false)) and bool(it.get("descubrible", false)) and comp_disp >= int(it.get("coste_componentes", 99)):
			hay_desc = true
	for i in TABS.size():
		var r := _rect_tab(i)
		var act := tab == i
		var hov := r.has_point(_hover)
		draw_rect(r, acento if act else (AZUL.lightened(0.08) if hov else AZUL))
		draw_rect(r, PAPEL if act else BORDE, false, 2.0)
		_texto(TABS[i], r.position.x + 8, r.position.y + 24, 20, NEGRO if act else PAPEL, TEXTO, r.size.x - 16, true)
		_texto(SUB_TABS[i], r.position.x + 8, r.position.y + 42, 12, Color("132433") if act else NUBE, MONO, r.size.x - 16, true)
		if (i == 0 and hay_desc) or (i == 2 and mer_disp > 0):
			draw_circle(Vector2(r.position.x + r.size.x - 14.0, r.position.y + 14.0), 6.0, ORO if not act else NEGRO)

	var rc := _rect_cerrar()
	draw_rect(rc, Color("2e4459") if rc.has_point(_hover) else Color("253748"))
	draw_rect(rc, PAPEL, false, 2.0)
	_texto("Volver  (E / Esc)", rc.position.x + 6, rc.position.y + 32, 19, PAPEL, TEXTO, rc.size.x - 12, true)
	draw_rect(Rect2(160, 180, 1280, 2), BORDE)

	match tab:
		0: _dibujar_clases(est)
		1: _dibujar_equipo(est)
		2: _dibujar_veterania(est)
		3: _dibujar_base_tecnologia(est)

	# Pie de estado + pausa garantizada
	draw_rect(Rect2(160, 774, 1280, 2), BORDE)
	var pie_txt := "PAUSA ACTIVA · Las mejoras de este panel son permanentes (H = Habilidades de esta ronda)." if aviso.is_empty() else aviso
	_texto(pie_txt, 160, 814, 19, VERDE if aviso.is_empty() else ORO, TEXTO, 1020)
	_texto("1–4 Pestañas · E/Esc Combate", 1190, 814, 17, NUBE, MONO, 250, true)

func _dibujar_retrato(clase_idx: int, rect: Rect2, oculta: bool = false) -> void:
	if oculta:
		draw_rect(rect, Color("09121c"))
		draw_rect(rect, BORDE, false, 1.5)
		var cx := rect.get_center().x
		var cy := rect.get_center().y
		draw_arc(Vector2(cx, cy - 8.0), 10.0, PI, TAU, 14, ORO, 3.0)
		draw_rect(Rect2(cx - 13.0, cy - 8.0, 26.0, 22.0), Color("293a4b"))
		draw_rect(Rect2(cx - 13.0, cy - 8.0, 26.0, 22.0), ORO, false, 2.0)
		draw_circle(Vector2(cx, cy + 2.0), 3.0, ORO)
		return
	var tw := float(RETRATOS.get_width()) / 3.0
	var th := float(RETRATOS.get_height()) / 2.0
	var src := Rect2(float(clase_idx % 3) * tw, float(clase_idx / 3) * th, tw, th)
	draw_texture_rect_region(RETRATOS, rect, src, Color.WHITE)
	draw_rect(rect, ORO, false, 1.5)

func _dibujar_selector_clase(est: Dictionary) -> void:
	var conocidas: Array = est.conocidas
	for i in conocidas.size():
		var cl: String = str(conocidas[i])
		var cidx := Eq.CLASES.find(cl)
		var r := Rect2(160 + i * 204, 192, 194, 42)
		var act := cl == clase_sel
		draw_rect(r, ORO if act else AZUL)
		draw_rect(r, PAPEL if act else BORDE, false, 2.0)
		if cidx >= 0:
			_dibujar_retrato(cidx, Rect2(r.position.x + 4, r.position.y + 4, 34, 34), false)
		_texto(Eq.NOMBRES[cl], r.position.x + 42, r.position.y + 28, 18, NEGRO if act else PAPEL, TEXTO, r.size.x - 46, false)

func _dibujar_clases(est: Dictionary) -> void:
	var panel_c: Array = est.panel_clases
	var info_map: Dictionary = est.get("reclutas_info", {})
	for i in panel_c.size():
		var item: Dictionary = panel_c[i]
		var y := 196 + i * 90
		draw_rect(Rect2(160, y, 770, 80), Color("122232") if not bool(item.oculta) else Color("0e1822"))
		draw_rect(Rect2(160, y, 770, 80), VERDE if not bool(item.oculta) else BORDE, false, 1.5)
		if not bool(item.oculta):
			var cl: String = str(item.clase)
			var info: Dictionary = info_map.get(cl, {"puede": false, "coste": 0, "desplegados": 0, "tope": 1, "motivo": "—"})
			var puede: bool = bool(info.get("puede", false))
			_dibujar_retrato(i, Rect2(170, y + 8, 64, 64), false)
			_texto("0%d · %s  (%d/%d)" % [i + 1, str(item.nombre), int(info.get("desplegados", 0)), int(info.get("tope", 1))], 246, y + 32, 22, PAPEL, TITULO, 292)
			_texto(str(ROLES.get(cl, "")), 246, y + 58, 14, CIELO, TEXTO, 292)
			var btn_rec := Rect2(546, y + 15, 224, 50)
			var hov_r := btn_rec.has_point(_hover)
			draw_rect(btn_rec, (ORO.lightened(0.08) if hov_r else ORO) if puede else Color("17232f"))
			draw_rect(btn_rec, PAPEL if puede else BORDE, false, 1.5)
			if puede:
				Iconos.pintar(self, Iconos.MONEDA, Vector2(btn_rec.position.x + 22, btn_rec.position.y + 25), 2)
				_texto("Reclutar · %d" % int(info.coste), btn_rec.position.x + 36, btn_rec.position.y + 32, 18, NEGRO, TEXTO, 180, true)
			else:
				_texto(str(info.get("motivo", "No disponible")), btn_rec.position.x + 8, btn_rec.position.y + 31, 16, NUBE, TEXTO, 208, true)
			var auto_on: bool = bool(est.auto_reclutar.get(cl, false))
			var btn_auto := Rect2(780, y + 15, 138, 50)
			draw_rect(btn_auto, VERDE if auto_on else Color("1a2a38"))
			draw_rect(btn_auto, VERDE if auto_on else BORDE, false, 1.5)
			_texto("Auto: ON" if auto_on else "Auto: OFF", btn_auto.position.x + 6, btn_auto.position.y + 32, 17, NEGRO if auto_on else NUBE, TEXTO, 126, true)
		elif bool(item.get("descubrible", false)):
			_dibujar_retrato(i, Rect2(170, y + 8, 64, 64), true)
			_texto("0%d · Clase por descubrir" % (i + 1), 246, y + 32, 21, ORO, TITULO, 292)
			_texto("Cuesta %d comp. · Se usa desde Ronda %d" % [int(item.coste_componentes), int(item.ronda_min)], 246, y + 58, 14, NUBE, TEXTO, 292)
			var puede_d: bool = int(est.componentes) >= int(item.coste_componentes)
			var btn_desc := Rect2(546, y + 15, 372, 50)
			draw_rect(btn_desc, CIELO if puede_d else Color("17232f"))
			draw_rect(btn_desc, PAPEL if puede_d else BORDE, false, 1.5)
			var txt_d := "Descubrir ahora · %d Comp." % int(item.coste_componentes) if puede_d else "Falta %d Comp. (libera zona)" % maxi(1, int(item.coste_componentes) - int(est.componentes))
			_texto(txt_d, btn_desc.position.x + 8, btn_desc.position.y + 32, 18, NEGRO if puede_d else NUBE, TEXTO, 356, true)
		else:
			_dibujar_retrato(i, Rect2(170, y + 8, 64, 64), true)
			_texto("0%d · Bloqueada — descubre antes la clase 0%d" % [i + 1, i], 246, y + 48, 18, NUBE, MONO, 660)

	# Columna derecha · 1) Tarjeta "Siguiente objetivo"
	var obj: Dictionary = est.get("siguiente_objetivo", {})
	var urg: bool = bool(obj.get("urgente", false))
	draw_rect(Rect2(950, 196, 480, 92), Color("192d3d") if urg else Color("112130"))
	draw_rect(Rect2(950, 196, 480, 92), ORO if urg else CIELO, false, 2.0)
	_texto("SIGUIENTE OBJETIVO", 966, 218, 14, ORO if urg else CIELO, MONO, 448)
	_texto(str(obj.get("titulo", "")), 966, 246, 22, PAPEL, TITULO, 448)
	_texto(str(obj.get("detalle", "")), 966, 272, 14, NUBE, TEXTO, 448)

	# 2) Modo tranquilo y Tiempo ausente
	var b_tr := Rect2(950, 304, 480, 44)
	draw_rect(b_tr, VERDE if bool(est.tranquilo) else AZUL)
	draw_rect(b_tr, VERDE if bool(est.tranquilo) else BORDE, false, 1.5)
	_texto("Modo tranquilo: %s" % ("ACTIVO (0 daño)" if bool(est.tranquilo) else "INACTIVO (normal)"), b_tr.position.x + 10, b_tr.position.y + 29, 18, NEGRO if bool(est.tranquilo) else PAPEL, TEXTO, 460, true)

	for bi in 2:
		var rb := Rect2(950 + bi * 246, 360, 234, 42)
		draw_rect(rb, Color("20384e"))
		draw_rect(rb, ORO, false, 1.5)
		_texto("Simular ausencia +2 min" if bi == 0 else "Simular ausencia +10 min", rb.position.x + 6, rb.position.y + 27, 15, PAPEL, TEXTO, 222, true)

	# 3) Bloque Base / Laboratorio El Pinar
	var era: Dictionary = est.era
	var fort: Dictionary = est.fortificacion
	var tr_cortos := PackedStringArray()
	for tinfo in fort.tramos:
		tr_cortos.append("0%d:%d%%" % [int(tinfo.indice) + 1, int(tinfo.pct)])
	if es_ensayo:
		draw_rect(Rect2(950, 418, 480, 326), Color("112130"))
		draw_rect(Rect2(950, 418, 480, 326), era.color_acento, false, 2.0)
		_texto("LABORATORIO EL PINAR (ENSAYO SIN GUARDADO)", 964, 440, 14, era.color_acento, MONO, 332)
		_texto("%s · Tramos %s" % [str(era.nombre), " ".join(tr_cortos)], 964, 470, 20, PAPEL, TITULO, 332)
		_texto("Prueba 1 clase sola o un asedio real contra defensas.", 964, 496, 13, NUBE, TEXTO, 332)
		draw_rect(Rect2(1306, 426, 112, 78), Color("0a1420"))
		draw_rect(Rect2(1306, 426, 112, 78), era.color_acento, false, 1.5)
		Parapeto.pintar_era(self, Vector2(1362, 498), Vector2(98, 68), 1.0, false, int(era.nivel), 0.0)
		_texto("PROBAR 1 CLASE SOLA (horda a medida):", 964, 528, 13, CIELO, MONO, 452)
		var sig_c := ["Vol", "Exp", "Caz", "Sol", "Fra", "Com"]
		var modo_e: String = str(est.get("modo_ensayo", ""))
		var clase_e: String = str(est.get("clase_ensayo", ""))
		for ci in 6:
			var rc1 := Rect2(964 + ci * 76, 540, 70, 30)
			var act1: bool = modo_e == "solo" and clase_e == str(Eq.CLASES[ci])
			draw_rect(rc1, ORO if act1 else AZUL)
			draw_rect(rc1, PAPEL if act1 else BORDE, false, 1.5)
			_texto(sig_c[ci], rc1.position.x + 2, rc1.position.y + 21, 15, NEGRO if act1 else PAPEL, TEXTO, 66, true)
		var r6 := Rect2(964, 578, 452, 34)
		var act6 := modo_e == "asedio6"
		draw_rect(r6, Color("3c2d16") if act6 else Color("1f425e"))
		draw_rect(r6, ORO, false, 2.0 if act6 else 1.5)
		_texto("Asedio 6 clases: Caminantes + Corredores + Blindados", r6.position.x + 6, r6.position.y + 23, 16, ORO if act6 else PAPEL, TEXTO, 440, true)
		_texto("FORTIFICACIÓN (Era) Y ESPECIALIDAD (Arma):", 964, 628, 13, CIELO, MONO, 452)
		var nombres_e := ["Refugio", "Puesto av.", "Operaciones", "Mando"]
		for ei in 4:
			var re := Rect2(964 + ei * 114, 636, 110, 28)
			var act_e := int(era.nivel) == ei
			draw_rect(re, era.color_acento if act_e else AZUL)
			_texto(nombres_e[ei], re.position.x + 4, re.position.y + 20, 14, NEGRO if act_e else PAPEL, TEXTO, 102, true)
		var ramas_e := ["", "rafaga", "perforante", "napalm"]
		var nombres_r := ["Base", "Ráfaga", "Perforante", "Napalm"]
		var esp_e: String = str(est.get("espec_ensayo", ""))
		for ri in 4:
			var rr := Rect2(964 + ri * 114, 672, 110, 28)
			var act_r: bool = esp_e == str(ramas_e[ri])
			var col_r: Color = ORO if ri == 0 else Eq.ESPECIALIDADES[ramas_e[ri]].color
			draw_rect(rr, col_r if act_r else AZUL)
			draw_rect(rr, col_r, false, 1.5)
			_texto(nombres_r[ri], rr.position.x + 4, rr.position.y + 20, 14, NEGRO if act_r else PAPEL, TEXTO, 102, true)
		var pie_e := "Activo: Asedio 6 clases · Blindados reducen 50% salvo Francotiradora" if act6 else ("Activo: 1 clase (%s) · Cierra (E) para ver combate" % Eq.NOMBRES.get(clase_e, "") if modo_e == "solo" else "Elige 1 clase o Asedio 6 clases para probar en El Pinar.")
		_texto(pie_e, 964, 728, 13, NUBE, TEXTO, 452)
	else:
		draw_rect(Rect2(950, 418, 480, 326), Color("112130"))
		draw_rect(Rect2(950, 418, 480, 326), era.color_acento, false, 2.0)
		_texto("GUÍA RÁPIDA DE PROGRESO", 968, 446, 16, era.color_acento, MONO, 444)
		_texto("• Barra inferior (U/B): recluta unidades y repara en vivo.", 968, 480, 15, PAPEL, TEXTO, 444)
		_texto("• Habilidades (H): mejoras temporales solo de esta ronda.", 968, 510, 15, PAPEL, TEXTO, 444)
		_texto("• Centro de Mando (E): clases, equipo y progreso permanente.", 968, 540, 15, PAPEL, TEXTO, 444)
		_texto("• Auto (ON/OFF): gasta SOLO monedas, jamás componentes.", 968, 570, 15, VERDE, TEXTO, 444)
		draw_rect(Rect2(968, 594, 444, 2), BORDE)
		Parapeto.pintar_era(self, Vector2(1024, 694), Vector2(96, 70), 1.0, false, int(era.nivel), 0.0)
		_texto("%s · %d/24 lugares" % [str(era.nombre), int(est.lugares)], 1086, 636, 22, PAPEL, TITULO, 326)
		_texto("Tramos: " + " · ".join(tr_cortos), 1086, 666, 14, VERDE if int(fort.brechas) == 0 else ROJO, MONO, 326)
		_texto("El daño de combate nunca rebaja tu nivel de Base.", 1086, 696, 14, NUBE, TEXTO, 326)

func _dibujar_equipo(est: Dictionary) -> void:
	_dibujar_selector_clase(est)
	var arm = partida.armamento
	var combo_info: Dictionary = Eq.COMBOS[clase_sel]
	var c_on: bool = arm.combo_activo(clase_sel)
	_texto("EQUIPO CON MONEDAS · ◆ Combo %s: %s (%s)" % [str(combo_info.nombre), str(combo_info.desc), "ACTIVO" if c_on else "requiere " + ", ".join(combo_info.piezas)],
		160, 266, 18, ORO if c_on else CIELO, TEXTO, 1280)
	var kit: Dictionary = Eq.KITS[clase_sel]
	for idx in Eq.PIEZAS.size():
		var pz: String = Eq.PIEZAS[idx]
		var info: Dictionary = kit[pz]
		var r := Rect2(160 + (idx % 4) * 320, 286 + floori(float(idx) / 4.0) * 102, 306, 88)
		var tiene: bool = pz in arm.compradas(clase_sel)
		var disp: bool = arm.puede_comprar_pieza(clase_sel, pz, int(est.monedas), int(est.ronda))
		var en_c: bool = pz in combo_info.piezas
		draw_rect(r, Color("1f4634") if tiene else (Color("20384e") if disp else Color("121f2b")))
		draw_rect(r, ORO if en_c else (VERDE if tiene else (CIELO if disp else BORDE)), false, 2.0)
		_texto("%s%s (+%d%%)" % ["◆ " if en_c else "", str(info.nombre), int(info.dano_pct)], r.position.x + 10, r.position.y + 26, 18, PAPEL if tiene or disp else NUBE, TEXTO, 286)
		_texto(str(info.desc), r.position.x + 10, r.position.y + 49, 14, NUBE, TEXTO, 286)
		var coste := Eq.coste_pieza(clase_sel, pz)
		var r_min := Eq.ronda_pieza(clase_sel, pz)
		var pie := "EQUIPADA ✓" if tiene else ("Comprar · %d m" % coste if disp else ("Ronda %d · %d m" % [r_min, coste] if int(est.ronda) < r_min else ("Faltan %d m (%d m)" % [maxi(0, coste - int(est.monedas)), coste] if int(est.monedas) < coste else "Req: " + _nombres_req_pieza(clase_sel, info.req))))
		_texto(pie, r.position.x + 10, r.position.y + 75, 14, VERDE if tiene else (ORO if disp else NUBE), MONO, 286)
	if not arm.completo(clase_sel):
		_texto("Completa las 7 piezas de %s (%d/7) para desbloquear Ráfaga, Perforante y Napalm (cambio gratuito)." % [Eq.NOMBRES[clase_sel], arm.compradas(clase_sel).size()],
			160, 548, 20, NUBE, TEXTO, 1280)
	else:
		for ri in Eq.RAMAS_ESPEC.size():
			var rm: String = Eq.RAMAS_ESPEC[ri]
			var info_r: Dictionary = Eq.ESPECIALIDADES[rm]
			var rr := Rect2(160 + ri * 426, 514, 412, 46)
			var act: bool = str(arm.rama_activa[clase_sel]) == rm
			draw_rect(rr, info_r.color if act else AZUL)
			draw_rect(rr, info_r.color, false, 2.0)
			_texto("%s (%d/4)%s" % [str(info_r.nombre), arm.espec[clase_sel][rm].size(), " · ACTIVA" if act else " · Cambiar gratis"],
				rr.position.x + 8, rr.position.y + 30, 18, NEGRO if act else PAPEL, TEXTO, 396, true)
		var activa: String = str(arm.rama_activa[clase_sel])
		if not activa.is_empty():
			var tabla: Dictionary = Eq.ESPECIALIDADES[activa].nodos
			for ni in Eq.ORDEN_ESPEC.size():
				var nd: String = Eq.ORDEN_ESPEC[ni]
				var fn: Dictionary = tabla[nd]
				var rn := Rect2(160 + ni * 320, 576, 306, 92)
				var tn: bool = nd in arm.espec[clase_sel][activa]
				var dn: bool = arm.puede_comprar_especialidad(clase_sel, nd, int(est.monedas))
				draw_rect(rn, Color("3c331c") if tn else (Color("1e3447") if dn else Color("121f2b")))
				draw_rect(rn, Eq.ESPECIALIDADES[activa].color if tn or dn else BORDE, false, 2.0)
				_texto(str(fn.nombre), rn.position.x + 10, rn.position.y + 28, 18, PAPEL if tn or dn else NUBE, TEXTO, 286)
				_texto(str(fn.desc), rn.position.x + 10, rn.position.y + 52, 14, NUBE, TEXTO, 286)
				var pie_n := "INVERTIDA ✓" if tn else ("Mejorar · %d m" % Eq.coste_especialidad(clase_sel, activa, nd) if dn else "Req: " + ", ".join(fn.req))
				_texto(pie_n, rn.position.x + 10, rn.position.y + 78, 14, ORO if tn or dn else NUBE, MONO, 286)
	var perf: Dictionary = arm.perfil_disparo(clase_sel, {})
	_texto("Perfil %s · Daño %d · Cadencia %d pasos · Perforación %d · Fuego %d · Aspecto: %s" % [
		Eq.NOMBRES[clase_sel], int(perf.dano), int(perf.intervalo), int(perf.perforacion), int(perf.fuego_dano),
		arm.nombre_aspecto_definitivo(clase_sel) if arm.aspecto_definitivo(clase_sel) else "en progreso"
	], 160, 738, 16, CIELO, MONO, 1280)

func _dibujar_veterania(est: Dictionary) -> void:
	_dibujar_selector_clase(est)
	_texto("VETERANÍA PERMANENTE · Méritos disponibles: %d (se ganan al terminar rondas). Cada rama avanza en orden (1, 2, 2 y 3 méritos)." % int(est.meritos),
		160, 266, 18, VERDE, TEXTO, 1280)
	var ramas: Array = Vet.RAMAS[clase_sel]
	var r_max: int = int(est.ronda_max)
	for ri in ramas.size():
		var rama: Dictionary = ramas[ri]
		var y := 284 + ri * 144
		draw_rect(Rect2(160, y, 1280, 128), Color("112130"))
		draw_rect(Rect2(160, y, 1280, 128), BORDE, false, 2.0)
		var nv_actual: int = partida.maestria.nivel_veterania(clase_sel, str(rama.id))
		_texto("%s (%d/4)" % [str(rama.nombre), nv_actual], 178, y + 32, 24, PAPEL, TITULO, 260)
		for idx in 4:
			var rx := Rect2(178 + idx * 252, y + 44, 240, 72)
			var r_desc := Vet.ronda_descubrimiento(clase_sel, idx)
			var descubierta := r_max >= r_desc
			var comprada := idx < nv_actual
			draw_rect(rx, Color("1f4634") if comprada else (AZUL if descubierta else Color("0d1722")))
			draw_rect(rx, VERDE if comprada else (ORO if idx == nv_actual and descubierta else BORDE), false, 1.5)
			if not descubierta:
				_texto("Oculta", rx.position.x + 8, rx.position.y + 30, 17, NUBE, TEXTO, 224)
				_texto("Se descubre en Ronda %d" % r_desc, rx.position.x + 8, rx.position.y + 56, 14, NUBE, MONO, 224)
			else:
				var f: Dictionary = rama.niveles[idx]
				_texto("Nv.%d · %s" % [idx + 1, str(f.nombre)], rx.position.x + 8, rx.position.y + 28, 16, PAPEL, TEXTO, 224)
				_texto("Aprendida ✓" if comprada else "Coste: %d mérito(s)" % Vet.coste_nivel(idx), rx.position.x + 8, rx.position.y + 56, 14, VERDE if comprada else ORO, MONO, 224)
		var btn := Rect2(1196, y + 36, 232, 62)
		var puede: bool = nv_actual < 4 and r_max >= Vet.ronda_descubrimiento(clase_sel, nv_actual) and int(est.meritos) >= Vet.coste_nivel(nv_actual)
		draw_rect(btn, ORO if puede else Color("1c2c3b"))
		draw_rect(btn, PAPEL if puede else BORDE, false, 2.0)
		var txt_b := "Completa ✓" if nv_actual >= 4 else ("Subir · %d mér." % Vet.coste_nivel(nv_actual) if puede else ("Ronda %d" % Vet.ronda_descubrimiento(clase_sel, nv_actual) if r_max < Vet.ronda_descubrimiento(clase_sel, nv_actual) else "Falta %d mér." % maxi(1, Vet.coste_nivel(nv_actual) - int(est.meritos))))
		_texto(txt_b, btn.position.x + 6, btn.position.y + 40, 19, NEGRO if puede else NUBE, TEXTO, btn.size.x - 12, true)

func _dibujar_base_tecnologia(est: Dictionary) -> void:
	# Franja superior de Base y Rango (preparada para la futura Caja de herramientas del Campamento)
	var era: Dictionary = est.era
	var rango: Dictionary = est.rango
	var fort: Dictionary = est.fortificacion
	draw_rect(Rect2(160, 190, 1280, 76), Color("112130"))
	draw_rect(Rect2(160, 190, 1280, 76), era.color_acento, false, 1.5)
	Parapeto.pintar_era(self, Vector2(214, 258), Vector2(88, 60), 1.0, false, int(era.nivel), 0.0)
	_texto("ERA: %s (%d/24 lugares) · [%s] %s (%d pts)" % [str(era.nombre).to_upper(), int(est.lugares), str(rango.insignia), str(rango.nombre), int(rango.puntos)], 272, 220, 22, era.color_acento, TITULO, 760)
	_texto("Tecnología permanente con Componentes (se ganan al liberar zonas). " + str(rango.explicacion), 272, 248, 14, NUBE, TEXTO, 760)
	var tr_t := PackedStringArray()
	for tinfo in fort.tramos:
		tr_t.append("0%d:%d%%" % [int(tinfo.indice) + 1, int(tinfo.pct)])
	_texto("Fortificación actual: " + " · ".join(tr_t), 1060, 234, 15, VERDE if int(fort.brechas) == 0 else ROJO, MONO, 364, true)

	for i in RAMAS_TEC.size():
		var rm: String = RAMAS_TEC[i]
		var r := Rect2(160 + i * 256, 276, 244, 38)
		var act := rm == rama_tec
		var abierta: bool = partida.maestria.rama_tecnologia_abierta(rm)
		draw_rect(r, CIELO if act else (AZUL if abierta else Color("101b26")))
		draw_rect(r, PAPEL if act else BORDE, false, 2.0)
		var suf := "" if abierta else " (Zona %d)" % int(Tec.ZONA_REQUERIDA[rm])
		_texto(str(NOMBRES_TEC[rm]) + suf, r.position.x + 6, r.position.y + 25, 16, NEGRO if act else (PAPEL if abierta else NUBE), TEXTO, r.size.x - 12, true)

	if rama_tec == "base":
		for si in 2:
			var rs := Rect2(160 + si * 260, 322, 250, 32)
			draw_rect(rs, ORO if pag_base == si else AZUL)
			_texto("12 Niveles de Rango" if si == 0 else "7 Proyectos de Base", rs.position.x + 6, rs.position.y + 22, 15, NEGRO if pag_base == si else PAPEL, TEXTO, 238, true)

	var ids := _ids_tec_visibles()
	var y_ini := 364 if rama_tec == "base" else 326
	var h_card := 88 if rama_tec == "base" else 98
	var gap_y := 96 if rama_tec == "base" else 108
	var abierta_r: bool = partida.maestria.rama_tecnologia_abierta(rama_tec)
	for idx in ids.size():
		var id: String = ids[idx]
		var nodo: Dictionary = Tec.NODOS[id]
		var r := Rect2(160 + (idx % 4) * 320, y_ini + floori(float(idx) / 4.0) * gap_y, 306, h_card)
		var inv: bool = id in partida.maestria.tecnologias
		var req_ok: bool = Tec.tiene_requisitos(id, partida.maestria.tecnologias)
		var disp: bool = not inv and abierta_r and req_ok and int(est.componentes) >= int(nodo.coste)
		draw_rect(r, Color("1f4634") if inv else (Color("1e384e") if disp else Color("111d29")))
		draw_rect(r, VERDE if inv else (CIELO if disp else BORDE), false, 2.0)
		_texto(str(nodo.nombre), r.position.x + 10, r.position.y + 26, 17, PAPEL if inv or disp else NUBE, TEXTO, 286)
		var tipo_txt := "Doctrina" if nodo.get("tipo", "") == "doctrina" else ("+1 Rango" if nodo.get("tipo", "") == "rango" else "Proyecto / Mejora")
		_texto(tipo_txt, r.position.x + 10, r.position.y + 48, 13, CIELO if inv or disp else NUBE, TEXTO, 286)
		var pie := "INVESTIGADA ✓" if inv else ("Investigar · %d comp." % int(nodo.coste) if disp else ("Libera Zona %d" % int(Tec.ZONA_REQUERIDA[rama_tec]) if not abierta_r else ("Req: " + _nombres_req_tec(nodo.req) if not req_ok else "Faltan %d comp. (%d)" % [maxi(1, int(nodo.coste) - int(est.componentes)), int(nodo.coste)])))
		_texto(pie, r.position.x + 10, r.position.y + h_card - 14, 13, VERDE if inv else (ORO if disp else NUBE), MONO, 286)

	# Franja de Doctrinas (cambio gratuito)
	draw_rect(Rect2(160, 676, 1280, 64), Color("112130"))
	draw_rect(Rect2(160, 676, 1280, 64), CIELO, false, 1.5)
	_texto("DOCTRINA ACTIVA:", 178, 714, 17, CIELO, MONO, 174)
	var docs: Array = est.doctrinas
	if docs.is_empty():
		_texto("Investiga cualquier doctrina (Sanidad / Balística / Logística / Tácticas) para equiparla gratis.", 360, 714, 17, NUBE, TEXTO, 1060)
	else:
		for di in docs.size():
			var d_id: String = str(docs[di])
			var rd := Rect2(360 + di * 260, 684, 246, 44)
			var act := d_id == str(est.doctrina_activa)
			draw_rect(rd, ORO if act else AZUL)
			_texto("%s%s" % [str(Tec.DOCTRINAS[d_id].nombre), " ★" if act else ""], rd.position.x + 6, rd.position.y + 29, 17, NEGRO if act else PAPEL, TEXTO, 234, true)

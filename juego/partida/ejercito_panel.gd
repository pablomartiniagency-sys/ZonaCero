extends Control
## Centro de Mando unificado (progreso permanente y pelotón).
## - Pestaña 0 (por defecto): 1 · Clases y Pelotón (descubrir con Componentes, reclutar con Monedas, Auto, Siguiente objetivo)
## - Pestaña 1: 2 · Equipo y Especialidades (Monedas · +350 % daño y 3 ramas gratuitas)
## - Pestaña 2: 3 · Campamento (SOLO Componentes · 6 obras físicas + evolución Refugio -> Mando + 4 doctrinas tácticas)
## La veteranía se sube durante la batalla (H). Los Méritos se invierten en el Telescopio Estelar del Campamento.
## Pausa el combate y la automatización mientras permanece abierto.

signal cerrar
signal cambio_estado
signal simular_ausencia(segundos: float)
signal obra_construida(id: String)

const Eq := preload("res://datos/equipo.gd")
const Mando := preload("res://datos/mando.gd")
const MejCamp := preload("res://datos/mejoras_campamento.gd")
const Art := preload("res://datos/manifiesto_arte.gd")
const EQ_ICONOS := preload("res://arte/iconos/equipo_iconos.png")
const ESP_ICONOS := preload("res://arte/iconos/especialidades_iconos.png")
const GALONES_TEX := preload("res://arte/iconos/galones.png")
const COMP_TEX := preload("res://arte/iconos/componente.png")
const TALLER_TEX := preload("res://arte/escenarios/taller.png")
const Parapeto := preload("res://vista/parapeto.gd")
const UiEra := preload("res://vista/ui_era.gd")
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

const TABS := ["1 · Clases", "2 · Equipo", "3 · Campamento"]
const SUB_TABS := ["Monedas / Comp.", "Monedas", "Solo Componentes"]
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
var modo_lateral := false  # En Campamento + tab 2 deja ver la base viva a la izquierda
var tab := 0               # 0 Clases, 1 Equipo, 2 Campamento (Solo Componentes)
var clase_sel := "voluntario"
var aviso := ""
var ultimo_ausente := {}
var _hover := Vector2(-1, -1)
var _anim_entrada := 1.0
var _pulso_recien_id := ""
var _pulso_recien_t := 0.0

func _ready() -> void:
	name = "EjercitoPanel"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size = Vector2(1600, 900)
	z_index = 14
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func abrir_panel(p, tab_inicial: int = -1, ensayo_libre: bool = false, lateral_base: bool = false) -> void:
	partida = p
	es_ensayo = ensayo_libre
	modo_lateral = lateral_base
	if tab_inicial >= 0 and tab_inicial < TABS.size():
		tab = tab_inicial
	abierto = true
	aviso = ""
	if partida != null and clase_sel not in partida.descubrimiento.conocidas:
		clase_sel = "voluntario"
	_anim_entrada = 0.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	show()
	queue_redraw()

func cerrar_panel() -> void:
	abierto = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	queue_redraw()

func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _process(delta: float) -> void:
	if not abierto:
		return
	var redibujar := false
	if _anim_entrada < 1.0:
		_anim_entrada = minf(1.0, _anim_entrada + delta * 5.0)
		position = Vector2((1.0 - _ease_out(_anim_entrada)) * 140.0, 0.0) if _es_lateral() else Vector2.ZERO
		redibujar = true
	elif position != Vector2.ZERO:
		position = Vector2.ZERO
		redibujar = true
	if _pulso_recien_t > 0.0:
		_pulso_recien_t = maxf(0.0, _pulso_recien_t - delta)
		redibujar = true
	if redibujar:
		queue_redraw()

func _ease_out(t: float) -> float:
	var inv := 1.0 - clampf(t, 0.0, 1.0)
	return 1.0 - inv * inv * inv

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

func _es_lateral() -> bool:
	return modo_lateral and tab == 2

func _rect_panel() -> Rect2:
	return Rect2(780, 88, 800, 774) if _es_lateral() else Rect2(130, 52, 1340, 796)

func _rect_tab(i: int) -> Rect2:
	if _es_lateral():
		return Rect2(800 + i * 204, 150, 194, 46)
	return Rect2(160 + i * 356, 122, 344, 50)

func _rect_cerrar() -> Rect2:
	if _es_lateral():
		return Rect2(1414, 150, 146, 46)
	return Rect2(1260, 122, 180, 50)

func _plural(n: int, sing: String, plur: String) -> String:
	return ("%d %s" if n == 1 else "%d %s") % [n, sing if n == 1 else plur]

func _input(e: InputEvent) -> void:
	if not abierto or partida == null:
		return
	if e is InputEventMouseMotion:
		_hover = get_local_mouse_position()
		var sobre_btn := _rect_cerrar().has_point(_hover)
		if not sobre_btn:
			for i in TABS.size():
				if _rect_tab(i).has_point(_hover):
					sobre_btn = true
					break
		if not sobre_btn and tab == 2:
			var lat_h := _es_lateral()
			for idx in MejCamp.OBRAS_ORDEN.size():
				var ro := Rect2(800 + (idx % 2) * 384, 294 + floori(float(idx) / 2.0) * 98, 372, 90) if lat_h else Rect2(160 + (idx % 3) * 432, 294 + floori(float(idx) / 3.0) * 124, 416, 112)
				if ro.has_point(_hover):
					sobre_btn = true
					break
			if not sobre_btn:
				for di in MejCamp.DOCTRINAS_ORDEN.size():
					var rd := Rect2(800 + (di % 2) * 384, 616 + floori(float(di) / 2.0) * 94, 372, 86) if lat_h else Rect2(160 + di * 324, 576, 308, 168)
					if rd.has_point(_hover):
						sobre_btn = true
						break
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if sobre_btn else Input.CURSOR_ARROW)
		queue_redraw()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_E, KEY_C]:
			cerrar.emit()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode >= KEY_1 and e.keycode <= KEY_3:
			tab = e.keycode - KEY_1
			aviso = ""
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode in [KEY_SPACE, KEY_R, KEY_H, KEY_D, KEY_S, KEY_U, KEY_B]:
			get_viewport().set_input_as_handled()
			return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		# La segunda pulsación sobre una clase recién descubierta no compra un recluta.
		if not e.double_click:
			_clic(get_local_mouse_position())
		get_viewport().set_input_as_handled()

func _clic(pos: Vector2) -> void:
	if _rect_cerrar().has_point(pos) or not _rect_panel().has_point(pos):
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
		2: _clic_base_tecnologia(pos)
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
					aviso = "¡Has descubierto a %s! Recluta en la pestaña Unidades al entrar en combate." % Eq.NOMBRES[r.clase]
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
			if obj.has("clase_equipo"): clase_sel = obj.clase_equipo
			aviso = ""
		return

	# Modo tranquilo (y botones de simulación de ausencia solo en modo ensayo)
	if Rect2(950, 304, 480, 44).has_point(pos):
		partida.tranquilo = not partida.tranquilo
		aviso = "Modo tranquilo: %s." % ("ACTIVO (0 daño a barricada y pelotón)" if partida.tranquilo else "INACTIVO (combate normal)")
		cambio_estado.emit()
		return
	if es_ensayo:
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
				var c := Eq.coste_pieza(clase_sel, pz, int(est.descuento_equipo))
				var r_min := Eq.ronda_pieza(clase_sel, pz)
				var falta_m := maxi(0, c - int(partida.saldo_equipo()))
				if int(est.ronda) < r_min:
					aviso = "Se desbloquea al llegar a la Ronda %d." % r_min
				elif falta_m > 0:
					aviso = "Te faltan %d monedas. Reserva 25 para el Voluntario." % falta_m if partida.preparando() else "Te faltan %d monedas. Consíguelas eliminando infectados." % falta_m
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

func _clic_base_tecnologia(pos: Vector2) -> void:
	var lat := _es_lateral()
	# 6 Mejoras físicas del Campamento (solo Componentes)
	for idx in MejCamp.OBRAS_ORDEN.size():
		var id: String = MejCamp.OBRAS_ORDEN[idx]
		var r := Rect2(800 + (idx % 2) * 384, 294 + floori(float(idx) / 2.0) * 98, 372, 90) if lat else Rect2(160 + (idx % 3) * 432, 294 + floori(float(idx) / 3.0) * 124, 416, 112)
		if r.has_point(pos):
			var res: Dictionary = partida.construir_obra_campamento(id)
			if bool(res.ok):
				aviso = "¡Construida: %s! (-%s)." % [str(MejCamp.OBRAS[id].nombre), _plural(int(res.coste), "Componente", "Componentes")]
				_pulso_recien_id = id
				_pulso_recien_t = 0.85
				obra_construida.emit(id)
				cambio_estado.emit()
			else:
				aviso = str(res.get("motivo", "No disponible"))
			return
	# 4 Doctrinas tácticas del Ingeniero (desbloquear con 1 Comp., cambiar gratis)
	for di in MejCamp.DOCTRINAS_ORDEN.size():
		var d_id: String = MejCamp.DOCTRINAS_ORDEN[di]
		var rd := Rect2(800 + (di % 2) * 384, 616 + floori(float(di) / 2.0) * 94, 372, 86) if lat else Rect2(160 + di * 324, 576, 308, 168)
		if rd.has_point(pos):
			var res_d: Dictionary = partida.desbloquear_doctrina_campamento(d_id)
			if bool(res_d.ok):
				aviso = "Doctrina activa: %s." % str(MejCamp.DOCTRINAS[d_id].nombre)
				obra_construida.emit("doctrina_" + d_id)
				cambio_estado.emit()
			else:
				aviso = str(res_d.get("motivo", "Faltan Componentes"))
			return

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
	var era_niv := clampi(int(era.get("nivel", 0)), 0, 3)

	var lat := _es_lateral()
	var rp := _rect_panel()
	if not lat:
		draw_rect(Rect2(0, 0, 1600, 900), Color(0.012, 0.035, 0.07, 0.82 * _ease_out(_anim_entrada)))
	else:
		# Sombra suave solo a la derecha para dejar ver toda la base viva a la izquierda
		draw_rect(Rect2(760, 82, 840, 818), Color(0.012, 0.035, 0.07, 0.40 * _ease_out(_anim_entrada)))
	UiEra.panel(self, rp, era_niv, UiEra.PRINCIPAL, 14.0)

	# Cabecera: 3 divisas con icono y origen explícito + Era/Rango
	if not lat:
		var r_mon := Rect2(160, 66, 286, 46)
		UiEra.panel(self, r_mon, era_niv, UiEra.SECUNDARIA, 8.0)
		Iconos.pintar(self, Iconos.MONEDA, Vector2(184, 89), 2)
		_texto("%d Monedas" % int(est.monedas), 204, 87, 19, ORO, MONO, 234)
		_texto("Combate · Reclutar y Equipo", 204, 105, 13, NUBE, TEXTO, 234)

		var r_comp := Rect2(458, 66, 306, 46)
		UiEra.panel(self, r_comp, era_niv, UiEra.SECUNDARIA, 8.0)
		draw_texture_rect(COMP_TEX, Rect2(466, 73, 32, 32), false)
		_texto(_plural(int(est.componentes), "Componente", "Componentes"), 504, 87, 19, CIELO, MONO, 250)
		_texto("Liberar zonas · Clases y Camp.", 504, 105, 13, NUBE, TEXTO, 250)

		var r_mer := Rect2(776, 66, 286, 46)
		UiEra.panel(self, r_mer, era_niv, UiEra.SECUNDARIA, 8.0)
		UiEra.icono_merito(self, Rect2(783, 73, 32, 32))
		_texto(_plural(int(est.meritos), "Mérito", "Méritos"), 820, 87, 19, VERDE, MONO, 234)
		_texto("Rondas · Gran Constelación", 820, 105, 13, NUBE, TEXTO, 234)

		var r_era := Rect2(1074, 66, 366, 46)
		UiEra.panel(self, r_era, era_niv, UiEra.ACTIVA, 8.0)
		var rg_idx := clampi(int(rango.get("indice", 0)), 0, 7)
		draw_texture_rect_region(GALONES_TEX, Rect2(1082, 70, 38, 38), Art.rect_galon(GALONES_TEX, rg_idx))
		_texto("%s · %s" % [str(era.nombre).to_upper(), str(rango.nombre)], 1126, 87, 18, acento, MONO, 304)
		_texto("Ronda %d · Lugares %d/24 · Progreso permanente" % [int(est.ronda), int(est.lugares)], 1126, 105, 13, NUBE, TEXTO, 304)
	else:
		var r_comp_l := Rect2(800, 100, 304, 42)
		UiEra.panel(self, r_comp_l, era_niv, UiEra.SECUNDARIA, 8.0)
		draw_texture_rect(COMP_TEX, Rect2(808, 105, 32, 32), false)
		_texto(_plural(int(est.componentes), "Componente", "Componentes"), 846, 128, 18, CIELO, MONO, 248)
		var r_era_l := Rect2(1116, 100, 444, 42)
		UiEra.panel(self, r_era_l, era_niv, UiEra.ACTIVA, 8.0)
		var rg_l := clampi(int(rango.get("indice", 0)), 0, 7)
		draw_texture_rect_region(GALONES_TEX, Rect2(1124, 104, 34, 34), Art.rect_galon(GALONES_TEX, rg_l))
		_texto("TALLER EN DIRECTO · %s" % str(era.nombre).to_upper(), 1164, 128, 18, acento, MONO, 386)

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
		if (i == 0 and hay_desc) or (i == 1 and est.siguiente_objetivo.has("clase_equipo")):
			draw_circle(Vector2(r.position.x + r.size.x - 14.0, r.position.y + 14.0), 6.0, ORO if not act else NEGRO)

	var rc := _rect_cerrar()
	draw_rect(rc, Color("2e4459") if rc.has_point(_hover) else Color("253748"))
	draw_rect(rc, PAPEL, false, 2.0)
	_texto("Volver (Esc)", rc.position.x + 6, rc.position.y + (29 if lat else 32), 18 if lat else 19, PAPEL, TEXTO, rc.size.x - 12, true)
	if lat:
		draw_rect(Rect2(800, 204, 760, 2), BORDE)
	else:
		draw_rect(Rect2(160, 180, 1280, 2), BORDE)

	match tab:
		0: _dibujar_clases(est)
		1: _dibujar_equipo(est)
		2: _dibujar_base_tecnologia(est)

	# Pie de estado + pausa garantizada
	if lat:
		draw_rect(Rect2(800, 804, 760, 2), BORDE)
		var pie_l := "Pulsa Construir y mira tu base cambiar en directo."
		if not aviso.is_empty(): pie_l = aviso
		_texto(pie_l, 800, 836, 16, VERDE if aviso.is_empty() else ORO, TEXTO, 550)
		_texto("1–3 · Esc Volver", 1364, 836, 15, NUBE, MONO, 196, true)
	else:
		draw_rect(Rect2(160, 774, 1280, 2), BORDE)
		var pie_txt := "PAUSA  ·  H mejora el pelotón durante la expedición. Las estrellas del Campamento son permanentes."
		if not partida.en_marcha():
			pie_txt = "El equipo viaja con tus tropas. Conservas las clases descubiertas aunque pierdas la expedición."
		if partida.preparando() and tab == 1: pie_txt = "Guardamos 25 monedas para tu primer Voluntario."
		if not aviso.is_empty(): pie_txt = aviso
		_texto(pie_txt, 160, 814, 19, VERDE if aviso.is_empty() else ORO, TEXTO, 1020)
		_texto("1–3 Pestañas · Esc Volver", 1190, 814, 17, NUBE, MONO, 250, true)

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
			var falta_c := maxi(1, int(item.coste_componentes) - int(est.componentes))
			var txt_d := "Descubrir ahora · %d Comp." % int(item.coste_componentes) if puede_d else ("Falta 1 Comp. (libera zona)" if falta_c == 1 else "Faltan %d Comp. (libera zona)" % falta_c)
			_texto(txt_d, btn_desc.position.x + 8, btn_desc.position.y + 32, 18, NEGRO if puede_d else NUBE, TEXTO, 356, true)
		else:
			_dibujar_retrato(i, Rect2(170, y + 8, 64, 64), true)
			_texto("0%d · Bloqueada — descubre antes la clase 0%d" % [i + 1, i], 246, y + 48, 18, NUBE, MONO, 660)

	# Columna derecha · 1) Tarjeta "Siguiente objetivo"
	var obj: Dictionary = est.get("siguiente_objetivo", {})
	var urg: bool = bool(obj.get("urgente", false))
	draw_rect(Rect2(950, 196, 480, 92), Color("192d3d") if urg else Color("112130"))
	draw_rect(Rect2(950, 196, 480, 92), ORO if urg else CIELO, false, 2.0)
	_texto("ABRIR EQUIPO  ›" if obj.has("clase_equipo") else "SIGUIENTE OBJETIVO", 966, 218, 14, ORO if urg else CIELO, MONO, 448)
	_texto(str(obj.get("titulo", "")), 966, 246, 22, PAPEL, TITULO, 448)
	_texto(str(obj.get("detalle", "")), 966, 272, 14, NUBE, TEXTO, 448)

	# 2) Modo tranquilo y Tiempo ausente
	var b_tr := Rect2(950, 304, 480, 44)
	draw_rect(b_tr, VERDE if bool(est.tranquilo) else AZUL)
	draw_rect(b_tr, VERDE if bool(est.tranquilo) else BORDE, false, 1.5)
	_texto("Modo tranquilo: %s" % ("ACTIVO (0 daño)" if bool(est.tranquilo) else "INACTIVO (normal)"), b_tr.position.x + 10, b_tr.position.y + 29, 18, NEGRO if bool(est.tranquilo) else PAPEL, TEXTO, 460, true)

	if es_ensayo:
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
		draw_rect(Rect2(950, 366, 480, 378), Color("112130"))
		draw_rect(Rect2(950, 366, 480, 378), era.color_acento, false, 2.0)
		_texto("GUÍA RÁPIDA DE RECURSOS", 968, 396, 16, era.color_acento, MONO, 444)
		_texto("Monedas   ·   Recluta y compra equipo.", 968, 430, 19, ORO, TEXTO, 444)
		_texto("H   ·   Mejora al pelotón en esta expedición.", 968, 460, 19, PAPEL, TEXTO, 444)
		_texto("Componentes   ·   Descubre clases y construye.", 968, 490, 19, CIELO, TEXTO, 444)
		_texto("Méritos   ·   Enciende estrellas permanentes.", 968, 520, 19, VERDE, TEXTO, 444)
		_texto("Auto   ·   Recluta con monedas si lo activas.", 968, 552, 19, NUBE, TEXTO, 444)
		draw_rect(Rect2(968, 578, 444, 2), BORDE)
		Parapeto.pintar_era(self, Vector2(1024, 694), Vector2(96, 70), 1.0, false, int(era.nivel), 0.0)
		var dm_c: Dictionary = est.get("muro_desglose", {})
		var res_c := "%d PV/tramo" % int(dm_c.get("pv_actual", fort.pv_max))
		if int(dm_c.get("bono_total", 0)) > 0:
			res_c += " (Base %d + %d)" % [int(dm_c.get("base_era", 14)), int(dm_c.get("bono_total", 0))]
		_texto("%s · %d/24 lugares" % [str(era.nombre), int(est.lugares)], 1086, 618, 22, PAPEL, TITULO, 326)
		_texto(res_c, 1086, 642, 14, era.color_acento, MONO, 326)
		var tono_tramo := VERDE if int(fort.brechas) == 0 else ROJO
		_texto("  ".join(tr_cortos.slice(0, 4)), 1086, 668, 15, tono_tramo, MONO, 326)
		if tr_cortos.size() > 4: _texto("  ".join(tr_cortos.slice(4)), 1086, 692, 15, tono_tramo, MONO, 326)
		_texto("Tu base conserva su nivel aunque caiga el muro.", 968, 725, 17, NUBE, TEXTO, 444)

func _efecto_equipo(ficha: Dictionary) -> String:
	var dano := "+%d %% daño" % int(ficha.dano_pct)
	var extra := ""
	if ficha.has("pv"): extra = "+%d PV" % ficha.pv
	elif ficha.get("proy", 0) > 0: extra = "+%d proyectil" % ficha.proy if ficha.proy == 1 else "+%d proyectiles" % ficha.proy
	elif ficha.get("cad_pct", 0) > 0: extra = "+%d %% cadencia" % ficha.cad_pct
	elif ficha.get("perf", 0) > 0: extra = "+%d perforación" % ficha.perf
	elif ficha.get("fuego", 0) > 0: extra = "+%d fuego" % ficha.fuego
	elif ficha.get("fuego_dano", 0) > 0: extra = "+%d fuego" % ficha.fuego_dano
	elif ficha.get("blindaje", 0) > 0: extra = "Antiblindaje"
	return dano if extra.is_empty() else dano + "  ·  " + extra

func _dibujar_equipo(est: Dictionary) -> void:
	var saldo: int = partida.saldo_equipo()
	draw_texture_rect(TALLER_TEX, Rect2(150, 184, 1300, 586), false, Color(0.55, 0.58, 0.65, 0.16))
	_dibujar_selector_clase(est)
	var arm = partida.armamento
	var c_idx := maxi(0, Eq.CLASES.find(clase_sel))
	var combo_info: Dictionary = Eq.COMBOS[clase_sel]
	var c_on: bool = arm.combo_activo(clase_sel)
	draw_texture_rect_region(EQ_ICONOS, Rect2(160, 242, 34, 34), Art.rect_equipo(c_idx, 7))
	_texto("EQUIPO CON MONEDAS · ◆ Combo %s: %s (%s)" % [str(combo_info.nombre), str(combo_info.desc), "ACTIVO" if c_on else "requiere " + ", ".join(combo_info.piezas)],
		202, 266, 18, ORO if c_on else CIELO, TEXTO, 1236)
	var kit: Dictionary = Eq.KITS[clase_sel]
	for idx in Eq.PIEZAS.size():
		var pz: String = Eq.PIEZAS[idx]
		var info: Dictionary = kit[pz]
		var r := Rect2(160 + (idx % 4) * 320, 286 + floori(float(idx) / 4.0) * 102, 306, 88)
		var tiene: bool = pz in arm.compradas(clase_sel)
		var disp: bool = arm.puede_comprar_pieza(clase_sel, pz, saldo, int(est.ronda), int(est.descuento_equipo))
		var en_c: bool = pz in combo_info.piezas
		draw_rect(r, Color("1f4634ee") if tiene else (Color("20384eee") if disp else Color("121f2bee")))
		draw_rect(r, ORO if en_c else (VERDE if tiene else (CIELO if disp else BORDE)), false, 2.0)
		var ic_r := Rect2(r.position.x + 8, r.position.y + 14, 60, 60)
		draw_rect(ic_r, Color("0a1420"))
		draw_texture_rect_region(EQ_ICONOS, ic_r.grow(-2), Art.rect_equipo(c_idx, idx), Color.WHITE if (tiene or disp) else Color(0.62, 0.68, 0.76, 0.85))
		draw_rect(ic_r, ORO if en_c else BORDE, false, 1.0)
		_texto(("◆ " if en_c else "") + str(info.nombre), r.position.x + 76, r.position.y + 26, 20, PAPEL if tiene or disp else NUBE, TEXTO, 222)
		_texto(_efecto_equipo(info), r.position.x + 76, r.position.y + 49, 16, PAPEL if tiene or disp else NUBE, TEXTO, 222)
		var coste := Eq.coste_pieza(clase_sel, pz, int(est.descuento_equipo))
		var r_min := Eq.ronda_pieza(clase_sel, pz)
		var pie := "Comprar · %d m" % coste
		if tiene: pie = "EQUIPADA ✓"
		elif int(est.ronda) < r_min: pie = "Ronda %d · %d m" % [r_min, coste]
		elif saldo < coste: pie = "Faltan %d m (%d m)" % [coste - saldo, coste]
		elif not disp:
			for req in info.req:
				if req not in arm.compradas(clase_sel):
					pie = "Falta " + str(kit[req].nombre)
					break
		_texto(pie, r.position.x + 76, r.position.y + 75, 16, VERDE if tiene else (ORO if disp else NUBE), MONO, 222)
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
			draw_texture_rect_region(ESP_ICONOS, Rect2(rr.position.x + 8, rr.position.y + 5, 36, 36), Art.rect_espec(ri, 0))
			_texto("%s (%d/4)%s" % [str(info_r.nombre), arm.espec[clase_sel][rm].size(), " · ACTIVA" if act else " · Cambiar gratis"],
				rr.position.x + 48, rr.position.y + 30, 18, NEGRO if act else PAPEL, TEXTO, 356, true)
		var activa: String = str(arm.rama_activa[clase_sel])
		if activa.is_empty():
			var efectos := ["Más balas por segundo", "Atraviesa filas y blindaje", "Fuego que ignora la coraza"]
			for ri in Eq.RAMAS_ESPEC.size():
				var rm: String = Eq.RAMAS_ESPEC[ri]
				var x := 160 + ri * 426
				_texto(efectos[ri], x, 599, 22, Eq.ESPECIALIDADES[rm].color, TEXTO, 412, true)
				_texto("Primera mejora · %d monedas" % Eq.coste_especialidad(clase_sel, rm, "inicio"), x, 632, 18, PAPEL, TEXTO, 412, true)
			_texto("Selecciona una especialidad arriba. Cambiar es gratis y conservas lo comprado en las otras dos.", 164, 688, 21, NUBE, TEXTO, 1272, true)
		else:
			var r_act_i := maxi(0, Eq.RAMAS_ESPEC.find(activa))
			var tabla: Dictionary = Eq.ESPECIALIDADES[activa].nodos
			for ni in Eq.ORDEN_ESPEC.size():
				var nd: String = Eq.ORDEN_ESPEC[ni]
				var fn: Dictionary = tabla[nd]
				var rn := Rect2(160 + ni * 320, 576, 306, 92)
				var tn: bool = nd in arm.espec[clase_sel][activa]
				var dn: bool = arm.puede_comprar_especialidad(clase_sel, nd, saldo)
				draw_rect(rn, Color("3c331cee") if tn else (Color("1e3447ee") if dn else Color("121f2bee")))
				draw_rect(rn, Eq.ESPECIALIDADES[activa].color if tn or dn else BORDE, false, 2.0)
				var ic_n := Rect2(rn.position.x + 8, rn.position.y + 16, 60, 60)
				draw_rect(ic_n, Color("0a1420"))
				draw_texture_rect_region(ESP_ICONOS, ic_n.grow(-2), Art.rect_espec(r_act_i, ni + 1), Color.WHITE if (tn or dn) else Color(0.62, 0.68, 0.76, 0.85))
				_texto(str(fn.nombre), rn.position.x + 76, rn.position.y + 28, 17, PAPEL if tn or dn else NUBE, TEXTO, 222)
				_texto(_efecto_equipo(fn), rn.position.x + 76, rn.position.y + 52, 16, NUBE, TEXTO, 222)
				var precio := Eq.coste_especialidad(clase_sel, activa, nd)
				var pie_n := "INVERTIDA ✓" if tn else "Mejorar · %d m" % precio
				if not tn and not dn:
					var reqs: Array = fn.req.filter(func(id): return id not in arm.espec[clase_sel][activa])
					pie_n = "Faltan %d m" % (precio - saldo) if reqs.is_empty() else "Falta " + str(tabla[reqs[0]].nombre)
				_texto(pie_n, rn.position.x + 76, rn.position.y + 78, 16, ORO if tn or dn else NUBE, MONO, 222)
				if rn.has_point(_hover):
					_texto(str(fn.desc), 164, 700, 21, PAPEL, TEXTO, 1272, true)
	var perf: Dictionary = arm.perfil_disparo(clase_sel, {})
	_texto("Perfil %s · Daño %d · Cadencia %d pasos · Perforación %d · Fuego %d · Aspecto: %s" % [
		Eq.NOMBRES[clase_sel], int(perf.dano), int(perf.intervalo), int(perf.perforacion), int(perf.fuego_dano),
		arm.nombre_aspecto_definitivo(clase_sel) if arm.aspecto_definitivo(clase_sel) else "en progreso"
	], 160, 738, 16, CIELO, MONO, 1280)

func _texto_desglose_muro(dm: Dictionary, fallback_pv: int) -> String:
	if dm.is_empty():
		return "%d PV/tramo" % fallback_pv
	var pv_act := int(dm.get("pv_actual", fallback_pv))
	var base_e := int(dm.get("base_era", pv_act))
	var bono := int(dm.get("bono_total", 0))
	var s := "%d PV/tramo (Base %d)" % [pv_act, base_e] if bono == 0 else (
		"%d PV/tramo (Base %d + %d bonos)" % [pv_act, base_e, bono] if bono > 0 else
		"%d PV/tramo (Base %d %d)" % [pv_act, base_e, bono]
	)
	if bool(dm.get("en_combate", false)) and int(dm.get("dano_actual", 0)) > 0:
		s += " · Daño -%d PV" % int(dm.get("dano_actual", 0))
	return s

func _dibujar_base_tecnologia(est: Dictionary) -> void:
	# Cabecera limpia: muestra la resistencia REAL aplicada (R01) + singular/plural limpio (R03)
	var era: Dictionary = est.era
	var era_niv := clampi(int(era.get("nivel", 0)), 0, 3)
	var comp: int = int(est.componentes)
	var dm: Dictionary = est.get("muro_desglose", {})
	var pv_real: int = int(dm.get("pv_actual", est.get("fortificacion", {}).get("pv_max", era.resistencia_base)))
	var txt_muro := _texto_desglose_muro(dm, pv_real)
	var lat := _es_lateral()

	if lat:
		UiEra.panel(self, Rect2(800, 214, 760, 56), era_niv, UiEra.SECUNDARIA, 8.0)
		_texto("MURO: %s  ·  %s" % [txt_muro, str(era.nombre)], 816, 238, 16, era.color_acento, MONO, 728)
		_texto("Las Eras también suben gratis al liberar cada región (Z03, Z06, Z09).", 816, 258, 13, NUBE, TEXTO, 720)
		_texto("OBRAS DEL CAMPAMENTO (SOLO COMPONENTES)", 800, 286, 14, VERDE, MONO, 760)
		var desc_obras_cortas := {
			"estacas_camp": "+6 PV a cada tramo de barricada.",
			"taller_camp": "Reparar cura +12 PV y cuesta 12 m.",
			"almacen_camp": "+20 monedas iniciales por expedición.",
			"era_puesto": "Sube a Puesto avanzado (70 PV/tramo).",
			"era_operaciones": "Sube a Operaciones (100 PV/tramo).",
			"era_mando": "Cuartel Mando (140 PV/tramo, +1 rep.).",
		}
		for idx in MejCamp.OBRAS_ORDEN.size():
			var id: String = MejCamp.OBRAS_ORDEN[idx]
			var info: Dictionary = MejCamp.OBRAS[id]
			var r := Rect2(800 + (idx % 2) * 384, 294 + floori(float(idx) / 2.0) * 98, 372, 90)
			var construida: bool = id in partida.campamento.obras
			var chk: Dictionary = partida.campamento.puede_construir_obra(id, comp, era_niv)
			var alcanzada: bool = bool(chk.get("alcanzada", false))
			var completada: bool = construida or alcanzada
			var puede: bool = bool(chk.ok)
			var hov := r.has_point(_hover)
			UiEra.panel(self, r, era_niv, UiEra.ACTIVA if completada else (UiEra.PRINCIPAL if puede else UiEra.SECUNDARIA), 8.0, Color.WHITE.lightened(0.08) if (hov and puede) else Color.WHITE)
			var r_ico := Rect2(r.position.x + 10, r.position.y + 8, 44, 44)
			UiEra.icono_obra(self, r_ico, id, Color.WHITE if (completada or puede) else Color(0.55, 0.62, 0.72, 0.85))
			_texto(str(info.nombre), r.position.x + 62, r.position.y + 24, 19, PAPEL if (completada or puede) else NUBE, TITULO, 298)
			_texto(str(desc_obras_cortas.get(id, info.desc)), r.position.x + 62, r.position.y + 44, 12, NUBE, TEXTO, 298)
			var pill := Rect2(r.position.x + 10, r.position.y + 56, 352, 26)
			draw_rect(pill, VERDE if completada else (CIELO if puede else Color("162330")))
			_texto(str(chk.motivo), pill.position.x + 6, pill.position.y + 18, 14, NEGRO if (completada or puede) else NUBE, MONO, 340, true)
			if _pulso_recien_t > 0.0 and _pulso_recien_id == id:
				draw_rect(r.grow(2.0), Color(ORO, clampf(_pulso_recien_t / 0.85, 0.0, 1.0)), false, 3.0)

		var desc_doc_cortas := {
			"sanidad": "+20 % vida y +3 PV c/10 bajas.",
			"balistica": "+15 % daño y +1 perf. cada 4.º tiro.",
			"logistica": "+20 % monedas por bajas.",
			"tacticas": "+25 % vs Blindados/Jefes, -25 % contraat.",
		}
		_texto("DOCTRINAS TÁCTICAS (1 COMP. · CAMBIO GRATIS)", 800, 606, 14, CIELO, MONO, 760)
		for di in MejCamp.DOCTRINAS_ORDEN.size():
			var d_id: String = MejCamp.DOCTRINAS_ORDEN[di]
			var d_info: Dictionary = MejCamp.DOCTRINAS[d_id]
			var rd := Rect2(800 + (di % 2) * 384, 616 + floori(float(di) / 2.0) * 94, 372, 86)
			var inv: bool = d_id in partida.campamento.doctrinas
			var act: bool = partida.campamento.doctrina_activa == d_id
			var chk_d: Dictionary = partida.campamento.puede_desbloquear_doctrina(d_id, comp)
			var puede_d: bool = bool(chk_d.ok)
			UiEra.panel(self, rd, era_niv, UiEra.ACTIVA if act else (UiEra.PRINCIPAL if (inv or puede_d) else UiEra.SECUNDARIA), 8.0)
			UiEra.icono_doctrina(self, Rect2(rd.position.x + 10, rd.position.y + 8, 40, 40), d_id, Color.WHITE if (act or inv or puede_d) else Color(0.55, 0.62, 0.72, 0.85))
			_texto(str(d_info.nombre), rd.position.x + 56, rd.position.y + 24, 19, ORO if act else d_info.color, TITULO, 304)
			_texto(str(desc_doc_cortas.get(d_id, d_info.desc)), rd.position.x + 56, rd.position.y + 44, 12, PAPEL if (inv or puede_d) else NUBE, TEXTO, 304)
			var btn_d := Rect2(rd.position.x + 10, rd.position.y + 53, 352, 26)
			draw_rect(btn_d, ORO if act else (VERDE if inv else (CIELO if puede_d else Color("162330"))))
			_texto(str(chk_d.motivo), btn_d.position.x + 6, btn_d.position.y + 18, 14, NEGRO if (act or inv or puede_d) else NUBE, MONO, 340, true)
		return

	UiEra.panel(self, Rect2(160, 190, 1280, 72), era_niv, UiEra.PRINCIPAL, 10.0)
	Parapeto.pintar_era(self, Vector2(214, 254), Vector2(84, 56), 1.0, false, era_niv, 0.0)
	_texto("CAMPAMENTO · ERA %s  ·  %s" % [str(era.nombre).to_upper(), txt_muro], 272, 220, 22, era.color_acento, TITULO, 860)
	_texto("Las Eras suben gratis al liberar regiones (o adelántalas aquí con Comp.). La veteranía se sube en combate (H).", 272, 246, 14, NUBE, TEXTO, 840)
	draw_texture_rect(COMP_TEX, Rect2(1148, 210, 32, 32), false)
	_texto(("%d Comp. disponible" if comp == 1 else "%d Comp. disponibles") % comp, 1184, 233, 18, CIELO, MONO, 244)

	# Bloque 1: 6 Mejoras Físicas del Campamento (Caja de herramientas) con sus 6 iconos pixel-art
	_texto("CAJA DE HERRAMIENTAS · OBRAS Y EVOLUCIÓN DEL CAMPAMENTO (COMPONENTES)", 160, 284, 15, VERDE, MONO, 1280)
	for idx in MejCamp.OBRAS_ORDEN.size():
		var id: String = MejCamp.OBRAS_ORDEN[idx]
		var info: Dictionary = MejCamp.OBRAS[id]
		var r := Rect2(160 + (idx % 3) * 432, 294 + floori(float(idx) / 3.0) * 124, 416, 112)
		var construida: bool = id in partida.campamento.obras
		var chk: Dictionary = partida.campamento.puede_construir_obra(id, comp, era_niv)
		var alcanzada: bool = bool(chk.get("alcanzada", false))
		var completada: bool = construida or alcanzada
		var puede: bool = bool(chk.ok)
		var hov := r.has_point(_hover)
		var var_o := UiEra.ACTIVA if completada else (UiEra.PRINCIPAL if puede else UiEra.SECUNDARIA)
		UiEra.panel(self, r, era_niv, var_o, 10.0, Color.WHITE.lightened(0.08) if (hov and puede) else Color.WHITE)
		var r_ico := Rect2(r.position.x + 12, r.position.y + 12, 52, 52)
		draw_rect(r_ico, Color("0a1420"))
		UiEra.icono_obra(self, r_ico.grow(-2), id, Color.WHITE if (completada or puede) else Color(0.55, 0.62, 0.72, 0.85))
		_texto(str(info.nombre), r.position.x + 74, r.position.y + 30, 21, PAPEL if (completada or puede) else NUBE, TITULO, 330)
		_texto(str(info.desc), r.position.x + 74, r.position.y + 54, 14, NUBE, TEXTO, 330)
		var pill := Rect2(r.position.x + 12, r.position.y + 72, 392, 30)
		draw_rect(pill, VERDE if completada else (CIELO if puede else Color("162330")))
		_texto(str(chk.motivo), pill.position.x + 6, pill.position.y + 21, 15, NEGRO if (completada or puede) else NUBE, MONO, 380, true)
		if _pulso_recien_t > 0.0 and _pulso_recien_id == id:
			draw_rect(r.grow(2.0), Color(ORO, clampf(_pulso_recien_t / 0.85, 0.0, 1.0)), false, 3.0)

	# Bloque 2: 4 Doctrinas Tácticas (Ingeniero — desbloquear con 1 Comp., cambiar gratis) con 4 sellos pixel-art
	_texto("INGENIERO · DOCTRINAS TÁCTICAS (1 COMP. PARA DESBLOQUEAR · CAMBIO GRATUITO)", 160, 566, 15, CIELO, MONO, 1280)
	for di in MejCamp.DOCTRINAS_ORDEN.size():
		var d_id: String = MejCamp.DOCTRINAS_ORDEN[di]
		var d_info: Dictionary = MejCamp.DOCTRINAS[d_id]
		var rd := Rect2(160 + di * 324, 576, 308, 168)
		var inv: bool = d_id in partida.campamento.doctrinas
		var act: bool = partida.campamento.doctrina_activa == d_id
		var chk_d: Dictionary = partida.campamento.puede_desbloquear_doctrina(d_id, comp)
		var puede_d: bool = bool(chk_d.ok)
		var col_d: Color = d_info.color
		var var_d := UiEra.ACTIVA if act else (UiEra.PRINCIPAL if (inv or puede_d) else UiEra.SECUNDARIA)
		UiEra.panel(self, rd, era_niv, var_d, 10.0)
		var r_dic := Rect2(rd.position.x + 12, rd.position.y + 10, 44, 44)
		draw_rect(r_dic, Color("0a1420"))
		UiEra.icono_doctrina(self, r_dic.grow(-2), d_id, Color.WHITE if (act or inv or puede_d) else Color(0.55, 0.62, 0.72, 0.85))
		_texto(str(d_info.nombre), rd.position.x + 64, rd.position.y + 38, 22, ORO if act else col_d, TITULO, 232)
		# Descripción en 2-3 líneas limpias
		var pals := str(d_info.desc).split(" ")
		var lin := ""
		var dy := rd.position.y + 72.0
		for pal in pals:
			var cand := pal if lin.is_empty() else (lin + " " + pal)
			if TEXTO.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 282.0:
				_texto(lin, rd.position.x + 12, dy, 14, PAPEL if (inv or puede_d) else NUBE, TEXTO, 284)
				dy += 18.0
				lin = pal
			else:
				lin = cand
		if not lin.is_empty():
			_texto(lin, rd.position.x + 12, dy, 14, PAPEL if (inv or puede_d) else NUBE, TEXTO, 284)
		var btn_d := Rect2(rd.position.x + 12, rd.position.y + 124, 284, 34)
		draw_rect(btn_d, ORO if act else (VERDE if inv else (CIELO if puede_d else Color("162330"))))
		_texto(str(chk_d.motivo), btn_d.position.x + 6, btn_d.position.y + 23, 15, NEGRO if (act or inv or puede_d) else NUBE, TEXTO, 272, true)

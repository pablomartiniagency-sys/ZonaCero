extends Control
## Panel integrado en campaña para D02 (Equipo y especializaciones), D03 (Veteranía 72 y
## Tecnología 43 + Doctrinas), D04 (Ocultación de clases y automatización solo con monedas),
## D05 (Modo tranquilo y tiempo ausente) y D06 (Evolución Refugio -> Mando y Rango).
## Pausa el combate y la automatización mientras permanece abierto.

signal cerrar
signal cambio_estado
signal simular_ausencia(segundos: float)

const Eq := preload("res://datos/equipo.gd")
const Vet := preload("res://datos/veterania.gd")
const Tec := preload("res://datos/tecnologia.gd")
const Mando := preload("res://datos/mando.gd")
const Auto := preload("res://simulacion/automatizacion.gd")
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

const TABS := ["1 · Equipo (D02)", "2 · Veteranía (72)", "3 · Tecnología (43)", "4 · Clases y Auto"]
const RAMAS_TEC := ["base", "sanidad", "balistica", "logistica", "tacticas"]
const NOMBRES_TEC := {"base": "Base (19)", "sanidad": "Sanidad (6)", "balistica": "Balística (6)", "logistica": "Logística (6)", "tacticas": "Tácticas (6)"}

var partida = null
var abierto := false
var es_ensayo := false
var tab := 0               # 0 Equipo, 1 Veteranía, 2 Tecnología, 3 Clases/Auto/Ausente
var clase_sel := "voluntario"
var rama_tec := "base"
var pag_base := 0          # 0 = Niveles 1..12, 1 = 7 Proyectos
var aviso := ""
var ultimo_ausente := {}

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
	aviso = "Ausencia simulada: %d s (%d pasos) · +%d bajas · +%d monedas · parada: %s (%.1f ms)" % [
		int(round(float(inf.get("segundos_simulados", 0.0)))),
		int(inf.get("pasos_simulados", 0)),
		int(inf.get("bajas_ganadas", 0)),
		int(inf.get("monedas_ganadas", 0)),
		str(inf.get("motivo_parada", "")),
		float(inf.get("coste_ms", 0.0)),
	]
	queue_redraw()

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar := false) -> void:
	var s := tam
	if w > 0.0:
		while s > 12 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
			s -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)

func _rect_tab(i: int) -> Rect2:
	return Rect2(160 + i * 270, 108, 258, 52)

func _rect_cerrar() -> Rect2:
	return Rect2(1260, 108, 180, 52)

func _input(e: InputEvent) -> void:
	if not abierto or partida == null:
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
		elif e.keycode in [KEY_SPACE, KEY_R, KEY_C, KEY_H, KEY_D, KEY_S]:
			get_viewport().set_input_as_handled()
			return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_clic(e.position)
		get_viewport().set_input_as_handled()

func _clic(pos: Vector2) -> void:
	if _rect_cerrar().has_point(pos) or not Rect2(130, 62, 1340, 776).has_point(pos):
		cerrar.emit()
		return
	for i in TABS.size():
		if _rect_tab(i).has_point(pos):
			tab = i
			aviso = ""
			queue_redraw()
			return
	match tab:
		0: _clic_equipo(pos)
		1: _clic_veterania(pos)
		2: _clic_tecnologia(pos)
		3: _clic_clases_auto(pos)
	queue_redraw()

func _clic_selector_clase(pos: Vector2) -> bool:
	var conocidas: Array = partida.descubrimiento.conocidas
	for i in conocidas.size():
		var r := Rect2(160 + i * 204, 182, 194, 42)
		if r.has_point(pos):
			clase_sel = str(conocidas[i])
			aviso = ""
			return true
	return false

func _clic_equipo(pos: Vector2) -> void:
	if _clic_selector_clase(pos):
		return
	var arm = partida.armamento
	# 7 piezas de Equipo
	for idx in Eq.PIEZAS.size():
		var r := Rect2(160 + (idx % 4) * 320, 274 + floori(float(idx) / 4.0) * 104, 306, 90)
		if r.has_point(pos):
			var pz: String = Eq.PIEZAS[idx]
			if partida.comprar_pieza_campana(clase_sel, pz):
				aviso = "Comprada pieza %s de %s." % [Eq.KITS[clase_sel][pz].nombre, Eq.NOMBRES[clase_sel]]
				cambio_estado.emit()
			elif pz in arm.compradas(clase_sel):
				aviso = "Esa pieza ya está equipada."
			else:
				aviso = "Faltan monedas (%d m), ronda o requisito previo." % Eq.coste_pieza(clase_sel, pz)
			return
	# Especializaciones (si 7 piezas completas)
	if arm.completo(clase_sel):
		for ri in Eq.RAMAS_ESPEC.size():
			var rm: String = Eq.RAMAS_ESPEC[ri]
			var rr := Rect2(160 + ri * 426, 514, 412, 48)
			if rr.has_point(pos):
				if partida.elegir_rama_campana(clase_sel, rm):
					aviso = "Especialidad cambiada gratis a %s (inversiones previas conservadas)." % Eq.ESPECIALIDADES[rm].nombre
					cambio_estado.emit()
				return
		var activa: String = str(arm.rama_activa[clase_sel])
		if not activa.is_empty():
			for ni in Eq.ORDEN_ESPEC.size():
				var nd: String = Eq.ORDEN_ESPEC[ni]
				var rn := Rect2(160 + ni * 320, 578, 306, 92)
				if rn.has_point(pos):
					if partida.comprar_espec_campana(clase_sel, nd):
						aviso = "Invertido %s en %s." % [Eq.ESPECIALIDADES[activa].nodos[nd].nombre, Eq.ESPECIALIDADES[activa].nombre]
						cambio_estado.emit()
					else:
						aviso = "Revisa requisitos o monedas (%d m)." % Eq.coste_especialidad(clase_sel, activa, nd)
					return

func _clic_veterania(pos: Vector2) -> void:
	if _clic_selector_clase(pos):
		return
	var ramas: Array = Vet.RAMAS[clase_sel]
	for ri in ramas.size():
		var rama: Dictionary = ramas[ri]
		var y := 268 + ri * 144
		var btn := Rect2(1196, y + 36, 232, 62)
		if btn.has_point(pos):
			if partida.comprar_veterania_campana(clase_sel, str(rama.id)):
				aviso = "Veteranía mejorada en %s (%s)." % [Eq.NOMBRES[clase_sel], str(rama.nombre)]
				cambio_estado.emit()
			else:
				aviso = "Requiere más méritos o alcanzar la ronda de descubrimiento."
			return

func _clic_tecnologia(pos: Vector2) -> void:
	# Selector de las 5 ramas de Tecnología
	for i in RAMAS_TEC.size():
		var r := Rect2(160 + i * 256, 182, 244, 42)
		if r.has_point(pos):
			rama_tec = RAMAS_TEC[i]
			aviso = ""
			return
	# Sub-selector de Base (12 niveles de rango vs 7 proyectos)
	if rama_tec == "base":
		if Rect2(160, 236, 260, 36).has_point(pos):
			pag_base = 0
			return
		if Rect2(432, 236, 260, 36).has_point(pos):
			pag_base = 1
			return
	var ids := _ids_tec_visibles()
	var cols := 4
	var y_ini := 286 if rama_tec == "base" else 250
	for idx in ids.size():
		var r := Rect2(160 + (idx % cols) * 320, y_ini + floori(float(idx) / float(cols)) * 108, 306, 94)
		if r.has_point(pos):
			var id: String = ids[idx]
			if partida.investigar_tec_campana(id):
				aviso = "Tecnología investigada: %s." % str(Tec.NODOS[id].nombre)
				cambio_estado.emit()
			elif id in partida.maestria.tecnologias:
				aviso = "Ya investigada."
			else:
				aviso = "Requiere componentes, requisitos previos o liberar zona %d." % int(Tec.ZONA_REQUERIDA[rama_tec])
			return
	# Botones de cambio gratuito de Doctrina (en la franja inferior de Tecnología)
	var docs: Array = partida.maestria.doctrinas_investigadas()
	for di in docs.size():
		var rd := Rect2(360 + di * 260, 678, 246, 46)
		if rd.has_point(pos):
			if partida.elegir_doctrina_campana(str(docs[di])):
				aviso = "Doctrina activa cambiada gratis a %s." % str(Tec.DOCTRINAS[docs[di]].nombre)
				cambio_estado.emit()
			return

func _clic_clases_auto(pos: Vector2) -> void:
	var est: Dictionary = partida.estado_ejercito()
	var panel_c: Array = est.panel_clases
	for i in panel_c.size():
		var item: Dictionary = panel_c[i]
		var y := 196 + i * 88
		if not bool(item.oculta):
			var cl: String = str(item.clase)
			var btn_rec := Rect2(560, y + 16, 178, 48)
			var btn_auto := Rect2(748, y + 16, 168, 48)
			if btn_rec.has_point(pos):
				if partida.reclutar_clase_campana(cl):
					aviso = "Reclutada unidad de %s con monedas." % str(item.nombre)
					cambio_estado.emit()
				else:
					aviso = "Revisa monedas, ronda mínima (%d) o tope del puesto." % int(item.ronda_min)
				return
			if btn_auto.has_point(pos):
				var nuevo := not bool(est.auto_reclutar.get(cl, false))
				partida.fijar_auto_campana(cl, nuevo)
				aviso = "Auto-reclutar %s (solo monedas): %s." % [str(item.nombre), "ACTIVO" if nuevo else "INACTIVO"]
				cambio_estado.emit()
				return
		elif bool(item.get("descubrible", false)):
			var btn_desc := Rect2(560, y + 16, 356, 48)
			if btn_desc.has_point(pos):
				var r: Dictionary = partida.descubrir_clase_campana()
				if r.ok:
					aviso = "¡Clase descubierta: %s! (gastados %d comp.; tus monedas siguen intactas)." % [Eq.NOMBRES[r.clase], int(r.coste_componentes)]
					cambio_estado.emit()
				else:
					aviso = "Necesitas %d componente(s) para descubrir la siguiente clase." % int(item.coste_componentes)
				return
	# Columna derecha: Modo tranquilo (D05) y Simulación de tiempo ausente (D05)
	if Rect2(950, 232, 480, 56).has_point(pos):
		partida.tranquilo = not partida.tranquilo
		aviso = "Modo tranquilo: %s." % ("ACTIVO (sin daño al pelotón ni barricada)" if partida.tranquilo else "INACTIVO (modo normal)")
		cambio_estado.emit()
		return
	if Rect2(950, 360, 232, 54).has_point(pos):
		simular_ausencia.emit(120.0)
		return
	if Rect2(1198, 360, 232, 54).has_point(pos):
		simular_ausencia.emit(600.0)
		return
	# Controles de inspección en vivo en El Pinar (solo en ensayo sin guardado, como --primera-linea)
	if es_ensayo:
		for ei in 4:
			if Rect2(968 + ei * 112, 650, 106, 32).has_point(pos):
				partida.era_ensayo = ei
				aviso = "Vista previa de fortificación en El Pinar: %s." % str(Mando.ERAS[ei].nombre)
				cambio_estado.emit()
				return
		if Rect2(968, 688, 444, 30).has_point(pos):
			partida.desplegar_peloton_ensayo()
			aviso = "Desplegadas las 6 clases + Napalm en El Pinar (modo ensayo sin guardado)."
			cambio_estado.emit()
			return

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

func _draw() -> void:
	if not abierto or partida == null:
		return
	var est: Dictionary = partida.estado_ejercito()
	var era: Dictionary = est.era
	var rango: Dictionary = est.rango
	var acento: Color = era.color_acento

	draw_rect(Rect2(0, 0, 1600, 900), Color("030912c8"))
	draw_rect(Rect2(130, 62, 1340, 776), NEGRO)
	draw_rect(Rect2(130, 62, 1340, 6), acento)
	draw_rect(Rect2(130, 62, 1340, 776), BORDE, false, 2.0)

	# Encabezado de recursos y Era/Rango D06 (con iconos reales)
	_texto("%s · [%s] %s" % [str(era.nombre).to_upper(), str(rango.insignia), str(rango.nombre)], 160, 96, 22, acento, MONO, 480)
	Iconos.pintar(self, Iconos.MONEDA, Vector2(656, 88), 2.5)
	_texto("%d" % int(est.monedas), 680, 96, 22, ORO, MONO, 110)
	_texto("Comp.: %d   ·   Méritos: %d   ·   Ronda %d" % [
		int(est.componentes), int(est.meritos), int(est.ronda)
	], 804, 96, 20, PAPEL, MONO, 636)

	# Pestañas y botón Cerrar
	for i in TABS.size():
		var r := _rect_tab(i)
		var act := tab == i
		draw_rect(r, acento if act else AZUL)
		draw_rect(r, PAPEL if act else BORDE, false, 2.0)
		_texto(TABS[i], r.position.x + 6, r.position.y + 34, 21, NEGRO if act else PAPEL, TEXTO, r.size.x - 12, true)
	var rc := _rect_cerrar()
	draw_rect(rc, Color("293d50"))
	draw_rect(rc, PAPEL, false, 2.0)
	_texto("Cerrar  (E / Esc)", rc.position.x + 6, rc.position.y + 34, 20, PAPEL, TEXTO, rc.size.x - 12, true)
	draw_rect(Rect2(160, 170, 1280, 2), BORDE)

	match tab:
		0: _dibujar_equipo(est)
		1: _dibujar_veterania(est)
		2: _dibujar_tecnologia(est)
		3: _dibujar_clases_auto(est)

	# Barra de pie (pausa garantizada + aviso de última acción)
	draw_rect(Rect2(160, 756, 1280, 2), BORDE)
	_texto("PAUSA ACTIVA (combate y automatización detenidos)" if aviso.is_empty() else aviso, 160, 796, 20, VERDE if aviso.is_empty() else ORO, TEXTO, 1020)
	_texto("1–4 Pestañas · E/Esc Volver", 1190, 796, 18, NUBE, MONO, 250, true)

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
		var r := Rect2(160 + i * 204, 182, 194, 42)
		var act := cl == clase_sel
		draw_rect(r, ORO if act else AZUL)
		draw_rect(r, PAPEL if act else BORDE, false, 2.0)
		if cidx >= 0:
			_dibujar_retrato(cidx, Rect2(r.position.x + 4, r.position.y + 4, 34, 34), false)
		_texto(Eq.NOMBRES[cl], r.position.x + 42, r.position.y + 28, 18, NEGRO if act else PAPEL, TEXTO, r.size.x - 46, false)

func _dibujar_equipo(est: Dictionary) -> void:
	_dibujar_selector_clase(est)
	var arm = partida.armamento
	var combo_info: Dictionary = Eq.COMBOS[clase_sel]
	var c_on: bool = arm.combo_activo(clase_sel)
	_texto("◆ Combo %s: %s (%s)" % [str(combo_info.nombre), str(combo_info.desc), "ACTIVO" if c_on else "requiere " + ", ".join(combo_info.piezas)],
		160, 256, 19, ORO if c_on else NUBE, TEXTO, 1280)
	var kit: Dictionary = Eq.KITS[clase_sel]
	for idx in Eq.PIEZAS.size():
		var pz: String = Eq.PIEZAS[idx]
		var info: Dictionary = kit[pz]
		var r := Rect2(160 + (idx % 4) * 320, 274 + floori(float(idx) / 4.0) * 104, 306, 90)
		var tiene: bool = pz in arm.compradas(clase_sel)
		var disp: bool = arm.puede_comprar_pieza(clase_sel, pz, int(est.monedas), int(est.ronda))
		var en_c: bool = pz in combo_info.piezas
		draw_rect(r, Color("1f4634") if tiene else (Color("20384e") if disp else Color("121f2b")))
		draw_rect(r, ORO if en_c else (VERDE if tiene else (CIELO if disp else BORDE)), false, 2.0)
		_texto("%s%s (+%d%%)" % ["◆ " if en_c else "", str(info.nombre), int(info.dano_pct)], r.position.x + 10, r.position.y + 28, 19, PAPEL if tiene or disp else NUBE, TEXTO, 286)
		_texto(str(info.desc), r.position.x + 10, r.position.y + 52, 14, NUBE, TEXTO, 286)
		var coste := Eq.coste_pieza(clase_sel, pz)
		var r_min := Eq.ronda_pieza(clase_sel, pz)
		var pie := "EQUIPADA" if tiene else ("Comprar · %d m" % coste if disp else ("%d m · Ronda %d · Req: %s" % [coste, r_min, ", ".join(info.req) if not info.req.is_empty() else "—"]))
		_texto(pie, r.position.x + 10, r.position.y + 78, 15, VERDE if tiene else (ORO if disp else NUBE), MONO, 286)
	# Especializaciones
	if not arm.completo(clase_sel):
		_texto("Completa las 7 piezas de %s (%d/7) para desbloquear Ráfaga, Perforante y Napalm (cambio gratuito)." % [Eq.NOMBRES[clase_sel], arm.compradas(clase_sel).size()],
			160, 548, 21, NUBE, TEXTO, 1280)
	else:
		for ri in Eq.RAMAS_ESPEC.size():
			var rm: String = Eq.RAMAS_ESPEC[ri]
			var info_r: Dictionary = Eq.ESPECIALIDADES[rm]
			var rr := Rect2(160 + ri * 426, 514, 412, 48)
			var act: bool = str(arm.rama_activa[clase_sel]) == rm
			draw_rect(rr, info_r.color if act else AZUL)
			draw_rect(rr, info_r.color, false, 2.0)
			_texto("%s (%d/4)%s" % [str(info_r.nombre), arm.espec[clase_sel][rm].size(), " · ACTIVA" if act else " · Cambiar gratis"],
				rr.position.x + 8, rr.position.y + 32, 19, NEGRO if act else PAPEL, TEXTO, 396, true)
		var activa: String = str(arm.rama_activa[clase_sel])
		if not activa.is_empty():
			var tabla: Dictionary = Eq.ESPECIALIDADES[activa].nodos
			for ni in Eq.ORDEN_ESPEC.size():
				var nd: String = Eq.ORDEN_ESPEC[ni]
				var fn: Dictionary = tabla[nd]
				var rn := Rect2(160 + ni * 320, 578, 306, 92)
				var tn: bool = nd in arm.espec[clase_sel][activa]
				var dn: bool = arm.puede_comprar_especialidad(clase_sel, nd, int(est.monedas))
				draw_rect(rn, Color("3c331c") if tn else (Color("1e3447") if dn else Color("121f2b")))
				draw_rect(rn, Eq.ESPECIALIDADES[activa].color if tn or dn else BORDE, false, 2.0)
				_texto(str(fn.nombre), rn.position.x + 10, rn.position.y + 28, 19, PAPEL if tn or dn else NUBE, TEXTO, 286)
				_texto(str(fn.desc), rn.position.x + 10, rn.position.y + 52, 14, NUBE, TEXTO, 286)
				var pie_n := "INVERTIDA" if tn else ("%d m" % Eq.coste_especialidad(clase_sel, activa, nd) if dn else "Req: " + ", ".join(fn.req))
				_texto(pie_n, rn.position.x + 10, rn.position.y + 78, 15, ORO if tn or dn else NUBE, MONO, 286)
	var perf: Dictionary = arm.perfil_disparo(clase_sel, {})
	_texto("Perfil %s · Daño %d · Cadencia %d pasos · Perforación %d · Fuego %d (%d pasos) · Aspecto: %s" % [
		Eq.NOMBRES[clase_sel], int(perf.dano), int(perf.intervalo), int(perf.perforacion), int(perf.fuego_dano), int(perf.fuego_pasos),
		arm.nombre_aspecto_definitivo(clase_sel) if arm.aspecto_definitivo(clase_sel) else "en progreso"
	], 160, 720, 17, CIELO, MONO, 1280)

func _dibujar_veterania(est: Dictionary) -> void:
	_dibujar_selector_clase(est)
	_texto("Méritos disponibles: %d  ·  Cada rama avanza en orden (1, 2, 2 y 3 méritos). Las mejoras futuras se descubren al llegar a su ronda." % int(est.meritos),
		160, 250, 19, ORO, TEXTO, 1280)
	var ramas: Array = Vet.RAMAS[clase_sel]
	var r_max: int = int(est.ronda_max)
	for ri in ramas.size():
		var rama: Dictionary = ramas[ri]
		var y := 268 + ri * 144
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
				_texto("Se descubre en ronda %d" % r_desc, rx.position.x + 8, rx.position.y + 56, 14, NUBE, MONO, 224)
			else:
				var f: Dictionary = rama.niveles[idx]
				_texto("Nv.%d · %s" % [idx + 1, str(f.nombre)], rx.position.x + 8, rx.position.y + 28, 16, PAPEL, TEXTO, 224)
				_texto("Aprendida" if comprada else "Coste: %d mérito(s)" % Vet.coste_nivel(idx), rx.position.x + 8, rx.position.y + 56, 14, VERDE if comprada else ORO, MONO, 224)
		var btn := Rect2(1196, y + 36, 232, 62)
		var puede: bool = nv_actual < 4 and r_max >= Vet.ronda_descubrimiento(clase_sel, nv_actual) and int(est.meritos) >= Vet.coste_nivel(nv_actual)
		draw_rect(btn, ORO if puede else Color("1c2c3b"))
		draw_rect(btn, PAPEL if puede else BORDE, false, 2.0)
		var txt_b := "Completa" if nv_actual >= 4 else ("Subir · %d m." % Vet.coste_nivel(nv_actual) if puede else "Bloqueada")
		_texto(txt_b, btn.position.x + 6, btn.position.y + 40, 20, NEGRO if puede else NUBE, TEXTO, btn.size.x - 12, true)

func _dibujar_tecnologia(est: Dictionary) -> void:
	for i in RAMAS_TEC.size():
		var rm: String = RAMAS_TEC[i]
		var r := Rect2(160 + i * 256, 182, 244, 42)
		var act := rm == rama_tec
		var abierta: bool = partida.maestria.rama_tecnologia_abierta(rm)
		draw_rect(r, CIELO if act else (AZUL if abierta else Color("101b26")))
		draw_rect(r, PAPEL if act else BORDE, false, 2.0)
		var suf := "" if abierta else " (Z%d)" % int(Tec.ZONA_REQUERIDA[rm])
		_texto(str(NOMBRES_TEC[rm]) + suf, r.position.x + 6, r.position.y + 28, 17, NEGRO if act else (PAPEL if abierta else NUBE), TEXTO, r.size.x - 12, true)

	if rama_tec == "base":
		for si in 2:
			var rs := Rect2(160 + si * 272, 236, 260, 36)
			draw_rect(rs, ORO if pag_base == si else AZUL)
			_texto("12 Niveles de Rango" if si == 0 else "7 Proyectos originales", rs.position.x + 6, rs.position.y + 24, 16, NEGRO if pag_base == si else PAPEL, TEXTO, 248, true)

	var ids := _ids_tec_visibles()
	var y_ini := 286 if rama_tec == "base" else 250
	var abierta_r: bool = partida.maestria.rama_tecnologia_abierta(rama_tec)
	for idx in ids.size():
		var id: String = ids[idx]
		var nodo: Dictionary = Tec.NODOS[id]
		var r := Rect2(160 + (idx % 4) * 320, y_ini + floori(float(idx) / 4.0) * 108, 306, 94)
		var inv: bool = id in partida.maestria.tecnologias
		var req_ok: bool = Tec.tiene_requisitos(id, partida.maestria.tecnologias)
		var disp: bool = not inv and abierta_r and req_ok and int(est.componentes) >= int(nodo.coste)
		draw_rect(r, Color("1f4634") if inv else (Color("1e384e") if disp else Color("111d29")))
		draw_rect(r, VERDE if inv else (CIELO if disp else BORDE), false, 2.0)
		_texto(str(nodo.nombre), r.position.x + 10, r.position.y + 28, 18, PAPEL if inv or disp else NUBE, TEXTO, 286)
		var tipo_txt := "Doctrina" if nodo.get("tipo", "") == "doctrina" else ("+1 Rango" if nodo.get("tipo", "") == "rango" else "Proyecto / Mejora")
		_texto(tipo_txt, r.position.x + 10, r.position.y + 52, 14, CIELO if inv or disp else NUBE, TEXTO, 286)
		var pie := "INVESTIGADA" if inv else ("Investigar · %d comp." % int(nodo.coste) if disp else "%d comp. · %s" % [int(nodo.coste), "Req: " + ", ".join(nodo.req) if not nodo.req.is_empty() else ("Zona %d" % int(Tec.ZONA_REQUERIDA[rama_tec]))])
		_texto(pie, r.position.x + 10, r.position.y + 78, 14, VERDE if inv else (ORO if disp else NUBE), MONO, 286)

	# Franja de Doctrinas (cambio gratuito)
	draw_rect(Rect2(160, 668, 1280, 68), Color("112130"))
	draw_rect(Rect2(160, 668, 1280, 68), CIELO, false, 1.5)
	_texto("DOCTRINA ACTIVA:", 178, 709, 18, CIELO, MONO, 174)
	var docs: Array = est.doctrinas
	if docs.is_empty():
		_texto("Investiga cualquier doctrina (Sanidad / Balística / Logística / Tácticas) para equiparla gratis.", 360, 709, 18, NUBE, TEXTO, 1060)
	else:
		for di in docs.size():
			var d_id: String = str(docs[di])
			var rd := Rect2(360 + di * 260, 678, 246, 46)
			var act := d_id == str(est.doctrina_activa)
			draw_rect(rd, ORO if act else AZUL)
			_texto("%s%s" % [str(Tec.DOCTRINAS[d_id].nombre), " ★" if act else ""], rd.position.x + 6, rd.position.y + 30, 17, NEGRO if act else PAPEL, TEXTO, 234, true)

func _dibujar_clases_auto(est: Dictionary) -> void:
	var panel_c: Array = est.panel_clases
	for i in panel_c.size():
		var item: Dictionary = panel_c[i]
		var y := 196 + i * 88
		draw_rect(Rect2(160, y, 770, 78), Color("122232") if not bool(item.oculta) else Color("0e1822"))
		draw_rect(Rect2(160, y, 770, 78), VERDE if not bool(item.oculta) else BORDE, false, 1.5)
		if not bool(item.oculta):
			var cl: String = str(item.clase)
			_dibujar_retrato(i, Rect2(170, y + 7, 64, 64), false)
			_texto("0%d · %s (%s)" % [i + 1, str(item.nombre), str(item.aspecto)], 246, y + 32, 22, PAPEL, TITULO, 304)
			_texto("Desde ronda %d · Recluta: %d m" % [int(item.ronda_min), int(item.coste_monedas)], 246, y + 60, 16, NUBE, MONO, 304)
			var btn_rec := Rect2(560, y + 16, 178, 48)
			draw_rect(btn_rec, Color("203c4d"))
			draw_rect(btn_rec, ORO, false, 1.5)
			_texto("Reclutar", btn_rec.position.x + 6, btn_rec.position.y + 31, 18, PAPEL, TEXTO, 166, true)
			var auto_on: bool = bool(est.auto_reclutar.get(cl, false))
			var btn_auto := Rect2(748, y + 16, 168, 48)
			draw_rect(btn_auto, VERDE if auto_on else Color("1a2a38"))
			draw_rect(btn_auto, VERDE if auto_on else BORDE, false, 1.5)
			_texto("Auto: ON" if auto_on else "Auto: OFF", btn_auto.position.x + 6, btn_auto.position.y + 31, 18, NEGRO if auto_on else NUBE, TEXTO, 156, true)
		elif bool(item.get("descubrible", false)):
			_dibujar_retrato(i, Rect2(170, y + 7, 64, 64), true)
			_texto("0%d · Clase por descubrir" % (i + 1), 246, y + 32, 21, ORO, TITULO, 304)
			_texto("Coste: %d comp. · Ronda %d" % [int(item.coste_componentes), int(item.ronda_min)], 246, y + 60, 15, NUBE, MONO, 304)
			var puede_d: bool = int(est.componentes) >= int(item.coste_componentes)
			var btn_desc := Rect2(560, y + 16, 356, 48)
			draw_rect(btn_desc, CIELO if puede_d else Color("17232f"))
			draw_rect(btn_desc, CIELO if puede_d else BORDE, false, 1.5)
			_texto("Descubrir manual (%d comp.)" % int(item.coste_componentes), btn_desc.position.x + 6, btn_desc.position.y + 31, 18, NEGRO if puede_d else NUBE, TEXTO, 344, true)
		else:
			_dibujar_retrato(i, Rect2(170, y + 7, 64, 64), true)
			_texto("0%d · Bloqueada — descubre la clase anterior" % (i + 1), 246, y + 46, 18, NUBE, MONO, 660)

	# Columna derecha: D05 (Modo tranquilo + Tiempo ausente) y D06 (Era + Rango + Fortificación)
	var b_tr := Rect2(950, 232, 480, 56)
	_texto("MODO TRANQUILO Y AUTOMATIZACIÓN (D04 / D05)", 950, 216, 17, CIELO, MONO, 480)
	draw_rect(b_tr, VERDE if bool(est.tranquilo) else AZUL)
	draw_rect(b_tr, VERDE if bool(est.tranquilo) else BORDE, false, 2.0)
	_texto("Modo tranquilo: %s" % ("ACTIVO (0 daño)" if bool(est.tranquilo) else "INACTIVO (normal)"), b_tr.position.x + 10, b_tr.position.y + 36, 20, NEGRO if bool(est.tranquilo) else PAPEL, TEXTO, 460, true)
	_texto("La automatización gasta SOLO monedas; jamás componentes ni méritos.", 950, 314, 15, NUBE, TEXTO, 480)

	_texto("TIEMPO AUSENTE (D05 · 60 Hz determinista)", 950, 348, 17, CIELO, MONO, 480)
	for bi in 2:
		var rb := Rect2(950 + bi * 248, 360, 232, 54)
		draw_rect(rb, Color("20384e"))
		draw_rect(rb, ORO, false, 1.5)
		_texto("Simular +2 min" if bi == 0 else "Simular +10 min", rb.position.x + 6, rb.position.y + 34, 18, PAPEL, TEXTO, 220, true)
	_texto("Al cerrar y volver sin pausa, se simula automáticamente hasta el descanso.", 950, 438, 15, NUBE, TEXTO, 480)

	# Bloque D06: Era, Rango y Nivel construido vs Daño actual (con sprite pixel art real de la barricada)
	var era: Dictionary = est.era
	var rango: Dictionary = est.rango
	var fort: Dictionary = est.fortificacion
	draw_rect(Rect2(950, 462, 480, 266), Color("112130"))
	draw_rect(Rect2(950, 462, 480, 266), era.color_acento, false, 2.0)
	_texto("BASE Y RANGO (D06)", 968, 490, 17, era.color_acento, MONO, 300)
	_texto("%s · %d/24" % [str(era.nombre), int(est.lugares)], 968, 524, 28, PAPEL, TITULO, 310)
	_texto("[%s] %s (%d pts)" % [str(rango.insignia), str(rango.nombre), int(rango.puntos)], 968, 554, 21, ORO, TITULO, 310)
	_texto(str(rango.explicacion), 968, 578, 14, NUBE, TEXTO, 310)
	# Miniatura real en pixel art del nivel construido actual
	draw_rect(Rect2(1292, 478, 124, 96), Color("0a1420"))
	draw_rect(Rect2(1292, 478, 124, 96), era.color_acento, false, 1.5)
	Parapeto.pintar_era(self, Vector2(1354, 566), Vector2(110, 82), 1.0, false, int(era.nivel), 0.0)
	var tr_txts := PackedStringArray()
	for tinfo in fort.tramos:
		tr_txts.append("0%d:%s(%d%%)" % [int(tinfo.indice) + 1, str(tinfo.dano_estado), int(tinfo.pct)])
	_texto("Daño: " + " · ".join(tr_txts), 968, 610, 14, VERDE if int(fort.brechas) == 0 else ROJO, MONO, 444)
	if es_ensayo:
		_texto("Probar era en El Pinar (ensayo sin guardado):", 968, 638, 14, CIELO, MONO, 444)
		var nombres_e := ["Refugio", "Puesto av.", "Operaciones", "Mando"]
		for ei in 4:
			var re := Rect2(968 + ei * 112, 650, 106, 32)
			var act_e := int(era.nivel) == ei
			draw_rect(re, era.color_acento if act_e else AZUL)
			_texto(nombres_e[ei], re.position.x + 4, re.position.y + 22, 14, NEGRO if act_e else PAPEL, TEXTO, 98, true)
		var r6 := Rect2(968, 688, 444, 30)
		draw_rect(r6, Color("1f425e"))
		draw_rect(r6, ORO, false, 1.5)
		_texto("Desplegar 6 clases + Napalm en El Pinar", r6.position.x + 6, r6.position.y + 21, 15, PAPEL, TEXTO, 432, true)
	else:
		_texto("El daño actual nunca rebaja el nivel construido.", 968, 646, 15, NUBE, TEXTO, 444)

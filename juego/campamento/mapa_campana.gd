extends Node2D
## Atlas interactivo de la Campaña 0.5 · 4 Regiones · 12 Zonas · 24 Lugares Reconstruidos · 12 Pasivas · Final y Créditos.
## Permite recorrer cualquier zona, inspeccionar su reconstrucción, lanzar batallas o duelos directos contra los 12 jefes
## (hasta La Reina en 4 carriles) y celebrar el cierre de campaña con Nueva Expedición sin duplicar recompensas.

signal cambio_estado
signal nueva_expedicion
signal volver
signal abrir_campamento(partida_ref)
signal jugar_zona(zona_idx: int, partida_ref)

const Mundo := preload("res://datos/campana_mundial.gd")
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Mando := preload("res://datos/mando.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const ALDEAS_IMG := preload("res://arte/aldeas-libre.png")
const PUEBLOS_IMG := preload("res://arte/pueblos_fondo.png")
const CIUDADES_IMG := preload("res://arte/ciudades_fondo.png")
const METROPOLIS_IMG := preload("res://arte/metropolis_fondo.png")
const REINA_IMG := preload("res://arte/reina_jefe.png")
const Art := preload("res://datos/manifiesto_arte.gd")
const UiEra := preload("res://vista/ui_era.gd")
const PortalesVista := preload("res://vista/portales_vista.gd")
const JefesVista := preload("res://vista/jefes_vista.gd")
const RELIQUIAS_TEX := preload("res://arte/iconos/reliquias.png")

const ORO := Color("ffbf54")
const PAPEL := Color("fff3db")
const VERDE := Color("84e7bf")
const CIELO := Color("72dcff")
const NUBE := Color("baccda")
const NEGRO := Color("0a1420")
const BORDE := Color("365066")
const MAGENTA := Color("e06cff")

var partida: Partida = null
var es_demo := true
var zona_sel := 0
var mostrando_creditos := false
var mostrando_comparador := false
var _combate: Node2D = null
var _ui := Control.new()
var _btns_zona: Array[Button] = []
var _btn_jugar: Button
var _btn_duelo: Button
var _btn_pasiva: Button
var _btn_comparar: Button
var _btn_cerrar_comp: Button
var _btn_creditos: Button
var _btn_simular: Button
var _btn_campamento: Button
var _btn_volver: Button
var _btn_nueva_exp: Button
var _btn_cerrar_cred: Button
var _aviso := ""
var _viaje_tex := {}

func _tex_viaje(ruta: String) -> Texture2D:
	if not _viaje_tex.has(ruta):
		_viaje_tex[ruta] = load(ruta)
	return _viaje_tex[ruta]

func _estilo(bg: Color, bd: Color, r: int = 4, bw: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = bd
	s.set_border_width_all(bw)
	s.set_corner_radius_all(r)
	return s

func _crear_btn(nombre: String, texto: String, rect: Rect2, bg: Color, bd: Color, fg: Color, tam: int = 18) -> Button:
	var b := Button.new()
	b.name = nombre
	b.text = texto
	b.position = rect.position
	b.size = rect.size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", TEXTO)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_stylebox_override("normal", _estilo(bg, bd))
	b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.14), PAPEL))
	b.add_theme_stylebox_override("pressed", _estilo(bg.darkened(0.12), ORO))
	b.add_theme_stylebox_override("focus", _estilo(bg, PAPEL))
	b.add_theme_stylebox_override("disabled", _estilo(Color("121d29"), Color("2a3b4c")))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fg)
	b.add_theme_color_override("font_disabled_color", Color("6f8699"))
	_ui.add_child(b)
	return b

func _ready() -> void:
	name = "MapaCampana"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if partida == null:
		es_demo = true
		partida = Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
		partida.campana_extendida = true
		partida.descubrimiento.conocidas = Partida.EqD02.CLASES.duplicate()
		# Pre-liberar Aldeas (3 zonas) en el modo atlas --mapa05 para mostrar reconstrucción viva
		for zi in 3:
			partida.mundo.registrar_victoria_zona(zi)
			partida.maestria.registrar_liberacion(zi + 1)
	_ui.name = "UI"
	_ui.size = Vector2(1600, 900)
	_ui.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_ui)

	# Botones de cabecera
	_btn_campamento = _crear_btn("CampamentoBtn", "Campamento ★", Rect2(1010, 22, 186, 46), Color("2b2314"), ORO, ORO, 18)
	_btn_campamento.pressed.connect(func(): abrir_campamento.emit(partida))
	_btn_creditos = _crear_btn("CreditosBtn", "Final · Créditos", Rect2(1208, 22, 186, 46), Color("281533"), MAGENTA, PAPEL, 18)
	_btn_creditos.pressed.connect(_abrir_creditos)
	_btn_volver = _crear_btn("VolverBtn", "Volver (Esc)", Rect2(1406, 22, 160, 46), Color("162638"), BORDE, PAPEL, 18)
	_btn_volver.pressed.connect(_salir)

	# 12 botones nativos sobre cada zona del mapa mundial
	for zi in Mundo.ZONAS.size():
		var info: Dictionary = Mundo.ZONAS[zi]
		var reg: Dictionary = Mundo.REGIONES[int(info.region)]
		var pos: Vector2 = info.mapa_pos
		var es_reg: bool = bool(info.lider.get("es_regional", false))
		var bw := 126.0 if es_reg else 110.0
		var bh := 70.0 if es_reg else 62.0
		var b := _crear_btn(
			"Zona%02d" % (zi + 1),
			"%02d\n%s" % [zi + 1, str(info.nombre)],
			Rect2(pos.x - bw * 0.5, pos.y - bh * 0.5, bw, bh),
			Color("152434"),
			reg.color,
			PAPEL,
			17
		)
		b.pressed.connect(_seleccionar_zona.bind(zi))
		_btns_zona.append(b)

	# Botones del panel inferior (dossier de la zona seleccionada)
	_btn_pasiva = _crear_btn("PasivaBtn", "Recoger pasiva", Rect2(660, 804, 344, 48), Color("1a3f2f"), VERDE, PAPEL, 18)
	_btn_pasiva.pressed.connect(_recoger_pasiva_sel)

	_btn_comparar = _crear_btn("CompararBtn", "Antes ↔ Después", Rect2(856, 654, 160, 26), Color("173046"), CIELO, PAPEL, 13)
	_btn_comparar.pressed.connect(_abrir_comparador)

	_btn_cerrar_comp = _crear_btn("CerrarCompBtn", "Volver al Mapa (Esc)", Rect2(640, 798, 320, 48), Color("1c3348"), CIELO, PAPEL, 19)
	_btn_cerrar_comp.pressed.connect(_cerrar_comparador)
	_btn_cerrar_comp.hide()

	_btn_jugar = _crear_btn("JugarZonaBtn", "Jugar zona ▶", Rect2(1062, 666, 240, 56), ORO, PAPEL, NEGRO, 21)
	_btn_jugar.pressed.connect(_lanzar_zona.bind(false))

	_btn_duelo = _crear_btn("DueloZonaBtn", "Ver duelo jefe ⚔", Rect2(1316, 666, 240, 56), Color("4a1c28"), Color("ff6755"), PAPEL, 19)
	_btn_duelo.pressed.connect(_lanzar_zona.bind(true))

	_btn_simular = _crear_btn("Simular24Btn", "Simular Campaña 12/12 y Reconstrucción 24/24", Rect2(1062, 740, 494, 46), Color("18324a"), CIELO, PAPEL, 16)
	_btn_simular.pressed.connect(_simular_completa)

	# Botones del overlay de Créditos / Victoria final (ocultos por defecto)
	_btn_nueva_exp = _crear_btn("NuevaExpBtn", "Nueva Expedición (conservar progreso)", Rect2(470, 740, 390, 58), ORO, PAPEL, NEGRO, 21)
	_btn_nueva_exp.pressed.connect(_nueva_expedicion)
	_btn_nueva_exp.hide()
	_btn_cerrar_cred = _crear_btn("CerrarCredBtn", "Volver al Mapa Mundial", Rect2(886, 740, 260, 58), Color("1c3348"), CIELO, PAPEL, 20)
	_btn_cerrar_cred.pressed.connect(_cerrar_creditos)
	_btn_cerrar_cred.hide()

	_refrescar_botones()

func vincular_partida(p: Partida, demo: bool = false) -> void:
	partida = p
	es_demo = demo
	if not es_demo: zona_sel = partida.destino_expedicion()
	partida.campana_extendida = true
	_refrescar_botones()

func _salir() -> void:
	if mostrando_comparador:
		_cerrar_comparador()
		return
	if mostrando_creditos:
		_cerrar_creditos()
		return
	if volver.get_connections().size() > 0:
		volver.emit()
	else:
		get_tree().quit()

func _input(e: InputEvent) -> void:
	if _combate != null:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			_salir()
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_R and not mostrando_creditos:
			mostrando_comparador = not mostrando_comparador
			_refrescar_botones()
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_LEFT:
			_seleccionar_zona(maxi(0, zona_sel - 1))
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_RIGHT:
			_seleccionar_zona(mini(11, zona_sel + 1))
			get_viewport().set_input_as_handled()

func _seleccionar_zona(zi: int) -> void:
	zona_sel = clampi(zi, 0, 11)
	_aviso = ""
	_refrescar_botones()

func _recoger_pasiva_sel() -> void:
	var r: Dictionary = partida.mundo.recoger_pasiva(zona_sel)
	if bool(r.ok):
		cambio_estado.emit()
		_aviso = "¡Pasiva recogida: %s (%s)!" % [str(r.pasiva.nombre), str(r.pasiva.desc)]
	else:
		_aviso = str(r.get("motivo", ""))
	_refrescar_botones()

func _simular_completa() -> void:
	for zi in 12:
		partida.mundo.registrar_victoria_zona(zi)
		partida.maestria.registrar_liberacion(zi + 1)
	for zi in 12:
		if partida.mundo.pasiva_disponible(zi):
			partida.mundo.recoger_pasiva(zi)
	_aviso = "Simulada campaña completa: 12/12 zonas · 24/24 lugares · Búnker transformado en Centro de Mando."
	zona_sel = 11
	_refrescar_botones()

func _abrir_creditos() -> void:
	mostrando_comparador = false
	mostrando_creditos = true
	_refrescar_botones()

func _cerrar_creditos() -> void:
	mostrando_creditos = false
	_refrescar_botones()

func _abrir_comparador() -> void:
	mostrando_creditos = false
	mostrando_comparador = true
	_refrescar_botones()

func _cerrar_comparador() -> void:
	mostrando_comparador = false
	_refrescar_botones()

func _nueva_expedicion() -> void:
	if not es_demo:
		nueva_expedicion.emit()
		return
	# Conserva descubrimientos, obras, constelación, 24 lugares y pasivas sin duplicar recompensas
	partida.zona = 0
	mostrando_creditos = false
	zona_sel = 0
	_aviso = "Nueva Expedición lista: conservas todas tus clases, obras, estrellas, 24 lugares y pasivas sin duplicar premios."
	_refrescar_botones()

func _lanzar_zona(directo_duelo: bool) -> void:
	if _combate != null:
		return
	if not es_demo:
		if zona_sel == partida.destino_expedicion() and not directo_duelo:
			jugar_zona.emit(zona_sel, partida)
		return
	var esc: Node2D = preload("res://partida/defensa.tscn").instantiate()
	esc.oleada = "expedicion_pinar"
	_combate = esc
	_ui.hide()
	add_child(esc)
	var est_ej: Dictionary = partida.guardar_ejercito(false)
	esc.reloj.partida.cargar_ejercito(est_ej)
	esc.reloj.partida.preparar_zona_mundial(zona_sel, es_demo)
	if directo_duelo:
		# Saltar directamente a la entrada dramática del jefe de la zona elegida
		var p_c: Partida = esc.reloj.partida
		p_c._salidos = int(p_c._datos.ola.cantidad)
		p_c._bajas = int(p_c._datos.ola.cantidad)
		p_c._paso = int(p_c._datos.ola.get("duracion", 1200))
		p_c._enemigos.clear()
		p_c._balas.clear()
		p_c.avanzar()
		for _k in 65:
			p_c.avanzar()
			p_c.extraer_eventos()
	esc.get_node("Inicio").text = "Mapa"
	esc._presentar(0.0)
	esc.volver.connect(_volver_de_combate, CONNECT_DEFERRED)
	esc.abrir_campamento.connect(func(_p): _volver_de_combate(), CONNECT_DEFERRED)
	queue_redraw()

func _volver_de_combate() -> void:
	if _combate != null:
		var est_post: Dictionary = _combate.reloj.partida.guardar_ejercito(false)
		partida.cargar_ejercito(est_post)
		var gano_final: bool = _combate.reloj.partida.zona == 11 and _combate.reloj.partida.instantanea().get("parte", {}).get("sellado", false)
		_combate.queue_free()
		_combate = null
		_ui.show()
		if gano_final:
			mostrando_creditos = true
		_refrescar_botones()

func _refrescar_botones() -> void:
	if not is_node_ready() or _btn_jugar == null:
		return
	var vis_mapa := not mostrando_creditos and not mostrando_comparador and _combate == null
	var max_abierta: int = 11 if es_demo else partida.siguiente_zona_disponible()
	for b in _btns_zona:
		b.visible = vis_mapa
	_btn_jugar.visible = vis_mapa
	_btn_duelo.visible = vis_mapa and es_demo
	_btn_pasiva.visible = vis_mapa
	_btn_comparar.visible = vis_mapa
	_btn_cerrar_comp.visible = mostrando_comparador and _combate == null
	_btn_simular.visible = vis_mapa and es_demo
	_btn_campamento.visible = vis_mapa and es_demo and abrir_campamento.get_connections().size() > 0
	_btn_creditos.visible = vis_mapa and (partida.mundo.campana_completada or es_demo)
	_btn_volver.visible = vis_mapa
	_btn_volver.text = "Volver (Esc)" if es_demo else "Campamento (Esc)"
	_btn_volver.position = Vector2(1406, 22) if es_demo else Vector2(1346, 22)
	_btn_volver.size = Vector2(160, 46) if es_demo else Vector2(220, 46)
	_btn_nueva_exp.visible = mostrando_creditos and (es_demo or (partida.terminada() and partida.zona == 11))
	if not es_demo:
		_btn_creditos.position.x = 1136
	_btn_cerrar_cred.visible = mostrando_creditos

	for zi in _btns_zona.size():
		var info: Dictionary = Mundo.ZONAS[zi]
		var reg: Dictionary = Mundo.REGIONES[int(info.region)]
		var lib: bool = partida.mundo.zona_liberada(zi)
		var bloq: bool = not es_demo and not lib and zi > max_abierta
		var sel := zi == zona_sel
		var bg: Color = reg.color if sel else (Color("18382c") if lib else (Color("0d141d") if bloq else Color("14202e")))
		var bd: Color = PAPEL if sel else (VERDE if lib else (Color("2c3d4f") if bloq else reg.color))
		var fg: Color = NEGRO if sel else (VERDE if lib else (Color("6e8496") if bloq else PAPEL))
		var b := _btns_zona[zi]
		b.add_theme_stylebox_override("normal", _estilo(bg, bd, 6, 3 if sel else 2))
		b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.14), PAPEL, 6, 3))
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, fg)
		var pref := "★ " if bool(info.lider.get("es_regional", false)) else ""
		var suf := " ✓" if lib else (" 🔒" if bloq else "")
		b.text = "%s%02d%s\n%s" % [pref, zi + 1, suf, str(info.nombre)]

	var info_s: Dictionary = Mundo.ZONAS[zona_sel]
	var pas_id: String = str(info_s.pasiva.id)
	var ya_pas: bool = pas_id in partida.mundo.pasivas_recogidas
	var disp_pas: bool = partida.mundo.pasiva_disponible(zona_sel)
	var sel_bloq: bool = not es_demo and not partida.mundo.zona_liberada(zona_sel) and zona_sel > max_abierta
	_btn_pasiva.disabled = not disp_pas
	_btn_pasiva.text = "PASIVA ACTIVA ✓" if ya_pas else ("Recoger %s" % str(info_s.pasiva.nombre) if disp_pas else "Libera zona siguiente para activar")
	_btn_jugar.disabled = sel_bloq
	_btn_jugar.position = Vector2(1062, 666)
	_btn_jugar.size = Vector2(240, 56) if es_demo else Vector2(494, 68)
	_btn_jugar.text = "Libera la zona anterior" if sel_bloq else ("Combatir · %s ▶" % str(info_s.nombre))
	if not es_demo:
		var objetivo := partida.destino_expedicion()
		_btn_jugar.disabled = zona_sel != objetivo
		var accion := "Reanudar" if partida.en_marcha() else "Combatir"
		_btn_jugar.text = "%s · %s" % [accion, str(info_s.nombre)]
		if partida.terminada() and partida.zona == 11: _btn_jugar.text = "Ver final"
		if _btn_jugar.disabled: _btn_jugar.text = "En curso · " + str(Mundo.ZONAS[objetivo].nombre)
		if vis_mapa and not _btn_jugar.disabled: _btn_jugar.grab_focus()
	_btn_duelo.text = "Duelo: %s ⚔" % str(info_s.lider.nombre)
	queue_redraw()

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar := false) -> void:
	var s := tam
	if w > 0.0:
		while s > 11 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
			s -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)

func _draw() -> void:
	if _combate != null or partida == null:
		return
	draw_rect(Rect2(0, 0, 1600, 900), NEGRO)

	if mostrando_creditos:
		_dibujar_creditos()
		return
	if mostrando_comparador:
		_dibujar_comparador()
		return

	# Cabecera global
	draw_rect(Rect2(0, 0, 1600, 90), Color("0d1927"))
	draw_rect(Rect2(0, 88, 1600, 2), BORDE)
	var tit_mapa := "ZONA CERO · ATLAS DE CAMPAÑA (12 ZONAS)" if es_demo else "MAPA DE CAMPAÑA · 4 REGIONES · 12 ZONAS"
	_texto(tit_mapa, 34, 42, 34, ORO, TITULO, 940)
	var lib_n := partida.mundo.zonas_liberadas.size()
	var lug_n := partida.mundo.lugares_reconstruidos()
	var pas_n := partida.mundo.pasivas_recogidas.size()
	var bunker_txt := " · BÚNKER → CENTRO DE MANDO ✓" if partida.mundo.bunker_centro_mando else ""
	_texto("Zonas %d/12 · Lugares reconstruidos %d/24 · Pasivas %d/12%s" % [lib_n, lug_n, pas_n, bunker_txt], 34, 72, 16, VERDE if lib_n >= 12 else CIELO, MONO, 960)

	# 4 Franjas regionales en el mapa mundial (y = 104..622)
	var franjas := [
		{"x": 28.0, "w": 494.0, "img": ALDEAS_IMG, "reg": Mundo.REGIONES[0]},
		{"x": 532.0, "w": 392.0, "img": PUEBLOS_IMG, "reg": Mundo.REGIONES[1]},
		{"x": 934.0, "w": 324.0, "img": CIUDADES_IMG, "reg": Mundo.REGIONES[2]},
		{"x": 1268.0, "w": 304.0, "img": METROPOLIS_IMG, "reg": Mundo.REGIONES[3]},
	]
	for fr in franjas:
		var reg: Dictionary = fr.reg
		var rf := Rect2(float(fr.x), 104.0, float(fr.w), 516.0)
		draw_texture_rect(fr.img, rf, false, Color(0.55, 0.58, 0.65, 0.42))
		draw_rect(rf, Color(NEGRO.r, NEGRO.g, NEGRO.b, 0.46))
		draw_rect(rf, reg.color, false, 2.0)
		draw_rect(Rect2(rf.position.x, rf.position.y, rf.size.x, 58.0), Color("0a1420d8"))
		_texto("%s · %d %s" % [str(reg.nombre).to_upper(), int(reg.carriles), "CARRIL" if int(reg.carriles) == 1 else "CARRILES"],
			rf.position.x + 12, rf.position.y + 28, 22, reg.color, TITULO, rf.size.x - 24)
		_texto("%s · Jefe: %s" % [str(reg.horario), str(reg.jefe)],
			rf.position.x + 12, rf.position.y + 49, 13, NUBE, MONO, rf.size.x - 24)

	# Ruta de expedición conectando las 12 zonas
	for zi in range(Mundo.ZONAS.size() - 1):
		var a: Vector2 = Mundo.ZONAS[zi].mapa_pos
		var b: Vector2 = Mundo.ZONAS[zi + 1].mapa_pos
		var lib := partida.mundo.zona_liberada(zi)
		draw_line(a, b, VERDE if lib else Color("516b82"), 4.0 if lib else 2.5)

	# Indicadores de 2 lugares reconstruidos bajo cada zona
	for zi in Mundo.ZONAS.size():
		var pos: Vector2 = Mundo.ZONAS[zi].mapa_pos
		var lug_z := partida.mundo.lugares_de_zona(zi)
		for li in 2:
			var dot := Vector2(pos.x - 10.0 + float(li) * 20.0, pos.y + 42.0)
			draw_circle(dot, 6.0, VERDE if li < lug_z else Color("203245"))
			draw_arc(dot, 6.0, 0.0, TAU, 12, PAPEL if li < lug_z else BORDE, 1.5)

	# Panel inferior: Dossier táctico + Portal + Reconstrucción + Acciones (9-slice por Era)
	var info: Dictionary = Mundo.ZONAS[zona_sel]
	var reg_s: Dictionary = Mundo.REGIONES[int(info.region)]
	var lug_s := partida.mundo.lugares_de_zona(zona_sel)
	var era_niv := clampi(int(partida.estado_ejercito().era.get("nivel", 0)), 0, 3)
	UiEra.panel(self, Rect2(28, 634, 1544, 248), era_niv, UiEra.PRINCIPAL, 12.0)
	draw_rect(Rect2(34, 637, 1532, 3), reg_s.color)

	# Columna izquierda: Identidad táctica + miniatura del Portal (abierto/sellado) + retrato de Jefe Regional
	var r_port := Rect2(48, 656, 134, 100)
	draw_rect(r_port, Color("09111c"))
	PortalesVista.dibujar_portal(self, zona_sel, r_port.grow(-2), 1.0 if lug_s >= 1 else 0.0, 0.7)
	draw_rect(r_port, VERDE if lug_s >= 1 else reg_s.color, false, 1.5)
	_texto("SELLADO ✓" if lug_s >= 1 else "FOCO ACTIVO", 50, 772, 12, VERDE if lug_s >= 1 else ORO, MONO, 130, true)

	_texto("%02d · %s  (%s · %d %s)" % [zona_sel + 1, str(info.nombre).to_upper(), str(reg_s.nombre), int(info.carriles), "carril" if int(info.carriles) == 1 else "carriles"],
		196, 680, 32, reg_s.color, TITULO, 424)
	_texto("Foco: %s  →  %s" % [str(info.foco), str(info.reutilizacion)], 196, 708, 15, VERDE if lug_s >= 1 else PAPEL, TEXTO, 424)
	_texto("Amenaza: %s" % str(info.amenaza), 196, 734, 14, NUBE, TEXTO, 424)
	var h_z := Mundo.horda_total_zona(zona_sel)
	_texto("Oleada: %s infectados · %s" % [Mundo.formato_horda_exacto(h_z), ", ".join(info.enemigos).capitalize()], 196, 760, 14, CIELO, MONO, 424)
	var lid: Dictionary = info.lider
	var tiene_ret := JefesVista.dibujar_retrato_zona(self, Rect2(48, 788, 56, 56), zona_sel)
	var fases_txt := " · 3 FASES (%s)" % " → ".join(lid.fases) if bool(lid.es_regional) else " · Minijefe"
	_texto("Líder: %s (%d PV)%s" % [str(lid.nombre), int(lid.vida), fases_txt], 116 if tiene_ret else 48, 810, 15, ORO if bool(lid.es_regional) else PAPEL, TEXTO, 504 if tiene_ret else 568)
	if not _aviso.is_empty():
		_texto(_aviso, 116 if tiene_ret else 48, 860, 14, VERDE, MONO, 504 if tiene_ret else 568)
	else:
		var pista_m := "Clic o ←/→ para recorrer · Pulsa R para comparar Antes ↔ Después." if es_demo else "Haz clic o ←/→ para explorar · R: Antes ↔ Después."
		_texto(pista_m, 116 if tiene_ret else 48, 860, 13, NUBE, TEXTO, 504 if tiene_ret else 568)

	# Columna central: 2 Lugares Reconstruidos (con miniaturas Antes/Después reales) + Pasiva con icono de Reliquia
	UiEra.panel(self, Rect2(636, 650, 392, 214), era_niv, UiEra.ACTIVA if lug_s >= 2 else UiEra.SECUNDARIA, 10.0)
	_texto("RECONSTRUCCIÓN (%d/2)" % lug_s, 654, 672, 14, VERDE, MONO, 196)
	var lugs: Array = info.lugares
	var reg_idx_s: int = int(info.region)
	var v_dat: Dictionary = Art.VIAJE_ATLAS[clampi(reg_idx_s, 0, 3)]
	var z_en_reg := zona_sel % 3
	for li in 2:
		var ok_l := li < lug_s
		var y_l := 680 + li * 34
		var v_tex: Texture2D = _tex_viaje(v_dat.libre if ok_l else v_dat.ruinas)
		if v_tex != null:
			draw_texture_rect_region(v_tex, Rect2(654, y_l, 78, 28), Art.rect_lugar_viaje(v_tex, z_en_reg * 2 + li))
			draw_rect(Rect2(654, y_l, 78, 28), VERDE if ok_l else BORDE, false, 1.0)
		_texto("%s · %s" % [str(lugs[li]), "RESTAURADO ✓" if ok_l else ("En obras" if lug_s == 1 and li == 1 else "Infectado")],
			742, y_l + 20, 14, PAPEL if ok_l else NUBE, TEXTO, 274)
	draw_texture_rect_region(RELIQUIAS_TEX, Rect2(654, 754, 42, 42), Art.rect_reliquia(RELIQUIAS_TEX, zona_sel))
	_texto("Pasiva: %s" % str(info.pasiva.nombre), 704, 772, 16, ORO, TEXTO, 312)
	_texto(str(info.pasiva.desc), 704, 793, 13, CIELO, TEXTO, 312)

	# Miniatura del Búnker/La Reina en esquina inferior derecha cuando está seleccionada la zona 12
	if not es_demo and zona_sel != 11:
		var consejo := "Derrota al líder y mantén con vida a tu pelotón."
		if zona_sel == 0: consejo = "Recluta a tu primer Voluntario al llegar."
		if zona_sel != partida.destino_expedicion():
			consejo = "Selecciona la zona en curso para seguir."
		elif partida.en_marcha():
			consejo = "La defensa se reanuda en pausa."
		_texto(consejo, 1062, 778, 22, PAPEL, TEXTO, 494, true)
	if zona_sel == 11:
		draw_rect(Rect2(1062, 800, 494, 66), Color("28132f"))
		draw_rect(Rect2(1062, 800, 494, 66), MAGENTA, false, 1.5)
		_texto("ZONA FINAL · 4 CARRILES · SUPERHORDA + LA REINA (3 FASES)", 1078, 828, 15, MAGENTA, MONO, 462)
		_texto("Al vencer se sellan las 24 obras y el Búnker pasa a Centro de Mando.", 1078, 852, 14, PAPEL, TEXTO, 462)

func _dibujar_comparador() -> void:
	var info: Dictionary = Mundo.ZONAS[zona_sel]
	var reg_s: Dictionary = Mundo.REGIONES[int(info.region)]
	var lug_s := partida.mundo.lugares_de_zona(zona_sel)
	var era_niv := clampi(int(partida.estado_ejercito().era.get("nivel", 0)), 0, 3)
	var reg_idx_s: int = int(info.region)
	var v_dat: Dictionary = Art.VIAJE_ATLAS[clampi(reg_idx_s, 0, 3)]
	var tex_rui: Texture2D = _tex_viaje(v_dat.ruinas)
	var tex_lib: Texture2D = _tex_viaje(v_dat.libre)
	var z_en_reg := zona_sel % 3

	draw_rect(Rect2(0, 0, 1600, 900), Color("060d18"))
	UiEra.panel(self, Rect2(76, 48, 1448, 816), era_niv, UiEra.PRINCIPAL, 14.0)
	_texto("ANTES ↔ DESPUÉS · Z%02d %s (%s)" % [zona_sel + 1, str(info.nombre).to_upper(), str(reg_s.nombre).to_upper()], 112, 98, 36, reg_s.color, TITULO, 960)
	_texto("←/→ cambiar de zona · R o Esc volver al mapa", 1080, 92, 15, NUBE, MONO, 408, true)

	# Fila superior: Foco/Portal (Abierto vs Sellado) + Reliquia + Reutilización
	UiEra.panel(self, Rect2(112, 118, 1376, 174), era_niv, UiEra.SECUNDARIA, 10.0)
	_texto("FOCO DE INFECCIÓN · %s" % str(info.foco).to_upper(), 136, 146, 16, ORO, MONO, 420)
	var r_p1 := Rect2(136, 154, 164, 108)
	draw_rect(r_p1, Color("0a111c"))
	PortalesVista.dibujar_portal(self, zona_sel, r_p1.grow(-2), 0.0, 0.9)
	draw_rect(r_p1, Color("ff6755"), false, 1.5)
	_texto("ANTES · Abierto", 136, 280, 12, Color("ff8c7a"), MONO, 164, true)

	_texto("→", 316, 218, 34, ORO, TITULO, 34, true)

	var r_p2 := Rect2(362, 154, 164, 108)
	draw_rect(r_p2, Color("0a111c"))
	PortalesVista.dibujar_portal(self, zona_sel, r_p2.grow(-2), 1.0, 0.0)
	draw_rect(r_p2, VERDE, false, 1.5)
	_texto("DESPUÉS · Sellado ✓", 362, 280, 12, VERDE, MONO, 164, true)

	_texto("TRANSFORMACIÓN DEL FOCO", 564, 158, 15, CIELO, MONO, 460)
	_texto("%s  →  %s" % [str(info.foco), str(info.reutilizacion)], 564, 194, 28, VERDE if lug_s >= 1 else PAPEL, TITULO, 560)
	_texto("Estado actual: %s (%d/2 lugares reconstruidos)" % ["ZONA LIBERADA ✓" if lug_s >= 1 else "INFECTADA", lug_s], 564, 226, 16, VERDE if lug_s >= 1 else ORO, TEXTO, 560)
	draw_texture_rect_region(RELIQUIAS_TEX, Rect2(1148, 156, 76, 76), Art.rect_reliquia(RELIQUIAS_TEX, zona_sel))
	_texto("RELIQUIA DE ZONA", 1236, 174, 13, ORO, MONO, 232)
	_texto(str(info.pasiva.nombre), 1236, 202, 22, PAPEL, TITULO, 232)
	_texto(str(info.pasiva.desc), 1236, 228, 14, CIELO, TEXTO, 232)

	# Filas 2 y 3: Los 2 Lugares Icónicos comparados lado a lado en grande (Ruinas vs Reconstruido)
	var lugs: Array = info.lugares
	for li in 2:
		var ry := 312.0 + float(li) * 238.0
		var ok_l := li < lug_s
		UiEra.panel(self, Rect2(112, ry, 1376, 220), era_niv, UiEra.ACTIVA if ok_l else UiEra.SECUNDARIA, 10.0)
		_texto("LUGAR %d/2 · %s" % [li + 1, str(lugs[li]).to_upper()], 136, ry + 32, 24, VERDE if ok_l else ORO, TITULO, 840)
		_texto("RECONSTRUIDO ✓" if ok_l else "PENDIENTE DE LIBERAR (VISTA PREVIA)", 990, ry + 30, 15, VERDE if ok_l else NUBE, MONO, 474, true)
		var r_ant := Rect2(136, ry + 48, 608, 142)
		var r_des := Rect2(852, ry + 48, 608, 142)
		if tex_rui != null:
			draw_texture_rect_region(tex_rui, r_ant, Art.rect_lugar_viaje(tex_rui, z_en_reg * 2 + li))
		draw_rect(r_ant, Color("ff6755"), false, 2.0)
		_texto("ANTES · En ruinas", r_ant.position.x + 8, r_ant.end.y + 18, 13, Color("ff9e8e"), MONO, 300)
		_texto("→", 756, ry + 130, 44, VERDE if ok_l else ORO, TITULO, 84, true)
		if tex_lib != null:
			draw_texture_rect_region(tex_lib, r_des, Art.rect_lugar_viaje(tex_lib, z_en_reg * 2 + li), Color.WHITE if ok_l else Color(0.85, 0.90, 0.95, 0.88))
		draw_rect(r_des, VERDE, false, 2.0)
		_texto("DESPUÉS · Reconstruido", r_des.position.x + 8, r_des.end.y + 18, 13, VERDE, MONO, 300)

func _dibujar_creditos() -> void:
	draw_texture_rect(METROPOLIS_IMG, Rect2(0, 0, 1600, 900), false, Color(0.55, 0.50, 0.62, 0.45))
	draw_rect(Rect2(0, 0, 1600, 900), Color("08111cd8"))
	draw_rect(Rect2(180, 74, 1240, 756), Color("0d1927f2"))
	draw_rect(Rect2(180, 74, 1240, 6), ORO)
	draw_rect(Rect2(180, 74, 1240, 756), ORO, false, 2.0)

	_texto("HUMANIDAD LIBERADA · CAMPAÑA COMPLETADA", 210, 138, 48, ORO, TITULO, 1180, true)
	_texto("LA REINA HA CAÍDO · EL BÚNKER SE CONVIERTE EN EL CENTRO DE MANDO", 210, 176, 18, VERDE, MONO, 1180, true)

	# Retrato de La Reina derrotada + resumen de campaña
	draw_texture_rect(REINA_IMG, Rect2(226, 214, 210, 248), false, Color(1.0, 0.9, 0.95, 0.9))
	_texto("RESUMEN DE RECONSTRUCCIÓN", 476, 248, 22, CIELO, MONO, 700)
	var pasivas: int = partida.mundo.pasivas_recogidas.size()
	var pendientes := " · Recoge las restantes en el mapa" if pasivas < 12 else " · Radio del Bastión activa"
	var filas := [
		"Aldeas   /   Pueblos   /   Ciudades   /   Metrópolis",
		"%d de 12 zonas selladas · Último Bastión a salvo" % partida.mundo.zonas_liberadas.size(),
		"%d de 24 lugares reconstruidos" % partida.mundo.lugares_reconstruidos(),
		"%d de 12 pasivas activas%s" % [pasivas, pendientes],
		"Expediciones completadas   %d" % partida.mundo.expediciones_completadas,
	]
	for i in filas.size():
		_texto(filas[i], 476, 290 + i * 36, 22, PAPEL, TEXTO, 890)

	draw_rect(Rect2(226, 492, 1148, 2), BORDE)
	_texto("CRÉDITOS · ZONA CERO", 226, 534, 26, ORO, TITULO, 1148, true)
	_texto("Dirección y diseño de juego · Equipo Zona Cero", 226, 576, 20, PAPEL, TEXTO, 1148, true)
	_texto("Simulación 60 Hz, 6 clases, Campamento, Gran Constelación y 12 Zonas · Godot 4.8", 226, 610, 17, NUBE, TEXTO, 1148, true)
	_texto("Gracias por defender la línea desde el primer Voluntario hasta el Último Bastión.", 226, 650, 18, VERDE, TEXTO, 1148, true)
	_texto("Al pulsar Nueva Expedición conservas tus clases, obras, estrellas, lugares y pasivas.", 226, 696, 15, CIELO, MONO, 1148, true)

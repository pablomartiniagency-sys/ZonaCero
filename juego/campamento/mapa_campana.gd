extends Node2D
## Atlas interactivo de la Campaña 0.5 · 4 Regiones · 12 Zonas · 24 Lugares Reconstruidos · 12 Pasivas · Final y Créditos.
## Permite recorrer cualquier zona, inspeccionar su reconstrucción, lanzar batallas o duelos directos contra los 12 jefes
## (hasta La Reina en 4 carriles) y celebrar el cierre de campaña con Nueva Expedición sin duplicar recompensas.

signal volver
signal abrir_campamento(partida_ref)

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
var _combate: Node2D = null
var _ui := Control.new()
var _btns_zona: Array[Button] = []
var _btn_jugar: Button
var _btn_duelo: Button
var _btn_pasiva: Button
var _btn_creditos: Button
var _btn_simular: Button
var _btn_campamento: Button
var _btn_volver: Button
var _btn_nueva_exp: Button
var _btn_cerrar_cred: Button
var _aviso := ""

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
		var bw := 112.0 if es_reg else 98.0
		var bh := 64.0 if es_reg else 56.0
		var b := _crear_btn(
			"Zona%02d" % (zi + 1),
			"%02d\n%s" % [zi + 1, str(info.nombre)],
			Rect2(pos.x - bw * 0.5, pos.y - bh * 0.5, bw, bh),
			Color("152434"),
			reg.color,
			PAPEL,
			14
		)
		b.pressed.connect(_seleccionar_zona.bind(zi))
		_btns_zona.append(b)

	# Botones del panel inferior (dossier de la zona seleccionada)
	_btn_pasiva = _crear_btn("PasivaBtn", "Recoger pasiva", Rect2(660, 804, 344, 48), Color("1a3f2f"), VERDE, PAPEL, 18)
	_btn_pasiva.pressed.connect(_recoger_pasiva_sel)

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
	partida.campana_extendida = true
	_refrescar_botones()

func _salir() -> void:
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
	mostrando_creditos = true
	_refrescar_botones()

func _cerrar_creditos() -> void:
	mostrando_creditos = false
	_refrescar_botones()

func _nueva_expedicion() -> void:
	# Conserva descubrimientos, obras, constelación, 24 lugares y pasivas sin duplicar recompensas
	partida.zona = 0
	mostrando_creditos = false
	zona_sel = 0
	_aviso = "Nueva Expedición lista: conservas todas tus clases, obras, estrellas, 24 lugares y pasivas sin duplicar premios."
	_refrescar_botones()

func _lanzar_zona(directo_duelo: bool) -> void:
	if _combate != null:
		return
	var esc: Node2D = preload("res://partida/defensa.tscn").instantiate()
	esc.oleada = "expedicion_pinar"
	_combate = esc
	_ui.hide()
	add_child(esc)
	var est_ej: Dictionary = partida.guardar_ejercito(false)
	esc.reloj.partida.cargar_ejercito(est_ej)
	esc.reloj.partida.preparar_zona_mundial(zona_sel, true)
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
	esc.get_node("Inicio").text = "Mapa 0.5"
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
	var vis_mapa := not mostrando_creditos and _combate == null
	for b in _btns_zona:
		b.visible = vis_mapa
	_btn_jugar.visible = vis_mapa
	_btn_duelo.visible = vis_mapa
	_btn_pasiva.visible = vis_mapa
	_btn_simular.visible = vis_mapa and es_demo
	_btn_campamento.visible = vis_mapa and abrir_campamento.get_connections().size() > 0
	_btn_creditos.visible = vis_mapa and (partida.mundo.campana_completada or es_demo)
	_btn_volver.visible = vis_mapa
	_btn_nueva_exp.visible = mostrando_creditos
	_btn_cerrar_cred.visible = mostrando_creditos

	for zi in _btns_zona.size():
		var info: Dictionary = Mundo.ZONAS[zi]
		var reg: Dictionary = Mundo.REGIONES[int(info.region)]
		var lib: bool = partida.mundo.zona_liberada(zi)
		var sel := zi == zona_sel
		var bg: Color = reg.color if sel else (Color("18382c") if lib else Color("14202e"))
		var bd: Color = PAPEL if sel else (VERDE if lib else reg.color)
		var fg: Color = NEGRO if sel else (VERDE if lib else PAPEL)
		var b := _btns_zona[zi]
		b.add_theme_stylebox_override("normal", _estilo(bg, bd, 6, 3 if sel else 2))
		b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.14), PAPEL, 6, 3))
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, fg)
		var pref := "★ " if bool(info.lider.get("es_regional", false)) else ""
		var suf := " ✓" if lib else ""
		b.text = "%s%02d%s\n%s" % [pref, zi + 1, suf, str(info.nombre)]

	var info_s: Dictionary = Mundo.ZONAS[zona_sel]
	var pas_id: String = str(info_s.pasiva.id)
	var ya_pas: bool = pas_id in partida.mundo.pasivas_recogidas
	var disp_pas: bool = partida.mundo.pasiva_disponible(zona_sel)
	_btn_pasiva.disabled = not disp_pas
	_btn_pasiva.text = "PASIVA ACTIVA ✓" if ya_pas else ("Recoger %s" % str(info_s.pasiva.nombre) if disp_pas else "Libera zona siguiente para activar")
	_btn_jugar.text = "Jugar %s ▶" % str(info_s.nombre)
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

	# Cabecera global
	draw_rect(Rect2(0, 0, 1600, 90), Color("0d1927"))
	draw_rect(Rect2(0, 88, 1600, 2), BORDE)
	_texto("ZONA CERO · VERSIÓN 0.5 · CAMPAÑA COMPLETA (4 REGIONES · 12 ZONAS)", 34, 42, 34, ORO, TITULO, 940)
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

	# Panel inferior: Dossier táctico + Reconstrucción + Acciones
	var info: Dictionary = Mundo.ZONAS[zona_sel]
	var reg_s: Dictionary = Mundo.REGIONES[int(info.region)]
	var lug_s := partida.mundo.lugares_de_zona(zona_sel)
	draw_rect(Rect2(28, 634, 1544, 248), Color("0e1a28"))
	draw_rect(Rect2(28, 634, 1544, 4), reg_s.color)
	draw_rect(Rect2(28, 634, 1544, 248), BORDE, false, 1.5)

	# Columna izquierda: Identidad táctica de la zona
	_texto("%02d · %s  (%s · %d %s)" % [zona_sel + 1, str(info.nombre).to_upper(), str(reg_s.nombre), int(info.carriles), "carril" if int(info.carriles) == 1 else "carriles"],
		48, 678, 34, reg_s.color, TITULO, 560)
	_texto("Foco: %s  →  %s" % [str(info.foco), str(info.reutilizacion)], 48, 708, 16, VERDE if lug_s >= 1 else PAPEL, TEXTO, 560)
	_texto("Amenaza: %s" % str(info.amenaza), 48, 736, 15, NUBE, TEXTO, 560)
	var h_z := Mundo.horda_total_zona(zona_sel)
	_texto("Enemigos: %s  ·  Oleada: %s infectados" % [", ".join(info.enemigos).capitalize(), Mundo.formato_horda_exacto(h_z)], 48, 764, 15, CIELO, MONO, 568)
	var lid: Dictionary = info.lider
	var fases_txt := " · 3 FASES (%s)" % " → ".join(lid.fases) if bool(lid.es_regional) else " · Minijefe"
	_texto("Líder: %s (%d PV)%s" % [str(lid.nombre), int(lid.vida), fases_txt], 48, 796, 16, ORO if bool(lid.es_regional) else PAPEL, TEXTO, 560)
	if not _aviso.is_empty():
		_texto(_aviso, 48, 862, 14, VERDE, MONO, 568)
	else:
		_texto("Clic o ←/→ para recorrer las 12 zonas · Juega cualquier zona o su duelo.", 48, 862, 14, NUBE, TEXTO, 568)

	# Columna central: 2 Lugares Reconstruidos + Pasiva única
	draw_rect(Rect2(636, 650, 392, 214), Color("122232"))
	draw_rect(Rect2(636, 650, 392, 214), VERDE if lug_s >= 2 else BORDE, false, 1.5)
	_texto("RECONSTRUCCIÓN (%d/2) Y PASIVA" % lug_s, 654, 678, 15, VERDE, MONO, 356)
	var lugs: Array = info.lugares
	for li in 2:
		var ok_l := li < lug_s
		var y_l := 708 + li * 28
		draw_circle(Vector2(664, y_l - 6), 5.0, VERDE if ok_l else Color("334a5e"))
		_texto("%s · %s" % [str(lugs[li]), "RESTAURADO ✓" if ok_l else ("En obras" if lug_s == 1 and li == 1 else "Infectado")],
			680, y_l, 15, PAPEL if ok_l else NUBE, TEXTO, 336)
	_texto("Pasiva: %s" % str(info.pasiva.nombre), 654, 770, 17, ORO, TEXTO, 356)
	_texto(str(info.pasiva.desc), 654, 792, 13, CIELO, TEXTO, 356)

	# Miniatura del Búnker/La Reina en esquina inferior derecha cuando está seleccionada la zona 12
	if zona_sel == 11:
		draw_rect(Rect2(1062, 800, 494, 66), Color("28132f"))
		draw_rect(Rect2(1062, 800, 494, 66), MAGENTA, false, 1.5)
		_texto("ZONA FINAL · 4 CARRILES · SUPERHORDA + LA REINA (3 FASES)", 1078, 828, 15, MAGENTA, MONO, 462)
		_texto("Al vencer se sellan las 24 obras y el Búnker pasa a Centro de Mando.", 1078, 852, 14, PAPEL, TEXTO, 462)

func _dibujar_creditos() -> void:
	draw_texture_rect(METROPOLIS_IMG, Rect2(0, 0, 1600, 900), false, Color(0.55, 0.50, 0.62, 0.45))
	draw_rect(Rect2(0, 0, 1600, 900), Color("08111cd8"))
	draw_rect(Rect2(180, 74, 1240, 756), Color("0d1927f2"))
	draw_rect(Rect2(180, 74, 1240, 6), ORO)
	draw_rect(Rect2(180, 74, 1240, 756), ORO, false, 2.0)

	_texto("HUMANIDAD LIBERADA · CAMPAÑA 0.5 COMPLETADA", 210, 138, 48, ORO, TITULO, 1180, true)
	_texto("LA REINA HA CAÍDO · EL BÚNKER SE CONVIERTE EN EL CENTRO DE MANDO", 210, 176, 18, VERDE, MONO, 1180, true)

	# Retrato de La Reina derrotada + resumen de campaña
	draw_texture_rect(REINA_IMG, Rect2(226, 214, 210, 248), false, Color(1.0, 0.9, 0.95, 0.9))
	_texto("RESUMEN DE RECONSTRUCCIÓN", 476, 248, 22, CIELO, MONO, 700)
	var filas := [
		"• Regiones liberadas: Aldeas (1c) · Pueblos (2c) · Ciudades (3c) · Metrópolis (4c)",
		"• Zonas selladas: %d / 12  ·  Más de 43.000.000 de infectados (24.000.000 en Último Bastión)" % partida.mundo.zonas_liberadas.size(),
		"• Lugares reconstruidos: %d / 24  (Cabaña del Pinar → Centro de Mando)" % partida.mundo.lugares_reconstruidos(),
		"• Pasivas permanentes activas: %d / 12  (Radio del Bastión lista)" % partida.mundo.pasivas_recogidas.size(),
		"• Expediciones completadas: %d  (progreso permanente protegido sin duplicaciones)" % maxi(1, partida.mundo.expediciones_completadas),
	]
	for i in filas.size():
		_texto(filas[i], 476, 290 + i * 36, 18, PAPEL, TEXTO, 890)

	draw_rect(Rect2(226, 492, 1148, 2), BORDE)
	_texto("CRÉDITOS · ZONA CERO (VERSIÓN 0.5)", 226, 534, 26, ORO, TITULO, 1148, true)
	_texto("Dirección y diseño de juego · Equipo Zona Cero", 226, 576, 20, PAPEL, TEXTO, 1148, true)
	_texto("Simulación 60 Hz, 6 clases, Campamento, Gran Constelación y 12 Zonas · Godot 4.8", 226, 610, 17, NUBE, TEXTO, 1148, true)
	_texto("Gracias por defender la línea desde el primer Voluntario hasta el Último Bastión.", 226, 650, 18, VERDE, TEXTO, 1148, true)
	_texto("Al pulsar Nueva Expedición conservas tus clases, obras, estrellas, lugares y pasivas.", 226, 696, 15, CIELO, MONO, 1148, true)

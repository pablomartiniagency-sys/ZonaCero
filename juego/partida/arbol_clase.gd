extends Control
## Constelación compacta de 10 estrellas en partida (H) para Exploradora, Cazador,
## Soldado, Francotiradora y Comando. Usa botones nativos de Godot (clics exactos en
## cualquier resolución) e incluye vista previa animada de cuerpo entero y de su
## Máxima Categoría (Lince, Muralla, Bastión, Halcón, Titán), igual que Centinela.

signal aprender_clase(clase: String, id: String)

const HabClases := preload("res://datos/habilidades_clases.gd")
const Eq := preload("res://datos/equipo.gd")
const Art := preload("res://datos/manifiesto_arte.gd")
const ICONOS_HAB := preload("res://arte/iconos/habilidades_clases_iconos.png")
const Cuadros := preload("res://vista/cuadros.gd")
const RETRATOS := preload("res://arte/equipo.png")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const NEGRO := Color("091420")
const PANEL := Color("102132")
const BORDE := Color("3b576d")
const ORO := Color("ffbf54")
const CIELO := Color("72dcff")
const VERDE := Color("84e7bf")
const PAPEL := Color("fff3db")
const NUBE := Color("b0c6d6")

const CENTRO := Vector2(540, 480)

var clase := "exploradora"
var s: Dictionary = {}
var elegido := ""
var _tiempo := 0.0
var _espec := preload("res://vista/especialistas.gd").new()
var _btns_estrella: Array[Button] = []
var _btn_aprender: Button

func _ready() -> void:
	name = "ArbolClase"
	size = Vector2(1600, 900)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 10 botones nativos sobre cada estrella para clics/hover 100 % exactos en cualquier resolución
	for i in 10:
		var b := Button.new()
		b.name = "Estrella%d" % i
		var r := 32.0 if i == 9 else 26.0
		b.position = HabClases.POSICIONES[i] - Vector2(r, r)
		b.size = Vector2(r * 2.0, r * 2.0)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for k in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
		b.pressed.connect(_al_pulsar_estrella.bind(i))
		b.mouse_entered.connect(queue_redraw)
		b.mouse_exited.connect(queue_redraw)
		add_child(b)
		_btns_estrella.append(b)
	_btn_aprender = Button.new()
	_btn_aprender.name = "AprenderClase"
	_btn_aprender.position = Vector2(986, 650)
	_btn_aprender.size = Vector2(400, 56)
	_btn_aprender.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_aprender.add_theme_font_override("font", TEXTO)
	_btn_aprender.add_theme_font_size_override("font_size", 21)
	_btn_aprender.pressed.connect(_al_pulsar_aprender)
	add_child(_btn_aprender)
	hide()

func _estilo_boton_aprender(enc: bool, puede: bool) -> void:
	for clave in ["normal", "hover", "pressed", "disabled", "focus"]:
		var st := StyleBoxFlat.new()
		if enc:
			st.bg_color = VERDE
			st.border_color = VERDE
		elif puede:
			st.bg_color = ORO.lightened(0.1) if clave in ["hover", "pressed"] else ORO
			st.border_color = PAPEL
		else:
			st.bg_color = Color("172432")
			st.border_color = BORDE
		st.set_border_width_all(2)
		st.set_corner_radius_all(3)
		_btn_aprender.add_theme_stylebox_override(clave, st)
	var txt_col := NEGRO if (enc or puede) else NUBE
	for ck in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		_btn_aprender.add_theme_color_override(ck, txt_col)

func _al_pulsar_estrella(i: int) -> void:
	if not HabClases.ARBOLES.has(clase):
		return
	var id: String = str(HabClases.ARBOLES[clase].nodos[i].id)
	if id == elegido:
		aprender_clase.emit(clase, id)
	else:
		elegido = id
		_actualizar_boton()
		queue_redraw()

func _al_pulsar_aprender() -> void:
	if not elegido.is_empty():
		aprender_clase.emit(clase, elegido)

func configurar(nueva_clase: String, estado: Dictionary) -> void:
	if clase != nueva_clase:
		clase = nueva_clase
		elegido = ""
	s = estado
	if HabClases.ARBOLES.has(clase):
		var nodos: Array = HabClases.ARBOLES[clase].nodos
		for i in mini(nodos.size(), _btns_estrella.size()):
			_btns_estrella[i].tooltip_text = "%s: %s" % [str(nodos[i].nombre), str(nodos[i].desc)]
		if elegido.is_empty() or HabClases.ficha_nodo(clase, elegido).is_empty():
			var apr: Array = s.get("talentos_clases", {}).get(clase, [])
			elegido = str(nodos[0].id)
			for n in nodos:
				if HabClases.disponible(clase, str(n.id), apr):
					elegido = str(n.id)
					break
	_actualizar_boton()
	queue_redraw()

func _actualizar_boton() -> void:
	if not _btn_aprender or not HabClases.ARBOLES.has(clase) or s.is_empty():
		return
	var apr: Array = s.get("talentos_clases", {}).get(clase, [])
	var puntos: int = int(s.get("puntos", 0))
	var sel := HabClases.ficha_nodo(clase, elegido)
	if sel.is_empty():
		_btn_aprender.disabled = true
		_btn_aprender.text = "Selecciona una estrella"
		_estilo_boton_aprender(false, false)
		return
	var enc_s: bool = elegido in apr
	var disp_s: bool = HabClases.disponible(clase, elegido, apr)
	var coste_s: int = int(sel.coste)
	var puede_s: bool = disp_s and puntos >= coste_s and str(s.get("estado", "")) == "en_curso"
	_btn_aprender.disabled = not puede_s
	if enc_s:
		_btn_aprender.text = "Categoría equipada ✓" if int(sel.rama) == 3 else "Aprendida ✓"
	elif puede_s and coste_s == 0:
		_btn_aprender.text = "Equipar %s · Gratis" % str(HabClases.ARBOLES[clase].evolucion_nombre)
	elif puede_s:
		_btn_aprender.text = "Aprender · 1 punto"
	elif str(s.get("estado", "")) != "en_curso":
		_btn_aprender.text = "Recluta para empezar"
	elif not disp_s:
		_btn_aprender.text = "Domina 2 ramas primero" if int(sel.rama) == 3 else "Completa antes el nodo anterior"
	else:
		_btn_aprender.text = "Sin puntos de ronda (gana XP)"
	_estilo_boton_aprender(enc_s, puede_s)

func _process(delta: float) -> void:
	if not visible:
		return
	_tiempo += delta
	queue_redraw()

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar_t := false) -> void:
	var sz := tam
	if w > 0.0:
		while sz > 11 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
			sz -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar_t else HORIZONTAL_ALIGNMENT_LEFT, w, sz, c)

func _estrella(p: Vector2, rad: float, col: Color, encendida: bool) -> void:
	if encendida:
		draw_circle(p, rad * 1.9, Color(col.r, col.g, col.b, 0.22))
	var pts := PackedVector2Array()
	for i in 8:
		var ang := float(i) * PI * 0.25
		var r := rad if i % 2 == 0 else rad * 0.44
		pts.append(p + Vector2(cos(ang), sin(ang)) * r)
	draw_colored_polygon(pts, col)
	if encendida:
		draw_circle(p, rad * 0.35, PAPEL)

func _dibujar_vista_personaje(caja: Rect2, es_evo: bool, pulso: float) -> void:
	draw_rect(caja, Color("07111e"))
	draw_rect(caja, ORO if es_evo else BORDE, false, 2.0 if es_evo else 1.5)
	var cx := caja.get_center().x
	var cy := caja.get_center().y + 6.0
	for j in 3:
		draw_arc(Vector2(cx, cy), 40.0 + float(j) * 20.0, 0.0, TAU, 48, Color("ffbf5438") if es_evo else Color("243e5280"), 1.5)
	if es_evo:
		for g in 4:
			draw_circle(Vector2(cx, cy - 8.0), 68.0 - float(g) * 14.0 + pulso * 5.0, Color(1.0, 0.80, 0.28, 0.06))
	draw_line(Vector2(caja.position.x + 28, caja.end.y - 16), Vector2(caja.end.x - 28, caja.end.y - 16), Color("51677c"), 2.0)
	var pies := Vector2(cx - 4.0, caja.end.y - 12.0)
	var cidx := Eq.CLASES.find(clase)
	var tiro_demo := fmod(_tiempo, 1.35)
	var tinte := Color(1.08, 1.03, 0.92) if es_evo else Color.WHITE
	if cidx <= 2:
		Cuadros.dibujar_defensor(self, pies, 0.62, cidx, false, false, false, [], tiro_demo, false, 1.35, _tiempo, 9.0, tinte, 0.8 if tiro_demo < 0.1 else 0.0, false)
	else:
		_espec.identidad = -1
		_espec.encare = 0.0
		_espec.colocar(self, pies, 0.29, tinte)
		_espec.preparar(cidx, _tiempo, tiro_demo, false, 1.35, 0.0, 9.0, -1.0)
		_espec.pintar(cidx)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if es_evo:
		var cr := Vector2(caja.end.x - 22.0, caja.position.y + 20.0)
		_estrella(cr, 8.5 + pulso * 1.5, ORO, true)
		_texto("MÁXIMA CATEGORÍA · " + str(HabClases.ARBOLES[clase].evolucion_nombre).to_upper(), caja.position.x + 10, caja.position.y + 22, 13, ORO, MONO, caja.size.x - 44, false)
	else:
		_texto("VISTA PREVIA EN COMBATE", caja.position.x + 8, caja.position.y + 18, 12, NUBE, MONO, caja.size.x - 16, false)

func _draw() -> void:
	if not visible or not HabClases.ARBOLES.has(clase) or s.is_empty():
		return
	var arbol_info: Dictionary = HabClases.ARBOLES[clase]
	var nodos: Array = arbol_info.nodos
	var apr: Array = s.get("talentos_clases", {}).get(clase, [])
	var puntos: int = int(s.get("puntos", 0))
	var pulso := 0.5 + 0.5 * sin(_tiempo * 4.0)

	# Fondo estelar suave del árbol (lado izquierdo)
	draw_rect(Rect2(174, 218, 770, 518), Color("07111e"))
	draw_rect(Rect2(174, 218, 770, 518), BORDE, false, 1.5)
	for j in 3:
		draw_arc(CENTRO, 92.0 + float(j) * 72.0, 0.0, TAU, 64, Color("38526538"), 1.5)

	# Etiquetas de las 3 ramas
	var ramas: Array = arbol_info.ramas
	_texto(str(ramas[0]).to_upper(), 196, 344, 15, HabClases.COLORES_RAMA[0], MONO, 170)
	_texto(str(ramas[1]).to_upper(), 456, 718, 15, HabClases.COLORES_RAMA[1], MONO, 170, true)
	_texto(str(ramas[2]).to_upper(), 732, 344, 15, HabClases.COLORES_RAMA[2], MONO, 170, true)

	# Conexiones radiales
	var enlaces := [
		[-1, 0], [0, 1], [1, 2],
		[-1, 3], [3, 4], [3, 5],
		[-1, 6], [6, 7], [7, 8],
		[2, 9], [4, 9], [5, 9], [8, 9],
	]
	for par in enlaces:
		var ia: int = int(par[0])
		var ib: int = int(par[1])
		var pa: Vector2 = CENTRO if ia < 0 else HabClases.POSICIONES[ia]
		var pb: Vector2 = HabClases.POSICIONES[ib]
		var enc_a := ia < 0 or str(nodos[ia].id) in apr
		var enc_b := str(nodos[ib].id) in apr
		var col_l: Color = HabClases.COLORES_RAMA[int(nodos[ib].rama)]
		if enc_a and enc_b:
			draw_line(pa, pb, Color(col_l, 0.25), 8.0)
			draw_line(pa, pb, ORO, 3.0)
		elif enc_a:
			draw_line(pa, pb, Color(col_l, 0.72), 2.5)
		else:
			draw_line(pa, pb, Color(col_l, 0.22), 1.5)

	# Retrato central de la clase
	draw_circle(CENTRO, 48.0, NEGRO)
	draw_arc(CENTRO, 48.0, 0.0, TAU, 36, ORO, 2.5)
	var cidx := Eq.CLASES.find(clase)
	if cidx >= 0:
		var tw := float(RETRATOS.get_width()) / 3.0
		var th := float(RETRATOS.get_height()) / 2.0
		var src := Rect2(float(cidx % 3) * tw, float(cidx / 3) * th, tw, th)
		draw_texture_rect_region(RETRATOS, Rect2(CENTRO - Vector2(34, 34), Vector2(68, 68)), src, Color.WHITE)

	# Dibujar las 10 estrellas con sus iconos pixel art reales (Fase 1)
	var adv_idx := HabClases.CLASES.find(clase)
	for i in nodos.size():
		var n: Dictionary = nodos[i]
		var id: String = str(n.id)
		var p: Vector2 = HabClases.POSICIONES[i]
		var enc: bool = id in apr
		var disp: bool = HabClases.disponible(clase, id, apr)
		var coste: int = int(n.coste)
		var pagable: bool = disp and puntos >= coste
		var col_n: Color = HabClases.COLORES_RAMA[int(n.rama)]
		var rad := 26.0 if i == 9 else 21.0
		var hov_i := i < _btns_estrella.size() and _btns_estrella[i].is_hovered()

		if enc:
			draw_circle(p, rad + 6.0, Color(ORO.r, ORO.g, ORO.b, 0.24))
		elif pagable:
			draw_arc(p, rad + 4.0 + pulso * 2.5, 0.0, TAU, 24, col_n, 2.5)
		draw_circle(p, rad, Color("1a2d3f") if (enc or pagable) else Color("0d1825"))
		if adv_idx >= 0:
			var ic_s := rad * 1.48
			var tinta_ic := Color.WHITE if (enc or pagable) else (Color(0.75, 0.82, 0.9, 0.9) if disp else Color(0.45, 0.52, 0.62, 0.65))
			draw_texture_rect_region(ICONOS_HAB, Rect2(p - Vector2(ic_s, ic_s) * 0.5, Vector2(ic_s, ic_s)), Art.rect_hab_clase(adv_idx, i), tinta_ic)
		draw_arc(p, rad, 0.0, TAU, 24, ORO if enc else (col_n if disp else col_n.darkened(0.55)), 2.5 if (enc or i == 9) else 1.8)

		if id == elegido or hov_i:
			draw_arc(p, rad + 7.0, 0.0, TAU, 28, PAPEL, 2.5)
		_texto(str(n.nombre), p.x - 68, p.y + rad + 18, 13 if i == 9 else 12, PAPEL if (enc or id == elegido) else NUBE, TEXTO, 136, true)

	# Panel derecho: Cabecera + Vista Previa animada (incl. Máxima Categoría) + Ficha de estrella
	draw_rect(Rect2(962, 218, 448, 518), PANEL)
	draw_rect(Rect2(962, 218, 448, 518), BORDE, false, 2.0)

	_texto(str(arbol_info.titulo).to_upper(), 986, 256, 32, PAPEL, TITULO, 240)
	_texto("Bolsa común · %d/10 · Máx: %s" % [apr.size(), str(arbol_info.evolucion_nombre)], 986, 278, 14, CIELO, MONO, 248)
	draw_rect(Rect2(1240, 232, 148, 42), Color("162e42"))
	draw_rect(Rect2(1240, 232, 148, 42), ORO if puntos > 0 else BORDE, false, 1.5)
	_texto("%d PT libre%s" % [puntos, "s" if puntos != 1 else ""], 1246, 260, 17, ORO if puntos > 0 else NUBE, MONO, 136, true)

	var sel := HabClases.ficha_nodo(clase, elegido)
	var es_evo := not sel.is_empty() and int(sel.rama) == 3
	var evo_equip := str(nodos[9].id) in apr
	_dibujar_vista_personaje(Rect2(986, 292, 400, 176), es_evo or evo_equip, pulso)

	if not sel.is_empty():
		var col_s: Color = HabClases.COLORES_RAMA[int(sel.rama)]
		var rama_lbl := "MÁXIMA CATEGORÍA · EVOLUCIÓN" if es_evo else ("RAMA · " + str(ramas[int(sel.rama)]).to_upper())
		draw_rect(Rect2(986, 480, 400, 158), Color("0b1826"))
		draw_rect(Rect2(986, 480, 400, 158), col_s, false, 2.0)
		_texto(rama_lbl, 1004, 504, 13, col_s, MONO, 364)
		_texto(str(sel.nombre), 1004, 536, 28, PAPEL, TITULO, 364)
		var palabras := str(sel.desc).split(" ")
		var linea := ""
		var ly := 566.0
		for pal in palabras:
			var cand := pal if linea.is_empty() else (linea + " " + pal)
			if TEXTO.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 362.0:
				_texto(linea, 1004, ly, 16, PAPEL, TEXTO, 364)
				ly += 21.0
				linea = pal
			else:
				linea = cand
		if not linea.is_empty():
			_texto(linea, 1004, ly, 16, PAPEL, TEXTO, 364)
		_texto("Clic 2 veces en una estrella o pulsa Aprender.", 986, 724, 13, NUBE, MONO, 400, true)

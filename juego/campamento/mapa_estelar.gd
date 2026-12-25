extends Control
## Visor interactivo de la Gran Constelación de Estrellas (29 estrellas · 4 cuadrantes · 6 puentes).
## Soporta arrastre libre (pan), zoom suave (rueda y botones), vista de camino más corto
## al pasar el ratón, compra inmediata y reinicio gratuito entre rondas.

signal cerrar
signal cambio_estrellas

const ConstCamp := preload("res://datos/constelacion_campamento.gd")
const UiEra := preload("res://vista/ui_era.gd")
const COMP_TEX := preload("res://arte/iconos/componente.png")
const FONDO_ESTELAR := preload("res://arte/campamento/constelacion_fondo.png")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const NEGRO := Color("07101c")
const PANEL := Color("0d1c2cf2")
const BORDE := Color("39556d")
const ORO := Color("ffbf54")
const CIELO := Color("72dcff")
const VERDE := Color("84e7bf")
const PAPEL := Color("fff3db")
const NUBE := Color("a8bfce")

const LIENZO := Rect2(20, 72, 1152, 804)
const INSPECTOR := Rect2(1188, 72, 392, 804)

var partida = null
var abierto := false
var cam_centro := Vector2(0, -45)
var cam_zoom := 0.64
var _arrastrando := false
var _ultimo_raton := Vector2.ZERO
var _hover_id := ""
var _seleccion_id := "E0"
var _aviso := ""
var _tiempo := 0.0
var _fondo_estrellas: Array[Dictionary] = []
var _rafaga_estelar: Array[Dictionary] = []

func _ready() -> void:
	name = "MapaEstelar"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size = Vector2(1600, 900)
	z_index = 16
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Fondo de cielo estrellado determinista
	var rng := RandomNumberGenerator.new()
	rng.seed = 90421
	for i in 140:
		_fondo_estrellas.append({
			"pos": Vector2(rng.randf_range(LIENZO.position.x + 8, LIENZO.end.x - 8), rng.randf_range(LIENZO.position.y + 8, LIENZO.end.y - 8)),
			"tam": rng.randf_range(1.2, 2.8),
			"fase": rng.randf_range(0.0, TAU),
			"vel": rng.randf_range(1.2, 3.2),
		})
	hide()

func abrir(p) -> void:
	partida = p
	abierto = true
	_aviso = ""
	_hover_id = ""
	_seleccion_id = "N1" if partida != null and partida.constelacion.encendidas.size() == 1 else "E0"
	centrar()
	mouse_filter = Control.MOUSE_FILTER_STOP
	show()
	queue_redraw()

func ocultar() -> void:
	abierto = false
	_arrastrando = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	queue_redraw()

func centrar() -> void:
	cam_centro = Vector2(0, -56)
	cam_zoom = 0.50
	queue_redraw()

func _process(delta: float) -> void:
	if not abierto:
		return
	_tiempo += delta
	queue_redraw()

func _a_pantalla(p_mundo: Vector2) -> Vector2:
	return LIENZO.get_center() + (p_mundo - cam_centro) * cam_zoom

func _buscar_estrella(pos: Vector2) -> String:
	if not LIENZO.has_point(pos):
		return ""
	var mejor := ""
	var mejor_d := 28.0
	for id in ConstCamp.ESTRELLAS:
		var p := _a_pantalla(ConstCamp.ESTRELLAS[id].pos)
		var d := pos.distance_to(p)
		var rad := 26.0 if bool(ConstCamp.ESTRELLAS[id].get("mayor", false)) else 20.0
		if d <= maxf(rad, mejor_d * 0.85) and d < mejor_d:
			mejor_d = d
			mejor = str(id)
	return mejor

func _input(e: InputEvent) -> void:
	if not abierto or partida == null:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_TAB]:
			cerrar.emit()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode == KEY_C:
			centrar()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode in [KEY_PLUS, KEY_EQUAL]:
			cam_zoom = clampf(cam_zoom * 1.15, 0.45, 1.45)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode == KEY_MINUS:
			cam_zoom = clampf(cam_zoom / 1.15, 0.45, 1.45)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
	if e is InputEventMouseMotion:
		var mp: Vector2 = get_local_mouse_position()
		if _arrastrando:
			var delta_m: Vector2 = mp - _ultimo_raton
			cam_centro -= delta_m / cam_zoom
			cam_centro.x = clampf(cam_centro.x, -700.0, 700.0)
			cam_centro.y = clampf(cam_centro.y, -720.0, 560.0)
			_ultimo_raton = mp
		else:
			_hover_id = _buscar_estrella(mp)
		queue_redraw()
		return
	if e is InputEventMouseButton:
		var pos: Vector2 = get_local_mouse_position()
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed and LIENZO.has_point(pos):
			cam_zoom = clampf(cam_zoom * 1.12, 0.45, 1.45)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed and LIENZO.has_point(pos):
			cam_zoom = clampf(cam_zoom / 1.12, 0.45, 1.45)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if e.button_index == MOUSE_BUTTON_LEFT:
			if not e.pressed:
				_arrastrando = false
				return
			# Botón Cerrar cabecera
			if Rect2(1386, 16, 194, 44).has_point(pos):
				cerrar.emit()
				get_viewport().set_input_as_handled()
				return
			# Controles de zoom en esquina inferior izquierda del lienzo
			if Rect2(36, 822, 42, 38).has_point(pos):
				cam_zoom = clampf(cam_zoom * 1.15, 0.45, 1.45)
				queue_redraw()
				get_viewport().set_input_as_handled()
				return
			if Rect2(84, 822, 42, 38).has_point(pos):
				cam_zoom = clampf(cam_zoom / 1.15, 0.45, 1.45)
				queue_redraw()
				get_viewport().set_input_as_handled()
				return
			if Rect2(134, 822, 118, 38).has_point(pos):
				centrar()
				get_viewport().set_input_as_handled()
				return
			# Botón Comprar estrella en inspector
			if Rect2(1208, 424, 352, 52).has_point(pos):
				_intentar_encender(_seleccion_id)
				get_viewport().set_input_as_handled()
				return
			# Botón Reiniciar estrellas gratis
			if Rect2(1208, 796, 352, 56).has_point(pos):
				var res: Dictionary = partida.reiniciar_estrellas_campana()
				if int(res.devueltas) > 0:
					_aviso = "Reiniciadas %d estrellas gratis (+%d Mér., +%d Comp.)." % [int(res.devueltas), int(res.meritos), int(res.componentes)]
					cambio_estrellas.emit()
				else:
					_aviso = "Solo tienes encendida La Hoguera inicial."
				queue_redraw()
				get_viewport().set_input_as_handled()
				return
			# Clic en el lienzo estelar
			if LIENZO.has_point(pos):
				var hit := _buscar_estrella(pos)
				if not hit.is_empty():
					if hit == _seleccion_id:
						_intentar_encender(hit)
					else:
						_seleccion_id = hit
						_aviso = ""
					queue_redraw()
				else:
					_arrastrando = true
					_ultimo_raton = pos
				get_viewport().set_input_as_handled()
				return

func _intentar_encender(id: String) -> void:
	if id.is_empty() or partida == null:
		return
	var r: Dictionary = partida.encender_estrella_campana(id)
	if bool(r.ok):
		_aviso = "★ ¡Estrella encendida: %s!" % str(ConstCamp.ESTRELLAS[id].nombre)
		cambio_estrellas.emit()
	else:
		_aviso = str(r.get("motivo", "No disponible"))
	queue_redraw()

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar_t := false) -> void:
	var s := tam
	if w > 0.0:
		while s > 11 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
			s -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar_t else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)

func _dibujar_estrella_forma(centro: Vector2, radio: float, col: Color, brillo: float) -> void:
	if brillo > 0.0:
		draw_circle(centro, radio * 2.15, Color(col.r, col.g, col.b, 0.14 * brillo))
		draw_circle(centro, radio * 1.45, Color(col.r, col.g, col.b, 0.28 * brillo))
	var pts := PackedVector2Array()
	for i in 8:
		var ang := float(i) * PI * 0.25
		var r := radio if i % 2 == 0 else radio * 0.42
		pts.append(centro + Vector2(cos(ang), sin(ang)) * r)
	draw_colored_polygon(pts, col)
	draw_circle(centro, radio * 0.36, PAPEL)

func _draw() -> void:
	if not abierto or partida == null:
		return
	var constel = partida.constelacion
	var mer_disp: int = partida.meritos_campana()
	var comp_disp: int = partida.componentes_campana()
	var era_niv: int = clampi(int(partida.estado_ejercito().era.get("nivel", 0)), 0, 3)

	# Fondo completo nocturno 100 % opaco (sin traspasar HUD del Campamento)
	draw_rect(Rect2(0, 0, 1600, 900), Color("050b14"))

	# Cabecera
	_texto("GRAN CONSTELACIÓN DEL CAMPAMENTO", 24, 48, 34, ORO, TITULO, 540)
	_texto("Arrastra para explorar · Rueda para zoom · Clic 2 veces para encender · %d / %d estrellas" % [constel.encendidas.size(), ConstCamp.ESTRELLAS.size()], 540, 44, 16, NUBE, TEXTO, 820)
	var r_cerrar := Rect2(1386, 16, 194, 44)
	UiEra.panel(self, r_cerrar, era_niv, UiEra.PRINCIPAL, 8.0)
	_texto("Campamento  (Esc)", r_cerrar.position.x + 6, r_cerrar.position.y + 29, 18, PAPEL, TEXTO, r_cerrar.size.x - 12, true)

	# Lienzo estelar con carta astronómica pixel art Nano Banana + parallax suave
	var px_off := Vector2(clampf(-cam_centro.x * 0.06, -32.0, 32.0), clampf(-(cam_centro.y + 56.0) * 0.06, -24.0, 24.0))
	var bg_w := LIENZO.size.x + 80.0
	var bg_h := LIENZO.size.y + 60.0
	var r_bg := Rect2(LIENZO.position.x - 40.0 + px_off.x, LIENZO.position.y - 30.0 + px_off.y, bg_w, bg_h)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_texture_rect(FONDO_ESTELAR, r_bg, false, Color(0.92, 0.94, 1.0, 0.96))
	# Veladura sutil para garantizar contraste perfecto de estrellas y aristas
	draw_rect(LIENZO, Color(0.02, 0.04, 0.08, 0.16))
	# Sutil marco dorado/era superpuesto alrededor del lienzo
	draw_rect(LIENZO, Color(0.02, 0.04, 0.08, 1.0), false, 6.0)
	# Tapar posible reborde del parallax tras el borde del lienzo con franjas sólidas limpias
	draw_rect(Rect2(0, 0, 1600, LIENZO.position.y), Color("050b14"))
	draw_rect(Rect2(0, LIENZO.end.y, 1600, 900.0 - LIENZO.end.y), Color("050b14"))
	draw_rect(Rect2(0, 0, LIENZO.position.x, 900), Color("050b14"))
	draw_rect(Rect2(LIENZO.end.x, 0, 1600.0 - LIENZO.end.x, 900), Color("050b14"))
	# Re-dibujar cabecera encima de la franja limpia
	_texto("GRAN CONSTELACIÓN DEL CAMPAMENTO", 24, 48, 34, ORO, TITULO, 540)
	_texto("Arrastra para explorar · Rueda para zoom · Clic 2 veces para encender · %d / %d estrellas" % [constel.encendidas.size(), ConstCamp.ESTRELLAS.size()], 540, 44, 16, NUBE, TEXTO, 820)
	UiEra.panel(self, r_cerrar, era_niv, UiEra.PRINCIPAL, 8.0)
	_texto("Campamento  (Esc)", r_cerrar.position.x + 6, r_cerrar.position.y + 29, 18, PAPEL, TEXTO, r_cerrar.size.x - 12, true)

	# Estrellas ambientales titilantes
	for es in _fondo_estrellas:
		var a := 0.25 + 0.35 * (0.5 + 0.5 * sin(_tiempo * float(es.vel) + float(es.fase)))
		draw_circle(es.pos, float(es.tam), Color(0.88, 0.94, 1.0, a * 0.7))

	# Etiquetas de cuadrantes en el espacio
	var rotulos_q := [
		["NORTE · FUEGO", Vector2(-195, -490), ConstCamp.COLORES_RAMA.fuego],
		["OESTE · MURO", Vector2(-575, -62), ConstCamp.COLORES_RAMA.muro],
		["ESTE · SUMINISTROS", Vector2(575, -62), ConstCamp.COLORES_RAMA.suministros],
		["SUR · PELOTÓN", Vector2(0, 622), ConstCamp.COLORES_RAMA.peloton],
	]
	for rq in rotulos_q:
		var pr := _a_pantalla(rq[1])
		if LIENZO.has_point(pr):
			_texto(rq[0], pr.x - 110, pr.y, 15, Color(rq[2].r, rq[2].g, rq[2].b, 0.72), MONO, 220, true)

	# Camino más corto hacia la estrella inspeccionada (hover o selección)
	var foco_id := _hover_id if not _hover_id.is_empty() else _seleccion_id
	var ruta_preview: Array[String] = constel.camino_mas_corto(foco_id)
	var aristas_preview := {}
	for ri in maxi(0, ruta_preview.size() - 1):
		aristas_preview[ruta_preview[ri] + "|" + ruta_preview[ri + 1]] = true
		aristas_preview[ruta_preview[ri + 1] + "|" + ruta_preview[ri]] = true

	# Dibujar aristas
	for par in ConstCamp.ARISTAS:
		var a_id: String = str(par[0])
		var b_id: String = str(par[1])
		var pa := _a_pantalla(ConstCamp.ESTRELLAS[a_id].pos)
		var pb := _a_pantalla(ConstCamp.ESTRELLAS[b_id].pos)
		if not LIENZO.grow(80).has_point(pa) and not LIENZO.grow(80).has_point(pb):
			continue
		var enc_a: bool = constel.esta_encendida(a_id)
		var enc_b: bool = constel.esta_encendida(b_id)
		var es_puente: bool = str(ConstCamp.ESTRELLAS[a_id].rama) == "puente" or str(ConstCamp.ESTRELLAS[b_id].rama) == "puente"
		var en_prev: bool = aristas_preview.has(a_id + "|" + b_id)
		if enc_a and enc_b:
			draw_line(pa, pb, Color("ffcf6244"), 7.5)
			draw_line(pa, pb, ORO, 3.0)
			# Pulso luminoso viajando lentamente por la constelación encendida
			var u_p := fmod(_tiempo * 0.38 + float(par[0].hash() % 10) * 0.1, 1.0)
			var pt_p := pa.lerp(pb, u_p)
			draw_circle(pt_p, 5.5, Color(1.0, 0.94, 0.68, 0.42))
			draw_circle(pt_p, 2.5, Color(1.0, 0.99, 0.88, 0.95))
		elif en_prev:
			draw_line(pa, pb, Color("72dcffaa"), 3.5)
		elif enc_a or enc_b:
			var col_alc := Color("d39bff90") if es_puente else Color("85dcff88")
			draw_line(pa, pb, col_alc, 2.5)
		else:
			var col_off := Color("7b5aa648") if es_puente else Color("3b587555")
			draw_line(pa, pb, col_off, 1.5)

	# Dibujar las 29 estrellas con los 5 sprites pixel-art de Fase 6 (hoguera, menor, mayor, puente, omega)
	for id in ConstCamp.ESTRELLAS:
		var info: Dictionary = ConstCamp.ESTRELLAS[id]
		var p := _a_pantalla(info.pos)
		if not LIENZO.grow(24).has_point(p):
			continue
		var enc: bool = constel.esta_encendida(id)
		var chk: Dictionary = constel.puede_comprar(id, mer_disp, comp_disp)
		var alc: bool = constel.es_alcanzable(id)
		var rama_s: String = str(info.rama)
		var col_r: Color = ConstCamp.COLORES_RAMA[rama_s]
		var es_mayor: bool = bool(info.get("mayor", false))
		var es_sup: bool = bool(info.get("suprema", false))
		var tipo_st := "hoguera" if id == "E0" else ("omega" if es_sup else ("puente" if rama_s == "puente" else ("mayor" if es_mayor else "menor")))
		var rad := (22.0 if es_sup else (17.5 if es_mayor else 13.5)) * clampf(cam_zoom * 1.25, 0.72, 1.35)
		var pulso := 0.5 + 0.5 * sin(_tiempo * 3.8 + p.x * 0.02)
		var tam_sp := rad * 2.85
		var r_sp := Rect2(p.x - tam_sp * 0.5, p.y - tam_sp * 0.5, tam_sp, tam_sp)

		if enc:
			draw_circle(p, rad * 2.05, Color(ORO.r, ORO.g, ORO.b, 0.16 + 0.07 * pulso))
			draw_circle(p, rad * 1.15, Color(1.0, 0.90, 0.55, 0.28 + 0.10 * pulso))
			UiEra.icono_estrella(self, r_sp, tipo_st, Color.WHITE if es_sup or id == "E0" else Color("fff0b8"))
		elif bool(chk.ok):
			draw_circle(p, rad * 1.65, Color(col_r.r, col_r.g, col_r.b, 0.16 + 0.08 * pulso))
			draw_arc(p, rad + 4.5 + pulso * 2.5, 0.0, TAU, 24, col_r, 2.2)
			UiEra.icono_estrella(self, r_sp, tipo_st, col_r.lightened(0.25))
		elif alc:
			draw_arc(p, rad + 3.0, 0.0, TAU, 20, Color("8da6ba60"), 1.5)
			UiEra.icono_estrella(self, r_sp.grow(-rad * 0.15), tipo_st, Color(col_r.r * 0.65, col_r.g * 0.65, col_r.b * 0.75, 0.85))
		else:
			UiEra.icono_estrella(self, r_sp.grow(-rad * 0.28), tipo_st, Color(0.28, 0.36, 0.48, 0.62))

		if id == _seleccion_id or id == _hover_id:
			var ang_o := _tiempo * 1.4
			draw_arc(p, rad + 9.0, 0.0, TAU, 32, Color(PAPEL, 0.92), 2.2)
			for oi in 2:
				var op := p + Vector2(cos(ang_o + float(oi) * PI), sin(ang_o + float(oi) * PI)) * (rad + 9.0)
				draw_circle(op, 3.0, ORO)
		if cam_zoom >= 0.56 or es_mayor or id == _seleccion_id or id == _hover_id:
			_texto(str(info.nombre), p.x - 74, p.y + rad + 18, 12 if not es_mayor else 13, PAPEL if (enc or id == _seleccion_id) else NUBE, TEXTO, 148, true)

	draw_rect(LIENZO, Color(0.85, 0.68, 0.32, 0.72), false, 2.0)

	# Controles de zoom + Leyenda en esquina inferior del lienzo
	for bi in 3:
		var rb := Rect2(36, 822, 42, 38) if bi == 0 else (Rect2(84, 822, 42, 38) if bi == 1 else Rect2(134, 822, 118, 38))
		UiEra.panel(self, rb, era_niv, UiEra.SECUNDARIA, 6.0)
		_texto(["+", "−", "Centrar (C)"][bi], rb.position.x + 2, rb.position.y + 26, 17 if bi < 2 else 15, PAPEL, TEXTO, rb.size.x - 4, true)
	_texto("★ Dorada: Encendida   ·   Anillo brillante: Lista para comprar   ·   Cristal violeta: Puente entre ramas", 270, 847, 14, NUBE, MONO, 886)

	# Panel Inspector derecho (skin 9-slice de Era)
	UiEra.panel(self, INSPECTOR, era_niv, UiEra.PRINCIPAL, 12.0)

	# Divisas disponibles con iconos reales
	UiEra.panel(self, Rect2(1208, 90, 170, 54), era_niv, UiEra.SECUNDARIA, 8.0)
	UiEra.icono_merito(self, Rect2(1214, 99, 32, 32))
	_texto(("%d Mérito" if mer_disp == 1 else "%d Méritos") % mer_disp, 1250, 116, 18, VERDE, MONO, 122)
	_texto("De rondas", 1250, 136, 12, NUBE, TEXTO, 122)

	UiEra.panel(self, Rect2(1390, 90, 170, 54), era_niv, UiEra.SECUNDARIA, 8.0)
	draw_texture_rect(COMP_TEX, Rect2(1396, 99, 32, 32), false)
	_texto("%d Comp." % comp_disp, 1432, 116, 18, CIELO, MONO, 122)
	_texto("De zonas", 1432, 136, 12, NUBE, TEXTO, 122)

	# Ficha de la estrella seleccionada
	var sel_id := _seleccion_id if ConstCamp.ESTRELLAS.has(_seleccion_id) else "E0"
	var s_info: Dictionary = ConstCamp.ESTRELLAS[sel_id]
	var s_col: Color = ConstCamp.COLORES_RAMA[str(s_info.rama)]
	var s_chk: Dictionary = constel.puede_comprar(sel_id, mer_disp, comp_disp)
	var s_enc: bool = constel.esta_encendida(sel_id)
	var sel_tipo := "hoguera" if sel_id == "E0" else ("omega" if bool(s_info.get("suprema", false)) else ("puente" if str(s_info.rama) == "puente" else ("mayor" if bool(s_info.get("mayor", false)) else "menor")))
	UiEra.panel(self, Rect2(1208, 162, 352, 246), era_niv, UiEra.ACTIVA if s_enc else UiEra.SECUNDARIA, 10.0)
	UiEra.icono_estrella(self, Rect2(1502, 174, 44, 44), sel_tipo, Color.WHITE if s_enc else s_col)
	_texto(str(ConstCamp.NOMBRES_RAMA[str(s_info.rama)]).to_upper(), 1224, 190, 14, s_col, MONO, 270)
	_texto(str(s_info.nombre), 1224, 226, 28, PAPEL, TITULO, 270)
	# Descripción en líneas limpias
	var palabras := str(s_info.desc).split(" ")
	var linea := ""
	var ly := 260.0
	for pal in palabras:
		var cand := pal if linea.is_empty() else (linea + " " + pal)
		if TEXTO.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 318.0:
			_texto(linea, 1224, ly, 16, PAPEL, TEXTO, 320)
			ly += 22.0
			linea = pal
		else:
			linea = cand
	if not linea.is_empty():
		_texto(linea, 1224, ly, 16, PAPEL, TEXTO, 320)

	var ruta_sel: Array[String] = constel.camino_mas_corto(sel_id)
	var coste_txt := "Estrella inicial" if sel_id == "E0" else ("Coste: %s%s" % [
		("1 Mérito" if int(s_info.meritos) == 1 else "%d Méritos" % int(s_info.meritos)),
		(" + %d Comp." % int(s_info.componentes)) if int(s_info.componentes) > 0 else ""
	])
	_texto(coste_txt, 1224, 368, 15, ORO, MONO, 320)
	if not s_enc and ruta_sel.size() > 2:
		var n_pasos := ruta_sel.size() - 1
		_texto(("A 1 paso de tu red (ruta marcada en cian)." if n_pasos == 1 else "A %d pasos de tu red (ruta marcada en cian)." % n_pasos), 1224, 392, 13, CIELO, TEXTO, 320)
	elif s_enc:
		_texto("Activa permanentemente en tus expediciones.", 1224, 392, 13, VERDE, TEXTO, 320)

	# Botón Encender
	var r_buy := Rect2(1208, 424, 352, 52)
	draw_rect(r_buy, VERDE if s_enc else (ORO if bool(s_chk.ok) else Color("172432")))
	draw_rect(r_buy, PAPEL if bool(s_chk.ok) else BORDE, false, 2.0)
	_texto(str(s_chk.motivo), r_buy.position.x + 8, r_buy.position.y + 33, 19, NEGRO if (s_enc or bool(s_chk.ok)) else NUBE, TEXTO, 336, true)

	if not _aviso.is_empty():
		_texto(_aviso, 1208, 502, 15, ORO, TEXTO, 352)

	# Resumen de bonos activos acumulados
	UiEra.panel(self, Rect2(1208, 518, 352, 260), era_niv, UiEra.SECUNDARIA, 10.0)
	_texto("BONOS ESTELARES ACTIVOS", 1224, 544, 15, CIELO, MONO, 320)
	var eb: Dictionary = constel.bonos()
	var resumen := []
	if int(eb.dano_pct) > 0: resumen.append("+%d %% daño global" % int(eb.dano_pct))
	if int(eb.cadencia_pct) > 0: resumen.append("-%d %% tiempo de disparo" % int(eb.cadencia_pct))
	if int(eb.blindado_pct) > 0: resumen.append("+%d %% daño a Blindados/Líder" % int(eb.blindado_pct))
	if int(eb.muro_pct) > 0: resumen.append("+%d %% resistencia barricada" % int(eb.muro_pct))
	if int(eb.muro_armadura) > 0: resumen.append("-%d daño recibido en muro" % int(eb.muro_armadura))
	if int(eb.reparar_desc) > 0: resumen.append("Reparar -%d m / +%d PV" % [int(eb.reparar_desc), int(eb.reparar_extra)])
	if int(eb.monedas_ini) > 0: resumen.append("+%d monedas al empezar" % int(eb.monedas_ini))
	if int(eb.vida_pct) > 0: resumen.append("+%d %% vida máxima pelotón" % int(eb.vida_pct))
	if int(eb.puntos_ini) > 0: resumen.append("+%d punto de habilidad (H) inicial" % int(eb.puntos_ini))
	if int(eb.sinergia_clase_pct) > 0: resumen.append("+%d %% daño/vida por clase distinta" % int(eb.sinergia_clase_pct))
	if int(eb.cadencia_intacto_pct) > 0: resumen.append("+%d %% cadencia con muro intacto" % int(eb.cadencia_intacto_pct))
	if int(eb.monedas_cada_10) > 0: resumen.append("+%d monedas cada 10 bajas" % int(eb.monedas_cada_10))
	if int(eb.cura_al_reparar) > 0: resumen.append("Reparar cura +%d PV al pelotón" % int(eb.cura_al_reparar))
	if int(eb.furia_brecha_pct) > 0: resumen.append("+%d %% daño 6 s tras brecha" % int(eb.furia_brecha_pct))
	if resumen.is_empty():
		_texto("Enciende estrellas conectadas a", 1224, 576, 15, NUBE, TEXTO, 320)
		_texto("La Hoguera para activar bonos", 1224, 598, 15, NUBE, TEXTO, 320)
		_texto("permanentes en tus batallas.", 1224, 620, 15, NUBE, TEXTO, 320)
	else:
		for idx in mini(resumen.size(), 9):
			_texto("★ " + str(resumen[idx]), 1224, 574 + idx * 22, 14, PAPEL, TEXTO, 320)

	# Botón Reiniciar estrellas (gratis entre rondas)
	var r_res := Rect2(1208, 796, 352, 56)
	var hay_inv: bool = constel.encendidas.size() > 1
	draw_rect(r_res, Color("292338") if hay_inv else Color("141d28"))
	draw_rect(r_res, Color("d39bff") if hay_inv else BORDE, false, 1.5)
	_texto("Reiniciar estrellas (Gratis)", r_res.position.x + 8, r_res.position.y + 34, 18, PAPEL if hay_inv else NUBE, TEXTO, 336, true)

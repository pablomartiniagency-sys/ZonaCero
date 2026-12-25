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
var cam_centro := Vector2(0, -56)
var cam_zoom := 0.50
var _cam_centro_obj := Vector2(0, -56)
var _cam_zoom_obj := 0.50
var _apertura_t := 1.0
var _arrastrando := false
var _ultimo_raton := Vector2.ZERO
var _hover_id := ""
var _seleccion_id := "E0"
var _aviso := ""
var _tiempo := 0.0
var _fondo_estrellas: Array[Dictionary] = []
var _rafaga_estelar: Array[Dictionary] = []
var _ondas_estelar: Array[Dictionary] = []
var _chispas_viajeras: Array[Dictionary] = []
var _motas_retorno: Array[Dictionary] = []
var _fugaces: Array[Dictionary] = []
var _prox_fugaz := 2.4
var _rng := RandomNumberGenerator.new()
var _glow_tex: ImageTexture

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
	_rng.seed = 314159
	_glow_tex = _crear_glow_tex()
	hide()

func _crear_glow_tex() -> ImageTexture:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var half := float(n - 1) * 0.5
	for y in n:
		for x in n:
			var d := Vector2((float(x) - half) / half, (float(y) - half) / half).length()
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 2.4)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)

func _dibujar_luz_suave(centro: Vector2, radio: float, col: Color) -> void:
	if _glow_tex == null or col.a <= 0.002:
		return
	draw_texture_rect(_glow_tex, Rect2(centro.x - radio, centro.y - radio, radio * 2.0, radio * 2.0), false, col)

func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func abrir(p) -> void:
	partida = p
	abierto = true
	_aviso = ""
	_hover_id = ""
	_rafaga_estelar.clear()
	_ondas_estelar.clear()
	_chispas_viajeras.clear()
	_motas_retorno.clear()
	_seleccion_id = "N1" if partida != null and partida.constelacion.encendidas.size() == 1 else "E0"
	_cam_centro_obj = Vector2(0, -56)
	_cam_zoom_obj = 0.50
	cam_centro = Vector2(0, -56)
	cam_zoom = 0.43
	_apertura_t = 0.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	show()
	queue_redraw()

func ocultar() -> void:
	abierto = false
	_arrastrando = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	queue_redraw()

func centrar() -> void:
	_cam_centro_obj = Vector2(0, -56)
	_cam_zoom_obj = 0.50
	queue_redraw()

func _process(delta: float) -> void:
	if not abierto:
		return
	_tiempo += delta
	if _apertura_t < 1.0:
		_apertura_t = minf(1.0, _apertura_t + delta * 2.4)
	if not _arrastrando:
		var k := 1.0 - exp(-delta * 10.0)
		cam_centro = cam_centro.lerp(_cam_centro_obj, k)
		cam_zoom = lerpf(cam_zoom, _cam_zoom_obj, k)
	# Estrellas fugaces ocasionales
	_prox_fugaz -= delta
	if _prox_fugaz <= 0.0:
		_prox_fugaz = _rng.randf_range(5.0, 9.5)
		var sx := _rng.randf_range(LIENZO.position.x + 120.0, LIENZO.end.x - 220.0)
		var sy := _rng.randf_range(LIENZO.position.y + 30.0, LIENZO.position.y + 240.0)
		_fugaces.append({
			"pos": Vector2(sx, sy),
			"vel": Vector2(_rng.randf_range(260.0, 420.0), _rng.randf_range(95.0, 175.0)),
			"vida": 0.65,
			"max_vida": 0.65,
		})
	for i in range(_fugaces.size() - 1, -1, -1):
		var fg: Dictionary = _fugaces[i]
		fg.vida -= delta
		fg.pos += fg.vel * delta
		if fg.vida <= 0.0:
			_fugaces.remove_at(i)
	# Ondas expansivas de ignición
	for i in range(_ondas_estelar.size() - 1, -1, -1):
		var od: Dictionary = _ondas_estelar[i]
		od.t += delta
		if od.t >= od.dur:
			_ondas_estelar.remove_at(i)
	# Chispas radiales
	for i in range(_rafaga_estelar.size() - 1, -1, -1):
		var ch: Dictionary = _rafaga_estelar[i]
		ch.vida -= delta
		ch.vel *= exp(-delta * 2.8)
		ch.pos += ch.vel * delta
		if ch.vida <= 0.0:
			_rafaga_estelar.remove_at(i)
	# Destellos viajeros entre estrella origen y destino
	for i in range(_chispas_viajeras.size() - 1, -1, -1):
		var cv: Dictionary = _chispas_viajeras[i]
		cv.t += delta
		if cv.t >= cv.dur:
			_chispas_viajeras.remove_at(i)
	# Motas de retorno al reiniciar estrellas
	for i in range(_motas_retorno.size() - 1, -1, -1):
		var mr: Dictionary = _motas_retorno[i]
		mr.t += delta
		if mr.t >= mr.dur:
			_motas_retorno.remove_at(i)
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
			_cam_zoom_obj = clampf(_cam_zoom_obj * 1.15, 0.45, 1.45)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e.keycode == KEY_MINUS:
			_cam_zoom_obj = clampf(_cam_zoom_obj / 1.15, 0.45, 1.45)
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
			_cam_centro_obj = cam_centro
			_ultimo_raton = mp
			Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		else:
			_hover_id = _buscar_estrella(mp)
			var sobre_ui := Rect2(1386, 16, 194, 44).has_point(mp) or Rect2(36, 822, 216, 38).has_point(mp) or Rect2(1208, 424, 352, 52).has_point(mp) or Rect2(1208, 796, 352, 56).has_point(mp)
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if (not _hover_id.is_empty() or sobre_ui) else Input.CURSOR_ARROW)
		queue_redraw()
		return
	if e is InputEventMouseButton:
		var pos: Vector2 = get_local_mouse_position()
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed and LIENZO.has_point(pos):
			var antes_m := cam_centro + (pos - LIENZO.get_center()) / cam_zoom
			_cam_zoom_obj = clampf(_cam_zoom_obj * 1.15, 0.45, 1.45)
			_cam_centro_obj = antes_m - (pos - LIENZO.get_center()) / _cam_zoom_obj
			_cam_centro_obj.x = clampf(_cam_centro_obj.x, -700.0, 700.0)
			_cam_centro_obj.y = clampf(_cam_centro_obj.y, -720.0, 560.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed and LIENZO.has_point(pos):
			var antes_m2 := cam_centro + (pos - LIENZO.get_center()) / cam_zoom
			_cam_zoom_obj = clampf(_cam_zoom_obj / 1.15, 0.45, 1.45)
			_cam_centro_obj = antes_m2 - (pos - LIENZO.get_center()) / _cam_zoom_obj
			_cam_centro_obj.x = clampf(_cam_centro_obj.x, -700.0, 700.0)
			_cam_centro_obj.y = clampf(_cam_centro_obj.y, -720.0, 560.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if e.button_index == MOUSE_BUTTON_LEFT:
			if not e.pressed:
				_arrastrando = false
				Input.set_default_cursor_shape(Input.CURSOR_ARROW)
				return
			# Botón Cerrar cabecera
			if Rect2(1386, 16, 194, 44).has_point(pos):
				cerrar.emit()
				get_viewport().set_input_as_handled()
				return
			# Controles de zoom en esquina inferior izquierda del lienzo
			if Rect2(36, 822, 42, 38).has_point(pos):
				_cam_zoom_obj = clampf(_cam_zoom_obj * 1.15, 0.45, 1.45)
				queue_redraw()
				get_viewport().set_input_as_handled()
				return
			if Rect2(84, 822, 42, 38).has_point(pos):
				_cam_zoom_obj = clampf(_cam_zoom_obj / 1.15, 0.45, 1.45)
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
				var enc_antes: Array = partida.constelacion.encendidas.duplicate()
				var res: Dictionary = partida.reiniciar_estrellas_campana()
				if int(res.devueltas) > 0:
					for eid_v in enc_antes:
						var eid := str(eid_v)
						if eid != "E0" and ConstCamp.ESTRELLAS.has(eid):
							_motas_retorno.append({
								"ini": ConstCamp.ESTRELLAS[eid].pos,
								"fin": ConstCamp.ESTRELLAS["E0"].pos,
								"t": -_rng.randf_range(0.0, 0.18),
								"dur": 0.72,
								"col": ConstCamp.COLORES_RAMA[str(ConstCamp.ESTRELLAS[eid].rama)],
							})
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

func _disparar_ignicion(id: String) -> void:
	if not ConstCamp.ESTRELLAS.has(id):
		return
	var info: Dictionary = ConstCamp.ESTRELLAS[id]
	var col_r: Color = ConstCamp.COLORES_RAMA[str(info.rama)]
	var p_m: Vector2 = info.pos
	_ondas_estelar.append({"pos": p_m, "t": 0.0, "dur": 0.85, "col": col_r, "max_r": 120.0 if bool(info.get("mayor", false)) else 92.0})
	_ondas_estelar.append({"pos": p_m, "t": -0.10, "dur": 0.65, "col": ORO, "max_r": 68.0})
	for i in 28:
		var ang := float(i) / 28.0 * TAU + _rng.randf_range(-0.1, 0.1)
		var spd := _rng.randf_range(75.0, 210.0)
		var cc := ORO if i % 3 == 0 else (PAPEL if i % 3 == 1 else col_r)
		_rafaga_estelar.append({
			"pos": p_m,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"vida": _rng.randf_range(0.55, 1.05),
			"max_vida": 1.05,
			"tam": _rng.randf_range(2.6, 5.2),
			"col": cc,
		})
	# Destello viajero desde cada vecina encendida hacia esta estrella
	for par in ConstCamp.ARISTAS:
		var a_id := str(par[0])
		var b_id := str(par[1])
		var orig := ""
		if a_id == id and partida.constelacion.esta_encendida(b_id):
			orig = b_id
		elif b_id == id and partida.constelacion.esta_encendida(a_id):
			orig = a_id
		if not orig.is_empty():
			_chispas_viajeras.append({
				"ini": ConstCamp.ESTRELLAS[orig].pos,
				"fin": p_m,
				"t": 0.0,
				"dur": 0.42,
				"col": col_r,
			})

func _intentar_encender(id: String) -> void:
	if id.is_empty() or partida == null:
		return
	var r: Dictionary = partida.encender_estrella_campana(id)
	if bool(r.ok):
		_aviso = "★ ¡Estrella encendida: %s!" % str(ConstCamp.ESTRELLAS[id].nombre)
		_disparar_ignicion(id)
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
		_dibujar_luz_suave(centro, radio * 2.8, Color(col.r, col.g, col.b, 0.34 * brillo))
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

	# Estrellas fugaces sutiles
	for fg in _fugaces:
		var u_f := clampf(float(fg.vida) / float(fg.max_vida), 0.0, 1.0)
		var env_f := sin(u_f * PI)
		var p_f: Vector2 = fg.pos
		var dir_f: Vector2 = fg.vel.normalized()
		if LIENZO.has_point(p_f):
			draw_line(p_f, p_f - dir_f * 92.0, Color(1.0, 0.94, 0.78, env_f * 0.72), 2.2)
			_dibujar_luz_suave(p_f, 10.0, Color(1.0, 0.96, 0.84, env_f * 0.75))
			draw_circle(p_f, 2.2, Color(1.0, 0.99, 0.92, env_f * 0.96))

	# Anillos muy sutiles de astrolabio girando despacio (dejan protagonismo al arte Nano Banana)
	var p_e0 := _a_pantalla(ConstCamp.ESTRELLAS["E0"].pos)
	for ri_a in 2:
		var rad_a := (240.0 if ri_a == 0 else 445.0) * cam_zoom
		var ang_a := _tiempo * (0.04 if ri_a == 0 else -0.025)
		draw_arc(p_e0, rad_a, 0.0, TAU, 72, Color(ORO.r, ORO.g, ORO.b, 0.09 if ri_a == 0 else 0.06), 1.2)
		for ti in (12 if ri_a == 0 else 24):
			var ta := ang_a + float(ti) * TAU / float(12 if ri_a == 0 else 24)
			var largo := 7.0 if ti % 3 == 0 else 4.0
			draw_line(p_e0 + Vector2(cos(ta), sin(ta)) * (rad_a - largo), p_e0 + Vector2(cos(ta), sin(ta)) * (rad_a + largo), Color(ORO.r, ORO.g, ORO.b, 0.14 if ti % 3 == 0 else 0.07), 1.2)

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
			_dibujar_luz_suave(pt_p, 11.0, Color(1.0, 0.94, 0.68, 0.60))
			draw_circle(pt_p, 2.0, Color(1.0, 0.99, 0.88, 0.95))
		elif en_prev:
			draw_line(pa, pb, Color("72dcffaa"), 3.5)
			# Puntos luminosos fluyendo hacia la estrella destino
			for di_p in 2:
				var u_pv := fmod(_tiempo * 0.85 + float(di_p) * 0.5, 1.0)
				var pt_pv := pa.lerp(pb, u_pv)
				_dibujar_luz_suave(pt_pv, 8.5, Color(0.45, 0.88, 1.0, 0.72))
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
			_dibujar_luz_suave(p, rad * 2.9, Color(ORO.r, ORO.g, ORO.b, 0.34 + 0.12 * pulso))
			UiEra.icono_estrella(self, r_sp, tipo_st, Color.WHITE if es_sup or id == "E0" else Color("fff0b8"))
		elif bool(chk.ok):
			_dibujar_luz_suave(p, rad * 2.4, Color(col_r.r, col_r.g, col_r.b, 0.30 + 0.12 * pulso))
			draw_arc(p, rad + 4.5 + pulso * 2.5, 0.0, TAU, 24, col_r, 2.0)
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
		if cam_zoom >= 0.62 or es_mayor or id == _seleccion_id or id == _hover_id:
			var nom_st := str(info.nombre)
			var fsz_st := 12 if not es_mayor else 13
			var tw_st := minf(148.0, TEXTO.get_string_size(nom_st, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz_st).x + 12.0)
			draw_rect(Rect2(p.x - tw_st * 0.5, p.y + rad + 5.0, tw_st, 18.0), Color(0.02, 0.05, 0.10, 0.64))
			_texto(nom_st, p.x - 74, p.y + rad + 18, fsz_st, PAPEL if (enc or id == _seleccion_id) else NUBE, TEXTO, 148, true)

	# Efectos vivos de ignición estelar (ondas, chispas radiales, viajeros y retorno)
	for od in _ondas_estelar:
		if float(od.t) < 0.0: continue
		var uo := clampf(float(od.t) / float(od.dur), 0.0, 1.0)
		var eo := 1.0 - pow(1.0 - uo, 3.0)
		var po := _a_pantalla(od.pos)
		var ro := lerpf(14.0, float(od.max_r), eo) * clampf(cam_zoom * 1.4, 0.75, 1.4)
		var ao := (1.0 - uo) * 0.85
		draw_arc(po, ro, 0.0, TAU, 44, Color(od.col.r, od.col.g, od.col.b, ao), 3.4 * (1.0 - uo * 0.5))
		draw_arc(po, ro * 0.72, 0.0, TAU, 36, Color(PAPEL, ao * 0.55), 1.6)
	for ch in _rafaga_estelar:
		var ac := clampf(float(ch.vida) / float(ch.max_vida), 0.0, 1.0)
		var pc := _a_pantalla(ch.pos)
		if LIENZO.has_point(pc):
			_dibujar_luz_suave(pc, float(ch.tam) * 2.2, Color(ch.col.r, ch.col.g, ch.col.b, ac * 0.72))
	for cv in _chispas_viajeras:
		var uv := clampf(float(cv.t) / float(cv.dur), 0.0, 1.0)
		var pv := _a_pantalla(cv.ini.lerp(cv.fin, uv))
		_dibujar_luz_suave(pv, 16.0, Color(cv.col.r, cv.col.g, cv.col.b, 0.62 * (1.0 - uv * 0.4)))
		draw_circle(pv, 3.0, Color(PAPEL, 0.96))
	for mr in _motas_retorno:
		if float(mr.t) < 0.0: continue
		var um := clampf(float(mr.t) / float(mr.dur), 0.0, 1.0)
		var em := um * um * (3.0 - 2.0 * um)
		var pm := _a_pantalla(mr.ini.lerp(mr.fin, em)) + Vector2(0, -sin(um * PI) * 28.0)
		_dibujar_luz_suave(pm, 11.0, Color(mr.col.r, mr.col.g, mr.col.b, (1.0 - um * 0.5) * 0.80))
		draw_circle(pm, 2.2, Color(PAPEL, 0.92 * (1.0 - um * 0.3)))

	draw_rect(LIENZO, Color(0.85, 0.68, 0.32, 0.72), false, 2.0)

	# Fade-in sutil al abrir la Constelación
	if _apertura_t < 1.0:
		draw_rect(Rect2(0, 0, 1600, 900), Color(0.02, 0.04, 0.08, (1.0 - _apertura_t) * 0.42))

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

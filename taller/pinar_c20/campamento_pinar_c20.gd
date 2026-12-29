extends SceneTree
## Maqueta visual y funcional independiente · Campamento de El Pinar (C20).
## Ubicación exclusiva: taller/pinar_c20/ (solo lectura de recursos existentes).
## No modifica producción, scripts del prototipo C20, laboratorio, roadmap ni guardados.
##
## Ejecutar interactivo:
##   .\motor\Godot_v4.8-stable_win64.exe --path juego --script ..\taller\pinar_c20\campamento_pinar_c20.gd
## Capturar las 6 pantallas a 1280x720 y 800x450:
##   .\motor\Godot_v4.8-stable_win64_console.exe --path juego --script ..\taller\pinar_c20\campamento_pinar_c20.gd -- --capturar
## Atajos: 1-6 pantallas · Izq/Der navegar · Clic en opciones (solo vista previa, sin compra) · Esc salir

const OUT_DIR := "../taller/pinar_c20/capturas"

const PANTALLAS := [
	"01_victoria_aserradero",
	"02_derrota_fortificacion",
	"03_resumen_bajas",
	"04_recompensas_veterania",
	"05_campamento_asentamiento",
	"06_eleccion_inicial",
]

var _capturar := false
var _lienzo: PinarCanvas

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--capturar":
			_capturar = true
	_iniciar.call_deferred()

func _iniciar() -> void:
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1280, 720)
	root.title = "Zona Cero · Campamento de El Pinar (Propuesta C20)"
	_lienzo = PinarCanvas.new()
	_lienzo.modo_captura = _capturar
	root.add_child(_lienzo)
	if _capturar:
		await _ejecutar_capturas()

func _snap(nombre: String, res: Vector2i) -> void:
	root.size = res
	_lienzo.queue_redraw()
	await process_frame
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var ruta := ProjectSettings.globalize_path(OUT_DIR.path_join(nombre + ".png"))
	var err := img.save_png(ruta)
	if err != OK:
		push_error("No se pudo guardar captura: " + ruta)
	else:
		print("CAPTURA PINAR C20 OK: ", nombre, " ", img.get_width(), "x", img.get_height())

func _ejecutar_capturas() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for i in PANTALLAS.size():
		_lienzo.pantalla = i
		var base: String = PANTALLAS[i]
		await _snap(base + "_1280x720", Vector2i(1280, 720))
		await _snap(base + "_800x450", Vector2i(800, 450))
	print("PINAR C20 · 12 capturas completadas en ", OUT_DIR)
	quit(0)


class PinarCanvas extends Node2D:
	# Paleta oficial coherente con pruebas/c20_pinar_hud.gd
	const TINTA := Color("0d1921")
	const SOMBRA := Color("070e14")
	const FONDO := Color("1a303a")
	const FONDO_2 := Color("13252d")
	const LINEA := Color("3c5661")
	const PAPEL := Color("fff3dc")
	const NIEBLA := Color("bed0d6")
	const PINO := Color("83e7b6")
	const ORO := Color("ffbf54")
	const FUEGO := Color("ff8466")
	const AZUL := Color("80d9ff")

	# Fuentes oficiales del proyecto (solo lectura)
	const TITULO := preload("res://fuentes/jersey-10-400.ttf")
	const TEXTO := preload("res://fuentes/barlow-700.ttf")
	const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

	# Recursos gráficos pixel art existentes (solo lectura)
	const TEX_REFUGIO := preload("res://arte/campamento/era0_refugio.png")
	const TEX_VALLE := preload("res://arte/biblioteca/fondos/valle.png")
	const TEX_ASERRADERO := preload("res://arte/biblioteca/estructuras/aserradero.png")
	const TEX_TORRE_CAIDA := preload("res://arte/biblioteca/estructuras/torre.png")
	const TEX_PUNTAL_OK := preload("res://arte/biblioteca/barricadas/puntal_entero.png")
	const TEX_PUNTAL_ROTO := preload("res://arte/biblioteca/barricadas/puntal_roto.png")
	const TEX_MURO_ROTO := preload("res://arte/biblioteca/barricadas/muro_roto.png")
	const TEX_TRONCOS := preload("res://arte/biblioteca/pinar/troncos.png")
	const TEX_TOCON := preload("res://arte/biblioteca/pinar/tocon.png")
	const TEX_PELIGRO := preload("res://arte/biblioteca/pinar/peligro.png")
	const TEX_FAROL := preload("res://arte/biblioteca/pinar/farol.png")
	const TEX_CAJA := preload("res://arte/biblioteca/pinar/caja.png")
	const TEX_ALAMBRADA := preload("res://arte/biblioteca/pinar/alambrada.png")
	const TEX_BANDERA := preload("res://arte/biblioteca/suministros/bandera.png")
	const TEX_MONEDA := preload("res://arte/biblioteca/suministros/moneda.png")
	const TEX_REPARAR := preload("res://arte/biblioteca/suministros/reparar.png")
	const TEX_SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")
	const TEX_ESQUIRLAS := preload("res://arte/biblioteca/habilidades/esquirlas.png")
	const TEX_PERS1 := preload("res://arte/campamento/personajes_camp_1.png")
	const TEX_ROSTROS := preload("res://arte/brigada/rostros.png")
	const TEX_GALONES := preload("res://arte/iconos/galones.png")
	const TEX_CREC := preload("res://arte/iconos/crecimiento_f6.png")
	const TEX_HUD := preload("res://arte/iconos/hud_ui_f6.png")
	const TEX_VFX := preload("res://arte/vfx/vfx_combate.png")

	var _torretas: ImageTexture
	var _halo: GradientTexture2D
	var _botones: Array[Dictionary] = []
	var _opciones_p6: Array[Rect2] = []
	var pantalla := 0
	var opcion_sel := 0
	var modo_captura := false
	var _tiempo := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_torretas = _cargar_externo("../pruebas/arte/f03_torretas.png")
		_halo = GradientTexture2D.new()
		_halo.width = 96
		_halo.height = 96
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.30, 0.65, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.0)])
		_halo.gradient = g
		queue_redraw()

	func _cargar_externo(ruta_rel: String) -> ImageTexture:
		var abs_ruta := ProjectSettings.globalize_path(ruta_rel)
		var img := Image.load_from_file(abs_ruta)
		if img == null or img.is_empty():
			push_warning("No se pudo cargar sprite externo: " + abs_ruta)
			return null
		return ImageTexture.create_from_image(img)

	func _process(delta: float) -> void:
		_tiempo += delta
		if not modo_captura:
			queue_redraw()

	func _input(e: InputEvent) -> void:
		if modo_captura:
			return
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_1: pantalla = 0
				KEY_2: pantalla = 1
				KEY_3: pantalla = 2
				KEY_4: pantalla = 3
				KEY_5: pantalla = 4
				KEY_6: pantalla = 5
				KEY_LEFT: pantalla = (pantalla + 5) % 6
				KEY_RIGHT: pantalla = (pantalla + 1) % 6
				KEY_R:
					if pantalla == 5: opcion_sel = 0
				KEY_T:
					if pantalla == 5: opcion_sel = 1
				KEY_SPACE:
					if pantalla == 5: opcion_sel = 2
				KEY_ESCAPE: get_tree().quit(0)
			queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var lp: Vector2 = e.position
			for b in _botones:
				var r: Rect2 = b.rect
				if r.has_point(lp):
					pantalla = int(b.idx)
					queue_redraw()
					return
			if pantalla == 5:
				for oi in _opciones_p6.size():
					if _opciones_p6[oi].has_point(lp):
						opcion_sel = oi
						queue_redraw()
						return

	# --- Utilidades de dibujo ---
	func _txt(x: float, y: float, s: String, tam: int, col: Color, fuente: Font = TEXTO, ancho: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
		draw_string(fuente, Vector2(x, y), s, align, ancho, tam, col)

	func _panel(r: Rect2, relleno: Color, borde: Color, grosor: float = 2.0, barra_sup: Color = Color(0, 0, 0, 0)) -> void:
		draw_rect(Rect2(r.position + Vector2(0, 4), r.size), Color(SOMBRA, 0.55))
		draw_rect(r, relleno)
		if barra_sup.a > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x, 5.0)), barra_sup)
		draw_rect(r, borde, false, grosor)

	func _boton(r: Rect2, texto: String, col_fondo: Color, col_txt: Color, tam: int = 18, borde: Color = Color(0, 0, 0, 0)) -> void:
		draw_rect(Rect2(r.position + Vector2(0, 3), r.size), SOMBRA)
		draw_rect(r, col_fondo)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 2.0)), Color(PAPEL, 0.30))
		if borde.a > 0.0:
			draw_rect(r, borde, false, 2.0)
		_txt(r.position.x, r.position.y + r.size.y * 0.5 + tam * 0.34, texto, tam, col_txt, TEXTO, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)

	func _halo_luz(centro: Vector2, radio: float, col: Color) -> void:
		draw_texture_rect(_halo, Rect2(centro - Vector2.ONE * radio, Vector2.ONE * radio * 2.0), false, col)

	func _sombra_elipse(pie: Vector2, rx: float, ry: float, alfa: float = 0.48) -> void:
		draw_set_transform(pie, 0.0, Vector2(1.0, ry / maxf(1.0, rx)))
		draw_circle(Vector2.ZERO, rx, Color(SOMBRA, alfa))
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _sprite_pie(tex: Texture2D, pie: Vector2, ancho: float, tint: Color = Color.WHITE, flip_h: bool = false) -> Rect2:
		var alto := ancho * (tex.get_height() / maxf(1.0, tex.get_width()))
		var r := Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto)
		var src := Rect2(0, 0, tex.get_width(), tex.get_height())
		if flip_h:
			draw_set_transform(Vector2(pie.x * 2.0, 0.0), 0.0, Vector2(-1.0, 1.0))
			draw_texture_rect_region(tex, r, src, tint)
			draw_set_transform_matrix(Transform2D.IDENTITY)
		else:
			draw_texture_rect_region(tex, r, src, tint)
		return r

	func _celda(tex: Texture2D, cols: int, rows: int, col: int, row: int, dest: Rect2, tint: Color = Color.WHITE) -> void:
		var cw := tex.get_width() / float(cols)
		var ch := tex.get_height() / float(rows)
		draw_texture_rect_region(tex, dest, Rect2(col * cw, row * ch, cw, ch), tint)

	func _torreta(nivel_idx: int, dest: Rect2, tint: Color = Color.WHITE) -> void:
		if _torretas == null:
			return
		var col := nivel_idx % 2
		var row := nivel_idx / 2
		_celda(_torretas, 2, 2, col, row, dest, tint)

	func _etiqueta_escena(centro_x: float, y: float, texto: String, acento: Color) -> void:
		var ancho := maxf(130.0, TEXTO.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 28.0)
		var r := Rect2(centro_x - ancho * 0.5, y, ancho, 30.0)
		draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(SOMBRA, 0.65))
		draw_rect(r, Color(TINTA, 0.94))
		draw_rect(Rect2(r.position, Vector2(4.0, r.size.y)), acento)
		draw_rect(r, acento.darkened(0.15), false, 1.5)
		_txt(r.position.x + 12.0, r.position.y + 20.0, texto, 15, PAPEL, TEXTO, r.size.x - 16.0, HORIZONTAL_ALIGNMENT_CENTER)

	func _rect_discontinuo(r: Rect2, col: Color, grosor: float = 2.5, paso: float = 12.0) -> void:
		var x := r.position.x
		while x < r.end.x:
			var x2 := minf(x + paso, r.end.x)
			draw_line(Vector2(x, r.position.y), Vector2(x2, r.position.y), col, grosor)
			draw_line(Vector2(x, r.end.y), Vector2(x2, r.end.y), col, grosor)
			x += paso * 1.65
		var y := r.position.y
		while y < r.end.y:
			var y2 := minf(y + paso, r.end.y)
			draw_line(Vector2(r.position.x, y), Vector2(r.position.x, y2), col, grosor)
			draw_line(Vector2(r.end.x, y), Vector2(r.end.x, y2), col, grosor)
			y += paso * 1.65

	func _fondo_cover(tex: Texture2D, tint: Color = Color.WHITE) -> void:
		draw_texture_rect(tex, Rect2(0, 0, 1280, 720), false, tint)

	func _dibujar_base_torreta(centro: Vector2, radio: float, tint_madera: Color) -> void:
		draw_circle(centro + Vector2(0, 8), radio + 7.0, SOMBRA)
		draw_circle(centro, radio + 4.0, Color("946c45").lerp(tint_madera, 0.3))
		draw_circle(centro, radio - 2.0, Color("342e29"))
		draw_circle(centro, radio - 10.0, Color("594132").lerp(tint_madera, 0.25))
		for i in 12:
			var p := centro + Vector2.from_angle(i * TAU / 12.0) * (radio - 6.0)
			draw_circle(p, 2.5, TINTA)
			draw_circle(p - Vector2.ONE, 1.2, Color("d4a467"))

	func _dibujar_aserradero_recuperado(pie: Vector2, ancho: float, brillo_extra: float = 0.0) -> void:
		_sombra_elipse(pie + Vector2(0, -4), ancho * 0.48, 28.0, 0.55)
		var r := _sprite_pie(TEX_ASERRADERO, pie, ancho, Color(1.02 + brillo_extra, 1.0, 0.96))
		# Persiana sellada sobre el portón oscuro (en 747x402 el portón está aprox x=96..270, y=248..388)
		var sx := r.size.x / 747.0
		var sy := r.size.y / 402.0
		var porton := Rect2(r.position.x + 98.0 * sx, r.position.y + 250.0 * sy, 174.0 * sx, 138.0 * sy)
		draw_rect(porton, Color("1f3339"))
		var lamas := 8
		var lh := porton.size.y / float(lamas)
		for i in lamas:
			var lr := Rect2(porton.position.x + 2.0, porton.position.y + i * lh + 1.0, porton.size.x - 4.0, lh - 2.0)
			draw_rect(lr, Color("36515a") if i % 2 == 0 else Color("2c444d"))
			draw_rect(Rect2(lr.position, Vector2(lr.size.x, 2.0)), Color("5c7e88"))
		# Cerrojos verdes de aseguramiento
		for cy in [0.35, 0.68]:
			var by: float = porton.position.y + porton.size.y * float(cy)
			draw_rect(Rect2(porton.position.x + 8.0, by - 5.0, porton.size.x - 16.0, 10.0), TINTA)
			draw_rect(Rect2(porton.position.x + 12.0, by - 3.0, porton.size.x - 24.0, 6.0), PINO)
		# Baliza verde sustituyendo la luz roja de alarma (aprox x=175, y=224)
		var baliza := Vector2(r.position.x + 178.0 * sx, r.position.y + 224.0 * sy)
		_halo_luz(baliza, 62.0 * sx + 22.0, Color(PINO, 0.52))
		draw_circle(baliza, 8.0 * sx + 2.0, TINTA)
		draw_circle(baliza, 5.5 * sx + 1.5, PINO)
		draw_circle(baliza - Vector2(1.5, 1.5), 2.2 * sx + 0.8, Color("eafff4"))
		# Ventanas con luz cálida de actividad interior
		var vent1 := Vector2(r.position.x + 485.0 * sx, r.position.y + 188.0 * sy)
		var vent2 := Vector2(r.position.x + 515.0 * sx, r.position.y + 292.0 * sy)
		_halo_luz(vent1, 78.0 * sx, Color(ORO, 0.25))
		_halo_luz(vent2, 66.0 * sx, Color(ORO, 0.22))

	func _dibujar_cabecera(subtitulo: String, titulo: String, acento: Color, derecha: String = "") -> void:
		draw_rect(Rect2(0, 0, 1280, 64), Color(TINTA, 0.96))
		draw_rect(Rect2(0, 60, 1280, 4), LINEA)
		draw_rect(Rect2(0, 0, 8, 64), acento)
		_txt(24, 24, subtitulo, 14, acento, MONO)
		_txt(24, 52, titulo, 30, PAPEL, TITULO)
		if not derecha.is_empty():
			_txt(760, 40, derecha, 15, NIEBLA, MONO, 496.0, HORIZONTAL_ALIGNMENT_RIGHT)

	func _dibujar_pie_navegacion() -> void:
		_botones.clear()
		if modo_captura:
			return
		var barra_y := 690.0
		draw_rect(Rect2(0, barra_y, 1280, 30), Color(SOMBRA, 0.92))
		var etiquetas := ["1 Victoria", "2 Derrota", "3 Bajas", "4 Recompensas", "5 Campamento", "6 Elección"]
		var bw := 162.0
		for i in etiquetas.size():
			var br := Rect2(16.0 + i * (bw + 8.0), barra_y + 3.0, bw, 24.0)
			var act := i == pantalla
			draw_rect(br, FONDO if act else Color("10202a"))
			draw_rect(br, ORO if act else LINEA, false, 1.5)
			_txt(br.position.x, br.position.y + 17.0, etiquetas[i], 14, ORO if act else NIEBLA, MONO, br.size.x, HORIZONTAL_ALIGNMENT_CENTER)
			_botones.append({"rect": br, "idx": i})
		_txt(1045, barra_y + 20.0, "Vista previa · Esc salir", 14, NIEBLA, MONO, 220.0, HORIZONTAL_ALIGNMENT_RIGHT)

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), SOMBRA)
		match pantalla:
			0: _p1_victoria()
			1: _p2_derrota()
			2: _p3_bajas()
			3: _p4_recompensas()
			4: _p5_campamento()
			5: _p6_eleccion()
		_dibujar_pie_navegacion()

	# =========================================================================
	# PANTALLA 1: VICTORIA CON EL ASERRADERO RECUPERADO
	# =========================================================================
	func _p1_victoria() -> void:
		_fondo_cover(TEX_VALLE, Color(1.06, 0.96, 0.88))
		# Baño cálido de amanecer sobre el bosque de pinos
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.95, 0.62, 0.30, 0.14))
		# Claro de tierra y tablas en primer plano
		draw_rect(Rect2(0, 470, 1280, 250), Color("2b2c25"))
		draw_rect(Rect2(0, 470, 1280, 6), Color("586441"))
		for i in 12:
			var px: float = 28.0 + float(i) * 68.0
			draw_rect(Rect2(px, 502 + (i % 3) * 28, 48, 8), Color("46372c"))
		# Camino de tablones hacia el portón
		draw_rect(Rect2(130, 505, 190, 145), Color("4b392e"))
		for j in 7:
			var ty := 508.0 + j * 21.0
			draw_rect(Rect2(132, ty, 186, 18), Color("614736") if j % 2 == 0 else Color("563f30"))
			draw_line(Vector2(132, ty), Vector2(318, ty), Color("8c6848"), 1.5)

		# Escena del aserradero recuperado (izquierda) con depth layering limpio
		_dibujar_aserradero_recuperado(Vector2(368, 526), 638.0)
		_sprite_pie(TEX_BANDERA, Vector2(548, 250), 58.0)
		_sprite_pie(TEX_TRONCOS, Vector2(108, 594), 132.0)
		_sprite_pie(TEX_FAROL, Vector2(616, 558), 76.0)
		_halo_luz(Vector2(634, 512), 76.0, Color(ORO, 0.42))
		_sprite_pie(TEX_CAJA, Vector2(176, 622), 70.0)
		# Torreta III sobre base improvisada y Voluntario sentado en un tocón
		_dibujar_base_torreta(Vector2(398, 598), 46.0, Color("684830"))
		_torreta(2, Rect2(342, 554, 116, 86))
		_sprite_pie(TEX_TOCON, Vector2(262, 646), 72.0)
		_sombra_elipse(Vector2(262, 648), 38.0, 10.0)
		_celda(TEX_PERS1, 4, 2, 0, 0, Rect2(204, 502, 122, 134))
		# Empalizada intacta en primer plano derecho
		_sprite_pie(TEX_PUNTAL_OK, Vector2(525, 628), 146.0)
		_sprite_pie(TEX_PUNTAL_OK, Vector2(656, 628), 146.0)

		_etiqueta_escena(316, 144, "ASERRADERO SELLADO  ·  ZONA 01", PINO)

		# Viñeta oscura a la derecha para el panel de resultado
		draw_rect(Rect2(704, 0, 576, 720), Color(SOMBRA, 0.56))
		_dibujar_cabecera("ZONA 01  ·  EL PINAR  ·  RESULTADO", "VICTORIA EN EL PINAR", PINO, "MIXTO · SEMILLA 19026")

		# Panel derecho principal
		var p := Rect2(736, 94, 508, 568)
		_panel(p, Color(TINTA, 0.96), PINO.darkened(0.15), 2.5, PINO)
		_txt(p.position.x + 28, p.position.y + 42, "EXPEDICIÓN COMPLETADA", 15, PINO, MONO)
		_txt(p.position.x + 28, p.position.y + 94, "Aserradero recuperado", 48, PAPEL, TITULO)
		_txt(p.position.x + 28, p.position.y + 128, "El Velocista ha caído y el portón queda", 18, NIEBLA)
		_txt(p.position.x + 28, p.position.y + 152, "sellado para el Refugio.", 18, NIEBLA)

		# Cuadrícula 2x2 de métricas
		var metricas := [
			["TIEMPO", "01:10", "4 oleadas + líder", PAPEL],
			["BAJAS TOTALES", "181 / 181", "92 pelotón · 89 apoyo", PINO],
			["PELOTÓN EN PIE", "4 / 4", "Voluntarios vivos", PINO],
			["BRECHAS", "1", "Fortificación sostenida", ORO],
		]
		var cw := 218.0
		var ch := 100.0
		for i in 4:
			var col_i: int = i % 2
			var row_i: int = i / 2
			var cr := Rect2(p.position.x + 28 + col_i * (cw + 16), p.position.y + 174 + row_i * (ch + 14), cw, ch)
			draw_rect(cr, FONDO)
			draw_rect(Rect2(cr.position, Vector2(4, cr.size.y)), metricas[i][3] as Color)
			_txt(cr.position.x + 14, cr.position.y + 26, str(metricas[i][0]), 14, NIEBLA, MONO)
			_txt(cr.position.x + 14, cr.position.y + 66, str(metricas[i][1]), 36, metricas[i][3] as Color, TITULO)
			_txt(cr.position.x + 14, cr.position.y + 89, str(metricas[i][2]), 15, NIEBLA)

		# Botín resumido
		var br := Rect2(p.position.x + 28, p.position.y + 408, 452, 72)
		draw_rect(br, FONDO_2)
		draw_rect(br, LINEA, false, 1.5)
		draw_texture_rect(TEX_MONEDA, Rect2(br.position.x + 12, br.position.y + 18, 34, 34), false)
		_txt(br.position.x + 54, br.position.y + 43, "60 oro", 20, ORO)
		draw_texture_rect(TEX_REPARAR, Rect2(br.position.x + 144, br.position.y + 18, 34, 34), false)
		_txt(br.position.x + 186, br.position.y + 43, "+1 Herram.", 20, AZUL)
		_celda(TEX_GALONES, 4, 2, 0, 0, Rect2(br.position.x + 306, br.position.y + 18, 34, 34))
		_txt(br.position.x + 348, br.position.y + 43, "+2 Méritos", 20, PINO)

		_boton(Rect2(p.position.x + 28, p.position.y + 498, 218, 50), "Resumen de bajas [3]", FONDO, PAPEL, 18, LINEA)
		_boton(Rect2(p.position.x + 262, p.position.y + 498, 218, 50), "Ir al Campamento [5]", ORO, TINTA, 18)

	# =========================================================================
	# PANTALLA 2: DERROTA CON LA FORTIFICACIÓN DAÑADA
	# =========================================================================
	func _p2_derrota() -> void:
		_fondo_cover(TEX_VALLE, Color(0.56, 0.58, 0.72))
		# Tinte frío de tormenta y humo en el claro
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.32, 0.10, 0.10, 0.20))
		draw_rect(Rect2(0, 470, 1280, 250), Color("1e2024"))
		draw_rect(Rect2(0, 470, 1280, 6), Color("3c3430"))
		for i in 10:
			draw_rect(Rect2(20 + i * 76, 514 + (i % 3) * 24, 52, 7), Color("2b2321"))

		# Aserradero al fondo todavía abierto y con luz roja de alarma alineada
		_sprite_pie(TEX_ASERRADERO, Vector2(262, 490), 392.0, Color(0.76, 0.72, 0.78))
		_halo_luz(Vector2(159, 396), 62.0, Color("ff4433", 0.62))

		# Atalaya derrumbada + alambrada + Torreta I sobrecalentada detrás del muro roto
		_sombra_elipse(Vector2(506, 540), 150.0, 24.0, 0.58)
		_sprite_pie(TEX_TORRE_CAIDA, Vector2(512, 546), 368.0, Color(0.92, 0.84, 0.82))
		_sprite_pie(TEX_ALAMBRADA, Vector2(138, 566), 116.0, Color(0.85, 0.80, 0.80))
		_dibujar_base_torreta(Vector2(304, 562), 42.0, Color("4a2e28"))
		_torreta(0, Rect2(252, 522, 108, 78), Color(1.06, 0.80, 0.74))
		_halo_luz(Vector2(306, 558), 58.0, Color(FUEGO, 0.40))
		# Brechas en la empalizada en primer plano
		_sprite_pie(TEX_PUNTAL_ROTO, Vector2(198, 636), 210.0)
		_sprite_pie(TEX_MURO_ROTO, Vector2(404, 638), 212.0)
		_sprite_pie(TEX_PUNTAL_ROTO, Vector2(602, 638), 208.0)
		_sprite_pie(TEX_PELIGRO, Vector2(66, 636), 94.0)
		_sprite_pie(TEX_SACOS, Vector2(294, 648), 88.0, Color(0.78, 0.72, 0.70))

		_etiqueta_escena(330, 144, "BRECHA EN LA EMPALIZADA  ·  5 ROTURAS", FUEGO)

		draw_rect(Rect2(704, 0, 576, 720), Color(SOMBRA, 0.62))
		_dibujar_cabecera("ZONA 01  ·  EL PINAR  ·  RESULTADO", "DERROTA EN EL PINAR", FUEGO, "APOYO · SEMILLA 19026")

		var p := Rect2(736, 94, 508, 568)
		_panel(p, Color(TINTA, 0.96), FUEGO.darkened(0.15), 2.5, FUEGO)
		_txt(p.position.x + 28, p.position.y + 42, "DEFENSA SUPERADA", 15, FUEGO, MONO)
		_txt(p.position.x + 28, p.position.y + 94, "Fortificación dañada", 48, PAPEL, TITULO)
		_txt(p.position.x + 28, p.position.y + 128, "5 brechas a los 01:05 · 163/181 abatidos", 18, NIEBLA)
		_txt(p.position.x + 28, p.position.y + 152, "(18 infectados seguían en pie al caer).", 18, FUEGO)

		# Dos columnas: Se reinicia vs Conservas
		var c1 := Rect2(p.position.x + 28, p.position.y + 178, 218, 174)
		var c2 := Rect2(p.position.x + 262, p.position.y + 178, 218, 174)
		draw_rect(c1, Color("291819"))
		draw_rect(c1, FUEGO.darkened(0.1), false, 2.0)
		_txt(c1.position.x + 14, c1.position.y + 28, "SE REINICIA", 15, FUEGO, MONO)
		_txt(c1.position.x + 14, c1.position.y + 66, "199 oro", 36, PAPEL, TITULO)
		_txt(c1.position.x + 14, c1.position.y + 94, "Oro del intento perdido.", 16, NIEBLA)
		_txt(c1.position.x + 14, c1.position.y + 118, "El próximo intento parte", 16, NIEBLA)
		_txt(c1.position.x + 14, c1.position.y + 140, "con 36 de oro y Torreta I.", 16, ORO)

		draw_rect(c2, Color("102622"))
		draw_rect(c2, PINO.darkened(0.1), false, 2.0)
		_txt(c2.position.x + 14, c2.position.y + 28, "CONSERVAS", 15, PINO, MONO)
		draw_texture_rect(TEX_REPARAR, Rect2(c2.position.x + 14, c2.position.y + 42, 34, 34), false)
		_txt(c2.position.x + 56, c2.position.y + 67, "+1 Herram.", 22, AZUL)
		_celda(TEX_GALONES, 4, 2, 0, 0, Rect2(c2.position.x + 14, c2.position.y + 84, 34, 34))
		_txt(c2.position.x + 56, c2.position.y + 109, "+1 Mérito", 22, PINO)
		_txt(c2.position.x + 14, c2.position.y + 144, "Progreso permanente fijo.", 16, NIEBLA)

		# Consejo táctico para el reintento
		var tip := Rect2(p.position.x + 28, p.position.y + 372, 452, 108)
		draw_rect(tip, FONDO_2)
		draw_rect(Rect2(tip.position, Vector2(5, tip.size.y)), ORO)
		draw_rect(tip, LINEA, false, 1.5)
		_txt(tip.position.x + 18, tip.position.y + 28, "CÓMO PREPARAR EL SIGUIENTE INTENTO", 14, ORO, MONO)
		_txt(tip.position.x + 18, tip.position.y + 56, "Invertir el oro inicial en 2.º Voluntario (31) o", 17, PAPEL)
		_txt(tip.position.x + 18, tip.position.y + 80, "Torreta II (35) evita que te desborde la oleada 2.", 17, PAPEL)

		_boton(Rect2(p.position.x + 28, p.position.y + 498, 218, 50), "Ver bajas [3]", FONDO, PAPEL, 18, LINEA)
		_boton(Rect2(p.position.x + 262, p.position.y + 498, 218, 50), "Ir al Campamento [5]", ORO, TINTA, 18)

	# =========================================================================
	# PANTALLA 3: RESUMEN DE BAJAS (PELOTÓN, TORRETA, GRANADAS Y MINAS)
	# =========================================================================
	func _p3_bajas() -> void:
		_fondo_cover(TEX_REFUGIO, Color(0.46, 0.50, 0.56))
		draw_rect(Rect2(0, 0, 1280, 720), Color(SOMBRA, 0.58))
		_dibujar_cabecera("PARTE DE COMBATE  ·  EL PINAR", "RESUMEN DE BAJAS", PINO, "MIXTO · SEMILLA 19026 · 181 / 181")

		# Franja superior de reparto proporcional (idénticos colores a plan/pinar.html)
		var bar_panel := Rect2(32, 82, 1216, 118)
		_panel(bar_panel, Color(TINTA, 0.96), LINEA, 2.0)
		_txt(bar_panel.position.x + 24, bar_panel.position.y + 30, "REPARTO DE LAS 181 BAJAS  (VICTORIA MIXTO)", 15, ORO, MONO)
		_txt(bar_panel.position.x + 560, bar_panel.position.y + 30, "PELOTÓN 92  ·  TORRETA 52  ·  GRANADAS 34  ·  MINAS 3", 14, NIEBLA, MONO, 632.0, HORIZONTAL_ALIGNMENT_RIGHT)

		var br := Rect2(bar_panel.position.x + 24, bar_panel.position.y + 46, 1168, 30)
		draw_rect(br, Color("21353b"))
		var w_pel := br.size.x * (92.0 / 181.0)
		var w_tor := br.size.x * (52.0 / 181.0)
		var w_gra := br.size.x * (34.0 / 181.0)
		var w_min := br.size.x - w_pel - w_tor - w_gra
		draw_rect(Rect2(br.position.x, br.position.y, w_pel, br.size.y), PINO)
		draw_rect(Rect2(br.position.x + w_pel, br.position.y, w_tor, br.size.y), ORO)
		draw_rect(Rect2(br.position.x + w_pel + w_tor, br.position.y, w_gra, br.size.y), FUEGO)
		draw_rect(Rect2(br.position.x + w_pel + w_tor + w_gra, br.position.y, w_min, br.size.y), AZUL)
		_txt(br.position.x + 12, br.position.y + 21, "50,8 %", 16, TINTA, TEXTO)
		_txt(br.position.x + w_pel + 12, br.position.y + 21, "28,7 %", 16, TINTA, TEXTO)
		_txt(br.position.x + w_pel + w_tor + 12, br.position.y + 21, "18,8 %", 16, TINTA, TEXTO)

		_txt(bar_panel.position.x + 24, bar_panel.position.y + 102, "Referencia derrota (Apoyo sin compras · Semilla 19026): 163/181  ->  Pelotón 40 · Torreta 46 · Granadas 50 · Minas 27", 15, NIEBLA)

		# 4 tarjetas grandes en cuadrícula 2x2 (muy legibles a 800x450)
		var cards := [
			{
				"nombre": "PELOTÓN AUTOMÁTICO",
				"bajas": "92 bajas",
				"pct": "50,8 % del total",
				"col": PINO,
				"l1": "4 Voluntarios reclutados (4 / 4 vivos)",
				"l2": "Fuego continuo sin apuntado manual.",
				"tipo": "peloton",
			},
			{
				"nombre": "TORRETA MANUAL",
				"bajas": "52 bajas",
				"pct": "28,7 % del total",
				"col": ORO,
				"l1": "Mejorada hasta Nv. III · Clic izquierdo",
				"l2": "Cubre todo el claro; vigila el calor.",
				"tipo": "torreta",
			},
			{
				"nombre": "GRANADAS",
				"bajas": "34 bajas",
				"pct": "18,8 % del total",
				"col": FUEGO,
				"l1": "Clic derecho o [G] · Daño en área",
				"l2": "Limpia grupos apretados antes del muro.",
				"tipo": "granada",
			},
			{
				"nombre": "MINAS",
				"bajas": "3 bajas",
				"pct": "1,7 % del total",
				"col": AZUL,
				"l1": "Tecla [M] · Hasta 4 activas en el claro",
				"l2": "Clave para frenar la carga del Velocista.",
				"tipo": "mina",
			},
		]

		var cw := 596.0
		var ch := 180.0
		for i in 4:
			var d: Dictionary = cards[i]
			var acento: Color = d.col
			var r := Rect2(32 + (i % 2) * (cw + 24), 218 + (i / 2) * (ch + 18), cw, ch)
			_panel(r, Color(TINTA, 0.96), acento.darkened(0.25), 2.0, acento)
			var marco := Rect2(r.position.x + 22, r.position.y + 30, 120, 120)
			draw_rect(marco, FONDO)
			draw_rect(marco, acento.darkened(0.3), false, 2.0)
			var tipo: String = d.tipo
			if tipo == "peloton":
				_celda(TEX_ROSTROS, 6, 6, 0, 0, marco.grow(-8))
			elif tipo == "torreta":
				_torreta(2, marco.grow(-6))
			elif tipo == "granada":
				_celda(TEX_VFX, 8, 4, 2, 1, marco.grow(-4))
			else:
				draw_texture_rect(TEX_ESQUIRLAS, marco.grow(-12), false)

			_txt(r.position.x + 162, r.position.y + 38, str(d.nombre), 15, acento, MONO)
			_txt(r.position.x + 162, r.position.y + 84, str(d.bajas), 46, PAPEL, TITULO)
			_txt(r.position.x + 370, r.position.y + 78, str(d.pct), 20, acento, TEXTO, 204.0, HORIZONTAL_ALIGNMENT_RIGHT)
			draw_line(Vector2(r.position.x + 162, r.position.y + 98), Vector2(r.position.x + 572, r.position.y + 98), LINEA, 1.5)
			_txt(r.position.x + 162, r.position.y + 128, str(d.l1), 18, PAPEL)
			_txt(r.position.x + 162, r.position.y + 154, str(d.l2), 17, NIEBLA)

		# Franja inferior de síntesis
		var foot := Rect2(32, 608, 1216, 66)
		_panel(foot, Color(TINTA, 0.96), LINEA, 2.0)
		_txt(foot.position.x + 24, foot.position.y + 40, "Automático: 92 bajas (50,8 %)   ·   Apoyo manual (Torreta + Granadas + Minas): 89 bajas (49,2 %)   ·   Líder abatido (+30 oro)", 18, PAPEL)
		_boton(Rect2(foot.end.x - 216, foot.position.y + 10, 196, 46), "Recompensas [4]", ORO, TINTA, 17)

	# =========================================================================
	# PANTALLA 4: RECOMPENSAS Y FUTURA RELACIÓN CON VETERANÍA
	# =========================================================================
	func _p4_recompensas() -> void:
		_fondo_cover(TEX_REFUGIO, Color(0.50, 0.50, 0.54))
		draw_rect(Rect2(0, 0, 1280, 720), Color(SOMBRA, 0.55))
		_dibujar_cabecera("RECOMPENSAS Y PROGRESIÓN  ·  EL PINAR", "ORO, HERRAMIENTAS Y MÉRITOS", ORO, "PROPUESTA VISUAL · SIN CAMBIOS ECONÓMICOS")

		var tarjetas := [
			{
				"tag": "SOLO EN ESTE INTENTO",
				"titulo": "Oro de expedición",
				"cifra": "60 oro final",
				"sub": "36 inicio + 180 bajas + 30 líder - 186 gasto",
				"d1": "Recluta soldados y mejora la torreta",
				"d2": "dentro de El Pinar. Al volver a empezar",
				"d3": "se reinicia a 36 de oro.",
				"col": ORO,
				"fondo": Color("241e12"),
				"icono": "oro",
			},
			{
				"tag": "PERMANENTE · SE CONSERVA",
				"titulo": "Herramientas",
				"cifra": "+1 Herramienta",
				"sub": "Reserva de muestra: 3 unidades",
				"d1": "Se gana tanto en victoria como en",
				"d2": "derrota. Servirá para levantar edificios",
				"d3": "y obras del asentamiento.",
				"col": AZUL,
				"fondo": Color("112230"),
				"icono": "herram",
			},
			{
				"tag": "PERMANENTE · FUTURA VETERANÍA",
				"titulo": "Méritos",
				"cifra": "+2 Méritos",
				"sub": "+1 en derrota · Reserva de muestra: 5",
				"d1": "Acreditan tu experiencia en la zona.",
				"d2": "Alimentarán los rangos de Veteranía",
				"d3": "sin gastarse automáticamente.",
				"col": PINO,
				"fondo": Color("102421"),
				"icono": "merito",
			},
		]

		var tw := 392.0
		for i in 3:
			var t: Dictionary = tarjetas[i]
			var acento: Color = t.col
			var r := Rect2(32 + i * (tw + 20), 88, tw, 318)
			_panel(r, Color(t.fondo, 0.96), acento, 2.5, acento)
			_txt(r.position.x + 22, r.position.y + 30, str(t.tag), 14, acento, MONO)
			var ir := Rect2(r.position.x + 22, r.position.y + 48, 72, 72)
			draw_rect(ir, Color(TINTA, 0.8))
			draw_rect(ir, acento.darkened(0.25), false, 1.5)
			var ico: String = t.icono
			if ico == "oro":
				draw_texture_rect(TEX_MONEDA, ir.grow(-8), false)
			elif ico == "herram":
				draw_texture_rect(TEX_REPARAR, ir.grow(-8), false)
			else:
				_celda(TEX_GALONES, 4, 2, 0, 0, ir.grow(-6))
			_txt(r.position.x + 110, r.position.y + 80, str(t.titulo), 22, PAPEL)
			_txt(r.position.x + 110, r.position.y + 116, str(t.cifra), 34, acento, TITULO)
			_txt(r.position.x + 22, r.position.y + 152, str(t.sub), 15, NIEBLA)
			draw_line(Vector2(r.position.x + 22, r.position.y + 170), Vector2(r.end.x - 22, r.position.y + 170), LINEA, 1.5)
			_txt(r.position.x + 22, r.position.y + 206, str(t.d1), 17, PAPEL)
			_txt(r.position.x + 22, r.position.y + 232, str(t.d2), 17, PAPEL)
			_txt(r.position.x + 22, r.position.y + 258, str(t.d3), 17, acento if i == 0 else NIEBLA)

		# Panel inferior: puente visual hacia Veteranía (propuesta futura)
		var vp := Rect2(32, 426, 1216, 246)
		_panel(vp, Color(TINTA, 0.96), ORO.darkened(0.2), 2.0, ORO)
		_txt(vp.position.x + 26, vp.position.y + 32, "PROYECCIÓN FUTURA  ·  DE MÉRITOS A VETERANÍA (SIN EFECTO ECONÓMICO AÚN)", 15, ORO, MONO)
		_txt(vp.position.x + 26, vp.position.y + 62, "Cada intento deja experiencia. En futuras entregas, los Méritos subirán tu rango visible.", 17, NIEBLA)

		var rangos := [
			["RANGO I · RECLUTA", "0 Méritos", 0, 0, "COMPLETADO", PINO, false],
			["RANGO II · VIGÍA", "5 Méritos", 1, 0, "ACTUAL (MUESTRA)", ORO, true],
			["RANGO III · GUARDIA", "12 Méritos", 2, 0, "FALTAN 7 MÉRITOS", NIEBLA, false],
			["RANGO IV · VETERANO", "24 Méritos", 0, 1, "OBJETIVO FUTURO", NIEBLA, false],
		]
		var rw := 270.0
		var gap := 28.0
		for j in 4:
			var rg: Array = rangos[j]
			var activo := bool(rg[6])
			var rr := Rect2(vp.position.x + 26 + j * (rw + gap), vp.position.y + 82, rw, 134)
			draw_rect(rr, Color("20343d") if activo else FONDO_2)
			draw_rect(rr, rg[5] as Color, false, 2.5 if activo else 1.5)
			_celda(TEX_GALONES, 4, 2, int(rg[2]), int(rg[3]), Rect2(rr.position.x + 14, rr.position.y + 18, 62, 62), Color.WHITE if j <= 1 else Color(0.65, 0.72, 0.78))
			_txt(rr.position.x + 86, rr.position.y + 38, str(rg[0]), 16, rg[5] as Color)
			_txt(rr.position.x + 86, rr.position.y + 68, str(rg[1]), 28, PAPEL, TITULO)
			_txt(rr.position.x + 14, rr.position.y + 114, str(rg[4]), 14, rg[5] as Color, MONO)
			if j < 3:
				var cx: float = rr.end.x + gap * 0.5
				var cy: float = rr.position.y + rr.size.y * 0.5
				draw_line(Vector2(rr.end.x + 4, cy), Vector2(rr.end.x + gap - 4, cy), PINO if j == 0 else LINEA, 3.0)
				draw_colored_polygon(PackedVector2Array([Vector2(cx + 6, cy), Vector2(cx - 4, cy - 6), Vector2(cx - 4, cy + 6)]), PINO if j == 0 else LINEA)

		_boton(Rect2(vp.end.x - 246, vp.position.y + 14, 222, 40), "Ver Campamento [5]", ORO, TINTA, 17)

	# =========================================================================
	# PANTALLA 5: CAMPAMENTO · RECONSTRUYENDO EL ASENTAMIENTO
	# =========================================================================
	func _p5_campamento() -> void:
		# Escena panorámica del Refugio (Era 0) en la parte superior
		draw_texture_rect(TEX_REFUGIO, Rect2(0, 56, 1280, 466), false, Color(1.02, 1.0, 0.96))
		# Oscurecimiento leve superior para que la cabecera integre limpio
		draw_rect(Rect2(0, 56, 1280, 46), Color(SOMBRA, 0.25))

		# 1. Aserradero recuperado en el claro central (sin tapar el mirador del telescopio)
		_dibujar_aserradero_recuperado(Vector2(636, 332), 278.0, 0.04)
		_sprite_pie(TEX_BANDERA, Vector2(768, 198), 38.0)
		_sprite_pie(TEX_TRONCOS, Vector2(492, 344), 68.0)
		_sprite_pie(TEX_TOCON, Vector2(442, 354), 34.0)
		_etiqueta_escena(636, 126, "ASERRADERO · RECUPERADO (Z01)", PINO)

		# 2. Refugio principal (cabaña izquierda) + Voluntario sentado junto a la hoguera
		_halo_luz(Vector2(638, 412), 78.0, Color(ORO, 0.26))
		_sombra_elipse(Vector2(548, 444), 26.0, 8.0)
		_celda(TEX_PERS1, 4, 2, 0, 0, Rect2(500, 348, 96, 102))
		_etiqueta_escena(258, 170, "REFUGIO · ERA 0", ORO)

		# 3. Fortificación improvisada y Torreta I en la defensa del claro (camioneta despejada)
		_sprite_pie(TEX_PUNTAL_OK, Vector2(786, 404), 98.0)
		_sprite_pie(TEX_SACOS, Vector2(726, 416), 66.0)
		_dibujar_base_torreta(Vector2(772, 434), 27.0, Color("664630"))
		_torreta(0, Rect2(740, 406, 66, 50))
		_etiqueta_escena(778, 332, "TORRETA I · LISTA", PAPEL)

		# 4. Solares en planos (futuras mejoras permanentes — claramente distintos)
		var solar_taller := Rect2(68, 372, 148, 92)
		draw_rect(solar_taller, Color(AZUL, 0.14))
		_rect_discontinuo(solar_taller, AZUL, 2.5, 10.0)
		_celda(TEX_CREC, 10, 2, 1, 0, Rect2(solar_taller.position.x + 49, solar_taller.position.y + 20, 50, 50))
		_etiqueta_escena(142, 468, "TALLER · OBRA FUTURA", AZUL)

		var solar_vet := Rect2(842, 152, 156, 86)
		draw_rect(solar_vet, Color(ORO, 0.14))
		_rect_discontinuo(solar_vet, ORO, 2.5, 10.0)
		_celda(TEX_GALONES, 4, 2, 1, 0, Rect2(solar_vet.position.x + 51, solar_vet.position.y + 16, 54, 54))
		_etiqueta_escena(920, 244, "VETERANÍA · PRÓXIMA", ORO)

		# Señal de salida hacia la siguiente zona
		_etiqueta_escena(1124, 474, "SIGUIENTE: PIEDRALBA", NIEBLA)

		_dibujar_cabecera("ERA 0  ·  REFUGIO  ·  ASENTAMIENTO", "CAMPAMENTO DE EL PINAR", ORO, "RECONSTRUCCIÓN: 1 EDIFICIO RECUPERADO · 2 EN PLANOS")

		# Panel inferior del Campamento (y=520..686)
		var dock := Rect2(18, 522, 1244, 160)
		_panel(dock, Color(TINTA, 0.97), LINEA, 2.0, ORO)

		# Columna A: Estado del asentamiento y reservas permanentes
		var col_a := Rect2(dock.position.x + 16, dock.position.y + 16, 304, 128)
		draw_rect(col_a, FONDO_2)
		draw_rect(col_a, LINEA, false, 1.5)
		_txt(col_a.position.x + 14, col_a.position.y + 24, "ESTADO DEL ASENTAMIENTO", 14, ORO, MONO)
		_txt(col_a.position.x + 14, col_a.position.y + 48, "1 / 3 hitos reconstruidos", 17, PAPEL)
		draw_rect(Rect2(col_a.position.x + 14, col_a.position.y + 56, 276, 10), LINEA)
		draw_rect(Rect2(col_a.position.x + 14, col_a.position.y + 56, 92, 10), PINO)
		draw_texture_rect(TEX_REPARAR, Rect2(col_a.position.x + 14, col_a.position.y + 76, 28, 28), false)
		_txt(col_a.position.x + 48, col_a.position.y + 96, "3 Herram.", 17, AZUL)
		_celda(TEX_GALONES, 4, 2, 0, 0, Rect2(col_a.position.x + 150, col_a.position.y + 76, 28, 28))
		_txt(col_a.position.x + 184, col_a.position.y + 96, "5 Méritos", 17, PINO)
		_txt(col_a.position.x + 14, col_a.position.y + 120, "Sin gasto automático.", 14, NIEBLA, MONO)

		# Columna B: 3 tarjetas compactas (1 activo, 2 futuros)
		var obras := [
			["ASERRADERO", "RECUPERADO (Z01)", "Madera y portón sellado", PINO, "aserradero"],
			["TALLER", "EN PLANOS (FUTURO)", "Usará Herramientas", AZUL, "taller"],
			["VETERANÍA", "EN PLANOS (FUTURO)", "Usará Méritos", ORO, "vet"],
		]
		var ow := 204.0
		for i in 3:
			var o: Array = obras[i]
			var ac: Color = o[3]
			var orr := Rect2(dock.position.x + 336 + i * (ow + 12), dock.position.y + 16, ow, 128)
			draw_rect(orr, Color("102622") if i == 0 else FONDO_2)
			if i == 0:
				draw_rect(orr, ac, false, 2.0)
			else:
				_rect_discontinuo(orr, ac.darkened(0.15), 2.0, 9.0)
			var kind: String = o[4]
			if kind == "aserradero":
				_celda(TEX_CREC, 10, 2, 0, 0, Rect2(orr.position.x + 12, orr.position.y + 12, 40, 40))
			elif kind == "taller":
				_celda(TEX_CREC, 10, 2, 1, 0, Rect2(orr.position.x + 12, orr.position.y + 12, 40, 40))
			else:
				_celda(TEX_GALONES, 4, 2, 1, 0, Rect2(orr.position.x + 12, orr.position.y + 12, 40, 40))
			_txt(orr.position.x + 58, orr.position.y + 34, str(o[0]), 18, PAPEL)
			_txt(orr.position.x + 12, orr.position.y + 78, str(o[1]), 14, ac, MONO)
			_txt(orr.position.x + 12, orr.position.y + 106, str(o[2]), 16, NIEBLA)

		# Columna C: Acción principal al siguiente intento
		var cta := Rect2(dock.end.x - 252, dock.position.y + 16, 236, 128)
		draw_rect(cta, Color("1d2922"))
		draw_rect(cta, ORO, false, 2.0)
		_txt(cta.position.x + 14, cta.position.y + 26, "SIGUIENTE INTENTO", 14, ORO, MONO)
		_txt(cta.position.x + 14, cta.position.y + 52, "36 oro · 1 Vol. · Torreta I", 16, PAPEL)
		_boton(Rect2(cta.position.x + 12, cta.position.y + 68, 212, 48), "Preparar intento [6]", ORO, TINTA, 18)

	# =========================================================================
	# PANTALLA 6: ELECCIÓN INICIAL (36 ORO · 1 VOLUNTARIO · TORRETA I)
	# =========================================================================
	func _p6_eleccion() -> void:
		_opciones_p6.clear()
		_fondo_cover(TEX_REFUGIO, Color(0.45, 0.48, 0.54))
		draw_rect(Rect2(0, 0, 1280, 720), Color(SOMBRA, 0.56))
		_dibujar_cabecera("PREPARACIÓN SIN RELOJ  ·  EL PINAR", "ELIGE TU APERTURA MANUAL", ORO, "36 ORO · 1 VOLUNTARIO · TORRETA I")

		# 3 pastillas claras de situación inicial
		var estado_ini := [
			["ORO INICIAL", "36 oro", ORO, "oro"],
			["PELOTÓN ACTUAL", "1 / 7 Voluntarios", PINO, "pel"],
			["TORRETA ACTUAL", "Nivel I (manual)", AZUL, "tor"],
		]
		var pw := 392.0
		for i in 3:
			var es: Array = estado_ini[i]
			var pr := Rect2(32 + i * (pw + 20), 78, pw, 62)
			draw_rect(pr, Color(TINTA, 0.96))
			draw_rect(Rect2(pr.position, Vector2(5, pr.size.y)), es[2] as Color)
			draw_rect(pr, LINEA, false, 1.5)
			var k: String = es[3]
			if k == "oro":
				draw_texture_rect(TEX_MONEDA, Rect2(pr.position.x + 16, pr.position.y + 11, 40, 40), false)
			elif k == "pel":
				_celda(TEX_ROSTROS, 6, 6, 0, 0, Rect2(pr.position.x + 16, pr.position.y + 11, 40, 40))
			else:
				_torreta(0, Rect2(pr.position.x + 10, pr.position.y + 8, 56, 46))
			_txt(pr.position.x + 74, pr.position.y + 24, str(es[0]), 14, NIEBLA, MONO)
			_txt(pr.position.x + 74, pr.position.y + 52, str(es[1]), 22, es[2] as Color)

		# 3 tarjetas de elección manual
		var opciones := [
			{
				"tecla": "[R]  PELOTÓN AUTOMÁTICO",
				"titulo": "2.º Voluntario",
				"precio": "31 ORO",
				"queda": "Te quedan 5 oro",
				"mejora": "Pelotón: 1 a 2 puestos (2/7)",
				"efecto": "Duplica el fuego automático constante",
				"cuando": "Ideal si prefieres centrarte en",
				"cuando2": "granadas y minas desde la oleada 1.",
				"btn": "Contratar Voluntario · 31",
				"col": PINO,
				"tipo": "vol",
			},
			{
				"tag_extra": "",
				"tecla": "[T]  TORRETA MANUAL",
				"titulo": "Mejorar a Torreta II",
				"precio": "35 ORO",
				"queda": "Te queda 1 oro",
				"mejora": "Daño manual: 14 a 24 (+71 %)",
				"efecto": "Cubre todo el claro desde el inicio",
				"cuando": "Ideal si quieres frenar grupos grandes",
				"cuando2": "y adelantar oleadas con tu puntería.",
				"btn": "Mejorar Torreta II · 35",
				"col": ORO,
				"tipo": "tor",
			},
			{
				"tecla": "[ESPACIO]  FLEXIBLE",
				"titulo": "Ahorrar los 36 de oro",
				"precio": "0 ORO",
				"queda": "Conservas 36 oro",
				"mejora": "Sales con 1 Vol. + Torreta I",
				"efecto": "Puedes comprar en directo o en pausa",
				"cuando": "Ideal para leer la 1.ª oleada y",
				"cuando2": "encadenar dos compras con las bajas.",
				"btn": "Empezar ahorrando · 36",
				"col": AZUL,
				"tipo": "ahorro",
			},
		]

		var cw := 392.0
		for i in 3:
			var op: Dictionary = opciones[i]
			var ac: Color = op.col
			var sel := (i == opcion_sel) and not modo_captura
			var r := Rect2(32 + i * (cw + 20), 156, cw, 456)
			_opciones_p6.append(r)
			_panel(r, Color("142b33") if sel else Color(TINTA, 0.96), ac if sel else ac.darkened(0.22), 3.5 if sel else 2.0, ac)

			_txt(r.position.x + 22, r.position.y + 30, str(op.tecla), 14, ac, MONO)
			_txt(r.position.x + 22, r.position.y + 66, str(op.titulo), 34, PAPEL, TITULO)

			var marco := Rect2(r.position.x + 22, r.position.y + 82, 348, 128)
			draw_rect(marco, FONDO_2)
			draw_rect(marco, ac.darkened(0.35), false, 1.5)
			var tp: String = op.tipo
			if tp == "vol":
				_celda(TEX_ROSTROS, 6, 6, 0, 0, Rect2(marco.position.x + 68, marco.position.y + 18, 92, 92), Color(0.75, 0.85, 0.82))
				_txt(marco.position.x + 166, marco.position.y + 74, "+", 32, ac, TITULO)
				_celda(TEX_ROSTROS, 6, 6, 1, 0, Rect2(marco.position.x + 190, marco.position.y + 14, 100, 100))
			elif tp == "tor":
				_torreta(0, Rect2(marco.position.x + 36, marco.position.y + 26, 106, 78), Color(0.78, 0.80, 0.86))
				_txt(marco.position.x + 152, marco.position.y + 74, ">>", 28, ac, MONO)
				_torreta(1, Rect2(marco.position.x + 194, marco.position.y + 16, 126, 94))
			else:
				draw_texture_rect(TEX_MONEDA, Rect2(marco.position.x + 88, marco.position.y + 22, 84, 84), false)
				_celda(TEX_HUD, 8, 2, 1, 0, Rect2(marco.position.x + 196, marco.position.y + 28, 72, 72))

			# Bloque de precio grande y saldo restante
			var price_box := Rect2(r.position.x + 22, r.position.y + 224, 348, 56)
			draw_rect(price_box, Color(ac, 0.14))
			draw_rect(price_box, ac.darkened(0.15), false, 1.5)
			_txt(price_box.position.x + 14, price_box.position.y + 40, str(op.precio), 34, ac, TITULO)
			_txt(price_box.position.x + 150, price_box.position.y + 36, str(op.queda), 18, PAPEL, TEXTO, 184.0, HORIZONTAL_ALIGNMENT_RIGHT)

			_txt(r.position.x + 22, r.position.y + 308, str(op.mejora), 19, PAPEL)
			_txt(r.position.x + 22, r.position.y + 332, str(op.efecto), 16, ac)
			_txt(r.position.x + 22, r.position.y + 358, str(op.cuando), 16, NIEBLA)
			_txt(r.position.x + 22, r.position.y + 380, str(op.cuando2), 16, NIEBLA)

			_boton(Rect2(r.position.x + 22, r.position.y + 394, 348, 46), str(op.btn), ac, TINTA, 18)

		# Aviso inferior explícito de decisión manual
		var nota := Rect2(32, 628, 1216, 48)
		_panel(nota, Color(TINTA, 0.96), LINEA, 1.5)
		_txt(nota.position.x + 24, nota.position.y + 31, "DECISIÓN 100 % MANUAL  ·  Sin compras automáticas  ·  Precios reales del prototipo C20 (sin cambios de equilibrio)", 17, NIEBLA, TEXTO, 1168.0, HORIZONTAL_ALIGNMENT_CENTER)

extends SceneTree
## Visor y capturador de la propuesta visual de Piedralba C20.3 y el Aserradero en 4 niveles.
## Ubicación exclusiva: taller/piedralba_c203/ (solo lectura de recursos existentes).
## No modifica juego/, pruebas/, plan/, guardados ni el roadmap.
##
## Interactivo:
##   .\motor\Godot_v4.8-stable_win64.exe --path juego --script ..\taller\piedralba_c203\visor_piedralba_c203.gd
## Capturas (10 PNG a 1280×720 y 800×450):
##   .\motor\Godot_v4.8-stable_win64_console.exe --path juego --script ..\taller\piedralba_c203\visor_piedralba_c203.gd -- --capturar

const OUT_DIR := "../taller/piedralba_c203/capturas"

const VISTAS := [
	"01_piedralba_campo_abierto",
	"02_piedralba_zonificacion",
	"03_pinar_vs_piedralba",
	"04_aserradero_4_niveles",
	"05_aserradero_en_campamento",
]

var _capturar := false
var _lienzo: VisorCanvas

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
	root.title = "Zona Cero · Piedralba C20.3 y Aserradero (Propuesta visual)"
	_lienzo = VisorCanvas.new()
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
		print("CAPTURA PIEDRALBA OK: ", nombre, " ", img.get_width(), "x", img.get_height())

func _ejecutar_capturas() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for i in VISTAS.size():
		_lienzo.vista = i
		var base: String = VISTAS[i]
		await _snap(base + "_1280x720", Vector2i(1280, 720))
		await _snap(base + "_800x450", Vector2i(800, 450))
	print("PIEDRALBA C20.3 · 10 capturas completadas en ", OUT_DIR)
	quit(0)


class VisorCanvas extends Node2D:
	const TerrenoPiedralba := preload("res://../taller/piedralba_c203/piedralba_terreno.gd")
	const Aserradero := preload("res://../taller/piedralba_c203/aserradero_niveles.gd")
	const TerrenoPinar := preload("res://../pruebas/c20_pinar_terreno.gd")

	const TITULO := preload("res://fuentes/jersey-10-400.ttf")
	const TEXTO := preload("res://fuentes/barlow-700.ttf")
	const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

	const TEX_REFUGIO := preload("res://arte/campamento/era0_refugio.png")
	const TEX_PUESTO := preload("res://arte/campamento/era1_puesto.png")
	const TEX_PERS1 := preload("res://arte/campamento/personajes_camp_1.png")
	const TEX_PUNTAL_OK := preload("res://arte/biblioteca/barricadas/puntal_entero.png")
	const TEX_MURO_OK := preload("res://arte/biblioteca/barricadas/muro_entero.png")
	const TEX_SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")
	const TEX_BANDERA := preload("res://arte/biblioteca/suministros/bandera.png")
	const TEX_FAROL := preload("res://arte/biblioteca/pinar/farol.png")
	const TEX_REPARAR := preload("res://arte/biblioteca/suministros/reparar.png")
	const TEX_GALONES := preload("res://arte/iconos/galones.png")
	const TEX_ROSTROS := preload("res://arte/brigada/rostros.png")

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
	const LILA := Color("d39bff")

	# Escala del mundo C20 (1920×1080) hacia la franja central del lienzo 1280×720
	const ESCALA_MUNDO := 0.6667
	const OFFSET_MUNDO := Vector2(0, -108)

	var _piedralba := TerrenoPiedralba.new()
	var _pinar := TerrenoPinar.new()
	var _fortines: ImageTexture
	var _torretas: ImageTexture
	var _halo: GradientTexture2D
	var _botones: Array[Dictionary] = []
	var vista := 0
	var modo_captura := false

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_fortines = _cargar_externo("../pruebas/arte/f03_fortines.png")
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

	func _input(e: InputEvent) -> void:
		if modo_captura: return
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_1: vista = 0
				KEY_2: vista = 1
				KEY_3: vista = 2
				KEY_4: vista = 3
				KEY_5: vista = 4
				KEY_LEFT: vista = (vista + 4) % 5
				KEY_RIGHT: vista = (vista + 1) % 5
				KEY_ESCAPE: get_tree().quit(0)
			queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var lp: Vector2 = e.position
			for b in _botones:
				var r: Rect2 = b.rect
				if r.has_point(lp):
					vista = int(b.idx)
					queue_redraw()
					return

	func _txt(x: float, y: float, s: String, tam: int, col: Color, fuente: Font = TEXTO, ancho: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
		draw_string(fuente, Vector2(x, y), s, align, ancho, tam, col)

	func _cabecera(sub: String, tit: String, acento: Color, der: String) -> void:
		draw_rect(Rect2(0, 0, 1280, 62), Color(TINTA, 0.96))
		draw_rect(Rect2(0, 58, 1280, 4), LINEA)
		draw_rect(Rect2(0, 0, 8, 62), acento)
		_txt(24, 24, sub, 14, acento, MONO)
		_txt(24, 51, tit, 30, PAPEL, TITULO)
		_txt(640, 38, der, 14, NIEBLA, MONO, 616.0, HORIZONTAL_ALIGNMENT_RIGHT)

	func _pie_info(texto: String) -> void:
		_botones.clear()
		if modo_captura:
			draw_rect(Rect2(0, 672, 1280, 48), Color(TINTA, 0.96))
			draw_rect(Rect2(0, 672, 1280, 3), LINEA)
			_txt(24, 702, texto, 16, NIEBLA, TEXTO, 1232.0, HORIZONTAL_ALIGNMENT_CENTER)
			return
		draw_rect(Rect2(0, 678, 1280, 42), Color(SOMBRA, 0.96))
		draw_rect(Rect2(0, 678, 1280, 2), LINEA)
		var labels := ["1 Piedralba", "2 Zonificación", "3 Pinar vs Pied.", "4 Aserradero x4", "5 Campamento"]
		for i in labels.size():
			var r := Rect2(16.0 + float(i) * 188.0, 686.0, 180.0, 26.0)
			var act := i == vista
			draw_rect(r, FONDO if act else Color("10202a"))
			draw_rect(r, ORO if act else LINEA, false, 1.5)
			_txt(r.position.x, r.position.y + 18.0, labels[i], 14, ORO if act else NIEBLA, MONO, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
			_botones.append({"rect": r, "idx": i})
		_txt(968, 704, "1-5 / Flechas · Esc salir", 14, NIEBLA, MONO, 296.0, HORIZONTAL_ALIGNMENT_RIGHT)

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

	func _etiqueta(cx: float, y: float, texto: String, acento: Color) -> void:
		var w := maxf(118.0, TEXTO.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 24.0)
		var r := Rect2(cx - w * 0.5, y, w, 28.0)
		draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(SOMBRA, 0.72))
		draw_rect(r, Color(TINTA, 0.94))
		draw_rect(Rect2(r.position, Vector2(4.0, r.size.y)), acento)
		draw_rect(r, acento.darkened(0.15), false, 1.5)
		_txt(r.position.x + 10.0, r.position.y + 19.0, texto, 15, PAPEL, TEXTO, r.size.x - 14.0, HORIZONTAL_ALIGNMENT_CENTER)

	func _celda(tex: Texture2D, cols: int, rows: int, col: int, row: int, dest: Rect2, tint: Color = Color.WHITE) -> void:
		var cw := tex.get_width() / float(cols)
		var ch := tex.get_height() / float(rows)
		draw_texture_rect_region(tex, dest, Rect2(col * cw, row * ch, cw, ch), tint)

	func _dibujar_fortificacion_piedralba() -> void:
		# Dibuja los elementos de la izquierda en coordenadas de mundo C20 (antes de restaurar transform)
		# Fortín Era 1 (superior e inferior) + Torreta II en pivote real (220, 685)
		if _fortines != null:
			_celda(_fortines, 2, 2, 0, 0, Rect2(105, 420, 240, 240))
			_celda(_fortines, 2, 2, 0, 0, Rect2(95, 800, 220, 220))
		# Plataforma de la torreta
		var piv := Vector2(220, 685)
		draw_circle(piv + Vector2(0, 12), 78.0, SOMBRA)
		draw_circle(piv, 72.0, Color("7b766c"))
		draw_circle(piv, 64.0, Color("2e343c"))
		draw_circle(piv, 54.0, Color("4b5058"))
		if _torretas != null:
			_celda(_torretas, 2, 2, 1, 0, Rect2(piv.x - 76, piv.y - 54, 166, 110))
		# Bandera y farol
		draw_texture_rect(TEX_BANDERA, Rect2(430, 355, 58, 58), false)
		draw_texture_rect(TEX_FAROL, Rect2(316, 868, 54, 54), false)
		draw_texture_rect(_halo, Rect2(290, 828, 120, 120), false, Color(ORO, 0.36))
		# Línea de barricada en x ≈ 512..546 (reforzada con piedra/madera y sacos)
		for row_i in 7:
			var yy := 430.0 + float(row_i) * 92.0
			var tex_b: Texture2D = TEX_MURO_OK if row_i % 2 == 0 else TEX_PUNTAL_OK
			draw_texture_rect(tex_b, Rect2(486, yy, 84, 58), false, Color("d2cdc2"))
		# 4 Voluntarios de referencia en los primeros puestos reales de C20
		var puestos := [Vector2(463, 708), Vector2(452, 564), Vector2(437, 859), Vector2(342, 634)]
		for idx in puestos.size():
			var p: Vector2 = puestos[idx]
			draw_set_transform(p + Vector2(0, 8), 0.0, Vector2(1.0, 0.25))
			draw_circle(Vector2.ZERO, 30.0, Color(SOMBRA, 0.55))
			draw_set_transform(OFFSET_MUNDO, 0.0, Vector2.ONE * ESCALA_MUNDO)
			_celda(TEX_ROSTROS, 6, 6, idx, 0, Rect2(p.x - 28, p.y - 56, 56, 56))

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), SOMBRA)
		match vista:
			0: _v1_campo_abierto()
			1: _v2_zonificacion()
			2: _v3_comparativa_zonas()
			3: _v4_aserradero_4_niveles()
			4: _v5_aserradero_campamento()

	# =========================================================================
	# VISTA 1: PIEDRALBA EN CAMPO ABIERTO (SIN OVERLAYS)
	# =========================================================================
	func _v1_campo_abierto() -> void:
		draw_set_transform(OFFSET_MUNDO, 0.0, Vector2.ONE * ESCALA_MUNDO)
		_piedralba.dibujar(self)
		_dibujar_fortificacion_piedralba()
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_cabecera("ZONA 02  ·  PIEDRALBA  ·  PROPUESTA C20.3", "CAMPO ABIERTO: PLAZA DE LA VILLA", AZUL, "FORTIFICACIÓN IZQ. · COMBATE CENTRO LIBRE")
		_pie_info("Identidad propia: sillares calizos, muralla almenada, ruina con hiedra, Puerta de la Villa y medallón de plaza · Centro 100 % despejado")

	# =========================================================================
	# VISTA 2: GUÍA DE ZONIFICACIÓN Y PUNTOS RECONOCIBLES
	# =========================================================================
	func _v2_zonificacion() -> void:
		draw_set_transform(OFFSET_MUNDO, 0.0, Vector2.ONE * ESCALA_MUNDO)
		_piedralba.dibujar(self)
		_dibujar_fortificacion_piedralba()
		draw_set_transform_matrix(Transform2D.IDENTITY)

		# Recuadros en coordenadas de pantalla (mundo * 0.6667 + OFFSET_MUNDO)
		var fort_r := Rect2(8, 120, 336, 488)
		draw_rect(fort_r, Color(ORO, 0.12))
		_rect_discontinuo(fort_r, ORO, 3.0, 12.0)
		_etiqueta(176, 86, "FORTIFICACIÓN · x < 515", ORO)
		_etiqueta(176, 616, "PIVOTE TORRETA (220, 685) · 7 PUESTOS", ORO)

		var combate_r := Rect2(354, 166, 916, 412)
		draw_rect(combate_r, Color(PINO, 0.09))
		_rect_discontinuo(combate_r, PINO, 3.0, 14.0)
		_etiqueta(812, 360, "CLARO LIBRE DE COMBATE  ·  x: 520..1920  ·  y: 410..1030", PINO)

		# Puntos reconocibles en márgenes
		_etiqueta(524, 118, "ATALAYA DERRUIDA", NIEBLA)
		_etiqueta(806, 118, "RUINA CON HIEDRA", NIEBLA)
		_etiqueta(1126, 118, "PUERTA DE LA VILLA (ORIGEN)", AZUL)
		_etiqueta(704, 434, "MEDALLÓN DE PLAZA (RAS DE SUELO)", ORO)
		_etiqueta(1004, 622, "CAMIÓN Y ESCOMBROS (MARGEN SUR)", NIEBLA)

		_cabecera("ZONA 02  ·  PIEDRALBA  ·  GUÍA ESPACIAL", "ZONIFICACIÓN PARA INTEGRACIÓN", PINO, "640×360 px ×3 · ORIGEN (0, 170)")
		_pie_info("Los puntos reconocibles viven en los márgenes norte (y < 446) y sur (y > 1110). Ningún prop obstaculiza las trayectorias ni el alcance de la torreta.")

	# =========================================================================
	# VISTA 3: COMPARATIVA DIRECTA EL PINAR VS PIEDRALBA
	# =========================================================================
	func _v3_comparativa_zonas() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), SOMBRA)
		# Mitad izquierda: El Pinar (Zona 1)
		var clip_izq := Rect2(24, 102, 604, 492)
		draw_rect(clip_izq, TINTA)
		var esc_m := 0.345
		draw_set_transform(Vector2(24, 116), 0.0, Vector2.ONE * esc_m)
		_pinar.dibujar(self)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		# Tapar desbordes horizontales fuera de clip_izq con marcos
		draw_rect(Rect2(0, 62, 24, 616), SOMBRA)
		draw_rect(Rect2(628, 62, 24, 616), SOMBRA)
		draw_rect(Rect2(24, 540, 604, 138), SOMBRA)
		draw_rect(Rect2(24, 102, 604, 438), PINO, false, 2.5)
		_txt(24, 92, "ZONA 01 · EL PINAR  (BOSQUE Y MADERA)", 16, PINO, MONO)
		_txt(24, 566, "Paleta: musgo, tierra cálida, pinos y tablones.", 17, PAPEL)
		_txt(24, 592, "Silueta: tronco, tocón, señal de peligro y claro boscoso.", 16, NIEBLA)
		_txt(24, 624, "Mantiene el pixel art original (640×360 ×3).", 15, PINO, MONO)

		# Mitad derecha: Piedralba (Zona 2)
		draw_set_transform(Vector2(652, 116), 0.0, Vector2.ONE * esc_m)
		_piedralba.dibujar(self)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(1256, 62, 24, 616), SOMBRA)
		draw_rect(Rect2(652, 540, 604, 138), SOMBRA)
		draw_rect(Rect2(652, 102, 604, 438), AZUL, false, 2.5)
		_txt(652, 92, "ZONA 02 · PIEDRALBA  (PIEDRA Y RUINAS)", 16, AZUL, MONO)
		_txt(652, 566, "Paleta: caliza fría, pizarra, hiedra y antorchas ámbar.", 17, PAPEL)
		_txt(652, 592, "Silueta: Puerta de la Villa, atalaya, ruinas y medallón.", 16, NIEBLA)
		_txt(652, 624, "Misma luz, escala y contrato que El Pinar.", 15, AZUL, MONO)

		_cabecera("CONTINUIDAD ARTÍSTICA  ·  Z01 VS Z02", "EL PINAR FRENTE A PIEDRALBA", ORO, "MISMA ESCALA · IDENTIDAD PROPIA")
		_pie_info("Al cruzar de El Pinar a Piedralba el cambio de material (madera/musgo a piedra/ruinas) se lee al instante manteniendo la misma escala pixel art.")

	# =========================================================================
	# VISTA 4: ASERRADERO EN SUS 4 NIVELES (C20.3)
	# =========================================================================
	func _v4_aserradero_4_niveles() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), SOMBRA)
		var cw := 612.0
		var ch := 284.0
		for i in 4:
			var nv := i + 1
			var d: Dictionary = Aserradero.datos_nivel(nv)
			var ac: Color = d.acento
			var r := Rect2(20.0 + float(i % 2) * (cw + 16.0), 76.0 + float(i / 2) * (ch + 16.0), cw, ch)
			draw_rect(r, TINTA)
			draw_rect(Rect2(r.position, Vector2(r.size.x, 5.0)), ac)
			draw_rect(r, ac.darkened(0.22), false, 2.0)

			# Escenario mini boscoso detrás de cada aserradero
			var esc := Rect2(r.position.x + 14.0, r.position.y + 18.0, 294.0, 248.0)
			draw_rect(esc, Color("14232c"))
			draw_rect(Rect2(esc.position.x, esc.end.y - 54.0, esc.size.x, 54.0), Color("2b3228"))
			draw_rect(Rect2(esc.position.x, esc.end.y - 56.0, esc.size.x, 3.0), Color("4f5e42"))
			draw_rect(esc, LINEA, false, 1.5)
			Aserradero.dibujar(self, nv, Vector2(esc.position.x + esc.size.x * 0.5, esc.end.y - 26.0), 232.0, _halo)

			# Ficha lateral derecha con coste y bono real de C20.3
			var fx := r.position.x + 324.0
			_txt(fx, r.position.y + 42.0, "NIVEL %d / 4  ·  %s" % [nv, str(d.coste)], 14, ac, MONO)
			_txt(fx, r.position.y + 82.0, str(d.nombre), 30, PAPEL, TITULO)
			draw_line(Vector2(fx, r.position.y + 98.0), Vector2(r.end.x - 18.0, r.position.y + 98.0), LINEA, 1.5)

			var b_rect := Rect2(fx, r.position.y + 114.0, 270.0, 62.0)
			draw_rect(b_rect, Color(ac, 0.12))
			draw_rect(Rect2(b_rect.position, Vector2(4.0, b_rect.size.y)), ac)
			_txt(b_rect.position.x + 12.0, b_rect.position.y + 23.0, "BONO REAL C20.3", 14, ac, MONO)
			_txt(b_rect.position.x + 12.0, b_rect.position.y + 48.0, str(d.bono), 17, PAPEL)

			_txt(fx, r.position.y + 206.0, "CAMBIOS VISUALES", 14, NIEBLA, MONO)
			# Partir en dos líneas limpias para 800×450
			var partes := str(d.cambios).split(" · ")
			var l1 := ""
			var l2 := ""
			for k in partes.size():
				if k < 2: l1 += ("" if l1.is_empty() else " · ") + partes[k]
				else: l2 += ("" if l2.is_empty() else " · ") + partes[k]
			_txt(fx, r.position.y + 232.0, l1, 16, NIEBLA)
			_txt(fx, r.position.y + 254.0, l2, 16, NIEBLA)

		_cabecera("OBRAS PERMANENTES  ·  COSTES [0, 1, 2, 3] HERRAMIENTAS", "ASERRADERO EN SUS CUATRO NIVELES", ORO, "MISMO BASELINE · EVOLUCIÓN ACUMULATIVA")
		_pie_info("Cada nivel añade silueta, luz y equipo sobre el mismo aserradero.png: Nv.1 baliza verde -> Nv.2 madera -> Nv.3 taller -> Nv.4 acero blindado.")

	# =========================================================================
	# VISTA 5: COMPARATIVA NV.1 VS NV.4 INTEGRADOS EN EL CAMPAMENTO
	# =========================================================================
	func _v5_aserradero_campamento() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), SOMBRA)
		var casos := [
			{"x": 20.0, "fondo": TEX_REFUGIO, "nv": 1, "sub": "ERA 0 REFUGIO  ·  0 HERRAM.", "tit": "Aserradero Nv. 1 · Recuperado", "bono": "+5 oro en oleadas 2–4", "col": PINO},
			{"x": 650.0, "fondo": TEX_PUESTO, "nv": 4, "sub": "ERA 1 PUESTO  ·  0+1+2+3 = 6 H TOTAL", "tit": "Aserradero Nv. 4 · Maestranza", "bono": "+5 oro · +25 muro · +20 rep. · +20 PV", "col": LILA},
		]
		for c in casos:
			var x: float = c.x
			var ac: Color = c.col
			var marco := Rect2(x, 78, 610, 444)
			draw_texture_rect(c.fondo as Texture2D, marco, false, Color(0.96, 0.96, 0.94))
			# Integrar el aserradero en el claro central del campamento
			var pie := Vector2(x + 312.0, 326.0)
			Aserradero.dibujar(self, int(c.nv), pie, 210.0, _halo)
			# Voluntario junto a la hoguera
			_celda(TEX_PERS1, 4, 2, 0, 0, Rect2(x + 218.0, 344.0, 68.0, 72.0))
			draw_rect(marco, ac, false, 2.5)
			_etiqueta(x + 312.0, 96.0, "NV. %d  ·  %s" % [int(c.nv), "RECUPERADO" if int(c.nv) == 1 else "BLINDADO"], ac)

			# Ficha inferior compacta
			var foot := Rect2(x, 534, 610, 124)
			draw_rect(foot, TINTA)
			draw_rect(Rect2(foot.position, Vector2(5.0, foot.size.y)), ac)
			draw_rect(foot, LINEA, false, 1.5)
			_txt(foot.position.x + 18, foot.position.y + 30, str(c.sub), 14, ac, MONO)
			_txt(foot.position.x + 18, foot.position.y + 68, str(c.tit), 32, PAPEL, TITULO)
			_txt(foot.position.x + 18, foot.position.y + 102, "Bono activo: " + str(c.bono), 18, NIEBLA)

		_cabecera("EVOLUCIÓN DEL ASENTAMIENTO  ·  C20.3", "ASERRADERO EN EL CAMPAMENTO (NV.1 VS NV.4)", LILA, "HERRAMIENTAS -> PROGRESO VISIBLE")
		_pie_info("La mejora del Aserradero transforma visualmente el campamento junto al avance de la campaña, sin ocultar la hoguera, la cabaña ni el mirador.")

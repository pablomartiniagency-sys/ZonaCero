extends SceneTree
## Maqueta visual independiente de la Estación de Reclutamiento (Economía V2).
## Ubicación exclusiva: taller/campamento_v2/ (solo lectura de recursos existentes).
## No se conecta a Partida, no modifica guardados ni archivos de producción.
##
## Ejecutar interactivo:
##   .\motor\Godot_v4.8-stable_win64.exe --path juego --script ..\taller\campamento_v2\estacion_reclutamiento.gd
## Capturar 1280x720 y 800x450:
##   .\motor\Godot_v4.8-stable_win64_console.exe --path juego --script ..\taller\campamento_v2\estacion_reclutamiento.gd -- --capturar-v2
## Atajos: 1-4 Eras militares · 5 Etapa 5 Amanecer (sobre Mando) · A Normal · B Cupo lleno · C Saldo insuf. · D Tras caer · Esc Salir

const OUT_DIR := "../taller/campamento_v2/capturas"
const LOGICAL := Vector2(1280.0, 720.0)

const ERAS := [
	{
		"id": "refugio",
		"nombre": "Era 0 · Refugio",
		"etapa_txt": "Fondo Campamento 1/5 · era0_refugio.png",
		"fondo_idx": 0,
		"fortin_idx": 0,
		"torreta_nombre": "Torreta I · Ametralladora improvisada",
		"torreta_corto": "Torreta I (auto)",
		"torreta_desc": "+Cadencia automática",
		"torreta_precio": "35 m*",
		"sumin_nombre": "Suministros",
		"sumin_desc": "Reparar muro +14 PV",
		"sumin_precio": "12 m*",
		"cupo_act": 1,
		"cupo_max": 2,
		"ocupados": ["voluntario"],
		"proxima": "Puesto (+2 a 4)",
		"recluta_id": "voluntario",
		"recluta_titulo": "2.º Voluntario",
		"recluta_rol": "Fuego equilibrado · refuerza el muro",
		"recluta_precio": 31,
		"recluta_es_muestra": false,
		"monedas": 45,
		"comp": 2,
		"meritos": 3,
		"equipo": [
			{"clase": 0, "col": 0, "nombre": "Carabina", "precio": "24 m*"},
			{"clase": 0, "col": 1, "nombre": "Chaleco", "precio": "20 m*"},
			{"clase": 0, "col": 2, "nombre": "Punto rojo", "precio": "28 m*"},
		],
		"color": Color("ffbf54"),
	},
	{
		"id": "puesto",
		"nombre": "Era 1 · Puesto avanzado",
		"etapa_txt": "Fondo Campamento 2/5 · era1_puesto.png",
		"fondo_idx": 1,
		"fortin_idx": 1,
		"torreta_nombre": "Torreta II · Pesada doble",
		"torreta_corto": "Torreta II (auto)",
		"torreta_desc": "Munición pesada",
		"torreta_precio": "95 m*",
		"sumin_nombre": "Suministros",
		"sumin_desc": "Refuerzo muro +30 PV",
		"sumin_precio": "55 m*",
		"cupo_act": 3,
		"cupo_max": 4,
		"ocupados": ["voluntario", "voluntario", "exploradora"],
		"proxima": "Operaciones (+2 a 6)",
		"recluta_id": "cazador",
		"recluta_titulo": "Cazador",
		"recluta_rol": "Escopeta en abanico · frena grupos",
		"recluta_precio": 120,
		"recluta_es_muestra": true,
		"monedas": 165,
		"comp": 3,
		"meritos": 9,
		"equipo": [
			{"clase": 2, "col": 0, "nombre": "Doble cañón", "precio": "75 m*"},
			{"clase": 2, "col": 1, "nombre": "Placas", "precio": "60 m*"},
			{"clase": 2, "col": 2, "nombre": "Mira holo", "precio": "85 m*"},
		],
		"color": Color("84e7bf"),
	},
	{
		"id": "operaciones",
		"nombre": "Era 2 · Operaciones",
		"etapa_txt": "Fondo Campamento 3/5 · era2_operaciones.png",
		"fondo_idx": 2,
		"fortin_idx": 2,
		"torreta_nombre": "Torreta III · Minigun doble",
		"torreta_corto": "Torreta III (auto)",
		"torreta_desc": "Refrigeración rápida",
		"torreta_precio": "210 m*",
		"sumin_nombre": "Suministros",
		"sumin_desc": "Munición perforante",
		"sumin_precio": "120 m*",
		"cupo_act": 5,
		"cupo_max": 6,
		"ocupados": ["voluntario", "voluntario", "exploradora", "cazador", "soldado"],
		"proxima": "Mando (+2 a 8)",
		"recluta_id": "francotiradora",
		"recluta_titulo": "Francotiradora",
		"recluta_rol": "Largo alcance · perfora blindados",
		"recluta_precio": 260,
		"recluta_es_muestra": true,
		"monedas": 340,
		"comp": 4,
		"meritos": 18,
		"equipo": [
			{"clase": 4, "col": 0, "nombre": "Rifle pesado", "precio": "155 m*"},
			{"clase": 4, "col": 4, "nombre": "Cinta rápida", "precio": "140 m*"},
			{"clase": 4, "col": 2, "nombre": "Óptica 8×", "precio": "175 m*"},
		],
		"color": Color("ff7966"),
	},
	{
		"id": "mando",
		"nombre": "Era 3 · Mando",
		"etapa_txt": "Fondo 4/5 (era3_mando) · 5/5 Amanecer = epílogo tras Z12",
		"fondo_idx": 3,
		"fortin_idx": 3,
		"torreta_nombre": "Torreta IV · Cañón electromagnético",
		"torreta_corto": "Torreta IV (auto)",
		"torreta_desc": "Bobina electromagn.",
		"torreta_precio": "420 m*",
		"sumin_nombre": "Suministros",
		"sumin_desc": "Blindaje total",
		"sumin_precio": "240 m*",
		"cupo_act": 6,
		"cupo_max": 8,
		"ocupados": ["voluntario", "voluntario", "exploradora", "cazador", "soldado", "francotiradora"],
		"proxima": "Amanecer (tras Z12)",
		"recluta_id": "comando",
		"recluta_titulo": "Comando",
		"recluta_rol": "Área pesada · rompe superhordas",
		"recluta_precio": 480,
		"recluta_es_muestra": true,
		"monedas": 620,
		"comp": 6,
		"meritos": 30,
		"equipo": [
			{"clase": 5, "col": 0, "nombre": "Cañón asalto", "precio": "310 m*"},
			{"clase": 5, "col": 1, "nombre": "Chasis", "precio": "270 m*"},
			{"clase": 5, "col": 4, "nombre": "Batería", "precio": "295 m*"},
		],
		"color": Color("72dcff"),
	},
]

const CLASE_META := {
	"voluntario":     {"corto": "Vol.",   "rostro_fila": 0, "rostro_col": 0, "sheet": 1, "col": 0, "pos": Vector2(180, 355), "tam": 94.0},
	"exploradora":    {"corto": "Expl.",  "rostro_fila": 1, "rostro_col": 1, "sheet": 1, "col": 1, "pos": Vector2(278, 356), "tam": 92.0},
	"cazador":        {"corto": "Caz.",   "rostro_fila": 2, "rostro_col": 4, "sheet": 1, "col": 2, "pos": Vector2(362, 356), "tam": 94.0},
	"soldado":        {"corto": "Sold.",  "rostro_fila": 3, "rostro_col": 0, "sheet": 1, "col": 3, "pos": Vector2(448, 358), "tam": 92.0},
	"francotiradora": {"corto": "Fran.",  "rostro_fila": 4, "rostro_col": 2, "sheet": 2, "col": 0, "pos": Vector2(534, 344), "tam": 88.0},
	"comando":        {"corto": "Com.",   "rostro_fila": 5, "rostro_col": 0, "sheet": 2, "col": 1, "pos": Vector2(616, 356), "tam": 94.0},
}

const NEGRO := Color("08111c")
const PANEL := Color("0f1d2e")
const PANEL_2 := Color("14263b")
const BORDE := Color("3b5870")
const ORO := Color("ffbf54")
const CIELO := Color("72dcff")
const VERDE := Color("84e7bf")
const LILA := Color("d39bff")
const CORAL := Color("ff7966")
const PAPEL := Color("fff3db")
const NUBE := Color("b6ccd9")

var _capturar := false
var _lienzo: MaquetaCanvas

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--capturar-v2":
			_capturar = true
	_iniciar.call_deferred()

func _iniciar() -> void:
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1280, 720)
	root.title = "Zona Cero · Maqueta Campamento V2 (Solo lectura)"
	_lienzo = MaquetaCanvas.new()
	root.add_child(_lienzo)
	if _capturar:
		await _ejecutar_capturas()

func _snap(nombre: String, res: Vector2i) -> void:
	root.size = res
	_lienzo.ajustar_escala(Vector2(res))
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
		print("CAPTURA V2 OK: ", nombre, " ", img.get_width(), "x", img.get_height())

func _ejecutar_capturas() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var casos := [
		["01_era0_refugio", 0, "normal", false],
		["02_era1_puesto", 1, "normal", false],
		["03_era2_operaciones", 2, "normal", false],
		["04_era3_mando", 3, "normal", false],
		["05_variante_cupo_lleno", 1, "cupo_lleno", false],
		["06_variante_saldo_insuf", 0, "saldo_insuf", false],
		["07_variante_tras_perder", 0, "tras_perder", false],
		["08_etapa5_amanecer", 3, "normal", true],
	]
	for c in casos:
		_lienzo.era_idx = int(c[1])
		_lienzo.estado = str(c[2])
		_lienzo.ver_amanecer = bool(c[3])
		await _snap(str(c[0]) + "_1280x720", Vector2i(1280, 720))
		await _snap(str(c[0]) + "_800x450", Vector2i(800, 450))
	print("MAQUETA V2 · 16 capturas completadas en ", OUT_DIR)
	quit(0)


class MaquetaCanvas extends Node2D:
	const UiEra := preload("res://vista/ui_era.gd")
	const FONDOS_RUTA := [
		"res://arte/campamento/era0_refugio.png",
		"res://arte/campamento/era1_puesto.png",
		"res://arte/campamento/era2_operaciones.png",
		"res://arte/campamento/era3_mando.png",
		"res://arte/campamento/era4_amanecer.png",
	]
	const PERS1 := preload("res://arte/campamento/personajes_camp_1.png")
	const PERS2 := preload("res://arte/campamento/personajes_camp_2.png")
	const ROSTROS := preload("res://arte/brigada/rostros.png")
	const EQ_ICO := preload("res://arte/iconos/equipo_iconos.png")
	const COMP_ICO := preload("res://arte/iconos/componente.png")
	const GALONES_ICO := preload("res://arte/iconos/galones.png")
	const TITULO := preload("res://fuentes/jersey-10-400.ttf")
	const TEXTO := preload("res://fuentes/barlow-700.ttf")
	const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

	var era_idx := 0
	var estado := "normal" # normal | cupo_lleno | saldo_insuf | tras_perder
	var ver_amanecer := false
	var _fondos: Array[Texture2D] = []
	var _fortines: ImageTexture
	var _torretas: ImageTexture
	var _tiempo := 0.0
	var _botones: Array[Dictionary] = []
	var _escala := 1.0
	var _offset := Vector2.ZERO

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for r in FONDOS_RUTA:
			_fondos.append(load(r))
		_fortines = _cargar_externo("../pruebas/arte/f03_fortines.png")
		_torretas = _cargar_externo("../pruebas/arte/f03_torretas.png")
		get_viewport().size_changed.connect(func(): ajustar_escala(get_viewport_rect().size))
		ajustar_escala(get_viewport_rect().size)

	func _cargar_externo(ruta_rel: String) -> ImageTexture:
		var abs := ProjectSettings.globalize_path(ruta_rel)
		var img := Image.load_from_file(abs)
		if img == null or img.is_empty():
			push_warning("No se pudo cargar externo: " + abs)
			return null
		return ImageTexture.create_from_image(img)

	func ajustar_escala(_vp: Vector2) -> void:
		# content_scale_size=1280x720 escala limpiamente a 1280x720 y 800x450 sin bandas negras.
		_escala = 1.0
		_offset = Vector2.ZERO
		position = Vector2.ZERO
		scale = Vector2.ONE
		queue_redraw()

	func _process(delta: float) -> void:
		_tiempo += delta
		queue_redraw()

	func _input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_1: era_idx = 0; ver_amanecer = false; estado = "normal"
				KEY_2: era_idx = 1; ver_amanecer = false; estado = "normal"
				KEY_3: era_idx = 2; ver_amanecer = false; estado = "normal"
				KEY_4: era_idx = 3; ver_amanecer = false; estado = "normal"
				KEY_5: era_idx = 3; ver_amanecer = true; estado = "normal"
				KEY_A: estado = "normal"
				KEY_B: era_idx = 1; ver_amanecer = false; estado = "cupo_lleno"
				KEY_C: era_idx = 0; ver_amanecer = false; estado = "saldo_insuf"
				KEY_D: era_idx = 0; ver_amanecer = false; estado = "tras_perder"
				KEY_ESCAPE: get_tree().quit(0)
			queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var lp: Vector2 = e.position
			for b in _botones:
				var r: Rect2 = b.rect
				if r.has_point(lp):
					if b.tipo == "era":
						era_idx = int(b.val)
						ver_amanecer = false
						estado = "normal"
					elif b.tipo == "amanecer":
						era_idx = 3
						ver_amanecer = true
						estado = "normal"
					elif b.tipo == "estado":
						estado = str(b.val)
						if estado == "cupo_lleno": era_idx = 1; ver_amanecer = false
						elif estado in ["saldo_insuf", "tras_perder"]: era_idx = 0; ver_amanecer = false
					queue_redraw()
					break

	func _txt(pos: Vector2, s: String, fuente: Font, tam: int, col: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, ancho: float = -1.0) -> void:
		draw_string(fuente, pos, s, align, ancho, tam, col)

	func _datos_activos() -> Dictionary:
		var base: Dictionary = ERAS[era_idx].duplicate(true)
		if ver_amanecer and era_idx == 3:
			base.fondo_idx = 4
			base.nombre = "Era 3 · Mando (Etapa 5/5 Amanecer)"
			base.etapa_txt = "Fondo Campamento 5/5 · era4_amanecer.png (epílogo tras Z12)"
			base.cupo_act = 8
			base.cupo_max = 8
			base.ocupados = ["voluntario", "voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando", "voluntario"]
			base.proxima = "Base en paz · Nueva exped."
		if estado == "cupo_lleno":
			base.cupo_act = 4
			base.cupo_max = 4
			base.ocupados = ["voluntario", "voluntario", "exploradora", "cazador"]
			base.monedas = 195
			base.proxima = "Operaciones (+2 a 6)"
		elif estado == "saldo_insuf":
			base.monedas = 14
			base.cupo_act = 1
			base.cupo_max = 2
			base.ocupados = ["voluntario"]
			base.comp = 2
			base.meritos = 3
		elif estado == "tras_perder":
			base.monedas = 35
			base.cupo_act = 1
			base.cupo_max = 2
			base.ocupados = ["voluntario"]
			base.comp = 2
			base.meritos = 5
		return base

	func _draw_rostro(rect: Rect2, fila: int, col: int) -> void:
		var cw := float(ROSTROS.get_width()) / 6.0
		var ch := float(ROSTROS.get_height()) / 6.0
		draw_texture_rect_region(ROSTROS, rect, Rect2(float(col) * cw, float(fila) * ch, cw, ch))

	func _draw_fortin(rect: Rect2, idx: int) -> void:
		if _fortines == null: return
		var cw := float(_fortines.get_width()) * 0.5
		var ch := float(_fortines.get_height()) * 0.5
		var col := idx % 2
		var row := idx / 2
		draw_texture_rect_region(_fortines, rect, Rect2(float(col) * cw, float(row) * ch, cw, ch))

	func _draw_torreta(rect: Rect2, idx: int, rot: float = 0.0) -> void:
		if _torretas == null: return
		var cw := float(_torretas.get_width()) * 0.5
		var ch := float(_torretas.get_height()) * 0.5
		var col := idx % 2
		var row := idx / 2
		var cen := rect.get_center()
		draw_set_transform(cen, rot, Vector2.ONE)
		draw_texture_rect_region(_torretas, Rect2(-rect.size * 0.5, rect.size), Rect2(float(col) * cw, float(row) * ch, cw, ch))
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _draw_moneda(centro: Vector2, r: float) -> void:
		draw_circle(centro, r, Color("4a310e"))
		draw_circle(centro, r - 1.5, ORO)
		draw_circle(centro, r - 4.0, Color("e6962a"))
		draw_rect(Rect2(centro.x - 1.8, centro.y - r * 0.44, 3.6, r * 0.88), Color("fff3c4"))

	func _chip_recurso(rect: Rect2, titulo: String, valor: String, col: Color, tipo: String) -> void:
		draw_rect(rect, Color("0a1522ee"))
		draw_rect(rect, col.darkened(0.15), false, 2.0)
		var ico_c := rect.position + Vector2(21.0, rect.size.y * 0.5)
		if tipo == "moneda":
			_draw_moneda(ico_c, 12.0)
		elif tipo == "comp":
			draw_texture_rect(COMP_ICO, Rect2(ico_c - Vector2(13, 13), Vector2(26, 26)), false)
		else:
			var gw := float(GALONES_ICO.get_width()) / 4.0
			var gh := float(GALONES_ICO.get_height()) / 2.0
			draw_texture_rect_region(GALONES_ICO, Rect2(ico_c - Vector2(13, 13), Vector2(26, 26)), Rect2(0, 0, gw, gh))
		_txt(rect.position + Vector2(40, 17), titulo, MONO, 11, NUBE)
		_txt(rect.position + Vector2(40, 39), valor, TEXTO, 19, col)

	func _draw() -> void:
		_botones.clear()
		var d := _datos_activos()
		var era_col: Color = d.color
		var f_idx: int = int(d.fondo_idx)
		var fort_idx: int = int(d.fortin_idx)
		var monedas: int = int(d.monedas)
		var precio: int = int(d.recluta_precio)
		var cupo_act: int = int(d.cupo_act)
		var cupo_max: int = int(d.cupo_max)
		var lleno: bool = cupo_act >= cupo_max
		var falta_oro: bool = (not lleno) and monedas < precio

		# Fondo general oscuro fuera de los paneles
		draw_rect(Rect2(Vector2.ZERO, LOGICAL), NEGRO)

		# 1. BARRA SUPERIOR (0..62)
		UiEra.panel(self, Rect2(0, 0, 1280, 62), mini(era_idx, 3), UiEra.PRINCIPAL, 10.0)
		_txt(Vector2(18, 30), str(d.nombre).to_upper(), TITULO, 30, PAPEL)
		_txt(Vector2(18, 50), str(d.etapa_txt), MONO, 12, NUBE)

		# Pastilla MUESTRA sin aprobar
		var r_tag := Rect2(464, 14, 240, 34)
		draw_rect(r_tag, Color("3c2411"))
		draw_rect(r_tag, ORO, false, 2.0)
		_txt(r_tag.position + Vector2(0, 22), "MUESTRA · V2 · SIN APROBAR", MONO, 13, ORO, HORIZONTAL_ALIGNMENT_CENTER, r_tag.size.x)

		# 3 Economías claramente separadas (nunca moneda nueva ni gasto auto)
		_chip_recurso(Rect2(718, 7, 178, 48), "EXPEDICIÓN (TEMP.)", "%d m" % monedas, ORO, "moneda")
		_chip_recurso(Rect2(904, 7, 178, 48), "PERMANENTE", "%d Comp." % int(d.comp), CIELO, "comp")
		_chip_recurso(Rect2(1090, 7, 176, 48), "PERMANENTE", "%d Méritos" % int(d.meritos), LILA, "merito")

		# 2. ESCENA VIVA DE LA ESTACIÓN (16..760, 72..546)
		var r_esc := Rect2(16, 72, 744, 474)
		var tex_fondo: Texture2D = _fondos[clampi(f_idx, 0, _fondos.size() - 1)]
		# Recorte 16:9 limpio centrado sobre el patio de la base
		var r_fondo_dst := Rect2(r_esc.position + Vector2(4, 4), Vector2(r_esc.size.x - 8, 386))
		draw_texture_rect_region(tex_fondo, r_fondo_dst, Rect2(80, 90, 1440, 740), Color(0.86, 0.88, 0.92, 1.0))
		# Oscurecido suave abajo para legibilidad de sprites y barracones
		draw_rect(Rect2(r_fondo_dst.position.x, r_fondo_dst.end.y - 120, r_fondo_dst.size.x, 120), Color(0.03, 0.06, 0.11, 0.56))
		draw_rect(Rect2(r_fondo_dst.position.x, r_fondo_dst.position.y, r_fondo_dst.size.x, 42), Color(0.03, 0.06, 0.11, 0.58))

		# Puesto de mando / Fortín evolutivo (f03_fortines.png)
		var r_fort := Rect2(32, 148, 224, 224)
		draw_rect(Rect2(r_fort.position + Vector2(20, 198), Vector2(184, 26)), Color(0.02, 0.04, 0.08, 0.48))
		_draw_fortin(r_fort, fort_idx)
		# Etiqueta sobre Puesto de mando
		var r_lab_f := Rect2(36, 120, 196, 26)
		draw_rect(r_lab_f, Color("081320dd"))
		draw_rect(r_lab_f, era_col.darkened(0.2), false, 1.5)
		_txt(r_lab_f.position + Vector2(0, 18), "PUESTO DE MANDO · ERA %d" % (era_idx + 1), MONO, 12, era_col, HORIZONTAL_ALIGNMENT_CENTER, r_lab_f.size.x)

		# Torreta automática evolutiva montada junto al bastión (f03_torretas.png)
		var r_tor := Rect2(208, 232, 108, 72)
		draw_circle(r_tor.get_center(), 38.0, Color(0.04, 0.08, 0.14, 0.72))
		draw_arc(r_tor.get_center(), 38.0, 0.0, TAU, 24, era_col.darkened(0.25), 2.5)
		_draw_torreta(r_tor, fort_idx, sin(_tiempo * 1.1) * 0.12)
		var r_lab_t := Rect2(202, 306, 120, 24)
		draw_rect(r_lab_t, Color("081320e0"))
		draw_rect(r_lab_t, VERDE, false, 1.5)
		_txt(r_lab_t.position + Vector2(0, 17), "TORRETA %s · AUTO" % ["I", "II", "III", "IV"][fort_idx], MONO, 11, VERDE, HORIZONTAL_ALIGNMENT_CENTER, r_lab_t.size.x)

		# Pelotón vivo en el patio (muestra exactamente los ocupados sin duplicar visualmente más de 6)
		var mostrados := {}
		var fila_anim := 0 if fmod(_tiempo, 3.0) < 1.5 else 1
		var ocupados: Array = d.ocupados
		var p_idx := 0
		for cid in ocupados:
			var s_cid := str(cid)
			if not CLASE_META.has(s_cid): continue
			var cnt: int = int(mostrados.get(s_cid, 0))
			if cnt >= 2: continue
			mostrados[s_cid] = cnt + 1
			var m: Dictionary = CLASE_META[s_cid]
			var hoja: Texture2D = PERS1 if int(m.sheet) == 1 else PERS2
			var cw := float(hoja.get_width()) / 4.0
			var ch := float(hoja.get_height()) / 2.0
			var tam := float(m.tam)
			var pie := Vector2(362.0 + float(p_idx) * 62.0, 392.0 - (14.0 if p_idx % 2 == 1 else 0.0))
			draw_rect(Rect2(pie.x - 22, pie.y - 6, 44, 10), Color(0.02, 0.04, 0.08, 0.45))
			draw_texture_rect_region(hoja, Rect2(pie.x - tam * 0.5, pie.y - tam * 0.96, tam, tam),
				Rect2(float(m.col) * cw, float(fila_anim) * ch, cw, ch))
			p_idx += 1
			if p_idx >= 6: break

		# Etiqueta superior dentro de escena
		_txt(Vector2(30, 102), "ESTACIÓN DE RECLUTAMIENTO · PATIO Y PELOTÓN ACTIVO", TEXTO, 15, PAPEL)
		_txt(Vector2(r_fondo_dst.end.x - 216, 102), "Auto-disparo · Compra manual", MONO, 12, VERDE)

		# Banner de variante especial dentro de escena
		if estado == "cupo_lleno":
			var rb := Rect2(318, 122, 424, 44)
			draw_rect(rb, Color("442019ee"))
			draw_rect(rb, CORAL, false, 2.5)
			_txt(rb.position + Vector2(0, 29), "CUPO LLENO (%d/%d) · AMPLÍA BARRACONES O MEJORA TORRETA" % [cupo_act, cupo_max], MONO, 12, CORAL, HORIZONTAL_ALIGNMENT_CENTER, rb.size.x)
		elif estado == "saldo_insuf":
			var rb := Rect2(318, 122, 424, 44)
			draw_rect(rb, Color("3c2810ee"))
			draw_rect(rb, ORO, false, 2.5)
			_txt(rb.position + Vector2(0, 29), "SALDO INSUFICIENTE · FALTAN %d m (%d / %d m)" % [precio - monedas, monedas, precio], MONO, 12, ORO, HORIZONTAL_ALIGNMENT_CENTER, rb.size.x)
		elif estado == "tras_perder":
			var rb := Rect2(318, 122, 424, 44)
			draw_rect(rb, Color("2f193fee"))
			draw_rect(rb, LILA, false, 2.5)
			_txt(rb.position + Vector2(0, 29), "TRAS CAER · PROGRESO PERMANENTE INTACTO · 35 m INICIALES", MONO, 12, LILA, HORIZONTAL_ALIGNMENT_CENTER, rb.size.x)
		elif ver_amanecer:
			var rb := Rect2(318, 122, 424, 44)
			draw_rect(rb, Color("1a332cee"))
			draw_rect(rb, VERDE, false, 2.5)
			_txt(rb.position + Vector2(0, 29), "ETAPA 5/5 AMANECER · EPÍLOGO SOBRE MANDO (Z12 LIBERADA)", MONO, 12, VERDE, HORIZONTAL_ALIGNMENT_CENTER, rb.size.x)

		# Franja de BARRACONES / PLAZAS (dentro del panel de escena, abajo: y=400..540)
		var r_barr := Rect2(20, 404, 736, 136)
		draw_rect(r_barr, Color("0b1826"))
		draw_rect(r_barr, BORDE, false, 2.0)
		_txt(r_barr.position + Vector2(14, 24), "BARRACONES · PLAZAS %d / %d" % [cupo_act, cupo_max], TEXTO, 17, PAPEL)
		var libres := maxi(0, cupo_max - cupo_act)
		_txt(r_barr.position + Vector2(260, 24), "(%d libre%s)" % [libres, "" if libres == 1 else "s"], MONO, 14, VERDE if libres > 0 else CORAL)
		_txt(r_barr.position + Vector2(368, 24), "Próxima: %s" % str(d.proxima), MONO, 12, ORO, HORIZONTAL_ALIGNMENT_RIGHT, 354.0)

		# Slots físicos de camastros (hasta 8 + 1 slot candado de próxima ampliación si era < 3)
		var mostrar_amp := not ver_amanecer and era_idx < 3
		var total_slots := cupo_max + (1 if mostrar_amp else 0)
		var gap := 8.0
		var disp_w := r_barr.size.x - 28.0 - gap * float(total_slots - 1)
		var sw := minf(84.0, disp_w / float(total_slots))
		var sh := 88.0
		var sy := r_barr.position.y + 36.0
		for si in total_slots:
			var sx := r_barr.position.x + 14.0 + float(si) * (sw + gap)
			var sr := Rect2(sx, sy, sw, sh)
			if si < cupo_act:
				var cid_s := str(ocupados[si]) if si < ocupados.size() else "voluntario"
				var cm: Dictionary = CLASE_META.get(cid_s, CLASE_META["voluntario"])
				draw_rect(sr, Color("16322d"))
				draw_rect(sr, VERDE, false, 2.0)
				var r_sz := minf(sw - 10.0, 54.0)
				_draw_rostro(Rect2(sx + (sw - r_sz) * 0.5, sy + 6.0, r_sz, r_sz), int(cm.rostro_fila), int(cm.rostro_col))
				_txt(Vector2(sx, sy + sh - 10.0), str(cm.corto), MONO, 13, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, sw)
			elif si < cupo_max:
				draw_rect(sr, Color("0f1d2e"))
				draw_rect(sr, ORO.darkened(0.1), false, 2.0)
				_txt(Vector2(sx, sy + 42.0), "+", TITULO, 34, ORO, HORIZONTAL_ALIGNMENT_CENTER, sw)
				_txt(Vector2(sx, sy + sh - 10.0), "LIBRE", MONO, 12, ORO, HORIZONTAL_ALIGNMENT_CENTER, sw)
			else:
				draw_rect(sr, Color("1a1b26"))
				draw_rect(sr, BORDE, false, 2.0)
				_txt(Vector2(sx, sy + 36.0), "+2", TITULO, 28, NUBE, HORIZONTAL_ALIGNMENT_CENTER, sw)
				_txt(Vector2(sx, sy + 58.0), "AMPLIAR", MONO, 10, NUBE, HORIZONTAL_ALIGNMENT_CENTER, sw)
				_txt(Vector2(sx, sy + sh - 10.0), "ERA %d" % (era_idx + 2), MONO, 11, ORO, HORIZONTAL_ALIGNMENT_CENTER, sw)

		UiEra.panel(self, r_esc, mini(era_idx, 3), UiEra.SECUNDARIA, 8.0, Color(1, 1, 1, 0.25))

		# 3. COLUMNA DERECHA: ESTACIÓN DE RECLUTAMIENTO E INVERSIÓN (776..1264, 72..546)
		var r_der := Rect2(776, 72, 488, 474)
		UiEra.panel(self, r_der, mini(era_idx, 3), UiEra.PRINCIPAL, 10.0)

		# 3A. Tarjeta RECLUTAR
		var r_rec := Rect2(792, 86, 456, 168)
		draw_rect(r_rec, PANEL_2)
		var rec_borde := CORAL if lleno else (ORO if not falta_oro else Color("6b563a"))
		draw_rect(r_rec, rec_borde, false, 2.0)
		_txt(r_rec.position + Vector2(14, 24), "RECLUTAR SOLDADO (MANUAL · MONEDAS)", MONO, 12, NUBE)
		var rm: Dictionary = CLASE_META[str(d.recluta_id)]
		draw_rect(Rect2(r_rec.position + Vector2(14, 34), Vector2(76, 76)), Color("091421"))
		draw_rect(Rect2(r_rec.position + Vector2(14, 34), Vector2(76, 76)), era_col, false, 2.0)
		_draw_rostro(Rect2(r_rec.position + Vector2(16, 36), Vector2(72, 72)), int(rm.rostro_fila), int(rm.rostro_col))

		var suf_p := "*" if bool(d.recluta_es_muestra) else ""
		_txt(r_rec.position + Vector2(104, 58), str(d.recluta_titulo), TITULO, 30, PAPEL)
		_txt(r_rec.position + Vector2(104, 80), str(d.recluta_rol), TEXTO, 15, NUBE)
		_txt(r_rec.position + Vector2(104, 104), "Precio: %d monedas%s   ·   Plazas: %d / %d" % [precio, suf_p, cupo_act, cupo_max], MONO, 13, ORO if not falta_oro else CORAL)

		var r_btn := Rect2(r_rec.position + Vector2(14, 118), Vector2(428, 38))
		if lleno:
			draw_rect(r_btn, Color("3c2020"))
			draw_rect(r_btn, VERDE if ver_amanecer else CORAL, false, 2.0)
			var txt_ll := "GUARNICIÓN COMPLETA (8/8) · MODO PAZ" if ver_amanecer else "CUPO LLENO (%d/%d) · AMPLÍA A OPERACIONES" % [cupo_act, cupo_max]
			_txt(r_btn.position + Vector2(0, 25), txt_ll, TEXTO, 16, VERDE if ver_amanecer else CORAL, HORIZONTAL_ALIGNMENT_CENTER, r_btn.size.x)
		elif falta_oro:
			draw_rect(r_btn, Color("2d2620"))
			draw_rect(r_btn, Color("8d714a"), false, 2.0)
			_txt(r_btn.position + Vector2(0, 25), "FALTAN %d m (%d / %d m) · COMP./MÉRITOS APARTE" % [precio - monedas, monedas, precio], TEXTO, 15, ORO, HORIZONTAL_ALIGNMENT_CENTER, r_btn.size.x)
		else:
			draw_rect(r_btn, Color("274d3d"))
			draw_rect(r_btn, VERDE, false, 2.0)
			_txt(r_btn.position + Vector2(0, 25), "RECLUTAR %s · %d m%s" % [str(d.recluta_titulo).to_upper(), precio, suf_p], TEXTO, 17, PAPEL, HORIZONTAL_ALIGNMENT_CENTER, r_btn.size.x)

		# 3B. Tarjeta EQUIPO DISPONIBLE (Muestra)
		var r_eq := Rect2(792, 266, 456, 114)
		draw_rect(r_eq, PANEL)
		draw_rect(r_eq, BORDE, false, 2.0)
		_txt(r_eq.position + Vector2(14, 22), "EQUIPO DISPONIBLE (MUESTRA · MONEDAS)", MONO, 12, NUBE)
		var eq_arr: Array = d.equipo
		var ew := 138.0
		for ei in eq_arr.size():
			var it: Dictionary = eq_arr[ei]
			var ex := r_eq.position.x + 14.0 + float(ei) * (ew + 7.0)
			var er := Rect2(ex, r_eq.position.y + 30.0, ew, 72.0)
			draw_rect(er, Color("132438"))
			draw_rect(er, BORDE, false, 1.5)
			var icw := float(EQ_ICO.get_width()) / 8.0
			var ich := float(EQ_ICO.get_height()) / 6.0
			draw_texture_rect_region(EQ_ICO, Rect2(ex + 6.0, er.position.y + 12.0, 46.0, 46.0),
				Rect2(float(it.col) * icw, float(it.clase) * ich, icw, ich))
			_txt(Vector2(ex + 56.0, er.position.y + 32.0), str(it.nombre), TEXTO, 14, PAPEL)
			_txt(Vector2(ex + 56.0, er.position.y + 52.0), str(it.precio), MONO, 12, ORO)

		# 3C. Tarjeta ALTERNATIVA: Torreta (auto) vs Suministros
		var r_alt := Rect2(792, 392, 456, 138)
		draw_rect(r_alt, PANEL)
		draw_rect(r_alt, CIELO.darkened(0.25), false, 2.0)
		_txt(r_alt.position + Vector2(14, 22), "O INVIERTE EN (SIN GASTO AUTOMÁTICO DE COMP.)", MONO, 12, CIELO)

		var r_t_card := Rect2(r_alt.position + Vector2(12, 32), Vector2(210, 92))
		var t_hi := (estado == "cupo_lleno")
		draw_rect(r_t_card, Color("16302b") if t_hi else Color("112233"))
		draw_rect(r_t_card, VERDE if t_hi else BORDE, false, 2.0)
		_draw_torreta(Rect2(r_t_card.position + Vector2(6, 18), Vector2(64, 44)), fort_idx, 0.0)
		_txt(r_t_card.position + Vector2(74, 26), str(d.torreta_corto), TEXTO, 15, PAPEL)
		_txt(r_t_card.position + Vector2(74, 46), str(d.torreta_desc), MONO, 11, NUBE)
		_txt(r_t_card.position + Vector2(74, 67), str(d.torreta_precio), MONO, 13, VERDE)
		_txt(r_t_card.position + Vector2(74, 84), "Disparo automático", MONO, 10, NUBE)

		var r_s_card := Rect2(r_alt.position + Vector2(234, 32), Vector2(210, 92))
		var s_hi := (estado == "saldo_insuf")
		draw_rect(r_s_card, Color("322a16") if s_hi else Color("112233"))
		draw_rect(r_s_card, ORO if s_hi else BORDE, false, 2.0)
		UiEra.icono_obra(self, Rect2(r_s_card.position + Vector2(10, 20), Vector2(52, 52)), "almacen_camp")
		_txt(r_s_card.position + Vector2(70, 26), str(d.sumin_nombre), TEXTO, 15, PAPEL)
		_txt(r_s_card.position + Vector2(70, 46), str(d.sumin_desc), MONO, 11, NUBE)
		_txt(r_s_card.position + Vector2(70, 67), str(d.sumin_precio), MONO, 13, ORO)
		_txt(r_s_card.position + Vector2(70, 84), "Ayuda de ronda", MONO, 10, NUBE)

		# 4. FRANJA INFERIOR: QUÉ SE CONSERVA AL CAER + SELECTOR DE VISTAS (556..708)
		var r_caer := Rect2(16, 558, 744, 148)
		var c_borde := LILA if estado == "tras_perder" else BORDE
		draw_rect(r_caer, Color("0d1a29"))
		draw_rect(r_caer, c_borde, false, 2.0)
		_txt(r_caer.position + Vector2(16, 26), "AL CAER EN EXPEDICIÓN: QUÉ CONSERVAS Y QUÉ SE REINICIA", TEXTO, 16, LILA if estado == "tras_perder" else PAPEL)

		# Columna A: Conservas
		var r_keep := Rect2(r_caer.position + Vector2(14, 38), Vector2(352, 96))
		draw_rect(r_keep, Color("102622"))
		draw_rect(r_keep, VERDE.darkened(0.1), false, 1.5)
		_txt(r_keep.position + Vector2(12, 22), "CONSERVAS (PERMANENTE)", MONO, 12, VERDE)
		_txt(r_keep.position + Vector2(12, 46), "• Componentes (%d) y Méritos (%d)" % [int(d.comp), int(d.meritos)], TEXTO, 14, PAPEL)
		_txt(r_keep.position + Vector2(12, 66), "• Clases descubiertas y mejoras de H", TEXTO, 14, PAPEL)
		_txt(r_keep.position + Vector2(12, 86), "• Obras de la base y Constelación", TEXTO, 14, PAPEL)

		# Columna B: Se reinicia
		var r_reset := Rect2(r_caer.position + Vector2(378, 38), Vector2(352, 96))
		draw_rect(r_reset, Color("291819"))
		draw_rect(r_reset, CORAL.darkened(0.1), false, 1.5)
		_txt(r_reset.position + Vector2(12, 22), "SE REINICIA (EXPEDICIÓN)", MONO, 12, CORAL)
		_txt(r_reset.position + Vector2(12, 46), "• Monedas (arrancas con 35 m del Almacén)", TEXTO, 14, PAPEL)
		_txt(r_reset.position + Vector2(12, 66), "• Plazas reclutadas en la ruta caída", TEXTO, 14, PAPEL)
		_txt(r_reset.position + Vector2(12, 86), "• Comp. nunca se gastan solos en reclutas", TEXTO, 14, NUBE)

		# Selector interactivo (776..1264, 558..706)
		var r_sel := Rect2(776, 558, 488, 148)
		draw_rect(r_sel, Color("0d1a29"))
		draw_rect(r_sel, BORDE, false, 2.0)
		_txt(r_sel.position + Vector2(14, 24), "VISTA DE MAQUETA (1–5 ERAS · A–D ESTADOS)", MONO, 12, NUBE)

		var eras_btn := [
			["1 Refugio", "era", 0, (not ver_amanecer and era_idx == 0 and estado == "normal")],
			["2 Puesto", "era", 1, (not ver_amanecer and era_idx == 1 and estado == "normal")],
			["3 Operac.", "era", 2, (not ver_amanecer and era_idx == 2 and estado == "normal")],
			["4 Mando", "era", 3, (not ver_amanecer and era_idx == 3 and estado == "normal")],
			["5 Amanecer", "amanecer", 4, ver_amanecer],
		]
		var bw := 88.0
		for bi in eras_btn.size():
			var bd: Array = eras_btn[bi]
			var br := Rect2(r_sel.position.x + 12.0 + float(bi) * (bw + 6.0), r_sel.position.y + 36.0, bw, 38.0)
			var act := bool(bd[3])
			draw_rect(br, Color("314c3f") if act else Color("132234"))
			draw_rect(br, ORO if act else BORDE, false, 2.0)
			_txt(br.position + Vector2(0, 24), str(bd[0]), MONO, 11, PAPEL if act else NUBE, HORIZONTAL_ALIGNMENT_CENTER, br.size.x)
			_botones.append({"rect": br, "tipo": str(bd[1]), "val": bd[2]})

		var est_btn := [
			["A Normal", "normal", estado == "normal"],
			["B Cupo lleno", "cupo_lleno", estado == "cupo_lleno"],
			["C Sin saldo", "saldo_insuf", estado == "saldo_insuf"],
			["D Tras caer", "tras_perder", estado == "tras_perder"],
		]
		var ew2 := 111.0
		for ei2 in est_btn.size():
			var ed: Array = est_btn[ei2]
			var er2 := Rect2(r_sel.position.x + 12.0 + float(ei2) * (ew2 + 6.0), r_sel.position.y + 82.0, ew2, 34.0)
			var act2 := bool(ed[2])
			draw_rect(er2, Color("2e3a52") if act2 else Color("132234"))
			draw_rect(er2, CIELO if act2 else BORDE, false, 2.0)
			_txt(er2.position + Vector2(0, 22), str(ed[0]), MONO, 11, PAPEL if act2 else NUBE, HORIZONTAL_ALIGNMENT_CENTER, er2.size.x)
			_botones.append({"rect": er2, "tipo": "estado", "val": str(ed[1])})

		_txt(r_sel.position + Vector2(14, 136), "*Cifras de muestra (salvo 2.º Voluntario = 31 m). Sin conectar al juego.", MONO, 10, NUBE)

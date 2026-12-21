extends Control
## D06 · Demostración interactiva de evolución de Refugio a Mando (4 eras + 8 rangos),
## distinción visual entre nivel construido y daño actual, y las 6 clases defendiendo juntas.
## Se abre en silencio y sin tocar perfiles con `--mando`.

signal cerrar

const C := preload("res://datos/clases.gd")
const Eq := preload("res://datos/equipo.gd")
const Mando := preload("res://datos/mando.gd")
const Defensa := preload("res://simulacion/defensa_mando.gd")
const Actor := preload("res://vista/especialistas.gd")
const Parapeto := preload("res://vista/parapeto.gd")
const Fondo := preload("res://arte/aldeas.png")
const T := preload("res://fuentes/jersey-10-400.ttf")
const M := preload("res://fuentes/ibm-plex-mono-600.ttf")
const B := preload("res://fuentes/barlow-700.ttf")

const CREMA := Color("fff3dc")
const ORO := Color("ffc05c")
const SUAVE := Color("b1c8d6")
const TINTA := Color("0c1723")

const PRESETS_ERA := [
	{"lugares": 2,  "rango_pts": 0},   # Refugio · Recluta
	{"lugares": 8,  "rango_pts": 5},   # Puesto avanzado · Teniente
	{"lugares": 14, "rango_pts": 10},  # Operaciones · Comandante
	{"lugares": 24, "rango_pts": 16},  # Mando · General
]

var sim: Defensa
var actor := Actor.new()
var infectado := Actor.new()
var pausa := false
var lenta := false
var residuo := 0.0
var directo := false
var foco := -1

func _ready() -> void:
	name = "MandoDemo"
	size = Vector2(1600, 900)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var args := OS.get_cmdline_user_args()
	directo = "--mando" in args
	if directo:
		get_window().title = "Zona Cero · D06 · De Refugio a Mando (6 clases)"
	sim = Defensa.new(2, 0, 406)
	if "--prueba-mando" in args:
		_ejecutar_prueba_visual(args)

func _ejecutar_prueba_visual(args: PackedStringArray) -> void:
	set_process(false)
	var dir_cap := ""
	for a in args:
		if a.begins_with("--capturas-mando="):
			dir_cap = a.substr("--capturas-mando=".length())
	await get_tree().process_frame
	# Avanzar 180 pasos (3 s) para que las 6 clases estén disparando a la vez
	for _i in 180:
		sim.avanzar()
	var es_headless := DisplayServer.get_name() == "headless"
	# Probar Refugio intacto y Mando con daño actual visible
	sim.cambiar_nivel_construido(2, 0)
	queue_redraw()
	if es_headless:
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	if not es_headless and not dir_cap.is_empty():
		get_viewport().get_texture().get_image().save_png("%s/d06_refugio_%d.png" % [dir_cap, get_window().size.x])
	sim.cambiar_nivel_construido(24, 16)
	sim.aplicar_dano_tramo(0, 60)  # desgastado
	sim.aplicar_dano_tramo(1, 108) # crítico
	sim.aplicar_dano_tramo(2, 140) # brecha
	queue_redraw()
	if es_headless:
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	if not es_headless and not dir_cap.is_empty():
		get_viewport().get_texture().get_image().save_png("%s/d06_mando_danado_%d.png" % [dir_cap, get_window().size.x])
	var f_ok := sim.estado_fortificacion()
	var ok := sim.clases_que_han_disparado() == 6 and int(f_ok.nivel_construido) == 3 \
		and str(f_ok.tramos[0].dano_estado) == "desgastado" \
		and str(f_ok.tramos[1].dano_estado) == "critico" \
		and str(f_ok.tramos[2].dano_estado) == "brecha"
	print("Prueba D06 Vista · %d fallos · %s · 6 clases=%d · era=%s" % [0 if ok else 1, str(get_window().size), sim.clases_que_han_disparado(), str(f_ok.era_nombre)])
	get_tree().quit(0 if ok else 1)

func _process(delta: float) -> void:
	if pausa:
		return
	var dt := minf(delta, 0.25) * (0.25 if lenta else 1.0)
	residuo += dt * 60.0
	while residuo >= 1.0 - 1e-8:
		residuo -= 1.0
		sim.avanzar()
	queue_redraw()

func _boton(i: int) -> Rect2:
	# 0..3 = 4 eras; 4 = Simular daño; 5 = Reparar; 6 = Pausa; 7 = Salir
	if i < 4:
		return Rect2(32 + i * 246, 768, 236, 56)
	return Rect2(1036 + (i - 4) * 136, 768, 126, 56)

func _localizar(pos: Vector2) -> int:
	for i in 8:
		if _boton(i).has_point(pos):
			return i
	return -1

func _accion(i: int) -> void:
	if i < 0:
		return
	if i < 4:
		var p: Dictionary = PRESETS_ERA[i]
		sim.cambiar_nivel_construido(int(p.lugares), int(p.rango_pts))
	elif i == 4:
		sim.aplicar_dano_tramo(0, int(round(float(sim.pv_max_tramo) * 0.40)))
		sim.aplicar_dano_tramo(1, int(round(float(sim.pv_max_tramo) * 0.78)))
		sim.aplicar_dano_tramo(2, sim.pv_max_tramo)
	elif i == 5:
		for k in 3:
			sim.tramos[k] = sim.pv_max_tramo
	elif i == 6:
		pausa = not pausa
	elif i == 7:
		if directo:
			get_tree().quit()
		else:
			cerrar.emit()
	queue_redraw()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode >= KEY_1 and e.keycode <= KEY_4:
			_accion(e.keycode - KEY_1)
		elif e.keycode == KEY_D:
			_accion(4)
		elif e.keycode == KEY_F:
			_accion(5)
		elif e.keycode == KEY_SPACE:
			_accion(6)
		elif e.keycode == KEY_L:
			lenta = not lenta
			queue_redraw()
		elif e.keycode == KEY_R:
			sim.reiniciar(sim.lugares, sim.puntos_rango, 406)
			queue_redraw()
		elif e.keycode in [KEY_ESCAPE, KEY_BACKSPACE]:
			_accion(7)
		else:
			return
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion:
		foco = _localizar(e.position)
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if foco >= 0 else CURSOR_ARROW
		queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_accion(_localizar(e.position))
		get_viewport().set_input_as_handled()

func _texto(f: Font, s: String, x: float, y: float, tam: int, c: Color, w: float, centrar := false) -> void:
	while tam > 11 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > w:
		tam -= 1
	draw_string(f, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT, w, tam, c)

func _dibujar_tramo(idx: int, era: Dictionary, info: Dictionary) -> void:
	var y: float = Defensa.TRAMOS_Y[idx]
	var x := Defensa.MURO_X + float(idx) * 26.0
	var nivel: int = int(era.nivel)
	var est: String = str(info.dano_estado)
	var salud: float = float(int(info.pv)) / float(maxi(1, int(info.pv_max)))
	var golpe_edad: float = float(sim.paso - sim.golpes_tramo[idx]) / 60.0
	var golpe := maxf(0.0, 1.0 - golpe_edad * 6.0) if golpe_edad < 0.16 else 0.0
	var tam := Vector2(104.0 + float(idx) * 14.0, 82.0 + float(idx) * 10.0)
	var pie := Vector2(x, y + 18.0)

	# Sombra anclada al suelo
	draw_set_transform(pie, 0.0, Vector2(1.0, 0.16))
	draw_circle(Vector2.ZERO, tam.x * 0.52, Color("0509129c"))
	draw_set_transform_matrix(Transform2D.IDENTITY)

	# Sprite pixel art real de la era construida (Refugio -> Puesto avanzado -> Operaciones -> Mando)
	var alto := Parapeto.pintar_era(self, pie - Vector2(5.0, 1.5) * golpe, tam, salud, false, nivel, golpe)

	# Etiqueta tramo + barra de PV (a la derecha del tramo, sin solapar)
	var bx := pie.x + tam.x * 0.5 + 8.0
	var by := pie.y - maxf(alto, 42.0) * 0.65 - 16.0
	draw_rect(Rect2(bx, by, 114, 32), Color("0a1420cc"))
	draw_rect(Rect2(bx + 6, by + 20, 102, 8), TINTA)
	var col_bar := Color("79f2ba") if est == "intacto" else (ORO if est == "desgastado" else Color("ff5c47"))
	draw_rect(Rect2(bx + 7, by + 21, 100.0 * salud, 6), col_bar)
	_texto(M, "0%d · %d/%d" % [idx + 1, int(info.pv), int(info.pv_max)], bx + 4, by + 15, 14, CREMA, 106, true)
	if est == "brecha":
		_texto(M, "BRECHA", pie.x - 42, pie.y - 34, 15, Color("ff6a55"), 84, true)

func _draw() -> void:
	var fort := sim.estado_fortificacion()
	var era := Mando.era_por_lugares(sim.lugares)
	var rango := sim.estado_rango()
	var acento: Color = era.color_acento
	var panel_c: Color = era.color_panel

	draw_rect(Rect2(0, 0, 1600, 900), panel_c)
	# Cabecera adaptada a la era (Refugio -> Mando) y rango del jugador (Recluta -> General)
	draw_rect(Rect2(0, 0, 1600, 114), panel_c.darkened(0.25))
	draw_rect(Rect2(0, 110, 1600, 4), acento)
	_texto(T, "%s · %d/24 lugares" % [str(era.nombre), sim.lugares], 32, 62, 52, CREMA, 580)
	_texto(M, "Fortificación construida: %s  (Niv. %d · %d PV/tramo)" % [str(era.material), int(era.nivel) + 1, sim.pv_max_tramo], 34, 96, 19, acento, 760)

	# Tarjeta de Rango (explica el siguiente ascenso)
	var r_box := Rect2(812, 14, 756, 86)
	draw_rect(r_box, panel_c.lightened(0.08))
	draw_rect(r_box, acento, false, 2.0)
	_texto(T, "[%s] %s" % [str(rango.insignia), str(rango.nombre)], r_box.position.x + 16, r_box.position.y + 44, 38, acento, 250)
	_texto(M, "%d pts  ·  %s" % [int(rango.puntos), str(rango.explicacion)], r_box.position.x + 274, r_box.position.y + 34, 17, CREMA, 468)
	_texto(M, "6 CLASES ACTIVAS · Tiros %d · Bajas %d · Daño %d" % [sim.disparos, sim.bajas, sim.dano_total], r_box.position.x + 274, r_box.position.y + 68, 17, SUAVE, 468)

	# Escenario de batalla
	draw_texture_rect_region(Fondo, Rect2(0, 114, 1600, 310), Rect2(0, 0, 1536, 335), Color("a9b5c4"))
	draw_rect(Rect2(0, 412, 1600, 326), Color("3c312d"))
	for k in 3:
		draw_line(Vector2(0, Defensa.TRAMOS_Y[k] + 22), Vector2(1600, Defensa.TRAMOS_Y[k] + 22), Color("ffffff16"), 2.0)
	draw_rect(Rect2(0, 114, 1600, 624), Color("07122026"))

	# Dibujar tramos evolutivos (separando nivel construido vs daño actual)
	for i in 3:
		_dibujar_tramo(i, era, fort.tramos[i])

	# Dibujar los 6 defensores articulados y los enemigos ordenados por Y
	var t := float(sim.paso) / 60.0
	var entes := []
	for d in sim.defensores:
		entes.append({"y": float(d.y), "tipo": "def", "ref": d})
	for e in sim.enemigos:
		entes.append({"y": float(e.y), "tipo": "ene", "ref": e})
	entes.sort_custom(func(a, b): return float(a.y) < float(b.y))

	for item in entes:
		if item.tipo == "def":
			var d: Dictionary = item.ref
			var h: int = int(d.h)
			var pie := Vector2(float(d.x), float(d.y))
			draw_set_transform(pie, 0.0, Vector2(1.0, 0.14))
			draw_circle(Vector2.ZERO, 44.0, Color("030913a8"))
			draw_set_transform_matrix(Transform2D.IDENTITY)
			actor.encare = 0.0
			actor.colocar(self, pie, 0.34, Color.WHITE)
			actor.preparar(h, t + float(h) * 0.21, float(sim.paso - int(d.ultimo)) / 60.0, bool(d.recargando), C.RECARGA[h] / 60.0, 0.0)
			actor.pintar(h)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			var lx: float = pie.x - 160.0 if h in [1, 4, 5] else pie.x - 64.0
			var ly: float = pie.y - 44.0 if h in [1, 4, 5] else pie.y + 18.0
			if h in [2, 3]:
				ly = pie.y - 122.0
			draw_rect(Rect2(lx - 4, ly - 15, 138, 20), Color("0a1420cc"))
			_texto(M, C.NOMBRES[h], lx, ly, 14, C.TONOS[h], 130, true)
		else:
			var e: Dictionary = item.ref
			var et: int = int(e.tipo)
			var s := 0.34 if et == 2 else (0.27 if et == 1 else 0.30)
			var fin := float(sim.paso - int(e.caido)) / 60.0 if int(e.vida) == 0 else -1.0
			var golpe := float(sim.paso - int(e.herido)) / 60.0
			var pie := Vector2(float(e.x), float(e.y))
			var luz := Color("bac6ef") if et == 2 else Color.WHITE
			if golpe < 0.12:
				luz = Color(1.65, 1.3, 1.15)
			luz.a = 1.0 - smoothstep(0.75, 1.15, fin)
			infectado.colocar(self, pie, s, luz)
			infectado.p.caminante(t, int(e.id), float(e.dist) / 60.0, float(e.x) <= Defensa.MURO_X + 38.0, 3.0, 0.0, golpe, fin, et == 1)
			infectado.zombie(et == 1)
			if et == 2:
				infectado.coraza()
			draw_set_transform_matrix(Transform2D.IDENTITY)
			if int(e.vida) > 0:
				var by := pie.y - s * 490.0 - 12.0
				draw_rect(Rect2(pie.x - 24, by, 48, 6), TINTA)
				draw_rect(Rect2(pie.x - 23, by + 1, 46.0 * float(int(e.vida)) / float(maxi(1, int(e.vida_max))), 4), [Color("f1bc72"), Color("fa7053"), Color("89ceff")][et])

	# Proyectiles e impactos
	for v in sim.vuelos:
		var a: Vector2 = v.origen
		var b: Vector2 = v.destino
		var f := float(sim.paso - int(v.inicio)) / float(maxi(1, int(v.fin) - int(v.inicio)))
		var pos := a.lerp(b, clampf(f, 0.0, 1.0))
		var dir := a.direction_to(b)
		var vcol: Color = v.tono
		if int(v.h) == 5:
			pos.y -= sin(f * PI) * 62.0
			draw_circle(pos, 7.0, vcol)
		else:
			draw_line(pos - dir * 24.0, pos, vcol, 4.0)
		draw_circle(pos, 3.0, CREMA)
	for imp in sim.impactos:
		var f := float(sim.paso - int(imp.paso)) / 30.0
		var pos: Vector2 = imp.destino
		var icol: Color = imp.tono
		if int(imp.h) == 5:
			draw_circle(pos, 58.0 * sqrt(f), Color(1.0, 0.52, 0.14, 0.45 * (1.0 - f)))
		else:
			draw_arc(pos, 14.0 + 18.0 * f, 0.0, TAU, 16, Color(icol, 1.0 - f), 3.0)

	# Barra inferior de controles
	draw_rect(Rect2(0, 742, 1600, 158), panel_c.darkened(0.3))
	draw_rect(Rect2(0, 742, 1600, 3), acento)
	var etiquetas := ["1 · Refugio", "2 · Puesto av.", "3 · Operaciones", "4 · Mando", "Daño (D)", "Reparar (F)", "Seguir" if pausa else "Pausa", "Salir" if directo else "Inicio"]
	for i in 8:
		var r := _boton(i)
		var act := (i < 4 and i == int(era.nivel)) or (i == 6 and pausa)
		draw_rect(r, acento if act else (Color("344b5e") if foco == i else Color("1d3042")))
		if foco == i:
			draw_rect(r, CREMA, false, 2.0)
		_texto(B, etiquetas[i], r.position.x + 6, r.position.y + 37, 22, TINTA if act else CREMA, r.size.x - 12, true)
	_texto(M, "1–4 Cambiar nivel construido (Refugio → Mando)  ·  D Simular daño actual  ·  F Reparar  ·  ESPACIO Pausa  ·  R Reiniciar", 26, 868, 20, SUAVE, 1548, true)

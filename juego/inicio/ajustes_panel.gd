extends Control
## F02 · Menú de Ajustes con 3 pestañas: Audio, Pantalla y Accesibilidad, y Perfiles.
## Totalmente accesible con ratón y teclado (1-3 pestañas, Esc cerrar).

signal cerrar
signal ajustes_cambiados
signal perfil_cambiado(perfil_id: String)

const Ajustes := preload("res://datos/ajustes.gd")
const UiEra := preload("res://vista/ui_era.gd")
const Sonido := preload("res://vista/sonido_duelo.gd")
const Musica := preload("res://vista/musica.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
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

const TABS := ["1 · Audio", "2 · Pantalla y Acces.", "3 · Perfiles"]
const PANEL_RECT := Rect2(220, 86, 1160, 728)

var permitir_perfiles: bool = true
var tema_actual: String = "campamento"
var tab: int = 0
var _hover := Vector2(-1, -1)
var _aviso: String = ""
var _confirm_reiniciar: String = ""
var _sonido_prueba: Node = null
var _botones: Array[Dictionary] = []

func _ready() -> void:
	name = "AjustesPanel"
	position = Vector2.ZERO
	size = Vector2(1600, 900)
	z_index = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sonido_prueba = Sonido.new()
	add_child(_sonido_prueba)
	queue_redraw()

func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar: bool = false) -> void:
	var s: int = tam
	if w > 0.0:
		while s > 11 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
			s -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)

func _reg(id: String, r: Rect2) -> void:
	_botones.append({"id": id, "rect": r})

func _draw() -> void:
	_botones.clear()
	draw_rect(Rect2(0, 0, 1600, 900), Color("040a12d8"))
	UiEra.panel(self, PANEL_RECT, 1, UiEra.PRINCIPAL, 12.0)

	# Cabecera
	_texto("AJUSTES", 260, 144, 52, ORO, TITULO, 420)
	_texto("Audio · Pantalla · Accesibilidad · Perfiles", 420, 140, 18, NUBE, MONO, 680)
	var r_cerrar := Rect2(1196, 108, 148, 46)
	var h_cerrar := r_cerrar.has_point(_hover)
	draw_rect(r_cerrar, Color("2e4459") if h_cerrar else AZUL)
	draw_rect(r_cerrar, ORO if h_cerrar else BORDE, false, 2.0)
	_texto("Cerrar (Esc)", r_cerrar.position.x + 6, r_cerrar.position.y + 30, 18, PAPEL, TEXTO, r_cerrar.size.x - 12, true)
	_reg("cerrar", r_cerrar)

	# Pestañas
	for i in TABS.size():
		var rt := Rect2(260 + i * 364, 174, 348, 48)
		var act := tab == i
		var hov := rt.has_point(_hover)
		draw_rect(rt, ORO if act else (Color("243c52") if hov else AZUL))
		draw_rect(rt, PAPEL if act else (ORO if hov else BORDE), false, 2.0)
		_texto(TABS[i], rt.position.x + 8, rt.position.y + 32, 22, NEGRO if act else PAPEL, TEXTO, rt.size.x - 16, true)
		_reg("tab_%d" % i, rt)

	match tab:
		0:
			_dibujar_audio()
		1:
			_dibujar_pantalla()
		2:
			_dibujar_perfiles()

	# Pie con aviso
	draw_rect(Rect2(260, 744, 1080, 2), BORDE)
	var pie: String = _aviso if not _aviso.is_empty() else "Los cambios se guardan automáticamente · Teclas 1–3 pestañas · Esc cerrar"
	var col_pie: Color = VERDE if not _aviso.is_empty() else NUBE
	_texto(pie, 260, 782, 18, col_pie, MONO, 1080)

func _dibujar_barra_volumen(clave: String, etiqueta: String, y: float, valor: int, extra: String = "") -> void:
	var r_box := Rect2(260, y, 1080, 82)
	UiEra.panel(self, r_box, 1, UiEra.SECUNDARIA, 8.0)
	_texto(etiqueta, 286, y + 36, 26, PAPEL, TITULO, 300)
	if not extra.is_empty():
		_texto(extra, 286, y + 64, 14, NUBE, MONO, 320)

	var r_menos := Rect2(600, y + 20, 48, 42)
	var r_bar := Rect2(660, y + 24, 460, 34)
	var r_mas := Rect2(1132, y + 20, 48, 42)

	draw_rect(r_menos, Color("243c52") if r_menos.has_point(_hover) else AZUL)
	draw_rect(r_menos, ORO if r_menos.has_point(_hover) else BORDE, false, 1.5)
	_texto("−", r_menos.position.x, r_menos.position.y + 30, 28, PAPEL, MONO, r_menos.size.x, true)
	_reg("dec_" + clave, r_menos)

	draw_rect(r_bar, Color("0b1520"))
	draw_rect(r_bar, BORDE, false, 1.5)
	var fill_w: float = (r_bar.size.x - 6.0) * clampf(float(valor) / 100.0, 0.0, 1.0)
	draw_rect(Rect2(r_bar.position.x + 3.0, r_bar.position.y + 3.0, fill_w, r_bar.size.y - 6.0), CIELO if clave == "vol_musica" else (VERDE if clave == "vol_sfx" else ORO))
	_reg("bar_" + clave, r_bar)

	draw_rect(r_mas, Color("243c52") if r_mas.has_point(_hover) else AZUL)
	draw_rect(r_mas, ORO if r_mas.has_point(_hover) else BORDE, false, 1.5)
	_texto("+", r_mas.position.x, r_mas.position.y + 30, 28, PAPEL, MONO, r_mas.size.x, true)
	_reg("inc_" + clave, r_mas)

	_texto("%d %%" % valor, 1196, y + 50, 28, PAPEL, MONO, 120, true)

func _dibujar_audio() -> void:
	var sil: bool = bool(Ajustes.datos.get("silencio", true))
	var r_sil := Rect2(260, 250, 480, 62)
	draw_rect(r_sil, Color("3c2020") if sil else Color("173a2f"))
	draw_rect(r_sil, ROJO if sil else VERDE, false, 2.0)
	_texto("SILENCIO TOTAL: %s   (F10)" % ("SÍ" if sil else "NO"), r_sil.position.x + 12, r_sil.position.y + 40, 22, ROJO if sil else VERDE, TEXTO, r_sil.size.x - 24, true)
	_reg("toggle_silencio", r_sil)

	var r_test := Rect2(764, 250, 260, 62)
	draw_rect(r_test, Color("243c52") if r_test.has_point(_hover) else AZUL)
	draw_rect(r_test, ORO if r_test.has_point(_hover) else CIELO, false, 2.0)
	_texto("Probar SFX", r_test.position.x + 8, r_test.position.y + 40, 22, PAPEL, TEXTO, r_test.size.x - 16, true)
	_reg("test_sfx", r_test)

	var r_tema := Rect2(1044, 250, 296, 62)
	draw_rect(r_tema, Color("102030"))
	draw_rect(r_tema, BORDE, false, 1.5)
	_texto("MÚSICA ACTUAL", r_tema.position.x + 12, r_tema.position.y + 23, 13, CIELO, MONO, r_tema.size.x - 24)
	_texto(Musica.nombre_tema(tema_actual), r_tema.position.x + 12, r_tema.position.y + 48, 17, PAPEL, TEXTO, r_tema.size.x - 24)

	_dibujar_barra_volumen("vol_general", "Volumen general", 344, int(Ajustes.datos.get("vol_general", 25)), "Bus Master (límite -10 dB)")
	_dibujar_barra_volumen("vol_musica", "Música", 448, int(Ajustes.datos.get("vol_musica", 45)), "Temas por región y jefe")
	_dibujar_barra_volumen("vol_sfx", "Efectos (SFX)", 552, int(Ajustes.datos.get("vol_sfx", 75)), "Armas, impactos e interfaz")

	_texto("La sesión arranca en silencio hasta que activas el sonido con F10 o el botón superior.", 260, 686, 17, NUBE, TEXTO, 1080)
	_texto("Al perder el foco de la ventana, el juego se silencia automáticamente.", 260, 714, 16, NUBE, TEXTO, 1080)

func _dibujar_pantalla() -> void:
	# Modo ventana / Pantalla completa
	var full: bool = bool(Ajustes.datos.get("pantalla_completa", false))
	var r_win := Rect2(260, 258, 524, 68)
	var r_full := Rect2(816, 258, 524, 68)
	draw_rect(r_win, ORO if not full else AZUL)
	draw_rect(r_win, PAPEL if not full else BORDE, false, 2.0)
	_texto("Modo Ventana", r_win.position.x + 10, r_win.position.y + 42, 24, NEGRO if not full else PAPEL, TEXTO, r_win.size.x - 20, true)
	_reg("modo_ventana", r_win)

	draw_rect(r_full, ORO if full else AZUL)
	draw_rect(r_full, PAPEL if full else BORDE, false, 2.0)
	_texto("Pantalla completa  (F11)", r_full.position.x + 10, r_full.position.y + 42, 24, NEGRO if full else PAPEL, TEXTO, r_full.size.x - 20, true)
	_reg("modo_full", r_full)

	# Resolución en modo ventana
	_texto("RESOLUCIÓN DE VENTANA (SE AJUSTA AL MONITOR SI ES MENOR)", 260, 368, 16, CIELO, MONO, 1080)
	var res_act: String = str(Ajustes.datos.get("resolucion", "1280x720"))
	for i in Ajustes.RESOLUCIONES.size():
		var clave: String = Ajustes.RESOLUCIONES[i]
		var rr := Rect2(260 + i * 366, 384, 348, 66)
		var act := res_act == clave
		draw_rect(rr, CIELO if act else (Color("243c52") if rr.has_point(_hover) else AZUL))
		draw_rect(rr, PAPEL if act else BORDE, false, 2.0)
		_texto(str(Ajustes.ETIQUETAS_RES[clave]), rr.position.x + 10, rr.position.y + 41, 21, NEGRO if act else PAPEL, MONO, rr.size.x - 20, true)
		_reg("res_" + clave, rr)

	# Accesibilidad y calidad gráfica (F02 + F03)
	_texto("ACCESIBILIDAD, COMODIDAD Y CALIDAD", 260, 488, 16, VERDE, MONO, 1080)
	var vib: bool = bool(Ajustes.datos.get("vibracion", true))
	var r_vib := Rect2(260, 502, 1080, 68)
	UiEra.panel(self, r_vib, 1, UiEra.ACTIVA if vib else UiEra.SECUNDARIA, 8.0)
	_texto("Vibración de cámara (sacudidas)", 288, 532, 24, PAPEL, TITULO, 660)
	_texto("Quita sacudidas de impactos, saltos y explosiones sin ocultar efectos.", 288, 556, 15, NUBE, TEXTO, 740)
	var b_vib := Rect2(1110, 516, 200, 40)
	draw_rect(b_vib, VERDE if vib else Color("2a2222"))
	draw_rect(b_vib, PAPEL if vib else BORDE, false, 1.5)
	_texto("ACTIVADA" if vib else "DESACTIVADA", b_vib.position.x + 6, b_vib.position.y + 27, 17, NEGRO if vib else NUBE, MONO, b_vib.size.x - 12, true)
	_reg("toggle_vib", r_vib)

	var red: bool = bool(Ajustes.datos.get("movimiento_reducido", false))
	var r_red := Rect2(260, 582, 1080, 68)
	UiEra.panel(self, r_red, 1, UiEra.ACTIVA if red else UiEra.SECUNDARIA, 8.0)
	_texto("Movimiento reducido  (M)", 288, 612, 24, PAPEL, TITULO, 660)
	_texto("Fija la cámara, atenúa destellos/partículas y acelera la persiana de sellado.", 288, 636, 15, NUBE, TEXTO, 740)
	var b_red := Rect2(1110, 596, 200, 40)
	draw_rect(b_red, VERDE if red else Color("2a2222"))
	draw_rect(b_red, PAPEL if red else BORDE, false, 1.5)
	_texto("ACTIVADO" if red else "DESACTIVADO", b_red.position.x + 6, b_red.position.y + 27, 17, NEGRO if red else NUBE, MONO, b_red.size.x - 12, true)
	_reg("toggle_red", r_red)

	var gb: bool = bool(Ajustes.datos.get("graficos_bajos", false))
	var r_gb := Rect2(260, 662, 1080, 68)
	UiEra.panel(self, r_gb, 1, UiEra.ACTIVA if gb else UiEra.SECUNDARIA, 8.0)
	_texto("Calidad de efectos en batalla", 288, 692, 24, PAPEL, TITULO, 660)
	_texto("En BAJA reduce chispas, manchas y partículas para equipos modestos (24M).", 288, 716, 15, NUBE, TEXTO, 740)
	var b_gb := Rect2(1110, 676, 200, 40)
	draw_rect(b_gb, CIELO if gb else Color("1c3144"))
	draw_rect(b_gb, PAPEL if gb else BORDE, false, 1.5)
	_texto("BAJA" if gb else "NORMAL", b_gb.position.x + 6, b_gb.position.y + 27, 17, NEGRO if gb else PAPEL, MONO, b_gb.size.x - 12, true)
	_reg("toggle_gb", r_gb)

func _dibujar_perfiles() -> void:
	var activo: String = Ajustes.perfil_activo()
	var nota: String = "Puedes cambiar, duplicar o reiniciar ranuras aquí. Todo reinicio crea copia .respaldo-anterior." if permitir_perfiles else "Vuelve a la portada para cambiar o reiniciar de perfil."
	_texto(nota, 260, 266, 17, NUBE if permitir_perfiles else ORO, TEXTO, 1080)

	for i in Ajustes.PERFILES.size():
		var pid: String = Ajustes.PERFILES[i]
		var info: Dictionary = Ajustes.resumen_perfil(pid)
		var es_act := pid == activo
		var ry: float = 294.0 + float(i) * 142.0
		var r_card := Rect2(260, ry, 1080, 124)
		UiEra.panel(self, r_card, 1, UiEra.ACTIVA if es_act else UiEra.SECUNDARIA, 10.0)
		var col_t: Color = ORO if es_act else PAPEL
		_texto(str(info.nombre), 288, ry + 38, 28, col_t, TITULO, 420)
		if es_act:
			var r_badge := Rect2(560, ry + 16, 112, 26)
			draw_rect(r_badge, VERDE)
			_texto("ACTIVO", r_badge.position.x + 4, r_badge.position.y + 19, 14, NEGRO, MONO, r_badge.size.x - 8, true)
		_texto(str(info.titulo), 288, ry + 72, 22, CIELO if not bool(info.vacio) else NUBE, MONO, 500)
		_texto(str(info.detalle), 288, ry + 102, 16, NUBE, TEXTO, 520)

		if not permitir_perfiles:
			continue
		# Botón Usar
		var r_usar := Rect2(820, ry + 38, 152, 48)
		draw_rect(r_usar, VERDE if es_act else (Color("2b4a62") if r_usar.has_point(_hover) else AZUL))
		draw_rect(r_usar, PAPEL if es_act else BORDE, false, 1.5)
		_texto("En uso" if es_act else "Usar", r_usar.position.x + 6, r_usar.position.y + 31, 19, NEGRO if es_act else PAPEL, TEXTO, r_usar.size.x - 12, true)
		if not es_act:
			_reg("usar_" + pid, r_usar)

		# Botón Duplicar (solo si no está vacío y existe alguna ranura vacía)
		var hay_hueco: bool = not _primer_perfil_vacio().is_empty()
		var puede_dup: bool = not bool(info.vacio) and not bool(info.bloqueado) and hay_hueco
		var r_dup := Rect2(986, ry + 38, 152, 48)
		draw_rect(r_dup, (Color("2b4a62") if r_dup.has_point(_hover) else AZUL) if puede_dup else Color("121f2b"))
		draw_rect(r_dup, CIELO if puede_dup else BORDE, false, 1.5)
		_texto("Duplicar", r_dup.position.x + 6, r_dup.position.y + 31, 19, PAPEL if puede_dup else NUBE, TEXTO, r_dup.size.x - 12, true)
		if puede_dup:
			_reg("dup_" + pid, r_dup)

		# Botón Reiniciar (confirmación en dos clics)
		var puede_rei: bool = not bool(info.vacio)
		var armando: bool = _confirm_reiniciar == pid
		var r_rei := Rect2(1152, ry + 38, 162, 48)
		draw_rect(r_rei, ROJO if armando else ((Color("482222") if r_rei.has_point(_hover) else Color("2c1a1c")) if puede_rei else Color("121f2b")))
		draw_rect(r_rei, PAPEL if armando else (ROJO if puede_rei else BORDE), false, 1.5)
		_texto("¿Confirmar?" if armando else "Reiniciar", r_rei.position.x + 6, r_rei.position.y + 31, 18, NEGRO if armando else (ROJO if puede_rei else NUBE), TEXTO, r_rei.size.x - 12, true)
		if puede_rei:
			_reg("rei_" + pid, r_rei)

func _primer_perfil_vacio() -> String:
	for pid in Ajustes.PERFILES:
		var info: Dictionary = Ajustes.resumen_perfil(pid)
		if bool(info.vacio):
			return pid
	return ""

func _ajustar_volumen(clave: String, nuevo_val: int) -> void:
	var v: int = clampi(nuevo_val, 0, 100)
	Ajustes.fijar(clave, v, false)
	if clave == "vol_general" and v > 0 and bool(Ajustes.datos.get("silencio", true)):
		Ajustes.fijar("silencio", false, false)
	Ajustes.guardar()
	Ajustes.aplicar_audio(true)
	ajustes_cambiados.emit()
	queue_redraw()

func _accion(id: String, pos: Vector2) -> void:
	if id == "cerrar":
		cerrar.emit()
		return
	if id.begins_with("tab_"):
		tab = clampi(int(id.substr(4)), 0, 2)
		_confirm_reiniciar = ""
		_aviso = ""
		queue_redraw()
		return
	if id == "toggle_silencio":
		var nuevo: bool = not bool(Ajustes.datos.get("silencio", true))
		Ajustes.fijar("silencio", nuevo, true)
		Ajustes.aplicar_audio(true)
		_aviso = "Audio silenciado." if nuevo else "Audio activado."
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id == "test_sfx":
		if bool(Ajustes.datos.get("silencio", true)):
			Ajustes.fijar("silencio", false, true)
			Ajustes.aplicar_audio(true)
			ajustes_cambiados.emit()
		if _sonido_prueba != null and _sonido_prueba.has_method("tocar_ui"):
			_sonido_prueba.tocar_ui("compra")
		_aviso = "Efecto de prueba reproducido (bus SFX)."
		queue_redraw()
		return
	if id.begins_with("dec_"):
		var k: String = id.substr(4)
		_ajustar_volumen(k, int(Ajustes.datos.get(k, 50)) - 5)
		return
	if id.begins_with("inc_"):
		var k: String = id.substr(4)
		_ajustar_volumen(k, int(Ajustes.datos.get(k, 50)) + 5)
		return
	if id.begins_with("bar_"):
		var k: String = id.substr(4)
		var pct: float = clampf((pos.x - 660.0) / 460.0, 0.0, 1.0)
		var step5: int = int(round(pct * 20.0)) * 5
		_ajustar_volumen(k, step5)
		return
	if id == "modo_ventana":
		Ajustes.fijar("pantalla_completa", false, true)
		Ajustes.aplicar_pantalla(get_window())
		_aviso = "Modo ventana aplicado (%s)." % str(Ajustes.datos.get("resolucion", "1280x720"))
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id == "modo_full":
		Ajustes.fijar("pantalla_completa", true, true)
		Ajustes.aplicar_pantalla(get_window())
		_aviso = "Pantalla completa activada."
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id.begins_with("res_"):
		var clave: String = id.substr(4)
		Ajustes.fijar("resolucion", clave, false)
		Ajustes.fijar("pantalla_completa", false, true)
		Ajustes.aplicar_pantalla(get_window())
		_aviso = "Resolución cambiada a %s." % str(Ajustes.ETIQUETAS_RES.get(clave, clave))
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id == "toggle_vib":
		var nv: bool = not bool(Ajustes.datos.get("vibracion", true))
		Ajustes.fijar("vibracion", nv, true)
		_aviso = "Vibración de cámara activada." if nv else "Vibración de cámara desactivada."
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id == "toggle_red":
		var nr: bool = not bool(Ajustes.datos.get("movimiento_reducido", false))
		Ajustes.fijar("movimiento_reducido", nr, true)
		_aviso = "Movimiento reducido activado." if nr else "Movimiento reducido desactivado."
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id == "toggle_gb":
		var ng: bool = not bool(Ajustes.datos.get("graficos_bajos", false))
		Ajustes.fijar("graficos_bajos", ng, true)
		_aviso = "Calidad de efectos: BAJA (ideal para equipos modestos)." if ng else "Calidad de efectos: NORMAL."
		ajustes_cambiados.emit()
		queue_redraw()
		return
	if id.begins_with("usar_"):
		var pid: String = id.substr(5)
		Ajustes.fijar("perfil_activo", pid, true)
		_confirm_reiniciar = ""
		_aviso = "Perfil activo: %s." % str(Ajustes.NOMBRES_PERFIL.get(pid, pid))
		perfil_cambiado.emit(pid)
		queue_redraw()
		return
	if id.begins_with("dup_"):
		var orig: String = id.substr(4)
		var dest: String = _primer_perfil_vacio()
		var r: Dictionary = Ajustes.duplicar_perfil(orig, dest)
		_aviso = str(r.get("motivo", ""))
		_confirm_reiniciar = ""
		queue_redraw()
		return
	if id.begins_with("rei_"):
		var pid: String = id.substr(4)
		if _confirm_reiniciar != pid:
			_confirm_reiniciar = pid
			_aviso = "Pulsa otra vez '¿Confirmar?' para reiniciar %s (se guarda respaldo)." % str(Ajustes.NOMBRES_PERFIL.get(pid, pid))
			queue_redraw()
			return
		var r2: Dictionary = Ajustes.reiniciar_perfil(pid)
		_confirm_reiniciar = ""
		_aviso = str(r2.get("motivo", ""))
		if bool(r2.get("ok", false)) and pid == Ajustes.perfil_activo():
			perfil_cambiado.emit(pid)
		queue_redraw()
		return

func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_F9]:
			cerrar.emit()
			get_viewport().set_input_as_handled()
			return
		if e.keycode >= KEY_1 and e.keycode <= KEY_3:
			tab = e.keycode - KEY_1
			_confirm_reiniciar = ""
			_aviso = ""
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if e.keycode == KEY_F10:
			_accion("toggle_silencio", Vector2.ZERO)
			get_viewport().set_input_as_handled()
			return
		return
	if e is InputEventMouseMotion:
		_hover = get_local_mouse_position()
		var sobre: bool = false
		for b in _botones:
			if b.rect.has_point(_hover):
				sobre = true
				break
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if sobre else Input.CURSOR_ARROW)
		queue_redraw()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = get_local_mouse_position()
		for b in _botones:
			if b.rect.has_point(pos):
				_accion(str(b.id), pos)
				get_viewport().set_input_as_handled()
				return
		_confirm_reiniciar = ""
		queue_redraw()
		get_viewport().set_input_as_handled()

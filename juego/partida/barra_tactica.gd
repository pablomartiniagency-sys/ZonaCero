extends Control
## Barra táctica inferior de combate con dos pestañas: [Unidades] y [Defensas].
## - En Unidades muestra exclusivamente las clases ya descubiertas (retrato, precio, desplegados,
##   motivo exacto si está bloqueado y botón Auto solo monedas), más un acceso con candado si hay
##   componentes listos para descubrir la siguiente clase (sin revelar identidad).
## - En Defensas ofrece Reparar barricada (15 m) y deja preparadas las ranuras de futuras defensas
##   de campo (Pinchos, Minas, Picadora).

const Eq := preload("res://datos/equipo.gd")
const Desc := preload("res://simulacion/descubrimiento.gd")
const Talentos := preload("res://datos/voluntario.gd")
const Iconos := preload("res://partida/iconos.gd")
const Parapeto := preload("res://vista/parapeto.gd")
const RETRATOS := preload("res://arte/equipo.png")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const NEGRO := Color("0b1724")
const FONDO := Color("0e1e2df2")
const TARJETA := Color("132638")
const TARJETA_OK := Color("183446")
const TARJETA_OFF := Color("101b27")
const BORDE := Color("3b576d")
const ORO := Color("ffbf51")
const VERDE := Color("7fe8b8")
const CIELO := Color("7ad7ff")
const ROJO := Color("ff7f6a")
const PAPEL := Color("fff3dc")
const NUBE := Color("a8bfce")

const ZONA := Rect2(436, 712, 732, 176)
const R_TAB_UNI := Rect2(436, 712, 178, 30)
const R_TAB_DEF := Rect2(622, 712, 178, 30)
const R_CUERPO := Rect2(436, 746, 732, 142)

const ROLES_CORTOS := {
	"voluntario": "Fuego equilibrado",
	"exploradora": "Caza corredores",
	"cazador": "Abanico 5 postas",
	"soldado": "Ráfagas de 3",
	"francotiradora": "Rompe blindados",
	"comando": "Granadas en área",
}

const DEFENSAS_FUTURAS := [
	{"nombre": "Pinchos", "sub": "Daño al frente", "tag": "Próximamente"},
	{"nombre": "Minas", "sub": "Explosión zona", "tag": "Próximamente"},
	{"nombre": "Picadora", "sub": "Defensa pesada", "tag": "Próximamente"},
]

signal reclutar_clase(clase: String)
signal alternar_auto(clase: String)
signal reparar_barricada
signal abrir_descubrimiento
signal cambio_tab(nuevo: int)

var tab := 0 # 0 = Unidades, 1 = Defensas
var _estado: Dictionary = {}
var _ejercito: Dictionary = {}
var _hover := Vector2(-1, -1)

func _ready() -> void:
	name = "BarraTactica"
	position = Vector2.ZERO
	size = Vector2(1600, 900)
	z_index = 3
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func actualizar(estado: Dictionary, est_ejercito: Dictionary) -> void:
	_estado = estado
	_ejercito = est_ejercito
	queue_redraw()

func cambiar_tab(nuevo: int) -> void:
	tab = clampi(nuevo, 0, 1)
	cambio_tab.emit(tab)
	queue_redraw()

func _tiene_dano_reparable() -> bool:
	if _estado.is_empty() or not _estado.has("tramos"):
		return false
	var res: int = int(_estado.get("resistencia", 14))
	for pv in _estado.tramos:
		if int(pv) > 0 and int(pv) < res:
			return true
	return false

func _recuperable_barricada() -> int:
	if _estado.is_empty() or not _estado.has("tramos"):
		return 0
	var res: int = int(_estado.get("resistencia", 14))
	var cura: int = 12 if "taller" in _estado.get("base", []) else 8
	var total := 0
	for pv in _estado.tramos:
		var v: int = int(pv)
		if v > 0 and v < res:
			total += mini(cura, res - v)
	return total

func _tarjetas_unidades() -> Array:
	var out := []
	if _ejercito.is_empty():
		return out
	var conocidas: Array = _ejercito.get("conocidas", ["voluntario"])
	for c in conocidas:
		out.append({"tipo": "clase", "clase": str(c)})
	# Si el jugador ya tiene componentes para descubrir la siguiente clase, ofrecer tarjeta misteriosa (sin spoilers)
	var panel_c: Array = _ejercito.get("panel_clases", [])
	var comp: int = int(_ejercito.get("componentes", 0))
	for item in panel_c:
		if bool(item.get("oculta", false)) and bool(item.get("descubrible", false)):
			var coste_c: int = int(item.get("coste_componentes", 99))
			if comp >= coste_c:
				out.append({"tipo": "descubrir", "indice": int(item.get("indice", 1)), "coste": coste_c})
			break
	return out

func _rect_tarjeta(idx: int, total: int) -> Rect2:
	var n := maxi(1, total)
	var gap := 8.0
	var w := minf(360.0, floor((R_CUERPO.size.x - gap * float(n - 1)) / float(n)))
	var x := R_CUERPO.position.x + float(idx) * (w + gap)
	return Rect2(x, R_CUERPO.position.y, w, R_CUERPO.size.y)

## Rectángulo principal de compra del Voluntario (para alinear el botón nativo $Refuerzo sin romper pruebas).
func rect_boton_voluntario() -> Rect2:
	if not visible or tab != 0:
		return Rect2()
	var tarjetas := _tarjetas_unidades()
	if tarjetas.is_empty() or str(tarjetas[0].get("clase", "")) != "voluntario":
		return Rect2()
	var r := _rect_tarjeta(0, tarjetas.size())
	# Dejar la banda superior (y..y+30) libre para el toggle Auto.
	return Rect2(r.position.x + 6.0, r.position.y + 34.0, r.size.x - 12.0, r.size.y - 40.0)

func _input(event: InputEvent) -> void:
	if not visible or _estado.is_empty():
		return
	if event is InputEventMouseMotion:
		_hover = get_local_mouse_position()
		if ZONA.has_point(_hover):
			queue_redraw()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_U:
			cambiar_tab(0)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_B:
			cambiar_tab(1)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = get_local_mouse_position()
		if not ZONA.has_point(pos):
			return
		if R_TAB_UNI.has_point(pos):
			cambiar_tab(0)
			get_viewport().set_input_as_handled()
			return
		if R_TAB_DEF.has_point(pos):
			cambiar_tab(1)
			get_viewport().set_input_as_handled()
			return
		if tab == 0:
			var tarjetas := _tarjetas_unidades()
			for i in tarjetas.size():
				var r := _rect_tarjeta(i, tarjetas.size())
				if not r.has_point(pos):
					continue
				var item: Dictionary = tarjetas[i]
				if str(item.tipo) == "descubrir":
					abrir_descubrimiento.emit()
					get_viewport().set_input_as_handled()
					return
				var cl: String = str(item.clase)
				var r_auto := _rect_auto(r)
				if r_auto.has_point(pos):
					alternar_auto.emit(cl)
					get_viewport().set_input_as_handled()
					return
				# El clic sobre Voluntario lo procesa el botón nativo $Refuerzo si cae en su zona,
				# pero si el usuario pulsa fuera de su zona secundaria también respondemos limpio.
				if cl == "voluntario" and rect_boton_voluntario().has_point(pos):
					return
				reclutar_clase.emit(cl)
				get_viewport().set_input_as_handled()
				return
		else:
			var r_rep := Rect2(R_CUERPO.position.x, R_CUERPO.position.y, 264.0, R_CUERPO.size.y)
			if r_rep.has_point(pos):
				reparar_barricada.emit()
				get_viewport().set_input_as_handled()
				return

func _rect_auto(r: Rect2) -> Rect2:
	var w := 64.0 if r.size.x >= 160.0 else 44.0
	return Rect2(r.position.x + r.size.x - w - 6.0, r.position.y + 6.0, w, 24.0)

func _texto(txt: String, x: float, y: float, tam: int, col: Color, fuente: Font = TEXTO, ancho: float = -1.0, centro: bool = false) -> void:
	var s := tam
	if ancho > 0.0:
		while s > 10 and fuente.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > ancho:
			s -= 1
	draw_string(fuente, Vector2(x, y), txt, HORIZONTAL_ALIGNMENT_CENTER if centro else HORIZONTAL_ALIGNMENT_LEFT, ancho, s, col)

func _retrato(clase_idx: int, rect: Rect2) -> void:
	var tw := float(RETRATOS.get_width()) / 3.0
	var th := float(RETRATOS.get_height()) / 2.0
	var src := Rect2(float(clase_idx % 3) * tw, float(clase_idx / 3) * th, tw, th)
	draw_texture_rect_region(RETRATOS, rect, src, Color.WHITE)
	draw_rect(rect, BORDE, false, 1.5)

func _draw() -> void:
	if not visible or _estado.is_empty() or _ejercito.is_empty():
		return
	var conocidas: Array = _ejercito.get("conocidas", ["voluntario"])
	var danada := _tiene_dano_reparable()

	# Pestaña Unidades
	var u_act := tab == 0
	draw_rect(R_TAB_UNI, ORO if u_act else Color("132434"))
	draw_rect(R_TAB_UNI, PAPEL if u_act else BORDE, false, 2.0)
	_texto("Unidades (%d)  U" % conocidas.size(), R_TAB_UNI.position.x + 6.0, R_TAB_UNI.position.y + 22.0, 17, NEGRO if u_act else PAPEL, TEXTO, R_TAB_UNI.size.x - 12.0, true)

	# Pestaña Defensas (con alerta ámbar si hay daño reparable)
	var d_act := tab == 1
	draw_rect(R_TAB_DEF, CIELO if d_act else (Color("2e2214") if danada else Color("132434")))
	draw_rect(R_TAB_DEF, PAPEL if d_act else (ORO if danada else BORDE), false, 2.0)
	var lbl_def := "Defensas · !  B" if danada and not d_act else "Defensas  B"
	_texto(lbl_def, R_TAB_DEF.position.x + 6.0, R_TAB_DEF.position.y + 22.0, 17, NEGRO if d_act else (ORO if danada else PAPEL), TEXTO, R_TAB_DEF.size.x - 12.0, true)

	# Ayuda contextual arriba a la derecha de las pestañas
	var pista := "¡Barricada dañada! Abre Defensas (B)" if (danada and tab == 0) else ("Recluta con Monedas · E: Mando" if tab == 0 else "Repara aquí · Más defensas pronto")
	_texto(pista, 810.0, 732.0, 14, ORO if (danada and tab == 0) else NUBE, MONO, 356.0)

	if tab == 0:
		_dibujar_unidades()
	else:
		_dibujar_defensas()

func _dibujar_unidades() -> void:
	var tarjetas := _tarjetas_unidades()
	var info_map: Dictionary = _ejercito.get("reclutas_info", {})
	var auto_map: Dictionary = _ejercito.get("auto_reclutar", {})
	var n := tarjetas.size()
	for i in n:
		var r := _rect_tarjeta(i, n)
		var item: Dictionary = tarjetas[i]
		var hov := r.has_point(_hover)
		if str(item.tipo) == "descubrir":
			draw_rect(r, Color("20364a") if hov else Color("15283a"))
			draw_rect(r, ORO, false, 2.5 if hov else 2.0)
			var cx := r.get_center().x
			draw_arc(Vector2(cx, r.position.y + 32.0), 10.0, PI, TAU, 14, ORO, 3.0)
			draw_rect(Rect2(cx - 13.0, r.position.y + 32.0, 26.0, 20.0), Color("293a4b"))
			draw_rect(Rect2(cx - 13.0, r.position.y + 32.0, 26.0, 20.0), ORO, false, 2.0)
			_texto("Nueva clase", r.position.x + 6.0, r.position.y + 76.0, 20 if n <= 3 else 16, ORO, TITULO, r.size.x - 12.0, true)
			_texto("Lista · %d comp." % int(item.coste), r.position.x + 6.0, r.position.y + 96.0, 14, PAPEL, MONO, r.size.x - 12.0, true)
			var r_cta := Rect2(r.position.x + 8.0, r.position.y + r.size.y - 34.0, r.size.x - 16.0, 28.0)
			draw_rect(r_cta, ORO)
			_texto("Descubrir (E)", r_cta.position.x + 4.0, r_cta.position.y + 20.0, 14, NEGRO, TEXTO, r_cta.size.x - 8.0, true)
			continue

		var cl: String = str(item.clase)
		var cidx := Eq.CLASES.find(cl)
		var info: Dictionary = info_map.get(cl, {"puede": false, "coste": 0, "desplegados": 0, "tope": 1, "motivo": "—"})
		var puede: bool = bool(info.get("puede", false))
		var auto_on: bool = bool(auto_map.get(cl, false))
		var bg := TARJETA_OK if puede else TARJETA_OFF
		if hov and puede:
			bg = bg.lightened(0.08)
		draw_rect(r, bg)
		draw_rect(r, ORO if (puede and hov) else (VERDE if puede else BORDE), false, 2.0)

		# Toggle Auto (solo monedas) arriba a la derecha
		var ra := _rect_auto(r)
		draw_rect(ra, VERDE if auto_on else Color("172736"))
		draw_rect(ra, VERDE if auto_on else BORDE, false, 1.5)
		var lbl_a := ("Auto" if ra.size.x >= 56.0 else "A") + (" ✓" if auto_on else "")
		_texto(lbl_a, ra.position.x + 2.0, ra.position.y + 17.0, 13, NEGRO if auto_on else NUBE, MONO, ra.size.x - 4.0, true)

		var desp: int = int(info.get("desplegados", 0))
		var tope: int = int(info.get("tope", 1))
		var motivo: String = str(info.get("motivo", ""))
		if r.size.x >= 290.0:
			# Tarjeta ancha (1-2 clases)
			if cidx >= 0:
				_retrato(cidx, Rect2(r.position.x + 12.0, r.position.y + 12.0, 66.0, 66.0))
			_texto(str(Eq.NOMBRES[cl]), r.position.x + 90.0, r.position.y + 36.0, 26, PAPEL, TITULO, r.size.x - 166.0)
			_texto("%s · En puesto %d/%d" % [str(ROLES_CORTOS.get(cl, "")), desp, tope], r.position.x + 90.0, r.position.y + 60.0, 14, CIELO if desp > 0 else NUBE, TEXTO, r.size.x - 102.0)
			var btn := Rect2(r.position.x + 12.0, r.position.y + 90.0, r.size.x - 24.0, 42.0)
			draw_rect(btn, ORO if puede else Color("15222f"))
			draw_rect(btn, PAPEL if puede else BORDE, false, 1.5)
			if puede:
				Iconos.pintar(self, Iconos.MONEDA, Vector2(btn.position.x + 22.0, btn.position.y + 21.0), 2)
				_texto("Reclutar  ·  %d" % int(info.coste), btn.position.x + 36.0, btn.position.y + 28.0, 19, NEGRO, TEXTO, btn.size.x - 44.0, true)
			else:
				_texto(motivo, btn.position.x + 6.0, btn.position.y + 27.0, 17, NUBE, TEXTO, btn.size.x - 12.0, true)
		else:
			# Tarjeta media/compacta (3-6 clases)
			var tam_ret := 48.0 if r.size.x >= 140.0 else 38.0
			if cidx >= 0:
				_retrato(cidx, Rect2(r.position.x + 8.0, r.position.y + 8.0, tam_ret, tam_ret))
			var nom_c: String = str(Eq.NOMBRES[cl])
			if r.size.x >= 180.0:
				_texto(nom_c, r.position.x + tam_ret + 16.0, r.position.y + 52.0, 20, PAPEL, TITULO, r.size.x - tam_ret - 24.0)
				_texto("%s · %d/%d" % [str(ROLES_CORTOS.get(cl, "")), desp, tope], r.position.x + 8.0, r.position.y + 82.0, 13, CIELO if desp > 0 else NUBE, TEXTO, r.size.x - 16.0)
			else:
				_texto(nom_c, r.position.x + 8.0, r.position.y + tam_ret + 26.0, 18, PAPEL, TITULO, r.size.x - 16.0)
				_texto("En puesto %d/%d" % [desp, tope], r.position.x + 8.0, r.position.y + tam_ret + 44.0, 12, CIELO if desp > 0 else NUBE, MONO, r.size.x - 16.0)
			var btn2 := Rect2(r.position.x + 6.0, r.position.y + r.size.y - 38.0, r.size.x - 12.0, 32.0)
			draw_rect(btn2, ORO if puede else Color("15222f"))
			draw_rect(btn2, PAPEL if puede else BORDE, false, 1.5)
			var txt_b := "Reclutar · %d m" % int(info.coste) if (puede and r.size.x >= 165.0) else ("%d m" % int(info.coste) if puede else motivo.replace("Disponible en ", ""))
			_texto(txt_b, btn2.position.x + 4.0, btn2.position.y + 22.0, 15 if r.size.x >= 140.0 else 12, NEGRO if puede else NUBE, TEXTO, btn2.size.x - 8.0, true)

func _dibujar_defensas() -> void:
	# Tarjeta 1: Reparar barricada (activa)
	var r_rep := Rect2(R_CUERPO.position.x, R_CUERPO.position.y, 264.0, R_CUERPO.size.y)
	var rec := _recuperable_barricada()
	var usos: int = int(_estado.get("reparaciones", 0))
	var saldo: int = int(_estado.get("monedas", 0))
	var coste: int = Talentos.REPARACION
	var puede := rec > 0 and usos < 3 and saldo >= coste
	var hov := r_rep.has_point(_hover)
	draw_rect(r_rep, (TARJETA_OK.lightened(0.08) if hov else TARJETA_OK) if puede else TARJETA_OFF)
	draw_rect(r_rep, ORO if puede else BORDE, false, 2.0)
	var era_nv: int = int(_ejercito.get("era", {}).get("nivel", 0))
	Parapeto.pintar_era(self, Vector2(r_rep.position.x + 42.0, r_rep.position.y + 74.0), Vector2(62.0, 50.0), 1.0, false, era_nv, 0.0)
	draw_rect(Rect2(r_rep.position.x + 52.0, r_rep.position.y + 52.0, 16.0, 6.0), VERDE)
	draw_rect(Rect2(r_rep.position.x + 57.0, r_rep.position.y + 47.0, 6.0, 16.0), VERDE)
	_texto("Reparar barricada", r_rep.position.x + 82.0, r_rep.position.y + 36.0, 24, PAPEL, TITULO, 174.0)
	var cura := 12 if "taller" in _estado.get("base", []) else 8
	_texto("+%d PV/tramo · Usos %d/3" % [cura, usos], r_rep.position.x + 82.0, r_rep.position.y + 60.0, 14, CIELO, TEXTO, 174.0)
	var btn := Rect2(r_rep.position.x + 12.0, r_rep.position.y + 90.0, r_rep.size.x - 24.0, 42.0)
	draw_rect(btn, ORO if puede else Color("15222f"))
	draw_rect(btn, PAPEL if puede else BORDE, false, 1.5)
	if puede:
		Iconos.pintar(self, Iconos.MONEDA, Vector2(btn.position.x + 20.0, btn.position.y + 21.0), 2)
		_texto("Reparar (+%d) · %d" % [rec, coste], btn.position.x + 34.0, btn.position.y + 28.0, 17, NEGRO, TEXTO, btn.size.x - 40.0, true)
	else:
		var motivo := "Barricada intacta" if rec == 0 else ("Límite 3/3 usado" if usos >= 3 else "Faltan %d m (%d m)" % [coste - saldo, coste])
		_texto(motivo, btn.position.x + 6.0, btn.position.y + 27.0, 16, NUBE, TEXTO, btn.size.x - 12.0, true)

	# Tarjetas 2-4: Ranuras preparadas para futuras defensas de campo (Pinchos, Minas, Picadora)
	for i in DEFENSAS_FUTURAS.size():
		var f: Dictionary = DEFENSAS_FUTURAS[i]
		var rf := Rect2(R_CUERPO.position.x + 274.0 + float(i) * 154.0, R_CUERPO.position.y, 146.0, R_CUERPO.size.y)
		draw_rect(rf, Color("0d1823"))
		draw_rect(rf, Color("293c4d"), false, 1.5)
		var cx := rf.get_center().x
		draw_arc(Vector2(cx, rf.position.y + 34.0), 8.0, PI, TAU, 12, Color("637c8f"), 2.5)
		draw_rect(Rect2(cx - 10.0, rf.position.y + 34.0, 20.0, 16.0), Color("1b2b3a"))
		draw_rect(Rect2(cx - 10.0, rf.position.y + 34.0, 20.0, 16.0), Color("637c8f"), false, 1.5)
		_texto(str(f.nombre), rf.position.x + 6.0, rf.position.y + 78.0, 21, Color("9cb2c2"), TITULO, rf.size.x - 12.0, true)
		_texto(str(f.sub), rf.position.x + 6.0, rf.position.y + 100.0, 13, Color("6f8698"), TEXTO, rf.size.x - 12.0, true)
		var pill := Rect2(rf.position.x + 12.0, rf.position.y + 114.0, rf.size.x - 24.0, 24.0)
		draw_rect(pill, Color("152330"))
		_texto(str(f.tag), pill.position.x + 4.0, pill.position.y + 16.0, 12, Color("7e98ab"), MONO, pill.size.x - 8.0, true)

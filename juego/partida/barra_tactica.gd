extends Control
## Barra táctica inferior de combate con dos pestañas: [Unidades] y [Defensas].
## - En Unidades muestra exclusivamente las clases ya descubiertas (retrato, precio, desplegados,
##   motivo exacto si está bloqueado y botón Auto solo monedas), más un acceso con candado si hay
##   componentes listos para descubrir la siguiente clase (sin revelar identidad).
## - Defensas muestra el coste y el alcance real de la reparación y la presión por carril.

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

signal reclutar_clase(clase: String)
signal alternar_auto(clase: String)
signal reparar_barricada
signal abrir_descubrimiento
signal cambio_tab(nuevo: int)

var refuerzo_nativo := true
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
	var cura := int(_estado.get("cura_reparacion", 12 if "taller" in _estado.get("base", []) else 8))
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
				if refuerzo_nativo and cl == "voluntario" and rect_boton_voluntario().has_point(pos):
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
	var pista := "Daños en el muro · Defensas [B]" if (danada and tab == 0) else ("Equipo y clases [C]" if tab == 0 else "Vuelve a Unidades [U]")
	var especialidad: bool = tab == 0 and not danada and _ejercito.get("siguiente_objetivo", {}).has("clase_equipo")
	if especialidad: pista = "Especialidad disponible [C]"
	_texto(pista, 816.0, 734.0, 18, ORO if (danada and tab == 0) or especialidad else NUBE, MONO, 356.0)

	if tab == 0:
		_dibujar_unidades()
	else:
		_dibujar_defensas()

func _dibujar_unidades() -> void:
	var tarjetas := _tarjetas_unidades()
	var info_map: Dictionary = _ejercito.get("reclutas_info", {})
	var auto_map: Dictionary = _ejercito.get("auto_reclutar", {})
	var n := tarjetas.size()
	if n == 1 and not refuerzo_nativo:
		_pista_refuerzo(info_map.voluntario)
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
		_texto(lbl_a, ra.position.x + 2.0, ra.position.y + 18.0, 16, NEGRO if auto_on else NUBE, MONO, ra.size.x - 4.0, true)

		var desp: int = int(info.get("desplegados", 0))
		var tope: int = int(info.get("tope", 1))
		var motivo: String = str(info.get("motivo", ""))
		if r.size.x >= 290.0:
			# Tarjeta ancha (1-2 clases)
			if cidx >= 0:
				_retrato(cidx, Rect2(r.position.x + 12.0, r.position.y + 12.0, 66.0, 66.0))
			_texto(str(Eq.NOMBRES[cl]), r.position.x + 90.0, r.position.y + 36.0, 26, PAPEL, TITULO, r.size.x - 166.0)
			_texto("%s · En puesto %d/%d" % [str(ROLES_CORTOS.get(cl, "")), desp, tope], r.position.x + 90.0, r.position.y + 65.0, 18, CIELO if desp > 0 else NUBE, TEXTO, r.size.x - 102.0)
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
				_texto("%s · %d/%d" % [str(ROLES_CORTOS.get(cl, "")), desp, tope], r.position.x + 8.0, r.position.y + 82.0, 16, CIELO if desp > 0 else NUBE, TEXTO, r.size.x - 16.0)
			else:
				_texto(nom_c, r.position.x + 8.0, r.position.y + tam_ret + 26.0, 18, PAPEL, TITULO, r.size.x - 16.0)
				_texto("%d / %d" % [desp, tope], r.position.x + 8.0, r.position.y + tam_ret + 45.0, 16, CIELO if desp > 0 else NUBE, MONO, r.size.x - 16.0)
			var btn2 := Rect2(r.position.x + 6.0, r.position.y + r.size.y - 38.0, r.size.x - 12.0, 32.0)
			draw_rect(btn2, ORO if puede else Color("15222f"))
			draw_rect(btn2, PAPEL if puede else BORDE, false, 1.5)
			var txt_b := "Reclutar · %d m" % int(info.coste) if (puede and r.size.x >= 165.0) else ("%d m" % int(info.coste) if puede else motivo.replace("Disponible en ", ""))
			_texto(txt_b, btn2.position.x + 4.0, btn2.position.y + 22.0, 17 if r.size.x >= 140.0 else 16, NEGRO if puede else NUBE, TEXTO, btn2.size.x - 8.0, true)

static func texto_ayuda_refuerzo(info: Dictionary, estado: Dictionary, reparable: bool = false) -> Dictionary:
	var defs: Array = estado.get("defensores", [])
	var totales := {}
	for d in defs:
		var cl := str(d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario"))
		totales[cl] = int(totales.get(cl, 0)) + 1
	var vistos := {}
	var vivo_nom := ""
	var vivo_pv := 0
	for d in defs:
		var cl := str(d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario"))
		var idx := int(vistos.get(cl, 0)) + 1
		vistos[cl] = idx
		var pv := maxi(0, int(d.get("vida", 0)))
		if pv > 0 and vivo_nom.is_empty():
			var base_n: String = str(Eq.NOMBRES.get(cl, cl.capitalize()))
			vivo_nom = ("%s %d" % [base_n, idx]) if int(totales[cl]) > 1 else base_n
			vivo_pv = pv
	var titulo := "Segundo Voluntario"
	var paso := "Reúne %d monedas para reclutar." % int(info.get("coste", 0))
	var pista := "Ambos usan las mejoras de H."
	var tono := ORO
	if bool(info.get("puede", false)):
		paso = "Pulsa Reclutar a la izquierda."
	elif int(info.get("desplegados", 0)) >= int(info.get("tope", 1)):
		titulo = "Pelotón completo"
		paso = "Abre Clases [C] y elige Equipo."
		pista = "Las piezas cuestan monedas."
	elif int(info.get("desplegados", 0)) == 0 or "Baja" in str(info.get("motivo", "")):
		var en_pie_txt := ("En pie: %s (%d PV)." % [vivo_nom, vivo_pv]) if not vivo_nom.is_empty() else "Sin defensores en pie."
		var duelo_v = estado.get("duelo", {})
		var en_duelo: bool = duelo_v is Dictionary and not duelo_v.is_empty()
		var jefe_vida := int(duelo_v.get("jefe", {}).get("vida", 0)) if en_duelo else 0
		if en_duelo and jefe_vida <= 0:
			titulo = "Resiste el último golpe"
			paso = en_pie_txt
			pista = "Vacante libre al pasar de zona."
			tono = ROJO
		elif en_duelo:
			var accion := "Repara [B]" if reparable else ("Mejora [H]" if int(estado.get("puntos", 0)) > 0 else "Equipo [C]")
			titulo = "Sobrevive al duelo"
			paso = en_pie_txt
			pista = "%s · Vacante en sig. zona." % accion
		else:
			titulo = "Aguanta hasta el líder"
			paso = en_pie_txt
			pista = "Vacante libre al pasar de zona."
	return {"titulo": titulo, "paso": paso, "pista": pista, "tono": tono}

func _pista_refuerzo(info: Dictionary) -> void:
	var r := Rect2(808, 746, 360, 142)
	draw_rect(r, TARJETA)
	draw_rect(r, BORDE, false, 2.)
	var ayuda := texto_ayuda_refuerzo(info, _estado, _tiene_dano_reparable())
	_texto(str(ayuda.titulo), 824, 786, 30, ayuda.tono, TITULO, 326)
	_texto(str(ayuda.paso), 824, 828, 20, PAPEL, TEXTO, 326)
	_texto(str(ayuda.pista), 824, 860, 20, CIELO, TEXTO, 326)

func _dibujar_defensas() -> void:
	# Tarjeta 1: Reparar barricada (activa)
	var r_rep := Rect2(R_CUERPO.position.x, R_CUERPO.position.y, 264.0, R_CUERPO.size.y)
	var rec := _recuperable_barricada()
	var usos: int = int(_estado.get("reparaciones", 0))
	var saldo: int = int(_estado.get("monedas", 0))
	var coste := int(_estado.get("coste_reparacion", Talentos.REPARACION))
	var limite := int(_estado.get("limite_reparaciones", 3))
	var puede := rec > 0 and usos < limite and saldo >= coste
	var hov := r_rep.has_point(_hover)
	draw_rect(r_rep, (TARJETA_OK.lightened(0.08) if hov else TARJETA_OK) if puede else TARJETA_OFF)
	draw_rect(r_rep, ORO if puede else BORDE, false, 2.0)
	var era_nv: int = int(_ejercito.get("era", {}).get("nivel", 0))
	Parapeto.pintar_era(self, Vector2(r_rep.position.x + 42.0, r_rep.position.y + 74.0), Vector2(62.0, 50.0), 1.0, false, era_nv, 0.0)
	draw_rect(Rect2(r_rep.position.x + 52.0, r_rep.position.y + 52.0, 16.0, 6.0), VERDE)
	draw_rect(Rect2(r_rep.position.x + 57.0, r_rep.position.y + 47.0, 6.0, 16.0), VERDE)
	_texto("Reparar [R]" if not refuerzo_nativo else "Reparar barricada", r_rep.position.x + 82.0, r_rep.position.y + 36.0, 24, PAPEL, TITULO, 174.0)
	var cura := int(_estado.get("cura_reparacion", 12 if "taller" in _estado.get("base", []) else 8))
	_texto("+%d PV/tramo · Usos %d/%d" % [cura, usos, limite], r_rep.position.x + 82.0, r_rep.position.y + 60.0, 14, CIELO, TEXTO, 174.0)
	var btn := Rect2(r_rep.position.x + 12.0, r_rep.position.y + 90.0, r_rep.size.x - 24.0, 42.0)
	draw_rect(btn, ORO if puede else Color("15222f"))
	draw_rect(btn, PAPEL if puede else BORDE, false, 1.5)
	if puede:
		Iconos.pintar(self, Iconos.MONEDA, Vector2(btn.position.x + 20.0, btn.position.y + 21.0), 2)
		_texto("Reparar (+%d) · %d" % [rec, coste], btn.position.x + 34.0, btn.position.y + 28.0, 17, NEGRO, TEXTO, btn.size.x - 40.0, true)
	else:
		var motivo := "Sin tramos reparables" if rec == 0 else ("Usos agotados" if usos >= limite else "Faltan %d m (%d m)" % [coste - saldo, coste])
		_texto(motivo, btn.position.x + 6.0, btn.position.y + 27.0, 16, NUBE, TEXTO, btn.size.x - 12.0, true)

	# El mismo orden vertical que el mapa. Un carril agrupa dos tramos a partir de Pueblos.
	var n: int = _estado.tramos.size()
	var carriles := 1 if n <= 3 else n / 2
	var amenazas := [0, 0, 0, 0]
	for z in _estado.enemigos:
		if not z.has("tramo"): continue
		var via := 0 if carriles == 1 else int(z.tramo) / 2
		amenazas[via] += 1
	var panel := Rect2(710, 746, 458, 142)
	draw_rect(panel, TARJETA)
	draw_rect(panel, BORDE, false, 2.)
	_texto("CARRIL", 726, 772, 17, NUBE, MONO)
	_texto("ENEMIGOS", 830, 772, 17, NUBE, MONO)
	_texto("BARRICADA", 960, 772, 17, NUBE, MONO)
	for i in carriles:
		var y := 800 + 26 * i
		var vida := 0
		var roto := false
		for j in range(0 if carriles == 1 else i * 2, n if carriles == 1 else i * 2 + 2):
			vida += int(_estado.tramos[j])
			roto = roto or _estado.tramos[j] == 0
		var total := int(_estado.resistencia) * (n if carriles == 1 else 2)
		var tono := ROJO if roto else (ORO if vida < total else VERDE)
		_texto("%02d" % (i + 1), 726, y, 20, PAPEL, MONO)
		_texto(str(amenazas[i]), 830, y, 20, PAPEL, MONO)
		draw_rect(Rect2(960, y - 13, 88, 10), BORDE)
		draw_rect(Rect2(960, y - 13, 88. * vida / total, 10), tono)
		_texto("BRECHA" if roto else "%d/%d" % [vida, total], 1060, y, 18, tono, MONO)
	if carriles < 3:
		_texto("Los tramos a 0 PV quedan abiertos.", 726, 868, 20, NUBE, TEXTO, 420)

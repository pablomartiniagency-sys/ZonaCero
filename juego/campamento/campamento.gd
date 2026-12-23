extends Node2D
## Hoguera, taller, telescopio y camioneta comparten la expedición en curso.
signal cambio_estado
signal volver_inicio
signal abrir_mapa(partida_ref)
signal lanzar_expedicion(partida_ref)

const Catalogo := preload("res://datos/catalogo.gd")
const Partida := preload("res://simulacion/partida.gd")
const ConstCamp := preload("res://datos/constelacion_campamento.gd")
const Eq := preload("res://datos/equipo.gd")
const Parapeto := preload("res://vista/parapeto.gd")
const Cuadros := preload("res://vista/cuadros.gd")
const DefEvo := preload("res://vista/defensor_evo.gd")
const UiEra := preload("res://vista/ui_era.gd")
const Iconos := preload("res://partida/iconos.gd")

const FONDO := preload("res://arte/campamento_fondo.png")
const CAMION := preload("res://arte/biblioteca/estructuras/camion.png")
const CAJA := preload("res://arte/biblioteca/pinar/caja.png")
const GENERADOR := preload("res://arte/biblioteca/pinar/generador.png")
const RETRATOS := preload("res://arte/equipo.png")
const Art := preload("res://datos/manifiesto_arte.gd")
const GALONES_TEX := preload("res://arte/iconos/galones.png")
const COMP_TEX := preload("res://arte/iconos/componente.png")

const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const NEGRO := Color("09131f")
const ORO := Color("ffbf54")
const CIELO := Color("72dcff")
const VERDE := Color("84e7bf")
const PAPEL := Color("fff3db")
const NUBE := Color("b0c6d6")
const BORDE := Color("3b5870")

const ESTACIONES := [
	{
		"id": "peloton",
		"tecla": "1",
		"titulo": "Hoguera · Pelotón",
		"sub": "Clases y Equipo",
		"rect": Rect2(600, 625, 390, 200),
		"cartel": Vector2(795, 616),
		"color": Color("ffbf54"),
	},
	{
		"id": "base",
		"tecla": "2",
		"titulo": "Taller · Base",
		"sub": "Obras y Doctrinas (Comp.)",
		"rect": Rect2(205, 575, 375, 220),
		"cartel": Vector2(392, 566),
		"color": Color("84e7bf"),
	},
	{
		"id": "estrellas",
		"tecla": "3",
		"titulo": "Telescopio Estelar",
		"sub": "Constelación (28 ★)",
		"rect": Rect2(950, 340, 230, 230),
		"cartel": Vector2(1065, 330),
		"color": Color("d39bff"),
	},
	{
		"id": "expedicion",
		"tecla": "4",
		"titulo": "Camioneta · Mapa",
		"sub": "Elegir zona y combatir",
		"rect": Rect2(1215, 560, 355, 225),
		"cartel": Vector2(1392, 548),
		"color": Color("ff8c5a"),
	},
]

var partida: Partida
var es_demo := false
var _panel_mando: Control
var _mapa_estelar: Control
var _combate: Node2D
var _hover_est := ""
var _tiempo := 0.0
var _aviso := ""
var _chispas: Array[Dictionary] = []
var _espec := preload("res://vista/especialistas.gd").new()

func _ready() -> void:
	name = "Campamento"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var rng := RandomNumberGenerator.new()
	rng.seed = 4077
	for i in 26:
		_chispas.append({
			"ox": rng.randf_range(-28.0, 28.0),
			"vel": rng.randf_range(34.0, 74.0),
			"fase": rng.randf_range(0.0, 1.0),
			"tam": rng.randf_range(2.0, 4.5),
		})
	if partida == null:
		var datos := Catalogo.cargar("expedicion_pinar")
		partida = Partida.new(datos, 19026)
		es_demo = true
		# Semilla generosa en modo ensayo --campamento para probar estrellas, clases y combate al instante
		for z in range(1, 5):
			partida.maestria.registrar_liberacion(z)
		partida._saldo = 220
	_panel_mando = preload("res://partida/ejercito_panel.gd").new()
	add_child(_panel_mando)
	_panel_mando.cerrar.connect(_cerrar_modales)
	_panel_mando.cambio_estado.connect(_cambio)
	_mapa_estelar = preload("res://campamento/mapa_estelar.gd").new()
	add_child(_mapa_estelar)
	_mapa_estelar.cerrar.connect(_cerrar_modales)
	_mapa_estelar.cambio_estrellas.connect(_cambio)

func _cambio() -> void:
	cambio_estado.emit()
	queue_redraw()

func vincular_partida(p: Partida, demo: bool = false) -> void:
	partida = p
	es_demo = demo
	queue_redraw()

func _modal_abierto() -> bool:
	return (_panel_mando != null and _panel_mando.abierto) or (_mapa_estelar != null and _mapa_estelar.abierto) or _combate != null

func _cerrar_modales() -> void:
	if _panel_mando and _panel_mando.abierto:
		_panel_mando.cerrar_panel()
	if _mapa_estelar and _mapa_estelar.abierto:
		_mapa_estelar.ocultar()
	queue_redraw()

func abrir_estacion(id: String) -> void:
	if _modal_abierto() or partida == null:
		return
	match id:
		"peloton":
			_panel_mando.abrir_panel(partida, 0, es_demo)
		"base":
			_panel_mando.abrir_panel(partida, 2, es_demo)
		"estrellas":
			_mapa_estelar.abrir(partida)
		"expedicion":
			if abrir_mapa.get_connections().size() > 0:
				abrir_mapa.emit(partida)
			else:
				_lanzar_a_combate()
	queue_redraw()

func _lanzar_a_combate() -> void:
	if lanzar_expedicion.get_connections().size() > 0:
		lanzar_expedicion.emit(partida)
		return
	# Lanzamiento autónomo (usado en --campamento sin tocar partidas guardadas)
	var esc: Node2D = preload("res://partida/defensa.tscn").instantiate()
	esc.oleada = "expedicion_pinar"
	_combate = esc
	add_child(esc)
	# Transferir todo el progreso permanente del Campamento (estrellas, clases, equipo, obras, zonas)
	var est_ej: Dictionary = partida.guardar_ejercito(false)
	esc.reloj.partida.cargar_ejercito(est_ej)
	esc.reloj.partida.campana_extendida = true
	if esc._informe:
		esc._informe.campana_extendida = true
	esc.reloj.partida.era_ensayo = partida.era_ensayo
	var z_obj := partida.siguiente_zona_disponible()
	if z_obj > 0:
		esc.reloj.partida.preparar_zona_mundial(z_obj, false)
	else:
		esc.reloj.partida.aplicar_bonos_inicio_ronda()
	esc.get_node("Inicio").text = "Campamento"
	esc._presentar(0.0)
	esc.volver.connect(_volver_de_combate, CONNECT_DEFERRED)
	esc.abrir_campamento.connect(func(_p): _volver_de_combate(), CONNECT_DEFERRED)

func _volver_de_combate() -> void:
	if _combate == null:
		return
	# Recuperar progreso ganado durante la expedición de vuelta al Campamento
	var p_comb = _combate.reloj.partida
	var guard: Dictionary = p_comb.guardar_ejercito(false)
	partida.cargar_ejercito(guard)
	var s_comb: Dictionary = p_comb.instantanea()
	if s_comb.has("parte"):
		var parte: Dictionary = s_comb.parte
		_aviso = "¡De vuelta a la hoguera! %s · +%d bajas · %d monedas." % [
			"Zona liberada" if bool(parte.get("sellado", false)) else "Retirada al campamento",
			int(parte.get("bajas", 0)), int(parte.get("monedas", 0))
		]
	else:
		_aviso = "De vuelta al Campamento. Tus estrellas y mejoras siguen activas."
	_combate.queue_free()
	_combate = null
	queue_redraw()

func _process(delta: float) -> void:
	if _combate != null:
		return
	_tiempo += delta
	if not _modal_abierto():
		queue_redraw()

func _sobre_estacion(est: Dictionary, pos: Vector2) -> bool:
	return est.rect.has_point(pos) or Rect2(est.cartel - Vector2(132, 32), Vector2(264, 64)).has_point(pos)

func _input(e: InputEvent) -> void:
	if _modal_abierto() or partida == null:
		return
	if e is InputEventMouseMotion:
		var prev := _hover_est
		var mp: Vector2 = get_local_mouse_position()
		_hover_est = ""
		for est in ESTACIONES:
			if _sobre_estacion(est, mp):
				_hover_est = str(est.id)
				break
		if prev != _hover_est:
			queue_redraw()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_1:
				abrir_estacion("peloton")
				get_viewport().set_input_as_handled()
			KEY_2:
				abrir_estacion("base")
				get_viewport().set_input_as_handled()
			KEY_3:
				abrir_estacion("estrellas")
				get_viewport().set_input_as_handled()
			KEY_4, KEY_ENTER:
				abrir_estacion("expedicion")
				get_viewport().set_input_as_handled()
			KEY_ESCAPE:
				if "--campamento" in OS.get_cmdline_user_args():
					get_tree().quit()
				else:
					volver_inicio.emit()
				get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = get_local_mouse_position()
		if Rect2(1386, 18, 192, 46).has_point(pos):
			if "--campamento" in OS.get_cmdline_user_args():
				get_tree().quit()
			else:
				volver_inicio.emit()
			get_viewport().set_input_as_handled()
			return
		for est in ESTACIONES:
			if _sobre_estacion(est, pos):
				abrir_estacion(str(est.id))
				get_viewport().set_input_as_handled()
				return

func _texto(t: String, x: float, y: float, tam: int, c: Color, f: Font = TEXTO, w: float = -1.0, centrar_t := false) -> void:
	var s := tam
	if w > 0.0:
		while s > 11 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
			s -= 1
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_CENTER if centrar_t else HORIZONTAL_ALIGNMENT_LEFT, w, s, c)

func _tiene_alerta(est_id: String, est_ej: Dictionary) -> bool:
	var comp: int = int(est_ej.componentes)
	var mer: int = int(est_ej.meritos)
	match est_id:
		"peloton":
			if est_ej.siguiente_objetivo.has("clase_equipo"): return true
			for it in est_ej.panel_clases:
				if bool(it.get("oculta", false)) and bool(it.get("descubrible", false)) and comp >= int(it.get("coste_componentes", 99)):
					return true
			return false
		"estrellas":
			for id in ConstCamp.ESTRELLAS:
				if bool(partida.constelacion.puede_comprar(id, mer, comp).ok):
					return true
			return false
		"base":
			var mc := preload("res://datos/mejoras_campamento.gd")
			for id in mc.OBRAS_ORDEN:
				if bool(partida.campamento.puede_construir_obra(id, comp).ok):
					return true
			for id in mc.DOCTRINAS_ORDEN:
				if bool(partida.campamento.puede_desbloquear_doctrina(id, comp).ok):
					return true
			return false
	return false

func _draw() -> void:
	if partida == null or _combate != null:
		return
	var est_ej: Dictionary = partida.estado_ejercito()
	var era: Dictionary = est_ej.era
	var rango: Dictionary = est_ej.rango
	var acento: Color = era.color_acento
	var pulso := 0.5 + 0.5 * sin(_tiempo * 4.2)

	# 1. Fondo pixel art nocturno del Campamento
	draw_texture_rect(FONDO, Rect2(0, 0, 1600, 900), false, Color.WHITE)

	# 2. Cielo nocturno vivo: las estrellas encendidas en la Gran Constelación brillan aquí arriba
	var constel = partida.constelacion
	var sky_center := Vector2(780, 198)
	if constel.esta_encendida("OMEGA"):
		for gi in 6:
			draw_circle(Vector2(780, 165), 260.0 - float(gi) * 34.0, Color(1.0, 0.86, 0.48, 0.022))
	for par in ConstCamp.ARISTAS:
		var a: String = str(par[0])
		var b: String = str(par[1])
		if constel.esta_encendida(a) and constel.esta_encendida(b):
			var pa: Vector2 = sky_center + ConstCamp.ESTRELLAS[a].pos * Vector2(0.45, 0.16)
			var pb: Vector2 = sky_center + ConstCamp.ESTRELLAS[b].pos * Vector2(0.45, 0.16)
			draw_line(pa, pb, Color("ffcf6258"), 1.5)
	for id in constel.encendidas:
		if not ConstCamp.ESTRELLAS.has(id):
			continue
		var ps: Vector2 = sky_center + ConstCamp.ESTRELLAS[id].pos * Vector2(0.45, 0.16)
		var r_s := 5.0 if bool(ConstCamp.ESTRELLAS[id].get("mayor", false)) else 3.2
		draw_circle(ps, r_s * 2.1, Color("ffe28a30"))
		draw_circle(ps, r_s, Color("fff3c4"))

	# 3. Estación 2: Taller de Base (Caja + Barricada + Generador integrados junto al porche)
	var hov_base := _hover_est == "base"
	if hov_base:
		draw_circle(Vector2(388, 708), 140.0, Color("84e7bf26"))
	Parapeto.pintar_era(self, Vector2(284, 738), Vector2(106, 78), 1.0, false, int(era.nivel), 0.0)
	draw_texture_rect(CAJA, Rect2(326, 676, 74, 58), false, Color.WHITE.lightened(0.18) if hov_base else Color.WHITE)
	draw_texture_rect(GENERADOR, Rect2(448, 692, 118, 96), false, Color.WHITE.lightened(0.18) if hov_base else Color.WHITE)
	draw_circle(Vector2(516, 728), 5.0, CIELO if pulso > 0.3 else Color("2b5870"))

	# 5. Estación 4: Telescopio en la plataforma de vigilancia (sprite pixel-art Fase 6)
	var hov_est := _hover_est == "estrellas"
	var tel_base := Vector2(1078, 434)
	if hov_est:
		draw_circle(tel_base + Vector2(0, -14), 88.0, Color("d39bff2e"))
	draw_texture_rect(UiEra.TELESCOPIO, Rect2(tel_base.x - 56, tel_base.y - 78, 112, 112), false, Color.WHITE.lightened(0.16) if hov_est else Color.WHITE)
	draw_circle(tel_base + Vector2(40, -58), 4.0 + pulso * 3.0, Color("ffe28a95"))

	# 6. Estación 5: Camioneta roja lista en el camino de la derecha
	var hov_exp := _hover_est == "expedicion"
	if hov_exp:
		draw_circle(Vector2(1386, 686), 146.0, Color("ff8c5a26"))
	# Haz cálido de faros hacia el bosque
	var faro_pts := PackedVector2Array([Vector2(1496, 682), Vector2(1600, 640), Vector2(1600, 765), Vector2(1496, 704)])
	draw_colored_polygon(faro_pts, Color("ffd97a30" if hov_exp else "ffd97a1e"))
	draw_texture_rect(CAMION, Rect2(1245, 588, 282, 178), false, Color.WHITE.lightened(0.14) if hov_exp else Color.WHITE)

	# 7. Estación 1: Hoguera viva + Pelotón descubierto alrededor del fuego
	var fuego := Vector2(796, 756)
	var hov_pel := _hover_est == "peloton"
	var luz_rad := 170.0 + pulso * 14.0 + (22.0 if hov_pel else 0.0)
	for li in 6:
		var frac := 1.0 - float(li) * 0.14
		draw_circle(fuego, luz_rad * frac, Color(1.0, 0.56 + 0.05 * float(li), 0.16, 0.045))
	# Soldados ya descubiertos reunidos alrededor de la hoguera con su evolución y complementos reales (Fases 3–5)
	var conocidas: Array = est_ej.conocidas
	var sitios := [
		Vector2(674, 774), Vector2(912, 770), Vector2(636, 730),
		Vector2(948, 732), Vector2(724, 712), Vector2(862, 714),
	]
	for idx in mini(conocidas.size(), sitios.size()):
		var cl: String = str(conocidas[idx])
		var p_s: Vector2 = sitios[idx]
		var bob := sin(_tiempo * 2.2 + float(idx) * 1.4) * 1.5
		var eq_vis := {
			"piezas": partida.armamento.compradas(cl),
			"rama": str(partida.armamento.rama_activa.get(cl, "")),
			"combo": partida.armamento.combo_activo(cl),
			"definitivo": partida.armamento.aspecto_definitivo(cl),
		}
		var tal_cl: Array = partida._talentos_clases.get(cl, [])
		var evo_id := DefEvo.resolver_etapa(cl, eq_vis, partida._talentos, tal_cl)
		var comps := DefEvo.complementos_activos(cl, eq_vis, partida._talentos, tal_cl)
		DefEvo.dibujar(self, cl, evo_id, p_s + Vector2(0, bob), 108.0, comps, 9.0, false, 1.0, _tiempo + float(idx), 9.0, -1.0, Color.WHITE, 0.0, false, bool(eq_vis.definitivo))
		draw_set_transform_matrix(Transform2D.IDENTITY)

	# Llamas pixel art animadas de la hoguera
	for f_i in 5:
		var ang_f := _tiempo * (6.5 + float(f_i)) + float(f_i) * 1.7
		var ox := (float(f_i) - 2.0) * 10.0 + sin(ang_f) * 3.0
		var alt := 28.0 + float(2 - abs(f_i - 2)) * 12.0 + cos(ang_f * 1.2) * 6.0
		var w_f := 14.0 if f_i == 2 else 10.0
		draw_rect(Rect2(roundf(fuego.x + ox - w_f * 0.5), roundf(fuego.y - alt), w_f, alt), Color("ff5c1ad8"))
		draw_rect(Rect2(roundf(fuego.x + ox - w_f * 0.3), roundf(fuego.y - alt * 0.68), w_f * 0.6, alt * 0.65), Color("ffcf48ee"))
		draw_rect(Rect2(roundf(fuego.x + ox - 3.0), roundf(fuego.y - alt * 0.32), 6.0, alt * 0.3), Color("fff6c4"))
	# Chispas ascendentes
	for ch in _chispas:
		var u := fmod(_tiempo * float(ch.vel) / 145.0 + float(ch.fase), 1.0)
		var px := fuego.x + float(ch.ox) + sin(_tiempo * 3.0 + float(ch.fase) * TAU) * 10.0 * u
		var py := fuego.y - 16.0 - u * 155.0
		var col_ch := Color(1.0, 0.78 - 0.35 * u, 0.25, (1.0 - u) * 0.9)
		draw_rect(Rect2(roundf(px), roundf(py), float(ch.tam), float(ch.tam)), col_ch)

	# 8. Rótulos diegéticos flotantes 9-slice por Era y avisos (!) de las estaciones
	var era_niv := clampi(int(era.nivel), 0, 3)
	for est in ESTACIONES:
		var id_e: String = str(est.id)
		var hov := _hover_est == id_e
		var col_e: Color = est.color
		var alerta := _tiene_alerta(id_e, est_ej)
		var c_pos: Vector2 = est.cartel
		var rw := 264.0
		var rh := 64.0
		var rc := Rect2(c_pos.x - rw * 0.5, c_pos.y - rh * 0.5, rw, rh)
		UiEra.panel(self, rc, era_niv, UiEra.ACTIVA if hov else UiEra.PRINCIPAL, 10.0)
		var tit_e: String = str(est.titulo)
		var sub_e: String = str(est.sub)
		if id_e == "expedicion":
			var z_sig := partida.siguiente_zona_disponible() if es_demo else partida.destino_expedicion()
			var z_inf: Dictionary = Partida.Mundo.zona_info(z_sig)
			tit_e = "Mapa de Zonas" if abrir_mapa.get_connections().size() > 0 else ("Salir → %02d · %s" % [z_sig + 1, str(z_inf.nombre)])
			sub_e = "%02d · %s" % [z_sig + 1, str(z_inf.nombre)]
			col_e = ORO
			draw_rect(rc.grow(3), Color(ORO, 0.55 + 0.35 * pulso), false, 3)
		_texto("[%s] %s" % [str(est.tecla), tit_e], rc.position.x + 10, rc.position.y + 27, 21, PAPEL if hov else col_e, TEXTO, rw - 20, true)
		_texto(sub_e, rc.position.x + 10, rc.position.y + 50, 16, NUBE if not hov else PAPEL, MONO, rw - 20, true)
		if alerta:
			var bp := Vector2(rc.end.x - 4.0, rc.position.y + 4.0)
			draw_circle(bp, 12.0 + pulso * 2.0, Color("ffbf5440"))
			UiEra.icono_hud(self, Rect2(bp.x - 11.0, bp.y - 11.0, 22.0, 22.0), UiEra.HUD_ALERTA)

	# 9. Barra superior de divisas y Era/Rango (skin 9-slice por Era + iconos reales)
	draw_rect(Rect2(0, 0, 1600, 82), Color("07111ce8"))
	draw_rect(Rect2(0, 80, 1600, 2), acento)
	var rg_idx := clampi(int(rango.get("indice", 0)), 0, 7)
	draw_texture_rect_region(GALONES_TEX, Rect2(18, 16, 48, 48), Art.rect_galon(GALONES_TEX, rg_idx))
	_texto("CAMPAMENTO · %s" % str(era.nombre).to_upper(), 76, 42, 30, acento, TITULO, 300)
	_texto("%s · %d/24 lugares" % [str(rango.nombre), int(est_ej.lugares)], 76, 66, 14, NUBE, MONO, 300)

	# Pastillas de divisas con marco 9-slice de Era
	var r_m := Rect2(390, 16, 200, 50)
	UiEra.panel(self, r_m, era_niv, UiEra.SECUNDARIA, 8.0)
	Iconos.pintar(self, Iconos.MONEDA, Vector2(414, 41), 2)
	_texto("%d Monedas" % int(est_ej.monedas), 434, 39, 18, ORO, MONO, 148)
	_texto("Equipo y reclutas", 434, 57, 12, NUBE, TEXTO, 148)

	var primera := not es_demo and partida.visitar() == 0 and not partida.progreso.derrotas
	if primera:
		_texto("Ve al mapa en la camioneta para defender El Pinar", 626, 52, 26, ORO, TEXTO, 732)
	else:
		var r_c := Rect2(604, 16, 220, 50)
		UiEra.panel(self, r_c, era_niv, UiEra.SECUNDARIA, 8.0)
		draw_texture_rect(COMP_TEX, Rect2(612, 24, 32, 32), false)
		_texto("%d Componentes" % int(est_ej.componentes), 648, 39, 18, CIELO, MONO, 168)
		_texto("Clases y Campamento", 648, 57, 12, NUBE, TEXTO, 168)

		var r_me := Rect2(838, 16, 210, 50)
		UiEra.panel(self, r_me, era_niv, UiEra.SECUNDARIA, 8.0)
		UiEra.icono_merito(self, Rect2(845, 24, 32, 32))
		_texto("%d Méritos" % int(est_ej.meritos), 881, 39, 18, VERDE, MONO, 158)
		_texto("Gran Constelación", 881, 57, 12, NUBE, TEXTO, 158)

		var r_st := Rect2(1062, 16, 210, 50)
		UiEra.panel(self, r_st, era_niv, UiEra.SECUNDARIA, 8.0)
		UiEra.icono_estrella(self, Rect2(1069, 24, 32, 32), "mayor")
		_texto("%d / %d Estrellas" % [constel.encendidas.size(), ConstCamp.ESTRELLAS.size()], 1105, 39, 17, Color("e6c8ff"), MONO, 158)
		_texto("Pulsa Telescopio (3)", 1105, 57, 12, NUBE, TEXTO, 158)

	var r_salir := Rect2(1386, 18, 192, 46)
	UiEra.panel(self, r_salir, era_niv, UiEra.PRINCIPAL, 8.0)
	_texto("Inicio  (Esc)", r_salir.position.x + 6, r_salir.position.y + 30, 18, PAPEL, TEXTO, r_salir.size.x - 12, true)

	# 10. Franja inferior de guía / estado
	draw_rect(Rect2(0, 854, 1600, 46), Color("07111ce8"))
	draw_rect(Rect2(0, 854, 1600, 2), BORDE)
	var pie := "Elige una estación o pulsa su número. Con Intro abres el mapa."
	if primera:
		pie = "En el frente, recluta al Voluntario. Él apunta y dispara."
	elif partida.en_marcha():
		pie = "Combate en pausa · Vuelve al mapa para retomar la defensa."
	elif partida.terminada() and partida.zona == 0 and not partida.descubrimiento.es_conocida("exploradora"):
		pie = "Hoguera · Descubre la Exploradora con tu primer componente. Reclútala con monedas en el frente."
	elif est_ej.siguiente_objetivo.has("clase_equipo"):
		pie = "Hoguera [1] · %s en Equipo. Cambiar de especialidad es gratis." % est_ej.siguiente_objetivo.titulo
	if not _aviso.is_empty(): pie = _aviso
	_texto(pie, 24, 884, 20, ORO if not _aviso.is_empty() else NUBE, MONO, 1552, true)

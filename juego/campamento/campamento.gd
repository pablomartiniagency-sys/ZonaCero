extends Node2D
## Base viva en perspectiva 3/4 (5 estados: Refugio -> Puesto -> Operaciones -> Mando -> Amanecer).
## Hoguera animada, pelotón con paseos y charlas breves, focos, chispas de taller, estandarte de doctrina,
## vehículo vivo, construcción en directo con panel lateral y pines diegéticos limpios.

signal cambio_estado
signal volver_inicio
signal abrir_mapa(partida_ref)
signal lanzar_expedicion(partida_ref)

const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const ConstCamp := preload("res://datos/constelacion_campamento.gd")
const MejCamp := preload("res://datos/mejoras_campamento.gd")
const DefEvo := preload("res://vista/defensor_evo.gd")
const UiEra := preload("res://vista/ui_era.gd")
const Ajustes := preload("res://datos/ajustes.gd")
const Iconos := preload("res://partida/iconos.gd")
const Art := preload("res://datos/manifiesto_arte.gd")
const GALONES_TEX := preload("res://arte/iconos/galones.png")
const COMP_TEX := preload("res://arte/iconos/componente.png")

const FONDOS := [
	preload("res://arte/campamento/era0_refugio.png"),
	preload("res://arte/campamento/era1_puesto.png"),
	preload("res://arte/campamento/era2_operaciones.png"),
	preload("res://arte/campamento/era3_mando.png"),
	preload("res://arte/campamento/era4_amanecer.png"),
]
const MASK_FONDOS := [
	preload("res://arte/campamento/era0_mask.png"),
	preload("res://arte/campamento/era1_mask.png"),
	preload("res://arte/campamento/era2_mask.png"),
	preload("res://arte/campamento/era3_mask.png"),
	preload("res://arte/campamento/era4_mask.png"),
]
const RESALTE_SHADER := preload("res://campamento/campamento_resalte.gdshader")
const PERS_CAMP_1 := preload("res://arte/campamento/personajes_camp_1.png")
const PERS_CAMP_2 := preload("res://arte/campamento/personajes_camp_2.png")
const ESTACION_MASK_ID := {"peloton": 1, "base": 2, "estrellas": 3, "expedicion": 4}
const MASK_ID_ESTACION := {1: "peloton", 2: "base", 3: "estrellas", 4: "expedicion"}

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
const LILA := Color("d39bff")
const CORAL := Color("ff9360")

# Coordenadas exactas medidas sobre las 5 imágenes maestras 1600x900
const FUEGO_POS := Vector2(799, 636)
const TALLER_POS := Vector2(148, 585)
const BANNER_POS := Vector2(548, 495)
const TEL_LENTE := Vector2(1054, 254)
const TERMINAL_POS := Vector2(371, 797)
const BALIZA_POS := Vector2(1373, 480)
const ESCAPE_POS := Vector2(1196, 752)
const FAROS_POS := Vector2(1395, 684)

const ESTACIONES := [
	{
		"id": "peloton",
		"tecla": "1",
		"titulo": "Hoguera · Pelotón",
		"sub": "Clases y Equipo",
		"zona": Rect2(560, 520, 470, 250),
		"pin": Vector2(799, 514),
		"color": ORO,
		"ico_tipo": "hud",
		"ico_id": UiEra.HUD_HOGUERA,
	},
	{
		"id": "base",
		"tecla": "2",
		"titulo": "Taller · Base",
		"sub": "Obras y Doctrinas (Comp.)",
		"zona": Rect2(70, 320, 475, 485),
		"pin": Vector2(315, 360),
		"color": VERDE,
		"ico_tipo": "obra",
		"ico_id": "taller_camp",
	},
	{
		"id": "estrellas",
		"tecla": "3",
		"titulo": "Observatorio Estelar",
		"sub": "Constelación (28 ★)",
		"zona": Rect2(950, 185, 260, 250),
		"pin": Vector2(1078, 198),
		"color": LILA,
		"ico_tipo": "telescopio",
		"ico_id": 0,
	},
	{
		"id": "expedicion",
		"tecla": "4",
		"titulo": "Vehículo · Mapa",
		"sub": "Elegir zona y combatir",
		"zona": Rect2(1090, 520, 415, 300),
		"pin": Vector2(1290, 560),
		"color": CORAL,
		"ico_tipo": "hud",
		"ico_id": UiEra.HUD_PLAY,
	},
]

# Puestos naturales alrededor de la hoguera/bancos (patio 3/4) y destinos de paseo
# Escenas naturales del campamento (alineadas exactamente a bancos, porche, yunque, loma y camino en 1600x900)
const ESCENAS_CLASE := {
	"voluntario":     {"sheet": 1, "col": 0, "pos": Vector2(686, 650), "tam": 134.0, "flip": false, "ciclo": 2.4, "fase": 0.0, "shadow_w": 24.0},
	"exploradora":    {"sheet": 1, "col": 1, "pos": Vector2(492, 654), "tam": 128.0, "flip": false, "ciclo": 3.8, "fase": 0.7, "shadow_w": 21.0},
	"cazador":        {"sheet": 1, "col": 2, "pos": Vector2(908, 652), "tam": 136.0, "flip": false, "ciclo": 4.6, "fase": 1.4, "shadow_w": 25.0},
	"soldado":        {"sheet": 1, "col": 3, "pos": Vector2(1078, 694), "tam": 132.0, "flip": false, "ciclo": 4.2, "fase": 2.1, "shadow_w": 22.0},
	"francotiradora": {"sheet": 2, "col": 0, "pos": Vector2(958, 418), "tam": 114.0, "flip": false, "ciclo": 1.9, "fase": 0.4, "shadow_w": 20.0},
	"comando":        {"sheet": 2, "col": 1, "pos": Vector2(688, 768), "tam": 136.0, "flip": true,  "ciclo": 3.2, "fase": 1.9, "shadow_w": 25.0},
}
const INGENIERO_POS := Vector2(236, 678)
const INGENIERO_POS_ERA0 := Vector2(276, 686)
const INGENIERO_POS_ERA1 := Vector2(244, 682)
const INGENIERO_TAM := 114.0
const PERRO_POS := Vector2(886, 754)
const PERRO_TAM := 112.0

const FRASES_POR_CLASE := {
	"voluntario": [
		"El fuego mantiene a raya la niebla.",
		"Otro día más en pie, equipo.",
		"Si cae un muro, se levanta más fuerte.",
	],
	"exploradora": [
		"El café caliente salva la guardia.",
		"Los senderos del norte están despejados.",
		"Cuidado con los corredores en la niebla.",
	],
	"cazador": [
		"Postas limpias y buen ojo.",
		"El bosque está muy callado hoy.",
		"Que nadie salga sin recargar.",
	],
	"soldado": [
		"Perímetro asegurado y calma.",
		"Los focos cubren bien el camino.",
		"Listo para entrar en formación.",
	],
	"francotiradora": [
		"Desde la loma se ven las estrellas claras.",
		"Viento suave hacia el este.",
		"Los blindados no me duran dos tiros.",
	],
	"comando": [
		"Lleva granadas de sobra al frente.",
		"Buena cobertura en esta base.",
		"Las luces del valle vuelven poco a poco.",
	],
}
const FRASES_CELEBRACION := [
	"¡Esa mejora sí se nota!",
	"¡Menudo refuerzo para la base!",
	"¡El taller echa chispas!",
]

var partida: Partida
var es_demo := false
var _panel_mando: Control
var _mapa_estelar: Control
var _combate: Node2D
var _hover_est := ""
var _hover_est_vis := ""
var _hover_alpha := 0.0
var _tooltip_t := 0.0
var _tiempo := 0.0
var _aviso := ""

# Transición suave entre las 5 fases visuales
var _fase_actual := 0
var _fase_anterior := 0
var _fade_fase := 1.0
var _sweep_fase := 1.0
var _shake := 0.0
var _fase_demo_override := -1 # Solo usado por F5 en modo --campamento

# Partículas vivas y reacciones
var _chispas: Array[Dictionary] = []
var _humos: Array[Dictionary] = []
var _luciernagas: Array[Dictionary] = []
var _estrellas_cielo: Array[Dictionary] = []
var _rafaga_obra: Array[Dictionary] = []
var _flash_obra := 0.0
var _escape_humos: Array[Dictionary] = []
var _tokens_llegada: Array[Dictionary] = []
var _chispas_taller: Array[Dictionary] = []
var _corazones_perro: Array[Dictionary] = []
var _motas_obs: Array[Dictionary] = []
var _polvo_faros: Array[Dictionary] = []
var _obra_glow_t: Dictionary = {}
var _ing_entusiasmo := 0.0
var _perro_feliz_t := 0.0
var _proximo_taller := 1.2
var _fondo_sprite: Sprite2D
var _ajustes_panel: Control
var _fondo_mat: ShaderMaterial
var _mask_imgs: Array[Image] = []
var _glow_tex: ImageTexture
var _flash_obra_id := 0
var _flash_obra_col := ORO
var _banner_obra_texto := ""
var _banner_obra_col := ORO
var _banner_obra_t := 0.0

# Rutina viva de los miembros del pelotón
var _agentes: Dictionary = {} # clase -> {pos, objetivo, pausa, mirando_der, paso_t}
var _charla_clase := ""
var _charla_texto := ""
var _charla_t := 0.0
var _prox_charla := 5.0
var _rng := RandomNumberGenerator.new()
var _fase_martillo := 0.0
var _frame_demo_alt := false # Usado por captura si se fuerza Frame B para inspección

func _ready() -> void:
	name = "Campamento"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.seed = 4077
	_glow_tex = _crear_glow_tex()
	_inicializar_particulas()
	_mask_imgs.clear()
	for mt in MASK_FONDOS:
		_mask_imgs.append(mt.get_image())
	if partida == null:
		var datos := Catalogo.cargar("expedicion_pinar")
		partida = Partida.new(datos, 19026)
		partida.campana_extendida = true
		es_demo = true
		for z in range(1, 3):
			partida.maestria.registrar_liberacion(z)
		partida.maestria.componentes_extra = 7
		partida._saldo = 220
	_fase_actual = _calcular_fase_visual()
	_fase_anterior = _fase_actual
	_fondo_sprite = Sprite2D.new()
	_fondo_sprite.name = "FondoSiluetas"
	_fondo_sprite.centered = false
	_fondo_sprite.z_index = -1
	_fondo_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fondo_mat = ShaderMaterial.new()
	_fondo_mat.shader = RESALTE_SHADER
	_fondo_sprite.material = _fondo_mat
	_fondo_sprite.texture = FONDOS[_fase_actual]
	add_child(_fondo_sprite)
	_actualizar_shader_fondo()
	_panel_mando = preload("res://partida/ejercito_panel.gd").new()
	add_child(_panel_mando)
	_panel_mando.cerrar.connect(_cerrar_modales)
	_panel_mando.cambio_estado.connect(_cambio)
	_panel_mando.obra_construida.connect(_al_construir_obra)
	_mapa_estelar = preload("res://campamento/mapa_estelar.gd").new()
	add_child(_mapa_estelar)
	_mapa_estelar.cerrar.connect(_cerrar_modales)
	_mapa_estelar.cambio_estrellas.connect(_cambio)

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

func _inicializar_particulas() -> void:
	_chispas.clear()
	for i in 36:
		_chispas.append({
			"ox": _rng.randf_range(-24.0, 24.0),
			"vel": _rng.randf_range(36.0, 82.0),
			"fase": _rng.randf_range(0.0, 1.0),
			"tam": _rng.randf_range(2.0, 4.0),
			"deriva": _rng.randf_range(8.0, 24.0),
		})
	_humos.clear()
	for i in 12:
		_humos.append({
			"fase": float(i) / 12.0,
			"ox": _rng.randf_range(-10.0, 10.0),
			"rad": _rng.randf_range(10.0, 22.0),
		})
	_luciernagas.clear()
	for i in 18:
		_luciernagas.append({
			"base": Vector2(_rng.randf_range(60.0, 1540.0), _rng.randf_range(170.0, 560.0)),
			"amp": Vector2(_rng.randf_range(14.0, 36.0), _rng.randf_range(8.0, 20.0)),
			"vel": _rng.randf_range(0.5, 1.3),
			"fase": _rng.randf_range(0.0, TAU),
		})
	_estrellas_cielo.clear()
	for i in 48:
		_estrellas_cielo.append({
			"pos": Vector2(_rng.randf_range(30.0, 1570.0), _rng.randf_range(92.0, 240.0)),
			"tam": _rng.randf_range(1.2, 2.6),
			"fase": _rng.randf_range(0.0, TAU),
			"vel": _rng.randf_range(1.2, 3.0),
		})
	_escape_humos.clear()
	for i in 6:
		_escape_humos.append({"fase": float(i) / 6.0, "ox": _rng.randf_range(-4.0, 4.0)})
	_motas_obs.clear()
	for i in 18:
		_motas_obs.append({
			"ox": _rng.randf_range(-58.0, 58.0),
			"vel": _rng.randf_range(0.18, 0.36),
			"fase": float(i) / 18.0,
			"tam": _rng.randf_range(1.6, 3.0),
		})
	_polvo_faros.clear()
	for i in 14:
		_polvo_faros.append({
			"u": float(i) / 14.0,
			"v": _rng.randf_range(-0.42, 0.42),
			"vel": _rng.randf_range(0.18, 0.40),
			"tam": _rng.randf_range(1.2, 2.6),
		})

func _calcular_fase_visual() -> int:
	if _fase_demo_override >= 0:
		return clampi(_fase_demo_override, 0, 4)
	if partida == null:
		return 0
	var era_n := clampi(int(partida.era_efectiva()), 0, 3)
	if partida.mundo.campana_completada and (era_n >= 3 or partida.constelacion.esta_encendida("OMEGA")):
		return 4
	return era_n

func _plural(n: int, sing: String, plur: String) -> String:
	return ("%d %s" if n == 1 else "%d %s") % [n, sing if n == 1 else plur]

func _cambio() -> void:
	var nueva := _calcular_fase_visual()
	if nueva != _fase_actual:
		_fase_anterior = _fase_actual
		_fase_actual = nueva
		_fade_fase = 0.0
		_sweep_fase = 0.0
		_shake = 4.5
		_ing_entusiasmo = 2.4
		_disparar_rafaga_obra(Vector2(340, 560), 42, ORO)
	cambio_estado.emit()
	queue_redraw()

func _al_construir_obra(id: String) -> void:
	var pos := Vector2(320, 540)
	var col := VERDE
	var flash_id := 2
	var banner := ""
	if id == "estacas_camp":
		pos = Vector2(680, 420)
		col = ORO
		banner = "¡Obra construida: Estacas de Frente!"
	elif id == "taller_camp":
		pos = TALLER_POS
		col = ORO
		banner = "¡Obra construida: Taller de Campamento!"
	elif id == "almacen_camp":
		pos = Vector2(360, 740)
		col = CIELO
		banner = "¡Obra construida: Almacén de Suministros!"
	elif id.begins_with("era_"):
		_fase_demo_override = -1
		pos = Vector2(320, 500)
		col = ORO
		var nom_era := str(MejCamp.OBRAS.get(id, {}).get("nombre", "Nueva Era")).replace("Era · ", "")
		banner = "¡Base evolucionada a %s!" % nom_era.to_upper()
		_cambio()
	elif id.begins_with("doctrina_"):
		pos = BANNER_POS
		var d_id := id.substr("doctrina_".length())
		if MejCamp.DOCTRINAS.has(d_id):
			col = MejCamp.DOCTRINAS[d_id].color
			banner = "¡Doctrina activa: %s!" % str(MejCamp.DOCTRINAS[d_id].nombre)
	_disparar_rafaga_obra(pos, 32, col)
	_flash_obra = 1.0
	_flash_obra_id = flash_id
	_flash_obra_col = col
	_ing_entusiasmo = 2.4
	_obra_glow_t[id] = 2.6
	if partida != null and not partida.descubrimiento.conocidas.is_empty():
		var cel_pick := str(partida.descubrimiento.conocidas[_rng.randi_range(0, partida.descubrimiento.conocidas.size() - 1)])
		if ESCENAS_CLASE.has(cel_pick):
			_charla_clase = cel_pick
			_charla_texto = FRASES_CELEBRACION[_rng.randi_range(0, FRASES_CELEBRACION.size() - 1)]
			_charla_t = 3.8
			_prox_charla = 10.0
	if not banner.is_empty():
		_banner_obra_texto = banner
		_banner_obra_col = col
		_banner_obra_t = 3.2
	_actualizar_shader_fondo()
	queue_redraw()

func _disparar_rafaga_obra(origen: Vector2, cant: int, col: Color) -> void:
	for i in cant:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(60.0, 210.0)
		_rafaga_obra.append({
			"pos": origen + Vector2(_rng.randf_range(-40.0, 40.0), _rng.randf_range(-24.0, 24.0)),
			"vel": Vector2(cos(ang), sin(ang) - 0.55) * spd,
			"vida": _rng.randf_range(0.55, 1.1),
			"max_vida": 1.1,
			"tam": _rng.randf_range(3.0, 6.0),
			"col": col if i % 2 == 0 else PAPEL,
		})

func _disparar_ritual_llegada(comp_gan: int, mer_gan: int) -> void:
	for i in mini(maxi(comp_gan, 0), 6):
		_tokens_llegada.append({
			"inicio": Vector2(1290, 675) + Vector2(_rng.randf_range(-25.0, 25.0), _rng.randf_range(-16.0, 16.0)),
			"fin": Vector2(690, 40),
			"t": -float(i) * 0.14,
			"dur": 0.95,
			"col": CIELO,
			"tipo": "comp",
		})
	for i in mini(maxi(mer_gan, 0), 6):
		_tokens_llegada.append({
			"inicio": Vector2(1290, 675) + Vector2(_rng.randf_range(-25.0, 25.0), _rng.randf_range(-16.0, 16.0)),
			"fin": Vector2(920, 40),
			"t": -0.08 - float(i) * 0.14,
			"dur": 0.95,
			"col": VERDE,
			"tipo": "mer",
		})

func vincular_partida(p: Partida, demo: bool = false) -> void:
	partida = p
	es_demo = demo
	_fase_actual = _calcular_fase_visual()
	_fase_anterior = _fase_actual
	_fade_fase = 1.0
	queue_redraw()

func _modal_abierto() -> bool:
	return (_panel_mando != null and _panel_mando.abierto) or (_mapa_estelar != null and _mapa_estelar.abierto) or (_ajustes_panel != null and _ajustes_panel.visible) or _combate != null

func _abrir_ajustes() -> void:
	if _modal_abierto():
		return
	var panel: Control = preload("res://inicio/ajustes_panel.gd").new()
	panel.permitir_perfiles = false
	panel.tema_actual = "campamento"
	panel.cerrar.connect(_cerrar_ajustes, CONNECT_DEFERRED)
	_ajustes_panel = panel
	add_child(panel)

func _cerrar_ajustes() -> void:
	if _ajustes_panel == null:
		return
	_ajustes_panel.queue_free()
	_ajustes_panel = null
	queue_redraw()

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
			_panel_mando.abrir_panel(partida, 0, es_demo, false)
		"base":
			_panel_mando.abrir_panel(partida, 2, es_demo, true)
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
	var esc: Node2D = preload("res://partida/defensa.tscn").instantiate()
	esc.oleada = "expedicion_pinar"
	_combate = esc
	add_child(esc)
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
	var p_comb = _combate.reloj.partida
	var guard: Dictionary = p_comb.guardar_ejercito(false)
	partida.cargar_ejercito(guard)
	var s_comb: Dictionary = p_comb.instantanea()
	if s_comb.has("parte"):
		var parte: Dictionary = s_comb.parte
		var comp_g := int(parte.get("ganancia_componentes", 0))
		var mer_g := 2 if bool(parte.get("sellado", false)) else 3
		_disparar_ritual_llegada(comp_g, mer_g)
		_aviso = "¡De vuelta a la hoguera! %s · %d bajas · %d monedas." % [
			"Zona liberada" if bool(parte.get("sellado", false)) else "Retirada al campamento",
			int(parte.get("bajas", 0)), int(parte.get("monedas", 0))
		]
	else:
		_aviso = "De vuelta al Campamento. Tus estrellas y mejoras siguen activas."
	_combate.queue_free()
	_combate = null
	_cambio()

func _actualizar_agentes(delta: float, conocidas: Array) -> void:
	_prox_charla -= delta
	if _charla_t > 0.0:
		_charla_t -= delta
	elif _prox_charla <= 0.0 and not conocidas.is_empty():
		var pick := str(conocidas[_rng.randi_range(0, conocidas.size() - 1)])
		if ESCENAS_CLASE.has(pick):
			_charla_clase = pick
			var lista: Array = FRASES_POR_CLASE.get(pick, ["Otro día más en pie, equipo."])
			_charla_texto = str(lista[_rng.randi_range(0, lista.size() - 1)])
			_charla_t = 4.2
			_prox_charla = _rng.randf_range(9.0, 15.0)

func _acariciar_perro() -> void:
	_perro_feliz_t = 1.8
	for i in 4:
		_corazones_perro.append({
			"pos": PERRO_POS + Vector2(_rng.randf_range(-14.0, 14.0), -44.0 - float(i) * 6.0),
			"vel": Vector2(_rng.randf_range(-16.0, 16.0), -36.0 - float(i) * 7.0),
			"vida": 1.25 + float(i) * 0.14,
			"max_vida": 1.65,
		})
	queue_redraw()

func _dibujar_corazon(centro: Vector2, s: float, col: Color) -> void:
	draw_circle(centro + Vector2(-s * 0.45, -s * 0.2), s * 0.55, col)
	draw_circle(centro + Vector2(s * 0.45, -s * 0.2), s * 0.55, col)
	draw_colored_polygon(PackedVector2Array([
		centro + Vector2(-s * 0.95, 0.0),
		centro + Vector2(s * 0.95, 0.0),
		centro + Vector2(0.0, s * 1.1),
	]), col)

func _process(delta: float) -> void:
	if _combate != null:
		return
	_tiempo += delta
	if _fade_fase < 1.0:
		_fade_fase = minf(1.0, _fade_fase + delta * 1.55)
	if _sweep_fase < 1.0:
		_sweep_fase = minf(1.0, _sweep_fase + delta * 1.20)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 13.0)
	if _ing_entusiasmo > 0.0:
		_ing_entusiasmo = maxf(0.0, _ing_entusiasmo - delta)
	if _perro_feliz_t > 0.0:
		_perro_feliz_t = maxf(0.0, _perro_feliz_t - delta)
	if _flash_obra > 0.0:
		_flash_obra = maxf(0.0, _flash_obra - delta * 1.45)
	if _banner_obra_t > 0.0:
		_banner_obra_t = maxf(0.0, _banner_obra_t - delta)
	for ok_id in _obra_glow_t.keys():
		var nt := float(_obra_glow_t[ok_id]) - delta
		if nt <= 0.0:
			_obra_glow_t.erase(ok_id)
		else:
			_obra_glow_t[ok_id] = nt

	# Interpolación suave de resalte de silueta y tooltip
	if not _modal_abierto() and not _hover_est.is_empty():
		_hover_est_vis = _hover_est
		_hover_alpha = minf(1.0, _hover_alpha + delta * 6.5)
		_tooltip_t = minf(1.0, _tooltip_t + delta * 7.2)
	else:
		_hover_alpha = maxf(0.0, _hover_alpha - delta * 6.0)
		_tooltip_t = maxf(0.0, _tooltip_t - delta * 7.5)
		if _hover_alpha <= 0.005:
			_hover_est_vis = ""

	# Actualizar chispas de soldadura del Taller sincronizadas con el martillo (con rebote en el suelo)
	var taller_vivo := _fase_actual >= 1 or (partida != null and "taller_camp" in partida.campamento.obras)
	if taller_vivo:
		var vel_m := 2.75 if _ing_entusiasmo > 0.0 else 1.45
		var prev_m := _fase_martillo
		_fase_martillo = fmod(_fase_martillo + delta * vel_m, 1.0)
		if prev_m < 0.58 and _fase_martillo >= 0.58:
			var cant_sp := 20 if _ing_entusiasmo > 0.0 else 12
			for i in cant_sp:
				_chispas_taller.append({
					"pos": TALLER_POS + Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-3.0, 3.0)),
					"vel": Vector2(_rng.randf_range(-78.0, 78.0), _rng.randf_range(-110.0, -34.0)),
					"vida": _rng.randf_range(0.36, 0.85),
				})
	for i in range(_chispas_taller.size() - 1, -1, -1):
		var c: Dictionary = _chispas_taller[i]
		c.vida -= delta
		c.vel.y += 210.0 * delta
		c.pos += c.vel * delta
		if c.pos.y >= 638.0 and c.vel.y > 0.0:
			c.pos.y = 638.0
			c.vel.y *= -0.44
			c.vel.x *= 0.72
		if c.vida <= 0.0:
			_chispas_taller.remove_at(i)

	# Actualizar corazones del Perro
	for i in range(_corazones_perro.size() - 1, -1, -1):
		var cz: Dictionary = _corazones_perro[i]
		cz.vida -= delta
		cz.pos += cz.vel * delta
		cz.vel.x = sin(_tiempo * 5.0 + float(i)) * 18.0
		if cz.vida <= 0.0:
			_corazones_perro.remove_at(i)

	# Actualizar ráfaga de obra
	for i in range(_rafaga_obra.size() - 1, -1, -1):
		var p: Dictionary = _rafaga_obra[i]
		p.vida -= delta
		p.vel.y += 160.0 * delta
		p.pos += p.vel * delta
		if p.vida <= 0.0:
			_rafaga_obra.remove_at(i)

	# Actualizar tokens de llegada
	for i in range(_tokens_llegada.size() - 1, -1, -1):
		var tk: Dictionary = _tokens_llegada[i]
		tk.t += delta
		if tk.t >= tk.dur:
			_tokens_llegada.remove_at(i)

	if partida != null:
		_actualizar_agentes(delta, partida.descubrimiento.conocidas)

	# Seguir redibujando siempre (incluso detrás del panel lateral derecho de Taller)
	_actualizar_shader_fondo()
	if _mapa_estelar == null or not _mapa_estelar.abierto:
		queue_redraw()

func _color_estacion(id_e: String) -> Color:
	for est in ESTACIONES:
		if str(est.id) == id_e:
			return est.color
	return ORO

func _mask_pixel_id(img: Image, px: int, py: int) -> int:
	var x := clampi(px, 0, img.get_width() - 1)
	var y := clampi(py, 0, img.get_height() - 1)
	var r := img.get_pixel(x, y).r
	return int(floor(r * 4.0 + 0.5))

func _estacion_en_punto(pos: Vector2) -> String:
	if _mask_imgs.is_empty():
		return ""
	var img: Image = _mask_imgs[clampi(_fase_actual, 0, _mask_imgs.size() - 1)]
	var px := int(pos.x)
	var py := int(pos.y)
	var id_m := _mask_pixel_id(img, px, py)
	if id_m == 0:
		for off in [Vector2i(6, 0), Vector2i(-6, 0), Vector2i(0, 6), Vector2i(0, -6)]:
			var near := _mask_pixel_id(img, px + off.x, py + off.y)
			if near > 0:
				id_m = near
				break
	return str(MASK_ID_ESTACION.get(id_m, ""))

func _actualizar_shader_fondo() -> void:
	if _fondo_sprite == null or _fondo_mat == null:
		return
	var ocultar: bool = _combate != null or (_mapa_estelar != null and bool(_mapa_estelar.abierto))
	_fondo_sprite.visible = not ocultar
	if ocultar:
		return
	_fondo_sprite.texture = FONDOS[clampi(_fase_actual, 0, FONDOS.size() - 1)]
	var sin_vib: bool = not Ajustes.vibracion_activa() or Ajustes.movimiento_reducido()
	var sh_off := Vector2.ZERO if sin_vib else (Vector2(sin(_tiempo * 55.0), cos(_tiempo * 48.0)) * _shake if _shake > 0.0 else Vector2.ZERO)
	_fondo_sprite.position = sh_off
	_fondo_mat.set_shader_parameter("prev_tex", FONDOS[clampi(_fase_anterior, 0, FONDOS.size() - 1)])
	_fondo_mat.set_shader_parameter("fade_t", _fade_fase)
	_fondo_mat.set_shader_parameter("sweep_t", _sweep_fase)
	_fondo_mat.set_shader_parameter("mask_tex", MASK_FONDOS[clampi(_fase_actual, 0, MASK_FONDOS.size() - 1)])
	var pulso := 0.5 + 0.5 * sin(_tiempo * 3.8)
	var flicker := clampf(0.5 + 0.3 * sin(_tiempo * 7.4) + 0.2 * cos(_tiempo * 12.1), 0.0, 1.0)
	_fondo_mat.set_shader_parameter("pulse", pulso)
	_fondo_mat.set_shader_parameter("fire_flicker", flicker)
	_fondo_mat.set_shader_parameter("dawn_mix", 1.0 if _fase_actual == 4 else 0.0)
	var hover_id := 0
	var hover_col := ORO
	var est_vis := _hover_est_vis if not _hover_est_vis.is_empty() else _hover_est
	if not _modal_abierto() and not est_vis.is_empty() and _hover_alpha > 0.004:
		hover_id = int(ESTACION_MASK_ID.get(est_vis, 0))
		hover_col = _color_estacion(est_vis)
	_fondo_mat.set_shader_parameter("hover_id", hover_id)
	_fondo_mat.set_shader_parameter("hover_alpha", _hover_alpha)
	_fondo_mat.set_shader_parameter("hover_color", hover_col)
	var primera := partida != null and not es_demo and partida.visitar() == 0 and not partida.progreso.derrotas
	_fondo_mat.set_shader_parameter("hint_id", 4 if (primera and hover_id == 0 and not _modal_abierto()) else 0)
	if primera and hover_id == 0:
		_fondo_mat.set_shader_parameter("hover_color", CORAL)
	_fondo_mat.set_shader_parameter("flash_id", _flash_obra_id)
	_fondo_mat.set_shader_parameter("flash_t", _flash_obra)
	_fondo_mat.set_shader_parameter("flash_color", _flash_obra_col)

func _sobre_estacion(est: Dictionary, pos: Vector2) -> bool:
	return _estacion_en_punto(pos) == str(est.id)

func _input(e: InputEvent) -> void:
	if _modal_abierto() or partida == null:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		return
	if e is InputEventMouseMotion:
		var prev := _hover_est
		var mp: Vector2 = get_local_mouse_position()
		_hover_est = _estacion_en_punto(mp)
		var sobre_salir := Rect2(1408, 16, 174, 46).has_point(mp) or Rect2(1308, 16, 92, 46).has_point(mp)
		var sobre_perro := _hover_est.is_empty() and mp.distance_to(PERRO_POS + Vector2(0, -20)) <= 48.0
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if (not _hover_est.is_empty() or sobre_salir or sobre_perro) else Input.CURSOR_ARROW)
		if prev != _hover_est:
			_actualizar_shader_fondo()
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
			KEY_F5:
				if es_demo:
					_fase_demo_override = ((_fase_actual + 1) % 5)
					_cambio()
					_aviso = "Vista previa: Fase %d/4 · %s" % [_fase_actual, ["Refugio", "Puesto Avanzado", "Operaciones", "Cuartel de Mando", "Amanecer de Zona Cero"][_fase_actual]]
					get_viewport().set_input_as_handled()
			KEY_F6:
				if es_demo:
					_disparar_rafaga_obra(TALLER_POS, 30, ORO)
					_disparar_ritual_llegada(3, 3)
					_flash_obra = 1.0
					_flash_obra_id = 2
					_flash_obra_col = ORO
					_banner_obra_texto = "Efecto de obra y llegada de recursos"
					_banner_obra_col = ORO
					_banner_obra_t = 2.6
					_actualizar_shader_fondo()
					get_viewport().set_input_as_handled()
			KEY_F9:
				_abrir_ajustes()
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
		if Rect2(1308, 16, 92, 46).has_point(pos):
			_abrir_ajustes()
			get_viewport().set_input_as_handled()
			return
		if Rect2(1408, 16, 174, 46).has_point(pos):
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
		if pos.distance_to(PERRO_POS + Vector2(0, -20)) <= 48.0:
			_acariciar_perro()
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
			var era_eff := int(partida.era_efectiva())
			for id in MejCamp.OBRAS_ORDEN:
				if bool(partida.campamento.puede_construir_obra(id, comp, era_eff).ok):
					return true
			for id in MejCamp.DOCTRINAS_ORDEN:
				if bool(partida.campamento.puede_desbloquear_doctrina(id, comp).ok):
					return true
			return false
	return false

func _dibujar_hoguera_viva(pulso: float) -> void:
	# 1. Luz cálida radial suave sobre el suelo y piedras (sin aros/discos de borde duro)
	_dibujar_luz_suave(FUEGO_POS + Vector2(0, 14), 205.0 + pulso * 24.0, Color(1.0, 0.56, 0.16, 0.24))
	# 2. Humo suave ascendente
	for hm in _humos:
		var u := fmod(_tiempo * 0.16 + float(hm.fase), 1.0)
		var px := FUEGO_POS.x + float(hm.ox) + u * 36.0 + sin(_tiempo * 1.4 + float(hm.fase) * TAU) * 9.0
		var py := FUEGO_POS.y - 42.0 - u * 165.0
		var rad := float(hm.rad) * (0.7 + u * 1.45)
		var alf := sin(u * PI) * (0.14 if _fase_actual < 4 else 0.08)
		_dibujar_luz_suave(Vector2(px, py), rad, Color(0.75, 0.78, 0.85, alf))
	# 3. Resplandor radial orgánico del núcleo
	var osc1 := sin(_tiempo * 7.8) * 3.0
	var osc2 := cos(_tiempo * 9.3) * 2.5
	_dibujar_luz_suave(FUEGO_POS + Vector2(osc1 * 0.4, -4.0), 54.0 + pulso * 10.0, Color(1.0, 0.52, 0.14, 0.24))
	_dibujar_luz_suave(FUEGO_POS + Vector2(-osc2 * 0.3, -12.0), 32.0 + pulso * 6.0, Color(1.0, 0.84, 0.30, 0.28))
	_dibujar_luz_suave(FUEGO_POS + Vector2(osc1 * 0.25, -22.0 + osc2), 18.0 + pulso * 4.0, Color(1.0, 0.96, 0.74, 0.32))
	# Lengüetas diminutas pixel art animadas
	for si in 4:
		var ph := _tiempo * (6.8 + float(si) * 1.2) + float(si) * 1.7
		var sx := (float(si) - 1.5) * 9.0 + sin(ph) * 4.0
		var sy := -20.0 - fmod(_tiempo * 28.0 + float(si) * 11.0, 32.0)
		draw_rect(Rect2(roundf(FUEGO_POS.x + sx), roundf(FUEGO_POS.y + sy), 3.0, 5.0), Color(1.0, 0.78, 0.26, 0.72))
	# 4. Chispas ascendentes con deriva de viento
	for ch in _chispas:
		var u := fmod(_tiempo * float(ch.vel) / 170.0 + float(ch.fase), 1.0)
		var px := FUEGO_POS.x + float(ch.ox) + sin(_tiempo * 3.1 + float(ch.fase) * TAU) * float(ch.deriva) * u + u * 18.0
		var py := FUEGO_POS.y - 14.0 - u * 170.0
		var col_ch := Color(1.0, 0.82 - 0.38 * u, 0.28, (1.0 - u) * 0.95)
		draw_rect(Rect2(roundf(px), roundf(py), float(ch.tam), float(ch.tam)), col_ch)

func _dibujar_sprite_camp(sheet_num: int, col: int, row: int, pie: Vector2, tam: float, flip_x: bool, tinte: Color, shadow_w: float, scale_y: float = 1.0) -> void:
	var tex: Texture2D = PERS_CAMP_1 if sheet_num == 1 else PERS_CAMP_2
	var src := Rect2(float(col) * 256.0, float(row) * 256.0, 256.0, 256.0)
	# Sombra suave de contacto en tierra/losa/banco
	if shadow_w > 0.0:
		draw_colored_polygon(PackedVector2Array([
			pie + Vector2(-shadow_w, -2.0), pie + Vector2(shadow_w, -2.0),
			pie + Vector2(shadow_w - 4.0, 7.0), pie + Vector2(-shadow_w + 4.0, 7.0),
		]), Color(0.03, 0.05, 0.09, 0.48))
	var pie_off_y := 244.0 / 256.0 * tam
	var sx := -1.0 if flip_x else 1.0
	draw_set_transform(pie, 0.0, Vector2(sx, scale_y))
	draw_texture_rect_region(tex, Rect2(-tam * 0.5, -pie_off_y, tam, tam), src, tinte)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _dibujar_volutas(origen: Vector2, color: Color, cant: int, alto: float, vel: float, tam_ini: float) -> void:
	for i in cant:
		var u := fmod(_tiempo * vel + float(i) / float(cant), 1.0)
		var px := origen.x + sin(_tiempo * 2.2 + float(i) * 1.9) * (3.0 + u * 8.0) + u * 6.0
		var py := origen.y - u * alto
		var a := sin(u * PI) * color.a * 1.45
		_dibujar_luz_suave(Vector2(px, py), (tam_ini + u * 4.5) * 1.65, Color(color.r, color.g, color.b, a))

func _dibujar_estacion_icon(est: Dictionary, rc: Rect2) -> void:
	match str(est.ico_tipo):
		"hud":
			UiEra.icono_hud(self, rc, int(est.ico_id))
		"obra":
			UiEra.icono_obra(self, rc, str(est.ico_id))
		"telescopio":
			draw_texture_rect(UiEra.TELESCOPIO, rc, false)

func _draw() -> void:
	if partida == null or _combate != null:
		return
	var est_ej: Dictionary = partida.estado_ejercito()
	var era: Dictionary = est_ej.era
	var era_niv := clampi(_fase_actual, 0, 3)
	var rango: Dictionary = est_ej.rango
	var acento: Color = ORO if _fase_actual == 4 else era.color_acento
	var pulso := 0.5 + 0.5 * sin(_tiempo * 3.8)
	var rapido := 0.5 + 0.5 * sin(_tiempo * 7.2)

	# 1. El fondo 3/4 y el resalte real de siluetas se dibujan en _fondo_sprite (shader).
	_actualizar_shader_fondo()

	# 2. Cielo nocturno vivo: titileo estelar + constelación real encendida
	var constel = partida.constelacion
	var sky_alpha := 0.58 if _fase_actual == 4 else 1.0
	for es in _estrellas_cielo:
		var tw := 0.35 + 0.65 * sin(_tiempo * float(es.vel) + float(es.fase))
		draw_circle(es.pos, float(es.tam), Color(0.92, 0.96, 1.0, tw * 0.45 * sky_alpha))
	var sky_center := Vector2(790, 152)
	if constel.esta_encendida("OMEGA"):
		_dibujar_luz_suave(Vector2(790, 148), 240.0, Color(1.0, 0.86, 0.48, 0.16))
	for par in ConstCamp.ARISTAS:
		var a: String = str(par[0])
		var b: String = str(par[1])
		if constel.esta_encendida(a) and constel.esta_encendida(b):
			var pa: Vector2 = sky_center + ConstCamp.ESTRELLAS[a].pos * Vector2(0.42, 0.13)
			var pb: Vector2 = sky_center + ConstCamp.ESTRELLAS[b].pos * Vector2(0.42, 0.13)
			draw_line(pa, pb, Color(1.0, 0.84, 0.46, 0.45 * sky_alpha), 1.5)
	for id in constel.encendidas:
		if not ConstCamp.ESTRELLAS.has(id): continue
		var ps: Vector2 = sky_center + ConstCamp.ESTRELLAS[id].pos * Vector2(0.42, 0.13)
		var r_s := 4.8 if bool(ConstCamp.ESTRELLAS[id].get("mayor", false)) else 3.0
		_dibujar_luz_suave(ps, r_s * 3.6, Color(1.0, 0.86, 0.48, 0.42 * sky_alpha))
		draw_circle(ps, r_s * 0.72, Color(1.0, 0.96, 0.82, 0.95 * sky_alpha))

	# 3. Focos perimetrales volumétricos muy sutiles (Era 1..3)
	if _fase_actual >= 2 and _fase_actual <= 3:
		var col_foco := Color(0.45, 0.86, 1.0, 0.055)
		var barr1 := -0.45 + sin(_tiempo * 0.65) * 0.22
		var barr2 := 0.35 + cos(_tiempo * 0.58) * 0.20
		for pair in [[Vector2(582, 318), barr1], [Vector2(862, 296), barr2]]:
			var fo: Vector2 = pair[0]
			var ang: float = float(pair[1])
			var d_base := Vector2(sin(ang), -0.26 - 0.10 * cos(ang)).normalized()
			var perp := Vector2(-d_base.y, d_base.x)
			draw_colored_polygon(PackedVector2Array([fo, fo + d_base * 190.0 + perp * 42.0, fo + d_base * 190.0 - perp * 42.0]), col_foco)
			draw_colored_polygon(PackedVector2Array([fo, fo + d_base * 130.0 + perp * 24.0, fo + d_base * 130.0 - perp * 24.0]), Color(0.75, 0.96, 1.0, 0.04))
	elif _fase_actual == 1:
		# En Era 1 las luminarias ya apuntan hacia el interior: realzar suavemente su brillo cálido
		for lp1 in [Vector2(564, 344), Vector2(834, 344)]:
			_dibujar_luz_suave(lp1, 44.0 + pulso * 8.0, Color(1.0, 0.80, 0.42, 0.22))

	# 4. Haces de faros vivos en el Vehículo + polvo iluminado + humo suave de escape
	var hov_exp := _hover_est == "expedicion"
	var vib_v := Vector2(sin(_tiempo * 38.0) * 0.8, cos(_tiempo * 44.0) * 0.6) if hov_exp else Vector2.ZERO
	var beam_a := 0.22 if hov_exp else 0.08 + pulso * 0.03
	var faro_orig := FAROS_POS + vib_v
	var faro_pts := PackedVector2Array([faro_orig, Vector2(1590, 560), Vector2(1600, 695), faro_orig + Vector2(10, 34)])
	draw_colored_polygon(faro_pts, Color(1.0, 0.87, 0.50, beam_a))
	var polvo_a := 0.52 if hov_exp else 0.22
	for pf in _polvo_faros:
		var up := fmod(_tiempo * float(pf.vel) + float(pf.u), 1.0)
		var p_top := faro_orig.lerp(Vector2(1590, 575), up)
		var p_bot := (faro_orig + Vector2(10, 34)).lerp(Vector2(1600, 685), up)
		var pp_f := p_top.lerp(p_bot, 0.5 + float(pf.v))
		draw_circle(pp_f, float(pf.tam), Color(1.0, 0.94, 0.72, sin(up * PI) * polvo_a))
	for eh in _escape_humos:
		var ue := fmod(_tiempo * (0.95 if hov_exp else 0.65) + float(eh.fase), 1.0)
		var pe := ESCAPE_POS + vib_v + Vector2(-ue * 38.0 + float(eh.ox), -ue * 28.0)
		_dibujar_luz_suave(pe, (5.0 + ue * 12.0) * 1.5, Color(0.75, 0.80, 0.86, sin(ue * PI) * (0.34 if hov_exp else 0.22)))

	# 5. Taller: Ingeniero Nano Banana martilleando + forja activa + chispas con rebote
	if _fase_actual >= 1 or "taller_camp" in partida.campamento.obras:
		var ing_row := 1 if (_fase_martillo >= 0.50 and _fase_martillo <= 0.78) else 0
		var ing_pos := INGENIERO_POS_ERA0 if _fase_actual == 0 else (INGENIERO_POS_ERA1 if _fase_actual == 1 else INGENIERO_POS)
		var ing_br := 1.0 + sin(_tiempo * (5.2 if _ing_entusiasmo > 0.0 else 2.6)) * 0.015
		_dibujar_sprite_camp(2, 2, ing_row, ing_pos, INGENIERO_TAM, false, Color(1.0, 0.92, 0.78), 22.0, ing_br)
	if "taller_camp" in partida.campamento.obras:
		var p_forja := (INGENIERO_POS_ERA0 + Vector2(-24, -18)) if _fase_actual == 0 else (TALLER_POS + Vector2(-6, 6))
		_dibujar_luz_suave(p_forja, 54.0 + rapido * 14.0, Color(1.0, 0.46, 0.12, 0.26 + 0.08 * rapido))
	if not _chispas_taller.is_empty():
		var p_ch := (INGENIERO_POS_ERA0 + Vector2(-26, -34)) if _fase_actual == 0 else TALLER_POS
		_dibujar_luz_suave(p_ch, 58.0 + rapido * 16.0, Color(1.0, 0.72, 0.25, 0.34))
		for cs in _chispas_taller:
			var ac := clampf(float(cs.vida) / 0.55, 0.0, 1.0)
			var off_ch := Vector2(108, 70) if _fase_actual == 0 else Vector2.ZERO
			draw_rect(Rect2(cs.pos + off_ch, Vector2(3, 3)), Color(1.0, 0.90, 0.42, ac))

	# Luz cálida del Almacén cuando está construido
	if "almacen_camp" in partida.campamento.obras:
		var p_alm := Vector2(376, 774) if _fase_actual <= 1 else Vector2(355, 795)
		_dibujar_luz_suave(p_alm, 88.0 + pulso * 12.0, Color(1.0, 0.74, 0.30, 0.22 + 0.06 * pulso))
		_dibujar_luz_suave(p_alm + Vector2(0, -10), 24.0 + rapido * 4.0, Color(1.0, 0.90, 0.55, 0.34))
		for ai in 3:
			var au := fmod(_tiempo * 0.45 + float(ai) / 3.0, 1.0)
			_dibujar_luz_suave(p_alm + Vector2(sin(_tiempo * 2.0 + float(ai)) * 12.0, -au * 38.0), 4.5, Color(1.0, 0.90, 0.56, sin(au * PI) * 0.65))

	# Resplandor discreto en el perímetro si Estacas de Frente está construido
	if "estacas_camp" in partida.campamento.obras:
		var est_glow := clampf(float(_obra_glow_t.get("estacas_camp", 0.0)) / 2.6, 0.0, 1.0)
		var ea := 0.06 + est_glow * 0.24
		draw_line(Vector2(560, 466), Vector2(820, 444), Color(ORO, ea), 8.0 + est_glow * 8.0)

	# Medallón táctico limpio de doctrina activa en TODAS las Eras (anclado al mástil/poste)
	var doc_act: String = partida.campamento.doctrina_activa
	if not doc_act.is_empty() and MejCamp.DOCTRINAS.has(doc_act):
		var col_d: Color = MejCamp.DOCTRINAS[doc_act].color
		var mp_d := Vector2(552, 434) if _fase_actual <= 2 else Vector2(564, 412)
		if _fase_actual <= 2:
			draw_line(Vector2(552, 492), mp_d, Color("1f2a36"), 5.0)
			draw_line(Vector2(552, 492), mp_d, Color("5a6f82"), 2.0)
			draw_circle(Vector2(552, 492), 4.0, Color("2e3c4a"))
		mp_d.y += sin(_tiempo * 2.1) * 1.6
		_dibujar_luz_suave(mp_d, 38.0 + pulso * 4.0, Color(col_d.r, col_d.g, col_d.b, 0.30))
		draw_circle(mp_d, 19.5, Color(0.05, 0.09, 0.15, 0.94))
		draw_arc(mp_d, 19.5, 0.0, TAU, 28, col_d, 2.3)
		UiEra.icono_doctrina(self, Rect2(mp_d - Vector2(13, 13), Vector2(26, 26)), doc_act)

	# LEDs vivos de terminal (Era 3+) y baliza de control (Era 2+)
	if _fase_actual >= 3:
		_dibujar_luz_suave(TERMINAL_POS, 22.0 + pulso * 6.0, Color(CIELO, 0.28))
	if _fase_actual >= 2:
		_dibujar_luz_suave(BALIZA_POS, 18.0 + rapido * 8.0, Color(ORO, 0.40))

	# Luz del Observatorio, motas estelares proporcionales a estrellas encendidas y haz al cielo
	var hov_est := _hover_est == "estrellas"
	if hov_est:
		_dibujar_luz_suave(TEL_LENTE, 74.0, Color(LILA, 0.34))
		var haz_tel := PackedVector2Array([TEL_LENTE, Vector2(760, 82), Vector2(880, 82)])
		draw_colored_polygon(haz_tel, Color(0.83, 0.61, 1.0, 0.10))
	_dibujar_luz_suave(TEL_LENTE, 16.0 + pulso * 6.0, Color(0.85, 0.96, 1.0, 0.58))
	var ang_tel := _tiempo * 1.1
	for ti in 2:
		var da := Vector2(cos(ang_tel + float(ti) * PI * 0.5), sin(ang_tel + float(ti) * PI * 0.5)) * (9.0 + pulso * 3.0)
		draw_line(TEL_LENTE - da, TEL_LENTE + da, Color(PAPEL, 0.38), 1.3)
	var cant_motas := clampi(constel.encendidas.size() + 2, 3, _motas_obs.size())
	for mi in cant_motas:
		var mo: Dictionary = _motas_obs[mi]
		var mu := fmod(_tiempo * float(mo.vel) + float(mo.fase), 1.0)
		var mpx := 1078.0 + float(mo.ox) + sin(_tiempo * 1.6 + float(mi)) * 10.0
		var mpy := 360.0 - mu * 195.0
		var ma := sin(mu * PI) * (0.65 if _fase_actual >= 3 else 0.42)
		draw_circle(Vector2(mpx, mpy), float(mo.tam), Color(LILA.lerp(ORO, 0.45), ma))
	# Destellos en forma de rombo dentro de la cúpula/observatorio
	if _fase_actual >= 3:
		for di_o in 3:
			var dp := Vector2(1042.0 + float(di_o) * 34.0, 290.0 + sin(_tiempo * 2.4 + float(di_o) * 2.1) * 14.0)
			var da_o := 0.35 + 0.45 * (0.5 + 0.5 * sin(_tiempo * 4.2 + float(di_o) * 1.7))
			draw_colored_polygon(PackedVector2Array([
				dp + Vector2(0, -4.5), dp + Vector2(3.5, 0),
				dp + Vector2(0, 4.5), dp + Vector2(-3.5, 0),
			]), Color(0.84, 0.96, 1.0, da_o))

	# 6. Luciérnagas nocturnas (Era 0..3) / Destellos cálidos en el valle (Amanecer)
	if _fase_actual < 4:
		for lf in _luciernagas:
			var lp: Vector2 = lf.base + Vector2(sin(_tiempo * float(lf.vel) + float(lf.fase)) * float(lf.amp.x), cos(_tiempo * float(lf.vel) * 0.8 + float(lf.fase)) * float(lf.amp.y))
			var la := maxf(0.0, sin(_tiempo * 2.2 + float(lf.fase) * 1.7))
			draw_circle(lp, 2.2, Color(0.95, 0.92, 0.45, la * 0.65))
	else:
		for gi in 10:
			var gx := 515.0 + float(gi) * 32.0
			var gy := 305.0 + sin(float(gi) * 1.9) * 18.0
			draw_circle(Vector2(gx, gy), 3.0 + sin(_tiempo * 3.0 + float(gi)) * 1.2, Color(1.0, 0.88, 0.52, 0.35))

	# 7. Hoguera viva animada + humo + chispas + halo en el suelo
	_dibujar_hoguera_viva(pulso)

	# 8. Pelotón vivo en poses relajadas Nano Banana + Perro del Campamento + humo/vapor
	var conocidas: Array = est_ej.conocidas
	var figuras := []
	for cl_v in conocidas:
		var cl: String = str(cl_v)
		if ESCENAS_CLASE.has(cl):
			figuras.append({"cl": cl, "data": ESCENAS_CLASE[cl], "es_perro": false})
	# El perro siempre descansa junto al calor de la hoguera
	figuras.append({"cl": "perro", "data": {"sheet": 2, "col": 3, "pos": PERRO_POS, "tam": PERRO_TAM, "flip": false, "ciclo": 3.4, "fase": 1.1, "shadow_w": 30.0}, "es_perro": true})
	figuras.sort_custom(func(a, b): return a.data.pos.y < b.data.pos.y)
	var charla_pos := Vector2.ZERO
	var tiene_charla := false
	var flicker_p := 0.5 + 0.3 * sin(_tiempo * 7.4) + 0.2 * cos(_tiempo * 12.1)
	for fig in figuras:
		var cl: String = str(fig.cl)
		var d: Dictionary = fig.data
		var p_s: Vector2 = d.pos
		var dist_f := p_s.distance_to(FUEGO_POS)
		var calidez := clampf(1.0 - dist_f / 320.0, 0.0, 1.0)
		var tinte := Color.WHITE.lerp(Color(1.0, 0.87, 0.64), calidez * (0.40 + 0.14 * flicker_p))
		var frame_b := _frame_demo_alt or (fmod(_tiempo / float(d.ciclo) + float(d.fase), 1.0) > 0.56)
		if bool(fig.es_perro) and _perro_feliz_t > 0.0:
			frame_b = true
		var row := 1 if frame_b else 0
		var resp := 1.0 + sin(_tiempo * (2.6 if bool(fig.es_perro) else 1.85) + float(d.fase) * 3.0) * 0.014
		if not bool(fig.es_perro):
			var eq_vis := {
				"definitivo": partida.armamento.aspecto_definitivo(cl),
			}
			var tal_cl: Array = partida._talentos_clases.get(cl, [])
			if bool(eq_vis.definitivo) or DefEvo.dominio_activo(cl, partida._talentos, tal_cl):
				_dibujar_luz_suave(p_s + Vector2(0, -34), 56.0, Color(1.0, 0.84, 0.34, 0.22 + 0.06 * pulso))
		_dibujar_sprite_camp(int(d.sheet), int(d.col), row, p_s, float(d.tam), bool(d.flip), tinte, float(d.shadow_w), resp)
		if bool(fig.es_perro) and _perro_feliz_t > 0.0:
			var ap_g := clampf(_perro_feliz_t / 0.5, 0.0, 1.0)
			var rg := Rect2(p_s.x + 24, p_s.y - 98, 66, 26)
			UiEra.panel(self, rg, era_niv, UiEra.ACTIVA, 6.0, Color(1, 1, 1, ap_g))
			_texto("¡Guau!", rg.position.x + 2, rg.position.y + 18, 13, Color(PAPEL, ap_g), TEXTO, 62, true)
		# Detalles vivos de vapor/humo sobre taza de café y cigarrillo
		if cl == "exploradora":
			var o_cafe := p_s + (Vector2(18, -74) if frame_b else Vector2(20, -64))
			_dibujar_volutas(o_cafe, Color(0.95, 0.96, 1.0, 0.28), 4, 24.0, 0.62, 1.8)
		elif cl == "cazador":
			var o_cig := p_s + (Vector2(-15, -72) if frame_b else Vector2(-12, -52))
			draw_circle(o_cig, 2.0 + pulso * 1.0, Color(1.0, 0.48, 0.16, 0.90))
			_dibujar_volutas(o_cig, Color(0.84, 0.88, 0.94, 0.30), 5, 34.0, 0.52, 2.0)
		if not bool(fig.es_perro) and _charla_t > 0.0 and _charla_clase == cl and not _modal_abierto():
			charla_pos = p_s + Vector2(0, -8)
			tiene_charla = true

	# Corazoncitos del Perro
	for cz in _corazones_perro:
		var acz := clampf(float(cz.vida) / float(cz.max_vida), 0.0, 1.0)
		_dibujar_corazon(cz.pos, 6.2, Color(1.0, 0.46, 0.52, acz))

	# 9. Ráfagas de construcción en directo y destello de mejora
	if _flash_obra > 0.0:
		draw_rect(Rect2(0, 0, 1600, 900), Color(1.0, 0.90, 0.62, _flash_obra * 0.10))
	for rf in _rafaga_obra:
		var ar := clampf(float(rf.vida) / float(rf.max_vida), 0.0, 1.0)
		draw_rect(Rect2(rf.pos, Vector2(float(rf.tam), float(rf.tam))), Color(rf.col, ar))

	# 10. Tokens voladores del ritual de regreso
	for tk in _tokens_llegada:
		if float(tk.t) < 0.0: continue
		var u := clampf(float(tk.t) / float(tk.dur), 0.0, 1.0)
		var ease_u := u * u * (3.0 - 2.0 * u)
		var pos_t: Vector2 = tk.inicio.lerp(tk.fin, ease_u) + Vector2(0, -sin(u * PI) * 110.0)
		_dibujar_luz_suave(pos_t, 20.0, Color(tk.col, 0.55))
		draw_circle(pos_t, 4.5, PAPEL)

	# 11. Interacción directa limpia (SIN iconos "!" rojos flotando sobre tejados/hoguera)
	var ocultar_ui_escena: bool = _panel_mando != null and bool(_panel_mando.abierto)
	if not ocultar_ui_escena:
		# Micro-bocadillo 9-slice con cola direccional hacia el personaje que habla
		if tiene_charla and _hover_est.is_empty():
			var alf_c := clampf(_charla_t, 0.0, 0.6) / 0.6
			var txt_w := TEXTO.get_string_size(_charla_texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var tw_b := clampf(txt_w + 34.0, 170.0, 356.0)
			var bx := clampf(charla_pos.x - tw_b * 0.5, 40.0, 1560.0 - tw_b)
			var by := maxf(96.0, charla_pos.y - 128.0)
			var rb := Rect2(bx, by, tw_b, 34.0)
			var tip_x := clampf(charla_pos.x, bx + 20.0, bx + tw_b - 20.0)
			draw_rect(Rect2(rb.position + Vector2(2, 3), rb.size), Color(0.02, 0.04, 0.08, 0.45 * alf_c))
			UiEra.panel(self, rb, era_niv, UiEra.SECUNDARIA, 6.0, Color(1, 1, 1, alf_c))
			draw_colored_polygon(PackedVector2Array([
				Vector2(tip_x - 6.0, rb.end.y - 2.0),
				Vector2(tip_x + 6.0, rb.end.y - 2.0),
				Vector2(tip_x, rb.end.y + 8.0),
			]), Color(0.07, 0.12, 0.19, 0.96 * alf_c))
			draw_polyline(PackedVector2Array([
				Vector2(tip_x - 6.0, rb.end.y - 1.0),
				Vector2(tip_x, rb.end.y + 8.0),
				Vector2(tip_x + 6.0, rb.end.y - 1.0),
			]), Color(acento, 0.80 * alf_c), 1.4)
			_texto(_charla_texto, rb.position.x + 14, rb.position.y + 22, 14, Color(PAPEL, alf_c), TEXTO, tw_b - 28, true)

		# Tooltip contextual deslizante con indicador discreto de mejora disponible
		var est_tt := _hover_est_vis if not _hover_est_vis.is_empty() else _hover_est
		if not est_tt.is_empty() and _tooltip_t > 0.02:
			var ease_tt := 1.0 - pow(1.0 - _tooltip_t, 3.0)
			var hay_al_tt := _tiene_alerta(est_tt, est_ej)
			for est in ESTACIONES:
				if str(est.id) == est_tt:
					var pp_h: Vector2 = est.pin
					var tw_t := 356.0 if est_tt == "expedicion" else 316.0
					var th_t := 100.0 if est_tt == "expedicion" else (82.0 if hay_al_tt else 74.0)
					var tx := clampf(pp_h.x - tw_t * 0.5, 24.0, 1576.0 - tw_t)
					var ty := pp_h.y - th_t - 18.0 + (1.0 - ease_tt) * 10.0
					if ty < 96.0: ty = pp_h.y + 26.0 + (1.0 - ease_tt) * 10.0
					var rt := Rect2(tx, ty, tw_t, th_t)
					draw_rect(Rect2(rt.position + Vector2(3, 4), rt.size), Color(0.02, 0.04, 0.08, 0.45 * ease_tt))
					UiEra.panel(self, rt, era_niv, UiEra.ACTIVA, 8.0, Color(1, 1, 1, ease_tt))
					if est_tt == "expedicion":
						var z_sig := partida.siguiente_zona_disponible() if es_demo else partida.destino_expedicion()
						var z_inf: Dictionary = Partida.Mundo.zona_info(z_sig)
						_texto("Siguiente: %02d · %s" % [z_sig + 1, str(z_inf.nombre)], rt.position.x + 14, rt.position.y + 28, 21, Color(ORO, ease_tt), TITULO, tw_t - 28)
						_texto("Amenaza: %s" % str(z_inf.amenaza), rt.position.x + 14, rt.position.y + 53, 13, Color(PAPEL, ease_tt), TEXTO, tw_t - 28)
						var n_car := int(z_inf.carriles)
						_texto("Jefe: %s · %s" % [str(z_inf.lider.nombre), "1 carril" if n_car == 1 else "%d carriles" % n_car], rt.position.x + 14, rt.position.y + 77, 13, Color(CIELO, ease_tt), MONO, tw_t - 28)
					else:
						_texto("[%s] %s" % [str(est.tecla), str(est.titulo)], rt.position.x + 14, rt.position.y + 30, 22, Color(est.color, ease_tt), TITULO, tw_t - 28)
						_texto(str(est.sub), rt.position.x + 14, rt.position.y + 55, 14, Color(PAPEL, ease_tt), MONO, tw_t - 28)
						if hay_al_tt:
							_texto("★ Mejora disponible", rt.position.x + 14, rt.position.y + 74, 12, Color(ORO, ease_tt), TEXTO, tw_t - 28)
					break

	# Cartel flotante 9-slice de evolución/obra construida
	if _banner_obra_t > 0.0 and not _banner_obra_texto.is_empty():
		var alf_b := clampf(_banner_obra_t / 0.55, 0.0, 1.0)
		var r_bn := Rect2(44, 100, 668, 52)
		draw_rect(Rect2(r_bn.position + Vector2(3, 4), r_bn.size), Color(0.02, 0.04, 0.08, 0.48 * alf_b))
		UiEra.panel(self, r_bn, era_niv, UiEra.ACTIVA, 8.0, Color(1, 1, 1, alf_b))
		_texto(_banner_obra_texto, r_bn.position.x + 16, r_bn.position.y + 36, 26, Color(_banner_obra_col, alf_b), TITULO, r_bn.size.x - 32, true)

	# 12. Barra superior limpia con nuevos iconos pixel art y singular/plural correcto (R03)
	draw_rect(Rect2(0, 0, 1600, 78), Color("07111ce8"))
	draw_rect(Rect2(0, 76, 1600, 2), acento)
	var rg_idx := clampi(int(rango.get("indice", 0)), 0, 7)
	draw_texture_rect_region(GALONES_TEX, Rect2(18, 14, 48, 48), Art.rect_galon(GALONES_TEX, rg_idx))
	var nom_era: String = ["REFUGIO", "PUESTO AVANZADO", "OPERACIONES", "CUARTEL DE MANDO", "AMANECER"][clampi(_fase_actual, 0, 4)] if (_fase_demo_override >= 0 or _fase_actual == 4) else str(era.nombre).to_upper()
	_texto("CAMPAMENTO · %s" % nom_era, 76, 40, 28, acento, TITULO, 300)
	_texto("%s · %d/24 lugares" % [str(rango.nombre), int(est_ej.lugares)], 76, 62, 14, NUBE, MONO, 208)
	# Mini-insignias integradas limpiamente dentro de la barra superior (sin caja sobre los pinos)
	var obras_activas := []
	for oid in ["estacas_camp", "taller_camp", "almacen_camp"]:
		if oid in partida.campamento.obras:
			obras_activas.append(oid)
	for oi in obras_activas.size():
		var ro := Rect2(296.0 + float(oi) * 24.0, 44.0, 20.0, 20.0)
		UiEra.icono_obra(self, ro, str(obras_activas[oi]))

	var r_m := Rect2(390, 14, 204, 48)
	UiEra.panel(self, r_m, era_niv, UiEra.SECUNDARIA, 8.0)
	Iconos.pintar(self, Iconos.MONEDA, Vector2(414, 38), 2)
	_texto(_plural(int(est_ej.monedas), "Moneda", "Monedas"), 434, 36, 18, ORO, MONO, 152)
	_texto("Equipo y reclutas", 434, 53, 12, NUBE, TEXTO, 152)

	var primera := not es_demo and partida.visitar() == 0 and not partida.progreso.derrotas
	if primera:
		_texto("Ve al vehículo [4] para salir hacia El Pinar", 626, 48, 25, ORO, TEXTO, 750)
	else:
		var r_c := Rect2(606, 14, 232, 48)
		UiEra.panel(self, r_c, era_niv, UiEra.SECUNDARIA, 8.0)
		draw_texture_rect(COMP_TEX, Rect2(614, 22, 32, 32), false)
		_texto(_plural(int(est_ej.componentes), "Componente", "Componentes"), 652, 36, 18, CIELO, MONO, 178)
		_texto("Clases y Campamento", 652, 53, 12, NUBE, TEXTO, 178)
		if _tiene_alerta("base", est_ej) or _tiene_alerta("peloton", est_ej):
			_dibujar_luz_suave(Vector2(r_c.end.x - 10, r_c.position.y + 10), 11.0 + pulso * 3.0, Color(ORO, 0.55))
			draw_circle(Vector2(r_c.end.x - 10, r_c.position.y + 10), 4.0, ORO)

		var r_me := Rect2(850, 14, 212, 48)
		UiEra.panel(self, r_me, era_niv, UiEra.SECUNDARIA, 8.0)
		UiEra.icono_merito(self, Rect2(858, 22, 32, 32))
		_texto(_plural(int(est_ej.meritos), "Mérito", "Méritos"), 896, 36, 18, VERDE, MONO, 158)
		_texto("Gran Constelación", 896, 53, 12, NUBE, TEXTO, 158)

		var r_st := Rect2(1074, 14, 224, 48)
		UiEra.panel(self, r_st, era_niv, UiEra.SECUNDARIA, 8.0)
		UiEra.icono_estrella(self, Rect2(1082, 22, 32, 32), "mayor")
		_texto("%d / %d Estrellas" % [constel.encendidas.size(), ConstCamp.ESTRELLAS.size()], 1120, 36, 17, Color("e6c8ff"), MONO, 170)
		_texto("Observatorio (3)", 1120, 53, 12, NUBE, TEXTO, 170)
		if _tiene_alerta("estrellas", est_ej):
			_dibujar_luz_suave(Vector2(r_st.end.x - 10, r_st.position.y + 10), 11.0 + pulso * 3.0, Color(ORO, 0.55))
			draw_circle(Vector2(r_st.end.x - 10, r_st.position.y + 10), 4.0, ORO)

	var r_aj := Rect2(1308, 16, 92, 46)
	UiEra.panel(self, r_aj, era_niv, UiEra.SECUNDARIA, 8.0)
	_texto("Ajustes", r_aj.position.x + 4, r_aj.position.y + 30, 16, PAPEL, TEXTO, r_aj.size.x - 8, true)

	var r_salir := Rect2(1408, 16, 174, 46)
	UiEra.panel(self, r_salir, era_niv, UiEra.PRINCIPAL, 8.0)
	_texto("Inicio (Esc)", r_salir.position.x + 6, r_salir.position.y + 30, 18, PAPEL, TEXTO, r_salir.size.x - 12, true)

	# 13. Franja inferior discreta de guía
	draw_rect(Rect2(0, 862, 1600, 38), Color("07111cda"))
	draw_rect(Rect2(0, 862, 1600, 1), BORDE)
	var pie := "Haz clic en la hoguera, el taller, el observatorio o el vehículo (o pulsa 1–4)."
	if es_demo:
		pie += "   ·   [F5] Cambiar Era   ·   [F6] Efecto obra/llegada"
	elif primera:
		pie = "En el frente, recluta al Voluntario. Él apunta y dispara."
	elif partida.en_marcha():
		pie = "Combate en pausa · Pulsa el vehículo [4] para retomar la defensa."
	elif partida.terminada() and partida.zona == 0 and not partida.descubrimiento.es_conocida("exploradora"):
		pie = "Hoguera [1] · Descubre la Exploradora con tu primer componente."
	elif est_ej.siguiente_objetivo.has("clase_equipo"):
		pie = "Hoguera [1] · %s en Equipo. Cambiar especialidad es gratis." % est_ej.siguiente_objetivo.titulo
	if not _aviso.is_empty(): pie = _aviso
	_texto(pie, 24, 887, 17, ORO if not _aviso.is_empty() else NUBE, MONO, 1552, true)

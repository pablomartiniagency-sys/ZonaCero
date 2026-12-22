extends Node2D

const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const BOTON := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const AMBAR := Color("ffbe56")
const MARFIL := Color("fff3d4")
const TINTA := Color("0d1826")

@onready var paisaje: ShaderMaterial = $Pinar.material
@onready var rotulos: Node2D = $Rotulos
@onready var visita: Button = $Visita
@onready var pantalla: Button = $Pantalla

const Guardado := preload("res://datos/guardado.gd")
var persistir := true
var expedicion := false
var volumen: Control
var externa := false
var archivo: Guardado
var carga := {}
var ensayo: Node2D
var probador: Control
var campamento_nodo: Node2D
var mapa_nodo: Node2D
var btn_mando: Button
var btn_campamento: Button
var btn_mapa05: Button
var explorando := false
var transicion := 0.0
var tiempo := 0.0
var centro := 0.5
var destino := 0.5

func _ready() -> void:
	var opciones:=OS.get_cmdline_user_args()
	if "--formacion" in opciones or "--prueba-formacion" in opciones:
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		for hijo in get_children(): hijo.hide()
		add_child(preload("res://inicio/formacion.gd").new())
		return
	if "--campo" in opciones or "--prueba-clases" in opciones:
		set_process(false)
		set_process_input(false)
		for hijo in get_children(): hijo.hide()
		add_child(preload("res://inicio/campo.gd").new())
		return
	if "--taller" in opciones:
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		for hijo in get_children(): hijo.hide()
		add_child(preload("res://inicio/taller_visual.gd").new())
		return
	if "--campamento" in opciones:
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		for hijo in get_children(): hijo.hide()
		get_window().title = "Zona Cero · Campamento y Constelación"
		add_child(preload("res://campamento/campamento.gd").new())
		return
	if "--mapa05" in opciones:
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		for hijo in get_children(): hijo.hide()
		get_window().title = "Zona Cero 0.5 · Campaña Completa (12 Zonas)"
		add_child(preload("res://campamento/mapa_campana.gd").new())
		return
	if "--mando" in opciones or "--prueba-mando" in opciones:
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		for hijo in get_children(): hijo.hide()
		add_child(preload("res://inicio/mando.gd").new())
		return
	if "--corredores" in opciones or "--animaciones" in opciones:
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		for hijo in get_children():
			if hijo is CanvasItem and hijo != $Pinar: hijo.hide()
		if "--corredores" in opciones:
			get_window().title="Zona Cero · D01 · Los corredores de Las Eras"
			add_child(preload("res://partida/incursion.gd").new())
		else:
			add_child(preload("res://inicio/peloton.gd").new())
		return
	volumen = preload("res://inicio/volumen.gd").new()
	add_child(volumen)
	rotulos.draw.connect(_dibujar)
	var argumentos := OS.get_cmdline_user_args()
	externa = "--prueba-externa" in argumentos or OS.get_executable_path().get_file().to_lower().begins_with("jugar aldeas")
	if "--primera-linea" in argumentos or "--oro1000" in argumentos:
		expedicion=true
		get_window().title="Zona Cero · El Pinar · 1000 monedas (sin guardado)" if "--oro1000" in argumentos else "Zona Cero · El Pinar · Sin guardado"
	elif "--region" in argumentos:
		expedicion=true
		get_window().title="Zona Cero · D01 · Aldeas sin guardado"
	elif "--reclutas" in argumentos:
		expedicion = true
		get_window().title = "Zona Cero · D01 · Reclutamiento sin guardado"
	elif "--prueba-expedicion" in argumentos:
		expedicion = true
		var recorrido := preload("res://pruebas/expedicion.gd").new()
		get_tree().root.add_child.call_deferred(recorrido)
		archivo = Guardado.new(recorrido.carpeta(),true)
		_leer_partida()
		recorrido.probar.call_deferred(self)
	elif "--prueba-pinar" in argumentos:
		var recorrido := preload("res://pruebas/pinar.gd").new()
		get_tree().root.add_child.call_deferred(recorrido)
		archivo = Guardado.new(recorrido.carpeta())
		_leer_partida()
		recorrido.probar.call_deferred(self)
	elif "--prueba-arte" in argumentos:
		var arte := preload("res://pruebas/arte.gd").new()
		get_tree().root.add_child.call_deferred(arte)
		arte.probar.call_deferred(self)
	elif "--prueba-paneles" in argumentos:
		var paneles := preload("res://pruebas/paneles.gd").new()
		get_tree().root.add_child.call_deferred(paneles)
		paneles.probar.call_deferred(self)
	elif "--prueba-guardado" in argumentos:
		var control := preload("res://pruebas/continuar.gd").new()
		get_tree().root.add_child.call_deferred(control)
		archivo = Guardado.new(control.carpeta())
		_leer_partida()
		control.probar.call_deferred(self)
	elif persistir and "--prueba-minuto" not in argumentos:
		expedicion = true
		var aislada := "--pinar-aislado" in argumentos
		if aislada: get_window().title = "Zona Cero · D01 · Prueba independiente"
		var previa := "user://prueba-expedicion" if aislada else "user://expedicion"
		if externa: get_window().title = "Zona Cero · Aldeas"
		var carpeta := "user://prueba-externa-c06" if externa else previa+"-campana"
		DirAccess.make_dir_recursive_absolute(carpeta)
		archivo = Guardado.new(carpeta,true)
		# La versión anterior queda intacta. Solo se importa si la campaña aún no existe.
		if not externa and not FileAccess.file_exists(archivo.ruta) and not FileAccess.file_exists(archivo.ruta+".bak"):
			var origen := Guardado.new(previa+"-niveles",true)
			var partida := origen.cargar()
			if origen.bloqueado:
				archivo.bloqueado = true
				archivo.aviso = origen.aviso
			elif not partida.is_empty() and not archivo.guardar(partida.reloj,partida.vista):
				archivo.bloqueado = not archivo.principal_escrito
		if not archivo.bloqueado:
			_leer_partida()
		if archivo.bloqueado and not _es_modo_prueba() and not externa:
			# Conservar intacta la partida de versión anterior y abrir una ranura limpia v0.5
			# para que el jugador nunca quede bloqueado fuera del Campamento ni de Jugar.
			var carpeta_v05 := previa + "-campana-v05"
			DirAccess.make_dir_recursive_absolute(carpeta_v05)
			archivo = Guardado.new(carpeta_v05, true)
			_leer_partida()
			if archivo.aviso.is_empty() and carga.is_empty():
				archivo.aviso = "Perfil anterior conservado aparte · Nueva campaña lista"
		if archivo.bloqueado:
			$Jugar.disabled = _es_modo_prueba()
	_preparar_boton(visita)
	_preparar_boton($Jugar, true)
	$Jugar.pressed.connect(jugar)
	_preparar_boton($Duelo)
	$Duelo.pressed.connect(_campo if expedicion else probar_duelo)
	btn_mando = Button.new()
	btn_mando.name = "MandoBtn"
	btn_mando.text = "Mando · 6 clases"
	btn_mando.tooltip_text = "Demostración D06: evolución Refugio → Mando y 6 clases defendiendo juntas."
	btn_mando.position = Vector2(340, 656)
	btn_mando.size = Vector2(204, 74)
	btn_mando.hide()
	add_child(btn_mando)
	_preparar_boton(btn_mando)
	btn_mando.pressed.connect(_abrir_mando)
	btn_campamento = Button.new()
	btn_campamento.name = "CampamentoBtn"
	btn_campamento.text = "Campamento ★"
	btn_campamento.tooltip_text = "Campamento con hoguera, 5 estaciones clicables y Gran Constelación de 28 estrellas."
	btn_campamento.position = Vector2(556, 656)
	btn_campamento.size = Vector2(180, 74)
	btn_campamento.hide()
	add_child(btn_campamento)
	_preparar_boton(btn_campamento)
	btn_campamento.pressed.connect(_abrir_campamento)
	btn_mapa05 = Button.new()
	btn_mapa05.name = "Mapa05Btn"
	btn_mapa05.text = "12 Zonas · 0.5"
	btn_mapa05.tooltip_text = "Atlas interactivo 0.5: 4 Regiones, 12 Zonas (1–4 carriles), 12 Jefes hasta La Reina y 24 Lugares."
	btn_mapa05.position = Vector2(748, 656)
	btn_mapa05.size = Vector2(180, 74)
	btn_mapa05.hide()
	add_child(btn_mapa05)
	_preparar_boton(btn_mapa05)
	btn_mapa05.pressed.connect(_abrir_mapa05)
	_preparar_boton($Horda)
	$Horda.pressed.connect(probar_centinela if expedicion else probar_horda)
	_preparar_boton($Ensayo)
	$Ensayo.pressed.connect(probar_equipo if expedicion else abrir_asedio)
	_preparar_boton(pantalla)
	_preparar_boton($Salir)
	visita.pressed.connect(alternar_visita)
	pantalla.pressed.connect(_pantalla_completa)
	$Salir.pressed.connect(get_tree().quit)
	$Jugar.grab_focus()
	_portada()
	if "--prueba-expedicion" in argumentos or "--prueba-pinar" in argumentos or "--prueba-arte" in argumentos or "--prueba-guardado" in argumentos or "--prueba-paneles" in argumentos: return
	if "--primera-linea" in argumentos or "--oro1000" in argumentos:
		jugar()
		if "--oro1000" in argumentos:
			ensayo.reloj.partida.preparar_prueba_1000()
			ensayo._presentar(0.)
		ensayo.get_node("Inicio").text="Salir"
	elif "--reclutas" in argumentos or "--region" in argumentos:
		_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "expedicion_pinar")
		if "--region" in argumentos: ensayo.ensayo_region()
		else: ensayo.ensayo_reclutas()
	elif "--arbol" in argumentos: probar_centinela.call_deferred(true)
	elif "--equipo" in argumentos: probar_equipo.call_deferred()
	elif "--centinela" in argumentos: probar_centinela.call_deferred()
	elif "--duelo" in OS.get_cmdline_user_args(): probar_duelo.call_deferred()
	elif "--prueba-minuto" in OS.get_cmdline_user_args():
		var prueba := preload("res://pruebas/minuto.gd").new()
		get_tree().root.add_child.call_deferred(prueba)
		prueba.probar.call_deferred(self)
	elif "--jugar" in OS.get_cmdline_user_args(): jugar.call_deferred()
	print("Zona Cero · inicio listo · ", get_window().size)

func _estilo(fondo: Color, borde: Color, ancho: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.set_border_width_all(ancho)
	estilo.border_color = borde
	estilo.set_corner_radius_all(3)
	return estilo

func _preparar_boton(b: Button, destacado := false) -> void:
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", BOTON)
	b.add_theme_font_size_override("font_size", 28 if destacado else 22)
	var fondo := AMBAR if destacado else Color("0e1a29dd")
	var letra := TINTA if destacado else MARFIL
	for estado in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(estado, letra)
	b.add_theme_stylebox_override("normal", _estilo(fondo, Color("536171"), 0 if destacado else 1))
	b.add_theme_stylebox_override("hover", _estilo(fondo.lightened(.16), MARFIL, 2))
	b.add_theme_stylebox_override("pressed", _estilo(fondo.darkened(.14), AMBAR, 2))
	b.add_theme_stylebox_override("focus", _estilo(Color.TRANSPARENT, MARFIL, 2))

func _leer_partida() -> void:
	carga = archivo.cargar()
	$Jugar.text = "Continuar" if not carga.is_empty() else "Jugar"
	$Jugar.disabled = archivo.bloqueado and _es_modo_prueba()

func _es_modo_prueba() -> bool:
	var args := OS.get_cmdline_user_args()
	for f in ["--prueba-expedicion", "--prueba-pinar", "--prueba-arte", "--prueba-paneles", "--prueba-guardado", "--prueba-minuto", "--primera-linea", "--oro1000", "--reclutas", "--region", "--jugar"]:
		if f in args:
			return true
	return false

func _portada() -> void:
	if not expedicion: return
	# Ocultar bancos de pruebas y demos de desarrollo de la portada del jugador.
	# En --prueba-expedicion (sin --prueba-externa) la suite C06 pulsa Duelo/Ensayo/Horda para verificar
	# los bancos de pruebas independientes; en juego normal la portada queda limpia.
	if "--prueba-expedicion" in OS.get_cmdline_user_args() and not externa:
		$Duelo.show()
		$Ensayo.show()
		$Horda.show()
		visita.hide()
		if btn_mando: btn_mando.hide()
		if btn_campamento: btn_campamento.hide()
		if btn_mapa05: btn_mapa05.hide()
		return
	$Duelo.hide()
	$Ensayo.hide()
	$Horda.hide()
	visita.hide()
	if btn_mando: btn_mando.hide()
	if btn_campamento: btn_campamento.hide()
	if btn_mapa05: btn_mapa05.hide()
	$Jugar.position = Vector2(520, 752)
	$Jugar.size = Vector2(460, 76)
	$Jugar.text = "Continuar" if not carga.is_empty() else "Jugar"
	pantalla.position = Vector2(1010, 758)
	pantalla.size = Vector2(260, 64)
	$Salir.position = Vector2(1296, 758)
	$Salir.size = Vector2(180, 64)

func _crear_partida_real():
	var p = preload("res://simulacion/partida.gd").new(preload("res://datos/catalogo.gd").cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	if archivo != null:
		var ej_arch = preload("res://datos/ejercito_guardado.gd").new(archivo.ruta.get_base_dir())
		var ej_d: Dictionary = ej_arch.cargar()
		if not ej_d.is_empty():
			p.cargar_ejercito(ej_d)
	return p

func _guardar_ejercito_real(p) -> void:
	if archivo != null and p != null:
		var ej_arch = preload("res://datos/ejercito_guardado.gd").new(archivo.ruta.get_base_dir())
		ej_arch.guardar(p.guardar_ejercito(false))

func jugar() -> void:
	if ensayo or explorando or $Jugar.disabled: return
	if archivo != null and archivo.bloqueado and not _es_modo_prueba():
		_abrir_campamento(_crear_partida_real(), false)
		return
	if _es_modo_prueba() or not expedicion:
		_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "expedicion_pinar" if expedicion else "duelo_pinar")
		if archivo:
			ensayo.vincular(archivo, carga)
			carga = {}
		if expedicion and "--prueba-expedicion" not in OS.get_cmdline_user_args():
			ensayo.reloj.partida.campana_extendida = true
			if ensayo._informe:
				ensayo._informe.campana_extendida = true
		return
	# Jugador real: si hay un combate activo guardado a medias, reanudarlo; si no, abrir su Campamento real.
	if not carga.is_empty() and str(carga.get("estado", {}).get("estado", "")) == "en_curso":
		_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "expedicion_pinar")
		if archivo:
			ensayo.vincular(archivo, carga)
			carga = {}
		ensayo.reloj.partida.campana_extendida = true
		if ensayo._informe:
			ensayo._informe.campana_extendida = true
		ensayo.get_node("Inicio").text = "Campamento"
		return
	_abrir_campamento(_crear_partida_real(), false)

func probar_duelo() -> void:
	if ensayo or explorando: return
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Duelo, "duelo_pinar")
	ensayo.ensayo_duelo()

func _campo() -> void:
	if not expedicion or ensayo or explorando or probador or externa: return
	probador=preload("res://inicio/campo.gd").new()
	for b in [$Jugar,$Duelo,$Ensayo,$Horda,$Salir,pantalla,visita,volumen,btn_mando]:
		if b: b.hide()
	probador.cerrar.connect(_cerrar_equipo.bind(true),CONNECT_DEFERRED)
	add_child(probador)

func _abrir_mando() -> void:
	if not expedicion or ensayo or explorando or probador or campamento_nodo or mapa_nodo or externa: return
	probador=preload("res://inicio/mando.gd").new()
	for b in [$Jugar,$Duelo,$Ensayo,$Horda,$Salir,pantalla,visita,volumen,btn_mando,btn_campamento,btn_mapa05]:
		if b: b.hide()
	probador.cerrar.connect(_cerrar_equipo.bind(true),CONNECT_DEFERRED)
	add_child(probador)

func _abrir_mapa05(partida_prev = null, modo_demo := false) -> void:
	if not expedicion or explorando or probador or mapa_nodo or externa: return
	if campamento_nodo != null:
		_guardar_ejercito_real(campamento_nodo.partida)
		campamento_nodo.queue_free()
		campamento_nodo = null
	mapa_nodo = preload("res://campamento/mapa_campana.gd").new()
	if partida_prev != null:
		mapa_nodo.vincular_partida(partida_prev, modo_demo)
	for nodo in get_children():
		if nodo is CanvasItem: nodo.hide()
	mapa_nodo.volver.connect(_volver_de_mapa, CONNECT_DEFERRED)
	mapa_nodo.abrir_campamento.connect(_abrir_campamento_desde_mapa, CONNECT_DEFERRED)
	mapa_nodo.jugar_zona.connect(_lanzar_zona_desde_mapa, CONNECT_DEFERRED)
	add_child(mapa_nodo)

func _volver_de_mapa() -> void:
	if mapa_nodo == null: return
	var p_ref = mapa_nodo.partida
	var era_demo: bool = mapa_nodo.es_demo
	_guardar_ejercito_real(p_ref)
	mapa_nodo.queue_free()
	mapa_nodo = null
	if not era_demo and p_ref != null:
		_abrir_campamento(p_ref, false)
		return
	for nodo in get_children():
		if nodo is CanvasItem: nodo.show()
	_portada()
	$Jugar.grab_focus()

func _abrir_campamento_desde_mapa(p_ref) -> void:
	if mapa_nodo != null:
		_guardar_ejercito_real(p_ref)
		mapa_nodo.queue_free()
		mapa_nodo = null
	_abrir_campamento(p_ref, false)

func _lanzar_zona_desde_mapa(zona_idx: int, p_ref) -> void:
	var est_ej: Dictionary = p_ref.guardar_ejercito(false) if p_ref != null else {}
	_guardar_ejercito_real(p_ref)
	if mapa_nodo != null:
		mapa_nodo.queue_free()
		mapa_nodo = null
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "expedicion_pinar")
	if archivo:
		ensayo.vincular(archivo, {})
	ensayo.reloj.partida.cargar_ejercito(est_ej)
	ensayo.reloj.partida.campana_extendida = true
	if ensayo._informe:
		ensayo._informe.campana_extendida = true
	if zona_idx > 0:
		ensayo.reloj.partida.preparar_zona_mundial(zona_idx, false)
	else:
		ensayo.reloj.partida.aplicar_bonos_inicio_ronda()
	ensayo.get_node("Inicio").text = "Campamento"
	ensayo._presentar(0.0)
	if archivo:
		ensayo.guardar()

func _abrir_campamento(partida_prev = null, modo_demo := false) -> void:
	if not expedicion or explorando or probador or campamento_nodo or externa: return
	campamento_nodo = preload("res://campamento/campamento.gd").new()
	if partida_prev != null:
		campamento_nodo.vincular_partida(partida_prev, modo_demo)
	for nodo in get_children():
		if nodo is CanvasItem: nodo.hide()
	campamento_nodo.volver_inicio.connect(_cerrar_campamento, CONNECT_DEFERRED)
	campamento_nodo.abrir_mapa.connect(func(p_ref): _abrir_mapa05(p_ref, modo_demo), CONNECT_DEFERRED)
	campamento_nodo.lanzar_expedicion.connect(_lanzar_desde_campamento, CONNECT_DEFERRED)
	add_child(campamento_nodo)

func _lanzar_desde_campamento(p_camp) -> void:
	var z_obj: int = p_camp.siguiente_zona_disponible() if p_camp != null else 0
	var est_ej: Dictionary = p_camp.guardar_ejercito(false) if p_camp != null else {}
	_guardar_ejercito_real(p_camp)
	if campamento_nodo != null:
		campamento_nodo.queue_free()
		campamento_nodo = null
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "expedicion_pinar")
	if archivo:
		ensayo.vincular(archivo, {})
	ensayo.reloj.partida.cargar_ejercito(est_ej)
	ensayo.reloj.partida.campana_extendida = true
	if ensayo._informe:
		ensayo._informe.campana_extendida = true
	if z_obj > 0:
		ensayo.reloj.partida.preparar_zona_mundial(z_obj, false)
	else:
		ensayo.reloj.partida.aplicar_bonos_inicio_ronda()
	ensayo.get_node("Inicio").text = "Campamento"
	ensayo._presentar(0.0)
	if archivo:
		ensayo.guardar()

func _ir_a_final_campana(p_batalla) -> void:
	if ensayo:
		if archivo:
			ensayo.guardar()
			_leer_partida()
		ensayo.queue_free()
		remove_child(ensayo)
		ensayo = null
	_abrir_mapa05(p_batalla)
	if mapa_nodo != null:
		mapa_nodo._abrir_creditos()

func _ir_a_campamento_desde_batalla(p_batalla) -> void:
	if ensayo:
		if archivo:
			ensayo.guardar()
			_leer_partida()
		ensayo.queue_free()
		remove_child(ensayo)
		ensayo = null
	_abrir_campamento(p_batalla)

func _cerrar_campamento() -> void:
	if campamento_nodo == null: return
	_guardar_ejercito_real(campamento_nodo.partida)
	campamento_nodo.queue_free()
	campamento_nodo = null
	for nodo in get_children():
		if nodo is CanvasItem: nodo.show()
	_portada()
	$Jugar.grab_focus()

func probar_equipo() -> void:
	if not expedicion or ensayo or explorando or probador: return
	probador=preload("res://inicio/probador.gd").new()
	for b in [$Jugar,$Duelo,$Ensayo,$Horda,$Salir,pantalla,visita,volumen,btn_mando]:
		if b: b.hide()
	probador.cerrar.connect(_cerrar_equipo)
	add_child(probador)

func _cerrar_equipo(campo:=false) -> void:
	probador.hide()
	probador.queue_free()
	probador=null
	for b in [$Jugar,$Salir,pantalla,visita,volumen]: b.show()
	_portada()
	if campo: $Duelo.grab_focus()
	else: $Ensayo.grab_focus()

func probar_centinela(desde_inicio := false) -> void:
	if ensayo or explorando: return
	_abrir(preload("res://partida/defensa.tscn"), "Pausa", $Horda, "expedicion_pinar")
	ensayo.ensayo_centinela(desde_inicio)

func probar_horda() -> void:
	if ensayo or explorando: return
	_abrir(preload("res://partida/defensa.tscn"), "Pausa", $Horda, "duelo_pinar")
	ensayo.ensayo_horda()

func abrir_asedio() -> void:
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Ensayo)

func abrir_ensayo() -> void:
	_abrir(preload("res://ensayo/ensayo.tscn"), "Pausa", $Ensayo)

func _abrir(escena: PackedScene, foco: String, origen: Button, oleada := "") -> void:
	if ensayo or explorando: return
	ensayo = escena.instantiate()
	if not oleada.is_empty(): ensayo.oleada = oleada
	for b in [ensayo.get_node("Pausa"), ensayo.get_node("Repetir"), ensayo.get_node("Inicio")]:
		_preparar_boton(b, b.name == "Repetir")
	if ensayo.has_node("Cambiar"):
		_preparar_boton(ensayo.get_node("Cambiar"))
		_preparar_boton(ensayo.get_node("Comparar"))
	for nodo in get_children():
		nodo.hide()
	ensayo.volver.connect(_volver.bind(origen), CONNECT_DEFERRED)
	if ensayo.has_signal("abrir_campamento"):
		ensayo.abrir_campamento.connect(_ir_a_campamento_desde_batalla, CONNECT_DEFERRED)
	if ensayo.has_signal("abrir_final_campana"):
		ensayo.abrir_final_campana.connect(_ir_a_final_campana, CONNECT_DEFERRED)
	add_child(ensayo)
	volumen.position = Vector2(1232, 166)
	volumen.visible = oleada in ["duelo_pinar","expedicion_pinar"]
	ensayo.get_node(foco).grab_focus()

func _volver(boton: Button) -> void:
	if "--primera-linea" in OS.get_cmdline_user_args() or "--oro1000" in OS.get_cmdline_user_args() or "--reclutas" in OS.get_cmdline_user_args() or "--region" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	var ir_camp: bool = expedicion and not _es_modo_prueba() and ensayo != null and ensayo.get_node("Inicio").text == "Campamento"
	var p_post = ensayo.reloj.partida if (ir_camp and ensayo.reloj != null) else null
	if archivo and boton == $Jugar:
		if not ensayo.guardar() and not archivo.bloqueado: return
		_leer_partida()
	ensayo.queue_free()
	remove_child(ensayo)
	ensayo = null
	volumen.position = Vector2(1230, 32)
	if ir_camp and p_post != null:
		_abrir_campamento(p_post, false)
		return
	for nodo in get_children():
		nodo.show()
	_portada()
	boton.grab_focus()

func alternar_visita() -> void:
	explorando = not explorando
	$Ensayo.visible = not explorando
	$Duelo.visible = not explorando
	$Horda.visible = not explorando and not externa
	$Jugar.visible = not explorando
	_portada()
	visita.text = "Volver al inicio" if explorando else "Explorar El Pinar"
	destino = .18 if explorando else .5

func _pantalla_completa() -> void:
	var completa := get_window().mode == Window.MODE_FULLSCREEN
	get_window().mode = Window.MODE_WINDOWED if completa else Window.MODE_FULLSCREEN
	pantalla.text = "Pantalla completa" if completa else "Volver a ventana"

func _input(evento: InputEvent) -> void:
	if probador: return
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode==KEY_F10:
		volumen.alternar()
		get_viewport().set_input_as_handled()
		return
	if ensayo:
		if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F11:
			_pantalla_completa()
		return
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.keycode:
			KEY_F2:
				if not expedicion: abrir_ensayo()
			KEY_F11:
				_pantalla_completa()
			KEY_ESCAPE:
				if explorando:
					alternar_visita()
				else:
					get_tree().quit()
			KEY_LEFT, KEY_RIGHT:
				if explorando:
					destino = clampf(destino + (.22 if evento.keycode == KEY_RIGHT else -.22), 0., 1.)
					get_viewport().set_input_as_handled()
	if explorando and evento is InputEventMouseMotion:
		destino = clampf((get_local_mouse_position().x - 120.) / 1360., 0., 1.)

func _process(delta: float) -> void:
	if ensayo:
		if ensayo.has_node("Consultas"):
			volumen.visible = not ensayo._consultando() and not ensayo._informe.visible
		return
	tiempo += delta
	transicion = move_toward(transicion, 1. if explorando else 0., delta * 1.4)
	centro = lerpf(centro, destino, 1. - exp(-delta * 3.8))
	paisaje.set_shader_parameter("vista", smoothstep(0., 1., transicion))
	paisaje.set_shader_parameter("centro", centro)
	paisaje.set_shader_parameter("reloj", tiempo)
	rotulos.queue_redraw()

func _texto(texto: String, fuente: Font, tam: int, pos: Vector2, color: Color) -> void:
	rotulos.draw_string(fuente, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _centrado(texto: String, fuente: Font, tam: int, y: float, color: Color) -> void:
	rotulos.draw_string(fuente, Vector2(0, y), texto, HORIZONTAL_ALIGNMENT_CENTER, 1600, tam, color)

func _dibujar() -> void:
	for i in 65:
		var x := fposmod(i * 181.63 + tiempo * (5 + i % 9), 1600.)
		var y := 260. + fposmod(i * 343.17 - tiempo * (5 + i % 7), 410.)
		var alfa := (.5 + .48 * sin(tiempo * 1.7 + i)) * sin((y - 260.) * PI / 410.)
		rotulos.draw_rect(Rect2(floorf(x), floorf(y), 2 + i % 3, 2), Color(AMBAR, alfa))
	var opacidad := 1. - smoothstep(.0, .66, transicion)
	if opacidad > 0.:
		var izq := TITULO.get_string_size("ZONA ", HORIZONTAL_ALIGNMENT_LEFT, -1, 215).x
		var ancho := izq + TITULO.get_string_size("CERO", HORIZONTAL_ALIGNMENT_LEFT, -1, 215).x
		var pos := Vector2(floorf((1600. - ancho) * .5), 290. - 38. * transicion)
		for desplazamiento in [10, 4, 0]:
			var origen := pos + Vector2(0, desplazamiento)
			_texto("ZONA", TITULO, 215, origen, Color(MARFIL if desplazamiento == 0 else TINTA, opacidad))
			_texto("CERO", TITULO, 215, origen + Vector2(izq, 0), Color(AMBAR if desplazamiento == 0 else TINTA, opacidad))
		_centrado("U N   M U N D O   S I N   Z O M B I S", MONO, 20, 346, Color(MARFIL, opacidad))
		for x in [480, 1050]:
			rotulos.draw_rect(Rect2(x, 337, 70, 3), Color(AMBAR, opacidad))
	if not explorando and archivo:
		_dibujar_guardado()
		if expedicion and carga.is_empty() and not archivo.bloqueado:
			rotulos.draw_rect(Rect2(344, 622, 912, 96), Color("0d1826ed"))
			_centrado("CAMPAÑA   /   4 REGIONES · 12 ZONAS", MONO, 21, 658, AMBAR)
			var msg_portada := archivo.aviso if not archivo.aviso.is_empty() else "Prepara tu pelotón en el Campamento y libera el valle."
			_centrado(msg_portada, BOTON, 25, 696, MARFIL)
	if transicion > .75:
		rotulos.draw_rect(Rect2(490, 649, 620, 47), Color("0d1826d9"))
		_centrado("Mueve el ratón o usa las flechas para recorrer la aldea", BOTON, 24, 682, MARFIL)
	rotulos.draw_rect(Rect2(54, 761, 5, 65), AMBAR)
	_texto("01   /   ALDEAS", MONO, 18, Vector2(77, 780), AMBAR)
	_texto("Aldea del Pinar", TITULO, 51, Vector2(76, 829), MARFIL)
	_centrado("EL PINAR   /   %s" % ProjectSettings.get_setting("application/config/version"), MONO, 16, 876, Color("b1c2d4"))

func _dibujar_guardado() -> void:
	if carga.is_empty() and not archivo.bloqueado: return
	var tono := Color("86e5bf") if archivo.aviso.is_empty() else AMBAR
	rotulos.draw_rect(Rect2(344,617,912,113),Color("0d1826f5"))
	rotulos.draw_rect(Rect2(344,617,5,113),tono)
	if archivo.bloqueado:
		_centrado(archivo.aviso,BOTON,30,665,AMBAR)
		_centrado("Se conservan los archivos originales. Las pruebas siguen disponibles.",BOTON,23,706,MARFIL)
		return
	var estado: Dictionary = carga.estado
	var segundos := floori(estado.paso/60.)
	var titulo: String = estado.fase
	const Region=preload("res://datos/region.gd")
	var zona:int=estado.get("zona",0)
	var pista := "El combate se abrirá en pausa"
	if estado.estado=="preparacion":
		titulo="Nuevo intento"
		pista="Recluta al primer Voluntario"
	if estado.has("parte"):
		titulo = "Descanso" if carga.vista.reposo else "Victoria" if estado.parte.sellado else "Derrota"
		pista = Region.CIERRES[zona] if estado.parte.sellado else "Ver resumen y reintentar"
		if estado.parte.sellado and carga.vista.final < 241: pista = "Sellando el acceso"
		if zona==2 and carga.vista.reposo: titulo="Piedralba"
	var cabecera := "PARTIDA GUARDADA" if archivo.aviso.is_empty() else archivo.aviso.to_upper()
	if expedicion and archivo.aviso.is_empty():
		var rango: int = estado.veterania+estado.get("parte",{}).get("premio",0)
		cabecera = "%s  /  VETERANÍA %d" % [Region.NOMBRES[zona].to_upper(),rango]
	_texto(cabecera,MONO,20,Vector2(374,653),tono)
	_texto(titulo,TITULO,52,Vector2(372,706),MARFIL)
	rotulos.draw_string(BOTON,Vector2(782,655),pista,HORIZONTAL_ALIGNMENT_RIGHT,442,25,MARFIL)
	var detalle := "%02d:%02d  ·  %d PV  ·  %d monedas" % [floori(segundos/60.),segundos%60,estado.vida,estado.monedas]
	rotulos.draw_string(MONO,Vector2(736,700),detalle,HORIZONTAL_ALIGNMENT_RIGHT,488,23,AMBAR)

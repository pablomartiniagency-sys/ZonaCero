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
const Ajustes := preload("res://datos/ajustes.gd")
const Musica := preload("res://vista/musica.gd")
var persistir := true
var expedicion := false
var volumen: Control
var musica: Node
var _ajustes_panel: Control
var _btn_ajustes: Button
var externa := false
var archivo: Guardado
var carga := {}
var ensayo: Node2D
var probador: Control
var campamento_nodo: Node2D
var mapa_nodo: Node2D
const Reloj := preload("res://simulacion/reloj.gd")
const Catalogo := preload("res://datos/catalogo.gd")
var sesion: Reloj
var vista_campana: Dictionary
var perfil_prueba := ""
var _btn_nueva: Button
var _confirm_nueva: Control
var explorando := false
var transicion := 0.0
var tiempo := 0.0
var centro := 0.5
var destino := 0.5

func _ready() -> void:
	var opciones:=OS.get_cmdline_user_args()
	if "--prueba-flujo07" in opciones and perfil_prueba.is_empty():
		# La prueba crea su propia portada e inyecta una carpeta temporal antes de entrar.
		var recorrido = load("res://pruebas/flujo07.gd").new()
		get_tree().root.add_child.call_deferred(recorrido)
		queue_free()
		return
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
	var argumentos := OS.get_cmdline_user_args()
	externa = "--prueba-externa" in argumentos or OS.get_executable_path().get_file().to_lower().begins_with("jugar aldeas")
	var modo_aislado_aj: bool = _es_modo_prueba() or not persistir or externa or ("--prueba07" in argumentos) or (not perfil_prueba.is_empty()) or ("--pinar-aislado" in argumentos)
	Ajustes.cargar("user://ajustes.json", modo_aislado_aj)
	Ajustes.asegurar_buses()
	if not modo_aislado_aj:
		Ajustes.aplicar_pantalla(get_window())
	musica = Musica.new()
	add_child(musica)
	musica.reproducir("campamento")
	volumen = preload("res://inicio/volumen.gd").new()
	add_child(volumen)
	rotulos.draw.connect(_dibujar)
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
	elif "--prueba07" in argumentos or not perfil_prueba.is_empty() or (OS.has_feature("prueba_local_07") and not _es_modo_prueba()):
		expedicion = true
		if perfil_prueba.is_empty(): perfil_prueba = "user://prueba-local-07"
		DirAccess.make_dir_recursive_absolute(perfil_prueba)
		archivo = Guardado.new(perfil_prueba, true)
		_leer_partida()
		get_window().title = "Zona Cero · 0.7 · Partida independiente"
		print("Zona Cero · 0.7 · Partida independiente")
	elif persistir and "--prueba-minuto" not in argumentos:
		expedicion = true
		var aislada := "--pinar-aislado" in argumentos
		if aislada: get_window().title = "Zona Cero · D01 · Prueba independiente"
		var previa := "user://prueba-expedicion" if aislada else "user://expedicion"
		if externa: get_window().title = "Zona Cero · Aldeas"
		var carpeta := "user://prueba-externa-c06" if externa else (previa + "-campana" if aislada else Ajustes.carpeta_perfil(Ajustes.perfil_activo()))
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
			$Jugar.disabled = true
	_preparar_boton(visita)
	_preparar_boton($Jugar, true)
	$Jugar.pressed.connect(jugar)
	_preparar_boton($Duelo)
	$Duelo.pressed.connect(_campo if expedicion else probar_duelo)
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
	$Jugar.disabled = archivo.bloqueado

func _es_modo_prueba() -> bool:
	var args := OS.get_cmdline_user_args()
	for f in ["--prueba-expedicion", "--prueba-pinar", "--prueba-arte", "--prueba-paneles", "--prueba-guardado", "--prueba-minuto", "--primera-linea", "--oro1000", "--reclutas", "--region"]:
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
		return
	$Duelo.hide()
	$Ensayo.hide()
	$Horda.hide()
	visita.hide()
	if _btn_ajustes == null:
		_btn_ajustes = Button.new()
		_btn_ajustes.name = "Ajustes"
		_btn_ajustes.text = "Ajustes"
		add_child(_btn_ajustes)
		_preparar_boton(_btn_ajustes, false)
		_btn_ajustes.pressed.connect(_abrir_ajustes)
	_btn_ajustes.show()
	$Jugar.position = Vector2(440, 752)
	$Jugar.size = Vector2(400, 76)
	$Jugar.text = "Continuar" if not carga.is_empty() else "Jugar"
	_btn_ajustes.position = Vector2(858, 758)
	_btn_ajustes.size = Vector2(186, 64)
	pantalla.position = Vector2(1062, 758)
	pantalla.size = Vector2(254, 64)
	$Salir.position = Vector2(1334, 758)
	$Salir.size = Vector2(170, 64)
	if not carga.is_empty() and not archivo.bloqueado:
		$Jugar.position = Vector2(356, 752)
		$Jugar.size = Vector2(276, 76)
		if _btn_nueva == null:
			_btn_nueva = Button.new()
			_btn_nueva.name = "NuevaPartida"
			_btn_nueva.text = "Nueva partida"
			add_child(_btn_nueva)
			_preparar_boton(_btn_nueva, false)
			_btn_nueva.pressed.connect(_pedir_nueva_partida)
		_btn_nueva.position = Vector2(646, 758)
		_btn_nueva.size = Vector2(224, 64)
		_btn_nueva.show()
		_btn_ajustes.position = Vector2(884, 758)
		_btn_ajustes.size = Vector2(172, 64)
		pantalla.position = Vector2(1070, 758)
		pantalla.size = Vector2(254, 64)
		$Salir.position = Vector2(1338, 758)
		$Salir.size = Vector2(166, 64)
	elif _btn_nueva != null:
		_btn_nueva.hide()

func _pedir_nueva_partida() -> void:
	if _confirm_nueva != null:
		_confirm_nueva.show()
		return
	var capa := ColorRect.new()
	capa.name = "ConfirmarNueva"
	capa.color = Color("040a12d8")
	capa.size = Vector2(1600, 900)
	capa.z_index = 40
	add_child(capa)
	var caja := Panel.new()
	caja.position = Vector2(470, 290)
	caja.size = Vector2(660, 300)
	caja.add_theme_stylebox_override("panel", _estilo(Color("0f1e2ef8"), AMBAR, 2))
	capa.add_child(caja)
	var tit := Label.new()
	tit.text = "¿EMPEZAR NUEVA PARTIDA?"
	tit.position = Vector2(36, 28)
	tit.size = Vector2(588, 56)
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.add_theme_font_override("font", TITULO)
	tit.add_theme_font_size_override("font_size", 46)
	tit.add_theme_color_override("font_color", AMBAR)
	caja.add_child(tit)
	var msg := Label.new()
	msg.text = "Tu campaña actual se guardará en una copia de seguridad automática\nantes de empezar desde cero en Z01 · El Pinar."
	msg.position = Vector2(36, 98)
	msg.size = Vector2(588, 86)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD
	msg.add_theme_font_override("font", BOTON)
	msg.add_theme_font_size_override("font_size", 22)
	msg.add_theme_color_override("font_color", MARFIL)
	caja.add_child(msg)
	var b_ok := Button.new()
	b_ok.text = "Empezar de cero"
	b_ok.position = Vector2(72, 206)
	b_ok.size = Vector2(246, 58)
	_preparar_boton(b_ok, true)
	b_ok.pressed.connect(_confirmar_nueva_partida)
	caja.add_child(b_ok)
	var b_no := Button.new()
	b_no.text = "Cancelar"
	b_no.position = Vector2(342, 206)
	b_no.size = Vector2(246, 58)
	_preparar_boton(b_no, false)
	b_no.pressed.connect(func(): capa.hide(); $Jugar.grab_focus())
	caja.add_child(b_no)
	_confirm_nueva = capa

func _confirmar_nueva_partida() -> void:
	if _confirm_nueva != null:
		_confirm_nueva.hide()
	if archivo != null and FileAccess.file_exists(archivo.ruta):
		var respaldo := archivo.ruta + ".respaldo-anterior"
		DirAccess.copy_absolute(archivo.ruta, respaldo)
		DirAccess.remove_absolute(archivo.ruta)
	if archivo != null and FileAccess.file_exists(archivo.ruta + ".bak"):
		DirAccess.remove_absolute(archivo.ruta + ".bak")
	carga = {}
	sesion = null
	vista_campana = {}
	if archivo != null:
		archivo.aviso = "Copia previa guardada · Nueva campaña lista"
	_portada()
	jugar()

func _vista_inicial() -> Dictionary:
	return {
		"reposo": false, "reducido": vista_campana.get("reducido", false),
		"omitir": false, "presion": 0.0, "transicion": 0.0, "final": 0.0,
	}

func _recuperar_sesion() -> void:
	if carga.is_empty():
		sesion = Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
		vista_campana = _vista_inicial()
	else:
		sesion = carga.reloj
		vista_campana = carga.vista
	var p := sesion.partida
	p.campana_extendida = true
	# Hasta 0.6 el Campamento se escribía aparte. Importarlo una sola vez.
	if not vista_campana.has("campamento"):
		var lateral := preload("res://datos/ejercito_guardado.gd").new(archivo.ruta.get_base_dir())
		var ej: Dictionary = lateral.cargar()
		var anterior: Dictionary = carga.get("ejercito", {})
		if not ej.is_empty() and ej.get("guardado_unix", 0) >= anterior.get("guardado_unix", 0):
			if p.cargar_ejercito(ej).ok: carga.ejercito = ej
		for i in p.visitar():
			if not p.mundo.zona_liberada(i): p.mundo.registrar_victoria_zona(i)
		if carga.get("estado", {}).is_empty():
			if p.mundo.zona_liberada(0) and not p.mundo.campana_completada:
				p.preparar_zona_mundial(p.siguiente_zona_disponible(), false)

func jugar() -> void:
	if ensayo or explorando or $Jugar.disabled: return
	if campamento_nodo or mapa_nodo: return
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
	_recuperar_sesion()
	if not vista_campana.get("campamento", false) and not sesion.partida.preparando():
		_entrar_en_batalla()
	else:
		_abrir_campamento()

func probar_duelo() -> void:
	if ensayo or explorando: return
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Duelo, "duelo_pinar")
	ensayo.ensayo_duelo()

func _campo() -> void:
	if not expedicion or ensayo or explorando or probador or externa: return
	probador=preload("res://inicio/campo.gd").new()
	for b in [$Jugar,$Duelo,$Ensayo,$Horda,$Salir,pantalla,visita,volumen,_btn_ajustes]:
		if b: b.hide()
	probador.cerrar.connect(_cerrar_equipo.bind(true),CONNECT_DEFERRED)
	add_child(probador)

func _guardar_campamento() -> bool:
	vista_campana.campamento = true
	if archivo.guardar(sesion, vista_campana):
		return true
	var pantalla_activa := campamento_nodo if campamento_nodo else mapa_nodo
	if pantalla_activa:
		pantalla_activa._aviso = archivo.aviso
		pantalla_activa.queue_redraw()
	return archivo.principal_escrito

func _abrir_mapa(p) -> void:
	if mapa_nodo or ensayo or not sesion or sesion.partida != p: return
	if campamento_nodo:
		campamento_nodo.queue_free()
		campamento_nodo = null
	mapa_nodo = preload("res://campamento/mapa_campana.gd").new()
	mapa_nodo.vincular_partida(p)
	mapa_nodo.volver.connect(_volver_de_mapa, CONNECT_DEFERRED)
	mapa_nodo.jugar_zona.connect(_lanzar_zona_desde_mapa, CONNECT_DEFERRED)
	mapa_nodo.cambio_estado.connect(_guardar_campamento)
	mapa_nodo.nueva_expedicion.connect(_nueva_expedicion, CONNECT_DEFERRED)
	add_child(mapa_nodo)

func _nueva_expedicion() -> void:
	if not mapa_nodo or not sesion.partida.terminada() or sesion.partida.zona != 11: return
	sesion.nueva_expedicion()
	vista_campana = _vista_inicial()
	_volver_de_mapa()

func _volver_de_mapa() -> void:
	if not mapa_nodo: return
	mapa_nodo.queue_free()
	mapa_nodo = null
	_abrir_campamento()

func _lanzar_zona_desde_mapa(zona_idx: int, p) -> void:
	if not mapa_nodo or sesion.partida != p or zona_idx != p.destino_expedicion(): return
	if p.preparando(): p.aplicar_bonos_inicio_ronda()
	if p.terminada():
		if p.zona == 11:
			mapa_nodo._abrir_creditos()
			return
		p.descansar()
		if not p.siguiente(): return
		sesion.recuperar_fraccion(0.0)
		sesion.pausado = false
		vista_campana = _vista_inicial()
	mapa_nodo.queue_free()
	mapa_nodo = null
	_entrar_en_batalla()

func _entrar_en_batalla() -> void:
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "expedicion_pinar")
	ensayo.campana_unica = true
	ensayo.vincular(archivo, {
		"reloj": sesion, "vista": vista_campana, "gestos": carga.get("gestos", []),
		"ejercito": carga.get("ejercito", {}),
	})
	carga = {}
	ensayo.guardar()

func _abrir_campamento() -> void:
	if campamento_nodo or mapa_nodo or ensayo: return
	sesion.pausado = sesion.partida.en_marcha()
	if sesion.partida.terminada() and not sesion.partida._parte.sellado:
		sesion.nueva_expedicion()
		vista_campana = _vista_inicial()
	carga = {}
	for nodo in get_children():
		if nodo is CanvasItem: nodo.hide()
	campamento_nodo = preload("res://campamento/campamento.gd").new()
	campamento_nodo.vincular_partida(sesion.partida)
	campamento_nodo.volver_inicio.connect(_cerrar_campamento, CONNECT_DEFERRED)
	campamento_nodo.abrir_mapa.connect(_abrir_mapa, CONNECT_DEFERRED)
	campamento_nodo.cambio_estado.connect(_guardar_campamento)
	add_child(campamento_nodo)
	_guardar_campamento()

func _ir_a_final_campana(p) -> void:
	if not ensayo or not ensayo.campana_unica: return
	_recoger_batalla()
	_abrir_mapa(p)
	mapa_nodo._abrir_creditos()
	_guardar_campamento()

func _recoger_batalla() -> void:
	sesion = ensayo.reloj
	vista_campana = ensayo._escenario.registrar(false)
	ensayo.queue_free()
	remove_child(ensayo)
	ensayo = null
	volumen.hide()
	volumen.position = Vector2(1230, 32)

func _ir_a_campamento_desde_batalla(_p) -> void:
	if not ensayo: return
	if not ensayo.campana_unica:
		_volver($Jugar)
		return
	_recoger_batalla()
	_abrir_campamento()

func _cerrar_campamento() -> void:
	if not campamento_nodo: return
	if not _guardar_campamento() and not archivo.bloqueado: return
	campamento_nodo.queue_free()
	campamento_nodo = null
	sesion = null
	_leer_partida()
	for nodo in get_children():
		if nodo is CanvasItem: nodo.show()
	_portada()
	$Jugar.grab_focus()

func probar_equipo() -> void:
	if not expedicion or ensayo or explorando or probador: return
	probador=preload("res://inicio/probador.gd").new()
	for b in [$Jugar,$Duelo,$Ensayo,$Horda,$Salir,pantalla,visita,volumen,_btn_ajustes]:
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
		if nodo is CanvasItem: nodo.hide()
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
	if not ensayo: return
	if ensayo.get("campana_unica"):
		_ir_a_campamento_desde_batalla(ensayo.reloj.partida)
		return
	if archivo and boton == $Jugar:
		if not ensayo.guardar() and not archivo.bloqueado: return
		_leer_partida()
	ensayo.queue_free()
	remove_child(ensayo)
	ensayo = null
	volumen.position = Vector2(1230, 32)
	for nodo in get_children():
		if nodo is CanvasItem: nodo.show()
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
	Ajustes.fijar("pantalla_completa", not completa)

func _abrir_ajustes() -> void:
	if _ajustes_panel != null or ensayo or campamento_nodo or mapa_nodo or probador:
		return
	var panel: Control = preload("res://inicio/ajustes_panel.gd").new()
	panel.permitir_perfiles = expedicion and not externa and not _es_modo_prueba() and perfil_prueba.is_empty()
	panel.tema_actual = musica.tema_actual() if musica != null else "campamento"
	panel.cerrar.connect(_cerrar_ajustes, CONNECT_DEFERRED)
	panel.ajustes_cambiados.connect(_al_cambiar_ajustes)
	panel.perfil_cambiado.connect(_al_cambiar_perfil)
	_ajustes_panel = panel
	add_child(panel)

func _cerrar_ajustes() -> void:
	if _ajustes_panel == null:
		return
	_ajustes_panel.queue_free()
	_ajustes_panel = null
	_al_cambiar_ajustes()
	$Jugar.grab_focus()

func _al_cambiar_ajustes() -> void:
	if volumen != null and volumen.has_method("sincronizar_desde_ajustes"):
		volumen.sincronizar_desde_ajustes()
	var full: bool = bool(Ajustes.datos.get("pantalla_completa", false))
	pantalla.text = "Volver a ventana" if full else "Pantalla completa"

func _al_cambiar_perfil(perfil_id: String) -> void:
	if not expedicion or externa or _es_modo_prueba() or not perfil_prueba.is_empty():
		return
	var carpeta: String = Ajustes.carpeta_perfil(perfil_id)
	DirAccess.make_dir_recursive_absolute(carpeta)
	archivo = Guardado.new(carpeta, true)
	sesion = null
	vista_campana = {}
	_leer_partida()
	_portada()
	rotulos.queue_redraw()

func _input(evento: InputEvent) -> void:
	if probador or _ajustes_panel != null: return
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode==KEY_F10:
		volumen.alternar()
		get_viewport().set_input_as_handled()
		return
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F9:
		if not ensayo and not campamento_nodo and not mapa_nodo:
			_abrir_ajustes()
			get_viewport().set_input_as_handled()
		return
	if ensayo or campamento_nodo or mapa_nodo:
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
			volumen.visible = not ensayo._consultando() and not ensayo._informe.visible and (not ensayo.campana_unica or ensayo.reloj.pausado)
		if musica != null and ensayo.reloj != null and ensayo.reloj.partida != null:
			var p_act = ensayo.reloj.partida
			var en_duelo: bool = p_act._duelo != null
			var t_id: String = Musica.tema_para_combate(int(p_act.zona), en_duelo)
			musica.reproducir(t_id)
			musica.fijar_pausa(bool(ensayo.reloj.pausado) or (ensayo.has_method("_consultando") and ensayo._consultando()))
		return
	if musica != null:
		musica.reproducir("campamento")
		musica.fijar_pausa(false)
	if campamento_nodo or mapa_nodo: return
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
	_texto("Aldea del Pinar", TITULO, 44, Vector2(76, 825), MARFIL)
	_centrado("EL PINAR   /   %s" % ProjectSettings.get_setting("application/config/version"), MONO, 16, 876, Color("b1c2d4"))

func _dibujar_guardado() -> void:
	if carga.is_empty() and not archivo.bloqueado: return
	var tono := Color("86e5bf") if archivo.aviso.is_empty() else AMBAR
	rotulos.draw_rect(Rect2(344,617,912,113),Color("0d1826f5"))
	rotulos.draw_rect(Rect2(344,617,5,113),tono)
	if archivo.bloqueado:
		_centrado(archivo.aviso,BOTON,30,665,AMBAR)
		_centrado("Se conservan los archivos originales.",BOTON,23,706,MARFIL)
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
	if carga.vista.get("campamento", false):
		titulo = "Campamento"
		pista = "Mapa · " + Region.NOMBRES[carga.reloj.partida.destino_expedicion()]
	var cabecera := "PARTIDA GUARDADA" if archivo.aviso.is_empty() else archivo.aviso.to_upper()
	if expedicion and archivo.aviso.is_empty():
		var rango: int = estado.veterania+estado.get("parte",{}).get("premio",0)
		cabecera = "%s  /  VETERANÍA %d" % [Region.NOMBRES[zona].to_upper(),rango]
	_texto(cabecera,MONO,20,Vector2(374,653),tono)
	_texto(titulo,TITULO,52,Vector2(372,706),MARFIL)
	rotulos.draw_string(BOTON,Vector2(782,655),pista,HORIZONTAL_ALIGNMENT_RIGHT,442,25,MARFIL)
	var detalle := "%02d:%02d  ·  %d PV  ·  %d monedas" % [floori(segundos/60.),segundos%60,estado.vida,estado.monedas]
	rotulos.draw_string(MONO,Vector2(736,700),detalle,HORIZONTAL_ALIGNMENT_RIGHT,488,23,AMBAR)

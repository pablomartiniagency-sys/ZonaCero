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

var ensayo: Node2D
var explorando := false
var transicion := 0.0
var tiempo := 0.0
var centro := 0.5
var destino := 0.5

func _ready() -> void:
	rotulos.draw.connect(_dibujar)
	_preparar_boton(visita)
	_preparar_boton($Jugar, true)
	$Jugar.pressed.connect(jugar)
	_preparar_boton($Duelo)
	$Duelo.pressed.connect(probar_duelo)
	_preparar_boton($Ensayo)
	$Ensayo.pressed.connect(abrir_asedio)
	_preparar_boton(pantalla)
	_preparar_boton($Salir)
	visita.pressed.connect(alternar_visita)
	pantalla.pressed.connect(_pantalla_completa)
	$Salir.pressed.connect(get_tree().quit)
	$Jugar.grab_focus()
	if "--duelo" in OS.get_cmdline_user_args(): probar_duelo.call_deferred()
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

func jugar() -> void:
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Jugar, "duelo_pinar")

func probar_duelo() -> void:
	if ensayo or explorando: return
	_abrir(preload("res://partida/defensa.tscn"), "Carta", $Duelo, "duelo_pinar")
	ensayo.ensayo_duelo()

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
	ensayo.volver.connect(_volver.bind(origen), CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	add_child(ensayo)
	ensayo.get_node(foco).grab_focus()

func _volver(boton: Button) -> void:
	ensayo.queue_free()
	remove_child(ensayo)
	ensayo = null
	for nodo in get_children():
		nodo.show()
	boton.grab_focus()

func alternar_visita() -> void:
	explorando = not explorando
	$Ensayo.visible = not explorando
	$Duelo.visible = not explorando
	$Jugar.visible = not explorando
	visita.text = "Volver al inicio" if explorando else "Explorar El Pinar"
	destino = .18 if explorando else .5

func _pantalla_completa() -> void:
	var completa := get_window().mode == Window.MODE_FULLSCREEN
	get_window().mode = Window.MODE_WINDOWED if completa else Window.MODE_FULLSCREEN
	pantalla.text = "Pantalla completa" if completa else "Volver a ventana"

func _input(evento: InputEvent) -> void:
	if ensayo:
		if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F11:
			_pantalla_completa()
		return
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.keycode:
			KEY_F2:
				abrir_ensayo()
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
	if ensayo: return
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
	if transicion > .75:
		rotulos.draw_rect(Rect2(490, 649, 620, 47), Color("0d1826d9"))
		_centrado("Mueve el ratón o usa las flechas para recorrer la aldea", BOTON, 24, 682, MARFIL)
	rotulos.draw_rect(Rect2(54, 761, 5, 65), AMBAR)
	_texto("01   /   ALDEAS", MONO, 18, Vector2(77, 780), AMBAR)
	_texto("Aldea del Pinar", TITULO, 51, Vector2(76, 829), MARFIL)
	_centrado("EL VELOCISTA   /   %s" % ProjectSettings.get_setting("application/config/version"), MONO, 16, 876, Color("b1c2d4"))

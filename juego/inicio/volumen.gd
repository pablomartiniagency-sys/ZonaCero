extends Control
## Solo actúa sobre la mezcla de esta instancia de Godot. Cada sesión empieza en silencio.
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const PICO_DB := -10.
var boton := Button.new()
var nivel := HSlider.new()
var anterior := 25.
var _foco := true

func _ready() -> void:
	name = "Volumen"
	size = Vector2(322,50)
	z_index = 14
	position = Vector2(1230,32)
	boton.name = "Sonido"
	boton.size = Vector2(166,50)
	boton.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	boton.add_theme_font_override("font",TEXTO)
	boton.add_theme_font_size_override("font_size",22)
	boton.add_theme_color_override("font_color",Color("fff3d4"))
	boton.tooltip_text = "Activar o silenciar el juego (F10)"
	for estado in ["normal","pressed","hover","focus"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color.TRANSPARENT if estado=="focus" else Color("102132")
		estilo.set_border_width_all(2)
		estilo.border_color = Color("577188") if estado=="normal" else Color("ffbf58")
		estilo.set_corner_radius_all(3)
		boton.add_theme_stylebox_override(estado,estilo)
	boton.pressed.connect(alternar)
	add_child(boton)
	nivel.name = "Nivel"
	nivel.position = Vector2(180,3)
	nivel.size = Vector2(128,44)
	nivel.max_value = 100
	nivel.step = 5
	nivel.scrollable = false
	nivel.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	nivel.tooltip_text = "Volumen de Zona Cero"
	nivel.value_changed.connect(_mezclar)
	add_child(nivel)
	_mezclar(0.)

func _draw() -> void:
	draw_rect(Rect2(163,0,159,50),Color("102132"))
	draw_rect(Rect2(163,0,159,50),Color("577188"),false,2.)

func alternar() -> void:
	nivel.value = anterior if nivel.value==0. else 0.

func _mezclar(valor: float) -> void:
	if valor>0.: anterior = valor
	boton.text = "Sonido %d %%" % int(valor) if valor>0. else "Sin sonido   F10"
	AudioServer.set_bus_volume_db(0,PICO_DB+linear_to_db(maxf(.001,valor/100.)))
	AudioServer.set_bus_mute(0,not _foco or valor==0.)

func _notification(que: int) -> void:
	if not is_node_ready(): return
	if que in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_IN]:
		_foco = que==NOTIFICATION_APPLICATION_FOCUS_IN
		_mezclar(nivel.value)

extends Control
## Solo actúa sobre la mezcla de esta instancia de Godot. Cada sesión empieza en silencio
## salvo que el jugador desactive el silencio o mueva el volumen.
const Ajustes := preload("res://datos/ajustes.gd")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
var boton := Button.new()
var nivel := HSlider.new()
var anterior := 25.
var _foco := true
var _sincronizando := false

func _ready() -> void:
	name = "Volumen"
	size = Vector2(322,50)
	z_index = 14
	position = Vector2(1230,32)
	Ajustes.asegurar_buses()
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
	sincronizar_desde_ajustes()

func _draw() -> void:
	draw_rect(Rect2(163,0,159,50),Color("102132"))
	draw_rect(Rect2(163,0,159,50),Color("577188"),false,2.)

func sincronizar_desde_ajustes() -> void:
	_sincronizando = true
	var vg: int = clampi(int(Ajustes.datos.get("vol_general", 25)), 0, 100)
	var sil: bool = bool(Ajustes.datos.get("silencio", true))
	if vg > 0:
		anterior = float(vg)
	nivel.value = 0.0 if sil else float(vg)
	boton.text = "Sonido %d %%" % vg if (not sil and vg > 0) else "Sin sonido   F10"
	Ajustes.aplicar_audio(_foco)
	_sincronizando = false

func alternar() -> void:
	var sil_actual: bool = bool(Ajustes.datos.get("silencio", true)) or int(nivel.value) == 0
	if sil_actual:
		var destino: int = clampi(int(round(anterior)) if anterior > 0. else 25, 5, 100)
		Ajustes.fijar("vol_general", destino, false)
		Ajustes.fijar("silencio", false, true)
	else:
		Ajustes.fijar("silencio", true, true)
	sincronizar_desde_ajustes()

func _mezclar(valor: float) -> void:
	if _sincronizando:
		return
	var iv: int = clampi(int(round(valor)), 0, 100)
	if iv > 0:
		anterior = float(iv)
		Ajustes.fijar("vol_general", iv, false)
		Ajustes.fijar("silencio", false, true)
	else:
		Ajustes.fijar("silencio", true, true)
	boton.text = "Sonido %d %%" % iv if iv > 0 else "Sin sonido   F10"
	Ajustes.aplicar_audio(_foco)

func _notification(que: int) -> void:
	if not is_node_ready(): return
	if que in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_IN]:
		_foco = que==NOTIFICATION_APPLICATION_FOCUS_IN
		Ajustes.aplicar_audio(_foco)

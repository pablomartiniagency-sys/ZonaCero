extends Button
## La ficha solo conoce los datos públicos del recluta. El controlador recibe pressed.
const Iconos := preload("res://partida/iconos.gd")
const RETRATOS := preload("res://arte/equipo.png")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const ORO := Color("ffbf54")
const MENTA := Color("84e7bf")
const TINTA := Color("101b28")
const MARFIL := Color("fff3db")
var _arma := "PISTOLA"
var _grupo := "Voluntario"
var _vida := 0
var _dano := 0
var _coste := 0
var _ocupada := false
var _acento := 0.0

func _ready() -> void:
	flat = true
	for estado in ["normal","focus","pressed","hover","disabled","hover_pressed"]:
		add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func configurar(datos: Dictionary) -> void:
	_coste = datos.aliado.coste
	_dano = datos.arma.dano

func equipo(estado: Dictionary, datos: Dictionary) -> void:
	_arma = "CARABINA" if estado.mejorada else "PISTOLA"
	_dano = datos.mejora.dano if estado.mejorada else datos.arma.dano
	_grupo = "Voluntarios" if estado.defensores.size() == 2 else "Voluntario"
	queue_redraw()

func actualizar(espera: bool, vida: int, monedas: int) -> void:
	if _ocupada == (not espera) and _vida == vida and disabled == (not espera or monedas < _coste):
		return
	_vida = vida
	_ocupada = not espera
	disabled = _ocupada or monedas < _coste
	mouse_default_cursor_shape = CURSOR_ARROW if disabled else CURSOR_POINTING_HAND
	accessibility_name = "Voluntario en posición" if _ocupada else "Reclutar al Voluntario por %d monedas" % _coste
	if _ocupada and vida == 0: accessibility_name = "Voluntario caído"
	queue_redraw()

func _process(delta: float) -> void:
	var valor := 1. if not disabled and is_hovered() else 0.
	if _acento != valor:
		_acento = move_toward(_acento, valor, delta*7.)
		queue_redraw()

func _placa(r: Rect2, corte: float, color: Color) -> void:
	var a := r.position
	var b := r.end
	draw_colored_polygon(PackedVector2Array([a+Vector2(corte,0), Vector2(b.x,a.y),
		b-Vector2(0,corte), b-Vector2(corte,0), Vector2(a.x,b.y), a+Vector2(0,corte)]),color)

func _draw() -> void:
	var tono := MENTA if _ocupada else ORO if not disabled else Color("94a4b3")
	if _ocupada and _vida == 0: tono = Color("ff7966")
	var borde := tono.lerp(MARFIL, _acento*.6)
	var r := Rect2(Vector2.ZERO, size)
	var y := 3. if button_pressed else -4.*_acento
	draw_set_transform(Vector2(0,y))
	_placa(Rect2(0,7,size.x,size.y),14,Color("060d16"))
	if has_focus() and not disabled:
		_placa(r.grow(5),17,Color("ffe1a842"))
	_placa(r,14,borde)
	_placa(r.grow(-3),12,TINTA)
	_placa(r.grow(-7),9,Color("1a2c3c").lerp(Color("283c4a"), _acento))
	# Retrato de la primera celda del atlas. El marco queda dentro del área pulsable.
	draw_texture_rect_region(RETRATOS, Rect2(12,12,136,136), Rect2(2,2,508,508))
	draw_rect(Rect2(12,12,136,136),Color("ffe3ad80"),false,2)
	draw_rect(Rect2(161,16,3,128), Color("0d1926"))
	draw_string(TEXTO,Vector2(188,41),_arma,HORIZONTAL_ALIGNMENT_LEFT,-1,21,tono)
	draw_string(TITULO,Vector2(186,92),_grupo,HORIZONTAL_ALIGNMENT_LEFT,-1,60,MARFIL)
	Iconos.pintar(self,Iconos.CORAZON,Vector2(200,121),2)
	draw_string(TEXTO,Vector2(223,130),"%d PV" % _vida,HORIZONTAL_ALIGNMENT_LEFT,-1,24,MARFIL)
	Iconos.pintar(self,Iconos.BALA,Vector2(317,121),2)
	draw_string(TEXTO,Vector2(335,130),"%d daño" % _dano,HORIZONTAL_ALIGNMENT_LEFT,-1,24,MARFIL)
	var boton := Rect2(448,26,224,108)
	if _ocupada:
		_placa(boton,10,Color("163c3b") if _vida else Color("452531"))
		if _vida == 0:
			draw_rect(Rect2(12,12,136,136),Color("101b2888"))
			for sentido in [-1,1]:
				draw_line(Vector2(545,58-sentido*15),Vector2(575,58+sentido*15),tono,7)
		if _vida > 0: Iconos.pintar(self,Iconos.MARCA,Vector2(560,58),3)
		draw_string(TEXTO,Vector2(448,109),"En posición" if _vida > 0 else "Caído",HORIZONTAL_ALIGNMENT_CENTER,224,28,tono)
	else:
		_placa(Rect2(448,31,224,108),10,Color("98622f") if not disabled else TINTA)
		_placa(boton,10,tono.lerp(Color("ffdc86"),_acento))
		draw_rect(Rect2(458,26,214,3),Color("fff2bda6"))
		draw_string(TITULO,Vector2(448,73),"Reclutar" if not disabled else "Sin fondos",HORIZONTAL_ALIGNMENT_CENTER,224,48,TINTA)
		Iconos.pintar(self,Iconos.MONEDA,Vector2(530,104),3)
		draw_string(TITULO,Vector2(559,117),str(_coste),HORIZONTAL_ALIGNMENT_LEFT,-1,43,TINTA)
	draw_set_transform_matrix(Transform2D.IDENTITY)

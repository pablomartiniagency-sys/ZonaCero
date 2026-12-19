extends Control
const Prueba := preload("res://simulacion/comparacion.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const ORO := Color("ffbf54")
const MARFIL := Color("fff3db")
const MENTA := Color("84e7bf")
const ROJO := Color("ff856e")
const GRIS := Color("bdcdda")
const NOMBRES := ["Sin compra extra","Carabina","Dos Voluntarios"]
const COLUMNAS := [0,500,637,764,890,1021,1140,1282]
signal reproducir(opcion: String, segundo: int)
signal cerrar
var filas: Array[Dictionary] = []
var _botones: Array[Button] = []
var _momentos: Array[Button] = []
var _config: Dictionary
var segundo := 1
var _semilla: int
var _total: int
var _modo: String

func _ready() -> void:
	for i in 3:
		var boton := _boton("Ver",Vector2(1384,313+i*113),Vector2(118,62))
		boton.pressed.connect(_ver.bind(i))
		_botones.append(boton)
	_boton("Esc    Volver",Vector2(1299,123),Vector2(201,60)).pressed.connect(cerrar.emit)
	for s in [1,15,24]:
		var b := _boton("%d s" % s,Vector2(860+_momentos.size()*127,123),Vector2(113,60))
		b.pressed.connect(seleccionar.bind(s))
		b.accessibility_name = "Comparar en el segundo %d" % s
		_momentos.append(b)

func _boton(titulo: String, lugar: Vector2, tam: Vector2) -> Button:
	var boton := Button.new()
	add_child(boton)
	boton.position = lugar
	boton.size = tam
	boton.text = titulo
	boton.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	boton.add_theme_font_override("font",TEXTO)
	boton.add_theme_font_size_override("font_size",26)
	for clave in ["normal","hover","focus","pressed"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("23384b") if clave == "normal" else Color("435870")
		estilo.border_color = Color("62758a") if clave == "normal" else ORO
		estilo.set_border_width_all(2)
		estilo.set_corner_radius_all(4)
		boton.add_theme_stylebox_override(clave,estilo)
	return boton

func abrir(config: Dictionary, semilla: int) -> void:
	_semilla = semilla
	_total = config.ola.cantidad
	_modo = "ASEDIO" if config.id == "asedio_pinar" else "PATRULLA"
	_config = config
	_momentos[2].visible = _modo == "ASEDIO"
	show()
	seleccionar(1 if segundo == 24 and _modo != "ASEDIO" else segundo)
	if not filas.is_empty(): _botones[1].grab_focus()

func seleccionar(s: int) -> void:
	segundo = s
	for i in 3:
		var activo: bool = [1,15,24][i] == segundo
		_momentos[i].add_theme_color_override("font_disabled_color",ORO)
		_momentos[i].add_theme_stylebox_override("disabled",_momentos[i].get_theme_stylebox("hover"))
		_momentos[i].disabled = activo
	filas = Prueba.ejecutar(_config,_semilla,segundo)
	for i in _botones.size():
		_botones[i].visible = not filas.is_empty()
		_botones[i].accessibility_name = "Ver repetición · "+NOMBRES[i]
	if not filas.is_empty(): _botones[1].grab_focus()
	queue_redraw()

func _ver(i: int) -> void:
	reproducir.emit(filas[i].opcion,segundo)

func _centro(txt: String, x: int, y: int, fuente: Font, tam: int, tono: Color) -> void:
	draw_string(fuente,Vector2(x-78,y),txt,HORIZONTAL_ALIGNMENT_CENTER,156,tam,tono)

func _draw() -> void:
	draw_rect(Rect2(0,0,1600,900),Color("040c16d9"))
	draw_rect(Rect2(61,74,1478,748),Color("101c2a"))
	draw_rect(Rect2(61,74,1478,748),Color("46596c"),false,2)
	draw_rect(Rect2(61,74,1478,6),ORO)
	draw_string(MONO,Vector2(104,132),"EL PINAR    /    %s    /    SEMILLA %d" % [_modo,_semilla],HORIZONTAL_ALIGNMENT_LEFT,-1,22,ORO)
	draw_string(TITULO,Vector2(101,205),"Comparar compras",HORIZONTAL_ALIGNMENT_LEFT,-1,77,MARFIL)
	draw_string(MONO,Vector2(722,161),"COMPRA",HORIZONTAL_ALIGNMENT_LEFT,-1,24,ORO)
	if filas.is_empty():
		draw_string(TEXTO,Vector2(104,356),"No se pudo completar la comparación.",HORIZONTAL_ALIGNMENT_LEFT,-1,30,ROJO)
		return
	var etiquetas := ["ESTRATEGIA","COSTE","BAJAS","DAÑO","MURO","SALDO","TIEMPO","CIERRE"]
	draw_string(MONO,Vector2(121,266),etiquetas[0],HORIZONTAL_ALIGNMENT_LEFT,-1,20,GRIS)
	for c in range(1,8):
		_centro(etiquetas[c],COLUMNAS[c],266,MONO,20,GRIS)
	for i in filas.size():
		var f := filas[i]
		var y := 344+i*113
		var gano: bool = f.estado == "despejado"
		var tono := MENTA if gano else ROJO
		draw_rect(Rect2(97,y-50,1414,100),Color("192b3d"))
		draw_rect(Rect2(97,y-50,6,100),tono)
		draw_string(TITULO,Vector2(122,y+13),NOMBRES[i],HORIZONTAL_ALIGNMENT_LEFT,-1,43,MARFIL)
		var muro: int = f.tramos.reduce(func(a,b):return a+b,0)
		var valores := ["",str(f.coste),"%d/%d" % [f.bajas,_total],str(f.dano),"%d/%d" % [muro,f.resistencia*3],str(f.monedas),("%.2f s" % f.tiempo).replace(".",","),"Victoria" if gano else "Derrota"]
		for c in range(1,8):
			_centro(valores[c],COLUMNAS[c],y-3 if c == 4 else y+11,TEXTO,29,tono if c == 7 else ORO if c in [1,5] else MARFIL)
		_centro("%d · %d · %d" % f.tramos,890,y+28,MONO,18,GRIS)
	draw_string(TEXTO,Vector2(110,680),"Compra en el segundo %d. El muro muestra los puntos totales y, debajo, los de cada tramo." % segundo,HORIZONTAL_ALIGNMENT_LEFT,-1,28,MARFIL)
	draw_string(TEXTO,Vector2(110,726),"El daño cuenta solo los puntos de vida quitados. El saldo incluye las monedas ganadas por bajas.",HORIZONTAL_ALIGNMENT_LEFT,-1,25,GRIS)
	draw_string(TEXTO,Vector2(110,774),"Pulsa Ver para reproducir la elección. Pulsa R para volver a jugar por tu cuenta.",HORIZONTAL_ALIGNMENT_LEFT,-1,25,ORO)

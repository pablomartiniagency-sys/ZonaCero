extends Control
## Probador sin simulación ni guardado. Usa las poses y las piezas del frente.
const V := preload("res://datos/voluntario.gd")
const F := preload("res://partida/carta.gd")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const EQUIPO := preload("res://vista/centinela.gd")
const ORO := Color("ffbf58")
const PAPEL := Color("fff3dc")
const NUBE := Color("acbfce")
const OSCURO := Color("0d1926")
const RUTAS := [
	["pulso","fusil","blindaje","placas","centinela"],
	["blindaje","bastion","punta","letal","centinela"],
	["punta","tungsteno","pulso","ritmo","centinela"]
]
const TITULOS := ["Tiro","Resistencia","Munición"]
const TONOS := [ORO,Color("79e5bb"),Color("92d7ff")]
var actor := preload("res://vista/cuerpos.gd").new()
var ruta := 0
var etapa := 0
var t := 0.
var equipado := -10.
var piezas := []
var quieto := false
signal cerrar

func _ready() -> void:
	name = "Equipo"
	size = Vector2(1600,900)
	z_index = 24
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_boton("Cerrar","Volver    Esc",Rect2(1242,84,220,58),cerrar.emit)
	for j in 3:
		_boton("Ruta"+str(j),TITULOS[j],Rect2(803+j*224,195,211,61),_ruta.bind(j))
	for i in 6:
		_boton("Paso"+str(i),"",Rect2(803,278+70*i,659,62),_cambiar.bind(i))
	_boton("Anterior","Anterior",Rect2(803,727,244,72),_mover.bind(-1))
	_boton("Siguiente","Siguiente",Rect2(1062,727,400,72),_mover.bind(1))
	_boton("Pausa","Pausar",Rect2(136,731,170,64),_pausa)
	_ruta(0)
	$Siguiente.grab_focus()

func _boton(id: String,rotulo: String,r: Rect2,accion: Callable) -> void:
	var b := Button.new()
	b.name=id
	b.text=rotulo
	b.position=r.position
	b.size=r.size
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	b.add_theme_font_override("font",F.TEXTO)
	b.add_theme_font_size_override("font_size",26)
	b.pressed.connect(accion)
	add_child(b)
	_estilo(b,Color.TRANSPARENT)

func _estilo(b: Button,c: Color) -> void:
	var seleccionado := c.a>0
	for k in ["normal","hover","pressed","focus","disabled"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = c if seleccionado else Color("152d40")
		if k=="hover": estilo.bg_color=estilo.bg_color.lightened(.12)
		estilo.border_color = PAPEL if k=="focus" else c if seleccionado else Color("3c566a")
		estilo.set_border_width_all(3 if k=="focus" else 2)
		if k=="focus": estilo.bg_color = Color.TRANSPARENT
		estilo.set_corner_radius_all(3)
		b.add_theme_stylebox_override(k,estilo)
	for k in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(k,OSCURO if seleccionado else PAPEL)

func _ruta(indice: int) -> void:
	ruta=indice
	for j in 3: _estilo(get_node("Ruta"+str(j)),TONOS[j] if j==ruta else Color.TRANSPARENT)
	_cambiar(etapa)

func _cambiar(indice: int) -> void:
	if indice!=etapa: equipado=t
	etapa=indice
	piezas=RUTAS[ruta].slice(0,etapa)
	for i in 6:
		var b: Button = get_node("Paso"+str(i))
		var id: String = RUTAS[ruta][i-1] if i>0 else ""
		var nombre: String = V.NODOS[id][0] if i else "Voluntario"
		var objeto: String = EQUIPO.NOMBRES[id] if i else "Equipo inicial"
		b.text="%02d     %s    ·    %s" % [i,nombre,objeto]
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		_estilo(b,TONOS[ruta] if etapa==i else Color.TRANSPARENT)
		for k in ["normal","hover","pressed","focus"]:
			b.get_theme_stylebox(k).content_margin_left=22
	$Anterior.disabled=etapa==0
	$Siguiente.text="Volver al primer paso" if etapa==5 else "Equipar "+V.NODOS[RUTAS[ruta][etapa]][0]
	_estilo($Siguiente,ORO)
	queue_redraw()

func _mover(salto: int) -> void:
	_cambiar(posmod(etapa+salto,6))

func _pausa() -> void:
	quieto=not quieto
	$Pausa.text="Reanudar" if quieto else "Pausar"

func _input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	match e.keycode:
		KEY_ESCAPE: cerrar.emit()
		KEY_RIGHT: _mover(1)
		KEY_LEFT: _mover(-1)
		KEY_SPACE: _pausa()
		_: return
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if quieto: return
	t+=delta
	queue_redraw()

func _texto(texto: String, x: float,y: float, tam: int, color: Color, fuente: Font,ancho: int,centrado := false) -> void:
	draw_string(fuente,Vector2(x,y),texto,HORIZONTAL_ALIGNMENT_CENTER if centrado else HORIZONTAL_ALIGNMENT_LEFT,ancho,tam,color)

func _draw() -> void:
	var tono: Color=TONOS[ruta]
	draw_rect(Rect2(0,0,1600,900),Color("040b15bf"))
	draw_rect(Rect2(91,51,1418,798),OSCURO)
	draw_rect(Rect2(91,51,1418,5),ORO)
	_texto("Equipo del Voluntario",136,133,66,PAPEL,F.TITULO,810)
	_texto("ENSAYO SIN GUARDADO",856,120,23,NUBE,MONO,360)
	draw_rect(Rect2(136,195,620,515),Color("10273b"))
	for j in 172:
		draw_circle(Vector2(143+j*137%605,205+(j*j*11+j*5)%492),1+j%2,Color(.7,.82,1.,.2))
	for j in 4:
		draw_arc(Vector2(445,450),128+36*j,0,TAU,104,Color(tono,.15),1.)
	draw_line(Vector2(198,660),Vector2(697,660),Color("567089"),2)
	draw_set_transform(Vector2(421,658),0.,Vector2(1.,.088))
	draw_circle(Vector2.ZERO,195.,Color("050c15"))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var fase := fmod(t,5.)
	var disparo := fmod(fase,.9) if fase<2.7 else 3.
	actor.mostrar(self,Vector2(420,660),.848,piezas,t,disparo,fase>=1.8 and fase<2.7,t-equipado)
	if disparo<.09:
		var boca: Vector2 = actor.base*actor.p.muzzle
		draw_circle(boca,20,Color(1.,.66,.25,.32))
		draw_line(boca,boca+actor.p.barrel*33,PAPEL,6.)
	_texto("%02d / 05" % etapa,162,237,23,tono,MONO,165)
	_texto("Carabina" if "fusil" in piezas else "Pistola",548,237,24,NUBE,F.TEXTO,200,true)
	_texto("Compara con las flechas del teclado",338,774,24,NUBE,F.TEXTO,418)

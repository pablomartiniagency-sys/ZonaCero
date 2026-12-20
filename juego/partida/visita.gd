extends Control
## La cabaña vuelve a la vida con el primer sellado. Las Eras restablece el agua.
signal cerrar
signal reclamar
const Antes=preload("res://arte/aldeas-atlas.png")
const Despues=preload("res://arte/aldeas-libre.png")
const Texto=preload("res://fuentes/barlow-700.ttf")
const Mono=preload("res://fuentes/ibm-plex-mono-600.ttf")
const Titulo=preload("res://fuentes/jersey-10-400.ttf")
const Oro=Color("ffbf54")
const Verde=Color("84e7bf")
const Hueso=Color("fff3db")
const Nube=Color("bccddb")
const Tinta=Color("091624")
var completa:=false
var guardada:=false
var activa:=false
var reducido:=false
var error:=false
var corte:=536.
var arrastre:=false
var tiempo:=0.

func _boton(id:String,pos:Vector2,ancho:int,rotulo:String,accion:Signal) -> void:
	var b:=Button.new()
	b.name=id
	b.position=pos
	b.size=Vector2(ancho,66)
	b.text=rotulo
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	b.add_theme_font_override("font",Texto)
	b.add_theme_font_size_override("font_size",28)
	for k in ["normal","hover","focus","pressed"]:
		var estilo:=StyleBoxFlat.new()
		estilo.bg_color=Oro if id=="Recoger" else Color("20394a")
		estilo.border_color=Hueso if k!="normal" else estilo.bg_color
		estilo.set_border_width_all(3)
		b.add_theme_stylebox_override(k,estilo)
		b.add_theme_color_override("font_color" if k=="normal" else "font_"+k+"_color",Tinta if id=="Recoger" else Hueso)
	b.pressed.connect(accion.emit)
	add_child(b)

func _ready() -> void:
	name="Visita"
	size=Vector2(1600,900)
	z_index=22
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_boton("Cerrar",Vector2(1270,48),258,"Volver    Esc",cerrar)
	_boton("Recoger",Vector2(1138,752),359,"Recoger mejora",reclamar)
	actualizar()

func actualizar() -> void:
	$Recoger.visible=completa and not guardada
	if $Recoger.visible: $Recoger.grab_focus()
	else: $Cerrar.grab_focus()
	queue_redraw()

func _input(e:InputEvent) -> void:
	if e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_ESCAPE: cerrar.emit()
			KEY_LEFT,KEY_RIGHT: corte=clampf(corte+(48 if e.keycode==KEY_RIGHT else -48),72,1528)
			KEY_HOME: corte=72
			KEY_END: corte=1528
			_: return
		get_viewport().set_input_as_handled()
		queue_redraw()

func _gui_input(e:InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		arrastre=e.pressed and e.position.y>=156 and e.position.y<=630
	if arrastre and (e is InputEventMouseMotion or e is InputEventMouseButton):
		corte=clampf(e.position.x,72,1528)
		queue_redraw()

func _process(delta:float) -> void:
	if reducido: return
	tiempo+=delta
	queue_redraw()

func _texto(texto:String,x:int,y:int,tam:int,color:Color,fuente:Font=Texto) -> void:
	draw_string(fuente,Vector2(x,y),texto,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _draw() -> void:
	draw_rect(Rect2(0,0,1600,900),Tinta)
	_texto("ALDEAS   /   RECONSTRUCCIÓN     0%d / 02"%(2 if completa else 1),72,51,22,Verde,Mono)
	_texto("El Pinar",69,125,87,Hueso,Titulo)
	_texto("Arrastra la línea o usa las flechas para comparar",465,99,27,Nube)
	for i in 2:
		var y:=156+i*242
		var zona:=Rect2(0,2+241.333*i,1086,237)
		draw_texture_rect_region(Antes,Rect2(72,y,1456,232),zona)
		if (i==0 or completa) and corte<1528:
			var dx:=(corte-72)*1086/1456.
			draw_texture_rect_region(Despues,Rect2(corte,y,1528-corte,232),Rect2(dx,zona.position.y,1086-dx,237))
			for j in 17:
				var x:=95+posmod(j*287,1400)
				if x>corte+5:
					var f:=fposmod(j*.47+tiempo*.38,1.)
					draw_rect(Rect2(x,y+193-125*f,4,4),Color(Oro,sin(PI*f)))
		draw_rect(Rect2(72,y,157,46),Tinta)
		_texto("ANTES",101,y+31,22,Hueso,Mono)
		draw_rect(Rect2(1158,y,370,46),Tinta)
		_texto("CABAÑA  /  HABITADA" if not i else "TORRE  /  RESTAURADA" if completa else "TORRE  /  EN OBRAS",1191,y+31,22,Verde if not i or completa else Oro,Mono)
	draw_rect(Rect2(corte-2,156,4,474),Hueso)
	draw_circle(Vector2(corte,393),32,Tinta)
	draw_circle(Vector2(corte,393),31,Hueso,false,3)
	for d in [-1,1]:
		draw_polyline(PackedVector2Array([Vector2(corte+d*6,382),Vector2(corte+d*17,393),Vector2(corte+d*6,404)]),Oro,4)
	draw_rect(Rect2(72,658,1456,196),Color("172e3c"))
	draw_rect(Rect2(72,658,6,196),Verde if guardada else Oro)
	_texto("Taller del Pinar",105,727,66,Hueso,Titulo)
	_texto("El agua vuelve a la aldea. El taller ya puede abrir." if completa else "Han vuelto los vecinos. Libera Las Eras para reparar la torre de agua.",108,772,28,Nube)
	_texto("Voluntario   ·   −5 % de XP por nivel   ·   "+("En vigor" if activa else "Próximo intento" if guardada else "Recógela para el próximo intento" if completa else "Repara la torre para desbloquearla"),108,818,26,Verde)
	_texto("ACTIVO" if activa else "MEJORA RECOGIDA" if guardada else "NO SE PUDO GUARDAR" if error else "PASIVA PERMANENTE" if completa else "PENDIENTE",1158,720,24,Verde if guardada else Oro,Mono)

extends Control
signal cerrar
const Clases=preload("res://datos/clases.gd")
const Sim=preload("res://simulacion/formacion.gd")
const T=preload("res://fuentes/jersey-10-400.ttf")
const M=preload("res://fuentes/ibm-plex-mono-600.ttf")
const B=preload("res://fuentes/barlow-700.ttf")
const ORO=Color("ffc05c")
const CREMA=Color("fff3dc")
const TINTA=Color("0c1723")
const VERDE=Color("7eeace")
const ROJO=Color("ff8565")
const CENTRO=Vector2(800,450)
var plano:=Node2D.new()
var vista:=preload("res://vista/despliegue.gd").new()
var hud:=Node2D.new()
var sim:Sim
var pausa:=false
var lento:=false
var residuo:=0.
var zoom:=1.
var centro:=CENTRO
var modo:=0
var foco:=-1
var arrastre:=false
var video:=false
var directo:=false
var medir:=false
var banco:=false
var muestra:=0
var marca:=0

func _ready():
	name="Formacion"
	size=Vector2(1600,900)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var args:=OS.get_cmdline_user_args()
	directo="--formacion" in args
	video="--video-formacion" in args
	medir="--medir" in args
	banco="--rendimiento-formacion" in args
	if directo: get_window().title="Zona Cero · D01.3 · Compañeros"
	add_child(plano)
	plano.add_child(preload("res://vista/explanada.gd").new())
	plano.add_child(vista)
	add_child(hud)
	hud.draw.connect(_marco)
	_reiniciar(false)
	if "--detalle" in args: _elegir(1)
	if "--escuadra" in args: _elegir(8)
	if "--prueba-formacion" in args:
		await get_tree().process_frame
		await preload("res://pruebas/formacion.gd").new().probar(self)

func _reiniciar(asedio:bool):
	sim=Sim.new(asedio)
	vista.partida=sim
	pausa=false
	residuo=0.
	_refrescar()

func _refrescar():
	centro=centro.clamp(CENTRO/zoom,CENTRO*2.-CENTRO/zoom)
	plano.scale=Vector2.ONE*zoom
	plano.position=(CENTRO-centro*zoom).round()
	if vista.revista>=0: plano.transform=Transform2D.IDENTITY
	vista.ampliado=zoom>1.3 or vista.revista>=0
	vista.ventana=Rect2(centro-CENTRO/zoom,CENTRO*2/zoom).grow(90.)
	vista.queue_redraw()
	hud.queue_redraw()

func _process(delta):
	if banco:
		if muestra==0: marca=Time.get_ticks_usec()
		muestra+=1
		if muestra==241:
			print("Fotogramas/s en 240 cuadros · ",240000000./(Time.get_ticks_usec()-marca)," · plano ",modo," · vivos ",sim.vivos+sim.horda)
			if modo==2: get_tree().quit()
			elif modo==1: _elegir(2)
			else: _elegir(1)
			muestra=0
		# Repetir el instante de máxima carga con los disparos de apertura.
		if sim.paso>=96: _reiniciar(false)
		sim.avanzar()
		_refrescar()
		return
	if video:
		var frame:=Engine.get_process_frames()
		match frame:
			1: _elegir(8)
			91: _elegir(8)
			158: _elegir(2)
			215: _elegir(8)
			216: _elegir(1)
			273: _elegir(3)
			342: _elegir(4)
			395: _elegir(5)
			455: _elegir(6)
		match frame-455:
			43: _elegir(1)
			176: _elegir(2)
			287: _elegir(0)
			436: _elegir(4)
			471: _elegir(1)
			590: _elegir(3)
			662: _elegir(2)
			735: _elegir(3)
			736: _elegir(0)
			1110: get_tree().quit()
	if vista.revista>=0:
		vista.reloj+=delta*60.
		vista.queue_redraw()
		return
	if pausa: return
	if sim.final>=0 and sim.paso-sim.final>164:
		_reiniciar(sim.asedio)
		return
	residuo+=minf(delta,.25)*60.*(.25 if lento else 1.)
	if residuo<1.-1e-8: return
	while residuo>=1.-1e-8:
		residuo-=1.
		sim.avanzar()
	_refrescar()

func _boton(i:int)->Rect2:
	if i==8: return Rect2(1114,14,302,50)
	if i==7: return Rect2(1443,14,132,50)
	return Rect2(24+i*223,830,213,55)

func _elegir(i:int):
	if vista.revista>=0:
		if i<0: return
		if i<6: vista.revista=i
		elif i==8: vista.maniobras=not vista.maniobras
		else: vista.revista=-1
		foco=-1
		_refrescar()
		return
	match i:
		8:
			vista.revista=0
			vista.maniobras=false
			vista.reloj=0.
			arrastre=false
		0,1,2:
			modo=i
			zoom=[1.,2.62,2.25][i]
			centro=[CENTRO,Vector2(280,488),Vector2(754,485)][i]
		3: lento=not lento
		4: _reiniciar(not sim.asedio)
		5: pausa=not pausa
		6: _reiniciar(sim.asedio)
		7:
			if directo: get_tree().quit()
			else: cerrar.emit()
			return
	_refrescar()

func _localizar(p:Vector2)->int:
	for i in 9:
		if _boton(i).has_point(p): return i
	return -1

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if vista.revista>=0:
			match e.keycode:
				KEY_ESCAPE,KEY_BACKSPACE,KEY_V: _elegir(7)
				KEY_SPACE: _elegir(8)
				KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: _elegir(e.keycode-KEY_1)
				KEY_LEFT,KEY_RIGHT: _elegir((vista.revista+(1 if e.keycode==KEY_RIGHT else 5))%6)
				_: return
			get_viewport().set_input_as_handled()
			return
		match e.keycode:
			KEY_V: _elegir(8)
			KEY_SPACE: _elegir(5)
			KEY_L: _elegir(3)
			KEY_R: _elegir(6)
			KEY_ESCAPE,KEY_BACKSPACE: _elegir(7)
			KEY_1,KEY_2,KEY_3: _elegir(e.keycode-KEY_1)
			KEY_F3: medir=not medir
			KEY_F11: get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			_: return
		get_viewport().set_input_as_handled()
	if e is InputEventMouseMotion:
		foco=_localizar(e.position)
		mouse_default_cursor_shape=CURSOR_POINTING_HAND if foco>=0 else CURSOR_DRAG if zoom>1 else CURSOR_ARROW
		if arrastre and zoom>1:
			centro-=e.relative/zoom
			modo=-1
			_refrescar()
		hud.queue_redraw()
	elif e is InputEventMouseButton:
		var i:=_localizar(e.position)
		if e.button_index==MOUSE_BUTTON_LEFT:
			arrastre=e.pressed and i<0 and vista.revista<0
			if e.pressed and i>=0: _elegir(i)
		elif vista.revista<0 and e.pressed and i<0 and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var antes:=zoom
			zoom=clampf(antes*(1.25 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .8),1.,4.)
			centro+=(e.position-CENTRO)*(1./antes-1./zoom)
			modo=0 if zoom==1. else -1
			_refrescar()
		get_viewport().set_input_as_handled()

func _texto(f:Font,s:String,x:int,y:int,tam:int,c:Color,w:int):
	hud.draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,tam,c)

func _marco():
	hud.draw_rect(Rect2(0,0,1600,78),TINTA)
	hud.draw_rect(Rect2(0,815,1600,85),TINTA)
	hud.draw_rect(Rect2(0,76,1600,3),ORO)
	if vista.revista>=0:
		var h:=vista.revista
		_texto(T,"Compañeros",18,56,54,CREMA,282)
		_texto(M,Clases.NOMBRES[h].to_upper()+"   /   "+Clases.ARMAS[h].to_upper(),310,48,22,Clases.TONOS[h],778)
		for i in 9:
			var r:=_boton(i)
			var c:Color=Clases.TONOS[h] if i==h else Color("374e61") if foco==i else Color("203344")
			hud.draw_rect(r,c)
			var s:String=Clases.NOMBRES[i] if i<6 else ["Ver batalla","Volver","Ver guardia" if vista.maniobras else "Ver recargas"][i-6]
			_texto(B,s,int(r.position.x),int(r.position.y)+36,25,TINTA if i==h else ORO if i>=6 else CREMA,int(r.size.x))
		return
	_texto(T,"El último puesto",15,55,50,CREMA,330)
	for j in 2:
		var x:=380+j*293
		var c:=VERDE if j==0 else ROJO
		var v:=sim.vivos if j==0 else sim.horda
		_texto(T,str(v),x,55,54,c,73)
		_texto(M,"SOLDADOS" if j==0 else "ZOMBIS",x+80,37,22,CREMA,145)
		hud.draw_rect(Rect2(x+83,49,139,6),Color("344054"))
		hud.draw_rect(Rect2(x+83,49,139.*v/(50 if j==0 else 300),6),c)
	_texto(M,"ASEDIO" if sim.asedio else "DEFENSA",945,47,24,ROJO if sim.asedio else ORO,142)
	hud.draw_rect(_boton(8),Color("374e61") if foco==8 else Color("203344"))
	_texto(M,"%d FPS · %d" % [Engine.get_frames_per_second(),vista.visibles] if medir else "V · Compañeros",1114,47,23,ORO,302)
	var etiquetas:=["General","Soldados","Barricada","× 0,25" if lento else "Lento","Ver defensa" if sim.asedio else "Ver asedio","Seguir" if pausa else "Pausa","Repetir","Salir" if directo else "Volver"]
	for i in 8:
		var r:=_boton(i)
		var activo:=modo==i or i==3 and lento or i==5 and pausa
		hud.draw_rect(r,ORO if activo else Color("374e61") if foco==i else Color("203344"))
		if foco==i: hud.draw_rect(r,CREMA,false,2.)
		_texto(B,etiquetas[i],int(r.position.x),int(r.position.y)+36,26,TINTA if activo else CREMA if i!=4 else ORO,int(r.size.x))
	if sim.final>=0:
		hud.draw_rect(Rect2(525,102,550,78),Color("091220ed"))
		_texto(T,"Posición defendida" if sim.horda==0 else "Han cruzado la línea",525,158,55,VERDE if sim.horda==0 else ROJO,550)

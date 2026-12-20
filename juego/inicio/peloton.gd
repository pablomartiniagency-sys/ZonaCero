extends Node2D
## Exhibición sin simulación ni guardado. Las poses usan el mismo reloj local que el frente.
const LETRA=preload("res://fuentes/jersey-10-400.ttf")
const MONO=preload("res://fuentes/ibm-plex-mono-600.ttf")
const SANS=preload("res://fuentes/barlow-700.ttf")
const NOMBRES=["Voluntario","Exploradora","Brechador"]
const FINAL=["Centinela","Lince","Muralla"]
const COLOR=[Color("ff8972"),Color("7fe0bf"),Color("ffc65d")]
const MARFIL=Color("fff1d2")
const ORO=Color("ffc25d")
const NOCHE=Color("0c1622")
const FASES=["Guardia","Disparo","Recarga","Impacto","Equipo","Evolución","Caída"]
const INICIO=[0.,2.3,5.,7.5,9.5,13.,18.5,21.]
const BARRA=Rect2(44,734,1512,32)
var actor=preload("res://vista/cuerpos.gd").new()
var tiempo:=0.
var pausa:=false
var lenta:=false
var arrastra:=false
var captura:=false
var video:=false
var foco:=-1

func _ready():
	get_window().title="Zona Cero · B06.7 · Animaciones"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var args=OS.get_cmdline_user_args()
	video="--video" in args
	captura="--capturas" in args
	if captura: _capturar.call_deferred(args[-1])

func _capturar(dir:String):
	for t in [1.,2.76,5.88,7.99,12.7,14.8,15.79,19.22,20.5]:
		tiempo=t
		queue_redraw()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var ruta=dir.path_join("B067-%04d-%d.png"%[roundi(t*100),get_window().size.x])
		if get_viewport().get_texture().get_image().save_png(ruta)!=OK:
			get_tree().quit(1)
			return
	get_tree().quit()

func _process(delta):
	if pausa or captura or arrastra: return
	tiempo=fmod(tiempo+delta*(.25 if lenta else 1.),INICIO[-1])
	queue_redraw()

func _fase()->int:
	for i in FASES.size():
		if tiempo<INICIO[i+1]: return i
	return 0

func _elegir(i:int):
	if i<0: return
	if i<7: tiempo=INICIO[i]
	elif i==7: pausa=not pausa
	elif i==8: lenta=not lenta
	elif i==9: tiempo=0.
	queue_redraw()

func _boton(i:int)->Rect2:
	if i<7: return Rect2(44+i*160,774,153,58)
	return Rect2(1178+130*(i-7),774,118,58)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: _elegir(7)
			KEY_L: _elegir(8)
			KEY_R: _elegir(9)
			KEY_ESCAPE: get_tree().quit()
			KEY_RIGHT: _elegir((_fase()+1)%7)
			KEY_LEFT: _elegir((_fase()+6)%7)
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		arrastra=e.pressed and BARRA.has_point(e.position)
		if e.pressed:
			for i in 10:
				if _boton(i).has_point(e.position): _elegir(i)
	if e is InputEventMouseMotion:
		foco=-1
		for i in 10:
			if _boton(i).has_point(e.position): foco=i
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if foco>=0 or BARRA.has_point(e.position) else Input.CURSOR_ARROW)
		queue_redraw()
	if arrastra and e is InputEventMouse:
		tiempo=clampf((e.position.x-BARRA.position.x)/BARRA.size.x,0.,.9999)*INICIO[-1]
		queue_redraw()

func _texto(f:Font,s:String,x:float,y:float,tam:int,c:Color,ancho:float):
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,ancho,tam,c)

func _draw():
	var fase=_fase()
	draw_rect(Rect2(0,0,1600,900),Color("0e18234a"))
	draw_rect(Rect2(0,0,1600,94),NOCHE)
	draw_rect(Rect2(46,27,6,40),ORO)
	draw_string(LETRA,Vector2(70,65),"ZONA CERO",0,-1,56,MARFIL)
	draw_string(MONO,Vector2(326,55),"EL PINAR  /  B06.7",0,-1,22,ORO)
	_texto(MONO,"SECUENCIA   %02d / 07"%(fase+1),941,55,22,Color("abc0cd"),310)
	_texto(LETRA,FASES[fase].to_upper(),1260,62,46,MARFIL,290)
	for h in 3: _figura(h)
	draw_rect(Rect2(0,721,1600,179),NOCHE)
	draw_rect(Rect2(44,747,1512,6),Color("344354"))
	var k=tiempo/INICIO[-1]*1512.
	draw_rect(Rect2(44,747,k,6),ORO)
	for t in INICIO: draw_rect(Rect2(42+1512*t/INICIO[-1],743,4,14),MARFIL)
	draw_circle(Vector2(44+k,750),9,ORO)
	for i in 10:
		var r=_boton(i)
		var activo=i==fase or (i==8 and lenta)
		var titulo=FASES[i] if i<7 else [("Seguir" if pausa else "Pausa"),("× 0,25" if lenta else "Lento"),"Repetir"][i-7]
		draw_rect(r,ORO if activo else Color("374c5e") if foco==i else Color("1e2d3d") if i<7 else Color("304454"))
		_texto(SANS,titulo,r.position.x,812,26,NOCHE if activo else MARFIL,r.size.x)
	_texto(MONO,"ESPACIO  Pausa     L  Cámara lenta     R  Reiniciar     ← →  Escena     ESC  Salir",0,875,22,Color("b1c2cf"),1600)

func _figura(h:int):
	var t=tiempo
	var x=266.+534*h
	var caida=smoothstep(18.86+h*.12,19.65+h*.12,t)
	var pie=Vector2(x-21+19*caida,695-29*caida)
	var edad=5.
	var cadencia:float=[1.26,1.42,1.6][h]
	var carga=false
	for disparo in [2.74+h*.16,3.83+h*.21,5.2+h*.12,15.77+h*.14,16.9+h*.23]:
		if t>=disparo:
			edad=t-disparo
			carga=disparo>=5. and disparo<6. and edad<cadencia
	var herida=t-7.9-.18*h
	var muerte=t-18.86-.12*h
	if muerte>=0.: herida=muerte
	var mejoras=[]
	var cambio=6.
	for i in 4:
		var inicio:float=[9.64,10.72,11.86,13.18][i]+h*.15
		if t>=inicio:
			mejoras.append(["fusil","blindaje","placas","centinela"][i])
			cambio=t-inicio
	var blindado=mejoras.size()==4
	var rifle=not mejoras.is_empty()
	var mira=(.155+.03*sin(t*3.))*(1.-smoothstep(1.75,2.65,t))-.085*sin(t*1.35+.3*h)
	actor.colocar(self,pie,.85,Color.WHITE)
	actor.p.soldado(t+.91*h,edad,herida if herida>=0 else 5.,muerte,rifle,carga,mira,h,mejoras,cadencia,cambio)
	draw_set_transform(pie+Vector2(0,29*caida),0.,Vector2(1.,.12))
	draw_circle(Vector2.ZERO,158+72*actor.p.suelo,Color("070d15bd"))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	actor.soldier(rifle,mejoras)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_destello(h,edad)
	var nombre=FINAL[h] if blindado else NOMBRES[h]
	var detalle=["EQUIPO INICIAL","ARMA","PROTECCIÓN","PLACAS","FORMA FINAL"][mejoras.size()]
	draw_rect(Rect2(x-166,111,332,93),Color("09111fd9"))
	draw_rect(Rect2(x-166,111,332,3),COLOR[h])
	_texto(LETRA,nombre,x-166,160,52,MARFIL,332)
	_texto(MONO,detalle,x-166,189,19,COLOR[h],332)

func _destello(h:int,edad:float):
	var boca:Vector2=actor.base*actor.p.muzzle
	var dir:Vector2=actor.p.barrel
	if edad<.105:
		var f=1.-edad/.105
		draw_set_transform(boca,dir.angle(),Vector2.ONE*(.8+.16*h)*f)
		for j in 6: draw_circle(Vector2.ZERO,22+10*j,Color(1.,.54,.15,.08*f))
		draw_colored_polygon(PackedVector2Array([Vector2(-3,0),Vector2(33,-26),Vector2(26,-9),Vector2(101,0),Vector2(34,8),Vector2(45,28)]),ORO)
		draw_line(Vector2.ZERO,Vector2(56,0),MARFIL,11.)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if edad<.65:
		var pos:Vector2=actor.base*actor.p.shell+Vector2(-218*edad,-328*edad+660*edad*edad)
		draw_set_transform(pos,-15*edad)
		draw_rect(Rect2(-8,-4,16,8),ORO if h!=2 else Color("d73724"))
		draw_rect(Rect2(5,-5,4,10),MARFIL)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		for i in 5:
			var punto=boca+Vector2(13*i+22*edad,-edad*(65+14*i)+6*sin(edad*11+i))
			draw_circle(punto,5+edad*18,Color(.92,.9,.82,.22*(1.-edad/.65)))

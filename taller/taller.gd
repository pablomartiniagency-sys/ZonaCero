extends Node2D
## Probador de arte estático. No crea una partida ni lee el perfil.
const A = preload("res://atlas.gd")
const DISPLAY = preload("res://recursos/jersey-10-400.ttf")
const MONO = preload("res://recursos/ibm-plex-mono-600.ttf")
const F = preload("res://recursos/barlow-700.ttf")
const TINTA := Color("0a111a")
const PAPEL := Color("fff5df")
const ORO := Color("ffc165")
const AZUL := Color("a6bbce")
const COLOR := [Color("ff856e"),Color("67e8c1"),Color("ffbf51")]
const ROL := ["MOVILIDAD","PRECISIÓN","CONTENCIÓN"]
const VISTAS := ["Escuadra","Variantes","Montaje","El Pinar"]
var atlas=A.new()
var modo:=0
var variante:=5
var heroe:=0
var piezas:=[31,31,31]
var montados:=false
var cerca:=false
var limpio:=false
var zonas: Array=[]
var cursor:=-1
var pruebas:=false

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	get_window().title="Zona Cero · Taller de sprites · B06.6"
	get_window().min_size=Vector2i(800,450)
	var args:=OS.get_cmdline_user_args()
	if "--capturas" in args:
		pruebas=true
		_probar.call_deferred(args[-1])

func _activar(accion:String,i:int):
	match accion:
		"modo": modo=i
		"variante":
			variante=i
			montados=false
		"montados": montados=not montados
		"heroe": heroe=i
		"pieza": piezas[heroe]^=1<<i
		"todo": piezas[heroe]=i
		"zoom": cerca=not cerca
		"fondo": limpio=not limpio
		"ver":
			heroe=i
			modo=1
		"abrir":
			variante=i
			modo=0
		"salir": get_tree().quit()
	cursor=-1
	queue_redraw()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: get_tree().quit()
			KEY_TAB: _activar("modo",(modo+1)%4)
			KEY_1,KEY_2,KEY_3: _activar("heroe",e.keycode-KEY_1)
			KEY_LEFT,KEY_RIGHT:
				var d:=1 if e.keycode==KEY_RIGHT else -1
				if modo in [1,2]: _activar("heroe",posmod(heroe+d,3))
				else: _activar("variante",posmod(variante+d,6))
			KEY_Z: _activar("zoom",0)
			KEY_F11: get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if pruebas: return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var id:=-1
		for j in zonas.size():
			if zonas[j][0].has_point(e.position): id=j
		if id!=cursor:
			cursor=id
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if cursor>=0 else Input.CURSOR_ARROW)
			queue_redraw()
		if id>=0 and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			_activar(zonas[id][1],zonas[id][2])

func _txt(t:String,x:float,y:float,tam:int,c:=PAPEL,fuente:Font=F,w:float=-1):
	draw_string(fuente,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_CENTER if w>0 else HORIZONTAL_ALIGNMENT_LEFT,w,tam,c)

func _zona(r:Rect2,a:String,i:int) -> bool:
	zonas.append([r,a,i])
	return cursor==zonas.size()-1

func _boton(r:Rect2,t:String,a:String,i:int,activo:=false,c:=ORO):
	var sobre:=_zona(r,a,i)
	draw_rect(r,c if activo else Color("273e50") if sobre else Color("172636"))
	draw_rect(r,PAPEL if sobre else c if activo else Color("3b5263"),false,2)
	_txt(t,r.position.x,r.get_center().y+9,26,TINTA if activo else PAPEL,F,r.size.x)

func _ficha(r:Rect2,h:int):
	var tono: Color=COLOR[h]
	draw_rect(r,Color("101c2a"))
	for j in 10: draw_circle(r.get_center(),r.size.x*(.46-.037*j),Color(tono,.016))
	draw_rect(r,Color("344454"),false,2)
	draw_rect(Rect2(r.position.x,r.position.y,r.size.x,4),tono)

func _sombra(centro:Vector2,ancho:float):
	draw_set_transform(centro,0.,Vector2(1,.095))
	draw_circle(Vector2.ZERO,ancho,Color("050910bd"))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _barra():
	draw_rect(Rect2(0,0,1600,116),TINTA)
	draw_rect(Rect2(45,28,5,61),ORO)
	_txt("ZONA CERO   /   ARTE    06.6",68,44,19,ORO,MONO)
	_txt("Taller de sprites",66,92,55,PAPEL,DISPLAY)
	for i in 4: _boton(Rect2(628+i*189,37,177,54),VISTAS[i],"modo",i,modo==i)
	_boton(Rect2(1430,37,125,54),"Salir","salir",0)
	draw_rect(Rect2(0,756,1600,144),TINTA)
	if modo in [0,3]:
		for i in 6:
			_boton(Rect2(45+i*254,776,240,61),A.VARIANTES[i],"variante",i,variante==i and not (modo==3 and montados))
	else:
		for i in 3:
			_boton(Rect2(45+i*308,776,292,61),A.HEROES[i],"heroe",i,heroe==i,COLOR[i])
		if modo==2:
			_boton(Rect2(1176,776,177,61),"Quitar todo","todo",0)
			_boton(Rect2(1366,776,189,61),"Equipar todo","todo",31)
		else: _boton(Rect2(1210,776,345,61),"Probar accesorios   →","modo",2)
	_txt(["Pulsa un soldado para ver sus seis variantes.","Pulsa una variante para comparar a los tres soldados.","Activa o quita piezas sobre el uniforme inicial.","Compara la silueta y el arma sobre el fondo de El Pinar."][modo],46,878,24,AZUL)
	_txt("← →   CAMBIAR    /    TAB   VISTA    /    F11   PANTALLA",886,877,19,AZUL,MONO,668)

func _escuadra():
	for h in 3:
		var x:=45+h*507
		var r:=Rect2(x,126,494,611)
		_ficha(r,h)
		if _zona(r,"ver",h): draw_rect(r,COLOR[h],false,3)
		_txt("0%d    /    %s" % [h+1,A.HEROES[h].to_upper()],x+26,169,22,COLOR[h],MONO)
		_txt(A.FINAL[h] if variante==5 else A.VARIANTES[variante],x+24,227,61,PAPEL,DISPLAY)
		_txt(ROL[h],x+26,259,19,AZUL,MONO)
		var k:=variante
		var alto:=405. if h!=2 else 420.
		var region:Rect2i=atlas.regiones[h][k]
		var centro:float=x+247+(A.PIES[h][k]-region.get_center().x)*alto/region.size.y
		var pie:=Vector2(centro,697)
		_sombra(pie-Vector2(0,5),alto*.38)
		atlas.figura(self,h,k,pie,alto)

func _variantes():
	for k in 6:
		var x:=45+(k%3)*507
		var y:=126+310*(k/3)
		var r:=Rect2(x,y,494,300)
		_ficha(r,heroe)
		if _zona(r,"abrir",k): draw_rect(r,COLOR[heroe],false,3)
		_txt("0"+str(k+1),x+22,y+44,22,COLOR[heroe],MONO)
		_txt(A.FINAL[heroe] if k==5 else A.VARIANTES[k],x+22,y+87,39,PAPEL,DISPLAY)
		var rect:Rect2i=atlas.regiones[heroe][k]
		var pie:=Vector2(x+316+(A.PIES[heroe][k]-rect.get_center().x)*258./rect.size.y,y+280)
		_sombra(pie-Vector2(0,4),93)
		atlas.figura(self,heroe,k,pie,258)
		var extras:Array=[[],[0],[1,3],[2],[1,3],[4]][k]
		for j in extras.size():
			_icono(heroe,extras[j],Vector2(x+56+74*j,y+233),64.)

func _icono(h:int,i:int,p:Vector2,ancho:float):
	var medida:=Vector2(atlas.regiones[h][i+6].size)
	var tam:=medida*ancho/maxf(medida.x,medida.y)
	atlas.dibujar(self,h,i+6,Rect2(p-tam*.5,tam))

func _montaje():
	var tono:Color=COLOR[heroe]
	var r:=Rect2(45,126,914,611)
	_ficha(r,heroe)
	_txt("0%d    /    %s" % [heroe+1,ROL[heroe]],69,170,21,tono,MONO)
	_txt(A.HEROES[heroe],67,224,55,PAPEL,DISPLAY)
	_boton(Rect2(754,145,180,51),"Fondo claro" if not limpio else "Fondo oscuro","fondo",0)
	if limpio: draw_rect(Rect2(64,242,875,480),Color("c2d1d6"))
	for j in 2:
		var pie:=Vector2(253+425*j,661)
		_sombra(pie-Vector2(0,4),145)
		atlas.figura(self,heroe,0,pie,374,piezas[heroe] if j else 0)
		_txt("CON EQUIPO" if j else "INICIAL",pie.x-131,705,21,TINTA if limpio else PAPEL,MONO,262)
	_txt("ACCESORIOS    /    %d DE 5" % _cantidad(),994,167,23,tono,MONO)
	for i in 5:
		var slot:=Rect2(989,189+i*111,566,99)
		var activo:bool=bool(piezas[heroe] & (1<<i))
		var sobre:=_zona(slot,"pieza",i)
		draw_rect(slot,Color("213344") if sobre else Color("152332"))
		draw_rect(slot,PAPEL if sobre else tono if activo else Color("405669"),false,2)
		_icono(heroe,i,slot.position+Vector2(62,50),83.)
		var t:String=A.PIEZAS[i]
		if i==4 and heroe==1: t="Capucha"
		_txt(t,1113,slot.position.y+61,34,PAPEL)
		_txt("Quitar" if activo else "Añadir",1419,slot.position.y+58,25,tono if activo else AZUL,F,115)

func _cantidad()->int:
	var n:=0
	for i in 5: n+=int(bool(piezas[heroe] & (1<<i)))
	return n

func _pinar():
	draw_rect(Rect2(0,116,1600,89),Color("0a111aea"))
	_txt("EL PINAR   /   "+("DETALLE" if cerca else "PLANO GENERAL"),46,170,26,PAPEL,MONO)
	_boton(Rect2(890,133,328,54),"Usar montaje","montados",0,montados)
	_boton(Rect2(1241,133,314,54),"General    Z" if cerca else "Acercar    Z","zoom",0)
	for h in 3:
		var pie:=Vector2(284+h*510,674)
		var alto:=252.*(1.50 if cerca else .85)
		_sombra(pie-Vector2(0,4),alto*.38)
		atlas.figura(self,h,0 if montados else variante,pie,alto,piezas[h] if montados else 0)
		_txt(A.FINAL[h] if variante==5 and not montados else A.HEROES[h],pie.x-166,733,40,PAPEL,DISPLAY,332)

func _draw():
	zonas.clear()
	get_node("../Fondo").visible=modo==3
	if modo!=3: draw_rect(Rect2(0,0,1600,900),Color("0b121c"))
	match modo:
		0: _escuadra()
		1: _variantes()
		2: _montaje()
		3: _pinar()
	_barra()

func _foto(destino:String,nombre:String):
	queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var ruta:=destino.path_join(nombre+".png")
	if get_viewport().get_texture().get_image().save_png(ruta)!=OK: push_error(ruta)

func _probar(destino:String):
	for i in 6:
		_activar("variante",i)
		await _foto(destino,"grupo"+str(i))
	for h in 3:
		_activar("ver",h)
		await _foto(destino,"rutas"+str(h))
		_activar("modo",2)
		_activar("todo",0)
		for j in 5: _activar("pieza",j)
		assert(_cantidad()==5)
		await _foto(destino,"equipo"+str(h))
	_activar("modo",3)
	await _foto(destino,"pinar")
	_activar("zoom",0)
	await _foto(destino,"detalle")
	_activar("montados",0)
	await _foto(destino,"montaje")
	if "--combinaciones" in OS.get_cmdline_user_args(): await _exportar(destino)
	print("Taller · 15 vistas · ",get_window().size)
	get_tree().quit()
func _exportar(destino:String):
	# El mismo dibujo del probador sobre transparencia, con origen de pies común.
	var visor:=SubViewport.new()
	visor.size=Vector2i(576,576)
	visor.transparent_bg=true
	visor.disable_3d=true
	visor.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(visor)
	var figura:=Node2D.new()
	figura.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	visor.add_child(figura)
	var estado:=[0,0]
	figura.draw.connect(func():
		atlas.figura(figura,estado[0],0,Vector2(288,564),490.,estado[1]))
	for h in 3:
		var ruta:=destino.path_join("Combinaciones").path_join(A.HEROES[h].to_lower())
		if DirAccess.make_dir_recursive_absolute(ruta)!=OK:
			push_error(ruta)
			return
		for mascara in 32:
			estado[0]=h
			estado[1]=mascara
			figura.queue_redraw()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var archivo:="%02d" % mascara
			for i in 5:
				if mascara & (1<<i): archivo+="-"+A.ARCHIVOS[i+6]
			var img:=visor.get_texture().get_image()
			if img.save_png(ruta.path_join(archivo+".png"))!=OK: push_error(archivo)
	print("Taller · 96 montajes")

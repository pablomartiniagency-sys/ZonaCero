extends Node2D
## Dos simulaciones aisladas y sincronizadas. Cambiar de vista nunca altera los combates.
signal salir
const Sim=preload("res://simulacion/incursion.gd")
const Eras=preload("res://datos/eras.gd")
const Frente=preload("res://vista/frente.gd")
const Puesto=preload("res://partida/puesto.gd")
const T=preload("res://fuentes/jersey-10-400.ttf")
const B=preload("res://fuentes/barlow-700.ttf")
const M=preload("res://fuentes/ibm-plex-mono-600.ttf")
const FONDO=Color("0c1724")
const PAPEL=Color("fff1d2")
const COBRE=Color("ffba50")
const MENTA=Color("80eab9")
const NUBE=Color("b8ceda")
const COLORES=[COBRE,MENTA]
const CORTE=Eras.INICIO-36
var incrustado:=false
var saldo:=172
var ahorro:=false
var elegido:=0
var parejas:Array=[]
var vistas:Array=[]
var puestos:Array=[]
var cabecera:=Node2D.new()
var fondo:=ColorRect.new()
var botones:Array[Button]=[]
var paso:=0
var pausa:=false
var velocidad:=1.
var fraccion:=0.
var final:=0.
var captura:=false
var video:=false

func _ready():
	name="Corredores"
	z_index=25
	fondo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fondo.size=Vector2(1600,900)
	var material_eras:=ShaderMaterial.new()
	material_eras.shader=preload("res://vista/eras.gdshader")
	material_eras.set_shader_parameter("aldeas",preload("res://arte/aldeas.png"))
	fondo.material=material_eras
	fondo.show_behind_parent=true
	add_child(fondo)
	for i in 2:
		var vista:=Frente.new()
		var panel:=Node2D.new()
		panel.name="Panel"
		panel.z_index=2
		vista.add_child(panel)
		vista.position.y=-55
		vista.panel_ensayo=false
		add_child(vista)
		vistas.append(vista)
		var puesto:=Puesto.new()
		puesto.position.y=21
		add_child(puesto)
		puestos.append(puesto)
	cabecera.z_index=4
	cabecera.draw.connect(_dibujar)
	add_child(cabecera)
	_boton("Pausa",1140,26,142,58)
	_boton("× 1",1293,26,109,58)
	_boton("Volver" if incrustado else "Salir",1413,26,145,58)
	_boton("1    Dos Voluntarios",42,752,349,70)
	_boton("2    Con Exploradora",405,752,393,70)
	_boton("Repetir   R",1230,752,159,70)
	_boton("Desde 0",1401,752,157,70)
	_boton("Probar con 127",1161,209,397,54)
	var args=OS.get_cmdline_user_args()
	captura="--capturas-eras" in args
	video="--video-eras" in args
	_reiniciar(CORTE)
	if captura: _fotos.call_deferred(args[-1])

func _boton(txt:String,x:int,y:int,w:int,h:int):
	var btn:=Button.new()
	btn.text=txt
	btn.position=Vector2(x,y)
	btn.size=Vector2(w,h)
	btn.add_theme_font_override("font",B)
	btn.add_theme_font_size_override("font_size",27)
	btn.focus_mode=Control.FOCUS_NONE
	btn.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	btn.pressed.connect(_accion.bind(botones.size()))
	botones.append(btn)
	cabecera.add_child(btn)

func _estilo():
	for i in botones.size():
		var activo:=i==3+elegido
		var tono:Color=COLORES[elegido] if activo else Color("20374a")
		for estado in ["normal","hover","pressed"]:
			var caja:=StyleBoxFlat.new()
			caja.bg_color=tono if estado=="normal" else tono.lightened(.14)
			caja.set_corner_radius_all(4)
			caja.set_border_width_all(2)
			caja.border_color=PAPEL if estado=="hover" else tono.lightened(.12)
			botones[i].add_theme_stylebox_override(estado,caja)
		for clave in ["font_color","font_pressed_color","font_hover_color"]:
			botones[i].add_theme_color_override(clave,FONDO if activo else PAPEL)
	botones[7].text="Volver a %d monedas"%saldo if ahorro else "Tras 3 reparaciones   ·   127"
	botones[0].text="Seguir" if pausa else "Pausa"
	botones[1].text="× 2" if velocidad>1. else "× 0,5" if velocidad<1. else "× 1"
	for i in 2:
		vistas[i].visible=i==elegido
		puestos[i].visible=i==elegido
		puestos[i].set_process(not pausa)
	cabecera.queue_redraw()

func _accion(i:int):
	match i:
		0: pausa=not pausa
		1: velocidad=2. if velocidad==1. else .5 if velocidad==2. else 1.
		2:
			if incrustado: salir.emit()
			else: get_tree().quit()
			return
		3,4: elegido=i-3
		5,6: _reiniciar((678 if ahorro else CORTE) if i==5 else 0)
		7:
			ahorro=not ahorro
			elegido=1
			_reiniciar(678 if ahorro else CORTE)
	_estilo()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: _accion(0)
			KEY_V: _accion(1)
			KEY_ESCAPE: _accion(2)
			KEY_1: _accion(3)
			KEY_2: _accion(4)
			KEY_TAB: _accion(4-elegido)
			KEY_R: _accion(5)
			KEY_0: _accion(6)
		get_viewport().set_input_as_handled()

func _reiniciar(inicio:int):
	paso=0
	fraccion=0.
	pausa=false
	final=0.
	var monedero:=127 if ahorro else saldo
	parejas=[Sim.new(monedero),Sim.new(monedero)]
	parejas[1].contratar()
	for i in 2:
		vistas[i].iniciar(Eras.SEMILLA,60,Eras.TOTAL)
		puestos[i].actualizar(parejas[i].instantanea(),[])
	_estilo()
	_avanzar(inicio)

func _avanzar(n:int):
	for i in 2:
		var sim:Sim=parejas[i]
		var previo:=sim.paso_actual()
		for j in n:
			if not sim.en_marcha(): break
			sim.avanzar()
			if i==1 and not sim.especial and sim.asequible>=0: sim.contratar()
		var s:=sim.instantanea()
		var eventos:=sim.extraer_eventos()
		vistas[i].presentar(s,eventos,pausa,(n-s.paso+previo)/60.)
		puestos[i].actualizar(s,eventos)
	paso+=n
	queue_redraw()
	cabecera.queue_redraw()

func _terminado() -> bool:
	return parejas[0].terminada() and parejas[1].terminada()

func _process(delta):
	if pausa or captura: return
	if _terminado():
		final+=delta
		if final>2.: return
	fraccion+=delta*60.*velocidad
	var n:=floori(fraccion)
	fraccion-=n
	if n>0: _avanzar(n)
	if video:
		var cual:=int(paso>=1550 and paso<1880 or paso>=2130)
		if cual!=elegido: _accion(3+cual)

func _txt(txt:String,x:int,y:int,tam:int,color:Color,fuente:Font=B,ancho:int=-1):
	if ancho>0:
		while tam>18 and fuente.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>ancho: tam-=1
	cabecera.draw_string(fuente,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,ancho,tam,color)

func _rect(x:float,y:float,w:float,h:float,tono:Color):
	cabecera.draw_rect(Rect2(x,y,w,h),tono)

func _draw():
	# Puesto de tiro elevado detrás del primer parapeto.
	for x in [108,249]:
		draw_rect(Rect2(x,429,22,171),Color("1d1923"))
		draw_rect(Rect2(x+4,433,13,158),Color("795036"))
		draw_rect(Rect2(x+5,435,4,150),Color("c58546"))
	for lado in [-1,1]:
		var a:=Vector2(185+lado*72,563)
		var b:=Vector2(185-lado*72,443)
		draw_line(a,b,Color("221c25"),15.)
		draw_line(a,b,Color("76523d"),9.)
	draw_rect(Rect2(73,429,220,24),Color("1c1a26"))
	for i in 2:
		draw_rect(Rect2(76,432+i*9,214,7),Color("9b6039") if i==0 else Color("673922"))
	draw_rect(Rect2(79,430,210,3),Color("ffba60"))
	for i in 4:
		draw_rect(Rect2(89+59*i,432,8,17),Color("3c3a44"))
		draw_rect(Rect2(91+59*i,434,4,4),Color("ffc68b"))
	for j in 94:
		var x:float=fmod(j*521.+paso*(.17+.12*(j%3)),1680.)-40.
		var y:float=311+fmod(j*79.,331.)+12.*sin(.017*paso+j)
		draw_rect(Rect2(x,y,4.,3.),Color("ffdd7972"))

func _dibujar():
	var s:Dictionary=vistas[elegido]._estado
	var tono:Color=COLORES[elegido]
	var fin:=_terminado()
	botones[7].position=Vector2(24,141) if fin else Vector2(1161,209)
	botones[7].size.x=341 if fin else 397
	_rect(0,0,1600,111,FONDO)
	_txt("02   /   ENSAYO",42,39,20,tono,M)
	_txt("Las Eras",40,90,64,PAPEL,T)
	var reloj:=maxi(parejas[0].paso_actual(),parejas[1].paso_actual())
	var valores:=["%02d:%02d"%[floori(reloj/3600.),floori(reloj/60.)%60],"%d / %d"%[s.bajas,Eras.TOTAL],"%d / %d"%[s.rapidos,Eras.RAPIDOS],"%d / %d"%[s.tramos.reduce(func(a,b):return a+b),s.resistencia*3]]
	for i in 4:
		var x:int=[317,487,695,916][i]
		_txt(["TIEMPO","BAJAS","CORREDORES","BARRICADA"][i],x,39,20,NUBE,M)
		_txt(valores[i],x,87,49,PAPEL if i!=2 else COBRE,T)
	_rect(0,107,1600*minf(1.,s.bajas/float(Eras.TOTAL)),4,tono)
	if not fin:
		_rect(362,137,694,99,Color("0c1926f2"))
		_rect(362,137,6,99,tono)
		var tiempo:=maxi(0,ceili(float(Eras.PRIMERO-paso)/60.))
		var encabezado:="Corredores en %d s"%tiempo if tiempo else "Corredores   ·   Avance ×4"
		_txt(encabezado,387,182,45,tono,T)
		var pista:="El rifle busca corredores entre la horda." if elegido else "Las carabinas disparan al más cercano."
		if ahorro and elegido:
			if not parejas[1].especial: pista="La prueba suma una moneda por baja hasta 160."
			elif tiempo>0: pista="Rifle a los %.1f s. Los corredores llegan en %d s."%[parejas[1].asequible/60.,tiempo]
		_txt(pista,388,218,26,PAPEL,B,650)
		_rect(1161,137,397,59,Color("101c2bee"))
		_txt("GOLPES DE CORREDOR   %02d"%s.golpes,1190,175,23,PAPEL,M)
	else:
		_rect(391,152,1159,248,Color("071523f5"))
		_rect(391,152,6,248,MENTA)
		_txt("Resultado de la oleada",424,207,54,PAPEL,T)
		_txt("Llegaron",885,205,23,NUBE)
		_txt("Golpes",1100,205,23,NUBE)
		_txt("Muro restante",1282,205,23,NUBE)
		for i in 2:
			var r:Dictionary=vistas[i]._estado
			var y:=260+i*49
			_txt(["Dos Voluntarios","Con Exploradora"][i],426,y,31,COLORES[i])
			_txt("%d de %d"%[r.contactos,Eras.RAPIDOS],885,y,31,PAPEL)
			_txt(str(r.golpes),1100,y,31,PAPEL)
			_txt("%d PV"%r.tramos.reduce(func(a,b):return a+b),1282,y,31,PAPEL)
		_txt("La Exploradora evitó %d golpes de corredor. Cada golpe cuesta hasta %d PV."%[parejas[0].llegadas-parejas[1].llegadas,Eras.CORREDOR.golpe],424,373,26,MENTA,B,1090)
	_rect(0,712,1600,188,FONDO)
	_rect(0,712,1600,4,tono)
	_txt("MISMA OLEADA   /   %d MONEDAS"%s.monedas,832,770,20,NUBE,M,375)
	_txt(("Rifle   ·   160 monedas" if parejas[1].especial else "Faltan %d monedas"%(160-s.monedas)) if elegido else "Solo carabinas",831,812,31,tono,B,373)
	_txt("TAB  Cambiar pelotón     ESPACIO  Pausa     V  Velocidad     R  Repetir",42,871,21,NUBE,M)
	_txt("ENSAYO SIN GUARDADO",1296,871,21,MENTA,M)

func _fotos(destino:String):
	for corte in [1190,1325,1350,1405,1710,2010,2860]:
		_avanzar(corte-paso)
		for i in 2:
			_accion(3+i)
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var ruta:=destino.path_join("C02-%d-%d-%d.png"%[corte,i,get_window().size.x])
			if get_viewport().get_texture().get_image().save_png(ruta)!=OK:
				get_tree().quit(1)
				return
	get_tree().quit()

extends Control
## D01. El pase de animación y el campo con blancos vivos comparten el mismo actor.
signal cerrar
const C=preload("res://datos/clases.gd")
const Eq=preload("res://datos/equipo.gd")
const Arma=preload("res://simulacion/armamento.gd")
const Sim=preload("res://simulacion/galeria.gd")
const Actor=preload("res://vista/especialistas.gd")
# [PLACEHOLDER] A01 · Fondo del frente antiguo. Ver ARTE_PENDIENTE.md.
const Fondo=preload("res://arte/aldeas.png")
const T=preload("res://fuentes/jersey-10-400.ttf")
const M=preload("res://fuentes/ibm-plex-mono-600.ttf")
const B=preload("res://fuentes/barlow-700.ttf")
const CREMA=Color("fff3dc")
const ORO=Color("ffc05c")
const SUAVE=Color("b1c8d6")
const TINTA=Color("0c1723")
const BOTON=Color("203344")
const ACCIONES=["Ciclo","Guardia","Disparo","Recarga","Impacto","Caída"]
const LARGO=[0.,2.2,2.4,2.3,1.7,1.85]
var actor:=Actor.new()
var infectado:=Actor.new()
var armamento:=Arma.new()
var panel_equipo:=false
var pausa_previa:=false
var combate:Sim
var escena:=0
var tiempo:=0.
var lenta:=false
var pausa:=false
var foco:=-1
var residuo:=0.
var bocas:={}
var directo:=false
var video:=false
var despliegue:Control

func _ready():
	name="Campo"
	size=Vector2(1600,900)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	directo="--campo" in OS.get_cmdline_user_args()
	if directo: get_window().title="Zona Cero · D01 · Campo de tiro"
	video="--video-clases" in OS.get_cmdline_user_args()
	if "--prueba-clases" in OS.get_cmdline_user_args():
		var prueba=preload("res://pruebas/clases.gd").new()
		await get_tree().process_frame
		await prueba.probar(self)

func _process(delta):
	if pausa or panel_equipo or despliegue: return
	if video:
		var frame:=Engine.get_process_frames()
		if frame>=1035: get_tree().quit()
		elif frame>=315 and (frame-315)%120==0: _elegir(10+floori((frame-315)/120.))
	var dt:float=minf(delta,.25)*(.25 if lenta else 1.)
	tiempo+=dt
	if combate:
		residuo+=dt*60.
		while residuo>=1.-1e-8:
			residuo-=1.
			combate.avanzar()
			if combate.ultimo==combate.paso: _registrar_boca()
	else:
		tiempo=fmod(tiempo,10.45 if escena==0 else LARGO[escena])
	queue_redraw()

func _tarjeta(i:int)->Rect2:
	return Rect2(31+517*(i%3),115+316*floori(i/3.),504,303)

func _boton(i:int)->Rect2:
	if i<6: return Rect2(32+i*257,764,249,66)
	if i<9: return Rect2(1062+(i-6)*173,25,159,58)
	return Rect2(775,25,257,58)

func _localizar(pos:Vector2)->int:
	if not combate:
		for i in 6:
			if _tarjeta(i).has_point(pos): return 10+i
	for i in 10:
		if _boton(i).has_point(pos): return i
	return -1

func _elegir(i:int):
	if i<0: return
	if i==9 and not combate:
		despliegue=preload("res://inicio/formacion.gd").new()
		despliegue.cerrar.connect(_volver)
		add_child(despliegue)
		return
	if i>=10 or (combate and i<6):
		combate=Sim.new(i%10,armamento)
		bocas.clear()
		residuo=0.
		pausa=false
		panel_equipo=false
		tiempo=0.
	elif i==6: pausa=not pausa
	elif i==7: lenta=not lenta
	elif i==8 or i==9:
		if i==9:
			combate=null
			tiempo=0.
			pausa=false
		elif directo: get_tree().quit()
		else: cerrar.emit()
	else:
		escena=i
		tiempo=0.
		pausa=false
	foco=-1
	queue_redraw()

func _volver():
	despliegue.queue_free()
	despliegue=null
	foco=-1
	queue_redraw()

func _alternar_equipo():
	if not combate: return
	if not panel_equipo:
		pausa_previa=pausa
		pausa=true
		panel_equipo=true
	else:
		panel_equipo=false
		pausa=pausa_previa
	queue_redraw()

func _clic_equipo(pos:Vector2) -> bool:
	if not combate: return false
	var btn_abrir:=Rect2(452,689,296,41)
	if not panel_equipo:
		if btn_abrir.has_point(pos):
			_alternar_equipo()
			return true
		return false
	var caja:=Rect2(130,118,1340,612)
	var cerrar_btn:=Rect2(1310,136,136,44)
	if cerrar_btn.has_point(pos) or not caja.has_point(pos):
		_alternar_equipo()
		return true
	var cid:String=Eq.CLASES[combate.clase]
	# 7 piezas de Equipo
	for idx in Eq.PIEZAS.size():
		var r:=Rect2(160+(idx%4)*322,228+floori(idx/4.)*92,306,78)
		if r.has_point(pos):
			var pz:String=Eq.PIEZAS[idx]
			if armamento.puede_comprar_pieza(cid,pz,999999,12):
				armamento.comprar_pieza(cid,pz,999999,12)
				queue_redraw()
			return true
	# Habilidad de arma y maestrías (núcleo -> aspecto definitivo)
	var habs:=["r0_base","arma_hab","r0_maest","r1_base","r1_maest"]
	for j in habs.size():
		var rh:=Rect2(160+j*256,422,244,62)
		if rh.has_point(pos):
			if armamento.puede_comprar_habilidad(cid,habs[j],10):
				armamento.comprar_habilidad(cid,habs[j],10)
				queue_redraw()
			return true
	# 3 ramas de especialización + 4 nodos activos
	if armamento.completo(cid):
		for ri in Eq.RAMAS_ESPEC.size():
			var rm:String=Eq.RAMAS_ESPEC[ri]
			var rr:=Rect2(160+ri*428,512,412,54)
			if rr.has_point(pos):
				armamento.elegir_rama(cid,rm)
				queue_redraw()
				return true
		var activa:String=armamento.rama_activa[cid]
		if not activa.is_empty():
			for ni in Eq.ORDEN_ESPEC.size():
				var nd:String=Eq.ORDEN_ESPEC[ni]
				var rn:=Rect2(160+ni*322,582,306,82)
				if rn.has_point(pos):
					if armamento.puede_comprar_especialidad(cid,nd,999999):
						armamento.comprar_especialidad(cid,nd,999999)
						queue_redraw()
					return true
	return true

func _input(e):
	if despliegue: return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_E and combate:
			_alternar_equipo()
			get_viewport().set_input_as_handled()
			return
		if panel_equipo:
			if e.keycode in [KEY_ESCAPE,KEY_BACKSPACE]:
				_alternar_equipo()
				get_viewport().set_input_as_handled()
			return
		if e.keycode>=KEY_1 and e.keycode<=KEY_6: _elegir(10+e.keycode-KEY_1)
		else:
			match e.keycode:
				KEY_ESCAPE,KEY_BACKSPACE: _elegir(9 if combate else 8)
				KEY_SPACE: _elegir(6)
				KEY_L: _elegir(7)
				KEY_R: _elegir(combate.clase if combate else escena)
				KEY_RIGHT,KEY_LEFT: _elegir(((combate.clase if combate else escena)+(1 if e.keycode==KEY_RIGHT else 5))%6)
				KEY_F11:
					get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
				_: return
		get_viewport().set_input_as_handled()
	if e is InputEventMouseMotion:
		if panel_equipo:
			mouse_default_cursor_shape=CURSOR_POINTING_HAND
			return
		foco=_localizar(e.position)
		mouse_default_cursor_shape=CURSOR_POINTING_HAND if foco>=0 else CURSOR_ARROW
		queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if _clic_equipo(e.position):
			get_viewport().set_input_as_handled()
			return
		_elegir(_localizar(e.position))
		get_viewport().set_input_as_handled()

func _texto(f:Font,s:String,x:float,y:float,tam:int,c:Color,w:float,centrar:=false):
	while tam>17 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>w: tam-=1
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT,w,tam,c)

func _draw():
	draw_rect(Rect2(0,0,1600,900),TINTA)
	for j in 3:
		draw_polyline(PackedVector2Array([Vector2(35,33+15*j),Vector2(56,44+15*j),Vector2(77,33+15*j)]),ORO,7)
	_texto(T,"Campo de tiro",101,77,68,CREMA,370)
	_texto(M,"D01   /   "+("COMBATE" if combate else "PELOTÓN"),485,62,23,ORO,283)
	if combate: _frente()
	else:
		for i in 6: _figura(i)
	for i in 10:
		var r:=_boton(i)
		var rotulo:String
		if i<6: rotulo=C.NOMBRES[i] if combate else ACCIONES[i]
		else: rotulo=[("Seguir" if pausa else "Pausa"),("× 0,25" if lenta else "Lento"),("Salir" if directo else "Inicio"),"Ver pelotón" if combate else "Batalla 50 × 300"][i-6]
		var activo:bool=(i==9 and not combate) or (i<6 and i==(combate.clase if combate else escena)) or (i==6 and pausa) or (i==7 and lenta)
		var tono:Color=C.TONOS[i] if combate and i<6 else ORO
		draw_rect(r,tono if activo else Color("374e61") if foco==i else BOTON)
		if foco==i: draw_rect(r,CREMA,false,2.)
		_texto(B,rotulo,r.position.x+5,r.position.y+39 if i>=6 else 807,27,TINTA if activo else CREMA,r.size.x-10,true)
	var ayuda:="1–6   Cambiar clase     R   Reiniciar     ESPACIO   Pausa     L   Cámara lenta     ESC   Pelotón" if combate else "Clic en un soldado o 1–6 para verlo en combate     ·     ESPACIO   Pausa     L   Cámara lenta     R   Repetir"
	_texto(M,ayuda,26,875,22,SUAVE,1548,true)

func _sombra(pie:Vector2,ancho:float):
	draw_set_transform(pie,0.,Vector2(1.,.112))
	draw_circle(Vector2.ZERO,ancho,Color("030913b5"))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _figura(h:int):
	var r:=_tarjeta(h)
	var ini:=r.position
	var color:Color=C.TONOS[h]
	var sobre:=foco==10+h
	var x:=ini.x
	var y:=ini.y
	draw_rect(r,Color("162636"))
	var ext:=Rect2(ini+Vector2(0,3),Vector2(504,300))
	draw_texture_rect_region(Fondo,ext,Rect2([0,502,968,280,0,835][h],342*(h%3),540,331),Color("80959b"))
	for j in 42:
		draw_rect(Rect2(x+12*j,y,12,303),Color("0b1928",.97-.82*smoothstep(9.,31.,float(j))))
	draw_rect(r,Color(color,.09 if sobre else .022))
	draw_rect(Rect2(x,y,504,4),color)
	_texto(M,"0%d   /   %s"%[h+1,C.ROLES[h].to_upper()],x+19,y+44,19,color,268)
	_texto(T,C.NOMBRES[h],x+17,y+109,52,CREMA,232 if h==4 else 247)
	_texto(B,C.ARMAS[h],x+20,y+148,27,Color("d4dee2"),247)
	draw_rect(Rect2(x+20,y+222,173,51),color if sobre else Color("0d1926dc"))
	draw_rect(Rect2(x+20,y+222,173,51),color,false,2.)
	_texto(B,"Probar   ›",x+20,y+256,25,TINTA if sobre else CREMA,173,true)
	var local:=tiempo
	var accion:=escena
	if escena==0:
		local=fmod(tiempo+.13*h,10.45)
		accion=1
		while accion<5 and local>=LARGO[accion]:
			local-=LARGO[accion]
			accion+=1
	var edad:=10.
	var dur:float=C.RECARGA[h]/60.
	var carga:=accion==3
	if accion==2:
		var intervalo:float=C.PASOS[h]/60.
		if h==3: intervalo=.72
		edad=fmod(local,intervalo)
		if h==3: edad-=minf(2.,floorf(edad/(7./60.)))*7./60.
	if carga: edad=local
	var herida:=local if accion==4 else 5.
	var muerte:=local if accion==5 else -1.
	var suelo:=smoothstep(.27,.85,muerte)
	var pie:=ini+Vector2([328.,326.,325.,325.,307.,316.][h]+30.*suelo,284-16*suelo)
	var escala:float=[.52,.514,.536,.515,.452,.51][h]
	_sombra(pie+Vector2(0,13*suelo),92.+39*suelo)
	actor.colocar(self,pie,escala,Color.WHITE)
	actor.encare=1.-smoothstep(.0,.56,local) if accion==1 else 0.
	actor.preparar(h,tiempo+.46*h,edad,carga,dur,0.,herida,muerte)
	actor.pintar(h)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_efectos(h,edad,escala,r.end.x,accion==2 or carga)
	if sobre: draw_rect(r,color,false,3.)

func _efectos(h:int,edad:float,k:float,tope:float,fuego:bool):
	if not fuego: return
	var boca:Vector2=actor.base*actor.p.muzzle
	var dir:Vector2=actor.p.barrel
	var tono:Color=C.TONOS[h]
	var f:=1.-smoothstep(.02,.145 if h in [2,4,5] else .095,edad)
	if f>0.:
		var tam:float=minf(k*[81,95,124,80,128,112][h],tope-boca.x-3.)
		if tam>1:
			draw_set_transform(boca,dir.angle(),Vector2.ONE*tam*f)
			for j in 4: draw_circle(Vector2.ZERO,.25+j*.135,Color(tono,.13))
			draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(.35,-.35),Vector2(.3,-.08),Vector2(1,0),Vector2(.45,.11),Vector2(.56,.32)]),tono)
			draw_line(Vector2.ZERO,Vector2(.58,0),CREMA,.105)
			draw_set_transform_matrix(Transform2D.IDENTITY)
	if edad<.66:
		for j in 4:
			var punto:=boca+Vector2(minf(tope-boca.x-11,k*(j*9+22*edad)),-edad*k*(52+18*j))
			draw_circle(punto,k*(6+edad*18),Color(.86,.91,.89,.16*(1.-edad/.66)))
	var demora:float=[.04,.07,.29,.02,.49,.5][h]
	var t:=edad-demora
	if t>=0 and t<.58 and h!=5:
		var v:Vector2=actor.base*actor.p.shell+k*Vector2(-186*t,-341*t+791*t*t)
		draw_set_transform(v,-18*t,Vector2.ONE*k)
		draw_rect(Rect2(-10,-5,20,10),ORO if h!=2 else Color("e24125"))
		draw_rect(Rect2(5,-6,5,12),CREMA)
		draw_set_transform_matrix(Transform2D.IDENTITY)

func _pose():
	var h:=combate.clase
	var t:=combate.paso/60.
	var angulo:float=-.26 if h==5 else .026 if h==4 else .06 if h==1 else .018
	actor.encare=1.-smoothstep(0.,.475,t)
	actor.colocar(self,Vector2(213,691),.815,Color.WHITE)
	actor.preparar(h,t,(combate.paso-combate.ultimo)/60.,combate.recargando,C.RECARGA[h]/60.,angulo)

func _registrar_boca():
	_pose()
	bocas[combate.paso]=actor.base*actor.p.muzzle
	for n in bocas.keys():
		if combate.paso-n>100: bocas.erase(n)

func _frente():
	var h:=combate.clase
	var t:=combate.paso/60.
	var color:Color=C.TONOS[h]
	draw_texture_rect_region(Fondo,Rect2(0,104,1600,512),Rect2(0,0,1536,335),Color("b8bcc9"))
	draw_rect(Rect2(0,616,1600,121),Color("493831"))
	for i in 860:
		var x:=posmod(i*941,1600)
		var y:=612+posmod(i*i*7+17*i,117)
		draw_rect(Rect2(x,y,6+i%23,4+i%5),Color("231e2579") if i%3 else Color("be84583f"))
	draw_rect(Rect2(0,104,1600,633),Color("07122042"))
	draw_rect(Rect2(0,104,1600,104),Color("0a1623ee"))
	draw_rect(Rect2(0,104,1600,4),color)
	_texto(T,C.NOMBRES[h],34,174,60,CREMA,322)
	_texto(B,C.ARMAS[h],390,145,27,color,732)
	_texto(B,C.GUIA[h],390,184,26,CREMA,739)
	_texto(M,"DAÑO   %d"%combate.dano,1164,166,23,SUAVE,192)
	_texto(M,"BAJAS  %d"%combate.bajas,1378,166,23,SUAVE,184)
	for j in 17:
		draw_rect(Rect2(0,620+j*7,1600,7),Color("0b1521",smoothstep(0.,18.,j)*.95))
	var elegido:=combate.objetivo()
	var filas:=combate.enemigos.duplicate()
	filas.sort_custom(func(a,b):return a.y<b.y)
	for e in filas:
		var s:float=.62 if e.tipo==2 else .49 if e.tipo==1 else .53
		var fin:float=(combate.paso-e.caido)/60. if e.vida==0 else -1.
		var golpe:float=(combate.paso-e.herido)/60.
		var pie:=Vector2(e.x,e.y)
		_sombra(pie,83)
		var luz:=Color("bac6ef") if e.tipo==2 else Color.WHITE
		if golpe<.12: luz=Color(1.7,1.35,1.21)
		luz.a=1.-smoothstep(.88,1.26,fin)
		infectado.colocar(self,pie,s,luz)
		infectado.p.caminante(t,e.id,e.dist/78.,e.x<=696.+e.fila*33.,3.,0.,golpe,fin,e.tipo==1)
		infectado.zombie(e.tipo==1)
		if e.tipo==2: infectado.coraza()
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if e.vida==0: continue
		if int(e.get("fuego_pasos",0))>0:
			draw_circle(pie+Vector2(0,-s*220.),s*52.,Color("ff6a2244"))
			draw_circle(pie+Vector2(0,-s*245.),s*28.,Color("ffd15c55"))
		var y:float=pie.y-s*514-20.
		var x:float=pie.x-(95 if e.tipo==1 else 48)
		var tono:Color=[Color("f1bc72"),Color("fa7053"),Color("89ceff")][e.tipo]
		draw_rect(Rect2(x-3,y-3,102,14),TINTA)
		draw_rect(Rect2(x,y,96.*e.vida/C.VIDA[e.tipo],8),tono)
		if golpe<.46:
			_texto(T,"−%d"%e.recibido,x+84,y-15-62*golpe,44,Color(CREMA,1.-golpe/.46),100,true)
		if e==elegido:
			draw_rect(Rect2(x-36,y-47,168,39),TINTA)
			_texto(B,C.TIPO[e.tipo],x-34,y-19,24,tono,164,true)
	_pose()
	_sombra(Vector2(213,697),157)
	actor.pintar(h)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for n in combate.disparos_recientes:
		_efectos(h,(combate.paso-n)/60.,.82,1600,true)
	for v in combate.vuelos:
		var a:Vector2=bocas[v.inicio]
		var f:float=(combate.paso-v.inicio)/float(v.fin-v.inicio)
		var pos:Vector2=a.lerp(v.punto,f)
		var dir:Vector2=a.direction_to(v.punto)
		var origen:Vector2=actor.base*actor.p.muzzle
		var vcol:Color=v.get("tono",color)
		if h==4: a=origen
		match h:
			0: draw_line(pos-dir*28,pos,vcol if v.get("rama","")!="" else ORO,6.)
			1:
				for d in [-1,1]: draw_line(pos-dir*81+Vector2(0,d*9),pos,vcol,4.)
			2: draw_line(pos-dir*34,pos,vcol,4.)
			3:
				for j in 3: draw_line(pos-dir*(j*30+19),pos-dir*(j*30),vcol,5.)
			4:
				draw_line(a,pos,Color(vcol,.4),13.)
				draw_line(a,pos,CREMA,4.)
			5:
				pos.y-=sin(f*PI)*102.
				for j in 9:
					var z:=maxf(0.,f-j*.014)
					draw_circle(a.lerp(v.punto,z)-Vector2(0,sin(z*PI)*102.),9.-j*.6,Color(vcol,.65-.07*j))
				draw_circle(pos,11,TINTA)
				draw_circle(pos,7,vcol)
		draw_circle(pos,4.,CREMA)
	for v in combate.impactos:
		var f:float=(combate.paso-v.fin)/34.
		var pos:Vector2=v.punto
		if h==4:
			draw_line(bocas[v.inicio],pos,Color(color,.62*(1.-f)),3.)
			draw_arc(pos,37+12*f,0,TAU,32,Color(color,1.-f),4.)
			for j in 4:
				var u:=Vector2.RIGHT.rotated(j*PI*.5)
				draw_line(pos+u*18,pos+u*59,Color(color,1.-f),4.)
		elif h==5:
			for j in 3:
				var q:=clampf(1.45*f-j*.17,0.,1.)
				draw_arc(pos,C.RADIO*q,PI,TAU,40,Color(color,1.-q),7.)
			draw_circle(pos-Vector2(0,26),115.*sqrt(f),Color(1.,.51,.08,.54*(1.-f)))
		for j in (20 if h==5 else 6):
			var dir:=Vector2.RIGHT.rotated(j*2.39)
			var punto:=pos+dir*sqrt(f)*(65+16*(j%3))*(2. if h==5 else .65)+Vector2(0,53*f*f)
			draw_line(punto,punto+dir*13,Color(ORO if j%2 else CREMA,1.-f),4.)
	var texto:="Recargando…" if combate.recargando else "%d / %d   ·   %s"%[combate.balas,C.CARGADOR[h],C.ROLES[h]]
	draw_rect(Rect2(30,689,403,41),Color("0c1723da"))
	_texto(B,texto,39,718,24,color,382,true)
	var cid:String=Eq.CLASES[h]
	var npz:int=armamento.compradas(cid).size()
	var rama_txt:String=Eq.ESPECIALIDADES[armamento.rama_activa[cid]].nombre if armamento.rama_activa[cid]!="" else "Sin rama"
	var asp_txt:String=(" · "+armamento.nombre_aspecto_definitivo(cid)) if armamento.aspecto_definitivo(cid) else ""
	draw_rect(Rect2(452,689,296,41),Color("1b2f42e8"))
	draw_rect(Rect2(452,689,296,41),ORO if panel_equipo else color,false,2.)
	_texto(B,"E · Equipo (%d/7 · %s)%s"%[npz,rama_txt,asp_txt],460,718,20,CREMA,280,true)
	if panel_equipo:
		_dibujar_panel_equipo(cid,color)

func _dibujar_panel_equipo(cid:String,color:Color):
	draw_rect(Rect2(0,0,1600,900),Color("050c14c8"))
	var caja:=Rect2(130,118,1340,612)
	draw_rect(caja,Color("0f1d2c"))
	draw_rect(caja,color,false,3.)
	var asp:String=armamento.nombre_aspecto_definitivo(cid)
	var combo_info:Dictionary=Eq.COMBOS[cid]
	var c_on:bool=armamento.combo_activo(cid)
	_texto(T,"%s · Equipo y Especialidades (PAUSADO)"%Eq.NOMBRES[cid],160,168,40,CREMA,900)
	_texto(B,"◆ Combo %s: %s"%[combo_info.nombre,"ACTIVO" if c_on else "requiere "+", ".join(combo_info.piezas)],160,204,21,ORO if c_on else SUAVE,980)
	draw_rect(Rect2(1310,136,136,44),BOTON)
	draw_rect(Rect2(1310,136,136,44),CREMA,false,2.)
	_texto(B,"Cerrar (E)",1316,166,21,CREMA,124,true)
	var kit:Dictionary=Eq.KITS[cid]
	for idx in Eq.PIEZAS.size():
		var pz:String=Eq.PIEZAS[idx]
		var info:Dictionary=kit[pz]
		var r:=Rect2(160+(idx%4)*322,228+floori(idx/4.)*92,306,78)
		var tiene:bool=pz in armamento.compradas(cid)
		var disp:bool=armamento.puede_comprar_pieza(cid,pz,999999,12)
		var en_combo:bool=pz in combo_info.piezas
		draw_rect(r,Color("244a38") if tiene else Color("203549") if disp else Color("14202c"))
		draw_rect(r,ORO if en_combo else (color if tiene or disp else Color("33485a")),false,2.)
		var marca:String="◆ " if en_combo else ""
		_texto(B,"%s%s (+%d%%)"%[marca,info.nombre,int(info.dano_pct)],r.position.x+10,r.position.y+30,20,CREMA if tiene or disp else SUAVE,286)
		var est:String="Comprada" if tiene else ("Clic · %d m"%Eq.coste_pieza(cid,pz) if disp else "Req: "+", ".join(info.req))
		_texto(M,est,r.position.x+10,r.position.y+60,17,ORO if tiene else SUAVE,286)
	# Fila de núcleo, arma por habilidad y aspecto definitivo
	var habs:=["r0_base","arma_hab","r0_maest","r1_base","r1_maest"]
	var nombres_hab:=[Eq.RAMAS_ATRIBUTOS[cid][0],"Arma: "+Eq.ARMA_HABILIDAD[cid].nombre,"Maestría I",Eq.RAMAS_ATRIBUTOS[cid][1],"Maestría II -> "+asp]
	for j in habs.size():
		var hn:String=habs[j]
		var rh:=Rect2(160+j*256,422,244,62)
		var th:bool=hn in armamento.habilidades[cid]
		var dh:bool=armamento.puede_comprar_habilidad(cid,hn,10)
		draw_rect(rh,Color("2e4461") if th else Color("1d3042") if dh else Color("131e28"))
		draw_rect(rh,ORO if th else (color if dh else Color("304355")),false,2.)
		_texto(B,nombres_hab[j],rh.position.x+8,rh.position.y+28,18,CREMA if th or dh else SUAVE,228)
		_texto(M,"Activa" if th else ("Desbloquear" if dh else "Bloqueada"),rh.position.x+8,rh.position.y+50,15,ORO if th else SUAVE,228)
	# Especializaciones (al completar las 7 piezas)
	if not armamento.completo(cid):
		_texto(B,"Completa las 7 piezas de Equipo para abrir Ráfaga, Perforante y Napalm (cambio gratuito).",160,552,22,SUAVE,1280)
	else:
		for ri in Eq.RAMAS_ESPEC.size():
			var rm:String=Eq.RAMAS_ESPEC[ri]
			var info_r:Dictionary=Eq.ESPECIALIDADES[rm]
			var rr:=Rect2(160+ri*428,512,412,54)
			var act:bool=armamento.rama_activa[cid]==rm
			var inv:int=armamento.espec[cid][rm].size()
			draw_rect(rr,info_r.color if act else Color("1c2e3f"))
			draw_rect(rr,info_r.color,false,2.)
			_texto(B,"%s (%d/4)%s"%[info_r.nombre,inv," · ACTIVA" if act else " · Cambiar gratis"],rr.position.x+10,rr.position.y+35,21,TINTA if act else CREMA,392,true)
		var activa:String=armamento.rama_activa[cid]
		if not activa.is_empty():
			var tabla:Dictionary=Eq.ESPECIALIDADES[activa].nodos
			for ni in Eq.ORDEN_ESPEC.size():
				var nd:String=Eq.ORDEN_ESPEC[ni]
				var fn:Dictionary=tabla[nd]
				var rn:=Rect2(160+ni*322,582,306,82)
				var tn:bool=nd in armamento.espec[cid][activa]
				var dn:bool=armamento.puede_comprar_especialidad(cid,nd,999999)
				draw_rect(rn,Color("3c331c") if tn else Color("1e3041") if dn else Color("131e28"))
				draw_rect(rn,Eq.ESPECIALIDADES[activa].color if tn or dn else Color("33485a"),false,2.)
				_texto(B,fn.nombre,rn.position.x+10,rn.position.y+32,20,CREMA if tn or dn else SUAVE,286)
				_texto(M,"Invertida" if tn else ("%d m"%Eq.coste_especialidad(cid,activa,nd) if dn else "Req: "+", ".join(fn.req)),rn.position.x+10,rn.position.y+62,16,ORO if tn else SUAVE,286)
	var perf:Dictionary=armamento.perfil_disparo(cid,{})
	_texto(M,"Perfil actual · Daño %d · Cadencia %d pasos · Proyectiles %d · Perforación %d · Fuego %d (%d pasos) · Blindaje -%d%%"%[perf.dano,perf.intervalo,perf.proyectiles,perf.perforacion,perf.fuego_dano,perf.fuego_pasos,perf.ignora_blindaje_pct],160,706,18,CREMA,1280)

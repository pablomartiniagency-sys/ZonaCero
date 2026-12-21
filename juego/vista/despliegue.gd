extends Node2D
const Sim=preload("res://simulacion/formacion.gd")
const C=preload("res://datos/clases.gd")
const F=preload("res://vista/fotogramas.gd")
const HOJA=preload("res://arte/brigada/filas.png")
const TONOS=[Color("ffbeba"),Color("cbe4bf"),Color("ffddb5"),Color("bbd9ed"),Color("ffbba3"),Color("dac8f0")]
const RODILLA=preload("res://arte/brigada/detalle2.png")
const FLASH=[18.,20.,24.,16.,31.,25.]
const I=preload("res://vista/identidad.gd")
const Sacos=preload("res://vista/parapeto.gd")
const GUARDIA=preload("res://arte/brigada/detalle3.png")
var cuellos:=[]
var manos:=[]
const Fondo=preload("res://arte/aldeas.png")
const Letras=preload("res://fuentes/jersey-10-400.ttf")
var revista:=-1
var reloj:=0.
var maniobras:=false
var partida:Sim
var bocas:=[]
const DETALLE=[preload("res://arte/brigada/detalle0.png"),preload("res://arte/brigada/detalle1.png")]
var ampliado:=false
var visibles:=0
var ventana:=Rect2(0,0,1600,900)

func _apoyo(s:Dictionary)->bool:
	return (s.h==0 or s.h==2) and s.pie.x>420 or s.h==4 and s.n%2==0

func _anclas(s:Dictionary)->Array:
	return bocas[s.h+6 if _apoyo(s) else s.h]

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var luz:=ShaderMaterial.new()
	luz.shader=preload("res://vista/perfil.gdshader")
	material=luz
	# El mismo anclaje que el arma en cada uno de los ocho fotogramas de retroceso.
	var actor:=preload("res://vista/especialistas.gd").new()
	for id in 12:
		var h:=id%6
		bocas.append([])
		cuellos.append([])
		manos.append([])
		for j in 64:
			F.preparar(actor,h,j,id>=6)
			var ancla:Transform2D=actor.p.bones.pelo
			ancla.origin-=Vector2(0,734)
			cuellos[id].append(ancla)
			manos[id].append(actor.p.bones.dedos.origin-Vector2(0,734))
		for j in 8:
			actor.colocar(self,Vector2.ZERO,1.,Color.WHITE)
			actor.preparar(h,0.,j*.05,false,C.RECARGA[h]/60.,-.25 if h==5 else 0.)
			if id>=6: actor.p.apoyar()
			bocas[id].append([actor.base*actor.p.muzzle,actor.p.barrel,actor.base*actor.p.shell])

func _escala(s:Dictionary)->float:
	return s.k if s.z else s.k*(1.15 if _apoyo(s) else 1.045)*I.TALLA[I.ordinal(s.h,s.n,Sim.FILAS)]

# Los mismos compañeros de la batalla, en orden de fila. El reloj de la
# revista no escribe en la simulación, ni siquiera cuando alguien ha caído.
func _revista():
	var h:=revista
	var columnas:int=I.NOMBRES[h].size()>>1
	var ancho:=1540./columnas
	var fondo:Color=C.TONOS[h]
	for fila in 2:
		var y:=82.+fila*366.
		draw_texture_rect_region(Fondo,Rect2(0,y,1600,305),Rect2(0,342*(h%3),1536,334),Color("8c96a3"))
		draw_rect(Rect2(0,y,1600,307),Color("09172899"))
		for i in 25:
			draw_rect(Rect2(0,y+145+i*7,1600,7),Color("0f1926",i/32.))
		draw_rect(Rect2(0,y+306,1600,60),Color("122332"))
		draw_rect(Rect2(0,y+306,1600,3),Color("b48250"))
		draw_rect(Rect2(0,y+362,1600,4),Color("0b121e"))
		for col in columnas:
			var id:int=fila*columnas+col
			var x:=30.+ancho*(col+.5)
			var pie:=Vector2(x-30,y+295)
			var k:float=(.46 if columnas==5 else .50)*I.TALLA[id]
			var t:=floori(reloj)+id*41
			var bajo:=maniobras and h in [0,2,4]
			var pausa:=I.gesto(t,id)
			var j:=floori(t/12.)%4
			if maniobras:
				var paso:=t%154
				j=F.soldado(h,t,paso,false,86,-1)%F.PASOS
				if paso>=24 and paso<110: j=12+floori((paso-24)*20./86.)
				pausa=Vector2.ZERO
			elif pausa.x>0. and pausa.y>.07:
				j=48+(8 if pausa.x==2 else 0)+clampi(roundi(pausa.y*8.)-1,0,7)
			draw_set_transform(pie,0.,Vector2(1.,.115))
			draw_circle(Vector2.ZERO,96.,Color("01081295"))
			draw_set_transform_matrix(Transform2D.IDENTITY)
			_figura(h,id,j,bajo,pie,k,Color.WHITE,pausa)
			if bajo: _cubierta(pie,k,h,1.)
			draw_rect(Rect2(x-62,y+306,124,3),fondo)
			draw_string(Letras,Vector2(x-ancho*.5,y+347),I.NOMBRES[h][id],HORIZONTAL_ALIGNMENT_CENTER,ancho,40,Color("fff3dc"))

func _draw():
	if not partida: return
	if revista>=0:
		_revista()
		return
	var t:=partida.paso
	visibles=0
	var orden:=[]
	for s in partida.figuras:
		if s.fin>=0 and t-s.fin>96: continue
		var p:Vector2=s.pie
		if not ventana.has_point(p): continue
		orden.append(s)
		var ancho:float=s.k*178
		if s.fin<0:
			visibles+=1
			if s.z:
				draw_line(p-Vector2(5,2),p+Vector2(ancho*.88,1),Color("0d0a1688"),5)
			else:
				draw_set_transform(p-Vector2(2 if _apoyo(s) else 0,1),0.,Vector2(1.,.17))
				for radio in [1.13,.91,.72]:
					draw_circle(Vector2.ZERO,ancho*radio,Color("080b18a0") if radio==.72 else Color("060b1645"))
				draw_set_transform_matrix(Transform2D.IDENTITY)
	for n in Sim.LINEAS: _barrera(n,t)
	for j in 87:
		var p:=Vector2(fposmod(j*731+t*.23,1600.),790.-fposmod(j*197+t*.37,622.))
		draw_rect(Rect2(p,Vector2(3,2)),Color("ffc887",.23+.2*sin(t*.043+j)))
	for s in orden:
		var h:int=s.h
		var fin:int=-1 if s.fin<0 else t-s.fin
		var f:int
		var tono:=Color.WHITE
		var p:Vector2=s.pie
		var k:float=_escala(s)
		if s.z:
			var a:int=t-s.ataque
			f=F.infectado(h,s.avance,a if a<48 else -1,fin)
			tono=Color("bdd9ff") if h==2 else Color("ffbf9d") if h==1 else TONOS[s.tono]
			if t-s.golpe<9: p.x+=sin(PI*(t-s.golpe)/9.)*5.
		else:
			var edad:int=t-s.tiro
			f=F.soldado(h,t+s.fase,edad,s.carga and edad>=6,C.RECARGA[h],fin)
		if t-s.golpe<5: tono=Color(1.58,1.25,1.12)
		if fin>=0: tono.a=1.-smoothstep(50.,96.,fin)
		var ratio:=k/F.ESCALA
		var destino:=Rect2(p-F.pie(f)*ratio,F.CELDA*ratio)
		if s.z:
			draw_texture_rect_region(HOJA,destino,F.region(f),tono)
			continue
		var id:=I.ordinal(h,s.n,Sim.FILAS)
		var gesto:=Vector2.ZERO
		if fin<0 and (s.tiro<0 or t-s.tiro>112 or partida.final>=0):
			gesto=I.gesto(t,id+h)
			if s.tiro<0: gesto.y*=1.-smoothstep(s.turno-18,s.turno,t)
		var j:=f%F.PASOS
		if gesto.x>0. and gesto.y>.07:
			j=48+(8 if gesto.x==2 else 0)+clampi(roundi(gesto.y*8.)-1,0,7)
		_figura(h,id,j,_apoyo(s),p,k,tono,gesto)
		if fin<0 and t-s.tiro<28: _arma(s,t-s.tiro)
	for fila in partida.filas:
		if fila.muro<=0 or fila.unidad.is_empty(): continue
		var punta:Dictionary=fila.unidad.back()
		if punta.pie.x>420:
			_cubierta(punta.pie,_escala(punta),punta.h,fila.muro*.01)
	for b in partida.vuelos: _vuelo(b,t)
	for i in partida.impactos: _impacto(i,t)

func _figura(h:int,id:int,j:int,bajo:bool,p:Vector2,k:float,tono:Color,gesto:Vector2):
	var f:=h*F.PASOS+(j if j<48 else 0)
	var ratio:=k/F.ESCALA
	var destino:=Rect2(p-F.pie(f)*ratio,F.CELDA*ratio)
	var ropa:Color=tono*I.uniforme(h,id)
	if j>=48:
		draw_texture_rect_region(GUARDIA,destino,F.detalle(F.reposo(h,bajo,j)),ropa)
	elif bajo:
		var indice:=floori(h/2.)*F.PASOS+j
		draw_texture_rect_region(RODILLA,destino,F.detalle(indice),ropa)
	elif ampliado:
		draw_texture_rect_region(DETALLE[0 if h<3 else 1],destino,F.detalle(f),ropa)
	else:
		draw_texture_rect_region(HOJA,destino,F.region(f),ropa*Color(1.13,1.14,1.12))
	var tr:Transform2D=cuellos[h+6 if bajo else h][j]
	if gesto.x==0.: tr=tr.rotated_local(-.16*gesto.y)
	I.dibujar(self,Transform2D(0.,Vector2.ONE*k,0.,p)*tr,h,id,tono)
	if j>=52 and j<=55:
		var mano:Vector2=p+manos[h+6 if bajo else h][j]*k
		draw_set_transform(mano,.48,Vector2.ONE*k)
		draw_rect(Rect2(-15,-27,34,52),Color("0e121b"))
		draw_rect(Rect2(-12,-24,27,42),Color("51423b"))
		for i in 3:
			draw_rect(Rect2(-15,-28+10*i,24,7),Color("978270"))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _cubierta(p:Vector2,k:float,h:int,vida:float):
	var soporte:Vector2=bocas[h+6][0][0]
	Sacos.pintar(self,p.x+k*(192 if h==0 else 211),p.y,(-soporte.y-(54. if h==0 else 48.))*k,103*k,vida)

func _barrera(n:int,t:int):
	var fila:Dictionary=partida.filas[n]
	var y:float=fila.y-29
	var estado:int=fila.muro
	var x:=Sim.MURO+sin((t-fila.golpe)*2.)*maxf(0.,3.-(t-fila.golpe)*.32)
	draw_rect(Rect2(x-22,y,50,59),Color("170f188c"))
	for j in 5:
		var roto:=estado<=(j*31+n*17)%65
		var p:=Vector2(x-20,y+11*j)
		if roto: p+=Vector2(10*sin(n+j*33),4)
		var w:=23. if roto else 40.
		draw_rect(Rect2(p,Vector2(w,10)),Color("281d20"))
		draw_rect(Rect2(p+Vector2(1,1),Vector2(w-2,7)),Color("775135") if roto else Color("98633d"))
		draw_rect(Rect2(p+Vector2(1,1),Vector2(w-2,2)),Color("ba8255") if roto else Color("efb060"))
		draw_rect(Rect2(p+Vector2(8,5),Vector2(7,2)),Color("613c29"))
	if estado>0:
		for dx in [-17,9]:
			draw_rect(Rect2(x+dx,y,7,56),Color("232731"))
			draw_rect(Rect2(x+dx,y,3,56),Color("616066"))
			for j in 3: draw_rect(Rect2(x+dx+2,y+5+20*j,3,3),Color("bcb3a1"))
		draw_rect(Rect2(x-10,y+3,19,6),Color("121c26"))
		draw_rect(Rect2(x-9,y+4,17,3),Color("70edd7") if estado>60 else Color("ffc348") if estado>25 else Color("fa5848"))
		# Dos hileras de sacos escalonados sostienen los tablones por el lado del pelotón.
	if estado>0:
		for j in 3:
			var sx:=x-24-3*(j%2)
			var sy:=y+j*17+2
			draw_rect(Rect2(sx-2,sy+2,14,16),Color("2a2224"))
			draw_rect(Rect2(sx,sy,10,16),Color("5f5337"))
			draw_rect(Rect2(sx-1,sy+2,11,11),Color("998051"))
			draw_rect(Rect2(sx,sy+2,3,8),Color("dfb675"))
		var y0:=y+19
		draw_rect(Rect2(x-8,y0,17,18),Color("1c212b"))
		draw_rect(Rect2(x-6,y0+2,13,14),Color("434243"))
		for j in 3:
			draw_rect(Rect2(x-5+j*3,y0+3+j*2,3,3),Color("ffcc78"))
			draw_rect(Rect2(x-5+j*3,y0+11-j*2,3,3),Color("ffcc78"))
	if t-fila.golpe<16:
		for j in 6:
			var a:float=(t-fila.golpe)/16.
			draw_rect(Rect2(x+13-a*(j+3)*5,y+24+24*sin(j)*a,4,3),Color("ffb959",1.-a))

func _arma(s:Dictionary,edad:int):
	var h:int=s.h
	var anclas:Array=_anclas(s)[mini(7,floori(edad/3.))]
	var tono:Color=C.TONOS[h]
	var p:Vector2=s.pie+anclas[0]*_escala(s)
	if edad<5:
		var k:float=(1.-edad/5.)*FLASH[h]
		var dir:Vector2=anclas[1]
		var v:=dir.orthogonal()
		for j in 7: draw_circle(p,k*(.23+j*.155),Color(tono,.047))
		draw_colored_polygon(PackedVector2Array([p,p+(dir*.48+v*.32)*k,p+dir*k*.33,p+dir*k,p+(dir*.31-v*.09)*k,p+(dir*.49-v*.37)*k]),tono)
		draw_line(p,p+dir*k*.68,Color.WHITE,2.4)
	if ampliado and h!=5:
		var a:=edad/60.
		var origen:Vector2=s.pie+_anclas(s)[0][2]*_escala(s)
		var q:Vector2=origen+Vector2(-28*a,minf(s.pie.y-origen.y,-37*a+190*a*a))
		draw_line(q,q+Vector2.from_angle(edad*.9)*2.3,Color("ffcb73"),1.)
		for j in 3:
			draw_circle(p+Vector2(a*(5+j*7),-a*(26+6*j)),1.+a*(5+j),Color(.89,.88,.84,.12-.25*a))

func _vuelo(b:Dictionary,t:int):
	var h:int=b.s.h
	var c:Color=C.TONOS[h]
	var inicio:Vector2=b.origen+_anclas(b.s)[0][0]*_escala(b.s)
	var u:float=float(t-b.inicio)/(b.fin-b.inicio)
	var p:=inicio.lerp(b.destino,u)
	if h==5:
		var altura:=minf(78.,(b.destino.x-inicio.x)*.094)
		p.y-=4.*u*(1.-u)*altura
		for j in 5:
			var v:=maxf(0,u-.014*(j+1))
			var q:=inicio.lerp(b.destino,v)-Vector2(0,4.*v*(1.-v)*altura)
			draw_circle(q,1.+j*.49,Color("ffc67a",.4-.07*j))
		draw_circle(p,4.,Color("3b2022"))
		draw_circle(p,2.5,Color("ff853a"))
		return
	var dir:=inicio.direction_to(b.destino)
	var cola:float=minf(inicio.distance_to(p),105. if h==4 else 18. if h==2 else 48.)
	if cola<1: return
	var alfa:=.55 if p.x<Sim.MURO else 1.
	draw_line(p-dir*cola,p,Color(c,alfa*.6),2.7 if h==4 else 1.55)
	draw_line(p-dir*minf(11.,cola),p,Color("fff5cb",alfa),1.7)
	if h in [1,4]: draw_line(p-dir*cola,p,Color(c,.13),6.)

func _impacto(i:Dictionary,t:int):
	var a:float=(t-i.paso)/34.
	var p:Vector2=i.pie
	if i.h==5:
		draw_circle(p,36.*sqrt(a),Color("ff6e25",.44*(1.-a)))
		for j in 9:
			var q:=p+Vector2(cos(j*2.4)*34,sin(j*2.4)*14-35)*a
			var r:float=(7+j)*sin(sqrt(a)*PI)
			draw_circle(q,r,Color("362535",.62*(1.-a)))
			draw_circle(q,r*.89,Color("ff6521",maxf(0,1.-a*1.6)))
			draw_circle(q,r*.55,Color("fff3a1",maxf(0,1.-a*2.)))
	if a<.55:
		for j in (10 if i.h==5 else 4):
			var q:=p+Vector2(22+j*6,39*sin(j*4.+i.paso)-23)*a+Vector2(0,85*a*a)
			draw_rect(Rect2(q,Vector2(3,3)),Color("ffcb59" if i.h==5 else "ad2524",1.-a))
		if a<.16: draw_line(p-Vector2(3,4),p+Vector2(4,4),Color("ffde89"),2.)

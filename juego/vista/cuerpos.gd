extends RefCounted
## Una sola capa por plano de profundidad. Se reutilizan perfiles y articulaciones.
var atlas=preload("res://vista/partes.gd").new()
var p=preload("res://vista/poses.gd").new()
var equipo := preload("res://vista/centinela.gd").new()
var capa: CanvasItem
var base: Transform2D
var color: Color
const Identidad=preload("res://vista/identidad.gd")
# -1 mantiene el modelo de referencia. -2 reserva la capa para el rostro móvil.
var identidad:=-1
var fogonazo:=0.
const INK=Color("090a10")
const DARK=Color(.74,.76,.87)

func colocar(lienzo: CanvasItem, pie: Vector2, escala: float, tinta: Color):
	capa=lienzo
	base=Transform2D(0.,Vector2.ONE*escala,0.,pie)
	base.origin-=base.basis_xform(Vector2(0,734))
	color=tinta

func colocar_espejado(lienzo: CanvasItem, pie: Vector2, escala: float, tinta: Color, voltear_x: bool = false):
	capa=lienzo
	base=Transform2D(0.,Vector2(-escala if voltear_x else escala,escala),0.,pie)
	base.origin-=base.basis_xform(Vector2(0,734))
	color=tinta

func reset():
	capa.draw_set_transform_matrix(base)
func part(key:String,src:String="",z:bool=false,tint:Color=Color.WHITE):
	capa.draw_set_transform_matrix(base*p.bones[key])
	show_piece(key if src=="" else src,z,tint)
func show_piece(src:String,z:bool=false,tint:Color=Color.WHITE):
	capa.draw_polygon(atlas.points[src],PackedColorArray([tint*color]),atlas.uvs[src],atlas.INFECTADO if z else atlas.PERSONA)
func patch(a:Vector2,b:Vector2,r:float,c:Color):
	reset()
	capa.draw_line(a,b,c*color,2*r)
	capa.draw_circle(a,r,c*color)
	capa.draw_circle(b,r,c*color)
func limb(id:String,r:float,cloth:Color,skin:Color):
	var j=p.joints[id]
	patch(j[0],j[1],r,INK)
	patch(j[1],j[2],r*.7,INK)
	patch(j[0],j[1],r-3,cloth)
	patch(j[1],j[2],r*.7-3,skin)

const Brigada=preload("res://vista/recortes.gd")
const LUZ=[Color("69ecff"),Color("7dffba"),Color("ffb340")]
const PIEL=[Color("ba6439"),Color("995429"),Color("804027")]
const ROPA=[Color("eac99e"),Color("717044"),Color("38333c")]

func mostrar(lienzo:CanvasItem,pie:Vector2,escala:float,talentos:Array,t:float,tiro:=3.,recarga:=false,edad:=10.) -> void:
	colocar(lienzo,pie,escala,Color.WHITE)
	var rifle:bool="fusil" in talentos
	p.soldado(t,tiro,0.,-1.,rifle,recarga,0.,0,talentos,.9,edad)
	soldier(rifle,talentos)
	lienzo.draw_set_transform_matrix(Transform2D.IDENTITY)

func pieza(id:String,tr:Transform2D,tinta:=Color.WHITE):
	var mesh:Array=Brigada.mallas[p.clase][id]
	capa.draw_set_transform_matrix(base*tr)
	capa.draw_polygon(mesh[0],PackedColorArray([color*tinta]),mesh[1],Brigada.ATLAS[p.clase])

func tramo(id:String,a:Vector2,b:Vector2,tinta:=Color.WHITE):
	var mesh:Array=Brigada.mallas[p.clase][id]
	var v:Array=Brigada.FIGURAS[p.clase][id]
	var largo=Vector2(v[4]-v[1],v[5]-v[2]).length()
	var dir=(b-a).angle()
	var k=clampf(a.distance_to(b)/largo,.8,1.35)
	var tf=Transform2D(dir,Vector2(k,1.),0.,a)*Transform2D(-mesh[2],Vector2.ZERO)
	pieza(id,tf,tinta)

func accesorio(id:int,pos:Vector2,w:float,ang:=0.):
	var r:Rect2=Brigada.ACCESORIOS[p.clase][id]
	var tam=r.size*w/r.size.x
	capa.draw_set_transform_matrix(base*Transform2D(ang,pos))
	capa.draw_texture_rect_region(Brigada.EXTRAS,Rect2(-tam*.5,tam),r,color)

func caja(x:float,y:float,w:float,h:float,tono:Color):
	capa.draw_rect(Rect2(x,y,w,h),tono*color)

func _pecho(talentos:Array):
	var h=p.clase
	var vestido=p.blindado or "blindaje" in talentos
	var tono:Color=([Color("344663"),Color("1c5853"),Color("d6811b")][h] if vestido else ROPA[h])
	var ancho:float=[51,43,69][h]
	var tr:Transform2D=p.bones.cuerpo
	capa.draw_set_transform_matrix(base*tr)
	var perfil=PackedVector2Array([Vector2(-ancho,-139),Vector2(-24,-163),Vector2(28,-163),Vector2(ancho,-137),Vector2(ancho+11,-84),Vector2(ancho,-51),Vector2(ancho,-9),Vector2(-ancho,-8),Vector2(-ancho-8,-101),Vector2(-ancho,-139)])
	capa.draw_colored_polygon(perfil,tono*color)
	capa.draw_polyline(perfil,INK*color,9.)
	caja(-ancho,-118,23,100,tono.darkened(.42))
	caja(-ancho+23,-65,22,46,tono.darkened(.23))
	caja(-ancho+4,-28,ancho*2-7,14,tono.darkened(.32))
	caja(13,-138,15,105,tono.lightened(.14))
	for lado in [-1,1]:
		var x=lado*(ancho-17.)
		if vestido or h==2:
			caja(x-10,-147,20,127,INK)
			caja(x-6,-144,12,120,Color("d86621") if h==2 else tono.darkened(.3))
			caja(x-8,-79,16,10,Color("c49e63"))
			caja(x-5,-76,10,4,INK)
	for i in 4:
		var y=-48-21*i
		caja(-ancho+9,y,15+i*4,5,tono.darkened(.54))
		caja(-ancho+22,y-4,9+i*5,4,tono.darkened(.34))
		caja(ancho-27,y,19,6,tono.darkened(.28))
	if not vestido:
		caja(-3,-111,6,87,tono.darkened(.33))
		for y in [-88,-65,-43]:
			caja(0,y,5,6,INK)
			caja(1,y,4,3,PAPEL_METAL)
	if vestido:
		for i in 3:
			caja(-22,-104+i*23,47,19,INK)
			caja(-19,-102+i*23,41,12,tono.lightened(.2))
			caja(-18,-102+i*23,38,3,tono.lightened(.46))
	if "letal" in talentos:
		for i in 8:
			caja(-43+i*11,-35-i*13,12,23,INK)
			caja(-42+i*11,-31-i*13,9,15,Color("f7bc47"))
			caja(-39+i*11,-31-i*13,3,8,PAPEL_METAL)

const PAPEL_METAL=Color("f8efc6")

func _arma():
	var tf:Transform2D=p.bones.arma
	var h=p.clase
	var pistola=p.arma_id=="pistola"
	capa.draw_set_transform_matrix(base*tf)
	caja(-9,-25,26,48,INK)
	caja(-4,-24,16,43,Color("614532"))
	caja(10,-22,35,13,Color("28222b"))
	if p.extra_canon>0:
		var punta:Vector2=tf.affine_inverse()*p.muzzle
		caja(punta.x-45,punta.y-13,45,26,INK)
		caja(punta.x-43,punta.y-10,39,20,Color("818894"))
		caja(punta.x-41,punta.y-9,37,5,PAPEL_METAL)
		for j in 3: caja(punta.x-15-j*10,punta.y-3,6,9,INK)
	var clip:Transform2D=p.bones.cargador
	if h!=2 and p.fase_carga>=.35 and p.fase_carga<.73:
		capa.draw_set_transform_matrix(base*p.bones.vacio)
		caja(-10,-10,20,40,INK)
		caja(-7,-8,14,32,Color("696b75"))
		caja(-6,-6,4,27,Color("a7a4a2"))
		if p.en_frente and not h: caja(-9,-7,18,4,Color("444e5c"))
	if (h!=2 and (p.fase_carga<.35 or p.fase_carga>.42)) or (h==2 and p.fase_carga>.42 and p.fase_carga<.72):
		capa.draw_set_transform_matrix(base*clip)
		var lado=9 if pistola or h==2 else 15
		caja(-lado,-11,lado*2,44,INK)
		caja(-lado+3,-8,lado*2-6,36,Color("b63622") if h==2 else Color("4a4b5c"))
		caja(-lado+4,-7,4,32,Color("a29a8d"))
		caja(-lado+2,-12,lado*2-4,5,Color("f2bc62"))
		caja(-lado,24,lado*2,4,Color("979198"))
	# La corredera recula respecto a la mano. En el fusil solo viaja el cerrojo.
	if p.en_frente and h==0 and pistola:
		tf=tf.translated_local(Vector2(-12*p.cierre,0))
	pieza(p.arma_id,tf,Color(1.14,1.15,1.22)+Color(.83,.44,.12,0)*fogonazo)
	# Resalte en el cierre y óptica. El anclaje es el del arma durante toda la recarga.
	var extremo:Vector2=p.bones.arma.affine_inverse()*p.muzzle
	capa.draw_set_transform_matrix(base*tf)
	if p.en_frente and h==0 and not pistola:
		caja(10,-36,38,10,INK)
		caja(30-17*p.cierre,-35,15,6,Color("d4b481"))
	if pistola:
		caja(extremo.x-43,extremo.y-8,34,4,Color("ffe0b0"))
		caja(extremo.x-10,extremo.y-17,7,7,Color("fb5037"))
	elif h==1:
		caja(18,extremo.y-32,54,22,INK)
		caja(21,extremo.y-29,45,11,Color("345364"))
		caja(28,extremo.y-28,28,4,Color("9dd5dc"))
		caja(63,extremo.y-29,8,15,Color("55ffe0"))
	elif h==2:
		caja(extremo.x-40,extremo.y-6,32,5,Color("e9be8c"))
		caja(extremo.x-22,extremo.y-14,10,7,Color("ff6a3d"))

func _evolucion():
	if p.entrada>=.84 or p.suelta>0.: return
	var t=p.entrada/.84
	var tono:Color=LUZ[p.clase] if p.blindado else Color("ffc362")
	reset()
	var u=sin(PI*t)
	for j in 15:
		var x:float=sin(4.31*j)*122.*(1.-t*.35)
		var y:float=708.-fmod(49.*j+300.*t,406.)
		caja(x,y,4.,(5.+j%5)*u,Color(tono,u))
	var centro=Vector2(0,725-469*smoothstep(.04,.94,t))
	for lado in [-1,1]:
		capa.draw_line(centro+Vector2(lado*52,0),centro+Vector2(lado*(58+76*u),0),Color(tono,u*.75),3.)
		capa.draw_circle(centro+Vector2(lado*52,0),5.*u,Color(PAPEL_METAL,u))

func soldier(_rifle:bool,talentos:Array=[]):
	Brigada.preparar()
	var h=p.clase
	var final=p.blindado
	var vestido:bool=final or "blindaje" in talentos
	var placas:bool=final or "placas" in talentos
	var b=p.bones
	var entrar=1.-smoothstep(.0,.32,p.entrada)
	var torso:Transform2D=b.cuerpo
	if final:
		var capa_tf:Transform2D=b.capa
		if h==2: capa_tf=Transform2D(torso.get_rotation(),torso*Vector2(-67,-159))
		capa_tf.origin.x-=28*entrar
		# Al tocar tierra, el tejido se extiende detrás de los hombros.
		capa_tf.x.y*=1.-.85*p.suelo
		capa_tf.y.y*=1.-.85*p.suelo
		capa_tf.origin.y-=(98 if h==2 else 63)*p.suelo+32*smoothstep(.15,.55,p.suelta)*(1.-p.suelo)
		pieza("capa",capa_tf)
	if h==1 and identidad==-1:
		var cabello:Transform2D=b.pelo
		var coleta=Transform2D(cabello.get_rotation()+p.viento,cabello*Vector2(-35,-60))
		coleta.x.y*=1.-.57*p.suelo
		pieza("tela",coleta.scaled_local(Vector2(1.09,1.05)),Color(1.18,1.22,1.24))
	elif h==0: pieza("tela",b.bufanda.scaled_local(Vector2(1.1,1.14)),Color(1.35,1.1,1.03))
	for i in [1,0]:
		var suf="2" if i else ""
		var j:Array=p.joints["sleg"+suf]
		var tono=Color("293045") if not h else Color("302e35")
		limb("sleg"+suf,29 if h!=2 else 36,tono,tono)
		var bota:Transform2D=b["bota"+suf]
		if final: bota.y*=[1.49,1.15,1.17 if i==0 else 1.09][h]
		pieza(("pie" if final else "bota")+suf,bota)
		tramo("muslo"+suf,j[0],j[1])
		tramo(("greba" if final else "pierna")+suf,j[1],j[2])
		if placas and not final: accesorio(3,j[1]+Vector2(6,-10*entrar),50. if h!=2 else 64.)
		if i==0 and "punta" in talentos:
			accesorio(2,j[0].lerp(j[1],.57)+Vector2(-17,0),46.,.3)
	var far:Array=p.joints.sfar
	limb("sfar",24 if h!=2 else 32,PIEL[h].darkened(.32),PIEL[h].darkened(.22))
	var piel:=Color(.59,.43,.36) if identidad==1 and h==0 else Color.WHITE
	tramo("metal" if final else "radio",far[1],far[2],DARK if final else DARK*piel)
	if "bastion" in talentos and h==0:
		reset()
		var bolsa:Vector2=b.bolsa.origin
		caja(bolsa.x-40,bolsa.y-72,6,112,INK)
		caja(bolsa.x-39,bolsa.y-70,3,74,Color("93adb9"))
		pieza("mochila",b.bolsa.translated_local(Vector2(-17,29)))
	_pecho(talentos)
	pieza("placa" if final else "faja",b.cadera)
	if vestido and h==0: pieza("bolsillo",b.cadera.translated_local(Vector2(-57,0)))
	if "letal" in talentos: accesorio(2,p.s_hip+Vector2(-67,13),64.)
	var cabeza:Transform2D=b.pelo
	if final: cabeza.origin.y-=26.*entrar
	cabeza=cabeza.scaled_local(Vector2.ONE*(1.07 if final else 1.18))
	var reflejo:=Color(.34,.16,.03,0)*fogonazo
	if final or identidad==-1:
		var luz:=Color(1.16,1.14,1.1)+reflejo
		if identidad>0: luz*=Identidad.COLOR[identidad].lerp(Color.WHITE,.43)
		pieza("casco" if final else "cara",cabeza,luz)
	elif identidad>=0: Identidad.dibujar(capa,base*b.pelo,h,identidad,color+reflejo)
	if h!=2: pieza("cuello",torso.translated_local(Vector2(4,-153)).scaled_local(Vector2(1.1,1.17)),Color(1.25,1.32,1.16))
	if final:
		capa.draw_set_transform_matrix(base*cabeza)
		if identidad>0:
			caja(-26,-74,15,51,Color("d94429"))
			caja(-20,-74,5,45,Color("ffb865"))
		var visor:Vector2=[Vector2(21,-34),Vector2(56,-40),Vector2(21,-49)][h]
		for k in 5: capa.draw_circle(visor,6.+k*5,Color(LUZ[h],.035+.08*entrar)*color)
	# Costura visible de la bandolera y anilla de sujeción.
	if not final and h!=2:
		capa.draw_set_transform_matrix(base*torso)
		var correa:=Color("8b5135") if h==0 else Color("185652")
		for i in 6:
			caja(-26+i*7,-115+i*15,18,23,INK)
			caja(-23+i*7,-113+i*15,12,19,correa)
			caja(-22+i*7,-112+i*15,4,13,correa.lightened(.32))
		caja(4,-50,21,15,Color("d9b677"))
		caja(8,-46,13,7,INK)
	_arma()
	pieza("mano",b.dedos,DARK+Color(.6,.32,.08,0)*fogonazo)
	var a:Array=p.joints.sarm
	limb("sarm",25 if h!=2 else 33,PIEL[h],PIEL[h])
	tramo("brazo",a[0],a[1],Color("95bada") if identidad==1 and h==0 else Color.WHITE)
	tramo("metal" if final else "radio",a[1],a[2],Color.WHITE if final else piel)
	if "pulso" in talentos or "ritmo" in talentos:
		var rot:float=(a[2]-a[1]).angle()
		var brazal=Transform2D(rot,a[1].lerp(a[2],.53))
		capa.draw_set_transform_matrix(base*brazal)
		var w=38 if "ritmo" in talentos else 24
		caja(-w/2,-25,w,49,INK)
		caja(-w/2+3,-21,w-6,41,Color("98521b"))
		caja(-w/2+5,-20,w-10,26,Color("f7ad39"))
		caja(-w/2+6,-18,w-12,6,PAPEL_METAL)
		if w==38: caja(-9,-9,18,11,LUZ[h])
	if placas:
		if final: pieza("hombrera",Transform2D(torso.get_rotation()-.12*p.empuje,a[0]+Vector2(-8*entrar,-10*entrar)))
		else: accesorio(1,a[0]+Vector2(-8,-5),93. if h!=2 else 118.,torso.get_rotation())
	if not placas:
		# Distintivo de tela cosido a la manga o brazal de la Exploradora.
		var rotacion:float=(a[1]-a[0]).angle()-PI*.5
		capa.draw_set_transform_matrix(base*Transform2D(rotacion,a[0].lerp(a[1],.49)))
		if h==2:
			for j in 3:
				caja(-33+j*18,-16,18,35,INK)
				caja(-30+j*18,-12,12,24,Color("bd3123"))
				caja(-30+j*18,-12,12,8,Color("ffcc61"))
		else:
			var insignia:=Color("dc4437") if h==0 else Color("24bba8")
			caja(-24,-13,48,25,INK)
			caja(-23,-10,46,19,insignia.darkened(.32))
			caja(-12,-10,33,16,insignia)
			caja(-10,-10,27,4,insignia.lightened(.5))
			caja(1,-8,5,12,Color("ffedc5"))
	pieza("puño" if final else "guante",b.guante,Color.WHITE+Color(.52,.28,.09,0)*fogonazo)
	_evolucion()

func _chaleco():
	# Chaqueta rasgada con reflectantes sobre los anclajes del tórax.
	capa.draw_set_transform_matrix(base*p.bones.torax)
	var perfil=PackedVector2Array([Vector2(154,69),Vector2(183,54),Vector2(205,58),Vector2(227,95),Vector2(236,161),Vector2(211,148),Vector2(196,166),Vector2(182,143),Vector2(168,155),Vector2(163,104),Vector2(154,69)])
	capa.draw_colored_polygon(perfil,Color("9b2518")*color)
	capa.draw_polyline(perfil,Color("3b181a")*color,5.)
	for i in 6:
		caja(174+3*i,78+12*i,21,10,Color("c73b19") if i%2==0 else Color("ad2916"))
		caja(198+3*i,72+12*i,10,14,Color("72161a"))
	for i in 2:
		var y=101+i*17
		caja(166+i*4,y,57,9,Color("ffb237"))
		caja(166+i*4,y,56,4,Color("fff2ac"))
	caja(174,65,6,56,Color("58201d"))

func _mirada():
	capa.draw_set_transform_matrix(base*p.bones.craneo)
	caja(113,28,21,8,Color("a42013"))
	caja(114,29,12,5,Color("ffed72"))
	caja(114,15,51,8,Color("bf2115"))
	caja(116,15,40,3,Color("ff7b32"))
	caja(156,18,18,8,Color("9b1d17"))
	caja(172,23,14,5,Color("d73d22"))

func coraza():
	# Casco, visera abatida y hombrera del blindado siguen dos huesos distintos.
	capa.draw_set_transform_matrix(base*p.bones.torax)
	for j in 3:
		var x:=171+j*5
		var y:=79+j*18
		caja(x,y,60,24,INK)
		caja(x+3,y+3,54,16,Color("3c5668"))
		caja(x+6,y+3,44,4,Color("92b3bb"))
		caja(x+8,y+7,9,10,Color("25384d"))
		caja(x+47,y+7,6,6,Color("c29154"))
	capa.draw_set_transform_matrix(base*p.bones.craneo)
	caja(101,-1,83,34,INK)
	caja(111,-10,62,12,INK)
	caja(106,0,74,26,Color("415873"))
	caja(114,-7,55,11,Color("57748c"))
	caja(115,-5,37,5,Color("b1cada"))
	caja(106,1,18,16,Color("7c9cae"))
	caja(133,-7,10,23,Color("beb38d"))
	caja(94,16,88,10,INK)
	caja(96,16,81,4,Color("96afbf"))
	caja(104,26,42,18,Color("1a2331"))
	caja(107,28,30,6,Color("ff6932"))
	caja(109,28,12,4,Color("fff19a"))
	caja(148,18,24,26,INK)
	caja(152,19,17,20,Color("476178"))
	caja(154,21,10,6,Color("8da5b3"))

func zombie(corredor:=false):
	var dark=Color("292532")
	var skin=Color("555038")
	limb("zarm1",13,Color("0f2529"),skin)
	part("manga2","",true,DARK)
	part("radio2","",true,DARK)
	part("garra2","",true,DARK)
	patch(p.z_hip,p.pins.zneck,20,Color("1c1c18"))
	for id in ["2",""]:
		var c=DARK if id!="" else Color.WHITE
		limb("zleg"+id,17,dark,dark)
		part("zf"+id,"femur",true,c)
		part("zt"+id,"tibia",true,c)
		part("zp"+id,"pie",true,c)
	part("torax","",true)
	part("camisa","",true)
	if corredor: _chaleco()
	part("craneo","",true,Color(1.32,1.36,1.19))
	part("mandibula","",true,Color(1.18,1.19,1.11))
	if not corredor:
		capa.draw_set_transform_matrix(base*p.bones.craneo)
		# El ojo ámbar ya está pintado en el atlas. Situar el brillo en la pupila.
		caja(123,42,3,3,Color("ffe480"))
	if corredor: _mirada()
	limb("zarm0",16,Color("142831"),skin)
	var manga=Color(2.4,.56,.31) if corredor else Color.WHITE
	part("manga","",true,manga)
	part("torax","hombro",true,manga)
	part("radio","",true)
	part("garra","",true)

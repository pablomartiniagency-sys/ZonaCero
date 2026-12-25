extends "res://vista/cuerpos.gd"
## Las seis clases comparten esqueleto y cinemática de brazos. El arma gobierna
## ambos agarres, el cañón y la salida de la vaina, también en cámara lenta.
const KIT=preload("res://arte/brigada/especialistas.png")
const CABEZA=[Rect2(61,38,260,271),Rect2(0,346,352,315),Rect2(43,685,264,285)]
const TORSO=[Rect2(382,23,302,307),Rect2(395,354,277,297),Rect2(357,670,339,331)]
const ARMA=[Rect2(715,33,800,303),Rect2(693,378,843,240),Rect2(717,688,761,303)]
const GATILLO=[Vector2(949,211),Vector2(897,549),Vector2(915,882)]
const BOCA=[Vector2(1497,144),Vector2(1526,489),Vector2(1453,809)]
const SOPORTE=[Vector2(1241,173),Vector2(1155,526),Vector2(1239,917)]
const CLIP=[Vector2(1100,244),Vector2(1006,569),Vector2(1072,856)]
const K=[.41,.51,.44]
const TELA=[Color("66603a"),Color("243c56"),Color("393644")]
const PLACA=[Color("a4b685"),Color("94deff"),Color(.79,.38,.52)]
const ACENTO=[Color("edcf72"),Color("66dfff"),Color("ff502f")]
var especialista:=0
var edad:=0.
var manija:=0.
var fase:=0.
var encare:=0.

func preparar(id:int,t:float,tiro:float,carga:bool,duracion:float,angulo:float,herida:=5.,muerte:=-1.):
	Brigada.preparar()
	var h:=id%3
	edad=tiro
	var peso:float=[1.,.88,1.05,.72,1.85,1.4][id]
	var balanceo:float=[.04,.024,.052,.019,.009,.038][id]
	var mira:float=angulo+encare*[.32,-.31,.24,.43,.19,-.37][id]+balanceo*sin(t*(1.9-.11*id))*smoothstep(.3,1.2,tiro)
	p.soldado(t,tiro/peso if not carga else tiro,herida,muerte,id>=3,carga,mira,h,[],duracion)
	if id<3: return
	especialista=h
	fase=p.fase_carga
	var k:float=K[h]
	var b:Dictionary=p.bones
	var c:Transform2D=b.cuerpo
	var viva:float=1.-p.suelta
	var impulso:=smoothstep(.0,.034,tiro)*exp(-tiro*[24.,7.,6.][h])*1.34*viva
	var cerrojo:=sin(PI*smoothstep(.33,.86,tiro)) if h==1 and not carga else 0.
	manija=cerrojo
	var giro:float=mira-impulso*[.065,.16,.22][h]+p.gesto*[.31,-.23,.26][h]+cerrojo*.11
	var flexion:float=[9.,45.,17.][h]+impulso*[4.,9.,16.][h]+encare*[20,-35,31][h]
	var cambio:=Vector2([8,27,-4][h]-impulso*13,flexion)*viva
	c.origin+=cambio
	b.cuerpo=c
	b.pelo.origin+=cambio
	b.pelo.origin.x+=float([4,13,2][h])*viva
	b.pelo.origin.y+=float([0,5,-4][h])*viva
	b.cadera.origin+=cambio
	for i in 2:
		var j:Array=p.joints["sleg2" if i else "sleg"]
		j[0]+=cambio
		j[1]+=Vector2(flexion*(.55 if i else .26),flexion*.58)*viva
		var ancho:float=[6,25,20][h]*viva*(1. if i else -1.)
		j[2].x+=ancho
		b["bota2" if i else "bota"].origin.x+=ancho
	var hombro:=c*Vector2(-55 if h==2 else -41,-120)
	var lejos:=c*Vector2(48,-129)
	var mano:=c*Vector2([61,59,48][h],[-103,-119,-69][h])
	mano+=Vector2(-impulso*[13,35,38][h]-20*p.gesto,p.gesto*[29,51,14][h]-8*impulso)
	var arma:=Transform2D(giro,mano)
	if p.suelta>0.:
		arma=Transform2D(lerp_angle(giro,-.045,p.suelta),mano.lerp(b.arma.origin-Vector2(69 if h==1 else 18,32*p.suelo),p.suelta))
	b.arma=arma
	p.barrel=arma.x
	p.muzzle=arma*((BOCA[h]-GATILLO[h])*k)
	p.shell=arma*Vector2(35,-27)
	var apoyo:Vector2=arma*((SOPORTE[h]-GATILLO[h])*k)
	var pos:Vector2=arma*((CLIP[h]-GATILLO[h])*k)
	var f:=smoothstep(.20,.43,fase)*(1.-smoothstep(.48,.74,fase))
	var insertar:=pos+arma.y*16
	var puntera:Vector2=insertar.lerp(c*Vector2(-42,14),f)
	apoyo=apoyo.lerp(puntera,p.gesto)
	b.cargador=Transform2D(giro+.32*f,puntera-arma.y*16)
	if h==1: mano=mano.lerp(arma*Vector2(23-48*cerrojo,-24),minf(1.,cerrojo*3.))
	if h==2: apoyo+=arma.y*17*sin(p.gesto*PI)
	mano=mano.lerp(p.joints.sarm[2],p.suelta)
	apoyo=apoyo.lerp(p.joints.sfar[2],p.suelta)
	b.guante=Transform2D(giro,mano)
	b.dedos=Transform2D(giro+.5*p.gesto,apoyo)
	p.joints.sarm=[hombro,p.bend(hombro,mano,91,97,1.).lerp(p.joints.sarm[1],p.suelta),mano]
	p.joints.sfar=[lejos,p.bend(lejos,apoyo,88,94,1.).lerp(p.joints.sfar[1],p.suelta),apoyo]

func _recorte(tr:Transform2D,r:Rect2,ancla:Vector2,k:float):
	capa.draw_set_transform_matrix(base*tr)
	capa.draw_texture_rect_region(KIT,Rect2((r.position-ancla)*k,r.size*k),r,color)

func _equipo(h:int):
	var b:Dictionary=p.bones
	var rifle:Transform2D=b.arma
	var k:float=K[h]
	var r:Rect2=ARMA[h]
	var pivote:Vector2=GATILLO[h]
	# Separar el cargador del receptor al extraerlo.
	if h<2 and fase>.18 and fase<.77:
		var alto:float=[212,545][h]
		var iz:float=[1046,967][h]
		var der:float=[1168,1051][h]
		for trozo in [Rect2(r.position,Vector2(r.size.x,alto-r.position.y)),Rect2(r.position.x,alto,iz-r.position.x,r.end.y-alto),Rect2(der,alto,r.end.x-der,r.end.y-alto)]:
			_recorte(rifle,trozo,pivote,k)
		var clip:=Rect2(iz,alto,der-iz,r.end.y-alto)
		if fase<.45 or fase>.49: _recorte(b.cargador,clip,CLIP[h],k)
	elif h==2 and fase>.18 and fase<.78:
		# Abrir el tambor, llevarlo al cinturón y bloquear el repuesto.
		for trozo in [Rect2(717,688,761,87),Rect2(717,775,300,216),Rect2(1134,775,344,216)]:
			_recorte(rifle,trozo,pivote,k)
		capa.draw_set_transform_matrix(base*rifle)
		caja(43,-48,59,80,INK)
		caja(51,-35,46,22,Color("414353"))
		caja(51,4,46,11,Color("3a303c"))
		_recorte(b.cargador,Rect2(1017,775,117,216),CLIP[h],k)
	else:
		_recorte(rifle,r,pivote,k)
	capa.draw_set_transform_matrix(base*rifle)
	if h==0:
		caja(76,-63,9,13,Color("ff5f38"))
		caja(77,-61,5,6,Color("fff0b0"))
	if h==1:
		caja(13-48*manija,-25,27,6,INK)
		caja(13-48*manija,-26,21,3,Color("d8eaf2"))
		capa.draw_circle(Vector2(143,-60),5+3*sin(p.tiempo*3),Color("8affff66"))
	if h==2 and (fase<=.18 or fase>=.78):
		var avance:=fmod(smoothstep(.1,.45,edad)+smoothstep(.27,.73,fase)*3.,1.)
		for i in 3:
			var y:float=-37+fmod(i*22.+22.*avance,66.)
			caja(54,y,29,4,Color("ff9f6f"))

func _arma():
	super()
	if p.clase==2 and p.fase_carga==0.:
		# La corredera sigue a la mano delantera al expulsar el cartucho.
		var bombeo:=sin(PI*smoothstep(.15,.55,edad/1.05))
		capa.draw_set_transform_matrix(base*p.bones.arma)
		var x:=108.-37*bombeo
		caja(74,-19,101,12,INK)
		caja(x,-21,58,14,Color("582a1c"))
		for i in 6: caja(x+3+9*i,-20,5,11,Color("b1713c"))

func pintar(id:int):
	if id<3:
		soldier(false,["letal"] if id==2 else [])
		return
	var h:=especialista
	var b:Dictionary=p.bones
	var tono:Color=TELA[h]
	var metal:Color=PLACA[h]
	for i in [1,0]:
		var suf:="2" if i else ""
		var j:Array=p.joints["sleg"+suf]
		var boot:Transform2D=b["bota"+suf]
		limb("sleg"+suf,34 if h==2 else 26,tono,tono.darkened(.2))
		if h==2: boot.y*=1.14
		pieza(("pie" if h==2 else "bota")+suf,boot,metal)
		tramo("muslo"+suf,j[0],j[1],metal)
		tramo("greba"+suf,j[1],j[2],metal)
		if h==0: accesorio(3,j[1],53.)
	pieza("placa",b.cadera,metal)
	var far:Array=p.joints.sfar
	limb("sfar",29 if h==2 else 23,tono.darkened(.3),tono)
	tramo("metal",far[1],far[2],metal*DARK)
	var cuello:Transform2D=b.pelo
	var c:Transform2D=b.cuerpo
	if h==0:
		pieza("mochila",c.translated_local(Vector2(-74,-82)),metal)
		capa.draw_set_transform_matrix(base*c)
		caja(-98,-187,6,109,INK)
		caja(-97,-187,3,70,Color("a7a5a0"))
	if h==1:
		var capa_tf:Transform2D=b.capa.translated_local(Vector2(21,27))
		capa_tf.x.y*=1.-.84*p.suelo
		capa_tf.y.y*=1.-.95*p.suelo
		capa_tf.origin.y-=46*p.suelo
		pieza("capa",capa_tf,Color("789eed"))
	_recorte(c,TORSO[h],[Vector2(530,295),Vector2(528,608),Vector2(523,944)][h],[.61,.62,.68][h])
	if identidad>=0:
		Identidad.dibujar(capa,base*cuello,id,identidad,color)
	elif identidad==-1:
		_recorte(cuello,CABEZA[h],[Vector2(172,264),Vector2(216,612),Vector2(175,911)][h],[.63,.559,.635][h])
		# Detalles de la mira y del casco legibles también en formación.
		capa.draw_set_transform_matrix(base*cuello)
		if h==0:
			caja(-41,-71,25,8,Color("deb956"))
			caja(-38,-69,17,3,Color("ffedb4"))
		elif h==1:
			capa.draw_circle(Vector2(49,-58),13,Color("39e4ff55"))
			caja(46,-61,7,7,Color("aaffff"))
		else:
			capa.draw_circle(Vector2(28,-66),20,Color("ff320f55"))
			caja(20,-69,21,5,Color("ffde74"))
	_equipo(h)
	pieza("mano",b.dedos,metal*DARK)
	var a:Array=p.joints.sarm
	limb("sarm",32 if h==2 else 24,tono,tono)
	tramo("brazo",a[0],a[1],metal)
	tramo("metal",a[1],a[2],metal)
	if h==2:
		capa.draw_set_transform_matrix(base*b.cadera)
		for j in 3:
			caja(-40+28*j,-15,24,31,INK)
			caja(-36+28*j,-11,16,24,Color("ad4134"))
			caja(-36+28*j,-11,16,6,Color("eca34e"))
	var hombro:=Transform2D(c.get_rotation()-.12*p.empuje,a[0])
	if h==2: hombro=hombro.scaled_local(Vector2(1.08,1.08))
	pieza("hombrera",hombro,metal)
	capa.draw_set_transform_matrix(base*hombro)
	for j in 2:
		caja(-22,-7+j*12,34,8,ACENTO[h])
		caja(-20,-7+j*12,23,3,ACENTO[h].lightened(.6))
	pieza("puño",b.guante,metal)

## Pose tranquila de campamento (guardia baja, sin apuntar a nadie) + ciclo real de piernas al caminar.
## No afecta a ninguna animación ni regla de combate.
func preparar_campamento(id: int, t: float, caminando: bool, fase_paso: float) -> void:
	preparar(id, t, 5.0, false, 1.0, 0.72)
	var b: Dictionary = p.bones
	var c: Transform2D = b.cuerpo
	var h := id % 3
	# Suave vistazo de cabeza alrededor del campamento
	var mirada := sin(t * 0.85 + float(id) * 1.7) * 0.08
	b.pelo = Transform2D(c.get_rotation() * 0.5 + mirada, b.pelo.origin)
	# Relajar el arma claramente hacia abajo (guardia baja apuntando al suelo, ~50°)
	var baja_ang := 0.88 if id < 3 else (0.82 if h == 0 else (0.94 if h == 1 else 0.78))
	var off_arma := Vector2(-10.0, 34.0) if id < 3 else Vector2(-14.0, 42.0)
	var mano_base: Vector2 = b.arma.origin + off_arma
	var arma := Transform2D(baja_ang, mano_base)
	b.arma = arma
	var hombro: Vector2 = p.joints.sarm[0]
	var lejos: Vector2 = p.joints.sfar[0]
	var apoyo: Vector2 = arma * Vector2(48.0 if id < 3 else 78.0, 8.0)
	if id == 0:
		apoyo = arma * Vector2(26.0, 6.0)
	b.guante = Transform2D(baja_ang, mano_base)
	b.dedos = Transform2D(baja_ang + 0.12, apoyo)
	p.joints.sarm = [hombro, p.bend(hombro, mano_base, 88.0, 96.0, 1.0), mano_base]
	p.joints.sfar = [lejos, p.bend(lejos, apoyo, 85.0, 92.0, 1.0), apoyo]
	# Ciclo real de zancada cuando pasea por el patio
	if caminando:
		var s := sin(fase_paso)
		var lift0 := -maxf(0.0, cos(fase_paso)) * 32.0
		var lift1 := -maxf(0.0, -cos(fase_paso)) * 32.0
		var bob_y := absf(s) * -10.0
		c.origin.y += bob_y
		c = Transform2D(c.get_rotation() + 0.045, c.origin)
		b.cuerpo = c
		b.cadera.origin.y += bob_y
		b.pelo.origin.y += bob_y
		b.arma.origin.y += bob_y
		b.guante.origin.y += bob_y
		b.dedos.origin.y += bob_y
		p.joints.sarm[0].y += bob_y
		p.joints.sarm[1].y += bob_y
		p.joints.sarm[2].y += bob_y
		p.joints.sfar[0].y += bob_y
		p.joints.sfar[1].y += bob_y
		p.joints.sfar[2].y += bob_y
		for i in 2:
			var suf := "2" if i else ""
			var j: Array = p.joints["sleg" + suf]
			var dx_p := (-s if i else s) * 62.0
			var dy_p := lift1 if i else lift0
			var hip := Vector2(j[0].x, j[0].y + bob_y)
			var foot := Vector2(j[2].x + dx_p, j[2].y + dy_p)
			var knee := p.bend(hip, foot, 92.0, 94.0, 1.0)
			p.joints["sleg" + suf] = [hip, knee, foot]
			b["bota" + suf] = Transform2D(dx_p * 0.002, foot)

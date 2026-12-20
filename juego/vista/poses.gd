extends RefCounted
## Coordenadas del rig en el atlas. Cada pose se reconstruye desde el paso de juego.
var bones:Dictionary={}
var joints:Dictionary={}
var pins:Dictionary={}
var muzzle:Vector2
var barrel:Vector2
var shell:Vector2
var z_hip:Vector2
var s_hip:Vector2
func rig(src:Vector2,p:Vector2,angle:float=0.,scale:float=1.)->Transform2D:
	var tr=Transform2D(angle,Vector2.ONE*scale,0.,p)
	tr.origin-=tr.basis_xform(src)
	return tr
func link(id:String,p:Vector2,q:Vector2,a:Vector2,b:Vector2,thickness:float=1.):
	var base=(b-a).normalized()
	var along=(q-p)/(b-a).length()
	var cross=along.normalized().rotated(PI*.5)*thickness
	var tf=Transform2D(along,cross,Vector2.ZERO)*Transform2D(-base.angle(),Vector2.ZERO)
	tf.origin=p-tf.basis_xform(a)
	bones[id]=tf
func bend(a:Vector2,b:Vector2,u:float,v:float,dir:float)->Vector2:
	var d=clampf(a.distance_to(b),absf(u-v)+.1,u+v-.1)
	var n=(b-a).normalized()
	var h=(d*d+u*u-v*v)/(2*d)
	return a+n*h+n.rotated(PI*.5)*sqrt(maxf(0,u*u-h*h))*dir

func soldado(t:float, tiro:float, impacto:float, muerte:float, rifle:bool, recarga:bool, angulo:float):
	var respiracion=sin(t*3.1)
	var retroceso=smoothstep(0,.035,tiro)*exp(-tiro*10.)*1.52
	var golpe=smoothstep(0,.06,impacto)*exp(-impacto*6.)*1.6
	var revisar=smoothstep(.15,.31,tiro)*(1.-smoothstep(.44,.64,tiro)) if recarga else 0.
	var soltar=smoothstep(.09,.29,muerte)
	var rodillas=smoothstep(.08,.46,muerte)
	var suelo=smoothstep(.32,.81,muerte)
	var rebote=sin(PI*smoothstep(.81,.98,muerte))
	var respirar=respiracion*(1.-suelo)
	s_hip=Vector2(3.*respirar-24.*golpe-51.*rodillas+24.*suelo,499+4.*respirar+111.*rodillas+71.*suelo-10.*rebote)
	var torsion=.054-.10*retroceso-.25*golpe-.38*soltar-1.19*suelo+.12*rebote
	var torso=rig(Vector2(230,260),s_hip,torsion)
	var cuello=torso*Vector2(252,98)
	pins.neck=cuello
	bones.cuerpo=torso
	bones.cadera=rig(Vector2(230,260),s_hip,torsion*.47)
	bones.pelo=rig(Vector2(252,98),cuello,torsion-.07*retroceso+.22*revisar-.19*golpe+.017*respirar)
	bones.bolsa=rig(Vector2(174,151),torso*Vector2(174,151),torsion+.025*respirar-.09*retroceso)
	bones.cuello=torso
	bones.bufanda=rig(Vector2(213,86),torso*Vector2(213,86),.095*sin(t*5.)+.16*retroceso+.48*rodillas-.44*suelo)
	for i in 2:
		var id="2" if i else ""
		var sock=Vector2(82 if i else -87,670)
		sock=sock.lerp(Vector2(195 if i else 115,696),suelo)
		var upper=s_hip+Vector2(17 if i else -22,6)
		var knee=bend(upper,sock,108,97,-1.)
		if not i: knee=upper.lerp(sock,.53)+Vector2(6+76*rodillas,8)
		knee=knee.lerp(Vector2(92 if i else 30,644 if i else 690),suelo)
		link("muslo"+id,upper,knee,Vector2(262,269) if i else Vector2(206,271),Vector2(310,341) if i else Vector2(183,352))
		link("espinilla"+id,knee,sock,Vector2(310,341) if i else Vector2(183,352),Vector2(311,422) if i else Vector2(148,422))
		bones["bota"+id]=rig(Vector2(311,422) if i else Vector2(148,422),sock,-1.34*suelo,.89)
		joints["sleg"+id]=[upper,knee,sock]
	var hombro=torso*Vector2(218,132)
	var lejos=torso*Vector2(260,137)
	var giro=angulo-(.15 if rifle else .31)*retroceso-.31*revisar-.38*golpe
	var ancla=torso*Vector2(228 if rifle else 378,124 if rifle else 111)+Vector2(-19*retroceso-12*revisar,5*respirar+64*revisar-8*retroceso)
	var centro=Vector2(212,125) if rifle else Vector2(375,109)
	var arma=rig(centro,ancla,giro)
	var mano=arma*Vector2(286,154) if rifle else arma*Vector2(377,123)
	var apoyo=arma*Vector2(363,140) if rifle else mano+Vector2(-14,12)
	var clip=arma*Vector2(339,174) if rifle else mano
	var cambiar=smoothstep(.2,.34,tiro)*(1.-smoothstep(.36,.57,tiro)) if recarga else 0.
	apoyo=apoyo.lerp(clip,revisar).lerp(torso*Vector2(252,236),cambiar)
	# Tras el golpe, el arma sale de las manos y gira hasta tocar el suelo.
	var vuelo=clampf((muerte-.1)/.61,0.,1.)
	if vuelo>0.:
		var altura=lerpf(380.,706.,vuelo)-139.*sin(PI*vuelo)-12.*rebote
		var libre=Vector2(112.-135.*vuelo if rifle else 162.+44.*vuelo,altura)
		arma=rig(centro,ancla.lerp(libre,soltar),lerpf(giro,-TAU if not rifle else -.04,vuelo))
	bones.arma=arma
	bones.cargador=arma if muerte>.1 else rig(Vector2(339,174),clip.lerp(apoyo,cambiar),giro+.45*cambiar)
	muzzle=arma*Vector2(459,122) if rifle else arma*Vector2(435,96)
	shell=arma*Vector2(305,112) if rifle else arma*Vector2(381,91)
	barrel=arma.x
	mano=mano.lerp(hombro+Vector2(121,-98),soltar).lerp(Vector2(-27,699),suelo)
	apoyo=apoyo.lerp(lejos+Vector2(34,-149),soltar).lerp(Vector2(-305,685),suelo)
	var codo=bend(hombro,mano,91,88,1.).lerp(Vector2(-101,657),suelo)
	var otro=bend(lejos,apoyo,83,86,1.).lerp(Vector2(-220,627),suelo)
	link("brazo",hombro,codo,Vector2(218,132),Vector2(291,141))
	link("antebrazo",codo,mano,Vector2(291,141),Vector2(376,125))
	link("lejos",lejos,otro,Vector2(218,132),Vector2(291,141),.89)
	link("radio_s",otro,apoyo,Vector2(291,141),Vector2(376,125),.91)
	bones.guante=rig(Vector2(376,125),mano,giro+.66*soltar)
	bones.dedos=rig(Vector2(376,125),apoyo,giro+.45*revisar-2.67*suelo)
	joints.sarm=[hombro,codo,mano]
	joints.sfar=[lejos,otro,apoyo]

func caminante(t:float, id_z:int, z_stride:float, quieto:bool, golpe:float, carga:float, herida:float, muerte:float):
	var gesto=sin(t*(2.4+.22*(id_z%4))+id_z)
	var wave=sin(z_stride*PI)
	var walk=0. if quieto else 1.
	var load=carga
	var arm_attack=1.-smoothstep(.06,.39,golpe)
	var wound=smoothstep(0,.044,herida)*exp(-herida*7.)*1.6
	var death=smoothstep(0,.22,muerte)
	var collapse=smoothstep(.15,.64,muerte)
	var down=smoothstep(.52,.87,muerte)
	var bounce=sin(PI*smoothstep(.87,1.04,muerte))
	var lower=(.18+.13*(id_z%4))*(.5+.5*wave)*(1.-death)
	var avance=149.+13.*(id_z%4)
	z_hip=Vector2(-43*arm_attack+22*load+13*wound,507+10*cos(z_stride*TAU)*walk+29*lower+11*arm_attack+4*sin(4*t))
	z_hip=z_hip.lerp(Vector2(28,496),death).lerp(Vector2(avance*.72,633),collapse).lerp(Vector2(avance,654-13*bounce),down)
	var lean=(.055*gesto+.045*((id_z%5)-2)+.11*wave*walk-.27*lower+.49*wound+.17*load-.26*arm_attack)*(1.-death)+.34*death+.48*collapse+1.21*down-.15*bounce
	var torso=rig(Vector2(193,163),z_hip,lean,1.64)
	bones.torax=torso
	bones.camisa=rig(Vector2(190,72),torso*Vector2(190,72),lean+.04*sin(t*7.)*(1.-down),1.64)
	var neck=torso*Vector2(166,60)
	var turn=lean-.1+.12*sin(t*4.7)*(1.-down)+.38*wound+.15*arm_attack+.19*lower+.10*down
	var head=rig(Vector2(160,59),neck,turn,1.66)
	bones.craneo=head
	var open= (.09+.09*sin(t*7.)+.39*load+.22*arm_attack+.3*wound)*(1.-down)
	bones.mandibula=rig(Vector2(139,59),head*Vector2(139,59),turn-open,1.66)
	pins.zneck=neck
	for i in 2:
		var ph=(z_stride+i)*.5

		var u=fposmod(ph,1.)
		var lift=sin(PI*smoothstep(.5,1.,u))
		var fx=(2.*u-.5-2.*smoothstep(.5,1.,u))*78.
		var ankle=Vector2(fx,696-56*lift)
		var endpoint=Vector2(-45 if i else -7,713 if i else 700)
		var heel=ankle.lerp(endpoint,collapse)
		heel.y-=sin(collapse*PI)*(2 if i else 84)+sin(down*PI)*(0 if i else 27)+13*bounce
		var hi=z_hip+Vector2((-9 if i else 9)*(1.-down),10)
		var knee=bend(hi,heel,103,103,1)
		knee.x+=11 if i else 0
		knee=knee.lerp(Vector2(75 if i else 108,694 if i else 663),down)
		var id="2" if i else ""
		link("zf"+id,hi,knee,Vector2(190,171),Vector2(133,211),1.56)
		link("zt"+id,knee,heel,Vector2(133,211),Vector2(116,281),1.57)
		var tip=-.30-.26*lift+.15*wave*lift+1.23*collapse+.24*down
		bones["zp"+id]=rig(Vector2(116,280),heel,tip,1.62)
		joints["zleg"+id]=[hi,knee,heel]
	for i in 2:
		var near=i==0
		var start=torso*Vector2(199 if near else 166,78)
		var swing=wave*(1. if near else -1.)*walk
		var hand=start+Vector2(-99+62*swing+24*gesto,77+33*swing+37*gesto+18*(id_z%4))
		if near:
			hand=hand.lerp(start+Vector2(61,-125),load)
			hand=hand.lerp(start+Vector2(-201,14),arm_attack)
		else:
			hand=hand.lerp(start+Vector2(-162,-58.+27.*(id_z%4)),.63+.32*gesto)
			hand=hand.lerp(start+Vector2(-98,121),arm_attack)
		hand+=Vector2(55,-34)*wound
		if not near:
			hand=hand.lerp(start+Vector2(-107,65),death)
			hand=hand.lerp(Vector2(avance-28,637),down)
		var elbow=bend(start,hand,95,89,-1.)
		if near:
			var flail=smoothstep(.02,.38,muerte)
			var upper_angle=1.44-1.76*flail+.68*down
			var lower_angle=2.74-3.85*flail+1.06*down
			var bent=start+Vector2.from_angle(upper_angle)*91
			elbow=elbow.lerp(bent,death)
			hand=hand.lerp(bent+Vector2.from_angle(lower_angle)*90,death)
			elbow=elbow.lerp(Vector2(avance+245,704),down)
			hand=hand.lerp(Vector2(avance+334,702),down)
			link("manga",start,elbow,Vector2(199,74),Vector2(233,116),1.66)
			link("radio",elbow,hand,Vector2(232,115),Vector2(254,151),1.71)
			bones.garra=rig(Vector2(255,154),hand,.25*swing+1.14*arm_attack-1.76*load-1.7*death+.43*down,1.55)
		else:
			link("manga2",start,elbow,Vector2(154,94),Vector2(117,99),1.66)
			link("radio2",elbow,hand,Vector2(115,99),Vector2(76,92),1.57)
			bones.garra2=rig(Vector2(76,92),hand,-.52+.2*swing+.31*arm_attack+.49*death+.11*down,1.50)
		joints["zarm"+str(i)]=[start,elbow,hand]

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

const Modelos = preload("res://vista/recortes.gd")
var clase:=0
var blindado:=false
var arma_id: String
var gesto:=0.
var viento:=0.
var fase_carga:=0.
var suelta:=0.
var suelo:=0.
var golpe:=0.
var empuje:=0.
var entrada:=10.
var extra_canon:=0.
var tiempo:=0.
# El frente usa poses continuas. Las hojas de formación mantienen sus anclajes.
var en_frente:=false
var cierre:=0.

func soldado(t:float,tiro:float,impacto:float,muerte:float,rifle:bool,recarga:bool,angulo:float,
		h:=0,talentos:=[],intervalo:=.68,evolucion:=10.):
	clase=h
	tiempo=t
	entrada=evolucion
	blindado="centinela" in talentos
	arma_id="pistola" if h==0 and not rifle else "especial" if blindado else "mira" if h and rifle else "fusil"
	var cuadro=Modelos.FIGURAS[h][arma_id]
	var datos=Modelos.ARMAS[h][arma_id]
	var origen=Vector2(cuadro[1],cuadro[2])
	var tubo=Vector2(datos[0],datos[1])-origen
	extra_canon=39. if h==0 and "tungsteno" in talentos else 0.
	var peso:float=[1.,.85,1.42][h]
	var onda=t*(2.88-.36*h)+.31*h
	var aire=sin(onda)+.25*sin(2.*onda+.3)
	var descanso=sin(t*1.3+.5*h)*smoothstep(.85,1.8,tiro)
	var retroceso=smoothstep(0,.034,tiro)*exp(-tiro*12./peso)*1.5
	var voluntario:=en_frente and h==0
	var retorno:=0.
	cierre=0.
	if voluntario:
		# Golpe breve, amortiguación del hombro y corrección de la mira.
		var fin:=minf(intervalo*.86,.31 if rifle else .34)
		retroceso=smoothstep(0.,.033,tiro)*(1.-smoothstep(.036,fin*.68,tiro))
		retorno=sin(PI*smoothstep(fin*.48,fin,tiro))
		cierre=smoothstep(.0,.024,tiro)*(1.-smoothstep(.04,.087,tiro))
	var bombeo=sin(PI*smoothstep(.15,.55,tiro)) if h==2 and not recarga else 0.
	golpe=smoothstep(0,.066,impacto)*exp(-impacto*6.8)*1.65
	suelta=smoothstep(.095,.315,muerte)
	var rodillas=smoothstep(.06,.435,muerte)
	suelo=smoothstep(.33,.84,muerte)
	var rebote=sin(PI*smoothstep(.84,1.03,muerte))
	var respirar=aire*(1.-rodillas)
	var paso=clampf((tiro-.085)/maxf(.17,intervalo-.10),0.,1.)
	if voluntario:
		var espera:=minf(.075,intervalo*.19)
		paso=clampf((tiro-espera)/maxf(.08,intervalo-espera-.01),0.,1.)
	fase_carga=paso if recarga and muerte<0. else 0.
	gesto=smoothstep(.0,.24,fase_carga)*(1.-smoothstep(.72,1.,fase_carga))
	empuje=retroceso
	viento=(.068*sin(t*4.4)+.034*sin(t*7.9+1.6)+.19*retroceso-.25*golpe)*(1.-suelo)
	var equipar=sin(PI*smoothstep(.0,.48,evolucion))*(1.-rodillas)
	s_hip=Vector2(2.4*respirar+4.*descanso-16.*golpe-47.*rodillas+37.*suelo,499+3.1*respirar+8.*golpe+10.*equipar+109.*rodillas+73.*suelo-10.*rebote)
	var torsion=.046+.017*respirar-.072*retroceso-.23*golpe-.34*suelta-1.24*suelo+.11*rebote+.066*gesto
	if voluntario:
		torsion+=(.018 if not rifle else -.047)*retroceso+.024*retorno
		viento+=.12*sin(PI*smoothstep(.03,.24,tiro))
	var torso=Transform2D(torsion,s_hip)
	var cuello=torso*Vector2(8,-155+2*respirar)
	pins.neck=cuello
	bones.cuerpo=torso
	bones.cadera=Transform2D(torsion*.39,s_hip)
	bones.pelo=Transform2D(torsion-.07*retroceso+.22*gesto-.17*golpe+.015*respirar+.42*angulo+.035*descanso-.065*equipar,cuello)
	bones.bolsa=Transform2D(torsion+.026*respirar-.08*retroceso,torso*Vector2(-55,-114))
	bones.bufanda=Transform2D(torsion+viento+.34*rodillas+1.35*suelo,torso*Vector2(-46,-164))
	bones.capa=Transform2D(torsion+.75*viento+.23*rodillas-.11*suelo,torso*Vector2(-45,-143))
	for i in 2:
		var id="2" if i else ""
		var sock=Vector2(79 if i else -101,659 if i else 658)
		sock=sock.lerp(Vector2(190 if i else 119,690),suelo)
		var upper=s_hip+Vector2(23 if i else -24,9)
		var knee=upper.lerp(sock,.53)+Vector2(28+68*rodillas if i else -1+69*rodillas,3)
		knee=knee.lerp(Vector2(96 if i else 28,633 if i else 689),suelo)
		bones["bota"+id]=Transform2D(-1.25*suelo,sock)
		joints["sleg"+id]=[upper,knee,sock]
	var hombro=torso*Vector2(-40 if h!=2 else -58,-120)
	var lejos=torso*Vector2(43 if h!=2 else 56,-122)
	var giro=angulo-(.24 if not rifle and not h else .105*peso)*retroceso-.34*gesto-.42*golpe+.016*descanso
	var punto=Vector2(111,-105) if arma_id=="pistola" else [Vector2(75,-93),Vector2(54,-80),Vector2(28,-61)][h]
	var empuñadura:Vector2=hombro+(punto-(Vector2(-40,-120) if h!=2 else Vector2(-58,-120))).rotated(angulo*.69+torsion*.4)
	empuñadura+=Vector2(-17*peso*retroceso-26*gesto-8*bombeo,-7.*retroceso+48*gesto+3*respirar+6*descanso)
	if voluntario:
		var asiento:=sin(PI*smoothstep(.68,.84,fase_carga))
		giro+=(-.086 if not rifle else .023)*retroceso+.047*retorno-(-.12 if rifle else .05)*gesto
		if rifle:
			# Dejar distancia entre ocular y ceja incluso al disparar hacia arriba.
			empuñadura+=Vector2(13.,4.)*(1.-gesto)
		empuñadura+=Vector2(4 if rifle else 2,5 if rifle else -2)*retroceso+Vector2(4,4)*retorno
		empuñadura+=Vector2(28 if rifle else 14,-24 if rifle else -41)*gesto+Vector2(2,-11)*asiento
		if fase_carga>.72 and fase_carga<.91:
			cierre=sin(PI*smoothstep(.72,.91,fase_carga))
	var arma=Transform2D(giro,empuñadura)
	var mano=empuñadura
	var apoyo=arma*(Vector2(datos[2],datos[3])-origen-Vector2(37*bombeo,0))
	var clip=arma*(Vector2(datos[4],datos[5])-origen)
	var retiro=smoothstep(.22,.45,fase_carga)
	var traer=smoothstep(.47,.71,fase_carga)
	var recambio=retiro*(1.-traer)
	var cinturon=torso*Vector2(-35,3)
	var insertar=clip+Vector2(2,26).rotated(giro)
	apoyo=apoyo.lerp(insertar,gesto).lerp(cinturon,recambio)
	var sacar=smoothstep(.2,.34,fase_carga)
	var nuevo=clip.lerp(cinturon,1.-traer)
	var cargador=clip+Vector2(0,49*sacar).rotated(giro) if fase_carga<.35 and h!=2 else nuevo
	if voluntario and recarga:
		# Soltar el cargador vacío, buscar el repuesto y encajarlo con la palma.
		cinturon=torso*Vector2(-6,-32)
		var abajo:=Vector2(0,39).rotated(giro)
		var deslizar:=smoothstep(.43,.64,fase_carga)
		var encajar:=smoothstep(.64,.77,fase_carga)
		var lleno:=cinturon.lerp(clip+abajo,deslizar)-abajo*encajar
		cargador=clip+abajo*sacar if fase_carga<.35 else lleno
		apoyo=arma*(Vector2(datos[2],datos[3])-origen)
		apoyo=apoyo.lerp(lleno+abajo*.38,smoothstep(.15,.43,fase_carga)*(1.-smoothstep(.76,.94,fase_carga)))
	if h!=2:
		var caida=clampf((fase_carga-.35)*2.6,0.,1.)
		var salida:=Vector2(0,39 if voluntario else 49).rotated(giro)
		bones.vacio=Transform2D(giro-.85*caida,clip+salida+Vector2(-94*caida,277*caida*caida))
	# El arma desprendida conserva la posición de salida antes de caer por gravedad.
	var vuelo=clampf((muerte-.1)/.65,0.,1.)
	if vuelo>0.:
		var libre=Vector2(109.+62.*vuelo if arma_id=="pistola" else 64.-11.*vuelo,391.-258.*vuelo+598.*vuelo*vuelo-14.*rebote)
		arma=Transform2D(lerpf(giro,-TAU if arma_id=="pistola" else -.06,vuelo),mano.lerp(libre,suelta))
	bones.arma=arma
	bones.cargador=Transform2D(giro+.36*recambio,cargador) if muerte<0. else Transform2D(arma.get_rotation(),arma*(Vector2(datos[4],datos[5])-origen))
	muzzle=arma*(tubo+Vector2(extra_canon,0))
	shell=arma*Vector2(19,tubo.y-6)
	barrel=arma.x
	mano=mano.lerp(hombro+Vector2(133,-87),suelta).lerp(Vector2(-35,694),suelo)
	apoyo=apoyo.lerp(lejos+Vector2(55,-139),suelta).lerp(Vector2(-270,675),suelo)
	var codo=bend(hombro,mano,85+5*h,100,1.).lerp(Vector2(-119,664),suelo)
	var otro=bend(lejos,apoyo,85,91,1.).lerp(Vector2(-214,629),suelo)
	bones.guante=Transform2D(giro+.67*suelta,mano)
	bones.dedos=Transform2D(giro+.5*gesto-2.1*suelo,apoyo)
	joints.sarm=[hombro,codo,mano]
	joints.sfar=[lejos,otro,apoyo]

## La rodilla posterior soporta el peso. Al caer, la pose converge en la
## animación de derribo común. El arma y ambas manos conservan su agarre.
func apoyar(progreso:=1.):
	var peso:float=(1.-suelta)*progreso
	if peso<=0.: return
	var cambio:=Vector2(-13.,598.-s_hip.y+2.*sin(tiempo*3.))*peso
	s_hip+=cambio
	pins.neck+=cambio
	for id in ["cuerpo","cadera","pelo","bolsa","bufanda","capa","arma","cargador","vacio","guante","dedos"]:
		if bones.has(id): bones[id].origin+=cambio
	# Acortar el vuelo de la capa para que el dobladillo no atraviese el suelo.
	bones.capa.y.y*=1.-.24*peso
	muzzle+=cambio
	shell+=cambio
	for brazo in ["sarm","sfar"]:
		for i in 3: joints[brazo][i]+=cambio
	for i in 2:
		var suf:="" if i==0 else "2"
		var j:Array=joints["sleg"+suf]
		var bota:Transform2D=bones["bota"+suf]
		var apoyo:=Vector2(-99,684) if not i else Vector2(102,656)
		j[0]+=cambio
		j[1]=j[1].lerp(Vector2(-9,698) if not i else Vector2(113,571),peso)
		j[2]=j[2].lerp(apoyo,peso)
		bones["bota"+suf]=Transform2D(lerp_angle(bota.get_rotation(),1.22 if not i else 0.,peso),j[2])

## Gestos de guardia. La mano de disparo guía el arma, la otra comprueba
## el cierre o se lleva al oído. El reposo usa solo tiempo de presentación.
func vigilar(tipo:int,peso:float):
	if peso<=0. or suelta>0.: return
	var mano:Vector2=joints.sarm[2]
	var angulo:float=[.12,.36,.25][tipo]*peso
	var giro:=Transform2D(angulo,mano+Vector2(-12,16)*peso-mano.rotated(angulo))
	for pieza in ["arma","cargador","guante"]:
		bones[pieza]=giro*bones[pieza]
	muzzle=giro*muzzle
	shell=giro*shell
	barrel=barrel.rotated(angulo)
	joints.sarm[2]=giro*mano
	joints.sarm[1]=bend(joints.sarm[0],joints.sarm[2],90,97,1.)
	var apoyo:Vector2=giro*joints.sfar[2]
	if tipo==1: apoyo=apoyo.lerp(bones.pelo*Vector2(50,-49),peso)
	if tipo==2: apoyo=apoyo.lerp(bones.arma*Vector2(48,17),peso)
	bones.dedos=Transform2D(bones.dedos.get_rotation()+angulo-peso*(1.3 if tipo==1 else 0.),apoyo)
	joints.sfar[2]=apoyo
	joints.sfar[1]=bend(joints.sfar[0],apoyo,88,94,1.)
	bones.pelo=bones.pelo.rotated_local(peso*[-.16,.13,.33][tipo])

## Replegar tronco y equipo durante la recarga sin desplazar botas ni rodilla.
func cubrir(peso:float):
	if peso<=0. or suelta>0.: return
	var angulo:float=(-.14 if en_frente else .22)*peso
	var bajar:=Vector2(-95,36) if en_frente else Vector2(-38,38)
	var giro:=Transform2D(angulo,bajar*peso+s_hip-s_hip.rotated(angulo))
	for id in ["cuerpo","pelo","bolsa","bufanda","capa","arma","cargador","vacio","guante","dedos"]:
		if bones.has(id): bones[id]=giro*bones[id]
	if en_frente:
		# La cadera acompaña la inclinación con la bota y la rodilla ancladas.
		var ajuste:=Vector2(-74,24)*peso
		bones.cadera.origin+=ajuste
		for pierna in ["sleg","sleg2"]: joints[pierna][0]+=ajuste
	bones.capa.y.y*=1.-.15*peso
	bones.pelo.origin+=Vector2(-16,7)*peso
	muzzle=giro*muzzle
	shell=giro*shell
	barrel=giro.basis_xform(barrel)
	for brazo in ["sarm","sfar"]:
		for i in 3: joints[brazo][i]=giro*joints[brazo][i]

func caminante(t:float, id_z:int, z_stride:float, quieto:bool, golpe:float, carga:float, herida:float, muerte:float, corredor:=false, fuerza:=1.):
	var gesto=sin(t*(2.4+.22*(id_z%4))+id_z)
	var wave=sin(z_stride*PI)
	var walk=0. if quieto else 1.
	var load=carga
	var arm_attack=1.-smoothstep(.06,.39,golpe)
	var wound=smoothstep(0,.044,herida)*exp(-herida*7.)*1.6
	# El pecho cede antes que la cabeza. El pie de apoyo sigue en el suelo.
	var latigo:=0.
	var ceder:=0.
	if en_frente:
		wound=fuerza*smoothstep(0.,.052,herida)*(1.-smoothstep(.06,.245,herida))
		latigo=fuerza*sin(PI*smoothstep(.03,.20,herida))
		ceder=fuerza*sin(PI*smoothstep(.08,.31,herida))
	var death=smoothstep(0,.22,muerte)
	var collapse=smoothstep(.15,.64,muerte)
	var down=smoothstep(.52,.87,muerte)
	var bounce=sin(PI*smoothstep(.87,1.04,muerte))
	var lower=(.18+.13*(id_z%4))*(.5+.5*wave)*(1.-death)
	var carrera=walk*(1.-death) if corredor else 0.
	var avance=149.+13.*(id_z%4)+(53. if corredor else 0.)
	z_hip=Vector2(-43*arm_attack+22*load+13*wound,507+10*cos(z_stride*TAU)*walk+29*lower+11*arm_attack+4*sin(4*t))
	if en_frente:
		avance+=clampf((fuerza-1.)*86.,-26.,51.)
		z_hip+=Vector2(7.*wound,29.*ceder)
	z_hip.y+=carrera*(22.+13.*cos(z_stride*TAU))
	z_hip=z_hip.lerp(Vector2(28,496),death).lerp(Vector2(avance*.72,633),collapse).lerp(Vector2(avance,654-13*bounce),down)
	var lean=(.055*gesto+.045*((id_z%5)-2)+.11*wave*walk-.27*lower+.49*wound+.17*load-.26*arm_attack)*(1.-death)+.34*death+.48*collapse+1.21*down-.15*bounce
	lean-=.52*carrera
	lean-=.18*ceder*(1.-death)
	var torso=rig(Vector2(193,163),z_hip,lean,1.64)
	bones.torax=torso
	bones.camisa=rig(Vector2(190,72),torso*Vector2(190,72),lean+.04*sin(t*7.)*(1.-down),1.64)
	var neck=torso*Vector2(166,60)
	var turn=lean-.1+.12*sin(t*4.7)*(1.-down)+.38*wound+.15*arm_attack+.19*lower+.10*down
	turn+=.31*carrera
	if en_frente: turn+=.31*latigo-.22*wound-.18*ceder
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
		# Apoyo breve, talón hacia atrás y rodilla alta en la recuperación.
		if corredor:
			var apoyo=smoothstep(.0,.32,u)
			var vuelo=smoothstep(.32,1.,u)
			var talon=Vector2(-83+166*apoyo-166*vuelo+57*lift,696-126*sin(PI*vuelo))
			ankle=ankle.lerp(talon,carrera)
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
		tip-=.82*carrera*lift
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
		hand=hand.lerp(start+Vector2(-54+104*swing,47+58*swing),carrera)
		if en_frente:
			# La mano queda rezagada y cae cuando el torso recupera el equilibrio.
			hand+=Vector2(-28.,14.)*wound+Vector2(67.,-33. if near else 32.)*latigo+Vector2(-7.,41.)*ceder
			hand=start+(hand-start).limit_length(191.)
		else: hand+=Vector2(55,-34)*wound
		if not near:
			hand=hand.lerp(start+Vector2(-107,65),death)
			hand=hand.lerp(Vector2(avance-28,637),down)
		var elbow=bend(start,hand,95,89,-1.)
		if near:
			var flail=smoothstep(.02,.38,muerte)
			if en_frente and id_z%2==0: flail*=.63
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

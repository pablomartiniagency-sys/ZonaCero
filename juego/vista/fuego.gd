extends RefCounted
## Efectos del frente. Solo el paso del combate mueve el dibujo, incluso tras pausar.
const AMBAR=Color("ffb64f")
const HIELO=Color("7cdfff")
const MENTA=Color("77ffad")
const LUZ=Color("fffae4")

static func tono(e:Dictionary)->Color:
	return MENTA if e.get("exploradora",false) else HIELO if e.carabina else AMBAR

static func estela(c:CanvasItem,desde:Vector2,hasta:Vector2,tinta:Color,alfa:=1.):
	var v:=hasta-desde
	if v.length_squared()<1.: return
	var n:=v.normalized().orthogonal()
	c.draw_line(desde,hasta,Color(tinta,.19*alfa),8.,true)
	c.draw_colored_polygon(PackedVector2Array([desde,hasta+n*2.2,hasta-n*2.2]),Color(tinta,alfa))
	c.draw_line(desde.lerp(hasta,.63),hasta,Color(LUZ,alfa),3.,true)

static func boca(c:CanvasItem,a:Dictionary,id:int,reducido:bool):
	var t:float=a.tiro
	var largo:bool=a.rifle or a.clase!=0
	var duracion:=.093 if largo else .071
	if t>=duracion: return
	var brillo:=1.-smoothstep(.012,duracion,t)
	var tinta:=MENTA if a.clase else HIELO if largo else AMBAR
	var punto:Vector2=a.boca-a.rayo*(6.3*a.cierre)
	var dir:Vector2=a.rayo
	if reducido:
		c.draw_line(punto,punto+dir*22,Color(tinta,.65*brillo),6.)
		return
	var k:float=brillo*(1. if largo else .81)
	for i in 5:
		c.draw_circle(punto+dir*10.,(66.-10.*i)*k,Color(1.,.51,.13,.078*brillo))
	# Llama corta y abierta en pistola. El apagallamas de la Carabina divide el chorro.
	var alas:=PackedVector2Array([Vector2.ZERO,Vector2(12,-7),Vector2(15,-24),Vector2(24,-9),
		Vector2(51,-16),Vector2(36,-4),Vector2(70,0),Vector2(31,6),Vector2(40,18),Vector2(14,9)])
	if largo:
		alas=PackedVector2Array([Vector2.ZERO,Vector2(6,-6),Vector2(13,-6),Vector2(19,-16),
			Vector2(21,-8),Vector2(31,-10),Vector2(29,-5),Vector2(51,-6),Vector2(46,-3),
			Vector2(86,0),Vector2(38,4),Vector2(51,9),Vector2(26,7),Vector2(17,12),
			Vector2(14,8),Vector2(7,7)])
	var escala:=Vector2(k*(.88+.08*(id%4)),k*(-1. if id%2 else 1.))
	c.draw_set_transform(punto,dir.angle(),escala)
	c.draw_colored_polygon(alas,tinta)
	c.draw_set_transform(punto,dir.angle(),escala*Vector2(.72,.5))
	c.draw_colored_polygon(alas,LUZ)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

static func residuos(c:CanvasItem,e:Dictionary,t:float):
	# Vaina expulsada desde el cierre, independiente del siguiente disparo.
	var u:=t-.027
	if u>=0.:
		var v:=Vector2(75.+e.id%5*15.,-264.-e.id%3*17.)
		var altura:float=e.piso-e.casquillo.y
		var fin:=(-v.y+sqrt(maxf(0.,v.y*v.y+3800.*altura)))/1900.
		var y:=u*(v.y+950.*u)
		if u>fin:
			var rebote:=minf(.126,u-fin)
			y=altura+rebote*(950.*rebote-120.)
		var pos:Vector2=e.casquillo+Vector2(v.x*minf(u,fin+.12),y)
		var alfa:=1.-smoothstep(fin+.08,fin+.19,u)
		c.draw_set_transform(pos,minf(u,fin+.12)*(28.+e.id%7),Vector2(1.24 if e.carabina else 1.,1.))
		c.draw_rect(Rect2(-6,-3,12,6),Color("713a23",alfa))
		c.draw_rect(Rect2(-5,-2,10,3),Color("ffcd64",alfa))
		c.draw_rect(Rect2(3,-3,2,6),Color("fff1a7",alfa))
		c.draw_set_transform_matrix(Transform2D.IDENTITY)
	if t>.49: return
	for j in 4:
		var p:Vector2=e.salida+e.dir*(6.+j*5.+t*48.)-Vector2(18.*t*t,(30.+j*14.)*t)
		p.x+=sin(j+e.id+6.*t)*t*19.
		c.draw_circle(p,3.+t*(22.+j*4.),Color(.83,.88,.92,.13*(1.-t/.49)))

static func impacto(c:CanvasItem,e:Dictionary,t:float,reducido:bool):
	var centro:Vector2=e.centro
	var dir:Vector2=e.dir
	var tinta:=tono(e)
	var golpe:=1.-smoothstep(.024,.108,t)
	if golpe>0.:
		estela(c,centro-dir*minf(e.recorrido,62.)*golpe,centro,tinta,golpe)
		c.draw_circle(centro,5.+golpe*6.,Color(LUZ,golpe*(.52 if reducido else .92)))
	if reducido: return
	var u:=t/.34
	var mortal:bool=e.get("mortal",false)
	var n:=dir.orthogonal()
	if golpe>0.:
		for lado in [-1,1]:
			var punta:Vector2=centro+(n*lado*17.+dir*(27. if mortal else 14.))*golpe
			c.draw_colored_polygon(PackedVector2Array([centro-dir*3.,centro+n*lado*5.,punta]),Color(tinta,golpe))
	if e.get("exploradora",false) and e.get("corredor",false):
		c.draw_arc(centro,20+40*u,0.,TAU,24,Color(tinta,1.-u),4.)
	# Chispas del proyectil: en blancos duros (jefes/corredores) salen chispas metálicas;
	# en caminantes regulares las gotas arteriales las dibuja sangre.gd en pixel art coherente.
	if t<.015: return
	var duros:bool=e.get("lider",false) or e.get("corredor",false)
	var n_part:=12 if (duros and mortal) else 7 if duros else 4
	for j in n_part:
		var semilla:int=31*e.id+e.bala*17+j*53
		var v:=Vector2(66.+semilla%241,-196.+(semilla*7)%310)
		if j%4==0: v.x*=-.48
		var velocidad:Vector2=(dir*v.x+n*v.y)*e.fuerza
		var pos:=centro+velocidad*t+Vector2(0,535.*t*t)
		var color:=tinta if (duros or j%2==0) else LUZ
		var cola:=(velocidad+Vector2(0,1070.*t)).normalized()*minf(velocidad.length()*t,2.+(1.-u)*6.)
		c.draw_line(pos-cola,pos,Color(color,1.-u*u),2.,true)

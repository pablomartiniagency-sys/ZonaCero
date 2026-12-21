extends RefCounted
## Remate de sacos en coordenadas del tirador. Se dibuja delante de las piernas.
const BORDE=Color("211d21")
const SOMBRA=Color("594332")
const LONA=Color("998054")
const LUZ=Color("e5bc7b")
const REFLEJO=Color("ffe3a3")

static func _lona(c:CanvasItem,tono:float):
	c.draw_rect(Rect2(-13,-2,26,4),BORDE)
	c.draw_rect(Rect2(-11,-4,23,8),BORDE)
	c.draw_rect(Rect2(-8,-5,17,10),BORDE)
	c.draw_rect(Rect2(-11,-2,22,5),SOMBRA)
	c.draw_rect(Rect2(-10,-3,21,5),LONA.darkened(tono))
	c.draw_rect(Rect2(-8,-4,16,7),LONA.darkened(tono))
	c.draw_rect(Rect2(-9,-4,15,1.3),LUZ.darkened(tono))
	c.draw_rect(Rect2(-8,2,15,1),SOMBRA)
	c.draw_rect(Rect2(-10,1,4,1),SOMBRA)
	for i in 4: c.draw_rect(Rect2(-7+i*4,1,2,.55),SOMBRA)
	c.draw_rect(Rect2(-6,-3,1,3),LUZ)
	c.draw_rect(Rect2(8,-2,1.5,4),SOMBRA)
	c.draw_rect(Rect2(10,-1,3,1),LUZ)
	c.draw_rect(Rect2(-12,-2,2,2),LUZ)
	c.draw_rect(Rect2(-8,-4,5,1),REFLEJO.darkened(tono))

static func pintar(c:CanvasItem,x:float,y:float,altura:float,ancho:float,integridad:float):
	# El saco superior sostiene el guardamanos. El zócalo cede con el tramo.
	if integridad<=0.: return
	var filas:=clampi(roundi(altura/7.),3,5)
	var k:=altura/filas
	for i in filas:
		var escalon:=i%2
		var m:=maxf(0.,1.-integridad*2.)*sin(i*4.3)
		var base:=Transform2D(0.,Vector2(ancho/30.,k/7.),0.,Vector2(x,y-(i+.55)*k))
		for j in (1 if i==filas-1 else 2):
			var centro:=0. if i==filas-1 else (-8.+j*16.+escalon*2.)
			var largo:=28. if i==filas-1 else 20.+2.*escalon
			c.draw_set_transform_matrix(base*Transform2D((.08+m*.17)*(-1 if (i+j)%2 else 1),Vector2(centro+3*m,0)).scaled_local(Vector2(largo/26.,1.)))
			_lona(c,.055*((i+j)%4))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

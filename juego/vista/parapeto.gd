extends RefCounted
## Una pieza por tramo, anclada por la base incluso al perder altura.
const ATLAS=preload("res://arte/parapetos.png")
enum { MADERA, ACERO, ABOLLADO, ASTILLADO, RESTOS, BRECHA }
const PIEZAS=[
	Rect2(17,100,482,365),Rect2(528,100,482,365),Rect2(1035,100,482,365),
	Rect2(17,597,486,366),Rect2(528,725,478,238),Rect2(1027,822,500,141)
]

static func estado(salud:float,reforzado:bool)->int:
	if salud<=0.: return BRECHA
	if salud<=.30: return RESTOS
	if salud<=.65: return ABOLLADO if reforzado else ASTILLADO
	return ACERO if reforzado else MADERA

static func pintar(c:CanvasItem,pie:Vector2,tam:Vector2,salud:float,reforzado:bool,golpe:=0.)->float:
	var id:=estado(salud,reforzado)
	var region:Rect2=PIEZAS[id]
	var alto:=roundf(tam.y*region.size.y/365.)
	var origen:=pie-Vector2(tam.x*.5,alto)
	var destino:=Rect2(origen,Vector2(tam.x,alto))
	var luz:=Color.WHITE.lerp(Color(1.65,1.24,1.10),golpe)
	c.draw_texture_rect_region(ATLAS,destino,region,luz)
	return alto

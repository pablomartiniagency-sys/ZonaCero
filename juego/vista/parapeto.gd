extends RefCounted
## Una pieza por tramo, anclada por la base incluso al perder altura.
## D06: cuatro eras de fortificación en pixel art (Refugio -> Puesto avanzado -> Operaciones -> Mando),
## cada una con sus propios estados de daño separados del nivel construido.
const ATLAS=preload("res://arte/parapetos.png")
const ATLAS_OP=preload("res://arte/parapeto_operaciones.png")
const ATLAS_MANDO=preload("res://arte/parapeto_mando.png")
enum { MADERA, ACERO, ABOLLADO, ASTILLADO, RESTOS, BRECHA }
const PIEZAS=[
	Rect2(17,100,482,365),Rect2(528,100,482,365),Rect2(1035,100,482,365),
	Rect2(17,597,486,366),Rect2(528,725,478,238),Rect2(1027,822,500,141)
]
const PIEZAS_OP=[
	Rect2(25,24,462,356),Rect2(536,23,464,357),
	Rect2(14,426,484,338),Rect2(518,573,500,191)
]
const PIEZAS_MANDO=[
	Rect2(15,91,482,289),Rect2(527,90,482,290),
	Rect2(15,512,482,252),Rect2(518,584,500,180)
]

static func estado(salud:float,reforzado:bool)->int:
	if salud<=0.: return BRECHA
	if salud<=.30: return RESTOS
	if salud<=.65: return ABOLLADO if reforzado else ASTILLADO
	return ACERO if reforzado else MADERA

static func _indice_4(salud:float)->int:
	if salud<=0.: return 3
	if salud<=.30: return 2
	if salud<=.65: return 1
	return 0

static func pintar(c:CanvasItem,pie:Vector2,tam:Vector2,salud:float,reforzado:bool,golpe:=0.)->float:
	return pintar_era(c,pie,tam,salud,reforzado,0,golpe)

static func pintar_era(c:CanvasItem,pie:Vector2,tam:Vector2,salud:float,reforzado:bool,nivel_era:int=0,golpe:=0.)->float:
	var luz:=Color.WHITE.lerp(Color(1.65,1.24,1.10),golpe)
	if nivel_era>=2:
		var tex:Texture2D=ATLAS_MANDO if nivel_era>=3 else ATLAS_OP
		var tabla:Array=PIEZAS_MANDO if nivel_era>=3 else PIEZAS_OP
		var ref_h:float=289. if nivel_era>=3 else 356.
		var region:Rect2=tabla[_indice_4(salud)]
		var alto:=roundf(tam.y*region.size.y/ref_h)
		var origen:=pie-Vector2(tam.x*.5,alto)
		c.draw_texture_rect_region(tex,Rect2(origen,Vector2(tam.x,alto)),region,luz)
		return alto
	var id:=estado(salud,reforzado or nivel_era==1)
	var region_b:Rect2=PIEZAS[id]
	var alto_b:=roundf(tam.y*region_b.size.y/365.)
	var origen_b:=pie-Vector2(tam.x*.5,alto_b)
	c.draw_texture_rect_region(ATLAS,Rect2(origen_b,Vector2(tam.x,alto_b)),region_b,luz)
	return alto_b

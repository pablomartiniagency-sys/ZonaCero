extends RefCounted
## Nombres del equipo y retratos. Se conserva el mismo recorte de la cara que en combate.
const Brigada=preload("res://vista/recortes.gd")
const NOMBRES := {
	"pulso":"Muñequera de tiro", "fusil":"Carabina con mira", "ritmo":"Brazal de cadencia",
	"blindaje":"Chaleco y cinturón", "bastion":"Mochila blindada", "placas":"Hombrera y rodilleras",
	"punta":"Cartuchera de muslo", "letal":"Caja de munición", "tungsteno":"Cañón reforzado",
	"centinela":"Casco, visor y capa"
}

static func retrato(lienzo:CanvasItem,rect:Rect2,casco:=false,tinta:=Color.WHITE):
	Brigada.preparar()
	var piezas:Dictionary=Brigada.mallas[0]
	var escala=rect.size.x/(134. if casco else 142.)
	var centro=rect.position+rect.size*Vector2(.5,.85 if casco else .72)
	var tr=Transform2D(0.,Vector2.ONE*escala,0.,centro)
	var colores=PackedColorArray([tinta])
	for id in (["casco"] if casco else ["cara","cuello"]):
		var m:Array=piezas[id]
		lienzo.draw_polygon(tr*m[0],colores,m[1],Brigada.ATLAS[0])

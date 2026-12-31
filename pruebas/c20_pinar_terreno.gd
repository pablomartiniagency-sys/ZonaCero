extends RefCounted
## Encuadre del campo abierto. El eje y se expresa en unidades de simulación.
const FONDOS := [
	preload("res://arte/biblioteca/fondos/el_pinar_campo.png"),
	preload("res://arte/biblioteca/fondos/piedralba_campo.png")
]
const PUNTALES := [
	preload("res://arte/biblioteca/barricadas/puntal_entero.png"),
	preload("res://arte/biblioteca/barricadas/puntal_danado.png"),
	preload("res://arte/biblioteca/barricadas/puntal_roto.png")
]
const TABLONES := [
	preload("res://arte/biblioteca/barricadas/muro_entero.png"),
	preload("res://arte/biblioteca/barricadas/muro_danado.png"),
	preload("res://arte/biblioteca/barricadas/muro_roto.png")
]
const CENTRO := Vector2(770,680)
const ESCALA := .82
const PIVOTE := Vector2(144,572)
const CARPETA := "res://../taller/c204_arte/"
var camioneta: Texture2D
var sacos: Array[Texture2D] = []

func _init() -> void:
	camioneta = ilustracion("camioneta_1",Vector2i(1024,640))
	for estado in ["entero","danado","roto"]:
		var tramo := ilustracion("sacos_"+estado,Vector2i(256,256))
		if tramo == null:
			sacos.clear()
			break
		sacos.append(tramo)

static func ilustracion(nombre: String, tam: Vector2i) -> Texture2D:
	var ruta := ProjectSettings.globalize_path(CARPETA+nombre+".png")
	if not FileAccess.file_exists(ruta): return null
	var img := Image.load_from_file(ruta)
	if img == null or img.get_size()!=tam or img.detect_alpha()==Image.ALPHA_NONE or img.get_used_rect().has_area()==false:
		push_warning("Revisar tamaño y transparencia de "+nombre)
		return null
	return ImageTexture.create_from_image(img)

func dibujar(n: Node2D,zona: int,fortines: Texture2D) -> void:
	# Horizonte completo sobre el límite de colisión, arcén bajo los pies.
	var tex: Texture2D = FONDOS[zona-1]
	var borde := 390 if zona==1 else 406
	n.draw_texture_rect_region(tex,Rect2(-210,200,1960,210),Rect2(0,0,1920,borde))
	n.draw_texture_rect_region(tex,Rect2(-210,410,1960,820),Rect2(0,borde,1920,1080-borde))
	if camioneta:
		n.draw_texture_rect(camioneta,Rect2(PIVOTE-Vector2(768,200)*.42,Vector2(1024,640)*.42),false)
	else:
		n.draw_texture_rect_region(fortines,Rect2(-182,366,415,415),Rect2(0,0,627,627))

func defensas(n: Node2D, campo: RefCounted) -> void:
	var tramos := TABLONES if campo.zona==2 else PUNTALES
	var arena: bool = campo.zona==1 and not sacos.is_empty()
	# Mismo índice que la colisión, incluido el hueco tras romper un tramo.
	for j in range(5,15):
		var hp: int = campo.muro[j]
		var fase := 2 if hp<=0 else (1 if hp<=78 else 0)
		var pie: Vector2 = campo.estacas[j]
		if arena:
			n.draw_texture_rect(sacos[fase],Rect2(pie-Vector2(48,48),Vector2(96,96)),false)
		else:
			var tex: Texture2D = tramos[fase]
			var tam := tex.get_size() * (103. / tex.get_width())
			n.draw_texture_rect(tex,Rect2(pie-Vector2(tam.x*.5,tam.y-25),tam),false)

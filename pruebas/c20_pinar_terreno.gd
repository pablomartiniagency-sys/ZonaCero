extends RefCounted
## Encuadre del campo abierto. El eje y se expresa en unidades de simulación.
const FONDOS := [
	preload("res://arte/biblioteca/fondos/el_pinar_campo.png"),
	preload("res://arte/biblioteca/fondos/piedralba_campo.png"),
	preload("res://arte/biblioteca/fondos/las_eras_campo.png"),
	preload("res://arte/biblioteca/fondos/san_roman_campo.png"),
	preload("res://arte/biblioteca/fondos/valle_verde_campo.png"),
	preload("res://arte/biblioteca/fondos/puerto_viejo_campo.png")
]
const VFX := preload("res://vista/vfx_combate.gd")
const CENTRO := Vector2(702,680)
const ESCALA := .875
const PIVOTE := Vector2(154,565)
const CARPETA := "res://../taller/c204_arte/"
var guardia: Texture2D
var _acechador: Texture2D
var poses: Array[Texture2D] = []
var madera: Array[Texture2D] = []
var metal: Array[Texture2D] = []
var sacos: Array[Texture2D] = []

func _init() -> void:
	_acechador = ilustracion("../lote_arte_nb/minijefes/acechador_acciones",Vector2i(1024,256))
	if _acechador == null:
		_acechador = preload("res://arte/jefes/acechador_acciones.png")
	guardia = ilustracion("propuesta_escuderos/escuderos_4_poses_propuesta",Vector2i(1024,256))
	for pose in ["reposo","agachado","disparo","impacto","escudo_danado","escudo_roto","caida"]:
		poses.append(ilustracion("../c205_arte/escudero_"+pose,Vector2i(256,256)))
	for estado in ["entero","danado","roto"]:
		madera.append(ilustracion("../c205_arte/madera_"+estado,Vector2i(256,256)))
		metal.append(ilustracion("../c205_arte/madera_metal_"+estado,Vector2i(256,256)))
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

func dibujar(n: Node2D,zona: int) -> void:
	# Horizonte completo sobre el límite de colisión, arcén bajo los pies.
	var tex: Texture2D = FONDOS[zona-1]
	var borde := 390 if zona==1 else 406
	n.draw_texture_rect_region(tex,Rect2(-218,227,1968,183),Rect2(0,0,1920,borde))
	n.draw_texture_rect_region(tex,Rect2(-218,410,1968,820),Rect2(0,borde,1920,1080-borde))

func _pose(n: Node2D, pie: Vector2, indice: int, tinta: Color) -> void:
	# Las cuatro celdas de Gemini están alineadas al pie en y=244.
	var escala := .88
	var destino := Rect2(pie-Vector2(128,244)*escala,Vector2(256,256)*escala)
	n.draw_texture_rect_region(_acechador,destino,Rect2(256*indice,0,256,256),tinta)

func acechador(n: Node2D, campo: RefCounted, pie: Vector2, tinta: Color) -> void:
	var pose := 0
	if campo.cargando or campo.paso-campo.ataque[campo.JEFE]<10:
		pose = 2
	elif campo.aviso_carga>0 or campo.retirada!=Vector2.ZERO:
		pose = 1
	else:
		pie.y -= absf(sin(campo.paso*.16))*4.
	_pose(n,pie,pose,tinta)

func caida_acechador(n: Node2D, golpe: Dictionary, t: float) -> void:
	var pie: Vector2 = golpe.p + golpe.vuelo*ease(clampf(t,0.,1.),.3)
	var pose := 1 if t<.24 else 3
	_pose(n,pie,pose,Color.WHITE)

func escudero(n: Node2D, campo: RefCounted, j: int, p: Vector2) -> void:
	var edad: int = campo.paso-campo.tiro_escudero[j]
	var impacto: int = campo.paso-campo.golpe_escudero[j]
	var pose := 2 if edad<14 else (3 if impacto<15 else (1 if j%3==0 else 0))
	var pie := p+Vector2(-20,25)
	var tam := Vector2(143,143)
	if campo.vida_escudero[j]==0: pose=6
	elif campo.muro[j]<=120: pose=5
	elif edad>=14 and impacto>=15 and campo.muro[j]*2<campo.maximo_muro(j)+120: pose=4
	n.draw_texture_rect(poses[pose],Rect2(pie-Vector2(72,134),tam),false)
	if pose==6: return
	if edad<4:
		var boca := pie+Vector2(38,-90)
		VFX.fogonazo(n,boca,0,46.)
		n.draw_line(boca,campo.blanco_escudero[j]-Vector2(0,48),Color(1.,.83,.5,1.-edad*.25),1.6)

func defensas(n: Node2D, campo: RefCounted) -> void:
	var tramos := metal if campo.nivel_defensa==3 else madera
	var arena: bool = campo.nivel_defensa==1 and not sacos.is_empty()
	# Mismo índice que la colisión, incluido el hueco tras romper un tramo.
	for j in range(5,15):
		var hp: int = campo.muro[j]
		var fase := 2 if hp<=0 else (1 if hp*2<=campo.maximo_muro(j) else 0)
		var pie: Vector2 = campo.estacas[j]
		if campo.vida_escudero[j]>=0:
			escudero(n,campo,j,pie)
			continue
		var direccion: Vector2 = campo.estacas[mini(j+1,14)]-campo.estacas[maxi(j-1,5)]
		n.draw_set_transform(pie,direccion.angle()-PI*.5)
		if arena:
			n.draw_texture_rect(sacos[fase],Rect2(-78,-40,156,80),false)
		else:
			var tex: Texture2D = tramos[fase]
			n.draw_texture_rect(tex,Rect2(-66,-41,132,82),false)
		n.draw_set_transform(Vector2.ZERO)

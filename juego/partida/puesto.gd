extends Node2D
## Las tres secciones proyectan la misma línea del motor en perspectiva.
const Parapeto=preload("res://vista/parapeto.gd")
var _reforzado:=false
var _vida: Array = []
var _maximo: int
var _frente: Array = []
var _golpes := [-1000,-1000,-1000]
@onready var _vista:=get_node_or_null("../Frente") as Frente
var _reloj := 0.
var _fin := false
var _tiempo := 0.
var _banderin := Node2D.new()
const Frente := preload("res://vista/frente.gd")

func actualizar(estado: Dictionary, eventos: Array) -> void:
	if estado.paso == 0:
		_golpes.fill(-1000)
		_tiempo = 0.
	_fin = estado.estado in ["derrota","despejado"]
	if not _fin or _reloj < estado.paso: _reloj = estado.paso
	for e in eventos:
		if e.tipo == "golpe_muro": _golpes[e.tramo] = e.paso
	var reforzado:bool="sacos" in estado.get("talentos",[])
	if _vida != estado.tramos or estado.paso == 0 or _maximo != estado.resistencia or _reforzado != reforzado or _frente != estado.frente:
		_frente = estado.frente
		_maximo = estado.resistencia
		_reforzado = reforzado
		_vida = estado.tramos
		queue_redraw()

func _centro(i: int) -> Vector2:
	return Vector2(roundf(Frente.BOCA.x + _frente[i]*Frente.ESCALA) - 96, 603+22*i)


func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_banderin.draw.connect(_tela)
	_banderin.position = Vector2(-40,-145)
	add_child(_banderin)

func _process(delta: float) -> void:
	if _fin: _reloj += delta*60.
	if _reloj - _golpes.max() < 49: queue_redraw()
	var fase := int(_tiempo*9.)
	_tiempo += delta
	if fase != int(_tiempo*9.): _banderin.queue_redraw()

func _tela() -> void:
	# Banderín sujeto por el borde derecho. Los pliegues avanzan hacia la punta.
	for i in 36:
		var ondula := sin(i*.21 - _tiempo*4.)
		var x := 406-i*2
		var y := 508+2*roundi(ondula*i*.12+i*.1)
		var alto := 38-maxi(0, i-20)*2
		var sombra := .15*(1.-ondula)
		_banderin.draw_rect(Rect2(x,y,2,alto),Color("802c2c"))
		_banderin.draw_rect(Rect2(x,y,2,alto-6),Color("df4934").darkened(sombra))
		_banderin.draw_rect(Rect2(x,y,2,2),Color("ff9860"))
		if i >= 7 and i <= 19:
			_banderin.draw_rect(Rect2(x,y+8+absi(i-13)*2,2,6),Color("ffdf99").darkened(sombra))

func _draw() -> void:
	for i in 180:
		var x := (i*137)%1600
		var y := 585+(i*i*73+i*19)%84
		draw_rect(Rect2(x,y,3+i%15,2+i%3),Color("ffca7e22") if i%3 else Color("000a1555"))
	if _vida.is_empty(): return
	draw_rect(Rect2(364,348,12,256),Color("211d21"))
	draw_rect(Rect2(366,350,7,251),Color("855536"))
	draw_rect(Rect2(366,350,3,249),Color("e39c4c"))
	for y in [362,393,481]:
		draw_rect(Rect2(362,y,15,7),Color("433535"))
		draw_rect(Rect2(362,y,14,3),Color("d4ae77"))
	# Los pies se solapan un poco en perspectiva y comparten la sombra.
	for i in _vida.size():
		draw_set_transform(_centro(i),0.,Vector2(1.,.15))
		draw_circle(Vector2.ZERO,69,Color("080b1888"))
		draw_circle(Vector2.ZERO,57,Color("060915bb"))
	for i in _vida.size(): _tramo(i)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _tramo(i: int) -> void:
	var centro := _centro(i)
	var edad := clampf((_reloj-_golpes[i])/60.,0.,.78)
	var salud: float = float(_vida[i])/_maximo
	var reducido:=_vista!=null and _vista.reducido
	var golpe := 0. if reducido else maxf(0.,1.-edad*6.)
	var tam:=Vector2(121+3*i,87+3*i)
	draw_set_transform(centro-Vector2(6,2)*golpe)
	var alto:=Parapeto.pintar(self,Vector2.ZERO,tam,salud,_reforzado,golpe)
	if salud>.30:
		var y:float=roundf(-alto*.54)
		# Números pintados en la traviesa. Solo se muestra la barra al recibir daño.
		var rotulo:="%02d" % (i+1)
		draw_string_outline(Frente.TITULO,Vector2(-19,y+8),rotulo,HORIZONTAL_ALIGNMENT_CENTER,38,28,5,Color("1a1418"))
		draw_string(Frente.TITULO,Vector2(-19,y+8),rotulo,HORIZONTAL_ALIGNMENT_CENTER,38,28,Color("fff0c8"))
	if salud>0. and salud<1.:
		var color:=Color("86e5b7") if salud>.6 else Color("ffc24e") if salud>.3 else Color("ff6755")
		draw_rect(Rect2(-39,-alto-12,78,9),Color("0c1421"))
		draw_rect(Rect2(-37,-alto-10,74*salud,5),color)
	if edad < .65 and not reducido:
		_impacto(edad/.65,alto,salud)

func _impacto(t:float,alto:float,salud:float) -> void:
	var metal:=_reforzado and salud>.30
	var altura:=alto*.77 if salud>0. else 58.
	for j in (15 if salud<=0. else 7):
		var v:=Vector2((j*59)%150-107,-62-(j*41)%114)
		var pos:=Vector2(34,-altura)+v*t+Vector2(0,218*t*t)
		if pos.y>0.: continue
		var brillo:=1.-t
		if metal:
			var cola:Vector2=(v+Vector2(0,436*t)).normalized()*(5.+11.*brillo)
			draw_line(pos-cola,pos,Color(1.,.51,.08,brillo),3.)
			draw_line(pos-cola*.55,pos,Color(1.,.94,.69,brillo),1.6)
		else:
			var astilla:=Vector2.from_angle(j+t*(5+j%4))*(5.+j%7)
			draw_line(pos-astilla,pos,Color(.28,.11,.08,brillo),4.)
			draw_line(pos-astilla*.85,pos,Color(.99,.69,.32,brillo),2.)

extends Node2D
## Las tres secciones bloquean los tres carriles en perspectiva 2.5D (01 fondo → 02 centro → 03 primer plano).
const Parapeto=preload("res://vista/parapeto.gd")
const CENTROS := [Vector2(486., 556.), Vector2(442., 618.), Vector2(394., 684.)]
const TAMANOS := [Vector2(124., 92.), Vector2(142., 104.), Vector2(160., 116.)]
var _reforzado:=false
var _nivel_era := 0
var _color_era := Color("d99b52")
var _vida: Array = []
var _maximo: int
var _frente: Array = []
var _golpes := [-1000,-1000,-1000]
@onready var _vista:=get_node_or_null("../Frente") as Frente
var _reloj := 0.
var _fin := false
const Frente := preload("res://vista/frente.gd")

func actualizar(estado: Dictionary, eventos: Array) -> void:
	if _golpes.size() != estado.tramos.size():
		_golpes.resize(estado.tramos.size())
		_golpes.fill(-1000)
	if estado.paso == 0:
		_golpes.fill(-1000)
	_fin = estado.estado in ["derrota","despejado"]
	if not _fin or _reloj < estado.paso: _reloj = estado.paso
	for e in eventos:
		if e.tipo == "golpe_muro" and int(e.tramo) >= 0 and int(e.tramo) < _golpes.size():
			_golpes[int(e.tramo)] = e.paso
	var reforzado:bool="sacos" in estado.get("talentos",[])
	if _vida != estado.tramos or estado.paso == 0 or _maximo != estado.resistencia or _reforzado != reforzado or _frente != estado.frente:
		_frente = estado.frente
		_maximo = estado.resistencia
		_reforzado = reforzado
		_vida = estado.tramos
		queue_redraw()

func _centro(i: int) -> Vector2:
	var n := _vida.size()
	if n <= 3:
		return CENTROS[clampi(i, 0, 2)]
	# En 2, 3 y 4 carriles (4, 6 y 8 tramos) cada carril tiene su propia línea de cobertura horizontal limpia
	var n_car := 2 if n <= 4 else (3 if n <= 6 else 4)
	var car := clampi(floori(float(i) / 2.0), 0, n_car - 1)
	var sub := i % 2
	var ys: Array = [586., 676.] if n_car == 2 else ([558., 636., 714.] if n_car == 3 else [532., 592., 652., 712.])
	return Vector2(416. + float(sub) * 44., float(ys[car]) + (float(sub) - 0.5) * 8.)

func _tam(i:int)->Vector2:
	var n := _vida.size()
	if n <= 3:
		return TAMANOS[clampi(i, 0, 2)]
	var k := 0.58 if n <= 4 else (0.50 if n <= 6 else 0.44)
	return Vector2(138. * k, 96. * k)

func activo() -> bool:
	return not _vida.is_empty()

func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	if _fin: _reloj += delta*60.
	if _reloj - _golpes.max() < 49:
		queue_redraw()
		if _vista != null and _vista.has_method("refrescar_muro"):
			_vista.refrescar_muro()

func _draw() -> void:
	# En modo campaña, las barricadas y sus sombras se dibujan ordenadas por profundidad dentro de Frente.
	if _vista != null and _vista.has_method("refrescar_muro"):
		return
	for i in 160:
		var x := (i*137)%1600
		var y := 516+(i*i*73+i*19)%172
		draw_rect(Rect2(x,y,3+i%12,2+i%3),Color("ffca7e1c") if i%3 else Color("000a1540"))
	if _vida.is_empty(): return
	for i in _vida.size():
		draw_set_transform(_centro(i),0.,Vector2(1.06+.14*i,.16))
		draw_circle(Vector2.ZERO,66,Color("080b187a"))
		draw_circle(Vector2.ZERO,52,Color("060915aa"))
	for i in _vida.size(): dibujar_tramo_en(self, i, 0.)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func dibujar_sombras_en(capa: CanvasItem, offset_y: float) -> void:
	if _vida.is_empty(): return
	for i in _vida.size():
		capa.draw_set_transform(_centro(i) + Vector2(0., offset_y), 0., Vector2(1.04 + .14 * i, .16))
		capa.draw_circle(Vector2.ZERO, 64, Color("080b187a"))
		capa.draw_circle(Vector2.ZERO, 50, Color("060915aa"))
	capa.draw_set_transform_matrix(Transform2D.IDENTITY)

func fijar_era(nivel: int, acento: Color) -> void:
	if _nivel_era != nivel or _color_era != acento:
		_nivel_era = nivel
		_color_era = acento
		queue_redraw()
		if _vista != null and _vista.has_method("refrescar_muro"):
			_vista.refrescar_muro()

func dibujar_tramo_en(capa: CanvasItem, i: int, offset_y: float, sangre = null) -> void:
	if i < 0 or i >= _vida.size(): return
	var centro := _centro(i) + Vector2(0., offset_y)
	var edad := clampf((_reloj-_golpes[i])/60.,0.,.78)
	var salud: float = float(_vida[i])/_maximo
	var reducido:=_vista!=null and _vista.reducido
	var golpe := 0. if reducido else maxf(0.,1.-edad*6.)
	var tam:=_tam(i)
	capa.draw_set_transform(centro-Vector2(6,2)*golpe)
	var alto:=Parapeto.pintar_era(capa,Vector2.ZERO,tam,salud,_reforzado,_nivel_era,golpe)
	if sangre != null and not reducido and sangre.has_method("dibujar_en_muro"):
		sangre.dibujar_en_muro(capa, i, alto, salud)
	if salud>.30:
		var y:float=roundf(-alto*.62)
		var rotulo:="%02d" % (i+1)
		var tam_f:=22 + i*2
		capa.draw_string_outline(Frente.TITULO,Vector2(-10,y+8),rotulo,HORIZONTAL_ALIGNMENT_CENTER,38,tam_f,5,Color("1a1418"))
		capa.draw_string(Frente.TITULO,Vector2(-10,y+8),rotulo,HORIZONTAL_ALIGNMENT_CENTER,38,tam_f,Color("fff0c8"))
	if salud>0. and salud<1.:
		var color:=Color("86e5b7") if salud>.6 else Color("ffc24e") if salud>.3 else Color("ff6755")
		var barra:=roundf(-alto*.62)+15. if salud>.30 else -alto+14.
		var ancho:=62. + i*8.
		capa.draw_rect(Rect2(-ancho*.5+6.,barra,ancho,8),Color("0c1421"))
		capa.draw_rect(Rect2(-ancho*.5+8.,barra+2.,(ancho-4.)*salud,4),color)
	if edad < .65 and not reducido:
		_impacto(capa,edad/.65,alto,salud)
	capa.draw_set_transform_matrix(Transform2D.IDENTITY)

func _impacto(capa: CanvasItem, t:float,alto:float,salud:float) -> void:
	var metal:=(_reforzado or _nivel_era>=1) and salud>.30
	var altura:=alto*.77 if salud>0. else 52.
	for j in (15 if salud<=0. else 7):
		var v:=Vector2((j*59)%150-107,-62-(j*41)%114)
		var pos:=Vector2(34,-altura)+v*t+Vector2(0,218*t*t)
		if pos.y>0.: continue
		var brillo:=1.-t
		if metal:
			var cola:Vector2=(v+Vector2(0,436*t)).normalized()*(5.+11.*brillo)
			capa.draw_line(pos-cola,pos,Color(1.,.51,.08,brillo),3.)
			capa.draw_line(pos-cola*.55,pos,Color(1.,.94,.69,brillo),1.6)
		else:
			var astilla:=Vector2.from_angle(j+t*(5+j%4))*(5.+j%7)
			capa.draw_line(pos-astilla,pos,Color(.28,.11,.08,brillo),4.)
			capa.draw_line(pos-astilla*.85,pos,Color(.99,.69,.32,brillo),2.)

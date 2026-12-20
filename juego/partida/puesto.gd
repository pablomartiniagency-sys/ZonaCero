extends Node2D
## Las tres secciones proyectan la misma línea del motor en perspectiva.
var _vida: Array = []
var _maximo: int
var _frente: Array = []
var _golpes := [-1000,-1000,-1000]
var _reloj := 0.
var _fin := false
var _tiempo := 0.
var _banderin := Node2D.new()
const Frente := preload("res://vista/frente.gd")

func actualizar(estado: Dictionary, eventos: Array) -> void:
	if estado.paso == 0:
		_golpes.fill(-1000)
		_tiempo = 0.
		_frente = estado.frente
		_maximo = estado.resistencia
	_fin = estado.estado in ["derrota","despejado"]
	if not _fin or _reloj < estado.paso: _reloj = estado.paso
	for e in eventos:
		if e.tipo == "golpe_muro": _golpes[e.tramo] = e.paso
	_maximo = estado.resistencia
	if _vida != estado.tramos or estado.paso == 0:
		_vida = estado.tramos
		queue_redraw()

func _centro(i: int) -> Vector2:
	return Vector2(roundf(Frente.BOCA.x + _frente[i]*Frente.ESCALA) - 96, 580+34*i)


func _ready() -> void:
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

func _saco(x: int, y: int, brillo: float) -> void:
	var paleta := [Color("211d21"),Color("513934"),Color("876346"),Color("b48b58"),Color("e7ba75")]
	var filas := ["  0000000000000000  "," 014444443333333310 ","01233333333333222210","02333223322222222210","01222222222222211110"," 011111111111111100 ","  0000000000000000  "]
	for j in filas.size():
		for i in filas[j].length():
			var valor: String = filas[j][i]
			if valor == " ": continue
			var c: Color = paleta[int(valor)]
			draw_rect(Rect2(x+4*i,y+4*j,4,4),c.darkened(brillo))
	# Lona, pliegues y costuras.
	for i in 46:
		var u := (x+7*i)%32
		var v := (13*i+y+u)%8
		draw_rect(Rect2(x+8+u*2,y+5+v*2,2+i%4,2),Color("ffd78545") if i%2 else Color("311e2345"))
	for u in [15,61]:
		draw_rect(Rect2(x+u,y+4,4,19),Color("42333199"))
		draw_rect(Rect2(x+u+4,y+4,2,15),Color("edd49377"))
	draw_rect(Rect2(x+12,y+4,42,2),Color("ffdd9177"))

func _draw() -> void:
	for i in 180:
		var x := (i*137)%1600
		var y := 585+(i*i*73+i*19)%84
		draw_rect(Rect2(x,y,3+i%15,2+i%3),Color("ffca7e22") if i%3 else Color("000a1555"))
	if _vida.is_empty(): return
	draw_rect(Rect2(364,348,12,230),Color("211d21"))
	draw_rect(Rect2(366,350,7,225),Color("855536"))
	draw_rect(Rect2(366,350,3,223),Color("e39c4c"))
	for y in [362,393,481]:
		draw_rect(Rect2(362,y,15,7),Color("433535"))
		draw_rect(Rect2(362,y,14,3),Color("d4ae77"))
	for i in _vida.size(): _tramo(i)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _tramo(i: int) -> void:
	var centro := _centro(i)
	var edad := clampf((_reloj-_golpes[i])/60.,0.,.78)
	var salud: float = float(_vida[i])/_maximo
	var capas := ceili(salud*4)
	var alto := 23*capas
	var golpe := maxf(0.,1.-edad*6.)
	draw_set_transform(centro)
	draw_rect(Rect2(-60,-4,126,12),Color("080f19aa"))
	draw_set_transform(centro-Vector2(7,3)*golpe)
	if capas > 0:
		for j in capas:
			for k in 2:
				draw_set_transform(centro+Vector2(-53+k*51+(j%2)*5,-23*(j+1))-Vector2(7,3)*golpe,0.,Vector2(.68,.92))
				_saco(0,0,(1.-salud)*.38+.04*k)
		draw_set_transform(centro-Vector2(7,3)*golpe)
		for x in [-50,35]:
			draw_rect(Rect2(x,-alto-9,15,alto+12),Color("281b21"))
			draw_rect(Rect2(x+2,-alto-6,10,alto+7),Color("79472e"))
			draw_rect(Rect2(x+2,-alto-6,3,alto+4),Color("d88d4a"))
			for y in [-alto+3,-14]:
				draw_rect(Rect2(x-1,y,17,9),Color("313443"))
				draw_rect(Rect2(x-1,y,17,2),Color("ac9b7c"))
				draw_rect(Rect2(x+5,y+3,4,4),Color("ded1aa"))
		draw_rect(Rect2(-18,-alto*.5-13,36,26),Color("141c29ec"))
		draw_string(Frente.TITULO,Vector2(-18,-alto*.5+8),"%02d" % (i+1),HORIZONTAL_ALIGNMENT_CENTER,36,27,Color("ffe5a7"))
		draw_rect(Rect2(-40,-alto-22,80,11),Color("0c1421"))
		draw_rect(Rect2(-38,-alto-20,76*salud,7),Color("86e5b7") if salud>.6 else Color("ffc24e") if salud>.3 else Color("ff6755"))
	else:
		for j in 9:
			draw_rect(Rect2(-55+j*12,-(j*7%13),16,8),Color("795237") if j%2 else Color("b17a44"))
		draw_line(Vector2(-48,0),Vector2(-33,-21),Color("714631"),12)
		draw_line(Vector2(24,0),Vector2(42,-15),Color("d7944f"),9)
		draw_rect(Rect2(-40,-21,80,5),Color("ff6552"))
	if edad < .76:
		var t := edad/.76
		for j in (20 if capas == 0 else 8):
			var x := 28.+(j*73%162-108)*t
			var y := -alto-30.-(j*39%110+70)*t+195.*t*t
			if y > 0.: continue
			draw_rect(Rect2(roundf(x),roundf(y),5+j%6,4+j%4),Color(Color("ffcb75") if j%2 else Color("b7875d"),1.-t))
		draw_rect(Rect2(-50,-alto-12,101,alto+13),Color(1.,.51,.19,golpe*.48))

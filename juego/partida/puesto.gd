extends Node2D
## El parapeto solo marca el puesto. No concede vida ni absorbe daño.
var _tiempo := 0.
var _banderin := Node2D.new()

func _ready() -> void:
	_banderin.draw.connect(_tela)
	add_child(_banderin)

func _process(delta: float) -> void:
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
	draw_rect(Rect2(404,493,12,143),Color("211d21"))
	draw_rect(Rect2(406,495,7,128),Color("855536"))
	draw_rect(Rect2(406,495,3,121),Color("e39c4c"))
	for y in [507,538,564]:
		draw_rect(Rect2(402,y,15,7),Color("433535"))
		draw_rect(Rect2(402,y,14,3),Color("d4ae77"))
	draw_rect(Rect2(241,642,251,12),Color("080f1999"))
	draw_rect(Rect2(252,646,219,10),Color("080f19cf"))
	for i in 3: _saco(252+i*74,624,i*.065)
	for i in 2: _saco(293+i*74,601,i*.06)
	_saco(335,579,.02)

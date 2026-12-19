extends Node2D
const Iconos := preload("res://partida/iconos.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const MARFIL := Color("fff3db")
const ORO := Color("ffbf54")
const MENTA := Color("84e7bf")
var _monedas := -1
var _bajas := 0
var _total := 0
var _fase := ""
var _cambio := 0
var _tiempo := 0.

func actualizar(estado: Dictionary, total: int, pausa: bool) -> void:
	var fase: String = "pausa" if pausa else estado.estado
	if fase == _fase and estado.monedas == _monedas and estado.bajas == _bajas: return
	if _monedas >= 0 and _monedas != estado.monedas and fase != "preparacion":
		_cambio = estado.monedas - _monedas
		_tiempo = 1.15
	elif fase == "preparacion":
		_tiempo = 0.
	_monedas = estado.monedas
	_bajas = estado.bajas
	_total = total
	_fase = fase
	queue_redraw()

func _process(delta: float) -> void:
	if _tiempo > 0. and _fase != "pausa":
		_tiempo = maxf(0.,_tiempo-delta)
		queue_redraw()

func _draw() -> void:
	if _fase.is_empty(): return
	for i in 48:
		draw_rect(Rect2(0,i*4,1600,4),Color(.018,.04,.07,.98*pow(1.-i/48.,1.22)))
	draw_rect(Rect2(48,31,5,64),ORO)
	draw_string(MONO,Vector2(70,46),"01  /  ALDEAS",HORIZONTAL_ALIGNMENT_LEFT,-1,20,ORO)
	draw_string(TITULO,Vector2(67,96),"El Pinar",HORIZONTAL_ALIGNMENT_LEFT,-1,60,MARFIL)
	draw_string(MONO,Vector2(596,53),"OLEADA  01",HORIZONTAL_ALIGNMENT_LEFT,-1,23,MARFIL)
	draw_string(TITULO,Vector2(781,59),"%d / %d" % [_bajas,_total],HORIZONTAL_ALIGNMENT_RIGHT,118,39,MARFIL)
	draw_rect(Rect2(594,70,308,22),Color("0a1525"))
	var w := 300. / _total
	for i in _total:
		draw_rect(Rect2(599+i*w,75,w-3,12),MENTA if i < _bajas else Color("506173"))
	Iconos.pintar(self,Iconos.MONEDA,Vector2(1046,63),4)
	draw_string(MONO,Vector2(1088,46),"MONEDAS",HORIZONTAL_ALIGNMENT_LEFT,-1,19,ORO)
	draw_string(TITULO,Vector2(1086,96),str(_monedas),HORIZONTAL_ALIGNMENT_LEFT,-1,58,MARFIL)
	if _tiempo > 0.:
		var color := ORO if _cambio < 0 else MENTA
		draw_string(TITULO,Vector2(1152,77+15*_tiempo),"%+d" % _cambio,HORIZONTAL_ALIGNMENT_LEFT,-1,43,Color(color,minf(1.,_tiempo*3.)))
	# La franja inferior conserva la misma posición antes y después de comprar.
	draw_rect(Rect2(0,672,1600,228),Color("0c1724"))
	draw_rect(Rect2(0,672,1600,3),Color("49505a"))
	for lado in [0,1]:
		for i in 14:
			var x := 38.+26.*i
			if lado == 1: x = 1562.-x
			draw_line(Vector2(x,781),Vector2(x-18,818),Color(.52,.63,.74,.15-i*.009),12)
	var texto := "RECLUTA PARA INICIAR LA DEFENSA"
	var tono := ORO
	match _fase:
		"en_curso":
			texto = "DEFENSA EN CURSO"
			tono = MENTA
		"pausa": texto = "EN PAUSA"
		"despejado":
			texto = "OLEADA DESPEJADA"
			tono = MENTA
		"derrota": texto = "DEFENSA PERDIDA"
	var ancho := MONO.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	for lado in [-1,1]:
		var borde: float = 800.+lado*(ancho*.5+22.)
		draw_line(Vector2(borde,699),Vector2(800+lado*343,699),Color(tono,.55),2)
		draw_rect(Rect2(borde-3,696,6,6),tono)
	draw_string(MONO,Vector2(0,706),texto,HORIZONTAL_ALIGNMENT_CENTER,1600,21,tono)

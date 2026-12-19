extends Node2D
const Iconos := preload("res://partida/iconos.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const MARFIL := Color("fff3db")
const ORO := Color("ffbf54")
const MENTA := Color("84e7bf")
const ROJO := Color("ff7966")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
var _tramos: Array = []
var _maximo := 0
var _ultimo := -1
var _modo := ""
var _situacion := ""
var _repeticion := ""
var _espera := 0
var _contactos := 0
var _monedas := -1
var _bajas := 0
var _total := 0
var _fase := ""
var _cambio := 0
var _tiempo := 0.

func actualizar(estado: Dictionary, total: int, pausa: bool, oleada: String, repeticion: String, segundo: int) -> void:
	var fase: String = "pausa" if pausa else estado.estado
	var contactos := 0
	for z in estado.enemigos:
		if not z.objetivo.is_empty(): contactos += 1
	var vidas := PackedStringArray()
	for d in estado.defensores: vidas.append(str(d.vida))
	var situacion := ("Carabina" if estado.mejorada else "Pistola") + "  ·  " + " + ".join(vidas) + " PV"
	var espera := maxi(0,segundo-floori(estado.paso/60.)) if repeticion in ["carabina","refuerzo"] else 0
	if _espera == espera and _repeticion == repeticion and _situacion == situacion and fase == _fase and estado.monedas == _monedas and estado.bajas == _bajas and _total == total and _tramos == estado.tramos and _ultimo == estado.ultimo_golpe and contactos == _contactos: return
	_espera = espera
	_repeticion = repeticion
	_situacion = situacion
	_contactos = contactos
	_ultimo = estado.ultimo_golpe
	_modo = "Asedio" if oleada == "asedio_pinar" else "Patrulla"
	_tramos = estado.tramos
	_maximo = estado.resistencia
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
	_proteccion()
	_parte()
	var texto := "RECLUTA PARA INICIAR LA DEFENSA"
	var tono := ORO
	match _fase:
		"en_curso":
			texto = "DEFENSA EN CURSO"
			tono = MENTA
			if _tramos.has(0):
				texto = "BRECHA EN LA BARRICADA"
				tono = ROJO
		"pausa": texto = "EN PAUSA"
		"despejado":
			texto = "OLEADA DESPEJADA"
			tono = MENTA
		"derrota":
			texto = "DEFENSA PERDIDA"
			tono = ROJO
	if _fase == "en_curso" and _repeticion != "":
		texto = "REPETICIÓN  /  " + str({"base":"SIN COMPRA EXTRA","refuerzo":"DOS VOLUNTARIOS","carabina":"CARABINA"}[_repeticion])
		if _espera > 0: texto += " EN %d s" % _espera
	var ancho := MONO.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	for lado in [-1,1]:
		var borde: float = 800.+lado*(ancho*.5+22.)
		draw_line(Vector2(borde,699),Vector2(800+lado*343,699),Color(tono,.55),2)
		draw_rect(Rect2(borde-3,696,6,6),tono)
	draw_string(MONO,Vector2(0,706),texto,HORIZONTAL_ALIGNMENT_CENTER,1600,21,tono)

func _proteccion() -> void:
	var suma := 0
	for pv in _tramos: suma += pv
	draw_string(MONO,Vector2(48,747),"BARRICADA",HORIZONTAL_ALIGNMENT_LEFT,-1,22,ORO)
	draw_string(TITULO,Vector2(244,750),"%d / %d" % [suma,_maximo*3],HORIZONTAL_ALIGNMENT_RIGHT,154,40,MARFIL)
	for i in 3:
		var x := 48+i*120
		var pv: int = _tramos[i]
		var salud := float(pv)/_maximo
		var tono := MENTA if salud>.6 else ORO if salud>.3 else ROJO
		draw_rect(Rect2(x,769,110,102),Color("1a2c3c") if pv else Color("3c202a"))
		draw_rect(Rect2(x,769,110,5),tono)
		draw_string(MONO,Vector2(x,805),"0%d" % (i+1),HORIZONTAL_ALIGNMENT_CENTER,110,21,Color("c4d2df"))
		draw_string(TITULO,Vector2(x,850),str(pv) if pv else "Brecha",HORIZONTAL_ALIGNMENT_CENTER,110,44 if pv else 33,tono)

func _parte() -> void:
	draw_string(MONO,Vector2(1200,738),"CARRIL 01  /  " + _modo.to_upper() if _fase in ["derrota","despejado"] else "CARRIL  01",HORIZONTAL_ALIGNMENT_LEFT,-1,21,ORO)
	if _fase not in ["derrota","despejado"]:
		draw_string(TITULO,Vector2(1199,785),_modo,HORIZONTAL_ALIGNMENT_LEFT,-1,53,MARFIL)
	if _fase == "preparacion": return
	if _fase in ["derrota","despejado"]:
		var motivo := "Golpe final · brecha %02d" % (_ultimo+1) if _fase == "derrota" else "Puesto defendido"
		draw_string(TEXTO,Vector2(1200,780),motivo,HORIZONTAL_ALIGNMENT_LEFT,360,26,ROJO if _fase == "derrota" else MENTA)
		return
	var texto := "%d en contacto" % _contactos if _contactos else "En marcha"
	draw_string(TEXTO,Vector2(1200,826),texto,HORIZONTAL_ALIGNMENT_LEFT,-1,28,ROJO if _contactos else MENTA)
	draw_string(TEXTO,Vector2(1200,862),_situacion,HORIZONTAL_ALIGNMENT_LEFT,-1,24,MARFIL)

extends RefCounted
## El Pinar · Capa de mando en píxeles lógicos de 1600 × 900.
## Solo lee la simulación. El controlador valida y aplica las órdenes.

const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const ICONOS := preload("res://partida/iconos.gd")
const TINTA := Color("0d1921")
const SOMBRA := Color("070e14")
const FONDO := Color("1a303a")
const LINEA := Color("3c5661")
const PAPEL := Color("fff3dc")
const NIEBLA := Color("bed0d6")
const PINO := Color("83e7b6")
const ORO := Color("ffbf54")
const FUEGO := Color("ff8466")
const AZUL := Color("80d9ff")

const RECLUTAR := Rect2(18,804,322,84)
const MEJORAR := Rect2(352,804,322,84)
const PAUSA := Rect2(1370,14,212,60)
const ADELANTO := Rect2(563,110,474,60)
const INICIO := Rect2(1020,174,278,86)
const REPETIR := Rect2(416,562,372,76)
const CAMPAMENTO := Rect2(812,562,372,76)

func hit(p: Vector2, estado: String) -> String:
	if estado == "fin":
		if REPETIR.has_point(p): return "reiniciar"
		if CAMPAMENTO.has_point(p): return "campamento"
	elif estado in ["preparar","jugar","pausa"]:
		if RECLUTAR.has_point(p): return "reclutar"
		if MEJORAR.has_point(p): return "mejorar"
		if estado == "jugar" and PAUSA.has_point(p): return "pausa"
		if estado != "jugar" and INICIO.has_point(p):
			return "jugar" if estado == "preparar" else "pausa"
	return ""

func _texto(n: Node2D, texto: String, x: int, y: int, tam: int, color: Color,
		fuente: Font = TEXTO, ancho := -1, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	n.draw_string(fuente,Vector2(x,y),texto,alinear,ancho,tam,color)

func _barra(n: Node2D, r: Rect2, avance: float, color: Color) -> void:
	n.draw_rect(r,LINEA)
	r.size.x = roundf(r.size.x * clampf(avance,0.,1.))
	if r.size.x > 0: n.draw_rect(r,color)

func _bosque(n: Node2D) -> void:
	# Tres abetos escalonados forman la insignia de la zona.
	for i in 3:
		var x := [32,68,50][i] as int
		var y := [26,32,12][i] as int
		var tono: Color = [Color("498c83"),Color("387466"),PINO][i]
		n.draw_rect(Rect2(x-3,y+30,6,70-y-30),tono)
		for fila in 6:
			var mitad := 4 + 4*(fila - int(fila >= 3))
			n.draw_rect(Rect2(x-mitad,y+fila*6,mitad*2,6),tono)
	n.draw_rect(Rect2(18,70,64,4),PINO)

func _boton(n: Node2D, r: Rect2, color: Color, activo := true) -> void:
	var encima := activo and r.has_point(n.get_local_mouse_position())
	n.draw_rect(Rect2(r.position+Vector2(0,4),r.size),SOMBRA)
	n.draw_rect(r,color.lightened(.14) if encima else color)
	n.draw_rect(Rect2(r.position,Vector2(r.size.x,2)),PAPEL if encima else Color(PAPEL,.26))
	n.draw_rect(Rect2(r.end-Vector2(r.size.x,4),Vector2(r.size.x,4)),Color(SOMBRA,.25))

func _cabecera(n: Node2D, s, estado: String) -> void:
	n.draw_rect(Rect2(0,0,1600,90),TINTA)
	n.draw_rect(Rect2(0,86,1600,4),LINEA)
	_bosque(n)
	_texto(n,"RUTA 02" if s.zona==2 else "RUTA 01",100,30,22,PINO,MONO)
	_texto(n,"PIEDRALBA" if s.zona==2 else "EL PINAR",98,70,36 if s.zona==2 else 48,PAPEL,TITULO)
	for x in [276,470,646,1184]:
		n.draw_rect(Rect2(x,18,2,52),LINEA)
	_texto(n,"EN PIE",306,32,23,NIEBLA)
	_texto(n,"%d / %d" % [s.aliados,s.reclutas],306,72,46,PINO if s.aliados else FUEGO,TITULO)
	ICONOS.pintar(n,ICONOS.MONEDA,Vector2(518,44),3)
	_texto(n,"ORO",552,32,23,ORO)
	_texto(n,str(s.oro),552,72,46,PAPEL,TITULO)
	var objetivo := "Oleada %d / 4" % clampi(s.oleada,1,4)
	var cuenta := "%d / %d bajas" % [mini(s.bajas,s.TOTAL-1),s.TOTAL-1]
	var avance: float = float(s.bajas)/(s.TOTAL-1)
	var tono := PINO
	if s.jefe_activo:
		var vida := maxi(0,s.vida[s.TOTAL-1])
		objetivo = "El Escudero" if s.zona==2 else "El Velocista"
		cuenta = "%d PV" % vida
		avance = float(vida)/s.vida_jefe_max
		tono = FUEGO
	if estado == "fin" or s.fin:
		objetivo = "Bajas totales"
		cuenta = "%d / %d" % [s.bajas,s.TOTAL]
		avance = float(s.bajas)/s.TOTAL
		tono = PINO if s.victoria else FUEGO
	_texto(n,objetivo,678,42,30,tono)
	_texto(n,cuenta,902,42,27,PAPEL,TEXTO,250,HORIZONTAL_ALIGNMENT_RIGHT)
	_barra(n,Rect2(678,56,474,10),avance,tono)
	for i in range(1,10):
		n.draw_rect(Rect2(678+roundi(i*47.4),56,3,10),TINTA)
	var segundos := int(s.paso / 60)
	_texto(n,"%02d:%02d" % [segundos/60,segundos%60],1192,60,46,PAPEL,TITULO,166,HORIZONTAL_ALIGNMENT_CENTER)
	if estado == "jugar":
		_boton(n,PAUSA,FONDO)
		for x in [1390,1404]: n.draw_rect(Rect2(x,32,8,24),PAPEL)
		_texto(n,"Pausa",1426,54,27,PAPEL)
		_texto(n,"ESP",1512,52,24,NIEBLA,MONO)
	else:
		var rotulo: String = {"preparar":"PREPARACIÓN","pausa":"EN PAUSA","fin":"RESULTADO"}[estado]
		_texto(n,rotulo,1370,52,24,ORO,MONO,212,HORIZONTAL_ALIGNMENT_CENTER)

func _compra(n: Node2D, r: Rect2, tecla: String, nombre: String, coste: int, oro: int) -> void:
	var disponible := coste > 0 and oro >= coste
	var acento := ORO if disponible else NIEBLA
	var x := int(r.position.x)
	_boton(n,r,Color("3b3430") if disponible else FONDO,disponible)
	n.draw_rect(Rect2(x,804,5,84),acento)
	n.draw_rect(Rect2(x+18,822,46,46),acento if disponible else LINEA)
	_texto(n,tecla,x+18,855,30,TINTA if disponible else PAPEL,MONO,46,HORIZONTAL_ALIGNMENT_CENTER)
	_texto(n,nombre,x+80,839,29,PAPEL)
	var detalle := "Máximo alcanzado"
	if coste > 0:
		detalle = "%d de oro" % coste
		if not disponible: detalle += "  ·  Falta 1" if coste-oro == 1 else "  ·  Faltan %d" % (coste-oro)
	_texto(n,detalle,x+80,870,24,acento)

func _arma(n: Node2D, x: int, nombre: String, tecla: String, dato: String, avance: float, tono: Color) -> void:
	_texto(n,nombre,x,833,29,PAPEL)
	_texto(n,tecla,x,865,24,NIEBLA)
	_texto(n,dato,x+118,865,24,tono,TEXTO,148,HORIZONTAL_ALIGNMENT_RIGHT)
	_barra(n,Rect2(x,876,266,6),avance,tono)

func _recarga(restan: int) -> String:
	return "Lista" if restan <= 0 else "%.1f s" % (ceilf(restan/6.)*.1)

func _mandos(n: Node2D, s) -> void:
	n.draw_rect(Rect2(0,792,1600,108),TINTA)
	n.draw_rect(Rect2(0,792,1600,4),LINEA)
	_compra(n,RECLUTAR,"R","Reclutar  ·  %d/%d" % [s.reclutas,s.LIMITE],s.precio,s.oro)
	_compra(n,MEJORAR,"T","Mejorar torreta",s.precio_torreta,s.oro)
	for x in [1000,1298]: n.draw_rect(Rect2(x,812,2,70),LINEA)
	var calor := "Enfriando" if s.enfriando else "Calor %d%%" % s.calor
	_arma(n,718,"Torreta  ·  Nv. %d" % s.nivel,"Clic izq.",calor,s.calor*.01,FUEGO if s.calor > 78 or s.enfriando else AZUL)
	var g := int(s.siguiente_g-s.paso)
	_arma(n,1016,"Granada","Der. o G",_recarga(g),1.-float(g)/s.RECARGA_G,ORO)
	var m := int(s.siguiente_m-s.paso)
	var llena: bool = s.minas.size() >= 4
	_arma(n,1314,"Mina  ·  %d/4" % s.minas.size(),"M","Límite" if llena else _recarga(m),0. if llena else 1.-float(m)/s.RECARGA_M,PINO)

func _orden(n: Node2D, preparando: bool) -> void:
	n.draw_rect(Rect2(268,128,1064,178),Color("0d1921f7"))
	n.draw_rect(Rect2(268,128,8,178),ORO)
	_texto(n,"Defiende el aserradero" if preparando else "Combate en pausa",308,192,60,PAPEL,TITULO)
	_texto(n,"Resiste cuatro oleadas y acaba con el Velocista." if preparando else "Puedes reclutar o mejorar la torreta en pausa.",310,236,29,ORO)
	_texto(n,"Fuego automático. [E] adelanta oleadas por oro.",310,274,27,NIEBLA)
	_boton(n,INICIO,ORO)
	_texto(n,"Empezar" if preparando else "Continuar",1020,218,36,TINTA,TEXTO,278,HORIZONTAL_ALIGNMENT_CENTER)
	_texto(n,"ESPACIO",1020,246,21,TINTA,MONO,278,HORIZONTAL_ALIGNMENT_CENTER)

func _resultado(n: Node2D, s) -> void:
	var tono := PINO if s.victoria else FUEGO
	n.draw_rect(Rect2(0,90,1600,810),Color(SOMBRA,.46))
	n.draw_rect(Rect2(374,206,852,472),TINTA)
	n.draw_rect(Rect2(374,206,852,6),tono)
	_texto(n,"VICTORIA" if s.victoria else "DERROTA",416,264,26,tono,MONO)
	_texto(n,"Aserradero sellado" if s.victoria else "El Pinar ha caído",414,336,76,PAPEL,TITULO)
	var propias := int(s.total_apoyo())
	var valores := [s.bajas-propias,propias,s.aliados]
	for i in 3:
		var x := 416+i*260
		n.draw_rect(Rect2(x,360,248,102),FONDO)
		_texto(n,["Bajas del pelotón","Bajas de apoyo","Supervivientes"][i],x+16,395,25,NIEBLA)
		_texto(n,str(valores[i]),x+16,448,54,PAPEL,TITULO)
	_texto(n,"Torreta %d    ·    Granadas %d    ·    Minas %d    ·    Adelantos +%d oro" % [s.propias[0],s.propias[1],s.propias[2],s.bonus],416,494,24,NIEBLA)
	_texto(n,"Herramientas  %d      Veteranía  %d" % [s.herramientas,s.meritos],416,538,30,ORO)
	_boton(n,REPETIR,FONDO)
	_boton(n,CAMPAMENTO,ORO)
	_texto(n,"Reintentar   [Enter]",416,610,30,PAPEL,TEXTO,372,HORIZONTAL_ALIGNMENT_CENTER)
	_texto(n,"Campamento   [C]",812,610,30,TINTA,TEXTO,372,HORIZONTAL_ALIGNMENT_CENTER)

func dibujar(n: Node2D, s, estado: String, aviso: String) -> void:
	_cabecera(n,s,estado)
	if estado == "fin":
		_resultado(n,s)
		return
	_mandos(n,s)
	if estado=="jugar" and not s.fin:
		if s.puede_adelantar:
			_boton(n,ADELANTO,ORO)
			_texto(n,"[E]  Adelantar oleada %d    +5 oro"%(s.oleada+1),563,150,29,TINTA,TEXTO,474,HORIZONTAL_ALIGNMENT_CENTER)
		elif s.jefe_activo and (s.aviso_carga>0 or s.cargando or s.sprint):
			var alerta := "¡Sprint final!" if s.sprint else "¡Embestida!"
			if s.aviso_carga>0:
				var consejo := "¡Protege la brecha!"
				if s.minas.size()<4 and s.paso>=s.siguiente_m: consejo="¡Coloca una mina!"
				elif s.paso>=s.siguiente_g: consejo="¡Lanza una granada!"
				alerta="Carga en %.1f s   ·   %s"%[ceilf(s.aviso_carga/6.)*.1,consejo]
			_boton(n,ADELANTO,TINTA)
			_texto(n,alerta,563,150,27,FUEGO,TEXTO,474,HORIZONTAL_ALIGNMENT_CENTER)
	if estado != "jugar": _orden(n,estado == "preparar")
	if not aviso.is_empty():
		var ancho := mini(1540,ceili(TEXTO.get_string_size(aviso,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x)+40)
		var x := int((1600-ancho)/2)
		n.draw_rect(Rect2(x,726,ancho,50),Color(TINTA,.96))
		n.draw_rect(Rect2(x,726,4,50),ORO)
		_texto(n,aviso,x,760,26,PAPEL,TEXTO,ancho,HORIZONTAL_ALIGNMENT_CENTER)

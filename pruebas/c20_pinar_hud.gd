extends RefCounted
## C20.4 · Mando de combate. Lienzo de 1600 × 900. El controlador aplica las órdenes.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const UI := preload("res://vista/ui_era.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONEDA := preload("res://arte/biblioteca/suministros/moneda.png")
const ESCUDO := preload("res://arte/biblioteca/habilidades/guardia.png")
const MINA := preload("res://arte/biblioteca/habilidades/esquirlas.png")
const EQUIPO := preload("res://arte/iconos/equipo_iconos.png")
const CLASES := preload("res://arte/supervivientes.png")
# Encuadres de busto de los mismos personajes que disparan en el campo.
const RETRATOS := [
	Rect2(174,4,154,124), Rect2(657,1,170,137), Rect2(1146,1,168,135),
	Rect2(140,513,153,123), Rect2(615,518,158,127), Rect2(1176,516,153,123)
]
const TINTA := Color("0d111b")
const PAPEL := Color("fff0d1")
const NIEBLA := Color("bcc3c8")
const LINEA := Color("6b5c53")
const ORO := Color("ffbf54")
const FUEGO := Color("ff8466")
const PINO := Color("9de1b6")
const PAUSA := Rect2(1534,0,66,64)
const VELOCIDAD := Rect2(1450,0,82,64)
const ADELANTO := Rect2(565,70,470,52)
const FICHAS := Rect2(10,768,220,60)
const HABILIDADES := Rect2(10,832,220,60)
const DEFENSA := Rect2(940,768,138,124)
const MEJORAR := Rect2(1088,768,268,124)
const GRANADA := Rect2(1366,768,108,124)
const PLANTAR := Rect2(1482,768,108,124)
const CUADRO := Rect2(225,136,1150,548)
const COMPRA := Rect2(705,552,610,86)
const TRAMOS := Rect2(265,345,1050,187)
const CERRAR := Rect2(1115,160,230,62)
const PANELES := ["clases","habilidades","defensa"]
const NIVELES := ["","I","II","III","IV"]

var velocidad := 1
var arma_activa := ""
var torretas: Texture2D
# Solo interfaz. No hay texturas adicionales en la simulación.
var lideres := preload("res://../pruebas/c20_pinar_terreno.gd").ilustracion("../lote_arte_nb/minijefes/retratos_minijefes",Vector2i(384,64))
const CARA := [-1,-1,0,-1,1,2,-1]
const Jefes := preload("res://vista/jefes_vista.gd")
var contratos: Texture2D

func _init() -> void:
	var imagen := Image.load_from_file(ProjectSettings.globalize_path("res://../taller/lote_arte_nb/reemplazos_v08/contratos.png"))
	if imagen and imagen.get_size()==Vector2i(768,512):
		contratos=ImageTexture.create_from_image(imagen)

func _tarjeta(i: int) -> Rect2:
	return Rect2(250+114*i,768,106,124)

func hit(p: Vector2, estado: String) -> String:
	if estado in PANELES:
		return "pausa" if CERRAR.has_point(p) or not CUADRO.has_point(p) else ""
	if estado not in ["jugar","pausa"]: return ""
	if PAUSA.has_point(p) or (estado=="pausa" and CERRAR.has_point(p)): return "pausa"
	if VELOCIDAD.has_point(p): return "velocidad"
	if FICHAS.has_point(p): return "clases"
	if HABILIDADES.has_point(p): return "habilidades"
	if DEFENSA.has_point(p): return "defensa"
	for i in 6:
		if _tarjeta(i).has_point(p): return "clase%d"%i
	if MEJORAR.has_point(p): return "mejorar"
	if estado=="jugar":
		if GRANADA.has_point(p): return "granada"
		if PLANTAR.has_point(p): return "mina"
	return ""

func _texto(n: Node2D, texto: String, x: int, y: int, tam: int, color := PAPEL,
		ancho := -1, fuente: Font = TITULO) -> void:
	var alinear := HORIZONTAL_ALIGNMENT_CENTER if ancho > 0 else HORIZONTAL_ALIGNMENT_LEFT
	n.draw_string(fuente,Vector2(x,y),texto,alinear,ancho,tam,color)

func _boton(n: Node2D, r: Rect2, elegido := false) -> void:
	var encima := r.has_point(n.get_local_mouse_position())
	UI.panel(n,r,3,UI.ACTIVA if encima or elegido else UI.PRINCIPAL,16.)

func _barra(n: Node2D, r: Rect2, avance: float, color: Color) -> void:
	n.draw_rect(r.grow(2),LINEA)
	n.draw_rect(r,TINTA)
	r = r.grow(-2)
	r.size.x = roundf(r.size.x * clampf(avance,0.,1.))
	if r.size.x <= 0: return
	n.draw_rect(r,color)
	n.draw_rect(Rect2(r.position,Vector2(r.size.x,3)),color.lightened(.35))

func _cabecera(n: Node2D, s: Campo, estado: String) -> void:
	n.draw_rect(Rect2(0,0,1600,65),TINTA)
	UI.panel(n,Rect2(0,0,538,64),3,UI.PRINCIPAL,16)
	UI.panel(n,Rect2(540,0,546,64),3,UI.PRINCIPAL,16)
	UI.panel(n,Rect2(1088,0,360,64),3,UI.PRINCIPAL,16)
	for x in [230,380,1240]:
		n.draw_rect(Rect2(x,14,2,36),LINEA)
	_texto(n,["","EL PINAR","PIEDRALBA","LAS ERAS","SAN ROMÁN","VALLE VERDE","PUERTO VIEJO"][s.zona],10,46,35 if s.zona>=5 else 43,PAPEL,214)
	n.draw_texture_rect(MONEDA,Rect2(245,13,38,38),false)
	_texto(n,str(s.oro),282,46,35 if s.oro>=1000 else 42,ORO,96)
	UI.icono_hud(n,Rect2(392,9,47,47),UI.HUD_PELOTON)
	_texto(n,"%d/%d"%[s.aliados,s.LIMITE],438,46,35 if s.LIMITE>9 else 42,FUEGO if s.aliados<s.reclutas else PAPEL,88)
	var objetivo := "OLEADA %d/%d"%[clampi(s.oleada,1,s.CANTIDADES.size()),s.CANTIDADES.size()]
	var avance := float(s.bajas)/s.JEFE
	if s.zona==6 and s.salidos==s.TOTAL and not s.jefe_activo and not s.fin:
		objetivo="ESCOLTA"
	var tono := Color("f79221")
	if s.jefe_activo:
		var vida := maxi(0,s.vida[s.JEFE])
		objetivo = ["","VELOCISTA","ESCUDERO","GIGANTE","CARNICERO","ACECHADOR","INCENDIARIO"][s.zona]
		avance = float(vida)/s.vida_jefe_max
		tono = FUEGO
		_texto(n,"%d PV"%vida,862,47,36,FUEGO,202)
	_texto(n,objetivo,554,46,33 if s.zona==6 and s.jefe_activo else 39,PAPEL,202)
	_barra(n,Rect2(765,21,92 if s.jefe_activo else 296,22),avance,tono)
	if s.jefe_activo and s.zona==6:
		Jefes.dibujar_retrato(n,Rect2(1096,6,52,52),1)
	elif s.jefe_activo and lideres and CARA[s.zona]>=0:
		n.draw_texture_rect_region(lideres,Rect2(1096,6,52,52),Rect2(CARA[s.zona]*64,0,64,64))
	else:
		UI.icono_hud(n,Rect2(1100,10,44,44),UI.HUD_CALAVERA)
	_texto(n,str(s.TOTAL-s.bajas),1145,46,42,PAPEL,87)
	_texto(n,"BAJAS %d"%s.bajas,1246,46,39,PAPEL,194)
	_boton(n,VELOCIDAD)
	_texto(n,"%dx"%velocidad,1450,46,42,ORO if velocidad>1 else PAPEL,82)
	_boton(n,PAUSA)
	UI.icono_hud(n,Rect2(1546,12,42,40),UI.HUD_PAUSA if estado=="jugar" else UI.HUD_PLAY)

func _recluta(n: Node2D, s: Campo, i: int) -> void:
	var r := _tarjeta(i)
	var x := int(r.position.x)
	var coste := int(s.precio_clase(i))
	var disponible := coste>0 and s.oro>=coste
	_boton(n,r)
	n.draw_texture_rect_region(CLASES,Rect2(x+6,774,94,76),RETRATOS[i],
		Color.WHITE if disponible else Color("b0b2bd"))
	n.draw_rect(Rect2(x+6,850,94,2),ORO if disponible else LINEA)
	n.draw_rect(Rect2(x+6,774,21,25),Color(TINTA,.90))
	_texto(n,str(i+1),x+6,795,25,PAPEL,21)
	if coste:
		n.draw_texture_rect(MONEDA,Rect2(x+14,855,27,27),false)
		_texto(n,str(coste),x+39,881,34,ORO if disponible else NIEBLA,57)
	else:
		_texto(n,"LLENO",x,881,30,NIEBLA,106)

func _torreta(n: Node2D, s: Campo) -> void:
	_boton(n,MEJORAR)
	if torretas:
		var celda := torretas.get_size()/2.
		var i := int(s.nivel-1)
		var corte := Rect2(Vector2(i%2,i/2)*celda,celda)
		n.draw_texture_rect_region(torretas,Rect2(1096,774,98,98),corte)
	_texto(n,"TORRETA "+NIVELES[s.nivel],1192,809,33,PAPEL,154)
	_barra(n,Rect2(1201,824,133,18),s.calor/s.CALOR_MAX,FUEGO if s.calor>78 or s.enfriando else ORO)
	for i in range(1,5):
		n.draw_rect(Rect2(1201+roundi(26.6*i),824,3,18),TINTA)
	if s.enfriando:
		_texto(n,"ENFRIANDO",1184,878,30,FUEGO,162)
	elif s.precio_torreta:
		_texto(n,"[T]",1204,878,30)
		n.draw_texture_rect(MONEDA,Rect2(1253,852,27,27),false)
		_texto(n,str(s.precio_torreta),1286,879,34,ORO if s.oro>=s.precio_torreta else NIEBLA)
	else:
		_texto(n,"%d DAÑO"%s.dano_torreta(),1190,879,30,ORO,158)

func _explosivo(n: Node2D, s: Campo, granada: bool) -> void:
	var r := GRANADA if granada else PLANTAR
	var x := int(r.position.x)
	var tiempo := int((s.siguiente_g if granada else s.siguiente_m)-s.paso)
	var llena: bool = not granada and s.minas.size()>=4
	var elegido := arma_activa==("granada" if granada else "mina")
	_boton(n,r,elegido)
	var icono := Rect2(x+22,773,64,64)
	if granada: n.draw_texture_rect_region(EQUIPO,icono,Rect2(384,192,64,64))
	else: n.draw_texture_rect(MINA,icono,false)
	var dato := "Lista" if granada else "%d/4"%s.minas.size()
	if tiempo>0 and not llena: dato="%.1f s"%(ceilf(tiempo/6.)*.1)
	if elegido: dato="Apunta"
	_texto(n,"G" if granada else "M",x+7,803,29,ORO,22)
	_texto(n,"GRANADA" if granada else "MINA",x,854,25,PAPEL,108)
	_texto(n,dato,x,881,29,FUEGO if llena else (NIEBLA if tiempo>0 else ORO),108)

func _mandos(n: Node2D, s: Campo) -> void:
	n.draw_rect(Rect2(0,760,1600,140),TINTA)
	n.draw_rect(Rect2(0,760,1600,3),LINEA)
	_boton(n,FICHAS)
	UI.icono_hud(n,Rect2(23,776,45,45),UI.HUD_PELOTON)
	_texto(n,"CLASES",69,810,37,PAPEL,150)
	_boton(n,HABILIDADES)
	UI.icono_hud(n,Rect2(25,843,39,39),UI.HUD_ESTRELLA)
	_texto(n,"HABILIDADES",63,874,31,PAPEL,162)
	for i in 6: _recluta(n,s,i)
	_boton(n,DEFENSA)
	n.draw_texture_rect(ESCUDO,Rect2(975,775,68,72),false)
	var escudos := s.nivel_defensa==3 and s.zona==6
	_texto(n,"DEF. %d/10"%s.escuderos if escudos else "DEFENSA",940,879,29 if escudos else 34,FUEGO if s.brechas else PAPEL,138)
	_torreta(n,s)
	_explosivo(n,s,true)
	_explosivo(n,s,false)

func _fichas(n: Node2D, s: Campo) -> void:
	for i in 6:
		var x := 265+(i%3)*362
		var y := 238+(i/3)*178
		UI.panel(n,Rect2(x,y,344,166),3,UI.SECUNDARIA)
		if contratos:
			n.draw_texture_rect_region(contratos,Rect2(x+12,y+46,112,112),Rect2(i%3*256,i/3*256,256,256))
		else:
			n.draw_texture_rect_region(CLASES,Rect2(x+12,y+52,114,92),RETRATOS[i])
		_texto(n,"%d · %s"%[i+1,s.NOMBRES_CLASE[i]],x+16,y+38,34)
		_texto(n,"Daño %d%s"%[s.dano_clase(i)," en área" if i==5 else ""],x+140,y+76,24,ORO,-1,TEXTO)
		_texto(n,"Cada %.2f s"%(s.CADENCIA[i]/60.),x+140,y+110,24,PAPEL,-1,TEXTO)
		var rol := ["Coste bajo","+60 % a rápidos","+65 % de cerca","Ráfaga con 11+","Jefes +55 %","Explosión"][i] as String
		_texto(n,rol,x+140,y+142,22,PINO,-1,TEXTO)
	_texto(n,"Cada galón suma un 3 % al daño base. Con dos se activa la habilidad de clase.",265,620,25,NIEBLA,-1,TEXTO)
	_texto(n,"Prueba Exploradora y Cazador antes de ahorrar para Francotiradora y Comando.",265,654,24,ORO,-1,TEXTO)

func _defensa(n: Node2D, s: Campo) -> void:
	_texto(n,"Línea defensiva  ·  %d brechas"%s.brechas,265,280,38,ORO)
	var ayuda := "Resistencia de arriba abajo"
	if s.nivel_defensa==3:
		ayuda="Pulsa un tramo para asignar un escudero" if s.escuderos<10 else "Todos los tramos tienen escudero"
		if s.zona==6 and s.reclutas<15: ayuda+="   ·   Reserva oro para más tiradores"
	_texto(n,ayuda,265,320,25,NIEBLA,-1,TEXTO)
	var paso := 1050./10.
	for i in range(5,15):
		var vida := int(s.muro[i])
		var x := roundi(265+(i-5)*paso)
		var alto := roundi(clampf(vida/float(s.maximo_muro(i)),0.,1.)*128)
		n.draw_rect(Rect2(x,358,paso-5,128),TINTA)
		n.draw_rect(Rect2(x,486-alto,paso-5,alto),ORO if s.vida_escudero[i]>0 else (PINO if vida>80 else FUEGO))
		_texto(n,str(vida),x,517,28,PAPEL if vida>0 else FUEGO,int(paso)-5)
	var nombre := ["","Madera","Madera y metal","Escudero"][s.nivel_defensa] as String
	_texto(n,"%d oro · %d/10 escuderos"%[s.oro,s.escuderos],265,608,34)
	_boton(n,COMPRA,s.oro>=s.precio_defensa and s.precio_defensa>0)
	var rotulo := "[D]  %s  ·  %d oro"%[nombre,s.precio_defensa] if s.precio_defensa else "Línea completa"
	_texto(n,rotulo,705,607,36,ORO,610)

func _panel(n: Node2D, s: Campo, estado: String) -> void:
	n.draw_rect(Rect2(0,65,1600,695),Color(TINTA,.55))
	UI.panel(n,CUADRO,3,UI.PRINCIPAL,24)
	_texto(n,estado.to_upper()+"  ·  EN PAUSA",265,210,56)
	_boton(n,CERRAR,true)
	_texto(n,"CERRAR",1115,204,36,ORO,230)
	match estado:
		"clases": _fichas(n,s)
		"defensa": _defensa(n,s)
		"habilidades":
			_texto(n,"Torreta "+NIVELES[s.nivel]+"   ·   Clic izquierdo   ·   %d daño por impacto"%s.dano_torreta(),265,283,38,ORO)
			_texto(n,"Mantén pulsado para disparar. Suelta para enfriar. [T] mejora la torreta.",265,326,28,PAPEL,-1,TEXTO)
			_texto(n,"Granada   ·   Clic derecho o G",265,410,38,ORO)
			_texto(n,"Explota tras %.2f s. Recarga en %.1f s. Bajas: %d."%[s.VUELO/60.,s.RECARGA_G/60.-s.motor_convoy,s.propias[1]],265,453,28,PAPEL,-1,TEXTO)
			_texto(n,"Mina   ·   Clic central o M",265,537,38,ORO)
			_texto(n,"Deja espacio entre minas. Recarga en %.1f s. En el campo: %d/4."%[s.RECARGA_M/60.,s.minas.size()],265,580,28,PAPEL,-1,TEXTO)
			_texto(n,"[E] Adelantar da 5 de oro. Si hay una brecha o atacantes cerca, el riesgo es alto.",265,638,25,NIEBLA,-1,TEXTO)

func _alerta(n: Node2D, s: Campo) -> void:
	if s.zona==6 and s.jefe_activo:
		var fase:String=["I · Ignición","II · Llamarada","III · Infierno"][s.fase_jefe]
		var texto:="%s    ·    Escolta %d"%[fase,maxi(s.salidos-s.bajas-1,0)]
		if s.aviso_carga>0:
			texto="%s   ·   %.1f s"%[s.ataque_jefe,ceilf(s.aviso_carga/6.)*.1]
		elif s.cargando:
			texto=fase+"   ·   ¡Fuego!"
		UI.panel(n,ADELANTO,3,UI.PELIGRO)
		_texto(n,texto,565,106,26,PAPEL,470,TEXTO)
	elif s.puede_adelantar:
		_boton(n,ADELANTO,true)
		var riesgo := s.riesgo_adelanto()
		var color: Color = [PINO,ORO,FUEGO][riesgo]
		_texto(n,"[E] Adelantar %d   +%d oro    ·    Riesgo %s"%[s.oleada+1,s.ORO_ADELANTO,["bajo","medio","alto"][riesgo]],565,106,29,color,470)
	elif s.jefe_activo and (s.aviso_carga>0 or s.cargando or s.sprint):
		var alerta := "¡Sprint final!" if s.sprint else "¡Embestida!"
		if s.zona==5: alerta="¡Acechador en carrera!"
		if s.aviso_carga>0:
			var consejo := "¡Protege la brecha!"
			if s.minas.size()<4 and s.paso>=s.siguiente_m: consejo="¡Coloca una mina!"
			elif s.paso>=s.siguiente_g: consejo="¡Lanza una granada!"
			alerta="Carga en %.1f s   ·   %s"%[ceilf(s.aviso_carga/6.)*.1,consejo]
		UI.panel(n,ADELANTO,3,UI.PELIGRO)
		_texto(n,alerta,565,106,26,PAPEL,470,TEXTO)

func dibujar(n: Node2D, s: Campo, estado: String, aviso: String) -> void:
	_cabecera(n,s,estado)
	_mandos(n,s)
	if estado in PANELES:
		_panel(n,s,estado)
		if estado=="defensa" and not aviso.is_empty():
			_texto(n,aviso,265,675,26,ORO,1050,TEXTO)
		return
	if estado=="jugar" and not s.fin:
		_alerta(n,s)
	elif estado=="pausa":
		UI.panel(n,Rect2(225,136,1150,172),3,UI.PRINCIPAL,20)
		var segundos := int(s.paso/60)
		_texto(n,"EN PAUSA   ·   %02d:%02d"%[segundos/60,segundos%60],265,204,56)
		_boton(n,CERRAR,true)
		_texto(n,"CONTINUAR",1115,204,36,ORO,230)
		_texto(n,"Recluta o mejora la torreta. Pulsa Espacio para continuar.",265,265,29,PAPEL,-1,TEXTO)
	if not aviso.is_empty():
		var ancho := mini(1540,ceili(TEXTO.get_string_size(aviso,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x)+40)
		var x := int((1600-ancho)/2)
		UI.panel(n,Rect2(x,696,ancho,54),3,UI.PRINCIPAL)
		_texto(n,aviso,x,732,26,PAPEL,ancho,TEXTO)

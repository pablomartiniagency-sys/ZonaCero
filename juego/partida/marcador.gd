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
var _duelo := {}
const Region=preload("res://datos/region.gd")
var _zona:=0
var _ofrece_rifle:=false
var _aserradero := false
var _expedicion := false
var _evolucion := false
var _puntos := 0
var _proxima := 0
var _nivel := 1
var _xp := 0
var _guia := ""
var _efecto := ""
var _paso_mejora := -1
var _aprendidas: Array = []
const Talentos=preload("res://datos/voluntario.gd")
const MandoD06 := preload("res://datos/mando.gd")
var _rango := 0
var _era_texto := ""
var _rango_texto := ""
var _era_color := Color("ffbf54")
var _tranquilo := false
var _banner_ausente := ""
var _taller := false
var _ofrece_arma := false
var _ofrece_refuerzo := false
var _segundos := 0
var _duracion := 0
const HZ := preload("res://simulacion/partida.gd").HZ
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

# El primer tirador enseña el ciclo de combate en la franja que ya usa el juego.
# La guía no abre menús ni detiene la partida. Los avisos de peligro tienen prioridad.
func _orientar(s:Dictionary)->String:
	if s.get("zona",0)!=0 or s.defensores.size()!=1 or s.estado!="en_curso" or s.has("duelo"):
		_aprendidas=[]
		_paso_mejora=-1
		return ""
	if s.talentos!=_aprendidas:
		_paso_mejora=-1
		if s.talentos.size()>_aprendidas.size() and s.reversible:
			_paso_mejora=s.paso
			_efecto=_resultado(s,s.talentos.back())
		_aprendidas=s.talentos.duplicate()
	if s.puntos>0:
		return "ELIGE TU MEJORA   ·   HABILIDADES [H]" if s.puntos==1 else "ELIGE TUS MEJORAS   ·   HABILIDADES [H]"
	if _paso_mejora>=0 and s.paso-_paso_mejora<4*HZ: return _efecto
	if s.nivel==1:
		if not s.xp: return "DISPARO AUTOMÁTICO   ·   EL DAÑO TE DA XP"
		return "FALTAN %d XP PARA ELEGIR TUS MEJORAS" % (s.proxima-s.xp)
	return ""

func _resultado(s:Dictionary,id:String)->String:
	var nombre:String=Talentos.NODOS[id][0].to_upper()
	if id=="fusil": return "CARABINA   ·   ATRAVIESAS UN ENEMIGO MÁS"
	if not Talentos.EFECTOS.has(id): return "MEJORA ACTIVA   ·   "+nombre
	var bono:Array=Talentos.EFECTOS[id]
	if bono[4]: return "%s   ·   %d PV POR TRAMO" % [nombre,s.resistencia]
	if bono[3]: return "%s   ·   %d PV MÁXIMOS" % [nombre,s.max_vida]
	if bono[2]: return "%s   ·   ATRAVIESAS UN ENEMIGO MÁS" % nombre
	if bono[0]: return "%s   ·   %d DE DAÑO POR BALA" % [nombre,s.arma.dano]
	return ("%s   ·   %.1f DISPAROS POR SEGUNDO" % [nombre,float(HZ)/s.arma.intervalo]).replace(".",",")

func actualizar(estado: Dictionary, total: int, pausa: bool, oleada: String, repeticion: String, segundo: int,
		arma: bool, refuerzo: bool) -> void:
	var fase: String = "pausa" if pausa else estado.estado
	var contactos := 0
	for z in estado.enemigos:
		if not z.objetivo.is_empty(): contactos += 1
	var situacion: String
	if estado.defensores.size() > 2:
		situacion = "Pelotón (%d)  ·  %d PV" % [estado.defensores.size(), int(estado.vida)]
	else:
		var vidas := PackedStringArray()
		for d in estado.defensores: vidas.append(str(d.vida))
		situacion = ("Carabina" if estado.mejorada else "Pistola") + "  ·  " + " + ".join(vidas) + " PV"
	var espera := maxi(0,segundo-floori(estado.paso/60.)) if repeticion in ["carabina","refuerzo"] else 0
	var segundos := floori(float(estado.paso)/HZ) if estado.has("fase") else 0
	var modo: String = estado.get("fase", "Asedio" if oleada == "asedio_pinar" else "Patrulla")
	_expedicion = estado.has("puntos")
	var cambio: bool = _expedicion and (_puntos!=estado.puntos or _proxima!=estado.proxima or _rango!=estado.veterania)
	if _expedicion:
		var guia:=_orientar(estado)
		cambio = cambio or _guia!=guia
		_guia=guia
		var lista := Talentos.disponible("centinela",estado.talentos)
		cambio = cambio or lista!=_evolucion or _xp!=estado.xp or _nivel!=estado.nivel
		_nivel=estado.nivel
		_xp=estado.xp
		_evolucion = lista
		_puntos = estado.puntos
		_proxima = estado.proxima
		_rango = estado.veterania
		_taller = estado.campana.get("descuento",false)
	_zona=estado.get("zona",0)
	_ofrece_rifle=_zona>0 and estado.campana.descubierta and estado.campana.reserva.is_empty()
	_aserradero = estado.get("aserradero",false)
	_duelo = estado.get("duelo",{})
	if not cambio and _duelo.is_empty() and _ofrece_arma == arma and _ofrece_refuerzo == refuerzo and _segundos == segundos and modo == _modo and _espera == espera and _repeticion == repeticion and _situacion == situacion and fase == _fase and estado.monedas == _monedas and estado.bajas == _bajas and _total == total and _tramos == estado.tramos and _ultimo == estado.ultimo_golpe and contactos == _contactos: return
	_ofrece_arma = arma
	_ofrece_refuerzo = refuerzo
	_espera = espera
	_repeticion = repeticion
	_situacion = situacion
	_contactos = contactos
	_ultimo = estado.ultimo_golpe
	_modo = modo
	_segundos = segundos
	_duracion = floori(float(estado.get("duracion", 0))/HZ)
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
	draw_string(MONO,Vector2(70,46),"0%d  /  ALDEAS"%(_zona+1),HORIZONTAL_ALIGNMENT_LEFT,-1,20,ORO)
	draw_string(TITULO,Vector2(67,96),Region.NOMBRES[_zona],HORIZONTAL_ALIGNMENT_LEFT,-1,51 if _zona==2 else 60,MARFIL)
	if _duracion:
		draw_string(MONO,Vector2(312,46),"TIEMPO" if not _duelo.is_empty() else "OLEADA  /  %d s" % _duracion,HORIZONTAL_ALIGNMENT_LEFT,-1,19,ORO)
		draw_string(TITULO,Vector2(310,96),"%02d:%02d" % [floori(_segundos/60.),_segundos%60],HORIZONTAL_ALIGNMENT_LEFT,-1,58,MARFIL)
	if not _duelo.is_empty():
		var jefe: Dictionary = _duelo.jefe
		draw_string(MONO,Vector2(508,49),jefe.nombre.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,24,ROJO)
		draw_string(TITULO,Vector2(757,54),"%d / %d PV" % [jefe.vida,jefe.vida_max],HORIZONTAL_ALIGNMENT_RIGHT,205,36,MARFIL)
		draw_rect(Rect2(505,66,463,30),Color("190e1c"))
		var ancho: float = 453.*jefe.vida/jefe.vida_max
		draw_rect(Rect2(510,71,453,20),Color("512433"))
		draw_rect(Rect2(510,71,ancho,20),Color("e43930"))
		draw_rect(Rect2(510,71,ancho,5),ROJO)
		if _zona==2:
			for umbral in [33,66]:
				draw_rect(Rect2(508+4.53*umbral,66,5,30),MARFIL)
		else:
			for i in range(1,10): draw_rect(Rect2(510+45.3*i,71,2,20),Color("1a0a1788"))
	else:
		_oleada()
	_saldo_y_cartas()
	if _expedicion and _duelo.is_empty(): _experiencia()

func actualizar_ejercito(est: Dictionary, banner_ausente: String = "") -> void:
	if est.is_empty():
		return
	var era: Dictionary = est.era
	var rg: Dictionary = est.rango
	var nt := "%s · %d/24" % [str(era.nombre).to_upper(), int(est.lugares)]
	var nr := "[%s] %s · %d C · %d M" % [str(rg.insignia), str(rg.nombre), int(est.componentes), int(est.meritos)]
	var tr: bool = bool(est.tranquilo)
	if nt != _era_texto or nr != _rango_texto or tr != _tranquilo or banner_ausente != _banner_ausente:
		_era_texto = nt
		_rango_texto = nr
		_era_color = era.color_acento
		_tranquilo = tr
		_banner_ausente = banner_ausente
		queue_redraw()

func _experiencia() -> void:
	draw_rect(Rect2(700,102,446,55),Color("0c1a2bee"))
	draw_string(MONO,Vector2(717,130),"NV. %d" % _nivel,HORIZONTAL_ALIGNMENT_LEFT,84,21,ORO)
	var rotulo := "%d / %d XP" % [_xp,_proxima] if _proxima else "NIVEL MÁXIMO"
	draw_string(MONO,Vector2(802,130),rotulo,HORIZONTAL_ALIGNMENT_RIGHT,181,20,MARFIL)
	draw_string(MONO,Vector2(993,130),"%d PT" % _puntos,HORIZONTAL_ALIGNMENT_RIGHT,132,21,ORO if _puntos else MENTA)
	draw_rect(Rect2(717,140,408,6),Color("405679"))
	draw_rect(Rect2(717,140,408.*_xp/_proxima if _proxima else 408.,6),ORO)
	if not _era_texto.is_empty():
		draw_rect(Rect2(1160,102,394,55),Color("0c1a2bee"))
		draw_rect(Rect2(1160,102,394,3),_era_color)
		draw_string(MONO,Vector2(1172,126),_era_texto + (" · TRANQUILO" if _tranquilo else ""),HORIZONTAL_ALIGNMENT_LEFT,372,16,_era_color)
		draw_string(MONO,Vector2(1172,148),_rango_texto,HORIZONTAL_ALIGNMENT_LEFT,372,15,MARFIL)
	if not _banner_ausente.is_empty():
		draw_rect(Rect2(340,164,920,34),Color("0d2336ee"))
		draw_rect(Rect2(340,164,920,2),MENTA)
		draw_string(MONO,Vector2(352,187),_banner_ausente,HORIZONTAL_ALIGNMENT_LEFT,896,15,MENTA)

func _oleada() -> void:
	draw_string(MONO,Vector2(596,53),"BAJAS" if _duracion else "OLEADA  01",HORIZONTAL_ALIGNMENT_LEFT,-1,23,MARFIL)
	draw_string(TITULO,Vector2(712,59),"%d / %d" % [_bajas,_total],HORIZONTAL_ALIGNMENT_RIGHT,188,39,MARFIL)
	draw_rect(Rect2(594,70,308,22),Color("0a1525"))
	if _duracion:
		draw_rect(Rect2(598,75,300,12),Color("506173"))
		draw_rect(Rect2(598,75,300.*_bajas/_total,12),MENTA)
	else:
		var w := 300. / _total
		for i in _total:
			draw_rect(Rect2(599+i*w,75,w-3,12),MENTA if i < _bajas else Color("506173"))

func _saldo_y_cartas() -> void:
	Iconos.pintar(self,Iconos.MONEDA,Vector2(1046,63),4)
	draw_string(MONO,Vector2(1088,46),"MONEDAS",HORIZONTAL_ALIGNMENT_LEFT,-1,19,ORO)
	draw_string(TITULO,Vector2(1086,96),str(_monedas),HORIZONTAL_ALIGNMENT_LEFT,-1,58,MARFIL)
	if _tiempo > 0.:
		var color := ORO if _cambio < 0 else MENTA
		draw_string(TITULO,Vector2(1176 if _monedas >= 100 else 1152,77+15*_tiempo),"%+d" % _cambio,HORIZONTAL_ALIGNMENT_LEFT,-1,43,Color(color,minf(1.,_tiempo*3.)))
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
			if _duracion and _segundos >= _duracion: texto = "ÚLTIMOS CAMINANTES"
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
	if _duracion and (_ofrece_arma or _ofrece_refuerzo) and not _tramos.has(0):
		tono = ORO
		texto = "PULSA UNA CARTA PARA COMPRAR"
		if not _ofrece_arma: texto = "PUEDES RECLUTAR OTRO VOLUNTARIO"
		if not _ofrece_refuerzo: texto = "PUEDES REPARAR LA BARRICADA" if _expedicion else "PUEDES COMPRAR LA CARABINA"
		if _fase == "pausa": texto = "PAUSA  ·  " + texto
		if _ofrece_arma and (not _expedicion or not _puntos): _flecha(483,ORO)
		if _ofrece_refuerzo and (not _expedicion or not _puntos): _flecha(1117,Color("89ceee"))
	if not _duelo.is_empty():
		if _fase == "despejado": texto = _duelo.jefe.nombre.to_upper()+" HA CAÍDO"
		if _fase == "en_curso" and (_duelo.jefe.vida == 0 or _tramos.has(0) or not (_ofrece_arma or _ofrece_refuerzo)):
			texto = "DUELO  /  "+_duelo.jefe.nombre.to_upper() if not _tramos.has(0) else "BRECHA 02  /  PELOTÓN EXPUESTO"
			tono = ORO
			if _duelo.jefe.vida == 0:
				texto = "¡CUIDADO CON EL ÚLTIMO GOLPE!"
				tono = ROJO
	if _expedicion:
		if _fase=="preparacion":
			texto = "RECLUTA PARA EMPEZAR   ·   VETERANÍA %d" % _rango
			if _taller: texto = "RECLUTA  ·  VETERANÍA %d  ·  TALLER −5 %% XP" % _rango
		elif _fase=="en_curso" and _duelo.is_empty() and _tramos.has(0):
			texto="BRECHA   ·   MEJORA AL VOLUNTARIO [H]" if _puntos else "BRECHA   ·   EL PELOTÓN ESTÁ EXPUESTO"
			tono=ROJO
		elif _evolucion and _fase in ["pausa","en_curso"]:
			texto = "CENTINELA DISPONIBLE  ·  HABILIDADES  [H]"
			tono = ORO
		elif not _guia.is_empty() and _fase=="en_curso" and (_puntos>0 or not (_ofrece_arma or _ofrece_refuerzo)):
			texto=_guia
			tono=ORO if _puntos>0 else MENTA
		elif _puntos>0 and _duelo.get("jefe",{}).get("vida",1)>0:
			texto = "NIVEL %d  ·  HABILIDADES [H]  ·  %d PUNTO%s" % [_nivel,_puntos,"S" if _puntos>1 else ""]
			tono = ORO
		elif _proxima>0 and _fase=="en_curso" and _duelo.is_empty() and not (_ofrece_refuerzo or _ofrece_arma) and not _tramos.has(0):
			texto = "DAÑO ÚTIL = XP   ·   2 PUNTOS POR NIVEL"
	var ancho := MONO.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	for lado in [-1,1]:
		var borde: float = 800.+lado*(ancho*.5+22.)
		draw_line(Vector2(borde,699),Vector2(800+lado*(291 if _duracion and (_ofrece_arma or _ofrece_refuerzo) else 343),699),Color(tono,.55),2)
		draw_rect(Rect2(borde-3,696,6,6),tono)
	draw_string(MONO,Vector2(0,706),texto,HORIZONTAL_ALIGNMENT_CENTER,1600,21,tono)

func _flecha(x: int, color: Color) -> void:
	draw_rect(Rect2(x-16,680,32,38),Color("0c1724"))
	draw_rect(Rect2(x-4,685,8,15),color)
	draw_colored_polygon(PackedVector2Array([Vector2(x-13,698),Vector2(x+13,698),Vector2(x,712)]),color)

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
	if _ofrece_rifle: return
	if _duracion and _fase in ["preparacion","derrota","despejado"]:
		var inicio := _fase == "preparacion"
		var perdido := _fase == "derrota"
		var tono := ORO if inicio else ROJO if perdido else MENTA
		var titulo := "Resiste %d s" % _duracion if inicio else "Brecha %02d" % (_ultimo+1) if perdido else "Puesto a salvo"
		var detalle := "%d caminantes" % _total if inicio else "%d de %d eliminados" % [_bajas,_total]
		var consejo := "El pelotón dispara solo" if inicio else "Refuerza antes la línea" if perdido else _situacion
		if _aserradero and inicio: detalle += " + minijefe"
		if not _duelo.is_empty():
			detalle = _duelo.jefe.nombre+" derrotado" if not perdido else _duelo.ataque
			if perdido: consejo = "Refuerza antes del duelo"
		draw_string(MONO,Vector2(1200,738),"OBJETIVO" if inicio else "RESULTADO",HORIZONTAL_ALIGNMENT_LEFT,-1,21,tono)
		draw_string(TITULO,Vector2(1199,785),titulo,HORIZONTAL_ALIGNMENT_LEFT,-1,50,MARFIL)
		draw_string(TEXTO,Vector2(1200,826),detalle,HORIZONTAL_ALIGNMENT_LEFT,-1,28,tono)
		draw_string(TEXTO,Vector2(1200,862),consejo,HORIZONTAL_ALIGNMENT_LEFT,-1,24,MARFIL)
		return
	draw_string(MONO,Vector2(1200,738),"CARRIL 01  /  " + _modo.to_upper() if _fase in ["derrota","despejado"] else "CARRIL  01",HORIZONTAL_ALIGNMENT_LEFT,-1,21,ORO)
	if _fase not in ["derrota","despejado"]:
		draw_string(TITULO,Vector2(1199,785),_modo,HORIZONTAL_ALIGNMENT_LEFT,-1,53,MARFIL)
	if _fase == "preparacion": return
	if _fase in ["derrota","despejado"]:
		var motivo := "Golpe final · brecha %02d" % (_ultimo+1) if _fase == "derrota" else "Puesto defendido"
		draw_string(TEXTO,Vector2(1200,780),motivo,HORIZONTAL_ALIGNMENT_LEFT,360,26,ROJO if _fase == "derrota" else MENTA)
		return
	var texto := "%d en contacto" % _contactos if _contactos else "En pausa" if _fase == "pausa" else "En marcha"
	if _expedicion and _fase=="en_curso" and not _contactos and not _zona:
		texto="Brecha abierta" if _tramos.has(0) else "A cubierto"
	if not _duelo.is_empty(): texto = "Ataque %d de %d" % [_duelo.indice+1,[4,3,6][_zona]] if _duelo.indice >= 0 else "Entrada del líder"
	if _zona==2 and not _duelo.is_empty() and _duelo.indice>=0:
		var etapa:=floori(_duelo.indice/2.)
		texto="Fase %d de 3   ·   "%(etapa+1)+Region.FASES[etapa]
	draw_string(TEXTO,Vector2(1200,826),texto,HORIZONTAL_ALIGNMENT_LEFT,-1,28,ROJO if _contactos or _tramos.has(0) else MENTA)
	draw_string(TEXTO,Vector2(1200,862),_situacion,HORIZONTAL_ALIGNMENT_LEFT,-1,24,MARFIL)

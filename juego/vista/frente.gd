extends Node2D
## Proyección del estado en el escenario. No conoce el reloj ni las reglas.
const Identidad=preload("res://vista/identidad.gd")
const Sacos=preload("res://vista/parapeto.gd")
var _cuerpo := preload("res://vista/cuerpos.gd").new()
var _armas := {}
var _chispas: Array[Dictionary] = []
var reducido := false
const PIES := Vector2(214, 724)
const BOCA := Vector2(304, 515)
const SUELO := 722.
const LINEA := 429.
const ESCALA := .91
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const CLARO := Color("fff3dc")
const AMBAR := Color("ffbf51")
const AGUA := Color("93e1d7")
const OSCURO := Color("0d1826")

@export var panel_ensayo := true
var _estado: Dictionary
var _tiros := {}
var _equipado := -100
var _refuerzo := -100
func equipar():
	_equipado=_estado.paso
var _heridas := {}
var _derribos := {}
var _impactos := {}
var _caidas: Array[Dictionary] = []
var _fin := 0.
var _semilla: int
var _hz: int
var _total: int
var _pausa := false
var _figuras := Node2D.new()
var _cruce := Node2D.new()

func _ready() -> void:
	_figuras.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var piel := ShaderMaterial.new()
	piel.shader = preload("res://vista/figuras.gdshader")
	_figuras.material = piel
	_figuras.draw.connect(_personajes)
	add_child(_figuras)
	_cruce.texture_filter = _figuras.texture_filter
	_cruce.material = piel
	_cruce.z_index = 1
	_cruce.draw.connect(_infiltrados)
	add_child(_cruce)
	move_child(_cruce,0)
	$Panel.draw.connect(_panel)

func iniciar(semilla: int, hz: int, total: int) -> void:
	_semilla = semilla
	_hz = hz
	_total = total
	_tiros.clear()
	_equipado=-100
	_refuerzo=-100
	_armas.clear()
	_chispas.clear()
	_heridas.clear()
	_derribos.clear()
	_impactos.clear()
	_caidas.clear()
	_fin = 0.

func presentar(estado: Dictionary, eventos: Array, pausa: bool, delta: float) -> void:
	_estado = estado
	if estado.has("tramos"):
		# Orden de profundidad solo en la copia de presentación.
		estado.enemigos.sort_custom(func(a,b): return _pie(a).y < _pie(b).y)
	_pausa = pausa
	for e in eventos:
		match e.tipo:
			"recluta":
				if e.id>1 and not estado.defensores[e.id-1].has("exploradora"): _refuerzo=e.paso
			"tiro": _tiros[e.tirador] = e.duplicate()
			"contacto": _heridas[e.defensor] = e.paso
			"caida": _derribos[e.id] = e.paso
			"impacto":
				_impactos[e.id] = e.paso
				_chispas.append(e)
			"baja": _caidas.append(e)
	if estado.estado in ["despejado", "derrota"]:
		_fin += delta
	while not _caidas.is_empty() and _edad(_caidas[0].paso) > 1.8:
		_impactos.erase(_caidas.pop_front().id)
	while not _chispas.is_empty() and _edad(_chispas[0].paso) > .32:
		_chispas.pop_front()
	for d in estado.defensores:
		_preparar_arma(d)
	queue_redraw()
	_figuras.queue_redraw()
	if not panel_ensayo: _cruce.queue_redraw()
	$Panel.queue_redraw()

func _edad(paso: int) -> float:
	return float(_estado.paso - paso) / _hz + _fin

func _pie(z: Dictionary) -> Vector2:
	if z.has("tramo"):
		var x: float = BOCA.x + z.distancia*ESCALA
		var y: float = 656.+34.*z.tramo
		# Escalonar a quienes comparten tramo sin desplazar su punto de contacto lógico.
		var punto := Vector2(x+((z.id*23)%65)-15, y+((z.id*17)%19)-8)
		if _estado.get("aserradero",false):
			# Romper el bloque de siluetas durante la marcha. El embudo se
			# cierra al salir del foco y antes del contacto con la defensa.
			var apertura:=smoothstep(235.,520.,z.distancia)*(1.-smoothstep(814.,1100.,z.distancia))
			punto+=Vector2(float((z.id*89)%251)-112.,(z.tramo-2)*18.)*apertura
			punto = punto.lerp(Vector2(1396,635),smoothstep(973,1210,z.distancia))
		return punto
	return Vector2(LINEA + z.distancia * ESCALA, SUELO - (z.id % 3) * 11.)

func _sombra(lugar: Vector2, radio: float) -> void:
	draw_set_transform(lugar, 0., Vector2(1., .15))
	for i in 5:
		draw_circle(Vector2.ZERO, radio * (1. - i * .12), Color(.015, .02, .06, .30))
	draw_set_transform_matrix(Transform2D.IDENTITY)

# Sombra difusa sobre el fondo, antes de pintar cualquier figura.
# La altura del centro acompaña el cambio de postura.
func _contraste(id:int) -> void:
	var k:=_tam(id)
	var centro:=_puesto(id)-Vector2(0,149 if _rodilla(id) else 193)*k
	draw_set_transform(centro,0.,Vector2(1.,1.09)*k)
	for i in 12:
		draw_circle(Vector2.ZERO,178.-i*9.,Color(.018,.034,.09,.036))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw() -> void:
	if _estado.is_empty(): return
	for d in _estado.defensores:
		if d.vida > 0:
			_contraste(d.id)
			_sombra(_puesto(d.id),110.*_tam(d.id))
			if _rodilla(d.id): _sombra(_puesto(d.id)-Vector2(45,0),58.)
		elif _derribos.has(d.id) and _edad(_derribos[d.id]) < 1.6: _sombra(_puesto(d.id)-Vector2(50,0),110.)
	for z in _estado.enemigos:
		if not z.has("lider"): _sombra(_pie(z), 80.)
	for z in _caidas:
		if _edad(z.paso)<1.36: _sombra(_pie(z)+Vector2(74,0)*smoothstep(.15,.83,_edad(z.paso)),104.)


func _personajes() -> void:
	if _estado.is_empty(): return
	_caminantes(_figuras,false)
	var filas:Array=_estado.defensores.duplicate()
	filas.sort_custom(func(a,b):return _puesto(a.id).y<_puesto(b.id).y)
	for d in filas: _voluntario(d)
	for d in filas:
		if not _fortificado(d.id): continue
		var pie:=_puesto(d.id)
		var k:=.526*_tam(d.id)
		var alto:float=(231. if _rodilla(d.id) else 330.)*k
		Sacos.pintar(_figuras,pie.x+199*k,pie.y,alto,103.*k,float(_estado.tramos[0])/_estado.resistencia)
	_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)

func _infiltrados() -> void:
	if not panel_ensayo and not _estado.is_empty(): _caminantes(_cruce,true)

func _caminantes(capa: Node2D, delante: bool) -> void:
	for z in _caidas: _caminante(capa,delante,z,_edad(z.paso))
	for z in _estado.enemigos:
		if not z.has("lider"): _caminante(capa,delante,z,-1.)
	capa.draw_set_transform_matrix(Transform2D.IDENTITY)

func _altura(z: Dictionary) -> float:
	var alto: float = 184.+z.get("tramo",2)*12.+(z.id%3)*5.
	if z.get("corredor",false): alto*=.95
	if _estado.get("aserradero",false): alto *= 1.-.33*smoothstep(980,1200,z.distancia)
	return alto

func _caminante(capa: Node2D, delante: bool, z: Dictionary, muerte: float) -> void:
	var cruzo: bool = z.has("tramo") and z.distancia < _estado.frente[z.tramo] - 25
	if delante != cruzo: return
	var escala := _altura(z)/467.
	var golpe := _edad(z.get("golpe",-1000))
	var quieto: bool = not z.get("objetivo","").is_empty()
	var carga := 0.
	if quieto and muerte<0. and golpe>.5 and _fin==0.:
		carga = smoothstep(0.,1.,1.-float(z.ataque-_estado.paso)/16.)
	var herida := _edad(_impactos.get(z.id,-100))
	var fondo := smoothstep(980,1200,z.distancia) if _estado.get("aserradero",false) else 0.
	var tinte:Color=[Color("c7dce0"),Color("e1deb7"),Color("f7c5a4"),Color("b3cfb6")][z.id%4]
	var color := tinte.darkened(fondo*.53+.055*(2.-float(z.get("tramo",2)))) + Color(1.,.51,.21,0)*(1.-smoothstep(0,.15,herida))
	color = color.lerp(Color("908493"),smoothstep(.22,.96,muerte)*.62)
	color.a = 1.-smoothstep(1.13,1.8,muerte)
	_cuerpo.colocar(capa,_pie(z),escala,color)
	var corredor:bool=z.get("corredor",false)
	var avance:float=(z.origen-z.distancia)*ESCALA/((274. if corredor else 78.)*escala)+z.id*.713
	_cuerpo.p.caminante(_estado.paso/60.+z.id*2.7+_fin,z.id,avance,quieto,golpe,carga,herida,muerte,corredor)
	_cuerpo.zombie(corredor)
	if corredor and muerte<0.:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var encima:=_pie(z)+Vector2(-48 if not quieto else -21,-_altura(z)-16)
		for j in 2:
			var centro:=encima+Vector2(15*j,0)
			var marca:=PackedVector2Array([centro+Vector2(8,-9),centro+Vector2(0,0),centro+Vector2(8,9)])
			capa.draw_polyline(marca,Color("351619"),10.)
			capa.draw_polyline(marca,Color("ff9042"),5.)

func _puesto(id: int) -> Vector2:
	if _estado.get("eras",false):
		if _estado.defensores[id-1].has("exploradora"): return Vector2(184,459)
		var previos:=0
		for i in (id-1):
			if not _estado.defensores[i].has("exploradora"): previos+=1
		return Vector2(249,725) if previos==0 else Vector2(94,669)
	return PIES if id == 1 else Vector2(102,656)

func _tam(id: int) -> float:
	if _estado.get("eras",false):
		if _estado.defensores[id-1].has("exploradora"): return .82
		return 1. if _puesto(id).x==249 else .91
	return 1. if id == 1 else .91 if id==2 else .82


func _blanco(b: Dictionary) -> Vector2:
	if b.get("lider",false) and _estado.has("duelo"):
		var d: Dictionary = _estado.duelo
		var salto := clampf(float(d.edad-d.salida)/(d.aterrizaje-d.salida),0.,1.)
		return Vector2(BOCA.x+b.distancia*ESCALA,462.-508.*salto*(1.-salto))
	return _pie(b)-Vector2(10,_altura(b)*.69)

func _rodilla(id:int)->bool:
	if _estado.defensores.size()<2 or _puesto(id).y<720.: return false
	for otro in _estado.defensores:
		if otro.id!=id and not otro.has("exploradora"): return true
	return false

func _apoyar(id:int,retraso:=0.):
	if _rodilla(id):
		var peso:=1. if reducido else smoothstep(0.,.34,_edad(_refuerzo)-retraso)
		_cuerpo.p.apoyar(peso)

func identidad(id:int)->int:
	if _estado.defensores[id-1].has("exploradora"): return 0
	var indice:=0
	for i in (id-1):
		if not _estado.defensores[i].has("exploradora"): indice+=1
	return indice

func _fortificado(id:int)->bool:
	return _puesto(id).y>=720. and "sacos" in _estado.get("talentos",[]) and _estado.get("tramos",[]).size()>0 and _estado.tramos[0]>0

func _gesto(id:int,accion:Vector2):
	if _fortificado(id): _cuerpo.p.cubrir(_cuerpo.p.gesto)
	if accion.y>0.: _cuerpo.p.vigilar(int(accion.x),accion.y)

func _preparar_arma(d: Dictionary) -> void:
	var id: int = d.id
	var tiro: Dictionary = _tiros.get(id,{})
	var edad := _edad(tiro.get("paso",-100))
	var muerte := _edad(_derribos[id]) if _derribos.has(id) else -1.
	var clase:=int(d.get("exploradora",false))
	var rifle: bool = not clase and _estado.mejorada and (edad>.12 or tiro.get("carabina",true))
	var recarga: bool = d.disparos>0 and d.disparos%6==0 and muerte<0.
	var blanco := Vector2(1100,558)
	var cerca := INF
	for z in _estado.enemigos:
		if clase and z.id==tiro.get("objetivo",-1):
			cerca=z.distancia
			blanco=_blanco(z)
			break
		if z.distancia<cerca:
			cerca=z.distancia
			blanco=_blanco(z)
	var boca := _puesto(id)+Vector2(117 if rifle else 112,-192 if rifle else -207)*_tam(id)
	var angulo := clampf((blanco-boca).angle(),-.36,.36)
	if cerca==INF: angulo=.36*smoothstep(.12,.48,edad)
	var t: float = _estado.paso/60.+id*1.6+_fin
	var herida := _edad(_heridas.get(id,-100))
	_cuerpo.colocar(_figuras,_puesto(id),.526*_tam(id),Color.WHITE)
	var tiempo_carga:float=d.get("arma",_estado.get("arma",{})).get("intervalo",41)/60.
	var desde:=10. if reducido else _edad(_equipado)
	var piezas:Array=[] if clase else _estado.get("talentos",[])
	if cerca!=INF and muerte<0.:
		# La línea de mira parte del arma en reposo. El retroceso no corrige su propio ángulo.
		_cuerpo.p.soldado(t,0.,herida,-1.,rifle,false,angulo,clase,piezas,tiempo_carga,desde)
		_apoyar(id)
		var salida:Vector2=_cuerpo.base*_cuerpo.p.muzzle
		angulo=clampf((blanco-salida).angle(),-.44,.44)
	_cuerpo.p.soldado(t,edad,herida,muerte,rifle,recarga,angulo,clase,piezas,tiempo_carga,desde)
	_apoyar(id)
	var accion:=Vector2.ZERO
	if not reducido and cerca==INF and muerte<0. and edad>.8 and herida>.6 and _estado.estado!="derrota":
		accion=Identidad.gesto(_estado.paso,id)
	_gesto(id,accion)
	_armas[id]={"accion":accion,"boca":_cuerpo.base*_cuerpo.p.muzzle,"rayo":_cuerpo.p.barrel,"tiempo":t,
		"clase":clase,"piezas":piezas,"tiro":edad,"golpe":herida,"muerte":muerte,"rifle":rifle,"cambio":recarga,"angulo":angulo,"intervalo":tiempo_carga,"desde":desde}
	if not tiro.is_empty() and not tiro.has("salida"):
		_cuerpo.p.soldado(t-edad,0.,maxf(0.,herida-edad),-1.,tiro.carabina and not clase,false,angulo,clase,piezas,tiempo_carga,maxf(0.,desde-edad))
		_apoyar(id,edad)
		tiro.salida=_cuerpo.base*_cuerpo.p.muzzle
		tiro.casquillo=_cuerpo.base*_cuerpo.p.shell

func _voluntario(d: Dictionary) -> void:
	var id: int = d.id
	var a: Dictionary = _armas[id]
	if d.vida <= 0 and (a.muerte<0. or a.muerte>1.6): return
	var color := Color.WHITE if id == 1 else Color(.93,.97,1.07)
	color += Color(.65,-.4,-.4,0)*(1.-smoothstep(0,.28,a.golpe))
	color.a = 1.-smoothstep(1.,1.6,a.muerte)
	_cuerpo.identidad=identidad(id)
	_cuerpo.fogonazo=(.34 if reducido else 1.)*(1.-smoothstep(.0,.115,a.tiro))
	_cuerpo.colocar(_figuras,_puesto(id),.526*_tam(id),color)
	_cuerpo.p.soldado(a.tiempo,a.tiro,a.golpe,a.muerte,a.rifle,a.cambio,a.angulo,a.clase,a.piezas,a.intervalo,a.desde)
	_apoyar(id)
	_gesto(id,a.accion)
	_cuerpo.soldier(a.rifle,a.piezas)

func _rotulo(txt: String, pos: Vector2, fuente: Font, tam: int, color: Color) -> void:
	$Panel.draw_string(fuente, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _destello(id: int) -> void:
	var a: Dictionary = _armas[id]
	var flash := maxf(0., 1. - a.tiro / .106)
	if reducido: flash *= .55
	if flash > 0.:
		var punto: Vector2 = a.boca
		for i in 8:
			$Panel.draw_circle(punto, (78 - 8*i)*flash, Color(1,.52,.08,.096))
		$Panel.draw_set_transform(punto, a.rayo.angle(), Vector2.ONE*flash)
		var destello := PackedVector2Array([Vector2.ZERO,Vector2(12,-5),Vector2(9,-20),
			Vector2(25,-8),Vector2(52,-14),Vector2(41,-4),Vector2(86,0),
			Vector2(37,5),Vector2(48,13),Vector2(24,7),Vector2(13,18),Vector2(14,4)])
		$Panel.draw_colored_polygon(destello, Color("7dffae") if a.clase else Color("7adeff") if a.rifle else Color("ffbf4d"))
		$Panel.draw_set_transform(punto, a.rayo.angle(), Vector2.ONE*flash*.68)
		$Panel.draw_colored_polygon(destello, Color("fffcd5"))
		$Panel.draw_set_transform_matrix(Transform2D.IDENTITY)


	if reducido or a.tiro>=.68: return
	var t: float = a.tiro
	var origen: Vector2 = _tiros[id].casquillo
	var pos := origen+Vector2(-t*156.,minf(_puesto(id).y-origen.y,-210*t+950*t*t))
	$Panel.draw_set_transform(pos,t*24.)
	$Panel.draw_rect(Rect2(-5,-2,10,5),Color("984222"))
	$Panel.draw_rect(Rect2(-4,-2,8,3),Color("ffde83"))
	$Panel.draw_set_transform_matrix(Transform2D.IDENTITY)
	for i in 5:
		var humo: Vector2 = _tiros[id].salida+Vector2(7+i*4+32*t,-(37+i*12)*t)
		$Panel.draw_circle(humo,4.+17.*t,Color(.85,.89,.92,.16*(1.-t/.68)))

func _impacto(e: Dictionary) -> void:
	var centro := _blanco(e)
	var t := _edad(e.paso)/.32
	var color := Color("77ffad") if e.get("exploradora",false) else Color("9ef8ff") if e.carabina else Color("ffcd74")
	for i in (3 if reducido else 11):
		var dir := Vector2.from_angle(e.id+i*2.39)
		var pos := centro+dir*(5.+i*8.)*sqrt(t)+Vector2(22*t,52*t*t)
		$Panel.draw_line(pos-dir*13.*(1.-t),pos,Color(color if i%3 else Color("ee4935"),1.-t),3+i%3)
	if e.get("exploradora",false) and e.get("corredor",false):
		$Panel.draw_arc(centro,20+40*t,0.,TAU,24,Color(color,1.-t),5.)
	if reducido or t>.33: return
	for i in 4:
		var r := Vector2.from_angle(.32+i*PI*.5)
		$Panel.draw_line(centro,centro+r*(28.-80.*t),Color("fff7d6"),5.)

func _polvo(pie: Vector2, edad: float) -> void:
	if reducido or edad<0. or edad>.46: return
	var u := edad/.46
	for i in 15:
		var pos := pie+Vector2((i*57%229-114)*sqrt(u),-(i*47%44)*sin(PI*u))
		$Panel.draw_rect(Rect2(pos,Vector2(14+i%10,6+i%7)),Color(.85,.59,.34,.44*(1.-u)))

func _panel() -> void:
	if _estado.is_empty(): return
	for bala in _estado.balas:
		var punta := Vector2(LINEA + ESCALA*bala.distancia, BOCA.y + 42.*minf(1., bala.distancia/850.))
		var cola := punta - Vector2(82, 4)
		if bala.has("tramo"):
			var tiro: Dictionary = _tiros.get(bala.tirador,{})
			var origen: Vector2 = tiro.get("salida",_armas[bala.tirador].boca)
			var objetivo := Vector2(BOCA.x+bala.alcance*ESCALA,509.+bala.tramo*24.)
			var cerca := INF
			for z in _estado.enemigos:
				if bala.has("objetivo") and z.id!=bala.objetivo: continue
				if z.id in bala.tocados or z.distancia < bala.distancia or z.distancia>=cerca: continue
				cerca = z.distancia
				objetivo = _blanco(z)
			if bala.has("objetivo") and cerca!=INF:
				for j in 4:
					var v:=Vector2.from_angle(PI*.5*j)
					var c:=objetivo+v*28
					$Panel.draw_line(c-v.orthogonal()*7,c+v.orthogonal()*7,Color("79ffb4"),4.)
				if not reducido:
					$Panel.draw_line(origen,objetivo,Color("74ffb54f"),2.)
			var alcance: float = bala.alcance if cerca==INF else cerca
			punta = origen.lerp(objetivo,minf(1.,float(bala.distancia-bala.origen)/maxf(1,alcance-bala.origen)))
			if bala.distancia > alcance: punta.x += (bala.distancia-alcance)*ESCALA
			cola = punta-(punta-origen).limit_length(86.)
		var verde:bool=bala.get("exploradora",false)
		if verde:
			var dir:=(punta-cola).normalized()
			for i in [-1,1]:
				$Panel.draw_line(cola+dir.orthogonal()*i*8.,punta,Color("50ffb4"),3.)
		var tono := Color("83ffbb") if verde else Color("94f2ff") if bala.get("carabina",false) else Color("ffdc87")
		$Panel.draw_line(cola,punta,Color(tono,.26),8.)
		$Panel.draw_line(cola,punta,tono,2.5)
		$Panel.draw_line(punta.lerp(cola,.21),punta,Color("ffffed"),4.)
	for id in _tiros: _destello(id)
	for e in _chispas: _impacto(e)
	for e in _caidas: _polvo(_pie(e)+Vector2(83,0),_edad(e.paso)-.79)
	for id in _derribos: _polvo(_puesto(id)-Vector2(49,0),_edad(_derribos[id])-.78)
	if not panel_ensayo:
		var rojo := 1.-smoothstep(0.,.36,_edad(maxi(_heridas.get(1,-100),_heridas.get(2,-100))))
		if rojo > 0. and not reducido: $Panel.draw_rect(Rect2(-200,-120,2300,1060),Color(.9,.06,.02,.15*rojo))
		for z in _estado.enemigos:
			if z.has("lider"): continue
			if not _impactos.has(z.id) and z.objetivo.is_empty(): continue
			var pos := _pie(z)-Vector2(28,_altura(z)+(41. if z.get("corredor",false) else 18.))
			$Panel.draw_rect(Rect2(pos,Vector2(56,9)),Color("180e17"))
			$Panel.draw_rect(Rect2(pos+Vector2(2,2),Vector2(52.*z.vida/z.vida_max,5)),Color("fd7159"))
		return
	for i in 44:
		$Panel.draw_rect(Rect2(0,i*4,1600,4), Color(.024,.043,.08,.97*pow(1.-i/44.,1.3)))
	$Panel.draw_rect(Rect2(0,766,1600,134),Color("0b1622f5"))
	_rotulo("EL PINAR",Vector2(48,66),TITULO,64,CLARO)
	_rotulo("ENSAYO   /   SEMILLA %d" % _semilla,Vector2(51,98),MONO,18,AMBAR)
	var valores := [str(_estado.monedas), "%d / %d" % [_estado.bajas,_total], str(_estado.disparos), "%.2f s" % (float(_estado.paso)/_hz)]
	for i in 4:
		var x := 731 + 212*i
		_rotulo(["MONEDAS","BAJAS","DISPAROS","TIEMPO"][i], Vector2(x,46), MONO,18, AGUA if i else AMBAR)
		_rotulo(valores[i], Vector2(x,94), TITULO,52,CLARO)
	var estado := "En pausa" if _pausa else "Oleada de prueba"
	if _estado.estado == "despejado": estado = "Oleada despejada"
	if _estado.estado == "derrota": estado = "Defensa perdida"
	_rotulo(estado,Vector2(47,826),TITULO,52,CLARO)
	_rotulo("PASO %04d   /   %d POR SEGUNDO" % [_estado.paso, _hz],Vector2(49,861),MONO,17,AGUA)

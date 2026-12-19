extends Node2D
## Proyección del estado en el escenario. No conoce el reloj ni las reglas.
const Iconos := preload("res://partida/iconos.gd")
const HUMANO := preload("res://arte/supervivientes.png")
const CAMINANTE := preload("res://arte/zombis.png")
const CAIDA := preload("res://arte/caidas.png")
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
			"tiro": _tiros[e.tirador] = e.paso
			"contacto": _heridas[e.defensor] = e.paso
			"caida": _derribos[e.id] = e.paso
			"impacto": _impactos[e.id] = e.paso
			"baja": _caidas.append(e)
	if estado.estado in ["despejado", "derrota"]:
		_fin += delta
	while not _caidas.is_empty() and _edad(_caidas[0].paso) > 1.8:
		_impactos.erase(_caidas.pop_front().id)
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
			punto = punto.lerp(Vector2(1396,635),smoothstep(973,1210,z.distancia))
		return punto
	return Vector2(LINEA + z.distancia * ESCALA, SUELO - (z.id % 3) * 11.)

func _sombra(lugar: Vector2, radio: float) -> void:
	draw_set_transform(lugar, 0., Vector2(1., .15))
	for i in 5:
		draw_circle(Vector2.ZERO, radio * (1. - i * .12), Color(.015, .02, .06, .30))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw() -> void:
	if _estado.is_empty(): return
	for d in _estado.defensores:
		if d.vida > 0: _sombra(_puesto(d.id), 110.*_tam(d.id))
		elif _derribos.has(d.id) and _edad(_derribos[d.id]) < 1.6: _sombra(_puesto(d.id)-Vector2(50,0),110.)
	for z in _estado.enemigos:
		if not z.has("lider"): _sombra(_pie(z), 80.)

func _personajes() -> void:
	if _estado.is_empty(): return
	for cadaver in _caidas:
		var edad := _edad(cadaver.paso)
		var fase := 0 if edad < .09 else 1 if edad < .19 else 2 if edad < .32 else 3
		var lugar := _pie(cadaver) + Vector2(85. * smoothstep(0., .45, edad), 0.)
		var origen := Vector2(-[198,165,127,98][fase], -245) * .81
		var tinta := Color(.78,.74,.77, 1. - smoothstep(.8, 1.8, edad))
		_figuras.draw_texture_rect_region(CAIDA, Rect2(lugar + origen, Vector2(384,251)*.81), Rect2(fase*384,0,384,251), tinta)
	_caminantes(_figuras,false)
	_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)
	for i in range(_estado.defensores.size()-1,-1,-1): _voluntario(_estado.defensores[i])

func _infiltrados() -> void:
	if not panel_ensayo and not _estado.is_empty(): _caminantes(_cruce,true)

func _caminantes(capa: Node2D, delante: bool) -> void:
	for z in _estado.enemigos:
		if z.has("lider"): continue
		var cruzo: bool = z.has("tramo") and z.distancia < _estado.frente[z.tramo] - 25
		if delante != cruzo: continue
		var paso := int((z.origen - z.distancia) / 25.) % 4
		var garra := 0.
		if z.has("tramo"):
			var edad := _edad(z.golpe)
			var prepara := maxf(0.,1.-float(z.ataque-_estado.paso)/10.) if not z.objetivo.is_empty() and edad > .5 and _fin == 0. else 0.
			garra = (1.-smoothstep(.06,.4,edad)) - .32*prepara
			if not z.objetivo.is_empty(): paso = 0 if garra > .1 else 2
		var ancho: int = [311,259,306,250][paso]
		var origen := Rect2([4,321,635,962][paso],6,ancho,299)
		var golpe := maxf(0., 1. - _edad(_impactos.get(z.id, -100)) / .21)
		var alto: float = 216. + z.id % 3 * 5.
		if z.has("tramo"): alto = 184.+z.tramo*12.+(z.id%3)*5.
		var fondo := smoothstep(980,1200,z.distancia) if _estado.get("aserradero",false) else 0.
		alto *= 1.-.33*fondo
		var w := alto * ancho / 299.
		var barrera: bool = z.get("objetivo","") == "muro"
		capa.draw_set_transform(_pie(z), .16 * golpe-(.43 if barrera else .24)*garra)
		var color := Color(.94,.99,1.05).darkened(fondo*.58) + Color(1.,.51,.21,0)*golpe
		capa.draw_texture_rect_region(CAMINANTE, Rect2(-w*[.60,.66,.53,.63][paso],-alto,w,alto), origen, color)

func _puesto(id: int) -> Vector2:
	return PIES if id == 1 else Vector2(102,656)

func _tam(id: int) -> float:
	return 1. if id == 1 else .91

func _boca(id: int, mejorada: bool) -> Vector2:
	return _puesto(id) + (BOCA-PIES+Vector2(43,-3) if mejorada else BOCA-PIES)*_tam(id)

func _voluntario(d: Dictionary) -> void:
	var id: int = d.id
	if d.vida <= 0:
		if _derribos.has(id): _derribo(_edad(_derribos[id]),id)
		_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var lugar := _puesto(id)
	var tam := _tam(id)
	var tinte := Color.WHITE if id == 1 else Color(.76,.92,1.12)
	_figuras.draw_set_transform(lugar,0.,Vector2.ONE*tam)
	_figuras.draw_texture_rect_region(HUMANO,Rect2(-112,-121,216,122),Rect2(36,262,415,234),tinte)
	var retroceso := maxf(0.,1.-_edad(_tiros.get(id,-100))/.16)
	var herida := 1.-smoothstep(.0,.32,_edad(_heridas.get(id,-100)))
	_figuras.draw_set_transform(lugar+Vector2(-4.*retroceso,-120)*tam,-.048*retroceso-.18*herida,Vector2.ONE*tam)
	_figuras.draw_texture_rect_region(HUMANO,Rect2(-112,-134,216,135),Rect2(36,6,415,260),tinte+Color(.8,.33,.06,0)*retroceso+Color(.65,-.4,-.4,0)*herida)
	if _estado.mejorada: Iconos.fusil(_figuras,Vector2(34,-96),1.18)
	_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)

func _derribo(edad: float, id: int) -> void:
	if edad >= 1.6: return
	var t := smoothstep(.04,.64,edad)
	var giro := -1.28*t
	# El talón se levanta al caer. La cadera enlaza ambas partes del atlas.
	var pies := _puesto(id)+Vector2((52 if id == 1 else 155)*t,-48*t-26*sin(t*PI))
	var cadera := pies+Vector2(0,-120).rotated(giro)
	var color := Color.WHITE.lerp(Color("988995"),t)
	color.a = 1.-smoothstep(1.,1.6,edad)
	_figuras.draw_set_transform(pies,giro)
	_figuras.draw_texture_rect_region(HUMANO,Rect2(-112,-121,216,122),Rect2(36,262,415,234),color)
	_figuras.draw_set_transform(cadera,-1.67*smoothstep(0.,.58,edad))
	_figuras.draw_texture_rect_region(HUMANO,Rect2(-112,-134,216,135),Rect2(36,6,415,260),color)

func _rotulo(txt: String, pos: Vector2, fuente: Font, tam: int, color: Color) -> void:
	$Panel.draw_string(fuente, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _destello(id: int) -> void:
	var flash := maxf(0., 1. - _edad(_tiros[id]) / .1)
	if flash > 0.:
		var punto := _boca(id,_estado.mejorada) - Vector2(8,5)*flash
		for i in 8:
			$Panel.draw_circle(punto, (78 - 8*i)*flash, Color(1,.52,.08,.096))
		$Panel.draw_set_transform(punto, 0., Vector2.ONE*flash)
		var destello := PackedVector2Array([Vector2.ZERO,Vector2(12,-5),Vector2(9,-20),
			Vector2(25,-8),Vector2(52,-14),Vector2(41,-4),Vector2(86,0),
			Vector2(37,5),Vector2(48,13),Vector2(24,7),Vector2(13,18),Vector2(14,4)])
		$Panel.draw_colored_polygon(destello, Color("ffbf4d"))
		$Panel.draw_set_transform(punto, 0., Vector2.ONE*flash*.68)
		$Panel.draw_colored_polygon(destello, Color("fffcd5"))
		$Panel.draw_set_transform_matrix(Transform2D.IDENTITY)

func _panel() -> void:
	if _estado.is_empty(): return
	for bala in _estado.balas:
		var punta := Vector2(LINEA + ESCALA*bala.distancia, BOCA.y + 42.*minf(1., bala.distancia/850.))
		var cola := punta - Vector2(82, 4)
		if bala.has("tramo"):
			var altura: float = 509.+bala.tramo*24.
			if bala.has("lider"):
				var d: Dictionary = _estado.duelo
				var salto := clampf(float(d.edad-d.salida)/(d.aterrizaje-d.salida),0.,1.)
				altura = 462.-460.*salto*(1.-salto)
			var origen := _boca(bala.tirador,bala.get("carabina",false))
			var objetivo := Vector2(BOCA.x+bala.alcance*ESCALA,altura)
			punta = origen.lerp(objetivo,minf(1.,float(bala.distancia-bala.origen)/maxi(1,bala.alcance-bala.origen)))
			if bala.distancia > bala.alcance: punta.x += (bala.distancia-bala.alcance)*ESCALA
			cola = punta-(punta-origen).limit_length(72.)
		$Panel.draw_line(cola, punta, Color("ff8d3060"), 7.)
		$Panel.draw_line(cola, punta, Color("94f2ff") if bala.get("carabina",false) else Color("ffdc87"), 2.)
	for id in _tiros: _destello(id)
	if not panel_ensayo:
		var rojo := 1.-smoothstep(0.,.36,_edad(maxi(_heridas.get(1,-100),_heridas.get(2,-100))))
		if rojo > 0.: $Panel.draw_rect(Rect2(-200,-120,2300,1060),Color(.9,.06,.02,.15*rojo))
		for z in _estado.enemigos:
			if z.has("lider"): continue
			if not _impactos.has(z.id) and z.objetivo.is_empty(): continue
			var pos := _pie(z)-Vector2(28,212.+z.tramo*12.)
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

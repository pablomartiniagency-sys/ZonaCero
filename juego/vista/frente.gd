extends Node2D
## Proyección del estado en el escenario. No conoce el reloj ni las reglas.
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
var _ultimo_tiro := -100
var _impactos := {}
var _caidas: Array[Dictionary] = []
var _fin := 0.
var _semilla: int
var _hz: int
var _total: int
var _pausa := false
var _figuras := Node2D.new()

func _ready() -> void:
	_figuras.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var piel := ShaderMaterial.new()
	piel.shader = preload("res://vista/figuras.gdshader")
	_figuras.material = piel
	_figuras.draw.connect(_personajes)
	add_child(_figuras)
	$Panel.draw.connect(_panel)

func iniciar(semilla: int, hz: int, total: int) -> void:
	_semilla = semilla
	_hz = hz
	_total = total
	_ultimo_tiro = -100
	_impactos.clear()
	_caidas.clear()
	_fin = 0.

func presentar(estado: Dictionary, eventos: Array, pausa: bool, delta: float) -> void:
	_estado = estado
	_pausa = pausa
	for e in eventos:
		match e.tipo:
			"tiro": _ultimo_tiro = e.paso
			"impacto": _impactos[e.id] = e.paso
			"baja": _caidas.append(e)
	if estado.estado in ["despejado", "derrota"]:
		_fin += delta
	while not _caidas.is_empty() and _edad(_caidas[0].paso) > 1.8:
		_impactos.erase(_caidas.pop_front().id)
	queue_redraw()
	_figuras.queue_redraw()
	$Panel.queue_redraw()

func _edad(paso: int) -> float:
	return float(_estado.paso - paso) / _hz + _fin

func _pie(z: Dictionary) -> Vector2:
	return Vector2(LINEA + z.distancia * ESCALA, SUELO - (z.id % 3) * 11.)

func _sombra(lugar: Vector2, radio: float) -> void:
	draw_set_transform(lugar, 0., Vector2(1., .15))
	for i in 5:
		draw_circle(Vector2.ZERO, radio * (1. - i * .12), Color(.015, .02, .06, .30))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw() -> void:
	if _estado.is_empty(): return
	if _estado.vida > 0: _sombra(PIES, 110.)
	for z in _estado.enemigos:
		_sombra(_pie(z), 80.)

func _personajes() -> void:
	if _estado.is_empty(): return
	for cadaver in _caidas:
		var edad := _edad(cadaver.paso)
		var fase := 0 if edad < .09 else 1 if edad < .19 else 2 if edad < .32 else 3
		var lugar := _pie(cadaver) + Vector2(85. * smoothstep(0., .45, edad), 0.)
		var origen := Vector2(-[198,165,127,98][fase], -245) * .81
		var tinta := Color(.78,.74,.77, 1. - smoothstep(.8, 1.8, edad))
		_figuras.draw_texture_rect_region(CAIDA, Rect2(lugar + origen, Vector2(384,251)*.81), Rect2(fase*384,0,384,251), tinta)
	for z in _estado.enemigos:
		var paso := int((z.origen - z.distancia) / 25.) % 4
		var ancho: int = [311,259,306,250][paso]
		var origen := Rect2([4,321,635,962][paso],6,ancho,299)
		var golpe := maxf(0., 1. - _edad(_impactos.get(z.id, -100)) / .21)
		var alto: float = 216. + z.id % 3 * 5.
		var w := alto * ancho / 299.
		_figuras.draw_set_transform(_pie(z), .16 * golpe)
		var color := Color(.94,.99,1.05) + Color(1.,.51,.21,0)*golpe
		_figuras.draw_texture_rect_region(CAMINANTE, Rect2(-w*[.60,.66,.53,.63][paso],-alto,w,alto), origen, color)
	if _estado.vida <= 0:
		_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	_figuras.draw_set_transform(PIES)
	_figuras.draw_texture_rect_region(HUMANO,Rect2(-112,-121,216,122),Rect2(36,262,415,234))
	var retroceso := maxf(0., 1. - _edad(_ultimo_tiro) / .16)
	_figuras.draw_set_transform(PIES + Vector2(-4.*retroceso,-120), -.048*retroceso)
	_figuras.draw_texture_rect_region(HUMANO,Rect2(-112,-134,216,135),Rect2(36,6,415,260), Color.WHITE + Color(.8,.33,.06,0)*retroceso)
	_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)

func _rotulo(txt: String, pos: Vector2, fuente: Font, tam: int, color: Color) -> void:
	$Panel.draw_string(fuente, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _panel() -> void:
	if _estado.is_empty(): return
	for bala in _estado.balas:
		var punta := Vector2(LINEA + ESCALA*bala.distancia, BOCA.y + 42.*minf(1., bala.distancia/850.))
		var cola := punta - Vector2(82, 4)
		$Panel.draw_line(cola, punta, Color("ff8d3060"), 7.)
		$Panel.draw_line(cola, punta, Color("ffdc87"), 2.)
	var flash := maxf(0., 1. - _edad(_ultimo_tiro) / .1)
	if flash > 0.:
		var punto := BOCA - Vector2(8,5)*flash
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
	if not panel_ensayo: return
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

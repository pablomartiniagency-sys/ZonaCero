extends Node2D
## La proyección de la escena deja fuera de la cámara los controles y el marcador.
const ACCESOS := preload("res://arte/accesos.png")
const GRANERO=preload("res://arte/aldeas.png")
const TEJADO=[103,513,255,464,388,421,494,505,493,643,103,647]
const ROCA=[7,947,53,816,124,778,179,677,270,656,435,645,650,586,846,532,976,569,1012,783,1008,957,829,963,526,947,135,963]
const ORILLA := [8,212,130,114,293,76,351,85,516,19,705,72,845,82,1016,215,972,239,974,362,1017,469,870,473,740,464,262,464,30,473,44,297]
const PUERTA := Vector2(1396,559)
const Sello := preload("res://vista/sellado.gd")
var _persiana := Sello.new()
var _descansando := false
var _transicion := 0.
var _duelo := preload("res://vista/velocista.gd").new()
var _sonido := preload("res://vista/sonido_duelo.gd").new()
var _estado := {}
var _presion := 0.
var _luz := 0.
var _inicio := -1
var _ultimo := 0
var _sacudida := -100
var _fuerza := 1.
var _omitir := false
var _reducido := false
var _final := 0.
var _pausa := false
var detalle := false
var _acercamiento := 0.

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_persiana.position = PUERTA
	_persiana.hide()
	add_child(_persiana)
	_duelo.z_index = 1
	add_child(_duelo)
	add_child(_sonido)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_M:
		_reducido = not _reducido
	if _pausa or _inicio < 0: return
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo):
		_omitir = true

func suspender_sonido(valor: bool) -> void:
	_sonido.actualizar([],valor,_ultimo)

func registrar(reposo: bool) -> Dictionary:
	return {"reposo":reposo, "reducido":_reducido, "omitir":_omitir, "final":_final,
		"transicion":_transicion, "presion":_presion}

func recuperar(vista: Dictionary, paso: int) -> void:
	_reducido = vista.reducido
	_omitir = vista.omitir
	_final = vista.final
	_transicion = vista.transicion
	_descansando = vista.reposo
	_presion = vista.presion
	_ultimo = paso

func presentar(s: Dictionary, eventos: Array, pausa: bool, recuperando := false) -> void:
	_estado = s
	_pausa = pausa
	var paso: int = s.paso
	if paso == 0:
		_inicio = -1
		_ultimo = 0
		_sacudida = -100
		_final = 0.
		_transicion = 0.
		_descansando = false
		_persiana.hide()
		_omitir = false
		_presion = 0.
		_duelo.reiniciar()
	_sonido.actualizar([] if recuperando else eventos,pausa,paso)
	for e in eventos:
		if e.tipo == "duelo": _inicio = e.paso
		if e.tipo in ["salto","aterrizaje","ataque_lider","brecha"]:
			_sacudida = e.paso
			_fuerza = 1. if e.tipo != "salto" else .45
	if _inicio < 0 and s.has("duelo"): _inicio = paso-s.duelo.edad
	var edad := paso-_inicio if _inicio >= 0 else -1
	var objetivo := smoothstep(1.,9.,s.enemigos.size())
	if edad >= 0: objetivo = 1.
	_presion = lerpf(_presion,objetivo,1.-exp(-maxi(0,paso-_ultimo)/35.))
	var destino_zoom := 1. if detalle else 0.
	if pausa or paso==0 or _reducido: _acercamiento = destino_zoom
	else: _acercamiento = move_toward(_acercamiento,destino_zoom,maxi(0,paso-_ultimo)/18.)
	_ultimo = paso
	_luz = .34*_presion if edad < 0 else .34+.66*smoothstep(0,30,edad)
	var victoria: bool = s.has("parte") and s.parte.sellado
	var paz := smoothstep(128.,196.,_final) if victoria else 0.
	_luz *= 1.-paz
	_persiana.actualizar(_final if victoria else 0.,_reducido)
	var zoom := .96-.111*_presion
	if edad >= 0: zoom += .12*smoothstep(64,110,edad)
	if _reducido: zoom = .86
	var t := float(paso-_sacudida)+_final
	var temblor := Vector2.ZERO if _reducido else Vector2(sin(t*1.41),cos(t*1.73))*_fuerza*9.*exp(-t*.15)
	var ancla := Vector2(250,612)
	var foco := Vector2.ZERO
	var nivel := smoothstep(0.,1.,_acercamiento)
	# Dejar libre la entrada del líder. En el duelo deben caber ambos extremos de la carga.
	var centinela: bool = "centinela" in _estado.get("talentos",[])
	var cerca := 1.50 if centinela else 1.67
	if edad>=0 and not _reducido:
		nivel *= 1.-smoothstep(0.,12.,edad)+smoothstep(96.,128.,edad)
		cerca = 1.18
	if _reducido and edad>=0: nivel=0.
	if victoria: nivel *= 1.-smoothstep(0.,40.,_final)
	zoom = lerpf(zoom,cerca,nivel)
	ancla = ancla.lerp(Vector2(-36 if centinela and edad<0 else 15,622),nivel)
	if victoria and not _reducido:
		var acercar := smoothstep(Sello.INICIO,95,_final)
		var abrir := smoothstep(Sello.FIN,241,_final)
		var destino := Vector2(801,677).lerp(Vector2(1164,590),abrir)
		var tam := lerpf(1.43,.97,abrir)
		var descanso := smoothstep(0.,1.,_transicion)
		destino = destino.lerp(Vector2(1240,565),descanso)
		tam = lerpf(tam,.86,descanso)
		zoom = lerpf(zoom,tam,acercar)
		foco = (destino-PUERTA*zoom-ancla*(1.-zoom))*acercar
		var golpe := maxf(0.,_final-Sello.CAIDA)
		temblor.y += 8.*sin(golpe*.83)*exp(-golpe*.21)
	position = ancla*(1.-zoom)+temblor+foco
	scale = Vector2.ONE*zoom
	var padre := get_parent()
	padre.get_node("Puesto").transform = transform
	var frente := padre.get_node("Frente") as Node2D
	frente.reducido = _reducido
	frente.scale = scale
	frente.position = position+Vector2(0,-76)*zoom
	var fondo: ShaderMaterial = padre.get_node("Fondo").material
	fondo.set_shader_parameter("zona",s.get("zona",0))
	fondo.set_shader_parameter("amplitud",_presion)
	fondo.set_shader_parameter("amenaza",_luz)
	fondo.set_shader_parameter("regreso",paz)
	fondo.set_shader_parameter("enfoque",clampf(-foco.x/1200.,0.,1.))
	_duelo.presentar(s,eventos,_omitir or _reducido,_reducido,_final)
	queue_redraw()

func omitir() -> void:
	_final = 242.
	_sonido.silenciar()

func repetir_cierre() -> void:
	if _estado.has("parte") and _estado.parte.sellado and not _reducido:
		_final = Sello.INICIO

func descansar(valor: bool) -> void:
	_descansando = valor

func _process(delta: float) -> void:
	if _pausa or not _estado.has("parte"): return
	_transicion = move_toward(_transicion,1. if _descansando else 0.,delta*1.6)
	var previo := _final
	if _reducido: _final = 242.
	_final = minf(242.,_final+60.*delta)
	if _estado.parte.sellado and not _reducido:
		_sonido.secuencia(previo,_final)

func _atalaya() -> void:
	draw_set_transform(Vector2(0,-46))
	# Puesto de tiro elevado detrás del primer parapeto.
	for x in [66,269]:
		draw_rect(Rect2(x,429,22,171),Color("1d1923"))
		draw_rect(Rect2(x+4,433,13,158),Color("795036"))
		draw_rect(Rect2(x+5,435,4,150),Color("c58546"))
	for lado in [-1,1]:
		var a:=Vector2(177+lado*101,563)
		var b:=Vector2(177-lado*101,443)
		draw_line(a,b,Color("221c25"),15.)
		draw_line(a,b,Color("76523d"),9.)
	draw_rect(Rect2(49,429,258,26),Color("1c1a26"))
	for i in 2:
		draw_rect(Rect2(52,432+i*9,252,7),Color("9b6039") if i==0 else Color("673922"))
	draw_rect(Rect2(52,430,252,3),Color("ffba60"))
	for i in 4:
		draw_rect(Rect2(69+73*i,432,8,17),Color("3c3a44"))
		draw_rect(Rect2(71+73*i,434,4,4),Color("ffc68b"))
	for x in [54,295]:
		draw_rect(Rect2(x,395,10,35),Color("35262b"))
		draw_rect(Rect2(x+2,395,4,35),Color("a86539"))
		draw_rect(Rect2(x-2,391,14,9),Color("302535"))
		draw_rect(Rect2(x,392,10,5),Color("ffb448"))
		draw_circle(Vector2(x+5,395),14,Color("ffa13739"))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw() -> void:
	if _estado.is_empty(): return
	var t: float = (_estado.paso+_final)/60.
	var edad: int = _estado.paso-_inicio if _inicio >= 0 else -1
	var pulso := smoothstep(0,42,edad)*(1.-smoothstep(50,90,edad))
	if _reducido: pulso = 0.
	# La silueta excluye las otras fachadas y el margen del atlas.
	var puntos := PackedVector2Array()
	var uv := PackedVector2Array()
	var zona:int=_estado.get("zona",0)
	if zona: _atalaya()
	var borde:Array=[ORILLA,TEJADO,ROCA][zona]
	var textura:=GRANERO if zona==1 else ACCESOS
	var origen:Vector2=[Vector2(512,462),Vector2(320,642),Vector2(512,947)][zona]
	var tam:Vector2=[Vector2(.81,.81),Vector2(2.15,1.6),Vector2(.81,.77)][zona]
	for i in range(0,borde.size(),2):
		var p := Vector2(borde[i],borde[i+1])
		puntos.append(PUERTA+(p-origen)*tam)
		uv.append(p/Vector2(textura.get_size()))
	draw_polygon(puntos,PackedColorArray([Color("d8d0ce").lerp(Color("976569"),_luz)]),uv,textura)
	if zona==1:
		for i in 2:
			var x:=1168+i*443
			draw_rect(Rect2(x,359,25,204),Color("291b1c"))
			draw_rect(Rect2(x+4,360,14,197),Color("80422b"))
			draw_rect(Rect2(x+4,381,9,24),Color("ffbb57"))
		draw_rect(Rect2(1150,360,503,34),Color("281819"))
		draw_rect(Rect2(1157,364,489,10),Color("ab5f38"))
		draw_rect(Rect2(1161,377,492,9),Color("6c3927"))
		for i in 6: draw_rect(Rect2(1175+i*80,370,8,8),Color("151722"))
	if zona==2:
		for i in 2:
			draw_line(Vector2(1343+i*111,552),Vector2(1146+i*259,653),Color("211d25"),13.)
			draw_line(Vector2(1343+i*111,552),Vector2(1146+i*259,653),Color("958478"),4.)
	for i in 2:
		var sitio := PUERTA+Vector2(-239 if i==0 else 239,-126)
		for j in 10: draw_circle(sitio,8+j*4,Color(1.,.4,.05,.058+.035*sin(t*4.)))
	draw_rect(Rect2(1197,392,398,166),Color("120f1b"))
	for j in 20:
		var ancho := 398.-j*16.
		draw_rect(Rect2(1396-ancho*.5,393+j*5,ancho,165-j*5),Color(1.,.135,.015,.013+.021*_luz+.075*pulso))
	for i in 15:
		if _persiana.visible and _final >= Sello.CAIDA: break
		draw_line(PUERTA+Vector2(-195+i*27,1),PUERTA+Vector2(-320+i*43,54),Color(1.,.41,.1,.035+.22*pulso),4.)
	if _reducido or (_persiana.visible and _final >= Sello.CAIDA): return
	for j in 56:
		var u := fposmod(t*(.23+.01*(j%12))+sin(j*3.12)*18.,1.)
		var p := Vector2(1420+sin(j*3.59)*173-u*83,559-u*(170+j%89))
		draw_rect(Rect2(p,Vector2(3+j%3,3)),Color(1.,.56,.12,sin(PI*u)*(.29+.6*_luz)))
	if edad >= 42 and edad < 69:
		var carga := sin(PI*(edad-42)/27.)
		var centro := PUERTA-Vector2(0,106)
		for j in 17:
			var dir := Vector2.from_angle(2.*PI*j/17.+.7)
			var largo := (115.+j*53%234)*carga
			var a := centro+dir*58.
			draw_line(a,a+dir*largo,Color(1.,.31,.04,.68*carga),2+j%5)
		for j in 16:
			draw_circle(centro,11.*j,Color(1.,.51,.06,.085*carga))
	if edad >= 50 and edad < 88:
		for j in 28:
			var u := (edad-50)/38.
			var p := PUERTA+Vector2(sin(j*2.7)*240*u-200*u,-30-(100+j*17%310)*u+300*u*u)
			draw_rect(Rect2(p,Vector2(9+j%12,5)),Color(Color("ffb456"),1.-u))

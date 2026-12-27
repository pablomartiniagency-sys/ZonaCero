extends Node2D
## La proyección de la escena deja fuera de la cámara los controles y el marcador.
const ACCESOS := preload("res://arte/accesos.png")
const GRANERO=preload("res://arte/aldeas.png")
const PUEBLOS_FONDO := preload("res://arte/pueblos_fondo.png")
const CIUDADES_FONDO := preload("res://arte/ciudades_fondo.png")
const METROPOLIS_FONDO := preload("res://arte/metropolis_fondo.png")
const LATERAL_FONDO := preload("res://arte/aserradero_lateral_fondo.png")
const Pasillos := preload("res://vista/pasillos.gd")
const LATERAL_RECT := Pasillos.ASERRADERO
const TEJADO=[103,513,255,464,388,421,494,505,493,643,103,647]
const ROCA=[7,947,53,816,124,778,179,677,270,656,435,645,650,586,846,532,976,569,1012,783,1008,957,829,963,526,947,135,963]
const ORILLA := [8,212,130,114,293,76,351,85,516,19,705,72,845,82,1016,215,972,239,974,362,1017,469,870,473,740,464,262,464,30,473,44,297]
const Ajustes := preload("res://datos/ajustes.gd")
const Sello := preload("res://vista/sellado.gd")
const PortalesVista := preload("res://vista/portales_vista.gd")
const HORDA := preload("res://arte/especiales.png")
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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_persiana.hide()
	add_child(_persiana)
	_duelo.z_index = 1
	add_child(_duelo)
	add_child(_sonido)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_M:
		_reducido = not _reducido
		Ajustes.fijar("movimiento_reducido", _reducido)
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

func _puerta() -> Vector2:
	return Pasillos.UMBRALES[Pasillos.carriles(_estado.tramos.size()) - 1]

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
		elif e.tipo == "baja" and e.get("remate", false) and paso - _sacudida > 14:
			_sacudida = e.paso
			_fuerza = .26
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
	var zona: int = s.get("zona", 0)
	var puerta := _puerta()
	_persiana.position = puerta
	# Los portales de portales_12 (Z02 Granero y Z04-Z12) llevan su propia persiana, ajustada a la boca.
	_persiana.self_modulate.a = 1. if zona in [0, 2] else 0.
	var zoom := .96 - .04 * _presion if zona < 3 else .935 - .035 * _presion
	var foco := Vector2.ZERO
	if zona == 0 and edad >= 0 and not _reducido:
		# Acercar el aserradero al despertar el jefe y recuperar el plano completo al aterrizar.
		var revelar := smoothstep(0., 32., float(edad))
		var volver := smoothstep(64., 108., float(edad))
		zoom = lerpf(zoom, 1.23, revelar)
		zoom = lerpf(zoom, .95, volver)
		foco.x = lerpf(0., -548., revelar)
		foco.x = lerpf(foco.x, 0., volver)
	elif edad >= 0:
		zoom += .06 * smoothstep(64, 110, edad)
	if _reducido: zoom = .92
	var t := float(paso-_sacudida)+_final
	var sin_sacudida: bool = _reducido or not Ajustes.vibracion_activa()
	var temblor := Vector2.ZERO if sin_sacudida else Vector2(sin(t*1.41),cos(t*1.73))*_fuerza*9.*exp(-t*.15)
	var ancla := Vector2(250,492)
	var nivel := smoothstep(0.,1.,_acercamiento)
	# Dejar libre la entrada del líder. En el duelo deben caber ambos extremos de la carga.
	var centinela: bool = "centinela" in _estado.get("talentos",[])
	var cerca := 1.50 if centinela else 1.62
	if zona >= 3: cerca = 1.22
	if edad>=0 and not _reducido:
		nivel *= 1.-smoothstep(0.,12.,edad)+smoothstep(96.,128.,edad)
		cerca = 1.18
	if _reducido and edad>=0: nivel=0.
	if victoria: nivel *= 1.-smoothstep(0.,40.,_final)
	zoom = lerpf(zoom,cerca,nivel)
	ancla = ancla.lerp(Vector2(-24 if centinela and edad<0 else 42,608),nivel)
	if zona >= 3:
		ancla.y = lerpf(492., 565., nivel)
	if victoria and not _reducido:
		var acercar := smoothstep(Sello.INICIO,95,_final)
		var abrir := smoothstep(Sello.FIN,241,_final)
		var destino := Vector2(801,642).lerp(Vector2(1164,560),abrir)
		var tam := lerpf(1.43,.97,abrir)
		var descanso := smoothstep(0.,1.,_transicion)
		destino = destino.lerp(Vector2(1240,565),descanso)
		tam = lerpf(tam,.86,descanso)
		zoom = lerpf(zoom,tam,acercar)
		var foco_sello := destino-puerta*zoom-ancla*(1.-zoom)
		foco = foco.lerp(foco_sello, acercar)
		var golpe := maxf(0.,_final-Sello.CAIDA)
		if not sin_sacudida:
			temblor.y += 8.*sin(golpe*.83)*exp(-golpe*.21)
	position = ancla*(1.-zoom)+temblor+foco
	scale = Vector2.ONE*zoom
	var padre := get_parent()
	padre.get_node("Puesto").transform = transform
	var frente := padre.get_node("Frente") as Node2D
	if frente.has_method("enlazar_acceso"):
		frente.enlazar_acceso(self)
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
	draw_set_transform(Vector2(0,-68))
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

func peso_lateral() -> float:
	if _estado.is_empty() or _estado.get("zona", 0) != 0: return 0.
	var victoria: bool = _estado.has("parte") and _estado.parte.sellado
	if not victoria: return 1.
	return 1. - smoothstep(float(Sello.INICIO), float(Sello.INICIO + 26), _final)

func tinte_acceso() -> Color:
	return Color("e2dad6").lerp(Color("9d6b6e"), _luz)

func _horda_en_espera(puerta: Vector2, t: float) -> void:
	# Solo se insinúan reservas dentro del vano. En la calzada se dibujan
	# exclusivamente los enemigos a los que el pelotón puede disparar.
	if _estado.has("duelo") or _estado.estado != "en_curso":
		return
	var reserva: int = _estado.total - _estado.bajas - _estado.enemigos.size()
	var celda := Vector2(HORDA.get_size()) / Vector2(4., 3.)
	for i in mini(12, reserva):
		var opacidad := .46 if i < 6 else .76
		var alto := 38. if i < 6 else 48.
		var fase := 0. if _reducido else fposmod(t * .6 + i * .37, 1.)
		var pie := puerta + Vector2(-51 + (i % 6) * 19 + (i / 6) * 8, -8. + fase * 8.)
		var rect := Rect2(pie.x - alto * .5, pie.y - alto * .94, alto, alto)
		var fuente := Rect2(Vector2(floorf(fase * 4.), i % 2) * celda, celda)
		draw_texture_rect_region(HORDA, rect, fuente, Color(.05, .06, .12, opacidad))

func _draw() -> void:
	if _estado.is_empty(): return
	var t: float = (_estado.paso+_final)/60.
	var edad: int = _estado.paso-_inicio if _inicio >= 0 else -1
	var pulso := smoothstep(0,42,edad)*(1.-smoothstep(50,90,edad))
	if _reducido: pulso = 0.
	var zona:int=_estado.get("zona",0)
	var puerta := _puerta()
	var lat := peso_lateral()
	var frontal := 1. - lat
	var tinte := tinte_acceso()
	# La fachada lateral de El Pinar comparte la salida de la vista frontal del sellado.
	if lat > .001:
		var col_lat := Color(tinte, lat)
		draw_texture_rect(LATERAL_FONDO, LATERAL_RECT, false, col_lat)
		var farol_izq := LATERAL_RECT.position + Vector2(146., 352.) * (LATERAL_RECT.size.x / 1077.)
		draw_texture_rect(PortalesVista.glow_tex(), Rect2(farol_izq - Vector2(40., 40.), Vector2(80., 80.)), false,
			Color(1., .46, .08, (.38 + .14 * sin(t * 4.)) * lat))
		if pulso > .01:
			draw_rect(Rect2(puerta.x - 100., puerta.y - 166., 200., 166.), Color(1., .16, .02, .18 * pulso * lat))
	# Vista frontal (siempre en zonas 1-2; en El Pinar aparece al sellar la victoria con la persiana).
	# En zonas 3-11 (Pueblos, Ciudades, Metrópolis) pintamos el fondo pixel-art propio de la región,
	# los carriles tácticos (2, 3 o 4) y el foco de entrada derecho que sella la persiana.
	if zona >= 3:
		var tex_reg: Texture2D = PUEBLOS_FONDO if zona < 6 else (CIUDADES_FONDO if zona < 9 else METROPOLIS_FONDO)
		var perf_z: Dictionary = PortalesVista.perfil(zona)
		var col_p_z: Color = perf_z.tinte
		var osc := tinte.lerp(col_p_z, 0.36).darkened(0.06 + _luz * 0.22)
		# Mantener la acera bajo la puerta incluso cuando el cuarto carril ocupa más pantalla.
		var horizonte := puerta.y - 25.
		var corte := 690. if zona < 6 else 640.
		draw_texture_rect_region(tex_reg, Rect2(-160., -96., 2060., horizonte + 96.),
			Rect2(0., 30., 1600., corte - 30.), osc)
		draw_texture_rect_region(tex_reg, Rect2(-160., horizonte, 2060., 480.),
			Rect2(0., corte, 1600., 900. - corte), osc)
		# Iluminación superior propia de la subzona (diferencia las 3 zonas dentro de cada región)
		draw_rect(Rect2(-140., -80., 2120., horizonte + 80.), perf_z.luz_sup)
		# Arquitectura lateral de la región (laterales.png) en los extremos
		PortalesVista.dibujar_laterales(self, zona, osc.darkened(0.08), horizonte)
		# Clima y partículas ambientales por subzona
		var clima: String = str(perf_z.clima)
		if clima in ["lluvia", "lluvia_verde", "tormenta_elec"] and not _reducido:
			var col_ll := Color("76ffbc34") if clima == "lluvia_verde" else (Color("68c8ff3a") if clima == "tormenta_elec" else Color("8ce3ff2a"))
			for ri in 48:
				var rx := fposmod(float(ri * 139) - t * 240.0, 1740.0) - 60.0
				var ry := fposmod(float(ri * 97) + t * 520.0, 900.0) - 60.0
				draw_line(Vector2(rx, ry), Vector2(rx - 10.0, ry + 26.0), col_ll, 1.5)
		elif clima in ["ceniza", "tormenta_fuego", "ceniza_violeta", "carmesi"] and not _reducido:
			var col_cn := Color("ff8c3a55") if clima in ["ceniza", "tormenta_fuego"] else Color("ff5ec450")
			for ci_p in 26:
				var cx_p := fposmod(float(ci_p * 173) - t * 65.0, 1720.0) - 40.0
				var cy_p := fposmod(float(ci_p * 89) + sin(t * 1.8 + float(ci_p)) * 22.0 + t * 24.0, 620.0) + 40.0
				draw_rect(Rect2(cx_p, cy_p, 4.0, 4.0), col_cn)
		elif clima == "niebla" and not _reducido:
			for ni in 4:
				draw_rect(Rect2(-80., 360. + float(ni) * 42., 1840., 26.), Color(0.76, 0.85, 0.94, 0.045))
		# Portal / Foco único de esta zona (Z04..Z12 desde portales_12.png) con boca oscura y sellado real
		var sellado_u := 0.0
		if _persiana.visible:
			sellado_u = clampf((_final - 80.0) / float(Sello.CAIDA - 80), 0.0, 1.0)
		var alto := 312. if zona < 6 else 274.
		var rect_portal := Rect2(puerta + Vector2(18.0 - alto * 2. / 3., -alto * .96), Vector2(alto * 4. / 3., alto))
		PortalesVista.dibujar_portal(self, zona, rect_portal, sellado_u, _luz + pulso * 0.4, 0. if _reducido else t, osc.lightened(0.08))
		_horda_en_espera(puerta, t)
		Pasillos.dibujar(self, _estado, Color(perf_z.foco, 1. - sellado_u))
		# Resplandor suave de amenaza y brasas saliendo de la boca antes del sellado
		var col_foco: Color = perf_z.foco
		if not (_persiana.visible and _final >= Sello.CAIDA):
			draw_texture_rect(PortalesVista.glow_tex(), Rect2(puerta + Vector2(-130., -194.), Vector2(260., 240.)), false,
				Color(col_foco, (.14 + .22 * _luz + .24 * pulso)))
		if _reducido or (_persiana.visible and _final >= Sello.CAIDA): return
		for j in 28:
			var u := fposmod(t*(.23+.01*(j%12))+sin(j*3.12)*18.,1.)
			var p := Vector2(puerta.x+24.+sin(j*3.59)*120.-u*85.,puerta.y-u*(140+j%70))
			draw_rect(Rect2(p,Vector2(3+j%3,3)),Color(col_foco,sin(PI*u)*(.22+.55*_luz)))
		return
	if frontal > .001:
		if zona == 1:
			# Las Eras: usar el Granero completo con silueta transparente de portales_12.png (elimina el corte vertical de aldeas.png)
			var sellado_g := 0.0
			if _persiana.visible:
				sellado_g = clampf((_final - 80.0) / float(Sello.CAIDA - 80), 0.0, 1.0)
			var ancho_g := 580.0
			var alto_g := 435.0
			var rect_g := Rect2(puerta.x + 8.0 - ancho_g * 0.5, puerta.y + 10.0 - alto_g, ancho_g, alto_g)
			PortalesVista.dibujar_portal(self, 1, rect_g, sellado_g, _luz + pulso * 0.4, 0. if _reducido else t, Color(tinte, frontal))
		else:
			var puntos := PackedVector2Array()
			var uv := PackedVector2Array()
			var borde:Array=[ORILLA,TEJADO,ROCA][zona]
			var textura:=ACCESOS
			var origen:Vector2=[Vector2(512,462),Vector2(320,642),Vector2(512,947)][zona]
			var tam:Vector2=[Vector2(.81,.81),Vector2(2.15,1.6),Vector2(.81,.77)][zona]
			for i in range(0,borde.size(),2):
				var p := Vector2(borde[i],borde[i+1])
				puntos.append(puerta+(p-origen)*tam)
				uv.append(p/Vector2(textura.get_size()))
			PortalesVista.dibujar_sombra_contacto(self, puerta + Vector2(0.0, 6.0), 760.0, 62.0, 0.44 * frontal)
			draw_polygon(puntos,PackedColorArray([Color(tinte, frontal)]),uv,textura)
			if zona==2:
				for i in 2:
					draw_line(puerta+Vector2(-53.+i*111.,-7.),puerta+Vector2(-250.+i*259.,94.),Color("211d25",frontal),13.)
					draw_line(puerta+Vector2(-53.+i*111.,-7.),puerta+Vector2(-250.+i*259.,94.),Color("958478",frontal),4.)
			for i in 2:
				var sitio := puerta+Vector2(-239 if i==0 else 239,-126)
				draw_texture_rect(PortalesVista.glow_tex(), Rect2(sitio - Vector2(56., 56.), Vector2(112., 112.)), false,
					Color(1., .44, .06, (.42 + .14 * sin(t * 4.)) * frontal))
			draw_rect(Rect2(puerta.x-199.,puerta.y-167.,398,166),Color("0b0b12",frontal))
			for j in 20:
				var ancho := 398.-j*16.
				draw_rect(Rect2(puerta.x-ancho*.5,puerta.y-166.+j*5,ancho,165-j*5),Color(1.,.135,.015,(.013+.021*_luz+.075*pulso)*frontal))
			for i in 15:
				if _persiana.visible and _final >= Sello.CAIDA: break
				draw_line(puerta+Vector2(-195+i*27,1),puerta+Vector2(-320+i*43,54),Color(1.,.41,.1,(.035+.22*pulso)*frontal),4.)
	Pasillos.dibujar(self, _estado, Color("ff922c", 1. - smoothstep(80., Sello.CAIDA, _final)))
	if _reducido or (_persiana.visible and _final >= Sello.CAIDA): return
	var boca_x := (LATERAL_RECT.position.x + 225.) if lat > .5 else puerta.x + 24.
	var boca_y := puerta.y
	for j in (24 if lat > .5 else 56):
		var u := fposmod(t*(.23+.01*(j%12))+sin(j*3.12)*18.,1.)
		var p := Vector2(boca_x+sin(j*3.59)*(95. if lat > .5 else 173.)-u*70.,boca_y-u*(145+j%75))
		draw_rect(Rect2(p,Vector2(3+j%3,3)),Color(1.,.56,.12,sin(PI*u)*(.22+.55*_luz)))
	if edad >= 42 and edad < 69:
		var carga := sin(PI*(edad-42)/27.)
		var centro := puerta - Vector2(0., 86.)
		for j in 17:
			var dir := Vector2.from_angle(2.*PI*j/17.+.7)
			var largo := (115.+j*53%234)*carga
			var a := centro+dir*52.
			var b := a+dir*largo
			if lat > .5 and b.y > puerta.y:
				b = a.lerp(b, clampf((puerta.y - a.y) / maxf(1., b.y - a.y), 0., 1.))
			if a.y < puerta.y:
				draw_line(a,b,Color(1.,.31,.04,.68*carga),2+j%5)
		for j in 14:
			draw_circle(centro,10.*j,Color(1.,.51,.06,.085*carga))
	if edad >= 50 and edad < 88:
		var origen_ch := puerta
		for j in 28:
			var u := (edad-50)/38.
			var p := origen_ch+Vector2(sin(j*2.7)*220*u-180*u,-30-(100+j*17%290)*u+300*u*u)
			draw_rect(Rect2(p,Vector2(9+j%12,5)),Color(Color("ffb456"),1.-u))

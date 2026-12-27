extends Node2D
## Proyección del estado en el escenario. No conoce el reloj ni las reglas.
const Identidad=preload("res://vista/identidad.gd")
const Cuadros=preload("res://vista/cuadros.gd")
const DefEvo=preload("res://vista/defensor_evo.gd")
const VfxCombate=preload("res://vista/vfx_combate.gd")
const Perimetro=preload("res://simulacion/perimetro.gd")
const Anatomia=preload("res://simulacion/anatomia.gd")
const ASERRADERO_FRENTE := preload("res://arte/aserradero_lateral_frente.png")
const Pasillos := preload("res://vista/pasillos.gd")
const ASERRADERO_RECT := Pasillos.ASERRADERO
const SPR_ESPECIALES := preload("res://arte/especiales.png")
const ACC_CORREDOR := preload("res://arte/horda/corredor_acciones.png")
const ACC_BLINDADO := preload("res://arte/horda/blindado_acciones.png")
const ACC_MUTANTE := preload("res://arte/horda/mutante_acciones.png")
var _cuerpo := preload("res://vista/cuerpos.gd").new()
var _espec := preload("res://vista/especialistas.gd").new()
var _armas := {}
const Fuego=preload("res://vista/fuego.gd")
const Ajustes := preload("res://datos/ajustes.gd")
var _sangre := preload("res://vista/sangre.gd").new()
var _trayectos:={}
var _vainas:Array[Dictionary]=[]
var _chispas: Array[Dictionary] = []
var reducido := false
# El nivel de detalle es independiente del movimiento reducido de Accesibilidad.
var _graficos_bajos_cli := "--graficos=bajo" in OS.get_cmdline_user_args()
var graficos_bajos := _graficos_bajos_cli or Ajustes.graficos_bajos()
var _proyecciones: Dictionary[int, Vector3] = {}
enum Figura { CAIDA, ZOMBI, DEFENSOR, MURO, RESTO }
const TINTES := [Color("f3f5f1"), Color("f8eee4"), Color("fff2e6"), Color("edf2ee")]
const CLASES := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"]
const ALTURAS := [94., 78., 66.]
const ESCALAS := [.56, .48, .51]
const FILA_FONDO := Color(.67, .69, .81)
const TINTES_RESERVA := [Color("e481a6"), Color("ad4a74"), Color("6c2851"), Color("341636")]
const SIN_IMPACTO := {}
var _cuatro_carriles := false
var _paso_filas := -1
var _filas: Array[Vector3] = []
var _anteriores: Dictionary[int, Vector3] = {}
var _contactos: Dictionary[int, Vector4] = {}
var _puestos: Dictionary[int, Vector2] = {}
var _luz_portal := GradientTexture2D.new()
var _reserva := 0
var _horizonte: MultiMeshInstance2D
var _salvas := {}
const FRENTES := [230., 340., 450.]
const PIES := Vector2(284, 706)
const BOCA := Vector2(304, 515)
const SUELO := 722.
const LINEA := 429.
const ESCALA := .91
# (abscisa, carril) para las seis clases y el segundo Voluntario.
const FORMACIONES := [
	[Vector2(312, 1), Vector2(157, 0), Vector2(130, 1), Vector2(331, 0), Vector2(245, 0), Vector2(218, 1), Vector2(68, 0)],
	[Vector2(322, 1), Vector2(113, 1), Vector2(317, 2), Vector2(309, 0), Vector2(132, 0), Vector2(127, 2), Vector2(218, 1)],
	[Vector2(214, 2), Vector2(99, 1), Vector2(294, 3), Vector2(291, 1), Vector2(183, 0), Vector2(106, 3), Vector2(63, 2)]
]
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
var _entrada := -100
func equipar():
	_equipado=_estado.paso
var _heridas := {}
var _derribos := {}
var _impactos := {}
var _caidas: Array[Dictionary] = []
var _restos: Array[Dictionary] = []
var _explosiones: Array[Dictionary] = []
var _fin := 0.
var _semilla: int
var _hz: int
var _total: int
var _pausa := false
var _figuras := Node2D.new()
var _cruce := Node2D.new()
var _suelo := Node2D.new()
var _paso_suelo := -100
var _sombra_pie := GradientTexture2D.new()
var _sombra_cuerpo := GradientTexture2D.new()
var _muro_nodo: Node = null
var _acceso_nodo: Node = null

func refrescar_muro() -> void:
	_figuras.queue_redraw()

func enlazar_acceso(nodo: Node) -> void:
	_acceso_nodo = nodo

func _ready() -> void:
	_cuerpo.p.en_frente=true
	# Se reutilizan las mismas dos sombras para toda la horda, incluso con zoom.
	_preparar_sombra(_sombra_pie, Color(.012, .016, .045), [.87,.86,.72,.53,.27,0.])
	_preparar_sombra(_sombra_cuerpo, Color(.018, .034, .09), [.35,.35,.34,.23,.11,0.])
	_preparar_sombra(_luz_portal, Color("ff4976"), [.82,.68,.49,.30,.13,0.])
	_suelo.show_behind_parent = true
	_suelo.draw.connect(_dibujar_suelo)
	add_child(_suelo)
	_figuras.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
	_muro_nodo = get_node_or_null("../Puesto")

func iniciar(semilla: int, hz: int, total: int) -> void:
	_salvas.clear()
	if _horizonte: _horizonte.hide()
	_proyecciones.clear()
	_anteriores.clear()
	_contactos.clear()
	_puestos.clear()
	_paso_filas = -1
	_paso_suelo = -100
	_semilla = semilla
	_hz = hz
	_total = total
	_tiros.clear()
	_trayectos.clear()
	_vainas.clear()
	_equipado=-100
	_entrada=-100
	_armas.clear()
	_chispas.clear()
	_heridas.clear()
	_derribos.clear()
	_impactos.clear()
	_caidas.clear()
	_restos.clear()
	_explosiones.clear()
	_sangre.limpiar()
	_fin = 0.

func presentar(estado: Dictionary, eventos: Array, pausa: bool, delta: float) -> void:
	_estado = estado
	_puestos.clear()
	_cuatro_carriles = int(estado.get("zona", 0)) >= 9
	if _cuatro_carriles:
		_distribuir_filas(estado)
	else:
		_proyecciones.clear()
		_paso_filas = -1
	_pausa = pausa
	var masiva := estado.has("total_escala")
	graficos_bajos = _graficos_bajos_cli or Ajustes.graficos_bajos()
	_sangre.panoramica = masiva
	_sangre.graficos_bajos = graficos_bajos
	var nuevos:Array[Dictionary]=[]
	for e in eventos:
		match e.tipo:
			"recluta":
				if _puesto(e.id)==PIES: _entrada=e.paso
			"tiro":
				_tiros[e.tirador] = e.duplicate()
				if e.has("apoyo"): _salvas[e.apoyo] = _tiros[e.tirador]
			"explosion":
				var ex: Dictionary = e.duplicate()
				ex.centro = _pie_base(e) - Vector2(0., 34.)
				_explosiones.append(ex)
			"contacto": _heridas[e.defensor] = e.paso
			"caida": _derribos[e.id] = e.paso
			"impacto":
				var golpe:Dictionary=e.duplicate()
				golpe.fuerza=clampf((.96 if e.carabina else .66)+e.dano*.027,.65,1.42)
				_impactos[e.id]=golpe
				nuevos.append(golpe)
			"baja":
				_contactos.erase(e.id)
				var car_m := false
				var fz_m := 1.0
				if _impactos.has(e.id):
					_impactos[e.id].mortal=true
					_impactos[e.id].fuerza+=.13
					car_m = bool(_impactos[e.id].get("carabina", false))
					fz_m = float(_impactos[e.id].get("fuerza", 1.0))
				var caida: Dictionary = e.duplicate()
				if _cuatro_carriles and _anteriores.has(e.id):
					caida.proyeccion = _anteriores[e.id]
					_proyecciones[e.id] = caida.proyeccion
				caida.carabina_mortal = car_m
				caida.fuerza_mortal = fz_m
				caida.golpe_suelo = false
				_caidas.append(caida)
				while _caidas.size() > (8 if graficos_bajos else 16 if masiva else 24):
					_impactos.erase(_caidas.pop_front().id)
				if not e.get("lider",false):
					var es_dec := (int(e.get("faltan",0)) & Anatomia.CABEZA) != 0
					_sangre.registrar_baja(e.paso, e.id, _pie(e), es_dec)
					if es_dec and not reducido and not graficos_bajos:
						_sangre.registrar_fuente_cuello(e.paso, e.id, _pie(e), _altura(e), fz_m)
	if estado.estado in ["despejado", "derrota"]:
		_fin += delta
	while not _caidas.is_empty() and _edad(_caidas[0].paso) > 4.2:
		_impactos.erase(_caidas.pop_front().id)
	if not reducido and not graficos_bajos:
		for c_b in _caidas:
			if not c_b.get("golpe_suelo", false) and not c_b.get("lider", false):
				var t_caida := _edad(c_b.paso)
				if t_caida >= 0.54:
					c_b.golpe_suelo = true
					_sangre.registrar_golpe_suelo(estado.paso, c_b.id, _pie(c_b), (int(c_b.get("faltan", 0)) & Anatomia.CABEZA) != 0)
	while not _vainas.is_empty() and _edad(_vainas[0].paso)>.94:
		_vainas.pop_front()
	while not _chispas.is_empty() and _edad(_chispas[0].paso) > .34:
		_chispas.pop_front()
	while not _restos.is_empty() and _edad(_restos[0].paso) > 2.4:
		_restos.pop_front()
	while not _explosiones.is_empty() and _edad(_explosiones[0].paso) > .56:
		_explosiones.pop_front()
	_sangre.podar(estado.paso, _hz)
	var max_def: int = estado.defensores.size()
	for k_id in _tiros.keys():
		if int(k_id) > max_def: _tiros.erase(k_id)
	for k_id in _heridas.keys():
		if int(k_id) > max_def: _heridas.erase(k_id)
	for k_id in _derribos.keys():
		if int(k_id) > max_def: _derribos.erase(k_id)
	_armas.clear()
	if not reducido and not graficos_bajos:
		for z in estado.enemigos:
			if not z.has("faltan") or z.has("lider"): continue
			var fl: int = z.get("faltan", 0)
			if Anatomia.arrastra(fl):
				_sangre.registrar_rastro(estado.paso, z.id, _pie(z), true, false)
			elif Anatomia.cojea(fl) or z.get("heridas", 0) != 0:
				_sangre.registrar_rastro(estado.paso, z.id, _pie(z), false, true)
	for d in estado.defensores:
		_preparar_arma(d)
	_actualizar_exterior()
	for e in nuevos:
		if _edad(e.paso)>.34: continue
		e.centro=_blanco_parte(e)
		var anterior:Vector2=_trayectos.get(e.bala,{}).get("punto",BOCA)
		e.recorrido=anterior.distance_to(e.centro)
		e.dir=anterior.direction_to(e.centro) if e.centro.x>anterior.x else Vector2.RIGHT
		_chispas.append(e)
		if not reducido and not e.get("lider",false):
			var p_imp: int = e.get("parte", 0)
			_sangre.registrar_impacto(e.paso, e.id, e.bala, e.centro, _pie(e).y, e.dir, e.fuerza,
				e.get("amputado", false), p_imp == Anatomia.CABEZA, e.get("mortal", false))
			# Si el zombi recibe fuego pegado a la barricada, salpica sangre sobre las tablas del tramo
			if e.has("tramo") and _estado.has("frente"):
				var tr_i: int = clampi(int(e.tramo), 0, _estado.frente.size() - 1)
				if float(e.distancia) <= float(_estado.frente[tr_i]) + 110.:
					var alt_rel := 0.25 if Anatomia.arrastra(e.get("faltan", 0)) else 0.72 if p_imp == Anatomia.CABEZA else 0.50
					_sangre.registrar_salpicadura_muro(tr_i, e.paso, e.id, alt_rel)
		if e.get("amputado",false) and not reducido and not graficos_bajos and not e.get("corredor",false) and not e.get("lider",false):
			var p_amp:int=e.get("parte",0)
			if p_amp in [Anatomia.CABEZA,Anatomia.BRAZO_I,Anatomia.BRAZO_D,Anatomia.PIERNA_I,Anatomia.PIERNA_D]:
				_restos.append({"id":e.id,"paso":e.paso,"parte":p_amp,"origen":e.centro,"piso":_pie(e).y-4.,
					"alto":_altura(e),"fuerza":e.fuerza,"tramo":e.get("tramo",2),"distancia":e.distancia,"bala":e.bala,"manchado":false})
		if e.restantes>0:
			_trayectos[e.bala]={"punto":e.centro,"distancia":e.distancia,"dir":e.dir}
	# En una ráfaga interesa ver el impacto más reciente y poder seguir al blanco.
	if masiva or graficos_bajos:
		while _chispas.size() > (10 if graficos_bajos else 18): _chispas.pop_front()
		while _vainas.size() > 8: _vainas.pop_front()
		while _restos.size() > 16: _restos.pop_front()
	# Una perforación arranca en el contacto anterior, aunque el arma ya haya vuelto a disparar.
	var en_vuelo:={}
	for b in estado.balas:
		if _trayectos.has(b.id): en_vuelo[b.id]=_trayectos[b.id]
	_trayectos=en_vuelo
	# Las manchas del suelo evolucionan en segundos. Mantener sus órdenes de dibujo
	# entre actualizaciones sin limitar la cadencia de los personajes ni los disparos.
	var intervalo_suelo := 12 if graficos_bajos else 6 if masiva else 1
	var reserva := 0
	if _cuatro_carriles and estado.estado == "en_curso" and not estado.has("duelo"):
		# La fachada ya representa doce siluetas dentro del vano.
		reserva = clampi(estado.total - estado.bajas - estado.enemigos.size() - 12, 0, 36)
	if reserva != _reserva or estado.paso - _paso_suelo >= intervalo_suelo or estado.paso < _paso_suelo or _fin > 0.:
		_reserva = reserva
		_paso_suelo = estado.paso
		_suelo.queue_redraw()
	queue_redraw()
	_figuras.queue_redraw()
	if not panel_ensayo: _cruce.queue_redraw()
	$Panel.queue_redraw()

func _edad(paso: int) -> float:
	return float(_estado.paso - paso) / _hz + _fin

func _pie(z: Dictionary) -> Vector2:
	if _cuatro_carriles and _proyecciones.has(z.id):
		var p := _proyecciones[z.id]
		return Vector2(p.x, p.y)
	return _pie_base(z)

func _pie_base(z: Dictionary) -> Vector2:
	if z.has("tramo"):
		var tramos: int = _estado.tramos.size() if _estado.has("tramos") else 3
		var tramo := clampi(int(z.tramo), 0, tramos - 1)
		var frente: float = _estado.get("frente", FRENTES)[tramo]
		var origen: float = z.get("origen", 1240.)
		return Pasillos.recorrido(tramos, tramo, z.id, z.distancia, frente, origen) + Vector2(0., 76.)
	return Vector2(LINEA + z.distancia * ESCALA, SUELO - (z.id % 3) * 11.)

# Cada atacante conserva el tramo de su objetivo. Su posición transversal,
# ritmo y espacio hasta el de delante dependen de su ID, incluso tras pausar.
func _distribuir_filas(estado: Dictionary) -> void:
	var reutilizar := _anteriores
	_anteriores = _proyecciones
	_proyecciones = reutilizar
	_proyecciones.clear()
	_filas.clear()
	var pasos: int = estado.paso - _paso_filas
	if _paso_filas < 0 or pasos < 0:
		_anteriores.clear()
		_contactos.clear()
	_paso_filas = estado.paso
	for c in _caidas:
		if c.has("proyeccion"): _proyecciones[c.id] = c.proyeccion
	var enemigos: Array = estado.enemigos
	for i in enemigos.size():
		var z: Dictionary = enemigos[i]
		if z.has("lider"): continue
		# Ancla antes de escalonar. Solo permanece fija hasta que se abre
		# una brecha o cae el defensor y cambia la distancia de contacto.
		var id: int = z.id
		if _contactos.has(id):
			var fijo := _contactos[id]
			if fijo.w == z.distancia:
				_proyecciones[id] = Vector3(fijo.x, fijo.y, fijo.z)
				_filas.append(Vector3(z.tramo, z.distancia, i))
				continue
			_contactos.erase(id)
		var pie := _pie_base(z)
		var alto := _altura(z)
		if pie.x < 1010.:
			_filas.append(Vector3(z.tramo, z.distancia, i))
			var fondo := int(z.tramo) % 2 == 0
			var semilla := absi(hash(id))
			var mezcla := 1. - smoothstep(830., 1010., pie.x)
			var lateral := float(semilla % 27) - 13.
			pie.y += (lateral + (2. if fondo else -2.)) * mezcla
			alto *= 1. + lateral * .004 * mezcla
			pie.x = maxf(pie.x, (350. if fondo else 365.) + (semilla >> 6) % 29)
			if not z.objetivo.is_empty():
				_contactos[id] = Vector4(pie.x, pie.y, alto, z.distancia)
		_proyecciones[id] = Vector3(pie.x, pie.y, alto)
	_filas.sort()
	var tramo := -1
	var siguiente := 0.
	for fila in _filas:
		var id: int = enemigos[int(fila.z)].id
		var p := _proyecciones[id]
		if tramo != int(fila.x):
			tramo = int(fila.x)
			siguiente = p.x
		var semilla := absi(hash(id))
		var hueco := 28. + (semilla >> 11) % 61
		var separacion := maxf(19., hueco - maxf(0., siguiente - p.x) * .062)
		var limite := minf(p.x + 445. + (semilla >> 17) % 140, 1010.)
		var destino := clampf(siguiente, p.x, limite)
		siguiente = destino + separacion
		if not reducido:
			var fase: float = estado.paso * (.034 + .001 * (semilla % 29)) + (semilla % 97)
			var amplitud := 1. - smoothstep(860., 1010., p.x)
			p.y += 3.8 * sin(fase) * amplitud
			destino += 5. * sin(fase * .67) * amplitud
		if _anteriores.has(id):
			var previo := _anteriores[id].x
			destino = move_toward(previo, destino, pasos * (3. if destino > previo else 12.))
		p.x = destino
		# Los de detrás rodean los atascos por los flancos. El desvío
		# sigue la calle al avanzar y se disuelve en la curva del portal.
		var carril := tramo >> 1
		var eje: float = Pasillos.EJES[3][carril] + 76.
		var curva := sin(p.x * .019 + carril * 4.2) + .55 * sin(p.x * .037 - carril)
		var desvio := curva * 11. * (1. - smoothstep(855., 1010., p.x))
		p.y = clampf(p.y + desvio, eje - 29., eje + 29.)
		_proyecciones[id] = p

# Pie y altura de la figura en esta instantánea. Los eventos y granadas tienen
# su propia distancia e incluso pueden compartir id con un enemigo.
func _proyectar(z: Dictionary) -> Vector3:
	var id: int = z.id
	var p: Vector3 = _proyecciones.get(id, Vector3.ZERO)
	if p.z > 0.: return p
	# Puede caer un enemigo entre dos presentaciones, antes de proyectarse.
	var pie := _pie_base(z)
	p = Vector3(pie.x, pie.y, _altura(z))
	_proyecciones[id] = p
	return p

func _preparar_sombra(tex: GradientTexture2D, color: Color, opacidades: Array) -> void:
	var gradiente := Gradient.new()
	var colores := PackedColorArray()
	for alfa in opacidades: colores.append(Color(color, alfa))
	gradiente.colors = colores
	gradiente.offsets = PackedFloat32Array([0., .4, .58, .77, .92, 1.])
	tex.width = 128
	tex.height = 128
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5, .5)
	tex.fill_to = Vector2(1., .5)
	tex.gradient = gradiente

func _sombra(lugar: Vector2, radio: float) -> void:
	var mitad := Vector2(radio, radio * .125)
	draw_texture_rect(_sombra_pie, Rect2(lugar - mitad, mitad * 2.), false)

# Sombra difusa sobre el fondo, antes de pintar cualquier figura.
# La altura del centro acompaña el cambio de postura.
func _contraste(id:int) -> void:
	var k:=_tam(id)
	var centro:=_puesto(id)-Vector2(0,149 if _rodilla(id) else 193)*k
	var mitad := Vector2(178., 194.) * k
	draw_texture_rect(_sombra_cuerpo, Rect2(centro - mitad, mitad * 2.), false)


func _dibujar_suelo() -> void:
	if _estado.is_empty(): return
	if _reserva > 0: _dibujar_reserva()
	_sangre.dibujar_suelo(_suelo, _estado.paso, _hz, _fin, reducido)

func _actualizar_exterior() -> void:
	if _estado.get("exterior", 0) <= 0 or _estado.estado != "en_curso":
		if _horizonte: _horizonte.hide()
		_salvas.clear()
		return
	var cantidad := 720 if graficos_bajos else 1800
	if not _horizonte or _horizonte.multimesh.instance_count != cantidad:
		if _horizonte: _horizonte.queue_free()
		_horizonte = VfxCombate.crear_horizonte(SPR_ESPECIALES, cantidad)
		_horizonte.show_behind_parent = true
		add_child(_horizonte)
		move_child(_horizonte, 0)
	_horizonte.show()
	var impactos := Vector4.ZERO
	for sector in 4:
		var edad: int = _estado.paso - _estado.marcas[sector] - Perimetro.VUELO
		if edad >= 0 and not reducido:
			impactos[sector] = 1. - smoothstep(0., Perimetro.SALVA, edad)
	var material_h := _horizonte.material as ShaderMaterial
	material_h.set_shader_parameter("reloj", 0. if reducido else float(_estado.paso) / _hz)
	material_h.set_shader_parameter("densidad", minf(1., _estado.exterior / 480000.))
	material_h.set_shader_parameter("impactos", impactos)

func _dibujar_exterior() -> void:
	# Pretil de la carretera elevada. Las salvas llegan a la franja que
	# señaló cada tirador, con el mismo retardo que en la simulación.
	draw_rect(Rect2(0, 390, 1294, 10), Color("171421"))
	draw_rect(Rect2(0, 390, 1294, 2), Color("95614e"))
	for i in 16:
		var x := 36. + i * 81.
		draw_rect(Rect2(x, 387, 5, 14), Color("372c32"))
		draw_rect(Rect2(x, 387, 5, 3), Color("e1a15a"))
	for sector in 4:
		var edad: int = _estado.paso - _estado.marcas[sector]
		if edad < 0 or edad >= Perimetro.VUELO + Perimetro.SALVA: continue
		var meta := Vector2(327. + sector * 274., 349.)
		if edad < Perimetro.VUELO:
			if reducido or not _salvas.has(sector): continue
			var origen: Vector2 = _salvas[sector].get("salida", BOCA)
			var t := float(edad) / Perimetro.VUELO
			var punta := origen.lerp(meta, t)
			var cola := origen.lerp(meta, maxf(0., t - .19))
			draw_line(cola, punta, Color("75e9ffad"), 3.)
			draw_circle(punta, 3.5, Color("dcffff"))
			continue
		var u := float(edad - Perimetro.VUELO) / Perimetro.SALVA
		var brillo := .32 if reducido else .94 * (1. - u)
		draw_texture_rect(_luz_portal, Rect2(meta - Vector2(126.,100.), Vector2(252.,151.)), false, Color(1.,.96,.28,brillo))
		if not reducido:
			VfxCombate.explosion(self, meta - Vector2(0., 22.), u, 127., not graficos_bajos)
			if not graficos_bajos and u > .2:
				VfxCombate.explosion(self, meta + Vector2(-62., -9.), (u-.2)*1.25, 78., false)

# Profundidad dentro de la boca del búnker. Se conserva la capa entre pasos
# del suelo y se vacía al salir la última reserva, antes de entrar el líder.
func _dibujar_reserva() -> void:
	var boca: Vector2 = Pasillos.UMBRALES[3] + Vector2(0, 76)
	var fase: int = 0 if reducido else int(_estado.paso) / 6
	var luz := .90 + .10 * sin(fase * .42)
	_suelo.draw_texture_rect(_luz_portal, Rect2(boca - Vector2(67, 116), Vector2(134, 112)), false, Color(1,1,1,luz))
	var celda := SPR_ESPECIALES.get_size() / Vector2(4, 3)
	for i in _reserva:
		var fila := i / 9
		if _estado.get("bajas_perimetro", 0) > 0 and i in [9, 27]:
			for j in 5:
				var origen := boca + Vector2(j * 22. - 44., -48. if i == 9 else -10.)
				VfxCombate.llama_napalm(_suelo, origen, fase * .1 + j * .17, 33. + (j * 7) % 13, Color(1., .78, .5, .76))
		var azar := absi(hash(i + 73))
		var tam := 21. + fila * 6. + azar % 10
		var pie := boca + Vector2((i % 9 - 4) * 12. + azar % 13 - 6., -72. + fila * 17. + (azar >> 8) % 19)
		pie.x += 2. * sin(fase * .31 + i)
		var cuadro := Vector2((fase / (4 - fila + azar % 2) + azar) % 4, (azar >> 12) % 3)
		_suelo.draw_texture_rect_region(SPR_ESPECIALES, Rect2(pie - Vector2(.5,.94) * tam, Vector2.ONE * tam),
			Rect2(cuadro * celda, celda), TINTES_RESERVA[fila])

func _draw() -> void:
	if _estado.is_empty(): return
	if _horizonte and _horizonte.visible: _dibujar_exterior()
	if _muro_nodo != null and _muro_nodo.has_method("dibujar_sombras_en"):
		_muro_nodo.dibujar_sombras_en(self, 76.)
	for d in _estado.defensores:
		if d.vida > 0:
			if not graficos_bajos: _contraste(d.id)
			_sombra(_puesto(d.id),110.*_tam(d.id))
			if _rodilla(d.id): _sombra(_puesto(d.id)-Vector2(45,0),58.)
		elif _derribos.has(d.id) and _edad(_derribos[d.id]) < 1.6: _sombra(_puesto(d.id)-Vector2(50,0),110.)
	for z in _estado.enemigos:
		if not z.has("lider"):
			var p := _proyectar(z)
			_sombra(Vector2(p.x, p.y), (72. if Anatomia.arrastra(z.get("faltan",0)) else 52.) * p.z / 160.)
	for z in _caidas:
		var ed_c := _edad(z.paso)
		if ed_c < 3.9:
			var a_s := 1. - smoothstep(3.1, 3.9, ed_c)
			if a_s > 0.05:
				var p := _proyectar(z)
				var k := p.z / 160.
				_sombra(Vector2(p.x, p.y)+Vector2(58,0)*k*smoothstep(.12,.68,ed_c), 74. * a_s * k)
	for r in _restos:
		var u:=_edad(r.paso)
		if u>=0. and u<2.3:
			var pr:=_pos_resto(r,u)
			if pr.en_suelo:
				if not r.get("manchado", false) and not reducido:
					r.manchado = true
					_sangre.registrar_gota_resto(_estado.paso, r.id, Vector2(pr.pos.x, r.piso + 3.), r.id * 37 + r.bala * 13)
				_sombra(Vector2(pr.pos.x,r.piso+4.),24.)


func _personajes() -> void:
	if _estado.is_empty(): return
	# Vector3 se ordena de forma nativa por profundidad, tipo e índice de origen.
	# Así los empates son estables sin crear un diccionario por figura.
	var orden: Array[Vector3] = []
	var enemigos: Array = _estado.enemigos
	var defensores: Array = _estado.defensores
	for i in _caidas.size():
		orden.append(Vector3(_proyectar(_caidas[i]).y - 1.5, Figura.CAIDA, i))
	for i in enemigos.size():
		if not enemigos[i].has("lider"):
			orden.append(Vector3(_proyectar(enemigos[i]).y, Figura.ZOMBI, i))
	for i in defensores.size():
		orden.append(Vector3(_puesto(defensores[i].id).y, Figura.DEFENSOR, i))
	if _muro_nodo != null and _muro_nodo.has_method("activo") and _muro_nodo.activo():
		var n_m: int = _estado.tramos.size() if _estado.has("tramos") else 3
		for i in n_m:
			orden.append(Vector3(Pasillos.centro_muro(n_m, i).y + 78., Figura.MURO, i))
	if not reducido:
		for i in _restos.size():
			orden.append(Vector3(_restos[i].piso + 4., Figura.RESTO, i))
	orden.sort()
	for item in orden:
		var i := int(item.z)
		match int(item.y):
			Figura.CAIDA:
				_caminante_libre(_figuras, _caidas[i], _edad(_caidas[i].paso))
			Figura.ZOMBI:
				_caminante_libre(_figuras, enemigos[i], -1.)
			Figura.DEFENSOR:
				_voluntario(defensores[i])
			Figura.MURO:
				_muro_nodo.dibujar_tramo_en(_figuras, i, 76., _sangre)
			Figura.RESTO:
				_dibujar_un_resto(_figuras, _restos[i])
	_sangre.dibujar_aire(_figuras, _estado.paso, _hz, _fin, reducido)
	# Capa delantera del aserradero lateral (jamba derecha, farol, dintel y muro derecho)
	# dibujada por encima de los zombis que salen por la puerta para efecto 3D real.
	if _acceso_nodo != null and _acceso_nodo.has_method("peso_lateral"):
		var lat: float = _acceso_nodo.peso_lateral()
		if lat > .001:
			_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)
			var tinte: Color = _acceso_nodo.tinte_acceso()
			var rect_f := Rect2(ASERRADERO_RECT.position + Vector2(0., 76.), ASERRADERO_RECT.size)
			_figuras.draw_texture_rect(ASERRADERO_FRENTE, rect_f, false, Color(tinte, lat))
			var farol_der := rect_f.position + Vector2(510., 348.) * (rect_f.size.x / 1077.)
			var t_luz: float = (_estado.paso + _fin * 60.) / 60.
			for j in 8: _figuras.draw_circle(farol_der, 6 + j * 3.5, Color(1., .46, .08, (.05 + .025 * sin(t_luz * 4.)) * lat))
	_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)

func _pos_resto(r: Dictionary, u: float) -> Dictionary:
	var sem:int=r.id*37+r.bala*13+r.parte*19
	var es_cab:bool=r.parte==Anatomia.CABEZA
	var vx:float=(135.+float(sem%95)+ (55. if es_cab else 0.))*clampf(r.fuerza,.75,1.3)
	var vy:float=(-230.-float((sem*7)%90)-(75. if es_cab else 0.))*clampf(r.fuerza,.8,1.25)
	var g:=920.
	var dy_suelo:float=maxf(12.,r.piso-r.origen.y)
	var t_fin:=(-vy+sqrt(maxf(0.,vy*vy+2.*g*dy_suelo)))/g
	var pos:Vector2
	var rot:float
	var en_suelo:=false
	var vel_giro:float=(8.5 if es_cab else 6.2)*(-1. if sem%2==0 else 1.)
	if u<t_fin:
		pos=r.origen+Vector2(vx*u,vy*u+.5*g*u*u)
		rot=vel_giro*u
	else:
		var dt1 := u - t_fin
		var reb1 := minf(.24, dt1)
		var y_reb := dy_suelo + reb1 * (g * reb1 - 215.)
		var dx_extra := reb1 * .46
		if dt1 > .24:
			# Segundo bote más corto al rodar por la tierra
			var reb2 := minf(.13, dt1 - .24)
			y_reb = dy_suelo + reb2 * (g * reb2 - 95.)
			dx_extra += reb2 * .26
		pos=r.origen+Vector2(vx*(t_fin+dx_extra),minf(dy_suelo,y_reb))
		rot=vel_giro*(t_fin+dx_extra*.85)
		en_suelo=dt1>=.20
	return {"pos":pos,"rot":rot,"en_suelo":en_suelo}

func _dibujar_un_resto(capa: Node2D, r: Dictionary) -> void:
	var u:=_edad(r.paso)
	if u<0. or u>2.4: return
	var pr:=_pos_resto(r,u)
	var fondo := smoothstep(1020,1200,r.distancia) if _estado.get("aserradero",false) else 0.
	var tinte:Color=TINTES[r.id%4]
	var color := tinte.darkened(fondo*.32+.045*maxf(0., 2.-float(r.tramo)))
	color = color.lerp(Color("6d5d66"),smoothstep(.45,1.5,u)*.48)
	color.a = 1.-smoothstep(1.8,2.4,u)
	Cuadros.dibujar_resto(capa,pr.pos,r.alto,r.id,r.parte,pr.rot,color)

func _infiltrados() -> void:
	pass

func _altura(z: Dictionary) -> float:
	if int(_estado.get("zona", 0)) >= 3:
		var base_m: float = ALTURAS[Pasillos.carriles(_estado.tramos.size()) - 2] + (z.id % 3) * 2.
		if z.get("corredor", false): base_m *= 0.94
		elif z.get("blindado", false): base_m *= 1.10
		elif z.get("mutante", false): base_m *= 1.21 if _cuatro_carriles else 1.32
		if _cuatro_carriles:
			base_m *= .73 if int(z.tramo) % 2 == 0 else .87
		return base_m * (1. - .32 * smoothstep(845., z.get("origen", 1240.), z.distancia))
	var alto: float = 146.+z.get("tramo",1)*16.+(z.id%3)*4.
	if z.get("corredor",false): alto*=.95
	if z.get("blindado",false): alto*=1.12
	if _estado.get("aserradero",false): alto *= 1.-.22*smoothstep(1020,1200,z.distancia)
	return alto

func _dibujar_sprite_especial(capa: Node2D, pie: Vector2, alto: float, fase: float, quieto: bool, golpe: float, carga: float, herida: float, muerte: float, color: Color, es_corredor: bool, es_mutante: bool, danado: bool) -> void:
	# Fase 2: animación real 4f de marcha/carrera (especiales.png) + 4f de ataque/daño/caída/cadáver (horda/*_acciones.png)
	var fila := 2 if es_mutante else (0 if es_corredor else 1)
	var acc_tex: Texture2D = ACC_MUTANTE if es_mutante else (ACC_CORREDOR if es_corredor else ACC_BLINDADO)
	var usar_acc := false
	var col_idx := 0
	var dx := 0.0
	var dy := 0.0

	if muerte >= 0.0:
		usar_acc = true
		col_idx = 2 if muerte < (0.34 if es_mutante else 0.24) else 3
		if col_idx == 2:
			dx = (10.0 if es_mutante else 14.0) * clampf(muerte / 0.24, 0.0, 1.0)
		else:
			dx = 16.0 if es_mutante else 22.0
	elif herida < 0.14 and es_corredor:
		usar_acc = true
		col_idx = 2
		dx = 8.0 * (1.0 - herida / 0.14)
	elif quieto and (golpe < 0.30 or carga > 0.35):
		usar_acc = true
		if es_corredor or es_mutante:
			col_idx = 1 if golpe < 0.26 else 0
		else:
			col_idx = 0 if golpe < 0.28 else 1
		if golpe < 0.24 and not reducido:
			dx = -9.0 * sin(clampf(golpe / 0.24, 0.0, 1.0) * PI)
	elif not es_corredor and not es_mutante and danado:
		# Blindado con escudo agrietado por debajo del 55 % de vida
		var f_b := int(floor(absf(fase) * 2.1)) % 4
		if f_b % 2 == 1:
			usar_acc = true
			col_idx = 1
		else:
			col_idx = f_b
	else:
		var vel_f := 3.6 if es_corredor else (1.8 if es_mutante else 2.2)
		col_idx = 0 if quieto else (int(floor(absf(fase) * vel_f)) % 4)
		if herida < 0.12:
			dx = 5.0 * (1.0 - herida / 0.12)

	var h_draw := alto * (1.22 if usar_acc else 1.18)
	var w_draw := h_draw
	var src: Rect2
	var tex_uso: Texture2D
	if usar_acc:
		tex_uso = acc_tex
		var cw := float(acc_tex.get_width()) / 4.0
		var ch := float(acc_tex.get_height())
		src = Rect2(float(col_idx) * cw, 0.0, cw, ch)
	else:
		tex_uso = SPR_ESPECIALES
		var cw := float(SPR_ESPECIALES.get_width()) / 4.0
		var ch := float(SPR_ESPECIALES.get_height()) / 3.0
		src = Rect2(float(col_idx) * cw, float(fila) * ch, cw, ch)
	# Alineado a la línea base de pies (margen suelo 6 % en hojas 4x1 y especiales)
	var dst := Rect2(pie.x + dx - w_draw * 0.5, pie.y + dy - h_draw * 0.94, w_draw, h_draw)
	var tint := color
	if herida < 0.09 and muerte < 0.0:
		tint = tint.lerp(Color("b6e9ff") if (not es_corredor and not es_mutante) else Color("fff4e0"), 0.55)
	capa.draw_texture_rect_region(tex_uso, dst, src, tint)
	# Chispa metálica pixel-art (vfx_combate.png) cuando un Blindado para balas con su escudo
	if not es_corredor and not es_mutante and herida < 0.14 and muerte < 0.0 and not reducido:
		var sp := pie + Vector2(-w_draw * 0.22, -alto * 0.56)
		VfxCombate.chispa_escudo(capa, sp, clampf(herida / 0.14, 0.0, 1.0), 46.0)

func _caminante_libre(capa: Node2D, z: Dictionary, muerte: float) -> void:
	var z_act: int = int(_estado.get("zona", 0))
	var proyeccion := _proyectar(z)
	var pie := Vector2(proyeccion.x, proyeccion.y)
	var alto := proyeccion.z
	var escala := alto/467.
	var golpe := _edad(z.get("golpe",-1000))
	var quieto: bool = not z.get("objetivo","").is_empty()
	var carga := 0.
	if quieto and muerte<0. and golpe>.5 and _fin==0.:
		carga = smoothstep(0.,1.,1.-float(z.ataque-_estado.paso)/16.)
	var impacto:Dictionary=_impactos.get(z.id,SIN_IMPACTO)
	var herida := _edad(impacto.get("paso",-100))
	var fuerza:float=impacto.get("fuerza",1.)
	if reducido: fuerza*=.42
	var fondo := smoothstep(980., z.get("origen", 1240.), z.distancia) if _estado.get("aserradero",false) else 0.
	var tinte:Color=TINTES[z.id%4]
	var color := tinte.darkened(fondo*.32+(.045*(2.-float(z.get("tramo",1))) if z_act < 3 else 0.0))
	if _cuatro_carriles and int(z.tramo) % 2 == 0:
		color *= FILA_FONDO
	if herida<.145:
		var destello := 1.-smoothstep(.012,.145,herida)
		var luz:=Color(.46,.32,.26,0) if impacto.get("carabina",false) else Color(.78,.28,.16,0)
		color+=luz*minf(1.,fuerza)*destello
	if muerte >= 0.:
		color = color.lerp(Color("655861"),smoothstep(.35,1.5,muerte)*.48)
		color.a = 1.-smoothstep(3.2,4.2,muerte)
	var corredor:bool=z.get("corredor",false)
	var blindado:bool=z.get("blindado",false)
	var mutante:bool=z.get("mutante",false)
	var avance:float=(z.origen-z.distancia)*ESCALA/((274. if corredor else 78.)*maxf(0.15, escala))+(z.id % 997)*.713
	if _cuatro_carriles and not reducido and not quieto:
		avance *= .86 + (z.id % 31) * .01
	if z_act >= 3 and (corredor or blindado or mutante):
		var danado_e: bool = float(z.get("vida", 1)) <= float(z.get("vida_max", 1)) * 0.55
		_dibujar_sprite_especial(capa, pie, alto, avance, quieto, golpe, carga, herida, muerte, color, corredor, mutante, danado_e)
	elif not corredor and not blindado and not mutante:
		var derribo_paso: int = z.get("derribo", -1)
		var derribo_edad: float = _edad(derribo_paso) if derribo_paso >= 0 else 99.
		Cuadros.dibujar_caminante(capa,pie,alto,z.id,avance,quieto,golpe,herida,muerte,fuerza,color,reducido,z.get("faltan",0),z.get("heridas",0),derribo_edad,bool(z.get("carabina_mortal",false)))
	else:
		_cuerpo.colocar(capa,pie,escala,color)
		_cuerpo.p.caminante(_estado.paso/60.+z.id*2.7+_fin,z.id,avance,quieto,golpe,carga,herida,muerte,corredor,fuerza)
		_cuerpo.zombie(corredor)
		if blindado:
			_cuerpo.coraza()
	# Llamas pixel art de Napalm / Quemadura (vfx_combate.png 4f) sobre enemigos ardiendo
	if muerte < 0. and int(z.get("fuego_pasos", 0)) > 0:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var alt := alto * (0.35 if Anatomia.arrastra(z.get("faltan", 0)) else 0.72)
		var t_fl := float(_estado.paso) / 60.0 + float(z.id) * 0.19
		VfxCombate.llama_napalm(capa, pie + Vector2(0.0, -alt * 0.22), t_fl, 26.0 if z_act >= 3 else 54.0)
	if blindado and muerte < 0. and z_act < 3:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var esc_pos := pie + Vector2(-8., -alto - 22.)
		var sh := PackedVector2Array([esc_pos + Vector2(-9, -7), esc_pos + Vector2(9, -7), esc_pos + Vector2(9, 2), esc_pos + Vector2(0, 10), esc_pos + Vector2(-9, 2)])
		capa.draw_colored_polygon(sh, Color("20364a"))
		capa.draw_polyline(sh + PackedVector2Array([sh[0]]), Color("88d2ff"), 2.5)
	if muerte < 0. and int(z.get("marca_hasta", -1)) >= int(_estado.paso):
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var mp := pie + Vector2(0., -alto * 0.72)
		capa.draw_arc(mp, 16. if z_act >= 3 else 20., 0., TAU, 16, Color("ffe266d8"), 2.5)
	if muerte < 0. and int(z.get("freno_hasta", -1)) >= int(_estado.paso):
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var fp := pie + Vector2(0., -4.)
		capa.draw_arc(fp, 18. if z_act >= 3 else 24., 0., TAU, 16, Color("72dcffc0"), 2.5)
	if corredor and muerte<0.:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		if not quieto and not reducido and not graficos_bajos:
			for st in 3:
				var sy := pie.y - (18.0 if z_act >= 3 else 34.0) - float(st) * (16.0 if z_act >= 3 else 28.0)
				capa.draw_line(Vector2(pie.x + 16.0, sy), Vector2(pie.x + 48.0 + float(st) * 8.0, sy), Color("ffaa5566"), 2.0)
		if z_act < 3:
			var encima:=pie+Vector2(-44 if not quieto else -18,-alto-14)
			for j in 2:
				var centro:=encima+Vector2(14*j,0)
				var marca:=PackedVector2Array([centro+Vector2(7,-8),centro+Vector2(0,0),centro+Vector2(7,8)])
				capa.draw_polyline(marca,Color("351619"),9.)
				capa.draw_polyline(marca,Color("ff9042"),4.5)

func _indice_clase(d: Dictionary) -> int:
	if d.has("clase"):
		var idx := CLASES.find(str(d.clase))
		if idx >= 0: return idx
	return 1 if d.get("exploradora", false) else 0

func _puesto(id: int) -> Vector2:
	if _puestos.has(id): return _puestos[id]
	var posicion := _calcular_puesto(id)
	_puestos[id] = posicion
	return posicion

func _calcular_puesto(id: int) -> Vector2:
	var d: Dictionary = _estado.defensores[id - 1]
	var cl := _indice_clase(d)
	var z_act: int = int(_estado.get("zona", 0))
	if z_act >= 3:
		var n := Pasillos.carriles(_estado.tramos.size())
		var posicion: int = cl
		if cl == 0:
			for i in (id - 1):
				if _indice_clase(_estado.defensores[i]) == 0:
					posicion = 6
					break
		# La llegada de un refuerzo nunca desplaza al que ya está disparando.
		var puesto: Vector2 = FORMACIONES[n - 2][posicion]
		return Vector2(puesto.x, Pasillos.EJES[n - 1][int(puesto.y)] + 76.)
	if cl == 1:
		return Vector2(184, 434) if _estado.get("eras", false) else Vector2(168, 578)
	if cl == 2: return Vector2(278, 626)
	if cl == 3: return Vector2(328, 568)
	if cl == 4: return Vector2(126, 636)
	if cl == 5: return Vector2(138, 728)
	if _estado.get("eras", false):
		var previos := 0
		for i in (id - 1):
			if _indice_clase(_estado.defensores[i]) == 0: previos += 1
		return PIES if previos == 0 else Vector2(204, 646)
	var prev_v := 0
	for i in (id - 1):
		if _indice_clase(_estado.defensores[i]) == 0: prev_v += 1
	return PIES if prev_v == 0 else Vector2(204, 646)

func _tam(id: int) -> float:
	var cl := _indice_clase(_estado.defensores[id - 1])
	var k_mult := 1.
	if int(_estado.get("zona", 0)) >= 3:
		k_mult = ESCALAS[Pasillos.carriles(_estado.tramos.size()) - 2]
		if _estado.has("bajas_apoyo"): k_mult *= 1.13
	if cl == 1: return .82 * k_mult
	if cl == 2: return .88 * k_mult
	if cl == 3: return .82 * k_mult
	if cl == 4: return .82 * k_mult
	if cl == 5: return .92 * k_mult
	return (1. if _puesto(id) == PIES else .91) * k_mult


func _blanco(b: Dictionary) -> Vector2:
	if b.get("lider",false) and _estado.has("duelo"):
		var d: Dictionary = _estado.duelo
		var salto := clampf(float(d.edad-d.salida)/(d.aterrizaje-d.salida),0.,1.)
		var pies := Pasillos.pie_lider(_estado.tramos.size(), d.jefe, salto)
		return pies + Vector2(0., 76. - lerpf(90., 217., salto) - 508.*salto*(1.-salto))
	if Anatomia.arrastra(b.get("faltan",0)):
		return _pie(b)-Vector2(16,_altura(b)*.24)
	return _pie(b)-Vector2(10,_altura(b)*.69)

func _blanco_parte(e: Dictionary) -> Vector2:
	if e.get("lider",false): return _blanco(e)
	var parte:int=e.get("parte",0)
	if parte==0: return _blanco(e)
	var pie:=_pie(e)
	var alto:=_altura(e)
	var arr:=Anatomia.arrastra(e.get("faltan",0))
	if parte==Anatomia.CABEZA:
		return pie-Vector2(22. if arr else 14., alto*(.32 if arr else .86))
	if parte==Anatomia.BRAZO_I:
		return pie-Vector2(36. if arr else 32., alto*(.20 if arr else .66))
	if parte==Anatomia.BRAZO_D:
		return pie-Vector2(-8., alto*(.22 if arr else .62))
	if parte==Anatomia.PIERNA_I or parte==Anatomia.PIERNA_D:
		return pie-Vector2(10. if parte==Anatomia.PIERNA_I else -16., alto*.28)
	return pie-Vector2(10., alto*(.24 if arr else .62))

func _rodilla(id:int)->bool:
	# El primer recluta toma posición por sí mismo y la mantiene si cae el muro.
	return _puesto(id)==PIES and _estado.has("tramos")

func _apoyar(id:int,retraso:=0.):
	if _rodilla(id):
		var peso:=1. if reducido else smoothstep(0.,.34,_edad(_entrada)-retraso)
		_cuerpo.p.apoyar(peso)

func identidad(id:int)->int:
	if _estado.defensores[id-1].has("exploradora"): return 0
	var indice:=0
	for i in (id-1):
		if not _estado.defensores[i].has("exploradora"): indice+=1
	return indice

func _fortificado(id:int)->bool:
	return _protegido(id) and "sacos" in _estado.get("talentos",[])

func _protegido(id:int)->bool:
	return _puesto(id)==PIES and not _estado.get("tramos",[]).is_empty() and _estado.tramos[0]>0

func _gesto(id:int,accion:Vector2):
	if _protegido(id): _cuerpo.p.cubrir(_cuerpo.p.gesto)
	if accion.y>0.: _cuerpo.p.vigilar(int(accion.x),accion.y)

func _visual_defensor(d: Dictionary) -> Dictionary:
	var id: int = int(d.id)
	var cl := _indice_clase(d)
	var cl_id: String = CLASES[cl]
	if not DefEvo.soporta_clase(cl_id):
		return {"usar": false, "clase_id": cl_id, "evo": "base", "comps": [], "altura": 228.0 * _tam(id), "def_extra": false}
	var eq_map: Dictionary = _estado.get("equipo_visual", {})
	var eq_v: Dictionary = eq_map.get(cl_id, {})
	var tal_vol: Array = _estado.get("talentos", []) if cl == 0 else []
	var tal_cl: Array = _estado.get("talentos_clases", {}).get(cl_id, []) if cl > 0 else []
	var evo := DefEvo.resolver_etapa(cl_id, eq_v, tal_vol, tal_cl)
	var comps := DefEvo.complementos_activos(cl_id, eq_v, tal_vol, tal_cl)
	var dominio := DefEvo.dominio_activo(cl_id, tal_vol, tal_cl)
	var def_flag := bool(eq_v.get("definitivo", false)) or dominio
	var def_extra := def_flag and evo in ["tormenta", "plasma", "infernal"]
	var vehiculo := DefEvo.resolver_vehiculo(cl_id, eq_v, tal_cl)
	# Conservar la pose arrodillada aprobada de El Pinar (voluntario_rodilla.png) para el Voluntario inicial
	# en zona < 3 mientras siga en etapa base con pistola o solo Carabina.
	var usar := true
	if cl == 0 and _rodilla(id) and int(_estado.get("zona", 0)) < 3 and evo == "base":
		var solo_arma1: bool = comps.is_empty() or (comps.size() == 1 and str(comps[0]) == "arma1")
		if solo_arma1:
			usar = false
	var altura := 228.0 * _tam(id)
	return {"usar": usar, "clase_id": cl_id, "evo": evo, "comps": comps, "altura": altura, "def_extra": def_extra, "vehiculo": vehiculo, "dominio": dominio}

func _preparar_arma(d: Dictionary) -> void:
	var id: int = d.id
	var tiro: Dictionary = _tiros.get(id,{})
	var edad := _edad(tiro.get("paso",-100))
	var muerte := _edad(_derribos[id]) if _derribos.has(id) else -1.
	var clase := _indice_clase(d)
	var rifle: bool = clase == 0 and _estado.mejorada and (edad>.12 or tiro.get("carabina",true))
	var recarga: bool = d.disparos>0 and d.disparos%6==0 and muerte<0.
	var t: float = _estado.paso/60.+id*1.6+_fin
	var herida := _edad(_heridas.get(id,-100))
	var tiempo_carga:float=d.get("arma",_estado.get("arma",{})).get("intervalo",41)/60.
	var desde:=10. if reducido else _edad(_equipado)
	var piezas:Array=[] if clase else _estado.get("talentos",[])
	var clase_pose := clase if clase <= 2 else 0
	var vis := _visual_defensor(d)
	var usar_evo: bool = bool(vis.usar)
	var usar_cuadros := (not usar_evo) and muerte < 0. and clase <= 2
	var angulo := 0.
	var accion := Vector2.ZERO
	var cierre := 0.
	var boca_real := Vector2.ZERO
	var rayo_real := Vector2.RIGHT
	var vaina_real := Vector2.ZERO
	# Los sprites evolutivos ya tienen anclas de boca, dirección y casquillo.
	# Solo la pose articulada necesita buscar blanco y resolver las articulaciones.
	if not usar_evo or not _estado.has("total_escala"):
		var blanco := Vector2(1100,558)
		var cerca := INF
		var elegido: Dictionary = {}
		for z in _estado.enemigos:
			if clase and z.id==tiro.get("objetivo",-1):
				cerca=z.distancia
				elegido=z
				break
			if z.distancia<cerca:
				cerca=z.distancia
				elegido=z
		if not elegido.is_empty(): blanco = _blanco(elegido)
		var boca := _puesto(id)+Vector2(117 if rifle else 112,-192 if rifle else -207)*_tam(id)
		angulo = clampf((blanco-boca).angle(),-.36,.36)
		if cerca==INF: angulo=.36*smoothstep(.12,.48,edad)
		_cuerpo.colocar(_figuras,_puesto(id),.526*_tam(id),Color.WHITE)
		if cerca!=INF and muerte<0.:
			# La línea de mira parte del arma en reposo. El retroceso no corrige su propio ángulo.
			_cuerpo.p.soldado(t,0.,herida,-1.,rifle,false,angulo,clase_pose,piezas,tiempo_carga,desde)
			_apoyar(id)
			var salida:Vector2=_cuerpo.base*_cuerpo.p.muzzle
			angulo=clampf((blanco-salida).angle(),-.44,.44)
		if _protegido(id): angulo=minf(angulo,.11)
		_cuerpo.p.soldado(t,edad,herida,muerte,rifle,recarga,angulo,clase_pose,piezas,tiempo_carga,desde)
		_apoyar(id)
		if not reducido and cerca==INF and muerte<0. and edad>.8 and herida>.6 and _estado.estado!="derrota":
			accion=Identidad.gesto(_estado.paso,id)
		_gesto(id,accion)
		boca_real = _cuerpo.base * _cuerpo.p.muzzle
		rayo_real = _cuerpo.p.barrel
		vaina_real = _cuerpo.base * _cuerpo.p.shell
		cierre = _cuerpo.p.cierre if not rifle else 0.
	elif clase_pose == 0 and not rifle and edad < .1:
		# Desplazamiento breve del fogonazo en Fuego.boca (poses.gd).
		cierre = smoothstep(0., .024, edad) * (1. - smoothstep(.04, .087, edad))
	if usar_evo:
		var veh_id: String = str(vis.get("vehiculo", ""))
		var ancla_e: Dictionary
		if not veh_id.is_empty():
			ancla_e = DefEvo.anclas_vehiculo(veh_id, _puesto(id), float(vis.altura), edad, t, muerte, reducido)
		else:
			ancla_e = DefEvo.anclas_en_mundo(str(vis.clase_id), str(vis.evo), _puesto(id), float(vis.altura),
				edad, recarga, tiempo_carga, herida, muerte, t, reducido, vis.comps)
		boca_real = ancla_e.boca
		rayo_real = ancla_e.dir
		vaina_real = ancla_e.casquillo
	elif usar_cuadros:
		var ancla := Cuadros.anclas_defensor(_puesto(id), _tam(id), clase, _rodilla(id), _protegido(id), rifle, piezas, edad, recarga, tiempo_carga, reducido)
		boca_real = ancla.boca
		rayo_real = ancla.dir
		vaina_real = ancla.casquillo
	elif clase >= 3:
		_espec.encare = 0.0
		_espec.colocar(_figuras, _puesto(id), .44 * _tam(id), Color.WHITE)
		_espec.preparar(clase, t, edad, recarga, tiempo_carga, angulo, herida, muerte)
		boca_real = _espec.base * _espec.p.muzzle
		rayo_real = _espec.p.barrel
		vaina_real = _espec.base * _espec.p.shell
	_armas[id]={"accion":accion,"cierre":cierre,"boca":boca_real,"rayo":rayo_real,"tiempo":t,
		"clase":clase,"piezas":piezas,"tiro":edad,"golpe":herida,"muerte":muerte,"rifle":rifle,"cambio":recarga,"angulo":angulo,"intervalo":tiempo_carga,"desde":desde,"vis":vis}
	if not tiro.is_empty() and not tiro.has("salida"):
		if usar_evo:
			var veh_id0: String = str(vis.get("vehiculo", ""))
			var ancla_e0: Dictionary
			if not veh_id0.is_empty():
				ancla_e0 = DefEvo.anclas_vehiculo(veh_id0, _puesto(id), float(vis.altura), 0.0, t, -1.0, reducido)
			else:
				ancla_e0 = DefEvo.anclas_en_mundo(str(vis.clase_id), str(vis.evo), _puesto(id), float(vis.altura),
					0.0, false, tiempo_carga, 9.0, -1.0, t, reducido, vis.comps)
			tiro.salida = ancla_e0.boca
			tiro.casquillo = ancla_e0.casquillo
			tiro.dir = ancla_e0.dir
		elif usar_cuadros:
			var ancla0 := Cuadros.anclas_defensor(_puesto(id), _tam(id), clase, _rodilla(id), _protegido(id), tiro.carabina and not clase, piezas, 0., false, tiempo_carga, reducido)
			tiro.salida = ancla0.boca
			tiro.casquillo = ancla0.casquillo
			tiro.dir = ancla0.dir
		elif clase >= 3:
			tiro.salida = boca_real
			tiro.casquillo = vaina_real
			tiro.dir = rayo_real
		else:
			_cuerpo.p.soldado(t-edad,0.,maxf(0.,herida-edad),-1.,tiro.carabina and not clase,false,angulo,clase_pose,piezas,tiempo_carga,maxf(0.,desde-edad))
			_apoyar(id,edad)
			tiro.salida=_cuerpo.base*_cuerpo.p.muzzle
			tiro.casquillo=_cuerpo.base*_cuerpo.p.shell
			tiro.dir=_cuerpo.p.barrel
		tiro.piso=_puesto(id).y-4.
		if _protegido(id):
			tiro.piso-=70. if _estado.tramos[0]<=.30*_estado.resistencia else 124.
		_trayectos[tiro.id]={"punto":tiro.salida,"distancia":tiro.distancia,"dir":tiro.dir}
		if not reducido and not graficos_bajos and edad<=.94: _vainas.append(tiro)

func _voluntario(d: Dictionary) -> void:
	var id: int = d.id
	var a: Dictionary = _armas[id]
	if d.vida <= 0 and (a.muerte<0. or a.muerte>1.6): return
	var color := Color.WHITE if id == 1 else Color(.93,.97,1.07)
	if _cuatro_carriles: color *= Color(1.20, 1.22, 1.22)
	color += Color(.65,-.4,-.4,0)*(1.-smoothstep(0,.28,a.golpe))
	color.a = 1.-smoothstep(1.,1.6,a.muerte)
	var fog := (.34 if reducido else 1.)*(1.-smoothstep(.0,.115,a.tiro))
	var vis: Dictionary = a.get("vis", {})
	if bool(vis.get("usar", false)):
		var veh_v: String = str(vis.get("vehiculo", ""))
		if not veh_v.is_empty():
			DefEvo.dibujar_vehiculo(_figuras, veh_v, _puesto(id), float(vis.altura),
				a.tiro, a.tiempo, a.golpe, a.muerte, color, fog, reducido, false)
		else:
			DefEvo.dibujar(_figuras, str(vis.clase_id), str(vis.evo), _puesto(id), float(vis.altura),
				vis.comps, a.tiro, a.cambio, a.intervalo, a.tiempo, a.golpe, a.muerte,
				color, fog, reducido, bool(vis.get("def_extra", false)), false)
		if vis.dominio and d.vida > 0:
			var altura: float = vis.altura * (1.44 if veh_v.begins_with("heli") else 1.06)
			DefEvo.insignia_dominio(_figuras, _puesto(id) - Vector2(0, altura + 7.), clampf(vis.altura * .09, 6., 11.), a.tiempo, reducido)
		return
	if a.muerte < 0. and int(a.clase) <= 2:
		Cuadros.dibujar_defensor(_figuras,_puesto(id),_tam(id),a.clase,_rodilla(id),_protegido(id),a.rifle,a.piezas,a.tiro,a.cambio,a.intervalo,a.tiempo,a.golpe,color,fog,reducido)
		return
	if int(a.clase) >= 3:
		_espec.identidad = -1
		_espec.encare = 0.0
		_espec.colocar(_figuras, _puesto(id), .44 * _tam(id), color)
		_espec.preparar(int(a.clase), a.tiempo, a.tiro, a.cambio, a.intervalo, a.angulo, a.golpe, a.muerte)
		_espec.pintar(int(a.clase))
		_figuras.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	_cuerpo.identidad=identidad(id)
	_cuerpo.fogonazo=fog
	_cuerpo.colocar(_figuras,_puesto(id),.526*_tam(id),color)
	_cuerpo.p.soldado(a.tiempo,a.tiro,a.golpe,a.muerte,a.rifle,a.cambio,a.angulo,a.clase,a.piezas,a.intervalo,a.desde)
	_apoyar(id)
	_gesto(id,a.accion)
	_cuerpo.soldier(a.rifle,a.piezas)

func _rotulo(txt: String, pos: Vector2, fuente: Font, tam: int, color: Color) -> void:
	$Panel.draw_string(fuente, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _polvo(pie: Vector2, edad: float) -> void:
	if reducido or graficos_bajos or edad<0. or edad>.46: return
	var u := edad/.46
	for i in 15:
		var pos := pie+Vector2((i*57%229-114)*sqrt(u),-(i*47%44)*sin(PI*u))
		$Panel.draw_rect(Rect2(pos,Vector2(14+i%10,6+i%7)),Color(.85,.59,.34,.44*(1.-u)))

func _panel() -> void:
	if _estado.is_empty(): return
	# Separar una vez por carril para evitar repasar todos los grupos por cada posta.
	var carriles := [[], [], [], []]
	var varios: bool = _estado.has("tramos") and _estado.tramos.size() > 3
	if varios and not _estado.balas.is_empty():
		for z in _estado.enemigos:
			carriles[z.tramo >> 1].append(z)
	for bala in _estado.balas:
		var punta := Vector2(LINEA + ESCALA*bala.distancia, BOCA.y + 42.*minf(1., bala.distancia/850.))
		var cola := punta - Vector2(82, 4)
		if bala.has("tramo"):
			var tramo:Dictionary=_trayectos.get(bala.id,{})
			var origen:Vector2=tramo.get("punto",_armas[bala.tirador].boca if _armas.has(bala.tirador) else BOCA)
			var inicio:float=tramo.get("distancia",bala.origen)
			var objetivo := Vector2(BOCA.x+bala.alcance*ESCALA,509.+bala.tramo*24.)
			var cerca := INF
			var elegido: Dictionary = {}
			for z in (carriles[bala.tramo >> 1] if varios else _estado.enemigos):
				if bala.has("objetivo") and z.id!=bala.objetivo: continue
				if z.id in bala.tocados or z.distancia < bala.distancia or z.distancia>=cerca: continue
				cerca = z.distancia
				elegido = z
			if not elegido.is_empty(): objetivo = _blanco(elegido)
			if bala.get("granada", false):
				var meta_g: float = maxf(inicio + 1., float(bala.get("meta_dist", bala.alcance)))
				var u_g := clampf((float(bala.distancia) - inicio) / maxf(1., meta_g - inicio), 0., 1.)
				var destino_g := _pie_base({"id": bala.id, "tramo": bala.tramo, "distancia": meta_g}) - Vector2(0., 34.)
				var arco_y := sin(u_g * PI) * 115.
				punta = origen.lerp(destino_g, u_g) - Vector2(0., arco_y)
				var u_ant := maxf(0., u_g - 0.10)
				cola = origen.lerp(destino_g, u_ant) - Vector2(0., sin(u_ant * PI) * 115.)
				$Panel.draw_line(cola, punta, Color("ff9e42b8"), 4.)
				$Panel.draw_circle(punta, 7., Color("222c38"))
				$Panel.draw_circle(punta, 5., Color("5d7362"))
				$Panel.draw_circle(punta + Vector2(-2., -2.), 2.5, Color("ffcf66"))
				continue
			if bala.has("objetivo") and cerca!=INF and not bala.get("posta", false):
				var col_mira := Color("66e0ff") if bala.get("francotiradora", false) else Color("79ffb4")
				for j in 4:
					var v:=Vector2.from_angle(PI*.5*j)
					var c:=objetivo+v*28
					$Panel.draw_line(c-v.orthogonal()*7,c+v.orthogonal()*7,col_mira,4.)
				if not reducido:
					$Panel.draw_line(origen,objetivo,Color(col_mira, 0.34),2.5 if bala.get("francotiradora", false) else 2.)
			var recorrido:float=maxf(0.,bala.distancia-inicio)
			if cerca==INF or objetivo.x<=origen.x:
				punta=origen+tramo.get("dir",Vector2.RIGHT)*recorrido*ESCALA
			else:
				punta=origen.lerp(objetivo,minf(1.,recorrido/maxf(1.,cerca-inicio)))
			if bala.get("posta", false):
				var disp_y: float = (float(int(bala.get("indice", 0))) - 2.0) * 6.5
				punta.y += disp_y
				cola = punta - (punta - origen).limit_length(46.)
			elif bala.get("francotiradora", false):
				cola = punta - (punta - origen).limit_length(180.)
			else:
				cola=punta-(punta-origen).limit_length(112. if bala.carabina else 68.)
		var verde:bool=bala.get("exploradora",false)
		if verde:
			var dir:=(punta-cola).normalized()
			for i in [-1,1]:
				$Panel.draw_line(cola+dir.orthogonal()*i*8.,punta,Color("50ffb4"),3.)
		var tono_bala: Color = Fuego.tono(bala)
		if bala.get("francotiradora", false): tono_bala = Color("66e0ff")
		elif bala.get("posta", false): tono_bala = Color("ffb545")
		elif bala.get("rafaga_soldado", false): tono_bala = Color("ffe168")
		var rama_b: String = str(bala.get("rama", ""))
		if rama_b == "napalm": tono_bala = Color("ff6e2a")
		elif rama_b == "perforante": tono_bala = Color("66e0ff")
		elif rama_b == "rafaga": tono_bala = Color("ffe066")
		if graficos_bajos or (varios and _estado.balas.size() > 12):
			$Panel.draw_line(cola, punta, Color(tono_bala, .85), 3.)
			$Panel.draw_line(cola.lerp(punta, .77), punta, Color("fff7db"), 2.)
		else:
			Fuego.estela($Panel,cola,punta,tono_bala)
	for ex in _explosiones:
		var u_ex := clampf(_edad(ex.paso) / 0.56, 0., 1.)
		VfxCombate.explosion($Panel, ex.centro, u_ex, 196.0, not graficos_bajos)
	for id in _tiros:
		if _armas.has(id) and _armas[id].tiro < .1:
			if not graficos_bajos or reducido:
				Fuego.boca($Panel, _armas[id], _tiros[id].id, reducido)
			if not reducido:
				VfxCombate.fogonazo($Panel, _armas[id].boca, int(_armas[id].clase), 44.0)
	if not reducido:
		for v in _vainas: Fuego.residuos($Panel,v,_edad(v.paso))
	for e in _chispas:
		var simple: bool = reducido or graficos_bajos or (varios and not e.get("mortal", false) and not e.get("lider", false))
		var edad := _edad(e.paso)
		if not simple or edad < .108: Fuego.impacto($Panel, e, edad, simple)
	for e in _caidas:
		var edad := _edad(e.paso) - .54
		if edad >= 0. and edad <= .46 and not reducido and not graficos_bajos:
			var p := _proyectar(e)
			_polvo(Vector2(p.x + 66., p.y), edad)
	for id in _derribos:
		if id <= _estado.defensores.size(): _polvo(_puesto(id)-Vector2(49,0),_edad(_derribos[id])-.78)
	if not panel_ensayo:
		var rojo := 1.-smoothstep(0.,.36,_edad(maxi(_heridas.get(1,-100),_heridas.get(2,-100))))
		if rojo > 0. and not reducido: $Panel.draw_rect(Rect2(-200,-120,2300,1060),Color(.9,.06,.02,.15*rojo))
		var horda_densa: bool = int(_estado.get("zona", 0)) >= 3 and _estado.enemigos.size() > 6
		var barras: Array[Rect2] = []
		for z in _estado.enemigos:
			if z.has("lider") or z.vida <= 0: continue
			# En cuatro carriles mantener despejadas las cabezas de la fila de atrás.
			if _cuatro_carriles and horda_densa and not _impactos.has(z.id): continue
			if not _impactos.has(z.id) and z.objetivo.is_empty(): continue
			# En hordas masivas (zonas 4-12 con >6 enemigos), ocultar barras redundantes de caminantes/corredores
			# para evitar el apilamiento rojo sobre la barricada; mostrar solo Blindados y Mutantes dañados.
			var es_mut: bool = z.get("mutante", false)
			var es_bli: bool = z.get("blindado", false)
			if horda_densa and (not (es_mut or es_bli) or z.vida == z.vida_max):
				continue
			var arr:bool=Anatomia.arrastra(z.get("faltan",0))
			var ancho_b := 62. if es_mut else (48. if es_bli else (44. if arr else 52.))
			if _cuatro_carriles and horda_densa: ancho_b = 41. if es_mut else 34.
			var p := _proyectar(z)
			var off_y := (p.z * .38 + 16.) if arr else p.z + (18. if horda_densa else (58. if z.get("corredor",false) else 36.))
			var pos := Vector2(p.x, p.y) - Vector2(ancho_b * .5 + (14. if arr else 0.), off_y)
			if horda_densa:
				var espacio := Rect2(pos, Vector2(ancho_b, 9.)).grow(6.)
				var solapa := false
				for r in barras:
					if r.intersects(espacio):
						solapa = true
						break
				if solapa: continue
				barras.append(espacio)
			$Panel.draw_rect(Rect2(roundf(pos.x), roundf(pos.y), ancho_b + 4., 9. if es_mut else 8.), Color("140b14"))
			if not reducido and _impactos.has(z.id):
				var contacto:Dictionary=_impactos[z.id]
				var resto:=1.-smoothstep(.07,.31,_edad(contacto.paso))
				if resto>0.:
					var anterior:float=minf(z.vida_max,z.vida+contacto.dano*resto)
					$Panel.draw_rect(Rect2(roundf(pos.x+2.), roundf(pos.y+2.), ancho_b*anterior/z.vida_max, 5. if es_mut else 4.), Color("ffe1a3"))
			var col_vida := Color("72ff6e") if es_mut else (Color("7cc4ff") if es_bli else Color("fd7159"))
			$Panel.draw_rect(Rect2(roundf(pos.x+2.), roundf(pos.y+2.), ancho_b*z.vida/z.vida_max, 5. if es_mut else 4.), col_vida)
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

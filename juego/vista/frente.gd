extends Node2D
## Proyección del estado en el escenario. No conoce el reloj ni las reglas.
const Identidad=preload("res://vista/identidad.gd")
const Cuadros=preload("res://vista/cuadros.gd")
const DefEvo=preload("res://vista/defensor_evo.gd")
const VfxCombate=preload("res://vista/vfx_combate.gd")
const Anatomia=preload("res://simulacion/anatomia.gd")
const ASERRADERO_FRENTE := preload("res://arte/aserradero_lateral_frente.png")
const ASERRADERO_RECT := Rect2(1780., 221., 689., 376.)
const SPR_ESPECIALES := preload("res://arte/especiales.png")
const ACC_CORREDOR := preload("res://arte/horda/corredor_acciones.png")
const ACC_BLINDADO := preload("res://arte/horda/blindado_acciones.png")
const ACC_MUTANTE := preload("res://arte/horda/mutante_acciones.png")
var _cuerpo := preload("res://vista/cuerpos.gd").new()
var _espec := preload("res://vista/especialistas.gd").new()
var _armas := {}
const Fuego=preload("res://vista/fuego.gd")
var _sangre := preload("res://vista/sangre.gd").new()
var _trayectos:={}
var _vainas:Array[Dictionary]=[]
var _chispas: Array[Dictionary] = []
var reducido := false
const PIES := Vector2(284, 706)
const BOCA := Vector2(304, 515)
const SUELO := 722.
const LINEA := 429.
const ESCALA := .91
const CARRIL_Y := [632., 694., 760.]
const MURO_CONTACTO := [550., 516., 480.]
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
var _muro_nodo: Node = null
var _acceso_nodo: Node = null

func refrescar_muro() -> void:
	_figuras.queue_redraw()

func enlazar_acceso(nodo: Node) -> void:
	_acceso_nodo = nodo

func _ready() -> void:
	_cuerpo.p.en_frente=true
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
	if estado.has("tramos"):
		# Orden de profundidad solo en la copia de presentación.
		estado.enemigos.sort_custom(func(a,b): return _pie(a).y < _pie(b).y)
	_pausa = pausa
	var nuevos:Array[Dictionary]=[]
	for e in eventos:
		match e.tipo:
			"recluta":
				if _puesto(e.id)==PIES: _entrada=e.paso
			"tiro": _tiros[e.tirador] = e.duplicate()
			"explosion":
				var ex: Dictionary = e.duplicate()
				ex.centro = _pie(e) - Vector2(0., 56.)
				_explosiones.append(ex)
			"contacto": _heridas[e.defensor] = e.paso
			"caida": _derribos[e.id] = e.paso
			"impacto":
				var golpe:Dictionary=e.duplicate()
				golpe.fuerza=clampf((.96 if e.carabina else .66)+e.dano*.027,.65,1.42)
				_impactos[e.id]=golpe
				nuevos.append(golpe)
			"baja":
				var car_m := false
				var fz_m := 1.0
				if _impactos.has(e.id):
					_impactos[e.id].mortal=true
					_impactos[e.id].fuerza+=.13
					car_m = bool(_impactos[e.id].get("carabina", false))
					fz_m = float(_impactos[e.id].get("fuerza", 1.0))
				var caida: Dictionary = e.duplicate()
				caida.carabina_mortal = car_m
				caida.fuerza_mortal = fz_m
				caida.golpe_suelo = false
				_caidas.append(caida)
				while _caidas.size() > 24:
					_impactos.erase(_caidas.pop_front().id)
				if not e.get("lider",false):
					var es_dec := (int(e.get("faltan",0)) & Anatomia.CABEZA) != 0
					_sangre.registrar_baja(e.paso, e.id, _pie(e), es_dec)
					if es_dec and not reducido:
						_sangre.registrar_fuente_cuello(e.paso, e.id, _pie(e), _altura(e), fz_m)
	if estado.estado in ["despejado", "derrota"]:
		_fin += delta
	while not _caidas.is_empty() and _edad(_caidas[0].paso) > 4.2:
		_impactos.erase(_caidas.pop_front().id)
	if not reducido:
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
	if not reducido:
		for z in estado.enemigos:
			if z.has("lider"): continue
			var fl: int = z.get("faltan", 0)
			if Anatomia.arrastra(fl):
				_sangre.registrar_rastro(estado.paso, z.id, _pie(z), true, false)
			elif Anatomia.cojea(fl) or z.get("heridas", 0) != 0:
				_sangre.registrar_rastro(estado.paso, z.id, _pie(z), false, true)
	for d in estado.defensores:
		_preparar_arma(d)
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
				var tr_i: int = clampi(int(e.tramo), 0, 2)
				if float(e.distancia) <= float(_estado.frente[tr_i]) + 110.:
					var alt_rel := 0.25 if Anatomia.arrastra(e.get("faltan", 0)) else 0.72 if p_imp == Anatomia.CABEZA else 0.50
					_sangre.registrar_salpicadura_muro(tr_i, e.paso, e.id, alt_rel)
		if e.get("amputado",false) and not reducido and not e.get("corredor",false) and not e.get("lider",false):
			var p_amp:int=e.get("parte",0)
			if p_amp in [Anatomia.CABEZA,Anatomia.BRAZO_I,Anatomia.BRAZO_D,Anatomia.PIERNA_I,Anatomia.PIERNA_D]:
				_restos.append({"id":e.id,"paso":e.paso,"parte":p_amp,"origen":e.centro,"piso":_pie(e).y-4.,
					"alto":_altura(e),"fuerza":e.fuerza,"tramo":e.get("tramo",2),"distancia":e.distancia,"bala":e.bala,"manchado":false})
		if e.restantes>0:
			_trayectos[e.bala]={"punto":e.centro,"distancia":e.distancia,"dir":e.dir}
	# Una perforación arranca en el contacto anterior, aunque el arma ya haya vuelto a disparar.
	var en_vuelo:={}
	for b in estado.balas:
		if _trayectos.has(b.id): en_vuelo[b.id]=_trayectos[b.id]
	_trayectos=en_vuelo
	queue_redraw()
	_figuras.queue_redraw()
	if not panel_ensayo: _cruce.queue_redraw()
	$Panel.queue_redraw()

func _edad(paso: int) -> float:
	return float(_estado.paso - paso) / _hz + _fin

func _carril_y(tr: int) -> float:
	var n: int = _estado.tramos.size() if _estado.has("tramos") else 3
	if n <= 3:
		return CARRIL_Y[clampi(tr, 0, 2)]
	var n_car := 2 if n <= 4 else (3 if n <= 6 else 4)
	var car := clampi(floori(float(tr) / 2.0), 0, n_car - 1)
	var sub := tr % 2
	var ys: Array = [662., 752.] if n_car == 2 else ([634., 712., 790.] if n_car == 3 else [608., 668., 728., 788.])
	return float(ys[car]) + (float(sub) - 0.5) * 14.

func _muro_x(tr: int) -> float:
	var n: int = _estado.tramos.size() if _estado.has("tramos") else 3
	if n <= 3:
		return MURO_CONTACTO[clampi(tr, 0, 2)]
	return 486. + float(tr % 2) * 26.

func _pie(z: Dictionary) -> Vector2:
	if z.has("tramo"):
		var n_tr: int = _estado.tramos.size() if _estado.has("tramos") else 3
		var tr: int = clampi(int(z.tramo), 0, maxi(0, n_tr - 1))
		var f_muro: float = float(_estado.frente[tr]) if _estado.has("frente") and _estado.frente.size() > tr else [230., 340., 450.][clampi(tr, 0, 2)]
		var x_muro: float = _muro_x(tr)
		var x_salida := 1730. if (_estado.get("aserradero", false) and _estado.get("zona", 0) == 0) else 1414.
		var x: float
		if z.distancia >= f_muro:
			var u := clampf((z.distancia - f_muro) / maxf(1., 1200. - f_muro), 0., 1.)
			x = lerpf(x_muro, x_salida, u)
		else:
			var u_b := clampf(z.distancia / maxf(1., f_muro), 0., 1.)
			x = lerpf(298., x_muro, u_b)
		var y: float = _carril_y(tr)
		var punto := Vector2(x + ((z.id * 23) % 41) - 18., y + ((z.id * 17) % 15) - 7.)
		if _estado.get("aserradero", false) and _estado.get("zona", 0) != 0 and _estado.get("zona", 0) < 3:
			var u_salida := smoothstep(930., 1190., z.distancia)
			punto.y = lerpf(punto.y, 592. + (tr - 1) * 14., u_salida)
		return punto
	return Vector2(LINEA + z.distancia * ESCALA, SUELO - (z.id % 3) * 11.)

func _sombra(lugar: Vector2, radio: float) -> void:
	draw_set_transform(lugar, 0., Vector2(1., .125))
	for i in 4:
		draw_circle(Vector2.ZERO, radio * (1. - i * .18), Color(.012, .016, .045, .28 + i * .07))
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

func _mar_de_zombis() -> void:
	var z_idx: int = int(_estado.get("zona", 0))
	if z_idx < 3 or _estado.has("duelo") or _estado.estado != "en_curso":
		return
	var tot: int = maxi(1, int(_estado.get("total", 180)))
	var bajas_act: int = int(_estado.get("bajas", 0))
	var resto := clampf(1.0 - float(bajas_act) / float(tot), 0.0, 1.0)
	if resto <= 0.02:
		return
	var t := float(_estado.paso) / float(maxi(1, _hz))
	# Mar de zombis al fondo derecho (horizonte x=1060..1720) a escala táctica para dar sensación de millones sin ensuciar el frente
	var base_n := 54 if z_idx < 6 else (120 if z_idx < 9 else (180 if z_idx < 11 else 240))
	var cant := int(round(float(base_n) * (0.28 + 0.72 * resto)))
	var ojo_col := Color("ff9e3d") if z_idx < 6 else (Color("67ff9e") if z_idx < 9 else Color("ff3b9a"))
	var sil_lejos := Color("141724c8") if z_idx < 6 else (Color("0d1624d0") if z_idx < 9 else Color("1d0f24d8"))
	var sil_cerca := Color("24222cd8") if z_idx < 6 else (Color("182433e2") if z_idx < 9 else Color("301830e6"))
	for i in cant:
		var prof := float(i) / float(maxi(1, cant - 1))
		var y := lerpf(602.0, 784.0, prof)
		var es_corredor := (i * 7) % 5 == 0
		var es_mutante := z_idx >= 6 and (i * 11) % 19 == 0
		var vel := (165.0 if es_corredor else (72.0 if es_mutante else 108.0)) * (0.85 + 0.35 * prof)
		var x := 1740.0 - fposmod(float(i * 197 + (i * i) % 83) + (0.0 if reducido else t * vel), 700.0)
		if x < 1040.0:
			continue
		var dist_norm := clampf((x - 1040.0) / 680.0, 0.0, 1.0)
		var esc := lerpf(0.46, 0.70, prof) * lerpf(1.0, 0.78, dist_norm) * (1.36 if es_mutante else 1.0)
		var h := 62.0 * esc
		var w := (24.0 if es_mutante else 14.0) * esc
		var fase := 0.0 if reducido else (t * (11.0 if es_corredor else 6.8) + float(i) * 1.37)
		var bob := absf(sin(fase)) * (5.0 if es_corredor else 2.4) * esc
		var incl := (-9.0 if es_corredor else -3.5) * esc
		var col := sil_lejos.lerp(sil_cerca, prof * (1.0 - dist_norm * 0.5))
		var p := Vector2(roundf(x), roundf(y))
		var zanc := sin(fase) * (8.0 if es_corredor else 4.5) * esc
		draw_line(p + Vector2(0, -h * 0.42 - bob), p + Vector2(-zanc, 0), col, 3.0 * esc)
		draw_line(p + Vector2(0, -h * 0.42 - bob), p + Vector2(zanc, 0), col, 3.0 * esc)
		var hombro := p + Vector2(incl, -h * 0.78 - bob)
		draw_line(p + Vector2(0, -h * 0.38 - bob), hombro, col, w * 0.62)
		draw_line(hombro, hombro + Vector2(-15.0 * esc, 5.0 * esc), col, 2.5 * esc)
		var cab := hombro + Vector2(-2.0 * esc, -8.0 * esc)
		draw_circle(cab, (8.0 if es_mutante else 5.5) * esc, col)
		if es_mutante:
			draw_rect(Rect2(hombro.x + 2.0 * esc, hombro.y - 9.0 * esc, 7.0 * esc, 5.0 * esc), Color("72ff6ea0"))

func _draw() -> void:
	if _estado.is_empty(): return
	_mar_de_zombis()
	_sangre.dibujar_suelo(self, _estado.paso, _hz, _fin, reducido)
	if _muro_nodo != null and _muro_nodo.has_method("dibujar_sombras_en"):
		_muro_nodo.dibujar_sombras_en(self, 76.)
	for d in _estado.defensores:
		if d.vida > 0:
			_contraste(d.id)
			_sombra(_puesto(d.id),110.*_tam(d.id))
			if _rodilla(d.id): _sombra(_puesto(d.id)-Vector2(45,0),58.)
		elif _derribos.has(d.id) and _edad(_derribos[d.id]) < 1.6: _sombra(_puesto(d.id)-Vector2(50,0),110.)
	for z in _estado.enemigos:
		if not z.has("lider"):
			var k_s := .82 + .11 * float(z.get("tramo", 1))
			_sombra(_pie(z), (72. if Anatomia.arrastra(z.get("faltan",0)) else 52.) * k_s)
	for z in _caidas:
		var ed_c := _edad(z.paso)
		if ed_c < 3.9:
			var a_s := 1. - smoothstep(3.1, 3.9, ed_c)
			if a_s > 0.05:
				_sombra(_pie(z)+Vector2(58,0)*smoothstep(.12,.68,ed_c), 74. * a_s)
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
	# Ordenación real 2.5D por profundidad Y entre barricadas, defensores, zombis, caídos y restos.
	var orden: Array[Dictionary] = []
	for z in _caidas:
		orden.append({"y": _pie(z).y - 1.5, "tipo": "caida", "dato": z})
	for z in _estado.enemigos:
		if not z.has("lider"):
			orden.append({"y": _pie(z).y, "tipo": "zombi", "dato": z})
	for d in _estado.defensores:
		orden.append({"y": _puesto(d.id).y, "tipo": "def", "dato": d})
	if _muro_nodo != null and _muro_nodo.has_method("activo") and _muro_nodo.activo():
		var n_m: int = _estado.tramos.size() if _estado.has("tramos") else 3
		for i in n_m:
			orden.append({"y": _carril_y(i) + 2., "tipo": "muro", "dato": i})
	if not reducido:
		for r in _restos:
			var u := _edad(r.paso)
			if u >= 0. and u <= 2.4:
				orden.append({"y": r.piso + 4., "tipo": "resto", "dato": r})
	orden.sort_custom(func(a, b): return a.y < b.y)
	for item in orden:
		match item.tipo:
			"caida":
				var zc: Dictionary = item.dato
				_caminante_libre(_figuras, zc, _edad(zc.paso))
			"zombi":
				_caminante_libre(_figuras, item.dato, -1.)
			"def":
				_voluntario(item.dato)
			"muro":
				_muro_nodo.dibujar_tramo_en(_figuras, int(item.dato), 76., _sangre)
			"resto":
				_dibujar_un_resto(_figuras, item.dato)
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
	var tinte:Color=[Color("f3f5f1"),Color("f8eee4"),Color("fff2e6"),Color("edf2ee")][r.id%4]
	var color := tinte.darkened(fondo*.32+.045*(2.-float(r.tramo)))
	color = color.lerp(Color("6d5d66"),smoothstep(.45,1.5,u)*.48)
	color.a = 1.-smoothstep(1.8,2.4,u)
	Cuadros.dibujar_resto(capa,pr.pos,r.alto,r.id,r.parte,pr.rot,color)

func _infiltrados() -> void:
	pass

func _altura(z: Dictionary) -> float:
	if int(_estado.get("zona", 0)) >= 3:
		var base_m: float = 92. + (z.id % 3) * 3.
		if z.get("corredor", false): base_m *= 0.94
		elif z.get("blindado", false): base_m *= 1.10
		elif z.get("mutante", false): base_m *= 1.48
		return base_m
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
	var escala := _altura(z)/467.
	var golpe := _edad(z.get("golpe",-1000))
	var quieto: bool = not z.get("objetivo","").is_empty()
	var carga := 0.
	if quieto and muerte<0. and golpe>.5 and _fin==0.:
		carga = smoothstep(0.,1.,1.-float(z.ataque-_estado.paso)/16.)
	var impacto:Dictionary=_impactos.get(z.id,{})
	var herida := _edad(impacto.get("paso",-100))
	var fuerza:float=impacto.get("fuerza",1.)
	if reducido: fuerza*=.42
	var fondo := smoothstep(1020,1200,z.distancia) if (_estado.get("aserradero",false) and z_act < 3) else 0.
	var tinte:Color=[Color("f3f5f1"),Color("f8eee4"),Color("fff2e6"),Color("edf2ee")][z.id%4]
	var color := tinte.darkened(fondo*.32+(.045*(2.-float(z.get("tramo",1))) if z_act < 3 else 0.0))
	if herida<.145:
		var destello := 1.-smoothstep(.012,.145,herida)
		var luz:=Color(.46,.32,.26,0) if impacto.get("carabina",false) else Color(.78,.28,.16,0)
		color+=luz*minf(1.,fuerza)*destello
	color = color.lerp(Color("655861"),smoothstep(.35,1.5,muerte)*.48)
	color.a = 1.-smoothstep(3.2,4.2,muerte)
	var corredor:bool=z.get("corredor",false)
	var blindado:bool=z.get("blindado",false)
	var mutante:bool=z.get("mutante",false)
	var avance:float=(z.origen-z.distancia)*ESCALA/((274. if corredor else 78.)*maxf(0.15, escala))+z.id*.713
	var derribo_paso: int = z.get("derribo", -1)
	var derribo_edad: float = _edad(derribo_paso) if derribo_paso >= 0 else 99.
	if z_act >= 3 and (corredor or blindado or mutante):
		var danado_e: bool = float(z.get("vida", 1)) <= float(z.get("vida_max", 1)) * 0.55
		_dibujar_sprite_especial(capa, _pie(z), _altura(z), avance, quieto, golpe, carga, herida, muerte, color, corredor, mutante, danado_e)
	elif not corredor and not blindado and not mutante:
		Cuadros.dibujar_caminante(capa,_pie(z),_altura(z),z.id,avance,quieto,golpe,herida,muerte,fuerza,color,reducido,z.get("faltan",0),z.get("heridas",0),derribo_edad,bool(z.get("carabina_mortal",false)))
	else:
		_cuerpo.colocar(capa,_pie(z),escala,color)
		_cuerpo.p.caminante(_estado.paso/60.+z.id*2.7+_fin,z.id,avance,quieto,golpe,carga,herida,muerte,corredor,fuerza)
		_cuerpo.zombie(corredor)
		if blindado:
			_cuerpo.coraza()
	# Llamas pixel art de Napalm / Quemadura (vfx_combate.png 4f) sobre enemigos ardiendo
	if muerte < 0. and int(z.get("fuego_pasos", 0)) > 0:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var pz := _pie(z)
		var alt := _altura(z) * (0.35 if Anatomia.arrastra(z.get("faltan", 0)) else 0.72)
		var t_fl := float(_estado.paso) / 60.0 + float(z.id) * 0.19
		VfxCombate.llama_napalm(capa, pz + Vector2(0.0, -alt * 0.22), t_fl, 42.0 if z_act >= 3 else 54.0)
	if blindado and muerte < 0. and z_act < 3:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var esc_pos := _pie(z) + Vector2(-8., -_altura(z) - 22.)
		var sh := PackedVector2Array([esc_pos + Vector2(-9, -7), esc_pos + Vector2(9, -7), esc_pos + Vector2(9, 2), esc_pos + Vector2(0, 10), esc_pos + Vector2(-9, 2)])
		capa.draw_colored_polygon(sh, Color("20364a"))
		capa.draw_polyline(sh + PackedVector2Array([sh[0]]), Color("88d2ff"), 2.5)
	if muerte < 0. and int(z.get("marca_hasta", -1)) >= int(_estado.paso):
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var mp := _pie(z) + Vector2(0., -_altura(z) * 0.72)
		capa.draw_arc(mp, 16. if z_act >= 3 else 20., 0., TAU, 16, Color("ffe266d8"), 2.5)
	if muerte < 0. and int(z.get("freno_hasta", -1)) >= int(_estado.paso):
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		var fp := _pie(z) + Vector2(0., -4.)
		capa.draw_arc(fp, 18. if z_act >= 3 else 24., 0., TAU, 16, Color("72dcffc0"), 2.5)
	if corredor and muerte<0.:
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)
		if not quieto and not reducido:
			var pc := _pie(z)
			for st in 3:
				var sy := pc.y - (18.0 if z_act >= 3 else 34.0) - float(st) * (16.0 if z_act >= 3 else 28.0)
				capa.draw_line(Vector2(pc.x + 16.0, sy), Vector2(pc.x + 48.0 + float(st) * 8.0, sy), Color("ffaa5566"), 2.0)
		if z_act < 3:
			var encima:=_pie(z)+Vector2(-44 if not quieto else -18,-_altura(z)-14)
			for j in 2:
				var centro:=encima+Vector2(14*j,0)
				var marca:=PackedVector2Array([centro+Vector2(7,-8),centro+Vector2(0,0),centro+Vector2(7,8)])
				capa.draw_polyline(marca,Color("351619"),9.)
				capa.draw_polyline(marca,Color("ff9042"),4.5)

func _indice_clase(d: Dictionary) -> int:
	if d.has("clase"):
		var idx := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"].find(str(d.clase))
		if idx >= 0: return idx
	return 1 if d.get("exploradora", false) else 0

func _puesto(id: int) -> Vector2:
	var d: Dictionary = _estado.defensores[id - 1]
	var cl := _indice_clase(d)
	var z_act: int = int(_estado.get("zona", 0))
	if z_act >= 3:
		# Formación horizontal real distribuida en los 2, 3 o 4 carriles (como Río Claro)
		var n_car := 2 if z_act < 6 else (3 if z_act < 9 else 4)
		if n_car == 2:
			match cl:
				1: return Vector2(142, 662)
				3: return Vector2(320, 662)
				4: return Vector2(232, 662)
				2: return Vector2(160, 752)
				5: return Vector2(248, 752)
				_:
					var pv2 := 0
					for i in (id - 1):
						if _indice_clase(_estado.defensores[i]) == 0: pv2 += 1
					return Vector2(332, 752) if pv2 == 0 else Vector2(142, 752)
		elif n_car == 3:
			match cl:
				4: return Vector2(138, 634)
				3: return Vector2(320, 634)
				1: return Vector2(154, 712)
				5: return Vector2(142, 790)
				2: return Vector2(322, 790)
				_:
					var pv3 := 0
					for i in (id - 1):
						if _indice_clase(_estado.defensores[i]) == 0: pv3 += 1
					return Vector2(330, 712) if pv3 == 0 else Vector2(238, 712)
		else:
			match cl:
				4: return Vector2(150, 608)
				1: return Vector2(162, 668)
				3: return Vector2(322, 668)
				5: return Vector2(150, 788)
				2: return Vector2(322, 788)
				_:
					var pv4 := 0
					for i in (id - 1):
						if _indice_clase(_estado.defensores[i]) == 0: pv4 += 1
					return Vector2(330, 728) if pv4 == 0 else Vector2(174, 728)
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
	var k_mult := 0.56 if int(_estado.get("zona", 0)) >= 3 else 1.0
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
		var x_comb: float = BOCA.x + float(b.distancia) * ESCALA
		var x_j: float = lerpf(2020., x_comb, smoothstep(0., 1., salto)) if _estado.get("zona", 0) == 0 else x_comb
		return Vector2(x_j, 462.-508.*salto*(1.-salto))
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
	var cl_id: String = str(["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"][clampi(cl, 0, 5)])
	if not DefEvo.soporta_clase(cl_id):
		return {"usar": false, "clase_id": cl_id, "evo": "base", "comps": [], "altura": 228.0 * _tam(id), "def_extra": false}
	var eq_map: Dictionary = _estado.get("equipo_visual", {})
	var eq_v: Dictionary = eq_map.get(cl_id, {})
	var tal_vol: Array = _estado.get("talentos", []) if cl == 0 else []
	var tal_cl: Array = _estado.get("talentos_clases", {}).get(cl_id, []) if cl > 0 else []
	var evo := DefEvo.resolver_etapa(cl_id, eq_v, tal_vol, tal_cl)
	var comps := DefEvo.complementos_activos(cl_id, eq_v, tal_vol, tal_cl)
	var def_flag := bool(eq_v.get("definitivo", false)) or (cl == 0 and "centinela" in tal_vol) or (cl == 1 and "exp_evo" in tal_cl) or (cl == 2 and "caz_evo" in tal_cl) or (cl == 3 and "sol_evo" in tal_cl) or (cl == 4 and "fra_evo" in tal_cl) or (cl == 5 and "com_evo" in tal_cl)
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
	return {"usar": usar, "clase_id": cl_id, "evo": evo, "comps": comps, "altura": altura, "def_extra": def_extra, "vehiculo": vehiculo}

func _preparar_arma(d: Dictionary) -> void:
	var id: int = d.id
	var tiro: Dictionary = _tiros.get(id,{})
	var edad := _edad(tiro.get("paso",-100))
	var muerte := _edad(_derribos[id]) if _derribos.has(id) else -1.
	var clase := _indice_clase(d)
	var rifle: bool = clase == 0 and _estado.mejorada and (edad>.12 or tiro.get("carabina",true))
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
	var clase_pose := clase if clase <= 2 else 0
	if cerca!=INF and muerte<0.:
		# La línea de mira parte del arma en reposo. El retroceso no corrige su propio ángulo.
		_cuerpo.p.soldado(t,0.,herida,-1.,rifle,false,angulo,clase_pose,piezas,tiempo_carga,desde)
		_apoyar(id)
		var salida:Vector2=_cuerpo.base*_cuerpo.p.muzzle
		angulo=clampf((blanco-salida).angle(),-.44,.44)
	if _protegido(id): angulo=minf(angulo,.11)
	_cuerpo.p.soldado(t,edad,herida,muerte,rifle,recarga,angulo,clase_pose,piezas,tiempo_carga,desde)
	_apoyar(id)
	var accion:=Vector2.ZERO
	if not reducido and cerca==INF and muerte<0. and edad>.8 and herida>.6 and _estado.estado!="derrota":
		accion=Identidad.gesto(_estado.paso,id)
	_gesto(id,accion)
	var vis := _visual_defensor(d)
	var usar_evo: bool = bool(vis.usar)
	var usar_cuadros := (not usar_evo) and muerte < 0. and clase <= 2
	var boca_real: Vector2 = _cuerpo.base * _cuerpo.p.muzzle
	var rayo_real: Vector2 = _cuerpo.p.barrel
	var vaina_real: Vector2 = _cuerpo.base * _cuerpo.p.shell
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
	_armas[id]={"accion":accion,"cierre":_cuerpo.p.cierre if not rifle else 0.,"boca":boca_real,"rayo":rayo_real,"tiempo":t,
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
		if not reducido and edad<=.94: _vainas.append(tiro)

func _voluntario(d: Dictionary) -> void:
	var id: int = d.id
	var a: Dictionary = _armas[id]
	if d.vida <= 0 and (a.muerte<0. or a.muerte>1.6): return
	var color := Color.WHITE if id == 1 else Color(.93,.97,1.07)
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
			var tramo:Dictionary=_trayectos.get(bala.id,{})
			var origen:Vector2=tramo.get("punto",_armas[bala.tirador].boca if _armas.has(bala.tirador) else BOCA)
			var inicio:float=tramo.get("distancia",bala.origen)
			var objetivo := Vector2(BOCA.x+bala.alcance*ESCALA,509.+bala.tramo*24.)
			var cerca := INF
			for z in _estado.enemigos:
				if bala.has("objetivo") and z.id!=bala.objetivo: continue
				if z.id in bala.tocados or z.distancia < bala.distancia or z.distancia>=cerca: continue
				cerca = z.distancia
				objetivo = _blanco(z)
			if bala.get("granada", false):
				var meta_g: float = maxf(inicio + 1., float(bala.get("meta_dist", bala.alcance)))
				var u_g := clampf((float(bala.distancia) - inicio) / maxf(1., meta_g - inicio), 0., 1.)
				var destino_g := Vector2(BOCA.x + meta_g * ESCALA, CARRIL_Y[clampi(int(bala.tramo), 0, 2)] - 34.)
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
		Fuego.estela($Panel,cola,punta,tono_bala)
	for ex in _explosiones:
		var u_ex := clampf(_edad(ex.paso) / 0.56, 0., 1.)
		VfxCombate.explosion($Panel, ex.centro, u_ex, 196.0)
	for id in _tiros:
		if _armas.has(id) and _armas[id].tiro < .1:
			Fuego.boca($Panel, _armas[id], _tiros[id].id, reducido)
			if not reducido:
				VfxCombate.fogonazo($Panel, _armas[id].boca, int(_armas[id].clase), 44.0)
	if not reducido:
		for v in _vainas: Fuego.residuos($Panel,v,_edad(v.paso))
	for e in _chispas: Fuego.impacto($Panel,e,_edad(e.paso),reducido)
	for e in _caidas: _polvo(_pie(e)+Vector2(66,0),_edad(e.paso)-.54)
	for id in _derribos:
		if id <= _estado.defensores.size(): _polvo(_puesto(id)-Vector2(49,0),_edad(_derribos[id])-.78)
	if not panel_ensayo:
		var rojo := 1.-smoothstep(0.,.36,_edad(maxi(_heridas.get(1,-100),_heridas.get(2,-100))))
		if rojo > 0. and not reducido: $Panel.draw_rect(Rect2(-200,-120,2300,1060),Color(.9,.06,.02,.15*rojo))
		var horda_densa: bool = int(_estado.get("zona", 0)) >= 3 and _estado.enemigos.size() > 6
		for z in _estado.enemigos:
			if z.has("lider") or z.vida <= 0: continue
			if not _impactos.has(z.id) and z.objetivo.is_empty(): continue
			# En hordas masivas (zonas 4-12 con >6 enemigos), ocultar barras redundantes de caminantes/corredores
			# para evitar el apilamiento rojo sobre la barricada; mostrar solo Blindados y Mutantes dañados.
			var es_mut: bool = z.get("mutante", false)
			var es_bli: bool = z.get("blindado", false)
			if horda_densa and not es_mut and not es_bli:
				continue
			var arr:bool=Anatomia.arrastra(z.get("faltan",0))
			var ancho_b := 62. if es_mut else (48. if es_bli else (44. if arr else 52.))
			var off_y := (_altura(z) * .38 + 16.) if arr else _altura(z) + (18. if horda_densa else (58. if z.get("corredor",false) else 36.))
			var pos := _pie(z) - Vector2(ancho_b * .5 + (14. if arr else 0.), off_y)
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

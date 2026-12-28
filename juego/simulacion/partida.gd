extends RefCounted
## Un paso de campaña dura 1/60 s. Todas las magnitudes de juego son enteras.
## El origen es la boca del arma. Sin muro se conserva la referencia del ensayo A02.
const HZ := 60
const Duelo := preload("res://simulacion/duelo.gd")
var _duelo: Duelo
var _parte := {}
var _descanso := false
var _faltaron := 0
var tranquilo := false
const RETRASO_PUESTO := 132
const PREPARACION := "preparacion"
const MARCHA := "en_curso"
const VICTORIA := "despejado"
const DERROTA := "derrota"

var _datos: Dictionary
var _azar := RandomNumberGenerator.new()
var _paso := 0
var _saldo: int
var _centesimas_moneda := 0
var _capital_aplicado := false
var _puntos_iniciales := 0
var _resistencia_inicial := 0
var _defensores: Array[Dictionary] = []
var _mejorada := false
var _compras: Array = []
const Talentos := preload("res://datos/voluntario.gd")
const HabClases := preload("res://datos/habilidades_clases.gd")
var veterania := 0
var _talentos: Array = []
var _talentos_clases := {}
var _aprendidas_en_pausa: Array[String] = []
var _expedicion := false
var _reparaciones := 0

const Base := preload("res://datos/base.gd")
var base := []
var obras := []
var anterior := false
const Despliegue := preload("res://simulacion/despliegue.gd")
var despliegue := Despliegue.new()

const Region := preload("res://datos/region.gd")
const Anatomia := preload("res://simulacion/anatomia.gd")
const EqD02 := preload("res://datos/equipo.gd")
const ArmaD02 := preload("res://simulacion/armamento.gd")
const MaestriaD03 := preload("res://simulacion/maestria.gd")
const DescD04 := preload("res://simulacion/descubrimiento.gd")
const AutoD04 := preload("res://simulacion/automatizacion.gd")
const MandoD06 := preload("res://datos/mando.gd")
const ConstCamp := preload("res://datos/constelacion_campamento.gd")
const MejCamp := preload("res://datos/mejoras_campamento.gd")
const Mundo := preload("res://datos/campana_mundial.gd")
const Perimetro := preload("res://simulacion/perimetro.gd")
var _perimetro: Perimetro
var progreso:=preload("res://simulacion/progreso.gd").new()
var armamento := ArmaD02.new()
var maestria := MaestriaD03.new()
var descubrimiento := DescD04.new()
var automatizacion := AutoD04.new()
var constelacion := ConstCamp.new()
var campamento := MejCamp.new()
var mundo := Mundo.new()
var campana_extendida := false
var _evento_tipo := ""          # "", "avalancha", "estampida", "muro_carne"
var _evento_fin := -1
var _evento_dur := 0
var _evento_proximo := 180
var _evento_idx := 0
var _furia_hasta := -1
var _ultimo_aliento_usado := false
var _ejercito_activo := false
var era_ensayo := -1
var modo_ensayo := ""          # "", "solo", "asedio6", "libre"
var espec_ensayo := ""         # "", "rafaga", "perforante", "napalm"
var clase_ensayo := "voluntario"
var prueba_libre := false
var zona := 0
var previas := []
var record_inicial := 0
var veterania_inicial := 0
var _experiencia := 0

func registro() -> Dictionary:
	return {"paso":_paso,"compras":compras(),"obras":obras.duplicate(),
		"alistamiento":despliegue.acciones.duplicate(),"descanso":_descanso}

func _exploradora() -> void:
	_incorporar()
	var d:Dictionary=_defensores.back()
	d.exploradora=true
	d.vida = _vida_maxima_defensor(d)
	d.arma=Region.E.RIFLE
	d.prioridad=true
	_anotar("recluta",d.id,0)

func voluntarios() -> int:
	var n := 0
	for d in _defensores:
		if str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario")) == "voluntario":
			n += 1
	return n

func _configurar_tramos_zona(z_idx: int) -> void:
	if not _datos.has("muro"):
		return
	var carriles := Region.carriles(z_idx)
	var frentes: Array = [310, 290, 270]
	match carriles:
		2: frentes = [315, 295, 275, 255]
		3: frentes = [325, 310, 295, 280, 265, 250]
		4: frentes = [330, 318, 306, 294, 282, 270, 258, 246]
	if z_idx >= 3:
		_datos.muro.frente = frentes
		_tramos.clear()
		for _i in frentes.size():
			_tramos.append(_datos.muro.resistencia)
	else:
		_tramos.fill(_datos.muro.resistencia)

func siguiente() -> bool:
	var tope_zona := 11 if campana_extendida else 2
	if not _expedicion or not _descanso or zona >= tope_zona or not _parte.get("sellado",false): return false
	previas.append(registro())
	veterania+=_parte.premio
	zona+=1
	_datos.ola=Region.oleada(zona)
	_perimetro = Perimetro.new(_azar.seed) if zona == 11 else null
	_datos.lider=Region.lider_de_zona(zona)
	_proxima_entrada=1
	_experiencia+=_dano_util
	_paso=0
	_dano_util=0
	_reparaciones=0
	_ultimo_golpe=-1
	_evento_tipo = ""
	_evento_fin = -1
	_evento_dur = 0
	_evento_proximo = 180
	_evento_idx = 0
	_furia_hasta = -1
	_ultimo_aliento_usado = false
	_bajas=0
	_salidos=0
	_disparos=0
	_duelo=null
	_parte={}
	_descanso=false
	_estado=MARCHA
	# Los puestos vacíos vuelven a estar disponibles. Los caídos no se trasladan.
	var vivos:=0
	var clases_vivas: Array[String] = []
	for d in _defensores:
		if d.vida>0:
			var cl: String = str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario"))
			if cl == "voluntario": vivos += 1
			elif campana_extendida: clases_vivas.append(cl)
	for lista in [_defensores,_detalle,_compras,_enemigos,_balas,_eventos,despliegue.acciones]: lista.clear()
	_ejemplo={}
	_heridos={}
	_configurar_tramos_zona(zona)
	for i in vivos:
		_incorporar()
		_defensores[i].siguiente=1+i*floori(float((_datos.mejora if _mejorada else _datos.arma).intervalo)/2.)
	if not despliegue.reserva.is_empty() and "exploradora" not in clases_vivas: _exploradora()
	for cl_v in clases_vivas:
		_incorporar_clase_campana(cl_v)
	if campana_extendida:
		aplicar_bonos_inicio_ronda()
	return true

func visitar() -> int:
	# C01 solo permitía descubrir tras vencer. En la campaña extendida el
	# componente de una derrota también permite descubrir la Exploradora.
	var record := record_inicial if campana_extendida else maxi(record_inicial, int(despliegue.inicial > 0))
	return maxi(record, zona + int(_parte.get("sellado", false)))

func recoger() -> bool:
	if not _expedicion or visitar()<2 or not terminada() or progreso.taller or progreso.recogido: return false
	progreso.recogido=true
	return true

func recuperable() -> bool:
	return _expedicion and progreso.elegible(zona,_paso) and not _duelo and en_marcha()

func oportunidad() -> int:
	# La velocidad solo cambia la presentación. Las decisiones siguen siendo manuales.
	var refuerzo:bool=voluntarios()<2 and _saldo>=_datos.aliado.refuerzo
	var rifle:=zona>0 and despliegue.hito==Despliegue.Hito.EXPLORADORA and despliegue.reserva.is_empty() and _saldo>=Despliegue.COSTE
	return _nivel()*4+int(refuerzo)+2*int(rifle)+32*_tramos.count(0)

func _nivel() -> int:
	var n:=0
	while n<Talentos.METAS.size() and _experiencia+_dano_util>=progreso.umbral(Talentos.METAS[n]): n+=1
	return n

func _campana() -> Dictionary:
	var c:=despliegue.estado()
	var antes:=maxi(record_inicial,zona)
	var liberadas:=maxi(antes,zona+int(_parte.get("sellado",false)))
	if campana_extendida or zona or record_inicial>1:
		c.primera=liberadas>antes
		c.componentes=liberadas
		c.meritos=liberadas*Despliegue.MERITOS
		c.liberadas=liberadas
	var fin:=progreso.siguiente(_parte)
	if fin.derrotas:
		c.componentes+=fin.componentes
		c.meritos+=3*fin.derrotas
		c.derrotas=fin.derrotas
		c.bonos=fin.componentes
		c.meta=[fin.zona,fin.paso]
	# El primer componente puede proceder de la derrota o de la liberación.
	if (campana_extendida or zona or record_inicial>1) and c.descubierta:
		c.componentes=maxi(0, c.componentes-1)
	if progreso.recogido or progreso.taller: c.taller=true
	if progreso.taller: c.descuento=true
	return c

func alistar(id: String) -> bool:
	var tope_a := 11 if campana_extendida else 2
	if not _expedicion or zona>=tope_a or not _descanso or not _parte.get("sellado",false): return false
	var precio := despliegue.precio(id)
	if precio<0 or _saldo<precio: return false
	_saldo-=precio
	despliegue.confirmar(id)
	return true

func cancelar_alistamiento() -> void:
	if despliegue.acciones.is_empty(): return
	if despliegue.acciones.back()=="exploradora": _saldo+=Despliegue.COSTE
	despliegue.deshacer()

func preparar_veterania(nivel: int, edificios := [], legado := false) -> void:
	if not _expedicion or not preparando(): return
	veterania = nivel
	veterania_inicial = nivel
	anterior = legado
	base = edificios.duplicate()
	obras = base.duplicate()
	if anterior: _datos.aliado.vida += nivel
	if "estacas" in base:
		_datos.muro.resistencia += 3
		_tramos.fill(_datos.muro.resistencia)
	if "botiquin" in base: _datos.aliado.vida += 3
	if "enfermeria" in base: _datos.aliado.vida += 5
	if "almacen" in base: _saldo += 5

func construir(id: String) -> bool:
	if not _expedicion or _parte.is_empty() or not Base.disponible(id,obras): return false
	if Base.saldo(veterania+_parte.premio,obras)<Base.NODOS[id][3]: return false
	obras.append(id)
	return true

func _gastados_clases() -> int:
	var total := 0
	for cl in _talentos_clases:
		var nodos: Array = _talentos_clases[cl]
		total += nodos.size() - int(HabClases.ARBOLES[cl].nodos.back().id in nodos)
	return total

func _puntos() -> int:
	var puntos := 1 if "academia" in base or (anterior and veterania_inicial>=3) else 0
	puntos += _puntos_iniciales
	puntos += _nivel()*Talentos.POR_NIVEL
	if campana_extendida:
		puntos += zona * HabClases.PUNTOS_POR_ZONA
	return puntos-Talentos.gastados(_talentos)-_gastados_clases()

func aprender_habilidad_clase(clase: String, id: String) -> bool:
	if not _expedicion or not en_marcha() or not HabClases.ARBOLES.has(clase):
		return false
	if not descubrimiento.es_conocida(clase):
		return false
	var lista: Array = _talentos_clases.get(clase, [])
	if id == "devolver":
		if _aprendidas_en_pausa.is_empty() or _aprendidas_en_pausa.back() != clase or lista.is_empty():
			return false
		_aprendidas_en_pausa.pop_back()
		var deshecho := HabClases.ficha_nodo(clase, lista.pop_back())
		_aplicar_resistencia_clase(clase, deshecho.efecto, -1)
		if lista.is_empty():
			_talentos_clases.erase(clase)
		return true
	if not HabClases.disponible(clase, id, lista):
		return false
	var nodo := HabClases.ficha_nodo(clase, id)
	var coste: int = int(nodo.get("coste", 1))
	if coste > 0 and _puntos() < coste:
		return false
	lista.append(id)
	_talentos_clases[clase] = lista
	_aprendidas_en_pausa.append(clase)
	_aplicar_resistencia_clase(clase, nodo.efecto, 1)
	return true

func _aplicar_resistencia_clase(clase: String, ef: Dictionary, signo: int) -> void:
	var pv_extra := signo * int(ef.get("vida", 0))
	if pv_extra != 0:
		for d in _defensores:
			if int(d.vida) > 0 and str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario")) == clase:
				d.vida = int(d.vida) + pv_extra
	var muro_extra := signo * int(ef.get("muro_pv", 0))
	if muro_extra != 0 and not _tramos.is_empty():
		_datos.muro.resistencia = int(_datos.muro.resistencia) + muro_extra
		for i in _tramos.size():
			if _tramos[i] > 0:
				_tramos[i] += muro_extra

func _aprender(id: String) -> bool:
	if not Talentos.disponible(id,_talentos) or (id!="centinela" and _puntos()<=0): return false
	_talentos.append(id)
	_aplicar(id,1)
	return true

# Solo se puede devolver el último nodo antes de reanudar la simulación.
func _reversible() -> bool:
	return en_marcha() and not _compras.is_empty() and _compras.back()[0]==_paso and not _talentos.is_empty() and _compras.back()[1]==_talentos.back()

func devolver() -> bool:
	if not _reversible(): return false
	_compras.pop_back()
	_aplicar(_talentos.pop_back(),-1)
	return true

func _aplicar(id: String, signo: int) -> void:
	if id=="centinela" or id in Talentos.MAESTRIAS: return
	if id=="fusil":
		_mejorada = signo>0 or "arma1" in armamento.compradas("voluntario")
		if _mejorada: _anotar("mejora",1,0)
		return
	var bonos: Array = Talentos.EFECTOS[id].map(func(v): return v*signo)
	_aplicar_bonos_arma(bonos)
	_datos.aliado.vida += bonos[3]
	for d in _defensores:
		if d.vida>0 and not d.has("exploradora"): d.vida += bonos[3]
	_datos.muro.resistencia += bonos[4]
	for i in _tramos.size():
		if _tramos[i]>0: _tramos[i]+=bonos[4]

func _aplicar_bonos_arma(bonos: Array) -> void:
	for arma in [_datos.arma,_datos.mejora]:
		arma.dano += bonos[0]
		arma.intervalo -= bonos[1]
		if bonos[2]:
			arma.perforacion = arma.get("perforacion",0)+bonos[2]
			# La pistola sin mejoras no tiene este campo en el estado original.
			if arma.perforacion==0: arma.erase("perforacion")

func _condiciones_reparacion() -> Dictionary:
	var est_b := constelacion.bonos() if (_expedicion and constelacion.encendidas.size() > 1) else {}
	var cmp_b := campamento.bonos() if (_expedicion and (not campamento.obras.is_empty() or not campamento.doctrina_activa.is_empty())) else {}
	var max_usos := 3 + int(est_b.get("reparar_usos", 0)) + int(cmp_b.get("reparar_usos", 0))
	var coste_r := maxi(1, Talentos.REPARACION - int(est_b.get("reparar_desc", 0)) - int(cmp_b.get("reparar_desc", 0)))
	var cura := (12 if "taller" in base else 8) + int(est_b.get("reparar_extra", 0)) + int(cmp_b.get("reparar_extra", 0))
	return {"coste_reparacion": coste_r, "limite_reparaciones": max_usos,
		"cura_reparacion": cura, "cura_al_reparar": int(est_b.get("cura_al_reparar", 0))}

func _reparar() -> bool:
	var condiciones := _condiciones_reparacion()
	if _reparaciones >= condiciones.limite_reparaciones or _saldo < condiciones.coste_reparacion: return false
	if not _tramos.any(func(pv): return pv>0 and pv<_datos.muro.resistencia): return false
	_saldo -= int(condiciones.coste_reparacion)
	_reparaciones += 1
	var cura := int(condiciones.cura_reparacion)
	for i in _tramos.size():
		if _tramos[i]>0: _tramos[i] = mini(_datos.muro.resistencia,_tramos[i]+cura)
	var cura_def: int = int(condiciones.cura_al_reparar)
	if cura_def > 0:
		for d in _defensores:
			if int(d.vida) > 0:
				d.vida = mini(_vida_maxima_defensor(d), int(d.vida) + cura_def)
	return true

var _dano_util := 0
# Contadores por puesto y objetivo. Se reconstruyen con la ronda al cargar B03.
var _detalle: Array = []
var _heridos := {}
var _ejemplo := {}

func ejemplo_compartido() -> Dictionary:
	return _ejemplo.duplicate()

func _registrar_caminante(id: int, tirador: int, dano: int, eliminado: bool) -> void:
	# Se conserva un solo ejemplo real, independiente del cálculo de daño y de la partida guardada.
	if not _heridos.has(id): _heridos[id] = {}
	var reparto: Dictionary = _heridos[id]
	reparto[tirador] = reparto.get(tirador,0) + dano
	if not eliminado: return
	if reparto.size() == 2 and reparto.has(1) and reparto.has(2):
		_ejemplo = {"primero":reparto[1], "segundo":reparto[2], "remate":tirador}
	_heridos.erase(id)
var _vida: int:
	get:
		var total := 0
		for d in _defensores: total += d.vida
		return total
var _tramos: Array[int] = []
var _ultimo_golpe := -1
var _bajas := 0
var _salidos := 0
var _fase := 0
var _proxima_entrada: int
var _disparos := 0
var _estado := MARCHA
var _enemigos: Array[Dictionary] = []
var _balas: Array[Dictionary] = []
var _eventos: Array[Dictionary] = []

func _init(config: Dictionary, semilla: int) -> void:
	_datos = config.duplicate(true)
	_expedicion = config.get("id","")=="expedicion_pinar"
	_azar.seed = semilla
	_saldo = _datos.ola.saldo
	_proxima_entrada = _datos.ola.primer_paso
	if _datos.has("muro"):
		_resistencia_inicial = int(_datos.muro.resistencia)
		for i in _datos.muro.frente.size():
			_tramos.append(_datos.muro.resistencia)
	if _datos.ola.get("reclutar", false):
		_estado = PREPARACION
	else:
		_incorporar()

func estadisticas() -> Array:
	return _detalle.duplicate(true)

func _vida_maxima_defensor(d: Dictionary) -> int:
	var vida := int(_datos.aliado.vida)
	if not _expedicion:
		return vida
	var clase := str(d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario"))
	if clase == "exploradora":
		vida = 24
	elif clase != "voluntario":
		vida = 28 + EqD02.CLASES.find(clase) * 6
	var extra := int(armamento.perfil_disparo(clase).pv_extra)
	if clase in _talentos_clases:
		extra += int(HabClases.bonos_clase(clase, _talentos_clases[clase]).vida)
	if campana_extendida:
		var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1)
		var porcentaje := int(bonos.pv_pct) + int(constelacion.bonos().vida_pct)
		porcentaje += int(campamento.bonos().vida_pct) + int(mundo.bonos_pasivas().vida_pct)
		vida = roundi(vida * (100.0 + porcentaje) / 100.0) + int(bonos.pv_fijo)
	return vida + extra

func _incorporar() -> void:
	var fila := {"disparos":0, "impactos":0, "dano":0, "bajas":0}
	_detalle.append({"horda":fila, "lider":fila.duplicate()})
	_defensores.append({"id": _defensores.size()+1, "vida": _datos.aliado.vida,
		"siguiente": _paso+1, "disparos": 0, "dano": 0})
	_defensores.back().vida = _vida_maxima_defensor(_defensores.back())

func invertir(opcion: String) -> bool:
	if not en_marcha() or _vida <= 0 or not _datos.has("mejora"): return false
	match opcion:
		"carabina":
			if _expedicion: return false
			if _mejorada or _saldo < _datos.mejora.coste: return false
			_saldo -= _datos.mejora.coste
			_mejorada = true
			_anotar("mejora", 1, 0)
		"exploradora":
			if not zona or despliegue.precio(opcion)<0 or _saldo<Despliegue.COSTE: return false
			_saldo-=Despliegue.COSTE
			despliegue.confirmar(opcion)
			despliegue.acciones.pop_back() # Ya se registra en compras con su paso exacto.
			_exploradora()
		"refuerzo":
			if voluntarios() >= 2 or _saldo < _datos.aliado.refuerzo: return false
			_saldo -= _datos.aliado.refuerzo
			_incorporar()
			_anotar("recluta", _defensores.size(), 0)
		"reparar":
			if not _expedicion or not _reparar(): return false
		_:
			if not _expedicion or not _aprender(opcion): return false
	_compras.append([_paso, opcion])
	return true

func compras() -> Array:
	return _compras.duplicate(true)

func reclutar() -> bool:
	# La contratación inicial y la compra del refuerzo son acciones independientes.
	if campana_extendida and preparando() and not _capital_aplicado:
		aplicar_bonos_inicio_ronda()
	if _estado != PREPARACION or _saldo < _datos.aliado.coste:
		return false
	_saldo -= _datos.aliado.coste
	_incorporar()
	_estado = MARCHA
	_anotar("recluta", 1, 0)
	if campana_extendida and "radio_bastion" in mundo.pasivas_recogidas:
		_incorporar()
	return true

func paso_actual() -> int:
	return _paso

func preparando() -> bool:
	return _estado == PREPARACION

func en_marcha() -> bool:
	return _estado == MARCHA

func terminada() -> bool:
	return _estado == VICTORIA or _estado == DERROTA

func _anotar(tipo: String, id: int, distancia: int) -> void:
	_eventos.append({"paso": _paso, "tipo": tipo, "id": id, "distancia": distancia})

func _proximo_evento() -> String:
	var ciclo := ["avalancha", "estampida"] if zona < 6 else ["muro_carne", "estampida", "avalancha"]
	return ciclo[_evento_idx % ciclo.size()]

func _actualizar_evento_oleada() -> void:
	if zona < 3 or _duelo != null or not en_marcha():
		return
	if not _evento_tipo.is_empty() and _paso >= _evento_fin:
		_evento_tipo = ""
		_evento_dur = 0
		_evento_proximo = _paso + 780 # 13 s de respiro entre eventos especiales
	if _evento_tipo.is_empty() and _paso >= _evento_proximo:
		var ev := _proximo_evento()
		_evento_idx += 1
		_evento_tipo = ev
		_evento_dur = 660 if ev == "avalancha" else (540 if ev == "estampida" else 720) # 11s / 9s / 12s
		_evento_fin = _paso + _evento_dur

func _info_evento_oleada() -> Dictionary:
	if zona < 3 or _duelo != null or not en_marcha() or _salidos >= _datos.ola.cantidad:
		return {}
	if _evento_tipo.is_empty():
		var espera := _evento_proximo - _paso
		if espera > 0 and espera <= 180 and _proximo_evento() == "estampida":
			return {"tipo": "estampida", "titulo": "ESTAMPIDA EN %d" % ceili(espera / 60.0),
				"sub": "Revisa la barricada con B", "restante": espera, "duracion": 180}
		return {}
	var rest := maxi(0, _evento_fin - _paso)
	match _evento_tipo:
		"avalancha":
			return {"tipo": "avalancha", "titulo": "AVALANCHA", "sub": "Oleada masiva", "restante": rest, "duracion": _evento_dur}
		"estampida":
			return {"tipo": "estampida", "titulo": "ESTAMPIDA", "sub": "Corredores al frente", "restante": rest, "duracion": _evento_dur}
		"muro_carne":
			return {"tipo": "muro_carne", "titulo": "MURO DE CARNE", "sub": "Mutantes en primera línea", "restante": rest, "duracion": _evento_dur}
	return {}

func _entrada() -> void:
	if _expedicion and not modo_ensayo.is_empty():
		_entrada_ensayo()
		return
	var ola: Dictionary = _datos.ola
	if zona >= 3:
		_actualizar_evento_oleada()
	if _perimetro != null:
		var embestida := not _evento_tipo.is_empty() and _paso < _evento_fin - _evento_dur + 60
		var antes := _perimetro.bajas
		_salidos = _perimetro.avanzar(_paso, _salidos, ola.cantidad, _tramos, embestida)
		_bajas += _perimetro.bajas - antes
		if _perimetro.portal.is_empty(): return
	elif _salidos >= ola.cantidad or _paso < _proxima_entrada:
		return
	if zona >= 3:
		# Alternar picos de cantidad, velocidad o resistencia. Entre eventos
		# el jugador puede reparar los tramos antes de que llegue el siguiente.
		var rafaga := int(ola.rafaga)
		var intervalo := int(ola.intervalo)
		var edad_evento := _paso - (_evento_fin - _evento_dur)
		if not _evento_tipo.is_empty() and edad_evento < 60:
			# Un segundo de embestida. La estampida corre más y la avalancha dobla las filas.
			intervalo = 3
			if _evento_tipo == "avalancha" or (_evento_tipo == "estampida" and zona < 9):
				rafaga *= 2
		var tope_vivos := (56 if zona < 6 else (84 if zona < 9 else 120)) + (24 if _evento_tipo == "avalancha" else 0)
		if _perimetro != null:
			rafaga = mini(rafaga, _perimetro.portal.size())
		if _enemigos.size() >= tope_vivos:
			_proxima_entrada = _paso + 5
			return
		_proxima_entrada = _paso + intervalo
		var escala_hp := 1.0 + float(zona - 2) * 0.52
		for r_i in rafaga:
			if (_perimetro == null and _salidos >= ola.cantidad) or _enemigos.size() >= tope_vivos:
				break
			var lugar_m: int = ola.distancia + _azar.randi_range(-int(ola.variacion), int(ola.variacion)) + r_i * 20
			var id := _salidos + 1
			var pv := Perimetro.PV
			if _perimetro != null:
				var ficha := _perimetro.portal[0]
				_perimetro.portal.remove_at(0)
				id = ficha >> 3
				pv = (ficha & 7) + 1
			else:
				_salidos = id
			var carriles: int = ola.carriles
			var tr_m: int = (id & 7) if _perimetro != null else ((id - 1) % carriles) * 2 + ((id - 1) / carriles) % 2
			var tipo_z := Region.tipo_enemigo(ola, id)
			var columna := (r_i + floori(float(id - 1) / rafaga)) % rafaga
			if _perimetro != null: columna = (id >> 8) % carriles
			if _evento_tipo == "estampida" and columna != 0:
				tipo_z = "corredor"
			elif _evento_tipo == "muro_carne":
				tipo_z = "mutante" if columna == 0 else ("blindado" if columna == 1 else "caminante")
			var vida_z := int(round((14.0 + float(zona) * 3.5) * escala_hp))
			var ficha_z := {"vida": vida_z, "avance": 4 + int(zona >= 9), "golpe": 3, "intervalo": 60, "monedas": 1}
			var ez := {
				"id": id, "distancia": lugar_m, "origen": lugar_m,
				"vida": vida_z, "vida_max": vida_z, "ataque": _paso,
				"tramo": tr_m, "anterior": lugar_m, "golpe": -1000, "objetivo": "",
				"tipo": ficha_z,
			}
			if tipo_z == "corredor":
				ez.corredor = true
				var vanguardia := _evento_tipo == "estampida" and edad_evento < 60
				var velocidad := 9 + int(zona >= 9) + (2 if _evento_tipo == "estampida" else 0)
				var empuje := 1.0
				if vanguardia:
					# En dos carriles se concentra el fuego del pelotón en menos filas.
					velocidad = 32 if carriles == 2 else 21 + zona
					empuje = 3.0 if carriles == 2 else 2.25
				ez.vida = int(round((12.0 + float(zona) * 2.5) * escala_hp * empuje))
				ez.vida_max = ez.vida
				ez.tipo = {"vida": ez.vida, "avance": velocidad, "golpe": 3, "intervalo": 48, "monedas": 1}
			elif tipo_z == "blindado":
				ez.blindado = true
				ez.vida = int(round((38.0 + float(zona - 2) * 9.0) * escala_hp))
				ez.vida_max = ez.vida
				ez.tipo = {"vida": ez.vida, "avance": 4, "golpe": 5, "intervalo": 84, "monedas": 2}
			elif tipo_z == "mutante":
				ez.mutante = true
				ez.vida = int(round((84.0 + float(zona - 5) * 18.0) * escala_hp))
				ez.vida_max = ez.vida
				ez.tipo = {"vida": ez.vida, "avance": 3, "golpe": 8, "intervalo": 96, "monedas": 3}
			else:
				if _expedicion: Anatomia.iniciar(ez)
			if _perimetro != null:
				# Convertir las ocho unidades de resistencia a PV del tipo al
				# entrar en alcance. Conservar la fracción de vida que le queda.
				ez.vida_max *= 2
				ez.tipo.vida = ez.vida_max
				ez.vida = ceili(float(ez.vida_max) * pv / Perimetro.PV)
			_enemigos.append(ez)
			_anotar("entrada", id, lugar_m)
			if tipo_z == "corredor": _eventos.back().corredor = true
			elif tipo_z == "blindado": _eventos.back().blindado = true
			elif tipo_z == "mutante": _eventos.back().mutante = true
		return
	if zona:
		_proxima_entrada=Region.entrada(ola,_salidos+1)
	elif ola.has("fases"):
		if _fase+1 < ola.fases.size() and _paso >= ola.fases[_fase+1].inicio:
			_fase += 1
		var fase: Dictionary = ola.fases[_fase]
		_proxima_entrada += fase.intervalo
		if fase.has("grupo"):
			var anterior := 0
			for i in _fase: anterior+=ola.fases[i].cantidad
			var n: int = _salidos+1-anterior
			var bloque: int = floori(float(n)/fase.grupo)
			_proxima_entrada = fase.inicio+bloque*fase.grupo*fase.intervalo+(n%fase.grupo)*fase.separacion
	else:
		_proxima_entrada += ola.intervalo
	var lugar: int = ola.distancia + _azar.randi_range(-ola.variacion, ola.variacion)
	_salidos += 1
	_enemigos.append({"id": _salidos, "distancia": lugar, "origen": lugar,
		"vida": _datos.enemigo.vida, "ataque": _paso})
	if not _tramos.is_empty():
		var z := _enemigos.back() as Dictionary
		z.tramo = ola.rutas[(_salidos-1) % ola.rutas.size()]
		z.vida_max = z.vida
		z.anterior = lugar
		z.golpe = -1000
		z.objetivo = ""
		if _expedicion: Anatomia.iniciar(z)
	_anotar("entrada", _salidos, lugar)
	if zona >= 3:
		var tipo_z := Region.tipo_enemigo(ola, _salidos)
		var ez: Dictionary = _enemigos.back()
		if tipo_z == "corredor":
			ez.corredor = true
			ez.vida = Region.E.CORREDOR.vida + (zona - 2) * 2
			ez.vida_max = ez.vida
			var fc: Dictionary = Region.E.CORREDOR.duplicate()
			fc.vida = ez.vida
			ez.tipo = fc
			_eventos.back().corredor = true
		elif tipo_z == "blindado":
			ez.blindado = true
			ez.vida = 34 + (zona - 3) * 6
			ez.vida_max = ez.vida
			ez.tipo = {"vida": ez.vida, "avance": 3, "golpe": 5, "intervalo": 84, "monedas": 2}
			_eventos.back().blindado = true
		elif tipo_z == "mutante":
			ez.mutante = true
			ez.vida = 76 + (zona - 6) * 14
			ez.vida_max = ez.vida
			ez.tipo = {"vida": ez.vida, "avance": 2, "golpe": 8, "intervalo": 96, "monedas": 3}
			_eventos.back().mutante = true
		else:
			ez.vida = int(_datos.enemigo.vida) + (zona - 2) * 3
			ez.vida_max = ez.vida
	elif zona and Region.rapido(ola,_salidos):
		var rapido:Dictionary=_enemigos.back()
		rapido.corredor=true
		rapido.vida=Region.E.CORREDOR.vida
		rapido.vida_max=rapido.vida
		rapido.tipo=Region.E.CORREDOR
		_eventos.back().corredor=true

func _entrada_ensayo() -> void:
	if _paso < _proxima_entrada:
		return
	var es_libre := modo_ensayo == "libre"
	var n_def := maxi(1, _defensores.size())
	var es_asedio := modo_ensayo == "asedio6" or (es_libre and n_def >= 4)
	var limite_vivos := 42 if es_asedio else (24 if (es_libre and n_def >= 2) else 14)
	if _enemigos.size() >= limite_vivos:
		_proxima_entrada = _paso + 12
		return
	var grupo := 3 if es_asedio else (2 if (es_libre and n_def >= 2) else (3 if clase_ensayo == "comando" else (2 if clase_ensayo == "cazador" else 1)))
	var intervalo := 16 if modo_ensayo == "asedio6" else (22 if es_asedio else (30 if (es_libre and n_def >= 2) else (38 if es_libre else (56 if clase_ensayo == "comando" else (46 if clase_ensayo in ["francotiradora", "cazador"] else 34)))))
	_proxima_entrada = _paso + intervalo
	for g in grupo:
		_salidos += 1
		var tramo: int = (_salidos + g) % 3
		var lugar: int = _datos.ola.distancia + _azar.randi_range(-60, 70) + g * 28
		var tipo_e := 0 # 0 caminante, 1 corredor, 2 blindado
		if es_asedio or (es_libre and n_def >= 2):
			var m := _salidos % 6
			tipo_e = 2 if m == 0 else (1 if m in [2, 5] else 0)
		elif es_libre:
			tipo_e = 1 if _salidos % 4 == 0 else 0
		else:
			match clase_ensayo:
				"exploradora":
					tipo_e = 1 if _salidos % 2 == 0 else 0
				"francotiradora":
					tipo_e = 2 if _salidos % 2 == 0 else 0
				"comando":
					tipo_e = 2 if _salidos % 4 == 0 else 0
				"cazador":
					tipo_e = 1 if _salidos % 3 == 0 else 0
				"soldado":
					tipo_e = 2 if _salidos % 5 == 0 else (1 if _salidos % 3 == 0 else 0)
				_:
					tipo_e = 1 if _salidos % 4 == 0 else 0
		var mult_esp := 1.0
		if modo_ensayo == "asedio6":
			mult_esp = 6.2 if not espec_ensayo.is_empty() else 2.2
		elif es_libre:
			mult_esp = (0.95 + float(n_def - 1) * 0.42) * (2.2 if not espec_ensayo.is_empty() else 1.0)
		else:
			mult_esp = 2.4 if not espec_ensayo.is_empty() else 1.0
		var base_cam := 96.0 if modo_ensayo == "asedio6" else (34.0 if es_libre else 26.0)
		var base_cor := 68.0 if modo_ensayo == "asedio6" else (28.0 if es_libre else 24.0)
		var base_bli := 220.0 if modo_ensayo == "asedio6" else (90.0 if es_libre else 72.0)
		var vida_e := int(round(base_cam * mult_esp))
		var ficha_e: Dictionary = _datos.enemigo.duplicate()
		if tipo_e == 1:
			ficha_e = Region.E.CORREDOR.duplicate()
			vida_e = int(round(base_cor * mult_esp))
			ficha_e.avance = 9 if modo_ensayo == "asedio6" else (7 if es_asedio else 6)
			ficha_e.golpe = 9 if modo_ensayo == "asedio6" else 5
		elif tipo_e == 2:
			vida_e = int(round(base_bli * mult_esp))
			ficha_e = {"vida": vida_e, "avance": 4 if modo_ensayo == "asedio6" else 2, "golpe": 16 if modo_ensayo == "asedio6" else 7, "intervalo": 68, "monedas": 4}
		else:
			ficha_e.golpe = 7 if modo_ensayo == "asedio6" else 3
			ficha_e.avance = 5 if modo_ensayo == "asedio6" else (3 if es_asedio else 2)
		var z := {
			"id": _salidos, "distancia": lugar, "origen": lugar,
			"vida": vida_e, "vida_max": vida_e, "ataque": _paso,
			"tramo": tramo, "anterior": lugar, "golpe": -1000, "objetivo": "",
			"tipo": ficha_e,
		}
		if tipo_e == 1:
			z.corredor = true
		elif tipo_e == 2:
			z.blindado = true
		else:
			Anatomia.iniciar(z)
		_enemigos.append(z)
		_anotar("entrada", _salidos, lugar)
		if tipo_e == 1:
			_eventos.back().corredor = true
		elif tipo_e == 2:
			_eventos.back().blindado = true

# Si la pieza ya aporta la carabina, H todavía mejora su potencia y perforación.
func _arma_voluntario() -> Dictionary:
	if not _mejorada: return _datos.arma
	if not campana_extendida or "fusil" not in _talentos or "arma1" not in armamento.compradas("voluntario"):
		return _datos.mejora
	var reforzada: Dictionary = _datos.mejora.duplicate()
	reforzada.dano += _datos.mejora.dano - _datos.arma.dano
	reforzada.perforacion += 1
	return reforzada

# Ventana de 190 a cada lado. Los extremos de la ventana solo avanzan.
# El índice original desempata entre enemigos a la misma distancia.
func _blanco_comando() -> Dictionary:
	var orden: Array[Vector3i] = []
	for i in _enemigos.size():
		var z := _enemigos[i]
		orden.append(Vector3i(z.distancia, i, 1 + (z.tramo >> 1)))
	orden.sort()
	var por_carril := [0, 0, 0, 0, 0, 0]
	var primero := 0
	var fin := 0
	var mejor := -1
	var indice := 0
	for punto in orden:
		while fin < orden.size() and orden[fin].x <= punto.x + 190:
			por_carril[orden[fin].z] += 1
			fin += 1
		while orden[primero].x < punto.x - 190:
			por_carril[orden[primero].z] -= 1
			primero += 1
		var n: int = por_carril[punto.z - 1] + por_carril[punto.z] + por_carril[punto.z + 1]
		if n > mejor:
			mejor = n
			indice = punto.y
	return _enemigos[indice]

func _disparar(tirador: Dictionary) -> void:
	if tirador.vida <= 0 or _paso < tirador.siguiente or _enemigos.is_empty(): return
	var arma: Dictionary = tirador.arma if tirador.has("arma") else _arma_voluntario()
	var clase_t: String = str(tirador.get("clase", "exploradora" if tirador.has("exploradora") else "voluntario"))
	var intervalo_t: int = int(arma.intervalo)
	var dano_t: int = int(arma.dano)
	var perf_extra := 0
	var fuego_d := 0
	var fuego_p := 0
	var rama_t := ""
	var proy_t := 5 if clase_t == "cazador" else 1
	var secundarios := 0
	var ignora_blindaje := 100 if clase_t == "francotiradora" else 0
	var ret_pct := 70
	var hab_b := {}
	if _expedicion and _talentos_clases.has(clase_t):
		hab_b = HabClases.bonos_clase(clase_t, _talentos_clases[clase_t])
		var d_pct_h: int = int(hab_b.dano_pct)
		if int(hab_b.intacto_pct) > 0 and not _tramos.is_empty() and not _tramos.has(0):
			d_pct_h += int(hab_b.intacto_pct)
		if int(hab_b.brecha_pct) > 0 and _tramos.has(0):
			d_pct_h += int(hab_b.brecha_pct)
		if d_pct_h > 0:
			dano_t = int(round(float(dano_t) * (100.0 + float(d_pct_h)) / 100.0))
		if int(hab_b.cadencia_pct) > 0:
			intervalo_t = maxi(6, int(round(float(intervalo_t) * maxf(0.45, (100.0 - float(hab_b.cadencia_pct)) / 100.0))))
		perf_extra += int(hab_b.perf)
		proy_t += int(hab_b.postas_extra)
		if int(hab_b.doble_cada_4) > 0 and (tirador.disparos + 1) % 4 == 0:
			proy_t += 1
		if int(hab_b.doble_cada_3) > 0 and (tirador.disparos + 1) % 3 == 0:
			dano_t *= 2
		ignora_blindaje = maxi(ignora_blindaje, int(hab_b.ignora_blindaje))
		if int(hab_b.fuego_dano) > 0:
			var fd_h: int = int(hab_b.fuego_dano)
			if int(hab_b.fuego_pct) > 0:
				fd_h = int(round(float(fd_h) * (100.0 + float(hab_b.fuego_pct)) / 100.0))
			fuego_d = maxi(fuego_d, fd_h)
			fuego_p = maxi(fuego_p, int(hab_b.fuego_pasos))
	if _expedicion and _ejercito_activo:
		var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1, _duelo != null)
		var ctx := {
			"horda_final": _salidos >= int(float(_datos.ola.cantidad) * 0.8),
			"lider": _duelo != null,
			"carriles": 3 if not modo_ensayo.is_empty() else Region.carriles(zona),
			"bono_dano_pct": int(bonos.dano_pct),
			"bono_perf": int(bonos.perf),
			"bono_fuego_pct": int(bonos.fuego_pct),
		}
		var perf_d02 := armamento.perfil_disparo(clase_t, ctx)
		var base_eq: int = EqD02.CLASES.find(clase_t)
		var dano_ref: int = preload("res://datos/clases.gd").DANOS[maxi(0, base_eq)]
		var paso_ref: int = preload("res://datos/clases.gd").PASOS[maxi(0, base_eq)]
		var mult_dano := float(perf_d02.dano) / float(maxi(1, dano_ref))
		dano_t = maxi(dano_t, int(round(float(dano_t) * mult_dano)))
		var mult_cad := float(perf_d02.intervalo) / float(maxi(1, paso_ref))
		intervalo_t = maxi(8, roundi(intervalo_t * mult_cad * 100.0 / (100.0 + bonos.cad_pct)))
		perf_extra += int(perf_d02.perforacion)
		fuego_d += int(perf_d02.fuego_dano)
		fuego_p = maxi(fuego_p, int(perf_d02.fuego_pasos))
		rama_t = str(perf_d02.rama)
		if rama_t == "rafaga":
			var rama: Array = armamento.espec[clase_t].rafaga
			secundarios = int("via_b" in rama) + int("remate" in rama)
		proy_t += int(perf_d02.proyectiles) - (5 if clase_t == "cazador" else 1)
		ignora_blindaje = maxi(ignora_blindaje, int(perf_d02.ignora_blindaje_pct))
		ret_pct = int(perf_d02.retencion_pct)
	if _expedicion and not mundo.pasivas_recogidas.is_empty():
		var pb_d := mundo.bonos_pasivas()
		var dp_p: int = int(pb_d.dano_pct) + (int(pb_d.dano_jefes_pct) if _duelo != null else 0)
		if dp_p > 0:
			dano_t = int(round(float(dano_t) * (100.0 + float(dp_p)) / 100.0))
		if int(pb_d.cadencia_pct) > 0:
			intervalo_t = maxi(6, int(round(float(intervalo_t) * maxf(0.45, (100.0 - float(pb_d.cadencia_pct)) / 100.0))))
		perf_extra += int(pb_d.perforacion_extra)
		if int(pb_d.fuego_pct) > 0 and fuego_d > 0:
			fuego_d = int(round(float(fuego_d) * (100.0 + float(pb_d.fuego_pct)) / 100.0))
	if _expedicion and constelacion.encendidas.size() > 1:
		var eb := constelacion.bonos()
		var clases_unicas := {}
		for d_u in _defensores:
			if int(d_u.vida) > 0:
				clases_unicas[str(d_u.get("clase", "exploradora" if d_u.has("exploradora") else "voluntario"))] = true
		var pct_d: int = int(eb.dano_pct) + int(eb.sinergia_clase_pct) * clases_unicas.size()
		if _paso <= _furia_hasta:
			pct_d += int(eb.furia_brecha_pct)
		if pct_d > 0:
			dano_t = int(round(float(dano_t) * (100.0 + float(pct_d)) / 100.0))
		var pct_cad: int = int(eb.cadencia_pct)
		if not _tramos.is_empty() and not _tramos.has(0):
			pct_cad += int(eb.cadencia_intacto_pct)
		if pct_cad > 0:
			intervalo_t = maxi(6, int(round(float(intervalo_t) * maxf(0.45, (100.0 - float(pct_cad)) / 100.0))))
		if int(eb.perf_cada_4) > 0 and (tirador.disparos + 1) % 4 == 0:
			perf_extra += int(eb.perf_cada_4)
		if int(eb.fuego_pct) > 0 and fuego_d > 0:
			fuego_d = int(round(float(fuego_d) * (100.0 + float(eb.fuego_pct)) / 100.0))
	if _expedicion and not campamento.doctrina_activa.is_empty():
		var db := campamento.bonos()
		if int(db.dano_pct) > 0:
			dano_t = int(round(float(dano_t) * (100.0 + float(db.dano_pct)) / 100.0))
		if int(db.perf_cada_4) > 0 and (tirador.disparos + 1) % 4 == 0:
			perf_extra += int(db.perf_cada_4)
	_disparos += 1
	tirador.disparos += 1
	_detalle[tirador.id-1]["lider" if _duelo else "horda"].disparos += 1
	# Soldado encadena ráfagas de 3 disparos (hasta 4-5 con habilidades) separados por 7 pasos
	if clase_t == "soldado":
		var tam_raf := 3 + int(hab_b.get("rafaga_extra", 0))
		var en_raf: int = int(tirador.get("rafaga", 0))
		if en_raf <= 0:
			tirador.rafaga = tam_raf - 1
			tirador.siguiente = _paso + 7
		elif en_raf == 1:
			tirador.rafaga = 0
			tirador.siguiente = _paso + intervalo_t
		else:
			tirador.rafaga = en_raf - 1
			tirador.siguiente = _paso + 7
	else:
		tirador.siguiente = _paso + intervalo_t
	# Elegir blanco principal según el rol real de la clase
	var blanco: Dictionary = _enemigos[0]
	if not _tramos.is_empty():
		if clase_t == "comando" and _perimetro != null and not _duelo:
			blanco = _blanco_comando()
		elif clase_t == "comando":
			var mejor_g := -1
			for z in _enemigos:
				var cuenta := 0
				for o in _enemigos:
					if abs(int(o.distancia) - int(z.distancia)) <= 190 and abs((o.tramo >> 1) - (z.tramo >> 1)) <= 1:
						cuenta += 1
				if cuenta > mejor_g or (cuenta == mejor_g and z.distancia < blanco.distancia):
					mejor_g = cuenta
					blanco = z
		elif clase_t == "francotiradora":
			for z in _enemigos:
				if z.get("blindado", false) != blanco.get("blindado", false):
					if z.get("blindado", false): blanco = z
				elif z.get("blindado", false):
					if z.vida > blanco.vida or (z.vida == blanco.vida and z.distancia < blanco.distancia): blanco = z
				elif z.distancia < blanco.distancia: blanco = z
		else:
			for z in _enemigos:
				if tirador.get("prioridad",false) and z.get("corredor",false)!=blanco.get("corredor",false):
					if z.get("corredor",false): blanco=z
				elif tirador.get("prioridad",false) and z.get("corredor",false):
					# Reserva el disparo de precisión para un corredor entero.
					if z.vida>blanco.vida or (z.vida==blanco.vida and z.distancia>blanco.distancia): blanco=z
				elif z.distancia < blanco.distancia: blanco = z
	# El equipo se aplica al emitir el proyectil, nunca a los que ya están en vuelo.
	var origen := 0 if tirador.id == 1 else -RETRASO_PUESTO
	var cercanos := _enemigos.duplicate()
	if proy_t > 1:
		cercanos.sort_custom(func(a, b): return a.distancia < b.distancia)
	for pi in proy_t:
		var obj_p: Dictionary = cercanos[pi % mini(cercanos.size(), 5)] if (proy_t > 1 and not cercanos.is_empty()) else blanco
		var bid := _disparos if pi == 0 else -(_disparos * 100 + pi)
		var b_dict := {
			"id": bid, "tirador": tirador.id, "carabina": _mejorada, "distancia": origen, "origen": origen,
			"dano": dano_t, "avance": arma.avance, "restantes": 1+arma.get("perforacion",0)+perf_extra, "tocados": []
		}
		if pi >= proy_t - secundarios:
			# Las balas secundarias concentran el daño en el primer blanco.
			b_dict.dano = maxi(1, roundi(dano_t * 0.45))
			b_dict.restantes = 1
		if fuego_d > 0 and fuego_p > 0:
			b_dict.fuego_dano = fuego_d
			b_dict.fuego_pasos = fuego_p
		if not rama_t.is_empty():
			b_dict.rama = rama_t
		if ignora_blindaje > 0:
			b_dict.ignora_blindaje = ignora_blindaje
		if ret_pct != 70:
			b_dict.ret_pct = ret_pct
		if clase_t == "cazador":
			b_dict.posta = true
			b_dict.indice = pi
			b_dict.objetivo = obj_p.id
		elif clase_t == "soldado":
			b_dict.rafaga_soldado = true
		elif clase_t == "francotiradora":
			b_dict.francotiradora = true
			b_dict.objetivo = obj_p.id
		elif clase_t == "comando":
			b_dict.granada = true
			b_dict.radio = 195 + int(hab_b.get("radio_extra", 0))
			b_dict.meta_dist = obj_p.distancia
			b_dict.avance = 22
		if not hab_b.is_empty():
			if int(hab_b.marca_pasos) > 0: b_dict.marca_pasos = int(hab_b.marca_pasos)
			if int(hab_b.marcado_pct) > 0: b_dict.marcado_pct = int(hab_b.marcado_pct)
			if int(hab_b.freno_pasos) > 0: b_dict.freno_pasos = int(hab_b.freno_pasos)
			if int(hab_b.corredor_pct) > 0: b_dict.corredor_pct = int(hab_b.corredor_pct)
			if int(hab_b.blindado_pct) > 0: b_dict.hab_blindado_pct = int(hab_b.blindado_pct)
			if int(hab_b.herido_pct) > 0: b_dict.herido_pct = int(hab_b.herido_pct)
			if int(hab_b.cercano_pct) > 0: b_dict.cercano_pct = int(hab_b.cercano_pct)
		if not tirador.has("exploradora") and clase_t == "voluntario" and "socorro" in _talentos and 2*_tramos.min()<=_datos.muro.resistencia:
			b_dict.restantes += 1
		if not tirador.has("exploradora") and clase_t == "voluntario" and "salva" in _talentos and tirador.disparos%4==0:
			b_dict.dano *= 2
		if not tirador.has("exploradora") and clase_t == "voluntario" and "esquirlas" in _talentos:
			b_dict.restantes += 1
			b_dict.fragmenta = true
		if not _tramos.is_empty():
			if tirador.get("exploradora",false):
				b_dict.exploradora=true
				if tirador.prioridad and obj_p.get("corredor",false):
					b_dict.objetivo=obj_p.id
			b_dict.tramo = obj_p.tramo
			b_dict.alcance = obj_p.distancia
			if _duelo: b_dict.lider = true
		_balas.append(b_dict)
		if pi == 0:
			_anotar("tiro", bid, origen)
			_eventos.back().tirador = tirador.id
			_eventos.back().carabina = _mejorada
			if _perimetro != null and not _duelo and _salidos < _datos.ola.cantidad:
				var sector: int = obj_p.tramo >> 1
				if _perimetro.marcar(_paso, sector):
					_eventos.back().apoyo = sector
			if clase_t != "voluntario": _eventos.back().clase = clase_t
			if b_dict.has("objetivo"): _eventos.back().objetivo = b_dict.objetivo

func _resolver_balas() -> void:
	# Orden estable de disparo. Una bala cruza al primer adversario en su tramo.
	var pendientes: Array[Dictionary] = []
	for bala in _balas:
		var hasta: int = bala.distancia + bala.avance
		if bala.get("granada", false):
			var meta_d: int = int(bala.get("meta_dist", bala.get("alcance", 600)))
			if hasta < meta_d and hasta < _datos.ola.distancia + _datos.ola.variacion:
				bala.distancia = hasta
				pendientes.append(bala)
				continue
			# Explosión en área del Comando
			var centro_d := mini(hasta, meta_d)
			var radio_g: int = int(bala.get("radio", 195))
			_anotar("explosion", bala.id, centro_d)
			_eventos.back().tramo = bala.get("tramo", 1)
			_eventos.back().rama = bala.get("rama", "")
			for z in _enemigos.duplicate():
				var lateral := 0
				if zona >= 3:
					lateral = ((int(z.tramo) >> 1) - (int(bala.tramo) >> 1)) * 150
				var longitudinal := int(z.distancia) - centro_d
				if longitudinal * longitudinal + lateral * lateral > radio_g * radio_g:
					continue
				_impactar_victima(bala, z)
			continue
		while bala.restantes > 0:
			var victima: Dictionary = {}
			for z in _enemigos:
				if zona >= 3 and (z.tramo >> 1) != (bala.tramo >> 1): continue
				if bala.has("objetivo") and z.id!=bala.objetivo: continue
				var anterior: int = z.get("anterior", mini(z.origen, z.distancia + _datos.enemigo.avance))
				if anterior < bala.distancia or z.distancia > hasta or z.id in bala.tocados: continue
				if victima.is_empty() or z.distancia < victima.distancia: victima = z
			if victima.is_empty(): break
			bala.tocados.append(victima.id)
			bala.restantes -= 1
			_impactar_victima(bala, victima)
			if campana_extendida and zona >= 3 and bala.restantes > 0:
				bala.dano = maxi(1, roundi(float(bala.dano) * int(bala.get("ret_pct", 70)) / 100.0))
			# Solo el primer impacto va dirigido. La bala puede seguir perforando.
			bala.erase("objetivo")
		if bala.restantes == 0: continue
		if hasta < _datos.ola.distancia + _datos.ola.variacion:
			bala.distancia = hasta
			pendientes.append(bala)
		else: _anotar("fin_bala", bala.id, hasta)
	_balas = pendientes

func _impactar_victima(bala: Dictionary, victima: Dictionary) -> void:
	if int(victima.vida) <= 0: return
	var minimo := _duelo.minimo() if zona and _duelo else 0
	var parte := 0
	var amputado := false
	var dmg_real: int = int(bala.dano)
	# Coraza de Blindado: reduce 50 % el daño si el proyectil no ignora blindaje
	if victima.get("blindado", false):
		var ign: int = clampi(int(bala.get("ignora_blindaje", 0)), 0, 100)
		if ign == 0: dmg_real = maxi(1, ceili(float(dmg_real) * 0.5))
		elif ign < 100: dmg_real = maxi(1, ceili(float(dmg_real) * (50.0 + float(ign) * 0.5) / 100.0))
	if _expedicion and constelacion.encendidas.size() > 1 and (victima.get("blindado", false) or victima.has("lider")):
		var bp: int = int(constelacion.bonos().blindado_pct)
		if bp > 0:
			dmg_real = int(round(float(dmg_real) * (100.0 + float(bp)) / 100.0))
	if _expedicion and not campamento.doctrina_activa.is_empty() and (victima.get("blindado", false) or victima.has("lider")):
		var dp_b: int = int(campamento.bonos().blindado_pct)
		if dp_b > 0:
			dmg_real = int(round(float(dmg_real) * (100.0 + float(dp_b)) / 100.0))
	# Bonos situacionales de habilidades de clase (marca táctica, corredor, blindado, herido, cercano)
	var extra_pct := 0
	if int(victima.get("marca_hasta", -1)) >= _paso:
		extra_pct += 25 + int(bala.get("marcado_pct", 0))
	if bala.has("corredor_pct") and victima.get("corredor", false):
		extra_pct += int(bala.corredor_pct)
	if bala.has("hab_blindado_pct") and (victima.get("blindado", false) or victima.has("lider")):
		extra_pct += int(bala.hab_blindado_pct)
	if bala.has("herido_pct") and int(victima.vida) < int(victima.get("vida_max", victima.vida)):
		extra_pct += int(bala.herido_pct)
	if bala.has("cercano_pct") and int(victima.distancia) <= 520:
		extra_pct += int(bala.cercano_pct)
	if extra_pct > 0:
		dmg_real = int(round(float(dmg_real) * (100.0 + float(extra_pct)) / 100.0))
	if bala.has("marca_pasos"):
		victima.marca_hasta = maxi(int(victima.get("marca_hasta", -1)), _paso + int(bala.marca_pasos))
	if bala.has("freno_pasos"):
		victima.freno_hasta = maxi(int(victima.get("freno_hasta", -1)), _paso + int(bala.freno_pasos))
	var efectivo := mini(victima.vida-minimo, dmg_real)
	if _expedicion and not victima.has("lider") and victima.has("faltan"):
		parte = Anatomia.apuntar(victima, dmg_real)
		amputado = Anatomia.golpear(victima, parte, dmg_real, _paso)
		if Anatomia.muerto(victima.faltan):
			efectivo = victima.vida
		else:
			efectivo = mini(maxi(0, victima.vida - 1), dmg_real)
	if bala.get("fragmenta",false): bala.dano += 4
	_dano_util += efectivo
	_defensores[bala.tirador-1].dano += efectivo
	victima.vida -= efectivo
	var fila: Dictionary = _detalle[bala.tirador-1]["lider" if victima.has("lider") else "horda"]
	fila.impactos += 1
	fila.dano += efectivo
	if victima.vida == 0: fila.bajas += 1
	if not victima.has("lider"):
		_registrar_caminante(victima.id,bala.tirador,efectivo,victima.vida == 0)
	if victima.vida > 0 and bala.has("fuego_dano") and int(bala.fuego_pasos) > 0:
		victima.fuego_dano = maxi(int(victima.get("fuego_dano", 0)), int(bala.fuego_dano))
		victima.fuego_pasos = maxi(int(victima.get("fuego_pasos", 0)), int(bala.fuego_pasos))
		if int(victima.get("fuego_tic", 0)) <= 0:
			victima.fuego_tic = 30
			victima.fuego_tirador = bala.tirador
	_anotar("impacto", victima.id, victima.distancia)
	_eventos.back().origen = victima.origen
	_eventos.back().bala = bala.id
	if bala.get("exploradora",false): _eventos.back().exploradora=true
	if bala.get("francotiradora",false): _eventos.back().francotiradora=true
	if victima.get("corredor",false): _eventos.back().corredor=true
	if victima.get("blindado",false): _eventos.back().blindado=true
	_eventos.back().carabina = bala.carabina
	_eventos.back().lider = victima.has("lider")
	if victima.has("tramo"): _eventos.back().tramo = victima.tramo
	_eventos.back().dano = efectivo
	_eventos.back().restantes = bala.restantes
	if parte:
		_eventos.back().parte = parte
		_eventos.back().amputado = amputado
		_eventos.back().faltan = victima.faltan
		_eventos.back().heridas = victima.heridas
	if victima.vida == 0 and victima.has("lider"):
		_enemigos.erase(victima)
		_anotar("abatido",victima.id,victima.distancia)
	elif victima.vida == 0:
		_premiar_baja(victima, parte, amputado)

func _premiar_baja(victima: Dictionary, parte := 0, amputado := false) -> void:
	_heridos.erase(victima.id)
	_bajas += 1
	var premio := int(victima.get("tipo", _datos.enemigo).get("monedas", _datos.enemigo.monedas))
	if _expedicion:
		var estrellas := constelacion.bonos()
		var doctrina := campamento.bonos()
		var pasivas := mundo.bonos_pasivas()
		var porcentaje := int(estrellas.monedas_pct) + int(doctrina.monedas_pct) + int(pasivas.monedas_pct)
		if _ejercito_activo:
			porcentaje += int(maestria.bonos_combate(_clases_desplegadas(), zona + 1).monedas_pct)
		if victima.get("corredor", false) or victima.get("blindado", false):
			porcentaje += int(estrellas.botin_especiales_pct)
		# Con +20 % y bajas de una moneda se cobra una extra cada cinco bajas.
		_centesimas_moneda += premio * porcentaje
		premio += floori(_centesimas_moneda / 100.0)
		_centesimas_moneda %= 100
		var bajas_peloton := _bajas - (_perimetro.bajas if _perimetro != null else 0)
		if bajas_peloton % 10 == 0:
			premio += int(estrellas.monedas_cada_10)
			_curar_tras_bajas(int(doctrina.cura_10) + int(pasivas.cura_cada_10))
	_saldo += premio
	_anotar("baja", victima.id, victima.distancia)
	_eventos.back().origen = victima.origen
	if victima.get("corredor",false): _eventos.back().corredor=true
	if victima.get("blindado",false): _eventos.back().blindado=true
	if victima.get("mutante",false): _eventos.back().mutante=true
	if parte:
		_eventos.back().faltan = victima.faltan
		_eventos.back().remate = parte
		_eventos.back().amputado = amputado
	if victima.has("tramo"):
		_eventos.back().tramo = victima.tramo
		_eventos.back().golpe = victima.golpe
		_eventos.back().objetivo = victima.objetivo
	_enemigos.erase(victima)

func _curar_tras_bajas(cura_comun: int) -> void:
	var auxilio := "socorro" in _talentos
	if auxilio:
		for i in _tramos.size():
			if _tramos[i] > 0:
				_tramos[i] = mini(_tramos[i]+3, _datos.muro.resistencia)
	for d in _defensores:
		if int(d.vida) <= 0:
			continue
		var cura := cura_comun
		if auxilio and not d.has("exploradora"):
			cura += 5
		if d.get("clase", "") == "cazador":
			var hab := HabClases.bonos_clase("cazador", _talentos_clases.get("cazador", []))
			cura += int(hab.get("cura_10", 0))
		if cura > 0:
			d.vida = maxi(int(d.vida), mini(int(d.vida) + cura, _vida_maxima_defensor(d)))

func _avanzar_caminante(z: Dictionary) -> void:
	var tramo: int = z.get("tramo", -1)
	var destino := 0
	var protegido := tramo >= 0 and _tramos[tramo] > 0
	if tramo >= 0:
		z.anterior = z.distancia
		destino = _datos.muro.frente[tramo] if protegido else _datos.muro.contacto
		if not protegido and _defensores[0].vida == 0: destino -= RETRASO_PUESTO
		# En contacto, conservar la distancia anterior para las balas y
		# omitir el cálculo de marcha hasta el golpe o el cambio de blanco.
		if _perimetro != null and z.distancia == destino and _paso < z.ataque:
			z.objetivo = "muro" if protegido else "defensor"
			return
	var ficha: Dictionary = z.get("tipo", _datos.enemigo)
	var paso_avance: int = Anatomia.avance(z,ficha.avance,_paso) if _expedicion and z.has("faltan") else ficha.avance
	if int(z.get("freno_hasta", -1)) >= _paso:
		paso_avance = maxi(1, int(round(float(paso_avance) * 0.62)))
	z.distancia = maxi(destino, z.distancia - paso_avance)
	if tramo >= 0:
		z.objetivo = ("muro" if protegido else "defensor") if z.distancia == destino else ""
	if z.distancia > destino or _paso < z.ataque: return
	z.ataque = _paso + ficha.intervalo
	if tramo >= 0: z.golpe = _paso
	if tranquilo: return
	var dano_golpe: int = Anatomia.golpe(z,ficha.golpe) if _expedicion and z.has("faltan") else ficha.golpe
	if protegido:
		# No se transfiere el exceso de un golpe al defensor ni a sus vecinos.
		var dg_muro := dano_golpe
		if _expedicion and constelacion.encendidas.size() > 1:
			dg_muro = maxi(1, dg_muro - int(constelacion.bonos().muro_armadura))
		_tramos[tramo] = maxi(0, _tramos[tramo] - dg_muro)
		_anotar("golpe_muro", z.id, destino)
		if z.get("corredor",false): _eventos.back().corredor=true
		_eventos.back().tramo = tramo
		if _tramos[tramo] == 0:
			if _expedicion and constelacion.encendidas.size() > 1 and int(constelacion.bonos().furia_brecha_pct) > 0:
				_furia_hasta = _paso + 360
			_anotar("brecha", z.id, destino)
			_eventos.back().tramo = tramo
		return
	# El primer puesto cubre la línea. El relevo conserva su propia vida y cadencia.
	var indice:=_eventos.size()
	_danar_puesto(dano_golpe, tramo, z.id, destino)
	if z.get("corredor",false) and indice<_eventos.size(): _eventos[indice].corredor=true

func _danar_puesto(dano: int, tramo: int, id: int, destino: int) -> void:
	for d in _defensores:
		if d.vida <= 0: continue
		if _vida <= dano and _vida == d.vida:
			if not _ultimo_aliento_usado and int(constelacion.bonos().ultimo_aliento) > 0:
				_ultimo_aliento_usado = true
				dano = int(d.vida) - 1
			else:
				_faltaron = dano-d.vida+1
		d.vida = maxi(0, d.vida - dano)
		_ultimo_golpe = tramo
		_anotar("contacto", id, destino)
		_eventos.back().defensor = d.id
		if d.vida == 0:
			_anotar("caida", d.id, 0)
			if d.get("exploradora", false): despliegue.reserva.clear()
		break

func _reduccion_lider() -> int:
	if _expedicion and _ejercito_activo:
		var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1, true)
		return int(bonos.contraataque_red_pct) + int(constelacion.bonos().contraataque_red_pct) + int(campamento.bonos().contraataque_red_pct)
	return 0

func _dano_lider(ataque: Dictionary, reduccion: int) -> int:
	return maxi(1, roundi(ataque.dano * (100 - reduccion) / 100.0))

# Previsión con la formación actual, sin contar compras, curas ni bajas posteriores.
# Un impacto nunca atraviesa el muro ni pasa de un soldado al siguiente.
func prever_duelo() -> Dictionary:
	var tramo: int = _datos.lider.tramo
	var muro: int = _tramos[tramo]
	var vidas := PackedInt32Array()
	for d in _defensores:
		if d.vida > 0: vidas.append(d.vida)
	var reduccion := _reduccion_lider()
	var puesto := 0
	var aliento := not _ultimo_aliento_usado and int(constelacion.bonos().ultimo_aliento) > 0
	for ataque in _datos.lider.ataques:
		var dano := 0 if tranquilo else _dano_lider(ataque, reduccion)
		for i in (2 if ataque.get("doble", false) else 1):
			if muro > 0:
				muro = maxi(0, muro - dano)
			elif puesto < vidas.size():
				vidas[puesto] -= dano
				if vidas[puesto] <= 0:
					if aliento and puesto == vidas.size() - 1:
						aliento = false
						vidas[puesto] = 1
					else: puesto += 1
	return {"tramo": tramo, "vivos": vidas.size() - puesto, "caidos": puesto}

func _ataque_lider() -> void:
	var z := _duelo.jefe
	var tramo: int = clampi(int(z.tramo), 0, maxi(0, _tramos.size() - 1))
	var dano := _dano_lider(_duelo.ataques[_duelo.indice], _reduccion_lider())
	_anotar("ataque_lider",_duelo.indice,z.distancia)
	if tranquilo: return
	if _tramos[tramo] > 0:
		_tramos[tramo] = maxi(0,_tramos[tramo]-dano)
		_anotar("golpe_muro",z.id,z.distancia)
		_eventos.back().tramo = tramo
		if _tramos[tramo] == 0:
			_anotar("brecha",z.id,z.distancia)
			_eventos.back().tramo = tramo
	else:
		_danar_puesto(dano,tramo,z.id,z.distancia)

func _actualizar_duelo() -> void:
	var z := _duelo.jefe
	var tramo_d: int = clampi(int(z.tramo), 0, maxi(0, _tramos.size() - 1))
	var cerca: int = _datos.muro.frente[tramo_d]+125
	if _tramos[tramo_d] == 0:
		cerca = 155 if _defensores[0].vida > 0 else 155-RETRASO_PUESTO
	if _duelo.preparar(_paso,cerca):
		_anotar("aviso_lider",_duelo.indice,z.distancia)
	if _duelo.edad == Duelo.SALIDA:
		_enemigos.append(z)
		_anotar("salto",z.id,z.distancia)
	if _duelo.edad == Duelo.ATERRIZAJE: _anotar("aterrizaje",z.id,z.distancia)

func avanzar() -> void:
	if not en_marcha(): return
	_aprendidas_en_pausa.clear()
	_paso += 1
	if _vida > 0:
		if _duelo: _actualizar_duelo()
		else: _entrada()
		for d in _defensores: _disparar(d)
	# Una vez emitidas, las balas se agotan incluso después de la baja.
	_resolver_balas()
	if _expedicion and constelacion.encendidas.size() > 1 and not _tramos.is_empty() and _paso % 480 == 0:
		var reg_m: int = int(constelacion.bonos().muro_regen)
		if reg_m > 0 and not _tramos.has(0):
			for i in _tramos.size():
				_tramos[i] = mini(_datos.muro.resistencia, _tramos[i] + reg_m)
	if _expedicion and (_ejercito_activo or not _talentos_clases.is_empty()):
		_procesar_quemaduras()
	if _expedicion and _ejercito_activo:
		_procesar_automatizacion_campana()
	if _duelo:
		if _vida > 0 and _duelo.impacta(_paso): _ataque_lider()
	else:
		for z in _enemigos:
			if _vida == 0: break
			_avanzar_caminante(z)
	# Al despejar la oleada, cerrar los proyectiles sin blanco en el mismo paso.
	if modo_ensayo.is_empty() and _vida > 0 and _bajas == _datos.ola.cantidad and (not _duelo or _duelo.jefe.vida == 0):
		for bala in _balas: _anotar("fin_bala", bala.id, bala.distancia)
		_balas.clear()
	if _balas.is_empty():
		if _vida == 0:
			_estado = DERROTA
		elif modo_ensayo.is_empty() and _bajas == _datos.ola.cantidad and _paso >= _datos.ola.get("duracion", 0):
			if not _datos.has("lider"):
				_estado = VICTORIA
			elif not _duelo:
				_duelo = Duelo.new(_datos.lider,_paso,_datos.ola.cantidad+1)
				_anotar("duelo",_duelo.jefe.id,_duelo.jefe.distancia)
			elif _duelo.terminado():
				_estado = VICTORIA
	if terminada():
		if _datos.has("lider"): _cerrar_ronda()
		_anotar(_estado, 0, 0)

func _cerrar_ronda() -> void:
	# La animación consume el resultado. Nunca decide, cobra ni modifica el combate.
	var sellado: bool = _estado == VICTORIA and _vida > 0 and _duelo != null and _duelo.terminado()
	var vivos := 0
	for d in _defensores:
		if d.vida > 0: vivos += 1
	var duelo := _duelo.instantanea() if _duelo else {}
	var componentes_antes := maestria.componentes_totales()
	var meritos_antes := maestria.meritos_totales()
	var premio_lider := 0
	var expedicion_id := "%d_%d" % [maestria.derrotas, maestria.victorias_finales]
	if _expedicion and sellado:
		despliegue.liberar()
		premio_lider = Mundo.PREMIO_LIDER[zona] if campana_extendida else Despliegue.PREMIO_LIDER
		if _ejercito_activo:
			var bonos_l := maestria.bonos_combate(_clases_desplegadas(), zona + 1, true)
			var porcentaje := int(bonos_l.premio_lider_pct) + int(constelacion.bonos().premio_lider_pct)
			premio_lider = roundi(premio_lider * (100 + porcentaje) / 100.0)
		_saldo+=premio_lider
		if maestria.zonas_liberadas == 12:
			maestria.registrar_jefe_postcampana(zona % 3 == 2, "%s_%d" % [expedicion_id, zona])
		if maestria.registrar_liberacion(zona + 1) and int(constelacion.bonos().merito_extra) > 0:
			maestria.eventos_registrados["convoy_%d" % (zona + 1)] = true
		if zona == 11:
			maestria.registrar_victoria_final(expedicion_id)
		mundo.registrar_victoria_zona(zona)
	elif _expedicion and not sellado:
		maestria.registrar_derrota(zona + 1, expedicion_id)
	var rescate := floori(_saldo * int(constelacion.bonos().rescate_monedas_pct) / 100.0) if not sellado else 0
	var perdidas := 0 if sellado else _saldo - rescate
	_saldo -= perdidas + rescate
	_parte = {
		"sellado":sellado, "paso":_paso, "bajas":_bajas, "total":_datos.ola.cantidad,
		"vivos":vivos, "caidos":_defensores.size()-vivos, "vida":_vida, "dano":_dano_util,
		"disparos":_disparos, "mejorada":_mejorada, "tramos":_tramos.duplicate(),
		"monedas":_saldo, "perdidas":perdidas, "faltaron":_faltaron if not sellado else 0,
		"tramo":_ultimo_golpe+1, "ataque":duelo.get("ataque","Zarpazo de caminante"),
		"lider":_duelo.jefe.vida if _duelo else -1, "contraataque":duelo.get("ultimo",false),
		"precio_arma":_datos.mejora.coste, "precio_refuerzo":_datos.aliado.refuerzo
	}
	if _expedicion:
		_parte.veterania = veterania
		_parte.premio = mini(2 if sellado else 1,Talentos.TOPE-veterania)
		_parte.talentos = _talentos.duplicate()
		_parte.libres = _puntos()
		if campana_extendida:
			_parte.premio_lider = premio_lider
			_parte.ganancia_componentes = maestria.componentes_totales() - componentes_antes
			_parte.ganancia_meritos = maestria.meritos_totales() - meritos_antes
			_parte.monedas_rescatadas = rescate
	if zona: _parte.zona=zona
	if zona == 11:
		_parte.bajas_apoyo = _perimetro.bajas_apoyo if _perimetro != null else 0
		_parte.bajas_perimetro = _perimetro.bajas - _perimetro.bajas_apoyo if _perimetro != null else 0
		_parte.total_escala = _parte.total
		_parte.bajas_escala = _bajas
	elif zona >= 3:
		var h_tot_p := Mundo.horda_total_zona(zona)
		_parte.total_escala = h_tot_p
		_parte.bajas_escala = h_tot_p if _bajas >= int(_datos.ola.cantidad) else int(round(float(_bajas) * float(h_tot_p) / float(maxi(1, int(_datos.ola.cantidad)))))
	if sellado: _anotar("sellado",0,0)

func descansar() -> bool:
	if not _parte.get("sellado",false) or _descanso: return false
	_descanso = true
	return true

func en_descanso() -> bool:
	return _descanso

func resumen() -> Dictionary:
	return {"paso": _paso, "monedas": _saldo, "vida": _vida, "bajas": _bajas,
		"disparos": _disparos, "estado": _estado}

func instantanea() -> Dictionary:
	var salida := resumen()
	if _expedicion:
		salida.campana = _campana()
		if campana_extendida:
			salida.campana.componentes = componentes_campana()
			salida.campana.meritos = meritos_campana()
		if zona:
			salida.zona=zona
			salida.eras=true
			salida.total=_datos.ola.cantidad
			salida.duracion=_datos.ola.duracion
			if zona >= 3:
				if zona == 11:
					salida.bajas_apoyo = _perimetro.bajas_apoyo if _perimetro != null else 0
					salida.bajas_perimetro = _perimetro.bajas - _perimetro.bajas_apoyo if _perimetro != null else 0
					if _perimetro != null and not _duelo:
						salida.exterior = salida.total - _salidos
						salida.marcas = _perimetro.marcas.duplicate()
					salida.total_escala = salida.total
					salida.bajas_escala = _bajas
				else:
					var h_tot := Mundo.horda_total_zona(zona)
					salida.total_escala = h_tot
					salida.bajas_escala = h_tot if _bajas >= int(_datos.ola.cantidad) else int(round(float(_bajas) * float(h_tot) / float(maxi(1, int(_datos.ola.cantidad)))))
				var segs_trans := maxf(1.0, float(_paso) / float(HZ))
				salida.zombis_seg = float(salida.bajas_escala) / segs_trans
				var ev_inf := _info_evento_oleada()
				if not ev_inf.is_empty():
					salida.evento_oleada = ev_inf
				salida.fase = "Superhorda · 24M" if _perimetro != null else ("Superhorda" if zona >= 9 else ("Muro de carne" if zona >= 6 else "Horda doble"))
				if _paso < _datos.ola.inicio:
					salida.fase = "Vanguardia %dc" % Region.carriles(zona)
			else:
				salida.fase="Avanzadilla" if _paso<_datos.ola.inicio else "Oleada mixta"
		salida.talentos = _talentos.duplicate()
		salida.talentos_clases = _talentos_clases.duplicate(true)
		if not _aprendidas_en_pausa.is_empty():
			salida.reversible_clase = _aprendidas_en_pausa.back()
		if campana_extendida and zona < 11:
			salida.puntos_por_zona = HabClases.PUNTOS_POR_ZONA
		var con_vis: Array = descubrimiento.conocidas.duplicate()
		if despliegue.hito >= Despliegue.Hito.EXPLORADORA and "exploradora" not in con_vis:
			con_vis.append("exploradora")
		salida.clases_conocidas = con_vis
		var eq_vis := {}
		for cl_v in EqD02.CLASES:
			eq_vis[cl_v] = {
				"piezas": armamento.compradas(cl_v).duplicate(),
				"rama": str(armamento.rama_activa.get(cl_v, "")),
				"combo": armamento.combo_activo(cl_v),
				"definitivo": armamento.aspecto_definitivo(cl_v),
			}
		salida.equipo_visual = eq_vis
		salida.puntos = _puntos()
		salida.veterania = veterania
		salida.base = base.duplicate()
		salida.obras = obras.duplicate()
		salida.reparaciones = _reparaciones
		if campana_extendida:
			salida.merge(_condiciones_reparacion())
			if en_marcha() and not _duelo and _bajas * 5 >= _datos.ola.cantidad * 4:
				salida.prevision = prever_duelo()
		salida.max_vida = _datos.aliado.vida
		salida.arma = _arma_voluntario().duplicate()
		if "esquirlas" in _talentos: salida.arma.perforacion=salida.arma.get("perforacion",0)+1
		var n := _nivel()
		var umbral: int = progreso.umbral(Talentos.METAS[n-1]) if n else 0
		salida.nivel = n+1
		salida.proxima = progreso.umbral(Talentos.METAS[n])-umbral if n<Talentos.METAS.size() else 0
		salida.xp = _experiencia+_dano_util-umbral
		salida.poder = Talentos.gastados(_talentos)
		salida.reversible = _reversible()
	if _datos.has("lider"): salida.aserradero = true
	if not _parte.is_empty(): salida.parte = _parte.duplicate(true)
	if _datos.ola.has("fases"):
		salida.fase = _datos.ola.fases[_fase].nombre
		salida.duracion = _datos.ola.duracion
	if _duelo:
		salida.duelo = _duelo.instantanea()
		if campana_extendida:
			salida.duelo.doble = _duelo.indice >= 0 and _duelo.ataques[_duelo.indice].get("doble", false)
			salida.duelo.etapa = clampi(3 * _duelo.indice / _duelo.ataques.size(), 0, 2)
		salida.fase = _duelo.jefe.nombre
	salida.defensores = _defensores.duplicate(true)
	salida.mejorada = _mejorada
	salida.dano = _dano_util
	salida.enemigos = _enemigos.duplicate(true)
	salida.balas = _balas.duplicate(true)
	if not _tramos.is_empty():
		salida.tramos = _tramos.duplicate()
		salida.resistencia = _datos.muro.resistencia
		salida.frente = _datos.muro.frente.duplicate()
		salida.ultimo_golpe = _ultimo_golpe
	return salida

func extraer_eventos() -> Array[Dictionary]:
	# Se entrega el lote completo incluso si un fotograma contiene varios pasos.
	var lote := _eventos
	_eventos = []
	return lote

# --- Integración D02–D06 dentro de la campaña jugable ---

func _clases_desplegadas() -> Array:
	var out := []
	for d in _defensores:
		if int(d.vida) > 0:
			out.append(str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario")))
	return out

func sincronizar_ejercito() -> void:
	if not _expedicion:
		return
	var vis := visitar()
	for z_i in range(1, vis + 1):
		maestria.registrar_liberacion(z_i)
	if despliegue.hito >= Despliegue.Hito.EXPLORADORA and not descubrimiento.es_conocida("exploradora"):
		descubrimiento.conocidas.append("exploradora")

func componentes_campana() -> int:
	sincronizar_ejercito()
	var base_c := _campana()
	# El saldo histórico de C01 ya descuenta la Exploradora. Maestría usa importes brutos.
	var ganados_campana := int(base_c.componentes) + int(base_c.descubierta)
	var gasto_clases := descubrimiento.componentes_gastados()
	var gasto_tec := maestria.componentes_gastados(0)
	var gasto_est := constelacion.componentes_gastados()
	var gasto_camp := campamento.componentes_gastados()
	return maxi(0, maxi(ganados_campana, maestria.componentes_totales()) - gasto_clases - gasto_tec - gasto_est - gasto_camp)

func construir_obra_campamento(id: String) -> Dictionary:
	if not _expedicion:
		return {"ok": false, "motivo": "Solo disponible en campaña"}
	var r := campamento.construir_obra(id, componentes_campana(), era_efectiva())
	if bool(r.ok):
		_ejercito_activo = true
	return r

func desbloquear_doctrina_campamento(id: String) -> Dictionary:
	if not _expedicion:
		return {"ok": false, "motivo": "Solo disponible en campaña"}
	if id in campamento.doctrinas:
		campamento.elegir_doctrina(id)
		_ejercito_activo = true
		return {"ok": true, "motivo": "Equipada gratis"}
	var r := campamento.desbloquear_doctrina(id, componentes_campana())
	if bool(r.ok):
		_ejercito_activo = true
	return r

func meritos_campana() -> int:
	sincronizar_ejercito()
	var base_c := _campana()
	var ganados: int = maxi(int(base_c.get("meritos", 0)), maestria.meritos_totales())
	return maxi(0, ganados - maestria.meritos_gastados() - constelacion.meritos_gastados())

func encender_estrella_campana(id: String) -> Dictionary:
	if not _expedicion:
		return {"ok": false, "motivo": "Solo disponible en campaña"}
	var r := constelacion.comprar(id, meritos_campana(), componentes_campana())
	if bool(r.ok):
		_ejercito_activo = true
	return r

func reiniciar_estrellas_campana() -> Dictionary:
	if not _expedicion:
		return {"devueltas": 0, "meritos": 0, "componentes": 0}
	var r := constelacion.reembolsar_todo()
	if int(r.devueltas) > 0:
		_ejercito_activo = true
	return r

func _procesar_quemaduras() -> void:
	for z in _enemigos.duplicate():
		if int(z.get("fuego_pasos", 0)) <= 0 or int(z.vida) <= 0:
			continue
		z.fuego_pasos = int(z.fuego_pasos) - 1
		z.fuego_tic = int(z.get("fuego_tic", 30)) - 1
		if int(z.fuego_tic) > 0:
			continue
		z.fuego_tic = 30
		var minimo := _duelo.minimo() if zona and _duelo and z.has("lider") else 0
		var ef := mini(maxi(0, int(z.vida) - minimo), int(z.get("fuego_dano", 1)))
		if ef <= 0:
			continue
		z.vida = int(z.vida) - ef
		_dano_util += ef
		var tid: int = int(z.get("fuego_tirador", 1))
		if tid >= 1 and tid <= _defensores.size():
			_defensores[tid - 1].dano += ef
			_detalle[tid - 1]["lider" if z.has("lider") else "horda"].dano += ef
		if int(z.vida) == 0:
			if z.has("lider"):
				if tid >= 1 and tid <= _detalle.size(): _detalle[tid - 1].lider.bajas += 1
				_enemigos.erase(z)
				_anotar("abatido", z.id, z.distancia)
			else:
				if tid >= 1 and tid <= _detalle.size():
					_detalle[tid - 1].horda.bajas += 1
				_premiar_baja(z)

func _procesar_automatizacion_campana() -> void:
	if automatizacion.pausado() or not en_marcha() or _vida <= 0:
		return
	if automatizacion.encargos.is_empty() and not automatizacion.auto_reclutar.values().has(true):
		return
	var reclutas_map := {}
	var topes := {}
	for c in EqD02.CLASES:
		reclutas_map[c] = 0
		topes[c] = tope_clase_campana(c)
	for d in _defensores:
		var cl: String = str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario"))
		reclutas_map[cl] = int(reclutas_map.get(cl, 0)) + 1
	# 1. Encargos pendientes (solo monedas)
	var bonos := constelacion.bonos()
	var estado_auto := {"monedas": _saldo, "ronda": zona + 1, "paso": _paso, "reclutas": reclutas_map,
		"en_descanso": _descanso, "topes": topes, "descuento_recluta": bonos.recluta_desc_pct,
		"descuento_equipo": bonos.equipo_desc_pct}
	var indice_compra := automatizacion.historial_compras.size()
	var res := automatizacion.procesar(estado_auto, armamento, descubrimiento)
	if int(res.compras) > 0:
		_saldo = int(estado_auto.monedas)
		for i in range(indice_compra, automatizacion.historial_compras.size()):
			var compra: Dictionary = automatizacion.historial_compras[i]
			if compra.tipo == "recluta":
				_incorporar_clase_campana(compra.clase)
			elif compra.tipo == "pieza":
				_equipar_pieza(compra.clase, compra.id)

func _incorporar_clase_campana(clase: String) -> void:
	if clase == "voluntario":
		if voluntarios() < 2:
			_incorporar()
		return
	if clase == "exploradora":
		if not _defensores.any(func(d): return d.get("exploradora", false)):
			_exploradora()
		return
	# Clases avanzadas (cazador, soldado, francotiradora, comando) como refuerzo táctico del pelotón
	var idx := EqD02.CLASES.find(clase)
	if idx < 0:
		return
	var Cl := preload("res://datos/clases.gd")
	_incorporar()
	var d: Dictionary = _defensores.back()
	d.clase = clase
	d.exploradora = (clase == "exploradora")
	d.vida = _vida_maxima_defensor(d)
	d.arma = {"dano": Cl.DANOS[idx], "intervalo": Cl.PASOS[idx], "avance": 48, "perforacion": 1 if idx in [3, 4] else 0}
	d.prioridad = (idx in [1, 4])

func saldo_equipo() -> int:
	return _saldo - int(_datos.aliado.coste) if preparando() else _saldo

func comprar_pieza_campana(clase: String, pieza: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return false
	var disponible := saldo_equipo()
	var r := armamento.comprar_pieza(clase, pieza, disponible, zona + 1, int(constelacion.bonos().equipo_desc_pct))
	if not r.ok:
		return false
	_saldo -= int(r.coste)
	_ejercito_activo = true
	_equipar_pieza(clase, pieza)
	return true

func _equipar_pieza(clase: String, pieza: String) -> void:
	if clase == "voluntario" and pieza == "arma1":
		_mejorada = true
	var pv_extra: int = int(EqD02.KITS[clase][pieza].get("pv", 0))
	if pv_extra > 0:
		for d in _defensores:
			var cl: String = str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario"))
			if cl == clase and int(d.vida) > 0:
				d.vida = int(d.vida) + pv_extra

func elegir_rama_campana(clase: String, rama: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return false
	if not armamento.elegir_rama(clase, rama):
		return false
	_ejercito_activo = true
	automatizacion.al_cambiar_rama(clase, rama)
	return true

func comprar_espec_campana(clase: String, nodo: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return false
	var r := armamento.comprar_especialidad(clase, nodo, saldo_equipo())
	if not r.ok:
		return false
	_saldo -= int(r.coste)
	_ejercito_activo = true
	return true

func comprar_veterania_campana(clase: String, rama_id: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return false
	sincronizar_ejercito()
	var ronda_max := maxi(zona + 1, visitar() + 1)
	var actual := maestria.nivel_veterania(clase, rama_id)
	if actual >= 4 or not maestria.veterania_descubierta(clase, actual, ronda_max):
		return false
	var coste := preload("res://datos/veterania.gd").coste_nivel(actual)
	if meritos_campana() < coste:
		return false
	maestria.veterania[clase][rama_id] = actual + 1
	_ejercito_activo = true
	return true

func investigar_tec_campana(id: String) -> bool:
	if not _expedicion:
		return false
	sincronizar_ejercito()
	const Tec := preload("res://datos/tecnologia.gd")
	if not Tec.NODOS.has(id) or id in maestria.tecnologias:
		return false
	var nodo: Dictionary = Tec.NODOS[id]
	if not maestria.rama_tecnologia_abierta(str(nodo.rama)) or not Tec.tiene_requisitos(id, maestria.tecnologias):
		return false
	if componentes_campana() < int(nodo.coste):
		return false
	maestria.tecnologias.append(id)
	if nodo.get("tipo", "") == "doctrina" and maestria.doctrina_activa.is_empty():
		maestria.doctrina_activa = str(nodo.doctrina)
	_ejercito_activo = true
	return true

func elegir_doctrina_campana(doc_id: String) -> bool:
	if not _expedicion:
		return false
	if not maestria.elegir_doctrina(doc_id):
		return false
	_ejercito_activo = true
	return true

func descubrir_clase_campana() -> Dictionary:
	if not _expedicion:
		return {"ok": false}
	sincronizar_ejercito()
	var disp := componentes_campana()
	var r := descubrimiento.descubrir_siguiente(disp, _paso)
	if not r.ok:
		return r
	_ejercito_activo = true
	if str(r.clase) == "exploradora" and despliegue.hito < Despliegue.Hito.EXPLORADORA:
		despliegue.hito = Despliegue.Hito.EXPLORADORA
	return r

func tope_clase_campana(clase: String) -> int:
	return 2 if clase == "voluntario" else 1

func desplegados_clase(clase: String) -> int:
	var cant := 0
	for d in _defensores:
		if int(d.vida) > 0 and str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario")) == clase:
			cant += 1
	return cant

const COSTES_PRUEBA_LIBRE := {
	"voluntario": 31, "exploradora": 80, "cazador": 120,
	"soldado": 160, "francotiradora": 220, "comando": 280,
}

func estado_recluta_clase(clase: String) -> Dictionary:
	var ronda_act := zona + 1
	var r_min: int = 1 if prueba_libre else int(DescD04.RONDAS_RECLUTA.get(clase, 1))
	var cant := desplegados_clase(clase)
	var tope := tope_clase_campana(clase)
	var puestos := 0
	for d in _defensores:
		if str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario")) == clase:
			puestos += 1
	var coste := AutoD04.precio_recluta(clase, puestos, int(constelacion.bonos().recluta_desc_pct))
	if prueba_libre:
		coste = int(COSTES_PRUEBA_LIBRE.get(clase, 100))
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Clase bloqueada"}
	if preparing_or_ended():
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Disponible al iniciar combate"}
	if cant >= tope:
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Al tope (%d/%d)" % [cant, tope]}
	if puestos >= tope:
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Baja · próxima zona"}
	if ronda_act < r_min:
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Disponible en Ronda %d" % r_min}
	if _saldo < coste:
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Faltan %d m" % (coste - _saldo)}
	return {"puede": true, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Reclutar · %d m" % coste}

func preparing_or_ended() -> bool:
	return not en_marcha()

func reclutar_clase_campana(clase: String, desde_ui: bool = false) -> bool:
	if not _expedicion:
		return false
	if desde_ui:
		if descubrimiento.bloqueado_por_doble_clic_ui(clase):
			return false
	else:
		if descubrimiento.bloqueado_por_doble_clic(clase, _paso):
			return false
	var info := estado_recluta_clase(clase)
	if not bool(info.puede):
		return false
	if clase == "voluntario" and voluntarios() == 1 and int(info.coste) == int(_datos.aliado.refuerzo):
		return invertir("refuerzo")
	_saldo -= int(info.coste)
	_ejercito_activo = true
	_incorporar_clase_campana(clase)
	return true

func siguiente_objetivo() -> Dictionary:
	sincronizar_ejercito()
	var comp := componentes_campana()
	var mer := meritos_campana()
	var sig_c := descubrimiento.siguiente_por_descubrir()
	if not sig_c.is_empty():
		var coste_c: int = int(DescD04.COSTES[sig_c])
		if comp >= coste_c:
			return {
				"titulo": "Nueva clase lista para descubrir",
				"detalle": "Tienes %d comp.: desbloquea la clase 0%d manualmente (coste %d comp.)." % [comp, descubrimiento.conocidas.size() + 1, coste_c],
				"tab": 0,
				"urgente": true,
			}
	for cl in descubrimiento.conocidas:
		var info := estado_recluta_clase(cl)
		if bool(info.puede) and cl != "voluntario":
			return {
				"titulo": "Despliega a %s" % EqD02.NOMBRES[cl],
				"detalle": "Tienes %d monedas: recluta a %s (%d m) aquí o desde la barra Unidades." % [_saldo, EqD02.NOMBRES[cl], int(info.coste)],
				"tab": 0,
				"urgente": true,
			}
	if campana_extendida and zona >= 3 and not (terminada() and zona == 11):
		var disponible := saldo_equipo()
		for cl in descubrimiento.conocidas:
			if not armamento.completo(cl): continue
			var rama: String = armamento.rama_activa[cl]
			var precio := EqD02.coste_especialidad(cl, "rafaga" if rama.is_empty() else rama, "inicio")
			if not rama.is_empty():
				precio = 0
				for id in EqD02.ORDEN_ESPEC:
					if armamento.puede_comprar_especialidad(cl, id, disponible):
						precio = EqD02.coste_especialidad(cl, rama, id)
						break
			if precio == 0 or disponible < precio: continue
			return {
				"titulo": ("Especializa a tu %s" if rama.is_empty() else "Potencia a tu %s") % EqD02.NOMBRES[cl],
				"detalle": "Ver Equipo · Elige una mejora desde %d monedas." % precio,
				"clase_equipo": cl, "tab": 1, "urgente": true,
			}
	for obra_id in MejCamp.OBRAS_ORDEN:
		if bool(campamento.puede_construir_obra(obra_id, comp, era_efectiva()).ok):
			return {
				"titulo": "Mejora el Campamento con Componentes",
				"detalle": "Tienes %d comp.: construye %s en 3 · Campamento." % [comp, str(MejCamp.OBRAS[obra_id].nombre)],
				"tab": 2,
				"urgente": true,
			}
	if mer > 0:
		return {
			"titulo": "Méritos listos para la Gran Constelación",
			"detalle": ("Tienes 1 mérito permanente. Enciende estrellas en el Telescopio del Campamento." if mer == 1 else "Tienes %d méritos permanentes. Enciende estrellas en el Telescopio del Campamento." % mer),
			"tab": 2,
			"urgente": true,
		}
	if not sig_c.is_empty():
		var coste_c2: int = int(DescD04.COSTES[sig_c])
		var falta_c := maxi(1, coste_c2 - comp)
		return {
			"titulo": "Siguiente meta: descubrir clase 0%d" % (descubrimiento.conocidas.size() + 1),
			"detalle": "Necesitas %d comp. más (%d/%d). Los Componentes se ganan al liberar zonas." % [falta_c, comp, coste_c2],
			"tab": 0,
			"urgente": false,
		}
	return {
		"titulo": "Mejora tu pelotón y campamento",
		"detalle": "Usa Monedas en Equipo, Componentes en Campamento y Méritos en la Constelación.",
		"tab": 1,
		"urgente": false,
	}

func fijar_auto_campana(clase: String, activo: bool) -> bool:
	if not _expedicion:
		return false
	var ok := automatizacion.fijar_auto_reclutar(clase, activo, descubrimiento)
	if ok:
		_ejercito_activo = true
	return ok

func era_por_region() -> int:
	if not campana_extendida and not _ejercito_activo:
		return 0
	var lib := maxi(visitar(), maestria.zonas_liberadas)
	if lib >= 9: return 3
	if lib >= 6: return 2
	if lib >= 3: return 1
	return 0

func era_efectiva() -> int:
	if era_ensayo >= 0:
		return clampi(era_ensayo, 0, 3)
	return maxi(era_por_region(), campamento.nivel_era())

func lugares_reconstruidos() -> int:
	if era_ensayo >= 0:
		return [0, 7, 13, 24][clampi(era_ensayo, 0, 3)]
	var lug_m := mundo.lugares_reconstruidos()
	var era_c := era_efectiva()
	if era_c > 0:
		return maxi(lug_m, [0, 7, 13, 24][era_c])
	# Cada zona liberada aporta 2 lugares cuando aún no se construyeron mejoras de Era con Componentes
	var lib := maxi(visitar(), maestria.zonas_liberadas)
	if lib <= 0:
		return lug_m
	if lib >= 12:
		return 24
	return maxi(lug_m, mini(24, lib * 2 - 1 + int(progreso.taller or progreso.recogido)))

func desglose_muro() -> Dictionary:
	var era := era_efectiva()
	var base_era := _resistencia_inicial if (era == 0 and _resistencia_inicial > 0) else int(MandoD06.ERAS[era].resistencia_base)
	var estrellas := constelacion.bonos()
	var obras_camp := campamento.bonos()
	var pasivas := mundo.bonos_pasivas()
	var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1)
	var bono_plano := (3 if "estacas" in base else 0) + int(obras_camp.muro_pv) + int(bonos.muro_pv)
	var bono_pct := int(estrellas.muro_pct) + int(pasivas.muro_pct)
	var tras_pct := roundi((base_era + bono_plano) * (100 + bono_pct) / 100.0)
	var bono_habilidades := 0
	for id in _talentos:
		if Talentos.EFECTOS.has(id):
			bono_habilidades += int(Talentos.EFECTOS[id][4])
	for cl in _talentos_clases:
		for id in _talentos_clases[cl]:
			var nodo := HabClases.ficha_nodo(cl, id)
			bono_habilidades += int(nodo.get("efecto", {}).get("muro_pv", 0))
	var pv_proxima_ronda := tras_pct + bono_habilidades
	var en_combate := _paso > 0 and _estado == MARCHA and not _descanso
	var pv_actual := int(_datos.muro.resistencia) if (en_combate and _datos.has("muro")) else pv_proxima_ronda
	var dano_actual := 0
	var brechas := 0
	if en_combate:
		for pv in _tramos:
			var v := int(pv)
			dano_actual += maxi(0, pv_actual - v)
			if v <= 0:
				brechas += 1
	return {
		"era": era,
		"base_era": base_era,
		"bono_plano": bono_plano,
		"bono_pct": bono_pct,
		"bono_habilidades": bono_habilidades,
		"bono_total": pv_actual - base_era,
		"pv_proxima_ronda": pv_proxima_ronda,
		"pv_actual": pv_actual,
		"en_combate": en_combate,
		"dano_actual": dano_actual,
		"brechas": brechas,
	}

func aplicar_bonos_inicio_ronda() -> void:
	if not _expedicion or _paso != 0:
		return
	var estrellas := constelacion.bonos()
	var obras_camp := campamento.bonos()
	var pasivas := mundo.bonos_pasivas()
	var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1)
	# Un punto ya concedido no puede desaparecer al redistribuir estrellas en una pausa.
	_puntos_iniciales = maxi(_puntos_iniciales, int(estrellas.puntos_ini))
	if zona == 0 and not _capital_aplicado:
		_saldo += int(estrellas.monedas_ini) + int(obras_camp.monedas_ini) + int(pasivas.monedas_ini) + int(bonos.capital_extra)
		_capital_aplicado = true
	# Recalcular a partir del catálogo impide multiplicar un porcentaje cada vez que se viaja.
	var dm := desglose_muro()
	var resistencia := int(dm.pv_proxima_ronda)
	_datos.muro.resistencia = resistencia
	_tramos.fill(resistencia)

func preparar_zona_mundial(z_idx: int, peloton_demo: bool = false) -> void:
	if not _expedicion:
		return
	campana_extendida = true
	zona = clampi(z_idx, 0, 11)
	_perimetro = Perimetro.new(_azar.seed) if zona == 11 else null
	if zona > 0:
		_datos.ola = Region.oleada(zona)
		_datos.lider = Region.lider_de_zona(zona)
	_paso = 0
	_dano_util = 0
	_reparaciones = 0
	_ultimo_golpe = -1
	_bajas = 0
	_salidos = 0
	_disparos = 0
	_duelo = null
	_parte = {}
	_evento_tipo = ""
	_evento_fin = -1
	_evento_dur = 0
	_evento_proximo = 120
	_evento_idx = 0
	_descanso = false
	_estado = MARCHA
	_proxima_entrada = 1
	for lista in [_defensores, _detalle, _compras, _enemigos, _balas, _eventos]:
		lista.clear()
	_ejemplo = {}
	_heridos = {}
	var r_idx: int = int(Mundo.zona_info(zona).region)
	if peloton_demo:
		era_ensayo = r_idx
		var res_r: int = int(MandoD06.ERAS[r_idx].resistencia_base)
		_datos.muro.resistencia = res_r
	_configurar_tramos_zona(zona)
	if peloton_demo:
		descubrimiento.conocidas = EqD02.CLASES.duplicate()
		_mejorada = true
		_incorporar()
		_defensores[0].clase = "voluntario"
		var extra_clases: Array[String] = []
		if r_idx >= 0 and zona >= 1: extra_clases.append("exploradora")
		if r_idx >= 1: extra_clases.append_array(["cazador", "soldado"])
		if r_idx >= 2: extra_clases.append("francotiradora")
		if r_idx >= 3: extra_clases.append("comando")
		for cl in extra_clases:
			_incorporar_clase_campana(cl)
		# Escalar vida/daño del pelotón de muestra al nivel natural de cada región para que el combate sea disfrutable
		var mult_r := 1.0 + float(r_idx) * 0.55
		for d in _defensores:
			d.vida = int(round(float(d.vida) * (1.0 + float(r_idx) * 0.8)))
			if d.has("arma"):
				d.arma = d.arma.duplicate()
				d.arma.dano = int(round(float(d.arma.dano) * mult_r))
		_saldo = 120 + r_idx * 180
		_experiencia = 66 * (r_idx + 1)
		_ejercito_activo = true
	else:
		_incorporar()
		_defensores[0].clase = "voluntario"
	aplicar_bonos_inicio_ronda()
	# En Pueblos/Ciudades/Metrópolis desplegar inmediatamente la primera oleada corriendo por todos los carriles
	if zona >= 3:
		var ini_n := 14 if zona < 6 else (24 if zona < 9 else 38)
		var ola_z: Dictionary = _datos.ola
		var escala_hp := 1.0 + float(zona - 2) * 0.42
		for ki in ini_n:
			if _salidos >= int(ola_z.cantidad):
				break
			_salidos += 1
			var tr_k: int = ki % maxi(1, _tramos.size())
			var dist_k: int = 720 + floori(float(ki) / float(maxi(1, _tramos.size()))) * 78 + _azar.randi_range(-24, 24)
			var tipo_k := Region.tipo_enemigo(ola_z, _salidos)
			var vida_k := int(round((14.0 + float(zona) * 3.5) * escala_hp))
			var ficha_k := {"vida": vida_k, "avance": 4 + int(zona >= 9), "golpe": 3, "intervalo": 60, "monedas": 1}
			var zk := {
				"id": _salidos, "distancia": dist_k, "origen": 1240,
				"vida": vida_k, "vida_max": vida_k, "ataque": 0,
				"tramo": tr_k, "anterior": dist_k, "golpe": -1000, "objetivo": "",
				"tipo": ficha_k,
			}
			if tipo_k == "corredor":
				zk.corredor = true
				zk.vida = int(round((12.0 + float(zona) * 2.5) * escala_hp))
				zk.vida_max = zk.vida
				zk.tipo = {"vida": zk.vida, "avance": 8 + int(zona >= 9), "golpe": 3, "intervalo": 48, "monedas": 1}
			elif tipo_k == "blindado":
				zk.blindado = true
				zk.vida = int(round((38.0 + float(zona - 2) * 9.0) * escala_hp))
				zk.vida_max = zk.vida
				zk.tipo = {"vida": zk.vida, "avance": 4, "golpe": 5, "intervalo": 84, "monedas": 2}
			elif tipo_k == "mutante":
				zk.mutante = true
				zk.vida = int(round((84.0 + float(zona - 5) * 18.0) * escala_hp))
				zk.vida_max = zk.vida
				zk.tipo = {"vida": zk.vida, "avance": 3, "golpe": 8, "intervalo": 96, "monedas": 3}
			else:
				Anatomia.iniciar(zk)
			_enemigos.append(zk)

func fijar_era_ensayo(nivel: int) -> void:
	era_ensayo = clampi(nivel, 0, 3)
	var era := MandoD06.era_por_lugares(lugares_reconstruidos())
	var nueva_res := int(era.resistencia_base)
	var prev_res := maxi(1, int(_datos.muro.resistencia))
	_datos.muro.resistencia = nueva_res
	for i in _tramos.size():
		if _tramos[i] > 0:
			_tramos[i] = clampi(int(round(float(_tramos[i]) * float(nueva_res) / float(prev_res))), 1, nueva_res)

func fijar_espec_ensayo(rama: String) -> void:
	espec_ensayo = rama
	for cl in EqD02.CLASES:
		if rama.is_empty():
			armamento.rama_activa[cl] = ""
		else:
			for pz in EqD02.PIEZAS:
				if pz not in armamento.compradas(cl):
					armamento.piezas[cl].append(pz)
			armamento.elegir_rama(cl, rama)
			if "inicio" not in armamento.espec[cl][rama]:
				armamento.espec[cl][rama].append("inicio")
	_ejercito_activo = true

func preparar_prueba_1000() -> void:
	if not _expedicion:
		return
	if preparando():
		reclutar()
	prueba_libre = true
	modo_ensayo = "libre"
	descubrimiento.conocidas = EqD02.CLASES.duplicate()
	_defensores.clear()
	_detalle.clear()
	_enemigos.clear()
	_balas.clear()
	_duelo = null
	_incorporar()
	_defensores[0].clase = "voluntario"
	_saldo = 1000
	_experiencia = maxi(_experiencia, 66)
	_descanso = false
	_parte.clear()
	_estado = MARCHA
	_proxima_entrada = _paso + 15
	_ejercito_activo = true

func probar_clase_sola(clase: String) -> void:
	if not _expedicion or clase not in EqD02.CLASES:
		return
	if preparando():
		reclutar()
	modo_ensayo = "solo"
	clase_ensayo = clase
	descubrimiento.conocidas = EqD02.CLASES.duplicate()
	_defensores.clear()
	_detalle.clear()
	_balas.clear()
	_enemigos.clear()
	_duelo = null
	_descanso = false
	_parte.clear()
	_estado = MARCHA
	_proxima_entrada = _paso + 12
	if era_ensayo >= 0:
		fijar_era_ensayo(era_ensayo)
	_tramos.fill(_datos.muro.resistencia)
	if clase == "voluntario":
		_incorporar()
		_defensores[0].clase = "voluntario"
	else:
		_incorporar_clase_campana(clase)
	_ejercito_activo = true

func desplegar_peloton_ensayo() -> void:
	if not _expedicion:
		return
	if preparando():
		reclutar()
	modo_ensayo = "asedio6"
	clase_ensayo = "voluntario"
	descubrimiento.conocidas = EqD02.CLASES.duplicate()
	_defensores.clear()
	_detalle.clear()
	_balas.clear()
	_enemigos.clear()
	_duelo = null
	_descanso = false
	_parte.clear()
	_estado = MARCHA
	_proxima_entrada = _paso + 8
	if era_ensayo < 0:
		era_ensayo = 2
	fijar_era_ensayo(era_ensayo)
	_tramos.fill(_datos.muro.resistencia)
	_incorporar()
	_defensores[0].clase = "voluntario"
	for cl in ["exploradora", "cazador", "soldado", "francotiradora", "comando"]:
		_incorporar_clase_campana(cl)
	# Dar a los 6 un ritmo y daño base equilibrados para el Asedio (con opción de activar Ráfaga/Perforante/Napalm)
	_mejorada = true
	if not espec_ensayo.is_empty():
		fijar_espec_ensayo(espec_ensayo)
	_ejercito_activo = true

func estado_ejercito() -> Dictionary:
	sincronizar_ejercito()
	var lugares := lugares_reconstruidos()
	var pts_rango := maestria.puntos_rango()
	var era: Dictionary = MandoD06.ERAS[era_efectiva()].duplicate(true)
	var rango := MandoD06.rango_por_puntos(pts_rango)
	var fort := MandoD06.estado_fortificacion(lugares, _tramos, _datos.muro.resistencia if _datos.has("muro") else 25)
	var muro_desglose := desglose_muro()
	var reclutas_info := {}
	for cl in descubrimiento.conocidas:
		reclutas_info[cl] = estado_recluta_clase(cl)
	var aviso_n := 0
	var sig_c_n := descubrimiento.siguiente_por_descubrir()
	if not sig_c_n.is_empty() and componentes_campana() >= int(DescD04.COSTES[sig_c_n]):
		aviso_n += 1
	if meritos_campana() > 0:
		aviso_n += 1
	return {
		"activo": _ejercito_activo,
		"monedas": _saldo,
		"componentes": componentes_campana(),
		"meritos": meritos_campana(),
		"ronda": zona + 1,
		"ronda_max": maxi(zona + 1, visitar() + 1),
		"paso": _paso,
		"tranquilo": tranquilo,
		"lugares": lugares,
		"era": era,
		"rango": rango,
		"fortificacion": fort,
		"muro_desglose": muro_desglose,
		"conocidas": descubrimiento.conocidas.duplicate(),
		"descuento_equipo": int(constelacion.bonos().equipo_desc_pct),
		"panel_clases": descubrimiento.vista_panel_clases(),
		"reclutas_info": reclutas_info,
		"siguiente_objetivo": siguiente_objetivo(),
		"pendientes": aviso_n,
		"doctrina_activa": maestria.doctrina_activa,
		"doctrinas": maestria.doctrinas_investigadas(),
		"auto_reclutar": automatizacion.auto_reclutar.duplicate(true),
		"encargos": automatizacion.encargos.duplicate(true),
		"modo_ensayo": modo_ensayo,
		"clase_ensayo": clase_ensayo,
		"espec_ensayo": espec_ensayo,
		"era_ensayo": era_ensayo,
		"carriles": Region.carriles(zona),
		"zona_info": Mundo.zona_info(zona),
		"region_info": Mundo.region_info(zona),
		"mundo": mundo.guardar(),
	}

func guardar_ejercito(pausado_actual: bool) -> Dictionary:
	return {
		"version": 1,
		"activo": _ejercito_activo,
		"tranquilo": tranquilo,
		"pausado": pausado_actual,
		"guardado_unix": int(Time.get_unix_time_from_system()),
		"armamento": armamento.guardar(),
		"maestria": maestria.guardar(),
		"descubrimiento": descubrimiento.guardar(),
		"automatizacion": automatizacion.guardar(),
		"constelacion": constelacion.guardar(),
		"campamento": campamento.guardar(),
		"mundo": mundo.guardar(),
	}

# Las zonas ya liberadas siguen visibles para consultar sus obras y recoger pasivas.
func destino_expedicion() -> int:
	if terminada() and _parte.get("sellado", false): return mini(zona + 1, 11)
	return zona

func siguiente_zona_disponible() -> int:
	for zi in 12:
		if not mundo.zona_liberada(zi):
			return zi
	return 11

func exportar_estado_v6(pausado_actual: bool) -> Dictionary:
	var duelo_snap := {}
	if _duelo != null:
		duelo_snap = {
			"inicio": _duelo.inicio, "edad": _duelo.edad, "indice": _duelo.indice,
			"golpe": _duelo.golpe, "objetivo": _duelo.objetivo, "ultimo": _duelo._ultimo,
			"jefe": _duelo.jefe.duplicate(true),
		}
	return {
		"zona": zona, "paso": _paso, "estado": _estado, "descanso": _descanso,
		# El estado de 64 bits pierde precisión si viaja como número JSON.
		"azar": str(_azar.state),
		"evento": [_evento_tipo, _evento_fin, _evento_dur, _evento_proximo, _evento_idx],
		"furia_hasta": _furia_hasta, "ultimo_aliento": _ultimo_aliento_usado,
		"ejemplo": _ejemplo.duplicate(), "heridos": _heridos.duplicate(true),
		"compras": compras(),
		"saldo": _saldo, "experiencia": _experiencia, "dano_util": _dano_util,
		"centesimas_moneda": _centesimas_moneda, "capital_aplicado": _capital_aplicado,
		"bajas": _bajas, "salidos": _salidos, "disparos": _disparos, "fase": _fase,
		"perimetro": _perimetro.guardar() if _perimetro != null else {},
		"reparaciones": _reparaciones, "proxima_entrada": _proxima_entrada,
		"ultimo_golpe": _ultimo_golpe, "faltaron": _faltaron, "mejorada": _mejorada,
		"veterania": veterania, "veterania_inicial": veterania_inicial,
		"record_inicial": record_inicial, "anterior": anterior,
		"resistencia": int(_datos.muro.resistencia) if _datos.has("muro") else 25,
		"vida_base_aliado": int(_datos.aliado.vida),
		"tramos": _tramos.duplicate(),
		"defensores": _defensores.duplicate(true),
		"detalle": _detalle.duplicate(true),
		"enemigos": _enemigos.duplicate(true),
		"balas": _balas.duplicate(true),
		"duelo": duelo_snap,
		"parte": _parte.duplicate(true),
		"talentos": _talentos.duplicate(true),
		"talentos_clases": _talentos_clases.duplicate(true),
		"puntos_iniciales": _puntos_iniciales, "reversibles": _aprendidas_en_pausa.duplicate(),
		"base": base.duplicate(true),
		"obras": obras.duplicate(true),
		"despliegue": {
			"inicial": despliegue.inicial, "hito": despliegue.hito,
			"reserva": despliegue.reserva.duplicate(true), "acciones": despliegue.acciones.duplicate(true),
		},
		"progreso": progreso.inicio(),
		"recogido": progreso.recogido,
		"ejercito": guardar_ejercito(pausado_actual),
	}

func importar_estado_v6(s: Variant) -> bool:
	if not _expedicion or not s is Dictionary:
		return false
	if not HabClases.validar_guardado(s.get("talentos_clases", {})):
		return false
	if not s.get("talentos", []) is Array:
		return false
	var validados := []
	for id in s.get("talentos", []):
		if not id is String or not Talentos.disponible(id, validados):
			return false
		validados.append(id)
	var z_i := int(s.get("zona", -1))
	if z_i < 0 or z_i > 11:
		return false
	campana_extendida = true
	zona = z_i
	if zona > 0:
		_datos.ola = Region.oleada(zona)
		_datos.lider = Region.lider_de_zona(zona)
	_configurar_tramos_zona(zona)
	if _datos.has("muro"):
		_datos.muro.resistencia = maxi(1, int(s.get("resistencia", _datos.muro.resistencia)))
	_datos.aliado.vida = maxi(1, int(s.get("vida_base_aliado", _datos.aliado.vida)))
	if s.has("azar"):
		_azar.state = int(s.azar)
	var evento: Array = s.get("evento", ["", -1, 0, 180, 0])
	if evento.size() != 5: return false
	_evento_tipo = str(evento[0])
	_evento_fin = int(evento[1])
	_evento_dur = int(evento[2])
	_evento_proximo = int(evento[3])
	_evento_idx = int(evento[4])
	_furia_hasta = int(s.get("furia_hasta", -1))
	_ultimo_aliento_usado = bool(s.get("ultimo_aliento", false))
	_ejemplo = s.get("ejemplo", {}).duplicate()
	_compras = s.get("compras", []).duplicate(true)
	for enemigo in s.get("heridos", {}):
		var reparto: Dictionary = s.heridos[enemigo]
		_heridos[int(enemigo)] = {}
		for tirador in reparto:
			_heridos[int(enemigo)][int(tirador)] = int(reparto[tirador])
	_paso = int(s.get("paso", 0))
	_estado = str(s.get("estado", PREPARACION))
	_descanso = bool(s.get("descanso", false))
	_saldo = int(s.get("saldo", 0))
	_centesimas_moneda = clampi(int(s.get("centesimas_moneda", 0)), 0, 99)
	_capital_aplicado = bool(s.get("capital_aplicado", true))
	_experiencia = int(s.get("experiencia", 0))
	_dano_util = int(s.get("dano_util", 0))
	_bajas = int(s.get("bajas", 0))
	_salidos = int(s.get("salidos", 0))
	_disparos = int(s.get("disparos", 0))
	_fase = int(s.get("fase", 0))
	_reparaciones = int(s.get("reparaciones", 0))
	_proxima_entrada = int(s.get("proxima_entrada", 1))
	_ultimo_golpe = int(s.get("ultimo_golpe", -1))
	_faltaron = int(s.get("faltaron", 0))
	_mejorada = bool(s.get("mejorada", false))
	veterania = int(s.get("veterania", 0))
	veterania_inicial = int(s.get("veterania_inicial", 0))
	record_inicial = int(s.get("record_inicial", 0))
	anterior = bool(s.get("anterior", false))
	_tramos.clear()
	for tv in s.get("tramos", []):
		_tramos.append(int(tv))
	_defensores.clear()
	for dv in s.get("defensores", []):
		if dv is Dictionary:
			_defensores.append(dv.duplicate(true))
	_detalle = Array(s.get("detalle", [])).duplicate(true)
	_enemigos.clear()
	for ev in s.get("enemigos", []):
		if ev is Dictionary:
			_enemigos.append(ev.duplicate(true))
	_balas.clear()
	for bv in s.get("balas", []):
		if bv is Dictionary:
			_balas.append(bv.duplicate(true))
	var ds: Dictionary = s.get("duelo", {})
	if not ds.is_empty() and _datos.has("lider"):
		_duelo = Duelo.new(_datos.lider, int(ds.get("inicio", _paso)), int(ds.get("jefe", {}).get("id", _datos.ola.cantidad + 1)))
		_duelo.edad = int(ds.get("edad", 0))
		_duelo.indice = int(ds.get("indice", -1))
		_duelo.golpe = int(ds.get("golpe", -1))
		_duelo.objetivo = int(ds.get("objetivo", 0))
		_duelo._ultimo = bool(ds.get("ultimo", false))
		if ds.has("jefe") and ds.jefe is Dictionary:
			_duelo.jefe = ds.jefe.duplicate(true)
			# Reconectar referencia del jefe en _enemigos si ya aterrizó
			for i_e in _enemigos.size():
				if _enemigos[i_e].get("lider", false):
					_enemigos[i_e] = _duelo.jefe
	else:
		_duelo = null
	_parte = Dictionary(s.get("parte", {})).duplicate(true)
	_perimetro = null
	if zona == 11:
		var per = s.get("perimetro", {})
		if not per is Dictionary: return false
		if per.is_empty():
			# Una partida anterior al perímetro termina con sus enemigos
			# originales. No inventar bajas ni reiniciar un duelo en curso.
			_datos.ola.cantidad = 2224
			if not _parte.is_empty():
				_parte.total_escala = _datos.ola.cantidad
				_parte.bajas_escala = _bajas
		else:
			_perimetro = Perimetro.new(_azar.seed)
			if _salidos > _datos.ola.cantidad or not _perimetro.cargar(per, _salidos, _bajas, _enemigos): return false
	# PV y muro ya vienen en la instantánea. Reconstruir únicamente las armas.
	for id in _talentos:
		if Talentos.EFECTOS.has(id):
			_aplicar_bonos_arma(Talentos.EFECTOS[id].map(func(v): return -v))
	_talentos = validados
	for id in _talentos:
		if Talentos.EFECTOS.has(id):
			_aplicar_bonos_arma(Talentos.EFECTOS[id])
	_talentos_clases = Dictionary(s.get("talentos_clases", {})).duplicate(true)
	_aprendidas_en_pausa.assign(s.get("reversibles", []))
	base = Array(s.get("base", [])).duplicate(true)
	obras = Array(s.get("obras", [])).duplicate(true)
	var desp_d: Dictionary = s.get("despliegue", {})
	despliegue.inicial = int(desp_d.get("inicial", 0))
	despliegue.hito = int(desp_d.get("hito", 0))
	despliegue.reserva = Array(desp_d.get("reserva", [])).duplicate(true)
	despliegue.acciones = Array(desp_d.get("acciones", [])).duplicate(true)
	progreso.cargar(s.get("progreso", {}), maxi(record_inicial, zona + 1), 11)
	progreso.recogido = bool(s.get("recogido", false))
	if s.has("ejercito"):
		if not cargar_ejercito(s.ejercito).ok: return false
	_puntos_iniciales = int(s.get("puntos_iniciales", constelacion.bonos().puntos_ini))
	return true

func cargar_ejercito(datos: Variant) -> Dictionary:
	if not datos is Dictionary or int(datos.get("version", 0)) != 1:
		return {"ok": false}
	var a_ok := armamento.cargar(datos.get("armamento"))
	var d_ok := descubrimiento.cargar(datos.get("descubrimiento"))
	var m_ok := maestria.cargar(datos.get("maestria"), descubrimiento.componentes_gastados())
	var au_ok := automatizacion.cargar(datos.get("automatizacion"), armamento, descubrimiento)
	if not (a_ok and d_ok and m_ok and au_ok):
		return {"ok": false}
	if datos.has("constelacion"):
		constelacion.cargar(datos.get("constelacion"))
	else:
		constelacion.reiniciar()
	if datos.has("campamento"):
		campamento.cargar(datos.get("campamento"))
	else:
		campamento.reiniciar()
	if datos.has("mundo"):
		mundo.cargar(datos.get("mundo"))
	else:
		mundo.reiniciar()
	_ejercito_activo = bool(datos.get("activo", false))
	tranquilo = bool(datos.get("tranquilo", false))
	return {
		"ok": true,
		"pausado": bool(datos.get("pausado", true)),
		"guardado_unix": int(datos.get("guardado_unix", 0)),
	}

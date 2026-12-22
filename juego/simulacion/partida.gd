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
var _defensores: Array[Dictionary] = []
var _mejorada := false
var _compras: Array = []
const Talentos := preload("res://datos/voluntario.gd")
var veterania := 0
var _talentos: Array = []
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
var progreso:=preload("res://simulacion/progreso.gd").new()
var armamento := ArmaD02.new()
var maestria := MaestriaD03.new()
var descubrimiento := DescD04.new()
var automatizacion := AutoD04.new()
var _ejercito_activo := false
var era_ensayo := -1
var modo_ensayo := ""          # "", "solo", "asedio6"
var espec_ensayo := ""         # "", "rafaga", "perforante", "napalm"
var clase_ensayo := "voluntario"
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
	d.vida=24
	d.arma=Region.E.RIFLE
	d.prioridad=true
	_anotar("recluta",d.id,0)

func voluntarios() -> int:
	var n := 0
	for d in _defensores:
		if str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario")) == "voluntario":
			n += 1
	return n

func siguiente() -> bool:
	if not _expedicion or not _descanso or zona>=2 or not _parte.get("sellado",false): return false
	previas.append(registro())
	veterania+=_parte.premio
	zona+=1
	_datos.ola=Region.oleada(zona)
	_datos.lider=Region.GIGANTE if zona==1 else Region.LENADOR
	_proxima_entrada=1
	_experiencia+=_dano_util
	_paso=0
	_dano_util=0
	_reparaciones=0
	_ultimo_golpe=-1
	_bajas=0
	_salidos=0
	_disparos=0
	_duelo=null
	_parte={}
	_descanso=false
	_estado=MARCHA
	# Los puestos vacíos vuelven a estar disponibles. Los caídos no se trasladan.
	var vivos:=0
	for d in _defensores:
		if d.vida>0 and not d.has("exploradora"): vivos+=1
	for lista in [_defensores,_detalle,_compras,_enemigos,_balas,_eventos,despliegue.acciones]: lista.clear()
	_ejemplo={}
	_heridos={}
	_tramos.fill(_datos.muro.resistencia)
	for i in vivos:
		_incorporar()
		_defensores[i].siguiente=1+i*floori(float((_datos.mejora if _mejorada else _datos.arma).intervalo)/2.)
	if not despliegue.reserva.is_empty(): _exploradora()
	return true

func visitar() -> int:
	return maxi(maxi(record_inicial,int(despliegue.inicial>0)),zona+int(_parte.get("sellado",false)))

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
	if zona or record_inicial>1:
		c.primera=liberadas>antes
		c.componentes=liberadas-int(c.descubierta)
		c.meritos=liberadas*Despliegue.MERITOS
		c.liberadas=liberadas
	var fin:=progreso.siguiente(_parte)
	if fin.derrotas:
		c.componentes+=fin.componentes
		c.meritos+=3*fin.derrotas
		c.derrotas=fin.derrotas
		c.bonos=fin.componentes
		c.meta=[fin.zona,fin.paso]
	if progreso.recogido or progreso.taller: c.taller=true
	if progreso.taller: c.descuento=true
	return c

func alistar(id: String) -> bool:
	if not _expedicion or zona>=2 or not _descanso or not _parte.get("sellado",false): return false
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

func _puntos() -> int:
	var puntos := 1 if "academia" in base or (anterior and veterania_inicial>=3) else 0
	puntos += _nivel()*Talentos.POR_NIVEL
	return puntos-Talentos.gastados(_talentos)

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
		_mejorada = signo>0
		if _mejorada: _anotar("mejora",1,0)
		return
	var bonos: Array = Talentos.EFECTOS[id].map(func(v): return v*signo)
	for arma in [_datos.arma,_datos.mejora]:
		arma.dano += bonos[0]
		arma.intervalo -= bonos[1]
		if bonos[2]:
			arma.perforacion = arma.get("perforacion",0)+bonos[2]
			# La pistola sin mejoras no tiene este campo en el estado original.
			if arma.perforacion==0: arma.erase("perforacion")
	_datos.aliado.vida += bonos[3]
	for d in _defensores:
		if d.vida>0 and not d.has("exploradora"): d.vida += bonos[3]
	_datos.muro.resistencia += bonos[4]
	for i in _tramos.size():
		if _tramos[i]>0: _tramos[i]+=bonos[4]

func _reparar() -> bool:
	if _reparaciones>=3 or _saldo<Talentos.REPARACION or not _tramos.any(func(pv): return pv>0 and pv<_datos.muro.resistencia): return false
	_saldo -= Talentos.REPARACION
	_reparaciones += 1
	for i in _tramos.size():
		if _tramos[i]>0: _tramos[i] = mini(_datos.muro.resistencia,_tramos[i]+(12 if "taller" in base else 8))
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
		for i in _datos.muro.frente.size():
			_tramos.append(_datos.muro.resistencia)
	if _datos.ola.get("reclutar", false):
		_estado = PREPARACION
	else:
		_incorporar()

func estadisticas() -> Array:
	return _detalle.duplicate(true)

func _incorporar() -> void:
	var fila := {"disparos":0, "impactos":0, "dano":0, "bajas":0}
	_detalle.append({"horda":fila, "lider":fila.duplicate()})
	_defensores.append({"id": _defensores.size()+1, "vida": _datos.aliado.vida,
		"siguiente": _paso+1, "disparos": 0, "dano": 0})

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
	if _estado != PREPARACION or _saldo < _datos.aliado.coste:
		return false
	_saldo -= _datos.aliado.coste
	_incorporar()
	_estado = MARCHA
	_anotar("recluta", 1, 0)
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

func _entrada() -> void:
	if _expedicion and not modo_ensayo.is_empty():
		_entrada_ensayo()
		return
	var ola: Dictionary = _datos.ola
	if _salidos >= ola.cantidad or _paso < _proxima_entrada:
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
	if zona and Region.rapido(ola,_salidos):
		var rapido:Dictionary=_enemigos.back()
		rapido.corredor=true
		rapido.vida=Region.E.CORREDOR.vida
		rapido.vida_max=rapido.vida
		rapido.tipo=Region.E.CORREDOR
		_eventos.back().corredor=true

func _entrada_ensayo() -> void:
	if _paso < _proxima_entrada:
		return
	var es_asedio := modo_ensayo == "asedio6"
	var limite_vivos := 42 if es_asedio else 14
	if _enemigos.size() >= limite_vivos:
		_proxima_entrada = _paso + 12
		return
	var grupo := 3 if es_asedio else (3 if clase_ensayo == "comando" else (2 if clase_ensayo == "cazador" else 1))
	var intervalo := 16 if es_asedio else (56 if clase_ensayo == "comando" else (46 if clase_ensayo in ["francotiradora", "cazador"] else 34))
	_proxima_entrada = _paso + intervalo
	for g in grupo:
		_salidos += 1
		var tramo: int = (_salidos + g) % 3
		var lugar: int = _datos.ola.distancia + _azar.randi_range(-60, 70) + g * 28
		var tipo_e := 0 # 0 caminante, 1 corredor, 2 blindado
		if es_asedio:
			var m := _salidos % 6
			tipo_e = 2 if m == 0 else (1 if m in [2, 5] else 0)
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
		var mult_esp := (6.2 if not espec_ensayo.is_empty() else 2.2) if es_asedio else (2.4 if not espec_ensayo.is_empty() else 1.0)
		var vida_e := int(round(96.0 * mult_esp)) if es_asedio else int(round(26.0 * mult_esp))
		var ficha_e: Dictionary = _datos.enemigo.duplicate()
		if tipo_e == 1:
			ficha_e = Region.E.CORREDOR.duplicate()
			vida_e = int(round(68.0 * mult_esp)) if es_asedio else int(round(24.0 * mult_esp))
			ficha_e.avance = 9 if es_asedio else 6
			ficha_e.golpe = 9 if es_asedio else 5
		elif tipo_e == 2:
			vida_e = int(round(220.0 * mult_esp)) if es_asedio else int(round(72.0 * mult_esp))
			ficha_e = {"vida": vida_e, "avance": 4 if es_asedio else 2, "golpe": 16 if es_asedio else 6, "intervalo": 68, "monedas": 4}
		else:
			ficha_e.golpe = 7 if es_asedio else 3
			ficha_e.avance = 5 if es_asedio else 2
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

func _disparar(tirador: Dictionary) -> void:
	if tirador.vida <= 0 or _paso < tirador.siguiente or _enemigos.is_empty(): return
	var arma: Dictionary = tirador.get("arma",_datos.mejora if _mejorada else _datos.arma)
	var clase_t: String = str(tirador.get("clase", "exploradora" if tirador.has("exploradora") else "voluntario"))
	var intervalo_t: int = int(arma.intervalo)
	var dano_t: int = int(arma.dano)
	var perf_extra := 0
	var fuego_d := 0
	var fuego_p := 0
	var rama_t := ""
	var proy_t := 5 if clase_t == "cazador" else 1
	var ignora_blindaje := 100 if clase_t == "francotiradora" else 0
	var ret_pct := 70
	if _expedicion and _ejercito_activo:
		var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1, _duelo != null)
		var ctx := {
			"horda_final": _salidos >= int(float(_datos.ola.cantidad) * 0.8),
			"lider": _duelo != null,
			"carriles": 3 if not modo_ensayo.is_empty() else 1,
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
		intervalo_t = maxi(8, int(round(float(intervalo_t) * mult_cad)))
		perf_extra = int(perf_d02.perforacion)
		fuego_d = int(perf_d02.fuego_dano)
		fuego_p = int(perf_d02.fuego_pasos)
		rama_t = str(perf_d02.rama)
		proy_t = maxi(proy_t, int(perf_d02.proyectiles))
		ignora_blindaje = maxi(ignora_blindaje, int(perf_d02.ignora_blindaje_pct))
		ret_pct = int(perf_d02.retencion_pct)
	_disparos += 1
	tirador.disparos += 1
	_detalle[tirador.id-1]["lider" if _duelo else "horda"].disparos += 1
	# Soldado encadena ráfagas de 3 disparos separados por 7 pasos
	if clase_t == "soldado":
		var en_raf: int = int(tirador.get("rafaga", 0))
		if en_raf <= 0:
			tirador.rafaga = 2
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
		if clase_t == "comando":
			var mejor_g := -1
			for z in _enemigos:
				var cuenta := 0
				for o in _enemigos:
					if abs(int(o.distancia) - int(z.distancia)) <= 190:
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
		var bid := _disparos if pi == 0 else (_disparos * 100 + pi)
		var b_dict := {
			"id": bid, "tirador": tirador.id, "carabina": _mejorada, "distancia": origen, "origen": origen,
			"dano": dano_t, "avance": arma.avance, "restantes": 1+arma.get("perforacion",0)+perf_extra, "tocados": []
		}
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
			b_dict.radio = 195
			b_dict.meta_dist = obj_p.distancia
			b_dict.avance = 22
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
				if abs(int(z.distancia) - centro_d) > radio_g:
					continue
				_impactar_victima(bala, z)
			continue
		while bala.restantes > 0:
			var victima: Dictionary = {}
			for z in _enemigos:
				if bala.has("objetivo") and z.id!=bala.objetivo: continue
				var anterior: int = z.get("anterior", mini(z.origen, z.distancia + _datos.enemigo.avance))
				if anterior < bala.distancia or z.distancia > hasta or z.id in bala.tocados: continue
				if victima.is_empty() or z.distancia < victima.distancia: victima = z
			if victima.is_empty(): break
			bala.tocados.append(victima.id)
			bala.restantes -= 1
			_impactar_victima(bala, victima)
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
		_bajas += 1
		if "socorro" in _talentos and _bajas%10==0:
			for d in _defensores:
				if d.vida>0 and not d.has("exploradora"): d.vida=mini(d.vida+5,_datos.aliado.vida)
			for i in _tramos.size():
				if _tramos[i]>0: _tramos[i]=mini(_tramos[i]+3,_datos.muro.resistencia)
		_saldo += int(victima.get("tipo", _datos.enemigo).get("monedas", _datos.enemigo.monedas))
		_anotar("baja", victima.id, victima.distancia)
		_eventos.back().origen = victima.origen
		if victima.get("corredor",false): _eventos.back().corredor=true
		if victima.get("blindado",false): _eventos.back().blindado=true
		if parte:
			_eventos.back().faltan = victima.faltan
			_eventos.back().remate = parte
			_eventos.back().amputado = amputado
		if victima.has("tramo"):
			_eventos.back().tramo = victima.tramo
			_eventos.back().golpe = victima.golpe
			_eventos.back().objetivo = victima.objetivo
		_enemigos.erase(victima)

func _avanzar_caminante(z: Dictionary) -> void:
	var ficha:Dictionary=z.get("tipo",_datos.enemigo)
	var tramo: int = z.get("tramo", -1)
	var destino := 0
	var protegido := tramo >= 0 and _tramos[tramo] > 0
	if tramo >= 0:
		z.anterior = z.distancia
		destino = _datos.muro.frente[tramo] if protegido else _datos.muro.contacto
		if not protegido and _defensores[0].vida == 0: destino -= RETRASO_PUESTO
	var paso_avance: int = Anatomia.avance(z,ficha.avance,_paso) if _expedicion and z.has("faltan") else ficha.avance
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
		_tramos[tramo] = maxi(0, _tramos[tramo] - dano_golpe)
		_anotar("golpe_muro", z.id, destino)
		if z.get("corredor",false): _eventos.back().corredor=true
		_eventos.back().tramo = tramo
		if _tramos[tramo] == 0:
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
		if _vida <= dano and _vida == d.vida: _faltaron = dano-d.vida+1
		d.vida = maxi(0, d.vida - dano)
		_ultimo_golpe = tramo
		_anotar("contacto", id, destino)
		_eventos.back().defensor = d.id
		if d.vida == 0:
			_anotar("caida", d.id, 0)
			if d.has("exploradora"): despliegue.reserva.clear()
		break

func _ataque_lider() -> void:
	var z := _duelo.jefe
	var tramo: int = z.tramo
	var dano: int = _duelo.ataques[_duelo.indice].dano
	if _expedicion and _ejercito_activo:
		var bonos := maestria.bonos_combate(_clases_desplegadas(), zona + 1, true)
		var red: int = int(bonos.contraataque_red_pct)
		if red > 0:
			dano = maxi(1, int(round(float(dano * (100 - red)) / 100.0)))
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
	var cerca: int = _datos.muro.frente[z.tramo]+125
	if _tramos[z.tramo] == 0:
		cerca = 155 if _defensores[0].vida > 0 else 155-RETRASO_PUESTO
	if _duelo.preparar(_paso,cerca):
		_anotar("aviso_lider",_duelo.indice,z.distancia)
	if _duelo.edad == Duelo.SALIDA:
		_enemigos.append(z)
		_anotar("salto",z.id,z.distancia)
	if _duelo.edad == Duelo.ATERRIZAJE: _anotar("aterrizaje",z.id,z.distancia)

func avanzar() -> void:
	if not en_marcha(): return
	_paso += 1
	if _vida > 0:
		if _duelo: _actualizar_duelo()
		else: _entrada()
		for d in _defensores: _disparar(d)
	# Una vez emitidas, las balas se agotan incluso después de la baja.
	_resolver_balas()
	if _expedicion and _ejercito_activo:
		_procesar_quemaduras()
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
	if _expedicion and sellado:
		despliegue.liberar()
		var premio_lider: int = Despliegue.PREMIO_LIDER
		if _ejercito_activo:
			var bonos_l := maestria.bonos_combate(_clases_desplegadas(), zona + 1, true)
			if int(bonos_l.premio_lider_pct) > 0:
				premio_lider = int(round(float(premio_lider * (100 + int(bonos_l.premio_lider_pct))) / 100.0))
		_saldo+=premio_lider
		maestria.registrar_liberacion(zona + 1)
	elif _expedicion and not sellado:
		maestria.registrar_derrota(zona + 1, "der_z%d_p%d" % [zona, _paso])
	var perdidas := 0 if sellado else _saldo
	_saldo -= perdidas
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
	if zona: _parte.zona=zona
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
		if zona:
			salida.zona=zona
			salida.eras=true
			salida.total=_datos.ola.cantidad
			salida.duracion=_datos.ola.duracion
			salida.fase="Avanzadilla" if _paso<_datos.ola.inicio else "Oleada mixta"
		salida.talentos = _talentos.duplicate()
		salida.puntos = _puntos()
		salida.veterania = veterania
		salida.base = base.duplicate()
		salida.obras = obras.duplicate()
		salida.reparaciones = _reparaciones
		salida.max_vida = _datos.aliado.vida
		salida.arma = (_datos.mejora if _mejorada else _datos.arma).duplicate()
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
	var ganados_campana: int = int(base_c.get("componentes", 0))
	var gasto_extra := maxi(0, descubrimiento.componentes_gastados() - int(despliegue.hito >= Despliegue.Hito.EXPLORADORA))
	var gasto_tec := maestria.componentes_gastados(0)
	return maxi(0, maxi(ganados_campana, maestria.componentes_totales()) - gasto_extra - gasto_tec)

func meritos_campana() -> int:
	sincronizar_ejercito()
	var base_c := _campana()
	var ganados: int = maxi(int(base_c.get("meritos", 0)), maestria.meritos_totales())
	return maxi(0, ganados - maestria.meritos_gastados())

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
				_enemigos.erase(z)
				_anotar("abatido", z.id, z.distancia)
			else:
				_bajas += 1
				_saldo += int(z.get("tipo", _datos.enemigo).get("monedas", _datos.enemigo.monedas))
				_anotar("baja", z.id, z.distancia)
				_eventos.back().origen = z.origen
				if z.get("corredor", false): _eventos.back().corredor = true
				if z.get("blindado", false): _eventos.back().blindado = true
				if z.has("tramo"): _eventos.back().tramo = z.tramo
				_enemigos.erase(z)

func _procesar_automatizacion_campana() -> void:
	if automatizacion.pausado() or not en_marcha():
		return
	var reclutas_map := {}
	for c in EqD02.CLASES:
		reclutas_map[c] = 0
	for d in _defensores:
		var cl: String = str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario"))
		reclutas_map[cl] = int(reclutas_map.get(cl, 0)) + 1
	# 1. Encargos pendientes (solo monedas)
	var estado_auto := {"monedas": _saldo, "ronda": zona + 1, "paso": _paso, "reclutas": reclutas_map.duplicate(), "en_descanso": _descanso}
	var antes_rec := reclutas_map.duplicate()
	var res := automatizacion.procesar(estado_auto, armamento, descubrimiento)
	if int(res.compras) > 0:
		_saldo = int(estado_auto.monedas)
		# Incorporar reclutas nuevos comprados automáticamente con monedas
		for c in EqD02.CLASES:
			var diff: int = int(estado_auto.reclutas.get(c, 0)) - int(antes_rec.get(c, 0))
			for _k in diff:
				_incorporar_clase_campana(c)

func _incorporar_clase_campana(clase: String) -> void:
	if clase == "voluntario":
		if voluntarios() < 2:
			_incorporar()
		return
	if clase == "exploradora":
		if not _defensores.any(func(d): return d.has("exploradora")):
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
	d.vida = 28 + idx * 6
	d.arma = {"dano": Cl.DANOS[idx], "intervalo": Cl.PASOS[idx], "avance": 48, "perforacion": 1 if idx in [3, 4] else 0}
	d.prioridad = (idx in [1, 4])

func comprar_pieza_campana(clase: String, pieza: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return false
	var r := armamento.comprar_pieza(clase, pieza, _saldo, zona + 1)
	if not r.ok:
		return false
	_saldo -= int(r.coste)
	_ejercito_activo = true
	if clase == "voluntario" and pieza == "arma1":
		_mejorada = true
	var pv_extra: int = int(EqD02.KITS[clase][pieza].get("pv", 0))
	if pv_extra > 0:
		for d in _defensores:
			var cl: String = str(d.get("clase", "exploradora" if d.has("exploradora") else "voluntario"))
			if cl == clase and int(d.vida) > 0:
				d.vida = int(d.vida) + pv_extra
	return true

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
	var r := armamento.comprar_especialidad(clase, nodo, _saldo)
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

func estado_recluta_clase(clase: String) -> Dictionary:
	var ronda_act := zona + 1
	var r_min: int = int(DescD04.RONDAS_RECLUTA.get(clase, 1))
	var cant := desplegados_clase(clase)
	var tope := tope_clase_campana(clase)
	var coste: int = int(_datos.aliado.refuerzo) if (clase == "voluntario" and cant > 0) else AutoD04.precio_recluta(clase, cant)
	if not _expedicion or not descubrimiento.es_conocida(clase):
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Clase bloqueada"}
	if preparing_or_ended():
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Disponible al iniciar combate"}
	if cant >= tope:
		return {"puede": false, "coste": coste, "desplegados": cant, "tope": tope, "ronda_min": r_min, "motivo": "Al tope (%d/%d)" % [cant, tope]}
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
	if mer > 0:
		return {
			"titulo": "Méritos listos para Veteranía",
			"detalle": "Tienes %d mérito(s) permanente(s). Invierte en la pestaña 3 · Veteranía." % mer,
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
		"titulo": "Mejora tu pelotón y fortificación",
		"detalle": "Usa Monedas en Equipo, Méritos en Veteranía y Componentes en Tecnología.",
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

func lugares_reconstruidos() -> int:
	if era_ensayo >= 0:
		return [0, 7, 13, 24][clampi(era_ensayo, 0, 3)]
	# Cada zona liberada aporta 2 lugares (1 al liberar + 1 al liberar la siguiente)
	var lib := maxi(visitar(), maestria.zonas_liberadas)
	if lib <= 0:
		return 0
	if lib >= 12:
		return 24
	return mini(24, lib * 2 - 1 + int(progreso.taller or progreso.recogido))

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
	var era := MandoD06.era_por_lugares(lugares)
	var rango := MandoD06.rango_por_puntos(pts_rango)
	var fort := MandoD06.estado_fortificacion(lugares, _tramos, _datos.muro.resistencia if _datos.has("muro") else 25)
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
		"conocidas": descubrimiento.conocidas.duplicate(),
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
	}

func cargar_ejercito(datos: Variant) -> Dictionary:
	if not datos is Dictionary or int(datos.get("version", 0)) != 1:
		return {"ok": false}
	var a_ok := armamento.cargar(datos.get("armamento"))
	var d_ok := descubrimiento.cargar(datos.get("descubrimiento"))
	var m_ok := maestria.cargar(datos.get("maestria"), descubrimiento.componentes_gastados())
	var au_ok := automatizacion.cargar(datos.get("automatizacion"), armamento, descubrimiento)
	if not (a_ok and d_ok and m_ok and au_ok):
		return {"ok": false}
	_ejercito_activo = bool(datos.get("activo", false))
	tranquilo = bool(datos.get("tranquilo", false))
	return {
		"ok": true,
		"pausado": bool(datos.get("pausado", true)),
		"guardado_unix": int(datos.get("guardado_unix", 0)),
	}

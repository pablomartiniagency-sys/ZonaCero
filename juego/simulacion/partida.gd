extends RefCounted
## Un paso de campaña dura 1/60 s. Todas las magnitudes de juego son enteras.
## La distancia se mide desde la línea de contacto hacia el origen de la horda.
const HZ := 60
const PREPARACION := "preparacion"
const MARCHA := "en_curso"
const VICTORIA := "despejado"
const DERROTA := "derrota"

var _datos: Dictionary
var _azar := RandomNumberGenerator.new()
var _paso := 0
var _saldo: int
var _vida: int
var _bajas := 0
var _salidos := 0
var _disparos := 0
var _siguiente_tiro := 0
var _estado := MARCHA
var _enemigos: Array[Dictionary] = []
var _balas: Array[Dictionary] = []
var _eventos: Array[Dictionary] = []

func _init(config: Dictionary, semilla: int) -> void:
	_datos = config.duplicate(true)
	_azar.seed = semilla
	_saldo = _datos.ola.saldo
	if _datos.ola.get("reclutar", false):
		_estado = PREPARACION
		_vida = 0
	else:
		_vida = _datos.aliado.vida

func reclutar() -> bool:
	# La compra ocupa el único puesto de la apertura. Un segundo clic ya no es válido.
	if _estado != PREPARACION or _saldo < _datos.aliado.coste:
		return false
	_saldo -= _datos.aliado.coste
	_vida = _datos.aliado.vida
	_estado = MARCHA
	_anotar("recluta", 1, 0)
	return true

func preparando() -> bool:
	return _estado == PREPARACION

func en_marcha() -> bool:
	return _estado == MARCHA

func terminada() -> bool:
	return _estado == VICTORIA or _estado == DERROTA

func _anotar(tipo: String, id: int, distancia: int) -> void:
	_eventos.append({"paso": _paso, "tipo": tipo, "id": id, "distancia": distancia})

func _entrada() -> void:
	var ola: Dictionary = _datos.ola
	if _salidos >= ola.cantidad or _paso < ola.primer_paso + _salidos * ola.intervalo:
		return
	var lugar: int = ola.distancia + _azar.randi_range(-ola.variacion, ola.variacion)
	_salidos += 1
	_enemigos.append({"id": _salidos, "distancia": lugar, "origen": lugar,
		"vida": _datos.enemigo.vida, "ataque": _paso})
	_anotar("entrada", _salidos, lugar)

func _disparar() -> void:
	if _paso < _siguiente_tiro or _enemigos.is_empty():
		return
	_disparos += 1
	_siguiente_tiro = _paso + _datos.arma.intervalo
	_balas.append({"id": _disparos, "distancia": 0, "dano": _datos.arma.dano})
	_anotar("tiro", _disparos, 0)

func _resolver_balas() -> void:
	# Orden estable de disparo. Una bala cruza al primer adversario en su tramo.
	var pendientes: Array[Dictionary] = []
	for bala in _balas:
		var hasta: int = bala.distancia + _datos.arma.avance
		var victima: Dictionary = {}
		for z in _enemigos:
			# Incluye a quien cruzó la punta de la bala al moverse en el paso anterior.
			var anterior: int = mini(z.origen, z.distancia + _datos.enemigo.avance)
			if anterior < bala.distancia or z.distancia > hasta:
				continue
			if victima.is_empty() or z.distancia < victima.distancia:
				victima = z
		if victima.is_empty():
			if hasta < _datos.ola.distancia + _datos.ola.variacion:
				bala.distancia = hasta
				pendientes.append(bala)
			continue
		victima.vida -= bala.dano
		_anotar("impacto", victima.id, victima.distancia)
		if victima.vida <= 0:
			_bajas += 1
			_saldo += _datos.enemigo.monedas
			_anotar("baja", victima.id, victima.distancia)
			_enemigos.erase(victima)
	_balas = pendientes

func avanzar() -> void:
	if not en_marcha():
		return
	_paso += 1
	_entrada()
	_disparar()
	_resolver_balas()
	# El tiro se resuelve antes de un zarpazo en el mismo paso.
	for z in _enemigos:
		z.distancia = maxi(0, z.distancia - _datos.enemigo.avance)
		if z.distancia == 0 and _paso >= z.ataque:
			_vida = maxi(0, _vida - _datos.enemigo.golpe)
			z.ataque = _paso + _datos.enemigo.intervalo
			_anotar("contacto", z.id, 0)
			if _vida == 0:
				_estado = DERROTA
				break
	if _bajas == _datos.ola.cantidad:
		_estado = VICTORIA
	if terminada():
		_anotar(_estado, 0, 0)

func resumen() -> Dictionary:
	return {"paso": _paso, "monedas": _saldo, "vida": _vida, "bajas": _bajas,
		"disparos": _disparos, "estado": _estado}

func instantanea() -> Dictionary:
	var salida := resumen()
	salida.enemigos = _enemigos.duplicate(true)
	salida.balas = _balas.duplicate(true)
	return salida

func extraer_eventos() -> Array[Dictionary]:
	# Se entrega el lote completo incluso si un fotograma contiene varios pasos.
	var lote := _eventos
	_eventos = []
	return lote

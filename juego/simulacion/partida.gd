extends RefCounted
## Un paso de campaña dura 1/60 s. Todas las magnitudes de juego son enteras.
## El origen es la boca del arma. Sin muro se conserva la referencia del ensayo A02.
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
var _tramos: Array[int] = []
var _ultimo_golpe := -1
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
	if _datos.has("muro"):
		for i in _datos.muro.frente.size():
			_tramos.append(_datos.muro.resistencia)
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
	if not _tramos.is_empty():
		var z := _enemigos.back() as Dictionary
		z.tramo = ola.rutas[(_salidos-1) % ola.rutas.size()]
		z.vida_max = z.vida
		z.anterior = lugar
		z.golpe = -1000
		z.objetivo = ""
	_anotar("entrada", _salidos, lugar)

func _disparar() -> void:
	if _paso < _siguiente_tiro or _enemigos.is_empty():
		return
	_disparos += 1
	_siguiente_tiro = _paso + _datos.arma.intervalo
	_balas.append({"id": _disparos, "distancia": 0, "dano": _datos.arma.dano})
	if not _tramos.is_empty():
		var blanco := _enemigos[0]
		for z in _enemigos:
			if z.distancia < blanco.distancia: blanco = z
		_balas.back().tramo = blanco.tramo
		_balas.back().alcance = blanco.distancia
	_anotar("tiro", _disparos, 0)

func _resolver_balas() -> void:
	# Orden estable de disparo. Una bala cruza al primer adversario en su tramo.
	var pendientes: Array[Dictionary] = []
	for bala in _balas:
		var hasta: int = bala.distancia + _datos.arma.avance
		var victima: Dictionary = {}
		for z in _enemigos:
			# Incluye a quien cruzó la punta de la bala al moverse en el paso anterior.
			var anterior: int = z.get("anterior", mini(z.origen, z.distancia + _datos.enemigo.avance))
			if anterior < bala.distancia or z.distancia > hasta:
				continue
			if victima.is_empty() or z.distancia < victima.distancia:
				victima = z
		if victima.is_empty():
			if hasta < _datos.ola.distancia + _datos.ola.variacion:
				bala.distancia = hasta
				pendientes.append(bala)
			else:
				_anotar("fin_bala", bala.id, hasta)
			continue
		victima.vida -= bala.dano
		_anotar("impacto", victima.id, victima.distancia)
		_eventos.back().bala = bala.id
		if victima.vida <= 0:
			_bajas += 1
			_saldo += _datos.enemigo.monedas
			_anotar("baja", victima.id, victima.distancia)
			if victima.has("tramo"): _eventos.back().tramo = victima.tramo
			_enemigos.erase(victima)
	_balas = pendientes

func _avanzar_caminante(z: Dictionary) -> void:
	var tramo: int = z.get("tramo", -1)
	var destino := 0
	var protegido := tramo >= 0 and _tramos[tramo] > 0
	if tramo >= 0:
		z.anterior = z.distancia
		destino = _datos.muro.frente[tramo] if protegido else _datos.muro.contacto
	z.distancia = maxi(destino, z.distancia - _datos.enemigo.avance)
	if tramo >= 0:
		z.objetivo = ("muro" if protegido else "defensor") if z.distancia == destino else ""
	if z.distancia > destino or _paso < z.ataque: return
	z.ataque = _paso + _datos.enemigo.intervalo
	if tramo >= 0: z.golpe = _paso
	if protegido:
		# No se transfiere el exceso de un golpe al defensor ni a sus vecinos.
		_tramos[tramo] = maxi(0, _tramos[tramo] - _datos.enemigo.golpe)
		_anotar("golpe_muro", z.id, destino)
		_eventos.back().tramo = tramo
		if _tramos[tramo] == 0:
			_anotar("brecha", z.id, destino)
			_eventos.back().tramo = tramo
		return
	_vida = maxi(0, _vida - _datos.enemigo.golpe)
	_ultimo_golpe = tramo
	_anotar("contacto", z.id, destino)
	if _vida == 0: _anotar("caida", 1, 0)

func avanzar() -> void:
	if not en_marcha(): return
	_paso += 1
	if _vida > 0:
		_entrada()
		_disparar()
	# Una vez emitidas, las balas se agotan incluso después de la baja.
	_resolver_balas()
	for z in _enemigos:
		if _vida == 0: break
		_avanzar_caminante(z)
	# Al despejar la oleada, cerrar los proyectiles sin blanco en el mismo paso.
	if _vida > 0 and _bajas == _datos.ola.cantidad:
		for bala in _balas: _anotar("fin_bala", bala.id, bala.distancia)
		_balas.clear()
	if _balas.is_empty():
		if _vida == 0:
			_estado = DERROTA
		elif _bajas == _datos.ola.cantidad:
			_estado = VICTORIA
	if terminada(): _anotar(_estado, 0, 0)

func resumen() -> Dictionary:
	return {"paso": _paso, "monedas": _saldo, "vida": _vida, "bajas": _bajas,
		"disparos": _disparos, "estado": _estado}

func instantanea() -> Dictionary:
	var salida := resumen()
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

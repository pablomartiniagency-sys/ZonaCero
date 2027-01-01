extends RefCounted
## C20.7. Sin cargar(perfil) la cuenta vive solo en memoria, también en el laboratorio.
## Los hitos se reconstruyen con las reglas V2.2. Nunca se importa el saldo del perfil normal.
const Economia := preload("res://../pruebas/f01_partida_v2.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const COSTES := {"ejercito":[1,2,2,3], "artilleria":[1,2,2,3], "aserradero":[0,1,2,3]}
const COSTES_CONVOY := {"motor":1, "blindaje":1, "capacidad":2, "arma":2}
const MAX_ZONAS := 12
const ZONAS_RUTA := 3
const VERSION := 2

var _cuenta := Economia.Premios.new()
var _activo: Campo
var _nivel := {"ejercito":0, "artilleria":0, "aserradero":0}
var _convoy := {"motor":0, "blindaje":0, "capacidad":0, "arma":0}
var _derrotas := 0 # Un bit por zona con hito de media horda.
var _repeticion_h := 0
var _repeticion_m := 0
var _perfil := 0
var _original := ""
var _respaldo := ""
var guardado_ok := true
var recuperado := false

var liberadas: int:
	get: return _cuenta.zonas_liberadas
var ejercito: int:
	get: return _nivel.ejercito
var artilleria: int:
	get: return _nivel.artilleria
var aserradero: int:
	get: return _nivel.aserradero
var convoy: Dictionary:
	get: return _convoy.duplicate()
# Hitos visuales del recorrido de tres zonas. Derivados del perfil v2.
var etapa_base: int:
	get:
		if liberadas<3: return liberadas
		return 4 if chasis==4 and _convoy.arma else 3
var chasis: int:
	get: return 1+_convoy.motor+_convoy.blindaje+_convoy.capacidad
var arma_reforzada: int:
	get: return _convoy.arma
var herramientas: int:
	get: return _cuenta.componentes_disponibles() + _repeticion_h - _gasto("aserradero") - _gasto_convoy()
var meritos: int:
	get: return _cuenta.meritos_disponibles() + _repeticion_m - _gasto("ejercito") - _gasto("artilleria")
var botiquin: bool:
	get: return _cuenta.nivel_veterania("voluntario", "rescate") > 0

func _gasto(rama: String) -> int:
	var total := 0
	for i in _nivel[rama]: total += COSTES[rama][i]
	return total

func _gasto_convoy() -> int:
	var total := 0
	for rama in COSTES_CONVOY:
		total += _convoy[rama] * COSTES_CONVOY[rama]
	return total

func coste_convoy(rama: String) -> int:
	if liberadas == 0 or not COSTES_CONVOY.has(rama) or _convoy[rama] > 0: return 0
	return COSTES_CONVOY[rama]

func mejorar_convoy(rama: String) -> bool:
	var precio := coste_convoy(rama)
	if _activo != null or precio == 0 or precio > herramientas: return false
	_convoy[rama] = 1
	_guardar()
	return true

func coste(rama: String) -> int:
	if liberadas == 0 or not COSTES.has(rama) or _nivel[rama] >= COSTES[rama].size(): return 0
	return COSTES[rama][_nivel[rama]]

func adquirir(rama: String) -> bool:
	var precio := coste(rama)
	if _activo != null or precio == 0 or precio > (herramientas if rama == "aserradero" else meritos):
		return false
	_nivel[rama] += 1
	_guardar()
	return true

func comprar() -> bool:
	if _activo != null or botiquin or meritos < 1: return false
	if not _cuenta.comprar_veterania("voluntario", "rescate", 1).ok: return false
	_guardar()
	return true

func iniciar(campo: Campo) -> bool:
	if _activo != null or campo.fin or campo.paso != 0: return false
	if campo.zona < 1 or campo.zona > mini(liberadas + 1, ZONAS_RUTA): return false
	_activo = campo
	campo.aplicar_mejoras(ejercito, artilleria, aserradero)
	campo.aplicar_convoy(_convoy.motor, _convoy.blindaje, _convoy.capacidad, _convoy.arma)
	if botiquin:
		var bonos := _cuenta.bonos_combate(["voluntario"])
		campo.salud[0] += roundi(campo.salud[0] * int(bonos.pv_pct) / 100.0)
		campo.bonificar_muro(int(bonos.muro_pv))
	return true

func resolver(campo: Campo) -> bool:
	if campo != _activo or not campo.fin: return false
	if campo.victoria != (campo.bajas == Campo.TOTAL and campo.aliados > 0): return false
	var antes_h := herramientas
	var antes_m := meritos
	var zona := campo.zona
	if campo.victoria:
		if _cuenta.registrar_liberacion(zona):
			if zona == 1: _nivel.aserradero = 1
		else:
			_repeticion_h += int(campo.adelantos > 0)
			_repeticion_m += int(campo.aliados == campo.reclutas)
	elif zona > liberadas and campo.bajas * 2 >= Campo.JEFE:
		_cuenta.registrar_derrota(zona, "media_horda_%d" % zona)
		_derrotas |= 1 << (zona - 1)
	campo.herramientas = herramientas - antes_h
	campo.meritos = meritos - antes_m
	_activo = null
	_guardar()
	return true

func _ruta(perfil: int) -> String:
	return "user://c203/perfil_%d.json" % perfil

func _datos(perfil: int) -> Dictionary:
	var datos := {"version":VERSION, "perfil":perfil, "liberadas":liberadas, "derrotas":_derrotas,
		"botiquin":int(botiquin), "ejercito":ejercito, "artilleria":artilleria,
		"aserradero":aserradero, "objetivos_h":_repeticion_h, "objetivos_m":_repeticion_m}
	for rama in COSTES_CONVOY: datos["convoy_"+rama] = _convoy[rama]
	return datos

func _leer(ruta: String) -> String:
	if not FileAccess.file_exists(ruta): return ""
	var f := FileAccess.open(ruta, FileAccess.READ)
	if not f or f.get_length() == 0 or f.get_length() > 4096: return "!"
	return f.get_as_text()

func _validar(texto: String, perfil: int) -> Dictionary:
	var json := JSON.new()
	if json.parse(texto) != OK or not json.data is Dictionary: return {}
	var cuerpo = json.data.get("datos")
	if not cuerpo is String or cuerpo.sha256_text() != json.data.get("control"): return {}
	if json.parse(cuerpo) != OK or not json.data is Dictionary: return {}
	var d: Dictionary = json.data
	var esquema := _datos(perfil)
	# C20.3 a C20.6 guardaban el mismo saldo sin las cuatro compras.
	# Solo se migra una cuenta v1 completa. Cargarla no consume herramientas.
	if d.get("version") == 1:
		if d.size() != esquema.size() - COSTES_CONVOY.size(): return {}
		for rama in COSTES_CONVOY:
			d["convoy_"+rama] = 0
		d.version = VERSION
	if d.size() != esquema.size(): return {}
	for clave in esquema:
		var n = d.get(clave)
		if typeof(n) not in [TYPE_INT, TYPE_FLOAT] or n < 0 or n > 2147483647 or int(n) != n: return {}
		d[clave] = int(n)
	if d.version != VERSION or d.perfil != perfil or d.liberadas > MAX_ZONAS or d.botiquin > 1: return {}
	if d.derrotas >= (1 << mini(d.liberadas + 1, MAX_ZONAS)): return {}
	for rama in COSTES:
		if d[rama] > COSTES[rama].size(): return {}
	for rama in COSTES_CONVOY:
		if d["convoy_"+rama] > mini(1,d.liberadas): return {}
	if d.liberadas == 0:
		if d.aserradero + d.ejercito + d.artilleria + d.objetivos_h + d.objetivos_m > 0: return {}
	elif d.aserradero == 0: return {}
	return d

func _restaurar(d: Dictionary) -> bool:
	_cuenta = Economia.Premios.new()
	_derrotas = d.derrotas
	for zona in range(1, MAX_ZONAS + 1):
		if _derrotas & (1 << (zona - 1)): _cuenta.registrar_derrota(zona, "media_horda_%d" % zona)
		if zona <= d.liberadas: _cuenta.registrar_liberacion(zona)
	for rama in COSTES: _nivel[rama] = d[rama]
	for rama in COSTES_CONVOY: _convoy[rama] = d["convoy_"+rama]
	_repeticion_h = d.objetivos_h
	_repeticion_m = d.objetivos_m
	if d.botiquin and not _cuenta.comprar_veterania("voluntario", "rescate", 1).ok: return false
	return herramientas >= 0 and meritos >= 0

func cargar(perfil: int) -> bool:
	if _activo != null or perfil < 1 or perfil > 3: return false
	var ruta := _ruta(perfil)
	var original := _leer(ruta)
	var respaldo := _leer(ruta + ".bak")
	var previa := _datos(_perfil)
	recuperado = false
	if original.is_empty() and respaldo.is_empty():
		_cuenta = Economia.Premios.new()
		_nivel = {"ejercito":0, "artilleria":0, "aserradero":0}
		for rama in COSTES_CONVOY: _convoy[rama] = 0
		_derrotas = 0
		_repeticion_h = 0
		_repeticion_m = 0
	else:
		var valido := false
		for texto in [original, respaldo]:
			var d := _validar(texto, perfil)
			if not d.is_empty() and _restaurar(d):
				valido = true
				break
			recuperado = true
		if not valido:
			_restaurar(previa)
			guardado_ok = false
			_perfil = 0
			recuperado = false
			return false
	_perfil = perfil
	_original = original
	_respaldo = respaldo
	guardado_ok = true
	if recuperado or _original != _respaldo: _guardar()
	return true

func _sustituir(ruta: String, texto: String) -> bool:
	var temporal := ruta + ".tmp"
	var archivo := FileAccess.open(temporal, FileAccess.WRITE)
	if not archivo: return false
	archivo.store_string(texto)
	archivo.flush()
	var error := archivo.get_error()
	archivo.close()
	if error != OK or _leer(temporal) != texto: return false
	return DirAccess.rename_absolute(temporal, ruta) == OK

func _guardar() -> void:
	if _perfil == 0: return
	var ruta := _ruta(_perfil)
	guardado_ok = false
	# Evitar que una segunda instancia antigua reemplace las compras de la primera.
	if _leer(ruta) != _original or _leer(ruta + ".bak") != _respaldo: return
	if DirAccess.make_dir_recursive_absolute(ruta.get_base_dir()) != OK: return
	var cuerpo := JSON.stringify(_datos(_perfil))
	var texto := JSON.stringify({"datos":cuerpo, "control":cuerpo.sha256_text()})
	if texto != _original and not _sustituir(ruta, texto): return
	_original = texto
	if texto != _respaldo and not _sustituir(ruta + ".bak", texto): return
	_respaldo = texto
	guardado_ok = true

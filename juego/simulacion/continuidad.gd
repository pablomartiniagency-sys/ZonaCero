extends RefCounted
## Formato 1. Se reconstruye únicamente la ronda actual en un reloj aislado.
## Ningún evento de esa reconstrucción llega a la economía, al audio o a la campaña.
const Reloj := preload("res://simulacion/reloj.gd")
const VERSION := 1
const RONDA := "duelo_pinar"
const MAX_PASOS := 60 * 300
var config: Dictionary
var reglas: String
var expedicion := false

func _init(datos: Dictionary) -> void:
	config = datos
	expedicion = config.get("id","")=="expedicion_pinar"
	var balance := JSON.stringify(datos)
	if expedicion:
		const T := preload("res://datos/voluntario.gd")
		balance += JSON.stringify([T.METAS,T.TOPE,T.REPARACION,T.ORDEN])
	reglas = balance.sha256_text()

func registrar(reloj: Reloj, vista: Dictionary) -> Dictionary:
	var sim := reloj.partida
	if sim.preparando() or not reloj.repeticion.is_empty(): return {}
	var datos := {
		"version":VERSION, "ronda":config.id, "reglas":reglas,
		"semilla":reloj.semilla_inicial, "paso":sim.paso_actual(),
		"fraccion":reloj.fraccion(), "compras":sim.compras(),
		"descanso":sim.en_descanso(), "vista":vista,
		"estado":JSON.stringify(sim.instantanea()).sha256_text()
	}
	if expedicion: datos.veterania = sim.veterania
	return datos

func _entero(n: Variant, maximo: int) -> bool:
	return _numero(n, maximo) and n == int(n)

func _numero(n: Variant, maximo: int) -> bool:
	return typeof(n) in [TYPE_INT, TYPE_FLOAT] and is_finite(n) and n >= 0 and n <= maximo

func recuperar(datos: Dictionary) -> Dictionary:
	if not _entero(datos.get("version"), 100000): return {}
	if datos.version != VERSION or datos.get("ronda") != config.id or datos.get("reglas") != reglas:
		return {"incompatible":true}
	if not _entero(datos.get("semilla"), 2147483647) or not _entero(datos.get("paso"), MAX_PASOS): return {}
	if not _numero(datos.get("fraccion"), 1) or not datos.get("descanso") is bool: return {}
	if not datos.get("compras") is Array or datos.compras.size() > (32 if expedicion else 2): return {}
	if not datos.get("vista") is Dictionary or not datos.get("estado") is String: return {}
	var vista: Dictionary = datos.vista
	for clave in ["reposo","reducido","omitir"]:
		if not vista.get(clave) is bool: return {}
	if not _numero(vista.get("final"),242) or not _numero(vista.get("transicion"),1) or not _numero(vista.get("presion"),1): return {}
	if vista.reposo and not datos.descanso: return {}
	var reloj := Reloj.new(config, int(datos.semilla))
	var sim := reloj.partida
	if expedicion:
		if not _entero(datos.get("veterania"),sim.Talentos.TOPE): return {}
		sim.preparar_veterania(int(datos.veterania))
	if not sim.reclutar(): return {}
	for compra in datos.compras:
		if not compra is Array or compra.size() != 2 or not _entero(compra[0],int(datos.paso)): return {}
		if compra[0] < sim.paso_actual() or not compra[1] is String: return {}
		reloj.actualizar((compra[0]-sim.paso_actual())/60.)
		if not sim.invertir(compra[1]): return {}
	reloj.actualizar((datos.paso-sim.paso_actual())/60.)
	if sim.paso_actual() != datos.paso or (datos.descanso and not sim.descansar()): return {}
	if sim.en_marcha() and (vista.final > 0 or vista.transicion > 0): return {}
	var estado := sim.instantanea()
	if JSON.stringify(estado).sha256_text() != datos.estado: return {}
	reloj.recuperar_fraccion(datos.fraccion)
	# Solo se conservan los gestos recientes para dibujar el primer fotograma.
	var gestos := sim.extraer_eventos().filter(func(e): return e.paso >= estado.paso - 120)
	return {"reloj":reloj, "vista":vista, "gestos":gestos, "estado":estado}

extends RefCounted
## Formato 1 para el duelo y 5 para expediciones. Se reconstruyen las decisiones de la ruta en un reloj aislado.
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
		const A := preload("res://simulacion/anatomia.gd")
		balance += JSON.stringify([T.METAS,T.POR_NIVEL,T.TOPE,T.REPARACION,T.ORDEN,T.EFECTOS,T.META_FINAL,T.ALTERNATIVA,T.MAESTRIAS,A.PATRONES])
	reglas = balance.sha256_text()

func registrar(reloj: Reloj, vista: Dictionary) -> Dictionary:
	var sim := reloj.partida
	if (sim.preparando() and not expedicion) or not reloj.repeticion.is_empty(): return {}
	if expedicion and sim.campana_extendida:
		var sim_v6: Dictionary = sim.exportar_estado_v6(reloj.pausado)
		return {
			"version": 6, "ronda": config.id, "reglas": reglas,
			"semilla": reloj.semilla_inicial, "paso": sim.paso_actual(),
			"fraccion": reloj.fraccion(), "descanso": sim.en_descanso(),
			"rapido": reloj.rapido, "freno": reloj.freno, "vista": vista,
			"sim": sim_v6,
			"estado": JSON.stringify(_enteros(sim_v6)).sha256_text(),
		}
	var datos := {
		"version":VERSION, "ronda":config.id, "reglas":reglas,
		"semilla":reloj.semilla_inicial, "paso":sim.paso_actual(),
		"fraccion":reloj.fraccion(), "compras":sim.compras(),
		"descanso":sim.en_descanso(), "vista":vista,
		"estado":JSON.stringify(sim.instantanea()).sha256_text()
	}
	if expedicion:
		datos.version = 5
		datos.preparando = sim.preparando()
		datos.progreso = sim.progreso.inicio()
		datos.recogido = sim.progreso.recogido
		datos.rapido = reloj.rapido
		datos.freno = reloj.freno
		datos.previas = sim.previas.duplicate(true)
		datos.record = sim.record_inicial
		datos.hito = sim.despliegue.inicial
		datos.alistamiento = sim.despliegue.acciones.duplicate()
		datos.veterania = sim.veterania_inicial
		datos.base = sim.base
		datos.obras = sim.obras
		datos.anterior = sim.anterior
	return datos

func _entero(n: Variant, maximo: int) -> bool:
	return _numero(n, maximo) and n == int(n)

func _numero(n: Variant, maximo: int) -> bool:
	return typeof(n) in [TYPE_INT, TYPE_FLOAT] and is_finite(n) and n >= 0 and n <= maximo

func recuperar(datos: Dictionary) -> Dictionary:
	if not _entero(datos.get("version"), 100000): return {}
	var antigua: bool = expedicion and datos.version==VERSION
	if expedicion and int(datos.version) == 6:
		return _recuperar_v6(datos)
	var compatible: bool = int(datos.version) in [1,2,3,4,5] if expedicion else datos.version==VERSION
	if not compatible or datos.get("ronda") != config.id or datos.get("reglas") != reglas:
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
		var nivel := int(datos.veterania)
		if antigua:
			sim.preparar_veterania(nivel,[],nivel>0)
		else:
			if not datos.get("anterior") is bool or not sim.Base.validar(nivel,datos.get("base")): return {}
			if datos.anterior and not datos.base.is_empty(): return {}
			sim.preparar_veterania(nivel,datos.base,datos.anterior)
		if datos.version>=3:
			if not _entero(datos.get("hito"),sim.Despliegue.Hito.EXPLORADORA): return {}
			if not datos.get("alistamiento") is Array or datos.alistamiento.size()>2: return {}
			sim.despliegue.iniciar(int(datos.hito))
	var nueva:bool=expedicion and datos.version==5
	if nueva:
		for clave in ["preparando","recogido","rapido"]:
			if not datos.get(clave) is bool: return {}
		if not _entero(datos.get("freno"),120): return {}
		reloj.rapido=datos.rapido
		reloj.freno=int(datos.freno)
	if expedicion and datos.version>=4:
		if not _entero(datos.get("record"),3) or not datos.get("previas") is Array or datos.previas.size()>2: return {}
		if datos.record>0 and not datos.hito: return {}
		sim.record_inicial=int(datos.record)
		if nueva and not sim.progreso.cargar(datos.get("progreso"),sim.record_inicial): return {}
	if nueva and datos.preparando:
		if datos.paso or datos.fraccion or datos.descanso or datos.freno or not datos.previas.is_empty() or vista.final or vista.transicion: return {}
	elif not sim.reclutar(): return {}
	if expedicion and datos.version>=4:
		for ronda in datos.previas:
			if not ronda is Dictionary or not _ronda(reloj,ronda,4) or not sim.siguiente(): return {}
			reloj.recuperar_fraccion(0.)
			reloj.pausado=false
	if not _ronda(reloj,datos,int(datos.version)): return {}
	if sim.en_marcha() and (vista.final > 0 or vista.transicion > 0): return {}
	if nueva and datos.recogido:
		if sim.visitar()<2 or sim.progreso.taller or sim.preparando(): return {}
		sim.progreso.recogido=true
	var estado := sim.instantanea()
	var original := estado.duplicate(true)
	# Comprobar la firma sobre el estado de la versión de origen antes de migrar.
	if expedicion and datos.version in [3,4] and sim.terminada() and not estado.parte.sellado:
		for clave in ["derrotas","meta","bonos"]: original.campana.erase(clave)
		original.campana.meritos-=3
		original.campana.componentes-=sim.zona+1
	if expedicion and datos.version<3:
		original.erase("campana")
		if original.get("parte",{}).get("sellado",false):
			original.monedas-=sim.Despliegue.PREMIO_LIDER
			original.parte.monedas-=sim.Despliegue.PREMIO_LIDER
	if antigua:
		original.erase("base")
		original.erase("obras")
	if JSON.stringify(original).sha256_text() != datos.estado: return {}
	reloj.recuperar_fraccion(datos.fraccion)
	# Solo se conservan los gestos recientes para dibujar el primer fotograma.
	var gestos := sim.extraer_eventos().filter(func(e): return e.paso >= estado.paso - 120)
	return {"reloj":reloj, "vista":vista, "gestos":gestos, "estado":estado}

# JSON lee todos los números como float. La simulación necesita índices y pasos
# enteros, y la firma de las partidas antiguas distingue 1 de 1.0.
func _enteros(valor: Variant) -> Variant:
	if valor is Dictionary:
		var copia := {}
		for k in valor:
			copia[str(k)] = _enteros(valor[k])
		return copia
	if valor is Array: return valor.map(_enteros)
	if valor is float and is_finite(valor) and valor == int(valor): return int(valor)
	return valor

func _recuperar_v6(datos: Dictionary) -> Dictionary:
	if datos.get("ronda") != config.id or datos.get("reglas") != reglas:
		return {"incompatible": true}
	if not _entero(datos.get("semilla"), 2147483647) or not _numero(datos.get("fraccion"), 1):
		return {}
	if not datos.get("sim") is Dictionary or not datos.get("vista") is Dictionary or not datos.get("estado") is String:
		return {}
	var instantanea: Dictionary = _enteros(datos.sim)
	if JSON.stringify(instantanea).sha256_text() != datos.estado and JSON.stringify(datos.sim).sha256_text() != datos.estado:
		return {}
	var vista: Dictionary = datos.vista
	for clave in ["reposo", "reducido", "omitir"]:
		if not vista.get(clave) is bool: return {}
	if not _numero(vista.get("final"), 242) or not _numero(vista.get("transicion"), 1) or not _numero(vista.get("presion"), 1):
		return {}
	if not datos.get("descanso", false) is bool or (bool(vista.reposo) and not bool(datos.get("descanso", false))):
		return {}
	if not _entero(datos.get("paso", 0), MAX_PASOS * 20) or not _entero(datos.get("freno", 0), 120):
		return {}
	if not datos.get("rapido", false) is bool:
		return {}
	var reloj := Reloj.new(config, int(datos.semilla))
	var sim := reloj.partida
	if not sim.importar_estado_v6(instantanea):
		return {}
	reloj.rapido = bool(datos.get("rapido", false))
	reloj.freno = int(datos.get("freno", 0))
	reloj.recuperar_fraccion(float(datos.fraccion))
	return {
		"reloj": reloj, "vista": vista, "gestos": [], "estado": sim.instantanea(),
		"ejercito": datos.sim.get("ejercito", {}),
	}

func _ronda(reloj: Reloj,datos: Dictionary,version: int) -> bool:
	var sim:=reloj.partida
	if not _entero(datos.get("paso"),MAX_PASOS) or not datos.get("descanso") is bool: return false
	if not datos.get("compras") is Array or datos.compras.size()>32: return false
	for compra in datos.compras:
		if not compra is Array or compra.size() != 2 or not _entero(compra[0],int(datos.paso)): return false
		if compra[0] < sim.paso_actual() or not compra[1] is String: return false
		reloj.actualizar((compra[0]-sim.paso_actual())/60.)
		if not sim.invertir(compra[1]): return false
	reloj.actualizar((datos.paso-sim.paso_actual())/60.)
	if sim.paso_actual() != datos.paso or (datos.descanso and not sim.descansar()): return false
	if expedicion and version>=2:
		if not datos.get("obras") is Array or datos.obras.size()>6 or datos.obras.slice(0,sim.obras.size())!=sim.obras: return false
		for id in datos.obras.slice(sim.obras.size()):
			if not id is String or not sim.construir(id): return false
		if version>=3:
			if not datos.get("alistamiento") is Array or datos.alistamiento.size()>2: return false
			for id in datos.alistamiento:
				if not id is String or not sim.alistar(id): return false
	return true

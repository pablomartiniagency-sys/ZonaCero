extends RefCounted
## Acumula tiempo real sin redondear cada fotograma a un número de pasos.
const Partida := preload("res://simulacion/partida.gd")
var partida: Partida
var semilla_inicial: int
var pausado := false
var repeticion := ""
var segundo_compra := 1
var _pendiente := 0.0
var rapido := true
var freno := 0

# Presupuesto en pasos reales. Al entrar en el duelo, subir de nivel o alcanzar
# el punto de caída, incluso el resto de este fotograma transcurre a ×1.
func presentar_tiempo(segundos: float) -> void:
	if pausado or not partida.en_marcha() or not is_finite(segundos) or segundos<=0.: return
	if not rapido or not partida.recuperable():
		actualizar(segundos)
		return
	var presupuesto := minf(segundos,.25)*Partida.HZ
	while presupuesto>1e-9 and partida.en_marcha():
		var corre := freno==0 and partida.recuperable()
		var ritmo := 12. if corre else 1.
		var coste := (1.-_pendiente)/ritmo
		if presupuesto+1e-9<coste:
			_pendiente+=presupuesto*ritmo
			return
		var aviso := partida.oportunidad()
		presupuesto-=coste
		_pendiente=0.
		partida.avanzar()
		if freno>0: freno-=1
		if partida.oportunidad()>aviso: freno=120 # Nivel, reclutamiento o brecha.
		if not partida.recuperable(): freno=0

func _init(config: Dictionary, semilla: int) -> void:
	semilla_inicial = semilla
	partida = Partida.new(config, semilla)

func fraccion() -> float:
	return clampf(_pendiente, 0., 1.) if partida.en_marcha() else 0.

func recuperar_fraccion(valor: float) -> void:
	_pendiente = valor
	pausado = partida.en_marcha()

# Solo se usa al elegir explícitamente una repetición desde Comparar.
func iniciar_repeticion(opcion: String, segundo := 1) -> bool:
	if segundo <= 0 or opcion not in ["base","carabina","refuerzo"] or not partida.reclutar(): return false
	segundo_compra = segundo
	repeticion = opcion
	return true

func actualizar(segundos: float) -> void:
	if pausado or not partida.en_marcha() or not is_finite(segundos) or segundos <= 0.:
		return
	_pendiente += segundos * Partida.HZ
	# El margen solo absorbe el error binario al sumar fracciones de un paso.
	while _pendiente >= 1. - 1e-9 and not partida.terminada():
		partida.avanzar()
		if repeticion in ["carabina","refuerzo"] and partida.paso_actual() == segundo_compra*Partida.HZ:
			partida.invertir(repeticion)
		_pendiente -= 1.

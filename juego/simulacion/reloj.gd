extends RefCounted
## Acumula tiempo real sin redondear cada fotograma a un número de pasos.
const Partida := preload("res://simulacion/partida.gd")
var partida: Partida
var pausado := false
var _pendiente := 0.0

func _init(config: Dictionary, semilla: int) -> void:
	partida = Partida.new(config, semilla)

func actualizar(segundos: float) -> void:
	if pausado or not partida.en_marcha() or not is_finite(segundos) or segundos <= 0.:
		return
	_pendiente += segundos * Partida.HZ
	# El margen solo absorbe el error binario al sumar fracciones de un paso.
	while _pendiente >= 1. - 1e-9 and not partida.terminada():
		partida.avanzar()
		_pendiente -= 1.

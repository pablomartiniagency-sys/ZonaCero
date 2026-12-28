extends "res://../pruebas/f01_partida_v2.gd"

class Hitos extends Premios:
	func registrar_victoria_final(id: String) -> bool:
		if not super.registrar_victoria_final(id): return false
		if victorias_finales == 1: componentes_extra += 8
		return true

class Apoyo extends "res://../pruebas/f01_mando_v2.gd":
	func _impacto(p: Partida, z: Dictionary, potencia: int, fuente: String) -> void:
		var factor := 4 if fuente == "bajas_torreta" else 7
		var base := potencia + 4 * p.zona * p.zona
		super._impacto(p, z, base * factor, fuente)

func adoptar_inicio(origen: PartidaBase) -> bool:
	if not super.adoptar_inicio(origen): return false
	maestria = Hitos.new()
	return maestria.cargar(origen.maestria.guardar(), descubrimiento.componentes_gastados())

func _coste_equipo_v2(clase: String, coste: int) -> int:
	return roundi(coste * (1.0 + 0.02 * clampi(desplegados_clase(clase)-1, 0, 10)))

func _entrada() -> void:
	var inicio := _enemigos.size()
	super._entrada()
	if zona < 3: return
	# Una avanzadilla por cada ocho entradas acorta el tiempo para reaccionar.
	for i in range(inicio, _enemigos.size()):
		if (_salidos - _enemigos.size() + i) % 8 == 0:
			_enemigos[i].distancia = roundi(_enemigos[i].distancia * 0.35)

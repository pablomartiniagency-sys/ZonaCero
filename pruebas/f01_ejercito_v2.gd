extends "res://simulacion/partida.gd"
## Experimento F01. Un registro real de combate por plaza, incluso para los
## refuerzos de clase. El puesto de un caído se libera al cambiar de zona.
const PLAZAS_V2 := [4, 6, 9, 10, 15, 21, 25, 34, 43, 50, 62, 70]
const TECHO_V2 := [10, 25, 50, 80]
const CUPO_PCT_V2 := {
	"voluntario": 30, "exploradora": 40, "cazador": 30,
	"soldado": 25, "francotiradora": 15, "comando": 10
}
const REFUERZO_V2 := {
	"voluntario": 31, "exploradora": 60, "cazador": 100,
	"soldado": 160, "francotiradora": 330, "comando": 550
}

func capacidad_v2() -> int:
	var extra := 2 * (era_efectiva() + campamento.obras.size())
	return mini(TECHO_V2[zona / 3], int(PLAZAS_V2[zona]) + extra)

func tope_clase_campana(clase: String) -> int:
	if not CUPO_PCT_V2.has(clase): return 0
	var minimo := 2 if clase == "voluntario" else 1
	return maxi(minimo, ceili(capacidad_v2() * int(CUPO_PCT_V2[clase]) / 100.0))

func estado_recluta_clase(clase: String) -> Dictionary:
	var puestos := 0
	for d in _defensores:
		if d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario") == clase:
			puestos += 1
	var tope := tope_clase_campana(clase)
	var vivos := desplegados_clase(clase)
	var ronda := int(DescD04.RONDAS_RECLUTA.get(clase, 1))
	var precio := int(EqD02.COSTE_RECLUTA.get(clase, 0))
	if puestos > 0:
		# La primera unidad establece la escuadra. Los refuerzos comparten equipo.
		var factor := 1.12 if clase == "voluntario" else 1.065
		precio = roundi(int(REFUERZO_V2[clase]) * pow(factor, puestos - 1))
	var descuento := int(constelacion.bonos().recluta_desc_pct)
	var coste := roundi(precio * (100 - descuento) / 100.0)
	var motivo := ""
	if not _expedicion or tope == 0 or not descubrimiento.es_conocida(clase):
		motivo = "Clase bloqueada"
	elif not en_marcha(): motivo = "Disponible al iniciar combate"
	elif zona + 1 < ronda: motivo = "Disponible en ronda %d" % ronda
	elif _defensores.size() >= capacidad_v2(): motivo = "Guarnición completa"
	elif puestos >= tope: motivo = "Baja · próxima zona" if vivos < puestos else "Al tope"
	elif _saldo < coste: motivo = "Faltan %d m" % (coste - _saldo)
	return {"puede":motivo.is_empty(), "coste":coste, "desplegados":vivos, "tope":tope,
		"ronda_min":ronda, "motivo":"Reclutar · %d m" % coste if motivo.is_empty() else motivo}

func _incorporar_clase_campana(clase: String) -> void:
	match clase:
		"voluntario": _incorporar()
		"exploradora": _exploradora()
		_: super._incorporar_clase_campana(clase)

# Se conserva el reclutamiento de Partida. Valida el doble clic, consulta el
# estado anterior y cobra una sola vez antes de incorporar al nuevo defensor.
# Las mejoras son compartidas. Recargo del 5 % por cada puesto vivo adicional,
# limitado al 50 %. Las altas posteriores no generan cargos retroactivos.
func _coste_equipo_v2(clase: String, coste: int) -> int:
	var extra := clampi(desplegados_clase(clase) - 1, 0, 10)
	return roundi(coste * (100 + 5 * extra) / 100.0)

func comprar_pieza_campana(clase: String, pieza: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase): return false
	var descuento := int(constelacion.bonos().equipo_desc_pct)
	var coste := _coste_equipo_v2(clase, EqD02.coste_pieza(clase, pieza, descuento))
	if saldo_equipo() < coste: return false
	if not armamento.comprar_pieza(clase, pieza, coste, zona + 1, descuento).ok: return false
	_saldo -= coste
	_ejercito_activo = true
	_equipar_pieza(clase, pieza)
	return true

func comprar_espec_campana(clase: String, nodo: String) -> bool:
	if not _expedicion or not descubrimiento.es_conocida(clase): return false
	var rama: String = armamento.rama_activa[clase]
	if rama.is_empty() or nodo not in EqD02.ORDEN_ESPEC: return false
	var coste := _coste_equipo_v2(clase, EqD02.coste_especialidad(clase, rama, nodo))
	if saldo_equipo() < coste: return false
	if not armamento.comprar_especialidad(clase, nodo, coste).ok: return false
	_saldo -= coste
	_ejercito_activo = true
	return true

extends RefCounted
## Una cuenta de El Pinar vive únicamente mientras se mantiene abierta la prueba.
## Reutiliza el registro de hitos y la tienda de Veteranía de la campaña V2.2.
const Economia := preload("res://../pruebas/f01_partida_v2.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

var _cuenta := Economia.Premios.new()
var _activo: Campo
var herramientas: int:
	get: return _cuenta.componentes_disponibles()
var meritos: int:
	get: return _cuenta.meritos_disponibles()
var botiquin: bool:
	get: return _cuenta.nivel_veterania("voluntario", "rescate") > 0

func iniciar(campo: Campo) -> bool:
	if _activo != null or campo.fin or campo.paso != 0: return false
	_activo = campo
	if botiquin:
		var bonos := _cuenta.bonos_combate(["voluntario"])
		campo.salud[0] += roundi(campo.salud[0] * int(bonos.pv_pct) / 100.0)
		for i in campo.muro.size():
			campo.muro[i] += int(bonos.muro_pv)
	return true

func resolver(campo: Campo) -> bool:
	if campo != _activo or not campo.fin: return false
	var antes_h := herramientas
	var antes_m := meritos
	if campo.victoria:
		_cuenta.registrar_liberacion(1)
	elif _cuenta.zonas_liberadas == 0 and campo.bajas * 2 >= Campo.JEFE:
		# En esta prueba de una sola zona, el récord de derrota exige media
		# horda y solo se puede cobrar una vez antes de liberar el aserradero.
		_cuenta.registrar_derrota(1, "pinar_media_horda")
	campo.herramientas = herramientas - antes_h
	campo.meritos = meritos - antes_m
	_activo = null
	return true

func comprar() -> bool:
	if _activo != null or botiquin: return false
	return _cuenta.comprar_veterania("voluntario", "rescate", 1).ok

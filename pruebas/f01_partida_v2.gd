extends "res://../pruebas/f01_ejercito_v2.gd"
## Solo laboratorio. Las curvas dependen de la zona y nunca del tamaño del
## ejército, del perfil o del saldo. Los 24M recorren el perímetro de producción.
const PartidaBase := preload("res://simulacion/partida.gd")
const PRESION := [100, 110, 125, 150, 175, 205, 250, 300, 360, 410, 470, 540]
const JEFES := [100, 115, 135, 165, 190, 225, 270, 325, 380, 450, 520, 600]
var _lider_escalado := -1

# Maestría usa el registro de hitos existente para que cada premio sea único.
# El retorno de Reloj conserva ese registro. Nunca se escribe en un perfil.
class Premios extends "res://simulacion/maestria.gd":
	func registrar_liberacion(numero: int) -> bool:
		if not super.registrar_liberacion(numero): return false
		if numero % 3 == 0: componentes_extra += 1
		if numero == 12: componentes_extra += 4
		return true

	func registrar_derrota(numero: int, id: String) -> bool:
		if not super.registrar_derrota(numero, id): return false
		var record := int(eventos_registrados.get("v2_derrota", 0))
		var mejora := numero > record
		eventos_registrados["v2_derrota"] = maxi(record, numero)
		# Sustituye el premio lineal heredado por regiones cerradas y récord.
		componentes_extra += int((numero - 1) / 3) + int(mejora) - numero
		var meritos := int(mejora) + int(numero >= 4) + int(numero >= 10)
		eventos_registrados["v2_meritos"] = int(eventos_registrados.get("v2_meritos", 0)) + meritos
		return true

	func meritos_totales() -> int:
		return super.meritos_totales() - 3 * derrotas + int(eventos_registrados.get("v2_meritos", 0))

# El saldo histórico de la campaña básica aún computa 3 méritos y un
# componente por ronda al caer. Solo Maestría lleva la contabilidad V2.
func componentes_campana() -> int:
	sincronizar_ejercito()
	return maestria.componentes_disponibles(descubrimiento.componentes_gastados()) - constelacion.componentes_gastados() - campamento.componentes_gastados()

func meritos_campana() -> int:
	sincronizar_ejercito()
	return maestria.meritos_disponibles() - constelacion.meritos_gastados()

func adoptar_inicio(origen: PartidaBase) -> bool:
	# La partida recién construida por Reloj ya contiene las pasivas, rescate,
	# semilla y progreso de la cuenta. Conservar su estado solo antes de salir.
	if not origen.preparando() or origen.paso_actual() != 0: return false
	for k in ["campana_extendida","tranquilo","veterania","veterania_inicial","base","obras","anterior","despliegue",
			"record_inicial","progreso","descubrimiento","constelacion","campamento","mundo","_ejercito_activo","_saldo","_datos","_tramos"]:
		set(k, origen.get(k))
	maestria = Premios.new()
	return maestria.cargar(origen.maestria.guardar(), descubrimiento.componentes_gastados())

func aplicar_bonos_inicio_ronda() -> void:
	super.aplicar_bonos_inicio_ronda()
	if _paso != 0 or _lider_escalado == zona: return
	_lider_escalado = zona
	_datos.lider = _datos.lider.duplicate(true)
	_datos.lider.vida = ceili(_datos.lider.vida * int(JEFES[zona]) / 100.0)
	# En los duelos las fases obligatorias se mantienen. El golpe escala menos
	# que la vida para conservar el valor de reparar y de reducir contraataques.
	for ataque in _datos.lider.ataques:
		ataque.dano = ceili(ataque.dano * (1.0 + 0.075 * zona))

func _entrada() -> void:
	var desde := _enemigos.size()
	super._entrada()
	if zona == 0: return
	for i in range(desde, _enemigos.size()):
		var z := _enemigos[i]
		var factor := int(PRESION[zona]) * 0.01
		z.vida = ceili(int(z.vida) * factor)
		z.vida_max = ceili(int(z.vida_max) * factor)
		if z.has("tipo"):
			z.tipo = z.tipo.duplicate()
			z.tipo.vida = z.vida_max
			z.tipo.golpe = ceili(int(z.tipo.golpe) * (1.0 + 0.06 * zona))

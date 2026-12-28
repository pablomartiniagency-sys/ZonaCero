extends SceneTree
## Contratos de la variante en memoria. Son pruebas de hitos, sin simular bajas.
const V2 := preload("res://../pruebas/f01_partida_v2.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
var fallos := 0

func _init() -> void:
	var a := V2.Premios.new()
	_comprobar(a.registrar_derrota(1, "1") and not a.registrar_derrota(1, "1"), "Premio duplicado")
	_comprobar(a.registrar_derrota(1, "2"), "Segundo intento")
	_comprobar(a.componentes_totales() == 1 and a.meritos_totales() == 1, "Derrotas rápidas repetidas")
	var b := V2.Premios.new()
	for zona in range(1, 13):
		_comprobar(b.registrar_liberacion(zona) and not b.registrar_liberacion(zona), "Doble liberación")
	_comprobar(b.registrar_victoria_final("1") and not b.registrar_victoria_final("1"), "Victoria duplicada")
	_comprobar(b.componentes_totales() == 27 and b.meritos_totales() == 30, "Primera victoria")
	for zona in range(1, 13):
		var parcial := V2.Premios.new()
		for previa in range(1, zona): parcial.registrar_liberacion(previa)
		parcial.registrar_derrota(zona, "1")
		_comprobar(parcial.componentes_totales() < b.componentes_totales(), "Perder da tantos componentes como ganar en Z%d" % zona)
		_comprobar(parcial.meritos_totales() < b.meritos_totales(), "Méritos por derrota en Z%d" % zona)
		if zona == 11:
			_comprobar(parcial.componentes_totales() == 23, "Premio al caer en Ciudad Central")
		_dos_cargas(parcial)
	for zona in range(1, 13):
		b.registrar_jefe_postcampana(zona % 3 == 0, "v2_%d" % zona)
		b.registrar_liberacion(zona)
	b.registrar_victoria_final("2")
	_comprobar(b.componentes_totales() == 59 and b.meritos_totales() == 36, "Segunda victoria")
	_dos_cargas(b)
	_retorno()
	print("F01 · Premios y retorno V2 · %d fallos" % fallos)
	quit(1 if fallos else 0)

func _dos_cargas(premios: V2.Premios) -> void:
	var copia := V2.Premios.new()
	for i in 2:
		_comprobar(copia.cargar(premios.guardar()), "Carga de Maestría")
		_comprobar(copia.guardar() == premios.guardar() and copia.meritos_totales() == premios.meritos_totales()
			and copia.componentes_totales() == premios.componentes_totales(), "Cambió la recompensa al cargar")
		premios = copia

func _retorno() -> void:
	var config := Catalogo.cargar("expedicion_pinar")
	var reloj := Reloj.new(config, 19026)
	reloj.partida.campana_extendida = true
	for vuelta in 3:
		if vuelta > 0: reloj.nueva_expedicion()
		var p := V2.new(config, reloj.semilla_inicial)
		_comprobar(p.adoptar_inicio(reloj.partida), "Restaurar cuenta V2")
		reloj.partida = p
		p.aplicar_bonos_inicio_ronda()
		if vuelta == 1:
			_comprobar(p.construir_obra_campamento("almacen_camp").ok, "Recuperación tras derrota")
		_comprobar(p.reclutar(), "Reclutamiento inicial")
		while p.en_marcha() and p.paso_actual() < 18000:
			p.avanzar()
			p.extraer_eventos()
		_comprobar(p.terminada() and not p._parte.sellado, "Se esperaba una derrota en Z1")
		_comprobar(p.componentes_campana() == int(vuelta == 0) and p.meritos_campana() == 1, "El saldo anterior reapareció")

func _comprobar(bien: bool, mensaje: String) -> void:
	if not bien:
		fallos += 1
		push_error(mensaje)

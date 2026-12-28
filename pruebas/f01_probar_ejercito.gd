extends SceneTree
## Pruebas unitarias V2 en memoria. Aquí se inyectan monedas y permisos de clase
## para probar límites por separado. Estas cuentas no se usan en el informe.
const Ejercito := preload("res://../pruebas/f01_ejercito_v2.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Equipo := preload("res://datos/equipo.gd")
var fallos := 0

func _init() -> void:
	_relevo()
	_tope_y_equipo()
	print("F01 · Ejército V2 · %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)

func _comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _nueva() -> Ejercito:
	var p := Ejercito.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	var antes := p._saldo
	_comprobar(p.reclutar() and antes - p._saldo == 25, "Apertura por 25")
	return p

func _alta(p: Ejercito, clase: String, coste: int) -> void:
	var antes := p._saldo
	var n := p._defensores.size()
	var precio := int(p.estado_recluta_clase(clase).coste)
	_comprobar(precio == coste, "Precio anunciado de " + clase)
	_comprobar(p.reclutar_clase_campana(clase), "Reclutar " + clase)
	_comprobar(p._defensores.size() == n + 1 and antes - p._saldo == coste, "Plaza y pago de " + clase)

func _relevo() -> void:
	var p := _nueva()
	_comprobar(p.capacidad_v2() == 4 and p.tope_clase_campana("voluntario") == 2, "Plazas iniciales")
	p._saldo = 30
	_comprobar(not p.reclutar_clase_campana("voluntario") and p._saldo == 30, "Saldo insuficiente")
	p._saldo = 1000
	_alta(p, "voluntario", 31)
	_comprobar(not p.reclutar_clase_campana("voluntario"), "Tope inicial de Voluntarios")
	_comprobar(not p.reclutar_clase_campana("exploradora"), "Clase sin descubrir")
	p.descubrimiento.conocidas.append_array(["exploradora", "cazador"])
	_comprobar(not p.reclutar_clase_campana("cazador"), "Ronda mínima")
	_alta(p, "exploradora", 160)
	_alta(p, "exploradora", 60)
	p._defensores[0].vida = 0
	_comprobar(not p.reclutar_clase_campana("voluntario") and p._saldo == 749, "No repone al caído en combate")
	p.tranquilo = true
	while p.en_marcha() and p.paso_actual() < 18000:
		p.avanzar()
		p.extraer_eventos()
	_comprobar(p._parte.get("sellado", false) and p.descansar() and p.siguiente(), "Viaje real a Las Eras")
	_comprobar(p.voluntarios() == 1 and p.desplegados_clase("exploradora") == 2, "Mantener supervivientes")
	_alta(p, "voluntario", 31)

func _tope_y_equipo() -> void:
	var p := _nueva()
	p.zona = 11
	p.era_ensayo = 3
	_comprobar(p.capacidad_v2() == 76, "Era Mando sin obras")
	p.campamento.obras.append_array(["estacas_camp", "almacen_camp"])
	_comprobar(p.capacidad_v2() == 80, "Cupo final con dos obras")
	p.descubrimiento.conocidas = Equipo.CLASES.duplicate()
	# Precio de referencia de esta composición, incluido el recluta inicial.
	p._saldo = 22226 - 25
	var reparto := [20, 20, 15, 12, 8, 5]
	for i in Equipo.CLASES.size():
		var clase: String = Equipo.CLASES[i]
		for j in range(p.desplegados_clase(clase), reparto[i]):
			_alta(p, clase, int(p.estado_recluta_clase(clase).coste))
		_comprobar(p.desplegados_clase(clase) == reparto[i], "Puestos efectivos de " + clase)
	_comprobar(p._defensores.size() == 80 and p.estadisticas().size() == 80, "80 registros individuales")
	_comprobar(p._saldo == 0, "20/20/15/12/8/5 por 22.226 monedas")
	for i in p._defensores.size():
		_comprobar(p._defensores[i].id == i + 1, "ID de defensor individual")
	p._saldo = 10000
	var saldo := p._saldo
	for clase in Equipo.CLASES:
		_comprobar(not p.reclutar_clase_campana(clase) and p._saldo == saldo, "Tope general sin cobro")
	for pieza in Equipo.PIEZAS:
		var coste := roundi(1.5 * Equipo.coste_pieza("voluntario", pieza))
		p._saldo = coste - 1
		_comprobar(not p.comprar_pieza_campana("voluntario", pieza) and p._saldo == coste - 1, "Pieza sin crédito")
		p._saldo = coste
		_comprobar(p.comprar_pieza_campana("voluntario", pieza) and p._saldo == 0, "Precio de " + pieza)
	_comprobar(p.elegir_rama_campana("voluntario","perforante"), "Rama desbloqueada")
	var primer_nodo: String = Equipo.ORDEN_ESPEC[0]
	var base := Equipo.coste_especialidad("voluntario", "perforante", primer_nodo)
	p._saldo = roundi(1.5 * base) - 1
	_comprobar(not p.comprar_espec_campana("voluntario", primer_nodo), "Especialidad sin crédito")
	p._saldo += 1
	_comprobar(p.comprar_espec_campana("voluntario", primer_nodo) and p._saldo == 0, "Precio de rama")
	p._saldo = 1000
	_comprobar(not p.comprar_espec_campana("voluntario", primer_nodo) and p._saldo == 1000, "Sin cobro duplicado")

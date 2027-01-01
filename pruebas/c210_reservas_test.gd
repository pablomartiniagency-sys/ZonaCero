extends "res://../pruebas/c209_reservas_test.gd"
## Reutiliza las cuentas temporales de C20.9. Las victorias sintéticas aíslan
## la contabilidad y las bonificaciones de la duración de las oleadas.

func _victoria(r: Reservas, c: Campo) -> void:
	c.fin = true
	c.victoria = true
	c.bajas = c.TOTAL
	_exigir(r.resolver(c) and not r.resolver(c), "Cierre único de zona %d" % c.zona)

func _desbloquear() -> void:
	var r := Temporal.new(carpeta)
	var c := Campo.new()
	_exigir(r.cargar(1), "Abrir perfil de prueba")
	for z in range(1,6):
		if z > 1: _exigir(c.continuar(19025+z), "Continuar a Z%d" % z)
		if z <= 4:
			for rama in Reservas.RAMAS_VETERANOS:
				_exigir(r.coste(rama) == 0 and not r.adquirir(rama), "Esperar a liberar San Román")
		_exigir(r.iniciar(c), "Iniciar Z%d" % z)
		_exigir(not r.adquirir("aguante") and not r.adquirir("guardia"), "Bloquear gasto en batalla")
		if z == 5:
			_exigir(c.salud[0] == 116, "Aguante se suma a la pasiva de Voluntario")
		c.xp[0] += 1
		_victoria(r,c)
		if z == 4:
			_exigir(r.meritos == 8 and r.aguante + r.guardia == 0, "Sin compras automáticas")
			var h := r.herramientas
			_exigir(r.adquirir("aguante") and r.meritos == 3 and r.herramientas == h, "Pagar con méritos")
			_exigir(not r.adquirir("guardia") and r.meritos == 3, "Sin crédito")
	_exigir(r.adquirir("guardia") and r.meritos == 0, "Completar la segunda rama")
	r = _doble_carga(1,1)
	_exigir(r.liberadas == 5 and r.aguante == 1 and r.guardia == 1 and r.meritos == 0, "Recuperar tras Z5")
	c.iniciar(19026)
	_exigir(r.iniciar(c) and c.muro[0] == 155 and c.salud[0] == 100, "Reiniciar galones sin perder las ramas")

func _perfil_v3() -> Dictionary:
	return {"version":3, "perfil":2, "liberadas":4, "derrotas":0, "botiquin":1,
		"ejercito":0, "artilleria":0, "aserradero":1, "objetivos_h":1, "objetivos_m":175,
		"convoy_motor":1, "convoy_blindaje":0, "convoy_capacidad":0, "convoy_arma":0,
		"especializacion":1, "logistica":1, "etapa_heredada":3}

func _validar_v4() -> void:
	var r := Temporal.new(carpeta)
	var d := _perfil_v3()
	_escribir(r,d)
	_exigir(r._sustituir(r._ruta(2), "truncado"), "Truncar perfil aislado")
	_exigir(r.cargar(2) and r.recuperado and r.guardado_ok, "Migrar desde copia v3")
	r = _doble_carga(2,3)
	_exigir(r._datos(2).version == 4 and r.guardia + r.aguante == 0, "Migrar sin compras")
	_exigir(r.botiquin and r.especializacion == 1 and r.logistica == 1 and r.chasis == 2, "Conservar inversiones")
	var h := r.herramientas
	_exigir(r.meritos == 180, "Conservar saldo anterior")
	var c := Campo.new()
	_exigir(r.iniciar(c) and not r.adquirir("aguante") and not r.adquirir("guardia"), "Bloquear gasto incluso con saldo")
	c.fin = true
	c.aliados = 0
	_exigir(r.resolver(c) and r.meritos == 180, "Derrota en zona liberada sin alterar reservas")
	for rama in ["guardia","aguante"]:
		for precio in [5,10,16,24,35]:
			var saldo := r.meritos
			_exigir(r.coste(rama) == precio and r.adquirir(rama), "Escalado de "+rama)
			_exigir(r.meritos == saldo-precio and r.herramientas == h, "Descontar coste exacto")
		_exigir(r.coste(rama) == 0 and not r.adquirir(rama), "Tope de "+rama)
	_exigir(r._sustituir(r._ruta(2), "truncado") and r.cargar(2) and r.recuperado, "Restaurar v4")
	r = _doble_carga(2,3)
	_exigir(r.aguante == 5 and r.guardia == 5 and r.meritos == 0, "Recuperar topes y saldo")
	_efectos(r)
	# Un perfil con suma de control válida también debe respetar los desbloqueos.
	d.guardia = 1
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar compra anticipada en v3")
	d.version = 4
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar v4 incompleto")
	d.aguante = 6
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar nivel inválido")
	d.aguante = 5
	d.liberadas = 3
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar ramas antes de liberar Z4")
	d.liberadas = 4
	d.objetivos_m = 0
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar deuda en méritos")

func _efectos(r: Reservas) -> void:
	var c := Campo.new()
	c.oro = 2000
	for i in 6: _exigir(c.reclutar(1), "Reclutar Exploradora")
	for d in c.reclutas: c.xp[d] = 1 if d == 6 else 2
	for i in 3: _exigir(c.mejorar_defensa(), "Preparar escudero")
	var j: int = c.ORDEN_ESCUDEROS[0]
	var base := c.muro[0]
	var escudo := c.muro[j]
	var potencia := c.dano_clase(1)
	_exigir(r.iniciar(c) and not r.iniciar(c), "Aplicar bonos una sola vez")
	_exigir(c.salud[0] == 131 and c.salud[1] == 125 and c.salud[6] == 105, "Aguante según galones tras botiquín")
	_exigir(c.dano_clase(1) == potencia, "Daño intacto")
	_exigir(c.muro[0] == base+2+50 and c.muro[j] == escudo+50, "Guardia con un máximo de cinco veteranos")
	_exigir(c.muro[j] == c.maximo_muro(j) and c.muro[0] == c.maximo_muro(0), "Topes compatibles con reparaciones")
	_victoria(r,c)
	_exigir(c.continuar(19027) and r.iniciar(c), "Trasladar veteranos")
	_exigir(c.muro[j] == escudo+50 and c.salud[1] == 125, "Sin duplicar salud ni escudos")
	_victoria(r,c)

func _initialize() -> void:
	carpeta = ProjectSettings.globalize_path("res://../capturas/c210/reservas_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(carpeta) != OK: return quit(1)
	_desbloquear()
	_validar_v4()
	if fallos == 0:
		var r := Temporal.new(carpeta)
		for perfil in [1,2]:
			for sufijo in ["", ".bak"]:
				DirAccess.remove_absolute(r._ruta(perfil) + sufijo)
		DirAccess.remove_absolute(carpeta)
	print("C20.10 · Veteranía V2, Z5, migración v3, respaldo y doble carga · ",fallos," fallos")
	quit(int(fallos>0))

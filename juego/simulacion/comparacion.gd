extends RefCounted
## Mismas reglas y reloj que en el combate visible, cada fila con su propio estado.
const Reloj := preload("res://simulacion/reloj.gd")
const OPCIONES := ["base", "carabina", "refuerzo"]

static func ejecutar(datos: Dictionary, semilla: int, segundo := 1) -> Array[Dictionary]:
	var filas: Array[Dictionary] = []
	for opcion in OPCIONES:
		var reloj := Reloj.new(datos, semilla)
		if not reloj.iniciar_repeticion(opcion,segundo): return []
		# Límite defensivo para el ensayo corto si se cambia el catálogo.
		reloj.actualizar(120.)
		if not reloj.partida.terminada(): return []
		var fila := reloj.partida.instantanea()
		fila.opcion = opcion
		fila.coste = datos.ola.saldo - datos.aliado.coste + fila.bajas * datos.enemigo.monedas - fila.monedas
		fila.tiempo = float(fila.paso)/reloj.partida.HZ
		filas.append(fila)
	return filas

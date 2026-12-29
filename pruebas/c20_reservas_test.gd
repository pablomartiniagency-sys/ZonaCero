extends SceneTree
## Prueba aislada del cierre, los reintentos y la inversión manual en Veteranía.
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

var cuenta := Reservas.new()
var c := Campo.new()
var fallos := 0

func _comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _abrir() -> void:
	c.iniciar(19026)
	_comprobar(cuenta.iniciar(c), "No abre la defensa")
	_comprobar(not cuenta.iniciar(c), "Bonos duplicados")
	_comprobar(not cuenta.comprar(), "Compra durante el combate")
	_comprobar(not cuenta.resolver(c), "Premio antes del final")
	_comprobar(c.oro == 36, "Oro heredado")

func _cerrar(bajas: int, h: int, m: int) -> void:
	c.bajas = bajas
	c.fin = true
	c.victoria = bajas == Campo.TOTAL
	c.aliados = int(c.victoria)
	c.herramientas = 1
	c.meritos = 2 if c.victoria else 1
	_comprobar(cuenta.resolver(c), "No cierra la defensa")
	_comprobar(not cuenta.resolver(c), "Doble cierre")
	_comprobar(c.herramientas == h and c.meritos == m, "Premio incorrecto con %d bajas" % bajas)

func _init() -> void:
	_comprobar(not cuenta.comprar(), "Compra sin méritos")
	_abrir()
	_cerrar(89, 0, 0)
	_abrir()
	_cerrar(90, 1, 1)
	_abrir()
	_cerrar(180, 0, 0)
	_comprobar(cuenta.herramientas == 1 and cuenta.meritos == 1 and not cuenta.botiquin, "Se gastaron reservas")
	_comprobar(cuenta.comprar() and cuenta.botiquin and not cuenta.comprar(), "Compra de Botiquín rápido")
	_comprobar(cuenta.herramientas == 1 and cuenta.meritos == 0, "Coste incorrecto")
	for i in 2:
		_abrir()
		_comprobar(c.salud[0] == 106 and c.muro.count(157) == c.muro.size(), "Efecto de la mejora")
		_comprobar(c.reclutar() and c.salud[1] == 100, "El recluta recibe el bono inicial")
		_cerrar(Campo.TOTAL, 1-i, 2*(1-i))
	_comprobar(cuenta.herramientas == 2 and cuenta.meritos == 2, "Saldo tras repetir")
	cuenta = Reservas.new()
	_abrir()
	_comprobar(c.salud[0] == 100 and c.muro[0] == 155 and cuenta.meritos == 0 and cuenta.herramientas == 0, "Sesión contaminada")
	_cerrar(Campo.TOTAL, 1, 2)
	_abrir()
	_cerrar(180, 0, 0)
	print("C20 · Reservas de sesión · ", fallos, " fallos")
	quit(int(fallos > 0))

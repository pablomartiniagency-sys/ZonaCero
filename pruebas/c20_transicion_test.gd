extends SceneTree
## Ejercicio aislado de C20 sin perfiles ni reservas de campaña.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
var c := Campo.new()
var fallos := 0

func _comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _defender(perfil: String) -> void:
	var bot := Ordenes.new(19026)
	var inicial := c.oro
	var gasto := 0
	while not c.fin and c.paso < 10800:
		var reclutas := c.reclutas
		var precio := c.precio
		var torre := c.nivel
		var coste := c.precio_torreta
		bot.actuar(c, perfil)
		if c.reclutas > reclutas: gasto += precio
		if c.nivel > torre: gasto += coste
		c.avanzar()
	_comprobar(c.fin, "Tiempo agotado")
	var ingresos := mini(c.bajas, Campo.JEFE) + 30 * int(c.bajas == Campo.TOTAL)
	_comprobar(c.oro + gasto == inicial + ingresos + c.oro_madera + c.bonus, "Oro descuadrado")
	print("Zona ", c.zona, " · ", perfil, " · bajas ", c.bajas, " · supervivientes ", c.aliados, " · oro ", c.oro)

func _probar_mejoras() -> void:
	c.iniciar(19026)
	c.aplicar_mejoras(6, 8, 5)
	c.aplicar_mejoras(4, 4, 4)
	_comprobar(c.muro[0] == 180 and c.salud[0] == 120, "Blindaje incorrecto o duplicado")
	_comprobar(c.reclutar() and c.salud[1] == 120, "Recluta sin blindaje")
	c.vida[0] = 1000
	c._herir(0, 100, 0, Vector2.ZERO)
	_comprobar(c.vida[0] == 852, "Daño de Ejército")
	c._herir(0, 155, 4, Vector2.ZERO)
	_comprobar(c.vida[0] == 830, "Daño de Artillería")
	c._detonar(c.pos[0], 1, 133.)
	_comprobar(c.vida[0] == 580, "El explosivo manual recibió un bono de daño")
	c.muro[0] = 0
	c.muro[1] = 130
	c.muro[2] = 173
	c.paso = Campo.INICIOS[1]
	c._entradas()
	c._entradas()
	_comprobar(c.muro[0] == 0 and c.muro[1] == 150 and c.muro[2] == 180, "Reparación entre oleadas")
	_comprobar(c.oro_madera == 5, "Doble cobro de madera")
	c.aplicar_mejoras(0, 0, 0)
	_comprobar(c.salud[0] == 120, "Cambio de mejoras durante la defensa")

func _init() -> void:
	_probar_mejoras()
	c.iniciar(19026)
	_comprobar(not c.piedralba(20261), "Salto antes de acabar")
	_defender("testigo")
	_comprobar(not c.victoria and not c.piedralba(20261), "Salto tras perder")
	c.iniciar(19026)
	var pv_inicial := c.vida[0]
	_defender("mixto")
	var saldo := c.oro
	var vivos := c.aliados
	var torre := c.nivel
	_comprobar(c.victoria and c.piedralba(19026), "No abre Piedralba")
	_comprobar(c.zona == 2 and c.paso == 0 and c.bajas == 0 and not c.fin, "Estado de zona heredado")
	_comprobar(c.nivel == torre and c.oro == saldo and c.bonus == 0 and c.oro_madera == 0, "Equipo o caja heredados incorrectos")
	_comprobar(c.aliados == vivos and c.reclutas == vivos and c.salud.count(100) == vivos, "Relevo de supervivientes")
	_comprobar(c.vida[0] > pv_inicial and c.vida_jefe_max > 8400, "Segunda zona sin dificultad adicional")
	_comprobar(not c.piedralba(20261), "Doble transición")
	c.aplicar_mejoras(4, 4, 4)
	_defender("mixto")
	_comprobar(c.victoria and c.oro_madera == 15 and not c.piedralba(20261), "Cierre de Piedralba")
	c.iniciar(19026)
	_comprobar(c.zona == 1 and c.oro == 36 and c.aliados == 1 and c.nivel == 1, "Expedición contaminada")
	_comprobar(c.salud[0] == 100 and c.muro[0] == 155 and c.oro_madera == 0, "Bonificaciones heredadas")
	print("C20 · Transición · ", fallos, " fallos")
	quit(int(fallos > 0))

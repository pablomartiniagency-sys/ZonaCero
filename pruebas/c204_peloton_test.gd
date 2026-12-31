extends SceneTree
## Prueba aislada del reclutamiento sin perfiles ni reservas.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
var c := Campo.new()
var fallos := 0

func _verificar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _compras() -> void:
	_verificar(c.precio_clase(0) == 31 and c.oro == 36, "Arranque")
	_verificar(not c.reclutar(1) and not c.reclutar(6) and not c.reclutar(-2), "Compra inválida")
	_verificar(c.oro == 36 and c.reclutas == 1 and c.clases.size() == 1, "Cobro indebido")
	_verificar(c.reclutar(0) and c.precio_clase(0) == 32 and c.oro == 5, "Voluntario")
	c.oro = 500
	for clase in [5, 1, 4, 3, 2]:
		var inicial := c.oro
		var precio: int = [0, 45, 60, 85, 110, 150][clase]
		_verificar(c.precio_clase(clase) == precio and c.reclutar(clase), "Recluta %d" % clase)
		_verificar(c.arma_soldado(c.reclutas - 1) == clase and c.oro == inicial - precio, "Tropa %d" % clase)
	c.oro = 500
	_verificar(c.reclutas == 7 and not c.reclutar(3) and c.oro == 500, "Límite")
	# Cae el fundador y dos especialistas. Los supervivientes cambian de
	# puesto durante el descanso, pero conservan sus armas y su orden.
	for d in [0, 3, 4]:
		c.salud[d] = 0
		c.aliados -= 1
	c.fin = true
	c.victoria = true
	_verificar(c.piedralba(19027), "Transición")
	_verificar(c.clases == PackedInt32Array([0,5,3,2]) and c.oro == 500, "Clases supervivientes")
	_verificar(c.reclutar(4) and c.arma_soldado(4) == 4, "Relevo")
	c.iniciar(19026)
	_verificar(c.clases == PackedInt32Array([0]) and c.oro == 36, "Reinicio")
	for d in range(1, Campo.LIMITE):
		c.oro = c.precio
		_verificar(c.reclutar() and c.arma_soldado(d) == Campo.ARMAS[d] and c.oro == 0, "Compatibilidad C20.3")

func _tiro(clase: int) -> void:
	c.iniciar(19026)
	c.oro = 200
	c.aplicar_mejoras(2, 0, 0)
	_verificar(c.reclutar(clase), "Alta de tirador")
	# Blanco único al alcance. Desactivar el primer Voluntario para
	# comprobar el disparo real y el daño con dos niveles de Ejército.
	c.proximo[0] = 100
	c.pos[0] = Vector2(850, 564)
	c.vida[0] = 1000
	c.paso = c.proximo[1]
	c._indexar()
	c._fuego()
	var tiros := c.bombas if clase == 5 else c.disparos
	_verificar(tiros.size() == 1 and tiros[0].arma == clase, "Arma del disparo %d" % clase)
	if clase == 5:
		c.paso += 22
		c.pos[0].x += 88.
		c._indexar()
		c._fuego()
	_verificar(1000 - c.vida[0] == c.dano_clase(clase), "Daño real %d" % clase)

func _init() -> void:
	_compras()
	for clase in Campo.NOMBRES_CLASE.size(): _tiro(clase)
	print("C20.4 · Reclutamiento, disparos y traslado · ", fallos, " fallos")
	quit(int(fallos > 0))

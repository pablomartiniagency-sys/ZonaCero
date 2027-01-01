extends SceneTree
## Integración de la ruta y la cuenta con cierres sintéticos, sin simular la horda.
## Ni los perfiles ni las copias de seguridad salen de la carpeta de la prueba.
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

class Temporal extends Reservas:
	var carpeta: String
	func _init(destino: String) -> void:
		carpeta = destino
	func _ruta(perfil: int) -> String:
		return carpeta.path_join("perfil_%d.json" % perfil)

var carpeta := ProjectSettings.globalize_path("res://../capturas/c207/reservas_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
var fallos := 0

func _exigir(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _victoria(r: Temporal, c: Campo, premio: int) -> void:
	c.fin = true
	c.victoria = true
	c.bajas = Campo.TOTAL
	_exigir(r.resolver(c) and not r.resolver(c), "Cierre único de zona")
	_exigir(c.herramientas == premio and c.meritos == 2, "Premios de zona %d" % c.zona)

func _ruta_completa() -> void:
	var r := Temporal.new(carpeta)
	var c := Campo.new()
	_exigir(r.cargar(1) and not r.mejorar_convoy("motor"), "Cuenta inicial")
	_exigir(r.iniciar(c), "Iniciar El Pinar")
	_victoria(r, c, 1)
	_exigir(r.liberadas == 1 and r.herramientas == 1, "Gasto sin orden")
	_exigir(not r.mejorar_convoy("otra") and not r.mejorar_convoy("arma"), "Compra inválida o sin fondos")
	_exigir(r.mejorar_convoy("motor") and not r.mejorar_convoy("motor"), "Doble compra")
	_exigir(r.herramientas == 0 and not r.adquirir("aserradero"), "Gasto duplicado de herramientas")
	_exigir(c.continuar(19027) and r.iniciar(c), "Iniciar Piedralba")
	_victoria(r, c, 2)
	_exigir(r.mejorar_convoy("capacidad") and r.herramientas == 0, "Capacidad")
	var saldo := c.oro
	_exigir(c.continuar(19028) and r.iniciar(c), "Iniciar Las Eras")
	_exigir(c.oro == saldo + 15 and c.oro_convoy == 15 and not r.iniciar(c), "Carga del convoy")
	_victoria(r, c, 3)
	_exigir(r.mejorar_convoy("arma") and r.mejorar_convoy("blindaje"), "Mejoras tras Z3")
	_exigir(r.herramientas == 0 and r.meritos == 6 and r.guardado_ok, "Saldo al cerrar la ruta")
	var cuenta := r._datos(1)
	for i in 2:
		r = Temporal.new(carpeta)
		_exigir(r.cargar(1) and r.guardado_ok and not r.recuperado and r._datos(1) == cuenta, "Recarga de convoy completo")
		for rama in Reservas.COSTES_CONVOY:
			_exigir(r.convoy[rama] == 1 and r.coste_convoy(rama) == 0, "Nivel restaurado de " + rama)
	c.iniciar(19029)
	_exigir(r.iniciar(c) and c.muro[5] == 180 and c.oro == 36 and c.oro_convoy == 0, "Salida con blindaje y sin oro de viaje")
	_exigir(c.lanzar(Vector2(960,690)) and c.siguiente_g == Campo.RECARGA_G - 60, "Motor tras recargar")
	c.vida[0] = 100
	c._herir(0, 155, 4, Vector2.RIGHT)
	_exigir(c.vida[0] == 85, "Daño de torreta I mejorada tras recargar")

func _escribir(r: Temporal, perfil: int, datos: Dictionary) -> void:
	var cuerpo := JSON.stringify(datos)
	var texto := JSON.stringify({"datos":cuerpo, "control":cuerpo.sha256_text()})
	for sufijo in ["", ".bak"]:
		_exigir(r._sustituir(r._ruta(perfil) + sufijo, texto), "Escritura de cuenta temporal")

func _migrar() -> void:
	var r := Temporal.new(carpeta)
	var v1 := {"version":1, "perfil":2, "liberadas":2, "derrotas":0, "botiquin":1,
		"ejercito":1, "artilleria":0, "aserradero":2, "objetivos_h":1, "objetivos_m":0}
	_escribir(r, 2, v1)
	for i in 2:
		_exigir(r.cargar(2) and r.guardado_ok and not r.recuperado, "Perfil v1")
		_exigir(r.liberadas == 2 and r.herramientas == 3 and r.meritos == 2 and r.botiquin, "Migración sin gasto")
		_exigir(r.convoy.values().count(0) == 4 and r.ejercito == 1 and r.aserradero == 2, "Mejoras v1")
	var c := Campo.new()
	_exigir(r.iniciar(c) and not r.mejorar_convoy("motor"), "Compra durante la batalla")
	c.fin = true
	_exigir(r.resolver(c) and r.mejorar_convoy("arma"), "Compra tras migrar")
	for i in 2:
		r = Temporal.new(carpeta)
		_exigir(r.cargar(2) and r.convoy.arma == 1 and r.herramientas == 1 and r.meritos == 2, "Recarga de cuenta migrada")
	var ruta := r._ruta(2)
	_exigir(r._sustituir(ruta, "truncado"), "Preparar recuperación")
	_exigir(r.cargar(2) and r.recuperado and r.guardado_ok, "Recuperación de compra")
	_exigir(r.cargar(2) and not r.recuperado and r.convoy.arma == 1, "Reparación del principal")
	_exigir(r.cargar(3) and r.convoy.values().count(0) == 4, "Separación entre perfiles")
	v1.perfil = 3
	v1.erase("ejercito")
	_escribir(r, 3, v1)
	_exigir(not r.cargar(3), "Acepta perfil v1 incompleto")
	var deuda := r._datos(3)
	deuda.liberadas = 1
	deuda.aserradero = 1
	deuda.convoy_arma = 1
	_escribir(r, 3, deuda)
	_exigir(not r.cargar(3), "Acepta un convoy con deuda")

func _initialize() -> void:
	if DirAccess.make_dir_recursive_absolute(carpeta) != OK: return quit(1)
	_ruta_completa()
	_migrar()
	if fallos == 0:
		var r := Temporal.new(carpeta)
		for perfil in [1,2,3]:
			for sufijo in ["", ".bak"]:
				DirAccess.remove_absolute(r._ruta(perfil) + sufijo)
		DirAccess.remove_absolute(carpeta)
	print("C20.7 · Convoy, tres zonas, migración v1 y doble carga aislada · ", fallos, " fallos")
	quit(int(fallos > 0))

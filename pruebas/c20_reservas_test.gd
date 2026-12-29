extends SceneTree
## Prueba aislada del cierre, los reintentos y la inversión manual en Veteranía.
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

class Temporal extends Reservas:
	var carpeta: String
	func _init(destino: String) -> void:
		carpeta = destino
	func _ruta(perfil: int) -> String:
		return carpeta.path_join("perfil_%d.json" % perfil)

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
	_comprobar(not cuenta.adquirir("ejercito") and not cuenta.cargar(1), "Cambio de perfil o de rama en defensa")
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

func _sesion() -> void:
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

func _progresion() -> void:
	_comprobar(cuenta.coste("ejercito") == 0 and not cuenta.adquirir("aserradero"), "Compra antes de liberar")
	_abrir()
	_cerrar(Campo.TOTAL, 1, 2)
	_comprobar(cuenta.aserradero == 1 and cuenta.liberadas == 1, "No se recuperó el aserradero")
	_comprobar(cuenta.adquirir("ejercito") and cuenta.adquirir("artilleria"), "Primeros niveles")
	_comprobar(not cuenta.comprar() and not cuenta.adquirir("ejercito"), "Gasto por encima del saldo")
	_comprobar(cuenta.adquirir("aserradero") and cuenta.herramientas == 0, "Inversión de madera")
	_comprobar(c.piedralba(77) and cuenta.iniciar(c) and c.muro[0] == 180, "No aplica las mejoras en Z2")
	_cerrar(90, 1, 1)
	for i in 2:
		_abrir()
		c.adelantos = 1
		_cerrar(Campo.TOTAL, 1, 1)
		_comprobar(c.piedralba(77) and cuenta.iniciar(c), "No abre Z2")
		if i == 0: _cerrar(180, 0, 0)
		else: _cerrar(Campo.TOTAL, 2, 2)
	_comprobar(cuenta.liberadas == 2 and cuenta.herramientas == 5 and cuenta.meritos == 5, "Premios de Z2")
	_comprobar(cuenta.comprar(), "Botiquín permanente")
	for i in 10:
		_abrir()
		c.adelantos = 3
		_cerrar(Campo.TOTAL, 1, 1)
	for rama in ["ejercito", "artilleria", "aserradero"]:
		for i in (2 if rama == "aserradero" else 3):
			_comprobar(cuenta.adquirir(rama), "No permite mejorar " + rama)
		_comprobar(cuenta.coste(rama) == 0 and not cuenta.adquirir(rama), "Superado el máximo " + rama)
	_comprobar(cuenta.meritos == 0 and cuenta.herramientas == 10, "Gasto acumulado incorrecto")
	_comprobar(cuenta.coste("ajena") == 0 and not cuenta.adquirir("ajena"), "Rama desconocida")

func _persistencia() -> void:
	# Nunca usar las rutas de los tres perfiles de juego, ni siquiera si están vacías.
	var carpeta := ProjectSettings.globalize_path("res://../capturas/pinar/reservas_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	cuenta = Temporal.new(carpeta)
	_comprobar(not cuenta.cargar(0) and not cuenta.cargar(4), "Perfiles fuera de rango")
	_comprobar(cuenta.cargar(1), "No se abre el perfil de prueba")
	_progresion()
	_comprobar(cuenta.guardado_ok, "Error de guardado")
	var ruta := cuenta._ruta(1)
	var valido := cuenta._leer(ruta)
	_comprobar(not valido.is_empty() and cuenta._leer(ruta + ".bak") == valido, "Falta la copia verificada")
	cuenta = Temporal.new(carpeta)
	for i in 2:
		_comprobar(cuenta.cargar(1) and cuenta.guardado_ok and not cuenta.recuperado, "Doble carga")
		_comprobar(cuenta.botiquin and cuenta.aserradero == 4 and cuenta.artilleria == 4 and cuenta.ejercito == 4, "Mejoras perdidas")
		_comprobar(cuenta.liberadas == 2 and cuenta.herramientas == 10 and cuenta.meritos == 0, "Saldo tras cargar")
	for perfil in [2,3]:
		_comprobar(cuenta.cargar(perfil) and cuenta.liberadas == 0 and not cuenta.botiquin, "Perfiles mezclados")
		_abrir()
		_cerrar(90, 1, 1)
	_comprobar(cuenta.cargar(2), "Recuperación de derrota del perfil 2")
	_abrir()
	_cerrar(90, 0, 0)
	_comprobar(cuenta._leer(ruta) == valido, "Otro perfil alteró la partida")
	_comprobar(cuenta._sustituir(ruta, "truncado"), "No se preparó la prueba de recuperación")
	_comprobar(cuenta.cargar(1) and cuenta.recuperado and cuenta.guardado_ok, "No se recuperó la copia")
	_comprobar(cuenta.cargar(1) and not cuenta.recuperado and cuenta._leer(ruta) == valido, "No se reparó el principal")
	var imposible := cuenta._datos(1)
	imposible.objetivos_m = 0
	var cuerpo := JSON.stringify(imposible)
	var invalido := JSON.stringify({"datos":cuerpo, "control":cuerpo.sha256_text()})
	_comprobar(cuenta._sustituir(ruta, invalido) and cuenta._sustituir(ruta + ".bak", cuenta._leer(cuenta._ruta(2))), "No se preparó el rechazo")
	_comprobar(not cuenta.cargar(1) and not cuenta.guardado_ok, "Acepta deuda o perfil ajeno")
	_abrir()
	_cerrar(Campo.TOTAL, 0, 1)
	_comprobar(cuenta._leer(ruta) == invalido, "Se sobrescribió un archivo incompatible")
	for perfil in [1,2,3]:
		for sufijo in ["", ".bak"]:
			DirAccess.remove_absolute(cuenta._ruta(perfil) + sufijo)
	DirAccess.remove_absolute(carpeta)

func _init() -> void:
	_sesion()
	_persistencia()
	print("C20.3 · Reservas, compras y recuperación · ", fallos, " fallos")
	quit(int(fallos > 0))

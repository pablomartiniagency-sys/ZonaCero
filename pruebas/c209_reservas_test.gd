extends SceneTree
## Cuentas aisladas. Los cierres sintéticos prueban saldos, sin simular la marcha.
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

class Temporal extends Reservas:
	var carpeta: String
	func _init(destino: String) -> void:
		carpeta = destino
	func _ruta(perfil: int) -> String:
		return carpeta.path_join("perfil_%d.json" % perfil)

var carpeta := ProjectSettings.globalize_path("res://../capturas/c209/reservas_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
var fallos := 0

func _exigir(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _escribir(r: Temporal, d: Dictionary) -> void:
	var cuerpo := JSON.stringify(d)
	var texto := JSON.stringify({"datos":cuerpo, "control":cuerpo.sha256_text()})
	for sufijo in ["", ".bak"]:
		_exigir(r._sustituir(r._ruta(d.perfil) + sufijo, texto), "Escribir perfil temporal")

func _doble_carga(perfil: int, etapa: int) -> Temporal:
	var r := Temporal.new(carpeta)
	var primera := ""
	for i in 2:
		r = Temporal.new(carpeta)
		_exigir(r.cargar(perfil) and r.guardado_ok and not r.recuperado, "Carga válida %d" % perfil)
		var texto := r._leer(r._ruta(perfil))
		_exigir(texto == r._serializar(perfil) and texto == r._leer(r._ruta(perfil) + ".bak"), "v3 y respaldo sincronizados")
		_exigir(r.etapa_base == etapa and (i == 0 or primera == texto), "Hito estable en doble carga")
		primera = texto
	return r

func _migrar() -> void:
	var r := Temporal.new(carpeta)
	var d := {"version":1, "perfil":1, "liberadas":2, "derrotas":0, "botiquin":1,
		"ejercito":1, "artilleria":0, "aserradero":2, "objetivos_h":1, "objetivos_m":0}
	_escribir(r,d)
	r = _doble_carga(1,0)
	_exigir(r.botiquin and r.herramientas == 3 and r.meritos == 2 and r.especializacion + r.logistica == 0, "Saldo v1")
	d.version = 2
	d.liberadas = 3
	d.objetivos_h = 2
	for rama in Reservas.COSTES_CONVOY: d["convoy_"+rama] = int(rama != "motor")
	_escribir(r,d)
	r = _doble_carga(1,3)
	_exigir(r.herramientas == 2 and r.meritos == 4 and r.mejorar_convoy("motor"), "Saldo y compra tras v2")
	r = _doble_carga(1,3)
	_exigir(r.liberadas == 3 and r.chasis == 4 and r.herramientas == 1, "Completar el convoy en v3 conserva el hito heredado")
	d.convoy_motor = 1
	d.perfil = 2
	_escribir(r,d)
	_exigir(r._sustituir(r._ruta(2), "truncado"), "Dañar solo el principal v2")
	_exigir(r.cargar(2) and r.recuperado and r.guardado_ok, "Migrar desde copia v2")
	r = _doble_carga(2,4)
	_exigir(r.liberadas == 3 and r.herramientas == 1 and r.meritos == 4, "Amanecer heredado sin recursos nuevos")
	_exigir(r.cargar(3) and r.etapa_base == 0 and r.chasis == 1, "No heredar de otro perfil")
	d.perfil = 2
	d.erase("convoy_motor")
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar esquema v2 incompleto")
	d = r._datos(2)
	d.etapa_heredada = 4
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar un hito imposible")
	d.etapa_heredada = 0
	d.liberadas = 1
	d.aserradero = 1
	d.logistica = 2
	_escribir(r,d)
	_exigir(not r.cargar(2), "Rechazar logística sin saldo")

func _progresion() -> void:
	var r := Temporal.new(carpeta)
	var c := Campo.new()
	_exigir(r.cargar(3) and not r.adquirir("logistica") and not r.adquirir("especializacion"), "Bloqueo previo a Z1")
	for z in range(1,5):
		if z > 1: _exigir(c.continuar(19025+z), "Traslado a zona %d" % z)
		_exigir(c.zona == z and r.iniciar(c), "Iniciar zona %d" % z)
		_exigir(not r.adquirir("logistica") and not r.adquirir("especializacion"), "Gasto durante la defensa")
		if z == 2:
			_exigir(c.salud[0] == 105 and c._especializacion == 1, "Aplicar ambas ramas una vez")
		c.fin = true
		c.victoria = true
		c.bajas = 181
		if z == 4:
			_exigir(not r.resolver(c) and c.TOTAL == 251, "No cobrar por superar el tamaño de Z3")
			c.bajas = c.TOTAL
		_exigir(r.resolver(c) and not r.resolver(c), "Cierre único")
		_exigir(r.liberadas == z and r.etapa_base == int(z/3), "Progreso de cuenta nueva")
		if z == 1:
			_exigir(r.coste("logistica") == 1 and r.coste("especializacion") == 2, "Precios iniciales")
			_exigir(r.adquirir("logistica") and r.adquirir("especializacion"), "Inversiones manuales")
			_exigir(r.herramientas == 0 and r.meritos == 0, "Gasto en cada moneda")
			_exigir(not r.adquirir("logistica") and not r.adquirir("especializacion"), "Sin crédito")
	var datos := r._datos(3)
	r = _doble_carga(3,1)
	_exigir(datos == r._datos(3), "Recuperar Z4, ramas y saldos")
	for i in 10:
		c.iniciar(19040+i)
		_exigir(r.iniciar(c), "Repetición")
		c.adelantos = 1
		c.fin = true
		c.victoria = true
		c.bajas = c.TOTAL
		_exigir(r.resolver(c), "Premios de repetición")
	var h := r.herramientas
	var m := r.meritos
	for rama in ["logistica","especializacion"]:
		_exigir(r.adquirir(rama) and r.adquirir(rama) and not r.adquirir(rama) and r.coste(rama) == 0, "Tope de "+rama)
	_exigir(r.herramientas == h-9 and r.meritos == m-11, "Coste acumulado")
	_exigir(r._sustituir(r._ruta(3), "truncado") and r.cargar(3) and r.recuperado, "Respaldo v3")
	r = _doble_carga(3,1)
	_exigir(r.especializacion == 3 and r.logistica == 3 and r.liberadas == 4, "Restaurar ramas y zona")
	c.iniciar(19200)
	_exigir(r.iniciar(c) and c.salud[0] == 115 and c.reclutar(0) and c.salud[1] == 115, "Logística para veteranos y nuevas altas")

func _initialize() -> void:
	if DirAccess.make_dir_recursive_absolute(carpeta) != OK: return quit(1)
	for z in 13:
		_exigir(Reservas.etapa_por_zonas(z) == [0,0,0,1,1,1,2,2,2,3,3,3,4][z], "Etapa Z%d" % z)
	_migrar()
	_progresion()
	if fallos == 0:
		var r := Temporal.new(carpeta)
		for perfil in [1,2,3]:
			for sufijo in ["", ".bak"]:
				DirAccess.remove_absolute(r._ruta(perfil) + sufijo)
		DirAccess.remove_absolute(carpeta)
	print("C20.9 · Z4, doce hitos, mejoras, migración v1/v2, respaldo y doble carga · ",fallos," fallos")
	quit(int(fallos>0))

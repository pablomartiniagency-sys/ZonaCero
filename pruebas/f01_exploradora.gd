extends SceneTree
## La clase se puede descubrir con el componente de una derrota en El Pinar.
## Reproduce la vuelta a la base y dos cargas JSON sin abrir un perfil.
const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const Continuidad := preload("res://simulacion/continuidad.gd")
const Jugador := preload("res://pruebas/jugador07.gd")
const Despliegue := preload("res://simulacion/despliegue.gd")
const VISTA := {"reposo":false, "reducido":false, "omitir":false,
	"final":0, "transicion":0, "presion":0}
var datos := Catalogo.cargar("expedicion_pinar")
var registro := Continuidad.new(datos)
var fallos := 0

func _init() -> void:
	for semilla in [19026, 20261, 7741]:
		_reproducir(semilla)
	# C01 con un descubrimiento previo y sin récord explícito conserva su hito.
	var clasica := Reloj.new(datos, 19026).partida
	clasica.despliegue.iniciar(Despliegue.Hito.EXPLORADORA)
	_verificar(clasica.visitar() == 1 and clasica.meritos_campana() == 2, "Hito de C01")
	print("F01 · Exploradora · tres semillas · doble carga · %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)

func _verificar(ok: bool, mensaje: String) -> void:
	if not ok:
		push_error(mensaje)
		fallos += 1

func _reproducir(semilla: int) -> void:
	var reloj := Reloj.new(datos, semilla)
	reloj.partida.campana_extendida = true
	for intento in [1, 2]:
		var p := reloj.partida
		_verificar(p.reclutar(), "Falta el Voluntario inicial")
		while p.en_marcha() and p.paso_actual() < 18000:
			p.avanzar()
			p.extraer_eventos()
		if not p.terminada() or p._parte.sellado:
			_verificar(false, "El control debe caer en El Pinar")
			return
		reloj.nueva_expedicion()
		if intento == 1:
			var compra := reloj.partida.descubrir_clase_campana()
			_verificar(compra.ok and compra.clase == "exploradora", "Descubrimiento tras perder")
		_comprobar_saldo(reloj, intento, 0)
		reloj = _doble_carga(reloj)
		_comprobar_saldo(reloj, intento, 0)
	var partida := reloj.partida
	_verificar(partida.reclutar(), "Salir del campamento")
	while partida.en_marcha() and partida.paso_actual() < 18000:
		if partida.paso_actual() % 60 == 0: Jugador.decidir(partida, false)
		partida.avanzar()
		partida.extraer_eventos()
	if not partida.terminada() or not partida._parte.sellado:
		_verificar(false, "Falta la primera victoria real")
		return
	_verificar(partida._parte.ganancia_componentes == 1 and partida._parte.ganancia_meritos == 2, "Premio pendiente de la primera victoria")
	_verificar(partida.instantanea().campana.primera, "Anuncio de la primera liberación")
	_comprobar_saldo(reloj, 2, 1)
	reloj = _doble_carga(reloj)
	_comprobar_saldo(reloj, 2, 1)

func _comprobar_saldo(reloj: Reloj, derrotas: int, victorias: int) -> void:
	var p := reloj.partida
	var c: Dictionary = p.instantanea().campana
	var base := p._campana()
	_verificar(base.componentes == derrotas - 1 + victorias and base.meritos == 3 * derrotas + 2 * victorias, "Saldo histórico bruto menos el descubrimiento")
	_verificar(p.estado_recluta_clase("exploradora").coste == 160, "Precio de la Exploradora")
	_verificar(c.descubierta and p.descubrimiento.es_conocida("exploradora"), "Clase conservada")
	_verificar(c.componentes == derrotas - 1 + victorias and c.meritos == 3 * derrotas + 2 * victorias, "Saldo tras vuelta y carga")
	_verificar(p.visitar() == victorias and p.maestria.zonas_liberadas == victorias, "Récord y Maestría")
	_verificar(p.mundo.zona_liberada(0) == (victorias > 0) and p.maestria.eventos_registrados.has("lib_1") == (victorias > 0), "Estado territorial")
	if victorias == 0: _verificar(not c.primera, "No anunciar una liberación al descubrir")

func _doble_carga(reloj: Reloj) -> Reloj:
	for vuelta in 2:
		var datos_json := JSON.stringify(registro.registrar(reloj, VISTA))
		var carga := registro.recuperar(JSON.parse_string(datos_json))
		if not carga.has("reloj"):
			_verificar(false, "Carga fallida %d" % (vuelta + 1))
			return reloj
		reloj = carga.reloj
	return reloj

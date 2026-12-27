extends SceneTree
## Desde la raíz, con Godot 4.8 y el proyecto ya importado:
## --path juego --script ../pruebas/f03_rendimiento.gd --resolution 1920x1080 --disable-vsync --audio-driver Dummy
## Tras -- se admite --graficos=bajo, --capturas-f03=<directorio> y --exigir-p95.
## En headless se comprueba la carga y el combate, nunca se certifica el dibujo.
## -- --auditar-24m recorre la campaña y registra cada ID de la última oleada.
## Añadir --final-24m con --write-movie para ver el final de esa misma partida.
##
## Windows release ignora --script. Para exportar el banco en una COPIA temporal
## de juego/, usar este archivo como script del único Node en inicio/inicio.tscn
## adaptando solo el arranque en esa copia (SceneTree → Node, _initialize → _ready,
## root → get_tree().root y quit → get_tree().quit). Exportar con el preset Windows
## a una ruta nueva y ejecutar con --resolution 1920x1080 --disable-vsync
## --audio-driver Dummy --log-file <ruta> -- --exigir-p95.

const Defensa := preload("res://partida/defensa.tscn")
const Formacion := preload("res://inicio/formacion.gd")
const Ajustes := preload("res://datos/ajustes.gd")
const Pasillos := preload("res://vista/pasillos.gd")
const OBJETIVO_US := 16670
const CUADROS := 360
var grafico := DisplayServer.get_name() != "headless"
var exigir := "--exigir-p95" in OS.get_cmdline_user_args()
var bajo := "--graficos=bajo" in OS.get_cmdline_user_args()
var capturas := ""
var fallos := 0

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capturas-f03="):
			capturas = arg.trim_prefix("--capturas-f03=")
	_probar.call_deferred()

func _comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error("F03 · " + mensaje)

func _probar() -> void:
	Ajustes.cargar("", true)
	_comprobar_apoyo()
	if "--auditar-24m" in OS.get_cmdline_user_args():
		await _auditar_horda()
		quit(0 if fallos == 0 else 1)
		return
	print("F03 · detalle del frente ", "bajo" if bajo else "normal")
	if grafico:
		root.size_changed.connect(_cambio_resolucion, CONNECT_ONE_SHOT)
		print("F03 · ", root.size, " · ", RenderingServer.get_video_adapter_name(),
			" · ", RenderingServer.get_current_rendering_method(), " · ", OS.get_processor_name())
	else:
		print("F03 · Sin renderizado, solo comprobaciones funcionales")
	if exigir:
		_comprobar(grafico and root.size == Vector2i(1920, 1080)
			and DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED,
			"Se requiere dibujo real a 1080p con --disable-vsync")
	await _formacion()
	await _horda(1, "estampida", 120)
	await _horda(2, "avalancha", 144)
	print("F03 · %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)

func _comprobar_apoyo() -> void:
	const Perimetro := preload("res://simulacion/perimetro.gd")
	var solo := Perimetro.new(19026)
	var dirigido := Perimetro.new(19026)
	var tramos: Array[int] = [1,1,1,1,1,1,1,1]
	var salidos := 0
	_comprobar(dirigido.marcar(0, 1) and not dirigido.marcar(1, 1), "Salvas superpuestas")
	for paso in range(1, Perimetro.VUELO + 1):
		solo.avanzar(paso, salidos, 100000, tramos, false)
		salidos = dirigido.avanzar(paso, salidos, 100000, tramos, false)
		if paso < Perimetro.VUELO:
			_comprobar(solo.bajas == dirigido.bajas and dirigido.bajas_apoyo == 0, "Salva prematura")
	_comprobar(dirigido.bajas > solo.bajas and dirigido.bajas_apoyo > 0 and solo.bajas_apoyo == 0,
		"El apoyo debe eliminar enemigos que atravesarían la primera cortina")

func _cambio_resolucion() -> void:
	_comprobar(false, "Muestra inválida por cambio de resolución a %s" % root.size)

func _informar(nombre: String, tiempos: Array[int]) -> void:
	if not grafico: return
	_comprobar(tiempos.size() == CUADROS, "Muestra incompleta de " + nombre)
	if tiempos.is_empty(): return
	tiempos.sort()
	var p95 := tiempos[ceili(tiempos.size() * .95) - 1]
	print("%s · %d cuadros · media %.3f ms · P95 %.3f ms · máximo %.3f ms · %s" % [
		nombre, tiempos.size(), tiempos.reduce(func(a, b): return a + b, 0) / (1000. * tiempos.size()),
		p95 / 1000., tiempos.back() / 1000., "≤ 16,67 ms" if p95 <= OBJETIVO_US else "SUPERA 16,67 ms"])
	if exigir: _comprobar(p95 <= OBJETIVO_US, "P95 de " + nombre)

func _formacion() -> void:
	var vista := Formacion.new()
	vista.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(vista)
	_comprobar(vista.sim.vivos == 50 and vista.sim.horda == 300 and vista.sim.figuras.size() == 350,
		"La formación debe arrancar con 50 defensores y 300 enemigos")
	var tiempos: Array[int] = []
	var anterior := 0
	# Repetir la apertura de D01.3, incluido el coste de reiniciar cada 96 pasos.
	for i in 96 + CUADROS:
		if vista.sim.paso == 96: vista._reiniciar(false)
		vista.sim.avanzar()
		vista._refrescar()
		if grafico:
			await RenderingServer.frame_post_draw
			var ahora := Time.get_ticks_usec()
			if i >= 96: tiempos.append(ahora - anterior)
			anterior = ahora
	_comprobar(vista.sim.tiros > 0, "Faltan disparos en la formación")
	_informar("50 contra 300", tiempos)
	vista.free()

func _horda(indice: int, nombre: String, tope: int) -> void:
	var escena := Defensa.instantiate()
	escena.oleada = "expedicion_pinar"
	escena.campana_unica = true
	escena.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(escena)
	var partida = escena.reloj.partida
	var frente = escena.get_node("Frente")
	partida.preparar_zona_mundial(11, true)
	# Anticipar el evento al primer turno de la oleada, sin alterar enemigos ni armas.
	partida._evento_idx = indice
	escena._presentar(0.)
	var inicial: Dictionary = frente._estado
	_comprobar(inicial.total_escala == 24_000_000 and inicial.total == 24_000_000
		and Pasillos.carriles(inicial.tramos.size()) == 4 and inicial.defensores.size() == 6,
		"Se esperaba Último Bastión con cuatro carriles y seis clases")
	var tiempos: Array[int] = []
	var anterior := 0
	var pico := 0
	var densos := 0
	var chispas := 0
	var explosiones := 0
	var carriles := 0
	# Descartar los 119 pasos anteriores al evento. Un paso de 1/60 s por cuadro.
	for paso in range(1, 120 + CUADROS):
		partida.avanzar()
		escena._presentar(1. / 60.)
		if grafico:
			await RenderingServer.frame_post_draw
			var ahora := Time.get_ticks_usec()
			if paso >= 120: tiempos.append(ahora - anterior)
			anterior = ahora
		if paso < 120: continue
		var estado: Dictionary = frente._estado
		if estado.paso != paso or estado.get("evento_oleada", {}).get("tipo") != nombre:
			_comprobar(false, "%s interrumpida en el paso %d" % [nombre, paso])
			break
		if carriles != 15:
			for z in estado.enemigos: carriles |= 1 << (z.tramo >> 1)
		pico = maxi(pico, estado.enemigos.size())
		if estado.enemigos.size() >= 100: densos += 1
		chispas = maxi(chispas, frente._chispas.size())
		explosiones = maxi(explosiones, frente._explosiones.size())
	print("%s · pico %d atacantes · %d cuadros con ≥ 100 · impactos simultáneos %d · explosiones %d · %s" % [
		nombre, pico, densos, chispas, explosiones, partida.resumen()])
	_comprobar(carriles == 15 and pico == tope and densos >= CUADROS / 2 and chispas > 0 and explosiones > 0,
		"Carga insuficiente o sin efectos de " + nombre)
	_comprobar(frente.graficos_bajos == bajo and not frente.reducido, "Detalle y movimiento independientes")
	_comprobar(frente._horizonte.visible and frente._horizonte.multimesh.instance_count == (720 if bajo else 1800)
		and frente._estado.bajas_apoyo > 0 and frente._estado.bajas_perimetro > 0, "Falta la batalla exterior")
	if bajo:
		_comprobar(chispas <= 10 and frente._vainas.is_empty() and frente._sangre.chorros.is_empty()
			and frente._sangre.manchas.size() <= 32, "Presupuesto de efectos en calidad baja")
	else:
		_comprobar(chispas <= 18 and not frente._sangre.charcos.is_empty(), "Efectos de la panorámica")
	_informar("24M " + nombre, tiempos)
	if grafico and not capturas.is_empty():
		var archivo := "%s_%d_%s.png" % [nombre, root.size.x, "bajo" if bajo else "normal"]
		_comprobar(root.get_texture().get_image().save_png(capturas.path_join(archivo)) == OK, archivo)
	_comprobar_filas(frente)
	escena.free()

# Fuera del cronómetro. Los atacantes de cada tramo se leen en profundidad
# aunque en la simulación todos estén a la misma distancia de contacto.
func _comprobar_filas(frente) -> void:
	var estado: Dictionary = frente._estado
	var filas := [[], [], [], [], [], [], [], []]
	var alturas := [[], [], [], [], [], [], [], []]
	for z in estado.enemigos:
		if z.objetivo.is_empty(): continue
		var pie: Vector2 = frente._pie(z)
		var eje: float = Pasillos.EJES[3][z.tramo >> 1] + 76.
		_comprobar(absf(pie.y - eje) < 30., "Atacante fuera de carril")
		filas[z.tramo].append(pie.x)
		alturas[z.tramo].append(pie.y)
	var densas := 0
	var dispersas := 0
	for i in filas.size():
		var fila: Array = filas[i]
		if fila.size() >= 6:
			densas += 1
			if alturas[i].max() - alturas[i].min() > 16.: dispersas += 1
			_comprobar(fila.max() - fila.min() > 100., "Atacantes apilados en la barricada")
	_comprobar(dispersas * 2 >= densas, "Los atacantes vuelven a marchar en línea recta")
	_comprobar(densas > 0 and frente._reserva > 0, "Faltan filas o reserva en el portal")
	for arma in frente._armas.values():
		_comprobar(arma.vis.altura >= 90., "Defensor demasiado pequeño en cuatro carriles")
	var proyecciones: Dictionary = frente._proyecciones.duplicate()
	frente.presentar(estado, [], true, 0.)
	_comprobar(frente._proyecciones == proyecciones, "Las filas se desplazan durante la pausa")
	var final := estado.duplicate()
	final.total = estado.bajas + estado.enemigos.size()
	final.exterior = 0
	frente.presentar(final, [], true, 0.)
	_comprobar(not frente._horizonte.visible, "La multitud sigue avanzando tras agotar el exterior")
	_comprobar(frente._reserva == 0, "El portal aún muestra reservas al agotar la oleada")

func _auditar_horda() -> void:
	const Jugador := preload("res://pruebas/jugador07.gd")
	var p := Jugador.Partida.new(Jugador.Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	p.reclutar()
	for zona in 11:
		while p.en_marcha() and p.paso_actual() < 18000:
			if p.paso_actual() % 60 == 0: Jugador.decidir(p, false)
			p.avanzar()
			p.extraer_eventos()
		if not p.descansar():
			_comprobar(false, "Interrumpida en Z%d" % (zona + 1))
			return
		Jugador.preparar_viaje(p, false)
		if not p.siguiente():
			_comprobar(false, "No se puede pasar a Z%d" % (zona + 2))
			return
	const TOTAL := 24_000_000
	var vistos := PackedByteArray()
	vistos.resize(TOTAL + 1)
	var unicos := 0
	var frente := 0
	var inicio_duelo := 0
	var grabar := grafico and "--final-24m" in OS.get_cmdline_user_args()
	var escena
	p._perimetro.auditoria = true
	while p.en_marcha() and p.paso_actual() < 18000:
		if grabar and not escena and p._bajas >= 22_500_000:
			escena = Defensa.instantiate()
			escena.oleada = "expedicion_pinar"
			escena.campana_unica = true
			escena.process_mode = Node.PROCESS_MODE_DISABLED
			root.add_child(escena)
			escena.reloj.partida = p
			escena.get_node("Frente").iniciar(19026, p.HZ, TOTAL)
			print("Inicio de la captura en el paso ", p.paso_actual())
		if p.paso_actual() % 60 == 0: Jugador.decidir(p, false)
		p.avanzar()
		var muertos := p._perimetro.muertos
		p._perimetro.muertos = PackedInt32Array()
		for evento in p._eventos:
			if evento.tipo == "baja":
				muertos.append(evento.id)
				frente += 1
		if escena:
			escena._presentar(1. / 60.)
			await RenderingServer.frame_post_draw
		else:
			p.extraer_eventos()
		for id in muertos:
			if id <= 0 or id > TOTAL or vistos[id]:
				_comprobar(false, "ID repetido o ajeno a la oleada %d" % id)
				return
			vistos[id] = 1
			unicos += 1
		if p._duelo == null:
			_comprobar(p._salidos == unicos + p._enemigos.size() + p._perimetro.pendientes(), "Faltan individuos")
		elif inicio_duelo == 0:
			inicio_duelo = p.paso_actual()
			_comprobar(unicos == TOTAL and p._vida > 0, "Duelo prematuro")
		_comprobar(p._bajas == unicos, "Contador distinto de las bajas registradas")
		if fallos: return
	if escena: escena.free()
	var apoyo := p._perimetro.bajas_apoyo
	var automaticas := p._perimetro.bajas - apoyo
	_comprobar(unicos == TOTAL and frente > 0 and apoyo > 0 and automaticas > 0
		and automaticas + apoyo + frente == TOTAL and p._parte.get("bajas_apoyo") == apoyo
		and p._parte.get("bajas_perimetro") == automaticas
		and p._parte.get("bajas_escala") == TOTAL and p._parte.get("sellado", false), "Victoria incompleta")
	print("Z12 · %d ID únicos · %d perímetro autónomo · %d apoyo dirigido · %d frente · duelo %.2f s · %s · %d fallos" % [
		unicos, automaticas, apoyo, frente, inicio_duelo / 60., p.resumen(), fallos])

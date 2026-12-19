extends Node
## Se activa solo con -- --prueba-minuto, también en la copia exportada.
var errores := 0
var fotos := "--capturas" in OS.get_cmdline_user_args()
var video := "--recorrido" in OS.get_cmdline_user_args()

func comprobar(bien: bool, mensaje: String) -> void:
	if bien: return
	push_error(mensaje)
	errores += 1

func foto(nombre: String) -> void:
	if not fotos: return
	await RenderingServer.frame_post_draw
	var ruta := "user://A06-%s-%d.png" % [nombre,get_window().size.x]
	comprobar(get_viewport().get_texture().get_image().save_png(ruta) == OK, ruta)

func pulsar(escena: Node, nombre: String) -> void:
	var boton: Button = escena.get_node(nombre)
	comprobar(boton.is_visible_in_tree() and not boton.disabled, nombre)
	var punto := boton.get_global_rect().get_center()
	var mover := InputEventMouseMotion.new()
	mover.position = punto
	get_viewport().push_input(mover,true)
	for pulsado in [true,false]:
		var raton := InputEventMouseButton.new()
		raton.button_index = MOUSE_BUTTON_LEFT
		raton.position = punto
		raton.pressed = pulsado
		get_viewport().push_input(raton,true)

func esperar(sim, paso: int) -> void:
	while sim.en_marcha() and sim.paso_actual() < paso:
		await get_tree().process_frame

func probar(menu) -> void:
	await get_tree().process_frame
	if video: await get_tree().create_timer(1.5).timeout
	pulsar(menu,"Jugar")
	var escena = menu.ensayo
	if not escena or not escena.reloj or escena.oleada != "minuto_pinar":
		push_error("No abrió el minuto")
		get_tree().quit(1)
		return
	var sim = escena.reloj.partida
	await foto("Inicio")
	if video: await get_tree().create_timer(2.).timeout
	comprobar(sim.preparando() and sim.paso_actual() == 0 and not escena.get_node("Comparar").visible, "Preparación")
	pulsar(escena,"Carta")
	comprobar(sim.resumen().monedas == 50, "Primer contrato")
	await esperar(sim,600)
	var marcador = escena.get_node("Marcador")
	comprobar(marcador._ofrece_arma and marcador._ofrece_refuerzo, "Señalar ambas cartas")
	await foto("Eleccion")
	await esperar(sim,1800)
	if not video:
		pulsar(escena,"Pausa")
		var previo: int = sim.paso_actual()
		for i in 4: await get_tree().process_frame
		comprobar(escena.reloj.pausado and previo == sim.paso_actual(),"Pausa")
	pulsar(escena,"Carabina")
	comprobar(not marcador._ofrece_arma and marcador._ofrece_refuerzo, "Señalar solo el refuerzo")
	if not video: pulsar(escena,"Pausa")
	await esperar(sim,3160)
	await foto("Horda")
	await esperar(sim,3180)
	pulsar(escena,"Refuerzo")
	comprobar(not marcador._ofrece_arma and not marcador._ofrece_refuerzo, "Retirar avisos")
	await esperar(sim,4800)
	var fin: Dictionary = sim.instantanea()
	print("A06 victoria · ", sim.resumen())
	comprobar(fin.estado == "despejado" and fin.paso >= 3600 and fin.bajas == 78 and fin.monedas == 94 and fin.vida == 50,"Victoria")
	await foto("Victoria")
	if video: await get_tree().create_timer(2.).timeout
	pulsar(escena,"Repetir")
	sim = escena.reloj.partida
	comprobar(sim.preparando() and sim.resumen().monedas == 75 and sim.instantanea().tramos == [14,14,14] and not sim.instantanea().mejorada,"Repetir")
	if video:
		await get_tree().create_timer(1.).timeout
	else:
		pulsar(escena,"Carta")
		await esperar(sim,4800)
		print("A06 derrota · ", sim.resumen())
		comprobar(sim.resumen().estado == "derrota" and sim.paso_actual() == 3378, "Derrota")
		await foto("Derrota")
		pulsar(escena,"Repetir")
		comprobar(escena.reloj.partida.preparando(),"Reinicio tras caer")
	pulsar(escena,"Inicio")
	await get_tree().process_frame
	await get_tree().process_frame
	comprobar(menu.ensayo == null and menu.get_node("Jugar").has_focus(),"Volver")
	print("Prueba A06 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores == 0 else 1)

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
	var ruta := "user://B02-%s-%d.png" % [nombre,get_window().size.x]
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
	if "--breve" in OS.get_cmdline_user_args():
		await _breve(menu)
		return
	if video: await get_tree().create_timer(1.5).timeout
	pulsar(menu,"Jugar")
	var escena = menu.ensayo
	if not escena or not escena.reloj or escena.oleada != "duelo_pinar":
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
	await esperar(sim,3600)
	comprobar(sim.en_marcha() and not sim.instantanea().has("duelo"),"Esperar a los rezagados")
	await esperar(sim,5200)
	var fin: Dictionary = sim.instantanea()
	print("B02 victoria · ", sim.resumen())
	comprobar(fin.estado == "despejado" and fin.paso >= 3600 and fin.bajas == 78 and fin.monedas == 94 and fin.vida == 25 and fin.duelo.jefe.vida == 0 and fin.tramos == [14,0,14],"Victoria")
	await _resumen(escena)
	await foto("Victoria")
	comprobar(fin.parte.sellado and fin.parte.vivos == 1 and fin.parte.caidos == 1, "Parte de victoria")
	if video: await get_tree().create_timer(2.).timeout
	pulsar(escena,"Informe/Repetir")
	sim = escena.reloj.partida
	comprobar(sim.preparando() and sim.resumen().monedas == 75 and sim.instantanea().tramos == [14,14,14] and not sim.instantanea().mejorada,"Repetir")
	if video:
		await get_tree().create_timer(1.).timeout
	else:
		pulsar(escena,"Carta")
		await esperar(sim,4800)
		print("B02 derrota · ", sim.resumen())
		comprobar(sim.resumen().estado == "derrota" and sim.paso_actual() == 3378, "Derrota")
		await _resumen(escena)
		comprobar(not sim.instantanea().parte.sellado and not escena._escenario._persiana.visible, "Foco abierto")
		await foto("Derrota")
		pulsar(escena,"Informe/Principal")
		comprobar(escena.reloj.partida.preparando(),"Reinicio tras caer")
	pulsar(escena,"Inicio")
	await get_tree().process_frame
	await get_tree().process_frame
	comprobar(menu.ensayo == null and menu.get_node("Jugar").has_focus(),"Volver")
	print("Prueba B02 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores == 0 else 1)

func _breve(menu) -> void:
	pulsar(menu,"Duelo")
	var escena = menu.ensayo
	var sim = escena.reloj.partida
	comprobar(sim.paso_actual() == 3480,"Atajo al segundo 58")
	for muestra in [[3500,"Foco"],[3643,"Umbral"],[3657,"Estallido"],[3666,"Salto"],[3690,"Tierra"],[3800,"Aviso"],[3841,"Carga"],[4038,"Garras"],[4465,"Final"]]:
		await esperar(sim,muestra[0])
		await foto(muestra[1])
		if muestra[0] == 3800 and not video:
			pulsar(escena,"Pausa")
			var antes: Dictionary = sim.instantanea()
			for i in 8: await get_tree().process_frame
			comprobar(sim.instantanea()==antes, "Pausa durante el aviso")
			pulsar(escena,"Pausa")
	await esperar(sim,4800)
	comprobar(sim.resumen().estado == "despejado" and sim.paso_actual()==4500,"Victoria en ensayo")
	for toma in [[63,"Camara"],[121,"Persiana"],[164,"Cerrojo"],[199,"Sellado"]]:
		while escena._escenario._final < toma[0]: await get_tree().process_frame
		await foto(toma[1])
	await _resumen(escena)
	var parte: Dictionary = sim.instantanea().parte
	comprobar(parte.sellado and escena._escenario._persiana.visible,"Persiana cerrada")
	await foto("Informe")
	await get_tree().create_timer(2.4 if video else .15).timeout
	if not video:
		pulsar(escena,"Informe/Revivir")
		for i in 5: await get_tree().process_frame
		comprobar(not escena._informe.listo,"Repetir animación")
		var tecla := InputEventKey.new()
		tecla.keycode = KEY_SPACE
		tecla.pressed = true
		get_viewport().push_input(tecla)
		tecla.pressed = false
		get_viewport().push_input(tecla)
		for i in 3: await get_tree().process_frame
		comprobar(escena._informe.listo and parte == sim.instantanea().parte,"Omitir sin repetir resultado")
	pulsar(escena,"Informe/Principal")
	await get_tree().create_timer(1.2).timeout
	comprobar(sim.en_descanso() and sim.paso_actual()==4500 and sim.instantanea().parte == parte,"Descanso sin avances")
	await foto("Descanso")
	if video: await get_tree().create_timer(1.2).timeout
	pulsar(escena,"Informe/Resumen")
	await get_tree().create_timer(.75).timeout
	pulsar(escena,"Informe/Otra")
	sim = escena.reloj.partida
	await esperar(sim,6300)
	await _resumen(escena)
	var perdido: Dictionary = sim.instantanea().parte
	comprobar(perdido.contraataque and not perdido.sellado and perdido.lider==0 and perdido.faltaron == 2, "Contraataque letal")
	comprobar(not escena._escenario._persiana.visible and not sim.descansar(),"Sin sellado ni descanso")
	await foto("Contraataque")
	if video: await get_tree().create_timer(3.2).timeout
	pulsar(escena,"Informe/Otra")
	comprobar(escena.reloj.partida.paso_actual()==3480, "Repetir el duelo")
	if not video:
		# La cámara fija omite la película, pero mantiene el resultado y la persiana.
		var mover := InputEventKey.new()
		mover.keycode = KEY_M
		mover.pressed = true
		get_viewport().push_input(mover)
		mover.pressed = false
		get_viewport().push_input(mover)
		await esperar(escena.reloj.partida,4600)
		for i in 4: await get_tree().process_frame
		comprobar(escena._informe.listo and escena._escenario._persiana.visible and not escena.get_node("Informe/Revivir").visible, "Movimiento reducido")
		pulsar(escena,"Informe/Inicio")
		for i in 5: await get_tree().process_frame
		comprobar(menu.ensayo == null,"Regreso desde resumen")
	print("Prueba B02 breve · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores == 0 else 1)

func _resumen(escena) -> void:
	for i in 1200:
		if escena._informe.listo: return
		await get_tree().process_frame
	comprobar(false,"Tiempo de espera del informe agotado")

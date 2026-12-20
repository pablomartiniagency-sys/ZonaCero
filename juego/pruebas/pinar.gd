extends "res://pruebas/continuar.gd"
## B06. Partida de campaña sin atajos. Con --salida y --segunda se usan dos procesos.
func carpeta() -> String:
	var id := "%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	for arg in args:
		if arg.begins_with("--serie="): id = arg.sha256_text().left(16)
	var ruta := "user://recorrido-b06-" + id
	DirAccess.make_dir_recursive_absolute(ruta)
	return ruta

func foto(nombre: String) -> void:
	if not fotos: return
	await RenderingServer.frame_post_draw
	var ruta := "user://B06-%s-%d.png" % [nombre,get_window().size.x]
	comprobar(get_viewport().get_texture().get_image().save_png(ruta) == OK, ruta)

func terminar() -> void:
	print("Prueba B06 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores==0 else 1)

func referencia(config: Dictionary, semilla: int) -> Dictionary:
	# La misma secuencia sin cerrar el programa ni depender de los FPS del dibujo.
	var reloj := preload("res://simulacion/reloj.gd").new(config,semilla)
	var sim := reloj.partida
	sim.reclutar()
	reloj.actualizar(30.)
	sim.invertir("carabina")
	reloj.actualizar(23.)
	sim.invertir("refuerzo")
	reloj.actualizar(45.)
	return sim.instantanea()

func probar(menu) -> void:
	await get_tree().process_frame
	comprobar(AudioServer.is_bus_mute(0) and menu.volumen.nivel.value==0,"Abrir en silencio")
	pulsar(menu,"Volumen/Sonido")
	comprobar(menu.volumen.nivel.value==25. and AudioServer.get_bus_volume_db(0)<-21.,"Activación suave")
	menu.volumen.nivel.value = 100.
	comprobar(AudioServer.get_bus_volume_db(0)<=-10.,"Límite de volumen")
	pulsar(menu,"Volumen/Sonido")
	comprobar(AudioServer.is_bus_mute(0),"Silenciar")
	if "--segunda" not in args:
		comprobar(menu.carga.is_empty() and menu.get_node("Jugar").text=="Jugar","Partir de cero")
		if errores: return terminar()
		await foto("Inicio")
		pulsar(menu,"Jugar")
		var escena = menu.ensayo
		var sim = escena.reloj.partida
		comprobar(sim.preparando() and sim.resumen().monedas==75,"Presupuesto inicial")
		await foto("Reclutar")
		pulsar(escena,"Carta")
		comprobar(sim.resumen().monedas==50 and sim.resumen().vida==25,"Primer Voluntario")
		await esperar(sim,600)
		await foto("Decision")
		await esperar(sim,4800)
		await _resumen(escena)
		var derrota: Dictionary = sim.instantanea().parte
		print("B06 derrota ",JSON.stringify(derrota))
		comprobar(not derrota.sellado and derrota.paso==3378 and derrota.bajas==41 and derrota.lider<0,"Derrota ante la horda")
		comprobar(not escena._escenario._persiana.visible and derrota.perdidas==91 and derrota.monedas==0,"Foco abierto y saldo perdido")
		await foto("Derrota")
		pulsar(escena,"Informe/Principal")
		sim = escena.reloj.partida
		comprobar(sim.preparando() and sim.resumen().monedas==75 and sim.compras().is_empty(),"Reintentar desde cero")
		pulsar(escena,"Carta")
		await esperar(sim,1800)
		pulsar(escena,"Carabina")
		await esperar(sim,3160)
		pulsar(escena,"Pausa")
		var antes: Dictionary = sim.instantanea()
		comprobar(antes.paso==3160 and antes.monedas==99 and antes.balas.size()==1,"Salida con una bala en vuelo")
		print("B06 salida ",JSON.stringify(sim.resumen())," · ",JSON.stringify(sim.compras())," · ",JSON.stringify(antes).sha256_text())
		await foto("Salida")
		await _salir(escena)
		comprobar(menu.carga.get("estado",{})==antes,"Mismo estado al volver al inicio")
		if "--salida" in args:
			terminar()
			return
	comprobar(not menu.carga.is_empty() and menu.get_node("Jugar").text=="Continuar","Detectar el guardado")
	if errores: return terminar()
	await foto("Guardado")
	pulsar(menu,"Jugar")
	var juego = menu.ensayo
	var partida = juego.reloj.partida
	for i in 6: await get_tree().process_frame
	var estado: Dictionary = partida.instantanea()
	print("B06 recarga ",JSON.stringify(partida.resumen())," · ",JSON.stringify(partida.compras())," · ",JSON.stringify(estado).sha256_text())
	comprobar(juego.reloj.pausado and estado.paso==3160 and estado.balas.size()==1 and estado.monedas==99 and partida.compras()==[[1800,"carabina"]],"Continuar en el paso de salida")
	await foto("Continuar")
	pulsar(juego,"Pausa")
	await esperar(partida,3180)
	pulsar(juego,"Refuerzo")
	await esperar(partida,3900)
	comprobar(partida.instantanea().has("duelo") and partida.compras()==[[1800,"carabina"],[3180,"refuerzo"]],"Dos compras y duelo")
	await foto("Duelo")
	await esperar(partida,5200)
	await _resumen(juego)
	var victoria: Dictionary = partida.instantanea().parte
	print("B06 victoria ",JSON.stringify(victoria))
	var continua := referencia(juego._config,juego.SEMILLA)
	print("B06 continua ",continua.paso," · decisiones ",partida.compras())
	comprobar(partida.instantanea()==continua,"La salida no altera el combate")
	comprobar(victoria.sellado and victoria.bajas==78 and victoria.vida==25 and victoria.lider==0,"Sobrevivir al líder")
	comprobar(juego._escenario._persiana.visible and victoria.monedas==94 and victoria.dano==1200,"Sellado y balance")
	await foto("Victoria")
	pulsar(juego,"Informe/Principal")
	await get_tree().create_timer(.8).timeout
	await foto("Descanso")
	for i in 2:
		await _salir(juego,"Informe/Inicio")
		pulsar(menu,"Jugar")
		juego = menu.ensayo
		comprobar(juego.reloj.partida.en_descanso() and juego.reloj.partida.instantanea().parte==victoria,"Descanso sin duplicar resultado")
	await _salir(juego,"Informe/Inicio")
	var ruta: String = menu.archivo.ruta
	for nombre in [ruta,ruta+".bak"]: DirAccess.remove_absolute(nombre)
	DirAccess.remove_absolute(ruta.get_base_dir())
	terminar()

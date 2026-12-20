extends "res://pruebas/minuto.gd"
## Pruebas en una carpeta desechable incluso dentro del paquete de Windows.
var args := OS.get_cmdline_user_args()

func carpeta() -> String:
	var id := "%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	for arg in args:
		if arg.begins_with("--serie="): id = arg.sha256_text().left(16)
	var ruta := "user://ensayo-b03-" + id
	DirAccess.make_dir_recursive_absolute(ruta)
	return ruta

func foto(nombre: String) -> void:
	if not fotos: return
	await RenderingServer.frame_post_draw
	var ruta := "user://B03-%s-%d.png" % [nombre,get_window().size.x]
	comprobar(get_viewport().get_texture().get_image().save_png(ruta) == OK, ruta)

func _salir(escena: Node, boton := "Inicio") -> void:
	pulsar(escena,boton)
	for i in 3: await get_tree().process_frame

func _avanzar(escena, paso: int) -> void:
	escena.reloj.actualizar((paso-escena.reloj.partida.paso_actual())/60.)
	escena._presentar(0.)

func probar(menu) -> void:
	await get_tree().process_frame
	var archivo = menu.archivo
	var escena
	if "--segunda" not in args:
		comprobar(menu.carga.is_empty(),"Perfil aislado")
		pulsar(menu,"Jugar")
		escena = menu.ensayo
		escena.set_process(false)
		pulsar(escena,"Carta")
		_avanzar(escena,1800)
		pulsar(escena,"Carabina")
		_avanzar(escena,3120)
		_avanzar(escena,3160)
		await foto("Antes")
		comprobar(archivo.cargar().estado.paso == 3120,"Autoguardado periódico previo al cierre")
		if "--esperar-cierre" in args:
			print("B03 lista para cerrar en 3160 · ",archivo.ruta)
			await get_tree().create_timer(45).timeout
			get_tree().quit(1)
			return
		await _salir(escena)
	else:
		comprobar(not menu.carga.is_empty(),"Cargar desde otro proceso")
	if menu.carga.is_empty():
		get_tree().quit(1)
		return
	var antes: Dictionary = menu.carga.estado.duplicate(true)
	comprobar(antes.paso == 3160 and antes.monedas == 99 and antes.balas.size() == 1,"Paso de salida y bala en vuelo")
	await foto("Portada")
	pulsar(menu,"Duelo")
	await _salir(menu.ensayo)
	comprobar(menu.carga.estado == antes,"El ensayo no reemplaza la partida")
	for i in 2:
		pulsar(menu,"Jugar")
		escena = menu.ensayo
		for j in 6: await get_tree().process_frame
		comprobar(escena.reloj.pausado and escena.reloj.partida.instantanea() == antes,"Restaurar combate en pausa")
		var panel = escena.get_node("Consultas")
		pulsar(panel,"Acceso2")
		comprobar(panel._detalle[0].horda.dano == antes.dano and panel._detalle[0].horda.bajas == antes.bajas,"Recuperar detalle de la horda")
		pulsar(panel,"Cerrar")
		comprobar(escena.reloj.pausado and escena.reloj.partida.instantanea()==antes,"Mantener pausa al cargar y consultar")
		if i == 0:
			await foto("Continuar")
			await _salir(escena)
	pulsar(escena,"Pausa")
	_avanzar(escena,3180)
	pulsar(escena,"Refuerzo")
	_avanzar(escena,3900)
	await _salir(escena)
	pulsar(menu,"Jugar")
	escena = menu.ensayo
	comprobar(escena.reloj.pausado and escena.reloj.partida.paso_actual() == 3900,"Cargar duelo")
	await foto("Duelo")
	pulsar(escena,"Pausa")
	_avanzar(escena,5200)
	escena._escenario._final = 121.
	await _escape(escena)
	comprobar(menu.carga.vista.final >= 121. and menu.carga.vista.final < 241.,"Conservar animación")
	pulsar(menu,"Jugar")
	escena = menu.ensayo
	await _resumen(escena)
	for i in 2:
		await _salir(escena,"Informe/Inicio")
		pulsar(menu,"Jugar")
		escena = menu.ensayo
		comprobar(escena._informe.listo and escena._informe.parte.monedas == 94 and escena._informe.parte.sellado,"Resumen único")
	pulsar(escena,"Informe/Principal")
	await get_tree().create_timer(.75).timeout
	for i in 2:
		await _salir(escena,"Informe/Inicio")
		pulsar(menu,"Jugar")
		escena = menu.ensayo
		comprobar(escena._informe.descanso and escena.reloj.partida.en_descanso() and escena._informe.parte.monedas == 94,"Mantener descanso")
	await foto("Descanso")
	var ruta: String = archivo.ruta
	await _salir(escena,"Informe/Inicio")
	var f := FileAccess.open(ruta,FileAccess.WRITE)
	f.store_string("incompleto")
	f.close()
	menu._leer_partida()
	comprobar(not archivo.aviso.is_empty() and menu.carga.vista.reposo,"Usar copia desde la portada")
	await foto("Copia")
	pulsar(menu,"Jugar")
	await _salir(menu.ensayo,"Informe/Inicio")
	comprobar(archivo.aviso.is_empty(),"Recuperar principal")
	for nombre in [ruta,ruta+".bak"]: DirAccess.remove_absolute(nombre)
	DirAccess.remove_absolute(ruta.get_base_dir())
	print("Prueba B03 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores == 0 else 1)

func _escape(escena: Node) -> void:
	escena.volver.emit()
	for i in 3: await get_tree().process_frame

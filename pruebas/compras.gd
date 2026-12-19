extends SceneTree
const Inicio := preload("res://inicio/inicio.tscn")
var errores := 0
var fotos := "--capturas" in OS.get_cmdline_user_args()
var carpeta := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("capturas")

func _initialize() -> void:
	if fotos: DirAccess.make_dir_recursive_absolute(carpeta)
	call_deferred("_probar")

func comprobar(bien: bool, mensaje: String) -> void:
	if not bien:
		push_error(mensaje)
		errores += 1

func _foto(nombre: String) -> void:
	if not fotos: return
	var ruta := carpeta.path_join("A05-%s-%d.png" % [nombre, root.size.x])
	comprobar(root.get_texture().get_image().save_png(ruta) == OK, "Captura")

func _clic(lugar: Vector2) -> void:
	var mover := InputEventMouseMotion.new()
	mover.position = lugar
	root.push_input(mover, true)
	for pulsado in [true, false]:
		var raton := InputEventMouseButton.new()
		raton.button_index = MOUSE_BUTTON_LEFT
		raton.position = lugar
		raton.pressed = pulsado
		root.push_input(raton, true)

func pulsar(escena: Node, nombre: String) -> void:
	var boton: Button = escena.get_node(nombre)
	comprobar(boton.is_visible_in_tree() and not boton.disabled, "Botón " + nombre)
	_clic(boton.get_global_rect().get_center())

func _probar() -> void:
	var menu = Inicio.instantiate()
	menu.persistir = false
	root.add_child(menu)
	await RenderingServer.frame_post_draw
	pulsar(menu,"Ensayo")
	var escena = menu.ensayo
	await RenderingServer.frame_post_draw
	_foto("Inicio")
	pulsar(escena,"Carta")
	_clic(Vector2(1012,801))
	for i in 24: await RenderingServer.frame_post_draw
	_foto("Elegir")
	var sim = escena.reloj.partida
	comprobar(sim.resumen().monedas == 50 and sim.resumen().bajas == 0, "Doble clic inicial antes de la primera baja")
	pulsar(escena,"Pausa")
	pulsar(escena,"Carabina")
	comprobar(sim.resumen().monedas == 47 and sim.instantanea().mejorada,"Compra en pausa")
	pulsar(escena,"Refuerzo")
	comprobar(sim.resumen().monedas == 16 and sim.instantanea().defensores.size() == 2,"Reclutar refuerzo")
	pulsar(escena,"Pausa")
	for i in 61: await RenderingServer.frame_post_draw
	_foto("Ambas")
	escena.reiniciar()
	await RenderingServer.frame_post_draw
	for indice in [1,2,0]:
		pulsar(escena,"Comparar")
		await RenderingServer.frame_post_draw
		var tabla = escena.get_node("Resultados")
		if not tabla.visible or tabla.filas.size() != 3:
			push_error("Comparativa incompleta")
			quit(1)
			return
		if indice == 1:
			_foto("Comparar")
			for i in [1,2,0]:
				_clic(tabla.get_child(4+i).get_global_rect().get_center())
				await RenderingServer.frame_post_draw
				comprobar(tabla.segundo == [1,15,24][i],"Cambio de momento")
				_foto("Comparar%d" % tabla.segundo)
		elif indice == 2:
			_clic(tabla.get_child(6).get_global_rect().get_center())
			await RenderingServer.frame_post_draw
		else:
			_clic(tabla.get_child(4).get_global_rect().get_center())
			await RenderingServer.frame_post_draw
		var f: Dictionary = tabla.filas[indice]
		_clic(tabla.get_child(indice).get_global_rect().get_center())
		comprobar(not tabla.visible and escena.reloj.repeticion == f.opcion,"Ver "+f.opcion)
		for i in 850:
			await RenderingServer.frame_post_draw
			if i == (747 if indice == 2 else 164): _foto(f.opcion)
			if escena.reloj.partida.terminada(): break
		var final: Dictionary = escena.reloj.partida.instantanea()
		for campo in ["estado","monedas","disparos","paso","defensores","tramos","dano","bajas"]:
			comprobar(f[campo] == final[campo],"Repetición "+f.opcion+" · "+campo)
		print("Repetición ",f.opcion," · ",escena.reloj.partida.resumen())
		_foto("Fin-"+f.opcion)
	pulsar(escena,"Repetir")
	comprobar(escena.reloj.partida.preparando() and escena.reloj.repeticion == "" and escena.reloj.partida.resumen().monedas == 75,"Vuelta a compra manual")
	pulsar(escena,"Comparar")
	pulsar(escena.get_node("Resultados"),str(escena.get_node("Resultados").get_child(3).name))
	comprobar(not escena.get_node("Resultados").visible and escena.reloj.partida.preparando(),"Cerrar tabla")
	print("Pruebas de compra · ",errores," fallos · ",root.size)
	quit(0 if errores == 0 else 1)

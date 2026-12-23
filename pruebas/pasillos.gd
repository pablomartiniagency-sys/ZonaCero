extends SceneTree
## Ensayo aislado de las doce salidas. --capturas-j03=<directorio> guarda imágenes de la escena real.

const Defensa := preload("res://partida/defensa.tscn")
const Via := preload("res://vista/pasillos.gd")
var fallos := 0
var directorio := ""

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capturas-j03="):
			directorio = arg.trim_prefix("--capturas-j03=")
	_probar.call_deferred()

func _comprobar(valido: bool, mensaje: String) -> void:
	if not valido:
		push_error(mensaje)
		fallos += 1

func _capturar(nombre: String) -> void:
	if directorio.is_empty() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var archivo := directorio.path_join("%s_%d.png" % [nombre, root.size.x])
	_comprobar(root.get_texture().get_image().save_png(archivo) == OK, "Captura " + archivo)

func _probar() -> void:
	for zona in 12:
		var escena := Defensa.instantiate()
		escena.oleada = "expedicion_pinar"
		root.add_child(escena)
		escena.process_mode = Node.PROCESS_MODE_DISABLED
		var partida = escena.reloj.partida
		partida.preparar_zona_mundial(zona, true)
		var estado: Dictionary = partida.instantanea()
		var n: int = estado.tramos.size()
		var carriles := 1 + zona / 3
		_comprobar(Via.carriles(n) == carriles and estado.frente.size() == n, "Tramos Z%d" % (zona + 1))
		var umbral: Vector2 = Via.UMBRALES[carriles - 1]
		for i in n:
			var origen := Via.recorrido(n, i, 17, 1200, estado.frente[i], 1200)
			_comprobar(origen.y == umbral.y and absf(origen.x - umbral.x) < 70, "Fila fuera del portal")
			var anterior := origen
			for j in 40:
				var d := lerpf(1200., estado.frente[i], (j + 1) / 40.)
				var pos := Via.recorrido(n, i, 17, d, estado.frente[i], 1200)
				_comprobar(pos.x < anterior.x and pos.distance_to(anterior) < 60, "Salto en el pasillo")
				anterior = pos
			_comprobar(anterior.distance_to(Via.contacto(n, i)) < 20., "Contacto con el tramo incorrecto")
			var jefe := {"tramo": i, "distancia": 400.}
			_comprobar(Via.pie_lider(n, jefe, 0.) == umbral and Via.pie_lider(n, jefe, 1.).y == Via.centro_muro(n, i).y, "Salto del líder")
		escena._presentar(0.)
		for i in 200:
			partida.avanzar()
			if i % 4 == 3:
				escena._presentar(4. / 60.)
			if i == 39 or i == 199:
				await _capturar("zona_%02d_%d" % [zona + 1, i + 1])
		escena.free()
	print("J03 · doce salidas y cuatro configuraciones de carril · %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)

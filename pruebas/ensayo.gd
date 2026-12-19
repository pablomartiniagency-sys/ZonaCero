extends SceneTree
# Ejecutar con --fixed-fps N y -- --fps=N. El juego usa el delta de Godot.
const Inicio := preload("res://inicio/inicio.tscn")
var errores := 0
var fps := 60
var fotos := false
var carpeta := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("capturas")

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fps="): fps = arg.get_slice("=",1).to_int()
		if arg == "--capturas": fotos = true
	if fotos: DirAccess.make_dir_recursive_absolute(carpeta)
	call_deferred("_probar")

func comprobar(bien: bool, mensaje: String) -> void:
	if not bien:
		push_error(mensaje)
		errores += 1

func _foto(nombre: String) -> void:
	var ruta := carpeta.path_join("A02-%s-%d.png" % [nombre, root.size.x])
	comprobar(root.get_texture().get_image().save_png(ruta) == OK, "Captura")

func _probar() -> void:
	var menu = Inicio.instantiate()
	menu.persistir = false
	root.add_child(menu)
	await RenderingServer.frame_post_draw
	if fotos: _foto("Inicio")
	menu.abrir_ensayo()
	var escena = menu.ensayo
	escena.get_node("Pausa").pressed.emit()
	await RenderingServer.frame_post_draw
	comprobar(escena.reloj.partida.resumen().paso == 0, "Pausa")
	escena.get_node("Pausa").pressed.emit()
	var cuenta := 0
	while not escena.reloj.partida.terminada() and cuenta < fps * 20:
		await RenderingServer.frame_post_draw
		cuenta += 1
		var paso: int = escena.reloj.partida.resumen().paso
		if fotos and paso in [165, 413, 644] and fps == 60:
			_foto(str(paso))
		if paso != mini(706, floori(60.*cuenta/fps)):
			comprobar(false, "Reloj desviado en fotograma %d, paso %d" % [cuenta, paso])
			break
	var final: Dictionary = escena.reloj.partida.resumen()
	print("DIBUJO ",fps," FPS · ",cuenta," fotogramas · ",JSON.stringify(final))
	comprobar(final == {"paso":706,"monedas":59,"bajas":9,"vida":25,"disparos":18,"estado":"despejado"}, "Cierre del ensayo")
	if fotos: _foto("Final")
	escena.get_node("Repetir").pressed.emit()
	comprobar(escena.reloj.partida.resumen().paso == 0 and not escena.reloj.pausado, "Repetición")
	escena.get_node("Inicio").pressed.emit()
	await RenderingServer.frame_post_draw
	comprobar(menu.ensayo == null and menu.visita.visible, "Regreso")
	print("Pruebas con dibujo · ", errores, " fallos")
	quit(0 if errores == 0 else 1)

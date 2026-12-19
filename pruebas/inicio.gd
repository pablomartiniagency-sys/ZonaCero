extends SceneTree

var fallos := 0
var carpeta := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("capturas")
var fotos := "--capturas" in OS.get_cmdline_user_args()

func _initialize() -> void:
	call_deferred("_probar")

func comprobar(valido: bool, mensaje: String) -> void:
	if not valido:
		push_error(mensaje)
		fallos += 1

func _capturar(nombre: String) -> void:
	if not fotos:
		return
	await RenderingServer.frame_post_draw
	var ruta := carpeta.path_join("%s-%d.png" % [nombre, root.size.x])
	var error := root.get_texture().get_image().save_png(ruta)
	comprobar(error == OK, "Falló la captura " + ruta)

func _probar() -> void:
	if fotos:
		DirAccess.make_dir_recursive_absolute(carpeta)
	var ruta: String = ProjectSettings.get_setting("application/run/main_scene")
	var escena := load(ruta) as PackedScene
	if escena == null:
		quit(1)
		return
	var menu = escena.instantiate()
	menu.persistir = false
	root.add_child(menu)
	await process_frame
	comprobar(menu.is_node_ready(), "Fallo de inicio")
	comprobar(menu.get_node("Jugar").has_focus(), "Jugar debe abrirse por teclado")
	comprobar(menu.get_node("Pinar").material.get_shader_parameter("aldeas") is Texture2D, "Paisaje ausente")
	await _capturar("Portada")
	menu.visita.pressed.emit()
	await create_timer(.85).timeout
	comprobar(menu.explorando and menu.transicion == 1., "Entrada en El Pinar")
	var tecla := InputEventKey.new()
	tecla.pressed = true
	tecla.keycode = KEY_RIGHT
	menu.destino = .25
	menu._input(tecla)
	comprobar(is_equal_approx(menu.destino, .47), "Desplazamiento")
	await _capturar("Pinar")
	tecla.keycode = KEY_ESCAPE
	menu._input(tecla)
	await create_timer(.85).timeout
	comprobar(not menu.explorando and menu.transicion == 0., "Regreso al menú")
	_pulsar(KEY_F2)
	var ensayo = menu.ensayo
	if ensayo == null:
		push_error("No se abrió el ensayo con F2")
		quit(1)
		return
	_pulsar(KEY_SPACE)
	await process_frame
	comprobar(ensayo.reloj.pausado and ensayo.reloj.partida.resumen().paso == 0, "Pausa por teclado")
	_pulsar(KEY_SPACE)
	await create_timer(.15).timeout
	comprobar(ensayo.reloj.partida.resumen().paso > 0, "Reanudar por teclado")
	_pulsar(KEY_R)
	comprobar(ensayo.reloj.partida.resumen().paso == 0, "Repetir por teclado")
	_pulsar(KEY_ESCAPE)
	await process_frame
	comprobar(menu.ensayo == null and menu.get_node("Ensayo").has_focus(), "Volver al menú con Esc")
	menu.get_node("Jugar").grab_focus()
	_pulsar(KEY_ENTER)
	var frente = menu.ensayo
	if not frente or not frente.has_node("Carta"):
		push_error("No se abrió Jugar con Intro")
		quit(1)
		return
	comprobar(frente.reloj.partida.preparando(), "Intro abre sin gastar")
	_pulsar(KEY_ENTER)
	comprobar(frente.reloj.partida.resumen().monedas == 50 and frente.get_node("Carta").disabled, "Reclutar con Intro")
	_pulsar(KEY_SPACE)
	comprobar(frente.reloj.pausado, "Pausar la defensa")
	_pulsar(KEY_R)
	comprobar(frente.reloj.partida.preparando() and frente.get_node("Carta").has_focus(), "Reiniciar en pausa")
	_pulsar(KEY_SPACE)
	comprobar(frente.reloj.partida.resumen().monedas == 50, "Reclutar con Espacio")
	_pulsar(KEY_ESCAPE)
	await process_frame
	comprobar(menu.ensayo == null and menu.get_node("Jugar").has_focus(), "Regreso desde la defensa")
	print("Prueba de inicio · ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)

func _pulsar(codigo: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.pressed = true
	root.push_input(evento)
	evento.pressed = false
	root.push_input(evento)

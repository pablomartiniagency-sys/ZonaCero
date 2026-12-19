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
	var ruta := carpeta.path_join("A04-%s-%d.png" % [nombre, root.size.x])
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

func _probar() -> void:
	var menu = Inicio.instantiate()
	menu.persistir = false
	root.add_child(menu)
	await RenderingServer.frame_post_draw
	_foto("Menu")
	_clic(menu.get_node("Ensayo").get_global_rect().get_center())
	var escena = menu.ensayo
	if not escena or not escena.has_node("Carta") or not escena.reloj:
		push_error("No se pudo entrar por Probar asedio")
		quit(1)
		return
	var carta: Button = escena.get_node("Carta")
	var sim = escena.reloj.partida
	for i in 12: await RenderingServer.frame_post_draw
	_foto("Reclutar")
	comprobar(carta.visible and not carta.disabled and carta.has_focus(), "Carta inicial")
	comprobar(sim.preparando() and sim.resumen().monedas == 75 and sim.resumen().vida == 0 and sim.resumen().paso == 0, "Espera sin combatientes")
	var destino := carta.global_position + Vector2(560,80)
	_clic(destino)
	_clic(destino)
	if not sim.en_marcha():
		push_error("El botón no ha reclutado al Voluntario")
		quit(1)
		return
	comprobar(carta.disabled and sim.resumen().monedas == 50 and sim.resumen().vida == 25, "Cargo único")
	await RenderingServer.frame_post_draw
	comprobar(sim.resumen().disparos == 1 and sim.instantanea().balas.size() == 1, "Primer tiro")
	_foto("Disparo")
	var puesto: Vector2 = escena.get_node("Frente").global_position + escena.get_node("Frente").PIES
	comprobar(sim.instantanea().tramos == [14,14,14], "Tres tramos intactos")
	for i in 1573:
		await RenderingServer.frame_post_draw
		match sim.resumen().paso:
			910:
				_foto("Desgaste")
				var antes: Dictionary = sim.instantanea()
				_clic(escena.get_node("Pausa").get_global_rect().get_center())
				for j in 10: await RenderingServer.frame_post_draw
				comprobar(antes == sim.instantanea(), "Pausa durante la defensa")
				_clic(escena.get_node("Pausa").get_global_rect().get_center())
			1030: _foto("Brecha")
			1340: _foto("Cruce")
			1480: _foto("Herida")
		if escena.get_node("Frente").global_position + escena.get_node("Frente").PIES != puesto:
			comprobar(false,"Desplazamiento del puesto")
			break
	for i in 38: await RenderingServer.frame_post_draw
	_foto("Caida")
	for i in 70: await RenderingServer.frame_post_draw
	_foto("Final")
	comprobar(sim.resumen().estado == "derrota" and sim.resumen().monedas == 69 and sim.instantanea().tramos == [6,0,0], "Asedio")
	_clic(escena.get_node("Cambiar").get_global_rect().get_center())
	comprobar(escena.oleada == "patrulla_pinar" and escena.reloj.partida.preparando(), "Probar patrulla")
	_clic(destino)
	for i in 1281: await RenderingServer.frame_post_draw
	var final: Dictionary = escena.reloj.partida.instantanea()
	for i in 115: await RenderingServer.frame_post_draw
	_foto("Patrulla")
	comprobar(final.estado == "despejado" and final.monedas == 66 and final.tramos == [14,8,2], "Patrulla")
	_clic(escena.get_node("Repetir").get_global_rect().get_center())
	comprobar(escena.reloj.partida.preparando() and escena.reloj.partida.resumen().monedas == 75 and not carta.disabled, "Repetir")
	comprobar(escena.reloj.partida.instantanea().tramos == [14,14,14], "Restaurar tramos")
	_clic(escena.get_node("Cambiar").get_global_rect().get_center())
	comprobar(escena.oleada == "asedio_pinar", "Volver al asedio")
	_clic(carta.global_position + Vector2(78,78))
	comprobar(escena.reloj.partida.resumen().monedas == 50, "Clic sobre retrato")
	_clic(escena.get_node("Inicio").get_global_rect().get_center())
	await RenderingServer.frame_post_draw
	comprobar(menu.ensayo == null and menu.get_node("Ensayo").has_focus(), "Regreso")
	print("Reclutamiento · ", errores, " fallos · ", root.size, " · ", sim.resumen())
	quit(0 if errores == 0 else 1)

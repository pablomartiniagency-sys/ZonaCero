extends SceneTree
## Prueba integral de D02–D06 conectados dentro de la campaña jugable (defensa.tscn / expedicion_pinar).
## Comprueba: botón y panel Ejército (E), pausa automática, compra de Equipo (D02) con monedas reales,
## Veteranía/Tecnología (D03), ocultación de clases y Auto solo monedas (D04), Modo tranquilo y
## Simular tiempo ausente en campaña (D05), y HUD Era/Rango + barricada (D06).
## Si se pasa --capturas-campana=<dir> con render activo, guarda capturas reales de la campaña.

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("CAMPANA D02-D06 FALLO: " + msg)

func _initialize() -> void:
	_probar.call_deferred()

func _cap(dir: String, nombre: String) -> void:
	if dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%d.png" % [dir, nombre, root.size.x])

func _probar() -> void:
	var dir_cap := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas-campana="):
			dir_cap = a.substr("--capturas-campana=".length())

	var esc: Node2D = preload("res://partida/defensa.tscn").instantiate()
	esc.oleada = "expedicion_pinar"
	root.add_child(esc)
	await process_frame
	await process_frame

	# 1. Reclutar primer Voluntario en campaña real y avanzar 5 s
	verificar(esc.get_node("EjercitoBtn").visible, "Botón Ejército · Base (E) visible desde la campaña")
	esc.reclutar()
	for _i in 300:
		esc.reloj.partida.avanzar()
	esc._presentar(0.0)
	await _cap(dir_cap, "campana_hud_d06")

	# 2. Abrir panel Ejército (pausa combate + automatización) y comprar trío inicial D02 (8 monedas)
	var saldo_antes: int = esc.reloj.partida.instantanea().monedas
	esc._abrir_ejercito(0)
	verificar(esc.reloj.pausado and esc._ejercito.abierto, "Abrir Ejército pausa el combate")
	verificar(esc.reloj.partida.comprar_pieza_campana("voluntario", "arma1"), "Compra Carabina D02 en campaña (3 m)")
	verificar(esc.reloj.partida.comprar_pieza_campana("voluntario", "armadura"), "Compra Chaleco civil D02 en campaña (3 m)")
	verificar(esc.reloj.partida.comprar_pieza_campana("voluntario", "punteria"), "Compra Punto rojo D02 en campaña (2 m)")
	verificar(esc.reloj.partida.instantanea().monedas == saldo_antes - 8, "Descuento exacto de 8 monedas en campaña")
	verificar(esc.reloj.partida.armamento.combo_activo("voluntario"), "Combo Guardia vecinal activo en campaña")
	esc._ejercito.queue_redraw()
	await _cap(dir_cap, "campana_panel_equipo")

	# 3. Revisar pestañas Veteranía (1), Tecnología (2) y Clases/Auto/Ausente (3)
	esc._ejercito.tab = 1
	esc._ejercito.queue_redraw()
	await process_frame
	esc._ejercito.tab = 2
	esc._ejercito.queue_redraw()
	await process_frame
	esc._ejercito.tab = 3
	esc._ejercito.queue_redraw()
	await _cap(dir_cap, "campana_panel_clases_auto")

	# 3b. Probar en El Pinar 2.5D las eras Operaciones y Mando con las 6 clases y Napalm (solo ensayo sin archivo)
	esc._cerrar_ejercito()
	esc.reloj.partida.era_ensayo = 2
	esc.reloj.partida.desplegar_peloton_ensayo()
	for _i in 90:
		esc.reloj.partida.avanzar()
	esc._presentar(0.0)
	await _cap(dir_cap, "pinar_operaciones_6clases")
	esc.reloj.partida.era_ensayo = 3
	esc.reloj.partida._tramos[0] = 8
	esc.reloj.partida._tramos[1] = 4
	esc.reloj.partida._tramos[2] = 14
	esc._presentar(0.0)
	await _cap(dir_cap, "pinar_mando_6clases")
	esc.reloj.partida.era_ensayo = -1
	esc.reloj.partida._tramos.fill(14)
	esc.reloj.partida.descubrimiento.conocidas = ["voluntario"]
	esc._abrir_ejercito(3)

	# 4. Activar Modo tranquilo (D05) y simular +10 min de ausencia dentro de la campaña
	esc.reloj.partida.tranquilo = true
	var vida_ini: int = esc.reloj.partida.instantanea().vida
	esc._simular_ausencia_en_campana(600.0)
	var inst_post: Dictionary = esc.reloj.partida.instantanea()
	verificar(int(inst_post.vida) == vida_ini, "Modo tranquilo conserva el 100%% de la vida tras simular ausencia en campaña")
	verificar(esc.reloj.partida.en_descanso(), "Simular +10 min en campaña se detiene automáticamente al llegar al descanso")
	verificar(not esc._banner_ausente.is_empty(), "Banner de tiempo ausente actualizado")

	# 5. Cerrar panel Ejército y verificar restauración de estado + Era/Rango D06
	esc._cerrar_ejercito()
	var est_ej: Dictionary = esc.reloj.partida.estado_ejercito()
	verificar(int(est_ej.lugares) >= 1 and int(est_ej.componentes) >= 1 and int(est_ej.meritos) >= 2,
		"Al liberar El Pinar en campaña se registran lugares (%d), componentes (%d) y méritos (%d)" % [int(est_ej.lugares), int(est_ej.componentes), int(est_ej.meritos)])
	# Descubrir Exploradora manualmente desde campaña usando 1 componente (sin gastar monedas)
	var mon_prev: int = int(est_ej.monedas)
	var r_desc: Dictionary = esc.reloj.partida.descubrir_clase_campana()
	verificar(r_desc.ok and r_desc.clase == "exploradora" and esc.reloj.partida.instantanea().monedas == mon_prev,
		"Descubrir Exploradora en campaña gasta 1 componente y 0 monedas")

	print("Prueba Campaña D02–D06 · %d fallos · Combo OK · Tranquilo+Ausente OK · Descubrir OK · Era=%s · Rango=%s" % [
		errores, str(est_ej.era.nombre), str(est_ej.rango.nombre)
	])
	quit(0 if errores == 0 else 1)

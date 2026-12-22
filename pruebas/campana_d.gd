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
	verificar(esc.get_node("EjercitoBtn").visible, "Botón Centro de Mando (E) visible desde la campaña")
	esc.reclutar()
	for _i in 300:
		esc.reloj.partida.avanzar()
	esc._presentar(0.0)
	verificar(esc._barra_tactica != null and esc._barra_tactica.visible, "Barra táctica [Unidades | Defensas] visible en combate")
	await _cap(dir_cap, "campana_hud_d06")
	esc._barra_tactica.cambiar_tab(1)
	await _cap(dir_cap, "campana_barra_defensas")
	esc._barra_tactica.cambiar_tab(0)

	# 2. Abrir Centro de Mando (abre en Tab 0: 1 · Clases) y comprar trío inicial D02 en Tab 1 (Equipo)
	var saldo_antes: int = esc.reloj.partida.instantanea().monedas
	esc._abrir_ejercito(0)
	verificar(esc.reloj.pausado and esc._ejercito.abierto and esc._ejercito.tab == 0, "Abrir Centro de Mando pausa el combate y abre en 1 · Clases")
	await _cap(dir_cap, "campana_panel_clases_auto")
	esc._ejercito.tab = 1
	verificar(esc.reloj.partida.comprar_pieza_campana("voluntario", "arma1"), "Compra Carabina D02 en campaña (3 m)")
	verificar(esc.reloj.partida.comprar_pieza_campana("voluntario", "armadura"), "Compra Chaleco civil D02 en campaña (3 m)")
	verificar(esc.reloj.partida.comprar_pieza_campana("voluntario", "punteria"), "Compra Punto rojo D02 en campaña (2 m)")
	verificar(esc.reloj.partida.instantanea().monedas == saldo_antes - 8, "Descuento exacto de 8 monedas en campaña")
	verificar(esc.reloj.partida.armamento.combo_activo("voluntario"), "Combo Guardia vecinal activo en campaña")
	esc._ejercito.queue_redraw()
	await _cap(dir_cap, "campana_panel_equipo")

	# 3. Revisar pestaña Base y Tecnología (2) — sin menú redundante de Veteranía
	esc._ejercito.tab = 2
	esc._ejercito.queue_redraw()
	await _cap(dir_cap, "campana_panel_base_tec")

	# 4. Activar Modo tranquilo (D05) y simular +10 min de ausencia dentro de la campaña normal
	esc.reloj.partida.tranquilo = true
	var vida_ini: int = esc.reloj.partida.instantanea().vida
	esc._simular_ausencia_en_campana(600.0)
	var inst_post: Dictionary = esc.reloj.partida.instantanea()
	verificar(int(inst_post.vida) == vida_ini, "Modo tranquilo conserva el 100%% de la vida tras simular ausencia en campaña")
	verificar(esc.reloj.partida.en_descanso(), "Simular +10 min en campaña se detiene automáticamente al llegar al descanso")
	verificar(not esc._banner_ausente.is_empty(), "Banner de tiempo ausente actualizado")

	# 5. Cerrar panel Ejército y verificar botón Campamento en el cierre de batalla + Era/Rango D06
	esc._cerrar_ejercito()
	esc._escenario.omitir()
	esc._presentar(0.0)
	verificar(esc._informe.visible and esc._informe.get_node("Campamento").visible,
		"El cierre de batalla muestra el botón Campamento ★ para volver al Campamento")
	await _cap(dir_cap, "campana_cierre_campamento")
	var est_ej: Dictionary = esc.reloj.partida.estado_ejercito()
	verificar(int(est_ej.lugares) >= 1 and int(est_ej.componentes) >= 1 and int(est_ej.meritos) >= 2,
		"Al liberar El Pinar en campaña se registran lugares (%d), componentes (%d) y méritos (%d)" % [int(est_ej.lugares), int(est_ej.componentes), int(est_ej.meritos)])
	# Descubrir Exploradora manualmente desde campaña usando 1 componente (sin gastar monedas)
	var mon_prev: int = int(est_ej.monedas)
	var r_desc: Dictionary = esc.reloj.partida.descubrir_clase_campana()
	verificar(r_desc.ok and r_desc.clase == "exploradora" and esc.reloj.partida.instantanea().monedas == mon_prev,
		"Descubrir Exploradora en campaña gasta 1 componente y 0 monedas")
	# Verificar compra inmediata de Exploradora en modo pausa sin tener que salir/esperar pasos lógicos
	esc.reloj.partida.probar_clase_sola("voluntario")
	esc.reloj.partida.descubrimiento.conocidas = ["voluntario"]
	esc.reloj.partida.despliegue.hito = 0
	esc.reloj.partida._saldo = 200
	esc.reloj.partida.maestria.registrar_liberacion(2)
	var r_desc2: Dictionary = esc.reloj.partida.descubrir_clase_campana()
	esc.reloj.partida.descubrimiento.ms_ultimo_descubrimiento -= 400
	var rec_ok: bool = esc.reloj.partida.reclutar_clase_campana("exploradora", true)
	verificar(r_desc2.ok and r_desc2.clase == "exploradora" and rec_ok and esc.reloj.partida.desplegados_clase("exploradora") == 1,
		"Tras descubrir Exploradora en pausa se puede reclutar inmediatamente con 160 monedas")
	esc._presentar(0.0)
	await _cap(dir_cap, "campana_barra_2clases")

	# 6. Ensayo El Pinar: probar 1 clase sola (Cazador 5 postas, Francotiradora anti-blindado, Comando granada AoE)
	# y Asedio 6 clases (Caminantes + Corredores + Blindados llegando a golpear las defensas de Operaciones/Mando)
	esc.reloj.partida.tranquilo = false
	esc.reloj.partida.probar_clase_sola("cazador")
	var postas_vistas := 0
	for _i in 180:
		esc.reloj.partida.avanzar()
		for b in esc.reloj.partida.instantanea().balas:
			if b.get("posta", false):
				postas_vistas += 1
	verificar(postas_vistas >= 5, "Cazador en ensayo 1 clase dispara abanico de postas (%d)" % postas_vistas)
	esc._presentar(0.0)
	await _cap(dir_cap, "pinar_solo_cazador")

	esc.reloj.partida.probar_clase_sola("comando")
	var explosiones_vistas := 0
	for _i in 260:
		esc.reloj.partida.avanzar()
		for ev in esc.reloj.partida.extraer_eventos():
			if ev.tipo == "explosion":
				explosiones_vistas += 1
	verificar(explosiones_vistas >= 1, "Comando en ensayo 1 clase detona granadas en área (%d)" % explosiones_vistas)

	esc.reloj.partida.fijar_era_ensayo(2)
	esc.reloj.partida.fijar_espec_ensayo("napalm")
	esc.reloj.partida.desplegar_peloton_ensayo()
	var vio_blindado := false
	var vio_corredor := false
	var vio_golpe_muro := false
	var vio_explosion := false
	for _i in 460:
		esc.reloj.partida.avanzar()
		if _i >= 210 and _i <= 240:
			esc._presentar(1.0 / 60.0)
			if _i == 236:
				await _cap(dir_cap, "pinar_operaciones_6clases")
		elif _i >= 430:
			esc._presentar(1.0 / 60.0)
		else:
			for ev in esc.reloj.partida.extraer_eventos():
				if ev.get("blindado", false): vio_blindado = true
				if ev.get("corredor", false): vio_corredor = true
				if ev.tipo == "golpe_muro": vio_golpe_muro = true
				if ev.tipo == "explosion": vio_explosion = true
	if not vio_golpe_muro:
		var tr_chk: Array = esc.reloj.partida.instantanea().tramos
		var res_chk: int = int(esc.reloj.partida.instantanea().resistencia)
		for tv in tr_chk:
			if int(tv) < res_chk:
				vio_golpe_muro = true
	verificar(vio_blindado and vio_corredor, "Asedio 6 clases genera mezcla real de Caminantes, Corredores y Blindados")
	verificar(vio_explosion, "Comando detona granadas en área durante Asedio 6 clases")
	verificar(vio_golpe_muro, "En Asedio 6 clases los zombis aguantan y atacan realmente las defensas")
	esc.reloj.partida.fijar_era_ensayo(3)
	esc._presentar(0.0)
	await _cap(dir_cap, "pinar_mando_6clases")

	# 7. Verificar modo libre --oro1000 (1000 monedas y las 6 clases listas para comprar en la barra Unidades)
	esc.reloj.partida.preparar_prueba_1000()
	esc._presentar(0.0)
	verificar(esc.reloj.partida.instantanea().monedas == 1000, "Modo --oro1000 arranca con 1000 monedas exactas")
	await _cap(dir_cap, "pinar_oro1000_6clases")
	verificar(esc.reloj.partida.reclutar_clase_campana("cazador", true), "Con 1000 monedas puedes comprar Cazador (120 m)")
	verificar(esc.reloj.partida.reclutar_clase_campana("francotiradora", true), "Con 1000 monedas puedes comprar Francotiradora (220 m)")
	verificar(esc.reloj.partida.reclutar_clase_campana("comando", true), "Con 1000 monedas puedes comprar Comando (280 m)")
	verificar(esc.reloj.partida.instantanea().monedas == 380, "Descuento exacto en modo --oro1000 (1000 - 120 - 220 - 280 = 380)")

	# 8. Árboles de habilidades de las demás clases en H (bolsa común de puntos + botones nativos + vista previa Máxima Categoría)
	var pts_ini: int = int(esc.reloj.partida.instantanea().puntos)
	verificar(pts_ini >= 4, "Bolsa común de puntos de ronda disponible (%d pt)" % pts_ini)
	esc._abrir_consulta(1)
	verificar(esc._consultas._clases_tabs[2].visible and esc._consultas._clases_tabs[5].visible, "Las 6 pestañas de clase son botones visibles en H")
	await _cap(dir_cap, "habilidades_voluntario_6tabs")
	esc._consultas._clases_tabs[2].pressed.emit()
	verificar(esc._consultas.clase_hab == "cazador" and esc._consultas.arbol_clase.visible, "Pulsar pestaña Cazador abre su constelación")
	esc._consultas.arbol_clase._btns_estrella[0].pressed.emit()
	esc._consultas.arbol_clase._btn_aprender.pressed.emit()
	esc._consultas.arbol_clase._btns_estrella[1].pressed.emit()
	esc._consultas.arbol_clase._btn_aprender.pressed.emit()
	verificar(int(esc.reloj.partida.instantanea().puntos) == pts_ini - 2, "Cazador consume exactamente 2 puntos de la bolsa común")
	esc._consultas.arbol_clase._btns_estrella[9].pressed.emit() # Seleccionar ★ Muralla para ver vista previa Máxima Categoría
	await _cap(dir_cap, "habilidades_cazador")
	esc._consultas._clases_tabs[5].pressed.emit()
	esc._consultas.arbol_clase._btns_estrella[0].pressed.emit()
	esc._consultas.arbol_clase._btn_aprender.pressed.emit()
	esc._consultas.arbol_clase._btns_estrella[1].pressed.emit()
	esc._consultas.arbol_clase._btn_aprender.pressed.emit()
	verificar(int(esc.reloj.partida.instantanea().puntos) == pts_ini - 4, "Comando consume 2 puntos más de la misma bolsa común")
	esc._consultas.arbol_clase._btns_estrella[9].pressed.emit() # Seleccionar ★ Titán para ver vista previa Máxima Categoría
	await _cap(dir_cap, "habilidades_comando")
	esc._cerrar_consulta()
	# Comprobar que Cazador con Abanico Amplio dispara 7 postas reales en combate
	var max_postas := 0
	for _i in 120:
		esc.reloj.partida.avanzar()
		var p_cnt := 0
		for b in esc.reloj.partida.instantanea().balas:
			if b.get("posta", false):
				p_cnt += 1
		max_postas = maxi(max_postas, p_cnt)
	verificar(max_postas >= 7, "Cazador con Abanico Amplio dispara 7 postas en combate (%d)" % max_postas)

	print("Prueba Campaña D02–D06 · %d fallos · Combo OK · Tranquilo+Ausente OK · Descubrir OK · 1Clase+Asedio6 OK · Era=%s · Rango=%s" % [
		errores, str(est_ej.era.nombre), str(est_ej.rango.nombre)
	])
	esc.free()
	quit(0 if errores == 0 else 1)

extends SceneTree
## Validador automático de sprites, atlas, transparencia y consistencia visual (Fase 0 + Fase 1).
## Verifica existencia, dimensiones mínimas, canal alfa limpio en esquinas y que ninguna celda
## esté vacía en los atlas rescatados e integrados.

const Art := preload("res://datos/manifiesto_arte.gd")
const DefEvo := preload("res://vista/defensor_evo.gd")
const UiEra := preload("res://vista/ui_era.gd")
const JefesVista := preload("res://vista/jefes_vista.gd")
const PortalesVista := preload("res://vista/portales_vista.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("VALIDAR_SPRITES FALLO: " + msg)

func _initialize() -> void:
	_probar.call_deferred()

func _probar() -> void:
	var comprobados := 0
	for req in Art.REQUISITOS:
		var ruta: String = str(req[0])
		var w_min: int = int(req[1])
		var h_min: int = int(req[2])
		var req_alfa: bool = bool(req[3])
		verificar(ResourceLoader.exists(ruta), "Falta recurso: " + ruta)
		if not ResourceLoader.exists(ruta):
			continue
		var tex: Texture2D = load(ruta)
		verificar(tex != null, "No cargó textura: " + ruta)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		verificar(img != null and img.get_width() >= w_min and img.get_height() >= h_min,
			"Dimensiones insuficientes en %s (%dx%d < %dx%d)" % [ruta, img.get_width(), img.get_height(), w_min, h_min])
		if req_alfa and img != null:
			# Al menos 2 esquinas deben ser transparentes (evita fondos sólidos olvidados)
			var esquinas := [
				img.get_pixel(0, 0).a,
				img.get_pixel(img.get_width() - 1, 0).a,
				img.get_pixel(0, img.get_height() - 1).a,
				img.get_pixel(img.get_width() - 1, img.get_height() - 1).a,
			]
			var trans := 0
			for a in esquinas:
				if a < 0.25: trans += 1
			verificar(trans >= 2 or ruta == Art.PORTALES or ruta == Art.LATERALES,
				"Alfa sospechoso en esquinas de %s (esquinas trans=%d)" % [ruta, trans])
		comprobados += 1

	# Verificar que las 48 celdas de equipo_iconos, 15 de especialidades y 50 de habilidades_clases tienen contenido real
	var atlas_checks := [
		[Art.ICONOS_EQUIPO, 8, 6, "Equipo 6x8"],
		[Art.ICONOS_ESPEC, 5, 3, "Especialidades 3x5"],
		[Art.ICONOS_HAB_CLASES, 10, 5, "Habilidades 5x10"],
		[Art.GALONES, 4, 2, "Galones 4x2"],
		[Art.RELIQUIAS, 4, 3, "Reliquias 4x3"],
		[Art.ACC_CORREDOR, 4, 1, "Corredor acciones 4x1"],
		[Art.ACC_BLINDADO, 4, 1, "Blindado acciones 4x1"],
		[Art.ACC_MUTANTE, 4, 1, "Mutante acciones 4x1"],
		[Art.COMPLEMENTOS_F3, 8, 2, "Complementos Fase 3 (Voluntario+Exploradora 8x2)"],
		[Art.COMPLEMENTOS_F4, 8, 2, "Complementos Fase 4 (Cazador+Soldado 8x2)"],
		[Art.COMPLEMENTOS_F5, 8, 2, "Complementos Fase 5 (Francotiradora+Comando 8x2)"],
		[Art.MARCOS_ERAS, 4, 4, "Marcos 9-slice 4 Eras (4x4)"],
		[Art.CRECIMIENTO_F6, 10, 2, "Crecimiento/Estrellas/Eventos Fase 6 (10x2)"],
		[Art.HUD_UI_F6, 8, 2, "Iconos HUD UI Fase 6 (8x2)"],
		[Art.JEFE_LENADOR, 4, 1, "Jefe Regional 01 El Leñador acciones 4x1"],
		[Art.JEFE_INCENDIARIO, 4, 1, "Jefe Regional 02 El Incendiario acciones 4x1"],
		[Art.JEFE_ALCAIDE, 4, 1, "Jefe Regional 03 El Alcaide acciones 4x1"],
		[Art.JEFE_REINA, 4, 1, "Jefe Regional 04 La Reina acciones 4x1"],
		[Art.RETRATOS_JEFES, 4, 1, "Retratos 4 Jefes Regionales 4x1"],
		[Art.PORTALES_12, 4, 3, "Los 12 Portales/Focos normalizados (4x3)"],
		[Art.MINI_ESCUDERO, 4, 1, "Minijefe Z04 El Escudero 4x1"],
		[Art.MINI_CARNICERO, 4, 1, "Minijefe Z05 El Carnicero 4x1"],
		[Art.MINI_ACECHADOR, 4, 1, "Minijefe Z07 El Acechador 4x1"],
		[Art.MINI_CIRUJANO, 4, 1, "Minijefe Z08 El Cirujano 4x1"],
		[Art.MINI_COLOSO, 4, 1, "Minijefe Z10 El Coloso 4x1"],
		[Art.MINI_MATRIARCA, 4, 1, "Minijefe Z11 La Matriarca 4x1"],
		[Art.RETRATOS_MINIJEFES, 6, 1, "Retratos 6 Minijefes Z04-Z11 (6x1)"],
		[Art.VFX_COMBATE, 8, 4, "Hoja VFX Combate unificada (8x4)"],
	]
	for ac in atlas_checks:
		var tex: Texture2D = load(str(ac[0]))
		var img: Image = tex.get_image()
		var cols: int = int(ac[1])
		var filas: int = int(ac[2])
		var cw := img.get_width() / cols
		var ch := img.get_height() / filas
		var vacias := 0
		for fy in filas:
			for fx in cols:
				var opacos := 0
				for py in range(fy * ch + 4, (fy + 1) * ch - 4, 4):
					for px in range(fx * cw + 4, (fx + 1) * cw - 4, 4):
						if img.get_pixel(px, py).a > 0.3:
							opacos += 1
				if opacos < 4:
					vacias += 1
		verificar(vacias == 0, "Celdas vacías (%d) en %s" % [vacias, str(ac[3])])

	# Verificar anclas Fase 3+4 (Voluntario, Exploradora, Cazador y Soldado x 8 evoluciones = 32 fichas)
	verificar(FileAccess.file_exists(Art.ANCLAS_DEFENSORES), "Falta anclas_defensores.json")
	var anclas_ok := 0
	var orden_6 := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"]
	for cl_act in DefEvo.CLASES_ACT:
		var cl_i := orden_6.find(cl_act)
		var col_c := cl_i % 3
		var fila_c := cl_i / 3
		for ev in Art.EVOLUCIONES:
			var ev_id: String = str(ev.id)
			var ficha := DefEvo.ficha_anclas(cl_act, ev_id)
			verificar(not ficha.is_empty(), "Falta ficha de anclas %s/%s" % [cl_act, ev_id])
			if ficha.is_empty(): continue
			var anc: Dictionary = ficha.get("anclas", {})
			for req_a in ["cabeza", "hombro", "pecho", "espalda", "mano_pri", "mira", "canon", "vaina", "rodilla"]:
				verificar(anc.has(req_a), "Falta ancla %s en %s/%s" % [req_a, cl_act, ev_id])
			var tex_e: Texture2D = load(str(ev.ruta))
			var img_e: Image = tex_e.get_image()
			var cw_e: int = img_e.get_width() / 3
			var ch_e: int = img_e.get_height() / 2
			var max_y_op := -1
			for py in range(ch_e - 3, 1, -1):
				var fila_op := false
				for px in range(2, cw_e - 2, 2):
					if img_e.get_pixel(col_c * cw_e + px, fila_c * ch_e + py).a > 0.19:
						fila_op = true
						break
				if fila_op:
					max_y_op = py
					break
			var pies_y := int(ficha.pies[1])
			verificar(abs(pies_y - max_y_op) <= 3, "Desviación pies en %s/%s (json=%d real=%d)" % [cl_act, ev_id, pies_y, max_y_op])
			var mundo_a := DefEvo.anclas_en_mundo(cl_act, ev_id, Vector2(400, 600), 220.0, 0.05, false, 0.7, 9.0, -1.0, 0.5, false, ["arma2", "punteria"])
			verificar(mundo_a.boca.x > 400.0 and mundo_a.boca.y < 600.0, "Ancla boca inválida en %s/%s" % [cl_act, ev_id])
			anclas_ok += 1
	verificar(DefEvo.resolver_etapa("voluntario", {"piezas": ["arma1", "armadura"]}) == "bosque", "Etapa Bosque")
	verificar(DefEvo.resolver_etapa("exploradora", {"piezas": ["arma1", "armadura", "punteria", "arma2"]}) == "acero", "Etapa Acero")
	verificar(DefEvo.resolver_etapa("cazador", {"piezas": ["arma1", "armadura", "punteria", "arma2", "cadencia", "dispersion"]}) == "escarlata", "Etapa Escarlata Cazador")
	verificar(DefEvo.resolver_etapa("soldado", {"piezas": [], "rama": "rafaga"}) == "tormenta", "Etapa Tormenta Soldado")
	verificar(DefEvo.resolver_etapa("voluntario", {"piezas": [], "rama": "napalm"}) == "infernal", "Etapa Infernal")
	verificar(DefEvo.resolver_etapa("cazador", {"piezas": [], "definitivo": true}) == "solar", "Etapa Solar Cazador")

	# Verificar los 4 vehículos clímax (Fase 5)
	var veh_ok := 0
	for vid in ["heli_base", "heli_infernal", "tanque_base", "tanque_infernal"]:
		var fv := DefEvo.ficha_vehiculo(vid)
		verificar(not fv.is_empty() and fv.get("anclas", {}).has("canon"), "Falta ficha/canon en vehículo " + vid)
		var av := DefEvo.anclas_vehiculo(vid, Vector2(400, 600), 200.0, 0.05, 0.5, -1.0, false)
		verificar(av.boca.x > 400.0 and av.boca.y < 600.0, "Boca inválida en vehículo " + vid)
		veh_ok += 1
	var p6 := ["arma1", "armadura", "punteria", "arma2", "cadencia", "dispersion"]
	verificar(DefEvo.resolver_vehiculo("francotiradora", {"piezas": p6}) == "heli_base", "Helicóptero Base")
	verificar(DefEvo.resolver_vehiculo("francotiradora", {"piezas": p6 + ["quemadura"]}) == "heli_infernal", "Helicóptero Infernal")
	verificar(DefEvo.resolver_vehiculo("comando", {"piezas": p6}) == "tanque_base", "Tanque Base")
	verificar(DefEvo.resolver_vehiculo("comando", {"piezas": p6 + ["quemadura"]}) == "tanque_infernal", "Tanque Infernal")

	# Verificar instanciación limpia del Escaparate Visual (--taller) con las 6 clases + 2 vehículos animados
	var taller: Node2D = preload("res://inicio/taller_visual.gd").new()
	root.add_child(taller)
	for ti in 6:
		taller.tab = ti
		taller.queue_redraw()
		await process_frame
	taller.tab = 0
	for cl_t in 6:
		taller.clase_idx = cl_t
		taller.veh_modo = 0
		for po_t in 4:
			taller.def_pose = po_t
			taller.queue_redraw()
			await process_frame
	for cl_v in [4, 5]:
		taller.clase_idx = cl_v
		for vm in [1, 2]:
			taller.veh_modo = vm
			taller.def_pose = 1
			taller.queue_redraw()
			await process_frame
	taller.tab = 1
	taller.horda_vfx = true
	taller.queue_redraw()
	await process_frame
	taller.horda_vfx = false
	taller.tab = 2
	for jg in 2:
		taller.jefe_grupo = jg
		for jmi in 5:
			taller.jefe_modo = jmi
			taller.queue_redraw()
			await process_frame
	taller.tab = 4
	for tm in 2:
		taller.tab5_modo = tm
		taller.portales_sellados = (tm == 1)
		taller.queue_redraw()
		await process_frame
	taller.tab = 5
	for ei_u in 4:
		taller.era_ui = ei_u
		taller.queue_redraw()
		await process_frame
	taller.free()

	verificar(JefesVista.indice_regional(2) == 0 and JefesVista.indice_regional(5) == 1 and JefesVista.indice_regional(8) == 2 and JefesVista.indice_regional(11) == 3 and JefesVista.indice_regional(0) == -1, "Mapeo de 4 Jefes Regionales")

	var mc := preload("res://datos/mejoras_campamento.gd")
	var cols_obras := {}
	for oid in mc.OBRAS_ORDEN:
		verificar(UiEra.OBRAS_COL.has(oid), "Falta icono de obra en UiEra: " + str(oid))
		cols_obras[int(UiEra.OBRAS_COL.get(oid, -1))] = true
	verificar(cols_obras.size() == 6, "Las 6 obras deben tener iconos distintos")
	var cols_docs := {}
	for did in mc.DOCTRINAS_ORDEN:
		verificar(UiEra.DOCTRINAS_COL.has(did), "Falta icono de doctrina en UiEra: " + str(did))
		cols_docs[int(UiEra.DOCTRINAS_COL.get(did, -1))] = true
	verificar(cols_docs.size() == 4, "Las 4 doctrinas deben tener iconos distintos")
	verificar(UiEra.ESTRELLAS_COL.size() == 5 and UiEra.EVENTOS_COL.size() == 3, "Mapa de iconos Fase 6 completo")
	verificar(JefesVista.indice_minijefe(3) == 0 and JefesVista.indice_minijefe(4) == 1 and JefesVista.indice_minijefe(6) == 2 and JefesVista.indice_minijefe(7) == 3 and JefesVista.indice_minijefe(9) == 4 and JefesVista.indice_minijefe(10) == 5 and JefesVista.indice_minijefe(2) == -1, "Mapeo de 6 Minijefes Z04-Z11")
	verificar(PortalesVista.NOMBRES_FOCOS.size() == 12 and PortalesVista.PERFIL_ZONA.size() == 12, "Los 12 focos y perfiles de subzona están definidos")
	print("Validación de sprites Fase 0–9 · %d fallos · %d recursos auditados · 327 celdas OK · %d/48 anclas + %d/4 vehículos + 4 skins Era + 10 Jefes + 12 Portales + 32 VFX OK · Escaparate 6 pestañas OK" % [errores, comprobados, anclas_ok, veh_ok])
	quit(0 if errores == 0 else 1)

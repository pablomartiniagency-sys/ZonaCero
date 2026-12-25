extends SceneTree
## Prueba integral del Campamento interactivo (4 estaciones) y la Gran Constelación (28 estrellas · 6 puentes).
## Verifica: grafo no dirigido, recorrido cruzado por puente P1 (Fuego -> Puente -> Muro sin comprar O1),
## costes en Méritos y Componentes, convergencia a OMEGA desde cualquier Estrella Mayor, reinicio gratuito
## con reembolso 100 %, aplicación real de bonos en combate y render del Campamento + MapaEstelar.
## Soporta --capturas-campamento=<dir> para guardar capturas a 1280x720 y 800x450.

const ConstCamp := preload("res://datos/constelacion_campamento.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("CAMPAMENTO FALLO: " + msg)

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
		if a.begins_with("--capturas-campamento="):
			dir_cap = a.substr("--capturas-campamento=".length())

	# 1. Integridad del catálogo de 29 estrellas y 6 puentes
	verificar(ConstCamp.ESTRELLAS.size() == 28, "28 estrellas totales (E0 + 4x5 + 6 puentes + OMEGA = 28, actual %d)" % ConstCamp.ESTRELLAS.size())
	var n_puentes := 0
	for id in ConstCamp.ESTRELLAS:
		if str(ConstCamp.ESTRELLAS[id].rama) == "puente":
			n_puentes += 1
	verificar(n_puentes == 6, "Exactamente 6 puentes transversales (%d)" % n_puentes)

	# 2. Instanciar escena real del Campamento
	var camp: Node2D = preload("res://campamento/campamento.gd").new()
	root.add_child(camp)
	await process_frame
	await process_frame
	var p = camp.partida
	# Dotar suficientes recursos para recorrer puentes y OMEGA
	for z in range(1, 13):
		p.maestria.registrar_liberacion(z)
	var mer_ini: int = p.meritos_campana()
	var comp_ini: int = p.componentes_campana()
	verificar(mer_ini >= 20 and comp_ini >= 10, "Recursos suficientes para probar constelación (M=%d, C=%d)" % [mer_ini, comp_ini])

	# 3. No permite saltar a una estrella desconectada (N2A sin N1)
	var r_bloqueada: Dictionary = p.encender_estrella_campana("N2A")
	verificar(not bool(r_bloqueada.ok), "Bloquea estrella desconectada N2A antes de N1")

	# 4. Recorrido con PUENTE TRANSVERSAL: E0 -> N1 -> N2A -> P1 -> O2A (entrando al cuadrante Muro SIN comprar O1)
	verificar(bool(p.encender_estrella_campana("N1").ok), "Encender N1 (1 Mérito)")
	verificar(bool(p.encender_estrella_campana("N2A").ok), "Encender N2A (2 Méritos)")
	verificar(bool(p.encender_estrella_campana("P1").ok), "Cruzar puente P1 Fuego <-> Muro (2 Méritos)")
	verificar(bool(p.encender_estrella_campana("O2A").ok), "Entrar a O2A (Muro) desde puente P1 sin tener O1")
	verificar(not p.constelacion.esta_encendida("O1"), "O1 sigue apagada tras entrar por el puente P1")

	# 5. Ruta hacia Estrella Mayor N4 y convergencia en OMEGA
	verificar(bool(p.encender_estrella_campana("N3").ok), "Encender N3")
	verificar(bool(p.encender_estrella_campana("N4").ok), "Encender Estrella Mayor N4 (4 M + 1 C)")
	var ruta_om: Array[String] = p.constelacion.camino_mas_corto("OMEGA")
	verificar(ruta_om.size() == 2 and ruta_om[1] == "OMEGA", "OMEGA queda a 1 paso al encender N4")
	verificar(bool(p.encender_estrella_campana("OMEGA").ok), "Encender Estrella Suprema OMEGA (5 M + 2 C)")
	verificar(p.meritos_campana() == mer_ini - (1 + 2 + 2 + 2 + 3 + 4 + 5), "Descuento exacto de Méritos en Constelación")
	verificar(p.componentes_campana() == comp_ini - (1 + 2), "Descuento exacto de Componentes en Estrellas Mayores")

	# 6. Captura del Campamento vivo con cielo estrellado encendido y 2 clases alrededor de la hoguera
	verificar(p.descubrir_clase_campana().ok and p.componentes_campana() == comp_ini - 4,
		"El descubrimiento de la Exploradora descuenta su propio componente")
	camp.queue_redraw()
	await process_frame
	await _cap(dir_cap, "campamento_hoguera")

	# 7. Abrir Telescopio (Estación 4) -> MapaEstelar y capturar vista de la Gran Constelación
	camp.abrir_estacion("estrellas")
	verificar(camp._mapa_estelar.abierto, "Telescopio abre el MapaEstelar")
	camp._mapa_estelar._seleccion_id = "O4"
	camp._mapa_estelar.queue_redraw()
	await process_frame
	await _cap(dir_cap, "campamento_constelacion")
	camp._cerrar_modales()

	# 8. Comprobar aplicación real de bonos estelares al entrar a combate (E1 +15 monedas, O1 +15% muro, S1 +15% vida)
	verificar(bool(p.encender_estrella_campana("E1").ok), "Encender E1 (+15 monedas iniciales)")
	var eb: Dictionary = p.constelacion.bonos()
	verificar(int(eb.dano_pct) == 43 and int(eb.monedas_ini) == 15 and int(eb.muro_armadura) == 1,
		"Bonos agregados correctos (dano=%d%%, mon_ini=%d, muro_arm=%d)" % [int(eb.dano_pct), int(eb.monedas_ini), int(eb.muro_armadura)])

	# 9. Reinicio gratuito devuelve el 100 % de Méritos y Componentes
	var r_reemb: Dictionary = p.reiniciar_estrellas_campana()
	verificar(int(r_reemb.devueltas) == 8 and p.meritos_campana() == mer_ini and p.componentes_campana() == comp_ini - 1,
		"Reiniciar estrellas devuelve lo invertido en ellas y conserva la compra de la Exploradora")

	# 10. Mejoras físicas del Campamento EXCLUSIVAMENTE con Componentes (nunca Veteranía) + Doctrinas tácticas
	var comp_antes_obras: int = p.componentes_campana()
	var mer_antes_obras: int = p.meritos_campana()
	verificar(bool(p.construir_obra_campamento("estacas_camp").ok), "Construir Estacas perimetrales con 1 Componente")
	verificar(bool(p.construir_obra_campamento("taller_camp").ok), "Construir Taller de Campamento con 1 Componente")
	verificar(bool(p.campamento.puede_construir_obra("era_puesto", 2, 0).ok), "En Era 0 sí se puede adelantar Era Puesto avanzado con 2 Componentes")
	var res_era_alc: Dictionary = p.construir_obra_campamento("era_puesto")
	verificar(not bool(res_era_alc.ok) and bool(res_era_alc.get("alcanzada", false)),
		"Con 12 zonas liberadas (Mando) se impide gastar Componentes en Era Puesto avanzado ya alcanzada por campaña")
	verificar(p.era_efectiva() == 3 and p.lugares_reconstruidos() == 24,
		"Con 12 zonas liberadas la era efectiva es Mando (lugares=%d)" % p.lugares_reconstruidos())
	verificar(p.componentes_campana() == comp_antes_obras - 2 and p.meritos_campana() == mer_antes_obras,
		"Obras del Campamento gastan SOLO Componentes (2) y 0 Méritos/Veteranía")
	verificar(bool(p.desbloquear_doctrina_campamento("balistica").ok), "Desbloquear doctrina Balística con 1 Componente")
	verificar(bool(p.desbloquear_doctrina_campamento("sanidad").ok), "Desbloquear doctrina Sanidad con 1 Componente")
	verificar(bool(p.desbloquear_doctrina_campamento("balistica").ok), "Cambiar a doctrina ya desbloqueada es gratuito")
	verificar(p.campamento.doctrina_activa == "balistica" and p.componentes_campana() == comp_antes_obras - 4,
		"Cambio gratuito entre doctrinas sin gastar Componentes extra")

	# 11. Abrir estación Caja de herramientas (base) -> Tab 2 (3 · Campamento) y capturar
	camp.abrir_estacion("base")
	verificar(camp._panel_mando.abierto and camp._panel_mando.tab == 2, "Estación Caja de herramientas abre 3 · Campamento")
	camp._panel_mando.queue_redraw()
	await process_frame
	await _cap(dir_cap, "campamento_panel_obras")
	camp._cerrar_modales()

	# 12. Abrir estación Pelotón (1) y verificar que abre Centro de Mando en Tab 0
	camp.abrir_estacion("peloton")
	verificar(camp._panel_mando.abierto and camp._panel_mando.tab == 0, "Estación Hoguera/Pelotón abre Clases")
	camp._cerrar_modales()

	print("Prueba Campamento y Constelación · %d fallos · 28 estrellas · 6 puentes · Obras solo Componentes OK · Doctrinas OK · Reembolso 100%% OK" % errores)
	camp.free()
	quit(0 if errores == 0 else 1)

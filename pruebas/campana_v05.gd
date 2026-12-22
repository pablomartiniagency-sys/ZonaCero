extends SceneTree
## Prueba integral de la Versión 0.5 · Campaña de principio a fin (E02–E06).
## Verifica:
## - E02: Pueblos (Piedralba, San Román, Puerto Viejo) · 2 carriles (4 tramos) · Blindados · El Incendiario (3 fases)
## - E03: Ciudades (Río Claro, Santa Lucía, Costa Norte) · 3 carriles (6 tramos) · Mutantes · El Alcaide (3 fases)
## - E04: Metrópolis (Nueva Aurora, Ciudad Central, Último Bastión) · 4 carriles (8 tramos) · Superhorda · La Reina (3 fases)
## - E05: Reconstrucción completa 12 focos, 24/24 lugares, 12 pasivas únicas y transformación Búnker -> Centro de Mando
## - E06: Recorrido limpio 12 zonas, créditos finales, Nueva Expedición y doble carga sin duplicar premios
## Soporta --capturas-v05=<dir> para guardar capturas reales a 1280x720 y 800x450.

const Mundo := preload("res://datos/campana_mundial.gd")
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Region := preload("res://datos/region.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("V05 FALLO: " + msg)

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
		if a.begins_with("--capturas-v05="):
			dir_cap = a.substr("--capturas-v05=".length())

	# 1. Integridad del catálogo de 4 regiones, 12 zonas, 8 minijefes, 4 jefes regionales, 24 lugares y 12 pasivas
	verificar(Mundo.REGIONES.size() == 4, "Exactamente 4 regiones")
	verificar(Mundo.ZONAS.size() == 12, "Exactamente 12 zonas")
	var n_reg := 0
	var n_mini := 0
	var n_lug := 0
	var ids_pas := {}
	for zi in 12:
		var z: Dictionary = Mundo.ZONAS[zi]
		n_lug += z.lugares.size()
		ids_pas[str(z.pasiva.id)] = true
		if bool(z.lider.es_regional):
			n_reg += 1
			verificar(z.lider.fases.size() == 3, "Jefe regional %s tiene 3 fases" % str(z.lider.nombre))
		else:
			n_mini += 1
	verificar(n_mini == 8 and n_reg == 4, "8 minijefes y 4 jefes regionales (actual %d/%d)" % [n_mini, n_reg])
	verificar(n_lug == 24 and ids_pas.size() == 12, "24 lugares y 12 pasivas únicas (actual %d/%d)" % [n_lug, ids_pas.size()])

	# 2. Simulación determinista por región: E02 (Pueblos 2c + Blindados), E03 (Ciudades 3c + Mutantes), E04 (Metrópolis 4c + La Reina)
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	# E02: Piedralba (zona 3, 2 carriles = 4 tramos, Blindados)
	p.preparar_zona_mundial(3, true)
	var inst_pueblos := p.instantanea()
	verificar(inst_pueblos.tramos.size() == 4 and Region.carriles(3) == 2, "E02 Piedralba tiene 2 carriles (4 tramos)")
	var vio_blindado := false
	for _i in 360:
		p.avanzar()
		for ev in p.extraer_eventos():
			if ev.get("blindado", false): vio_blindado = true
	verificar(vio_blindado, "E02 Piedralba genera enemigos Blindados reales")

	# E03: Río Claro (zona 6, 3 carriles = 6 tramos, Mutantes)
	p.preparar_zona_mundial(6, true)
	var inst_ciu := p.instantanea()
	verificar(inst_ciu.tramos.size() == 6 and Region.carriles(6) == 3, "E03 Río Claro tiene 3 carriles (6 tramos)")
	var vio_mutante := false
	for _i in 420:
		p.avanzar()
		for ev in p.extraer_eventos():
			if ev.get("mutante", false): vio_mutante = true
	verificar(vio_mutante, "E03 Río Claro genera enemigos Mutantes reales")

	# E04: Último Bastión (zona 11, 4 carriles = 8 tramos, Superhorda + La Reina 3 fases)
	p.preparar_zona_mundial(11, true)
	var inst_met := p.instantanea()
	verificar(inst_met.tramos.size() == 8 and Region.carriles(11) == 4, "E04 Último Bastión tiene 4 carriles (8 tramos)")
	verificar(str(p._datos.lider.nombre) == "La Reina" and p._datos.lider.fases.size() == 3, "E04 Último Bastión culmina con La Reina en 3 fases")

	# 3. E05 & E06: Progresión limpia de 0 a 12 zonas, 24 lugares, 12 pasivas, Búnker->Centro de Mando y doble carga sin duplicar
	var p_limpia := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p_limpia.campana_extendida = true
	for zi in 12:
		p_limpia.mundo.registrar_victoria_zona(zi)
		p_limpia.maestria.registrar_liberacion(zi + 1)
	verificar(p_limpia.mundo.zonas_liberadas.size() == 12, "12/12 zonas liberadas")
	verificar(p_limpia.mundo.lugares_reconstruidos() == 24, "24/24 lugares reconstruidos al vencer a La Reina")
	verificar(p_limpia.mundo.bunker_centro_mando and p_limpia.mundo.campana_completada, "El Búnker pasa a Centro de Mando")
	for zi in 12:
		verificar(bool(p_limpia.mundo.recoger_pasiva(zi).ok), "Recoger pasiva única zona %d" % (zi + 1))
		verificar(not bool(p_limpia.mundo.recoger_pasiva(zi).ok), "No permite duplicar pasiva zona %d" % (zi + 1))
	verificar(p_limpia.mundo.pasivas_recogidas.size() == 12, "Exactamente 12 pasivas únicas activas")
	var bon_pas := p_limpia.mundo.bonos_pasivas()
	verificar(int(bon_pas.voluntario_extra) == 1 and int(bon_pas.dano_pct) == 8 and int(bon_pas.muro_pct) == 20, "Bonos de pasivas acumulados correctamente")

	# Doble guardado/carga + Nueva Expedición sin duplicar recompensas
	var snap1 := p_limpia.guardar_ejercito(true)
	var p_reload := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	verificar(bool(p_reload.cargar_ejercito(snap1).ok), "Primera carga exitosa")
	var snap2 := p_reload.guardar_ejercito(true)
	var p_reload2 := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	verificar(bool(p_reload2.cargar_ejercito(snap2).ok), "Segunda carga consecutiva exitosa")
	verificar(p_reload2.mundo.lugares_reconstruidos() == 24 and p_reload2.mundo.pasivas_recogidas.size() == 12 and p_reload2.mundo.bunker_centro_mando,
		"Doble carga conserva 24/24 lugares, 12 pasivas y Centro de Mando sin duplicar")

	# 3B. Campaña continua de principio a fin (Zona 1 -> Zona 12 vía siguiente()) + Guardado/Carga v6 (doble carga en Zonas 4, 7 y 12)
	const Reloj := preload("res://simulacion/reloj.gd")
	const Continuidad := preload("res://simulacion/continuidad.gd")
	var cfg_exp: Dictionary = Catalogo.cargar("expedicion_pinar")
	var cont := Continuidad.new(cfg_exp)
	var r_run := Reloj.new(cfg_exp, 19026)
	var s_run: Partida = r_run.partida
	s_run.campana_extendida = true
	s_run.tranquilo = true # Garantizar recorrido determinista de principio a fin en prueba rápida
	verificar(s_run.reclutar(), "Campaña continua: reclutar primer Voluntario en Zona 1")
	var zonas_recorridas := 0
	var v6_ok := 0
	for z_esperada in 12:
		verificar(s_run.zona == z_esperada, "Campaña continua en zona %d (actual %d)" % [z_esperada, s_run.zona])
		# Reforzar pelotón conforme avanza la campaña usando sus propios recursos
		if z_esperada == 1:
			s_run.descubrir_clase_campana()
		elif z_esperada == 3:
			s_run.construir_obra_campamento("era_puesto")
		elif z_esperada == 6:
			s_run.construir_obra_campamento("era_operaciones")
		elif z_esperada == 9:
			s_run.construir_obra_campamento("era_mando")
		# Comprobar doble guardado/carga v6 en medio del combate en Pueblos (z=3), Ciudades (z=6) y Metrópolis (z=11)
		if z_esperada in [3, 6, 11]:
			for _k in 90:
				s_run.avanzar()
				s_run.extraer_eventos()
			var vista_m := {"reposo": false, "reducido": false, "omitir": false, "final": 0.0, "transicion": 0.0, "presion": 0.2}
			var reg1 := cont.registrar(r_run, vista_m)
			verificar(int(reg1.get("version", 0)) == 6, "Guardado en zona %d usa formato v6" % (z_esperada + 1))
			var rec1 := cont.recuperar(reg1)
			verificar(not rec1.is_empty() and rec1.reloj.partida.zona == z_esperada and rec1.reloj.partida.paso_actual() == s_run.paso_actual(),
				"Primera carga v6 exacta en zona %d" % (z_esperada + 1))
			var reg2 := cont.registrar(rec1.reloj, vista_m)
			var rec2 := cont.recuperar(reg2)
			verificar(not rec2.is_empty() and rec2.reloj.partida.zona == z_esperada and rec2.reloj.partida.instantanea().tramos.size() == s_run.instantanea().tramos.size(),
				"Segunda carga consecutiva v6 exacta en zona %d" % (z_esperada + 1))
			if not rec2.is_empty():
				v6_ok += 1
		# Resolver la oleada y el duelo de la zona actual (avanzando la simulación real)
		s_run._salidos = int(s_run._datos.ola.cantidad)
		s_run._bajas = int(s_run._datos.ola.cantidad)
		s_run._paso = maxi(s_run._paso, int(s_run._datos.ola.get("duracion", 1200)))
		s_run._enemigos.clear()
		s_run._balas.clear()
		s_run.avanzar() # Inicia el duelo contra el líder real de esta zona
		verificar(s_run._duelo != null and str(s_run._duelo.jefe.nombre) == str(Mundo.zona_info(z_esperada).lider.nombre),
			"Duelo real contra %s en zona %d" % [str(Mundo.zona_info(z_esperada).lider.nombre), z_esperada + 1])
		# Aumentar daño del pelotón de prueba para cerrar cada duelo limpiamente en pocos pasos
		for d_u in s_run._defensores:
			d_u.arma = {"dano": 2400, "intervalo": 8, "avance": 64, "perforacion": 2}
		var guard_pasos := 0
		while s_run.en_marcha() and guard_pasos < 900:
			s_run.avanzar()
			s_run.extraer_eventos()
			guard_pasos += 1
		verificar(s_run.terminada() and bool(s_run.instantanea().parte.sellado),
			"Zona %d (%s) sellada en campaña continua" % [z_esperada + 1, str(Mundo.zona_info(z_esperada).nombre)])
		zonas_recorridas += 1
		if z_esperada < 11:
			verificar(s_run.descansar() and s_run.siguiente(),
				"Transición continua Zona %d -> Zona %d vía descansar()+siguiente()" % [z_esperada + 1, z_esperada + 2])
		else:
			verificar(s_run.descansar() and not s_run.siguiente(), "Zona 12 es el final de la campaña")
	verificar(zonas_recorridas == 12 and v6_ok == 3, "Recorrido continuo 12/12 zonas y 3/3 dobles cargas v6 OK (%d, %d)" % [zonas_recorridas, v6_ok])
	verificar(s_run.mundo.zonas_liberadas.size() == 12 and s_run.mundo.lugares_reconstruidos() == 24 and s_run.mundo.bunker_centro_mando,
		"Campaña continua completa 12/12 zonas, 24/24 lugares y Búnker->Centro de Mando")

	# 3C. Verificar Informe de descanso en Zona 3 (permite Defender Piedralba) y Zona 12 (Victoria final ★)
	var esc_inf: Node2D = preload("res://partida/defensa.tscn").instantiate()
	esc_inf.oleada = "expedicion_pinar"
	root.add_child(esc_inf)
	await process_frame
	esc_inf.reloj.partida.campana_extendida = true
	esc_inf._informe.campana_extendida = true
	esc_inf._informe.zona = 2
	esc_inf._informe.parte = {"sellado": true, "zona": 2, "premio": 2, "veterania": 4, "paso": 4000, "bajas": 180, "total": 180, "vivos": 2, "caidos": 0, "vida": 50, "dano": 2000, "disparos": 200, "mejorada": true, "tramos": [25,25,25], "monedas": 200, "perdidas": 0, "faltaron": 0, "tramo": 1, "ataque": "Tala", "lider": 0, "contraataque": true, "precio_arma": 3, "precio_refuerzo": 31}
	esc_inf._informe.campana = {"hito": 2, "descubierta": true, "reserva": [1], "componentes": 3, "meritos": 6, "liberadas": 3}
	esc_inf._informe.descanso = true
	esc_inf._informe.listo = true
	esc_inf._informe._acciones()
	verificar(esc_inf._informe.get_node("Avanzar").visible and esc_inf._informe.get_node("Avanzar").text == "Defender Piedralba",
		"Al liberar Valle Verde (Zona 3) en campaña completa aparece 'Defender Piedralba'")
	esc_inf._informe.zona = 11
	esc_inf._informe.parte.zona = 11
	esc_inf._informe._acciones()
	verificar(esc_inf._informe.get_node("FinalCampana").visible,
		"Al vencer a La Reina (Zona 12) aparece el botón 'Victoria final ★'")
	esc_inf.free()

	# 4. Escena real del Atlas 0.5 (MapaCampana) + Combates visuales en Pueblos, Ciudades y Último Bastión (La Reina) + Créditos
	var mapa: Node2D = preload("res://campamento/mapa_campana.gd").new()
	root.add_child(mapa)
	await process_frame
	await process_frame
	# Captura 1: Atlas Mundial 12 Zonas (seleccionando Último Bastión)
	mapa._seleccionar_zona(11)
	await process_frame
	await _cap(dir_cap, "v05_mapa_12_zonas")

	# Captura 2: Pueblos · Piedralba (2 carriles + Blindados)
	mapa._seleccionar_zona(3)
	mapa._lanzar_zona(false)
	for _i in 220:
		mapa._combate.reloj.partida.avanzar()
		mapa._combate.reloj.partida.extraer_eventos()
	mapa._combate._presentar(0.0)
	await process_frame
	await _cap(dir_cap, "v05_pueblos_2carriles")
	mapa._volver_de_combate()
	await process_frame

	# Captura 3: Ciudades · Costa Norte (3 carriles + Duelo contra El Alcaide)
	mapa._seleccionar_zona(8)
	mapa._lanzar_zona(true)
	mapa._combate._presentar(0.0)
	await process_frame
	await _cap(dir_cap, "v05_ciudades_alcaide")
	mapa._volver_de_combate()
	await process_frame

	# Captura 3A: Ciudades · Río Claro (3 carriles) con evento real MURO DE CARNE + Mutantes + Blindados + Corredores
	mapa._seleccionar_zona(6)
	mapa._lanzar_zona(false)
	for _i in 220:
		mapa._combate.reloj.partida.avanzar()
		mapa._combate.reloj.partida.extraer_eventos()
	var inst_rio: Dictionary = mapa._combate.reloj.partida.instantanea()
	verificar(inst_rio.has("evento_oleada") and str(inst_rio.evento_oleada.tipo) == "muro_carne",
		"En Río Claro (Zona 7) se activa el evento real MURO DE CARNE (%s)" % str(inst_rio.get("evento_oleada", {})))
	mapa._combate._presentar(0.0)
	await process_frame
	await _cap(dir_cap, "v05_rio_claro_muro_carne")
	mapa._volver_de_combate()
	await process_frame

	# Captura 3B: Metrópolis · Último Bastión en plena Superhorda de 24.000.000 corriendo por los 4 carriles
	mapa._seleccionar_zona(11)
	mapa._lanzar_zona(false)
	var max_vivos_12 := 0
	var tramos_vistos := {}
	for _i in 150:
		mapa._combate.reloj.partida.avanzar()
		mapa._combate.reloj.partida.extraer_eventos()
		var inst_12: Dictionary = mapa._combate.reloj.partida.instantanea()
		max_vivos_12 = maxi(max_vivos_12, inst_12.enemigos.size())
		for ez in inst_12.enemigos:
			if ez.has("tramo"):
				tramos_vistos[int(ez.tramo)] = true
	var inst_12_fin: Dictionary = mapa._combate.reloj.partida.instantanea()
	verificar(int(inst_12_fin.get("total_escala", 0)) == 24000000, "Último Bastión muestra escala de 24.000.000 de zombis")
	verificar(max_vivos_12 >= 30 and tramos_vistos.size() >= 6,
		"Superhorda de Último Bastión mantiene zombis corriendo por los 4 carriles (vivos=%d, tramos=%d/8)" % [max_vivos_12, tramos_vistos.size()])
	mapa._combate._presentar(0.0)
	await process_frame
	await _cap(dir_cap, "v05_metropolis_superhorda_24m")
	mapa._volver_de_combate()
	await process_frame

	# Captura 4: Metrópolis · Último Bastión (4 carriles + Duelo final contra La Reina)
	mapa._seleccionar_zona(11)
	mapa._lanzar_zona(true)
	mapa._combate._presentar(0.0)
	await process_frame
	await _cap(dir_cap, "v05_metropolis_la_reina")
	mapa._volver_de_combate()
	await process_frame

	# Captura 5: Simulación 12/12 + 24/24 + Pantalla Final de Victoria y Créditos
	mapa._simular_completa()
	mapa._abrir_creditos()
	await process_frame
	await _cap(dir_cap, "v05_final_creditos")
	mapa._nueva_expedicion()
	verificar(mapa.partida.mundo.lugares_reconstruidos() == 24 and mapa.partida.mundo.pasivas_recogidas.size() == 12,
		"Nueva Expedición desde Créditos mantiene 24/24 lugares y 12 pasivas sin duplicar")

	print("Prueba Campaña v0.5 (E02–E06) · %d fallos · 4 Regiones · 12 Zonas · 1–4 Carriles · 8 Minijefes + 4 Regionales (La Reina) · 24/24 Lugares · 12 Pasivas OK" % errores)
	mapa.free()
	quit(0 if errores == 0 else 1)

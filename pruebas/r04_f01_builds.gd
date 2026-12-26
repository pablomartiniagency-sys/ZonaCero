extends SceneTree
## R04 y base cuantitativa de F01 · Comparador reproducible de ritmo en Aldeas y matriz de 6 builds (Z01..Z12 / 24M).
## Solo lectura/simulación: no toca perfiles ni cambia ninguna cifra del balance.

const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Equipo := preload("res://datos/equipo.gd")
const H := preload("res://datos/habilidades_clases.gd")
const T := preload("res://datos/voluntario.gd")

const SEMILLAS := [19026, 20261, 7741]
const TALENTOS_VOL := ["apoyo","pulso","mira","fusil","gatillo","ritmo","carga","punta","polvora","letal","reserva","esquirlas","vigor","blindaje","sacos","bastion","guardia","socorro","temple","salva","acero","placas","nucleo","tungsteno","centinela"]

var fallos := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		fallos += 1
		push_error("R04/F01 FALLO: " + msg)

func _init() -> void:
	print("=== BLOQUE A · R04 · RITMO EN LAS ERAS (3 semillas) ===")
	_probar_capital_inicial_unico()
	for sem in SEMILLAS:
		var r_sin := _correr_las_eras(sem, false)
		var r_exp := _correr_las_eras(sem, true)
		print("Semilla %d | 2 Vol.      | %s | %d bajas | compras=%d | hueco_max=%.1fs | pts_sin_gastar_jefe=%d | 1er_golpe=%.1fs | golpes=%d | PV=%d" % [
			sem, r_sin.estado, r_sin.bajas, r_sin.compras, r_sin.hueco_max_s, r_sin.pts_jefe, r_sin.primer_golpe_s, r_sin.golpes, r_sin.pv])
		print("Semilla %d | +Explorad.  | %s | %d bajas | compras=%d | hueco_max=%.1fs | pts_sin_gastar_jefe=%d | 1er_golpe=%.1fs | golpes=%d | PV=%d" % [
			sem, r_exp.estado, r_exp.bajas, r_exp.compras, r_exp.hueco_max_s, r_exp.pts_jefe, r_exp.primer_golpe_s, r_exp.golpes, r_exp.pv])

	print("")
	print("=== BLOQUE B · F01 · MATRIZ DE 6 BUILDS x 3 SEMILLAS (Z01..Z12 / 24M) ===")
	var builds := ["pasiva", "solo_voluntarios", "sin_estrellas", "muro_rafaga", "dps_perforante", "control_napalm"]
	var ganadoras_por_build := {}
	var zonas_sin_estrellas := 0
	var pasiva_pierde := true

	for b in builds:
		var wins := 0
		var sum_z := 0
		var sum_t := 0.0
		var sum_h := 0.0
		var sum_g12 := 0
		var sum_oro := 0
		var fallos_txt := []
		for sem in SEMILLAS:
			var res := _correr_build(b, sem)
			sum_z += res.zona_alcanzada
			sum_t += res.tiempo_s
			sum_h = maxf(sum_h, res.hueco_max_s)
			sum_g12 += res.golpes_z12
			sum_oro += res.oro_final
			if res.limpia_24m:
				wins += 1
			else:
				fallos_txt.append("Z%02d" % res.zona_alcanzada)
		ganadoras_por_build[b] = wins
		if b == "pasiva" and wins > 0:
			pasiva_pierde = false
		if b == "sin_estrellas":
			zonas_sin_estrellas = sum_z
		var n := float(SEMILLAS.size())
		print("%-17s | 24M: %d/3 | Z_med: %.1f | T_med: %5.1fs | hueco_max: %5.1fs | golpes_Z12_med: %4.1f | oro_final_med: %6.0f | %s" % [
			b, wins, float(sum_z) / n, sum_t / n, sum_h, float(sum_g12) / n, float(sum_oro) / n,
			"OK" if fallos_txt.is_empty() else "Cae: " + ",".join(fallos_txt)])

	verificar(pasiva_pierde, "La build pasiva (1 Voluntario sin compras) debe perder")
	var builds_ganadoras := 0
	for b in ["muro_rafaga", "dps_perforante", "control_napalm"]:
		if int(ganadoras_por_build.get(b, 0)) >= 2:
			builds_ganadoras += 1
	verificar(builds_ganadoras >= 2, "Al menos 2 builds completas distintas deben limpiar los 24M (%d)" % builds_ganadoras)
	print("Comparador R04/F01 · %d fallos · builds_24M=%d/3 · zonas_sin_estrellas=%d" % [fallos, builds_ganadoras, zonas_sin_estrellas])
	quit(0 if fallos == 0 else 1)

func _probar_capital_inicial_unico() -> void:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p._ejercito_activo = true
	p.maestria.registrar_liberacion(1)
	p.maestria.registrar_liberacion(2)
	p.construir_obra_campamento("almacen_camp") # +20
	p.encender_estrella_campana("E1")           # +15
	var mon_base := int(p.resumen().monedas)
	p.aplicar_bonos_inicio_ronda()
	var mon_z1 := int(p.resumen().monedas)
	verificar(mon_z1 - mon_base == 35, "Almacén (+20) y Bolsillos Hondos (+15) suman +35 al iniciar Z01 (actual %d)" % (mon_z1 - mon_base))
	# Al avanzar a Z02 dentro de la misma expedición NO debe volver a sumarse +35
	p.zona = 1
	p._paso = 0
	p.aplicar_bonos_inicio_ronda()
	var mon_z2 := int(p.resumen().monedas)
	verificar(mon_z2 == mon_z1, "Al pasar de Z01 a Z02 NO se duplican las +35 monedas iniciales (%d vs %d)" % [mon_z2, mon_z1])

func _correr_las_eras(semilla: int, con_exploradora: bool) -> Dictionary:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), semilla)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	p.reclutar()
	# Superar El Pinar con decisiones normales
	while p.en_marcha() and p.paso_actual() < 12000:
		if p.paso_actual() % 60 == 0:
			_invertir_voluntario(p)
			p.reclutar_clase_campana("voluntario")
			p.comprar_pieza_campana("voluntario", "arma1")
			if p._tramos.min() < p._datos.muro.resistencia - 8:
				p.invertir("reparar")
		p.avanzar()
		p.extraer_eventos()
	if not p.terminada() or not p._parte.sellado:
		return {"estado": "fallo_Z1", "bajas": 0, "compras": 0, "hueco_max_s": 0.0, "pts_jefe": 0, "primer_golpe_s": -1.0, "golpes": 0, "pv": 0}
	p.descansar()
	if con_exploradora:
		p.descubrir_clase_campana()
	p.siguiente()

	# Medir Las Eras (Z02)
	var compras := 0
	var ultimo_paso_dec := 0
	var hueco_max := 0
	var golpes := 0
	var primer_golpe := -1
	var pts_jefe := -1
	while p.en_marcha() and p.paso_actual() < 15000:
		if p.paso_actual() % 60 == 0:
			var hubo := false
			if p.reclutar_clase_campana("voluntario"): hubo = true
			if con_exploradora and p.reclutar_clase_campana("exploradora"): hubo = true
			if p.comprar_pieza_campana("voluntario", "arma1"): hubo = true
			if con_exploradora and p.desplegados_clase("exploradora") > 0:
				for pz in ["arma1", "casco", "chaleco"]:
					if p.comprar_pieza_campana("exploradora", pz): hubo = true
			if _invertir_voluntario(p): hubo = true
			if p._tramos.min() < p._datos.muro.resistencia - 6 and p.invertir("reparar"): hubo = true
			if hubo:
				compras += 1
				hueco_max = maxi(hueco_max, p.paso_actual() - ultimo_paso_dec)
				ultimo_paso_dec = p.paso_actual()
		p.avanzar()
		if p._duelo != null and pts_jefe < 0:
			pts_jefe = p._puntos()
		for ev in p.extraer_eventos():
			if ev.tipo == "golpe_muro":
				golpes += 1
				if primer_golpe < 0:
					primer_golpe = p.paso_actual()
	hueco_max = maxi(hueco_max, p.paso_actual() - ultimo_paso_dec)
	var v := p.instantanea()
	return {
		"estado": str(v.estado),
		"bajas": int(v.bajas),
		"compras": compras,
		"hueco_max_s": float(hueco_max) / 60.0,
		"pts_jefe": maxi(0, pts_jefe),
		"primer_golpe_s": float(primer_golpe) / 60.0 if primer_golpe >= 0 else -1.0,
		"golpes": golpes,
		"pv": int(v.vida),
	}

func _invertir_voluntario(p: Partida) -> bool:
	var gasto := false
	while p._puntos() > 0:
		var prev := p._puntos()
		for id in TALENTOS_VOL:
			if id not in p._talentos and p.invertir(id):
				gasto = true
				break
		if p._puntos() == prev:
			break
	return gasto

func _correr_build(build: String, semilla: int) -> Dictionary:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), semilla)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	p.reclutar()
	var tiempo_tot := 0
	var hueco_max := 0
	var golpes_z12 := 0
	var zona_alc := 1
	var limpia := false
	for z in 12:
		zona_alc = z + 1
		var ult_dec := 0
		while p.en_marcha() and p.paso_actual() < 18000:
			var paso := p.paso_actual()
			if build == "sin_estrellas":
				if paso % 600 == 0:
					if _decidir_build(p, build):
						hueco_max = maxi(hueco_max, paso - ult_dec)
						ult_dec = paso
			elif build != "pasiva" and paso % 60 == 0:
				if _decidir_build(p, build):
					hueco_max = maxi(hueco_max, paso - ult_dec)
					ult_dec = paso
			p.avanzar()
			for ev in p.extraer_eventos():
				if z == 11 and not p._duelo and ev.tipo == "golpe_muro":
					golpes_z12 += 1
		hueco_max = maxi(hueco_max, p.paso_actual() - ult_dec)
		tiempo_tot += p.paso_actual()
		if not p.terminada() or not p._parte.sellado or p._vida <= 0:
			break
		if z == 11:
			limpia = true
			break
		if not p.descansar():
			break
		_viaje_build(p, build)
		if not p.siguiente():
			break
	return {
		"zona_alcanzada": zona_alc,
		"limpia_24m": limpia,
		"tiempo_s": float(tiempo_tot) / 60.0,
		"hueco_max_s": float(hueco_max) / 60.0,
		"golpes_z12": golpes_z12,
		"oro_final": int(p.resumen().monedas),
	}

func _viaje_build(p: Partida, build: String) -> void:
	for i in p.zona:
		p.mundo.recoger_pasiva(i)
	if build == "pasiva" or build == "sin_estrellas":
		if build == "sin_estrellas":
			p.descubrir_clase_campana()
		return
	if build == "solo_voluntarios":
		p.construir_obra_campamento("estacas_camp")
		p.construir_obra_campamento("taller_camp")
		p.construir_obra_campamento("almacen_camp")
		for o in ["era_puesto", "era_operaciones", "era_mando"]:
			p.construir_obra_campamento(o)
		p.desbloquear_doctrina_campamento("balistica")
		for n in ["N1", "N2A", "N2B", "N3", "O1", "O2A", "S1", "E1"]:
			p.encender_estrella_campana(n)
		return
	if build == "muro_rafaga":
		p.construir_obra_campamento("estacas_camp")
		for o in ["era_puesto", "era_operaciones", "era_mando"]:
			p.construir_obra_campamento(o)
		p.descubrir_clase_campana()
		for n in ["O1", "O2A", "O2B", "O3", "S1", "N1", "N2A", "N2B", "N3", "P1", "E1"]:
			p.encender_estrella_campana(n)
	elif build == "dps_perforante":
		p.descubrir_clase_campana()
		p.desbloquear_doctrina_campamento("balistica")
		for n in ["N1", "N2A", "N2B", "N3", "O1", "S1", "E1", "E2A", "O2A", "O2B"]:
			p.encender_estrella_campana(n)
	elif build == "control_napalm":
		p.descubrir_clase_campana()
		p.desbloquear_doctrina_campamento("sanidad")
		for n in ["E1", "E2A", "S1", "N1", "O1", "O2A", "N2B", "P1", "N2A", "N3"]:
			p.encender_estrella_campana(n)

func _decidir_build(p: Partida, build: String) -> bool:
	var algo := false
	if _invertir_voluntario(p):
		algo = true
	var rama_obj := ""
	if build == "muro_rafaga": rama_obj = "rafaga"
	elif build == "dps_perforante": rama_obj = "perforante"
	elif build == "control_napalm": rama_obj = "napalm"
	for clase in p.descubrimiento.conocidas:
		if build == "solo_voluntarios" and clase != "voluntario":
			continue
		if p.reclutar_clase_campana(clase):
			algo = true
		if p.desplegados_clase(clase) > 0:
			if clase in H.CLASES:
				var lista: Array = p._talentos_clases.get(clase, [])
				for _v in 14:
					if lista.size() >= 13: break
					if not p.aprender_habilidad_clase(clase, H.recomendar(clase, lista)): break
					algo = true
					lista = p._talentos_clases[clase]
			for pieza in Equipo.PIEZAS:
				if pieza not in p.armamento.compradas(clase) and p.comprar_pieza_campana(clase, pieza):
					algo = true
			if not rama_obj.is_empty() and p.armamento.completo(clase):
				if p.armamento.rama_activa[clase].is_empty():
					p.elegir_rama_campana(clase, rama_obj)
					algo = true
				for id in Equipo.ORDEN_ESPEC:
					if id not in p.armamento.espec[clase][rama_obj] and p.comprar_espec_campana(clase, id):
						algo = true
	if p._tramos.min() < p._datos.muro.resistencia - 8 and p.invertir("reparar"):
		algo = true
	return algo

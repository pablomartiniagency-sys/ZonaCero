extends RefCounted
## D05 · Simulador determinista del tiempo ausente (progreso sin conexión).
## Ejecuta exactamente el mismo paso discreto de 60 Hz que la partida activa y acelerada,
## respetando pausas, paneles abiertos, descanso entre rondas y modo tranquilo.
## Drena eventos visuales por lotes para mantener memoria acotada en ausencias prolongadas.

const Partida := preload("res://simulacion/partida.gd")
const Reloj := preload("res://simulacion/reloj.gd")

const TOPE_SEGUNDOS_DEFECTO := 14400.0 # 4 horas por sesión ausente
const LOTE_DRENAJE := 600 # Limpiar eventos visuales cada 10 s simulados

static func simular(reloj: Reloj, segundos_ausente: float, opciones := {}) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var partida: Partida = reloj.partida
	var detener_descanso: bool = bool(opciones.get("detener_en_descanso", true))
	var omitir_descanso: bool = bool(opciones.get("omitir_descanso", false))
	var panel_abierto: bool = bool(opciones.get("panel_abierto", false))
	var tope_s: float = float(opciones.get("max_segundos", TOPE_SEGUNDOS_DEFECTO))
	if not is_finite(tope_s) or tope_s <= 0.0:
		tope_s = TOPE_SEGUNDOS_DEFECTO
	var acelerado: bool = bool(opciones.get("usar_recuperacion_x12", false))
	if opciones.has("tranquilo"):
		partida.tranquilo = bool(opciones.tranquilo)

	var bajas_ini: int = partida.resumen().bajas
	var monedas_ini: int = partida.resumen().monedas
	var motivo := "completado"

	if not is_finite(segundos_ausente) or segundos_ausente <= 0.0:
		return _informe(t0, 0, 0.0, 0.0, "sin_tiempo", 0, 0, 0, partida)
	var auto_pausada: bool = partida.automatizacion != null and partida.automatizacion.pausado()
	if reloj.pausado or panel_abierto or auto_pausada:
		return _informe(t0, 0, 0.0, segundos_ausente, "pausa", 0, 0, 0, partida)
	if partida.en_descanso():
		return _informe(t0, 0, 0.0, segundos_ausente, "descanso", 0, 0, 0, partida)
	if partida.preparando():
		return _informe(t0, 0, 0.0, segundos_ausente, "preparacion", 0, 0, 0, partida)
	if partida.terminada():
		return _informe(t0, 0, 0.0, segundos_ausente, "terminada", 0, 0, 0, partida)

	var segundos_efectivos := minf(segundos_ausente, maxf(0.0, tope_s))
	var pasos_simulados := 0
	var rondas_completadas := 0
	var total_bajas_previas := 0
	var pasos_restantes := 0

	if acelerado:
		# Reutilizar exactamente el avance de Reloj.presentar_tiempo en bloques de 0,25 s
		var restante := segundos_efectivos
		while restante > 1e-9:
			var paso_antes := partida.paso_actual()
			var dt := minf(restante, 0.25)
			reloj.presentar_tiempo(dt)
			restante -= dt
			pasos_simulados += maxi(0, partida.paso_actual() - paso_antes)
			if pasos_simulados % LOTE_DRENAJE < 200:
				partida.extraer_eventos()
			if partida.terminada():
				var res_cierre := _resolver_fin_ronda(partida, detener_descanso, omitir_descanso)
				rondas_completadas += int(res_cierre.ronda_ganada)
				total_bajas_previas += int(res_cierre.bajas_cerradas)
				if res_cierre.detener:
					motivo = res_cierre.motivo
					break
		partida.extraer_eventos()
		var seg_usados := segundos_efectivos - restante
		var bajas_delta := total_bajas_previas + int(partida.resumen().bajas) - bajas_ini
		var monedas_delta := int(partida.resumen().monedas) - monedas_ini
		return _informe(t0, pasos_simulados, seg_usados, maxf(0.0, segundos_ausente - seg_usados),
			motivo, rondas_completadas, bajas_delta, monedas_delta, partida)

	# Modo paso exacto 60 Hz (idéntico al bucle activo frame a frame con igual semilla)
	var acumulado := reloj.fraccion() + segundos_efectivos * float(Partida.HZ)
	var pasos_objetivo := int(floor(acumulado + 1e-9))
	var fraccion_final := acumulado - float(pasos_objetivo)
	pasos_restantes = pasos_objetivo

	while pasos_restantes > 0 and partida.en_marcha():
		partida.avanzar()
		pasos_simulados += 1
		pasos_restantes -= 1
		if pasos_simulados % LOTE_DRENAJE == 0:
			partida.extraer_eventos()
		if partida.terminada():
			var res_cierre := _resolver_fin_ronda(partida, detener_descanso, omitir_descanso)
			rondas_completadas += int(res_cierre.ronda_ganada)
			total_bajas_previas += int(res_cierre.bajas_cerradas)
			if res_cierre.detener:
				motivo = res_cierre.motivo
				fraccion_final = 0.0
				break

	partida.extraer_eventos()
	if partida.en_marcha():
		reloj._pendiente = clampf(fraccion_final, 0.0, 0.999999)
	else:
		reloj._pendiente = 0.0

	var seg_sim := float(pasos_simulados) / float(Partida.HZ)
	var bajas_tot := total_bajas_previas + int(partida.resumen().bajas) - bajas_ini
	var monedas_tot := int(partida.resumen().monedas) - monedas_ini
	return _informe(t0, pasos_simulados, seg_sim, maxf(0.0, segundos_ausente - seg_sim),
		motivo, rondas_completadas, bajas_tot, monedas_tot, partida)

static func _resolver_fin_ronda(partida: Partida, detener_descanso: bool, omitir_descanso: bool) -> Dictionary:
	var resumen := partida.resumen()
	if resumen.estado == Partida.DERROTA:
		return {"detener": true, "motivo": "derrota", "ronda_ganada": 0, "bajas_cerradas": 0}
	if resumen.estado == Partida.VICTORIA:
		var bajas_ronda := int(resumen.bajas)
		if omitir_descanso and not detener_descanso:
			partida.descansar()
			if partida.siguiente():
				return {"detener": false, "motivo": "siguiente", "ronda_ganada": 1, "bajas_cerradas": bajas_ronda}
			return {"detener": true, "motivo": "victoria", "ronda_ganada": 1, "bajas_cerradas": 0}
		if detener_descanso:
			partida.descansar()
			return {"detener": true, "motivo": "descanso", "ronda_ganada": 1, "bajas_cerradas": 0}
		return {"detener": true, "motivo": "victoria", "ronda_ganada": 1, "bajas_cerradas": 0}
	return {"detener": true, "motivo": "terminada", "ronda_ganada": 0, "bajas_cerradas": 0}

static func _informe(t0: int, pasos: int, seg_sim: float, seg_rest: float, motivo: String,
		rondas: int, bajas: int, monedas: int, partida: Partida) -> Dictionary:
	var us := maxi(1, Time.get_ticks_usec() - t0)
	var ms := float(us) / 1000.0
	return {
		"pasos_simulados": pasos,
		"segundos_simulados": seg_sim,
		"segundos_restantes": seg_rest,
		"motivo_parada": motivo,
		"rondas_completadas": rondas,
		"bajas_ganadas": bajas,
		"monedas_ganadas": monedas,
		"coste_ms": ms,
		"pasos_por_ms": float(pasos) / maxf(0.001, ms),
		"estado_final": partida.resumen(),
		"en_descanso": partida.en_descanso(),
		"tranquilo": partida.tranquilo,
	}

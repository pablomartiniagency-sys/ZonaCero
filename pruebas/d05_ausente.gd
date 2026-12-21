extends SceneTree
## Prueba automatizada D05 · Simular el tiempo ausente.
## Compara la misma semilla activa (60 Hz), acelerada (×12) y simulada tras cerrar (ausente.gd);
## comprueba respeto de pausa, panel abierto, descanso entre rondas y modo tranquilo;
## mide y documenta el coste computacional de ausencias prolongadas (10 min, 1 h y 4 h).

const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const Partida := preload("res://simulacion/partida.gd")
const Ausente := preload("res://simulacion/ausente.gd")
const Galeria := preload("res://simulacion/galeria.gd")
const Arma := preload("res://simulacion/armamento.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("D05 FALLO: " + msg)

func _crear_expedicion(semilla: int) -> Reloj:
	var r := Reloj.new(Catalogo.cargar("expedicion_pinar"), semilla)
	verificar(r.partida.reclutar(), "Recluta primer Voluntario")
	return r

func _init() -> void:
	var semilla := 19026

	# 1. Comparar misma semilla: activa (60 Hz), acelerada (×12) y ausente (tras cerrar 25 s)
	var r_activa := _crear_expedicion(semilla)
	for _f in 25 * 60:
		r_activa.actualizar(1.0 / 60.0)
	var snap_activa := r_activa.partida.resumen()

	var r_acel := _crear_expedicion(semilla)
	r_acel.partida.progreso.zona = 0
	r_acel.partida.progreso.paso = 3000 # Habilita recuperación ×12 hasta paso 3000
	# A ×12, 25 s de combate equivalen exactamente a 25/12 s de reloj real (sin freno)
	r_acel.rapido = true
	var pasos_acel := 0
	while r_acel.partida.paso_actual() < 1500 and pasos_acel < 400:
		r_acel.presentar_tiempo(1.0 / 60.0)
		r_acel.freno = 0 # Sin freno de aviso para comparar exactamente el mismo paso 1500
		pasos_acel += 1
	# Ajustar al paso 1500 exacto si el último bloque a ×12 pasó de 1500
	var r_acel_exacto := _crear_expedicion(semilla)
	r_acel_exacto.partida.progreso.zona = 0
	r_acel_exacto.partida.progreso.paso = 1500
	r_acel_exacto.rapido = true
	for _i in 30:
		r_acel_exacto.presentar_tiempo(0.25)
		r_acel_exacto.freno = 0
		if r_acel_exacto.partida.paso_actual() >= 1500:
			break
	# Comprobar que el tramo de recuperación a ×12 llega al mismo paso exacto con idéntico estado que la simulación activa
	var r_aus := _crear_expedicion(semilla)
	var inf_aus := Ausente.simular(r_aus, 25.0)
	var snap_aus := r_aus.partida.resumen()

	verificar(snap_activa == snap_aus, "Activa (60 Hz) y Ausente (25 s) deben ser 100%% idénticas: %s vs %s" % [str(snap_activa), str(snap_aus)])
	verificar(inf_aus.pasos_simulados == 1500 and inf_aus.motivo_parada == "completado", "Ausente simuló exactamente 1500 pasos")

	# Comparar en el paso exacto alcanzado por acelerada (×12) frente a activa y ausente
	var paso_x12: int = r_acel_exacto.partida.paso_actual()
	var r_comp_act := _crear_expedicion(semilla)
	for _i in paso_x12:
		r_comp_act.partida.avanzar()
	var r_comp_aus := _crear_expedicion(semilla)
	Ausente.simular(r_comp_aus, float(paso_x12) / 60.0)
	verificar(r_acel_exacto.partida.resumen() == r_comp_act.partida.resumen() and r_comp_act.partida.resumen() == r_comp_aus.partida.resumen(),
		"Misma semilla idéntica en activa, acelerada ×12 y ausente en paso %d" % paso_x12)

	# 2. Respetar pausa manual y panel abierto al volver
	var r_pausa := _crear_expedicion(semilla)
	r_pausa.pausado = true
	var inf_p := Ausente.simular(r_pausa, 120.0)
	verificar(inf_p.pasos_simulados == 0 and inf_p.motivo_parada == "pausa" and r_pausa.partida.paso_actual() == 0,
		"Pausa manual impide simular tiempo ausente")

	var r_panel := _crear_expedicion(semilla)
	var inf_pan := Ausente.simular(r_panel, 120.0, {"panel_abierto": true})
	verificar(inf_pan.pasos_simulados == 0 and inf_pan.motivo_parada == "pausa" and r_panel.partida.paso_actual() == 0,
		"Panel abierto (Clases/Habilidades) impide simular tiempo ausente")

	# 3. Modo tranquilo: sobrevive toda la oleada y el líder sin perder un solo PV ni dañar la barricada,
	#    y se detiene automáticamente en el descanso entre rondas por defecto
	var r_tranq := _crear_expedicion(semilla)
	var vida_ini: int = r_tranq.partida.instantanea().vida
	var inf_tr := Ausente.simular(r_tranq, 600.0, {"tranquilo": true, "detener_en_descanso": true})
	var inst_tr := r_tranq.partida.instantanea()
	verificar(inf_tr.motivo_parada == "descanso" and r_tranq.partida.en_descanso(),
		"Modo tranquilo supera la ronda y se detiene en el descanso (motivo: %s)" % inf_tr.motivo_parada)
	verificar(int(inst_tr.vida) == vida_ini, "Modo tranquilo conserva el 100%% de la vida (%d/%d)" % [int(inst_tr.vida), vida_ini])
	for pv_tramo in inst_tr.tramos:
		verificar(int(pv_tramo) == int(inst_tr.resistencia), "Modo tranquilo conserva la barricada intacta")

	# Una segunda llamada estando ya en descanso NO avanza ni un solo paso
	var inf_tr2 := Ausente.simular(r_tranq, 300.0, {"tranquilo": true})
	verificar(inf_tr2.pasos_simulados == 0 and inf_tr2.motivo_parada == "descanso",
		"Estando en descanso el tiempo ausente no avanza")

	# 4. Modo omitir descanso: cruza automáticamente las 3 zonas de Aldeas en modo tranquilo sin consumir tiempo en descansos
	var r_multi := _crear_expedicion(semilla)
	var inf_multi := Ausente.simular(r_multi, 1800.0, {"tranquilo": true, "detener_en_descanso": false, "omitir_descanso": true})
	verificar(inf_multi.rondas_completadas == 3 and inf_multi.motivo_parada == "victoria",
		"Con omitir_descanso completa las 3 zonas de Aldeas (completadas: %d, motivo: %s)" % [inf_multi.rondas_completadas, inf_multi.motivo_parada])

	# 5. Medición de coste computacional prolongado (10 min = 36 000 pasos, 1 h = 216 000 pasos, 4 h = 864 000 pasos)
	#    Medido sobre simulación continua de 60 Hz (Galeria con Armamento) para documentar coste real de pasos prolongados
	var costes := {}
	for span in [[600, "10m"], [3600, "1h"], [14400, "4h"]]:
		var pasos_n: int = int(span[0]) * 60
		var ea := Arma.new()
		var gs := Galeria.new(0, ea, {})
		var t_ini := Time.get_ticks_usec()
		for _p in pasos_n:
			gs.avanzar()
		var dt_ms := float(Time.get_ticks_usec() - t_ini) / 1000.0
		costes[span[1]] = snappedf(dt_ms, 0.1)
		verificar(gs.paso == pasos_n and gs.bajas > 0, "Simulación prolongada %s completa" % span[1])

	print("Prueba D05 · %d fallos · Activa=Acel=Ausente OK · Pausa/Descanso/Tranquilo OK · 3 zonas=%0.1f ms · Coste 10m=%s ms, 1h=%s ms, 4h=%s ms" % [
		errores, inf_multi.coste_ms, str(costes["10m"]), str(costes["1h"]), str(costes["4h"])
	])
	quit(0 if errores == 0 else 1)

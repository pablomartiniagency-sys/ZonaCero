extends SceneTree
## Prueba automatizada D06 · Evolución de Refugio a Mando (4 eras + 8 rangos),
## separación estricta entre nivel construido y daño actual (incluso al cargar dos veces)
## y defensa conjunta determinista de las 6 clases a 30 / 60 / 120 Hz.

const Mando := preload("res://datos/mando.gd")
const Defensa := preload("res://simulacion/defensa_mando.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("D06 FALLO: " + msg)

func _init() -> void:
	# 1. Las 4 eras exactas de interfaz/fortificación (GUIA_DEL_JUEGO.md §6)
	verificar(Mando.era_por_lugares(0).id == "refugio" and Mando.era_por_lugares(4).id == "refugio", "0–4 lugares = Refugio")
	verificar(Mando.era_por_lugares(5).id == "puesto" and Mando.era_por_lugares(10).id == "puesto", "5–10 lugares = Puesto avanzado")
	verificar(Mando.era_por_lugares(11).id == "operaciones" and Mando.era_por_lugares(16).id == "operaciones", "11–16 lugares = Operaciones")
	verificar(Mando.era_por_lugares(17).id == "mando" and Mando.era_por_lugares(24).id == "mando", "17–24 lugares = Mando")

	# 2. Los 8 rangos (Recluta -> General) y texto explicativo del siguiente ascenso
	var nombres_rango := []
	for pts in [0, 1, 3, 5, 7, 10, 13, 16]:
		var r := Mando.rango_por_puntos(pts)
		nombres_rango.append(r.nombre)
		verificar(not str(r.explicacion).is_empty(), "Explicación del siguiente ascenso presente en %s" % str(r.nombre))
	verificar(nombres_rango == ["Recluta", "Cabo", "Sargento", "Teniente", "Capitán", "Comandante", "Coronel", "General"],
		"Los 8 rangos deben ir de Recluta a General: %s" % str(nombres_rango))
	verificar(Mando.rango_por_puntos(6).siguiente == "Capitán" and int(Mando.rango_por_puntos(6).faltan) == 1,
		"Teniente con 6 pts indica que falta 1 pt para Capitán")

	# 3. Separación estricta entre NIVEL CONSTRUIDO y DAÑO ACTUAL (incluso tras doble carga)
	var d := Defensa.new(24, 16, 406) # Mando (nivel_construido = 3, 140 PV/tramo)
	d.aplicar_dano_tramo(0, 60)  # 80/140 -> 57% -> desgastado
	d.aplicar_dano_tramo(1, 110) # 30/140 -> 21% -> critico
	d.aplicar_dano_tramo(2, 140) # 0/140  -> 0%  -> brecha
	var fort := d.estado_fortificacion()
	verificar(int(fort.nivel_construido) == 3 and str(fort.era_id) == "mando", "El daño actual jamás degrada el nivel construido (sigue siendo Mando)")
	verificar(str(fort.tramos[0].dano_estado) == "desgastado" and str(fort.tramos[1].dano_estado) == "critico" and str(fort.tramos[2].dano_estado) == "brecha",
		"Estados de daño actual independientes por tramo")

	# Doble carga consecutiva conservando exactamente nivel construido + daño actual
	var snap := d.guardar()
	var d2 := Defensa.new(0, 0, 406)
	verificar(d2.cargar(snap), "Primera carga válida de DefensaMando")
	var d3 := Defensa.new(0, 0, 406)
	verificar(d3.cargar(d2.guardar()), "Segunda carga consecutiva válida")
	var fort3 := d3.estado_fortificacion()
	verificar(int(fort3.nivel_construido) == 3 and str(fort3.era_id) == "mando" and d3.tramos == [80, 30, 0],
		"Tras dos cargas conserva nivel construido Mando y daño actual [80, 30, 0]")
	# Rechazar tramo con PV mayor al máximo del nivel construido
	var malo: Dictionary = snap.duplicate(true)
	malo.lugares = 0 # Refugio máx 45 PV, pero tramo 0 tiene 80 PV
	verificar(not d3.cargar(malo), "Debe rechazar PV de tramo incompatibles con el nivel construido")

	# 4. Demostración de las 6 clases defendiendo juntas + determinismo a 30 / 60 / 120 Hz
	var firmas := []
	for hz in [30, 60, 120]:
		var s := Defensa.new(18, 13, 406)
		var residuo := 0.0
		var dt := 1.0 / float(hz)
		for _f in 8 * hz:
			residuo += dt * 60.0
			while residuo >= 1.0 - 1e-8:
				residuo -= 1.0
				s.avanzar()
		verificar(s.clases_que_han_disparado() == 6, "Las 6 clases deben disparar en defensa conjunta a %d Hz" % hz)
		verificar(s.bajas > 0 and s.dano_total > 0, "La defensa de 6 clases produce bajas y daño a %d Hz" % hz)
		firmas.append([s.paso, s.disparos, s.bajas, s.dano_total, s.tramos.duplicate()])
	verificar(firmas[0] == firmas[1] and firmas[0] == firmas[2],
		"Defensa conjunta de 6 clases determinista a 30/60/120 Hz: %s" % str(firmas))

	print("Prueba D06 · %d fallos · 4 eras · 8 rangos · nivel vs daño OK · 6 clases 30/60/120 Hz %s" % [errores, str(firmas[0])])
	quit(0 if errores == 0 else 1)

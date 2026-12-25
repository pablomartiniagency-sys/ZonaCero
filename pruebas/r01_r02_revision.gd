extends SceneTree
## Prueba de regresión R01 y R02 (revisión 0.7.1):
## - R01: resistencia por tramo unificada en las 4 eras [14, 70, 100, 140], desglose exacto
##   (base, bonos, daño actual), coincidencia entre ficha y combate, y doble carga consecutiva.
## - R02: ayuda contextual en duelo con baja de un Voluntario, último golpe del líder,
##   identificación clara del superviviente/PV (sin "0 + 25 PV") y explicación de la vacante.

const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const MandoD06 := preload("res://datos/mando.gd")
const MejCamp := preload("res://datos/mejoras_campamento.gd")
const Marcador := preload("res://partida/marcador.gd")
const BarraTactica := preload("res://partida/barra_tactica.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("R01/R02 FALLO: " + msg)

func _init() -> void:
	_probar_r01()
	_probar_r02()
	print("Prueba R01/R02 · %d fallos" % errores)
	quit(0 if errores == 0 else 1)

func _crear_partida_era(era_idx: int, con_bonos: bool):
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p._ejercito_activo = true
	if era_idx >= 1:
		p.campamento.obras.append("era_puesto")
	if era_idx >= 2:
		p.campamento.obras.append("era_operaciones")
	if era_idx >= 3:
		p.campamento.obras.append("era_mando")
	if con_bonos:
		p.campamento.obras.append("estacas_camp") # +6 PV plano
		p.constelacion.comprar("O1", 10, 0)        # +15 % muro
	p.aplicar_bonos_inicio_ronda()
	return p

func _probar_r01() -> void:
	var esperados := [14, 70, 100, 140]
	for ei in 4:
		verificar(int(MandoD06.ERAS[ei].resistencia_base) == esperados[ei],
			"MandoD06.ERAS[%d].resistencia_base debe ser %d (actual %d)" % [ei, esperados[ei], int(MandoD06.ERAS[ei].resistencia_base)])

	# Coincidencia entre textos/costes de MejCamp y MandoD06
	verificar(int(MejCamp.OBRAS["era_puesto"].coste) == 2 and "70 PV/tramo" in str(MejCamp.OBRAS["era_puesto"].desc),
		"era_puesto coste 2 y 70 PV/tramo")
	verificar(int(MejCamp.OBRAS["era_operaciones"].coste) == 3 and "100 PV/tramo" in str(MejCamp.OBRAS["era_operaciones"].desc),
		"era_operaciones coste 3 y 100 PV/tramo")
	verificar(int(MejCamp.OBRAS["era_mando"].coste) == 4 and "140 PV/tramo" in str(MejCamp.OBRAS["era_mando"].desc),
		"era_mando coste 4 y 140 PV/tramo")

	# Singular/plural en explicación de rango
	verificar("Falta 1 pt para Capitán" in str(MandoD06.rango_por_puntos(6).explicacion),
		"Singular en rango_por_puntos(6): %s" % str(MandoD06.rango_por_puntos(6).explicacion))
	verificar("Faltan 2 pts para Capitán" in str(MandoD06.rango_por_puntos(5).explicacion),
		"Plural en rango_por_puntos(5): %s" % str(MandoD06.rango_por_puntos(5).explicacion))

	# En las 4 eras: sin bonos y con bonos (+6 estacas_camp, +15 % O1) + daño + brecha + doble carga
	for ei in 4:
		for con_bonos in [false, true]:
			var p = _crear_partida_era(ei, con_bonos)
			var dm: Dictionary = p.desglose_muro()
			var est: Dictionary = p.estado_ejercito()
			var res_real := int(p._datos.muro.resistencia)
			var esp_pv: int = esperados[ei] if not con_bonos else roundi((esperados[ei] + 6) * 115 / 100.0)
			verificar(int(dm.era) == ei and int(p.era_efectiva()) == ei,
				"Era efectiva %d coincide con desglose (bonos=%s)" % [ei, str(con_bonos)])
			verificar(int(dm.base_era) == esperados[ei],
				"Base era %d = %d (actual %d)" % [ei, esperados[ei], int(dm.base_era)])
			verificar(int(dm.pv_proxima_ronda) == esp_pv and res_real == esp_pv,
				"PV era %d bonos=%s: esperado %d, desglose %d, real %d" % [ei, str(con_bonos), esp_pv, int(dm.pv_proxima_ronda), res_real])
			verificar(int(est.era.nivel) == ei and int(est.fortificacion.pv_max) == res_real,
				"estado_ejercito() era %d y pv_max %d coinciden con combate" % [ei, res_real])
			verificar(int(est.muro_desglose.pv_actual) == res_real and int(est.muro_desglose.dano_actual) == 0,
				"Sin daño antes del combate en era %d bonos=%s" % [ei, str(con_bonos)])

			# Simular combate activo con daño parcial en tramo 0 y brecha en tramo 2
			p.reclutar()
			p._paso = 120
			p._estado = Partida.MARCHA
			p._tramos[0] = maxi(1, res_real - 5)
			p._tramos[2] = 0
			var dano_esp: int = (res_real - p._tramos[0]) + res_real
			var dm_d: Dictionary = p.desglose_muro()
			verificar(bool(dm_d.en_combate) and int(dm_d.dano_actual) == dano_esp and int(dm_d.brechas) == 1,
				"Desglose de daño/brecha era %d bonos=%s (dano=%d/%d, brechas=%d)" % [ei, str(con_bonos), int(dm_d.dano_actual), dano_esp, int(dm_d.brechas)])

			# Dos cargas consecutivas con exportar_estado_v6 / importar_estado_v6
			var snap1: Dictionary = p.exportar_estado_v6(true)
			var p_a := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
			p_a.campana_extendida = true
			verificar(p_a.importar_estado_v6(snap1), "Primera carga v6 era %d bonos=%s" % [ei, str(con_bonos)])
			var snap2: Dictionary = p_a.exportar_estado_v6(true)
			var p_b := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
			p_b.campana_extendida = true
			verificar(p_b.importar_estado_v6(snap2), "Segunda carga v6 era %d bonos=%s" % [ei, str(con_bonos)])

			verificar(int(p_b.era_efectiva()) == ei, "Doble carga conserva era %d" % ei)
			verificar(int(p_b._datos.muro.resistencia) == res_real, "Doble carga conserva resistencia %d en era %d" % [res_real, ei])
			verificar(p_b._tramos == p._tramos, "Doble carga conserva tramos %s en era %d" % [str(p._tramos), ei])
			verificar(p_b.desglose_muro() == dm_d, "Doble carga conserva desglose exacto en era %d bonos=%s" % [ei, str(con_bonos)])

func _probar_r02() -> void:
	# 1. Marcador.resumen_peloton nunca debe mostrar "0 + 25 PV" y debe identificar superviviente y baja
	var r_solo := Marcador.resumen_peloton({"mejorada": true, "defensores": [{"clase": "voluntario", "vida": 25}]})
	verificar("0 +" not in r_solo and "Carabina" in r_solo and "Vol.: 25 PV" in r_solo,
		"Resumen 1 defensor: %s" % r_solo)

	var r_dos := Marcador.resumen_peloton({"mejorada": false, "defensores": [
		{"clase": "voluntario", "vida": 25}, {"clase": "voluntario", "vida": 19}
	]})
	verificar(r_dos == "Vol. 1: 25 PV · Vol. 2: 19 PV", "Resumen 2 vivos: %s" % r_dos)

	var r_caido := Marcador.resumen_peloton({"mejorada": true, "defensores": [
		{"clase": "voluntario", "vida": 0}, {"clase": "voluntario", "vida": 25}
	]})
	verificar("0 + 25" not in r_caido and r_caido == "En pie: Vol. 2 (25 PV) · Vol. 1 caído",
		"Resumen 1 caído + 1 vivo: %s" % r_caido)

	var r_tres := Marcador.resumen_peloton({"defensores": [
		{"clase": "voluntario", "vida": 0},
		{"clase": "voluntario", "vida": 25},
		{"clase": "exploradora", "vida": 20},
	]})
	verificar("En pie 2/3" in r_tres and "1 baja" in r_tres and "0 +" not in r_tres,
		"Resumen 3 con 1 baja: %s" % r_tres)

	var r_cero := Marcador.resumen_peloton({"defensores": [
		{"clase": "voluntario", "vida": 0}, {"clase": "voluntario", "vida": 0}
	]})
	verificar("Sin supervivientes" in r_cero and "2 bajas" in r_cero, "Resumen 0 vivos: %s" % r_cero)

	# 2. BarraTactica.texto_ayuda_refuerzo en Las Eras (baja antes de duelo, durante duelo y último golpe)
	var info_baja := {"puede": false, "desplegados": 1, "tope": 2, "coste": 31, "motivo": "Baja · próxima zona"}
	var defs_baja := [
		{"clase": "voluntario", "vida": 0},
		{"clase": "voluntario", "vida": 25},
	]

	var a_pre := BarraTactica.texto_ayuda_refuerzo(info_baja, {"defensores": defs_baja, "puntos": 0}, false)
	verificar(str(a_pre.titulo) == "Aguanta hasta el líder" and "Voluntario 2" in str(a_pre.paso) and "25 PV" in str(a_pre.paso) and "Vacante" in str(a_pre.pista),
		"Ayuda pre-duelo con baja: %s" % str(a_pre))

	var a_duelo := BarraTactica.texto_ayuda_refuerzo(info_baja, {
		"defensores": defs_baja, "puntos": 0,
		"duelo": {"jefe": {"nombre": "El Gigante", "vida": 40, "vida_max": 820}},
	}, true)
	verificar(str(a_duelo.titulo) != "Aguanta hasta el líder" and str(a_duelo.titulo) == "Sobrevive al duelo" and "Voluntario 2" in str(a_duelo.paso) and "25 PV" in str(a_duelo.paso) and "Repara [B]" in str(a_duelo.pista) and "Vacante" in str(a_duelo.pista),
		"Ayuda en duelo con jefe vivo: %s" % str(a_duelo))

	var a_ultimo := BarraTactica.texto_ayuda_refuerzo(info_baja, {
		"defensores": defs_baja, "puntos": 8,
		"duelo": {"jefe": {"nombre": "El Gigante", "vida": 0, "vida_max": 820}},
	}, false)
	verificar(str(a_ultimo.titulo) == "Resiste el último golpe" and "Voluntario 2" in str(a_ultimo.paso) and "25 PV" in str(a_ultimo.paso) and "Vacante" in str(a_ultimo.pista),
		"Ayuda en último golpe del Gigante: %s" % str(a_ultimo))

extends SceneTree
## Campaña desde cero. El jugador de prueba solo usa compras disponibles y tiempo de simulación.
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Jugador := preload("res://pruebas/jugador07.gd")

func _init() -> void:
	var fortificar := "--fortificar" in OS.get_cmdline_user_args()
	var especializar := "--especializar" in OS.get_cmdline_user_args()
	# Misma semilla para aislar las decisiones de compra.
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	p.reclutar()
	var duracion := 0
	var impactos_totales := 0
	var jefes := 0
	var avisos := 0
	var ok := true
	for zona in 12:
		var entrada := p.resumen()
		var inicio_duelo := 0
		var presion := 0
		var impactos := 0
		var pv_antes := 0
		var avisado := false
		var previsto := 0
		while p.en_marcha() and p.paso_actual() < 18000:
			if p.paso_actual() % 60 == 0:
				Jugador.decidir(p, fortificar)
				if especializar and zona >= 9: invertir_en_especialidades(p)
				if not avisado and "EN " in p._info_evento_oleada().get("titulo", ""):
					avisos += 1
					avisado = true
			p.avanzar()
			presion = maxi(presion, p._enemigos.size())
			for ev in p.extraer_eventos():
				if not p._duelo and ev.tipo == "golpe_muro": impactos += 1
			if p._duelo and inicio_duelo == 0:
				inicio_duelo = p.paso_actual()
				pv_antes = p._vida
				previsto = p.prever_duelo().vivos
		var v := p.instantanea()
		print("Z%d %s %.1f s duelo %.1f · %d/%d · oro %d -> %d · formación %d · PV %d → %d · %s · comp %d · presion %d · golpes %d" % [
			zona+1, v.estado, v.paso/60., (v.paso-inicio_duelo)/60. if inicio_duelo > 0 else 0.,
			v.bajas,p._datos.ola.cantidad,entrada.monedas,v.monedas,p._defensores.size(), pv_antes, v.vida,
			str(v.tramos), p.componentes_campana(), presion, impactos])
		impactos_totales += impactos
		duracion += v.paso
		if not p.terminada() or not p._parte.sellado or v.vida <= 0 or p._parte.lider != 0 or v.bajas != p._datos.ola.cantidad:
			ok = false
			break
		jefes += 1
		var componentes := 2 if zona in [1, 2, 4, 5, 7, 8, 11] else 1
		var meritos := 8 if zona == 11 else 2
		if p.zona != zona or p._parte.premio_lider < Partida.Mundo.PREMIO_LIDER[zona] or p._parte.ganancia_meritos < meritos or p._parte.ganancia_componentes != componentes:
			push_error("Premio de la primera liberación de Z%d" % (zona + 1))
			ok = false
		if p._parte.vivos < previsto:
			push_error("La previsión de supervivientes fue demasiado optimista en Z%d" % (zona + 1))
			ok = false
		if zona == 11: break
		if not p.descansar(): break
		Jugador.preparar_viaje(p, fortificar)
		if not p.siguiente(): break
	ok = ok and jefes == 12 and p.maestria.componentes_totales() == 19 and p.maestria.victorias_finales == 1
	ok = ok and p.maestria.meritos_totales() >= 30 and avisos == 9
	if especializar:
		ok = ok and p.armamento.rama_activa.voluntario == "perforante" and p.armamento.rama_activa.comando == "napalm"
		ok = ok and p.resumen().monedas < 3000
	ok = ok and (p.campamento.nivel_era() == 3 if fortificar else p.desplegados_clase("comando") > 0 and impactos_totales > 0)
	print("J02 · %s · %.1f s · %d líderes · %d avisos · %d impactos · %s" % [
		"fortificar" if fortificar else ("especializar" if especializar else "reclutar"), duracion / 60., jefes, avisos, impactos_totales, "OK" if ok else "FALLO"])
	quit(0 if ok else 1)

# Se mantiene la misma formación y el mismo gasto hasta llegar a Metrópolis.
func invertir_en_especialidades(p: Partida) -> void:
	for clase in p.descubrimiento.conocidas:
		if not p.armamento.completo(clase) or p.desplegados_clase(clase) == 0: continue
		var rama := "perforante" if clase in ["voluntario", "soldado"] else "napalm" if clase == "comando" else "rafaga"
		if p.armamento.rama_activa[clase].is_empty():
			p.elegir_rama_campana(clase, rama)
		for id in Jugador.Equipo.ORDEN_ESPEC:
			if id not in p.armamento.espec[clase][rama]:
				p.comprar_espec_campana(clase, id)

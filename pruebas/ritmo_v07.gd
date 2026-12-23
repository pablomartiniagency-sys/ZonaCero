extends SceneTree
## Ensayo de equilibrio complementario. Compara estrellas y reparaciones por separado.
## Decisiones cada diez segundos y compras de equipo cada cuarenta, con semilla fija.
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Equipo := preload("res://datos/equipo.gd")
const H := preload("res://datos/habilidades_clases.gd")
const T := preload("res://datos/voluntario.gd")

func _init() -> void:
	var resultados := []
	for estrellas in [false, true]:
		for reparar in [false, true]:
			var estado := recorrer(estrellas, reparar)
			resultados.append(estado)
			print("Estrellas %s · reparar %s · Z%d · %s · %d PV · %d bajas · %.1f s en la zona" % [
				estrellas, reparar, estado.zona + 1, estado.estado, estado.vida, estado.bajas, estado.paso / 60.])
	var ok: bool = resultados.all(func(s): return s.estado in ["derrota", "despejado"])
	ok = ok and resultados[0].estado == "derrota" and resultados[3].estado == "despejado" and resultados[3].zona == 11
	if not ok: push_error("Revisar el efecto de las mejoras en la ruta de diez segundos")
	quit(0 if ok else 1)

func recorrer(estrellas: bool, reparar: bool) -> Dictionary:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	p.reclutar()
	for z in 12:
		while p.en_marcha() and p.paso_actual() < 15000:
			if p.paso_actual() % 600 == 0:
				for i in 12:
					if not p.invertir(T.recomendar(p._talentos)): break
				for c in p.descubrimiento.conocidas:
					p.reclutar_clase_campana(c)
					if p.paso_actual() % 2400 == 0:
						for pieza in Equipo.PIEZAS: p.comprar_pieza_campana(c, pieza)
					if c != "voluntario":
						for i in 6:
							if not p.aprender_habilidad_clase(c, H.recomendar(c, p._talentos_clases.get(c, []))): break
				if reparar: p.invertir("reparar")
			p.avanzar()
			p.extraer_eventos()
		if z == 11 or not p.descansar(): break
		p.descubrir_clase_campana()
		if estrellas:
			for estrella in ["N1", "O1", "O2A", "O2B", "O3", "N2A", "N2B", "N3", "S1"]:
				p.encender_estrella_campana(estrella)
		if not p.siguiente(): break
	var estado := p.resumen()
	estado.zona = p.zona
	return estado

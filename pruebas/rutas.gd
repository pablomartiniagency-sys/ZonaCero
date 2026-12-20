extends SceneTree
func _initialize():
	var config = preload("res://datos/catalogo.gd").cargar("expedicion_pinar")
	var t = preload("res://datos/voluntario.gd")
	var total := 0
	var victorias := 0
	var desbloqueos := 0
	for demora in [0,6,12,1000]:
		total=0
		victorias=0
		desbloqueos=0
		for inicio in 3:
			for siguiente in 3:
				if inicio==siguiente: continue
				for a in [2,4]:
					for b in [2,4]:
						var r = preload("res://simulacion/reloj.gd").new(config,19026)
						var sim = r.partida
						var ruta = []
						for par in [[inicio,a],[siguiente,b]]:
							for j in [0,1,par[1],par[1]+1,6,7]:
								ruta.append(t.SENDAS[par[0]][j])
						ruta.append("centinela")
						sim.reclutar()
						var i := 0
						for j in 1200:
							if not sim.en_marcha(): break
							r.actualizar(.1)
							while i<ruta.size() and sim.invertir(ruta[i]): i+=1
							if sim.resumen().monedas>=31+demora: sim.invertir("refuerzo")
							sim.extraer_eventos()
						total+=1
						if i==13: desbloqueos+=1
						if sim.instantanea().parte.sellado: victorias+=1
		print("Bajas adicionales ",demora if demora<1000 else "sin refuerzo"," · recorridos ",total," · Centinela ",desbloqueos," · victorias ",victorias)
	quit()

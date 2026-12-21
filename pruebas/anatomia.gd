extends SceneTree
## Pruebas del sistema anatómico de zombis: heridas, amputaciones, velocidades,
## reducción de golpe, condiciones de muerte y determinismo en campaña.

const Anatomia = preload("res://simulacion/anatomia.gd")
const Catalogo = preload("res://datos/catalogo.gd")
const Reloj = preload("res://simulacion/reloj.gd")

func _fallo(msg: String) -> void:
	printerr("FALLO anatomia: ", msg)
	quit(1)

func _initialize() -> void:
	# 1. Herida sin amputar -> segundo impacto amputa esa misma extremidad
	var z := {"id": 1, "origen": 0, "vida_max": 12}
	Anatomia.iniciar(z)
	var p1 := Anatomia.apuntar(z, 6)
	if p1 != Anatomia.PIERNA_I:
		_fallo("se esperaba PIERNA_I en z1, obtenido %d" % p1)
		return
	var amp1 := Anatomia.golpear(z, p1, 6, 10) # umbral=8 en toques==0 y id%6==1 -> solo hiere
	if amp1 or (z.heridas & Anatomia.PIERNA_I) == 0 or (z.faltan & Anatomia.PIERNA_I) != 0:
		_fallo("el primer golpe bajo umbral debio herir sin amputar")
		return
	var p2 := Anatomia.apuntar(z, 6)
	if p2 != Anatomia.PIERNA_I:
		_fallo("el segundo disparo debio volver a la extremidad herida, obtuvo %d" % p2)
		return
	var amp2 := Anatomia.golpear(z, p2, 6, 20)
	if not amp2 or (z.faltan & Anatomia.PIERNA_I) == 0 or (z.heridas & Anatomia.PIERNA_I) != 0:
		_fallo("el segundo golpe debio amputar y limpiar la herida")
		return
	if not Anatomia.cojea(z.faltan) or Anatomia.arrastra(z.faltan) or Anatomia.muerto(z.faltan):
		_fallo("con 1 pierna perdida debe cojear vivo, no arrastrarse ni morir")
		return

	# 2. Pérdida de ambas piernas -> arrastre vivo (no muere)
	Anatomia.golpear(z, Anatomia.PIERNA_D, 8, 30)
	if not Anatomia.arrastra(z.faltan) or Anatomia.cojea(z.faltan) or Anatomia.muerto(z.faltan):
		_fallo("sin ambas piernas debe arrastrarse vivo")
		return
	if z.derribo != 30:
		_fallo("derribo no registrado en paso 30: %d" % z.derribo)
		return

	# 3. 3 extremidades perdidas -> sigue vivo; 4 extremidades perdidas -> muere inmovilizado
	Anatomia.golpear(z, Anatomia.BRAZO_I, 8, 40)
	if Anatomia.muerto(z.faltan):
		_fallo("no debe morir con 3 extremidades perdidas")
		return
	Anatomia.golpear(z, Anatomia.BRAZO_D, 8, 50)
	if not Anatomia.muerto(z.faltan):
		_fallo("debe morir al perder las 4 extremidades")
		return

	# 4. Disparo a la cabeza mata de inmediato
	var zc := {"id": 2, "origen": 0, "vida_max": 12}
	Anatomia.iniciar(zc)
	if not Anatomia.golpear(zc, Anatomia.CABEZA, 6, 15) or not Anatomia.muerto(zc.faltan):
		_fallo("el disparo en la cabeza debe rematar de inmediato")
		return

	# 5. Velocidades medias exactas (herida 76%, cojeando 54%, arrastre 32%, arrastre sin brazo 19%)
	var casos := [
		{"heridas": Anatomia.PIERNA_I, "faltan": 0, "esperado": 76},
		{"heridas": 0, "faltan": Anatomia.PIERNA_I, "esperado": 54},
		{"heridas": 0, "faltan": Anatomia.PIERNAS, "esperado": 32},
		{"heridas": 0, "faltan": Anatomia.PIERNAS | Anatomia.BRAZO_I, "esperado": 19},
	]
	for caso in casos:
		var zv := {"heridas": caso.heridas, "faltan": caso.faltan}
		var suma := 0
		for paso in range(1, 101):
			suma += Anatomia.avance(zv, 10, paso)
		if suma != caso.esperado * 10:
			_fallo("velocidad esperada %d, obtenida %d" % [caso.esperado * 10, suma])
			return

	# 6. Daño de golpe reducido por brazos heridos/perdidos
	var zg := {"heridas": 0, "faltan": 0}
	if Anatomia.golpe(zg, 4) != 4:
		_fallo("golpe intacto debio ser 4")
		return
	zg.faltan = Anatomia.BRAZO_I
	if Anatomia.golpe(zg, 4) != 3:
		_fallo("golpe con un brazo debio ser 3")
		return
	zg.faltan = Anatomia.BRAZOS
	if Anatomia.golpe(zg, 4) != 2:
		_fallo("golpe sin brazos debio ser 2")
		return

	# 7. Integración y determinismo a 30/60/120 Hz en campaña (El Pinar)
	var res60 := _simular_pinar(1.0 / 60.0)
	var res30 := _simular_pinar(1.0 / 30.0)
	var res120 := _simular_pinar(1.0 / 120.0)
	if res60 != res30 or res60 != res120:
		_fallo("simulacion anatomica no determinista entre 30/60/120 Hz: %s / %s / %s" % [str(res30), str(res60), str(res120)])
		return
	if res60.decapitaciones == 0 or res60.amputaciones_ext == 0 or res60.arrastres == 0 or res60.cojeos == 0:
		_fallo("faltan eventos anatomicos reales en El Pinar: %s" % str(res60))
		return

	print("OK anatomia: %d decapitaciones · %d amputaciones extremidad · %d cojeos · %d arrastres · determinismo 30/60/120 Hz" % [
		res60.decapitaciones, res60.amputaciones_ext, res60.cojeos, res60.arrastres])
	quit(0)

func _simular_pinar(dt: float) -> Dictionary:
	var config = Catalogo.cargar("expedicion_pinar")
	var r = Reloj.new(config, 19026)
	var sim = r.partida
	sim.reclutar()
	var dec := 0
	var amp := 0
	var coj := 0
	var arr := 0
	var pasos_total := int(round(40.0 / dt))
	for _i in pasos_total:
		if not sim.en_marcha():
			break
		r.actualizar(dt)
		for e in sim.extraer_eventos():
			if e.tipo == "impacto" and e.get("amputado", false):
				if e.parte == Anatomia.CABEZA:
					dec += 1
				else:
					amp += 1
				if Anatomia.cojea(e.get("faltan", 0)):
					coj += 1
				if Anatomia.arrastra(e.get("faltan", 0)):
					arr += 1
	var est: Dictionary = sim.instantanea()
	return {"decapitaciones": dec, "amputaciones_ext": amp, "cojeos": coj, "arrastres": arr, "paso": est.paso, "bajas": est.bajas}

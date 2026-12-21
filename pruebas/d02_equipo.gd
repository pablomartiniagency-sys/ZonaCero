extends SceneTree
## Prueba automatizada D02 · Equipo (7 piezas + combo), núcleo y habilidades por clase,
## aspecto definitivo, cambio gratuito de especialización (Ráfaga / Perforante / Napalm)
## conservando inversiones, aplicación exclusiva de la rama activa y proyectiles en vuelo inmutables.

const Eq := preload("res://datos/equipo.gd")
const Arma := preload("res://simulacion/armamento.gd")
const Galeria := preload("res://simulacion/galeria.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("D02 FALLO: " + msg)

func _comprar_todas_piezas(a: Arma, clase: String) -> int:
	var gastado := 0
	for p in Eq.PIEZAS:
		var r := a.comprar_pieza(clase, p, 1000000, 12)
		verificar(r.ok, "Debe poder comprar pieza %s de %s en orden" % [p, clase])
		gastado += int(r.coste)
	return gastado

func _init() -> void:
	var a := Arma.new()

	# 1. Validar catálogo de las 6 clases: 7 piezas, +350% exacto, 3 ramas de atributos, arma y aspecto definitivo
	verificar(Eq.CLASES.size() == 6, "Deben existir exactamente 6 clases")
	var aspectos := {}
	for c in Eq.CLASES:
		verificar(Eq.suma_dano_equipo(c) == 350, "Suma de daño de Equipo debe ser +350%% en %s (es %d)" % [c, Eq.suma_dano_equipo(c)])
		verificar(Eq.RAMAS_ATRIBUTOS[c].size() == 3, "3 ramas de atributos en %s" % c)
		verificar(not str(Eq.ASPECTO_DEFINITIVO[c]).is_empty(), "Aspecto definitivo definido en %s" % c)
		aspectos[Eq.ASPECTO_DEFINITIVO[c]] = true
		verificar(Eq.ARMA_HABILIDAD.has(c), "Arma desbloqueada por habilidad en %s" % c)
	verificar(aspectos.size() == 6, "Cada clase tiene un aspecto definitivo distinto")

	# 2. Validar coste inicial del Voluntario (arma1 3 + armadura 3 + punteria 2 = 8 monedas)
	var coste_trio := Eq.coste_pieza("voluntario", "arma1") + Eq.coste_pieza("voluntario", "armadura") + Eq.coste_pieza("voluntario", "punteria")
	verificar(coste_trio == 8, "Trío inicial Voluntario debe costar 8 monedas (cuesta %d)" % coste_trio)

	# 3. Validar requisitos propios por clase (GUIA_DEL_JUEGO.md §5)
	# Exploradora: cadencia tras arma1
	verificar(not a.puede_comprar_pieza("exploradora", "cadencia", 1000, 12), "Exploradora cadencia bloqueada sin arma1")
	verificar(a.comprar_pieza("exploradora", "arma1", 1000, 12).ok, "Exploradora compra arma1")
	verificar(a.puede_comprar_pieza("exploradora", "cadencia", 1000, 12), "Exploradora abre cadencia tras arma1")
	# Soldado: cadencia tras armadura
	verificar(not a.puede_comprar_pieza("soldado", "cadencia", 1000, 12), "Soldado cadencia bloqueada sin armadura")
	verificar(a.comprar_pieza("soldado", "armadura", 1000, 12).ok, "Soldado compra armadura")
	verificar(a.puede_comprar_pieza("soldado", "cadencia", 1000, 12), "Soldado abre cadencia tras armadura")
	# Cazador: dispersion accesible sin punteria (solo arma1)
	verificar(a.comprar_pieza("cazador", "arma1", 1000, 12).ok, "Cazador compra arma1")
	verificar(a.puede_comprar_pieza("cazador", "dispersion", 1000, 12), "Cazador abre dispersion sin punteria")

	# 4. Validar desbloqueo de arma por habilidades y aspecto definitivo propio
	var b := Arma.new()
	for c in Eq.CLASES:
		verificar(not b.arma_desbloqueada(c), "Arma avanzada bloqueada inicialmente en %s" % c)
		verificar(not b.puede_comprar_habilidad(c, "arma_hab", 5), "arma_hab exige r0_base en %s" % c)
		verificar(b.comprar_habilidad(c, "r0_base", 5).ok, "Compra r0_base en %s" % c)
		var res_a := b.comprar_habilidad(c, "arma_hab", 4)
		verificar(res_a.ok and res_a.arma_nueva, "arma_hab desbloquea el arma avanzada en %s" % c)
		verificar(b.arma_desbloqueada(c) and b.etapa_arma(c) >= 1, "etapa_arma refleja arma por habilidad en %s" % c)
		verificar(not b.aspecto_definitivo(c), "Aspecto definitivo aún inactivo con 0 maestrías en %s" % c)
		verificar(b.comprar_habilidad(c, "r0_maest", 3).ok, "Compra maestría 0 en %s" % c)
		verificar(b.comprar_habilidad(c, "r1_base", 2).ok, "Compra rama 1 base en %s" % c)
		verificar(b.comprar_habilidad(c, "r1_maest", 1).ok, "Compra maestría 1 en %s" % c)
		verificar(b.aspecto_definitivo(c), "Dos maestrías activan aspecto definitivo %s en %s" % [b.nombre_aspecto_definitivo(c), c])

	# 5. Validar las 6 combinaciones de dos piezas en cualquier orden y vehículos de Francotiradora/Comando
	var csim := Arma.new()
	for c in Eq.CLASES:
		verificar(not csim.combo_activo(c), "Combo inactivo al empezar en %s" % c)
		_comprar_todas_piezas(csim, c)
		verificar(csim.completo(c), "7 piezas completas en %s" % c)
		verificar(csim.combo_activo(c), "Combo activo gratis en %s" % c)
	verificar(csim.tiene_vehiculo("francotiradora") and csim.vehiculo_infernal("francotiradora"), "Francotiradora helicóptero + Infernal")
	verificar(csim.tiene_vehiculo("comando") and csim.vehiculo_infernal("comando"), "Comando tanque + Infernal")
	verificar(not csim.tiene_vehiculo("voluntario"), "Voluntario no lleva vehículo")

	# 6. Validar especializaciones: solo tras 7 piezas, remate exige ambas vías,
	#    cambio gratuito conserva inversiones y aplica ÚNICAMENTE la rama activa
	var esp := Arma.new()
	verificar(not esp.elegir_rama("voluntario", "napalm"), "Sin 7 piezas no se elige especialización")
	_comprar_todas_piezas(esp, "voluntario")
	verificar(esp.elegir_rama("voluntario", "napalm"), "Puede elegir Napalm al completar 7 piezas")
	verificar(not esp.puede_comprar_especialidad("voluntario", "remate", 99999), "Remate bloqueado sin inicio/vías")
	verificar(esp.comprar_especialidad("voluntario", "inicio", 99999).ok, "Compra Napalm inicio")
	verificar(esp.comprar_especialidad("voluntario", "via_a", 99999).ok, "Compra Napalm via_a")
	verificar(not esp.puede_comprar_especialidad("voluntario", "remate", 99999), "Remate exige ambas vías")
	verificar(esp.comprar_especialidad("voluntario", "via_b", 99999).ok, "Compra Napalm via_b")
	verificar(esp.comprar_especialidad("voluntario", "remate", 99999).ok, "Compra Napalm remate")

	var perf_napalm := esp.perfil_disparo("voluntario", {})
	# Cambiar GRATIS a Perforante e invertir en Perforante
	verificar(esp.elegir_rama("voluntario", "perforante"), "Cambio gratuito a Perforante")
	verificar(esp.espec["voluntario"]["napalm"].size() == 4, "Napalm conserva sus 4 compras tras cambiar")
	verificar(esp.comprar_especialidad("voluntario", "inicio", 99999).ok, "Compra Perforante inicio")
	verificar(esp.comprar_especialidad("voluntario", "via_a", 99999).ok, "Compra Perforante via_a")
	var perf_perforante := esp.perfil_disparo("voluntario", {})

	# Verificar que Perforante NO suma el fuego de Napalm (solo el base de la pieza quemadura = 4, no 4+23=27)
	verificar(perf_napalm.fuego_dano > perf_perforante.fuego_dano, "Napalm activa tiene más fuego que Perforante (%d vs %d)" % [perf_napalm.fuego_dano, perf_perforante.fuego_dano])
	verificar(perf_perforante.perforacion > perf_napalm.perforacion, "Perforante activa tiene más perforación que Napalm (%d vs %d)" % [perf_perforante.perforacion, perf_napalm.perforacion])
	# Volver gratis a Napalm y comprobar que recupera exactamente su perfil sin pagar otra vez
	verificar(esp.elegir_rama("voluntario", "napalm"), "Vuelta gratuita a Napalm")
	var perf_napalm_2 := esp.perfil_disparo("voluntario", {})
	verificar(perf_napalm_2.fuego_dano == perf_napalm.fuego_dano and perf_napalm_2.dano == perf_napalm.dano and perf_napalm_2.perforacion == perf_napalm.perforacion,
		"Al volver a Napalm recupera el mismo perfil exacto")

	# 7. PRUEBA CRÍTICA: Proyectiles en vuelo inmutables al cambiar de rama en pleno vuelo
	var sim := Galeria.new(0, esp, {})
	# Asegurar Napalm activa en el primer disparo (paso 30)
	esp.elegir_rama("voluntario", "napalm")
	for _i in 30:
		sim.avanzar()
	verificar(sim.vuelos.size() == 1, "Debe haber 1 proyectil Napalm en vuelo en paso 30 (hay %d)" % sim.vuelos.size())
	var tiro1: Dictionary = sim.vuelos[0]
	verificar(tiro1.rama == "napalm" and int(tiro1.fuego_dano) == perf_napalm.fuego_dano, "Tiro 1 congela rama Napalm")
	# Cambiar rama a Perforante MIENTRAS tiro1 sigue en vuelo
	esp.elegir_rama("voluntario", "perforante")
	verificar(tiro1.rama == "napalm" and int(tiro1.fuego_dano) == perf_napalm.fuego_dano, "Cambiar rama no muta el proyectil ya disparado")
	# Avanzar hasta que impacte tiro1 y se dispare + impacte tiro2 (Perforante)
	for _i in 90:
		sim.avanzar()
	verificar(int(sim.impactos_por_rama["napalm"]) >= 1, "El proyectil 1 impactó como Napalm")
	verificar(int(sim.impactos_por_rama["perforante"]) >= 1, "El proyectil 2 impactó como Perforante")
	verificar(sim.dano_fuego > 0, "La quemadura de Napalm causó daño en el tiempo")
	verificar(sim.perforaciones > 0, "El proyectil Perforante atravesó objetivos adicionales")

	# 8. Determinismo a 30 / 60 / 120 Hz con cambio de rama en el mismo paso lógico
	var firmas := []
	for hz in [30, 60, 120]:
		var ea := Arma.new()
		_comprar_todas_piezas(ea, "voluntario")
		ea.elegir_rama("voluntario", "napalm")
		ea.comprar_especialidad("voluntario", "inicio", 99999)
		ea.elegir_rama("voluntario", "perforante")
		ea.comprar_especialidad("voluntario", "inicio", 99999)
		ea.elegir_rama("voluntario", "napalm")
		var gs := Galeria.new(0, ea, {})
		var residuo := 0.0
		var dt := 1.0 / float(hz)
		for _f in 5 * hz:
			residuo += dt * 60.0
			while residuo >= 1.0 - 1e-8:
				residuo -= 1.0
				if gs.paso == 31:
					ea.elegir_rama("voluntario", "perforante")
				gs.avanzar()
		firmas.append([gs.paso, gs.dano, gs.dano_fuego, gs.perforaciones, gs.bajas, gs.impactos_por_rama["napalm"], gs.impactos_por_rama["perforante"]])
	verificar(firmas[0] == firmas[1] and firmas[0] == firmas[2], "Determinismo 30/60/120 Hz con cambio de rama en vuelo: %s" % str(firmas))

	# 9. Persistencia (guardar / cargar + rechazo de datos inválidos)
	var snap := esp.guardar()
	var esp2 := Arma.new()
	verificar(esp2.cargar(snap), "Carga válida de Armamento")
	verificar(esp2.guardar() == snap, "Doble carga idéntica sin alteraciones")
	# Rechazar pieza sin requisito previo
	var malo: Dictionary = snap.duplicate(true)
	malo.piezas["exploradora"] = ["arma2"]
	verificar(not esp2.cargar(malo), "Debe rechazar pieza sin requisito previo")
	# Rechazar rama activa sin completar las 7 piezas
	var malo2: Dictionary = Arma.new().guardar()
	malo2.rama_activa["voluntario"] = "napalm"
	verificar(not esp2.cargar(malo2), "Debe rechazar especialización sin completar las 7 piezas")

	print("Prueba D02 · %d fallos · 6 clases · +350%% · proyectiles en vuelo OK · 30/60/120 Hz %s" % [errores, str(firmas[0])])
	quit(0 if errores == 0 else 1)

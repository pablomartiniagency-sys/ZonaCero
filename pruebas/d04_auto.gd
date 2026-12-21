extends SceneTree
## Prueba automatizada D04 · Automatización exclusiva con monedas, respeto de pausas
## y paneles, saldo insuficiente, cambio de rama cancelando encargos sin cobrar,
## protección de doble clic y ocultación estricta de clases desconocidas en todas las vistas.

const Eq := preload("res://datos/equipo.gd")
const Arma := preload("res://simulacion/armamento.gd")
const Maestria := preload("res://simulacion/maestria.gd")
const Desc := preload("res://simulacion/descubrimiento.gd")
const Auto := preload("res://simulacion/automatizacion.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("D04 FALLO: " + msg)

func _init() -> void:
	var arm := Arma.new()
	var m := Maestria.new()
	var d := Desc.new()
	var auto := Auto.new()

	# Dar 10 componentes, 10 méritos y 6 puntos de obra para verificar que la automatización JAMÁS los toca
	for z in range(1, 7):
		m.registrar_liberacion(z)
	var comp_ini := m.componentes_disponibles(d.componentes_gastados())
	var mer_ini := m.meritos_disponibles()
	var obras_ini := m.puntos_obras_disponibles()
	var habs_ini: Array = arm.habilidades["voluntario"].duplicate()

	# 1. Ocultación inicial: solo Voluntario conocido; las otras 5 ocultas en barra, Clases, Habilidades, Análisis, Tienda y vista previa
	verificar(d.conocidas == ["voluntario"], "Solo Voluntario empieza descubierto")
	var barra := d.vista_barra_reclutar(12)
	verificar(barra.size() == 1 and barra[0].clase == "voluntario", "Barra de reclutar solo muestra clases conocidas")
	var panel_c := d.vista_panel_clases()
	verificar(panel_c.size() == 6 and not panel_c[0].oculta and panel_c[1].oculta and panel_c[1].candado and panel_c[1].descubrible and int(panel_c[1].coste_componentes) == 1,
		"Panel Clases muestra candado + coste + ronda para la siguiente y oculta identidad")
	verificar(not panel_c[1].has("nombre") and not panel_c[1].has("clase"), "Clase desconocida jamás filtra nombre ni id en panel Clases")
	verificar(panel_c[2].oculta and not panel_c[2].descubrible, "Clases posteriores permanecen bloqueadas")
	var v_hab := d.vista_habilidades(1, m)
	verificar(v_hab.size() == 1 and v_hab[0].clase == "voluntario", "Habilidades solo lista clases conocidas")
	verificar(not v_hab[0].veterania[0].niveles[0].oculta and v_hab[0].veterania[0].niveles[1].oculta and int(v_hab[0].veterania[0].niveles[1].ronda_descubrimiento) == 3,
		"Veteranía futura en Habilidades oculta nombre y muestra solo ronda")
	var v_an := d.vista_analisis({"voluntario": 120, "exploradora": 999, "comando": 500})
	verificar(v_an.keys() == ["voluntario"], "Análisis filtra todas las clases desconocidas")
	var v_ti := d.vista_tienda(m)
	verificar(v_ti.clases_visibles == ["voluntario"] and v_ti.siguiente_clase_oculta, "Tienda solo referencia clases conocidas")
	verificar(d.vista_previa("exploradora").is_empty() and not d.vista_previa("voluntario").is_empty(), "Vista previa bloqueada para clases desconocidas")
	verificar(not auto.fijar_auto_reclutar("exploradora", true, d), "Automatización rechaza clases desconocidas")

	# 2. Saldo insuficiente: no gasta ni deja saldo negativo
	verificar(auto.fijar_auto_reclutar("voluntario", true, d), "Activa auto-reclutamiento del Voluntario")
	verificar(auto.encargar_pieza("voluntario", "arma1", d, arm), "Encarga Carabina (3 monedas)")
	var estado := {"monedas": 2, "ronda": 1, "paso": 10, "reclutas": {"voluntario": 0}, "en_descanso": false}
	var r0 := auto.procesar(estado, arm, d)
	verificar(r0.compras == 0 and int(estado.monedas) == 2 and int(estado.reclutas["voluntario"]) == 0, "Saldo insuficiente no realiza compras")

	# 3. Pausas (manual y al abrir Clases / Habilidades): detienen la automatización y restauran estado previo
	estado.monedas = 500
	auto.abrir_panel("clases")
	verificar(auto.pausado(), "Abrir Clases pausa la automatización")
	var r_p1 := auto.procesar(estado, arm, d)
	verificar(r_p1.compras == 0 and int(estado.monedas) == 500, "Con Clases abierto no se gasta nada")
	auto.cerrar_panel()
	verificar(not auto.pausado(), "Cerrar Clases restaura estado previo (no pausado)")
	auto.alternar_pausa_manual()
	auto.abrir_panel("habilidades")
	auto.cerrar_panel()
	verificar(auto.pausado(), "Cerrar Habilidades conserva la pausa manual previa")
	var r_p2 := auto.procesar(estado, arm, d)
	verificar(r_p2.compras == 0 and int(estado.monedas) == 500, "Pausa manual conservada impide compras automáticas")
	auto.alternar_pausa_manual()

	# 4. Ejecución automática: gasta SOLO monedas y JAMÁS componentes, méritos, habilidades ni obras
	var r_ok := auto.procesar(estado, arm, d)
	verificar(r_ok.compras == 2 and "arma1" in arm.compradas("voluntario") and int(estado.reclutas["voluntario"]) == 1,
		"Automatización compra encargo (3 m) y recluta Voluntario (25 m)")
	verificar(int(estado.monedas) == 500 - 3 - 25, "Saldo exacto tras compras automáticas")
	verificar(m.componentes_disponibles(d.componentes_gastados()) == comp_ini, "Componentes INTACTOS tras automatización")
	verificar(m.meritos_disponibles() == mer_ini, "Méritos INTACTOS tras automatización")
	verificar(m.puntos_obras_disponibles() == obras_ini and m.obras_base.is_empty(), "Obras de Base INTACTAS tras automatización")
	verificar(arm.habilidades["voluntario"] == habs_ini, "Habilidades de clase INTACTAS tras automatización")
	verificar(d.conocidas == ["voluntario"], "Automatización jamás descubre clases")

	# 5. Descubrimiento manual de Exploradora + protección contra doble clic
	var monedas_antes_desc: int = int(estado.monedas)
	var desc_r := d.descubrir_siguiente(m.componentes_disponibles(d.componentes_gastados()), 100)
	verificar(desc_r.ok and desc_r.clase == "exploradora" and desc_r.coste_componentes == 1, "Descubrimiento manual de Exploradora por 1 componente")
	verificar(int(estado.monedas) == monedas_antes_desc, "Descubrir jamás toca monedas")
	verificar(auto.fijar_auto_reclutar("exploradora", true, d), "Ahora Exploradora es conocida")
	estado.paso = 105 # Doble clic dentro de la ventana de protección (5 pasos después)
	auto.fijar_auto_reclutar("voluntario", false, d)
	var r_dc := auto.procesar(estado, arm, d)
	verificar(r_dc.compras == 0 and int(estado.reclutas.get("exploradora", 0)) == 0, "Protección doble clic impide gastar monedas al revelar")
	estado.paso = 120 # Pasada la ventana de protección, ya puede reclutarse con monedas (160)
	var r_post := auto.procesar(estado, arm, d)
	verificar(r_post.compras == 1 and int(estado.reclutas.get("exploradora", 0)) == 1 and int(estado.monedas) == monedas_antes_desc - 160,
		"Tras ventana de doble clic, recluta Exploradora por 160 monedas")

	# 6. Cambio de rama de especialización: conserva pagado y cancela encargos sin cobrar de la rama anterior
	for pz in Eq.PIEZAS:
		if pz not in arm.compradas("voluntario"):
			arm.comprar_pieza("voluntario", pz, 999999, 12)
	verificar(arm.elegir_rama("voluntario", "napalm"), "Activa Napalm")
	verificar(arm.comprar_especialidad("voluntario", "inicio", 999999).ok, "Compra inicio de Napalm")
	verificar(auto.encargar_especialidad("voluntario", "napalm", "via_a", d, arm), "Encarga via_a de Napalm sin cobrar")
	verificar(auto.encargos.size() == 1, "1 encargo avanzado pendiente")
	verificar(arm.elegir_rama("voluntario", "perforante"), "Cambia gratis a Perforante")
	var cancelados := auto.al_cambiar_rama("voluntario", "perforante")
	verificar(cancelados == 1 and auto.encargos.is_empty(), "Cambio de rama cancela encargo sin cobrar de Napalm")
	verificar("inicio" in arm.espec["voluntario"]["napalm"], "La compra ya pagada de Napalm se conserva")

	# 7. Persistencia (guardar / cargar) con rechazo de descubrimientos fuera de orden
	var snap_d := d.guardar()
	var d2 := Desc.new()
	verificar(d2.cargar(snap_d) and d2.conocidas == ["voluntario", "exploradora"], "Carga válida de descubrimiento")
	verificar(not d2.cargar({"conocidas": ["voluntario", "comando"]}), "Rechaza salto de orden en descubrimiento")
	var snap_a := auto.guardar()
	var auto2 := Auto.new()
	verificar(auto2.cargar(snap_a, arm, d2) and auto2.guardar() == snap_a, "Carga válida de automatización")

	print("Prueba D04 · %d fallos · 0 componentes auto-gastados · pausas OK · doble clic OK · ocultación total OK" % errores)
	quit(0 if errores == 0 else 1)

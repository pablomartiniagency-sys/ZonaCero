extends SceneTree
## Prueba automatizada D03 · Veteranía (72 mejoras), Tecnología (43 mejoras),
## 4 Doctrinas con cambio gratuito, árbol de obras (base.gd) y persistencia idempotente.

const Vet := preload("res://datos/veterania.gd")
const Tec := preload("res://datos/tecnologia.gd")
const BaseObras := preload("res://datos/base.gd")
const Maestria := preload("res://simulacion/maestria.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("D03 FALLO: " + msg)

func _init() -> void:
	# 1. Contrastar recuentos exactos con GUIA_DEL_JUEGO.md
	verificar(Vet.total_mejoras() == 72, "Veteranía debe tener 72 mejoras exactas (tiene %d)" % Vet.total_mejoras())
	verificar(Tec.total_mejoras() == 43, "Tecnología debe tener 43 mejoras exactas (tiene %d)" % Tec.total_mejoras())
	verificar(Tec.nodos_de_rama("base").size() == 19, "Base debe tener 19 mejoras (12 rango + 7 proyectos)")
	for r in ["sanidad", "balistica", "logistica", "tacticas"]:
		verificar(Tec.nodos_de_rama(r).size() == 6, "Rama %s debe tener 6 mejoras" % r)
		verificar(Tec.coste_rama(r) == 10, "Rama %s debe costar exactamente 10 componentes (cuesta %d)" % [r, Tec.coste_rama(r)])

	# 2. Méritos, liberación única y bloqueo de descubrimiento por ronda
	var m := Maestria.new()
	verificar(m.registrar_liberacion(1), "Primera liberación de zona 1")
	verificar(not m.registrar_liberacion(1), "Liberación duplicada debe ignorarse")
	verificar(m.meritos_totales() == 2, "Primera liberación otorga 2 méritos")
	verificar(m.componentes_totales() == 1, "Primera liberación otorga 1 componente")

	# Nivel 1 de Voluntario/Rescate abre en ronda 1 (coste 1); nivel 2 abre en ronda 3 (coste 2)
	verificar(m.puede_comprar_veterania("voluntario", "rescate", 1, true), "Nivel 1 Voluntario disponible en ronda 1")
	verificar(not m.puede_comprar_veterania("voluntario", "rescate", 1, false), "Clase desconocida no puede comprar Veteranía")
	verificar(m.comprar_veterania("voluntario", "rescate", 1, true).ok, "Compra nivel 1 Rescate")
	verificar(m.meritos_disponibles() == 1, "Queda 1 mérito tras gastar 1")
	verificar(m.registrar_derrota(2, "exp_01"), "Derrota registrada en exp_01")
	verificar(not m.registrar_derrota(2, "exp_01"), "Misma derrota no se duplica")
	verificar(m.meritos_totales() == 5 and m.meritos_disponibles() == 4, "Derrota suma +3 méritos")
	# En ronda 2 el nivel 2 de Voluntario (ronda 3) sigue oculto/bloqueado
	verificar(not m.puede_comprar_veterania("voluntario", "rescate", 2, true), "Nivel 2 bloqueado antes de ronda 3")
	verificar(m.puede_comprar_veterania("voluntario", "rescate", 3, true), "Nivel 2 abierto al llegar a ronda 3")
	verificar(m.comprar_veterania("voluntario", "rescate", 3, true).ok, "Compra nivel 2 Rescate (2 méritos)")
	verificar(m.meritos_disponibles() == 2, "Quedan 2 méritos tras coste 1+2=3")

	# Efectos de pelotón de Veteranía se aplican UNA SOLA VEZ aunque haya varios reclutas de la misma clase
	var bono_1 := m.bonos_combate(["voluntario"], 3, false)
	var bono_3 := m.bonos_combate(["voluntario", "voluntario", "voluntario"], 3, false)
	verificar(bono_1 == bono_3 and bono_1.pv_pct == 14 and bono_1.muro_pv == 5, "Veteranía se aplica una sola vez por clase desplegada")

	# 3. Tecnología (ramas por zona liberada sin exigir completar Base) + Doctrinas (1 activa, cambio gratis)
	verificar(not m.rama_tecnologia_abierta("sanidad"), "Sanidad cerrada antes de superar zona 2")
	for z in range(2, 13):
		verificar(m.registrar_liberacion(z), "Liberar zona %d" % z)
	verificar(m.componentes_totales() == 19 + 2, "12 zonas (19) + 2 de derrota = 21 componentes")
	# Añadir componentes post-campaña para investigar dos doctrinas completas (20 comp)
	for k in 6:
		verificar(m.registrar_jefe_postcampana(true, "jefe_%d" % k), "Jefe regional postcampaña +4 comp")
	verificar(m.rama_tecnologia_abierta("sanidad") and m.rama_tecnologia_abierta("balistica") and m.rama_tecnologia_abierta("logistica") and m.rama_tecnologia_abierta("tacticas"),
		"Todas las ramas abiertas al llegar a zona 12 sin obligar a completar Base")

	# Investigar toda Sanidad (sin tocar Base) -> Evacuación se equipa automáticamente por ser la 1.ª
	for id in ["san_entrada", "san_a1", "san_a2", "san_b1", "san_b2"]:
		verificar(m.investigar(id).ok, "Investigar %s" % id)
	var r_ev := m.investigar("evacuacion")
	verificar(r_ev.ok and r_ev.doctrina_equipada and m.doctrina_activa == "evacuacion", "Primera doctrina se equipa automáticamente")

	# Investigar toda Balística -> Caza mayor pasa a reserva (no reemplaza a Evacuación)
	for id in ["bal_entrada", "bal_a1", "bal_a2", "bal_b1", "bal_b2"]:
		verificar(m.investigar(id).ok, "Investigar %s" % id)
	var r_cm := m.investigar("caza_mayor")
	verificar(r_cm.ok and not r_cm.doctrina_equipada and m.doctrina_activa == "evacuacion", "Segunda doctrina va a reserva")
	verificar(m.doctrinas_investigadas().size() == 2, "Dos doctrinas disponibles")

	# Verificar ronda mínima de Evacuación (ronda 6) y cambio gratuito a Caza mayor (ronda 8)
	var b_r5 := m.bonos_combate(["voluntario"], 5, true)
	var b_r6 := m.bonos_combate(["voluntario"], 6, true)
	verificar(b_r5.contraataque_red_pct == 0 and b_r6.contraataque_red_pct == 30, "Evacuación solo activa desde ronda 6")
	var comp_antes := m.componentes_disponibles()
	verificar(m.elegir_doctrina("caza_mayor"), "Cambio gratuito a Caza mayor")
	verificar(m.componentes_disponibles() == comp_antes, "Cambiar doctrina no cuesta componentes")
	var b_duelo := m.bonos_combate(["voluntario"], 8, true)
	var b_normal := m.bonos_combate(["voluntario"], 8, false)
	verificar(b_duelo.dano_pct == b_normal.dano_pct + 25 and b_duelo.contraataque_red_pct == 0,
		"Solo se aplica la doctrina activa (Caza mayor +25%% solo en duelo)")

	# 4. Integración del árbol de obras (base.gd) y puntos de rango
	verificar(m.investigar("base_01").ok and m.investigar("base_02").ok, "Niveles de Base 1 y 2")
	verificar(m.puntos_rango() == 4 + 2, "Puntos de rango = 4 medallas + 2 niveles de Base = 6")
	verificar(m.construir_obra("estacas").ok and m.construir_obra("taller").ok and m.construir_obra("almacen").ok, "Construir obras de Base")
	var b_obras := m.bonos_combate(["voluntario"], 8, false)
	verificar(b_obras.reparacion == 12 and b_obras.capital_extra == 5, "Efectos de Taller y Almacén integrados")

	# 5. Victoria final (+6 méritos una sola vez) + doble carga idéntica + rechazo de corrupción
	verificar(m.registrar_victoria_final("camp_01"), "Victoria final registrada")
	verificar(not m.registrar_victoria_final("camp_01"), "Victoria final no se duplica")
	var snap := m.guardar()
	var m2 := Maestria.new()
	verificar(m2.cargar(snap), "Primera carga válida")
	var m3 := Maestria.new()
	verificar(m3.cargar(m2.guardar()), "Segunda carga consecutiva válida")
	verificar(m3.guardar() == snap, "Dos cargas consecutivas sin duplicación ni pérdida")

	# Rechazar tecnología sin requisito previo
	var malo: Dictionary = snap.duplicate(true)
	malo.tecnologias = ["evacuacion"]
	verificar(not m3.cargar(malo), "Debe rechazar doctrina sin requisitos previos")
	# Rechazar gasto de méritos por encima del saldo
	var malo2: Dictionary = Maestria.new().guardar()
	malo2.veterania["voluntario"]["rescate"] = 4
	verificar(not m3.cargar(malo2), "Debe rechazar Veteranía con saldo negativo de méritos")

	print("Prueba D03 · %d fallos · 72 Veteranía · 43 Tecnología · 4 Doctrinas · 6 Obras · Rango %d" % [errores, m.puntos_rango()])
	quit(0 if errores == 0 else 1)

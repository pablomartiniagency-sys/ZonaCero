extends RefCounted
## Mejoras físicas del Campamento (Caja de herramientas) y Doctrinas tácticas (Ingeniero).
## Regla clara: el Campamento y las Doctrinas se mejoran EXCLUSIVAMENTE con COMPONENTES
## (nunca con Veteranía; la veteranía y evolución de clases se suben en partida con H).

const OBRAS_ORDEN := ["estacas_camp", "taller_camp", "almacen_camp", "era_puesto", "era_operaciones", "era_mando"]

const OBRAS := {
	"estacas_camp": {
		"nombre": "Estacas de Frente",
		"coste": 1,
		"req": [],
		"era_otorga": -1,
		"desc": "+6 PV de resistencia a todos los tramos de barricada.",
		"efecto": {"muro_pv": 6},
	},
	"taller_camp": {
		"nombre": "Taller de Campamento",
		"coste": 1,
		"req": [],
		"era_otorga": -1,
		"desc": "Reparar barricada cura +12 PV por tramo (en vez de 8) y cuesta 12 m.",
		"efecto": {"reparar_extra": 4, "reparar_desc": 3},
	},
	"almacen_camp": {
		"nombre": "Almacén de Suministros",
		"coste": 1,
		"req": [],
		"era_otorga": -1,
		"desc": "+20 monedas iniciales al salir a cualquier expedición.",
		"efecto": {"monedas_ini": 20},
	},
	"era_puesto": {
		"nombre": "Era · Puesto Avanzado",
		"coste": 2,
		"req": [],
		"era_otorga": 1,
		"desc": "Evoluciona el Campamento a Puesto avanzado (70 PV/tramo).",
		"efecto": {"era": 1},
	},
	"era_operaciones": {
		"nombre": "Era · Operaciones",
		"coste": 3,
		"req": ["era_puesto"],
		"era_otorga": 2,
		"desc": "Evoluciona el Campamento a Centro de Operaciones (100 PV/tramo).",
		"efecto": {"era": 2},
	},
	"era_mando": {
		"nombre": "Era · Cuartel de Mando",
		"coste": 4,
		"req": ["era_operaciones"],
		"era_otorga": 3,
		"desc": "Evoluciona a Cuartel de Mando (140 PV/tramo +1 reparación).",
		"efecto": {"era": 3, "reparar_usos": 1},
	},
}

const DOCTRINAS_ORDEN := ["sanidad", "balistica", "logistica", "tacticas"]

const DOCTRINAS := {
	"sanidad": {
		"nombre": "Doctrina de Sanidad",
		"coste": 1,
		"color": Color("84e7bf"),
		"desc": "+20 % vida máxima al pelotón y cura +3 PV a todos cada 10 bajas.",
		"efecto": {"vida_pct": 20, "cura_10": 3},
	},
	"balistica": {
		"nombre": "Doctrina de Balística",
		"coste": 1,
		"color": Color("ffbf54"),
		"desc": "+15 % daño global y +1 perforación en cada 4.º disparo.",
		"efecto": {"dano_pct": 15, "perf_cada_4": 1},
	},
	"logistica": {
		"nombre": "Doctrina de Logística",
		"coste": 1,
		"color": Color("72dcff"),
		"desc": "+20 % monedas por bajas y habilita automatización eficiente.",
		"efecto": {"monedas_pct": 20},
	},
	"tacticas": {
		"nombre": "Doctrina de Tácticas",
		"coste": 1,
		"color": Color("d39bff"),
		"desc": "+25 % daño contra Blindados y Líderes, y -25 % daño de contraataques.",
		"efecto": {"blindado_pct": 25, "contraataque_red_pct": 25},
	},
}

var obras: Array[String] = []
var doctrinas: Array[String] = []
var doctrina_activa := ""

func reiniciar() -> void:
	obras.clear()
	doctrinas.clear()
	doctrina_activa = ""

func componentes_gastados() -> int:
	var s := 0
	for id in obras:
		if OBRAS.has(id): s += int(OBRAS[id].coste)
	for id in doctrinas:
		if DOCTRINAS.has(id): s += int(DOCTRINAS[id].coste)
	return s

func nivel_era() -> int:
	if "era_mando" in obras: return 3
	if "era_operaciones" in obras: return 2
	if "era_puesto" in obras: return 1
	return 0

func puede_construir_obra(id: String, comp_disp: int, era_actual: int = 0) -> Dictionary:
	if not OBRAS.has(id):
		return {"ok": false, "motivo": "Obra desconocida"}
	if id in obras:
		return {"ok": false, "motivo": "Construida ✓"}
	var info: Dictionary = OBRAS[id]
	var era_otorga: int = int(info.era_otorga)
	if era_otorga > 0 and era_actual >= era_otorga:
		return {"ok": false, "motivo": "Alcanzada por campaña ✓", "alcanzada": true}
	for req_id in info.req:
		if req_id not in obras:
			var req_era: int = int(OBRAS[req_id].era_otorga)
			if req_era > 0 and era_actual >= req_era:
				continue
			return {"ok": false, "motivo": "Construye antes: %s" % str(OBRAS[req_id].nombre)}
	var coste: int = int(info.coste)
	if comp_disp < coste:
		var falta := coste - comp_disp
		return {"ok": false, "motivo": ("Falta 1 Comp. (coste: %d)" % coste) if falta == 1 else ("Faltan %d Comp. (coste: %d)" % [falta, coste])}
	return {"ok": true, "motivo": "Construir · %d Comp." % coste, "coste": coste}

func construir_obra(id: String, comp_disp: int, era_actual: int = 0) -> Dictionary:
	var chk := puede_construir_obra(id, comp_disp, era_actual)
	if not bool(chk.ok):
		return chk
	obras.append(id)
	return chk

func puede_desbloquear_doctrina(id: String, comp_disp: int) -> Dictionary:
	if not DOCTRINAS.has(id):
		return {"ok": false, "motivo": "Doctrina desconocida"}
	if id in doctrinas:
		return {"ok": false, "motivo": "ACTIVA ★" if doctrina_activa == id else "Equipar gratis"}
	var coste: int = int(DOCTRINAS[id].coste)
	if comp_disp < coste:
		var falta := coste - comp_disp
		return {"ok": false, "motivo": "Falta 1 Comp." if falta == 1 else ("Faltan %d Comp." % falta)}
	return {"ok": true, "motivo": "Investigar · %d Comp." % coste, "coste": coste}

func desbloquear_doctrina(id: String, comp_disp: int) -> Dictionary:
	var chk := puede_desbloquear_doctrina(id, comp_disp)
	if not bool(chk.ok):
		return chk
	doctrinas.append(id)
	doctrina_activa = id
	return chk

func elegir_doctrina(id: String) -> bool:
	if id not in doctrinas:
		return false
	doctrina_activa = id
	return true

func bonos() -> Dictionary:
	var b := {
		"era": nivel_era(), "muro_pv": 0, "reparar_extra": 0, "reparar_desc": 0,
		"reparar_usos": 0, "monedas_ini": 0, "vida_pct": 0, "cura_10": 0,
		"dano_pct": 0, "perf_cada_4": 0, "monedas_pct": 0, "blindado_pct": 0,
		"contraataque_red_pct": 0,
	}
	for id in obras:
		if OBRAS.has(id):
			for k in OBRAS[id].efecto:
				if k != "era":
					b[k] = int(b.get(k, 0)) + int(OBRAS[id].efecto[k])
	if not doctrina_activa.is_empty() and DOCTRINAS.has(doctrina_activa):
		for k in DOCTRINAS[doctrina_activa].efecto:
			b[k] = int(b.get(k, 0)) + int(DOCTRINAS[doctrina_activa].efecto[k])
	return b

func guardar() -> Dictionary:
	return {"obras": obras.duplicate(), "doctrinas": doctrinas.duplicate(), "activa": doctrina_activa}

func cargar(datos: Variant) -> bool:
	if not datos is Dictionary:
		return false
	reiniciar()
	for o in datos.get("obras", []):
		var id := str(o)
		if OBRAS.has(id) and id not in obras:
			obras.append(id)
	for d in datos.get("doctrinas", []):
		var id := str(d)
		if DOCTRINAS.has(id) and id not in doctrinas:
			doctrinas.append(id)
	var act := str(datos.get("activa", ""))
	if act in doctrinas:
		doctrina_activa = act
	return true

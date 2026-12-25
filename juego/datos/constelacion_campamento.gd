extends RefCounted
## Gran Constelación de Estrellas del Campamento (29 estrellas · 4 cuadrantes · 6 puentes cruzados).
## Grafo no dirigido: cualquier estrella conectada a una estrella ya encendida se puede comprar,
## permitiendo rutas directas de riesgo o farmeo amplio cruzando por puentes transversales.

const COLORES_RAMA := {
	"centro": Color("ffe49a"),
	"fuego": Color("ff7b4a"),
	"muro": Color("72dcff"),
	"suministros": Color("ffca52"),
	"peloton": Color("7fe8b8"),
	"puente": Color("d39bff"),
	"omega": Color("fff4c2"),
}

const NOMBRES_RAMA := {
	"centro": "Núcleo",
	"fuego": "Fuego y Armamento",
	"muro": "Fortificación y Muro",
	"suministros": "Suministros y Farmeo",
	"peloton": "Pelotón y Táctica",
	"puente": "Puente de Sinergia",
	"omega": "Estrella Suprema",
}

## Posiciones en espacio libre centradas en (0, 0) para lienzo con pan y zoom.
const ESTRELLAS := {
	"E0": {
		"nombre": "La Hoguera",
		"rama": "centro",
		"pos": Vector2(0, 0),
		"meritos": 0,
		"componentes": 0,
		"mayor": true,
		"desc": "Origen de tu campamento. Desde aquí puedes abrir camino hacia cualquiera de los 4 cuadrantes.",
		"efecto": {},
	},

	# --- NORTE: FUEGO Y ARMAMENTO ---
	"N1": {
		"nombre": "Pólvora Seca",
		"rama": "fuego",
		"pos": Vector2(0, -135),
		"meritos": 1,
		"componentes": 0,
		"desc": "+8 % daño base a todas las clases.",
		"efecto": {"dano_pct": 8},
	},
	"N2A": {
		"nombre": "Cadencia Firme",
		"rama": "fuego",
		"pos": Vector2(-120, -245),
		"meritos": 2,
		"componentes": 0,
		"desc": "-6 % tiempo entre disparos de todo el pelotón.",
		"efecto": {"cadencia_pct": 6},
	},
	"N2B": {
		"nombre": "Calibre Pesado",
		"rama": "fuego",
		"pos": Vector2(120, -245),
		"meritos": 2,
		"componentes": 0,
		"desc": "+15 % daño contra Blindados y Líderes.",
		"efecto": {"blindado_pct": 15},
	},
	"N3": {
		"nombre": "Fuego Sostenido",
		"rama": "fuego",
		"pos": Vector2(0, -365),
		"meritos": 3,
		"componentes": 0,
		"desc": "+1 perforación en cada 4.º disparo de cualquier unidad.",
		"efecto": {"perf_cada_4": 1},
	},
	"N4": {
		"nombre": "Lluvia de Plomo",
		"rama": "fuego",
		"pos": Vector2(0, -490),
		"meritos": 4,
		"componentes": 1,
		"mayor": true,
		"desc": "+20 % daño global y +25 % daño de fuego/perforación.",
		"efecto": {"dano_pct": 20, "fuego_pct": 25},
	},

	# --- OESTE: FORTIFICACIÓN Y MURO ---
	"O1": {
		"nombre": "Tablas Clavadas",
		"rama": "muro",
		"pos": Vector2(-155, 0),
		"meritos": 1,
		"componentes": 0,
		"desc": "+15 % resistencia máxima en los 3 tramos de barricada.",
		"efecto": {"muro_pct": 15},
	},
	"O2A": {
		"nombre": "Refuerzo de Acero",
		"rama": "muro",
		"pos": Vector2(-285, -110),
		"meritos": 2,
		"componentes": 0,
		"desc": "Reduce en -1 el daño recibido por cada golpe en la barricada.",
		"efecto": {"muro_armadura": 1},
	},
	"O2B": {
		"nombre": "Parche Rápido",
		"rama": "muro",
		"pos": Vector2(-285, 110),
		"meritos": 2,
		"componentes": 0,
		"desc": "Reparar barricada cuesta -3 monedas (12 m) y cura +4 PV extra.",
		"efecto": {"reparar_desc": 3, "reparar_extra": 4},
	},
	"O3": {
		"nombre": "Muro Inquebrantable",
		"rama": "muro",
		"pos": Vector2(-430, 0),
		"meritos": 3,
		"componentes": 0,
		"desc": "+1 uso extra de Reparar por ronda (4/4) y +20 % eficacia a futuras defensas.",
		"efecto": {"reparar_usos": 1, "defensas_pct": 20},
	},
	"O4": {
		"nombre": "Bastión Cero",
		"rama": "muro",
		"pos": Vector2(-575, 0),
		"meritos": 4,
		"componentes": 1,
		"mayor": true,
		"desc": "Los tramos en pie regeneran 1 PV cada 8 s mientras no haya brecha.",
		"efecto": {"muro_regen": 1},
	},

	# --- ESTE: SUMINISTROS Y FARMEO ---
	"E1": {
		"nombre": "Bolsillos Hondos",
		"rama": "suministros",
		"pos": Vector2(155, 0),
		"meritos": 1,
		"componentes": 0,
		"desc": "+15 monedas iniciales al empezar cada expedición.",
		"efecto": {"monedas_ini": 15},
	},
	"E2A": {
		"nombre": "Botín de Horda",
		"rama": "suministros",
		"pos": Vector2(285, -110),
		"meritos": 2,
		"componentes": 0,
		"desc": "+20 % monedas por bajas de Corredores y Blindados.",
		"efecto": {"botin_especiales_pct": 20},
	},
	"E2B": {
		"nombre": "Rebusque Seguro",
		"rama": "suministros",
		"pos": Vector2(285, 110),
		"meritos": 2,
		"componentes": 0,
		"desc": "Al perder una ronda conservas el 25 % de tus monedas para el siguiente intento.",
		"efecto": {"rescate_monedas_pct": 25},
	},
	"E3": {
		"nombre": "Economía de Guerra",
		"rama": "suministros",
		"pos": Vector2(430, 0),
		"meritos": 3,
		"componentes": 0,
		"desc": "-12 % coste en monedas al reclutar unidades en la barra inferior.",
		"efecto": {"recluta_desc_pct": 12},
	},
	"E4": {
		"nombre": "Convoy Blindado",
		"rama": "suministros",
		"pos": Vector2(575, 0),
		"meritos": 4,
		"componentes": 1,
		"mayor": true,
		"desc": "+25 % premio de monedas al abatir al Líder y +1 mérito en primera victoria de zona.",
		"efecto": {"premio_lider_pct": 25, "merito_extra": 1},
	},

	# --- SUR: PELOTÓN Y TÁCTICA ---
	"S1": {
		"nombre": "Moral de Guardia",
		"rama": "peloton",
		"pos": Vector2(0, 135),
		"meritos": 1,
		"componentes": 0,
		"desc": "+15 % vida máxima a todas las unidades del pelotón.",
		"efecto": {"vida_pct": 15},
	},
	"S2A": {
		"nombre": "Disciplina Táctica",
		"rama": "peloton",
		"pos": Vector2(-120, 245),
		"meritos": 2,
		"componentes": 0,
		"desc": "+15 % XP ganada en combate para la mini-constelación de ronda (H).",
		"efecto": {"xp_pct": 15},
	},
	"S2B": {
		"nombre": "Entrenamiento Vivo",
		"rama": "peloton",
		"pos": Vector2(120, 245),
		"meritos": 2,
		"componentes": 0,
		"desc": "Empiezas cada ronda con +1 punto de habilidad táctica (H).",
		"efecto": {"puntos_ini": 1},
	},
	"S3": {
		"nombre": "Mando Coordinado",
		"rama": "peloton",
		"pos": Vector2(0, 365),
		"meritos": 3,
		"componentes": 0,
		"desc": "+5 % daño y vida por cada clase distinta desplegada en el frente.",
		"efecto": {"sinergia_clase_pct": 5},
	},
	"S4": {
		"nombre": "Legión del Alba",
		"rama": "peloton",
		"pos": Vector2(0, 490),
		"meritos": 4,
		"componentes": 1,
		"mayor": true,
		"desc": "-25 % daño de contraataques del Líder y aguantas un golpe mortal a 1 PV una vez por ronda.",
		"efecto": {"contraataque_red_pct": 25, "ultimo_aliento": 1},
	},

	# --- 6 PUENTES TRANSVERSALES (SINERGIAS CRUZADAS) ---
	"P1": {
		"nombre": "Defensa Activa",
		"rama": "puente",
		"pos": Vector2(-240, -235),
		"meritos": 2,
		"componentes": 0,
		"desc": "Puente Fuego ↔ Muro: mientras los 3 tramos sigan en pie, +10 % cadencia.",
		"efecto": {"cadencia_intacto_pct": 10},
	},
	"P2": {
		"nombre": "Munición Rentable",
		"rama": "puente",
		"pos": Vector2(240, -235),
		"meritos": 2,
		"componentes": 0,
		"desc": "Puente Fuego ↔ Suministros: cada 10 bajas genera +5 monedas extra.",
		"efecto": {"monedas_cada_10": 5},
	},
	"P3": {
		"nombre": "Mecánico de Campo",
		"rama": "puente",
		"pos": Vector2(-240, 235),
		"meritos": 2,
		"componentes": 0,
		"desc": "Puente Muro ↔ Pelotón: al reparar la barricada, las unidades vivas curan +4 PV.",
		"efecto": {"cura_al_reparar": 4},
	},
	"P4": {
		"nombre": "Recluta Veterano",
		"rama": "puente",
		"pos": Vector2(240, 235),
		"meritos": 2,
		"componentes": 0,
		"desc": "Puente Suministros ↔ Pelotón: cada unidad reclutada llega con +20 % vida extra.",
		"efecto": {"vida_recluta_pct": 20},
	},
	"P5": {
		"nombre": "Asedio Implacable",
		"rama": "puente",
		"pos": Vector2(-345, -340),
		"meritos": 3,
		"componentes": 0,
		"desc": "Puente exterior Fuego ↔ Muro: al caer una brecha, +25 % daño durante 6 s.",
		"efecto": {"furia_brecha_pct": 25},
	},
	"P6": {
		"nombre": "Maquinaria Total",
		"rama": "puente",
		"pos": Vector2(345, 340),
		"meritos": 3,
		"componentes": 0,
		"desc": "Puente exterior Suministros ↔ Pelotón: -10 % coste de Equipo y +5 % XP extra.",
		"efecto": {"equipo_desc_pct": 10, "xp_pct": 5},
	},

	# --- ESTRELLA SUPREMA (CONVERGENCIA FINAL) ---
	"OMEGA": {
		"nombre": "Amanecer de Zona Cero",
		"rama": "omega",
		"pos": Vector2(0, -645),
		"meritos": 5,
		"componentes": 2,
		"mayor": true,
		"suprema": true,
		"desc": "Estrella Suprema (accesible desde cualquier Estrella Mayor): +15 % a daño, vida, barricada y monedas + aura dorada en el Campamento.",
		"efecto": {"dano_pct": 15, "vida_pct": 15, "muro_pct": 15, "monedas_pct": 15, "aura_campamento": 1},
	},
}

## Aristas no dirigidas entre estrellas.
const ARISTAS := [
	# Norte (Fuego)
	["E0", "N1"], ["N1", "N2A"], ["N1", "N2B"], ["N2A", "N3"], ["N2B", "N3"], ["N3", "N4"],
	# Oeste (Muro)
	["E0", "O1"], ["O1", "O2A"], ["O1", "O2B"], ["O2A", "O3"], ["O2B", "O3"], ["O3", "O4"],
	# Este (Suministros)
	["E0", "E1"], ["E1", "E2A"], ["E1", "E2B"], ["E2A", "E3"], ["E2B", "E3"], ["E3", "E4"],
	# Sur (Pelotón)
	["E0", "S1"], ["S1", "S2A"], ["S1", "S2B"], ["S2A", "S3"], ["S2B", "S3"], ["S3", "S4"],
	# 6 puentes transversales
	["N2A", "P1"], ["O2A", "P1"],
	["N2B", "P2"], ["E2A", "P2"],
	["O2B", "P3"], ["S2A", "P3"],
	["E2B", "P4"], ["S2B", "P4"],
	["N3", "P5"], ["O3", "P5"],
	["E3", "P6"], ["S3", "P6"],
	# Convergencia hacia la Estrella Suprema desde cualquier Estrella Mayor
	["N4", "OMEGA"], ["O4", "OMEGA"], ["E4", "OMEGA"], ["S4", "OMEGA"],
]

var encendidas: Array[String] = ["E0"]

func reiniciar() -> void:
	encendidas = ["E0"]

static func vecinos(id: String) -> Array[String]:
	var out: Array[String] = []
	for par in ARISTAS:
		if str(par[0]) == id:
			out.append(str(par[1]))
		elif str(par[1]) == id:
			out.append(str(par[0]))
	return out

func esta_encendida(id: String) -> bool:
	return id in encendidas

func es_alcanzable(id: String) -> bool:
	if not ESTRELLAS.has(id) or esta_encendida(id):
		return false
	for v in vecinos(id):
		if esta_encendida(v):
			return true
	return false

func meritos_gastados() -> int:
	var s := 0
	for id in encendidas:
		if ESTRELLAS.has(id):
			s += int(ESTRELLAS[id].meritos)
	return s

func componentes_gastados() -> int:
	var s := 0
	for id in encendidas:
		if ESTRELLAS.has(id):
			s += int(ESTRELLAS[id].componentes)
	return s

func puede_comprar(id: String, meritos_disp: int, comp_disp: int) -> Dictionary:
	if not ESTRELLAS.has(id):
		return {"ok": false, "motivo": "Estrella desconocida"}
	if esta_encendida(id):
		return {"ok": false, "motivo": "Encendida ✓"}
	var info: Dictionary = ESTRELLAS[id]
	var cm: int = int(info.meritos)
	var cc: int = int(info.componentes)
	if not es_alcanzable(id):
		return {"ok": false, "motivo": "Enciende antes una estrella conectada"}
	if meritos_disp < cm and comp_disp < cc:
		return {"ok": false, "motivo": "Faltan %d mér. y %d comp." % [cm - meritos_disp, cc - comp_disp]}
	if meritos_disp < cm:
		var fm := cm - meritos_disp
		return {"ok": false, "motivo": "Falta 1 Mérito" if fm == 1 else "Faltan %d Méritos" % fm}
	if comp_disp < cc:
		var fc := cc - comp_disp
		return {"ok": false, "motivo": "Falta 1 Componente" if fc == 1 else "Faltan %d Componentes" % fc}
	var txt_c := "%d Mér." % cm + (" + %d Comp." % cc if cc > 0 else "")
	return {"ok": true, "motivo": "Encender · " + txt_c, "meritos": cm, "componentes": cc}

func comprar(id: String, meritos_disp: int, comp_disp: int) -> Dictionary:
	var chk := puede_comprar(id, meritos_disp, comp_disp)
	if not bool(chk.ok):
		return chk
	encendidas.append(id)
	return chk

## Reinicio gratuito en el Campamento: devuelve el 100 % de Méritos y Componentes invertidos.
func reembolsar_todo() -> Dictionary:
	var m := meritos_gastados()
	var c := componentes_gastados()
	var cant := maxi(0, encendidas.size() - 1)
	reiniciar()
	return {"devueltas": cant, "meritos": m, "componentes": c}

## Camino más corto desde cualquier estrella encendida hasta `objetivo` (para resaltar la ruta al pasar el ratón).
func camino_mas_corto(objetivo: String) -> Array[String]:
	if not ESTRELLAS.has(objetivo) or esta_encendida(objetivo):
		return []
	var cola: Array[String] = []
	var padre := {}
	for e in encendidas:
		cola.append(e)
		padre[e] = ""
	var head := 0
	var encontrado := false
	while head < cola.size():
		var act: String = cola[head]
		head += 1
		if act == objetivo:
			encontrado = true
			break
		for v in vecinos(act):
			if not padre.has(v):
				padre[v] = act
				cola.append(v)
	if not encontrado:
		return []
	var ruta: Array[String] = []
	var cur := objetivo
	while not cur.is_empty():
		ruta.push_front(cur)
		cur = str(padre.get(cur, ""))
	return ruta

## Suma agregada de todos los bonos estelares activos para aplicar en partida.gd.
func bonos() -> Dictionary:
	var b := {
		"dano_pct": 0, "cadencia_pct": 0, "blindado_pct": 0, "perf_cada_4": 0, "fuego_pct": 0,
		"muro_pct": 0, "muro_armadura": 0, "reparar_desc": 0, "reparar_extra": 0, "reparar_usos": 0,
		"defensas_pct": 0, "muro_regen": 0, "monedas_ini": 0, "botin_especiales_pct": 0,
		"rescate_monedas_pct": 0, "recluta_desc_pct": 0, "premio_lider_pct": 0, "merito_extra": 0,
		"vida_pct": 0, "xp_pct": 0, "puntos_ini": 0, "sinergia_clase_pct": 0,
		"contraataque_red_pct": 0, "ultimo_aliento": 0, "cadencia_intacto_pct": 0,
		"monedas_cada_10": 0, "cura_al_reparar": 0, "vida_recluta_pct": 0, "furia_brecha_pct": 0,
		"equipo_desc_pct": 0, "monedas_pct": 0, "aura_campamento": 0,
	}
	for id in encendidas:
		if not ESTRELLAS.has(id):
			continue
		var ef: Dictionary = ESTRELLAS[id].efecto
		for k in ef:
			b[k] = int(b.get(k, 0)) + int(ef[k])
	return b

func guardar() -> Array:
	return encendidas.duplicate()

func cargar(datos: Variant) -> bool:
	if not datos is Array:
		return false
	var limpias: Array[String] = ["E0"]
	for raw in datos:
		var id := str(raw)
		if id != "E0" and ESTRELLAS.has(id) and id not in limpias:
			limpias.append(id)
	encendidas = limpias
	return true

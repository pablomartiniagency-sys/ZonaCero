extends RefCounted
## D02 · Catálogo de Equipo (7 piezas por clase), combinaciones de dos piezas y especializaciones
## (Ráfaga, Perforante y Napalm) para las seis clases de Zona Cero.
## Fuente de diseño: GUIA_DEL_JUEGO.md §3 y §5. Todas las cifras son enteras y deterministas.

const CLASES := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"]
const NOMBRES := {
	"voluntario": "Voluntario",
	"exploradora": "Exploradora",
	"cazador": "Cazador",
	"soldado": "Soldado",
	"francotiradora": "Francotiradora",
	"comando": "Comando",
}
const ASPECTO_DEFINITIVO := {
	"voluntario": "Centinela",
	"exploradora": "Lince",
	"cazador": "Muralla",
	"soldado": "Bastión",
	"francotiradora": "Halcón",
	"comando": "Titán",
}
const COSTE_DESCUBRIR := {
	"voluntario": 0, "exploradora": 1, "cazador": 2,
	"soldado": 3, "francotiradora": 4, "comando": 5,
}
const RONDA_MIN_CLASE := {
	"voluntario": 1, "exploradora": 1, "cazador": 2,
	"soldado": 4, "francotiradora": 6, "comando": 8,
}
const COSTE_RECLUTA := {
	"voluntario": 25, "exploradora": 160, "cazador": 420,
	"soldado": 950, "francotiradora": 2100, "comando": 4600,
}

# Núcleo de habilidades por clase: 3 ramas de atributos, nodo que desbloquea el arma avanzada
# y requisito de 2 maestrías para el aspecto definitivo propio.
const RAMAS_ATRIBUTOS := {
	"voluntario":     ["Tiro", "Resistencia", "Munición"],
	"exploradora":    ["Puntería", "Movilidad", "Rastreo"],
	"cazador":        ["Cartucho", "Coraza", "Batida"],
	"soldado":        ["Cadencia", "Baluarte", "Supresión"],
	"francotiradora": ["Óptica", "Balística", "Apoyo"],
	"comando":        ["Artillería", "Blindaje", "Demolición"],
}
const ARMA_HABILIDAD := {
	"voluntario":     {"nodo": "arma_hab", "nombre": "Carabina",            "rama": 0, "dano_pct": 20, "perf": 1},
	"exploradora":    {"nodo": "arma_hab", "nombre": "Rifle silenciado",    "rama": 0, "dano_pct": 22, "perf": 1},
	"cazador":        {"nodo": "arma_hab", "nombre": "Escopeta automática", "rama": 0, "dano_pct": 24, "proy": 1},
	"soldado":        {"nodo": "arma_hab", "nombre": "Ametralladora ligera","rama": 0, "dano_pct": 22, "cad_pct": 12},
	"francotiradora": {"nodo": "arma_hab", "nombre": "Rifle antimaterial",  "rama": 0, "dano_pct": 28, "blindaje": 20},
	"comando":        {"nodo": "arma_hab", "nombre": "Cañón de demolición", "rama": 0, "dano_pct": 30, "fuego": 6},
}
const NODOS_HABILIDAD := {
	"nucleo":    {"nombre": "Núcleo de clase",  "req": [],          "rama": -1, "dano_pct": 0,  "cad_pct": 0,  "pv": 0},
	"r0_base":   {"nombre": "Foco ofensivo",    "req": ["nucleo"],  "rama": 0,  "dano_pct": 12, "cad_pct": 6,  "pv": 0},
	"arma_hab":  {"nombre": "Desbloqueo arma",  "req": ["r0_base"], "rama": 0,  "dano_pct": 0,  "cad_pct": 0,  "pv": 0},
	"r0_maest":  {"nombre": "Maestría de tiro", "req": ["arma_hab"],"rama": 0,  "dano_pct": 18, "cad_pct": 10, "pv": 0},
	"r1_base":   {"nombre": "Temple defensivo", "req": ["nucleo"],  "rama": 1,  "dano_pct": 6,  "cad_pct": 0,  "pv": 10},
	"r1_maest":  {"nombre": "Maestría firmeza", "req": ["r1_base"], "rama": 1,  "dano_pct": 10, "cad_pct": 6,  "pv": 16},
	"r2_base":   {"nombre": "Carga táctica",    "req": ["nucleo"],  "rama": 2,  "dano_pct": 10, "cad_pct": 8,  "pv": 0},
	"r2_maest":  {"nombre": "Maestría táctica", "req": ["r2_base"], "rama": 2,  "dano_pct": 16, "cad_pct": 10, "pv": 0},
}
const MAESTRIAS_HAB := ["r0_maest", "r1_maest", "r2_maest"]

static func tiene_requisitos_habilidad(nodo: String, comprados: Array) -> bool:
	if not NODOS_HABILIDAD.has(nodo):
		return false
	for req in NODOS_HABILIDAD[nodo].req:
		if req not in comprados:
			return false
	return true

static func maestrias_habilidad(comprados: Array) -> int:
	var n := 0
	for m in MAESTRIAS_HAB:
		if m in comprados:
			n += 1
	return n

# Las 7 piezas de Equipo en dos filas base (6) + etapa avanzada (quemadura).
const PIEZAS := ["arma1", "armadura", "punteria", "arma2", "cadencia", "dispersion", "quemadura"]
const FILAS_BASE := ["arma1", "armadura", "punteria", "arma2", "cadencia", "dispersion"]
const ENTRADAS := ["arma1", "armadura", "punteria"]

# Coste base y ronda base por pieza, escalados por el índice de retraso de cada clase.
# Para el Voluntario (escala 1): arma1(3) + armadura(3) + punteria(2) = 8 monedas (GUIA_DEL_JUEGO.md §2).
const COSTE_BASE_PIEZA := {
	"arma1": 3, "armadura": 3, "punteria": 2,
	"arma2": 12, "cadencia": 10, "dispersion": 14, "quemadura": 24,
}
const ESCALA_COSTE := {
	"voluntario": 1, "exploradora": 3, "cazador": 6,
	"soldado": 12, "francotiradora": 22, "comando": 38,
}
const RONDA_BASE_PIEZA := {
	"arma1": 1, "armadura": 1, "punteria": 1,
	"arma2": 2, "cadencia": 2, "dispersion": 3, "quemadura": 4,
}
const RETRASO_RONDA := {
	"voluntario": 0, "exploradora": 1, "cazador": 2,
	"soldado": 3, "francotiradora": 5, "comando": 7,
}

# Árbol propio por clase: nombre, descripción, requisitos previos (todos obligatorios) y bono de daño % (suma exacta = 350).
const KITS := {
	"voluntario": {
		"arma1":      {"nombre": "Carabina",        "req": [],                        "dano_pct": 45, "arma_etapa": 1, "desc": "Sustituye la pistola por Carabina y abre fuego perforante."},
		"armadura":   {"nombre": "Chaleco civil",   "req": [],                        "dano_pct": 25, "pv": 8,         "desc": "Refuerza la supervivencia de cada Voluntario en primera línea."},
		"punteria":   {"nombre": "Punto rojo",      "req": [],                        "dano_pct": 35, "cad_pct": 8,    "desc": "Estabiliza el disparo y conserva el cañón activo."},
		"arma2":      {"nombre": "Rifle táctico",   "req": ["arma1"],                 "dano_pct": 70, "arma_etapa": 2, "perf": 1, "desc": "Mayor calibre y perforación adicional en línea."},
		"cadencia":   {"nombre": "Cerrojo rápido",  "req": ["arma1", "punteria"],     "dano_pct": 50, "cad_pct": 18,   "desc": "Reduce el tiempo entre descargas y acelera la recarga."},
		"dispersion": {"nombre": "Boca doble",      "req": ["punteria", "armadura"],  "dano_pct": 55, "perf": 1,       "desc": "Atraviesa un blanco más en hordas apretadas."},
		"quemadura":  {"nombre": "Trazadoras",      "req": ["arma2", "cadencia"],     "dano_pct": 70, "fuego": 4,      "desc": "Munición incendiaria ligera que quema tras el impacto."},
	},
	"exploradora": {
		"arma1":      {"nombre": "Rifle largo",     "req": [],                        "dano_pct": 45, "arma_etapa": 1, "desc": "Aumenta la velocidad y precisión contra corredores."},
		"armadura":   {"nombre": "Capa ligera",     "req": [],                        "dano_pct": 25, "pv": 6,         "desc": "Protege el puesto elevado sin restar cadencia."},
		"punteria":   {"nombre": "Colimador",       "req": [],                        "dano_pct": 40, "cad_pct": 10,   "desc": "Adquiere blancos veloces con menor dispersión."},
		"arma2":      {"nombre": "Rifle silenciado","req": ["arma1", "punteria"],     "dano_pct": 70, "arma_etapa": 2, "perf": 1, "desc": "Disparo de alta velocidad que atraviesa la primera fila."},
		"cadencia":   {"nombre": "Cargador",        "req": ["arma1"],                 "dano_pct": 50, "cad_pct": 22,   "desc": "Se abre tras Arma I y multiplica la cadencia sostenida."},
		"dispersion": {"nombre": "Doble marca",     "req": ["punteria"],              "dano_pct": 50, "proy": 1,       "desc": "Encadena seguimiento rápido sobre dos blancos."},
		"quemadura":  {"nombre": "Punta fósforo",   "req": ["arma2", "cadencia"],     "dano_pct": 70, "fuego": 6,      "desc": "Deja quemadura persistente en corredores y jefes."},
	},
	"cazador": {
		"arma1":      {"nombre": "Doble cañón",     "req": [],                        "dano_pct": 50, "arma_etapa": 1, "desc": "Escopeta pesada de doble disparo a corta distancia."},
		"armadura":   {"nombre": "Placas de taller","req": [],                        "dano_pct": 25, "pv": 12,        "desc": "Protección industrial pensada para aguantar zarpazos."},
		"punteria":   {"nombre": "Choke cerrado",   "req": [],                        "dano_pct": 30, "cad_pct": 6,    "desc": "Concentra el abanico de perdigones sobre la barricada."},
		"arma2":      {"nombre": "Escopeta auto",   "req": ["arma1", "armadura"],     "dano_pct": 70, "arma_etapa": 2, "desc": "Cadencia automática con cartuchos de alto impacto."},
		"cadencia":   {"nombre": "Extractor doble", "req": ["arma1"],                 "dano_pct": 45, "cad_pct": 20,   "desc": "Recarga veloz del tambor entre salvas."},
		"dispersion": {"nombre": "Postas",          "req": ["arma1"],                 "dano_pct": 60, "proy": 2,       "desc": "Accesible sin Puntería: amplía el abanico de postas."},
		"quemadura":  {"nombre": "Aliento dragón",  "req": ["arma2", "dispersion"],   "dano_pct": 70, "fuego": 7,      "desc": "Postas incandescentes que prenden a varios blancos."},
	},
	"soldado": {
		"arma1":      {"nombre": "Fusil táctico",   "req": [],                        "dano_pct": 45, "arma_etapa": 1, "desc": "Ráfagas controladas de tres proyectiles estables."},
		"armadura":   {"nombre": "Placas",          "req": [],                        "dano_pct": 30, "pv": 14,        "desc": "Armadura militar que abre la cadena de supresión."},
		"punteria":   {"nombre": "Mira réflex",     "req": [],                        "dano_pct": 35, "cad_pct": 8,    "desc": "Mantiene el blanco al cambiar entre ráfagas."},
		"arma2":      {"nombre": "Ametralladora",   "req": ["arma1", "punteria"],     "dano_pct": 70, "arma_etapa": 2, "perf": 1, "desc": "Fuego sostenido con perforación de línea."},
		"cadencia":   {"nombre": "Cinta rápida",    "req": ["armadura"],              "dano_pct": 50, "cad_pct": 22,   "desc": "Se abre tras Armadura y sostiene fuego continuo."},
		"dispersion": {"nombre": "Fuego cruzado",   "req": ["punteria", "cadencia"],  "dano_pct": 50, "perf": 1,       "desc": "Cubre varios objetivos consecutivos en cada ráfaga."},
		"quemadura":  {"nombre": "Núcleo térmico",  "req": ["arma2", "cadencia"],     "dano_pct": 70, "fuego": 6,      "desc": "Calienta las ráfagas para desgastar blindados."},
	},
	"francotiradora": {
		"arma1":      {"nombre": "Rifle pesado",    "req": [],                        "dano_pct": 50, "arma_etapa": 1, "desc": "Proyectiles de alta energía contra blindados."},
		"armadura":   {"nombre": "Traje táctico",   "req": [],                        "dano_pct": 20, "pv": 8,         "desc": "Estabilidad y equipo de observación aérea."},
		"punteria":   {"nombre": "Óptica 8×",       "req": [],                        "dano_pct": 45, "blindaje": 15,  "desc": "Localiza puntos débiles e ignora parte de la coraza."},
		"arma2":      {"nombre": "Antimaterial",    "req": ["arma1", "punteria"],     "dano_pct": 75, "arma_etapa": 2, "blindaje": 25, "desc": "Cañón pesado que perfora placas y líderes."},
		"cadencia":   {"nombre": "Cerrojo lineal",  "req": ["punteria"],              "dano_pct": 45, "cad_pct": 18,   "desc": "Reduce el tiempo muerto entre disparos pesados."},
		"dispersion": {"nombre": "Bala tándem",     "req": ["arma1", "armadura"],     "dano_pct": 45, "perf": 1,       "desc": "Atraviesa al primer blindado y alcanza al siguiente."},
		"quemadura":  {"nombre": "Cohete solar",    "req": ["arma2", "cadencia"],     "dano_pct": 70, "fuego": 10,     "desc": "Activa el helicóptero Infernal si las 6 piezas base están listas."},
	},
	"comando": {
		"arma1":      {"nombre": "Lanzador pesado", "req": [],                        "dano_pct": 50, "arma_etapa": 1, "desc": "Granadas de demolición con onda expansiva."},
		"armadura":   {"nombre": "Chasis reforzado","req": [],                        "dano_pct": 25, "pv": 18,        "desc": "Blindaje frontal para resistir asedios prolongados."},
		"punteria":   {"nombre": "Telémetro",       "req": [],                        "dano_pct": 35, "cad_pct": 6,    "desc": "Calcula el centro de los grupos más densos."},
		"arma2":      {"nombre": "Cañón de asalto", "req": ["arma1", "armadura"],     "dano_pct": 75, "arma_etapa": 2, "desc": "Prepara el obús principal de demolición."},
		"cadencia":   {"nombre": "Batería",         "req": ["armadura", "punteria"],  "dano_pct": 45, "cad_pct": 18,   "desc": "Alimenta la cadencia de explosivos y sistemas térmicos."},
		"dispersion": {"nombre": "Fragmentación",   "req": ["arma1"],                 "dano_pct": 50, "perf": 1,       "desc": "Amplía el radio y número de objetivos alcanzados."},
		"quemadura":  {"nombre": "Magma",           "req": ["arma2", "cadencia"],     "dano_pct": 70, "fuego": 12,     "desc": "Carga incendiaria de tanque Infernal tras las 6 piezas base."},
	},
}

# Combinaciones de dos piezas (rombos en el encabezado). Gratis al poseer ambas en cualquier orden.
const COMBOS := {
	"voluntario":     {"nombre": "Guardia vecinal",    "piezas": ["armadura", "arma1"],    "desc": "+10 % de daño durante la horda final."},
	"exploradora":    {"nombre": "Fuego en marcha",    "piezas": ["cadencia", "punteria"], "desc": "Cadencia al 175 % de la inicial y +8 % de daño contra líderes."},
	"cazador":        {"nombre": "Lluvia de postas",   "piezas": ["arma1", "dispersion"],  "desc": "Cinco proyectiles por salva y +8 % de daño en hordas con 2+ carriles."},
	"soldado":        {"nombre": "Fuego de supresión", "piezas": ["armadura", "cadencia"], "desc": "Conserva 8 puntos porcentuales más al perforar."},
	"francotiradora": {"nombre": "Punto vital",        "piezas": ["punteria", "arma2"],    "desc": "Ignora 20 puntos porcentuales adicionales de blindaje, hasta el 100 %."},
	"comando":        {"nombre": "Carga térmica",      "piezas": ["cadencia", "quemadura"],"desc": "Convierte 30 puntos del daño base en fuego que ignora el blindaje."},
}

# Tres especializaciones desbloqueables al completar las 7 piezas.
# Cada rama tiene 4 mejoras: inicio -> via_a y via_b -> remate (exige ambas vías).
const RAMAS_ESPEC := ["rafaga", "perforante", "napalm"]
const ESPECIALIDADES := {
	"rafaga": {
		"nombre": "Ráfaga",
		"color": Color("ffcf5c"),
		"resumen": "Disparos encadenados y máxima cadencia.",
		"nodos": {
			"inicio": {"nombre": "Doble tiro",    "req": [],                 "coste": 30, "cad_pct": 18, "dano_pct": 12, "proy": 0, "desc": "Acelera el ciclo y añade impacto inicial."},
			"via_a":  {"nombre": "Tambor amplio", "req": ["inicio"],         "coste": 45, "cad_pct": 22, "dano_pct": 10, "proy": 0, "desc": "Cadencia sostenida en oleadas densas."},
			"via_b":  {"nombre": "Disparo extra", "req": ["inicio"],         "coste": 45, "cad_pct": 8,  "dano_pct": 16, "proy": 1, "desc": "Un tiro extra al 45 % por salva."},
			"remate": {"nombre": "Tormenta",      "req": ["via_a", "via_b"], "coste": 75, "cad_pct": 25, "dano_pct": 24, "proy": 1, "desc": "Otro tiro al 45 % y más cadencia."},
		},
	},
	"perforante": {
		"nombre": "Perforante",
		"color": Color("72dcff"),
		"resumen": "Atraviesa filas enteras e ignora blindaje.",
		"nodos": {
			"inicio": {"nombre": "Punta maciza",    "req": [],                 "coste": 30, "perf": 1, "ret_pct": 10, "blindaje": 15, "dano_pct": 15, "desc": "Atraviesa un enemigo adicional y perfora coraza."},
			"via_a":  {"nombre": "Núcleo tungsteno","req": ["inicio"],         "coste": 45, "perf": 1, "ret_pct": 12, "blindaje": 20, "dano_pct": 18, "desc": "Retiene más potencia al cruzar objetivos."},
			"via_b":  {"nombre": "Alta velocidad",  "req": ["inicio"],         "coste": 45, "perf": 0, "ret_pct": 8,  "blindaje": 25, "dano_pct": 24, "desc": "Rompe blindados y acelera el proyectil."},
			"remate": {"nombre": "Lanza cinética",  "req": ["via_a", "via_b"], "coste": 75, "perf": 2, "ret_pct": 15, "blindaje": 35, "dano_pct": 30, "desc": "Maestría Perforante: línea imparable antiblindaje."},
		},
	},
	"napalm": {
		"nombre": "Napalm",
		"color": Color("ff7340"),
		"resumen": "Quemadura prolongada que ignora coraza.",
		"nodos": {
			"inicio": {"nombre": "Gel incendiario","req": [],                 "coste": 30, "fuego_dano": 4, "fuego_pasos": 120, "dano_pct": 10, "desc": "Cada proyectil prende al objetivo durante 2 s."},
			"via_a":  {"nombre": "Fósforo vivo",   "req": ["inicio"],         "coste": 45, "fuego_dano": 6, "fuego_pasos": 60,  "dano_pct": 14, "desc": "Aumenta el daño por segundo del fuego."},
			"via_b":  {"nombre": "Llamarada",      "req": ["inicio"],         "coste": 45, "fuego_dano": 4, "fuego_pasos": 90,  "dano_pct": 18, "desc": "Extiende la duración y el estallido inicial."},
			"remate": {"nombre": "Infierno",       "req": ["via_a", "via_b"], "coste": 75, "fuego_dano": 9, "fuego_pasos": 90,  "dano_pct": 26, "desc": "Maestría Napalm: fuego intenso que derrite hordas."},
		},
	},
}
const ORDEN_ESPEC := ["inicio", "via_a", "via_b", "remate"]

static func coste_pieza(clase: String, pieza: String, descuento := 0) -> int:
	var coste := int(COSTE_BASE_PIEZA.get(pieza, 0)) * int(ESCALA_COSTE.get(clase, 1))
	return roundi(coste * (100 - descuento) / 100.0)

static func ronda_pieza(clase: String, pieza: String) -> int:
	return int(RONDA_BASE_PIEZA.get(pieza, 1)) + int(RETRASO_RONDA.get(clase, 0))

static func coste_especialidad(clase: String, rama: String, nodo: String) -> int:
	var base := int(ESPECIALIDADES[rama].nodos[nodo].coste)
	var esc := int(ESCALA_COSTE.get(clase, 1))
	# La última rama es una inversión comparable a tres equipos de la misma clase.
	return base * esc

static func suma_dano_equipo(clase: String) -> int:
	var total := 0
	var kit: Dictionary = KITS.get(clase, {})
	for p in PIEZAS:
		total += int(kit[p].dano_pct)
	return total

static func requisitos_pieza(clase: String, pieza: String) -> Array:
	return KITS[clase][pieza].req

static func tiene_requisitos_pieza(clase: String, pieza: String, compradas: Array) -> bool:
	for req in KITS[clase][pieza].req:
		if req not in compradas:
			return false
	return true

static func tiene_requisitos_espec(rama: String, nodo: String, comprados: Array) -> bool:
	for req in ESPECIALIDADES[rama].nodos[nodo].req:
		if req not in comprados:
			return false
	return true

extends RefCounted
## D03 · Catálogo de las 43 mejoras de Tecnología (árbol de Componentes).
## Fuente: GUIA_DEL_JUEGO.md §3 ("Cómo elegir una inversión"):
## - Base: 19 mejoras = 12 niveles (que otorgan +1 punto de rango cada uno) + 7 proyectos originales.
## - 4 ramas especializadas (Sanidad, Balística, Logística, Tácticas): 6 mejoras cada una = 24.
##   Cada rama cuesta 10 componentes: entrada (1), camino A (1+2), camino B (1+2), doctrina (3).
## Total exacto: 19 + 24 = 43 mejoras.

const RAMAS := ["base", "sanidad", "balistica", "logistica", "tacticas"]

# Zona mínima liberada para abrir cada rama (0 = siempre abierta).
const ZONA_REQUERIDA := {
	"base": 0,
	"sanidad": 2,    # Tras superar zona 2 · Las Eras
	"balistica": 3,  # Tras superar zona 3 · Valle Verde
	"logistica": 4,  # Tras superar zona 4 · Piedralba
	"tacticas": 6,   # Tras superar zona 6 · Puerto Viejo
}

const DOCTRINAS := {
	"evacuacion": {
		"nombre": "Evacuación",
		"rama": "sanidad",
		"ronda_min": 6,
		"desc": "Reduce un 30 % el daño de los contraataques.",
		"contraataque_red_pct": 30,
	},
	"caza_mayor": {
		"nombre": "Caza mayor",
		"rama": "balistica",
		"ronda_min": 8,
		"desc": "Suma un 25 % de daño durante los duelos contra líderes.",
		"duelo_dano_pct": 25,
	},
	"recuperacion": {
		"nombre": "Recuperación",
		"rama": "logistica",
		"ronda_min": 9,
		"desc": "Suma un 50 % al premio en monedas de los líderes.",
		"premio_lider_pct": 50,
	},
	"fuego_en_linea": {
		"nombre": "Fuego en línea",
		"rama": "tacticas",
		"ronda_min": 12,
		"desc": "Cada proyectil atraviesa un blanco adicional.",
		"perf_extra": 1,
	},
}

# Las 43 mejoras completas con su rama, coste en componentes, requisitos previos y efectos enteros.
const NODOS := {
	# --- BASE: 12 niveles de rango (base_01 .. base_12) ---
	"base_01": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 1",  "coste": 1, "req": [],          "rango": 1, "dano_pct": 4, "pv_pct": 4},
	"base_02": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 2",  "coste": 1, "req": ["base_01"], "rango": 1, "dano_pct": 4, "pv_pct": 4},
	"base_03": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 3",  "coste": 2, "req": ["base_02"], "rango": 1, "dano_pct": 5, "pv_pct": 5},
	"base_04": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 4",  "coste": 2, "req": ["base_03"], "rango": 1, "dano_pct": 5, "pv_pct": 5},
	"base_05": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 5",  "coste": 2, "req": ["base_04"], "rango": 1, "dano_pct": 6, "pv_pct": 6},
	"base_06": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 6",  "coste": 3, "req": ["base_05"], "rango": 1, "dano_pct": 6, "pv_pct": 6},
	"base_07": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 7",  "coste": 3, "req": ["base_06"], "rango": 1, "dano_pct": 7, "pv_pct": 7},
	"base_08": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 8",  "coste": 3, "req": ["base_07"], "rango": 1, "dano_pct": 7, "pv_pct": 7},
	"base_09": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 9",  "coste": 4, "req": ["base_08"], "rango": 1, "dano_pct": 8, "pv_pct": 8},
	"base_10": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 10", "coste": 4, "req": ["base_09"], "rango": 1, "dano_pct": 8, "pv_pct": 8},
	"base_11": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 11", "coste": 5, "req": ["base_10"], "rango": 1, "dano_pct": 9, "pv_pct": 9},
	"base_12": {"rama": "base", "tipo": "rango", "nombre": "Base · Nivel 12", "coste": 5, "req": ["base_11"], "rango": 1, "dano_pct": 10, "pv_pct": 10},

	# --- BASE: 7 proyectos originales ---
	"proy_deposito":   {"rama": "base", "tipo": "proyecto", "nombre": "Depósito de reserva",   "coste": 2, "req": [],                "capital_extra": 25},
	"proy_armeria":    {"rama": "base", "tipo": "proyecto", "nombre": "Armería de campaña",    "coste": 2, "req": [],                "desc_equipo_pct": 8},
	"proy_torre":      {"rama": "base", "tipo": "proyecto", "nombre": "Torre de vigilancia",   "coste": 2, "req": ["base_01"],       "cad_pct": 8},
	"proy_enfermeria": {"rama": "base", "tipo": "proyecto", "nombre": "Hospital de campaña",   "coste": 3, "req": ["base_02"],       "pv_pct": 12, "muro_pv": 6},
	"proy_generador":  {"rama": "base", "tipo": "proyecto", "nombre": "Generador auxiliar",    "coste": 3, "req": ["proy_deposito"], "monedas_pct": 10},
	"proy_municion":   {"rama": "base", "tipo": "proyecto", "nombre": "Munición experimental", "coste": 4, "req": ["proy_armeria"],  "anticeco": 5, "dano_pct": 12},
	"proy_cuartel":    {"rama": "base", "tipo": "proyecto", "nombre": "Cuartel de mando",      "coste": 5, "req": ["base_04"],       "dano_pct": 12, "pv_pct": 12},

	# --- SANIDAD (tras zona 2 · Las Eras) · 6 nodos = 10 componentes ---
	"san_entrada":     {"rama": "sanidad", "tipo": "entrada",  "nombre": "Triaje táctico",         "coste": 1, "req": [],                               "pv_pct": 8},
	"san_a1":          {"rama": "sanidad", "tipo": "camino_a", "nombre": "Blindaje ligero",        "coste": 1, "req": ["san_entrada"],                  "pv_pct": 10, "muro_pv": 4},
	"san_a2":          {"rama": "sanidad", "tipo": "camino_a", "nombre": "Coraza reforzada",       "coste": 2, "req": ["san_a1"],                       "pv_pct": 15, "muro_pv": 8},
	"san_b1":          {"rama": "sanidad", "tipo": "camino_b", "nombre": "Primeros auxilios",      "coste": 1, "req": ["san_entrada"],                  "curacion_pct": 15},
	"san_b2":          {"rama": "sanidad", "tipo": "camino_b", "nombre": "Cirugía de frente",      "coste": 2, "req": ["san_b1"],                       "curacion_pct": 25},
	"evacuacion":      {"rama": "sanidad", "tipo": "doctrina", "nombre": "Doctrina: Evacuación",   "coste": 3, "req": ["san_a2", "san_b2"],             "doctrina": "evacuacion"},

	# --- BALÍSTICA (tras zona 3 · Valle Verde) · 6 nodos = 10 componentes ---
	"bal_entrada":     {"rama": "balistica", "tipo": "entrada",  "nombre": "Calibración fina",     "coste": 1, "req": [],                               "dano_pct": 8},
	"bal_a1":          {"rama": "balistica", "tipo": "camino_a", "nombre": "Punta penetrante",     "coste": 1, "req": ["bal_entrada"],                  "blindaje": 10},
	"bal_a2":          {"rama": "balistica", "tipo": "camino_a", "nombre": "Balística terminal",   "coste": 2, "req": ["bal_a1"],                       "blindaje": 15, "perf": 1},
	"bal_b1":          {"rama": "balistica", "tipo": "camino_b", "nombre": "Carga incendiaria",    "coste": 1, "req": ["bal_entrada"],                  "dano_pct": 10, "fuego_pct": 15},
	"bal_b2":          {"rama": "balistica", "tipo": "camino_b", "nombre": "Mezcla termobárica",   "coste": 2, "req": ["bal_b1"],                       "dano_pct": 14, "fuego_pct": 25},
	"caza_mayor":      {"rama": "balistica", "tipo": "doctrina", "nombre": "Doctrina: Caza mayor", "coste": 3, "req": ["bal_a2", "bal_b2"],             "doctrina": "caza_mayor"},

	# --- LOGÍSTICA (tras zona 4 · Piedralba) · 6 nodos = 10 componentes ---
	"log_entrada":     {"rama": "logistica", "tipo": "entrada",  "nombre": "Intendencia ágil",     "coste": 1, "req": [],                               "monedas_pct": 6},
	"log_a1":          {"rama": "logistica", "tipo": "camino_a", "nombre": "Armería rápida",       "coste": 1, "req": ["log_entrada"],                  "desc_equipo_pct": 10},
	"log_a2":          {"rama": "logistica", "tipo": "camino_a", "nombre": "Instrucción acelerada","coste": 2, "req": ["log_a1"],                       "desc_equipo_pct": 12, "xp_pct": 15},
	"log_b1":          {"rama": "logistica", "tipo": "camino_b", "nombre": "Reclutamiento ágil",   "coste": 1, "req": ["log_entrada"],                  "desc_recluta_pct": 8, "capital_extra": 20},
	"log_b2":          {"rama": "logistica", "tipo": "camino_b", "nombre": "Convoy de suministros","coste": 2, "req": ["log_b1"],                       "desc_recluta_pct": 10, "capital_extra": 40},
	"recuperacion":    {"rama": "logistica", "tipo": "doctrina", "nombre": "Doctrina: Recuperación","coste": 3,"req": ["log_a2", "log_b2"],             "doctrina": "recuperacion"},

	# --- TÁCTICAS (tras zona 6 · Puerto Viejo) · 6 nodos = 10 componentes ---
	"tac_entrada":     {"rama": "tacticas", "tipo": "entrada",  "nombre": "Despliegue coordinado", "coste": 1, "req": [],                               "cad_pct": 8},
	"tac_a1":          {"rama": "tacticas", "tipo": "camino_a", "nombre": "Control de carriles",   "coste": 1, "req": ["tac_entrada"],                  "dano_carril_pct": 8},
	"tac_a2":          {"rama": "tacticas", "tipo": "camino_a", "nombre": "Fuego cruzado total",   "coste": 2, "req": ["tac_a1"],                       "dano_carril_pct": 14},
	"tac_b1":          {"rama": "tacticas", "tipo": "camino_b", "nombre": "Especialización ágil",  "coste": 1, "req": ["tac_entrada"],                  "espec_dano_pct": 12},
	"tac_b2":          {"rama": "tacticas", "tipo": "camino_b", "nombre": "Maestría de campo",     "coste": 2, "req": ["tac_b1"],                       "espec_dano_pct": 18},
	"fuego_en_linea":  {"rama": "tacticas", "tipo": "doctrina", "nombre": "Doctrina: Fuego en línea","coste": 3,"req": ["tac_a2", "tac_b2"],            "doctrina": "fuego_en_linea"},
}

static func total_mejoras() -> int:
	return NODOS.size()

static func nodos_de_rama(rama: String) -> Array:
	var out := []
	for id in NODOS.keys():
		if NODOS[id].rama == rama:
			out.append(id)
	return out

static func coste_rama(rama: String) -> int:
	var s := 0
	for id in nodos_de_rama(rama):
		s += int(NODOS[id].coste)
	return s

static func tiene_requisitos(id: String, investigados: Array) -> bool:
	if not NODOS.has(id):
		return false
	for req in NODOS[id].req:
		if req not in investigados:
			return false
	return true

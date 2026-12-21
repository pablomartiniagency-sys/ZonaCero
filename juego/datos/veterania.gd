extends RefCounted
## D03 · Catálogo de las 72 mejoras permanentes de Veteranía (6 clases × 3 ramas × 4 niveles).
## Fuente: GUIA_DEL_JUEGO.md §5. Cada rama cuesta 1, 2, 2 y 3 méritos en orden (8 por rama).
## Antes de alcanzar la ronda de descubrimiento de un nivel, la casilla permanece oculta
## mostrando únicamente en qué ronda se descubrirá.

const CLASES := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"]
const COSTES := [1, 2, 2, 3] # Suma = 8 méritos por rama

# Rondas de descubrimiento por clase para los niveles 1, 2, 3 y 4 (GUIA_DEL_JUEGO.md §5).
const RONDAS := {
	"voluntario":     [1, 3, 6, 9],
	"exploradora":    [2, 4, 7, 10],
	"cazador":        [3, 5, 8, 11],
	"soldado":        [4, 6, 8, 11],
	"francotiradora": [6, 8, 10, 12],
	"comando":        [8, 9, 11, 12],
}

# 18 ramas (3 por clase) × 4 niveles = 72 mejoras permanentes.
# Cada nivel indica nombre, tipo de bono y valor entero (dano_pct, pv_pct, cad_pct, perf, fuego_pct, blindaje, monedas_pct, muro_pv).
const RAMAS := {
	"voluntario": [
		{"id": "rescate", "nombre": "Rescate", "niveles": [
			{"nombre": "Botiquín rápido", "pv_pct": 6, "muro_pv": 2},
			{"nombre": "Relevo seguro",   "pv_pct": 8, "muro_pv": 3},
			{"nombre": "Cobertura civil", "pv_pct": 10, "muro_pv": 4},
			{"nombre": "Última defensa",  "pv_pct": 14, "muro_pv": 6},
		]},
		{"id": "milicia", "nombre": "Milicia", "niveles": [
			{"nombre": "Tiro firme",      "dano_pct": 5, "cad_pct": 3},
			{"nombre": "Cadencia vecinal","dano_pct": 7, "cad_pct": 4},
			{"nombre": "Fuego coordinado","dano_pct": 9, "cad_pct": 5},
			{"nombre": "Guardia veterana","dano_pct": 12, "cad_pct": 6},
		]},
		{"id": "taller", "nombre": "Taller", "niveles": [
			{"nombre": "Recarga limpia",  "monedas_pct": 4, "dano_pct": 3},
			{"nombre": "Piezas locales",  "monedas_pct": 6, "muro_pv": 3},
			{"nombre": "Munición casera", "dano_pct": 8, "perf": 1},
			{"nombre": "Forja vecinal",   "monedas_pct": 10, "dano_pct": 10},
		]},
	],
	"exploradora": [
		{"id": "sigilo", "nombre": "Sigilo", "niveles": [
			{"nombre": "Paso ligero",     "cad_pct": 5, "pv_pct": 4},
			{"nombre": "Sombra alta",     "cad_pct": 6, "dano_pct": 5},
			{"nombre": "Silenciador pro", "cad_pct": 8, "dano_pct": 8},
			{"nombre": "Fantasma",        "cad_pct": 10, "dano_pct": 12},
		]},
		{"id": "rastreo", "nombre": "Rastreo", "niveles": [
			{"nombre": "Marca veloz",     "dano_pct": 6, "monedas_pct": 4},
			{"nombre": "Ruta de caza",    "dano_pct": 8, "monedas_pct": 5},
			{"nombre": "Blanco débil",    "dano_pct": 10, "blindaje": 8},
			{"nombre": "Cazadora alfa",   "dano_pct": 14, "blindaje": 12},
		]},
		{"id": "vanguardia", "nombre": "Vanguardia", "niveles": [
			{"nombre": "Puesto elevado",  "dano_pct": 5, "cad_pct": 4},
			{"nombre": "Fuego de aviso",  "dano_pct": 8, "cad_pct": 5},
			{"nombre": "Barrido rápido",  "perf": 1, "cad_pct": 6},
			{"nombre": "Punta de lanza",  "dano_pct": 12, "cad_pct": 8},
		]},
	],
	"cazador": [
		{"id": "batida", "nombre": "Batida", "niveles": [
			{"nombre": "Cartucho grueso", "dano_pct": 6},
			{"nombre": "Doble descarga",  "dano_pct": 8, "cad_pct": 4},
			{"nombre": "Abanico cerrado", "dano_pct": 10, "perf": 1},
			{"nombre": "Muro de plomo",   "dano_pct": 14, "cad_pct": 6},
		]},
		{"id": "rastreador", "nombre": "Rastreador", "niveles": [
			{"nombre": "Ojo de monte",    "dano_pct": 5, "monedas_pct": 4},
			{"nombre": "Cebos de horda",  "dano_pct": 7, "monedas_pct": 6},
			{"nombre": "Posta pesada",    "dano_pct": 10, "blindaje": 10},
			{"nombre": "Maestro batida",  "dano_pct": 14, "monedas_pct": 8},
		]},
		{"id": "supervivencia", "nombre": "Supervivencia", "niveles": [
			{"nombre": "Cuero curtido",   "pv_pct": 8, "muro_pv": 3},
			{"nombre": "Templanza",       "pv_pct": 10, "muro_pv": 4},
			{"nombre": "Piel de hierro",  "pv_pct": 12, "muro_pv": 5},
			{"nombre": "Inquebrantable",  "pv_pct": 16, "muro_pv": 8},
		]},
	],
	"soldado": [
		{"id": "baluarte", "nombre": "Baluarte", "niveles": [
			{"nombre": "Parapeto firme",  "pv_pct": 8, "muro_pv": 4},
			{"nombre": "Blindaje táctico","pv_pct": 10, "muro_pv": 5},
			{"nombre": "Línea cerrada",   "pv_pct": 12, "muro_pv": 6},
			{"nombre": "Fortaleza viva",  "pv_pct": 16, "muro_pv": 8},
		]},
		{"id": "supresion", "nombre": "Supresión", "niveles": [
			{"nombre": "Ráfaga estable",  "cad_pct": 5, "dano_pct": 5},
			{"nombre": "Cinta continua",  "cad_pct": 7, "dano_pct": 7},
			{"nombre": "Fuego de zona",   "cad_pct": 9, "perf": 1},
			{"nombre": "Cortina de acero","cad_pct": 12, "dano_pct": 12},
		]},
		{"id": "mando", "nombre": "Mando", "niveles": [
			{"nombre": "Órdenes claras",  "dano_pct": 5, "monedas_pct": 4},
			{"nombre": "Disciplina",      "dano_pct": 7, "pv_pct": 6},
			{"nombre": "Relevo táctico",  "dano_pct": 10, "cad_pct": 6},
			{"nombre": "Sargento mayor",  "dano_pct": 14, "pv_pct": 10},
		]},
	],
	"francotiradora": [
		{"id": "tiradora", "nombre": "Tiradora", "niveles": [
			{"nombre": "Respiración",     "dano_pct": 7},
			{"nombre": "Pulso frío",      "dano_pct": 10, "cad_pct": 4},
			{"nombre": "Cero desvío",     "dano_pct": 12, "cad_pct": 6},
			{"nombre": "Tiro perfecto",   "dano_pct": 16, "cad_pct": 8},
		]},
		{"id": "balistica", "nombre": "Balística", "niveles": [
			{"nombre": "Calibre largo",   "blindaje": 8, "dano_pct": 6},
			{"nombre": "Núcleo sólido",   "blindaje": 10, "perf": 1},
			{"nombre": "Ruptura pesada",  "blindaje": 12, "dano_pct": 10},
			{"nombre": "Perforacero",     "blindaje": 15, "perf": 1},
		]},
		{"id": "apoyo_aereo", "nombre": "Apoyo aéreo", "niveles": [
			{"nombre": "Oteador",         "dano_pct": 6, "monedas_pct": 5},
			{"nombre": "Señalización",    "dano_pct": 8, "fuego_pct": 10},
			{"nombre": "Barrido rotor",   "dano_pct": 12, "fuego_pct": 15},
			{"nombre": "Superioridad",    "dano_pct": 16, "fuego_pct": 20},
		]},
	],
	"comando": [
		{"id": "blindados", "nombre": "Blindados", "niveles": [
			{"nombre": "Plancha frontal", "pv_pct": 10, "muro_pv": 4},
			{"nombre": "Oruga pesada",    "pv_pct": 12, "muro_pv": 6},
			{"nombre": "Torreta cerrada", "pv_pct": 14, "dano_pct": 8},
			{"nombre": "Coloso",          "pv_pct": 18, "muro_pv": 10},
		]},
		{"id": "demolicion", "nombre": "Demolición", "niveles": [
			{"nombre": "Carga hueca",     "dano_pct": 7, "blindaje": 8},
			{"nombre": "Onda expansiva",  "dano_pct": 10, "fuego_pct": 10},
			{"nombre": "Cráter",          "dano_pct": 12, "blindaje": 12},
			{"nombre": "Arrasamiento",    "dano_pct": 18, "fuego_pct": 20},
		]},
		{"id": "artilleria", "nombre": "Artillería", "niveles": [
			{"nombre": "Mortero rápido",  "cad_pct": 6, "dano_pct": 6},
			{"nombre": "Salva guiada",    "cad_pct": 8, "dano_pct": 8},
			{"nombre": "Fuego de barrera","cad_pct": 10, "perf": 1},
			{"nombre": "Lluvia de obuses","cad_pct": 12, "dano_pct": 15},
		]},
	],
}

static func total_mejoras() -> int:
	var n := 0
	for c in CLASES:
		for rama in RAMAS[c]:
			n += rama.niveles.size()
	return n

static func ronda_descubrimiento(clase: String, nivel_idx: int) -> int:
	if not RONDAS.has(clase) or nivel_idx < 0 or nivel_idx >= 4:
		return 99
	return int(RONDAS[clase][nivel_idx])

static func coste_nivel(nivel_idx: int) -> int:
	if nivel_idx < 0 or nivel_idx >= COSTES.size():
		return 999
	return int(COSTES[nivel_idx])

static func buscar_rama(clase: String, rama_id: String) -> Dictionary:
	if not RAMAS.has(clase):
		return {}
	for r in RAMAS[clase]:
		if r.id == rama_id:
			return r
	return {}

extends RefCounted
## D06 · Evolución visual y de interfaz de Refugio a Mando (4 eras según 0..24 lugares reconstruidos)
## y progresión de los 8 rangos del jugador (Recluta -> General por medallas regionales + niveles Base).
## Separa estrictamente el NIVEL CONSTRUIDO de la fortificación del DAÑO ACTUAL recibido en combate.

const ERAS := [
	{
		"id": "refugio",
		"nivel": 0,
		"nombre": "Refugio",
		"min_lugares": 0,
		"max_lugares": 4,
		"material": "Madera y sacos civiles",
		"resistencia_base": 14,
		"color_base": Color("7d5336"),
		"color_borde": Color("d99b52"),
		"color_acento": Color("ffc05c"),
		"color_panel": Color("161f29"),
	},
	{
		"id": "puesto",
		"nivel": 1,
		"nombre": "Puesto avanzado",
		"min_lugares": 5,
		"max_lugares": 10,
		"material": "Chapa remachada y alambre",
		"resistencia_base": 70,
		"color_base": Color("546775"),
		"color_borde": Color("a4b8c4"),
		"color_acento": Color("ffbe56"),
		"color_panel": Color("13212f"),
	},
	{
		"id": "operaciones",
		"nivel": 2,
		"nombre": "Operaciones",
		"min_lugares": 11,
		"max_lugares": 16,
		"material": "Hormigón táctico y focos cian",
		"resistencia_base": 100,
		"color_base": Color("3f586e"),
		"color_borde": Color("66dfff"),
		"color_acento": Color("66dfff"),
		"color_panel": Color("0e1e2e"),
	},
	{
		"id": "mando",
		"nivel": 3,
		"nombre": "Mando",
		"min_lugares": 17,
		"max_lugares": 24,
		"material": "Búnker blindado y consola central",
		"resistencia_base": 140,
		"color_base": Color("2d4257"),
		"color_borde": Color("ffd469"),
		"color_acento": Color("ffd469"),
		"color_panel": Color("0a1826"),
	},
]

# Ocho rangos independientes (GUIA_DEL_JUEGO.md §6: Recluta -> General).
# Puntos = medallas regionales (0..4) + niveles de tecnología Base (0..12) = 0..16.
const RANGOS := [
	{"indice": 0, "nombre": "Recluta",    "min_pts": 0,  "insignia": "I"},
	{"indice": 1, "nombre": "Cabo",       "min_pts": 1,  "insignia": "II"},
	{"indice": 2, "nombre": "Sargento",   "min_pts": 3,  "insignia": "III"},
	{"indice": 3, "nombre": "Teniente",   "min_pts": 5,  "insignia": "IV"},
	{"indice": 4, "nombre": "Capitán",    "min_pts": 7,  "insignia": "V"},
	{"indice": 5, "nombre": "Comandante", "min_pts": 10, "insignia": "VI"},
	{"indice": 6, "nombre": "Coronel",    "min_pts": 13, "insignia": "VII"},
	{"indice": 7, "nombre": "General",    "min_pts": 16, "insignia": "VIII"},
]

static func era_por_lugares(lugares: int) -> Dictionary:
	var n := clampi(lugares, 0, 24)
	for e in ERAS:
		if n >= int(e.min_lugares) and n <= int(e.max_lugares):
			return e.duplicate(true)
	return ERAS[0].duplicate(true)

static func rango_por_puntos(puntos: int) -> Dictionary:
	var pts := maxi(0, puntos)
	var actual: Dictionary = RANGOS[0]
	var siguiente := {}
	for i in RANGOS.size():
		if pts >= int(RANGOS[i].min_pts):
			actual = RANGOS[i]
			siguiente = RANGOS[i + 1] if i + 1 < RANGOS.size() else {}
	var faltan := maxi(0, int(siguiente.min_pts) - pts) if not siguiente.is_empty() else 0
	var explicacion := "Rango máximo alcanzado." if siguiente.is_empty() else (
		"Falta 1 pt para %s (medallas o Base)." % str(siguiente.nombre) if faltan == 1 else
		"Faltan %d pts para %s (medallas o Base)." % [faltan, str(siguiente.nombre)])
	return {
		"indice": int(actual.indice),
		"nombre": str(actual.nombre),
		"insignia": str(actual.insignia),
		"puntos": pts,
		"siguiente": str(siguiente.get("nombre", "")),
		"faltan": faltan,
		"explicacion": explicacion,
	}

## Clasifica el daño actual de un tramo SIN alterar jamás el nivel construido.
static func estado_dano_tramo(pv: int, pv_max: int) -> String:
	if pv <= 0:
		return "brecha"
	var pct := int(floor(float(pv * 100) / float(maxi(1, pv_max))))
	if pct <= 30:
		return "critico"
	if pct <= 65:
		return "desgastado"
	return "intacto"

## Construye la instantánea completa de fortificación separando nivel construido de daño actual.
static func estado_fortificacion(lugares: int, pv_tramos: Array, pv_max: int, refuerzo_extra: int = 0) -> Dictionary:
	var era := era_por_lugares(lugares)
	var tramos_info := []
	var brechas := 0
	var danados := 0
	for i in pv_tramos.size():
		var pv := clampi(int(pv_tramos[i]), 0, maxi(1, pv_max))
		var est := estado_dano_tramo(pv, pv_max)
		if est == "brecha":
			brechas += 1
		elif est != "intacto":
			danados += 1
		tramos_info.append({
			"indice": i,
			"pv": pv,
			"pv_max": pv_max,
			"pct": int(floor(float(pv * 100) / float(maxi(1, pv_max)))),
			"dano_estado": est,
		})
	return {
		"nivel_construido": int(era.nivel),
		"era_id": str(era.id),
		"era_nombre": str(era.nombre),
		"material": str(era.material),
		"lugares": clampi(lugares, 0, 24),
		"refuerzo_extra": maxi(0, refuerzo_extra),
		"pv_max": maxi(1, pv_max),
		"brechas": brechas,
		"danados": danados,
		"tramos": tramos_info,
	}

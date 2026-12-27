extends RefCounted
## Catálogo integral de la campaña 0.5 · 4 Regiones · 12 Zonas · 1–4 Carriles ·
## 8 Minijefes + 4 Jefes Regionales (hasta La Reina) · 24 Lugares reconstruidos · 12 Pasivas.

const REGIONES := [
	{
		"id": "aldeas",
		"nombre": "Aldeas",
		"carriles": 1,
		"zonas": [0, 1, 2],
		"jefe": "El Leñador",
		"horario": "Atardecer",
		"color": Color("ffbf54"),
		"cielo_top": Color("1a263b"),
		"cielo_bot": Color("47313d"),
		"suelo": Color("3b2c25"),
		"fondo": "aldeas",
	},
	{
		"id": "pueblos",
		"nombre": "Pueblos",
		"carriles": 2,
		"zonas": [3, 4, 5],
		"jefe": "El Incendiario",
		"horario": "Ocaso tormentoso",
		"color": Color("ff8c42"),
		"cielo_top": Color("161e34"),
		"cielo_bot": Color("4e2b2b"),
		"suelo": Color("302c32"),
		"fondo": "pueblos",
	},
	{
		"id": "ciudades",
		"nombre": "Ciudades",
		"carriles": 3,
		"zonas": [6, 7, 8],
		"jefe": "El Alcaide",
		"horario": "Noche lluviosa",
		"color": Color("5ad2f4"),
		"cielo_top": Color("0b1526"),
		"cielo_bot": Color("1a3245"),
		"suelo": Color("1f2630"),
		"fondo": "ciudades",
	},
	{
		"id": "metropolis",
		"nombre": "Metrópolis",
		"carriles": 4,
		"zonas": [9, 10, 11],
		"jefe": "La Reina",
		"horario": "Amanecer carmesí",
		"color": Color("e06cff"),
		"cielo_top": Color("1e122c"),
		"cielo_bot": Color("6a2841"),
		"suelo": Color("241e28"),
		"fondo": "metropolis",
	},
]

const ENEMIGOS := {
	"caminante": {"nombre": "Caminante", "vida": 12, "avance": 4, "dano": 2, "cadencia": 60, "monedas": 1, "blindado": false, "mutante": false, "corredor": false},
	"corredor": {"nombre": "Corredor", "vida": 10, "avance": 7, "dano": 3, "cadencia": 48, "monedas": 1, "blindado": false, "mutante": false, "corredor": true},
	"blindado": {"nombre": "Blindado", "vida": 34, "avance": 3, "dano": 5, "cadencia": 84, "monedas": 2, "blindado": true, "mutante": false, "corredor": false},
	"mutante": {"nombre": "Mutante", "vida": 76, "avance": 2, "dano": 8, "cadencia": 96, "monedas": 3, "blindado": false, "mutante": true, "corredor": false},
}

const ZONAS := [
	{
		"indice": 0, "id": "el_pinar", "nombre": "El Pinar", "region": 0, "carriles": 1,
		"foco": "Aserradero", "cierre": "Aserradero sellado", "reutilizacion": "Carpintería comunitaria",
		"amenaza": "Caminantes y primer duelo contra El Velocista",
		"enemigos": ["caminante"], "especiales": ["avalancha"],
		"lugares": ["Cabaña del guarda", "Torre de agua"],
		"pasiva": {"id": "taller_pinar", "nombre": "Taller del Pinar", "desc": "-5 % XP necesaria por nivel en batalla", "efecto": {"xp_pct": 5}},
		"mapa_pos": Vector2(180, 560),
		"lider": {
			"nombre": "El Velocista", "es_regional": false, "vida": 342, "tramo": 1, "color": Color("ff8e47"), "escala": 1.0,
			"fases": ["ASALTO"],
			"ataques": [
				{"nombre": "Carga relámpago", "umbral": 85, "aviso": 84, "dano": 14},
				{"nombre": "Zarpazo doble", "umbral": 58, "aviso": 72, "dano": 10},
				{"nombre": "Carga relámpago", "umbral": 30, "aviso": 84, "dano": 14},
				{"nombre": "Zarpazo doble", "umbral": 0, "aviso": 90, "dano": 12},
			],
		},
	},
	{
		"indice": 1, "id": "las_eras", "nombre": "Las Eras", "region": 0, "carriles": 1,
		"foco": "Granero", "cierre": "Granero sellado", "reutilizacion": "Granero de víveres",
		"amenaza": "Corredores veloces (respuesta: Exploradora)",
		"enemigos": ["caminante", "corredor"], "especiales": ["estampida"],
		"lugares": ["Molino de viento", "Silo de grano"],
		"pasiva": {"id": "silo_eras", "nombre": "Silo de Las Eras", "desc": "+10 monedas iniciales al salir a expedición", "efecto": {"monedas_ini": 10}},
		"mapa_pos": Vector2(315, 455),
		"lider": {
			"nombre": "El Gigante", "es_regional": false, "vida": 820, "tramo": 1, "color": Color("d69658"), "escala": 1.15,
			"fases": ["DEMOLICIÓN"],
			"ataques": [
				{"nombre": "Puñetazo", "umbral": 100, "aviso": 90, "dano": 18},
				{"nombre": "Pisotón", "umbral": 65, "aviso": 76, "dano": 19},
				{"nombre": "Aplastamiento", "umbral": 31, "aviso": 65, "dano": 22},
			],
		},
	},
	{
		"indice": 2, "id": "valle_verde", "nombre": "Valle Verde", "region": 0, "carriles": 1,
		"foco": "Mina", "cierre": "Mina sellada", "reutilizacion": "Forja y cantera segura",
		"amenaza": "Escupitajos de ácido + Jefe regional en 3 fases",
		"enemigos": ["caminante", "corredor"], "especiales": ["estampida", "acido"],
		"lugares": ["Puente del río", "Herrería del valle"],
		"pasiva": {"id": "forja_valle", "nombre": "Forja del Valle", "desc": "+8 % daño base para todo el pelotón", "efecto": {"dano_pct": 8}},
		"mapa_pos": Vector2(455, 535),
		"lider": {
			"nombre": "El Leñador", "es_regional": true, "vida": 1420, "tramo": 1, "color": Color("ff5c3a"), "escala": 1.24,
			"fases": ["TALA", "ASTILLAS", "FURIA"],
			"ataques": [
				{"nombre": "Tala", "umbral": 100, "aviso": 96, "dano": 17},
				{"nombre": "Corte bajo", "umbral": 84, "aviso": 72, "dano": 14},
				{"nombre": "Hacha doble", "umbral": 66, "aviso": 76, "dano": 9, "doble": true},
				{"nombre": "Astillas", "umbral": 50, "aviso": 65, "dano": 6, "doble": true},
				{"nombre": "Furia", "umbral": 33, "aviso": 58, "dano": 22},
				{"nombre": "Golpe de gracia", "umbral": 15, "aviso": 60, "dano": 24},
			],
		},
	},
	{
		"indice": 3, "id": "piedralba", "nombre": "Piedralba", "region": 1, "carriles": 2,
		"foco": "Puerta de la villa", "cierre": "Puerta sellada", "reutilizacion": "Puesto comercial de Piedralba",
		"amenaza": "2 carriles + Blindados con coraza (-50 % daño)",
		"enemigos": ["caminante", "corredor", "blindado"], "especiales": ["avalancha"],
		"lugares": ["Posada de piedra", "Ayuntamiento"],
		"pasiva": {"id": "armeria_piedralba", "nombre": "Armería de Piedralba", "desc": "+10 % penetración contra Blindados", "efecto": {"perforacion_extra": 1}},
		"mapa_pos": Vector2(595, 395),
		"lider": {
			"nombre": "El Escudero", "es_regional": false, "vida": 3600, "tramo": 1, "color": Color("69b6ff"), "escala": 1.18,
			"fases": ["MURO DE ACERO"],
			"ataques": [
				{"nombre": "Carga de escudo", "umbral": 100, "aviso": 84, "dano": 19},
				{"nombre": "Golpe de porra", "umbral": 64, "aviso": 72, "dano": 22},
				{"nombre": "Ariete blindado", "umbral": 30, "aviso": 66, "dano": 26},
			],
		},
	},
	{
		"indice": 4, "id": "san_roman", "nombre": "San Román", "region": 1, "carriles": 2,
		"foco": "Mercado", "cierre": "Mercado sellado", "reutilizacion": "Mercado de suministros",
		"amenaza": "Doble presión en 2 carriles con Blindados y Corredores",
		"enemigos": ["caminante", "corredor", "blindado"], "especiales": ["estampida", "avalancha"],
		"lugares": ["Plaza del reloj", "Botica antigua"],
		"pasiva": {"id": "botica_san_roman", "nombre": "Botica de San Román", "desc": "+10 % vida máxima del pelotón", "efecto": {"vida_pct": 10}},
		"mapa_pos": Vector2(725, 505),
		"lider": {
			"nombre": "El Carnicero", "es_regional": false, "vida": 5400, "tramo": 2, "color": Color("f05454"), "escala": 1.22,
			"fases": ["DESPIECE"],
			"ataques": [
				{"nombre": "Gancho pesado", "umbral": 100, "aviso": 82, "dano": 23},
				{"nombre": "Tajo doble", "umbral": 62, "aviso": 70, "dano": 14, "doble": true},
				{"nombre": "Frenesí sangriento", "umbral": 28, "aviso": 62, "dano": 31},
			],
		},
	},
	{
		"indice": 5, "id": "puerto_viejo", "nombre": "Puerto Viejo", "region": 1, "carriles": 2,
		"foco": "Almacén del muelle", "cierre": "Muelle sellado", "reutilizacion": "Puerto de abastecimiento",
		"amenaza": "Cerco portuario · 2 carriles · Jefe Regional en 3 fases",
		"enemigos": ["caminante", "corredor", "blindado"], "especiales": ["estampida", "acido"],
		"lugares": ["Faro costero", "Lonja del muelle"],
		"pasiva": {"id": "faro_puerto", "nombre": "Faro del Puerto", "desc": "+15 % daño de fuego y explosiones", "efecto": {"fuego_pct": 15}},
		"mapa_pos": Vector2(855, 365),
		"lider": {
			"nombre": "El Incendiario", "es_regional": true, "vida": 8500, "tramo": 1, "color": Color("ff6e26"), "escala": 1.28,
			"fases": ["IGNICIÓN", "LLAMARADA", "INFERNO"],
			"ataques": [
				{"nombre": "Bidón ardiente", "umbral": 100, "aviso": 92, "dano": 25},
				{"nombre": "Ráfaga térmica", "umbral": 82, "aviso": 76, "dano": 21},
				{"nombre": "Lanzallamas doble", "umbral": 66, "aviso": 74, "dano": 14, "doble": true},
				{"nombre": "Lluvia de brasas", "umbral": 48, "aviso": 66, "dano": 13, "doble": true},
				{"nombre": "Estallido de fuel", "umbral": 32, "aviso": 60, "dano": 34},
				{"nombre": "Tormenta ígnea", "umbral": 14, "aviso": 58, "dano": 36},
			],
		},
	},
	{
		"indice": 6, "id": "rio_claro", "nombre": "Río Claro", "region": 2, "carriles": 3,
		"foco": "Paso del puente", "cierre": "Puente sellado", "reutilizacion": "Central hidroeléctrica",
		"amenaza": "3 carriles + Mutantes gigantes (Muro de carne)",
		"enemigos": ["caminante", "corredor", "blindado", "mutante"], "especiales": ["muro_carne", "avalancha"],
		"lugares": ["Estación fluvial", "Presa de Río Claro"],
		"pasiva": {"id": "central_rio", "nombre": "Central de Río Claro", "desc": "+10 % velocidad de disparo del pelotón", "efecto": {"cadencia_pct": 10}},
		"mapa_pos": Vector2(975, 485),
		"lider": {
			"nombre": "El Acechador", "es_regional": false, "vida": 10300, "tramo": 2, "color": Color("4de1c1"), "escala": 1.18,
			"fases": ["SOMBRA"],
			"ataques": [
				{"nombre": "Salto sombrío", "umbral": 100, "aviso": 74, "dano": 28},
				{"nombre": "Garra rápida", "umbral": 62, "aviso": 62, "dano": 17, "doble": true},
				{"nombre": "Emboscada letal", "umbral": 28, "aviso": 56, "dano": 36},
			],
		},
	},
	{
		"indice": 7, "id": "santa_lucia", "nombre": "Santa Lucía", "region": 2, "carriles": 3,
		"foco": "Acceso de ambulancias", "cierre": "Urgencias selladas", "reutilizacion": "Hospital de campaña",
		"amenaza": "3 carriles · Mutantes + Escupitajos tóxicos + Blindados",
		"enemigos": ["caminante", "corredor", "blindado", "mutante"], "especiales": ["muro_carne", "acido"],
		"lugares": ["Hospital Santa Lucía", "Helipuerto sanitario"],
		"pasiva": {"id": "clinica_santa_lucia", "nombre": "Clínica Santa Lucía", "desc": "Cura +4 PV al pelotón cada 10 bajas", "efecto": {"cura_cada_10": 4}},
		"mapa_pos": Vector2(1095, 360),
		"lider": {
			"nombre": "El Cirujano", "es_regional": false, "vida": 14300, "tramo": 1, "color": Color("79ff9e"), "escala": 1.24,
			"fases": ["INFECCIÓN"],
			"ataques": [
				{"nombre": "Bisturí tóxico", "umbral": 100, "aviso": 78, "dano": 30},
				{"nombre": "Descarga química", "umbral": 60, "aviso": 68, "dano": 20, "doble": true},
				{"nombre": "Incisión crítica", "umbral": 26, "aviso": 60, "dano": 39},
			],
		},
	},
	{
		"indice": 8, "id": "costa_norte", "nombre": "Costa Norte", "region": 2, "carriles": 3,
		"foco": "Aparcamiento", "cierre": "Aparcamiento sellado", "reutilizacion": "Arsenal del distrito",
		"amenaza": "Cerco urbano · 3 carriles · Jefe Regional en 3 fases",
		"enemigos": ["caminante", "corredor", "blindado", "mutante"], "especiales": ["avalancha", "muro_carne", "acido"],
		"lugares": ["Comisaría norte", "Dique costero"],
		"pasiva": {"id": "arsenal_costa", "nombre": "Arsenal Costa Norte", "desc": "+15 % daño contra Minijefes y Jefes", "efecto": {"dano_jefes_pct": 15}},
		"mapa_pos": Vector2(1210, 485),
		"lider": {
			"nombre": "El Alcaide", "es_regional": true, "vida": 21200, "tramo": 2, "color": Color("47b8ff"), "escala": 1.32,
			"fases": ["CONFINAMIENTO", "DESCARGA", "SENTENCIA"],
			"ataques": [
				{"nombre": "Bastón eléctrico", "umbral": 100, "aviso": 88, "dano": 31},
				{"nombre": "Barrido antidisturbios", "umbral": 83, "aviso": 74, "dano": 26},
				{"nombre": "Arco de voltaje", "umbral": 66, "aviso": 72, "dano": 19, "doble": true},
				{"nombre": "Granada aturdidora", "umbral": 48, "aviso": 66, "dano": 17, "doble": true},
				{"nombre": "Maza del penal", "umbral": 32, "aviso": 60, "dano": 40},
				{"nombre": "Sentencia máxima", "umbral": 15, "aviso": 58, "dano": 43},
			],
		},
	},
	{
		"indice": 9, "id": "nueva_aurora", "nombre": "Nueva Aurora", "region": 3, "carriles": 4,
		"foco": "Metro", "cierre": "Metro sellado", "reutilizacion": "Red de tránsito segura",
		"amenaza": "4 carriles · Superhorda metropolitana + Mutantes",
		"enemigos": ["caminante", "corredor", "blindado", "mutante"], "especiales": ["superhorda", "muro_carne"],
		"lugares": ["Torres de Aurora", "Subestación eléctrica"],
		"pasiva": {"id": "red_aurora", "nombre": "Red Nueva Aurora", "desc": "+15 % monedas por cada baja", "efecto": {"monedas_pct": 15}},
		"mapa_pos": Vector2(1315, 345),
		"lider": {
			"nombre": "El Coloso", "es_regional": false, "vida": 24500, "tramo": 2, "color": Color("c786ff"), "escala": 1.34,
			"fases": ["SEÍSMO"],
			"ataques": [
				{"nombre": "Embestida colosal", "umbral": 100, "aviso": 86, "dano": 35},
				{"nombre": "Onda sísmica", "umbral": 60, "aviso": 72, "dano": 22, "doble": true},
				{"nombre": "Demolición total", "umbral": 25, "aviso": 62, "dano": 45},
			],
		},
	},
	{
		"indice": 10, "id": "ciudad_central", "nombre": "Ciudad Central", "region": 3, "carriles": 4,
		"foco": "Estación central", "cierre": "Estación sellada", "reutilizacion": "Cuartel logístico central",
		"amenaza": "4 carriles · Oleadas combinadas y presión máxima",
		"enemigos": ["caminante", "corredor", "blindado", "mutante"], "especiales": ["superhorda", "estampida", "acido"],
		"lugares": ["Plaza Mayor", "Museo de la Ciudad"],
		"pasiva": {"id": "cuartel_central", "nombre": "Cuartel Central", "desc": "+20 % resistencia máxima de barricada", "efecto": {"muro_pct": 20}},
		"mapa_pos": Vector2(1395, 495),
		"lider": {
			"nombre": "La Matriarca", "es_regional": false, "vida": 29800, "tramo": 3, "color": Color("ff5cc8"), "escala": 1.34,
			"fases": ["ENJAMBRE"],
			"ataques": [
				{"nombre": "Látigo óseo", "umbral": 100, "aviso": 78, "dano": 37},
				{"nombre": "Alarido del enjambre", "umbral": 62, "aviso": 68, "dano": 24, "doble": true},
				{"nombre": "Desgarro real", "umbral": 26, "aviso": 58, "dano": 49},
			],
		},
	},
	{
		"indice": 11, "id": "ultimo_bastion", "nombre": "Último Bastión", "region": 3, "carriles": 4,
		"foco": "Búnker", "cierre": "Búnker sellado · Centro de Mando", "reutilizacion": "Centro de Mando de la Humanidad",
		"amenaza": "Superhorda final de 4 carriles + La Reina (3 fases)",
		"enemigos": ["caminante", "corredor", "blindado", "mutante"], "especiales": ["superhorda", "muro_carne", "acido"],
		"lugares": ["Búnker → Centro de Mando", "Monumento del Amanecer"],
		"pasiva": {"id": "radio_bastion", "nombre": "Radio del Bastión", "desc": "Empiezas cada expedición con +1 Voluntario extra", "efecto": {"voluntario_extra": 1}},
		"mapa_pos": Vector2(1475, 365),
		"lider": {
			"nombre": "La Reina", "es_regional": true, "vida": 42000, "tramo": 2, "color": Color("ff3b9a"), "escala": 1.48,
			"fases": ["DESPERTAR", "CRISTALIZACIÓN", "CORONA CARMESÍ"],
			"ataques": [
				{"nombre": "Lanza de cristal", "umbral": 100, "aviso": 88, "dano": 41},
				{"nombre": "Grito de la colmena", "umbral": 86, "aviso": 76, "dano": 33},
				{"nombre": "Zarpazo soberano", "umbral": 72, "aviso": 72, "dano": 24, "doble": true},
				{"nombre": "Lluvia de esquirlas", "umbral": 58, "aviso": 68, "dano": 24, "doble": true},
				{"nombre": "Pulso carmesí", "umbral": 44, "aviso": 64, "dano": 46},
				{"nombre": "Erupción del núcleo", "umbral": 30, "aviso": 62, "dano": 28, "doble": true},
				{"nombre": "Juicio de la Reina", "umbral": 16, "aviso": 58, "dano": 56},
			],
		},
	},
]

# Estado persistente de la campaña mundial (12 zonas, 24 lugares, 12 pasivas, victorias finales)
var zonas_liberadas: Array[int] = []
var pasivas_recogidas: Array[String] = []
var campana_completada := false
var expediciones_completadas := 0
var bunker_centro_mando := false

func reiniciar() -> void:
	zonas_liberadas.clear()
	pasivas_recogidas.clear()
	campana_completada = false
	expediciones_completadas = 0
	bunker_centro_mando = false

func registrar_victoria_zona(z: int) -> Dictionary:
	var primera_vez := false
	if z >= 0 and z < ZONAS.size() and z not in zonas_liberadas:
		zonas_liberadas.append(z)
		zonas_liberadas.sort()
		primera_vez = true
	var fin_campana := false
	if z == 11:
		if not campana_completada:
			fin_campana = true
		campana_completada = true
		bunker_centro_mando = true
		expediciones_completadas += 1
	return {
		"primera_vez": primera_vez,
		"fin_campana": fin_campana,
		"lugares": lugares_reconstruidos(),
	}

func zona_liberada(z: int) -> bool:
	return z in zonas_liberadas

func lugares_de_zona(z: int) -> int:
	if z < 0 or z >= ZONAS.size():
		return 0
	if not zona_liberada(z):
		return 0
	# El primer lugar se recupera al liberar la zona; el segundo al liberar la siguiente o completar la campaña.
	if campana_completada or zona_liberada(z + 1):
		return 2
	return 1

func lugares_reconstruidos() -> int:
	var total := 0
	for z in ZONAS.size():
		total += lugares_de_zona(z)
	return mini(24, total)

func pasiva_disponible(z: int) -> bool:
	if z < 0 or z >= ZONAS.size():
		return false
	var pid: String = str(ZONAS[z].pasiva.id)
	return lugares_de_zona(z) >= 2 and pid not in pasivas_recogidas

func recoger_pasiva(z: int) -> Dictionary:
	if not pasiva_disponible(z):
		return {"ok": false, "motivo": "Aún no completada o ya recogida"}
	var info: Dictionary = ZONAS[z].pasiva
	pasivas_recogidas.append(str(info.id))
	return {"ok": true, "pasiva": info}

func bonos_pasivas() -> Dictionary:
	var out := {
		"xp_pct": 0, "monedas_ini": 0, "dano_pct": 0, "perforacion_extra": 0,
		"vida_pct": 0, "fuego_pct": 0, "cadencia_pct": 0, "cura_cada_10": 0,
		"dano_jefes_pct": 0, "monedas_pct": 0, "muro_pct": 0, "voluntario_extra": 0,
	}
	for z_info in ZONAS:
		var p_id: String = str(z_info.pasiva.id)
		if p_id in pasivas_recogidas:
			var ef: Dictionary = z_info.pasiva.efecto
			for k in ef:
				out[k] = int(out.get(k, 0)) + int(ef[k])
	return out

func guardar() -> Dictionary:
	return {
		"zonas_liberadas": zonas_liberadas.duplicate(),
		"pasivas_recogidas": pasivas_recogidas.duplicate(),
		"campana_completada": campana_completada,
		"expediciones_completadas": expediciones_completadas,
		"bunker_mando": bunker_centro_mando,
	}

func cargar(d: Variant) -> bool:
	reiniciar()
	if not d is Dictionary:
		return false
	for z in d.get("zonas_liberadas", []):
		var zi := int(z)
		if zi >= 0 and zi < ZONAS.size() and zi not in zonas_liberadas:
			zonas_liberadas.append(zi)
	zonas_liberadas.sort()
	for pid in d.get("pasivas_recogidas", []):
		var ps := str(pid)
		if ps not in pasivas_recogidas:
			pasivas_recogidas.append(ps)
	campana_completada = bool(d.get("campana_completada", false))
	expediciones_completadas = int(d.get("expediciones_completadas", 0))
	bunker_centro_mando = bool(d.get("bunker_mando", campana_completada))
	return true

static func zona_info(z: int) -> Dictionary:
	return ZONAS[clampi(z, 0, ZONAS.size() - 1)]

static func region_info(z: int) -> Dictionary:
	var r_idx: int = int(zona_info(z).region)
	return REGIONES[clampi(r_idx, 0, REGIONES.size() - 1)]

static func carriles_zona(z: int) -> int:
	return int(zona_info(z).carriles)

static func rutas_para_carriles(carriles: int) -> Array:
	match carriles:
		1: return [1, 0, 2, 1, 2, 1, 0, 1]
		2: return [0, 2, 1, 3, 0, 3, 2, 1]
		3: return [0, 2, 4, 1, 3, 5, 2, 4, 0, 3]
		_: return [0, 2, 4, 6, 1, 3, 5, 7, 2, 5, 0, 7]

const HORDA_ESCALA := [
	180, 198, 416,
	2500, 8500, 25000,
	120000, 450000, 1800000,
	5000000, 12000000, 24000000,
]

# Recompensa por superar el duelo, después del último contraataque.
# En Aldeas permite reunir las 160 del rifle incluso reforzando los sacos.
# Los saltos regionales financian una nueva clase o especializar al pelotón.
const PREMIO_LIDER := [30, 65, 160, 170, 240, 450, 480, 620, 950, 1000, 1250, 1600]

# Pasos entre tandas, una criatura por carril. Al abrir un nuevo carril
# se espacian las tandas para dar tiempo a adaptarse al nuevo frente.
const CADENCIA_TANDAS := [15, 14, 12, 16, 15, 14, 17, 15, 14]

static func horda_total_zona(z: int) -> int:
	return int(HORDA_ESCALA[clampi(z, 0, HORDA_ESCALA.size() - 1)])

static func formato_horda(n: int) -> String:
	if n >= 1000000:
		var m := float(n) / 1000000.0
		return ("%.1f M" % m).replace(".", ",")
	if n >= 10000:
		var k := float(n) / 1000.0
		return ("%.1f K" % k).replace(".", ",")
	if n >= 1000:
		var miles := int(n / 1000)
		var resto := n % 1000
		return "%d.%03d" % [miles, resto]
	return str(n)

static func formato_horda_exacto(n: int) -> String:
	var s := str(maxi(0, n))
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "." + out
		out = s[i] + out
		cnt += 1
	return out

static func oleada_zona(z: int) -> Dictionary:
	var zi := clampi(z, 0, 11)
	var carriles := carriles_zona(zi)
	# En Pueblos/Ciudades/Metrópolis la oleada entra en ráfagas simultáneas por todos los carriles
	# desde el segundo 0 para ver una marea continua corriendo hacia las defensas.
	var rafaga := carriles
	var cadencia: int = CADENCIA_TANDAS[maxi(0, zi - 3)]
	var grupos := 14 + (zi - 3) * 2
	var lentos := 14 + (zi - 3)
	var rapidos := 8 + (zi - 3)
	var blindados := 5 + (zi - 3) * 2
	var mutantes := 3 + (zi - 6) * 2 if zi >= 6 else 0
	var fila := lentos + rapidos + blindados + mutantes
	var avanzadilla := 24 + carriles * 10
	var inicio := 120 # La gran oleada multi-carril arranca a los 2 s (nada de carretera vacía)
	var ciclo := maxi(75, 130 - (zi - 3) * 6)
	var pausa := 3 if zi < 6 else 2
	return {
		"cantidad": horda_total_zona(zi) if zi == 11 else avanzadilla + grupos * fila,
		"horda_total": horda_total_zona(zi),
		"rafaga": rafaga,
		"distancia": 1240,
		"variacion": 64,
		"inicio": inicio,
		"ciclo": ciclo,
		"pausa": pausa,
		"fila": fila,
		"lentos": lentos,
		"rapidos": rapidos,
		"blindados": blindados,
		"mutantes": mutantes,
		"avanzadilla": avanzadilla,
		"duracion": inicio + floori(float(grupos - 1) * float(ciclo) / float(maxi(1, rafaga))) + fila * pausa,
		"intervalo": cadencia,
		"rutas": rutas_para_carriles(carriles),
		"carriles": carriles,
		"zona": zi,
	}

static func tipo_enemigo_en_oleada(ola: Dictionary, n: int) -> String:
	var av: int = int(ola.get("avanzadilla", 18))
	if n <= av:
		if int(ola.get("blindados", 0)) > 0 and n % 5 == 0:
			return "blindado"
		if int(ola.get("mutantes", 0)) > 0 and n % 7 == 0:
			return "mutante"
		if int(ola.get("rapidos", 0)) > 0 and n % 3 == 0:
			return "corredor"
		return "caminante"
	var idx := (n - av - 1) % maxi(1, int(ola.get("fila", 30)))
	var l: int = int(ola.get("lentos", 20))
	var r: int = int(ola.get("rapidos", 8))
	var b: int = int(ola.get("blindados", 0))
	if idx < l:
		return "caminante"
	if idx < l + r:
		return "corredor"
	if idx < l + r + b:
		return "blindado"
	return "mutante"

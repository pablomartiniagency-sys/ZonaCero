extends RefCounted
## Catálogo unificado de zonas (0..11). Conserva exactas las zonas 0..2 de Aldeas para pruebas C02–C06
## y delega las zonas 3..11 (Pueblos, Ciudades, Metrópolis) en CampanaMundial.
const E := preload("res://datos/eras.gd")
const Mundo := preload("res://datos/campana_mundial.gd")
const NOMBRES := [
	"El Pinar", "Las Eras", "Valle Verde",
	"Piedralba", "San Román", "Puerto Viejo",
	"Río Claro", "Santa Lucía", "Costa Norte",
	"Nueva Aurora", "Ciudad Central", "Último Bastión",
]
const FOCOS := [
	"Aserradero", "Granero", "Mina",
	"Puerta de la villa", "Mercado", "Almacén del muelle",
	"Paso del puente", "Acceso de ambulancias", "Aparcamiento",
	"Metro", "Estación central", "Búnker",
]
const CIERRES := [
	"Aserradero sellado", "Granero sellado", "Mina sellada",
	"Puerta sellada", "Mercado sellado", "Muelle sellado",
	"Puente sellado", "Urgencias selladas", "Aparcamiento sellado",
	"Metro sellado", "Estación sellada", "Búnker sellado · Centro de Mando",
]
const LIDERES := [
	"El Velocista", "El Gigante", "El Leñador",
	"El Escudero", "El Carnicero", "El Incendiario",
	"El Acechador", "El Cirujano", "El Alcaide",
	"El Coloso", "La Matriarca", "La Reina",
]
const GIGANTE := {"nombre":"El Gigante","vida":820,"tramo":1,"ataques":[
	{"nombre":"Puñetazo","umbral":100,"aviso":90,"dano":18},
	{"nombre":"Pisotón","umbral":65,"aviso":76,"dano":19},
	{"nombre":"Aplastamiento","umbral":31,"aviso":65,"dano":22}]}
const LENADOR := {"nombre":"El Leñador","vida":1420,"tramo":1,"ataques":[
	{"nombre":"Tala","umbral":100,"aviso":96,"dano":17},
	{"nombre":"Corte bajo","umbral":84,"aviso":72,"dano":14},
	{"nombre":"Hacha doble","umbral":66,"aviso":76,"dano":9,"doble":true},
	{"nombre":"Astillas","umbral":50,"aviso":65,"dano":6,"doble":true},
	{"nombre":"Furia","umbral":33,"aviso":58,"dano":22},
	{"nombre":"Golpe de gracia","umbral":15,"aviso":60,"dano":24}]}
const FASES := ["TALA","ASTILLAS","FURIA"]
# En cada grupo salen primero los caminantes. Los corredores se abren paso desde atrás.
static func oleada(zona: int) -> Dictionary:
	if zona >= 3:
		return Mundo.oleada_zona(zona)
	var valle := zona==2
	var lenta := 28 if valle else E.LENTOS
	var rapida := 10 if valle else E.VELOCES
	var grupos := 10 if valle else 9
	var inicio := 840 if valle else E.INICIO
	var ciclo := 286 if valle else E.CICLO
	var pausa := 5 if valle else E.PAUSA
	return {"cantidad":E.AVANZADILLA+grupos*(lenta+rapida),"distancia":1240,"variacion":44,
		"inicio":inicio,"ciclo":ciclo,"pausa":pausa,"fila":lenta+rapida,"lentos":lenta,
		"duracion":inicio+(grupos-1)*ciclo+(lenta+rapida)*pausa,
		"intervalo":21 if valle else 26,"rutas":[1,0,2,1,2,1,0,1]}

static func lider_de_zona(zona: int) -> Dictionary:
	if zona == 1:
		return GIGANTE
	if zona == 2:
		return LENADOR
	return Mundo.zona_info(zona).lider

static func carriles(zona: int) -> int:
	return Mundo.carriles_zona(zona)

static func entrada(ola: Dictionary, n: int) -> int:
	var av: int = int(ola.get("avanzadilla", E.AVANZADILLA))
	if n < av: return 1 + n * int(ola.intervalo)
	var index := n - av
	return ola.inicio + floori(float(index) / ola.fila) * ola.ciclo + (index % ola.fila) * ola.pausa

static func rapido(ola: Dictionary, n: int) -> bool:
	if int(ola.get("zona", 0)) >= 3:
		return Mundo.tipo_enemigo_en_oleada(ola, n) == "corredor"
	return n>E.AVANZADILLA and (n-E.AVANZADILLA-1)%ola.fila>=ola.lentos

static func tipo_enemigo(ola: Dictionary, n: int) -> String:
	if int(ola.get("zona", 0)) >= 3:
		return Mundo.tipo_enemigo_en_oleada(ola, n)
	return "corredor" if rapido(ola, n) else "caminante"

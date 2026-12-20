extends RefCounted
## Las tres defensas de Aldeas comparten el reloj y las reglas de proyectiles.
const E := preload("res://datos/eras.gd")
const NOMBRES := ["El Pinar","Las Eras","Valle Verde","Piedralba"]
const FOCOS := ["Aserradero","Granero","Mina"]
const CIERRES := ["Aserradero sellado","Granero sellado","Mina sellada"]
const LIDERES := ["El Velocista","El Gigante","El Leñador"]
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

static func entrada(ola: Dictionary, n: int) -> int:
	if n<E.AVANZADILLA: return 1+n*int(ola.intervalo)
	var index := n-E.AVANZADILLA
	return ola.inicio+floori(float(index)/ola.fila)*ola.ciclo+(index%ola.fila)*ola.pausa

static func rapido(ola: Dictionary, n: int) -> bool:
	return n>E.AVANZADILLA and (n-E.AVANZADILLA-1)%ola.fila>=ola.lentos

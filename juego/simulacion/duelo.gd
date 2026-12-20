extends RefCounted
## El reloj de la simulación fija el punto de cruce tanto en la ida como en la retirada.
const SALIDA := 50
const ATERRIZAJE := 84
const BASE := 840
const RETIRADA := 43
var jefe: Dictionary
var ataques: Array
var inicio: int
var edad := 0
var indice := -1
var golpe := -1
var objetivo := 0
var _ultimo := false

func _init(datos: Dictionary, paso: int, id: int) -> void:
	inicio = paso
	ataques = datos.ataques
	jefe = {"lider":true,"id":id,"tramo":datos.tramo,"nombre":datos.nombre,
		"vida":datos.vida,"vida_max":datos.vida,"distancia":1200,"origen":1200,"anterior":1200,"objetivo":""}

func preparar(paso: int, destino: int) -> bool:
	edad = paso-inicio
	jefe.anterior = jefe.distancia
	if edad < ATERRIZAJE:
		jefe.distancia = roundi(lerpf(1200.,BASE,smoothstep(SALIDA,ATERRIZAJE,edad)))
		return false
	jefe.distancia = BASE
	if indice >= 0 and paso < golpe+RETIRADA:
		var t := paso-golpe
		var viaje := smoothstep(-16,0,t)-smoothstep(10,RETIRADA,t)
		var impulso := smoothstep(-43,-19,t)*(1.-smoothstep(-18,-10,t))
		jefe.distancia = roundi(lerpf(BASE,objetivo,viaje)+impulso*72.)
		return false
	if indice+1 >= ataques.size() or edad < ATERRIZAJE+24: return false
	var proximo: Dictionary = ataques[indice+1]
	if jefe.vida*100 > proximo.umbral*jefe.vida_max: return false
	indice += 1
	objetivo = destino
	golpe = paso+proximo.aviso
	return true

# La siguiente carga no puede saltarse por un exceso de daño en una salva.
func minimo() -> int:
	if _ultimo: return 0
	var proximo := ataques[mini(indice+1,ataques.size()-1)] as Dictionary
	var umbral := int(proximo.umbral) if indice>=0 and indice+1<ataques.size() else 1
	if indice<0: umbral=ataques[1].umbral
	return maxi(1,floori(jefe.vida_max*umbral/100.))

func impacta(paso: int) -> bool:
	if indice>=0 and ataques[indice].get("doble",false) and paso==golpe+16: return true
	if paso != golpe: return false
	_ultimo = indice == ataques.size()-1
	return true

func terminado() -> bool:
	return _ultimo and jefe.vida == 0

func instantanea() -> Dictionary:
	var ataque: Dictionary = ataques[indice] if indice >= 0 else {}
	return {"jefe":jefe.duplicate(),"edad":edad,"indice":indice,"golpe":golpe,"objetivo":objetivo,
		"ataque":ataque.get("nombre",""),"aviso":ataque.get("aviso",0),"ultimo":indice==ataques.size()-1,
		"salida":SALIDA,"aterrizaje":ATERRIZAJE}

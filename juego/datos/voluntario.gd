extends RefCounted
## Habilidades por intento. La evolución no consume un quinto punto.
const METAS := [6,18,34,98]
const TOPE := 10
const REPARACION := 15
const RAMAS := ["Tiro","Resistencia","Munición"]
const ORDEN_ANTERIOR := ["pulso","fusil","blindaje","bastion","punta","letal"]
const ORDEN := ["pulso","fusil","ritmo","blindaje","bastion","placas","punta","letal","tungsteno","centinela"]
const META_FINAL := 4
# Daño, reducción en pasos entre disparos, perforación, PV y resistencia por tramo.
const EFECTOS := {
	"pulso":[0,9,0,0,0], "ritmo":[1,6,0,0,0],
	"blindaje":[0,0,0,10,0], "bastion":[0,9,0,0,12], "placas":[2,0,0,14,0],
	"punta":[0,0,1,0,0], "letal":[5,0,0,0,0], "tungsteno":[2,0,1,0,0]
}
const NODOS := {
	"pulso":["Pulso firme","","Dispara más rápido. Abre Carabina y Ritmo de fuego."],
	"fusil":["Carabina","pulso","Cambia la pistola por una carabina que atraviesa a un enemigo más."],
	"blindaje":["Chaleco","","Protege a los Voluntarios vivos y a los nuevos. Abre Bastión y Placas."],
	"bastion":["Bastión","blindaje","Refuerza cada tramo en pie y acorta el tiempo entre disparos."],
	"punta":["Punta de acero","","Atraviesa un objetivo más. Abre Alto calibre y Tungsteno."],
	"letal":["Alto calibre","punta","La pistola puede abatir a un caminante de un solo disparo."],
	"ritmo":["Ritmo de fuego","pulso","Menos tiempo entre disparos y más daño por bala."],
	"placas":["Placas","blindaje","Refuerza al pelotón y añade daño a cada disparo."],
	"tungsteno":["Tungsteno","punta","La bala alcanza otro objetivo y causa más daño."],
	"centinela":["Centinela","","Aspecto definitivo para todos los Voluntarios de este intento."]
}

static func gastados(activos: Array) -> int:
	return activos.size()-int("centinela" in activos)

static func disponible(id: String, activos: Array) -> bool:
	if not NODOS.has(id) or id in activos: return false
	if id=="centinela": return gastados(activos)>=META_FINAL
	var requisito: String = NODOS[id][1]
	return requisito.is_empty() or requisito in activos

static func recomendar(activos: Array) -> String:
	if disponible("centinela",activos): return "centinela"
	var orden := ["pulso","fusil","punta","letal","blindaje","bastion"]
	if not activos.is_empty() and activos.front()=="blindaje":
		orden = ["bastion","punta","letal","pulso","fusil"]
	elif not activos.is_empty() and activos.front()=="punta":
		orden = ["letal","pulso","fusil","blindaje","bastion"]
	for id in orden:
		if disponible(id,activos): return id
	return ""

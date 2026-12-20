extends RefCounted
## Las tres ramas se reconstruyen en cada intento. Solo el rango se conserva.
const METAS := [6,18,34,98]
const TOPE := 10
const REPARACION := 15
const RAMAS := ["Tiro","Resistencia","Munición"]
const ORDEN := ["pulso","fusil","blindaje","bastion","punta","letal"]
const NODOS := {
	"pulso":["Pulso firme","","Acorta en 0,15 s el tiempo entre disparos. Abre la ruta a la Carabina."],
	"fusil":["Carabina","pulso","Todos tus Voluntarios equipan la Carabina. Causa 9 de daño base y atraviesa a un enemigo."],
	"blindaje":["Chaleco","","Cada Voluntario vivo gana 10 PV. Los nuevos reclutas también llegan protegidos."],
	"bastion":["Bastión","blindaje","Cada tramo en pie gana 12 PV. Con la posición reforzada disparas 0,15 s más rápido."],
	"punta":["Punta de acero","","Cada bala puede alcanzar a un enemigo más. Se acumula con la Carabina."],
	"letal":["Alto calibre","punta","Cada impacto suma 5 de daño. Con la pistola puedes abatir a un caminante de un tiro."]
}

static func disponible(id: String, activos: Array) -> bool:
	if not NODOS.has(id) or id in activos: return false
	var requisito: String = NODOS[id][1]
	return requisito.is_empty() or requisito in activos

static func recomendar(activos: Array) -> String:
	var orden := ["pulso","fusil","punta","letal","blindaje","bastion"]
	if not activos.is_empty() and activos.front()=="blindaje":
		orden = ["bastion","punta","letal","pulso","fusil"]
	elif not activos.is_empty() and activos.front()=="punta":
		orden = ["letal","pulso","fusil","blindaje","bastion"]
	for id in orden:
		if disponible(id,activos): return id
	return ""

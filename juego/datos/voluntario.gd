extends RefCounted
## XP del Voluntario compartida por sus dos puestos. Se cuenta solo daño efectivo.
const METAS := [66,198,374,682,1100,1584]
const POR_NIVEL := 2
const TOPE := 10
const REPARACION := 15
const RAMAS := ["Tiro","Resistencia","Munición"]
const SENDAS := [
	["apoyo","pulso","mira","fusil","gatillo","ritmo","temple","salva"],
	["vigor","blindaje","sacos","bastion","acero","placas","guardia","socorro"],
	["carga","punta","polvora","letal","nucleo","tungsteno","reserva","esquirlas"]
]
const ORDEN := SENDAS[0]+SENDAS[1]+SENDAS[2]+["centinela"]
const META_FINAL := 2
const MAESTRIAS := ["salva","socorro","esquirlas"]
# Daño, reducción en pasos entre disparos, perforación, PV y resistencia por tramo.
const EFECTOS := {
	"apoyo":[0,4,0,0,0], "pulso":[0,5,0,0,0],
	"mira":[0,2,0,0,0], "gatillo":[1,0,0,0,0], "ritmo":[1,5,0,0,0],
	"temple":[0,2,0,0,0],
	"vigor":[0,0,0,4,0], "blindaje":[0,3,0,6,0],
	"sacos":[0,0,0,0,4], "bastion":[0,6,0,0,8],
	"acero":[1,0,0,0,0], "placas":[1,0,0,12,0], "guardia":[0,0,0,0,3],
	"carga":[1,0,0,0,0], "punta":[0,0,1,0,0],
	"polvora":[1,0,0,0,0], "letal":[3,0,0,0,0],
	"nucleo":[0,3,0,0,0], "tungsteno":[1,0,1,0,0], "reserva":[0,2,0,0,0]
}
const NODOS := {
	"apoyo":["Apoyo","","Acorta el intervalo entre disparos."],
	"pulso":["Pulso firme","apoyo","Aumenta la cadencia y abre dos rutas de tiro."],
	"mira":["Enfoque","pulso","Prepara la Carabina y aumenta la cadencia."],
	"fusil":["Carabina","mira","Sustituye la pistola y atraviesa un objetivo más."],
	"gatillo":["Gatillo","pulso","Aumenta el daño por bala."],
	"ritmo":["Ritmo de fuego","gatillo","Más daño y menos tiempo entre disparos."],
	"temple":["Temple","fusil","Acelera el disparo. Se accede por Carabina o Ritmo de fuego."],
	"salva":["Salva","temple","Cada cuarto disparo de cada Voluntario causa el doble de daño."],
	"vigor":["Vigor","","Aumenta la vida de cada Voluntario."],
	"blindaje":["Chaleco","vigor","Aumenta la vida y mejora la cadencia de tiro."],
	"sacos":["Puntal","blindaje","Añade resistencia a cada tramo en pie."],
	"bastion":["Bastión","sacos","Fortalece la barricada y aumenta la cadencia."],
	"acero":["Impacto","blindaje","Aumenta el daño por bala."],
	"placas":["Placas","acero","Protege al pelotón y añade daño a cada disparo."],
	"guardia":["Guardia","bastion","Refuerza cada tramo en pie. Se accede por Bastión o Placas."],
	"socorro":["Auxilio","guardia","Cada 10 bajas, +5 PV y +3 por tramo. Con un tramo al 50 % o menos, +1 objetivo."],
	"carga":["Carga","","Aumenta el daño de cada bala."],
	"punta":["Punta de acero","carga","Atraviesa un objetivo más."],
	"polvora":["Pólvora","punta","Aumenta el daño por bala."],
	"letal":["Alto calibre","polvora","Abate a un caminante con un solo disparo."],
	"nucleo":["Núcleo","punta","Aumenta la cadencia de disparo."],
	"tungsteno":["Tungsteno","nucleo","La bala alcanza otro objetivo y causa más daño."],
	"reserva":["Reserva","letal","Mejora la cadencia. Se accede por Alto calibre o Tungsteno."],
	"esquirlas":["Metralla","reserva","Cada bala atraviesa otro objetivo y gana 4 de daño tras cada impacto."],
	"centinela":["Centinela","","Reúne dos maestrías para completar la armadura."]
}
const ALTERNATIVA := {"temple":"ritmo","guardia":"placas","reserva":"tungsteno"}

static func nivel(xp: int) -> int:
	var n := 0
	while n<METAS.size() and xp>=METAS[n]: n+=1
	return n

static func gastados(activos: Array) -> int:
	return activos.size()-int("centinela" in activos)

static func dominios(activos: Array) -> int:
	return int("salva" in activos)+int("socorro" in activos)+int("esquirlas" in activos)

static func disponible(id: String, activos: Array) -> bool:
	if not NODOS.has(id) or id in activos: return false
	if id=="centinela": return dominios(activos)>=META_FINAL
	var requisito: String = NODOS[id][1]
	return requisito.is_empty() or requisito in activos or (ALTERNATIVA.has(id) and ALTERNATIVA[id] in activos)

static func ruta_hasta(id: String, activos: Array) -> Array:
	if id.is_empty() or id in activos: return []
	if id=="centinela": return [id] if disponible(id,activos) else []
	var pasos := ruta_hasta(NODOS[id][1],activos)
	if ALTERNATIVA.has(id):
		var alternativa := ruta_hasta(ALTERNATIVA[id],activos)
		if alternativa.size()<pasos.size(): pasos=alternativa
	return pasos+[id]

static func recomendar(activos: Array) -> String:
	if disponible("centinela",activos): return "centinela"
	var orden := [0,2,1]
	for id in activos:
		var r := ORDEN.find(id)/8
		if r in orden:
			orden.erase(r)
			orden.push_front(r)
	for r in orden:
		var ruta: Array = SENDAS[r]
		if ruta[7] in activos: continue
		var via := 4 if ruta[4] in activos else 2
		for j in [7,6,via+1,via,1,0]:
			if disponible(ruta[j],activos): return ruta[j]
	for id in ORDEN:
		if disponible(id,activos): return id
	return ""

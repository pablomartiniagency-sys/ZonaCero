extends RefCounted
## Obras permanentes. El orden de inversión se conserva para validar requisitos al cargar.
const RAMAS := ["Fortificación","Sanidad","Suministros"]
const ORDEN := ["estacas","taller","botiquin","enfermeria","almacen","academia"]
const NODOS := {
	"estacas":["Empalizada","","Cada tramo empieza con 3 PV más. Abre el Taller para mejorar las reparaciones.",1],
	"taller":["Taller","estacas","Reparar restaura 12 PV por tramo en pie en lugar de 8. Sigue costando 15 monedas.",2],
	"botiquin":["Botiquín","","Cada Voluntario gana 3 PV iniciales. Abre la Enfermería para reforzar al pelotón.",1],
	"enfermeria":["Enfermería","botiquin","Suma otros 5 PV por Voluntario. Con el Botiquín ganas 8 PV por soldado.",2],
	"almacen":["Almacén","","Empieza con 5 monedas extra para reclutar antes al segundo Voluntario. Abre la Academia.",1],
	"academia":["Academia","almacen","Empieza con un punto de habilidad extra. Tú eliges cómo usarlo tras reclutar.",3]
}

static func disponible(id: String, activos: Array) -> bool:
	if not NODOS.has(id) or id in activos: return false
	var previo: String = NODOS[id][1]
	return previo.is_empty() or previo in activos

static func saldo(total: int, activos: Array) -> int:
	for id in activos: total -= NODOS[id][3]
	return total

static func validar(total: int, lista: Variant) -> bool:
	if not lista is Array or lista.size()>ORDEN.size(): return false
	var anteriores := []
	for id in lista:
		if not id is String or not disponible(id,anteriores): return false
		anteriores.append(id)
	return saldo(total,anteriores)>=0

static func sugerir(parte: Dictionary, activos: Array, puntos: int) -> String:
	var orden := ["estacas","botiquin","almacen","taller","enfermeria","academia"]
	if parte.sellado: orden = ["almacen","academia","estacas","taller","botiquin","enfermeria"]
	elif parte.lider>=0: orden = ["botiquin","enfermeria","estacas","taller","almacen","academia"]
	elif parte.caidos==1: orden = ["almacen","estacas","botiquin","taller","academia","enfermeria"]
	for asequible in [true,false]:
		for id in orden:
			if disponible(id,activos) and (not asequible or puntos>=NODOS[id][3]): return id
	return ""

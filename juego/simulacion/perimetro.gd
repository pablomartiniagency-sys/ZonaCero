extends RefCounted
## Último Bastión. Dos cortinas de fuego antes del portal. Entre ambas hay
## doce pasos de trayecto. Solo los supervivientes requieren estado persistente.
## En cada entero viajan el ID original y los PV restantes (1..8).

const TRAYECTO := 12
const FLUJO := 4050
const PV := 8
const CAPACIDAD_PORTAL := 48
const VUELO := 8
const SALVA := 20
var marcas: Array[int] = [-100, -100, -100, -100]
var bajas_apoyo := 0
# Total exterior, incluidas las salvas. Solo el combate cercano da botín.
var bajas := 0
var camino: Array[PackedInt32Array] = []
var portal := PackedInt32Array()
var semilla: int
var auditoria := false
var muertos := PackedInt32Array()

func _init(origen: int) -> void:
	semilla = origen & 0x7fffffff
	camino.resize(TRAYECTO)

func pendientes() -> int:
	var n := portal.size()
	for paso in camino: n += paso.size()
	return n

func marcar(paso: int, sector: int) -> bool:
	if paso - marcas[sector] < VUELO + SALVA: return false
	marcas[sector] = paso
	return true

func avanzar(paso: int, salidos: int, total: int, tramos: Array[int], embestida: bool) -> int:
	var turno := paso % TRAYECTO
	# El segundo cortafuegos pierde cobertura durante las embestidas y
	# en los tramos abiertos. La exposición depende del recorrido individual.
	for ficha in camino[turno]:
		var id := ficha >> 3
		var vida := (ficha & 7) + 1
		var exposicion := ((id * 2654435761 + semilla) >> 20) & 255
		var intensidad := 1 if embestida or tramos[id & 7] == 0 else 2
		vida -= intensidad * (1 + exposicion)
		if vida <= 0:
			bajas += 1
			if auditoria: muertos.append(id)
		else:
			portal.append((id << 3) | (vida - 1))
	# Si la salida está saturada se frena el acceso, sin eliminar a nadie.
	var fin := salidos if portal.size() >= CAPACIDAD_PORTAL else mini(total, salidos + FLUJO)
	var vivos := PackedInt32Array()
	var origen := semilla
	var registrar := auditoria
	# Visitar cada ID una vez por su tramo (los tres bits bajos). El
	# pelotón concentra la primera cortina en el sector que ha señalado.
	for tramo in 8:
		var edad := paso - marcas[tramo >> 1] - VUELO
		var apoyo := edad >= 0 and edad < SALVA
		var potencia := 3 if apoyo else 2
		var caidos := 0
		var primero := salidos + 1 + ((tramo - salidos - 1) & 7)
		for id in range(primero, fin + 1, 8):
			var mezcla := ((id ^ origen) * 2246822519) & 0xffffffff
			var exposicion := (mezcla ^ (mezcla >> 16)) & 255
			var vida := PV - potencia * exposicion
			if vida <= 0:
				caidos += 1
				if registrar: muertos.append(id)
			else:
				vivos.append((id << 3) | (vida - 1))
		bajas += caidos
		if apoyo: bajas_apoyo += caidos
	camino[turno] = vivos
	return fin

func guardar() -> Dictionary:
	var pasos := []
	for vivos in camino: pasos.append(Array(vivos))
	return {"semilla": semilla, "bajas": bajas, "camino": pasos, "portal": Array(portal),
		"marcas": marcas.duplicate(), "apoyo": bajas_apoyo}

func cargar(datos: Dictionary, salidos: int, abatidos: int, frente: Array[Dictionary]) -> bool:
	if not datos.get("camino") is Array or datos.camino.size() != TRAYECTO or not datos.get("portal") is Array:
		return false
	bajas = int(datos.get("bajas", -1))
	if bajas < 0 or bajas > abatidos or abatidos > salidos: return false
	bajas_apoyo = int(datos.get("apoyo", 0))
	if bajas_apoyo < 0 or bajas_apoyo > bajas: return false
	if datos.has("marcas"):
		if not datos.marcas is Array or datos.marcas.size() != 4: return false
		for i in 4:
			if not datos.marcas[i] is int: return false
			marcas[i] = datos.marcas[i]
	if not datos.get("semilla") is int or datos.semilla < 0 or datos.semilla > 0x7fffffff: return false
	semilla = datos.semilla
	var vistos := {}
	for z in frente:
		if z.has("lider"): continue
		if not z.get("id") is int or z.id <= 0 or z.id > salidos or vistos.has(z.id): return false
		vistos[z.id] = true
	for i in TRAYECTO + 1:
		var lista = datos.camino[i] if i < TRAYECTO else datos.portal
		if not lista is Array: return false
		for ficha in lista:
			if not ficha is int or ficha < 8 or ficha >> 3 > salidos or vistos.has(ficha >> 3): return false
			vistos[ficha >> 3] = true
		if i < TRAYECTO: camino[i] = PackedInt32Array(lista)
		else: portal = PackedInt32Array(lista)
	return vistos.size() + abatidos == salidos

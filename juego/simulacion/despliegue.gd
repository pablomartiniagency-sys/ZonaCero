extends RefCounted
## C01. Hitos permanentes del Pinar y alistamiento de la siguiente ronda.
enum Hito { PENDIENTE, LIBERADA, EXPLORADORA }
const PREMIO_LIDER := 18
const COSTE := 160
const MERITOS := 2
var inicial := Hito.PENDIENTE
var hito := Hito.PENDIENTE
var reserva := []
var acciones := []

func iniciar(progreso: int) -> void:
	inicial = progreso
	hito = progreso

func liberar() -> void:
	if hito == Hito.PENDIENTE: hito = Hito.LIBERADA

func precio(id: String) -> int:
	if id=="descubrir" and hito==Hito.LIBERADA: return 0
	if id=="exploradora" and hito==Hito.EXPLORADORA and reserva.is_empty(): return COSTE
	return -1

func confirmar(id: String) -> void:
	if id=="descubrir": hito=Hito.EXPLORADORA
	else: reserva.append({"clase":"exploradora","ronda":2,"arma":"Rifle"})
	acciones.append(id)

func deshacer() -> void:
	if acciones.pop_back()=="descubrir": hito=Hito.LIBERADA
	else: reserva.pop_back()

func estado() -> Dictionary:
	return {
		"hito":hito, "primera":inicial==Hito.PENDIENTE and hito!=Hito.PENDIENTE,
		"componentes":int(hito==Hito.LIBERADA), "meritos":MERITOS if hito!=Hito.PENDIENTE else 0,
		"descubierta":hito==Hito.EXPLORADORA, "reserva":reserva.duplicate(true)
	}

extends RefCounted
## Ensayo F01 de apoyo opcional sobre el frente cercano. Una instancia por expedición.
## Las órdenes son programadas. La posición usa tramo y distancia de la campaña.

const Partida := preload("res://simulacion/partida.gd")
const COSTES := [0, 160, 420, 950]
const POTENCIA := [9, 65, 265, 980]
const CALOR := [165, 135, 105, 80]
const INTERVALO := [11, 9, 7, 6]
const LOTE := [0, 40, 90, 180]
const HZ := Partida.HZ

var _estilo := ""
var _nivel := 1
var _zona := -1
var _ultimo_paso := -1
var _calor := 0
var _bloqueada := false
var _granadas := 0
var _minas := 0
var _granada := {}
var _mina := {}
var _informe := {}

func iniciar_zona(p: Partida, estilo: String) -> void:
	if _zona == p.zona: return
	_zona = p.zona
	_estilo = estilo if estilo in ["ocasional", "activo", "especialista"] else ""
	_ultimo_paso = -1
	_calor = 0
	_bloqueada = false
	_granadas = 1 if _estilo in ["activo", "especialista"] else 0
	_minas = _granadas
	_granada = {}
	_mina = {}
	_informe = {
		"nivel_torreta": _nivel if not _estilo.is_empty() else 0,
		"bajas_torreta": 0, "bajas_granadas": 0, "bajas_minas": 0,
		"disparos_torreta": 0, "granadas": 0, "minas": 0,
		"dano_mando": 0, "bajas_mando": 0, "sobrecalentamientos": 0,
		"gasto_torreta": 0, "gasto_suministros": 0,
	}

func _admite(p: Partida) -> bool:
	return _zona == p.zona and p.en_marcha() and not p._duelo and p._bajas < p._datos.ola.cantidad

func comprar(p: Partida) -> int:
	# Solo monedas. Los niveles duran la expedición y el lote caduca al cerrar la zona.
	if _estilo != "especialista" or not _admite(p) or p._vida <= 0: return 0
	var region := mini(3, p.zona / 3)
	var aceptadas := 0
	if _nivel <= region and p._saldo >= COSTES[_nivel]:
		p._saldo -= COSTES[_nivel]
		_informe.gasto_torreta += COSTES[_nivel]
		_nivel += 1
		_informe.nivel_torreta = _nivel
		aceptadas += 1
	if region > 0 and _nivel > region and _informe.gasto_suministros == 0 and p._saldo >= LOTE[region]:
		p._saldo -= LOTE[region]
		_informe.gasto_suministros = LOTE[region]
		_granadas += 1
		_minas += 1
		aceptadas += 1
	return aceptadas

func resumen() -> Dictionary:
	return _informe.duplicate()

func intervenir(p: Partida) -> void:
	if _estilo.is_empty() or not _admite(p): return
	var paso := p.paso_actual()
	if paso == _ultimo_paso: return
	_ultimo_paso = paso
	# Ráfagas de 1 s cada 16 s o hasta 2 s cada 7 s. Calor en décimas.
	var ocasional := _estilo == "ocasional"
	var ciclo := paso % ((16 if ocasional else 7) * HZ)
	var gatillo := ciclo >= 2*HZ and ciclo < (3 if ocasional else 4)*HZ
	_calor = maxi(0, _calor - (2 if gatillo and not _bloqueada else 8))
	if _calor <= 200: _bloqueada = false
	if p._enemigos.is_empty(): return
	var disparar := gatillo and not _bloqueada and paso % (18 if ocasional else int(INTERVALO[_nivel-1])) == 0
	var ordenar := not ocasional and paso % HZ == 0 and (_granadas > 0 or _minas > 0)
	if not disparar and not ordenar and _granada.is_empty() and _mina.is_empty(): return
	if p._vida <= 0: return
	if not _granada.is_empty() and paso >= _granada.paso:
		_explotar(p, _granada, "bajas_granadas")
		_granada = {}
	if not _mina.is_empty() and paso >= _mina.paso:
		for z in p._enemigos:
			if z.tramo == _mina.tramo and absi(z.distancia - _mina.distancia) <= 65:
				_explotar(p, _mina, "bajas_minas")
				_mina = {}
				break
	if (not disparar and not ordenar) or p._enemigos.is_empty(): return
	var blanco: Dictionary = p._enemigos[0]
	for z in p._enemigos:
		if z.distancia < blanco.distancia: blanco = z
	if ordenar and paso >= 7*HZ:
		if _minas > 0 and _mina.is_empty():
			_mina = {"tramo": blanco.tramo, "distancia": maxi(620, blanco.distancia - 155), "paso": paso + 32}
			_minas -= 1
			_informe.minas += 1
		if _granadas > 0 and _granada.is_empty() and p._enemigos.size() >= 4 and paso % (7*HZ) == 0:
			_granada = {"tramo": blanco.tramo, "distancia": maxi(300, blanco.distancia - 95), "paso": paso + 28}
			_granadas -= 1
			_informe.granadas += 1
	if disparar:
		_calor += int(CALOR[_nivel-1])
		if _calor >= 1000:
			_bloqueada = true
			_informe.sobrecalentamientos += 1
		_informe.disparos_torreta += 1
		_impacto(p, blanco, POTENCIA[_nivel-1], "bajas_torreta")

func _explotar(p: Partida, centro: Dictionary, fuente: String) -> void:
	# _impactar_victima retira los abatidos, por eso se copia solo la lista de referencias.
	for z in p._enemigos.duplicate():
		if absi(z.tramo - centro.tramo) <= 1 and absi(z.distancia - centro.distancia) <= 190:
			_impacto(p, z, 32 + p.zona * 27 + int(POTENCIA[_nivel-1]), fuente)

func _impacto(p: Partida, z: Dictionary, potencia: int, fuente: String) -> void:
	if z.has("lider") or z.vida <= 0: return
	# El motor asocia cada impacto a una fila de estadísticas. Separa el apoyo
	# con una fila temporal sin vida, fuera de las clases, curas y disparos.
	# El mismo impacto nativo resuelve anatomía, blindaje, XP y premio exactamente una vez.
	var tirador := p._defensores.size() + 1
	var estadistica := {"dano": 0, "bajas": 0, "impactos": 0}
	p._defensores.append({"id": tirador, "vida": 0, "dano": 0})
	p._detalle.append({"horda": estadistica})
	p._impactar_victima({"tirador": tirador, "dano": potencia, "id": -1, "carabina": false, "restantes": 0}, z)
	p._detalle.pop_back()
	p._defensores.pop_back()
	_informe.dano_mando += estadistica.dano
	_informe.bajas_mando += estadistica.bajas
	_informe[fuente] += estadistica.bajas

extends "res://../pruebas/f03_campo.gd"
## Apoyo voluntario sobre el mismo campo de 80 contra 3000.
## Las órdenes se resuelven en el reloj de simulación, incluso sin gráficos.

const TORRE := Vector2(-14,686)
const RECARGA_G := 216
const RECARGA_M := 144
const VUELO := 28
const ARMADO := 32
const RADIO_G := 133.
const RADIO_M := 105.
const SENSOR := 51.
const CALOR_MAX := 100.
var objetivo := Vector2(940,690)
var gatillo := false
var calor := 0.
var enfriando := false
var rafaga := -100
var destino := Vector2.ZERO
var siguiente_g := 0
var siguiente_m := 0
var granadas: Array[Dictionary] = []
var minas: Array[Dictionary] = []
var ondas: Array[Dictionary] = []
var propias := [0,0,0]
var usos := [0,0,0]
var activadas := 0

func valido(p: Vector2) -> bool:
	return p.x >= 410. and p.x <= 3420. and p.y >= 0. and p.y <= ALTO and bajas < N and aliados > 0

func lanzar(p: Vector2) -> bool:
	if not valido(p) or paso < siguiente_g: return false
	granadas.append({"p":p,"paso":paso})
	usos[1] += 1
	siguiente_g = paso + RECARGA_G
	return true

func plantar(p: Vector2) -> bool:
	if not valido(p) or paso < siguiente_m or minas.size() >= 4: return false
	for m in minas:
		if p.distance_squared_to(m.p) < 80.*80.: return false
	minas.append({"p":p,"paso":paso})
	usos[2] += 1
	siguiente_m = paso + RECARGA_M
	return true

# La cuadrícula se actualiza al principio del paso. El margen incluye el
# desplazamiento hasta el disparo. Se comprueba la distancia real al final.
func _buscar(p: Vector2, radio: float, detonar := false) -> int:
	var alcance := radio + 12.
	var x0 := maxi(0,int((p.x-alcance)/PASO)+1)
	var x1 := mini(ANCHO-1,int((p.x+alcance)/PASO)+1)
	var y0 := maxi(0,int((p.y-alcance)/PASO)+1)
	var y1 := mini(FILAS-1,int((p.y+alcance)/PASO)+1)
	var mejor := radio*radio
	var id := -1
	for y in range(y0,y1+1):
		for x in range(x0,x1+1):
			var i := celdas[y*ANCHO+x]
			while i >= 0:
				if vida[i] > 0:
					var v := pos[i]-p
					var d := v.length_squared()
					if d < mejor:
						if detonar:
							_herir(i,250-int(sqrt(d)*.8),5,(v+Vector2(6,0)).normalized())
						else:
							mejor = d
							id = i
				i = enlace[i]
	return id

func _detonar(p: Vector2, tipo: int, radio: float) -> void:
	var antes := bajas
	_buscar(p,radio,true)
	propias[tipo] += bajas-antes
	ondas.append({"p":p,"paso":paso,"radio":radio,"bajas":bajas-antes,"tipo":tipo})

func _fuego() -> void:
	super()
	while not ondas.is_empty() and paso-ondas[0].paso >= 52: ondas.pop_front()
	while not granadas.is_empty() and paso-granadas[0].paso >= VUELO:
		_detonar(granadas.pop_front().p,1,RADIO_G)
	for j in range(minas.size()-1,-1,-1):
		var m := minas[j]
		if paso-m.paso >= ARMADO and _buscar(m.p,SENSOR) >= 0:
			minas.remove_at(j)
			activadas += 1
			_detonar(m.p,2,RADIO_M)
	calor = maxf(0.,calor-(.84 if enfriando or not gatillo else .22))
	if enfriando and calor <= 20.: enfriando = false
	if not gatillo or enfriando or paso-rafaga < 4 or not valido(objetivo): return
	rafaga = paso
	usos[0] += 1
	calor = minf(CALOR_MAX,calor+3.4)
	enfriando = calor >= CALOR_MAX
	# La mira apunta al torso. El índice espacial contiene los pies.
	var id := _buscar(objetivo+Vector2(0,29),43.)
	destino = objetivo
	if id >= 0:
		destino = pos[id]-Vector2(0,29)
		var antes := bajas
		_herir(id,155,4,(destino-TORRE).normalized())
		propias[0] += bajas-antes

func total_apoyo() -> int:
	return propias[0]+propias[1]+propias[2]

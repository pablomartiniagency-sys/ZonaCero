extends "res://../pruebas/f03_apoyo.gd"
## De El Pinar a Puerto Viejo · Campo abierto a 60 pasos por segundo.
## Conserva el formato de dibujo del Bastión. Los índices nunca se reciclan.
const MAX_TOTAL := 501
const TOTALES := [0,181,181,181,251,301,MAX_TOTAL]
const INCENDIARIO := preload("res://datos/campana_mundial.gd").ZONAS[5].lider
const PUERTO := preload("res://../pruebas/c211_puestos.gd").PUERTO
# Se reservan los máximos una vez. Cada zona expone sus límites efectivos.
var TOTAL: int:
	get: return TOTALES[zona]
var JEFE: int:
	get: return TOTAL-1
var LIMITE: int:
	get: return 20 if zona==6 else (10 if zona>=4 else 7)
const HABILIDADES := ["+12 PV","+12 % rápidos","+12 % cerca","Carga −2 pasos","+12 % líder","+8 % área"]
var pasivas := true # Desactivable para reproducir los laboratorios anteriores.
var _especializacion := 0
var _logistica := 0
const NOMBRES_CLASE := preload("res://datos/clases.gd").NOMBRES
# Nombres únicos en una expedición, incluso si mueren todos salvo uno en cada traslado.
const NOMBRES := [
	["Luis","Raúl","Juan","Dani","Pablo","Iker","Jorge","Óscar","Álex","Hugo","Rubén",
	"Diego","David","Leo","Bruno","Mario","Iván","Nico","Jaime","Manu","Toni","Rafa","Santi","Lucas","Félix","Isma","Saúl","Max",
	"Marco","Luca","Teo","Nil","Paco","Iñaki","Aitor","Noel","José","Adri","César","Ángel","Quim","Joel","Unai","Sergi","Abel","Loren","Gabi",
	"Roi","Beto","Martí","Saíd","Adán","Ander","Gael","Pau","Omar"],
	["Lola","Luz","Lía","Sara","Marta","Inés","Vera","Celia","Elena","Pilar","Rocío",
	"Rosa","Ana","Clara","Alba","Julia","Maite","Nuria","Eva","Iris","Lina","Mía","Lara","Carol","Diana","Irene","Olga","Zoe",
	"Noa","Laura","Ali","Vega","Ruth","Sol","Elisa","Gala","Mara","Carla","Mila","María","Isa","Luisa","Alma","Sonia","Dora","Rita","Aída",
	"Mar","Lidia","Olaya","Helga","Lucía","Aura","Elsa","Dana","Vio"]
]
# El Voluntario conserva el coste creciente de C20.3. C20.8 prueba la
# Francotiradora a 85 y el Comando a 110 frente a la tarifa de C20.7.
const COSTES_CLASE := [0, 45, 60, 85, 85, 110]
const NIVEL_MAX := 3
const PUESTOS := [
	Vector2(463,708), Vector2(452,564), Vector2(437,859),
	Vector2(342,634), Vector2(350,797), Vector2(485,449), Vector2(456,981),
	Vector2(332,955), Vector2(323,488), Vector2(218,871)
]
const CANTIDADES := [30, 38, 48, 64]
const HORDAS_PUEBLO := [42, 54, 68, 86]
const HORDAS_VALLE := [52, 66, 82, 100]
const HORDAS_PUERTO := [85,110,135,170]
var _cantidades := CANTIDADES
const INICIOS := [0, 810, 1640, 2530]
const VENTANAS := [610, 645, 700, 810]
const FUERA := Vector2(-4000,-4000)
const ORO_ADELANTO := 5
const AVISO := 90
const ORO_MADERA := 5

# La línea expuesta coincide con los límites de marcha [410, 1030].
const PRIMER_TRAMO := 5
const FIN_TRAMOS := 15
const ORDEN_ESCUDEROS := [10,9,11,8,12,7,13,6,14,5]
const PV_DEFENSA := [0,155,210,270]
const PRECIOS_DEFENSA := [0,20,35,65]
const PV_ESCUDO := 300
const PV_ESCUDERO := 120
const CADENCIA_ESCUDERO := 54
const ALCANCE_ESCUDERO := 420.
const FRENADO := 90
var _precio_escudero := 65
var _pv_escudo := PV_ESCUDO
var _factor_frenado := .75
var nivel_defensa := 1
var _bono_muro := 0
var _guardia := 0
var escuderos := 0
var bajas_escuderos := 0
var vida_escudero := PackedInt32Array()
var golpe_escudero := PackedInt32Array()
var tiro_escudero := PackedInt32Array()
var blanco_escudero := PackedVector2Array()
var lento_hasta := PackedInt32Array()
var precio_defensa: int:
	get:
		if escuderos >= ORDEN_ESCUDEROS.size(): return 0
		return _precio_escudero if nivel_defensa==3 else PRECIOS_DEFENSA[nivel_defensa]

var identidad := PackedInt32Array()
var xp := PackedInt32Array()
var bajas_zona := PackedInt32Array()
var bajas_acumuladas := PackedInt32Array()
var _inicio_nombres := 0
var _siguiente_id := 1
var _tirador := -1
var oro_convoy := 0
var motor_convoy := 0
var _blindaje_convoy := 0
var _arma_convoy := 0
var zona := 1
var oro_madera := 0
var _ejercito := 0
var _artilleria := 0
var _aserradero := 0
var _explosivo_manual := false

var dinamica := true
var adelantos := 0
var bonus := 0
var _desfase := 0
var puede_adelantar: bool:
	get:
		if not dinamica or fin or salidos >= JEFE or oleada >= _cantidades.size(): return false
		var proxima := _plan[salidos]
		# Una vez incorporado el último grupo, se admite solapar como
		# máximo dos tercios de la oleada con la siguiente.
		return proxima.fase == oleada + 1 and proxima.paso > paso + _desfase \
			and salidos - bajas <= int(_cantidades[oleada - 1]) * 2 / 3

var aviso_carga := 0
var objetivo_carga := Vector2.ZERO
var cargando := false
var sprint := false
var _tramo := -1
var retirada := Vector2.ZERO
var _primer_flanco := -1
var fase_jefe := 0
var ataque_jefe := ""
var objetivo_doble := Vector2.ZERO
var escolta_inicial := -1
var _siguiente_fuego := 0

var oro := 36
var nivel := 1
var herramientas := 0
var meritos := 0
var reclutas := 1
var clases := PackedInt32Array()
var mira_ampliada := false
var precio: int:
	get: return 30 + reclutas if reclutas < LIMITE else 0
var precio_torreta: int:
	get: return [0, 35, 55, 0][nivel]
var jefe_activo := false
var vida_jefe_max := 8400
var fin := false
var victoria := false
var salidos := 0
var oleada := 1
var _plan: Array[Dictionary] = []

func _init() -> void:
	super()
	for j in range(PRIMER_TRAMO,FIN_TRAMOS):
		var t := float(j)-9.5
		estacas[j].x = 597. - 1.4*t*t
	vida_escudero.resize(MUROS)
	golpe_escudero.resize(MUROS)
	tiro_escudero.resize(MUROS)
	blanco_escudero.resize(MUROS)
	lento_hasta.resize(MAX_TOTAL)
	iniciar(19026)

func iniciar(semilla: int) -> void:
	_siguiente_id=1
	_inicio_nombres=posmod(semilla,28)
	_precio_escudero = PRECIOS_DEFENSA[3]
	_pv_escudo = PV_ESCUDO
	_factor_frenado = .75
	_preparar(semilla, 1, 36, 1, 1)

# Parámetros del laboratorio. El ensayo dura una expedición, sin tocar reservas.
func ensayar_escuderos(precio_oro: int, resistencia: int, frenado := 25) -> bool:
	if zona != 1 or paso != 0 or fin or nivel_defensa != 1: return false
	if precio_oro not in [45,55,65] or resistencia not in [300,350,400]: return false
	if frenado not in [25,30,35]: return false
	_precio_escudero = precio_oro
	_pv_escudo = resistencia
	_factor_frenado = 1. - frenado*.01
	return true

func piedralba(semilla: int) -> bool:
	return zona==1 and continuar(semilla)

func continuar(semilla: int) -> bool:
	if zona>=6 or not fin or not victoria or aliados<=0: return false
	var equipo := PackedInt32Array()
	var ids := PackedInt32Array()
	var experiencia := PackedInt32Array()
	var historial := PackedInt32Array()
	for d in reclutas:
		if salud[d]<=0: continue
		equipo.append(clases[d])
		ids.append(identidad[d])
		experiencia.append(xp[d])
		historial.append(bajas_acumuladas[d])
	if ids.size()!=aliados: return false
	var siguiente := _siguiente_id
	_preparar(semilla,zona+1,oro,aliados,nivel)
	clases=equipo
	identidad=ids
	xp=experiencia
	bajas_acumuladas=historial
	for d in reclutas:
		if clases[d]==0 and _veterano(d): salud[d]+=12
	_siguiente_id=siguiente
	return true

func rango(d:int) -> int:
	return clampi(xp[d],0,3)

func nombre_soldado(d:int) -> String:
	var lista: Array = NOMBRES[1 if clases[d] in [1,4] else 0]
	var k:=identidad[d]-1
	# Conservar el primer ciclo de 28 nombres de C20.10.
	return lista[(_inicio_nombres+k)%28 if k<28 else k]

func _veterano(d:int) -> bool:
	return pasivas and xp[d]>=2

func habilidad(d:int) -> String:
	return HABILIDADES[clases[d]] if _veterano(d) else ""

func aplicar_especializacion(nivel:int) -> void:
	if paso==0 and not fin: _especializacion=clampi(nivel,0,3)

func aplicar_logistica(nivel:int) -> void:
	if paso!=0 or fin: return
	var nuevo := clampi(nivel,0,3)
	for d in reclutas: salud[d]+=5*(nuevo-_logistica)
	_logistica=nuevo

func riesgo_adelanto() -> int:
	# Advertencia en el momento de pulsar. No bloquea el bono ni consume azar.
	var pendientes := salidos-bajas
	if aliados<=0 or brechas>0 or pendientes>aliados*3: return 2
	for i in salidos:
		if vida[i]<=0: continue
		if pos[i].x<670.: return 2
	if pendientes>aliados or aliados<3: return 1
	return 0

func aplicar_convoy(motor:int,blindaje:int,capacidad:int,arma:int) -> void:
	if paso!=0 or fin: return
	motor_convoy=clampi(motor,0,1)
	_arma_convoy=clampi(arma,0,1)
	var placas := 25*clampi(blindaje,0,1)
	bonificar_muro(placas-_blindaje_convoy)
	_blindaje_convoy=placas
	var carga := 15*clampi(capacidad,0,1) if zona>1 else 0
	oro+=carga-oro_convoy
	oro_convoy=carga

func lanzar(p:Vector2) -> bool:
	if not super.lanzar(p): return false
	siguiente_g-=60*motor_convoy
	return true

func aplicar_mejoras(ejercito: int, artilleria: int, aserradero: int) -> void:
	if paso != 0 or fin: return
	_ejercito = clampi(ejercito, 0, 4)
	_artilleria = clampi(artilleria, 0, 4)
	var anterior := _aserradero
	_aserradero = clampi(aserradero, 0, 4)
	# Aplicar solo la diferencia permite refrescar la preparación sin
	# acumular bonificaciones ni sobrescribir los PV extra del botiquín.
	var refuerzo := 25 * (int(_aserradero >= 2) - int(anterior >= 2))
	bonificar_muro(refuerzo)
	var blindaje := 20 * (int(_aserradero >= 4) - int(anterior >= 4))
	for d in reclutas: salud[d] += blindaje

func _preparar(semilla: int, destino_zona: int, saldo: int, vivos: int, torre: int) -> void:
	zona = destino_zona
	vida_jefe_max = [0,8400,15500,19100,26500,32000,59500][zona]
	_cantidades = HORDAS_VALLE if zona==5 else (HORDAS_PUEBLO if zona==4 else CANTIDADES)
	if zona==6: _cantidades=HORDAS_PUERTO
	fase_jefe=0
	ataque_jefe=""
	objetivo_doble=Vector2.ZERO
	escolta_inicial=-1
	_siguiente_fuego=0
	_especializacion=0
	_logistica=0
	oro_convoy=0
	motor_convoy=0
	_blindaje_convoy=0
	_arma_convoy=0
	identidad.clear()
	xp.clear()
	bajas_zona.clear()
	bajas_acumuladas.clear()
	oro_madera = 0
	_ejercito = 0
	_artilleria = 0
	_aserradero = 0
	azar.seed = semilla
	adelantos = 0
	bonus = 0
	_desfase = 0
	aviso_carga = 0
	objetivo_carga = Vector2.ZERO
	cargando = false
	sprint = false
	_tramo = -1
	retirada = Vector2.ZERO
	_primer_flanco = -1
	paso = 0
	bajas = 0
	aliados = vivos
	tiros = 0
	pico = 0
	golpes = 0
	brechas = 0
	oro = saldo
	nivel = torre
	herramientas = 0
	meritos = 0
	reclutas = vivos
	clases.clear()
	jefe_activo = false
	fin = false
	victoria = false
	salidos = 0
	oleada = 1
	objetivo = Vector2(940,690)
	destino = Vector2.ZERO
	gatillo = false
	calor = 0.
	enfriando = false
	rafaga = -100
	siguiente_g = 0
	siguiente_m = 0
	activadas = 0
	propias.fill(0)
	usos.fill(0)
	for lista in [granadas, minas, ondas, bajas_paso, disparos, bombas, impactos, _plan]:
		lista.clear()
	pos.fill(FUERA)
	vel.fill(Vector2.ZERO)
	ritmo.fill(0.)
	vida.fill(0)
	herida.fill(-200)
	ataque.fill(-200)
	salud.fill(0)
	puestos.fill(FUERA)
	ultimo.fill(-200)
	proximo.fill(0)
	_reiniciar_defensa()
	for d in vivos: _desplegar(d)
	# Precalcular las bolsas de atacantes independiza su llegada de las
	# compras y del azar usado por el retroceso o la caída de los cuerpos.
	for fase in _cantidades.size():
		var cantidad: int = _cantidades[fase]
		var n := 0
		while n < cantidad:
			var grupo := mini(cantidad - n, azar.randi_range(5, 9 + fase))
			var y := azar.randf_range(480., 950.)
			var inicio := int(INICIOS[fase]) + int(VENTANAS[fase]) * n / cantidad
			for j in grupo:
				var x := azar.randf_range(1640., 1800.) if inicio == 0 else azar.randf_range(1790., 1910.)
				# Volver a muestrear las colas evita bandas horizontales en
				# los dos límites que produciría recortar una normal con clamp.
				var alto := azar.randfn(y, 94.)
				while alto < 434. or alto > 1008.:
					alto = azar.randfn(y, 94.)
				var corre := azar.randf() < .08 + fase * .045
				var rapidez := azar.randf_range(155., 197.) if corre else azar.randf_range(97., 149.)
				var pv := azar.randi_range(53, 68) + fase * 34
				if zona >= 2:
					pv += 230 + fase * 30
					rapidez *= 1.13
				if zona>=3:
					pv += 80 + fase*12
					if n%3==0: rapidez*=1.1
				if zona>=4: pv+=35+fase*8
				if zona==6: pv+=70
				# En el valle el último grupo de cada tercio acelera para
				# alcanzar a los caminantes. No fija su altura ni su rumbo.
				if zona==5 and (n*3 % cantidad) * 4 >= cantidad * 3:
					rapidez *= 1.32
				_plan.append({"paso":inicio + j * 4, "fase":fase + 1,
					"p":Vector2(x,alto), "rapidez":rapidez, "pv":pv})
			n += grupo
	_entradas()
	_indexar()

func _desplegar(d: int) -> void:
	identidad.append(_siguiente_id)
	_siguiente_id+=1
	xp.append(0)
	bajas_zona.append(0)
	bajas_acumuladas.append(0)
	clases.append(super.arma_soldado(d))
	puestos[d] = PUERTO[d] if zona==6 else PUESTOS[d]
	salud[d] = (120 if _aserradero >= 4 else 100)+5*_logistica
	proximo[d] = paso + 6 + d
	_relevo()

func arma_soldado(d: int) -> int:
	return clases[d]

func precio_clase(clase: int) -> int:
	if clase < 0 or clase >= COSTES_CLASE.size() or reclutas >= LIMITE: return 0
	return precio if clase == 0 else COSTES_CLASE[clase]

func dano_clase(clase: int) -> int:
	# El Comando resuelve el daño en _explotar, con caída desde el centro.
	var base: int = 230 if clase == 5 else POTENCIA[clase]
	return roundi(base * (1. + .12 * _ejercito + (.08*_especializacion if clase>=4 else 0.)))

func dano_torreta() -> int:
	return roundi(int([0, 14, 24, 38][nivel]) * (1. + .15 * _artilleria + .1*_arma_convoy))

func reclutar(clase := -1) -> bool:
	# Sin selección explícita los perfiles históricos de laboratorio conservan
	# el reparto de armas por puesto y la tarifa de referencia de C20.3.
	var coste := precio if clase == -1 else precio_clase(clase)
	if fin or coste <= 0 or oro < coste: return false
	oro -= coste
	_desplegar(reclutas)
	if clase != -1:
		clases[reclutas] = clase
	reclutas += 1
	aliados += 1
	return true

func mejorar() -> bool:
	if fin or nivel >= NIVEL_MAX or oro < precio_torreta: return false
	oro -= precio_torreta
	nivel += 1
	return true

func _reiniciar_defensa() -> void:
	_bono_muro = 0
	_guardia = 0
	bajas_escuderos = 0
	escuderos = 0
	if zona == 1: nivel_defensa = 1
	golpe_escudero.fill(-200)
	tiro_escudero.fill(-200)
	blanco_escudero.fill(FUERA)
	lento_hasta.fill(-1)
	for j in MUROS:
		if zona >= 2 and vida_escudero[j] > 0:
			vida_escudero[j] = PV_ESCUDERO
			escuderos += 1
		else:
			vida_escudero[j] = -1
		muro[j] = maximo_muro(j)

func maximo_muro(j: int) -> int:
	if vida_escudero[j] >= 0: return _pv_escudo + PV_ESCUDERO + _guardia
	return PV_DEFENSA[nivel_defensa] + _bono_muro + _guardia

func bonificar_guardia(pv: int) -> void:
	if paso != 0 or fin or pv < 0: return
	for j in MUROS: muro[j] += pv - _guardia
	_guardia = pv

func bonificar_muro(pv: int) -> void:
	if paso != 0 or fin: return
	_bono_muro += pv
	for j in MUROS:
		if vida_escudero[j] < 0: muro[j] += pv

func mejorar_defensa(tramo := -1) -> bool:
	var coste := precio_defensa
	if fin or coste == 0 or oro < coste: return false
	if tramo != -1 and (tramo < PRIMER_TRAMO or tramo >= FIN_TRAMOS): return false
	if nivel_defensa < 3:
		nivel_defensa += 1
		for j in MUROS: muro[j] = maximo_muro(j)
	else:
		if tramo == -1:
			for j in ORDEN_ESCUDEROS:
				if vida_escudero[j] <= 0:
					tramo = j
					break
		if tramo == -1 or vida_escudero[tramo] > 0: return false
		vida_escudero[tramo] = PV_ESCUDERO
		muro[tramo] = maximo_muro(tramo)
		tiro_escudero[tramo] = -200
		golpe_escudero[tramo] = -200
		escuderos += 1
	oro -= coste
	return true

func _golpear_tramo(j: int, fuerza: int) -> void:
	if muro[j] <= 0: return
	muro[j] = maxi(0,muro[j]-fuerza)
	if vida_escudero[j] > 0:
		golpe_escudero[j] = paso
		# La colisión cuenta la protección y, después, la vida del escudero.
		vida_escudero[j] = mini(PV_ESCUDERO,muro[j])
		if muro[j] == 0: escuderos -= 1
	if muro[j] == 0: brechas += 1

func _fuego() -> void:
	super()
	if escuderos == 0: return
	for j in range(PRIMER_TRAMO,FIN_TRAMOS):
		if vida_escudero[j] <= 0 or paso-tiro_escudero[j] < CADENCIA_ESCUDERO: continue
		var id := -1
		var mejor := ALCANCE_ESCUDERO * ALCANCE_ESCUDERO
		for i in salidos:
			if vida[i] <= 0 or pos[i].x < estacas[j].x: continue
			var distancia := estacas[j].distance_squared_to(pos[i])
			if distancia < mejor:
				mejor = distancia
				id = i
		if id < 0: continue
		tiros += 1
		tiro_escudero[j] = paso
		blanco_escudero[j] = pos[id]
		# Un nuevo impacto renueva la duración, nunca multiplica la ralentización.
		lento_hasta[id] = paso + FRENADO
		var antes := bajas
		var velocidad := vel[id]
		_herir(id,12,0,estacas[j].direction_to(pos[id]))
		if vida[id] > 0: vel[id] = velocidad
		bajas_escuderos += bajas-antes

func valido(p: Vector2) -> bool:
	return not fin and p.x >= 410. and p.x <= 1800. and p.y >= 350. and p.y <= 1050.

func _buscar(p: Vector2, radio: float, detonar := false) -> int:
	# F03 traslada la mira 29 px hacia los pies antes de resolver el tiro.
	# El jefe mide más y tiene una zona de impacto desde los pies al torso.
	# Las minas y explosiones siguen usando su distancia al suelo.
	if jefe_activo and not detonar and radio == 43. and vida[JEFE] > 0:
		var mira := p - Vector2(0,29)
		var cerca_cuerpo := Vector2(pos[JEFE].x, clampf(mira.y, pos[JEFE].y - 78., pos[JEFE].y))
		if mira.distance_squared_to(cerca_cuerpo) < radio * radio: return JEFE
	var blanco := super._buscar(p, radio, detonar)
	if mira_ampliada and blanco<0 and not detonar and radio==43.:
		# La cámara cercana de C20.4 amplía el torso y la cabeza. No modificar
		# los radios de las minas ni el cálculo de las explosiones.
		return super._buscar(p+Vector2(0,51),radio)
	return blanco

func adelantar() -> bool:
	if not puede_adelantar: return false
	# Desplazar el calendario completo conserva los intervalos internos.
	# Al igualar el reloj y la próxima entrada se bloquea el doble cobro.
	_desfase = _plan[salidos].paso - paso
	adelantos += 1
	oro += ORO_ADELANTO
	bonus += ORO_ADELANTO
	return true

func _entradas() -> void:
	while salidos < JEFE and paso + _desfase >= _plan[salidos].paso:
		var ficha := _plan[salidos]
		if oleada != ficha.fase:
			oleada = ficha.fase
			if _aserradero >= 1:
				oro += ORO_MADERA
				oro_madera += ORO_MADERA
			if _aserradero >= 3:
				for j in MUROS:
					if vida_escudero[j] < 0 and muro[j] > 0:
						muro[j] = mini(maximo_muro(j), muro[j] + 20)
		pos[salidos] = ficha.p
		ritmo[salidos] = ficha.rapidez
		vel[salidos] = Vector2(-ficha.rapidez, 0.)
		vida[salidos] = ficha.pv
		salidos += 1
	if salidos == JEFE and (zona==6 or bajas == JEFE):
		escolta_inicial=salidos-bajas
		oleada = 5
		jefe_activo = true
		pos[JEFE] = Vector2(1580. if zona==6 else 1740., 718.)
		ritmo[JEFE] = 181. if zona == 1 else 146.
		vel[JEFE] = Vector2(-ritmo[JEFE], 0.)
		vida[JEFE] = vida_jefe_max
		salidos += 1

func _indexar() -> void:
	celdas.fill(-1)
	cerca.fill(-1)
	for i in salidos:
		if vida[i] <= 0: continue
		var p := pos[i]
		var celda := _indice(p)
		enlace[i] = celdas[celda]
		celdas[celda] = i
		# La torreta cubre el campo completo. El pelotón espera a que el
		# enemigo entre en alcance, dejando margen para apuntar y minar.
		if p.x > 1180.: continue
		var f := int(p.y / PASO) + 1
		if cerca[f] < 0 or p.x < pos[cerca[f]].x: cerca[f] = i

func _embestir() -> bool:
	var p := pos[JEFE]
	if retirada != Vector2.ZERO:
		# El Acechador toma distancia y vuelve a avisar en el flanco opuesto.
		vel[JEFE] = p.direction_to(retirada)*475.
		pos[JEFE] = p.move_toward(retirada,475.*_escala_paso(JEFE))
		if pos[JEFE] == retirada:
			retirada = Vector2.ZERO
			_tramo = -1
		return true
	if _tramo < 0 and p.x <= 1170.:
		# Fijar la trayectoria una sola vez para que se pueda anticipar
		# el golpe con minas. A igualdad de salud, prima el centro.
		_tramo = 10 if _primer_flanco < 0 or _primer_flanco < 10 else 9
		for j in range(6,15):
			if _primer_flanco >= 0 and (j<10)==(_primer_flanco<10): continue
			if muro[j] < muro[_tramo] or (muro[j] == muro[_tramo] and abs(j-10) < abs(_tramo-10)):
				_tramo = j
		objetivo_carga = estacas[_tramo] + Vector2(29,0)
		aviso_carga = AVISO if _primer_flanco < 0 else 54
	if aviso_carga > 0:
		vel[JEFE] = Vector2.ZERO
		aviso_carga -= 1
		cargando = aviso_carga == 0
		return true
	if not cargando: return false
	# El líder está solo en el campo. Mantener el avance por debajo de
	# los 12 px de margen del índice de colisión, incluso al esprintar.
	vel[JEFE] = p.direction_to(objetivo_carga) * (590. if sprint else 420.)
	pos[JEFE] = p.move_toward(objetivo_carga, vel[JEFE].length()*_escala_paso(JEFE))
	if pos[JEFE] == objetivo_carga:
		cargando = false
		ataque[JEFE] = paso
		impactos.append({"p":objetivo_carga,"paso":paso})
		for j in range(_tramo-1,mini(_tramo+2,FIN_TRAMOS)):
			var fuerza := 110 if j == _tramo else 45
			if zona == 5: fuerza = 78 if j == _tramo else 18
			_golpear_tramo(j,fuerza*zona)
		if zona == 5 and _primer_flanco < 0:
			_primer_flanco = _tramo
			retirada = Vector2(940.,860. if _tramo<10 else 560.)
		vel[JEFE] = Vector2(-ritmo[JEFE],0)
	return true

func _escala_paso(i: int) -> float:
	return (_factor_frenado if paso <= lento_hasta[i] else 1.) / 60.

func _incendiario() -> void:
	# El líder se detiene dentro del alcance del pelotón. La escolta sigue
	# marchando y luchando tanto durante los avisos como después de su muerte.
	var pct := vida[JEFE]*100/vida_jefe_max
	fase_jefe = 2 if pct<=32 else (1 if pct<=66 else 0)
	if pos[JEFE].x>1030.:
		pos[JEFE].x=maxf(1030.,pos[JEFE].x-ritmo[JEFE]*_escala_paso(JEFE))
	else:
		vel[JEFE]=Vector2.ZERO
	if pos[JEFE].x>1250.: return
	if cargando:
		if paso-ataque[JEFE]<21: return
		cargando=false
		ataque_jefe=""
		objetivo_doble=Vector2.ZERO
	if _siguiente_fuego>=INCENDIARIO.ataques.size(): return
	var fuego: Dictionary = INCENDIARIO.ataques[_siguiente_fuego]
	if aviso_carga==0:
		if pct>fuego.umbral: return
		_tramo=ORDEN_ESCUDEROS[_siguiente_fuego]
		ataque_jefe=fuego.nombre
		objetivo_carga=estacas[_tramo]
		if fuego.get("doble",false): objetivo_doble=estacas[19-_tramo]
		aviso_carga=fuego.aviso
		return
	aviso_carga-=1
	if aviso_carga>0: return
	cargando=true
	ataque[JEFE]=paso
	_siguiente_fuego+=1
	_quemar(_tramo,fuego.dano)
	if objetivo_doble!=Vector2.ZERO: _quemar(19-_tramo,fuego.dano)

func _quemar(j:int,fuerza:int) -> void:
	impactos.append({"p":estacas[j],"paso":paso})
	if muro[j]>0:
		_golpear_tramo(j,15*fuerza)
	else:
		var d:=defensa[int(estacas[j].y/PASO)+1]
		if d>=0:
			salud[d]=maxi(0,salud[d]-2*fuerza)
			if salud[d]==0:
				aliados-=1
				_relevo()

func _marchar() -> void:
	if zona==6 and jefe_activo:
		_incendiario()
	elif jefe_activo:
		if not sprint and vida[JEFE] * 100 <= vida_jefe_max * 35:
			sprint = true
			ritmo[JEFE] = 285. if zona == 1 else 225.
		if _embestir(): return
	# F03 siempre recorre 3000 plazas. Aquí solo hay que mover a los
	# enemigos que han entrado, conservando el giro escalonado de F03.
	var caminantes := mini(salidos,JEFE) if zona==6 else salidos
	for i in range(paso % 6, caminantes, 6):
		if vida[i] > 0: _girar(i)
	for i in caminantes:
		if vida[i] <= 0: continue
		var p := pos[i] + vel[i] * _escala_paso(i)
		p.x = clampf(p.x, 25., 3420.)
		if p.x < 736.:
			var tramo := int(p.y / 71.)
			var limite := estacas[tramo].x + 29.
			if muro[tramo] > 0 and p.x >= limite - 40. and p.x < limite:
				p.x = limite
				if paso - ataque[i] >= 43:
					ataque[i] = paso
					_golpear_tramo(tramo,9)
			elif p.x < 550.:
				var d := defensa[int(p.y/PASO)+1]
				if d >= 0 and p.distance_squared_to(puestos[d]) < 1600.:
					p = pos[i]
					if paso - ataque[i] >= 38:
						ataque[i] = paso
						golpes += 1
						salud[d] = maxi(0, salud[d] - (24 if i == JEFE and zona >= 2 else 12))
						if salud[d] == 0:
							aliados -= 1
							_relevo()
		p.y = clampf(p.y, 410., 1030.)
		pos[i] = p
		if i == JEFE and ataque[i] == paso and p.x >= 550.:
			var j := int(pos[i].y / 71.)
			_golpear_tramo(j,33*zona)

# Bonos situacionales. El mismo tirador se conserva al resolver un mortero.
func _impacto_soldado(d:int, blanco:int, arma:int, direccion:Vector2) -> void:
	_tirador=d
	var potencia: int = POTENCIA[arma]
	var veterano := _veterano(d)
	match arma:
		1:
			if ritmo[blanco]>=170.: potencia=roundi(potencia*(1.72 if veterano else 1.6))
		2:
			if pos[blanco].x<790.: potencia=roundi(potencia*(1.77 if veterano else 1.65))
		3:
			if bajas<salidos-10: proximo[d]-=4
			if veterano: proximo[d]-=2
		4:
			if blanco==JEFE: potencia=roundi(potencia*(1.67 if veterano else 1.55))
	_herir(blanco,potencia,arma,direccion)
	_tirador=-1

func _mortero(tiro:Dictionary) -> void:
	_tirador=tiro.d
	super._mortero(tiro)
	_tirador=-1

func _detonar(p: Vector2, tipo: int, radio: float) -> void:
	# El mortero del pelotón comparte índice de arma con minas y granadas.
	_explosivo_manual = true
	super._detonar(p, tipo, radio)
	_explosivo_manual = false

func _herir(i: int, fuerza: int, arma: int, direccion: Vector2) -> void:
	if vida[i] <= 0: return
	# La torreta F03 emite pulsos de 155 con el efecto 4. La Francotiradora
	# comparte efecto pero su fuerza de 280 se conserva.
	if arma == 4 and fuerza == 155:
		fuerza = dano_torreta()
	elif not _explosivo_manual:
		var experiencia := rango(_tirador) if _tirador>=0 else 0
		var factor := 1. + .12 * _ejercito + .03*experiencia
		if _tirador>=0 and arma in [4,5]:
			factor+=.08*_especializacion
			if arma==5 and _veterano(_tirador): factor+=.08
		fuerza = roundi(fuerza * factor)
	var velocidad := vel[i]
	super._herir(i, fuerza, arma, direccion)
	if vida[i] <= 0:
		# El mortero conserva al autor aunque haya caído durante el vuelo.
		# Los disparos de escuderos y del jugador llegan sin tirador asignado.
		if _tirador >= 0:
			bajas_zona[_tirador] += 1
			bajas_acumuladas[_tirador] += 1
		oro += 30 if i == JEFE else 1
		if i==JEFE:
			jefe_activo=false
			aviso_carga=0
			cargando=false
			ataque_jefe=""
			objetivo_doble=Vector2.ZERO
	elif i == JEFE:
		vel[i] = velocidad

func avanzar() -> void:
	if fin:
		paso += 1
		bajas_paso.clear()
		disparos.clear()
		impactos.clear()
		return
	_entradas()
	super.avanzar()
	if bajas == TOTAL or aliados <= 0:
		fin = true
		victoria = aliados > 0 and bajas == TOTAL
		if victoria:
			for d in reclutas:
				if salud[d]>0: xp[d]+=1
		herramientas = 1
		meritos = 2 if victoria else 1
		jefe_activo = false
		aviso_carga = 0
		cargando = false
		gatillo = false

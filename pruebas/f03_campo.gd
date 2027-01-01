extends RefCounted
## Ensayo aislado. Distancias en píxeles de mundo, reloj fijo de 60 Hz.
## Los índices de los 3.000 infectados no se reciclan durante el asedio.

const N := 3000
const D := 80
const ALTO := 1420
const PASO := 40
const ANCHO := 92
const FILAS := 40
const CADENCIA := [31, 28, 41, 18, 42, 132]
const POTENCIA := [69, 86, 155, 65, 280, 225]
const ARMAS := [0, 3, 1, 2, 4, 3, 5, 0, 1, 3]
const MUROS := 20
const ALTOS := [54., 58., 50., 52., 61., 55., 51., 56.]
var paso := 0
var bajas := 0
var aliados := D
var tiros := 0
var pico := 0
var golpes := 0
var brechas := 0
var azar := RandomNumberGenerator.new()
var pos := PackedVector2Array()
var vel := PackedVector2Array()
var ritmo := PackedFloat32Array()
var vida := PackedInt32Array()
var herida := PackedInt32Array()
var ataque := PackedInt32Array()
var puestos := PackedVector2Array()
var salud := PackedInt32Array()
var ultimo := PackedInt32Array()
var proximo := PackedInt32Array()
var muro := PackedInt32Array()
var estacas := PackedVector2Array()
var celdas := PackedInt32Array()
var enlace := PackedInt32Array()
var vecinas: Array[PackedInt32Array] = []
var activos := PackedInt32Array()
var cerca := PackedInt32Array()
var defensa := PackedInt32Array()
var bajas_paso: Array[Dictionary] = []
var disparos: Array[Dictionary] = []
var bombas: Array[Dictionary] = []
var impactos: Array[Dictionary] = []

func _init() -> void:
	azar.seed = 19026
	celdas.resize(ANCHO * FILAS)
	enlace.resize(N)
	cerca.resize(FILAS)
	defensa.resize(FILAS)
	# El radio de repulsión de 24 px solo llega a ambos lados desde
	# la franja central de una celda de 40. Mantener el orden de suma.
	for y in 3:
		for x in 3:
			var offsets := PackedInt32Array()
			for fila in range(-1 if y!=2 else 0, 2 if y!=0 else 1):
				for lado in range(-1 if x!=2 else 0, 2 if x!=0 else 1):
					offsets.append(fila*ANCHO+lado)
			vecinas.append(offsets)
	for i in MUROS:
		var y := (i + .5) * ALTO / MUROS
		estacas.append(Vector2(598. + 38. * sin(y * .013) + 22. * cos(y * .021), y))
		muro.append(0 if i in [3, 10, 16] else 155)
	for i in D:
		var y := (i / 4 + .5) * 71. + azar.randf_range(-18., 18.)
		var x := 95. + 112. * (i % 4) + 38. * sin(.012*y) + azar.randf_range(-29., 29.)
		puestos.append(Vector2(x,y))
		salud.append(100)
		ultimo.append(-200)
		proximo.append(126 + azar.randi_range(0, 68))
	# Los pies parten ordenados en profundidad, con un borde roto y bolsas
	# más densas. La posición inicial no determina el objetivo.
	for i in N:
		activos.append(i)
		var y := 10. + (ALTO - 20.) * (i + azar.randf()) / N
		var borde := 1210. + 180. * sin(y*.012) + 77. * cos(y*.027)
		var x := azar.randf_range(borde, 3300. - 80.*sin(.017*y))
		var v := azar.randf_range(103., 181.) if azar.randf() > .15 else azar.randf_range(183.,247.)
		pos.append(Vector2(x,y))
		vel.append(Vector2(-v,0))
		ritmo.append(v)
		vida.append(azar.randi_range(74,132))
		herida.append(-200)
		ataque.append(-200)
	_relevo()

func _relevo() -> void:
	# Punto de atracción cercano para cada altura. Al caer un defensor
	# vuelve a resolverse el destino, incluso al otro extremo del campo.
	for f in FILAS:
		var y := (f - .5) * PASO
		var mejor := INF
		var elegido := -1
		for d in D:
			if salud[d] <= 0: continue
			var coste := absf(puestos[d].y - y) - puestos[d].x * .64
			if coste < mejor:
				mejor = coste
				elegido = d
		defensa[f] = elegido

func _indice(p: Vector2) -> int:
	return (int(p.y / PASO) + 1) * ANCHO + int(p.x / PASO) + 1

func _indexar() -> void:
	celdas.fill(-1)
	cerca.fill(-1)
	# Compactar en el mismo recorrido y mantener los ID originales.
	# Así el desempate de blancos y el orden de las colisiones no cambian.
	var usados := 0
	for k in activos.size():
		var i := activos[k]
		if vida[i] <= 0: continue
		if usados!=k: activos[usados]=i
		usados+=1
		var p := pos[i]
		var f := int(p.y / PASO) + 1
		var celda := f * ANCHO + int(p.x / PASO) + 1
		enlace[i] = celdas[celda]
		celdas[celda] = i
		if cerca[f] < 0 or p.x < pos[cerca[f]].x: cerca[f] = i
	if usados!=activos.size(): activos.resize(usados)

func _girar(i: int) -> void:
	var p := pos[i]
	var f := int(p.y / PASO) + 1
	var d := defensa[f]
	if d < 0: return
	var meta := puestos[d]
	var w := clampi(int(p.y / 71.), 0, MUROS-1)
	if p.x > estacas[w].x and muro[w] > 0:
		meta = estacas[w]
		# La multitud se desvía hacia las brechas que descubre a su paso.
		if p.x > meta.x + 55. and p.x < 1060. and (i % 5) != 0:
			for j in range(maxi(0,w-2),mini(MUROS,w+3)):
				if muro[j] <= 0 and absf(p.y-estacas[j].y) < absf(meta.y-p.y)+110.:
					meta = estacas[j] - Vector2(18.,0.)
					break
	var delta := meta - p
	var rumbo := delta.normalized()
	if delta.length_squared() > 27000.:
		rumbo.y += .26 * sin(p.x*.008 + p.y*.009) + .21 * sin(i*1.94 + paso*.047)
	var repulsion := Vector2.ZERO
	var col := int(p.x / PASO)
	var centro := f*ANCHO+col+1
	var x := p.x-col*PASO
	var y := p.y-(f-1)*PASO
	var ix := 0 if x<16. else (2 if x>24. else 1)
	var iy := 0 if y<16. else (2 if y>24. else 1)
	for k in vecinas[iy*3+ix]:
		var otro := celdas[centro+k]
		while otro != -1:
			if otro != i:
				var r := p - pos[otro]
				var l2 := r.length_squared()
				if l2 < 576. and l2 > .001:
					repulsion += r * (1. / sqrt(l2) - 1. / 24.)
			otro = enlace[otro]
	var deseada := (rumbo + repulsion * 1.58).limit_length() * ritmo[i]
	vel[i] = vel[i].lerp(deseada, .62)

func _marchar() -> void:
	# Decisión de rumbo escalonada. Todos se desplazan, reciben impactos y
	# pueden atacar en cada paso, sin recorridos ni blancos prefijados.
	for i in range(paso % 6, N, 6):
		if vida[i] > 0: _girar(i)
	for i in activos:
		var p := pos[i] + vel[i] * (1./60.)
		p.y = clampf(p.y, 6., ALTO-6.)
		p.x = clampf(p.x, 25., 3420.)
		if p.x < 736.:
			var j := int(p.y / 71.)
			var limite := estacas[j].x + 29.
			if muro[j] > 0 and p.x >= limite - 40. and p.x < limite:
				p.x = limite
				if paso - ataque[i] >= 43:
					ataque[i] = paso
					muro[j] = maxi(0, muro[j]-9)
					if muro[j] == 0: brechas += 1
			elif p.x < 550.:
				var d := defensa[int(p.y/PASO)+1]
				if d >= 0 and p.distance_squared_to(puestos[d]) < 1600.:
					p = pos[i]
					if paso - ataque[i] >= 38:
						ataque[i] = paso
						golpes += 1
						salud[d] = maxi(0, salud[d]-12)
						if salud[d] == 0:
							aliados -= 1
							_relevo()
		pos[i] = p

func _herir(i: int, fuerza: int, arma: int, direccion: Vector2) -> void:
	if vida[i] <= 0: return
	vida[i] -= fuerza
	herida[i] = paso
	if vida[i] > 0:
		vel[i] += direccion * 66.
		return
	bajas += 1
	var empuje := [21., 33., 52., 24., 65., 96.][arma] as float
	bajas_paso.append({"id":i, "p":pos[i], "paso":paso, "arma":arma,
		"vuelo":direccion * empuje * azar.randf_range(.65, 1.25)})

func _explotar(centro: Vector2) -> void:
	impactos.append({"p":centro,"paso":paso})
	var cx := int(centro.x/PASO)+1
	var cy := int(centro.y/PASO)+1
	for y in range(maxi(0,cy-3),mini(FILAS,cy+4)):
		for x in range(maxi(0,cx-3),mini(ANCHO,cx+4)):
			var i := celdas[y*ANCHO+x]
			while i >= 0:
				var v := pos[i]-centro
				if v.length_squared() < 6561.:
					_herir(i, 230 - int(v.length()*1.25), 5, (v+Vector2(12.,0.)).normalized())
				i = enlace[i]

func arma_soldado(d: int) -> int:
	return ARMAS[d % ARMAS.size()]

func _impacto_soldado(d:int, blanco:int, arma:int, direccion:Vector2) -> void:
	_herir(blanco,POTENCIA[arma],arma,direccion)

func _mortero(tiro: Dictionary) -> void:
	_explotar(tiro.p)

func _fuego() -> void:
	for d in D:
		if salud[d] <= 0 or paso < proximo[d]: continue
		var origen := puestos[d]
		var arma := arma_soldado(d)
		var objetivo := -1
		var mejor := INF
		for f in FILAS:
			var i := cerca[f]
			if i < 0 or vida[i] <= 0: continue
			var r := pos[i] - origen
			var coste := r.x*r.x + 5.0*r.y*r.y
			if coste < mejor:
				objetivo = i
				mejor = coste
		if objetivo == -1: continue
		var blanco := pos[objetivo]
		if arma == 5: blanco.x += 88.
		var tiro := {"d":d, "p":blanco, "paso":paso,"arma":arma}
		ultimo[d] = paso
		proximo[d] = paso + CADENCIA[arma] + azar.randi_range(-5, 6)
		tiros += 1
		if arma == 5: bombas.append(tiro)
		else:
			disparos.append(tiro)
			_impacto_soldado(d, objetivo, arma, (blanco-origen).normalized())
	while not bombas.is_empty() and paso - bombas[0].paso >= 22:
		_mortero(bombas.pop_front())

func avanzar() -> void:
	paso += 1
	bajas_paso.clear()
	disparos.clear()
	impactos.clear()
	if bajas < N and aliados > 0:
		_indexar()
		_marchar()
		_fuego()
		pico = maxi(pico,bajas_paso.size())

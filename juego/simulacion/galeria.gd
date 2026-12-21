extends RefCounted
## Un carril de ensayo. No comparte economía, azar, eventos ni reloj con Partida.
const C=preload("res://datos/clases.gd")
var clase:int
var paso:=0
var turno:=30
var balas:int
var ultimo:=-500
var recargando:=false
var disparos:=0
var bajas:=0
var dano:=0
var enemigos:Array=[]
var vuelos:Array=[]
var impactos:Array=[]
var disparos_recientes:Array=[]
var serie:=0

func _init(id:int):
	clase=id
	balas=C.CARGADOR[id]
	for i in 5: _crear(i)

func _crear(i:int):
	var tipo:int=[0,1,0,2,0][i]
	var x:float=[823.,1045.,1195.,1360.,1490.][i]
	if paso>0: x=1510.+30*(i%2)
	serie+=1
	enemigos.append({"id":serie,"fila":i,"tipo":tipo,"x":x,"y":float([676,640,707,663,702][i]),
		"vida":C.VIDA[tipo],"recibido":0,"herido":-400,"caido":-1,"dist":0.})

func cerca(a:Dictionary,b:Dictionary) -> bool:
	return a.x<b.x

func objetivo() -> Dictionary:
	var vivo:=enemigos.filter(func(e):return e.vida>0)
	if vivo.is_empty(): return {}
	vivo.sort_custom(cerca)
	if clase in [1,4]:
		for e in vivo:
			if e.tipo==(1 if clase==1 else 2): return e
	if clase==5:
		var maximo:=0
		var grupo:Dictionary=vivo[0]
		for e in vivo:
			var cuenta:=0
			for otro in vivo:
				if absf(otro.x-e.x)<=C.RADIO: cuenta+=1
			if cuenta>maximo:
				maximo=cuenta
				grupo=e
		return grupo
	return vivo[0]

func _tiro(blanco:Dictionary):
	ultimo=paso
	disparos+=1
	balas-=1
	recargando=balas==0
	turno=paso+C.PASOS[clase]
	if clase==3 and balas%3!=0: turno=paso+7
	if recargando:
		turno=paso+C.RECARGA[clase]
	var vivos:=enemigos.filter(func(e):return e.vida>0 and e.x<=blanco.x+310.)
	vivos.sort_custom(cerca)
	disparos_recientes.append(paso)
	for i in (5 if clase==2 else 1):
		var e:Dictionary=vivos[i%vivos.size()] if clase==2 else blanco
		var ticks:=maxi(3,ceili((e.x-445.)/C.RAPIDEZ[clase]))
		var punto:=Vector2(maxf(695.+e.fila*33.,e.x-ticks*C.AVANCE[e.tipo]),e.y-186.)
		if e.tipo==1: punto+=Vector2(-56,43)
		if e.tipo==2: punto.y-=36
		if clase==2: punto.y+=float(i-2)*23.
		if clase==5: punto.y=e.y-30.
		vuelos.append({"inicio":paso,"fin":paso+ticks,"objetivo":e,"punto":punto,"indice":i,"centro":punto.x})

func _herir(e:Dictionary,valor:int):
	if e.vida<=0: return
	if e.tipo==2 and clase!=4: valor=ceili(valor*.5)
	var real:=mini(e.vida,valor)
	e.recibido=real+(e.recibido if e.herido==paso else 0)
	e.vida-=real
	dano+=real
	e.herido=paso
	if e.vida==0:
		e.caido=paso
		bajas+=1

func avanzar():
	paso+=1
	for e in enemigos.duplicate():
		if e.vida>0:
			var previo:float=e.x
			e.x=maxf(695.+e.fila*33.,e.x-C.AVANCE[e.tipo])
			e.dist+=previo-e.x
		elif paso-e.caido>=77:
			enemigos.erase(e)
			_crear(e.fila)
	for v in vuelos.duplicate():
		if v.fin>paso: continue
		vuelos.erase(v)
		impactos.append(v)
		if clase==5:
			for e in enemigos:
				if absf(e.x-v.centro)<=C.RADIO: _herir(e,C.DANOS[clase])
		else: _herir(v.objetivo,C.DANOS[clase])
	while not impactos.is_empty() and paso-impactos.front().fin>34: impactos.pop_front()
	while not disparos_recientes.is_empty() and paso-disparos_recientes.front()>47: disparos_recientes.pop_front()
	if paso<turno: return
	if recargando:
		recargando=false
		balas=C.CARGADOR[clase]
	var blanco:=objetivo()
	if not blanco.is_empty(): _tiro(blanco)

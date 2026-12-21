extends RefCounted
## Prueba de formación independiente del perfil, la economía y la campaña.
const C=preload("res://datos/clases.gd")
const LINEAS=10
const MURO=550.
const FILAS=[[4,5,3,1,2],[5,1,3,2,0],[4,1,3,0,2],[4,5,1,3,0],[5,4,3,2,0]]
var filas:=[]
var figuras:=[]
var vuelos:=[]
var impactos:=[]
var paso:=0
var final:=-1
var vivos:=50
var horda:=300
var asedio:bool
var tiros:=0

func _init(dificil:=false):
	asedio=dificil
	var rng:=RandomNumberGenerator.new()
	rng.seed=401
	for n in LINEAS:
		var y:=265.+56.*n
		var fila:={"unidad":[],"grupo":[],"y":y,"muro":100,"golpe":-500}
		filas.append(fila)
		for j in 5:
			var h:int=FILAS[n%5][j]
			var pie:=Vector2(52.+j*103.+(n%2)*37.+rng.randf_range(-4,4),y+6*(j%2)-3)
			var s:={"pie":pie,"h":h,"k":.113+n*.0011,"vida":32,"balas":C.CARGADOR[h],
				"turno":65+rng.randi_range(0,84),"tiro":-500,"carga":false,"fase":rng.randi_range(0,47),
				"golpe":-500,"fin":-1,"n":n,"z":false}
			fila.unidad.append(s)
			figuras.append(s)
		for j in 30:
			var tipo:=1 if (j+n)%7==1 else 2 if (j+n*3)%6==0 else 0
			var x:=693.+j*29.5+rng.randf_range(-8,8)+sin(n*2.7)*21.
			var pie:=Vector2(x,y+rng.randf_range(-13,13)+(j%2)*10-5)
			var e:={"pie":pie,"h":tipo,"k":(.098+n*.0016)*rng.randf_range(.92,1.04)*(1.13 if tipo==2 else 1.),
				"vida":C.VIDA[tipo]*(3 if dificil else 2),"golpe":-500,"fin":-1,"n":n,"z":true,
				"ataque":-500,"avance":rng.randf_range(0,2),"v":C.AVANCE[tipo]*rng.randf_range(.82,1.22)*(2. if dificil else 1.36),
				"tono":rng.randi_range(0,5)}
			fila.grupo.append(e)
			figuras.append(e)
	figuras.sort_custom(func(a,b):return a.pie.y<b.pie.y)

func _blanco(grupo:Array,h:int)->Dictionary:
	# La lista está ordenada de más cercano a más lejano.
	if h==1 or h==4:
		for e in grupo:
			if e.h==(1 if h==1 else 2): return e
	elif h==5:
		var mejor:=0
		var centro:Dictionary=grupo.front()
		for e in grupo:
			var juntos:=0
			for otro in grupo:
				if absf(e.pie.x-otro.pie.x)<86: juntos+=1
			if juntos>mejor:
				centro=e
				mejor=juntos
		return centro
	return grupo.front()

func _disparar(s:Dictionary,grupo:Array):
	var h:int=s.h
	var objetivo:=_blanco(grupo,h)
	s.tiro=paso
	s.balas-=1
	tiros+=1
	s.carga=s.balas==0
	s.turno=paso+(C.RECARGA[h] if s.carga else 7 if h==3 and s.balas%3 else C.PASOS[h])
	for j in (5 if h==2 else 1):
		var e:Dictionary=grupo[j%grupo.size()] if h==2 else objetivo
		var vuelo:=maxi(3,ceili((e.pie.x-s.pie.x-28.)/C.RAPIDEZ[h]))
		vuelos.append({"inicio":paso,"fin":paso+vuelo,"s":s,"e":e,"j":j,
			"origen":s.pie,"destino":e.pie-Vector2(0,6 if h==5 else 33)})

func _herir(e:Dictionary,dano:int):
	if e.vida<=0: return
	e.golpe=paso
	e.vida=maxi(0,e.vida-dano)
	if e.vida==0:
		e.fin=paso
		if e.z:
			horda-=1
			filas[e.n].grupo.erase(e)
		else:
			vivos-=1
			filas[e.n].unidad.erase(e)

func _resolver():
	for i in range(vuelos.size()-1,-1,-1):
		var b:Dictionary=vuelos[i]
		var h:int=b.s.h
		if b.e.vida>0:
			b.destino=b.e.pie-Vector2(9 if b.e.h==1 else 0,7 if h==5 else b.e.k*310.+(b.j-2)*4. if h==2 else b.e.k*310.)
		if b.fin>paso: continue
		var victimas:Array=[b.e]
		if h==5:
			victimas=[]
			for e in filas[b.e.n].grupo:
				if absf(e.pie.x-b.destino.x)<86.: victimas.append(e)
		for e in victimas:
			_herir(e,ceili(C.DANOS[h]*.5) if e.h==2 and h!=4 else C.DANOS[h])
		impactos.append({"pie":b.destino,"paso":paso,"h":h})
		vuelos.remove_at(i)

func _avance(fila:Dictionary):
	var frente:Dictionary={} if fila.unidad.is_empty() else fila.unidad.back()
	var tope:float=MURO+35 if fila.muro>0 else frente.pie.x+40. if frente else 25.
	var indice:=0
	for e in fila.grupo:
		var x:float=e.pie.x
		var meta:=tope+indice*19.
		if x>meta:
			e.pie.x=maxf(meta,x-e.v)
			e.avance+=(x-e.pie.x)/maxf(12.,e.k*156.)
		if e.pie.x<=tope+42 and (fila.muro>0 or frente):
			if paso-e.ataque>=48: e.ataque=paso
			if paso-e.ataque==24:
				var dano:=16 if e.h==2 else 8
				if fila.muro>0:
					fila.golpe=paso
					fila.muro=maxi(0,fila.muro-dano)
				elif frente.vida>0: _herir(frente,dano)
		indice+=1
	fila.grupo.sort_custom(func(a,b):return a.pie.x<b.pie.x)

func avanzar():
	paso+=1
	while impactos and paso-impactos[0].paso>34: impactos.pop_front()
	if final>=0: return
	_resolver()
	for fila in filas:
		_avance(fila)
	for fila in filas:
		for s in fila.unidad:
			if s.turno>paso: continue
			if s.carga:
				s.carga=false
				s.balas=C.CARGADOR[s.h]
			var grupo:Array=fila.grupo
			if grupo.is_empty():
				var distancia:=INF
				for otra in filas:
					if otra.grupo.is_empty() or otra.grupo[0].pie.x<s.pie.x+34: continue
					var d:float=absf(otra.y-fila.y)
					if d<distancia:
						distancia=d
						grupo=otra.grupo
			if grupo: _disparar(s,grupo)
	if horda==0 or vivos==0 or _brecha():
		final=paso
		vuelos.clear()

func _brecha()->bool:
	for fila in filas:
		if fila.grupo and fila.grupo[0].pie.x<=25.: return true
	return false

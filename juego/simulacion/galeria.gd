extends RefCounted
## Un carril de ensayo. No comparte economía, azar, eventos ni reloj con Partida.
## D02: si se enlaza `armamento`, cada proyectil congela su perfil al disparar
## para que cambiar de especialización en pleno vuelo jamás altere proyectiles ya disparados.
const C=preload("res://datos/clases.gd")
const Eq=preload("res://datos/equipo.gd")
var clase:int
var armamento = null
var contexto := {}
var paso:=0
var turno:=30
var balas:int
var ultimo:=-500
var recargando:=false
var disparos:=0
var bajas:=0
var dano:=0
var dano_fuego:=0
var perforaciones:=0
var impactos_por_rama:={"":0,"rafaga":0,"perforante":0,"napalm":0}
var enemigos:Array=[]
var vuelos:Array=[]
var impactos:Array=[]
var disparos_recientes:Array=[]
var serie:=0

func _init(id:int, equipo_sim = null, ctx := {}):
	clase=id
	armamento=equipo_sim
	contexto=ctx
	balas=C.CARGADOR[id]
	for i in 5: _crear(i)

func _crear(i:int):
	var tipo:int=[0,1,0,2,0][i]
	var x:float=[823.,1045.,1195.,1360.,1490.][i]
	if paso>0: x=1510.+30*(i%2)
	serie+=1
	enemigos.append({"id":serie,"fila":i,"tipo":tipo,"x":x,"y":float([676,640,707,663,702][i]),
		"vida":C.VIDA[tipo],"recibido":0,"herido":-400,"caido":-1,"dist":0.,
		"fuego_pasos":0,"fuego_dano":0,"fuego_tic":0})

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
	var perfil:Dictionary={}
	var intervalo:int=C.PASOS[clase]
	var proy:int=5 if clase==2 else 1
	var dano_tiro:int=C.DANOS[clase]
	var perf_tiro:=0
	var ret_pct:=65
	var blindaje_pct:=100 if clase==4 else 0
	var fuego_dano:=0
	var fuego_pasos:=0
	var rama:=""
	var tono:Color=C.TONOS[clase]
	if armamento != null:
		perfil=armamento.perfil_disparo(Eq.CLASES[clase], contexto)
		intervalo=int(perfil.intervalo)
		proy=int(perfil.proyectiles)
		dano_tiro=int(perfil.dano)
		perf_tiro=int(perfil.perforacion)
		ret_pct=int(perfil.retencion_pct)
		blindaje_pct=int(perfil.ignora_blindaje_pct)
		fuego_dano=int(perfil.fuego_dano)
		fuego_pasos=int(perfil.fuego_pasos)
		rama=str(perfil.rama)
		tono=perfil.tono
	turno=paso+intervalo
	if clase==3 and balas%3!=0: turno=paso+7
	if recargando:
		turno=paso+C.RECARGA[clase]
	var vivos:=enemigos.filter(func(e):return e.vida>0 and e.x<=blanco.x+310.)
	vivos.sort_custom(cerca)
	disparos_recientes.append(paso)
	for i in proy:
		var e:Dictionary=vivos[i%vivos.size()] if (clase==2 or (proy>1 and not vivos.is_empty())) else blanco
		var ticks:=maxi(3,ceili((e.x-445.)/C.RAPIDEZ[clase]))
		var punto:=Vector2(maxf(695.+e.fila*33.,e.x-ticks*C.AVANCE[e.tipo]),e.y-186.)
		if e.tipo==1: punto+=Vector2(-56,43)
		if e.tipo==2: punto.y-=36
		if clase==2: punto.y+=float(i-2)*23.
		elif proy>1: punto.y+=float(i)*12.-float(proy-1)*6.
		if clase==5: punto.y=e.y-30.
		vuelos.append({
			"inicio":paso,"fin":paso+ticks,"objetivo":e,"punto":punto,"indice":i,"centro":punto.x,
			"dano":dano_tiro,"perforacion":perf_tiro,"retencion_pct":ret_pct,
			"ignora_blindaje_pct":blindaje_pct,"fuego_dano":fuego_dano,"fuego_pasos":fuego_pasos,
			"rama":rama,"tono":tono
		})

func _herir(e:Dictionary,valor:int,ignora_pct:int=-1,es_fuego:bool=false):
	if e.vida<=0: return
	if es_fuego:
		pass
	elif e.tipo==2:
		var pct:int=(100 if clase==4 else 0) if ignora_pct<0 else clampi(ignora_pct,0,100)
		if pct==0: valor=ceili(valor*.5)
		elif pct<100: valor=maxi(1,ceili(float(valor)*(50.+float(pct)*.5)/100.))
	var real:=mini(e.vida,valor)
	e.recibido=real+(e.recibido if e.herido==paso else 0)
	e.vida-=real
	dano+=real
	if es_fuego: dano_fuego+=real
	e.herido=paso
	if e.vida==0:
		e.caido=paso
		e.fuego_pasos=0
		bajas+=1

func _aplicar_fuego(e:Dictionary,fdano:int,fpasos:int):
	if fdano<=0 or fpasos<=0 or e.vida<=0: return
	e.fuego_dano=maxi(int(e.fuego_dano),fdano)
	e.fuego_pasos=maxi(int(e.fuego_pasos),fpasos)
	if int(e.fuego_tic)<=0: e.fuego_tic=30

func avanzar():
	paso+=1
	for e in enemigos.duplicate():
		if e.vida>0:
			var previo:float=e.x
			e.x=maxf(695.+e.fila*33.,e.x-C.AVANCE[e.tipo])
			e.dist+=previo-e.x
			if int(e.fuego_pasos)>0:
				e.fuego_pasos=int(e.fuego_pasos)-1
				e.fuego_tic=int(e.fuego_tic)-1
				if int(e.fuego_tic)<=0:
					e.fuego_tic=30
					_herir(e,int(e.fuego_dano),100,true)
		elif paso-e.caido>=77:
			enemigos.erase(e)
			_crear(e.fila)
	for v in vuelos.duplicate():
		if v.fin>paso: continue
		vuelos.erase(v)
		impactos.append(v)
		var rama_v:String=str(v.get("rama",""))
		if impactos_por_rama.has(rama_v): impactos_por_rama[rama_v]=int(impactos_por_rama[rama_v])+1
		var dmg:int=int(v.get("dano",C.DANOS[clase]))
		var ign:int=int(v.get("ignora_blindaje_pct",100 if clase==4 else 0))
		var fd:int=int(v.get("fuego_dano",0))
		var fp:int=int(v.get("fuego_pasos",0))
		if clase==5:
			for e in enemigos:
				if absf(e.x-v.centro)<=C.RADIO:
					_herir(e,dmg,ign,false)
					_aplicar_fuego(e,fd,fp)
		else:
			_herir(v.objetivo,dmg,ign,false)
			_aplicar_fuego(v.objetivo,fd,fp)
			var perf:int=int(v.get("perforacion",0))
			if perf>0:
				var detras:=enemigos.filter(func(o):return o.vida>0 and o!=v.objetivo and o.x>=v.objetivo.x-12.)
				detras.sort_custom(cerca)
				var d_perf:=dmg
				var ret:int=int(v.get("retencion_pct",65))
				for k in mini(perf,detras.size()):
					d_perf=maxi(1,int(floor(float(d_perf*ret)/100.)))
					perforaciones+=1
					_herir(detras[k],d_perf,ign,false)
					_aplicar_fuego(detras[k],fd,fp)
	while not impactos.is_empty() and paso-impactos.front().fin>34: impactos.pop_front()
	while not disparos_recientes.is_empty() and paso-disparos_recientes.front()>47: disparos_recientes.pop_front()
	if paso<turno: return
	if recargando:
		recargando=false
		balas=C.CARGADOR[clase]
	var blanco:=objetivo()
	if not blanco.is_empty(): _tiro(blanco)

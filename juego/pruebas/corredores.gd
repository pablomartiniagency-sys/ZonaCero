extends RefCounted
## Las tres series comparten entradas, semilla y tramos. La tercera aísla la selección del blanco.
const Sim=preload("res://simulacion/incursion.gd")
const Eras=preload("res://datos/eras.gd")
const Precio=preload("res://simulacion/despliegue.gd").COSTE

static func medir(saldo:int, semilla:int, modo:int) -> Dictionary:
	var s:=Sim.new(saldo,semilla)
	s.prioridad=modo==1
	var entradas:=[]
	var primero:=-1
	var rifle:=-1
	if modo and s.contratar(): rifle=0
	while s.en_marcha() and s.paso_actual()<4000:
		s.avanzar()
		if modo and not s.especial and s.contratar(): rifle=s.paso_actual()
		for e in s.extraer_eventos():
			if e.tipo=="entrada":
				entradas.append([e.id,e.paso,e.distancia,e.get("corredor",false)])
				if e.get("corredor",false) and primero<0: primero=e.paso
	var f:=s.instantanea()
	return {"semilla":semilla,"inicio":saldo,"tipo":modo,"primer_corredor":primero,"rifle":rifle,
		"entradas":entradas,"golpes":f.golpes,"contactos":f.contactos,"muro":f.tramos.reduce(func(a,b):return a+b),
		"vida":f.vida,"bajas":f.bajas,"rapidos":f.rapidos,"saldo":f.monedas,"fin":f.estado}

static func probar(test):
	var base=medir(172,Eras.SEMILLA,0)
	var apoyo=medir(172,Eras.SEMILLA,1)
	var control=medir(172,Eras.SEMILLA,2)
	test.comprobar(base.entradas==apoyo.entradas and base.entradas==control.entradas and base.entradas.size()==Eras.TOTAL,"Mismas entradas")
	test.comprobar(base.fin=="despejado" and apoyo.fin=="despejado" and base.rapidos==Eras.RAPIDOS,"Ambas defensas superan la muestra")
	test.comprobar(base.golpes>apoyo.golpes and control.golpes>apoyo.golpes and apoyo.muro>base.muro,"Prioridad y protección del muro")
	for saldo in [172,157,142,127]:
		var caso=medir(saldo,Eras.SEMILLA,1)
		test.comprobar(caso.entradas==base.entradas and caso.rifle>=0 and caso.rifle<caso.primer_corredor and caso.primer_corredor==Eras.PRIMERO,"Acceso antes de los corredores")
		test.comprobar(caso.saldo==saldo+caso.bajas-Precio and caso.fin=="despejado","Un solo reclutamiento")
		print("C02 saldo ",saldo," · acceso ",caso.rifle," · corredor ",caso.primer_corredor," · golpes ",caso.golpes)
	var prueba:=Sim.new(Precio-1)
	test.comprobar(not prueba.contratar(),"No adelantar monedas")
	for i in 200: prueba.avanzar()
	test.comprobar(prueba.contratar() and not prueba.contratar(),"Refuerzo único")
	print("C02 golpes · dos Voluntarios ",base.golpes," · con prioridad ",apoyo.golpes," · sin prioridad ",control.golpes)

extends RefCounted
const S=preload("res://simulacion/galeria.gd")
const C=preload("res://datos/clases.gd")
var errores:=0
var fotos:="--capturas" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"

func verificar(ok:bool,detalle:String):
	if not ok:
		errores+=1
		push_error(detalle)

func _reglas(h:int):
	var s=S.new(h)
	for j in 30: s.avanzar()
	verificar(s.disparos==1 and s.vuelos.size()==(5 if h==2 else 1),"Proyectiles iniciales")
	var blanco=s.vuelos[0].objetivo
	verificar(blanco.fila==[0,1,0,0,3,1][h],"Selección de "+C.NOMBRES[h])
	for j in 33: s.avanzar()
	match h:
		0: verificar(s.dano==6 and s.bajas==0,"Tiro simple")
		1: verificar(s.dano==24 and s.bajas==1,"Prioridad al corredor")
		2: verificar(s.dano==32 and s.bajas==1 and s.enemigos[1].vida==10,"Reparto de postas")
		3: verificar(s.disparos==3 and s.bajas==1,"Ráfaga de tres")
		4: verificar(s.bajas==1 and s.dano==60,"Atravesar la coraza")
		5: verificar(s.bajas>=2 and s.dano>32,"Daño en el radio de la granada")
	var recargas:=0
	for j in 1740:
		var previo:bool=s.recargando
		s.avanzar()
		if not previo and s.recargando: recargas+=1
		verificar(s.balas>=0 and s.balas<=C.CARGADOR[h] and s.enemigos.size()==5,"Límites de cargador y blancos")
	verificar(recargas>=3 and s.vuelos.size()<=5 and s.bajas>2,"Renovación en "+C.NOMBRES[h])
	print("D01 ",C.NOMBRES[h]," · ",s.disparos," tiros · ",s.bajas," bajas · ",recargas," recargas")

func foto(panel,nombre):
	if not fotos: return
	panel.queue_redraw()
	await RenderingServer.frame_post_draw
	var ruta="user://D01-%s-%d.png"%[nombre,panel.get_window().size.x]
	verificar(panel.get_viewport().get_texture().get_image().save_png(ruta)==OK,ruta)

func probar(panel):
	panel.set_process(false)
	for i in 6:
		_reglas(i)
		panel._elegir(i)
		panel.tiempo=[1.4,1.3,.04,.62,.09,.69][i]
		await foto(panel,"peloton%d"%i)
	for i in 6:
		var centro=panel._tarjeta(i).get_center()
		verificar(panel._localizar(centro)==10+i,"Área de selección")
		panel._elegir(panel._localizar(centro))
		for j in 32: panel._process(1./60.)
		await foto(panel,str(i))
		panel._elegir(6)
		panel._process(.1)
		verificar(panel.combate.paso==32,"Pausa")
		panel._elegir(7)
		panel._elegir(6)
		panel._process(.20)
		verificar(panel.combate.paso==35,"Cámara lenta")
		panel._elegir(7)
		for j in 17: panel._process(1./60.)
		await foto(panel,"impacto%d"%i)
		var resultados=[]
		for hz in [30,60,120]:
			panel._elegir(i)
			for j in 7*hz: panel._process(1./hz)
			var sim=panel.combate
			resultados.append([sim.paso,sim.dano,sim.bajas,sim.balas,sim.disparos])
		verificar(resultados[0]==resultados[1] and resultados[0]==resultados[2],"Mismo resultado a 30, 60 y 120 Hz")
		panel._elegir(9)
		verificar(panel.combate==null and panel.tiempo==0.,"Volver al pelotón")
	print("Prueba D01 · ",errores," fallos · ",panel.get_window().size)
	panel.get_tree().quit(0 if errores==0 else 1)

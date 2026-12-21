extends "res://pruebas/minuto.gd"
## Recorrido aislado de la campaña con las mismas compras y eventos que en Jugar.
var escena

func foto(nombre: String) -> void:
	if not fotos: return
	await RenderingServer.frame_post_draw
	var ruta := "user://B05-%s-%d.png" % [nombre,get_window().size.x]
	comprobar(get_viewport().get_texture().get_image().save_png(ruta) == OK, ruta)

func avanzar(paso: int, ritmo := 0) -> void:
	var r = escena.reloj
	if not video: ritmo = 0
	while r.partida.en_marcha() and r.partida.paso_actual()<paso:
		var pasos: int = paso-r.partida.paso_actual()
		if ritmo>0: pasos = mini(pasos,ritmo)
		r.actualizar(pasos/60.)
		escena._presentar(pasos/60. if r.partida.en_marcha() else 0.)
		if ritmo>0: await get_tree().process_frame

func final(hasta: int) -> void:
	while escena._escenario._final<hasta:
		await get_tree().process_frame
		escena._presentar(get_process_delta_time())

func comprobar_poses() -> void:
	var pose := preload("res://vista/poses.gd").new()
	pose.soldado(0.,0.,3.,-1.,false,false,0.)
	var pie: Vector2 = pose.joints.sleg[2]
	var boca := pose.muzzle
	pose.soldado(.04,.04,3.,-1.,false,false,0.)
	comprobar(pose.joints.sleg[2]==pie and pose.muzzle.y<boca.y,"Retroceso con la bota plantada")
	pose.soldado(.95,.95,.95,.95,false,false,0.)
	comprobar(pose.s_hip.y>650. and pose.pins.neck.y>615. and pose.muzzle.distance_to(pose.joints.sarm[2])>90.,"Cadera, cuello y arma al terminar la caída")
	for clase in 3:
		var talentos=["fusil","placas","centinela"]
		pose.soldado(0.,0.,3.,-1.,true,false,-.1,clase,talentos)
		var origen=pose.muzzle
		var bota=pose.bones.bota
		var apoyo=pose.joints.sfar[2]
		comprobar(absf(pose.barrel.angle()+.1)<.001 and pose.muzzle.x>apoyo.x,"Cañón y mira %d"%clase)
		pose.soldado(.04,.04,3.,-1.,true,false,-.1,clase,talentos)
		comprobar(pose.bones.bota==bota and pose.muzzle.y<origen.y and pose.muzzle.x<origen.x,"Retroceso %d"%clase)
		pose.soldado(.53,.53,3.,-1.,true,true,0.,clase,talentos,1.1)
		comprobar(pose.joints.sfar[2].distance_to(apoyo)>90 and pose.bones.cargador.origin.distance_to(pose.joints.sfar[2])<9,"Recambio en el cinturón %d"%clase)
		pose.soldado(1.13,1.13,3.,-1.,true,true,-.1,clase,talentos,1.1)
		comprobar(pose.joints.sfar[2].distance_to(apoyo)<25 and pose.bones.bota==bota,"Retoma el apoyo %d"%clase)
		pose.soldado(1.,1.,1.,1.,true,false,0.,clase,talentos)
		comprobar(pose.pins.neck.y>615 and pose.bones.arma.origin.distance_to(pose.joints.sarm[2])>90,"Arma suelta %d"%clase)
	pose.soldado(0.,0.,3.,-1.,true,false,0.)
	var agarre:Vector2=pose.muzzle-pose.joints.sarm[2]
	pose.apoyar()
	var rodilla:Vector2=pose.joints.sleg[1]
	comprobar(rodilla.y>680 and (pose.muzzle-pose.joints.sarm[2]).is_equal_approx(agarre),"El arma acompaña a las manos al bajar")
	pose.soldado(.04,.04,3.,-1.,true,false,0.)
	pose.apoyar()
	comprobar(pose.joints.sleg[1]==rodilla,"La rodilla no se desliza por el retroceso")
	pose.soldado(1.,1.,1.,1.,true,false,0.)
	var caida:=pose.muzzle
	pose.apoyar()
	comprobar(pose.muzzle==caida,"La caída suelta el arma también en primera línea")
	pose.soldado(0.,3.,5.,-1.,true,false,0.)
	var mano:Vector2=pose.joints.sfar[2]
	var bota_fija:Transform2D=pose.bones.bota
	pose.vigilar(1,1.)
	comprobar(pose.joints.sfar[2].distance_to(mano)>40. and pose.bones.bota==bota_fija,"Ajuste del casco con el apoyo fijo")
	pose.soldado(.5,.5,5.,-1.,true,true,0.)
	pose.apoyar()
	var cuello_alto:Vector2=pose.bones.pelo.origin
	pose.cubrir(1.)
	comprobar(pose.bones.pelo.origin.y>cuello_alto.y+20 and pose.joints.sleg[1]==rodilla,"Agacharse tras los sacos al recargar")
	pose.caminante(0.,1,1.3,false,3.,0.,3.,-1.)
	var cuello: Vector2 = pose.pins.zneck
	pose.caminante(.08,1,1.3,false,3.,0.,.08,-1.)
	comprobar(pose.pins.zneck.x>cuello.x,"Respuesta del caminante al impacto")
	pose.caminante(1.,1,1.3,false,3.,0.,1.,1.)
	comprobar(pose.pins.zneck.y>615. and pose.z_hip.y>630.,"Caminante abatido")

func probar(menu) -> void:
	comprobar_poses()
	await get_tree().process_frame
	comprobar(menu.archivo==null,"No tocar la partida de campaña")
	pulsar(menu,"Jugar")
	escena = menu.ensayo
	escena.set_process(false)
	var vista = escena._vista
	var camara = escena._escenario
	pulsar(escena,"Carta")
	await avanzar(40,2)
	await avanzar(42,1)
	comprobar(vista._tiros[1].has("salida") and not vista._tiros[1].carabina,"Pistola y punto de salida")
	await foto("Pistola")
	await avanzar(154,2)
	await avanzar(2830)
	await avanzar(2920,2)
	await foto("Horda")
	pulsar(escena,"Consultas/Zoom")
	await avanzar(2954,2)
	comprobar(camara.scale.x>1.6,"Acercar al frente")
	await foto("Detalle")
	await avanzar(3090,1)
	await foto("Contacto")
	pulsar(escena,"Pausa")
	var antes: Dictionary = escena.reloj.partida.instantanea()
	pulsar(escena,"Consultas/Zoom")
	comprobar(camara.scale.x<1. and antes==escena.reloj.partida.instantanea(),"Zoom en pausa")
	pulsar(escena,"Consultas/Zoom")
	pulsar(escena,"Pausa")
	await avanzar(3312)
	await avanzar(3378,1)
	comprobar(escena.reloj.partida.terminada() and vista._derribos.has(1),"Baja del Voluntario")
	await final(20)
	await foto("Caida")
	await final(53)
	await foto("Suelo")
	comprobar(not camara._persiana.visible,"Nunca sellar en derrota")
	escena.reiniciar()
	pulsar(escena,"Carta")
	await avanzar(1800)
	escena.comprar("carabina")
	await avanzar(3150)
	await avanzar(3180,2)
	escena.comprar("refuerzo")
	await avanzar(3201,1)
	await foto("Refuerzo")
	await avanzar(3281,1)
	comprobar(vista._armas.size()==2 and vista._tiros[2].carabina,"Dos puestos con Carabina")
	await foto("Carabina")
	await avanzar(3368,1)
	pulsar(escena,"Consultas/Zoom")
	await avanzar(3460,2)
	await avanzar(3599)
	while not vista._estado.has("duelo") and escena.reloj.partida.en_marcha():
		await avanzar(escena.reloj.partida.paso_actual()+2,2)
	var inicio: int = camara._inicio
	comprobar(inicio>=3600,"Entrada del Velocista")
	await avanzar(inicio+68,2)
	await foto("Salto")
	await avanzar(inicio+145,2)
	pulsar(escena,"Consultas/Zoom")
	await avanzar(inicio+238,2)
	await foto("Duelo")
	await avanzar(5100,2)
	comprobar(vista._estado.estado=="despejado" and vista._estado.bajas==78 and vista._estado.vida==25,"Mismo resultado de campaña")
	await final(155)
	await foto("Cerrojo")
	await final(242)
	comprobar(vista._estado.parte.sellado and camara._persiana.visible,"Sellado de victoria")
	if video: await get_tree().create_timer(1.).timeout
	if not video:
		escena.volver.emit()
		for i in 3: await get_tree().process_frame
		pulsar(menu,"Horda")
		escena = menu.ensayo
		comprobar(escena._archivo==null and escena.reloj.partida.paso_actual()>=2820 and escena._escenario.detalle,"Prueba de horda aislada")
		escena.reiniciar()
		comprobar(escena.reloj.partida.paso_actual()==2820,"Repetir la horda")
		await foto("HordaRapida")
		escena._escenario._reducido = true
		escena._presentar(0.)
		var fijo: Transform2D = escena._escenario.transform
		await avanzar(2940)
		comprobar(escena._escenario.transform==fijo and escena._vista.reducido,"Cámara estable con movimiento reducido")
	print("Prueba B05 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores==0 else 1)

extends SceneTree
## --script ../pruebas/combate.gd -- --primera-linea [--tomas]
## Reproduce una sola partida del Voluntario sin abrir el archivo personal.
var errores:=0
var tomas:=false

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if "--primera-linea" not in args:
		push_error("La prueba requiere --primera-linea para aislar el perfil")
		quit(1)
		return
	tomas="--tomas" in args and DisplayServer.get_name()!="headless"
	call_deferred("_probar")

func comprobar(ok:bool,mensaje:String):
	if not ok:
		push_error(mensaje)
		errores+=1

func _poses():
	var p:=preload("res://vista/poses.gd").new()
	p.en_frente=true
	var giros:=[]
	for rifle in [false,true]:
		var intervalo:float=(30. if rifle else 41.)/60.
		p.soldado(0.,0.,5.,-1.,rifle,true,0.,0,[],intervalo)
		p.apoyar()
		var rodilla:Vector2=p.joints.sleg[1]
		var boca:=p.muzzle
		for i in range(1,roundi(intervalo*60.)+1):
			var t:=i/60.
			p.soldado(t,t,5.,-1.,rifle,true,0.,0,[],intervalo)
			p.apoyar()
			p.cubrir(p.gesto)
			comprobar(p.joints.sleg[1]==rodilla,"Rodilla fija durante la recarga")
			comprobar(p.joints.sarm[2].is_equal_approx(p.bones.arma.origin),"Empuñadura en la mano")
			if i==2:
				comprobar(p.cierre>.8 and p.muzzle.y<boca.y,"Cierre y retroceso")
				giros.append(absf(p.barrel.angle()))
			if p.fase_carga>.44 and p.fase_carga<.71:
				comprobar(p.joints.sfar[2].distance_to(p.bones.cargador.origin)<18,"Repuesto en la mano libre")
		var fin:=p.muzzle
		comprobar(p.gesto==0. and p.cierre==0.,"Recarga completa")
		# Comparar en la misma fase respiratoria.
		p.soldado(intervalo,0.,5.,-1.,rifle,false,0.,0,[],intervalo)
		p.apoyar()
		comprobar(fin.is_equal_approx(p.muzzle),"En posición al siguiente disparo")
	comprobar(giros[0]>giros[1],"La pistola levanta más la boca que la Carabina")
	p.caminante(1.,3,.4,false,3.,0.,.07,-1.,false,.8)
	var cuello:Vector2=p.pins.zneck
	var pie:Vector2=p.joints.zleg[2]
	p.caminante(1.,3,.4,false,3.,0.,.07,-1.,false,1.3)
	comprobar(p.pins.zneck.x>cuello.x and p.joints.zleg[2]==pie,"Impulso distinto con el mismo apoyo")

func _probar():
	_poses()
	var menu=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(menu)
	await process_frame
	var juego=menu.ensayo
	if menu.archivo!=null or not juego or juego._archivo!=null:
		push_error("Perfil sin aislar")
		quit(1)
		return
	juego.set_process(false)
	juego.reclutar()
	var r=juego.reloj
	var f=juego._vista
	var sim=r.partida
	var impactos:={}
	var bajas:=0
	var perforaciones:=0
	var anterior:={}
	for paso in range(1,2021):
		if paso in [1260,1510,1660,1850]: juego._zoom()
		if paso==1655:
			for id in ["apoyo","pulso","mira","fusil"]:
				comprobar(sim.invertir(id),"Aprender "+id)
		r.actualizar(1./60.)
		juego._presentar(1./60.)
		comprobar(f._trayectos.size()==f._estado.balas.size(),"Un trazado por proyectil en vuelo")
		for e in f._chispas:
			if e.paso!=paso: continue
			if e.get("mortal",false): bajas+=1
			if anterior.has(e.bala):
				perforaciones+=1
				comprobar(is_equal_approx(e.recorrido,anterior[e.bala].distance_to(e.centro)),"Continuidad al atravesar un blanco")
			anterior[e.bala]=e.centro
			impactos[e.bala]=true
		if paso==1690:
			var posicion=f._armas[1].boca
			var cantidad=f._chispas.size()
			juego.pausa()
			juego._presentar(0.)
			comprobar(f._armas[1].boca==posicion and f._chispas.size()==cantidad,"Pausa sin duplicar la reacción")
			juego.pausa()
		if tomas and paso>=1130:
			# A 30 fotogramas por segundo, dos acercamientos a media velocidad.
			if paso%2==0 or (paso>=1350 and paso<1490) or (paso>=1670 and paso<1820):
				await process_frame
	var s:Dictionary=sim.instantanea()
	comprobar(s.defensores.size()==1 and s.mejorada and perforaciones>0,"Un Voluntario con las dos armas")
	comprobar(s.bajas==bajas and impactos.size()>bajas,"Heridas y bajas según los eventos reales")
	comprobar(f._vainas.size()<=3 and f._chispas.size()<=4,"Efectos transitorios acotados")
	print("Voluntario · ",s.disparos," tiros · ",bajas," bajas · ",perforaciones," segundos contactos · ",root.size)
	print("Prueba R02 · ",errores," fallos")
	quit(0 if errores==0 else 1)

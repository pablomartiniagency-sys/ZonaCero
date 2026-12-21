extends RefCounted
var errores:=0
var fotos:="--capturas" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"

func verificar(ok:bool,detalle:String):
	if not ok:
		errores+=1
		push_error(detalle)

func probar(p):
	p.set_process(false)
	const P=preload("res://vista/parapeto.gd")
	for reforzado in [false,true]:
		verificar(P.estado(1.,reforzado)==(P.ACERO if reforzado else P.MADERA),"Material del tramo entero")
		verificar(P.estado(.5,reforzado)==(P.ABOLLADO if reforzado else P.ASTILLADO),"Daño según material")
		verificar(P.estado(.18,reforzado)==P.RESTOS and P.estado(0.,reforzado)==P.BRECHA,"Distinguir daño crítico y brecha")
	for pieza in P.PIEZAS: verificar(Rect2(Vector2.ZERO,P.ATLAS.get_size()).encloses(pieza),"Recorte de la barricada")
	var identidades:={}
	var clases:={}
	var puestos:=[]
	var apoyo:=0
	var actor:=preload("res://vista/especialistas.gd").new()
	for fila in p.sim.filas:
		verificar(fila.unidad.size()==5 and fila.grupo.size()==30,"Unidades por línea")
		for s in fila.unidad:
			clases[s.h]=true
			var id:int=p.vista.I.ordinal(s.h,s.n,p.sim.FILAS)
			var clave:="carta" if p.vista.I.perfil_de_carta(s.h,id) else str(id>=6)+str(p.vista.I.recorte(s.h,id))
			verificar(not identidades.has(clave),"Rostro repetido")
			identidades[clave]=p.vista.I.NOMBRES[s.h][id]
			var agachado:bool=p.vista._apoyo(s)
			if agachado: apoyo+=1
			actor.colocar(p.vista,s.pie,p.vista._escala(s),Color.WHITE)
			actor.preparar(s.h,0.,0.,false,1.,-.25 if s.h==5 else 0.)
			if agachado: actor.p.apoyar()
			var inicio:Vector2=s.pie+p.vista._anclas(s)[0][0]*p.vista._escala(s)
			verificar(inicio.is_equal_approx(actor.base*actor.p.muzzle),"El disparo sale de su cañón")
			var cuello:Vector2=actor.base*actor.p.bones.pelo.origin
			var cara:=Rect2(cuello-Vector2(12,18),Vector2(25,20))
			for otra in puestos: verificar(not cara.intersects(otra),"Cabezas solapadas")
			puestos.append(cara)
	verificar(apoyo==14,"Diez puestos delanteros y cuatro de precisión con apoyo")
	verificar(clases.size()==6 and puestos.size()==50 and p.sim.figuras.size()==350,"Seis clases y 350 actores")
	verificar(identidades.has("carta"),"Perfil del primer recluta")
	verificar(identidades.size()==50,"50 identidades diferentes")
	for i in 9:
		verificar(p._localizar(p._boton(i).get_center())==i,"Botón "+str(i))
	p._elegir(1)
	p._elegir(8)
	for h in 6:
		p._elegir(h)
		p._process(.3)
		verificar(p.vista.revista==h and p.sim.paso==0,"Inspección sin mover el combate")
		if fotos: await foto(p,"compania"+str(h))
		p._elegir(8)
		if fotos: await foto(p,"recarga"+str(h))
		p._elegir(8)
	p._elegir(6)
	verificar(p.vista.revista<0 and p.modo==1 and p.sim.paso==0,"Regreso al mismo encuadre")
	p._elegir(5)
	p._process(.2)
	verificar(p.sim.paso==0,"Pausa")
	p._elegir(5)
	p._elegir(3)
	p._process(.2)
	verificar(p.sim.paso==3,"Cámara lenta")
	p._elegir(3)
	p._elegir(6)
	verificar(p.sim.paso==0 and p.sim.horda==300,"Reinicio")
	if fotos:
		for i in [0,92,155,365,635]:
			while p.sim.paso<i: p.sim.avanzar()
			p._elegir(0)
			await foto(p,str(i))
			if i==0: verificar(p.vista.visibles==350,"Todos en plano")
			if i in [155,365]:
				p._elegir(1)
				await foto(p,"unidad"+str(i))
				p._elegir(2)
				await foto(p,"muro"+str(i))
		p._elegir(0)
	for asedio in [false,true]:
		if asedio: p._elegir(4)
		verificar(p.sim.asedio==asedio,"Cambiar intensidad")
		var previo:=[]
		for hz in [30,60,120]:
			p._elegir(6)
			for i in (hz*32):
				p._process(1./hz)
				if p.sim.final>=0: break
			var s=p.sim
			var resultado:=[s.final,s.vivos,s.horda,s.tiros]
			if previo: verificar(resultado==previo,"Resultado a "+str(hz)+" Hz")
			previo=resultado
			verificar(s.final>0 and s.vuelos.is_empty(),"Fin de combate")
			verificar(s.horda>0 and s.vivos<50 if asedio else s.horda==0 and s.vivos>0,"Desenlace")
			verificar(s.figuras.filter(func(a):return a.vida>0).size()==s.vivos+s.horda,"Recuento individual")
		print("Asedio ",asedio," · paso final, soldados, zombis, tiros ",previo)
		if fotos: await foto(p,"brecha" if asedio else "victoria")
	print("Prueba D01.3 · ",errores," fallos · ",p.get_window().size)
	p.get_tree().quit(0 if errores==0 else 1)

func foto(p,id):
	await p.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img=p.get_viewport().get_texture().get_image()
	verificar(img.save_png("user://D013-"+id+"-"+str(img.get_width())+".png")==OK,id)

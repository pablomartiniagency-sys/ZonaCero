extends RefCounted
var errores:=0
var fotos:="--capturas" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"

func verificar(ok:bool,detalle:String):
	if not ok:
		errores+=1
		push_error(detalle)

func probar(p):
	p.set_process(false)
	var clases:={}
	var puestos:=[]
	for fila in p.sim.filas:
		verificar(fila.unidad.size()==5 and fila.grupo.size()==30,"Unidades por línea")
		for s in fila.unidad:
			clases[s.h]=true
			var cara:=Rect2(s.pie-Vector2(12,55),Vector2(25,20))
			for otra in puestos: verificar(not cara.intersects(otra),"Cabezas solapadas")
			puestos.append(cara)
	verificar(clases.size()==6 and puestos.size()==50 and p.sim.figuras.size()==350,"Seis clases y 350 actores")
	for i in 8:
		verificar(p._localizar(p._boton(i).get_center())==i,"Botón "+str(i))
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
	print("Prueba D01.1 · ",errores," fallos · ",p.get_window().size)
	p.get_tree().quit(0 if errores==0 else 1)

func foto(p,id):
	await p.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img=p.get_viewport().get_texture().get_image()
	verificar(img.save_png("user://D011-"+id+"-"+str(img.get_width())+".png")==OK,id)

extends SceneTree
## Ejecutar desde la raíz con Godot --path juego -s ../pruebas/hoja.gd
## Reutiliza el esqueleto de D01 para reducir el coste de dibujar 350 figuras.
const F=preload("res://vista/fotogramas.gd")
const C=preload("res://datos/clases.gd")
const Actor=preload("res://vista/especialistas.gd")
var capa:Node2D
var hoja:=-1

func _initialize():
	generar.call_deferred()

func generar():
	for numero in [-1,0,1]:
		hoja=numero
		if not await hornear():
			quit(1)
			return
	quit()

func hornear():
	capa=Node2D.new()
	var v:=SubViewport.new()
	v.size=Vector2i(4000,4048) if hoja<0 else Vector2i(F.CELDA*F.DETALLE*12.)
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(v)
	capa.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	capa.draw.connect(pintar)
	v.add_child(capa)
	await RenderingServer.frame_post_draw
	var img:=v.get_texture().get_image()
	var fallos:=[]
	for i in (F.TOTAL if hoja<0 else F.POR_HOJA):
		var cuadro:=F.region(i) if hoja<0 else F.detalle(i)
		var r:=img.get_region(Rect2i(cuadro)).get_used_rect()
		if not r.has_area() or r.position.x==0 or r.position.y==0 or r.end.x>=cuadro.size.x or r.end.y>=cuadro.size.y:
			fallos.append(i)
	print("Fotogramas incompletos ",fallos.size()," ",fallos.slice(0,35))
	v.queue_free()
	if not fallos.is_empty(): return false
	var ruta:="filas" if hoja<0 else "detalle"+str(hoja)
	return img.save_png("res://arte/brigada/"+ruta+".png")==OK

func pintar():
	for n in (F.TOTAL if hoja<0 else F.POR_HOJA):
		var i:int=n if hoja<0 else n+hoja*F.POR_HOJA
		var a:=Actor.new()
		var cuadro:=F.region(i) if hoja<0 else F.detalle(i)
		var factor:=1. if hoja<0 else F.DETALLE
		a.colocar(capa,cuadro.position+F.pie(i)*factor,F.ESCALA*factor,Color.WHITE)
		if i<6*F.PASOS:
			var h:=floori(i/float(F.PASOS))
			var j:=i%F.PASOS
			var duracion:float=C.RECARGA[h]/60.
			var tiro:=3. if j<4 or j>=32 else (j-4)*.05 if j<12 else duracion*(j-12)/20.
			a.preparar(h,j*PI/4. if j<4 else 0.,tiro,j>=12 and j<32,duracion,-.25 if h==5 else 0.,5.,(j-32)/15. if j>=32 else -1.)
			a.pintar(h)
		else:
			var z:=i-6*F.PASOS
			var j:=z%F.ANDAR
			var h:=floori(z/float(F.ANDAR))
			a.p.caminante(j*.05,h,j/12.,j>=24,(j-30)/15. if j>=30 else 4.,(j-24)/6. if j>=24 and j<30 else 0.,4.,(j-36)*.055 if j>=36 else -1.,h==1)
			a.zombie(h==1)
			if h==2:
				a.part("torax","hombro",true,Color(2.,2.,2.))
				capa.draw_set_transform_matrix(a.base*a.p.bones.craneo)
				a.caja(99,2,86,34,Color("263748"))
				a.caja(113,-4,57,9,Color("859598"))
				a.caja(91,28,95,9,Color("111820"))
				a.caja(101,23,78,6,Color("a7b2b9"))
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)

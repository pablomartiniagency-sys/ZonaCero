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
	for numero in [-1,0,1,2,3]:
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
	capa.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	capa.draw.connect(pintar)
	v.add_child(capa)
	await RenderingServer.frame_post_draw
	var img:=v.get_texture().get_image()
	var fallos:=[]
	for i in (F.TOTAL if hoja<0 else F.POR_HOJA):
		var cuadro:=F.region(i) if hoja<0 else F.detalle(i)
		var r:=img.get_region(Rect2i(cuadro)).get_used_rect()
		if not r.has_area() or r.position.x==0 or r.position.y==0 or r.end.x>=cuadro.size.x or r.end.y>=cuadro.size.y:
			fallos.append([i,r])
	print("Fotogramas incompletos ",fallos.size()," ",fallos.slice(0,35))
	v.queue_free()
	if not fallos.is_empty(): return false
	var ruta:="filas" if hoja<0 else "detalle"+str(hoja)
	return img.save_png("res://arte/brigada/"+ruta+".png")==OK

func pintar():
	for n in (F.TOTAL if hoja<0 else F.POR_HOJA):
		var i:int=n if hoja<0 else n+hoja*F.POR_HOJA
		if hoja==3:
			var bloque:=floori(n/16.)
			i=(bloque if bloque<6 else 2*(bloque-6))*F.PASOS
		if hoja==2: i=n+floori(n/float(F.PASOS))*F.PASOS
		var a:=Actor.new()
		var cuadro:=F.region(i) if hoja<0 else F.detalle(n)
		var factor:=1. if hoja<0 else F.DETALLE
		a.colocar(capa,cuadro.position+F.pie(i)*factor,F.ESCALA*factor,Color.WHITE)
		if i<6*F.PASOS:
			var h:=floori(i/float(F.PASOS))
			var j:=i%F.PASOS
			a.identidad=-2
			F.preparar(a,h,48+n%16 if hoja==3 else j,hoja==2 or (hoja==3 and n>=96))
			a.pintar(h)
		else:
			var z:=i-6*F.PASOS
			var j:=z%F.ANDAR
			var h:=floori(z/float(F.ANDAR))
			a.p.caminante(j*.05,h,j/12.,j>=24,(j-30)/15. if j>=30 else 4.,(j-24)/6. if j>=24 and j<30 else 0.,4.,(j-36)*.055 if j>=36 else -1.,h==1)
			a.zombie(h==1)
			if h==2: a.coraza()
		capa.draw_set_transform_matrix(Transform2D.IDENTITY)

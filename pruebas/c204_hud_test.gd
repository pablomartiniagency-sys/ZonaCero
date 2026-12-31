extends SceneTree
## --headless comprueba las órdenes. En Vulkan guarda vistas aisladas a dos tamaños.
const Mando := preload("res://../pruebas/c20_pinar_hud.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
var hud := Mando.new()
var campo := Campo.new()
var estado := "jugar"
var panel: Node2D
var fallos := 0

func _initialize() -> void:
	_probar.call_deferred()

func _verificar(posicion: Vector2, resultado: String) -> void:
	if hud.hit(posicion,estado)!=resultado:
		push_error("%s, %s: esperaba %s"%[estado,posicion,resultado])
		fallos+=1

func _probar() -> void:
	for modo in ["jugar","pausa"]:
		estado=modo
		for i in 6:
			_verificar(hud._tarjeta(i).get_center(),"clase%d"%i)
		_verificar(hud.PAUSA.get_center(),"pausa")
		_verificar(hud.VELOCIDAD.get_center(),"velocidad")
		_verificar(hud.MEJORAR.get_center(),"mejorar")
		_verificar(hud.GRANADA.get_center(),"granada" if modo=="jugar" else "")
		_verificar(hud.PLANTAR.get_center(),"mina" if modo=="jugar" else "")
		_verificar(hud.FICHAS.get_center(),"clases")
		_verificar(hud.HABILIDADES.get_center(),"habilidades")
		_verificar(hud.DEFENSA.get_center(),"defensa")
		_verificar(Vector2(640,450),"")
	for modo in hud.PANELES:
		estado=modo
		_verificar(hud.CERRAR.get_center(),"pausa")
		_verificar(hud.MEJORAR.get_center(),"pausa")
		_verificar(hud.CUADRO.get_center(),"")
	if DisplayServer.get_name()!="headless":
		await _capturas()
	print("C20.4 · HUD · %d fallos"%fallos)
	quit(1 if fallos else 0)

func _capturas() -> void:
	var carpeta := ProjectSettings.globalize_path("res://../capturas/pinar/hud204")
	DirAccess.make_dir_recursive_absolute(carpeta)
	root.content_scale_size=Vector2i(1600,900)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	panel=Node2D.new()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(panel)
	hud.torretas=preload("res://../pruebas/f03_fortificacion.gd").new()._atlas("f03_torretas")
	panel.draw.connect(func(): hud.dibujar(panel,campo,estado,""))
	for resolucion in [Vector2i(800,450),Vector2i(1280,720)]:
		root.size=resolucion
		await process_frame
		for modo in ["jugar","pausa","clases","habilidades","defensa"]:
			estado=modo
			panel.queue_redraw()
			await RenderingServer.frame_post_draw
			var imagen := root.get_texture().get_image()
			if imagen.get_size()!=resolucion or imagen.save_png(carpeta.path_join("%s-%d.png"%[modo,resolucion.x]))!=OK:
				fallos+=1

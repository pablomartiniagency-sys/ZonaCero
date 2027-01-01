extends "res://../pruebas/c208_rend_pinar.gd"
## Misma expedición que en el primer vídeo, sin cortes en el tramo medido.
const Laboratorio := preload("res://../pruebas/c209_laboratorio.gd")

func _ejecutar() -> void:
	if DisplayServer.get_name()=="headless" or not medir: return quit(1)
	ensayo=true
	campo=CampoCronometrado.new()
	_montar_convoy()
	if not arte.cargar() or bases.has(null): return quit(1)
	arte.pivote_torre=bosque.PIVOTE
	hud.torretas=arte.torretas
	arte.era=0
	s=campo
	a=campo
	_montar()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_reiniciar()
	var previo := 0
	for z in range(1,6):
		if z>1: _accion("avanzar")
		if campo.zona!=z: return quit(1)
		_accion("jugar")
		var piloto := Laboratorio.Piloto.new(semilla,"mixta","experto","siempre","convoy")
		while campo.paso<10800 and not campo.fin:
			if z==5 and campo.paso==2320:
				_presentar()
				for i in 45: await RenderingServer.frame_post_draw
				previo=Time.get_ticks_usec()
			piloto.actuar(campo)
			_paso_combate()
			fotograma+=1
			if previo:
				_presentar()
				await RenderingServer.frame_post_draw
				var ahora:=Time.get_ticks_usec()
				tiempos.append((ahora-previo)*.001)
				simulacion.append((campo as CampoCronometrado).uso*.001)
				previo=ahora
		if not campo.victoria: return quit(1)
		_registrar_cierre()
		estado="fin"
		if z<5: piloto.campamento(reservas)
	print(root.size," · ",RenderingServer.get_video_adapter_name())
	print("Valle · paso ",campo.paso," · bajas ",campo.bajas," · vivos ",campo.aliados," · oro ",campo.oro)
	if campo.paso!=4477 or campo.bajas!=301 or campo.aliados!=10 or campo.oro!=405: return quit(1)
	_resumen("valle_sim",simulacion)
	_resumen("valle_total",tiempos)
	quit(0)

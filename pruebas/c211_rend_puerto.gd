extends "res://../pruebas/c208_rend_pinar.gd"
## Desde la segunda oleada hasta la última caída, sin cortes ni grabación.
const Puerto := preload("res://../pruebas/c211_laboratorio.gd")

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
	var previo:=0
	var jefe:=PackedFloat64Array()
	var fin_puerto:=-1
	for z in range(1,7):
		if z>1: _accion("avanzar")
		if campo.zona!=z: return quit(1)
		_accion("jugar")
		var piloto:=Puerto.Piloto.new(semilla,"mixta","experto","siempre","convoy",5)
		while campo.paso<10800:
			if z==6 and campo.paso==810:
				_presentar()
				for i in 45: await RenderingServer.frame_post_draw
				previo=Time.get_ticks_usec()
			if not campo.fin: piloto.actuar(campo)
			_paso_combate()
			fotograma+=1
			if previo:
				_presentar()
				await RenderingServer.frame_post_draw
				var ahora:=Time.get_ticks_usec()
				var ms:=(ahora-previo)*.001
				tiempos.append(ms)
				simulacion.append((campo as CampoCronometrado).uso*.001)
				if campo.jefe_activo: jefe.append(ms)
				previo=ahora
			if campo.fin:
				if z<6: break
				if fin_puerto<0: fin_puerto=campo.paso
				if campo.paso>=fin_puerto+DURACION: break
		if not campo.victoria: return quit(1)
		_registrar_cierre()
		estado="fin"
		if z<6: piloto.campamento(reservas)
	print(root.size," · ",RenderingServer.get_video_adapter_name())
	print("Puerto · paso ",fin_puerto," · cuerpos ",depositados," · vivos ",campo.aliados," · oro ",campo.oro)
	if fin_puerto!=4303 or depositados!=501 or campo.aliados!=20 or campo.oro!=38 or jefe.is_empty(): return quit(1)
	_resumen("puerto_sim",simulacion)
	_resumen("puerto_total",tiempos)
	_resumen("incendiario_total",jefe)
	for i in tiempos.size():
		if tiempos[i]>1000./60.: print("Lento · ",811+i," · total ",tiempos[i]," ms · simulación ",simulacion[i]," ms")
	quit(0)

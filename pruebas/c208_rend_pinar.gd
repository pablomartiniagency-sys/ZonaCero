extends "res://../pruebas/c20_pinar.gd"
## Misma ruta en C20.7 y C20.8. Un paso de 1/60 s por imagen, sin capturas.
## Ver plan/c208_rend.md para ejecutar ambas mediciones en proyectos separados.

class CampoCronometrado extends Pinar:
	var uso := 0

	func avanzar() -> void:
		var inicio := Time.get_ticks_usec()
		super()
		uso = Time.get_ticks_usec() - inicio

func _ejecutar() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("La medición de presentación necesita una ventana.")
		return quit(1)
	ensayo = true
	campo = CampoCronometrado.new()
	var inicio := Time.get_ticks_usec()
	_montar_convoy()
	print("Preparación del convoy %.3f ms" % ((Time.get_ticks_usec() - inicio) * .001))
	if not arte.cargar(): return quit(1)
	arte.pivote_torre = bosque.PIVOTE
	hud.torretas = arte.torretas
	arte.era = 0
	s = campo
	a = campo
	_montar()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_reiniciar()
	_accion("jugar")
	# Preparamos el tramo final, incluido el líder, con las órdenes de la demo.
	while campo.paso < 2600 and not campo.fin:
		_orden_mixta(bot)
		_paso_combate()
		fotograma += 1
	if campo.fin: return quit(1)
	_presentar()
	for i in 45: await RenderingServer.frame_post_draw
	var otros := PackedFloat64Array()
	var previo := Time.get_ticks_usec()
	while final < 0 or campo.paso < final + DURACION:
		fotograma += 1
		if not campo.fin: _orden_mixta(bot)
		_paso_combate()
		if campo.fin and final < 0:
			final = campo.paso
			_registrar_cierre()
			_soltar()
		if campo.paso > 10800: return quit(1)
		_presentar()
		await RenderingServer.frame_post_draw
		var ahora := Time.get_ticks_usec()
		var sim := (campo as CampoCronometrado).uso
		simulacion.append(sim * .001)
		tiempos.append((ahora - previo) * .001)
		otros.append((ahora - previo - sim) * .001)
		previo = ahora
	print(root.size, " · ", RenderingServer.get_video_adapter_name())
	print("Pinar · final ", final, " · cuerpos ", depositados, " · vivos ", campo.aliados, " · oro ", campo.oro)
	if not campo.victoria or depositados != 181 or final != 3504 or campo.aliados != 4 or campo.oro != 35:
		push_error("La secuencia de referencia ha cambiado. Revisa las cargas antes de comparar.")
		return quit(1)
	_resumen("pinar_sim", simulacion)
	_resumen("pinar_resto", otros)
	_resumen("pinar_total", tiempos)
	estado = "fin"
	var entrada := PackedFloat64Array()
	previo = Time.get_ticks_usec()
	_accion("campamento")
	for i in 60:
		fotograma += 1
		panel.queue_redraw()
		await RenderingServer.frame_post_draw
		var ahora := Time.get_ticks_usec()
		entrada.append((ahora - previo) * .001)
		previo = ahora
	print("Apertura del campamento %.3f ms" % entrada[0])
	_resumen("entrada_total", entrada)
	var estancia := PackedFloat64Array()
	for tab in 3:
		_accion("tab" + str(tab))
		if campamento.pestana != tab: return quit(1)
		# Medir cada pestaña tras calentar sus propios recursos.
		for i in 45:
			fotograma += 1
			panel.queue_redraw()
			await RenderingServer.frame_post_draw
		previo = Time.get_ticks_usec()
		for i in 240:
			fotograma += 1
			panel.queue_redraw()
			await RenderingServer.frame_post_draw
			var ahora := Time.get_ticks_usec()
			estancia.append((ahora - previo) * .001)
			previo = ahora
	_resumen("campamento_total", estancia)
	quit(0)

extends Node
## Recorrido real de portada, Campamento y mapa. La ranura es exclusiva de este proceso.
const Inicio := preload("res://inicio/inicio.tscn")
const Jugador := preload("res://pruebas/jugador07.gd")
@onready var root := get_tree().root
var carpeta := ""
var destino := ""
var fotos := "--capturas" in OS.get_cmdline_user_args()
var menu
var fallos := 0

func _ready() -> void:
	var local := OS.has_feature("editor")
	destino = ProjectSettings.globalize_path("res://../capturas") if local else OS.get_executable_path().get_base_dir().path_join("capturas")
	if fotos: DirAccess.make_dir_recursive_absolute(destino)
	var base := destino if local else ProjectSettings.globalize_path("user://")
	carpeta = base.path_join("flujo07-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	_probar.call_deferred()

func comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func foto(nombre: String) -> void:
	await get_tree().process_frame
	if fotos:
		await RenderingServer.frame_post_draw
		var ruta := destino.path_join("j01-%s-%d.png" % [nombre, root.size.x])
		comprobar(root.get_texture().get_image().save_png(ruta) == OK, ruta)

func tecla(codigo: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.pressed = true
	root.push_input(evento, true)
	evento = evento.duplicate()
	evento.pressed = false
	root.push_input(evento, true)

func _portada() -> void:
	menu = Inicio.instantiate()
	menu.perfil_prueba = carpeta
	root.add_child(menu)
	await get_tree().process_frame

func _probar() -> void:
	await _portada()
	await foto("portada")
	comprobar(not menu.get_node("Duelo").visible and not menu.visita.visible, "Portada sin ensayos")
	tecla(KEY_ENTER)
	await foto("campamento")
	if not menu.campamento_nodo:
		push_error("Jugar debe abrir el Campamento")
		get_tree().quit(1)
		return
	tecla(KEY_3)
	await foto("estrellas")
	tecla(KEY_ESCAPE)
	tecla(KEY_4)
	await foto("mapa")
	var mapa = menu.mapa_nodo
	if not mapa:
		push_error("Camioneta debe abrir el mapa")
		get_tree().quit(1)
		return
	mapa._seleccionar_zona(11)
	comprobar(mapa._btn_jugar.disabled and not mapa._btn_simular.visible, "Proteger el progreso")
	mapa._seleccionar_zona(0)
	tecla(KEY_ENTER)
	await foto("primero")
	var defensa = menu.ensayo
	if not defensa:
		push_error("Combatir debe abrir El Pinar")
		get_tree().quit(1)
		return
	comprobar(defensa.reloj == menu.sesion and defensa.reloj.partida.preparando(), "Mismo reloj desde el Campamento")
	tecla(KEY_ENTER)
	await get_tree().process_frame
	var p = defensa.reloj.partida
	comprobar(p.en_marcha(), "Reclutar con Intro")
	tecla(KEY_C)
	await foto("clases")
	comprobar(defensa._ejercito.abierto and defensa.reloj.pausado, "C pausa y muestra el pelotón")
	tecla(KEY_C)
	comprobar(not defensa.reloj.pausado, "Cerrar restaura la marcha")
	defensa.reloj.actualizar(15.0)
	defensa._presentar(0.0)
	await foto("batalla")
	tecla(KEY_H)
	await foto("habilidades")
	comprobar(defensa._consultas.pagina == 1 and defensa.reloj.pausado, "H pausa")
	if p.instantanea().puntos >= 2:
		defensa._aprender("apoyo")
		defensa._aprender("pulso")
	tecla(KEY_ESCAPE)
	tecla(KEY_ESCAPE)
	await get_tree().process_frame
	comprobar(menu.campamento_nodo != null and menu.sesion.partida == p, "Retirada conserva el combate")
	var antes: Dictionary = p.instantanea()
	for i in 2:
		tecla(KEY_ESCAPE)
		await get_tree().process_frame
		menu.free()
		await _portada()
		comprobar(not menu.carga.is_empty() and not menu.archivo.bloqueado, "Carga de disco %d" % (i + 1))
		if menu.carga.is_empty():
			get_tree().quit(1)
			return
		tecla(KEY_ENTER)
		await get_tree().process_frame
		comprobar(menu.campamento_nodo != null and menu.sesion.partida.instantanea() == antes, "Doble carga sin perder la expedición")
	tecla(KEY_ENTER)
	await get_tree().process_frame
	tecla(KEY_ENTER)
	await get_tree().process_frame
	defensa = menu.ensayo
	comprobar(defensa.reloj.pausado and defensa.reloj.partida.instantanea() == antes, "Reanudar en pausa")
	await foto("pausa")
	tecla(KEY_SPACE)
	defensa.set_process(false)
	var copia = defensa.reloj.partida
	for paso in 600:
		p.avanzar()
		copia.avanzar()
	comprobar(copia.instantanea() == p.instantanea(), "Mismos enemigos y disparos tras cargar")
	defensa._presentar(0.0)
	comprobar(defensa.guardar(), "Guardar en curso")
	menu.free()
	await _portada()
	tecla(KEY_ENTER)
	await get_tree().process_frame
	defensa = menu.ensayo
	comprobar(defensa != null and defensa.reloj.pausado, "Continuar desde batalla")
	if not defensa:
		get_tree().quit(1)
		return
	tecla(KEY_SPACE)
	p = defensa.reloj.partida
	for paso in 12000:
		if p.terminada(): break
		for talento in ["mira", "fusil", "carga", "punta", "polvora", "letal", "vigor", "blindaje"]:
			if p._puntos() <= 0: break
			p.invertir(talento)
		if p.voluntarios() == 1: p.reclutar_clase_campana("voluntario", true)
		p.avanzar()
	defensa._presentar(0.0)
	defensa._escenario.omitir()
	for i in 8: await get_tree().process_frame
	await foto("resultado")
	comprobar(p.terminada() and defensa._informe.listo, "Resumen listo")
	print("El Pinar · ", p.resumen())
	if p.terminada() and p._parte.sellado:
		defensa._informe.get_node("Principal").pressed.emit()
		await get_tree().process_frame
		tecla(KEY_1)
		await foto("peloton")
		var panel = menu.campamento_nodo._panel_mando
		var saldo: int = p.resumen().monedas
		panel._clic(Vector2(640, 320))
		comprobar(p.descubrimiento.es_conocida("exploradora") and p.resumen().monedas == saldo, "Descubrir en hoguera")
		tecla(KEY_ESCAPE)
		tecla(KEY_4)
		await get_tree().process_frame
		comprobar(menu.mapa_nodo.zona_sel == 1, "Mapa enfocado en Las Eras")
		tecla(KEY_ENTER)
		await get_tree().process_frame
		comprobar(p.zona == 1 and p.en_marcha() and menu.ensayo.reloj.partida == p, "Viaje real con supervivientes")
		await foto("eras")
		await _hasta_el_final()
	else:
		comprobar(false, "La ruta elegida debe superar El Pinar")
	if fallos == 0: await _derrota()
	menu.free()
	await get_tree().process_frame
	print("J01 · ", fallos, " fallos")
	get_tree().quit(0 if fallos == 0 else 1)

func _doble_carga() -> bool:
	var original = menu.ensayo.reloj.partida
	var antes: Dictionary = original.instantanea()
	for vez in 2:
		menu.ensayo.reloj.pausado = true
		if not menu.ensayo.guardar(): return false
		menu.free()
		await _portada()
		if menu.carga.is_empty() or menu.archivo.bloqueado: return false
		tecla(KEY_ENTER)
		await get_tree().process_frame
		if not menu.ensayo or not menu.ensayo.reloj.pausado: return false
		if menu.ensayo.reloj.partida.instantanea() != antes:
			for k in antes:
				if menu.ensayo.reloj.partida.instantanea().get(k) != antes[k]: print("Cambio en ", k)
			return false
	menu.ensayo.set_process(false)
	tecla(KEY_SPACE)
	var copia = menu.ensayo.reloj.partida
	for i in 30:
		original.avanzar()
		copia.avanzar()
	return original.instantanea() == copia.instantanea()

func _hasta_el_final() -> void:
	for zona in range(1, 12):
		var p = menu.ensayo.reloj.partida
		comprobar(p.en_marcha() and p.zona == zona, "Entrar en Z%d" % (zona + 1))
		menu.ensayo.set_process(false)
		Jugador.decidir(p, false)
		var cargado := false
		var visto := false
		var previsto := false
		var reparado := false
		while p.en_marcha() and p.paso_actual() < 18000:
			if fotos and zona == 11 and p.paso_actual() == 1600:
				await _medir_estampida(p)
			if p.paso_actual() % 60 == 0: Jugador.decidir(p, false)
			p.avanzar()
			if p.paso_actual() % 8 == 0: p.extraer_eventos()
			if not cargado and zona in [3, 6, 11] and p.paso_actual() == 230:
				cargado = true
				menu.ensayo._presentar(0.)
				await foto("zona-%d" % (zona + 1))
				if zona == 11:
					var saldo_equipo: int = p.resumen().monedas
					var objetivo: Dictionary = p.siguiente_objetivo()
					tecla(KEY_C)
					await foto("recomendacion")
					var panel = menu.ensayo._ejercito
					panel._clic(Vector2(1110, 230))
					await foto("especializar")
					comprobar(panel.tab == 1 and panel.clase_sel == objetivo.get("clase_equipo", ""), "La recomendación abre Equipo en la clase adecuada")
					comprobar(p.resumen().monedas == saldo_equipo and p.armamento.rama_activa[panel.clase_sel].is_empty(), "Consultar sin gastar ni cambiar de rama")
					for i in 6:
						panel._clic(Vector2(214 + i * 204, 211))
						comprobar(panel.clase_sel == Jugador.Equipo.CLASES[i], "Equipo de la clase %d" % i)
						await get_tree().process_frame
					await foto("equipo-comando")
					tecla(KEY_ESCAPE)
					tecla(KEY_H)
					var consultas = menu.ensayo._consultas
					for i in range(1, 6):
						consultas._clases_tabs[i].pressed.emit()
						comprobar(consultas.arbol_clase.visible and consultas.clase_hab == Jugador.Equipo.CLASES[i], "Elegir árbol de clase")
						consultas.arbol_clase.nodos[24].pressed.emit()
						await foto("arbol-" + consultas.clase_hab)
					tecla(KEY_ESCAPE)
				if not await _doble_carga():
					comprobar(false, "Doble carga en Z%d" % (zona + 1))
					return
				p = menu.ensayo.reloj.partida
			if zona == 3 and p.paso_actual() == 1500:
				menu.ensayo._presentar(0.)
				tecla(KEY_B)
				await foto("aviso")
				tecla(KEY_U)
			if zona == 3 and not reparado and p._tramos.min() < p._datos.muro.resistencia and p._tramos.min() > 0:
				var coste: int = p.instantanea().coste_reparacion
				var saldo: int = p.resumen().monedas
				var tramos: Array = p._tramos.duplicate()
				menu.ensayo._presentar(0.)
				tecla(KEY_B)
				tecla(KEY_R)
				reparado = p._tramos != tramos and p.resumen().monedas == saldo - coste
				tecla(KEY_U)
			if zona == 5 and not previsto and p._bajas * 5 >= p._datos.ola.cantidad * 4:
				previsto = true
				menu.ensayo._presentar(0.)
				await foto("prevision")
			if zona == 11 and not visto and p._duelo and p._duelo.edad > 160:
				visto = true
				menu.ensayo._presentar(0.)
				await foto("reina")
				if not await _doble_carga():
					comprobar(false, "Doble carga ante la Reina")
					return
				p = menu.ensayo.reloj.partida
		if not p.terminada() or not p._parte.sellado:
			comprobar(false, "Campaña interrumpida en Z%d" % (zona + 1))
			return
		if zona == 3: comprobar(reparado, "Reparación manual B y R")
		menu.ensayo._presentar(0.)
		menu.ensayo._escenario.omitir()
		menu.ensayo.set_process(true)
		for i in 8: await get_tree().process_frame
		comprobar(menu.ensayo._informe.listo, "Resumen Z%d" % (zona + 1))
		print("Z%d · %d vivos · %d monedas" % [zona + 1, p._parte.vivos, p.resumen().monedas])
		if zona == 11:
			await foto("victoria")
			tecla(KEY_D)
			await foto("dano")
			comprobar(menu.ensayo._consultas._detalle.size() == p._defensores.size(), "Estadísticas del pelotón completo")
			tecla(KEY_ESCAPE)
		menu.ensayo._informe.get_node("Principal").pressed.emit()
		await get_tree().process_frame
		if zona == 11:
			comprobar(menu.mapa_nodo != null and menu.mapa_nodo.mostrando_creditos, "Créditos")
			await foto("creditos")
			var total: int = p.maestria.componentes_totales()
			menu.mapa_nodo._btn_cerrar_cred.pressed.emit()
			for i in 12:
				menu.mapa_nodo._seleccionar_zona(i)
				if not menu.mapa_nodo._btn_pasiva.disabled: menu.mapa_nodo._btn_pasiva.pressed.emit()
				comprobar(menu.mapa_nodo._btn_pasiva.disabled, "Pasiva de un solo uso")
			comprobar(p.mundo.pasivas_recogidas.size() == 12 and p.mundo.lugares_reconstruidos() == 24, "Reconstrucción completa")
			menu.mapa_nodo._btn_creditos.pressed.emit()
			menu.mapa_nodo._btn_nueva_exp.pressed.emit()
			await get_tree().process_frame
			p = menu.sesion.partida
			comprobar(menu.campamento_nodo != null and p.preparando() and p.zona == 0 and p._talentos.is_empty(), "Nueva expedición")
			comprobar(p.maestria.componentes_totales() == total and p.maestria.victorias_finales == 1 and p.mundo.campana_completada, "Progreso sin duplicar")
			await foto("regreso")
			for vez in 2:
				menu.free()
				await _portada()
				tecla(KEY_ENTER)
				await get_tree().process_frame
				if not menu.campamento_nodo:
					comprobar(false, "Cargar el regreso al Campamento")
					return
				p = menu.sesion.partida
				comprobar(p.maestria.victorias_finales == 1 and p.maestria.componentes_totales() == total and p.mundo.pasivas_recogidas.size() == 12, "Doble carga tras los créditos")
			tecla(KEY_4)
			await get_tree().process_frame
			tecla(KEY_ENTER)
			await get_tree().process_frame
			tecla(KEY_ENTER)
			comprobar(p.en_marcha() and p.voluntarios() == 2, "Radio del Bastión da un compañero al inicio")
			return
		comprobar(menu.campamento_nodo != null, "Volver al Campamento")
		Jugador.preparar_viaje(p, false)
		tecla(KEY_4)
		await get_tree().process_frame
		tecla(KEY_ENTER)
		await get_tree().process_frame
		if not menu.ensayo:
			comprobar(false, "El mapa no inició Z%d" % (zona + 2))
			return

func _derrota() -> void:
	menu.free()
	carpeta += "-derrota"
	await _portada()
	for i in 4:
		tecla(KEY_ENTER)
		await get_tree().process_frame
	var p = menu.sesion.partida
	comprobar(p.en_marcha(), "Iniciar con Intro")
	for paso in 9000:
		if not p.en_marcha(): break
		p.avanzar()
		if paso % 8 == 0: p.extraer_eventos()
	menu.ensayo._presentar(0.)
	menu.ensayo._escenario.omitir()
	for i in 8: await get_tree().process_frame
	await foto("derrota")
	comprobar(p.terminada() and not p._parte.sellado and p.maestria.derrotas == 1, "Sin compras ni H, El Pinar cae")
	menu.ensayo._informe.get_node("Principal").pressed.emit()
	await get_tree().process_frame
	p = menu.sesion.partida
	comprobar(p.preparando() and p.meritos_campana() == 3 and p.componentes_campana() == 1, "Reintento con premio de derrota")
	tecla(KEY_ENTER)
	await get_tree().process_frame
	comprobar(p.en_marcha() and p.voluntarios() == 1, "Reclutar tras reintento")

func _medir_estampida(p) -> void:
	var muestras := PackedInt64Array()
	var total := 0
	var maximo := 0
	for i in 300:
		var inicio := Time.get_ticks_usec()
		p.avanzar()
		maximo = maxi(maximo, p._enemigos.size())
		menu.ensayo._presentar(1. / 60.)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var coste := Time.get_ticks_usec() - inicio
		total += coste
		muestras.append(coste)
		if i == 130: await foto("estampida")
	muestras.sort()
	print("Prueba visual · 300 fotogramas de la estampida · pico %d enemigos · %.1f ms de media · P95 %.1f ms" % [
		maximo, total / 300000., muestras[284] / 1000.])

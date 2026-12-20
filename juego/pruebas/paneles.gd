extends "res://pruebas/minuto.gd"
## Recorrido de la interfaz con eventos reales y sin acceso a las partidas del jugador.
var escena
var panel
var fallos_consulta := 0

func foto(nombre: String) -> void:
	if not fotos: return
	await RenderingServer.frame_post_draw
	var ruta := "user://B04-%s-%d.png" % [nombre,get_window().size.x]
	comprobar(get_viewport().get_texture().get_image().save_png(ruta) == OK, ruta)

func tecla(codigo: Key) -> void:
	for abajo in [true,false]:
		var e := InputEventKey.new()
		e.pressed = abajo
		e.keycode = codigo
		get_viewport().push_input(e,true)

func avanzar(paso: int) -> void:
	escena.reloj.actualizar((paso-escena.reloj.partida.paso_actual())/60.)
	escena._presentar(0.)

func comprobar_detalle() -> void:
	var sim = escena.reloj.partida
	var estado: Dictionary = sim.instantanea()
	var filas: Array = sim.estadisticas()
	var horda := 0
	var lider := 0
	var bajas := 0
	var impactos := 0
	for i in filas.size():
		var a: Dictionary = filas[i].horda
		var b: Dictionary = filas[i].lider
		comprobar(a.dano+b.dano == estado.defensores[i].dano,"Suma de daño por soldado")
		comprobar(a.disparos+b.disparos == estado.defensores[i].disparos,"Suma de tiros por soldado")
		horda += a.dano
		lider += b.dano
		bajas += a.bajas
		impactos += a.impactos+b.impactos
	comprobar(horda+lider==estado.dano and bajas==estado.bajas,"Totales de la horda")
	if estado.estado == "despejado":
		comprobar(horda==858 and lider==342 and estado.dano==1200 and impactos>estado.disparos,"Daño efectivo y perforación")
	print("Detalle · ",estado.estado," · ",filas)

func probar(menu) -> void:
	await get_tree().process_frame
	pulsar(menu,"Jugar")
	escena = menu.ensayo
	panel = escena.get_node("Consultas")
	var r = escena.reloj
	pulsar(panel,"Acceso0")
	comprobar(panel.pagina==0 and r.pausado,"Abrir durante preparación")
	pulsar(escena,"Carta")
	escena.reclutar()
	tecla(KEY_D)
	comprobar(panel.pagina==2 and panel._detalle.is_empty(),"Estadísticas vacías")
	await foto("Vacio")
	tecla(KEY_ESCAPE)
	comprobar(r.partida.preparando() and not r.pausado and panel.pagina==-1,"Cerrar sin reclutar")
	pulsar(escena,"Carta")
	avanzar(600)
	var antes: Dictionary = r.partida.instantanea()
	pulsar(panel,"Acceso1")
	await foto("Habilidades")
	pulsar(panel,"Arma0")
	comprobar(panel.arma==0,"Comparar arma inicial")
	await foto("Pistola")
	tecla(KEY_R)
	tecla(KEY_SPACE)
	pulsar(escena,"Carabina")
	escena.comprar("refuerzo")
	escena.pausa()
	pulsar(panel,"Tab0")
	await foto("Clases")
	tecla(KEY_S)
	comprobar(panel.pagina==2 and r.pausado,"Cambio de panel manteniendo pausa")
	for i in 6: await get_tree().process_frame
	comprobar(escena.reloj==r and antes==r.partida.instantanea(),"Reloj, proyectiles y compras detenidos")
	pulsar(panel,"Cerrar")
	comprobar(not r.pausado and panel.pagina==-1,"Recuperar marcha")
	for i in 3: await get_tree().process_frame
	comprobar(r.partida.paso_actual()>antes.paso,"Avanzar tras cerrar")
	tecla(KEY_SPACE)
	comprobar(r.pausado,"Pausa manual")
	tecla(KEY_H)
	tecla(KEY_C)
	tecla(KEY_ESCAPE)
	comprobar(r.pausado and panel.pagina==-1,"Conservar pausa manual")
	pulsar(escena,"Carabina")
	pulsar(escena,"Refuerzo")
	comprobar(r.partida.instantanea().mejorada and r.partida.instantanea().defensores.size()==2,"Compra manual tras cerrar")
	tecla(KEY_C)
	await foto("Equipo")
	tecla(KEY_C)
	tecla(KEY_SPACE)
	avanzar(3800)
	await foto("Frente")
	antes = r.partida.instantanea()
	comprobar(antes.has("duelo"),"Duelo en marcha")
	tecla(KEY_D)
	pulsar(panel,"Filtro2")
	comprobar(panel.filtro==2,"Filtrar minijefe")
	await foto("Duelo")
	for i in 5: await get_tree().process_frame
	comprobar(r.partida.instantanea()==antes,"Aviso del minijefe detenido")
	tecla(KEY_ESCAPE)
	avanzar(5200)
	tecla(KEY_C)
	comprobar(panel.pagina==-1,"Respetar cinemática")
	tecla(KEY_SPACE)
	for i in 4: await get_tree().process_frame
	comprobar(escena._informe.listo and panel.pagina==-1,"Resumen automático")
	await foto("Victoria")
	comprobar_detalle()
	pulsar(panel,"Detalle")
	comprobar(panel.ejemplo.get("primero",0)+panel.ejemplo.get("segundo",0)==11 and panel.ejemplo.get("remate") in [1,2],"Ejemplo de eliminación compartida")
	print("Último caminante compartido · ", panel.ejemplo)
	await foto("Detalle")
	pulsar(panel,"Filtro1")
	await foto("Horda")
	pulsar(panel,"Filtro2")
	await foto("Minijefe")
	pulsar(panel,"Cerrar")
	comprobar(escena._informe.listo and r.partida.terminada(),"Volver a la victoria")
	pulsar(escena,"Informe/Principal")
	for i in 4: await get_tree().process_frame
	pulsar(panel,"Detalle")
	tecla(KEY_ESCAPE)
	comprobar(escena._informe.descanso and r.partida.en_descanso(),"Volver al descanso")
	pulsar(escena,"Informe/Repetir")
	pulsar(escena,"Carta")
	avanzar(4000)
	tecla(KEY_SPACE)
	for i in 4: await get_tree().process_frame
	comprobar(escena._informe.listo and not escena._informe.parte.sellado,"Resumen de derrota")
	comprobar_detalle()
	pulsar(panel,"Detalle")
	comprobar(panel._detalle.size()==1 and panel.filtro==0 and panel.ejemplo.is_empty(),"Reinicio limpia contadores y filtros")
	await foto("Derrota")
	tecla(KEY_ESCAPE)
	pulsar(escena,"Informe/Inicio")
	for i in 3: await get_tree().process_frame
	comprobar(menu.ensayo==null,"Volver al inicio")
	print("Prueba B04 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores==0 else 1)

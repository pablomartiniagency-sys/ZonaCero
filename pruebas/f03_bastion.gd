extends "res://../pruebas/f03_asedio.gd"
## Desde la raíz, con el proyecto importado, Godot 4.8
## --path juego --audio-driver Dummy --script ../pruebas/f03_bastion.gd
## Tras -- se admite --evolucion (batalla continua), --eras (comparativa),
## --era=1 a --era=4, --demo o --medir. --cambios activa el ensayo de tres mejoras.
## En headless se comprueban además los límites de las órdenes y la recuperación del arma.
const Apoyo := preload("res://../pruebas/f03_apoyo.gd")
const Arte := preload("res://../pruebas/f03_fortificacion.gd")
const DURACION_ERA := 540
const MEJORAS := [240,525,960]
var arte := Arte.new()
var evolucion := opciones.has("--evolucion")
var cambios := evolucion or opciones.has("--cambios")
var muestra := opciones.has("--eras") and not cambios
var ambiente := Node2D.new()
const AZUL := Color("78dcff")
const CENTRO := Vector2(800,434)
const RADAR := Rect2(1490,234,98,400)
var a := Apoyo.new()
var ensayo := false
var estado := "preparar"
var dedo := false
var pulsado := false
var general := false
var centro := Vector2(254,528)
var raton := Vector2(1170,434)
var escala := .94
var aviso := ""
var hasta := 0
var repetir := false
var fuentes_listas := false

func _ejecutar() -> void:
	var grafico := DisplayServer.get_name() != "headless"
	ensayo = not grafico or medir or muestra or cambios or opciones.has("--demo")
	s = a
	if ensayo:
		estado = "jugar"
	else:
		root.window_input.connect(_orden)
		root.focus_exited.connect(_sin_foco)
		root.mouse_exited.connect(_soltar)
	if grafico:
		for i in 4:
			if not cambios and not muestra and opciones.has("--era="+str(i+1)): arte.era = i
		if not arte.cargar():
			push_error("No se pudo cargar el arte del bastión")
			quit(1)
			return
		_montar()
		arte.reiniciar(s.muro)
		_presentar()
		for i in (45 if medir else 1): await RenderingServer.frame_post_draw
	else:
		for nodo in [ambiente,mundo,fondo,guarnicion,accion,panel,vivos,restos]: nodo.free()
		arte.reiniciar(s.muro)
		if not _comprobar_ordenes():
			push_error("Error en límites, activación o recarga del apoyo")
			quit(1)
			return
	var antes := Time.get_ticks_usec()
	while true:
		if not ensayo:
			await physics_frame
			if repetir: _reiniciar()
			if estado != "jugar":
				_camara()
				panel.queue_redraw()
				continue
			_desplazar()
			a.objetivo = mundo.to_local(raton)
			a.gatillo = (dedo or pulsado) and _en_campo()
			pulsado = false
		else:
			_demostracion()
			if cambios and s.paso in MEJORAS: arte.cambiar(arte.era+1,s.paso,true)
		var t := Time.get_ticks_usec()
		s.avanzar()
		if medir: simulacion.append((Time.get_ticks_usec()-t)*.001)
		arte.actualizar(s)
		caidas.append_array(s.bajas_paso)
		while not caidas.is_empty() and s.paso-caidas[0].paso >= DURACION:
			var c: Dictionary = caidas.pop_front()
			if grafico: _depositar(c)
			depositados += 1
		max_caidas = maxi(max_caidas,caidas.size())
		if final < 0 and (s.bajas == Campo.N or s.aliados == 0):
			final = s.paso
			dedo = false
		if final >= 0 and s.paso-final >= DURACION: estado = "fin"
		if grafico:
			_presentar()
			if ensayo: await RenderingServer.frame_post_draw
			if medir:
				var ahora := Time.get_ticks_usec()
				tiempos.append((ahora-antes)*.001)
				antes = ahora
		if grafico and muestra and s.paso == DURACION_ERA:
			print("Era ",arte.era+1," | paso ",s.paso," | bajas ",s.bajas," | cuerpos ",depositados)
			if arte.era == 3:
				quit()
				return
			_cambiar_era(arte.era+1)
			_reiniciar()
			estado = "jugar"
		if ensayo and ((final >= 0 and s.paso-final >= 170) or s.paso > 3000): break
	print("Bastión | ",s.bajas," muertos / ",depositados," cuerpos / ",s.aliados,
		" aliados / ",s.brechas," brechas / paso ",final," / bajas por arma ",a.propias,
		" / usos ",a.usos," / minas detonadas ",a.activadas," / pico ",max_caidas)
	if medir and grafico:
		print(root.size," · ",RenderingServer.get_video_adapter_name())
		_resumen("sim",simulacion)
		_resumen("total",tiempos)
		if cambios:
			var lento := 0
			for i in tiempos.size():
				if tiempos[i] > tiempos[lento]: lento = i
			print("Fotograma más lento ",lento+1)
			if final >= 0: print("Primer fotograma del balance %.3f ms" % tiempos[final+DURACION-1])
			for paso in MEJORAS:
				_resumen("Despliegue %d" % paso,tiempos.slice(paso,paso+Arte.DURACION))
	var ok: bool = s.bajas == Campo.N and depositados == Campo.N and s.aliados > 0 and a.propias.min() > 0
	ok = ok and arte.integridad == s.muro and arte.roturas == s.brechas
	if cambios: ok = ok and arte.era == 3 and arte.avance == 1.
	quit(0 if ok else 1)

func _comprobar_ordenes() -> bool:
	var prueba := Apoyo.new()
	var blanco := prueba.pos[1700]
	if prueba.plantar(Vector2(140,90)) or prueba.lanzar(Vector2(450,-1)): return false
	if not prueba.plantar(blanco) or prueba.plantar(blanco): return false
	if not prueba.lanzar(blanco) or prueba.lanzar(blanco): return false
	prueba.objetivo = blanco
	prueba.gatillo = true
	for i in Apoyo.VUELO-1: prueba.avanzar()
	if prueba.activadas != 0 or prueba.propias[1] != 0: return false
	prueba.avanzar()
	if prueba.propias[1] <= 0 or prueba.activadas != 0: return false
	while prueba.paso < 160: prueba.avanzar()
	if not prueba.enfriando or prueba.lanzar(blanco): return false
	prueba.gatillo = false
	while prueba.paso < 270: prueba.avanzar()
	return not prueba.enfriando and prueba.lanzar(blanco) and prueba.plantar(Vector2(750,320))

func _reiniciar() -> void:
	repetir = false
	a = Apoyo.new()
	s = a
	arte.reiniciar(s.muro)
	estado = "preparar"
	centro = Vector2(254,528)
	escala = .94
	final = -1
	depositados = 0
	max_caidas = 0
	hasta = 0
	pulsado = false
	dedo = false
	general = false
	restos.multimesh.visible_instance_count = 0
	for lista in [caidas,balas,estallidos]: lista.clear()
	for i in Campo.N:
		datos[12*i] = Campo.ALTOS[i%8]*1.1
		datos[12*i+5] = datos[12*i]
	_presentar()

func _demostracion() -> void:
	# La demo usa las mismas órdenes y tiempos de recarga que el jugador.
	var t := s.paso/60.
	a.objetivo = Vector2(798+117*cos(t*1.7),676+149*sin(t*1.53))
	a.gatillo = t > 1.65 and fmod(t,3.8) < 2.45
	if s.paso in [36,270,515,794,1055]:
		a.plantar(Vector2(813 if s.paso == 36 else 747,717+95*cos(t*2.)))
	if s.paso in [152,392,636,886,1120]:
		a.lanzar(Vector2(940+37*cos(t),673+76*sin(2.*t)))

func _soltar() -> void:
	dedo = false
	pulsado = false

func _sin_foco() -> void:
	_soltar()
	general = false
	if estado == "jugar" and final < 0: estado = "pausa"

func _en_campo() -> bool:
	return Rect2(0,79,1600,713).has_point(raton) and not _sobre_radar()

func _sobre_radar() -> bool:
	return not general and not ensayo and RADAR.grow_individual(0,34,0,0).has_point(raton)

func _orden(e: InputEvent) -> void:
	# window_input usa píxeles de ventana, el HUD y el mundo usan el lienzo.
	if e is InputEventMouse: raton = root.get_final_transform().affine_inverse()*e.position
	var tecla := KEY_NONE
	var boton := MOUSE_BUTTON_NONE
	if e is InputEventKey and e.pressed and not e.echo: tecla = e.keycode
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT and not e.pressed: dedo = false
		if e.pressed: boton = e.button_index
	if e is InputEventKey and e.keycode == KEY_SPACE: general = e.pressed
	if tecla >= KEY_1 and tecla <= KEY_4:
		_cambiar_era(tecla-KEY_1)
		return
	if tecla == KEY_ESCAPE:
		quit()
		return
	if tecla == KEY_R and estado in ["pausa","fin"]:
		repetir = true
		return
	if estado == "preparar" and (tecla == KEY_ENTER or boton == MOUSE_BUTTON_LEFT):
		estado = "jugar"
		return
	if tecla == KEY_P and estado in ["pausa","jugar"] and final < 0:
		estado = "pausa" if estado == "jugar" else "jugar"
		dedo = false
		pulsado = false
		return
	if estado != "jugar" or final >= 0: return
	if _sobre_radar() and boton == MOUSE_BUTTON_LEFT:
		centro = Vector2(555.,(raton.y-RADAR.position.y)*Campo.ALTO/RADAR.size.y)
		_soltar()
		return
	if not _en_campo(): return
	if boton == MOUSE_BUTTON_LEFT:
		dedo = true
		pulsado = true
	if boton in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and not general:
		escala = clampf(escala*(1.15 if boton == MOUSE_BUTTON_WHEEL_UP else 1./1.15),.53,2.2)
	var p := mundo.to_local(raton)
	if boton == MOUSE_BUTTON_RIGHT or tecla == KEY_G:
		if not a.lanzar(p): _avisar("GRANADA RECARGANDO" if a.valido(p) else "APUNTA FUERA DE LA BASE")
	elif boton == MOUSE_BUTTON_MIDDLE or tecla == KEY_M:
		if not a.plantar(p): _avisar("MINA NO DISPONIBLE" if a.valido(p) else "APUNTA FUERA DE LA BASE")

func _avisar(t: String) -> void:
	aviso = t
	hasta = s.paso+55

func _desplazar() -> void:
	if general: return
	var v := Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if raton.y < 110: v.y -= 1
	if raton.y > 760: v.y += 1
	centro += v.limit_length()*(13./escala)
	var ancho := 800./escala
	var alto := minf(710.,350./escala)
	centro.x = clampf(centro.x,ancho-635.,3500.-ancho)
	centro.y = clampf(centro.y,alto,1420.-alto)
	_camara()

func _camara() -> void:
	var z := escala
	var foco := centro
	if evolucion:
		var t := s.paso/60.
		# La cámara recorre el pelotón y sigue el asalto al flanco sur.
		var detalle := 1.-smoothstep(2.4,3.98,t)+smoothstep(5.85,6.9,t)-smoothstep(7.5,8.7,t)
		var sur := smoothstep(10.55,12.85,t)
		var rotura := sur-smoothstep(14.85,16.,t)
		var final_sur := smoothstep(17.85,19.5,t)-smoothstep(20.3,22.2,t)
		z = .89+1.23*detalle+1.46*rotura+1.06*final_sur
		foco = Vector2(260,435+560.*sur)
		foco = foco.lerp(Vector2(257+35.*sin(t*1.6),525),detalle)
		foco = foco.lerp(Vector2(483,1062),rotura).lerp(Vector2(454,1190),final_sur)
	elif muestra:
		var t := s.paso/60.
		var abrir := smoothstep(.15,3.55,t)
		var empuje := smoothstep(4.,6.,t)-smoothstep(7.,8.95,t)
		z = lerpf(1.175,.89,abrir)+empuje*.30
		foco = Vector2(-41,343).lerp(Vector2(255,435),abrir).lerp(Vector2(412,654),empuje)
	elif ensayo:
		var t := s.paso/60.
		var entrada := smoothstep(.5,3.2,t)
		var detalle := smoothstep(4.5,7.,t)-smoothstep(10.,12.5,t)
		var salida := smoothstep(18.,21.7,t)
		z = lerpf(lerpf(.434,1.17,entrada)+detalle*.19,.54,salida)
		foco = Vector2(1390,710).lerp(Vector2(482,680),entrada).lerp(Vector2(470,665),detalle)
		foco = foco.lerp(Vector2(860,710),salida)
	elif general:
		z = .38
		foco = Vector2(1390,710)
	mundo.scale = Vector2.ONE*z
	mundo.position = CENTRO-foco*z

func _montar() -> void:
	super()
	_preparar_entorno()

func _preparar_entorno() -> void:
	_crear_grava()
	arte.preparar(mundo.get_window(),grava)
	mundo.add_child(ambiente)
	mundo.move_child(ambiente,1)
	ambiente.draw.connect(_animar_era)

func _animar_era() -> void:
	arte.plataforma(ambiente,s.paso,encuadre)

func _presentar() -> void:
	super()
	ambiente.queue_redraw()

func _defensores() -> void:
	arte.soldados(guarnicion,s,encuadre)

func _origen_tiro(d: int) -> Vector2:
	return arte.origen(s.puestos[d],Campo.ARMAS[d%10])

func _parapetos() -> void:
	arte.parapetos(guarnicion,s)

func _cambiar_era(n: int) -> void:
	arte.cambiar(n,s.paso,estado == "jugar" and not muestra)
	for capa in [ambiente,guarnicion,accion,panel]: capa.queue_redraw()

func _luz(c: CanvasItem, p: Vector2, radio: float, color: Color) -> void:
	for i in range(4,0,-1):
		c.draw_circle(p,radio*i*.25,Color(color,.064))

func _impactos_muro() -> void:
	arte.impactos(accion,s,encuadre)

func _efectos() -> void:
	super()
	_impactos_muro()
	arte.torreta(accion,a)
	for m in a.minas:
		var activa: bool = s.paso-m.paso >= Apoyo.ARMADO
		var p: Vector2 = m.p
		var color := ROJO if activa else ORO
		accion.draw_arc(p,Apoyo.SENSOR,0,TAU,32,Color(color,.65),2.)
		accion.draw_circle(p,17.,TINTA)
		accion.draw_circle(p,13.,Color("708091"))
		accion.draw_circle(p,9.,Color("2c3942"))
		accion.draw_circle(p,5.,color if s.paso%24 < 16 else TINTA)
	for g in a.granadas:
		var u: float = (s.paso-g.paso)/float(Apoyo.VUELO)
		var p: Vector2 = g.p
		accion.draw_arc(p,Apoyo.RADIO_G,0,TAU,48,ORO,2.)
		accion.draw_arc(p,Apoyo.RADIO_G*(1.-u),0,TAU,48,Color(ORO,.6),3.)
		var b := arte.pivote_torre.lerp(p,u)-Vector2(0,490.*u*(1.-u))
		_luz(accion,b,36.,ORO)
		accion.draw_circle(b,10.,TINTA)
		accion.draw_circle(b,7.,ORO)
	for o in a.ondas:
		var u: float = (s.paso-o.paso)/52.
		var p: Vector2 = o.p
		if u < .54:
			Vfx.explosion(accion,p,u/.54,o.radio*2.35,true)
			accion.draw_arc(p,o.radio*sqrt(u*2.),0,TAU,48,Color(ORO,1.-u/.54),4.)
		if o.bajas > 0:
			var texto := ("MINA" if o.tipo == 2 else "GRANADA")+"  +"+str(o.bajas)
			var q := p-Vector2(65,72+78*u)
			accion.draw_string(TITULO,q+Vector2(2,3),texto,HORIZONTAL_ALIGNMENT_LEFT,-1,35,Color(TINTA,1.-u*u))
			accion.draw_string(TITULO,q,texto,HORIZONTAL_ALIGNMENT_LEFT,-1,35,Color(ORO,1.-u*u))

func _control(x: int,tecla: String,nombre: String,valor: String,fraccion: float,color: Color) -> void:
	panel.draw_rect(Rect2(x,815,84,47),Color("2b3848"))
	panel.draw_rect(Rect2(x,815,4,47),color)
	_texto(x+11,846,tecla,21,Color.WHITE)
	_texto(x+99,836,nombre,21,color)
	_texto(x+99,863,valor,18,Color.WHITE)
	panel.draw_rect(Rect2(x,876,314,6),Color("364152"))
	panel.draw_rect(Rect2(x,876,314*clampf(fraccion,0.,1.),6),color)

func _recarga(limite: int) -> String:
	return "LISTA" if limite <= s.paso else "%.1f s" % ((limite-s.paso)/60.)

func _radar() -> void:
	# Se muestra la proximidad real del atacante más avanzado por altura,
	# junto a las defensas y el intervalo vertical de la cámara.
	panel.draw_rect(RADAR.grow_individual(0,34,0,0),Color("0a1220e0"))
	_texto(1506,224,"FRENTE",19,ORO)
	for j in Campo.MUROS:
		var color := MENTA if s.muro[j] > 80 else ORO if s.muro[j] > 0 else ROJO
		panel.draw_rect(Rect2(1511,236+20*j,7,16),color)
	for i in s.cerca:
		if i < 0 or s.vida[i] <= 0: continue
		var p := s.pos[i]
		if p.x > 1500.: continue
		var x := clampf(1515.+(p.x-600.)*.066,1499.,1579.)
		panel.draw_circle(Vector2(x,234.+p.y*400./Campo.ALTO),3.7,ROJO if p.x < 715. else ORO)
	var y0 := clampf(mundo.to_local(Vector2(0,79)).y/Campo.ALTO,0.,1.)
	var y1 := clampf(mundo.to_local(Vector2(0,792)).y/Campo.ALTO,0.,1.)
	panel.draw_rect(Rect2(1492,234+400*y0,94,400*(y1-y0)),AZUL,false,2.)

func _cartela() -> void:
	var luz: Color = Arte.LUZ[arte.era]
	panel.draw_rect(Rect2(0,0,1600,66),TINTA)
	panel.draw_rect(Rect2(0,64,1600,2),Color(luz,.53))
	_texto(32,46,"ZONA CERO",43,Color.WHITE,true)
	_texto(230,41,"BASTIÓN 07",20,luz)
	_texto(925,42,"DEFENSORES",19,MENTA)
	_texto(1063,47,str(s.aliados),40,Color.WHITE,true)
	_texto(1156,42,"ZOMBIS",19,ROJO)
	_texto(1248,47,_numero(Campo.N-s.bajas),40,Color.WHITE,true)
	_texto(1389,42,"BAJAS",19,ORO)
	_texto(1466,47,_numero(s.bajas),40,Color.WHITE,true)
	panel.draw_rect(Rect2(0,812,1600,88),TINTA)
	panel.draw_rect(Rect2(30,833,6,44),luz)
	_texto(54,863,"ERA "+Arte.NUM[arte.era],26,luz)
	_texto(192,872,Arte.NOMBRES[arte.era],54,Color.WHITE,true)
	var leyenda: String = Arte.ARMAS[arte.era].to_upper()
	if evolucion:
		leyenda = ["SUPERVIVIENTES","INFANTERÍA","COMANDOS BLINDADOS","EXOESQUELETOS"][arte.era]
		if arte.avance < 1.: leyenda = "DESPLIEGUE   %02d%%" % int(100.*arte.avance)
		_texto(540,42,"BRECHAS  "+str(s.brechas),21,ROJO if s.brechas>0 else MENTA)
	_texto(785,863,leyenda,22,luz)
	for j in 4:
		panel.draw_rect(Rect2(1310+j*65,852,54,8),luz if j <= arte.era else Color("37455a"))

func _marcador() -> void:
	if muestra or evolucion:
		_cartela()
		return
	if not fuentes_listas:
		# Rasterizar en el tamaño real antes de cubrir la banda superior.
		# Así la primera aparición del resultado no crea un atlas en combate.
		_texto(0,51,"BASTIÓN EN PIE PERDIDO EN PAUSA",58,TINTA,true)
		_texto(0,36,"Torreta Granadas Minas 0123456789 BALANCE DEL APOYO OTRA BATALLA ESC SALIR",21,TINTA)
		fuentes_listas = true
	panel.draw_rect(Rect2(0,0,1600,79),TINTA)
	panel.draw_rect(Rect2(0,76,1600,3),Color("7f3b35"))
	panel.draw_rect(Rect2(0,76,1600.*s.bajas/Campo.N,3),ORO)
	_texto(26,53,"BASTIÓN  "+Arte.NUM[arte.era],42,Arte.LUZ[arte.era],true)
	var cuentas := [s.aliados,Campo.N-s.bajas,s.bajas,a.total_apoyo(),s.brechas]
	for i in 5:
		var x := 266+268*i
		_texto(x,46,["PELOTÓN","ZOMBIS","BAJAS","TUYAS" if not ensayo else "APOYO","BRECHAS"][i],21,Color("d3d9e3"))
		_texto(x+114,56,_numero(cuentas[i]),46,[MENTA,ROJO,ORO,AZUL,ROJO][i],true)
	panel.draw_rect(Rect2(0,792,1600,108),TINTA)
	_control(24,"IZQ.","TORRETA","ENFRIANDO" if a.enfriando else "CALOR  %d%%" % a.calor,
		a.calor*.01,ROJO if a.calor > 78. else AZUL)
	_control(389,"DER.","GRANADA · G",_recarga(a.siguiente_g),1.-(a.siguiente_g-s.paso)/float(Apoyo.RECARGA_G),ORO)
	_control(754,"M","MINA  %d/4" % a.minas.size(),"LÍMITE" if a.minas.size() == 4 else _recarga(a.siguiente_m),
		1.-(a.siguiente_m-s.paso)/float(Apoyo.RECARGA_M),MENTA)
	if ensayo:
		_texto(1124,838,"DEMOSTRACIÓN",22,ORO)
		_texto(1124,870,"CUERPOS EN EL SUELO  "+_numero(depositados),21,Color.WHITE)
	else:
		_texto(1118,824,"WASD  MOVER     RUEDA  ZOOM",20,Color.WHITE)
		_texto(1118,851,"ESPACIO  VISTA GENERAL",20,Color.WHITE)
		_texto(1118,878,"P PAUSA   1–4 ERA   ESC SALIR",20,Color.WHITE)
	if estado == "jugar" and final < 0:
		if not general: _radar()
		var p := mundo.to_global(a.objetivo)
		var color := AZUL if a.valido(a.objetivo) else ROJO
		if _en_campo() or ensayo:
			panel.draw_arc(p,24,0,TAU,36,TINTA,5.)
			panel.draw_arc(p,24,0,TAU,36,color,2.)
			for v in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
				panel.draw_line(p+v*13.,p+v*34.,TINTA,6.)
				panel.draw_line(p+v*13.,p+v*34.,color,3.)
			panel.draw_circle(p,2.5,Color.WHITE)
		if hasta > s.paso: _texto(630,752,aviso,23,ROJO)
	if estado != "jugar":
		var titulo: String = "ERA "+Arte.NUM[arte.era]+"   "+Arte.NOMBRES[arte.era]
		var linea := "Apunta con el ratón. El pelotón dispara por su cuenta."
		var pie := "CLIC O ENTER PARA EMPEZAR"
		if estado == "pausa":
			titulo = "EN PAUSA"
			linea = "Mantén ESPACIO para ver el campo completo."
			pie = "P  CONTINUAR     R  REINICIAR"
		elif estado == "fin":
			titulo = "BASTIÓN EN PIE" if s.aliados > 0 else "BASTIÓN PERDIDO"
			linea = "Torreta  %d     Granadas  %d     Minas  %d" % a.propias
			pie = "R  OTRA BATALLA     ESC  SALIR" if not ensayo else "BALANCE DEL APOYO"
		panel.draw_rect(Rect2(403,319,794,201),Color("091423f0"))
		panel.draw_rect(Rect2(403,319,794,4),ORO)
		for j in 3:
			panel.draw_string(TITULO if j==0 else MONO,Vector2(406,[390,441,488][j]),
				[titulo,linea,pie][j],HORIZONTAL_ALIGNMENT_CENTER,788,58 if j==0 else 21,[ORO,Color.WHITE,MENTA][j])

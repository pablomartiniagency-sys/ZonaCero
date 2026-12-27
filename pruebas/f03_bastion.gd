extends "res://../pruebas/f03_asedio.gd"
## Desde la raíz, con el proyecto importado, Godot 4.8
## --path juego --audio-driver Dummy --script ../pruebas/f03_bastion.gd
## Tras -- se admite --demo (órdenes grabadas) o --medir. En headless
## se comprueban además los límites de las órdenes y la recuperación del arma.
const Apoyo := preload("res://../pruebas/f03_apoyo.gd")
const PUESTO := preload("res://arte/biblioteca/estructuras/puesto.png")
const CAJA := preload("res://arte/biblioteca/pinar/caja.png")
const SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")
const AZUL := Color("78dcff")
const NARANJA := Color("ff9f3f")
const CENTRO := Vector2(800,434)
const RADAR := Rect2(1490,234,98,400)
var a := Apoyo.new()
var ensayo := false
var estado := "preparar"
var dedo := false
var pulsado := false
var general := false
var centro := Vector2(555,710)
var raton := Vector2(1170,434)
var escala := 1.04
var aviso := ""
var hasta := 0
var repetir := false

func _ejecutar() -> void:
	var grafico := DisplayServer.get_name() != "headless"
	ensayo = not grafico or medir or opciones.has("--demo")
	s = a
	if ensayo:
		estado = "jugar"
	else:
		root.window_input.connect(_orden)
		root.focus_exited.connect(_sin_foco)
		root.mouse_exited.connect(_soltar)
	if grafico:
		_montar()
		_presentar()
		for i in (45 if medir else 1): await RenderingServer.frame_post_draw
	else:
		for nodo in [mundo,fondo,guarnicion,accion,panel,vivos,restos]: nodo.free()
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
		var t := Time.get_ticks_usec()
		s.avanzar()
		if medir: simulacion.append((Time.get_ticks_usec()-t)*.001)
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
		if ensayo and ((final >= 0 and s.paso-final >= 170) or s.paso > 3000): break
	print("Bastión | ",s.bajas," muertos / ",depositados," cuerpos / ",s.aliados,
		" aliados / ",s.brechas," brechas / paso ",final," / bajas por arma ",a.propias,
		" / usos ",a.usos," / minas detonadas ",a.activadas," / pico ",max_caidas)
	if medir and grafico:
		print(root.size," · ",RenderingServer.get_video_adapter_name())
		_resumen("sim",simulacion)
		_resumen("total",tiempos)
	var ok: bool = s.bajas == Campo.N and depositados == Campo.N and s.aliados > 0 and a.propias.min() > 0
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
	estado = "preparar"
	centro = Vector2(555,710)
	escala = 1.04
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
	centro.x = clampf(centro.x,ancho-245.,3500.-ancho)
	centro.y = clampf(centro.y,alto,1420.-alto)
	_camara()

func _camara() -> void:
	var z := escala
	var foco := centro
	if ensayo:
		var t := s.paso/60.
		var entrada := smoothstep(.5,3.2,t)
		var detalle := smoothstep(4.5,7.,t)-smoothstep(10.,12.5,t)
		var salida := smoothstep(18.,21.7,t)
		z = lerpf(lerpf(.434,1.17,entrada)+detalle*.19,.54,salida)
		foco = Vector2(1580,710).lerp(Vector2(482,680),entrada).lerp(Vector2(470,665),detalle)
		foco = foco.lerp(Vector2(860,710),salida)
	elif general:
		z = .434
		foco = Vector2(1580,710)
	mundo.scale = Vector2.ONE*z
	mundo.position = CENTRO-foco*z

func _suelo() -> void:
	super()
	# Plataforma elevada de acero, borde de seguridad y polvorines.
	fondo.draw_rect(Rect2(-305,-20,842,1461),Color("101724"))
	for i in 6:
		for j in 13:
			var p := Vector2(-247+i*127,j*111)
			fondo.draw_rect(Rect2(p,Vector2(125,109)),Color("56606a"))
			fondo.draw_rect(Rect2(p+Vector2(1,3),Vector2(124,106)),Color("303a45") if (i+j)%3 else Color("37414e"))
			for dx in [6,117]:
				for dy in [8,101]:
					fondo.draw_circle(p+Vector2(dx,dy),3.,Color("171f28"))
					fondo.draw_circle(p+Vector2(dx,dy-1),1.6,Color("79808a"))
			if i in [1,4]:
				for k in 6: fondo.draw_rect(Rect2(p+Vector2(37,13+k*6),Vector2(51,3)),Color("1c242c"))
	fondo.draw_texture_rect(grava,Rect2(-248,0,761,1420),false,Color("10182d4c"))
	for x in [-226,496]:
		fondo.draw_rect(Rect2(x,0,27,1420),Color("1b2029"))
		for y in range(0,1410,26):
			fondo.draw_line(Vector2(x+4,y+3),Vector2(x+22,y+17),Color("c68a42"),8.)
		fondo.draw_rect(Rect2(x+28,0,5,1420),Color("889097"))
	for y in [90,345,606,862,1119,1375]:
		var p := Vector2(526,y)
		fondo.draw_colored_polygon(PackedVector2Array([p,p+Vector2(322,-110),p+Vector2(322,110)]),Color("ffe5a112"))
		fondo.draw_rect(Rect2(p-Vector2(18,33),Vector2(36,66)),Color("171d28"))
		fondo.draw_rect(Rect2(p-Vector2(14,29),Vector2(28,58)),Color("566273"))
		fondo.draw_rect(Rect2(p-Vector2(7,23),Vector2(20,46)),Color("262634"))
		for j in [-15,0,15]:
			fondo.draw_rect(Rect2(p+Vector2(-2,j-5),Vector2(15,10)),Color("fff0b0"))
		_luz(fondo,p,54.,ORO)
	for y in [260,1330]:
		fondo.draw_texture_rect(PUESTO,Rect2(-260,y-222,318,222),false)
	for y in [330,433,955,1060]:
		fondo.draw_texture_rect(CAJA,Rect2(-172,y-65,89,92),false,Color("c7baa6"))
		fondo.draw_texture_rect(SACOS,Rect2(-111,y-40,142,100),false,Color("c2b9ae"))
	for y in [300,865]:
		var p := Vector2(-180,y)
		fondo.draw_rect(Rect2(p-Vector2(5,0),Vector2(10,242)),Color("0c121c"))
		fondo.draw_rect(Rect2(p-Vector2(3,0),Vector2(4,242)),Color("a5a9ae"))
		fondo.draw_colored_polygon(PackedVector2Array([p,p+Vector2(118,17),p+Vector2(95,50),p+Vector2(118,84),p+Vector2(0,71)]),Color("b33231"))
		for h in [17,34]:
			fondo.draw_polyline(PackedVector2Array([p+Vector2(20,h),p+Vector2(49,h+16),p+Vector2(78,h+8)]),ORO,7.)
		fondo.draw_circle(p,6.,ORO)
	var base := Apoyo.TORRE
	for i in 4:
		fondo.draw_circle(base+Vector2(0,34-5*i),123.-4.*i,[Color("111621"),Color("505767"),Color("131d2b"),Color("344454")][i],true,-1.,false)
	for j in 20:
		var angulo := TAU*j/20.
		fondo.draw_arc(base+Vector2(0,19),100.,angulo,angulo+.20,5,Color("cf964a"),8.)
	for y in [550,855]:
		for x in [-185,-133,-81,-29]:
			fondo.draw_texture_rect(SACOS,Rect2(x,y-38,105,73),false,Color("c3afa2"))

func _luz(c: CanvasItem, p: Vector2, radio: float, color: Color) -> void:
	for i in range(4,0,-1):
		c.draw_circle(p,radio*i*.25,Color(color,.064))

func _torreta() -> void:
	var p := Apoyo.TORRE
	var delta := a.destino-p if s.paso-a.rafaga <= 2 else a.objetivo-p
	var angulo := clampf(delta.angle(),-1.42,1.42)
	var destello := s.paso-a.rafaga < 3
	var salida := 14. if a.usos[0]%2 else -14.
	var brasa := ROJO if a.enfriando else Color("ffd579")
	accion.draw_circle(p+Vector2(0,16),78.,Color("0f1522"))
	accion.draw_circle(p,75.,Color("647589"))
	accion.draw_circle(p,68.,Color("1f2636"))
	accion.draw_arc(p,69.,-2.8,-.4,28,AZUL,4.)
	accion.draw_set_transform(p,angulo,Vector2.ONE)
	for lado in [-14,14]:
		var x := 31 if destello and salida==lado else 39
		accion.draw_rect(Rect2(x,lado-12,112,24),Color("0e1321"))
		accion.draw_rect(Rect2(x,lado-8,108,15),Color("506476"))
		accion.draw_rect(Rect2(x,lado-7,107,4),Color("b3c2ca"))
		for k in 6: accion.draw_rect(Rect2(x+16+9*k,lado-11,4,22),Color("1b2532"))
		accion.draw_rect(Rect2(x+85,lado-13,25,26),Color("212639"))
		accion.draw_rect(Rect2(x+89,lado-11,6,22),NARANJA)
		if destello and salida == lado:
			_luz(accion,Vector2(x+112,lado),75.,ORO)
			Vfx.fogonazo(accion,Vector2(x+107,lado),3,88.)
	for j in [-1,1]:
		var y: int = j*37
		accion.draw_rect(Rect2(-57,y-18,104,36),Color("0f1723"))
		accion.draw_rect(Rect2(-53,y-15,96,29),Color("7d8995"))
		accion.draw_rect(Rect2(-52,y-11,94,23),Color("374963"))
		accion.draw_rect(Rect2(18,y-12,15,25),NARANJA)
		for k in 6: accion.draw_rect(Rect2(-42+k*8,y-7,5,14),Color("162333"))
	accion.draw_rect(Rect2(-64,-30,112,60),Color("121c2d"))
	accion.draw_rect(Rect2(-59,-26,102,52),Color("8da5ac"))
	accion.draw_rect(Rect2(-58,-20,101,44),Color("44566e"))
	accion.draw_rect(Rect2(-58,-17,13,35),brasa)
	for x in [-25,-6]:
		accion.draw_polyline(PackedVector2Array([Vector2(x,-13),Vector2(x+11,0),Vector2(x,13)]),Color("f7ddb3"),6.)
	accion.draw_rect(Rect2(25,-19,8,36),AZUL)
	accion.draw_set_transform_matrix(Transform2D.IDENTITY)
	if destello:
		var boca := p+Vector2(146,salida).rotated(angulo)
		accion.draw_line(boca,a.destino,Color("ff86376b"),8.)
		accion.draw_line(boca,a.destino,Color("fff8be"),2.8)
		_luz(accion,a.destino,30.,ORO)
		accion.draw_circle(a.destino,6.,Color.WHITE)

func _efectos() -> void:
	super()
	_torreta()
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
		var b := Apoyo.TORRE.lerp(p,u)-Vector2(0,490.*u*(1.-u))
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

func _marcador() -> void:
	panel.draw_rect(Rect2(0,0,1600,79),TINTA)
	panel.draw_rect(Rect2(0,76,1600,3),Color("7f3b35"))
	panel.draw_rect(Rect2(0,76,1600.*s.bajas/Campo.N,3),ORO)
	_texto(26,53,"BASTIÓN  07",48,ORO,true)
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
		_texto(1118,878,"P  PAUSA        ESC  SALIR",20,Color.WHITE)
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
		var titulo := "DEFIENDE EL BASTIÓN"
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

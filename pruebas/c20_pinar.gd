extends "res://../pruebas/f03_bastion.gd"
## C20 · partida local sin acceso al perfil. El vídeo usa el mismo reloj y compras.
const Pinar := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Velocista := preload("res://vista/velocista.gd")
const VOLVER := Rect2(578,610,444,78)
var bosque := preload("res://../pruebas/c20_pinar_terreno.gd").new()
var hud := preload("res://../pruebas/c20_pinar_hud.gd").new()
var campo := Pinar.new()
var bot := Ordenes.new()
var fotograma := 0
var herramientas := 0
var meritos := 0
var semilla := 19026
var vencimiento := 0
var fin_video := -1
var capturas := ""
var zoom := 1.
var objetivo_zoom := 1.
var foco := Vector2(950,710)

func _ejecutar() -> void:
	ensayo = opciones.has("--demo") or medir
	for op in opciones:
		if op.begins_with("--capturas="): capturas=op.trim_prefix("--capturas=")
		if op.begins_with("--semilla="): semilla=int(op.trim_prefix("--semilla="))
	root.title="Zona Cero · El Pinar · Prueba de campaña"
	if not arte.cargar():
		push_error("Faltan los atlas del Refugio")
		quit(1)
		return
	arte.pivote_torre=Vector2(220,685)
	arte.era=0
	s=campo
	a=campo
	_montar()
	_reiniciar()
	if not ensayo:
		root.window_input.connect(_orden)
		root.focus_exited.connect(_sin_foco)
		root.mouse_exited.connect(_soltar)
	var inicio := Time.get_ticks_usec()
	while true:
		await physics_frame
		fotograma+=1
		if ensayo and fotograma==85: _accion("reclutar")
		if ensayo and fotograma==165: _accion("jugar")
		if estado=="jugar":
			if ensayo:
				if not campo.fin: bot.actuar(campo,"mixto")
			else:
				campo.objetivo=mundo.to_local(raton)
				campo.gatillo=(dedo or pulsado) and _en_campo()
				pulsado=false
			campo.avanzar()
			arte.actualizar(campo)
			caidas.append_array(campo.bajas_paso)
			while not caidas.is_empty() and campo.paso-caidas[0].paso>=DURACION:
				_depositar(caidas.pop_front())
				depositados+=1
			if campo.fin and final<0:
				final=campo.paso
				herramientas+=campo.herramientas
				meritos+=campo.meritos
				_soltar()
			if final>=0 and campo.paso-final>=DURACION:
				estado="fin"
				fin_video=fotograma+185
			_presentar()
		else:
			panel.queue_redraw()
		if vencimiento>0 and fotograma>=vencimiento: aviso=""
		if ensayo and not capturas.is_empty() and (fotograma in [50,480,1340,2210,3240] or fotograma==fin_video-100 or (campo.jefe_activo and campo.paso%90==0)):
			_foto(fotograma)
		if ensayo and (fotograma==fin_video or fotograma>=10900):
			print("El Pinar · ",root.size," · ",final," pasos · bajas ",campo.bajas," · apoyo ",campo.propias,
				" · cuerpos ",depositados," · vivos ",campo.aliados," · ",(Time.get_ticks_usec()-inicio)/1e6," s de ejecución")
			quit(0 if campo.victoria and depositados==campo.TOTAL else 1)
			return

func _foto(i:int) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capturas.path_join("pinar-%04d.png"%i))

func _reiniciar() -> void:
	campo.iniciar(semilla)
	arte.reiniciar(campo.muro)
	estado="preparar"
	final=-1
	depositados=0
	aviso=""
	_soltar()
	for lista in [caidas,balas,estallidos]: lista.clear()
	restos.multimesh.visible_instance_count=0
	vivos.multimesh.visible_instance_count=campo.JEFE
	zoom=1.
	objetivo_zoom=1.
	_presentar()

func _accion(id:String) -> void:
	if estado=="campamento":
		if id=="reiniciar": _reiniciar()
		return
	if estado=="fin":
		if id=="reiniciar": _reiniciar()
		if id=="campamento": estado="campamento"
		return
	match id:
		"jugar","pausa":
			_soltar()
			estado="pausa" if estado=="jugar" else "jugar"
			aviso=""
		"reclutar","mejorar":
			var tropas := id=="reclutar"
			var exito := campo.reclutar() if tropas else campo.mejorar()
			if exito:
				aviso="Refuerzo desplegado" if tropas else "Torreta mejorada"
			else:
				var coste := campo.precio if tropas else campo.precio_torreta
				aviso="Límite alcanzado" if coste==0 else "Faltan %d monedas"%(coste-campo.oro)
			vencimiento=fotograma+80
			guarnicion.queue_redraw()
			accion.queue_redraw()

func _en_campo() -> bool:
	return Rect2(0,90,1600,702).has_point(raton)

func _orden(e:InputEvent) -> void:
	if e is InputEventMouse: raton=root.get_final_transform().affine_inverse()*e.position
	var tecla := KEY_NONE
	var click := MOUSE_BUTTON_NONE
	if e is InputEventKey and e.pressed and not e.echo: tecla=e.keycode
	if e is InputEventMouseButton:
		if not e.pressed and e.button_index==MOUSE_BUTTON_LEFT: dedo=false
		if e.pressed: click=e.button_index
	if tecla==KEY_ESCAPE:
		quit()
		return
	if campo.fin and estado=="jugar": return
	if click==MOUSE_BUTTON_LEFT:
		if estado=="campamento" and VOLVER.has_point(raton): return _accion("reiniciar")
		var id := hud.hit(raton,estado)
		if not id.is_empty(): return _accion(id)
	if tecla==KEY_ENTER: return _accion("reiniciar" if estado in ["fin","campamento"] else "jugar")
	if tecla==KEY_C: return _accion("campamento")
	if tecla==KEY_R: return _accion("reclutar")
	if tecla==KEY_T: return _accion("mejorar")
	if tecla in [KEY_SPACE,KEY_P]: return _accion("pausa")
	if estado!="jugar" or not _en_campo(): return
	if click==MOUSE_BUTTON_LEFT:
		dedo=true
		pulsado=true
	if click in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		objetivo_zoom=clampf(objetivo_zoom+(0.2 if click==MOUSE_BUTTON_WHEEL_UP else -0.2),1.,1.8)
	var punto := mundo.to_local(raton)
	if click==MOUSE_BUTTON_RIGHT or tecla==KEY_G:
		if not campo.lanzar(punto): _aviso_arma("Granada",punto)
	if click==MOUSE_BUTTON_MIDDLE or tecla==KEY_M:
		if not campo.plantar(punto): _aviso_arma("Mina",punto)

func _aviso_arma(nombre:String,p:Vector2) -> void:
	aviso=nombre+" no disponible" if campo.valido(p) else "Apunta al claro delante del refugio"
	vencimiento=fotograma+54

func _camara() -> void:
	var centro_mapa := Vector2(950,710)
	var t := campo.paso/60.
	if ensayo and not medir:
		var detalle := smoothstep(13.,15.,t)-smoothstep(20.,22.,t)
		var defensa := smoothstep(35.,37.,t)-smoothstep(42.,44.,t)
		var duelo := smoothstep(60.,62.,t)-smoothstep(67.,69.,t)
		zoom=1.+.55*detalle+.75*defensa+.38*duelo
		foco=centro_mapa.lerp(Vector2(1110,705),detalle).lerp(Vector2(568,703),defensa).lerp(Vector2(1090,710),duelo)
	else:
		zoom=lerpf(zoom,objetivo_zoom,.15)
		foco=centro_mapa+(raton-Vector2(800,450))*(1.-1./zoom)
	mundo.scale=Vector2.ONE*.94*zoom
	mundo.position=Vector2(800,450)-foco*mundo.scale

func _suelo() -> void:
	bosque.dibujar(fondo)
	var tabla := Color("593f31")
	var veta := RandomNumberGenerator.new()
	veta.seed=481
	for i in 52:
		var p := Vector2(60,186+i*20)
		fondo.draw_rect(Rect2(p,Vector2(455+14*sin(i*.27),20)),Color("281f21"))
		fondo.draw_rect(Rect2(p,Vector2(453+14*sin(i*.27),18)),tabla.lightened(.04*(i%3)))
		for j in 35:
			var q := p+Vector2(veta.randi_range(0,397),veta.randi_range(1,16))
			fondo.draw_line(q,q+Vector2(veta.randi_range(4,38),0),Color("27181745") if j%3 else Color("fdb96630"),2.)
		fondo.draw_line(p,p+Vector2(440,0),Color("cca37066"),2.)
		fondo.draw_line(p+Vector2(185+(i%3)*70,0),p+Vector2(185+(i%3)*70,19),Color("2d2424"),2.)
		for x in [125,422]: fondo.draw_circle(p+Vector2(x,9),2.,Color("332224"))
	fondo.draw_rect(Rect2(491,186,16,1040),Color("302122"))
	fondo.draw_rect(Rect2(493,186,9,1040),Color("91603d"))
	for i in 26:
		fondo.draw_rect(Rect2(490,200+i*40,18,6),Color("393231"))
		fondo.draw_circle(Vector2(499,203+i*40),2.,Color("b79669"))
	arte._edificio(fondo,Vector2(270,592),0,322.,0.,322.)
	arte._edificio(fondo,Vector2(224,1110),0,278.,0.,278.)
	arte._objeto(fondo,Arte.CAJA,Vector2(405,1020),74.)
	arte._objeto(fondo,Arte.SACOS,Vector2(206,834),102.)
	arte._objeto(fondo,Arte.FAROL,Vector2(328,906),53.)
	arte._objeto(fondo,Arte.BANDERA,Vector2(460,421),90.)
	for i in 4:
		fondo.draw_circle(arte.pivote_torre,92.-i*7,[TINTA,Color("946c45"),Color("342e29"),Color("594132")][i])

	for i in 16:
		var remache := arte.pivote_torre+Vector2.from_angle(i*PI/8)*81
		fondo.draw_circle(remache,4,TINTA)
		fondo.draw_circle(remache-Vector2.ONE,2,Color("d4a467"))

func _parapetos() -> void:
	for j in range(1,Campo.MUROS):
		if s.muro[j-1]<=0 or s.muro[j]<=0: continue
		var a0 := s.estacas[j-1]
		var b0 := s.estacas[j]
		guarnicion.draw_line(a0,b0,Color("171315aa"),32.)
		for k in 6:
			var p := a0.lerp(b0,k/6.)
			var punta := p-Vector2(0,38+5*sin(j*6+k))
			guarnicion.draw_line(p,punta,TINTA,14.)
			guarnicion.draw_line(p,punta,Color("834327"),10.)
			guarnicion.draw_line(p-Vector2(3,0),punta-Vector2(3,0),Color("bd7642"),3.)
			guarnicion.draw_colored_polygon(PackedVector2Array([punta+Vector2(-5,0),punta+Vector2(0,-10),punta+Vector2(5,0)]),Color("d39055"))
		guarnicion.draw_line(a0-Vector2(0,12),b0-Vector2(0,12),Color("3a2621"),7.)
	super()

func _depositar(c:Dictionary) -> void:
	super(c)
	var i:int=c.id
	var talla:float=Campo.ALTOS[i%8]/245.
	restos.multimesh.set_instance_transform_2d(depositados,Transform2D(.62*sin(i*1.98),Vector2(420.,195.)*talla,0.,c.p+c.vuelo))

func _animar_era() -> void:
	_luz(ambiente,Vector2(327,862),89+sin(campo.paso*.16)*4,ORO)

func _presentar() -> void:
	for i in campo.JEFE:
		var k := i*12
		var escala_z: float = Campo.ALTOS[i%8]*1.42 if campo.vida[i]>0 else 0.
		datos[k]=escala_z
		datos[k+5]=escala_z
		datos[k+9]=campo.ritmo[i]*.063
	super()

func _efectos() -> void:
	arte.modelo_torre=campo.nivel-1
	super()
	if campo.jefe_activo:
		var p := campo.pos[campo.JEFE]
		var fase := (campo.paso/6)%4
		var recorte := Rect2(Velocista.CORTES[fase],13,Velocista.CORTES[fase+1]-Velocista.CORTES[fase],345)
		accion.draw_circle(p,42,Color("450d18aa"))
		accion.draw_set_transform(p,0.,Vector2.ONE*.39)
		accion.draw_texture_rect_region(Velocista.ATLAS,Rect2(Velocista.CORTES[fase]-Velocista.CENTROS[fase],-335,recorte.size.x,345),recorte,
			Color(1.7,1.,1.) if campo.paso-campo.herida[campo.JEFE]<3 else Color.WHITE)
		accion.draw_set_transform_matrix(Transform2D.IDENTITY)
	if estado=="jugar" and not campo.fin and campo.valido(campo.objetivo):
		var centro_mira := campo.objetivo
		var color := ROJO if campo.enfriando else Color("fff3bc")
		for i in 4:
			var angulo := i*PI*.5
			accion.draw_arc(centro_mira,20,angulo+.18,angulo+1.39,12,TINTA,5.)
			accion.draw_arc(centro_mira,20,angulo+.18,angulo+1.39,12,color,2.)
			accion.draw_line(centro_mira+Vector2.from_angle(angulo)*12,centro_mira+Vector2.from_angle(angulo)*26,color,2.)
		accion.draw_circle(centro_mira,2.,ROJO)

func _marcador() -> void:
	if estado!="campamento":
		hud.dibujar(panel,campo,estado,aviso)
		return
	panel.draw_rect(Rect2(0,0,1600,900),Color("09141ccc"))
	panel.draw_rect(Rect2(298,170,1004,560),TINTA)
	panel.draw_rect(Rect2(298,170,1004,5),ORO)
	_texto(375,249,"EL PINAR   /   CAMPAMENTO",50,ORO,true)
	_texto(375,322,"Reservas de esta sesión",32,Color.WHITE)
	_texto(375,390,"%d herramientas    %d méritos"%[herramientas,meritos],36,MENTA)
	_texto(375,466,"El oro se reinicia en cada defensa.",26,Color.WHITE)
	_texto(375,512,"Prueba aislada. Al salir se pierden las reservas.",25,Color.WHITE)
	panel.draw_rect(VOLVER,ORO)
	_texto(604,661,"Nueva defensa   [Enter]",27,TINTA)

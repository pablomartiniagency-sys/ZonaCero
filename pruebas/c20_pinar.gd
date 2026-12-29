extends "res://../pruebas/f03_bastion.gd"
## C20.3 · perfiles locales opcionales separados de la campaña.
const Jefes := preload("res://vista/jefes_vista.gd")
var perfil := 0
var inicial := 36
var expediciones := 0
const Pinar := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Campamento := preload("res://../pruebas/c20_pinar_campamento.gd")
const Velocista := preload("res://vista/velocista.gd")
var bosque := preload("res://../pruebas/c20_pinar_terreno.gd").new()
var hud := preload("res://../pruebas/c20_pinar_hud.gd").new()
var campamento := Campamento.new()
var campo := Pinar.new()
var bot := Ordenes.new()
var fotograma := 0
var reservas := preload("res://../pruebas/c20_reservas.gd").new()
var intentos := 0
var victorias := 0
var aserradero_recuperado := false
var gasto_ronda := 0
var semilla := 19026
var vencimiento := 0
var fin_video := -1
var capturas := ""
var capturas_flujo := ""
var zoom := 1.
var objetivo_zoom := 1.
var foco := Vector2(950,710)

func _ejecutar() -> void:
	for op in opciones:
		if op.begins_with("--capturas="): capturas=op.trim_prefix("--capturas=")
		if op.begins_with("--capturar-flujo="): capturas_flujo=op.trim_prefix("--capturar-flujo=")
		if op.begins_with("--semilla="): semilla=int(op.trim_prefix("--semilla="))
	ensayo = opciones.has("--demo") or medir or not capturas_flujo.is_empty()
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
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if ensayo:
		_reiniciar()
	else:
		estado="perfiles"
		vivos.multimesh.visible_instance_count=0
	if not capturas_flujo.is_empty():
		await _capturar_flujo()
		return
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
				if not campo.fin: _orden_mixta(bot)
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
				_registrar_cierre()
				_soltar()
			if final>=0 and campo.paso-final>=DURACION:
				estado="fin"
				fin_video=fotograma+435
			_presentar()
		else:
			panel.queue_redraw()
		if vencimiento>0 and fotograma>=vencimiento: aviso=""
		if ensayo and not capturas.is_empty() and (fotograma in [50,480,1340,2210,3240] or fotograma==fin_video-100 or (campo.jefe_activo and campo.paso%90==0)):
			_foto(fotograma)
		if ensayo and fin_video>0:
			if fotograma==fin_video-320: _accion("bajas")
			if fotograma==fin_video-215: _accion("recompensas")
			if fotograma==fin_video-105: _accion("campamento")
		if ensayo and (fotograma==fin_video or fotograma>=10900):
			print("El Pinar · ",root.size," · ",final," pasos · bajas ",campo.bajas," · apoyo ",campo.propias,
				" · cuerpos ",depositados," · vivos ",campo.aliados," · ",(Time.get_ticks_usec()-inicio)/1e6," s de ejecución")
			quit(0 if campo.victoria and depositados==campo.TOTAL else 1)
			return

func _orden_mixta(piloto:Ordenes) -> void:
	var antes := campo.oro - campo.bonus
	piloto.actuar(campo,"mixto")
	gasto_ronda += antes - (campo.oro - campo.bonus)

func _registrar_cierre() -> void:
	if not reservas.resolver(campo): return
	intentos += 1
	if campo.victoria:
		victorias += 1
		aserradero_recuperado = true

func _sesion() -> Dictionary:
	var etiqueta := "Perfil %d"%perfil if perfil else "Sin guardar"
	if not reservas.guardado_ok: etiqueta="Error de guardado"
	elif reservas.recuperado: etiqueta+=" · copia recuperada"
	return {
		"perfil_txt":etiqueta, "cuenta":reservas, "inicial":inicial,
		"avanzar": campo.zona==1 and campo.victoria, "saldo": campo.oro,
		"herramientas": reservas.herramientas,
		"meritos": reservas.meritos,
		"botiquin": reservas.botiquin,
		"intentos": intentos,
		"victorias": victorias,
		"aserradero_recuperado": aserradero_recuperado,
		"gasto_ronda": gasto_ronda,
		"semilla": semilla+campo.zona-1,
	}

func _snap_flujo(nombre: String, res: Vector2i) -> void:
	root.size = res
	panel.queue_redraw()
	await process_frame
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(capturas_flujo.path_join(nombre + ".png"))
	if err != OK: push_error("No se pudo guardar captura: " + nombre)
	else: print("FLUJO C20 OK: ", nombre, " ", img.get_width(), "x", img.get_height())

func _capturar_flujo() -> void:
	DirAccess.make_dir_recursive_absolute(capturas_flujo)
	estado="perfiles"
	await _snap_flujo("00_perfiles_800x450",Vector2i(800,450))
	await _snap_flujo("00_perfiles_1280x720",Vector2i(1280,720))
	estado="preparar"
	# 1. Preparación inicial (36 oro, 1 Vol., Torreta I) y tras comprar 2.º Voluntario
	await _snap_flujo("01_preparar_inicial_1280x720", Vector2i(1280, 720))
	await _snap_flujo("01_preparar_inicial_800x450", Vector2i(800, 450))
	_accion("reclutar")
	await _snap_flujo("02_preparar_tras_recluta_1280x720", Vector2i(1280, 720))
	# 2. Derrota real (perfil testigo) -> fin, campamento antes de recuperar
	reservas=preload("res://../pruebas/c20_reservas.gd").new()
	_reiniciar()
	var bot_d := Ordenes.new(semilla)
	while not campo.fin and campo.paso < 10800:
		bot_d.actuar(campo, "testigo")
		campo.avanzar()
	_registrar_cierre()
	estado = "fin"
	await _snap_flujo("03_derrota_1280x720", Vector2i(1280, 720))
	await _snap_flujo("03_derrota_800x450", Vector2i(800, 450))
	estado = "campamento"
	await _snap_flujo("04_campamento_pendiente_800x450", Vector2i(800, 450))
	# 3. Victoria real (perfil mixto) -> fin, bajas, recompensas, campamento recuperado
	_reiniciar()
	var bot_v := Ordenes.new(semilla)
	while not campo.fin and campo.paso < 10800:
		_orden_mixta(bot_v)
		campo.avanzar()
	_registrar_cierre()
	estado = "fin"
	await _snap_flujo("05_victoria_1280x720", Vector2i(1280, 720))
	await _snap_flujo("05_victoria_800x450", Vector2i(800, 450))
	estado = "bajas"
	await _snap_flujo("06_bajas_1280x720", Vector2i(1280, 720))
	await _snap_flujo("06_bajas_800x450", Vector2i(800, 450))
	estado = "recompensas"
	await _snap_flujo("07_recompensas_1280x720", Vector2i(1280, 720))
	await _snap_flujo("07_recompensas_800x450", Vector2i(800, 450))
	estado = "campamento"
	await _snap_flujo("08_campamento_recuperado_1280x720", Vector2i(1280, 720))
	await _snap_flujo("08_campamento_recuperado_800x450", Vector2i(800, 450))
	_accion("botiquin")
	await _snap_flujo("09_botiquin_800x450", Vector2i(800, 450))
	_accion("ejercito")
	_accion("aserradero")
	var saldo := campo.oro
	_accion("avanzar")
	if campo.zona!=2 or campo.oro!=saldo or reservas.ejercito!=1 or reservas.aserradero!=2 or campo.salud[0]!=106:
		quit(1)
		return
	await _snap_flujo("10_villa_800x450",Vector2i(800,450))
	_accion("jugar")
	var foto := false
	while not campo.fin and campo.paso<10800:
		_orden_mixta(bot)
		campo.avanzar()
		caidas.append_array(campo.bajas_paso)
		while not caidas.is_empty() and campo.paso-caidas[0].paso>=DURACION:
			_depositar(caidas.pop_front())
			depositados+=1
		if campo.jefe_activo and not foto and campo.pos[campo.JEFE].x<1250:
			foto=true
			arte.actualizar(campo)
			_presentar()
			await _snap_flujo("11_escudero_1280x720",Vector2i(1280,720))
			await _snap_flujo("11_escudero_800x450",Vector2i(800,450))
	_registrar_cierre()
	arte.actualizar(campo)
	_presentar()
	estado="fin"
	await _snap_flujo("12_resultado_800x450",Vector2i(800,450))
	_accion("campamento")
	await _snap_flujo("13_mejoras_1280x720",Vector2i(1280,720))
	_accion("reiniciar")
	quit(0 if intentos==3 and victorias==2 and campo.zona==1 and campo.oro==36 else 1)

func _foto(i:int) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capturas.path_join("pinar-%04d.png"%i))

func _reiniciar(avanzar:=false) -> void:
	if avanzar:
		if not campo.piedralba(semilla+1): return
	else:
		if not ensayo:
			if expediciones>0: semilla+=1009
			expediciones+=1
		campo.iniciar(semilla)
	inicial=campo.oro
	if not reservas.iniciar(campo):
		push_error("No se pudo iniciar la zona")
		quit(1)
		return
	fondo.queue_redraw()
	bot=Ordenes.new(semilla)
	arte.reiniciar(campo.muro)
	estado="preparar"
	final=-1
	depositados=0
	gasto_ronda=0
	aviso=""
	_soltar()
	for lista in [caidas,balas,estallidos]: lista.clear()
	restos.multimesh.visible_instance_count=0
	vivos.multimesh.visible_instance_count=campo.JEFE
	zoom=1.
	objetivo_zoom=1.
	_presentar()

func _accion(id:String) -> void:
	if estado in ["fin","bajas","recompensas","campamento"]:
		if id=="reiniciar": _reiniciar()
		elif id=="avanzar" and campo.zona==1 and campo.victoria: _reiniciar(true)
		elif estado=="campamento" and id in ["ejercito","artilleria","aserradero"]:
			reservas.adquirir(id)
			panel.queue_redraw()
		elif id=="botiquin" and estado=="campamento":
			reservas.comprar()
			panel.queue_redraw()
		elif campo.fin and id in ["fin","bajas","recompensas","campamento"]:
			estado=id
			panel.queue_redraw()
		return
	match id:
		"jugar","pausa":
			_soltar()
			estado="pausa" if estado=="jugar" else "jugar"
			aviso=""
		"adelantar":
			if estado=="jugar" and campo.adelantar():
				aviso="Oleada adelantada · +5 oro"
				vencimiento=fotograma+70
		"reclutar","mejorar":
			var tropas := id=="reclutar"
			var antes := campo.oro
			var exito := campo.reclutar() if tropas else campo.mejorar()
			if exito:
				gasto_ronda += antes - campo.oro
				aviso="Refuerzo desplegado" if tropas else "Torreta mejorada"
			else:
				var coste := campo.precio if tropas else campo.precio_torreta
				aviso="Límite alcanzado" if coste==0 else "Faltan %d monedas"%(coste-campo.oro)
			vencimiento=fotograma+80
			guarnicion.queue_redraw()
			accion.queue_redraw()
			panel.queue_redraw()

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
	if estado=="perfiles":
		var eleccion := campamento.hit(raton,estado,campo) if click==MOUSE_BUTTON_LEFT else ""
		if tecla>=KEY_0 and tecla<=KEY_3: eleccion=str(tecla-KEY_0)
		if eleccion.is_empty(): return
		reservas=preload("res://../pruebas/c20_reservas.gd").new()
		perfil=int(eleccion)
		if perfil and not reservas.cargar(perfil):
			aviso="No se pudo leer el perfil. Elige otro o pulsa 0 para jugar sin guardar."
			return
		aserradero_recuperado=reservas.liberadas>0
		aviso=""
		if aserradero_recuperado or reservas.meritos or reservas.herramientas or reservas.botiquin:
			estado="campamento"
		else: _reiniciar()
		return
	if campo.fin and estado=="jugar": return
	if estado in ["fin","bajas","recompensas","campamento"]:
		if click==MOUSE_BUTTON_LEFT:
			var id_post := campamento.hit(raton,estado,campo)
			if not id_post.is_empty(): _accion(id_post)
			return
		match tecla:
			KEY_H: _accion("botiquin")
			KEY_A: _accion("ejercito")
			KEY_T: _accion("artilleria")
			KEY_M: _accion("aserradero")
			KEY_P: _accion("avanzar")
			KEY_1: _accion("fin")
			KEY_B,KEY_2,KEY_3: _accion("bajas")
			KEY_V,KEY_4: _accion("recompensas")
			KEY_C,KEY_5: _accion("campamento")
			KEY_ENTER: _accion("avanzar" if estado!="campamento" and campo.zona==1 and campo.victoria else "reiniciar")
		return
	if estado=="preparar":
		if click==MOUSE_BUTTON_LEFT:
			var id_prep := campamento.hit(raton,estado,campo)
			if not id_prep.is_empty(): _accion(id_prep)
			return
		match tecla:
			KEY_R: _accion("reclutar")
			KEY_T: _accion("mejorar")
			KEY_SPACE,KEY_ENTER: _accion("jugar")
		return
	if click==MOUSE_BUTTON_LEFT:
		if estado=="jugar" and campo.puede_adelantar and hud.ADELANTO.has_point(raton):
			return _accion("adelantar")
		var id := hud.hit(raton,estado)
		if not id.is_empty(): return _accion(id)
	if tecla==KEY_E and estado=="jugar": return _accion("adelantar")
	if tecla==KEY_ENTER: return _accion("jugar")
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
		zoom=1.+.55*detalle+.75*defensa
		foco=centro_mapa.lerp(Vector2(1110,705),detalle).lerp(Vector2(568,703),defensa)
	else:
		zoom=lerpf(zoom,objetivo_zoom,.15)
		foco=centro_mapa+(raton-Vector2(800,450))*(1.-1./zoom)
	mundo.scale=Vector2.ONE*.94*zoom
	mundo.position=Vector2(800,450)-foco*mundo.scale

func _suelo() -> void:
	bosque.dibujar(fondo,campo.zona)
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
	restos.multimesh.set_instance_transform_2d(depositados,Transform2D(.96*sin(i*1.98),Vector2(420. if i%3 else -420.,185.+i%7*7.)*talla,0.,c.p+c.vuelo))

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
		if campo.aviso_carga>0 or campo.cargando:
			var meta := campo.objetivo_carga
			var pulso := .6+.35*sin(campo.paso*.31)
			accion.draw_line(p,meta,Color(ROJO,.23),54.)
			accion.draw_dashed_line(p,meta,Color(ORO,pulso),5.,18.)
			accion.draw_arc(meta,38.+pulso*12.,0,TAU,32,ROJO,5.)
		var tinta:=Color(1.7,1.,1.) if campo.paso-campo.herida[campo.JEFE]<3 else Color.WHITE
		if campo.zona==2:
			var modo:=Jefes.ATAQUE if campo.cargando else (Jefes.TELEGRAFIA if campo.aviso_carga else Jefes.MARCHA)
			Jefes.dibujar_minijefe(accion,0,p,158.,0.,modo,campo.paso/60.,tinta)
		else:
			var fase := (campo.paso/(3 if campo.sprint else 6))%4
			var recorte := Rect2(Velocista.CORTES[fase],13,Velocista.CORTES[fase+1]-Velocista.CORTES[fase],345)
			accion.draw_circle(p,42,Color("450d18aa"))
			accion.draw_set_transform(p,0.,Vector2.ONE*.39)
			accion.draw_texture_rect_region(Velocista.ATLAS,Rect2(Velocista.CORTES[fase]-Velocista.CENTROS[fase],-335,recorte.size.x,345),recorte,tinta)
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
	if estado in ["perfiles","preparar","fin","bajas","recompensas","campamento"]:
		campamento.dibujar(panel,estado,campo,_sesion(),arte.torretas,aviso)
		if not reservas.guardado_ok and estado!="perfiles":
			panel.draw_rect(Rect2(0,0,1600,66),TINTA)
			_texto(45,45,"No se pudo guardar. El progreso nuevo solo está en memoria.",29,ROJO)
	else:
		hud.dibujar(panel,campo,estado,aviso)

extends "res://../pruebas/f03_bastion.gd"
## C20.4 · campo abierto y perfiles locales opcionales separados de la campaña.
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
var peloton := preload("res://../pruebas/c204_peloton.gd").new()
var volver := "jugar"

var convoy := preload("res://../pruebas/c205_convoy.gd").new()
var descanso := bosque.ilustracion("../c206_arte/escuderos_descanso",Vector2i(1024,256))
var refugio: Texture2D
var bases: Array[Texture2D] = []
var anterior: Texture2D
var etapa_visible := -1
var cambio_base := -90
const FONDOS_BASE := ["c206_arte/refugio","lote_arte_nb/campamento_eras/era1_puesto",
	"lote_arte_nb/campamento_eras/era2_operaciones","lote_arte_nb/campamento_eras/era3_mando",
	"lote_arte_nb/campamento_eras/era4_amanecer"]
var demo_convoy := opciones.has("--demo-convoy")
var escudos := 1 if demo_convoy else 0
var demo_defensa := opciones.has("--demo-defensa")
var resto_incendiario := Vector2.ZERO
var fase_visible := -1
var inicio_fase := -100
const ALTO_INCENDIARIO := 200.

func _finalize() -> void:
	campamento.atlas.cerrar()

func _montar_convoy() -> void:
	arte=convoy
	# Decodificar al arrancar evita bloquear el primer fotograma de cada visita.
	for nombre in FONDOS_BASE:
		var ruta := ProjectSettings.globalize_path("res://../taller/"+nombre+"_sin_camioneta.png")
		var img := Image.load_from_file(ruta) if FileAccess.file_exists(ruta) else null
		if not img or img.get_size()!=Vector2i(Campamento.TEX_REFUGIO.get_size()):
			push_warning("Fondo de campamento ausente o incompatible: "+ruta)
			bases.append(null)
		else:
			bases.append(ImageTexture.create_from_image(img))
	_actualizar_base()

func _actualizar_base() -> void:
	var etapa := reservas.etapa_base
	if etapa_visible==etapa or bases.is_empty(): return
	etapa_visible=etapa
	if not bases[etapa]: return
	anterior=refugio
	refugio=bases[etapa]
	cambio_base=fotograma

func _ejecutar() -> void:
	_montar_convoy()
	for op in opciones:
		if op.begins_with("--capturas="): capturas=op.trim_prefix("--capturas=")
		if op.begins_with("--capturar-flujo="): capturas_flujo=op.trim_prefix("--capturar-flujo=")
		if op.begins_with("--semilla="): semilla=int(op.trim_prefix("--semilla="))
	ensayo = demo_convoy or demo_defensa or opciones.has("--demo") or medir or not capturas_flujo.is_empty()
	campo.mira_ampliada=not ensayo
	root.title="Zona Cero · El Pinar · Prueba de campaña"
	if not arte.cargar():
		push_error("Faltan los atlas del Refugio")
		quit(1)
		return
	arte.pivote_torre=bosque.PIVOTE
	hud.torretas=arte.torretas
	arte.era=0
	s=campo
	a=campo
	_montar()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if ensayo or opciones.has("--sin-guardar"):
		_reiniciar()
	else:
		estado="perfiles"
		vivos.multimesh.visible_instance_count=0
	if demo_convoy:
		_accion("jugar")
		# Saltar al final de la cuarta oleada. Se simula cada paso de la ruta.
		while campo.paso<2900 and not campo.fin:
			_orden_convoy()
			_paso_combate()
		fotograma=campo.paso+165
	elif demo_defensa: campo.oro+=705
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
				if demo_defensa:
					if campo.paso in [230,460] or (campo.paso>=650 and campo.paso<=1190 and campo.paso%60==50):
						_comprar_defensa()
					if campo.paso==1250:
						raton=Vector2(780,450)
						objetivo_zoom=1.28
					if campo.paso>=1760 or campo.fin:
						print("C205 defensa · gasto ",gasto_ronda," · escuderos ",campo.escuderos," · bajas ",campo.bajas_escuderos)
						quit(0 if gasto_ronda==736 else 1)
						return
				elif not campo.fin:
					if demo_convoy: _orden_convoy()
					else: _orden_mixta(bot)
			else:
				campo.objetivo=mundo.to_local(raton)
				campo.gatillo=(dedo or pulsado) and _en_campo()
				pulsado=false
			_paso_combate()
			if campo.fin and final<0:
				final=campo.paso
				_registrar_cierre()
				_soltar()
			if final>=0 and campo.paso-final>=DURACION:
				Engine.physics_ticks_per_second=60
				estado="fin"
				fin_video=fotograma+(780 if demo_convoy else 435)
			_presentar()
		else:
			panel.queue_redraw()
		if vencimiento>0 and fotograma>=vencimiento: aviso=""
		if ensayo and not capturas.is_empty() and (fotograma in [50,480,1340,2210,3240] or fotograma==fin_video-100 or (campo.jefe_activo and campo.paso%90==0)):
			_foto(fotograma)
		if demo_convoy and fin_video>0:
			if fotograma==fin_video-650:
				print("Convoy Z1 · ",campo.oro," oro · ",campo.aliados," vivos · ",campo.escuderos," escuderos")
				_accion("campamento")
			if fotograma==fin_video-330:
				if not campo.victoria or campo.escuderos!=1: return quit(1)
				_accion("avanzar")
			if fotograma==fin_video-225: _accion("jugar")
			if fotograma>=fin_video:
				print("Convoy Z2 · ",campo.aliados," vivos · ",campo.escuderos," escuderos")
				return quit(0 if campo.zona==2 and campo.escuderos==1 else 1)
		elif ensayo and fin_video>0:
			if fotograma==fin_video-320: _accion("bajas")
			if fotograma==fin_video-215: _accion("recompensas")
			if fotograma==fin_video-105: _accion("campamento")
		if ensayo and (fotograma==fin_video or fotograma>=10900):
			print("El Pinar · ",root.size," · ",final," pasos · bajas ",campo.bajas," · apoyo ",campo.propias,
				" · cuerpos ",depositados," · vivos ",campo.aliados," · ",(Time.get_ticks_usec()-inicio)/1e6," s de ejecución")
			quit(0 if campo.victoria and depositados==campo.TOTAL else 1)
			return

func _paso_combate() -> void:
	campo.avanzar()
	if campo.zona==6 and campo.jefe_activo and campo.fase_jefe!=fase_visible:
		inicio_fase=campo.paso
		fase_visible=campo.fase_jefe
	arte.actualizar(campo)
	caidas.append_array(campo.bajas_paso)
	while not caidas.is_empty() and campo.paso-caidas[0].paso>=DURACION:
		_depositar(caidas.pop_front())
		depositados+=1

func _orden_convoy() -> void:
	var antes := campo.oro-campo.bonus
	if campo.zona==1 and campo.reclutas>=4 and campo.nivel>=2 and not campo.escuderos:
		if campo.puede_adelantar: campo.adelantar()
		if campo.paso%60==0: campo.mejorar_defensa()
		bot.actuar(campo,"apoyo")
	else:
		bot.expedicion(campo,[0,0,0,0,0,0,0])
	gasto_ronda+=antes-(campo.oro-campo.bonus)

func _orden_mixta(piloto:Ordenes) -> void:
	var antes := campo.oro - campo.bonus
	piloto.expedicion(campo)
	gasto_ronda += antes - (campo.oro - campo.bonus)

func _registrar_cierre() -> void:
	if not reservas.resolver(campo): return
	intentos += 1
	if campo.victoria:
		victorias += 1
		aserradero_recuperado = true

func _sesion() -> Dictionary:
	if estado=="campamento": _actualizar_base()
	if anterior and fotograma-cambio_base>=60: anterior=null
	var etiqueta := "Perfil %d"%perfil if perfil else "Sin guardar"
	if not reservas.guardado_ok: etiqueta="Error de guardado"
	elif reservas.recuperado: etiqueta+=" · copia recuperada"
	return {
		"lideres":hud.lideres, "escudos":escudos, "convoy":convoy, "reloj":fotograma, "guardia":bosque.guardia, "descanso":descanso, "refugio":refugio,
		"anterior":anterior, "mezcla":smoothstep(0.,60.,fotograma-cambio_base),
		"perfil_txt":etiqueta, "cuenta":reservas, "inicial":inicial,
		"avanzar": campo.zona<reservas.ZONAS_RUTA and campo.victoria, "saldo": campo.oro,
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
	if estado=="campamento":
		_actualizar_base()
		fotograma=maxi(fotograma,cambio_base+60)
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
	_accion("jugar")
	while not campo.fin and campo.paso < 10800:
		_orden_mixta(bot_v)
		_paso_combate()
		if campo.paso in [550,2170,2540]:
			_presentar()
			await _snap_flujo("pinar_%d_1280x720"%campo.paso,Vector2i(1280,720))
			await _snap_flujo("pinar_%d_800x450"%campo.paso,Vector2i(800,450))
			if campo.paso==550:
				for menu in ["defensa","clases","habilidades"]:
					_accion(menu)
					await _snap_flujo(menu+"_800x450",Vector2i(800,450))
					await _snap_flujo(menu+"_1280x720",Vector2i(1280,720))
					_accion("pausa")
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
		_paso_combate()
		if campo.jefe_activo and not foto and campo.pos[campo.JEFE].x<1250:
			foto=true
			_presentar()
			await _snap_flujo("11_escudero_1280x720",Vector2i(1280,720))
			await _snap_flujo("11_escudero_800x450",Vector2i(800,450))
	_registrar_cierre()
	_presentar()
	estado="fin"
	await _snap_flujo("12_resultado_800x450",Vector2i(800,450))
	_accion("campamento")
	await _snap_flujo("13_mejoras_1280x720",Vector2i(1280,720))
	for tab in ["tab1","tab2"]:
		_accion(tab)
		await _snap_flujo(tab+"_800",Vector2i(800,450))
		await _snap_flujo(tab+"_1280",Vector2i(1280,720))
	_accion("tab1")
	_accion("motor")
	if reservas.convoy.motor!=1 or not campo.victoria: return quit(1)
	_accion("avanzar")
	if campo.zona!=3 or campo.motor_convoy!=1: return quit(1)
	_accion("jugar")
	var jefe_foto := false
	while not campo.fin and campo.paso<10800:
		_orden_mixta(bot)
		_paso_combate()
		if campo.paso==1250 or (campo.jefe_activo and not jefe_foto and campo.pos[campo.JEFE].x<1100):
			jefe_foto=campo.jefe_activo
			_presentar()
			await _snap_flujo("eras_%d_800"%campo.paso,Vector2i(800,450))
			await _snap_flujo("eras_%d_1280"%campo.paso,Vector2i(1280,720))
	_registrar_cierre()
	_presentar()
	estado="fin"
	await _snap_flujo("14_resultado_800",Vector2i(800,450))
	_accion("campamento")
	_accion("reiniciar")
	quit(0 if intentos==4 and victorias>=2 and campo.zona==1 and campo.oro==36 else 1)

func _foto(i:int) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capturas.path_join("pinar-%04d.png"%i))

func _reiniciar(avanzar:=false) -> void:
	if avanzar:
		if not campo.continuar(semilla+campo.zona): return
	else:
		if not ensayo:
			if expediciones>0: semilla+=1009
			expediciones+=1
		campo.iniciar(semilla)
		var parametros: Array = Campamento.ESCUDOS[escudos]
		campo.ensayar_escuderos(parametros[0],parametros[1],parametros[2])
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
	resto_incendiario=Vector2.ZERO
	fase_visible=-1
	inicio_fase=-100
	gasto_ronda=0
	aviso=""
	_soltar()
	for lista in [caidas,balas,estallidos]: lista.clear()
	restos.multimesh.visible_instance_count=0
	# Destaca las caídas nuevas sin retirar ninguno de los 500 cuerpos del muelle.
	restos.material.set_shader_parameter("opacidad_antigua",.58 if campo.zona==6 else 1.)
	vivos.multimesh.visible_instance_count=campo.JEFE
	zoom=1.
	objetivo_zoom=1.
	hud.arma_activa=""
	hud.velocidad=1
	Engine.physics_ticks_per_second=60
	_presentar()

func _comprar_defensa(tramo := -1) -> void:
	var saldo := campo.oro
	if campo.mejorar_defensa(tramo):
		gasto_ronda+=saldo-campo.oro
		guarnicion.queue_redraw()
		aviso="Defensa reforzada · %d oro"%(saldo-campo.oro)
	elif campo.oro<campo.precio_defensa:
		aviso="Faltan %d monedas"%(campo.precio_defensa-campo.oro)
	else:
		aviso="Puesto ocupado"
	vencimiento=fotograma+70
	panel.queue_redraw()

func _accion(id:String) -> void:
	if estado in ["fin","bajas","recompensas","campamento"]:
		if id=="reiniciar": _reiniciar()
		elif id=="avanzar" and campo.zona<reservas.ZONAS_RUTA and campo.victoria: _reiniciar(true)
		elif estado=="campamento" and id in ["tab0","tab1","tab2","tab3","tab4","tab5"]:
			if id=="tab5" and reservas.etapa_base<2: return
			campamento.abrir(int(id.right(1)),campo,reservas.etapa_base)
			panel.queue_redraw()
		elif estado=="campamento" and campamento.pestana==1 and id in ["motor","blindaje","capacidad","arma"]:
			if reservas.mejorar_convoy(id):
				campamento.instalacion=fotograma
			panel.queue_redraw()
		elif estado=="campamento" and campamento.pestana==3 and id in Campamento.PROGRESO:
			reservas.adquirir(id)
			panel.queue_redraw()
		elif estado=="campamento" and id=="escudos":
			escudos=(escudos+1)%Campamento.ESCUDOS.size()
			panel.queue_redraw()
		elif estado=="campamento" and campamento.pestana==0 and id in ["ejercito","artilleria","aserradero"]:
			reservas.adquirir(id)
			panel.queue_redraw()
		elif id=="botiquin" and estado=="campamento" and campamento.pestana==0:
			reservas.comprar()
			panel.queue_redraw()
		elif campo.fin and id in ["fin","bajas","recompensas","campamento"]:
			estado=id
			if id=="campamento": campamento.pestana=0
			panel.queue_redraw()
		return
	if estado in hud.PANELES:
		if id=="pausa":
			estado=volver
			panel.queue_redraw()
		return
	if id in hud.PANELES:
		aviso=""
		_soltar()
		volver=estado
		estado=id
		hud.arma_activa=""
		return
	match id:
		"velocidad":
			hud.velocidad=3-hud.velocidad
			Engine.physics_ticks_per_second=60*hud.velocidad
		"granada","mina":
			_soltar()
			hud.arma_activa="" if hud.arma_activa==id else id
		"jugar","pausa":
			hud.arma_activa=""
			_soltar()
			estado="pausa" if estado=="jugar" else "jugar"
			aviso=""
		"adelantar":
			if estado=="jugar" and campo.adelantar():
				aviso="Oleada adelantada · +5 oro"
				vencimiento=fotograma+70
		"reclutar","clase0","clase1","clase2","clase3","clase4","clase5","mejorar":
			var tropas := id!="mejorar"
			var clase := int(id.right(1)) if id.begins_with("clase") else 0
			var antes := campo.oro
			var exito := campo.reclutar(clase) if tropas else campo.mejorar()
			if exito:
				gasto_ronda += antes - campo.oro
				aviso="%s · %s se incorpora"%[campo.nombre_soldado(campo.reclutas-1),campo.NOMBRES_CLASE[clase]] if tropas else "Torreta mejorada"
			else:
				var coste := campo.precio_clase(clase) if tropas else campo.precio_torreta
				aviso="Límite alcanzado" if coste==0 else "Faltan %d monedas"%(coste-campo.oro)
			vencimiento=fotograma+80
			guarnicion.queue_redraw()
			accion.queue_redraw()
			panel.queue_redraw()

func _en_campo() -> bool:
	return Rect2(0,65,1600,695).has_point(raton) and not (campo.puede_adelantar and hud.ADELANTO.has_point(raton))

func _orden(e:InputEvent) -> void:
	if e is InputEventMouse: raton=root.get_final_transform().affine_inverse()*e.position
	var tecla := KEY_NONE
	var click := MOUSE_BUTTON_NONE
	if e is InputEventKey and e.pressed and not e.echo: tecla=e.keycode
	if e is InputEventMouseButton:
		if not e.pressed and e.button_index==MOUSE_BUTTON_LEFT: dedo=false
		if e.pressed: click=e.button_index
	if estado in hud.PANELES:
		if estado=="defensa":
			if tecla==KEY_D or (click==MOUSE_BUTTON_LEFT and hud.COMPRA.has_point(raton)):
				return _comprar_defensa()
			if click==MOUSE_BUTTON_LEFT and campo.nivel_defensa==3 and hud.TRAMOS.has_point(raton):
				return _comprar_defensa(5+floori((raton.x-265)/105.))
		if tecla in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER,KEY_P] or (click==MOUSE_BUTTON_LEFT and hud.hit(raton,estado)=="pausa"):
			_accion("pausa")
		return
	if tecla==KEY_ESCAPE:
		if not hud.arma_activa.is_empty():
			hud.arma_activa=""
			return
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
			KEY_Q: _accion("tab0")
			KEY_W: _accion("tab1")
			KEY_E: _accion("tab2")
			KEY_R: _accion("tab3")
			KEY_Y: _accion("tab4")
			KEY_O: _accion("tab5")
			KEY_L: _accion("logistica")
			KEY_X: _accion("especializacion")
			KEY_U: _accion("aguante")
			KEY_I: _accion("guardia")
			KEY_F: _accion("escudos")
			KEY_H: _accion("botiquin")
			KEY_A: _accion("ejercito")
			KEY_T: _accion("artilleria")
			KEY_M: _accion("aserradero")
			KEY_P: _accion("avanzar")
			KEY_1: _accion("fin")
			KEY_B,KEY_2,KEY_3: _accion("bajas")
			KEY_V,KEY_4: _accion("recompensas")
			KEY_C,KEY_5: _accion("campamento")
			KEY_ENTER: _accion("avanzar" if estado!="campamento" and campo.zona<reservas.ZONAS_RUTA and campo.victoria else "reiniciar")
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
	if tecla>=KEY_1 and tecla<=KEY_6: return _accion("clase%d"%(tecla-KEY_1))
	if tecla==KEY_E and estado=="jugar": return _accion("adelantar")
	if tecla==KEY_ENTER: return _accion("jugar")
	if tecla==KEY_R: return _accion("reclutar")
	if tecla==KEY_D: return _accion("defensa")
	if tecla==KEY_T: return _accion("mejorar")
	if tecla in [KEY_SPACE,KEY_P]: return _accion("pausa")
	if estado!="jugar" or not _en_campo(): return
	if click==MOUSE_BUTTON_LEFT and not hud.arma_activa.is_empty():
		click=MOUSE_BUTTON_RIGHT if hud.arma_activa=="granada" else MOUSE_BUTTON_MIDDLE
		hud.arma_activa=""
	if click==MOUSE_BUTTON_LEFT:
		dedo=true
		pulsado=true
	if click in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		objetivo_zoom=clampf(objetivo_zoom+(0.2 if click==MOUSE_BUTTON_WHEEL_UP else -0.2),1.,1.8)
	var punto := mundo.to_local(raton)
	if click==MOUSE_BUTTON_RIGHT or tecla==KEY_G:
		hud.arma_activa=""
		if not campo.lanzar(punto): _aviso_arma("Granada",punto)
	if click==MOUSE_BUTTON_MIDDLE or tecla==KEY_M:
		hud.arma_activa=""
		if not campo.plantar(punto): _aviso_arma("Mina",punto)

func _aviso_arma(nombre:String,p:Vector2) -> void:
	aviso=nombre+" no disponible" if campo.valido(p) else "Apunta al claro delante del refugio"
	vencimiento=fotograma+54

func _camara() -> void:
	zoom=lerpf(zoom,objetivo_zoom,.15)
	var cursor := raton.clamp(Vector2.ZERO,Vector2(1600,900))
	var desplazamiento := (cursor-Vector2(800,450))*(1.-zoom)
	mundo.scale=Vector2.ONE*bosque.ESCALA*zoom
	mundo.position=Vector2(800,450)-bosque.CENTRO*mundo.scale+desplazamiento

func _preparar_entorno() -> void:
	# Los fondos abiertos sustituyen las cuatro plataformas precalculadas de F03.
	convoy.iluminar(fondo)
	peloton.altura=165.
	mundo.add_child(ambiente)
	mundo.move_child(ambiente,1)
	ambiente.draw.connect(_animar_era)
	for capa in [guarnicion,vivos,restos]:
		capa.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _animar_era() -> void:
	convoy.chasis=reservas.chasis
	convoy.fase=campo.nivel+reservas.arma_reforzada
	convoy.carroceria(ambiente,campo)

func _suelo() -> void:
	bosque.dibujar(fondo,campo.zona)

func _parapetos() -> void:
	if persistir and resto_incendiario!=Vector2.ZERO:
		Jefes.dibujar(guarnicion,1,resto_incendiario,ALTO_INCENDIARIO,0.,Jefes.DERROTA,0,0,0.,Color("b8a49d"),true)
	bosque.defensas(guarnicion,campo)

func _defensores() -> void:
	peloton.soldados(guarnicion,campo,encuadre)

func _origen_tiro(d:int) -> Vector2:
	return peloton.origen(campo,d)

func _impactos_muro() -> void:
	# El propio sprite del tramo refleja su integridad.
	pass

func _capacidad() -> int:
	return Pinar.MAX_TOTAL

func _altura_caida(i:int) -> float:
	return Campo.ALTOS[i%8]*1.98

func _presentar() -> void:
	for i in campo.JEFE:
		var k := i*12
		var escala_z: float = Campo.ALTOS[i%8]*2.82 if campo.vida[i]>0 else 0.
		datos[k]=escala_z
		datos[k+5]=escala_z
		datos[k+9]=campo.ritmo[i]*.063
	super()

func _depositar(c: Dictionary) -> void:
	# El jefe conserva la última pose de su hoja, incluso si cae antes que su escolta.
	if campo.zona==6 and c.id==campo.JEFE:
		resto_incendiario=c.p+c.vuelo
		restos.multimesh.set_instance_transform_2d(depositados,Transform2D(0.,Vector2.ZERO,0.,Vector2.ZERO))
		restos.multimesh.visible_instance_count=depositados+1
	else:
		super(c)

func _caida(c: Dictionary) -> void:
	if campo.zona==6 and c.id==campo.JEFE:
		var t:=clampf(float(campo.paso-c.paso)/DURACION,0.,1.)
		var pie:Vector2=c.p+c.vuelo*(1.-(1.-t)*(1.-t))
		Jefes.dibujar(accion,1,pie,ALTO_INCENDIARIO,0.,Jefes.DERROTA,0,0,0.,Color.WHITE.lerp(Color("b8a49d"),t),true)
		Vfx.explosion(accion,pie-Vector2(0,68),minf(t*1.6,1.),174.,false)
	elif campo.zona==5 and c.id==campo.JEFE:
		bosque.caida_acechador(accion,c,float(campo.paso-c.paso)/DURACION)
	else:
		super(c)

func _incendiario(p:Vector2,tinta:Color) -> void:
	var edad:=campo.paso-inicio_fase
	var modo:=Jefes.MARCHA
	if campo.cargando: modo=Jefes.ATAQUE
	elif edad<20: modo=Jefes.FASE
	elif campo.aviso_carga>0: modo=Jefes.TELEGRAFIA
	var t:=campo.paso/60.
	Jefes.dibujar(accion,1,p,ALTO_INCENDIARIO,0.,modo,campo.paso/8,campo.fase_jefe,t,tinta,true)
	if not campo.cargando and campo.aviso_carga<=0: return
	for destino in [campo.objetivo_carga,campo.objetivo_doble]:
		if destino==Vector2.ZERO: continue
		var boca:=p-Vector2(91,89)
		if campo.cargando:
			# El fogonazo del atlas apunta a la izquierda. Su cola nace en la boquilla.
			var chorro:Vector2=boca-destino
			var largo:=chorro.length()
			var alto:=95.+13.*sin(t*39.)
			accion.draw_set_transform(destino,chorro.angle())
			accion.draw_texture_rect_region(Vfx.VFX_TEX,Rect2(-16,-alto*.5,largo+40,alto),Rect2(320,0,64,64))
			accion.draw_set_transform(Vector2.ZERO)
			Vfx.llama_napalm(accion,destino,t,90.)
		else:
			accion.draw_dashed_line(boca,destino,Color(ORO,.82),4.,16.)
			accion.draw_arc(destino,34.+5.*sin(t*16.),0,TAU,32,ROJO,5.)

func _efectos() -> void:
	arte.modelo_torre=campo.nivel-1
	super()
	if campo.jefe_activo:
		var p := campo.pos[campo.JEFE]
		if campo.zona!=6 and (campo.aviso_carga>0 or campo.cargando):
			var meta := campo.objetivo_carga
			var pulso := .6+.35*sin(campo.paso*.31)
			accion.draw_line(p,meta,Color(ROJO,.23),54.)
			accion.draw_dashed_line(p,meta,Color(ORO,pulso),5.,18.)
			accion.draw_arc(meta,38.+pulso*12.,0,TAU,32,ROJO,5.)
		var tinta:=Color(1.7,1.,1.) if campo.paso-campo.herida[campo.JEFE]<3 else Color.WHITE
		if campo.zona==6:
			_incendiario(p,tinta)
		elif campo.zona==5:
			bosque.acechador(accion,campo,p,tinta)
		elif campo.zona>=2:
			var modo:=Jefes.ATAQUE if campo.cargando else (Jefes.TELEGRAFIA if campo.aviso_carga else Jefes.MARCHA)
			# [PLACEHOLDER] Z03-A · El Gigante usa el Coloso (índice 4). Ver ARTE_PENDIENTE.md.
			Jefes.dibujar_minijefe(accion,[0,0,0,4,1][campo.zona],p,[0.,0.,158.,208.,184.][campo.zona],0.,modo,campo.paso/60.,tinta)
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
		if demo_defensa:
			var fase := ["","SACOS","MADERA","REFORZADA"][campo.nivel_defensa] as String
			panel.draw_rect(Rect2(15,80,510,53),TINTA)
			_texto(32,116,"ENSAYO +705 ORO · "+fase+" · %d/10 ESC."%campo.escuderos,21,ORO)

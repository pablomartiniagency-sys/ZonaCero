extends "res://../pruebas/f03_bastion.gd"
## C20.4 · Z12 aislada. F03 conserva sus mismos 80 puestos, 3000 ID y órdenes.
## --headless o -- --demo para reproducir, --disable-vsync -- --medir para tiempos.
## -- --demo --capturar guarda una vista de combate sin contaminar la medición.
const MAPA := preload("res://arte/biblioteca/fondos/ultimo_bastion_campo.png")
const ZOOM := .39
const ORIGEN := Vector2(260,220)
const VISTA := Rect2(0,79,1600,713)
const MAPA_MUNDO := Rect2(Vector2(0,-80)-ORIGEN,Vector2(1600,900))
var peloton := preload("res://../pruebas/c204_peloton.gd").new()
var capturar := opciones.has("--capturar") and not medir
var vehiculo: Texture2D

func _initialize() -> void:
	arte.era = 2
	root.title = "Zona Cero · Último Bastión · 80 contra 3.000"
	peloton.altura = 88.
	registro.resize(Campo.N)
	escala = ZOOM
	centro = (CENTRO-ORIGEN)/ZOOM
	super()

func _preparar_entorno() -> void:
	vehiculo = preload("res://../pruebas/c20_pinar_terreno.gd").ilustracion("camioneta_4",Vector2i(1024,640))
	mundo.add_child(ambiente)
	mundo.move_child(ambiente,1)
	ambiente.draw.connect(_animar_era)
	for capa in [guarnicion,vivos,restos]:
		capa.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _impactos_muro() -> void:
	# El atlas de parapetos incluye los cuatro estados del muro.
	pass

func _demostracion() -> void:
	# El bucle común llama aquí antes de cada paso, incluido el vaciado de caídas.
	# Comprobar la identidad de cada muerto y el número de instancias depositadas.
	if s.paso == 0:
		if s.aliados != 80 or s.salud.size() != 80 or s.vida.size() != 3000:
			push_error("La prueba requiere 80 defensores y 3000 zombis.")
			quit(1)
	for b in s.bajas_paso:
		registro[b.id] += 1
	if final >= 0 and s.paso == final + DURACION:
		var unicos := registro.count(1)
		var cuerpos := restos.multimesh.visible_instance_count if is_instance_valid(restos) else depositados
		print("C204 Z12 | paso ", final, " | bajas únicas ", unicos, " | cuerpos ", cuerpos,
			" | vivos ", s.aliados, " | pelotón ", s.bajas-a.total_apoyo(), " | apoyo ", a.propias)
		if unicos != 3000 or cuerpos != 3000 or s.salud.count(0)+s.aliados != 80:
			push_error("Recuento incoherente al finalizar el asedio.")
			quit(1)
	super()

func _suelo() -> void:
	# Calzada del fondo a y=32..93 %. Pies en [220,774] y cielo sobre el frente.
	fondo.draw_texture_rect(MAPA,Rect2(MAPA_MUNDO.position/ZOOM,MAPA_MUNDO.size/ZOOM),false)

func _animar_era() -> void:
	if vehiculo:
		ambiente.draw_texture_rect(vehiculo,Rect2(arte.pivote_torre-Vector2(768,200)*.63,Vector2(1024,640)*.63),false)
	else:
		ambiente.draw_texture_rect_region(arte.fortines,Rect2(-605,377,556,556),Rect2(0,627,627,627))

func _peloton() -> void:
	peloton.soldados(guarnicion,s,encuadre)
	for j in Campo.MUROS:
		var estado_muro := 3 if s.muro[j] == 0 else (155-s.muro[j])/52
		var tam := MURO.get_size()*.5
		var origen := Vector2(estado_muro%2,estado_muro/2)*tam
		guarnicion.draw_texture_rect_region(MURO,Rect2(s.estacas[j]-Vector2(45,76),Vector2(90,99)),Rect2(origen,tam))

func _origen_tiro(d: int) -> Vector2:
	return peloton.origen(s,d)

func _sobre_radar() -> bool:
	return false

func _orden(e: InputEvent) -> void:
	if e is InputEventKey and e.keycode >= KEY_1 and e.keycode <= KEY_4: return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if general or estado != "jugar": return
		raton = root.get_final_transform().affine_inverse()*e.position
		var previo := mundo.to_local(raton)
		escala = clampf(escala*(1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1./1.15),ZOOM,2.2)
		centro = previo-(raton-CENTRO)/escala
		_camara()
		return
	super(e)

func _desplazar() -> void:
	var v := Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if not general: centro += v.limit_length()*(13./escala)
	_camara()

func _camara() -> void:
	if estado == "preparar": escala = ZOOM
	var zoom := ZOOM if general else escala
	var limites := Rect2(MAPA_MUNDO.position/ZOOM,MAPA_MUNDO.size/ZOOM)
	var foco := (CENTRO-ORIGEN)/ZOOM if general or zoom == ZOOM else centro
	if ensayo and capturar and s.paso == 635:
		zoom = 1.17
		foco = Vector2(646,742)
	foco = foco.clamp(limites.position+(CENTRO-VISTA.position)/zoom,limites.end-(VISTA.end-CENTRO)/zoom)
	if not general: centro = foco
	mundo.scale = Vector2.ONE*zoom
	mundo.position = CENTRO-foco*zoom

func _presentar() -> void:
	super()
	if ensayo and capturar and s.paso in [225,635]:
		var plano := "asedio" if s.paso == 225 else "detalle"
		RenderingServer.frame_post_draw.connect(_capturar.bind(plano),CONNECT_ONE_SHOT)

func _capturar(plano: String) -> void:
	var ruta := ProjectSettings.globalize_path("res://../capturas/bastion204")
	DirAccess.make_dir_recursive_absolute(ruta)
	var img := root.get_texture().get_image()
	var archivo := ruta.path_join("%s_%dx%d.png" % [plano,img.get_width(),img.get_height()])
	if img.save_png(archivo) != OK:
		push_error("Error al guardar "+archivo)
		quit(1)

func _marcador() -> void:
	panel.draw_rect(Rect2(0,0,1600,79),TINTA)
	_texto(20,54,"ÚLTIMO BASTIÓN",44,ORO,true)
	var valores := [s.aliados,Campo.N-s.bajas,s.bajas,a.total_apoyo(),s.brechas]
	for j in valores.size():
		var x := 309+j*258
		_texto(x,46,["DEFENSORES","ZOMBIS","BAJAS","APOYO","BRECHAS"][j],20,Color.WHITE)
		_texto(x+135,55,_numero(valores[j]),44,[MENTA,ROJO,ORO,AZUL,ROJO][j],true)
	panel.draw_rect(Rect2(0,76,1600.*s.bajas/Campo.N,3),ORO)
	panel.draw_rect(Rect2(0,792,1600,108),TINTA)
	_control(24,"IZQ.","TORRETA","ENFRIANDO" if a.enfriando else "CALOR  %d%%" % a.calor,
		a.calor*.01,ROJO if a.calor>78. else AZUL)
	_control(389,"DER.","GRANADA · G",_recarga(a.siguiente_g),1.-(a.siguiente_g-s.paso)/float(Apoyo.RECARGA_G),ORO)
	_control(754,"M","MINA  %d/4" % a.minas.size(),"LÍMITE" if a.minas.size()==4 else _recarga(a.siguiente_m),
		1.-(a.siguiente_m-s.paso)/float(Apoyo.RECARGA_M),MENTA)
	if ensayo:
		_texto(1118,840,"DEMOSTRACIÓN · 80 vs 3.000",22,ORO)
		_texto(1118,872,"CUERPOS EN EL SUELO  "+_numero(depositados),20,Color.WHITE)
	else:
		_texto(1118,824,"WASD  MOVER     RUEDA  ZOOM",20,Color.WHITE)
		_texto(1118,851,"ESPACIO  VISTA GENERAL",20,Color.WHITE)
		_texto(1118,878,"P  PAUSA        ESC  SALIR",20,Color.WHITE)
	if estado == "jugar":
		if _en_campo() or ensayo:
			var foco := mundo.to_global(a.objetivo)
			panel.draw_arc(foco,15,0,TAU,32,TINTA,5.)
			panel.draw_arc(foco,15,0,TAU,32,ORO if a.valido(a.objetivo) else ROJO,2.)
			for v in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
				panel.draw_line(foco+v*7.,foco+v*23.,ORO,2.)
		if hasta>s.paso: _texto(630,752,aviso,23,ROJO)
		return
	var titulo := "80 DEFENSORES · 3.000 ZOMBIS"
	var linea := "El pelotón dispara solo. Apunta con el ratón."
	var pie := "CLIC O ENTER PARA EMPEZAR"
	if estado == "pausa":
		titulo = "EN PAUSA"
		pie = "P  CONTINUAR     R  REINICIAR"
	elif estado == "fin":
		titulo = "BASTIÓN EN PIE" if s.aliados>0 else "BASTIÓN PERDIDO"
		linea = "Torreta  %d     Granadas  %d     Minas  %d" % a.propias
		pie = "R  OTRA BATALLA     ESC  SALIR" if not ensayo else "BALANCE DEL APOYO"
	panel.draw_rect(Rect2(403,319,794,201),Color("091423f0"))
	for j in 3:
		panel.draw_string(TITULO if j==0 else MONO,Vector2(406,[390,441,488][j]),
			[titulo,linea,pie][j],HORIZONTAL_ALIGNMENT_CENTER,788,54 if j==0 else 21,[ORO,Color.WHITE,MENTA][j])

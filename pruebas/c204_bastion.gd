extends "res://../pruebas/f03_bastion.gd"
## C20.5 · Z12 aislada. F03 conserva sus mismos 80 puestos, 3000 ID y órdenes.
## 1/2/3 o --camara=panoramica/tactica/cinematica. WASD y rueda liberan la cámara.
## --headless o -- --demo para reproducir, --disable-vsync -- --medir para tiempos.
## -- --demo --capturar guarda una vista de combate sin contaminar la medición.
const MAPA := preload("res://arte/biblioteca/fondos/ultimo_bastion_campo.png")
const ZOOM := .39
const ORIGEN := Vector2(260,220)
const VISTA := Rect2(0,79,1600,713)
const MAPA_MUNDO := Rect2(Vector2(0,-80)-ORIGEN,Vector2(1600,900))
const CAMARAS := ["panoramica","tactica","cinematica","libre"]
const ROTULOS := ["PANORÁMICA","TÁCTICA","CINEMATOGRÁFICA","LIBRE"]
enum Plano { PANORAMICA, TACTICA, CINEMATICA, LIBRE }
var modo := Plano.PANORAMICA
var peloton := preload("res://../pruebas/c204_peloton.gd").new()
var capturar := opciones.has("--capturar") and not medir
var convoy := preload("res://../pruebas/c205_convoy.gd").new()

func _initialize() -> void:
	arte = convoy
	convoy.fase = 4
	convoy.escala_auto = .63
	arte.era = 2
	root.title = "Zona Cero · Último Bastión · 80 contra 3.000"
	peloton.altura = 98.
	for opcion in opciones:
		if opcion.begins_with("--camara="):
			var indice := CAMARAS.find(opcion.trim_prefix("--camara="))
			if indice < 0 or indice == Plano.LIBRE:
				push_error("Usa --camara=panoramica, tactica o cinematica")
				quit(1)
				return
			modo = indice as Plano
	print("C205 Z12 | cámara ",CAMARAS[modo])
	registro.resize(Campo.N)
	escala = ZOOM
	centro = (CENTRO-ORIGEN)/ZOOM
	super()

func _preparar_entorno() -> void:
	convoy.iluminar(fondo)
	mundo.add_child(ambiente)
	mundo.move_child(ambiente,1)
	ambiente.draw.connect(_animar_era)
	guarnicion.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for capa in [vivos,restos]:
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
		print("C205 Z12 | paso ", final, " | bajas únicas ", unicos, " | cuerpos ", cuerpos,
			" | vivos ", s.aliados, " | pelotón ", s.bajas-a.total_apoyo(), " | apoyo ", a.propias)
		if unicos != 3000 or cuerpos != 3000 or s.salud.count(0)+s.aliados != 80:
			push_error("Recuento incoherente al finalizar el asedio.")
			quit(1)
	super()

func _suelo() -> void:
	# Calzada del fondo a y=32..93 %. Pies en [220,774] y cielo sobre el frente.
	fondo.draw_texture_rect(MAPA,Rect2(MAPA_MUNDO.position/ZOOM,MAPA_MUNDO.size/ZOOM),false)

func _animar_era() -> void:
	convoy.carroceria(ambiente,s)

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
	if e is InputEventKey and e.keycode >= KEY_1 and e.keycode <= KEY_4:
		if e.pressed and not e.echo and e.keycode <= KEY_3:
			modo = (e.keycode-KEY_1) as Plano
			_camara()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if general or estado != "jugar": return
		raton = root.get_final_transform().affine_inverse()*e.position
		var previo := mundo.to_local(raton)
		modo = Plano.LIBRE
		escala = clampf(escala*(1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1./1.15),ZOOM,2.2)
		centro = previo-(raton-CENTRO)/escala
		_camara()
		return
	super(e)

func _desplazar() -> void:
	var v := Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if not general and not v.is_zero_approx():
		modo = Plano.LIBRE
		centro += v.limit_length()*(13./escala)
	_camara()

func _reiniciar() -> void:
	if modo == Plano.LIBRE: modo = Plano.PANORAMICA
	super()

func _plano(paso: int) -> Vector3:
	# Posición de mundo y aumento. El reloj de la simulación permite pausar,
	# grabar y repetir el mismo movimiento a cualquier frecuencia de dibujo.
	var total := (CENTRO-ORIGEN)/ZOOM
	var panoramica := Vector3(total.x,total.y,ZOOM)
	if general or modo == Plano.PANORAMICA: return panoramica
	if modo == Plano.LIBRE: return Vector3(centro.x,centro.y,escala)
	if modo == Plano.TACTICA: return Vector3(606,672,.68)
	var t := paso/60.
	# De la camioneta al primer impacto, flanco norte, sur y balance del campo.
	var toma := Vector3(238,680,1.04).lerp(Vector3(665,657,1.09),smoothstep(.35,3.2,t))
	toma = toma.lerp(Vector3(624,340,1.36),smoothstep(3.55,7.3,t))
	toma = toma.lerp(Vector3(600,1040,1.18),smoothstep(7.5,13.7,t))
	toma = toma.lerp(Vector3(580,710,.77),smoothstep(14.2,17.4,t))
	return toma.lerp(panoramica,smoothstep(18.,21.5,t))

func _camara() -> void:
	var plano := _plano(s.paso)
	var zoom := plano.z
	var limites := Rect2(MAPA_MUNDO.position/ZOOM,MAPA_MUNDO.size/ZOOM)
	var foco := Vector2(plano.x,plano.y)
	foco = foco.clamp(limites.position+(CENTRO-VISTA.position)/zoom,limites.end-(VISTA.end-CENTRO)/zoom)
	if not general:
		centro = foco
		escala = zoom
	mundo.scale = Vector2.ONE*zoom
	mundo.position = CENTRO-foco*zoom

func _presentar() -> void:
	super()
	if ensayo and capturar and s.paso in [225,635]:
		var plano := "asedio" if s.paso == 225 else "detalle"
		RenderingServer.frame_post_draw.connect(_capturar.bind(plano),CONNECT_ONE_SHOT)

func _capturar(plano: String) -> void:
	var ruta := ProjectSettings.globalize_path("res://../capturas/bastion205/"+CAMARAS[modo])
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
		_texto(1118,824,"DEMOSTRACIÓN · 80 vs 3.000",22,ORO)
		_texto(1118,851,"CÁMARA  "+ROTULOS[modo],20,MENTA)
		_texto(1118,878,"CUERPOS EN EL SUELO  "+_numero(depositados),20,Color.WHITE)
	else:
		_texto(1118,824,"1/2/3  CÁMARA · "+ROTULOS[Plano.PANORAMICA if general else modo],20,MENTA)
		_texto(1118,851,"WASD  MOVER   RUEDA  ZOOM",20,Color.WHITE)
		_texto(1118,878,"ESPACIO  GENERAL   P  PAUSA   ESC",20,Color.WHITE)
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

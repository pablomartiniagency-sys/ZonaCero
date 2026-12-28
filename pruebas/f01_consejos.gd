extends SceneTree
## F01 · Ayuda de derrota de campaña extendida. Sin perfiles ni guardados.
## --headless --path juego --script ../pruebas/f01_consejos.gd
## Con pantalla se pueden obtener capturas añadiendo -- --capturas=C:/ruta
const Informe := preload("res://partida/informe.gd")
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const RESOLUCIONES := [Vector2i(800,450),Vector2i(1280,720)]
var fallos := 0
var pruebas := 0
var carpeta := ""

func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capturas="): carpeta = arg.trim_prefix("--capturas=")
	call_deferred("_ensayo")

func _comprobar(ok: bool, mensaje: String) -> void:
	pruebas += 1
	if ok: return
	fallos += 1
	push_error(mensaje)

func _ensayo() -> void:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	_comprobar(p.reclutar(), "Falta el Voluntario inicial")
	while p.en_marcha() and p.paso_actual() < 18000:
		p.avanzar()
		p.extraer_eventos()
	if not p.terminada() or p._parte.sellado or p._parte.caidos != 1:
		push_error("La prueba requiere una derrota con un único Voluntario en El Pinar")
		quit(1)
		return
	var inicial := p._parte.duplicate(true)
	var consejo := Informe.consejo_derrota(inicial)
	_comprobar("31 monedas" in consejo[0] and "segundo Voluntario" in consejo[0] and "Unidades" in consejo[1], "El primer refuerzo debe prevalecer aunque sobren puntos")
	_comprobar(p._parte == inicial, "La pista modificó el parte")
	var informe := Informe.new()
	informe.campana_unica = true
	informe.campana_extendida = true
	root.add_child(informe)
	root.content_scale_size = Vector2i(1600,900)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	for tam in RESOLUCIONES:
		root.size = tam
		await process_frame
		var escala := float(tam.x)/1600.0
		var tarjeta := Rect2(Informe.TARJETA_CONSEJO.position * escala, Informe.TARJETA_CONSEJO.size * escala)
		_comprobar(Rect2(Vector2.ZERO,Vector2(tam)).encloses(tarjeta), "Tarjeta fuera de la pantalla")
		_comprobar(tarjeta.position.y > 687*escala and tarjeta.end.y < 774*escala, "Solape con rótulo o botones")
		for zona in 12:
			for lider in [-1,0,45]:
				for libres in [0,1,12]:
					var caso := inicial.duplicate(true)
					caso.zona = zona
					caso.caidos = 2
					caso.libres = libres
					caso.lider = lider
					var lineas := Informe.consejo_derrota(caso)
					if zona == 3:
						_comprobar("Clases" in lineas[1] and "Equipo" in lineas[1] and "Obras" in lineas[1], "Piedralba debe orientar sobre el Campamento")
					elif libres > 0:
						_comprobar("Habilidades" in lineas[1], "Puntos sin usar")
					if lider == 0: _comprobar("armadura" in lineas[0], "Faltó protección para resistir")
					if lider > 0: _comprobar("daño" in lineas[0], "Faltó daño al líder")
					_legibilidad(lineas, escala)
		_legibilidad(consejo, escala)
		await _mostrar(informe, inicial, tam)
		var piedra := inicial.duplicate(true)
		piedra.zona = 3
		await _mostrar(informe, piedra, tam)
		print("F01 consejos · ", tam, " · ", fallos, " fallos")
	informe.queue_free()
	print("F01 consejos · ", pruebas, " comprobaciones · ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)

func _legibilidad(lineas: PackedStringArray, escala: float) -> void:
	var px := roundi(Informe.TAM_CONSEJO * escala)
	_comprobar(px >= 13 and lineas.size() == 2, "Altura de lectura o cantidad de líneas")
	for linea in lineas:
		var ancho := Informe.TEXTO.get_string_size(linea,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		_comprobar(ancho > 0 and ancho <= Informe.ANCHO_CONSEJO * escala, "Pista demasiado ancha a %d px · %s" % [px,linea])

func _mostrar(informe: Informe, parte: Dictionary, tam: Vector2i) -> void:
	informe.reiniciar()
	informe.actualizar(parte, 100., false, true, false)
	await process_frame
	_comprobar(informe.visible and informe.listo and informe.get_node("Principal").visible, "Informe sin completar")
	if carpeta.is_empty(): return
	if DisplayServer.get_name() == "headless":
		_comprobar(false,"Las capturas requieren una pantalla")
		return
	await RenderingServer.frame_post_draw
	var foto := root.get_texture().get_image()
	_comprobar(foto.get_size() == tam, "Resolución inesperada de la captura")
	var nombre := "consejo-z%d-%d.png" % [parte.get("zona",0)+1,tam.x]
	_comprobar(foto.save_png(carpeta.path_join(nombre)) == OK, "No se pudo guardar " + nombre)

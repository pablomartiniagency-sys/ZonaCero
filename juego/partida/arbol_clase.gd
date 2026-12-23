extends "res://partida/constelacion.gd"
## Las seis clases comparten mapa, controles y rutas de maestría.
signal aprender_clase(clase: String, id: String)

const Habilidades := preload("res://datos/habilidades_clases.gd")
const Defensor := preload("res://vista/defensor_evo.gd")
const Equipo := preload("res://datos/equipo.gd")
const Art := preload("res://datos/manifiesto_arte.gd")
const ICONOS := preload("res://arte/iconos/habilidades_clases_iconos.png")
const RETRATOS := preload("res://arte/equipo.png")

var clase := ""
var arbol := {}

func _ready() -> void:
	super()
	name = "ArbolClase"
	raiz.name = "Atributos"
	descripcion.position = Vector2(1056, 480)
	descripcion.size = Vector2(344, 110)
	descripcion.add_theme_font_size_override("font_size", 22)
	aprender.connect(func(id: String): aprender_clase.emit(clase, id))
	hide()

func _nombre(id: String) -> String:
	return arbol.por_id[id].nombre

func _disponible(id: String) -> bool:
	return Habilidades.disponible(clase, id, s.talentos)

func _origenes(id: String) -> Array:
	var req: Array = arbol.por_id[id].req
	return [""] if req.is_empty() else req

func _elegir(i: int) -> void:
	elegido = orden[i]
	if elegido != orden[24] and elegido not in s.talentos:
		if objetivo.is_empty() or elegido not in Habilidades.ruta_hasta(clase, objetivo, s.talentos):
			objetivo = elegido
	actualizar(s)

func configurar(nueva_clase: String, estado: Dictionary) -> void:
	if clase != nueva_clase:
		clase = nueva_clase
		arbol = Habilidades.ARBOLES[clase]
		orden = arbol.nodos.map(func(n): return n.id)
		raiz.accessibility_name = "Ver atributos de " + arbol.titulo
		for i in nodos.size():
			var n: Dictionary = arbol.nodos[i]
			nodos[i].name = n.id
			nodos[i].accessibility_name = n.nombre
			nodos[i].tooltip_text = "%s · %s" % [n.nombre, n.desc]
		objetivo = ""
		elegido = ""
		s = {}
	# Cada árbol presenta sus nodos y su poder. La bolsa de puntos es del pelotón.
	var ficha := estado.duplicate()
	ficha.talentos = estado.talentos_clases.get(clase, [])
	ficha.poder = ficha.talentos.size() - int(orden[24] in ficha.talentos)
	actualizar(ficha)

func actualizar(estado: Dictionary) -> void:
	var cambio: bool = s.is_empty() or s.paso != estado.paso or s.talentos.size() > estado.talentos.size()
	if objetivo in estado.talentos or (not s.is_empty() and s.paso > estado.paso):
		objetivo = ""
	s = estado
	devolver.visible = s.get("reversible_clase", "") == clase
	guia = Habilidades.recomendar(clase, s.talentos)
	if objetivo != "" and guia != orden[24]:
		guia = Habilidades.ruta_hasta(clase, objetivo, s.talentos).front()
	if cambio:
		elegido = guia
	if elegido == "voluntario":
		_ver_atributos()
		return
	camino = Habilidades.ruta_hasta(clase, elegido, s.talentos)
	vista = s.talentos.duplicate()
	if elegido not in vista:
		vista.append(elegido)
	_previa = elegido == orden[24]
	descripcion.text = arbol.por_id[elegido].desc
	descripcion.show()
	aceptar.disabled = true
	if elegido in s.talentos:
		aceptar.text = "Aspecto equipado" if _previa else "Aprendida"
	elif s.estado != "en_curso":
		aceptar.text = "Recluta para empezar"
	elif not _disponible(elegido):
		aceptar.text = "Faltan maestrías" if _previa else "Ruta bloqueada"
	elif _previa:
		aceptar.disabled = false
		aceptar.text = "Equipar %s · Gratis" % arbol.evolucion_nombre
	elif s.puntos <= 0:
		aceptar.text = "Sin puntos"
	else:
		aceptar.disabled = false
		aceptar.text = "Aprender   ·   1 punto"
	queue_redraw()

func _simbolo(i: int, p: Vector2, trazo: Color) -> void:
	var tam := 24.0 if i < 24 and i % 2 == 0 else 40.0
	var celda := Art.rect_hab_clase(Habilidades.CLASES.find(clase), Habilidades.icono(i))
	var tinta := Color.WHITE if orden[i] in s.talentos or _disponible(orden[i]) else trazo.lightened(0.2)
	draw_texture_rect_region(ICONOS, Rect2(p - Vector2.ONE * tam / 2, Vector2.ONE * tam), celda, tinta)

func _retrato(_activa: bool) -> void:
	var indice := Equipo.CLASES.find(clase)
	var origen := Art.rect_celda(RETRATOS, indice % 3, indice / 3, 3, 2)
	draw_texture_rect_region(RETRATOS, Rect2(556,404,68,68), origen)

func _mostrar_equipo(pie: Vector2, talentos: Array) -> void:
	var equipo: Dictionary = s.equipo_visual[clase]
	var vehiculo := Defensor.resolver_vehiculo(clase, equipo, talentos)
	if orden[24] in talentos:
		var centro := Vector2(pie.x, 385.)
		draw_circle(centro, 63., Color("ffbf531f"))
		draw_arc(centro, 62., 0., TAU, 48, Color("ffbf537a"), 2.)
		Defensor.insignia_dominio(self, Vector2(pie.x + 47, 337), 12., tiempo, reducido)
	if not vehiculo.is_empty():
		Defensor.dibujar_vehiculo(self, vehiculo, pie, 59, 2., tiempo, 2., -1., Color.WHITE, 0., reducido)
		return
	var etapa := Defensor.resolver_etapa(clase, equipo, [], talentos)
	var piezas := Defensor.complementos_activos(clase, equipo, [], talentos)
	var definitivo: bool = (orden[24] in talentos or equipo.definitivo) and not equipo.rama.is_empty()
	Defensor.dibujar(self, clase, etapa, pie, 119, piezas, 2., false, 1., tiempo, 2., -1.,
		Color.WHITE, 0., reducido, definitivo)

func _ficha() -> void:
	draw_rect(Rect2(1032,208,390,520),Color("142b40"))
	if elegido == "voluntario":
		var bonos := Habilidades.bonos_clase(clase, s.talentos)
		_texto("BONOS DE HABILIDADES", Vector2(1060,250), 21, ORO, 333, MONO)
		_texto(arbol.titulo, Vector2(1060,306), 50, PAPEL, 330, Carta.TITULO)
		_atributo(359, "Daño base", "+%d %%" % bonos.dano_pct)
		_atributo(405, "Intervalo", "−%d %%" % bonos.cadencia_pct)
		_atributo(451, "Perforación", "+%d" % bonos.perf)
		_atributo(497, "PV por recluta", "+%d" % bonos.vida)
		_atributo(543, "PV por tramo", "+%d" % bonos.muro_pv)
		_texto("Duran toda la expedición", Vector2(1060,616), 22, LUZ, 334)
		return
	var n: Dictionary = arbol.por_id[elegido]
	var activo: bool = elegido in s.talentos
	var color := _rama(n.indice)
	var titulo := "ASPECTO DEFINITIVO" if _previa else str(arbol.ramas[n.rama]).to_upper()
	if n.indice in Habilidades.MAESTRIAS:
		titulo = "MAESTRÍA · " + titulo
	draw_rect(Rect2(1032,208,390,5),color)
	_texto(titulo, Vector2(1060,250), 21, color, 335, MONO)
	_texto(n.nombre, Vector2(1060,302), 46, PAPEL, 335, Carta.TITULO)
	draw_rect(Rect2(1056,315,342,153), SOMBRA)
	if activo:
		_mostrar_equipo(Vector2(1214,452), s.talentos)
	else:
		_mostrar_equipo(Vector2(1119,452), s.talentos)
		_texto("→", Vector2(1206,399), 34, ORO, 40, Carta.TEXTO, true)
		_mostrar_equipo(Vector2(1300,452), vista)
	var pista := "Activa en esta expedición" if activo else "Ruta sugerida" if elegido == guia else "Disponible"
	if not activo and not _disponible(elegido):
		pista = "Domina dos ramas" if _previa else "Empieza por " + _nombre(camino.front())
	elif activo and guia not in s.talentos:
		pista = "Sigue con " + _nombre(guia)
	elif not _previa and not s.puntos and s.has("puntos_por_zona"):
		pista = "Siguiente zona   +%d puntos" % s.puntos_por_zona
	_texto(pista, Vector2(1056,617), 24, ORO, 342)

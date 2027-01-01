extends RefCounted
## Pestaña Ruta del prototipo C20.10. La selección de campaña principal no cambia.
const FIN_RUTA := preload("res://../pruebas/c20_reservas.gd").ZONAS_RUTA
const MAPAS := [
	["El Pinar","el_pinar"], ["Piedralba","piedralba"], ["Las Eras","las_eras"],
	["San Román","san_roman"], ["Valle Verde","valle_verde"], ["Puerto Viejo","puerto_viejo"],
	["Río Claro","rio_claro"], ["Santa Lucía","santa_lucia"], ["Costa Norte","costa_norte"],
	["Nueva Aurora","nueva_aurora"], ["Ciudad Central","ciudad_central"], ["Último Bastión","ultimo_bastion"]
]
const HITOS := {3:"Puesto avanzado",6:"Operaciones",9:"Mando",12:"Amanecer"}
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const CUERPO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const TINTA := Color("0d1921")
const PAPEL := Color("fff3dc")
const VERDE := Color("83e7b6")
const AZUL := Color("80d9ff")
const ORO := Color("ffbf54")
const GRIS := Color("bed0d6")
const ANCHO := 310
const ALTO := 146
const FOTO := 102

var listo := false
var _hilo := Thread.new()
var _miniaturas: Array[Texture2D] = []
var _panel: WeakRef
var _cerrado := false

func cerrar() -> void:
	# La ventana puede cerrarse justo al abrir Ruta por primera vez.
	_cerrado = true
	if _hilo.is_started(): _hilo.wait_to_finish()

func completo() -> bool:
	return listo and _miniaturas.size()==MAPAS.size() and not _miniaturas.has(null)

func preparar() -> void:
	if _cerrado or listo or _hilo.is_started(): return
	var rutas := PackedStringArray()
	for mapa in MAPAS:
		var archivo: String = mapa[1]+"_campo.png"
		var ruta := "res://arte/biblioteca/fondos/"+archivo
		if not FileAccess.file_exists(ruta):
			ruta = "res://../taller/lote_arte_nb/fondos_campo/"+archivo
		rutas.append(ProjectSettings.globalize_path(ruta))
	# Solo se conservan los horizontes, nunca las doce imágenes completas.
	if _hilo.start(_recortar.bind(rutas), Thread.PRIORITY_LOW) != OK:
		_recortar(rutas)

func _recortar(rutas: PackedStringArray) -> void:
	var recortes: Array[Image] = []
	for ruta in rutas:
		var imagen := Image.load_from_file(ruta)
		if imagen == null or imagen.is_empty():
			recortes.append(null)
			continue
		var alto := mini(imagen.get_height(), roundi(float(imagen.get_width())*FOTO/ANCHO))
		var parte := imagen.get_region(Rect2i(0,0,imagen.get_width(),alto))
		parte.resize(ANCHO*2,FOTO*2,Image.INTERPOLATE_BILINEAR)
		recortes.append(parte)
	_publicar.call_deferred(recortes)

func _publicar(recortes: Array[Image]) -> void:
	if _cerrado: return
	if _hilo.is_started(): _hilo.wait_to_finish()
	for recorte in recortes:
		_miniaturas.append(ImageTexture.create_from_image(recorte) if recorte != null else null)
	listo = true
	if _panel != null and _panel.get_ref() != null:
		_panel.get_ref().queue_redraw()

func dibujar(n: Node2D, cuenta, actual: int) -> void:
	if not listo:
		_panel = weakref(n)
		preparar()
	n.draw_rect(Rect2(0,66,1000,654),TINTA)
	for i in MAPAS.size():
		var pos := Vector2(23+(i%3)*322,83+int(i/3)*158)
		_tarjeta(n,pos,i+1,cuenta.liberadas,actual)

func _tarjeta(n: Node2D, p: Vector2, z: int, liberadas: int, actual: int) -> void:
	var futura := z > FIN_RUTA
	var libre := z <= liberadas and not futura
	var estado := "Futura" if futura else ("Liberada" if libre else ("Siguiente" if z==liberadas+1 else "Pendiente"))
	var color := GRIS if futura else (VERDE if libre else AZUL)
	var marco := Rect2(p,Vector2(ANCHO,ALTO))
	n.draw_rect(marco,Color("13252d") if futura else Color("1a303a"))
	if listo and _miniaturas[z-1] != null:
		var tinta := Color("a1b3c0") if futura else Color.WHITE
		n.draw_texture_rect(_miniaturas[z-1],Rect2(p,Vector2(ANCHO,FOTO)),false,tinta)
	else:
		var aviso := "Sin imagen" if listo else "Cargando paisaje…"
		n.draw_string(CUERPO,p+Vector2(0,57),aviso,HORIZONTAL_ALIGNMENT_CENTER,ANCHO,18,GRIS)
	if z == actual:
		_etiqueta(n,p+Vector2(8,8),"ACTUAL",ORO,false)
	if HITOS.has(z):
		_etiqueta(n,p+Vector2(ANCHO-8,8),HITOS[z],VERDE if libre else PAPEL,true)
	n.draw_string(MONO,p+Vector2(10,131),"%02d"%z,HORIZONTAL_ALIGNMENT_LEFT,28,20,ORO if z==actual else color)
	n.draw_string(TITULO,p+Vector2(44,134),MAPAS[z-1][0],HORIZONTAL_ALIGNMENT_LEFT,168,28,GRIS if futura else PAPEL)
	n.draw_string(CUERPO,p+Vector2(198,131),estado,HORIZONTAL_ALIGNMENT_RIGHT,100,18,color)
	n.draw_rect(marco,ORO if z==actual else (VERDE if libre else Color("3c5661")),false,3 if z==actual else 1)

func _etiqueta(n: Node2D, p: Vector2, texto: String, color: Color, derecha: bool) -> void:
	var ancho := ceilf(CUERPO.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+18
	if derecha: p.x -= ancho
	n.draw_rect(Rect2(p,Vector2(ancho,27)),Color("08151deb"))
	n.draw_string(CUERPO,p+Vector2(9,20),texto,HORIZONTAL_ALIGNMENT_LEFT,-1,18,color)

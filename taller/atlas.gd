extends RefCounted
## Las tres láminas tienen márgenes y separaciones diferentes.
const FUENTES = [
	preload("res://atlas/voluntario.png"),preload("res://atlas/exploradora.png"),
	preload("res://atlas/brechador.png"),preload("res://atlas/equipo.png")]
const HEROES = ["Voluntario","Exploradora","Brechador"]
const PIEZAS = ["Mira","Hombrera","Cartuchera","Rodilleras","Casco"]
const VARIANTES = ["Inicial","Tiro","Resistencia","Munición","Veterano","Definitivo"]
const ARCHIVOS = ["inicial","tiro","resistencia","municion","veterano","definitivo","mira","hombrera","cartuchera","rodillera","casco"]
const FINAL = ["Centinela","Lince","Muralla"]
const regiones := [
	[Rect2i(61,6,361,490),Rect2i(535,6,440,490),Rect2i(1032,6,372,490),Rect2i(60,517,412,493),Rect2i(534,517,438,493),Rect2i(976,507,528,503),Rect2i(42,128,242,129),Rect2i(346,86,235,207),Rect2i(651,100,221,188),Rect2i(963,86,194,217),Rect2i(1241,45,229,258)],
	[Rect2i(85,9,351,485),Rect2i(565,9,416,485),Rect2i(1098,9,353,485),Rect2i(65,520,387,486),Rect2i(541,520,441,486),Rect2i(1011,522,510,484),Rect2i(23,450,282,115),Rect2i(350,406,231,208),Rect2i(655,426,217,189),Rect2i(973,407,184,213),Rect2i(1238,371,266,274)],
	[Rect2i(79,16,381,481),Rect2i(591,17,390,480),Rect2i(1101,17,384,480),Rect2i(71,529,389,481),Rect2i(535,529,445,481),Rect2i(1038,525,460,486),Rect2i(52,767,213,161),Rect2i(331,727,258,229),Rect2i(651,744,218,210),Rect2i(963,733,193,222),Rect2i(1232,716,249,255)]
]
# Centro de las botas en la lámina original de cada combatiente.
const PIES := [[250,728,1238,247,728,1249],[246,728,1240,227,720,1248],[232,745,1257,230,719,1253]]
# Centro de anclaje y ancho de cada pieza, expresados en píxeles de la figura inicial.
const EQUIPO := [
	[[377,106,58],[208,145,85],[181,289,76],[168,366,51],[257,48,141],[327,364,48]],
	[[335,142,107],[195,145,69],[166,277,64],[161,365,45],[248,62,151],[323,358,43]],
	[[331,157,72],[140,137,114],[150,283,80],[139,380,60],[239,63,148],[304,376,59]]]
var imagenes: Array = []

func _init() -> void:
	for fuente in FUENTES: imagenes.append(fuente.get_image())

func figura(lienzo:CanvasItem,h:int,k:int,pie:Vector2,alto:float,accesorios:=0) -> void:
	var r:Rect2i=regiones[h][k]
	var escala:=alto/r.size.y
	var origen:=pie-Vector2(PIES[h][k]-r.position.x,r.size.y)*escala
	dibujar(lienzo,h,k,Rect2(origen,Vector2(r.size)*escala))
	if k!=0: return
	for j in 6:
		var i:=3 if j==5 else j
		if not accesorios & (1<<i): continue
		var ancla:Array=EQUIPO[h][j]
		var centro:=origen+(Vector2(ancla[0],ancla[1])-Vector2(r.position))*escala
		var dim:=Vector2(regiones[h][6+i].size)
		var tam:Vector2=dim*(escala*ancla[2]/dim.x)
		dibujar(lienzo,h,6+i,Rect2(centro-tam*.5,tam))

func dibujar(lienzo:CanvasItem,h:int,k:int,destino:Rect2) -> void:
	lienzo.draw_texture_rect_region(FUENTES[h if k<6 else 3],destino,regiones[h][k])

func exportar(ruta:String) -> bool:
	var datos: Dictionary={}
	for h in 3:
		var nombre:String=HEROES[h].to_lower()
		var carpeta:=ruta.path_join(nombre)
		if DirAccess.make_dir_recursive_absolute(carpeta)!=OK: return false
		datos[nombre]={}
		for k in 11:
			var r:Rect2i=regiones[h][k]
			var fuente:int=h if k<6 else 3
			var png:Image=imagenes[fuente].get_region(r)
			if not r.has_area() or png.is_empty(): return false
			var pieza:String=ARCHIVOS[k]
			print(nombre," ",pieza," ",r)
			if png.save_png(carpeta.path_join(pieza+".png"))!=OK: return false
			datos[nombre][pieza]={"atlas":nombre+".png" if k<6 else "equipo.png","rect":[r.position.x,r.position.y,r.size.x,r.size.y]}
	var f:=FileAccess.open(ruta.path_join("regiones.json"),FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(datos,"  "))
	return true

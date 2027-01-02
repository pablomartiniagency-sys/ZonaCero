extends RefCounted
## Dirección artística de la prueba F03. Ninguna era modifica el daño o la IA.
const Vfx := preload("res://vista/vfx_combate.gd")
const NOMBRES := ["REFUGIO","PUESTO AVANZADO","FORTALEZA","CENTRO DE MANDO"]
const ARMAS := ["Ametralladora improvisada","Ametralladora pesada","Minigun doble","Cañón electromagnético"]
const NUM := ["I","II","III","IV"]
const LUZ := [Color("ffb64f"),Color("deec83"),Color("ff6248"),Color("4effff")]
const METAL := [Color("a86539"),Color("727849"),Color("757886"),Color("c4d2ec")]
const SUELO := [Color("553625"),Color("3b4034"),Color("474750"),Color("22365b")]
const OSCURO := Color("101321")
const BANDERA := preload("res://arte/biblioteca/suministros/bandera.png")
const VALLA := preload("res://arte/biblioteca/pinar/alambrada.png")
const FAROL := preload("res://arte/biblioteca/pinar/farol.png")
const CAJA := preload("res://arte/biblioteca/pinar/caja.png")
const SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")
const OBJETOS := [
	preload("res://arte/biblioteca/pinar/troncos.png"),
	preload("res://arte/biblioteca/pinar/neumaticos.png"),
	preload("res://arte/biblioteca/pinar/barril.png"),
	preload("res://arte/biblioteca/pinar/generador.png")]
const MADERA := preload("res://arte/parapetos.png")
const CHAPA := preload("res://arte/parapeto_mando.png")
const ACERO := preload("res://arte/parapeto_operaciones.png")
const ANCLA := Vector2(-125,685)
var pivote_torre := ANCLA
var modelo_torre := -1
const CENTRO := Vector2(-302,555)
const TAM := [408.,445.,469.,504.]
# El pivote de cada arma está en el eje del afuste, en coordenadas del atlas.
const EJES := [Vector2(244,244),Vector2(980,239),Vector2(230,740),Vector2(976,743)]
const BOCAS := [Vector2(663,244),Vector2(1500,186),Vector2(685,677),Vector2(1518,744)]
const ESCALA := [.275,.317,.345,.406]
var era := 0
var fortines: ImageTexture
var torretas: ImageTexture
var peloton: ImageTexture
var halo := GradientTexture2D.new()

func cargar() -> bool:
	# Los PNG del prototipo quedan fuera de la importación de la campaña.
	fortines = _atlas("f03_fortines")
	torretas = _atlas("f03_torretas")
	# [PLACEHOLDER] F01 · Pelotón exclusivo de la prueba antigua. Ver ARTE_PENDIENTE.md.
	peloton = _atlas("f03_peloton")
	halo.width = 96
	halo.height = 96
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(.5,.5)
	halo.fill_to = Vector2(1.,.5)
	halo.gradient = Gradient.new()
	halo.gradient.offsets = PackedFloat32Array([0.,.26,.62,1.])
	halo.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.48),Color(1,1,1,.13),Color(1,1,1,0)])
	return fortines != null and torretas != null and peloton != null

func _atlas(nombre: String) -> ImageTexture:
	var ruta := (get_script().resource_path as String).get_base_dir().path_join("arte/"+nombre+".png")
	var img := Image.load_from_file(ProjectSettings.globalize_path(ruta))
	if img == null or img.is_empty(): return null
	return ImageTexture.create_from_image(img)

func _brillo(c: CanvasItem, p: Vector2, r: float, color: Color) -> void:
	c.draw_texture_rect(halo,Rect2(p-Vector2.ONE*r,Vector2.ONE*2.*r),false,color)

func _objeto(c: CanvasItem, tex: Texture2D, pie: Vector2, ancho: float) -> void:
	var tam := tex.get_size()*(ancho/tex.get_width())
	c.draw_texture_rect(tex,Rect2(pie-Vector2(tam.x*.5,tam.y),tam),false)

func suelo(c: CanvasItem, grava: Texture2D, nivel: int) -> void:
	var anterior := era
	era = nivel
	var semilla := RandomNumberGenerator.new()
	semilla.seed = 7134
	var luz: Color = LUZ[era]
	var metal: Color = METAL[era]
	var base: Color = SUELO[era]
	var recinto := Rect2(-690,-22,1220,1470)
	c.draw_rect(recinto,base.darkened(.56))
	# Suelo irregular de tablones, trinchera de campaña, losas de hormigón o
	# módulos de la plataforma de mando. Se graba una sola vez por era.
	if era == 0:
		for j in 59:
			var x := -860.+semilla.randf_range(-80,0)
			while x < 516.:
				var p := Vector2(x,-22.+j*25.)
				var w := minf(516.-x,semilla.randf_range(145.,348.))
				c.draw_rect(Rect2(p,Vector2(w-2.,23.)),base.lightened(semilla.randf()*.12))
				c.draw_rect(Rect2(p,Vector2(w-2.,2.)),Color("daa9665e"))
				c.draw_rect(Rect2(p+Vector2(8,10),Vector2(3,3)),Color("110e12"))
				c.draw_rect(Rect2(p+Vector2(17,14),Vector2(w*.59,1)),Color("2115127f"))
				x += w
	else:
		var ancho := [0,102,152,138][era] as int
		for i in range(-8,5):
			for j in range(-1,15):
				var p := Vector2(511+(i-4)*ancho,j*107)
				var rect := Rect2(p,Vector2(ancho-3,104))
				c.draw_rect(rect,base.lightened(semilla.randf()*.053))
				c.draw_line(p,p+Vector2(ancho-3,0),Color(metal,.47),3.)
				if era == 1:
					for k in 6:
						c.draw_rect(Rect2(p+Vector2(8+k*15,4),Vector2(3,96)),Color("181d2160"))
				elif era == 2:
					for x in [9,ancho-13]:
						for y in [10,92]: c.draw_circle(p+Vector2(x,y),2.6,Color("28252b"))
				else:
					c.draw_rect(rect.grow(-6),Color("405174"),false,2.)
					c.draw_line(p+Vector2(10,9),p+Vector2(38,9),Color(luz,.53),3.)
					c.draw_line(p+Vector2(ancho-29,99),p+Vector2(ancho-9,79),Color("a5bedd"),4.)
	c.draw_texture_rect(grava,recinto,false,Color("130f1b58"))
	c.draw_rect(Rect2(-700,-12,705,1444),Color("09081749"))
	# Frentes elevados con travesaños, luces de posición y balizas.
	for x in [-614,503]:
		c.draw_rect(Rect2(x,0,31,1420),OSCURO)
		c.draw_rect(Rect2(x,0,5,1420),metal)
		c.draw_rect(Rect2(x+26,0,6,1420),metal.darkened(.33))
		for y in range(0,1412,28):
			if era == 0:
				c.draw_rect(Rect2(x+6,y,19,25),metal.darkened(.21))
				c.draw_circle(Vector2(x+16,y+11),3.,OSCURO)
			elif era == 3:
				c.draw_rect(Rect2(x+12,y,7,23),luz)
			else:
				c.draw_line(Vector2(x+7,y+3),Vector2(x+24,y+18),Color("daac54") if era==1 else Color("b13528"),10.)
	for y in range(95,1420,256):
		var p := Vector2(515,y)
		if era == 0:
			_objeto(c,FAROL,p+Vector2(-7,27),57)
		else:
			c.draw_rect(Rect2(p-Vector2(18,34),Vector2(37,68)),OSCURO)
			c.draw_rect(Rect2(p-Vector2(15,31),Vector2(30,62)),metal)
			for k in [-18,0,18]:
				c.draw_rect(Rect2(p+Vector2(-8,k-6),Vector2(21,12)),OSCURO)
				c.draw_rect(Rect2(p+Vector2(-3,k-4),Vector2(15,8)),luz)
		_brillo(c,p,85.,Color(luz,.38))
	for y in [603,940,1270]:
		var p := Vector2(-505,y)
		if era < 2:
			_objeto(c,CAJA,p+Vector2(-15,8),88)
			_objeto(c,OBJETOS[era],p+Vector2(63,26),115)
			_objeto(c,SACOS,p+Vector2(35,97),167)
		else:
			_generador(c,p+Vector2(34,37))
	_objeto(c,BANDERA,Vector2(-573,812),96)
	for x in [-385,-285,-185,-85]:
		if era < 2: _objeto(c,SACOS,Vector2(x,884),128)
		else: _bloque(c,Vector2(x,860))
	for i in 2:
		var p := CENTRO+Vector2(0,795*i)
		var lado: float = TAM[era] if i == 0 else TAM[era]*.79
		_brillo(c,p-Vector2(0,lado*.37),lado*.88,Color(luz,.26))
		c.draw_set_transform(p-Vector2(0,16),0.,Vector2(1,.16))
		c.draw_circle(Vector2.ZERO,lado*.54,Color("090e1a79"))
		c.draw_set_transform_matrix(Transform2D.IDENTITY)
		c.draw_rect(Rect2(p-Vector2(lado*.49,30),Vector2(lado*.98,30)),OSCURO)
		c.draw_rect(Rect2(p-Vector2(lado*.49,9),Vector2(lado*.98,5)),metal.darkened(.4))
	if era == 1:
		for x in [-395,-289,-111]: _objeto(c,VALLA,Vector2(x,585),108)
	if era >= 2:
		for k in 3:
			var puntos := PackedVector2Array([Vector2(-412+k*13,546),Vector2(-412+k*13,640),
				Vector2(-335+k*13,709),Vector2(-196,709)])
			c.draw_polyline(puntos,OSCURO,12.)
			c.draw_polyline(puntos,metal.darkened(.4),6.)
			c.draw_polyline(puntos,Color(luz,.88),2.)
		for x in [-526,-76]:
			var p := Vector2(x,304)
			var tela := Color("942029") if era == 2 else Color("123e9a")
			c.draw_colored_polygon(PackedVector2Array([p,p+Vector2(39,0),p+Vector2(39,154),p+Vector2(20,178),p+Vector2(0,154)]),tela)
			c.draw_rect(Rect2(p-Vector2(4,4),Vector2(47,10)),Color("e5b16b"))
			for j in [17,35,102,120]:
				c.draw_polyline(PackedVector2Array([p+Vector2(4,j),p+Vector2(19,j+14),p+Vector2(35,j)]),Color("f8c46b"),4.)
			c.draw_line(p+Vector2(19,63),p+Vector2(19,95),Color("f8c46b"),5.)
			c.draw_line(p+Vector2(8,76),p+Vector2(30,76),Color("f8c46b"),5.)
	var radio := 86.+era*16.
	c.draw_circle(ANCLA+Vector2(0,17),radio+10,OSCURO)
	c.draw_circle(ANCLA,radio+5,metal.darkened(.15))
	c.draw_circle(ANCLA,radio,OSCURO)
	c.draw_circle(ANCLA,radio-12,base)
	for j in 18:
		c.draw_arc(ANCLA,radio-6.,j*TAU/18.,j*TAU/18.+.22,5,luz,5.)
	era = anterior

func _bloque(c: CanvasItem,p: Vector2) -> void:
	c.draw_rect(Rect2(p-Vector2(47,32),Vector2(95,68)),OSCURO)
	c.draw_rect(Rect2(p-Vector2(44,29),Vector2(89,52)),METAL[era])
	c.draw_rect(Rect2(p-Vector2(44,13),Vector2(89,36)),SUELO[era])
	c.draw_rect(Rect2(p-Vector2(31,8),Vector2(62,11)),OSCURO)
	c.draw_rect(Rect2(p-Vector2(25,6),Vector2(50,5)),LUZ[era])

func _generador(c: CanvasItem,p: Vector2) -> void:
	_bloque(c,p)
	for j in range(4):
		c.draw_rect(Rect2(p+Vector2(-38,-40-j*12),Vector2(76,11)),OSCURO)
		c.draw_rect(Rect2(p+Vector2(-32,-37-j*12),Vector2(64,5)),LUZ[era])
	_brillo(c,p-Vector2(0,62),100,Color(LUZ[era],.44))

func parapetos(c: CanvasItem, s: RefCounted) -> void:
	var destino := era
	era = _nivel(567.)
	var luz: Color = LUZ[era]
	for j in s.muro.size():
		var p: Vector2 = s.estacas[j]
		var hp: int = s.muro[j]
		var estado := 3 if hp == 0 else (155-hp)/52
		var tex: Texture2D = [MADERA,CHAPA,CHAPA,ACERO][era]
		var celda := tex.get_size()/Vector2(3 if era == 0 else 2,2)
		var origen := Vector2(estado%2,estado/2)*celda
		if era == 0: origen = Vector2(1 if hp > 0 else 2,0 if estado == 0 else 1)*celda
		var tam := Vector2(96+era*3,72+era*4)
		var tinte: Color = [Color.WHITE,Color("d9e8af"),Color.WHITE,Color("a7dbff")][era]
		c.draw_texture_rect_region(tex,Rect2(p-Vector2(tam.x*.5,tam.y*.72),tam),Rect2(origen,celda),tinte)
		if era < 2 or hp <= 0: continue
		if era == 2:
			for x in [-42,37]:
				c.draw_rect(Rect2(p+Vector2(x,-33),Vector2(9,43)),Color("a3292b"))
			c.draw_rect(Rect2(p+Vector2(-24,-27),Vector2(48,6)),OSCURO)
			c.draw_rect(Rect2(p+Vector2(-20,-26),Vector2(40,3)),luz)
		else:
			var q := p+Vector2(46,-17)
			c.draw_rect(Rect2(q-Vector2(5,34),Vector2(11,74)),Color("b6d2fb"))
			c.draw_rect(Rect2(q-Vector2(2,34),Vector2(5,74)),luz)
			if j > 0 and s.muro[j-1] > 0:
				var previo: Vector2 = s.estacas[j-1]+Vector2(46,-17)
				c.draw_line(previo,q,Color(luz,.18),16.)
				c.draw_line(previo,q,Color(luz,.85),2.)
			_brillo(c,q,54.,Color(luz,.45))
	era = destino

func ambiente(c: CanvasItem, paso: int) -> void:
	var t := paso/60.
	var luz: Color = LUZ[era]
	var lado: float = TAM[era]
	var origen := CENTRO-Vector2(.5,1.)*lado
	match era:
		0:
			for p in [Vector2(-366,726),Vector2(-63,536)]:
				_brillo(c,p,117.+8.*sin(t*12.),Color("ff722569"))
				for j in 10:
					var f := fmod(t*1.3+.32*j,1.)
					var q: Vector2 = p+Vector2(12.*sin(t*6.+j)-f*11.,-56.*f)
					c.draw_circle(q,13.*(1.-f)+1.,Color("ff7b26") if f>.42 else Color("ffce56"))
				_objeto(c,OBJETOS[2],p+Vector2(0,51),64)
			for j in 30:
				var u := fmod(t*.38+j*.137,1.)
				var p := Vector2(-366 if j%2 else -63,726 if j%2 else 536)
				c.draw_circle(p+Vector2(-u*53.+sin(j+t*3.)*19.,-u*155.),2.,Color(luz,1.-u))
		1:
			for j in 2:
				var p := origen+Vector2(.193+j*.258,.145)*lado
				var v := Vector2(720.,225.+sin(t*1.12+j*2.)*188.)
				c.draw_polygon(PackedVector2Array([p,p+v-Vector2(0,93),p+v+Vector2(0,93)]),
					PackedColorArray([Color("fff0b879"),Color("fff2cc00"),Color("fff2cc00")]))
				_brillo(c,p,62.,Color("ffedacaa"))
			_brillo(c,origen+Vector2(.7,.117)*lado,27.,Color(1.,.04,.02,.6+.4*sin(5.*t)))
		2:
			for j in 2:
				var p := origen+Vector2(.258+.52*j,.476)*lado
				_brillo(c,p,69.,Color(1.,.08,.04,.5+.28*sin(6.*t)))
				for k in 8:
					var u := fmod(.27*t+.118*k,1.)
					var q := origen+Vector2(.21+j*.53,.31)*lado+Vector2(-34.*u+7.*sin(k+t),-153.*u)
					c.draw_circle(q,8.+u*31.,Color(.13,.11,.14,.24*(1.-u)))
		3:
			var nucleo := origen+Vector2(.39,.381)*lado
			_brillo(c,nucleo,98.+sin(5.*t)*18.,Color("32eaff78"))
			for j in 3:
				var lado_rayo := Vector2([-.22,.34,.51][j],.13+j*.04)*lado
				var p := nucleo
				for k in range(1,12):
					var q := nucleo+lado_rayo*(k/11.)+Vector2(0,9.*sin(k*48.+j+floor(t*14.)))
					c.draw_line(p,q,Color(luz,.24),5.)
					c.draw_line(p,q,Color("a8ffffcb"),1.4)
					p = q
			c.draw_arc(ANCLA,146.,t*1.9,t*1.9+PI*1.4,48,luz,3.)
			for j in 30:
				var u := fmod(t*.43+j*.37,1.)
				c.draw_rect(Rect2(Vector2(-555+j*18.,640.-u*470.),Vector2(3,10)),Color(luz,.7*(1.-u)))

func torreta(c: CanvasItem,a: RefCounted) -> void:
	var destino := era
	era = modelo_torre if modelo_torre >= 0 else _nivel(pivote_torre.x)
	var abrir := smoothstep(0.,355.,absf(barrido-pivote_torre.x))
	var activo: bool = a.paso-a.rafaga < 3
	var meta: Vector2 = a.destino if activo else a.objetivo
	var angulo := clampf((meta-pivote_torre).angle(),-1.42,1.42)
	var escala: float = ESCALA[era]
	var eje: Vector2 = EJES[era]
	var src := Rect2(Vector2(752*(era%2),483*(era/2)),Vector2(752+32*(era%2),483+57*(era/2)))
	var local := Rect2((src.position-eje)*escala,src.size*escala)
	var retroceso: float = (8.-(a.paso-a.rafaga)*2.) if activo else 0.
	var pivote := pivote_torre-Vector2(retroceso,0).rotated(angulo)
	c.draw_set_transform(pivote+Vector2(0,11),angulo,Vector2.ONE)
	# El cañón se recoge detrás de la carcasa y vuelve a salir en dos fases.
	var union := (200. if era != 3 else 159.)*escala
	var recorrido := (local.end.x-union)*.76*(1.-abrir)
	if recorrido < .1:
		c.draw_texture_rect_region(torretas,local,src,Color("080914ab"))
		c.draw_set_transform(pivote,angulo,Vector2.ONE)
		c.draw_texture_rect_region(torretas,local,src)
	else:
		c.draw_set_transform(pivote,angulo,Vector2.ONE)
		var ancho := union-local.position.x
		var corte := ancho/escala
		c.draw_texture_rect_region(torretas,Rect2(union-recorrido,local.position.y,local.size.x-ancho,local.size.y),
			Rect2(src.position.x+corte,src.position.y,src.size.x-corte,src.size.y))
		c.draw_texture_rect_region(torretas,Rect2(local.position,Vector2(ancho,local.size.y)),
			Rect2(src.position,Vector2(corte,src.size.y)))
		_brillo(c,Vector2.ZERO,143.,Color(LUZ[destino],1.-abrir))
	var extremo: Vector2 = (BOCAS[era]-eje)*escala
	extremo.x -= recorrido
	if a.usos[0]%2 == 0: extremo.y *= -1.
	var color: Color = [Color("ffae46"),Color("ffdf8d"),Color("ff633d"),Color("49edff")][era]
	if activo:
		_brillo(c,extremo,68.+era*8,Color(color,.8))
		if era < 3: Vfx.fogonazo(c,extremo,3,73.+era*12.)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	var riel := era == 3
	era = destino
	if a.enfriando: _brillo(c,pivote,96.,Color("ff321c77"))
	if not activo: return
	var boca := pivote+extremo.rotated(angulo)
	var blanco: Vector2 = a.destino
	c.draw_line(boca,blanco,Color(color,.4),6.+era*2.)
	c.draw_line(boca,blanco,Color.WHITE if riel else Color("fff3c8"),2.1+era*.5)
	_brillo(c,blanco,55.,color)
	if riel:
		var v := (blanco-boca).normalized().orthogonal()
		var p := boca
		for i in range(1,29):
			var q := boca.lerp(blanco,i/28.)+v*9.*sin(i*1.7+a.paso)
			c.draw_line(p,q,color,2.)
			p = q

# El cambio de era recorre el terreno de oeste a este. No se toca el reloj
# del combate ni se reconstruye el estado de los defensores o la muralla.
const DURACION := 108
const TERRENO := Rect2(-700,-32,1280,1504)
const FILAS := [0,255,515,772,1024]
const PIES := [247,509,762,1015]
const X_PIE := [112,342,580,841,1094,1389]
const X_BOCAS := [227,474,749,1008,1272,1518]
const Y_BOCAS := [[55,70,62,76,71,79],[314,329,326,337,331,338],
	[573,593,590,597,595,599],[832,851,846,855,856,862]]
var previa := 0
var inicio := -DURACION
var avance := 1.
var barrido := 800.
var ultimo_golpe := PackedInt32Array()
var integridad := PackedInt32Array()
var perdida := 0
var roturas := 0
var ultima_rotura := -200
var plataformas: Array[SubViewport] = []

# Cada plano se rasteriza una vez. Los cambios solo componen dos regiones
# contiguas. Ninguna fase vuelve a dibujar los remaches o las tablas.
func preparar(raiz: Window, grava: Texture2D) -> void:
	for i in 4:
		var plano := SubViewport.new()
		plano.size = Vector2i(TERRENO.size)
		plano.transparent_bg = true
		plano.disable_3d = true
		plano.render_target_update_mode = SubViewport.UPDATE_ONCE
		var capa := Node2D.new()
		capa.position = -TERRENO.position
		capa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		capa.draw.connect(suelo.bind(capa,grava,i))
		plano.add_child(capa)
		raiz.add_child(plano)
		plataformas.append(plano)

func reiniciar(muro: PackedInt32Array) -> void:
	integridad = muro.duplicate()
	ultimo_golpe.resize(muro.size())
	ultimo_golpe.fill(-200)
	perdida = 0
	roturas = 0
	ultima_rotura = -200
	cambiar(era,0,false)

func cambiar(n: int,paso: int,animar: bool) -> void:
	if animar and n == era: return
	if avance >= .5: previa = era
	era = n
	inicio = paso if animar and previa != era else paso-DURACION
	_fase(paso)

func _fase(paso: int) -> void:
	avance = clampf((paso-inicio)/float(DURACION),0.,1.)
	barrido = lerpf(-720.,780.,smoothstep(.06,.98,avance))

func actualizar(s: RefCounted) -> void:
	_fase(s.paso)
	for j in integridad.size():
		var hp: int = s.muro[j]
		if hp >= integridad[j]: continue
		perdida += integridad[j]-hp
		integridad[j] = hp
		ultimo_golpe[j] = s.paso
		if hp == 0:
			roturas += 1
			ultima_rotura = s.paso

func _nivel(x: float) -> int:
	return era if x <= barrido else previa

func _franja(c: CanvasItem, n: int, x: float, ancho: float) -> void:
	if ancho <= 0.: return
	var r := Rect2(x,0,ancho,TERRENO.size.y)
	c.draw_texture_rect_region(plataformas[n].get_texture(),Rect2(TERRENO.position+r.position,r.size),r)

func plataforma(c: CanvasItem, paso: int, vista: Rect2) -> void:
	var borde := clampf(roundf(barrido-TERRENO.position.x),0.,TERRENO.size.x)
	_franja(c,era,0.,borde)
	_franja(c,previa,borde,TERRENO.size.x-borde)
	for i in 2:
		var pie := CENTRO+Vector2(0,795*i)
		if not vista.intersects(Rect2(pie-Vector2(300,560),Vector2(600,680))): continue
		var fase := smoothstep(.08,.72,avance)
		var lado: float = TAM[era]*(1. if i == 0 else .79)
		var h := roundf(510.*fase)
		if fase < 1.:
			var viejo: float = TAM[previa]*(1. if i == 0 else .79)
			_edificio(c,pie,previa,viejo,h,viejo)
		_edificio(c,pie,era,lado,0.,minf(h,lado))
		if fase > 0. and fase < 1.:
			_obra(c,pie,h,lado,paso)
		if perdida >= 120: _averia(c,pie,lado,paso,i)
	if avance < 1.:
		var luz: Color = LUZ[era]
		c.draw_rect(Rect2(barrido-18,0,22,1420),Color(luz,.18))
		c.draw_rect(Rect2(barrido-2,0,4,1420),Color(luz,.86))
	# Los focos y el reactor se encienden al terminar la construcción.
	if avance > .67 or avance < .10:
		var actual := era
		if avance < .10: era = previa
		ambiente(c,paso)
		era = actual

func _edificio(c: CanvasItem,pie: Vector2,n: int,lado: float,desde: float,hasta: float) -> void:
	if hasta <= desde: return
	var tam := Vector2(lado,hasta-desde)
	var origen := Vector2(n%2,n/2)*627.+Vector2(0,627.*(1.-hasta/lado))
	c.draw_texture_rect_region(fortines,Rect2(pie-Vector2(lado*.5,hasta),tam),
		Rect2(origen,tam*(627./lado)))

func _obra(c: CanvasItem,pie: Vector2,h: float,lado: float,paso: int) -> void:
	var luz: Color = LUZ[era]
	var barra := pie-Vector2(0,h)
	var ancho := lado*.52
	for signo in [-1,1]:
		var ancla := pie+Vector2(ancho*signo,0)
		var extremo := ancla-Vector2(0,h)
		c.draw_line(ancla,extremo,OSCURO,13.)
		c.draw_line(ancla,extremo,METAL[era],7.)
		for j in range(0,int(h),44):
			c.draw_rect(Rect2(ancla.x-7,ancla.y-j,14,5),luz)
	c.draw_line(barra-Vector2(ancho,0),barra+Vector2(ancho,0),OSCURO,17.)
	c.draw_line(barra-Vector2(ancho,0),barra+Vector2(ancho,0),luz,7.)
	c.draw_line(barra-Vector2(ancho,0),barra+Vector2(ancho,0),Color.WHITE,2.)
	for j in 6:
		var foco := barra+Vector2(ancho*(j/2.5-1.),0.)
		_brillo(c,foco,73.,Color(luz,.84))
		_chispas(c,foco,paso+j*3,luz,6)

func _chispas(c: CanvasItem, p: Vector2, edad: int, luz: Color, n: int) -> void:
	for j in n:
		var u := ((edad+7*j)%22)/22.
		var v := Vector2(59.*sin(j*3.4),-48.-j*4.)
		var q := p+v*u+Vector2(0,136.*u*u)
		c.draw_line(q,q+Vector2(v.x,v.y+272.*u)*.06,Color(luz,1.-u),2.6)

func _averia(c: CanvasItem,pie: Vector2,lado: float,paso: int,i: int) -> void:
	# Los umbrales dependen de puntos de muro perdidos. Las aberturas
	# iniciales no cuentan como bajas ni encienden las alarmas.
	var p := pie-Vector2(lado*.30,lado*.24)
	if i == 1: p.x += lado*.59
	_cicatriz(c,p,1.35)
	if perdida >= 290: _incendio(c,p,paso,.84)
	if roturas == 0: return
	var q := pie+Vector2(lado*.19,-lado*.38)
	_cicatriz(c,q,1.)
	if roturas >= 2: _incendio(c,q,paso,.6)
	for signo in [-1,1]:
		var foco := pie+Vector2(signo*lado*.31,-lado*.07)
		_brillo(c,foco,75.,Color(1.,.04,.02,.58+.38*sin(paso*.19)))
		c.draw_rect(Rect2(foco-Vector2(7,4),Vector2(14,8)),Color("ff4121"))

func _cicatriz(c: CanvasItem,p: Vector2,k: float) -> void:
	c.draw_circle(p,12.*k,Color("1b0e13da"))
	c.draw_circle(p,7.*k,Color("0c0d12"))
	for i in 5:
		var v := Vector2.RIGHT.rotated(i*1.28+.3)*k
		var q := p+v*16.+v.orthogonal()*6.
		c.draw_line(p,q,Color("160e16"),4.*k)
		c.draw_line(q,p+v*32.,Color("160e16"),2.*k)

func _incendio(c: CanvasItem,p: Vector2,paso: int,k: float) -> void:
	for i in 5:
		var u := ((paso+19*i)%94)/94.
		var q := p+Vector2(-28.*u+10.*sin(i+u*5.),-32.-116.*u)*k
		c.draw_circle(q,k*(10.+23.*u),Color(.06,.05,.07,.63*(1.-u)))
	_brillo(c,p,68.*k,Color("ff541b9c"))
	Vfx.llama_napalm(c,p+Vector2(0,6),paso/60.+p.y,92.*k)

# Cada columna conserva su clase y sus armas. Se separan las capas largas
# de las bocas de los fusiles vecinos sin deformar las siluetas.
const ARRIBA := [0,250,485,754,1013,1282,1536]
const ABAJO := [0,249,463,754,985,1282,1536]
const ESCALA_SOLDADO := [.307,.312,.326,.34]

func origen(p: Vector2,arma: int) -> Vector2:
	var n := _nivel(p.x)
	return p+Vector2(X_BOCAS[arma]-X_PIE[arma],Y_BOCAS[n][arma]-PIES[n])*ESCALA_SOLDADO[n]

func soldados(c: CanvasItem,s: RefCounted,vista: Rect2) -> void:
	var limite := vista.grow(104.)
	for d in s.puestos.size():
		var p: Vector2 = s.puestos[d]
		if not limite.has_point(p): continue
		var arma: int = s.ARMAS[d%10]
		var n := _nivel(p.x)
		var hp: int = s.salud[d]
		var k: float = ESCALA_SOLDADO[n]
		var edad: int = s.paso-s.ultimo[d]
		var golpe := maxf(0.,1.-edad*.13)
		var dx := absf(barrido-p.x)
		var pulso := maxf(0.,1.-dx/90.) if avance < 1. else 0.
		var tinte := Color(1.+pulso,1.+pulso,1.+pulso) if hp > 0 else Color("996660")
		c.draw_set_transform(p,0.,Vector2(1.,.26))
		c.draw_circle(Vector2.ZERO,32.,Color("080813a9"))
		if pulso > 0.: c.draw_arc(Vector2.ZERO,36.,0,TAU,20,LUZ[era],7.)
		c.draw_set_transform(p,1.52 if hp == 0 else -.067*golpe,Vector2.ONE*k)
		for j in 2:
			var limites: Array = ARRIBA if j == 0 else ABAJO
			var x: int = limites[arma]
			var corte: int = FILAS[n]+123
			var y: int = FILAS[n] if j == 0 else corte
			var tam := Vector2(limites[arma+1]-x,(corte if j == 0 else FILAS[n+1])-y)
			c.draw_texture_rect_region(peloton,Rect2(Vector2(x-X_PIE[arma],y-PIES[n]),tam),Rect2(Vector2(x,y),tam),tinte)
		c.draw_set_transform_matrix(Transform2D.IDENTITY)
		if hp <= 0: continue
		if pulso > 0.: _brillo(c,p-Vector2(0,39),62.,Color(LUZ[era],pulso*.68))
		if hp < 100:
			c.draw_rect(Rect2(p+Vector2(-19,3),Vector2(38,4)),OSCURO)
			c.draw_rect(Rect2(p+Vector2(-19,3),Vector2(.38*hp,4)),Color("81ead0") if hp>44 else Color("ff6953"))
		if golpe > .55:
			var boca := origen(p,arma)-Vector2(3.,2.)*golpe
			Vfx.fogonazo(c,boca,arma,50.*golpe)
			if n == 3: _brillo(c,boca,23.,LUZ[n])

func impactos(c: CanvasItem,s: RefCounted,vista: Rect2) -> void:
	var limite := vista.grow(155.)
	for i in integridad.size():
		var hp := integridad[i]
		var p: Vector2 = s.estacas[i]-Vector2(13,17)
		if hp == 155 or ultimo_golpe[i] < 0 or not limite.has_point(p): continue
		var edad: int = s.paso-ultimo_golpe[i]
		if edad < 14:
			_chispas(c,p,edad,Color("ffb055"),9)
			_brillo(c,p,64.,Color(1.,.41,.08,1.-edad/14.))
		if hp > 0:
			_cicatriz(c,p,.49 if hp > 86 else .77)
			if hp < 80: _incendio(c,p,s.paso,.71)
			c.draw_rect(Rect2(p-Vector2(26,35),Vector2(52,6)),OSCURO)
			c.draw_rect(Rect2(p-Vector2(25,34),Vector2(50.*hp/155.,4)),Color("ffb146") if hp > 80 else Color("ff3731"))
			continue
		if edad < 36:
			var u := edad/36.
			Vfx.explosion(c,p,u,148.,true)
			for j in 9:
				var q := p+Vector2(112.*cos(j*2.7)*u,170.*u*u-(146.+j*7.)*u)
				c.draw_line(q,q+Vector2(12.,5.).rotated(j+u*5.),METAL[era],6.)
		_incendio(c,p+Vector2(-16,31),s.paso,1.)
		var fin := p+Vector2(-30,19)
		c.draw_polyline(PackedVector2Array([p+Vector2(-62,-20),p+Vector2(-49,15),fin]),OSCURO,5.)
		if (s.paso+i)%49 < 13: _chispas(c,fin,s.paso,LUZ[era],5)

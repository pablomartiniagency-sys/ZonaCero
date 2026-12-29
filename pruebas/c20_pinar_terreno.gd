extends RefCounted
## El Pinar · claro del aserradero. Un píxel equivale a tres unidades del mundo.
## La semilla y el mapa son locales. El combate no comparte el generador de azar.
const TRONCOS := preload("res://arte/biblioteca/pinar/troncos.png")
const TOCON := preload("res://arte/biblioteca/pinar/tocon.png")
const PELIGRO := preload("res://arte/biblioteca/pinar/peligro.png")
const W := 640
const H := 360
const ORIGEN := Vector2(0,170)
const TIERRA := [Color("50423a"),Color("594a3e"),Color("615043"),Color("685847"),Color("705e4a")]
const MUSGO := [Color("2b3a36"),Color("354436"),Color("424d39"),Color("53583c"),Color("646040")]
const PINOS := [
	[Color("273b40"),Color("364d4a"),Color("4b6155"),Color("71816a")],
	[Color("182f32"),Color("223d37"),Color("344f3c"),Color("5b7147")],
	[Color("132129"),Color("18332c"),Color("2b4932"),Color("516538")],
	[Color("0d1921"),Color("142b29"),Color("214135"),Color("425e3b")],
]
var _azar := RandomNumberGenerator.new()
var _fondo: ImageTexture

var villa := preload("res://../pruebas/c203_villa.gd").new()

func dibujar(n: Node2D,zona:=1) -> void:
	if zona==2:
		villa.dibujar(n)
		return
	if not _fondo:
		_azar.seed = 30427
		var mapa := Image.create_empty(W,H,false,Image.FORMAT_RGB8)
		_claro(mapa)
		_bosque(mapa)
		_fondo = ImageTexture.create_from_image(mapa)
	n.draw_texture_rect(_fondo,Rect2(ORIGEN,Vector2(W,H)*3),false)
	# Objetos de la biblioteca de El Pinar, en los márgenes de la zona transitable.
	_objeto(n,TRONCOS,Vector2(795,459),114)
	_objeto(n,TOCON,Vector2(902,467),59)
	_objeto(n,PELIGRO,Vector2(1584,472),68)
	_objeto(n,TRONCOS,Vector2(1183,1063),96)

func _objeto(n: Node2D, tex: Texture2D, pie: Vector2, ancho: float) -> void:
	var tam := tex.get_size() * (ancho/tex.get_width())
	n.draw_set_transform(pie,0,Vector2(1,.18))
	n.draw_circle(Vector2.ZERO,ancho*.54,Color("10162194"))
	n.draw_set_transform_matrix(Transform2D.IDENTITY)
	n.draw_texture_rect(tex,Rect2(pie-Vector2(tam.x*.5,tam.y),tam),false,Color("c6c1a9"))

func _camino(x: int) -> float:
	return 179.0 + 10.0*sin(x*.023) - (x-360)*.046

func _claro(img: Image) -> void:
	var ruido := FastNoiseLite.new()
	ruido.seed = 7026
	ruido.frequency = .034
	ruido.fractal_octaves = 3
	for x in range(0,W):
		var centro := _camino(x)
		var ancho := 55.0 + 12.0*sin(.031*x+2.7)
		for y in range(H):
			var manchas := ruido.get_noise_2d(x,y*1.65)
			var grava := ruido.get_noise_2d(x*4.6,y*10.0)
			var d := absf(y-centro)
			var borde := d-ancho + manchas*48.0 + grava*13.0
			var tono := clampi(roundi(2.0+manchas*3.1+grava*1.6),0,4)
			var c: Color = MUSGO[tono] if borde > 0 else TIERRA[tono]
			if borde > -8 and borde < 9: c = c.lerp(Color("584e38"),.52)
			# Doble rodada gastada. La tierra cubre los tramos más antiguos.
			var surco := absf(d - 27.0 + manchas*4.0)
			if surco < 4 and grava > -.24: c = c.darkened(.13)
			elif surco < 5 and manchas > 0: c = c.lightened(.048)
			# Sombra azul del lindero. La luz cálida llega desde arriba a la izquierda.
			var sombra := smoothstep(77.,148.,absf(y-176.) + manchas*24.0)
			img.set_pixel(x,y,c.lerp(Color("152631"),sombra*.88))
	# Adoquines hundidos junto a las antiguas cunetas.
	for lado in [-1,1]:
		var x := 168
		while x < W-12:
			if _azar.randf() < .28: x += _azar.randi_range(10,38)
			var y := roundi(_camino(x)) + int(lado)*_azar.randi_range(42,49)
			var ancho := _azar.randi_range(4,11)
			_roca(img,x,y,ancho,Color("605b4f"))
			x += ancho + _azar.randi_range(1,3)
	# Agujas, grava, hierba y brotes secos en manchas espaciadas.
	for i in 1450:
		var x := _azar.randi_range(165,W-14)
		var y := _azar.randi_range(67,310)
		var c := img.get_pixel(x,y)
		if absf(y-_camino(x)) > 52 and i%3 == 0:
			_hierba(img,x,y,c)
		else:
			var largo := _azar.randi_range(1,4)
			img.fill_rect(Rect2i(x,y,largo,1),c.darkened(.21))
			img.fill_rect(Rect2i(x,y-1,maxi(1,largo-1),1),c.lightened(.09))
	for i in 38:
		var x := _azar.randi_range(185,W-23)
		var y := _azar.randi_range(85,119) if i%2 else _azar.randi_range(245,304)
		_roca(img,x,y,_azar.randi_range(4,12),Color("454943"))
		for j in 4: _hierba(img,x+_azar.randi_range(-9,12),y+_azar.randi_range(1,4),Color("49523a"))

func _roca(img: Image, x: int, y: int, w: int, c: Color) -> void:
	if x+w >= W: return
	var h := maxi(2,w/2)
	img.fill_rect(Rect2i(x,y-h+1,w,h),c.darkened(.44))
	img.fill_rect(Rect2i(x+1,y-h,w-2,h-1),c.lightened(_azar.randf_range(-.05,.08)))
	img.fill_rect(Rect2i(x+1,y-h,w/2,1),c.lightened(.17))

func _hierba(img: Image, x: int, y: int, c: Color) -> void:
	for j in 5:
		var dx := _azar.randi_range(-3,3)
		var h := _azar.randi_range(1,4)
		img.fill_rect(Rect2i(x+dx,y-h,1,h+1),c.darkened(.35))
		img.set_pixel(x+dx+signi(dx),y-h,c.lerp(Color("c9ac54"),_azar.randf_range(.15,.43)))

func _bosque(img: Image) -> void:
	# El borde sur se acerca a cámara en los extremos y deja una abertura central.
	for plano in 4:
		var x := 133
		while x < W+30:
			var sur := plano == 3
			var y := _azar.randi_range(54,73) + 10*plano + roundi(6*sin(x*.038))
			var h := _azar.randi_range(29,48) + plano*9
			if sur:
				y = _azar.randi_range(325,340)
				h = _azar.randi_range(55,87) if x < 334 or x > 458 else _azar.randi_range(22,40)
			var r := roundi(h*_azar.randf_range(.21,.32))
			_pino(img,x,y,h,r,plano)
			x += _azar.randi_range(r+2,2*r+2)
			if plano == 2 and x > 251 and x < 311: x = 312

func _pino(img: Image, x: int, y: int, h: int, r: int, plano: int) -> void:
	var p: Array = PINOS[plano]
	# Raíces, sombra proyectada y tronco con un filo de corteza iluminado.
	for j in range(mini(h/3,H-y)):
		var w := maxi(1,r-j/2)
		for u in range(-w,w):
			var xx := x + j + u
			if xx>=0 and xx<W:
				img.set_pixel(xx,y+j,img.get_pixel(xx,y+j).lerp(Color("0a1620"),.29))
	if x < W-2:
		img.fill_rect(Rect2i(x-2,y-h+5,5,h-5),Color("201e24"))
		img.fill_rect(Rect2i(x-1,y-h+4,2,h-5),Color("51392c"))
		img.fill_rect(Rect2i(x-2,y-13,1,10),Color("98613b"))
	# Ramas escalonadas con puntas irregulares y reflejos en el flanco oeste.
	for fila in range(6,-1,-1):
		var base := y-h+5 + roundi(.125*h*fila)
		var alto := maxi(5,roundi(h*.26))
		var radio := maxi(2,roundi(r*(.18+.13*fila)))
		for u in range(-radio,radio+1):
			if x+u<0 or x+u>=W: continue
			var t := float(absi(u))/radio
			var borde := base + _azar.randi_range(-1,1) + roundi(1.7*sin(u*1.3))
			var punta := maxi(y-h, base-alto+roundi(t*alto*.74)+_azar.randi_range(-1,1))
			for yy in range(maxi(0,punta),borde+1):
				var capa := float(yy-punta)/maxi(1,borde-punta)
				var nivel := 2 if capa < .29 else (1 if capa < .74 else 0)
				if u>0 and nivel>0: nivel -= 1
				if u<0 and capa < .15 and _azar.randf() < .58: nivel = 3
				img.set_pixel(x+u,yy,p[nivel])

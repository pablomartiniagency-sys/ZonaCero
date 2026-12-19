extends Node2D
## Coordenadas locales desde el centro del umbral. La persiana recorre 166 px.
const ACERO := Color("465968")
const LUZ := Color("98abb2")
const NEGRO := Color("101928")
const VERDE := Color("79ffbb")
const AMBAR := Color("ffb44d")
const ALTO := 166.
const INICIO := 48
const FIN := INICIO+159
const CAIDA := 135
const CIERRE := 177
var tiempo := 0.
var reducido := false

func actualizar(t: float, fijo: bool) -> void:
	tiempo = t
	reducido = fijo
	visible = t >= INICIO
	if visible: queue_redraw()

func _tornillo(p: Vector2) -> void:
	draw_rect(Rect2(p-Vector2(3,3),Vector2(7,7)),NEGRO)
	draw_rect(Rect2(p-Vector2(2,2),Vector2(5,5)),LUZ)
	draw_rect(Rect2(p-Vector2(1,0),Vector2(4,2)),ACERO)

func _franja(x: int,y: float,ancho: int) -> void:
	draw_rect(Rect2(x,y,ancho,13),Color("27212a"))
	for i in range(x,x+ancho-18,24):
		draw_colored_polygon(PackedVector2Array([Vector2(i,y+13),Vector2(i+8,y),Vector2(i+20,y),Vector2(i+12,y+13)]),Color("df933a"))

func _cerrojo(lado: int, progreso: float, luz: Color) -> void:
	draw_set_transform(Vector2(0,-82),0.,Vector2(lado,1))
	# Los pernos se deslizan por detrás de las abrazaderas fijas.
	var x := roundf(136.-112.*progreso)
	draw_rect(Rect2(x,-13,192-x,30),NEGRO)
	draw_rect(Rect2(x+2,-10,188-x,21),Color("98a9af"))
	draw_rect(Rect2(x+3,-2,185-x,12),Color("5d7081"))
	draw_rect(Rect2(x+3,6,185-x,5),Color("354057"))
	draw_rect(Rect2(x+5,-9,4,19),Color("ccdee2"))
	for pos in [110,168]:
		draw_rect(Rect2(pos-4,-23,34,52),NEGRO)
		draw_rect(Rect2(pos-1,-21,28,45),ACERO)
		draw_rect(Rect2(pos,-19,25,5),LUZ)
		draw_rect(Rect2(pos+2,-7,22,12),NEGRO)
		draw_rect(Rect2(pos+4,-5,18,8),luz)
		_tornillo(Vector2(pos+12,16))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _chispas(origen: Vector2, edad: float, lado: int) -> void:
	if reducido or edad < 0. or edad > 26.: return
	var t := edad/26.
	for i in 23:
		var alcance := (i*47%128+18)*t
		var p := origen+Vector2(lado*alcance,-(34+i*29%132)*t+145*t*t)
		if p.y > 8: continue
		draw_line(p,p+Vector2(3*lado,6*t-4),Color(AMBAR if i%3 else LUZ,1.-t),2+i%3)

func _draw() -> void:
	var u := clampf((tiempo-80.)/(CAIDA-80.),0.,1.)
	var encendido := smoothstep(CIERRE,CIERRE+9,tiempo)
	var testigo := Color("f0532e").lerp(VERDE,encendido)
	var rebote := 0. if reducido else 6.*sin(PI*clampf((tiempo-CAIDA)/8.,0.,1.))
	var borde := roundf(-ALTO+ALTO*(.22*u+.78*u*u)-rebote)
	# Carriles remachados y lamas. El borde superior queda oculto por el dintel.
	for i in 12:
		var y := borde-14.*(i+1)
		if y < -ALTO: continue
		draw_rect(Rect2(-197,y,394,14),NEGRO)
		draw_rect(Rect2(-197,y+1,394,11),ACERO.lightened(.025*(i%3)))
		draw_rect(Rect2(-197,y+1,394,2),LUZ)
		draw_rect(Rect2(-197,y+8,394,4),Color("354356"))
		for j in 17:
			draw_rect(Rect2(-179+(j*83+i*67)%335,y+4+j%5,4+j%13,1),Color("06142255"))
		for x in [-166,-71,71,166]:
			draw_rect(Rect2(x,y+3,4,5),Color("182432"))
	if borde > -151:
		draw_rect(Rect2(-198,borde-17,396,19),NEGRO)
		_franja(-192,borde-15,384)
	for lado in [-1,1]:
		var x: int = 198*lado
		draw_rect(Rect2(x-8,-169,16,172),NEGRO)
		draw_rect(Rect2(x-5,-167,10,165),ACERO)
		draw_rect(Rect2(x-4,-166,3,162),LUZ)
		for j in 5: _tornillo(Vector2(x,-150+33*j))
		var foco := Vector2(239*lado,-126)
		for j in 10: draw_circle(foco,8+j*4,Color(testigo,.07+.025*encendido))
		draw_rect(Rect2(foco-Vector2(10,11),Vector2(20,22)),testigo)
		draw_rect(Rect2(foco-Vector2(6,7),Vector2(12,14)),Color.WHITE)
		_chispas(Vector2(x,borde),tiempo-CAIDA,lado)
		var empuje := smoothstep(143 if lado<0 else 156,155 if lado<0 else 170,tiempo)
		if tiempo >= CAIDA: _cerrojo(lado,empuje,testigo)
		_chispas(Vector2(43*lado,-82),tiempo-(155 if lado<0 else 170),lado)
	if tiempo < CAIDA: return
	var asiento := smoothstep(CAIDA,CAIDA+10,tiempo)
	draw_set_transform(Vector2(0,-82),0.,Vector2.ONE*(.85+.15*asiento))
	var placa := PackedVector2Array([Vector2(-48,-34),Vector2(-34,-48),Vector2(34,-48),Vector2(48,-34),Vector2(48,34),Vector2(34,48),Vector2(-34,48),Vector2(-48,34)])
	draw_colored_polygon(placa,NEGRO)
	draw_set_transform(Vector2(0,-82),0.,Vector2.ONE*(.78+.12*asiento))
	draw_colored_polygon(placa,ACERO)
	draw_rect(Rect2(-34,-34,68,68),Color("101c29"))
	var pestillo := -9.*(1.-smoothstep(169,177,tiempo))
	draw_polyline(PackedVector2Array([Vector2(-14,4),Vector2(-14,-18),Vector2(-9,-23),Vector2(9,-23),Vector2(14,-18),Vector2(14,-5+pestillo)]),testigo,7)
	draw_rect(Rect2(-22,-5,44,31),testigo)
	draw_rect(Rect2(-5,2,10,9),NEGRO)
	draw_rect(Rect2(-3,9,6,10),NEGRO)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if encendido > 0.:
		for j in 15:
			draw_rect(Rect2(-199-j*5,1+j*2,398+j*10,3),Color(VERDE,encendido*(.26-.017*j)))
		if not reducido:
			var onda := clampf((tiempo-CIERRE)/30.,0.,1.)
			draw_arc(Vector2(0,-82),40.+145.*onda,0.,TAU,64,Color(VERDE,.58*(1.-onda)),3.)
	if reducido: return
	var t := clampf((tiempo-CAIDA)/34.,0.,1.)
	for i in 46:
		var p := Vector2((i*93%390-195)*(1.+t*.42),-(18.+i*37%55)*t)
		draw_rect(Rect2(p,Vector2(7+i%15,5+i%6)),Color(.9,.71,.46,.51*(1.-t)))

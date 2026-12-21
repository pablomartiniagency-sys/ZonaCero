extends RefCounted
## Las columnas de las láminas son estables. Las caras no dependen de la
## lista de supervivientes, del orden de dibujo ni de la frecuencia de imagen.
const Brigada=preload("res://vista/recortes.gd")
const BASE=preload("res://arte/brigada/rostros.png")
const EXTRA=preload("res://arte/brigada/refuerzos.png")
const REFUERZOS=[[0,1],[2,3],[4,5],[8,9,10,11],[6,7],[12,13]]
const NOMBRES=[
	["Leo","Bruno","Héctor","Nico","Iván","Kai","Axel","Darío"],
	["Vera","Cora","Alma","Luz","Noa","Iris","Eva","Mara"],
	["Roque","Boris","Joel","Hugo","Saúl","Dani","Paco","Ruy"],
	["Martín","Álex","Sergio","Rubén","Raúl","Marco","Dante","Pablo","Óscar","Clara"],
	["Inés","Ada","Nora","Aina","Lía","Elsa","Vega","Sara"],
	["Yunque","Brasa","Rayo","Tajo","Hierro","Maza","Nieve","Cobre"]]
# Anclajes horizontales en la nuca, compensando trenzas, gorras y viseras.
const NUCA=[[97,96,88,83,98,105],[114,111,113,102,100,106],[87,99,97,96,100,98],
	[92,90,90,93,91,92],[114,117,107,103,116,112],[94,97,96,98,100,96]]
const CUELLO=[137,155,145,116,133,126,151,134,144,141,145,138,143,145]
const COLOR=[Color.WHITE,Color("d4b8aa"),Color("cbe4fa"),Color("ffcea6"),Color("c5dcba"),Color("cac0e0"),Color("f7eecc"),Color("f7c4a4"),Color("e4dcc7"),Color("c4d6ef")]
const TALLA=[1.,1.02,.985,.99,1.04,.98,1.015,1.035,.97,1.]
const ALTURA=[137.,133.,145.,151.,148.,164.]

# Variaciones de manga y tejido. Se conserva el acento de cada clase.
static func uniforme(h:int,id:int)->Color:
	if h==2 and id in [0,1,4,5,7]: return COLOR[id].lerp(Color.WHITE,.55)*Color(1.22,1.2,1.16)
	if (h==1 and id in [2,4]) or (h==0 and id in [1,7]): return Color(.93,.88,.86) if id!=7 else Color(.99,.88,.82)
	return COLOR[id].lerp(Color.WHITE,.55)

static func recorte(h:int,id:int)->Rect2:
	if id<6:
		var y:int=[7,212,420,626,834,1042][h]
		var fondo:int=[207,418,620,823,1038,1240][h]
		var x:int=[0,211,418,632,830,1043][id]
		var derecha:int=[211,416,628,830,1043,1244][id]
		if h==2 and id==3: derecha=823
		if h==2 and id==4: x=824
		return Rect2(x,y,derecha-x,fondo-y)
	var n:int=REFUERZOS[h][id-6]
	var x:int=[1,309,624,938][n%4]
	var y:int=[19,307,617,936][floori(n/4.)]
	return Rect2(x,y,[307,313,310,305][n%4],[280,300,306,283][floori(n/4.)])

static func perfil_de_carta(h:int,id:int)->bool:
	return h==0 and id==0

static func dibujar(lienzo:CanvasItem,tr:Transform2D,h:int,id:int,tono:Color):
	# El primer Voluntario usa el perfil de la carta en campaña y en formación.
	if perfil_de_carta(h,id):
		Brigada.preparar()
		var cara:Array=Brigada.mallas[0].cara
		lienzo.draw_set_transform_matrix(tr.scaled_local(Vector2.ONE*1.18))
		lienzo.draw_polygon(cara[0],PackedColorArray([tono*Color(1.16,1.14,1.1)]),cara[1],Brigada.ATLAS[0])
		return
	var r:=recorte(h,id)
	var ancla:float=NUCA[h][id] if id<6 else CUELLO[REFUERZOS[h][id-6]]
	var k:float=ALTURA[h]/r.size.y
	lienzo.draw_set_transform_matrix(tr)
	if h==0 and id==1: tono*=Color(1.17,1.14,1.09)
	lienzo.draw_texture_rect_region(BASE if id<6 else EXTRA,Rect2(Vector2(-ancla*k,8.-ALTURA[h]),r.size*k),r,tono)

static func ordinal(h:int,fila:int,filas:Array)->int:
	var id:=0
	for n in fila:
		if h in filas[n%filas.size()]: id+=1
	return id

static func gesto(paso:int,id:int)->Vector2:
	var ciclo:=posmod(paso+id*71,390)
	var fase:=ciclo%130
	return Vector2(floori(ciclo/130.),smoothstep(6,33,fase)*(1.-smoothstep(48,79,fase)))

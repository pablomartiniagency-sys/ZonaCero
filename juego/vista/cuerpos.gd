extends RefCounted
## Una sola capa por plano de profundidad. Se reutilizan perfiles y articulaciones.
var atlas=preload("res://vista/partes.gd").new()
var p=preload("res://vista/poses.gd").new()
var equipo := preload("res://vista/centinela.gd").new()
var capa: CanvasItem
var base: Transform2D
var color: Color
const INK=Color("090a10")
const DARK=Color(.74,.76,.87)

func colocar(lienzo: CanvasItem, pie: Vector2, escala: float, tinta: Color):
	capa=lienzo
	base=Transform2D(0.,Vector2.ONE*escala,0.,pie)
	base.origin-=base.basis_xform(Vector2(0,734))
	color=tinta

func reset():
	capa.draw_set_transform_matrix(base)
func part(key:String,src:String="",z:bool=false,tint:Color=Color.WHITE):
	capa.draw_set_transform_matrix(base*p.bones[key])
	show_piece(key if src=="" else src,z,tint)
func show_piece(src:String,z:bool=false,tint:Color=Color.WHITE):
	capa.draw_polygon(atlas.points[src],PackedColorArray([tint*color]),atlas.uvs[src],atlas.INFECTADO if z else atlas.PERSONA)
func patch(a:Vector2,b:Vector2,r:float,c:Color):
	reset()
	capa.draw_line(a,b,c*color,2*r)
	capa.draw_circle(a,r,c*color)
	capa.draw_circle(b,r,c*color)
func limb(id:String,r:float,cloth:Color,skin:Color):
	var j=p.joints[id]
	patch(j[0],j[1],r,INK)
	patch(j[1],j[2],r*.7,INK)
	patch(j[0],j[1],r-3,cloth)
	patch(j[1],j[2],r*.7-3,skin)

func mostrar(lienzo: CanvasItem, pie: Vector2, escala: float, talentos: Array, t: float, tiro := 3., recarga := false) -> void:
	colocar(lienzo,pie,escala,Color.WHITE)
	var rifle := "fusil" in talentos
	p.soldado(t,tiro,0.,-1.,rifle,recarga,0.)
	soldier(rifle,talentos)
	lienzo.draw_set_transform_matrix(Transform2D.IDENTITY)

func soldier(rifle: bool, talentos: Array = []):
	var final := "centinela" in talentos
	if final:
		capa.draw_set_transform_matrix(base*p.bones.bufanda)
		equipo.capa(capa,color)
	patch(p.s_hip,p.pins.neck,34,Color("282317"))
	for id in ["2",""]:
		limb("sleg"+id,21,Color("283145"),Color("273147"))
		part("bota"+id)
		part("muslo"+id)
		part("espinilla"+id)
		if final: equipo.pintar(capa,"greba"+id,color)
		if id=="2" and "placas" in talentos:
			capa.draw_set_transform_matrix(base*p.bones.muslo2)
			equipo.pintar(capa,"rodilla",color)
		if (final or "placas" in talentos) and id=="":
			capa.draw_set_transform_matrix(base*p.bones.muslo)
			equipo.pintar(capa,"muslo",color)
		if id=="" and "punta" in talentos:
			capa.draw_set_transform_matrix(base*p.bones.muslo)
			equipo.pintar(capa,"punta",color)
	part("cadera")
	part("bolsa")
	if not final: part("bufanda")
	if "bastion" in talentos or "letal" in talentos:
		capa.draw_set_transform_matrix(base*p.bones.bolsa)
	if "bastion" in talentos: equipo.pintar(capa,"bastion",color)
	if "letal" in talentos: equipo.pintar(capa,"letal",color)
	part("cuerpo")
	if final or "blindaje" in talentos:
		equipo.pintar(capa,"cuerpo",color)
	if "blindaje" in talentos:
		capa.draw_set_transform_matrix(base*p.bones.cadera)
		equipo.pintar(capa,"cinturon",color)
	limb("sfar",16,Color("332814"),Color("391e15"))
	part("lejos","brazo",false,DARK)
	part("radio_s","antebrazo",false,DARK)
	part("pelo")
	part("cuello")
	if final:
		capa.draw_set_transform_matrix(base*p.bones.pelo)
		equipo.pintar(capa,"pelo",color)
	part("arma","arma" if rifle else "pistola")
	if rifle and "fusil" in talentos: equipo.pintar(capa,"mira",color)
	if "tungsteno" in talentos: equipo.pintar(capa,"canal" if rifle else "tungsteno",color)
	if rifle: part("cargador")
	part("dedos","guante",false,DARK)
	limb("sarm",19,Color("3e371a"),Color("783e23"))
	part("brazo")
	if final or "placas" in talentos: equipo.pintar(capa,"brazo",color)
	if "ritmo" in talentos: equipo.pintar(capa,"ritmo",color)
	part("antebrazo")
	if "pulso" in talentos: equipo.pintar(capa,"pulso",color)
	elif final: equipo.pintar(capa,"antebrazo",color)
	part("guante")
func zombie():
	var dark=Color("292532")
	var skin=Color("555038")
	limb("zarm1",13,Color("0f2529"),skin)
	part("manga2","",true,DARK)
	part("radio2","",true,DARK)
	part("garra2","",true,DARK)
	patch(p.z_hip,p.pins.zneck,20,Color("1c1c18"))
	for id in ["2",""]:
		var c=DARK if id!="" else Color.WHITE
		limb("zleg"+id,17,dark,dark)
		part("zf"+id,"femur",true,c)
		part("zt"+id,"tibia",true,c)
		part("zp"+id,"pie",true,c)
	part("torax","",true)
	part("camisa","",true)
	part("craneo","",true)
	part("mandibula","",true)
	limb("zarm0",16,Color("142831"),skin)
	part("manga","",true)
	part("torax","hombro",true)
	part("radio","",true)
	part("garra","",true)

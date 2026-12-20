extends "res://partida/arbol.gd"
## Solo la ficha y los controles son compartidos con la base. El árbol de clase es radial.
const RAIZ := Vector2(590,448)
const MAPA := [Vector2(411,367),Vector2(260,276),Vector2(264,459),
	Vector2(769,367),Vector2(920,276),Vector2(916,459),
	Vector2(590,594),Vector2(375,645),Vector2(805,645),Vector2(590,270)]
const LUZ := Color("ffe6a1")
const SOMBRA := Color("091626")
var actor := preload("res://vista/cuerpos.gd").new()
var tiempo := 0.
var raiz := Button.new()
var reducido := false
var _previa := false
var vista := []

func _ready() -> void:
	super()
	raiz.name = "Voluntario"
	raiz.accessibility_name = "Ver atributos del Voluntario"
	raiz.position = RAIZ-Vector2(62,62)
	raiz.size = Vector2(124,124)
	raiz.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for k in ["normal","hover","pressed","focus"]: raiz.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	for sig in [raiz.mouse_entered,raiz.mouse_exited,raiz.focus_entered,raiz.focus_exited]: sig.connect(queue_redraw)
	raiz.pressed.connect(_ver_atributos)
	add_child(raiz)
	for b in nodos: b.tooltip_text = Voluntario.NODOS[b.name][2]
	aceptar.position = Vector2(1060,645)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _ver_atributos() -> void:
	elegido="voluntario"
	aceptar.tooltip_text=""
	_previa=false
	descripcion.hide()
	aceptar.disabled=true
	aceptar.text="Atributos actuales"
	queue_redraw()

func controles() -> Array:
	var grupo := super()
	grupo.push_front(raiz)
	return grupo

func _colocar(b: Button, i: int) -> void:
	b.position = MAPA[i]-Vector2(85,42)
	b.size = Vector2(170,108)

func _process(delta: float) -> void:
	if visible and elegido!="voluntario" and not reducido:
		tiempo += delta
		queue_redraw()

func actualizar(estado: Dictionary) -> void:
	var cambio: bool = s.is_empty() or s.paso!=estado.paso or s.talentos.size()>estado.talentos.size()
	if cambio: elegido=Voluntario.recomendar(estado.talentos)
	if elegido.is_empty(): elegido="centinela"
	s=estado
	vista=s.talentos.duplicate()
	if elegido!="voluntario" and elegido not in vista: vista.append(elegido)
	if elegido=="voluntario":
		_ver_atributos()
		return
	_previa = elegido=="centinela"
	descripcion.hide()
	aceptar.tooltip_text = Voluntario.NODOS[elegido][2]
	aceptar.disabled=true
	if elegido in s.talentos: aceptar.text="Aspecto equipado" if _previa else "Aprendida"
	elif s.estado!="en_curso": aceptar.text="Recluta para empezar"
	elif not Voluntario.disponible(elegido,s.talentos):
		aceptar.text = "Faltan mejoras" if _previa else "Ruta bloqueada"
	elif _previa:
		aceptar.disabled=false
		aceptar.text="Equipar Centinela"
	elif s.puntos<=0: aceptar.text="Sin puntos"
	else:
		aceptar.disabled=false
		aceptar.text="Aprender   ·   1 punto"
	queue_redraw()

func _insignia(i: int,p: Vector2,c: Color) -> void:
	if i in [0,1,3,4,6,7]:
		_icono([0,1,0,2,3,0,4,5][i],p,c)
	elif i==2:
		for j in [-1,0,1]:
			var q := p+Vector2(j*12,0)
			draw_polyline(PackedVector2Array([q+Vector2(-4,-13),q+Vector2(4,0),q+Vector2(-4,13)]),c,5.)
	elif i==5:
		for y in [-12,0,12]:
			draw_polyline(PackedVector2Array([p+Vector2(-17,y-5),p+Vector2(0,y+3),p+Vector2(17,y-5)]),c,6.)
	elif i==8:
		Iconos.pintar(self,Iconos.BALA,p-Vector2(8,0),3)
		for y in [-10,0,10]: draw_line(p+Vector2(7,y),p+Vector2(21,y),c,3.)
	else:
		draw_set_transform_matrix(Transform2D(.0,Vector2(.37,.37),0.,p-Vector2(98,16)))
		actor.equipo.pintar(self,"pelo",Color.WHITE)
		draw_set_transform_matrix(Transform2D.IDENTITY)

func _rama(i: int) -> Color:
	return LUZ if i==9 else TONOS[i/3]

func _enlace(a: Vector2,b: Vector2,c: Color,activo: bool) -> void:
	draw_line(a,b,Color(c,.1),10.)
	draw_line(a,b,Color(c,.9 if activo else .36),3. if activo else 2.)
	for f in [.35,.5,.65]: draw_circle(a.lerp(b,f),3. if activo else 2.,c)

func _nodo(i: int) -> void:
	var p: Vector2 = MAPA[i]
	var id: String = Voluntario.ORDEN[i]
	var activo: bool = id in s.talentos
	var bloqueado := not activo and not Voluntario.disponible(id,s.talentos)
	var c := Color("71889f") if bloqueado and i!=9 else _rama(i)
	var guia := Voluntario.recomendar(s.talentos)==id
	var radio := 36. if i%3==0 else 31.
	if i==9:
		var diamante := PackedVector2Array([p+Vector2(0,-52),p+Vector2(52,0),p+Vector2(0,52),p-Vector2(52,0),p-Vector2(0,52)])
		draw_colored_polygon(diamante,Color("3c3323"))
		draw_polyline(diamante,c,2.)
	if elegido==id or nodos[i].is_hovered() or nodos[i].has_focus() or activo:
		for j in 6: draw_circle(p,radio+5+j*3,Color(c,.065))
		draw_arc(p,radio+7,0,TAU,48,PAPEL if elegido==id else c,2.)
	draw_circle(p,radio,SOMBRA)
	draw_circle(p,radio,Color(c,.3 if activo else .09))
	draw_arc(p,radio,0,TAU,48,c,4.)
	_insignia(i,p,c)
	if activo: Iconos.pintar(self,Iconos.MARCA,p+Vector2(34,-24),2)
	elif bloqueado:
		draw_rect(Rect2(p+Vector2(18,-30),Vector2(18,15)),NUBE)
		draw_arc(p+Vector2(27,-29),6,PI,TAU,12,NUBE,3.)
	elif guia:
		var q := p+Vector2(58 if i==9 else 53,0)
		draw_colored_polygon(PackedVector2Array([q+Vector2(0,-12),q+Vector2(7,0),q+Vector2(0,12),q-Vector2(7,0)]),ORO)
	var titulo: String = Voluntario.NODOS[id][0]
	_texto(titulo,p+Vector2(-91,72 if i==9 else 64),25,LUZ if i==9 else NUBE if bloqueado else PAPEL,182,Carta.TEXTO,true)

func _atributo(y: int,rotulo: String,valor: String) -> void:
	_texto(rotulo,Vector2(1060,y),24,NUBE,180)
	_texto(valor,Vector2(1241,y),24,TONOS[1],154,Carta.TEXTO,true)

func _cambio(a: int,b: int) -> String:
	return "%d  →  %d" % [a,a+b] if b else str(a)

func _ficha() -> void:
	if elegido=="voluntario":
		draw_rect(Rect2(1032,208,390,520),Color("142b40"))
		draw_rect(Rect2(1032,208,390,5),ORO)
		_texto("ATRIBUTOS DEL PELOTÓN",Vector2(1060,250),21,ORO,333,MONO)
		_texto("Voluntario",Vector2(1060,306),50,PAPEL,330,Carta.TITULO)
		_atributo(359,"Arma","Carabina" if s.mejorada else "Pistola")
		_atributo(405,"Daño por bala",str(s.arma.dano))
		_atributo(451,"Entre disparos",("%.2f s" % (s.arma.intervalo/60.)).replace(".",","))
		_atributo(497,"Objetivos / bala",str(1+s.arma.get("perforacion",0)))
		_atributo(543,"PV por soldado",str(s.max_vida))
		_atributo(589,"PV por tramo",str(s.resistencia))
		return
	var i := Voluntario.ORDEN.find(elegido)
	var c := _rama(i)
	var activo: bool = elegido in s.talentos
	var previo: String = Voluntario.NODOS[elegido][1]
	var bloqueado := not activo and not Voluntario.disponible(elegido,s.talentos)
	draw_rect(Rect2(1032,208,390,520),Color("142b40"))
	draw_rect(Rect2(1032,208,390,5),c)
	_texto("ASPECTO DEFINITIVO" if _previa else Voluntario.RAMAS[i/3].to_upper(),Vector2(1060,250),21,c,310,MONO)
	_texto(Voluntario.NODOS[elegido][0],Vector2(1060,306),50,PAPEL,330,Carta.TITULO)
	if _previa:
		draw_rect(Rect2(1060,322,334,219),SOMBRA)
		for j in 3: draw_arc(Vector2(1227,430),66+j*16,0,TAU,72,Color("243e52"),1.)
		draw_line(Vector2(1100,527),Vector2(1354,527),Color("51677c"),2)
		actor.colocar(self,Vector2(1213,529),.393,Color.WHITE)
		actor.p.soldado(tiempo,3.,0.,-1.,s.mejorada,false,0.)
		actor.soldier(s.mejorada,vista)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_texto("Equipo de este intento" if activo else "Vista previa",Vector2(1060,569),25,LUZ,333,Carta.TEXTO,true)
		_texto("Aprende 4 habilidades · %d/4" % Voluntario.gastados(s.talentos) if bloqueado else "Para todo el pelotón · Sin coste",Vector2(1059,610),22,NUBE,335,Carta.TEXTO,true)
		return
	draw_rect(Rect2(1056,316,342,153),SOMBRA)
	var nombre: String = actor.equipo.NOMBRES[elegido]
	if not activo:
		actor.mostrar(self,Vector2(1126,460),.272,s.talentos,tiempo)
		_texto("→",Vector2(1207,399),33,ORO,40,Carta.TEXTO,true)
		actor.mostrar(self,Vector2(1309,460),.272,vista,tiempo)
	else:
		actor.mostrar(self,Vector2(1212,460),.272,vista,tiempo)
	_texto(nombre,Vector2(1060,493),23,LUZ,333,Carta.TEXTO,true)
	var arma: Dictionary = s.arma
	var delta: Array = Voluntario.EFECTOS.get(elegido,[3,0,1,0,0])
	if activo: delta=[0,0,0,0,0]
	var y := 524
	if delta[0] or not delta[3] and not delta[4] and not delta[2]:
		_atributo(y,"Daño por bala",_cambio(arma.dano,delta[0]))
		y+=30
	if delta[1]:
		_atributo(y,"Entre disparos",("%.2f → %.2f s" % [arma.intervalo/60.,(arma.intervalo-delta[1])/60.]).replace(".",","))
	elif delta[2]:
		_atributo(y,"Objetivos / bala",_cambio(1+arma.get("perforacion",0),delta[2]))
	elif delta[3]: _atributo(y,"PV por soldado",_cambio(s.max_vida,delta[3]))
	elif activo: _atributo(y,"PV por soldado",str(s.max_vida))
	if delta[4]: _atributo(554,"PV por tramo",_cambio(s.resistencia,delta[4]))
	var pista := "Disponible" if s.puntos else "Sin puntos"
	if activo: pista="Activa en este intento"
	elif bloqueado: pista="Requiere "+Voluntario.NODOS[previo][0]
	elif Voluntario.recomendar(s.talentos)==elegido: pista="Ruta recomendada"
	_texto(pista,Vector2(1060,591),25,ORO,330)
	_texto("Selecciona Centinela arriba" if Voluntario.disponible("centinela",s.talentos) else "Siguiente punto a las %d bajas" % s.proxima if s.proxima else "Todos los puntos obtenidos",Vector2(1060,622),22,NUBE,335)

func _draw() -> void:
	if s.is_empty(): return
	draw_rect(Rect2(165,208,851,520),Color("0c2032"))
	for i in 235:
		draw_circle(Vector2(173+i*193%835,215+(i*i*31+17*i)%501),1.+i%2,Color(.64,.83,1.,.09+.055*(i%4)))
	for j in 4: draw_arc(RAIZ,88.+j*48,0,TAU,128,Color("23394c"),1.)
	var activa: bool = "centinela" in s.talentos
	var progreso := mini(4,Voluntario.gastados(s.talentos))
	for i in 9:
		var origen: Vector2 = RAIZ if i%3==0 else MAPA[i-i%3]
		_enlace(origen,MAPA[i],_rama(i),Voluntario.ORDEN[i] in s.talentos)
	for lado in [-1,1]:
		var hilo := PackedVector2Array([RAIZ+Vector2(lado*52,-49),Vector2(590+lado*100,352),Vector2(590+lado*100,297),Vector2(590+lado*52,270)])
		draw_polyline(hilo,Color(ORO,1. if progreso==4 else .35),2.)
		for j in 2:
			var indice := j+(2 if lado>0 else 0)
			draw_circle(Vector2(590+lado*100,314+22*j),5.,ORO if progreso>indice else Color("4a6179"))
	for i in 4:
		var a := PI/2+i*PI/2
		draw_arc(RAIZ,72,a+.04,a+PI/2-.04,40,ORO if i<progreso else Color("506579"),6.)
	draw_circle(RAIZ,65,SOMBRA)
	if elegido=="voluntario" or raiz.has_focus() or raiz.is_hovered(): draw_arc(RAIZ,62,0,TAU,55,PAPEL,3.)
	if activa:
		draw_set_transform_matrix(Transform2D(0.,Vector2(.7,.7),0.,RAIZ-Vector2(186,33)))
		actor.equipo.pintar(self,"pelo",Color.WHITE)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else: draw_texture_rect_region(Carta.RETRATOS,Rect2(545,403,90,90),Rect2(2,2,508,508))
	_texto("Voluntario",Vector2(485,545),25,PAPEL,210,Carta.TEXTO,true)
	for i in MAPA.size(): _nodo(i)
	_texto("Centinela activo" if activa else "Aprendidas  %d/4" % progreso,Vector2(202,565),21,LUZ,218,MONO,true)
	_texto("%d punto%s" % [s.puntos,"s" if s.puntos!=1 else ""],Vector2(758,565),24,ORO,196,MONO,true)
	_ficha()

extends "res://partida/arbol.gd"
## Solo la ficha y los controles son compartidos con la base. El árbol de clase es radial.
const HZ:=float(preload("res://simulacion/partida.gd").HZ)
const RAIZ := Vector2(590,438)
# Dos alas simétricas y una senda inferior. Cada par de desvíos vuelve a reunirse.
const MAPA := [
	Vector2(490,426),Vector2(416,422),Vector2(393,329),Vector2(302,319),
	Vector2(385,504),Vector2(298,511),Vector2(276,413),Vector2(208,413),
	Vector2(690,426),Vector2(764,422),Vector2(787,329),Vector2(878,319),
	Vector2(795,504),Vector2(882,511),Vector2(904,413),Vector2(972,413),
	Vector2(590,513),Vector2(590,570),Vector2(492,570),Vector2(385,610),
	Vector2(688,570),Vector2(795,610),Vector2(590,647),Vector2(590,695),
	Vector2(590,306)]
const LUZ := Color("ffe6a1")
const SOMBRA := Color("091626")
var actor := preload("res://vista/cuerpos.gd").new()
var tiempo := 0.
var raiz := Button.new()
var reducido := false
var _previa := false
var vista := []
var camino := []
var devolver := Button.new()
var objetivo := ""
var guia := ""
var orden: Array = Voluntario.ORDEN

func _nombre(id: String) -> String:
	return Voluntario.NODOS[id][0]

func _disponible(id: String) -> bool:
	return Voluntario.disponible(id, s.talentos)

func _origenes(id: String) -> Array:
	var anteriores := [Voluntario.NODOS[id][1]]
	if Voluntario.ALTERNATIVA.has(id):
		anteriores.append(Voluntario.ALTERNATIVA[id])
	return anteriores

func _retrato(activa: bool) -> void:
	Carta.EQUIPO.retrato(self, Rect2(556,404,68,68), activa)

func _ready() -> void:
	super()
	raiz.name = "Voluntario"
	raiz.accessibility_name = "Ver atributos del Voluntario"
	raiz.position = RAIZ-Vector2(46,46)
	raiz.size = Vector2(92,92)
	raiz.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for k in ["normal","hover","pressed","focus"]: raiz.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	for sig in [raiz.mouse_entered,raiz.mouse_exited,raiz.focus_entered,raiz.focus_exited]: sig.connect(queue_redraw)
	raiz.pressed.connect(_ver_atributos)
	add_child(raiz)
	for b in nodos: b.tooltip_text = Voluntario.NODOS[b.name][2]
	aceptar.position = Vector2(1060,645)
	devolver.name="Deshacer"
	devolver.position=Vector2(821,669)
	devolver.size=Vector2(176,45)
	devolver.text="Deshacer"
	devolver.tooltip_text="Devuelve el último nodo antes de reanudar el combate."
	devolver.add_theme_font_override("font",Carta.TEXTO)
	devolver.add_theme_font_size_override("font_size",24)
	var fondo:=StyleBoxFlat.new()
	fondo.bg_color=Color("213950")
	fondo.set_border_width_all(2)
	fondo.border_color=Color("637e97")
	devolver.add_theme_stylebox_override("normal",fondo)
	devolver.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	devolver.pressed.connect(func(): aprender.emit("devolver"))
	add_child(devolver)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _ver_atributos() -> void:
	elegido="voluntario"
	camino.clear()
	aceptar.tooltip_text=""
	_previa=false
	descripcion.hide()
	aceptar.disabled=true
	aceptar.text="Atributos actuales"
	queue_redraw()

func controles() -> Array:
	var grupo := super()
	grupo.push_front(raiz)
	if devolver.visible: grupo.append(devolver)
	return grupo

func _colocar(b: Button, i: int) -> void:
	var r := 23 if i%2==0 and i<24 else 27
	b.position = MAPA[i]-Vector2(r,r)
	b.size = Vector2(2*r,2*r)

func _elegir(i: int) -> void:
	elegido=Voluntario.ORDEN[i]
	if elegido!="centinela" and elegido not in s.talentos:
		if objetivo=="" or elegido not in Voluntario.ruta_hasta(objetivo,s.talentos): objetivo=elegido
	actualizar(s)

func _process(delta: float) -> void:
	if visible and elegido!="voluntario" and not reducido:
		tiempo += delta
		queue_redraw()

func actualizar(estado: Dictionary) -> void:
	devolver.visible=estado.reversible
	var cambio: bool = s.is_empty() or s.paso!=estado.paso or s.talentos.size()>estado.talentos.size()
	if not s.is_empty() and s.paso>estado.paso: objetivo=""
	if objetivo in estado.talentos: objetivo=""
	guia=Voluntario.recomendar(estado.talentos)
	if objetivo!="": guia=Voluntario.ruta_hasta(objetivo,estado.talentos).front()
	if cambio: elegido=guia
	if elegido.is_empty(): elegido="centinela"
	s=estado
	camino=Voluntario.ruta_hasta(elegido,s.talentos) if elegido!="voluntario" else []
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
		aceptar.text = "Faltan maestrías" if _previa else "Ruta bloqueada"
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
		Carta.EQUIPO.retrato(self,Rect2(p-Vector2(25,25),Vector2(50,50)),true)

func _rama(i: int) -> Color:
	return LUZ if i==24 else TONOS[i/8]

func _enlace(a: Vector2,b: Vector2,c: Color,activo: bool,marcado: bool) -> void:
	var luz := PAPEL if marcado else c
	if activo or marcado: draw_line(a,b,Color(luz,.14),10.)
	draw_line(a,b,Color(luz,.96 if activo or marcado else .34),3. if activo or marcado else 2.,true)
	if marcado and not reducido:
		draw_circle(a.lerp(b,fmod(tiempo*.7,1.)),3.5,PAPEL)

func _diamante(p: Vector2,r: float,c: Color) -> void:
	var forma:=PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p-Vector2(r,0),p-Vector2(0,r)])
	draw_colored_polygon(forma,SOMBRA)
	draw_polyline(forma,c,2.,true)

func _nodo(i: int) -> void:
	var p: Vector2=MAPA[i]
	var id: String=orden[i]
	var activo: bool=id in s.talentos
	var accesible := _disponible(id)
	var menor := i<24 and i%2==0
	var maestria := i%8==7
	var c := _rama(i)
	var foco := elegido==id or nodos[i].is_hovered() or nodos[i].has_focus()
	var guiado: bool = guia==id and (s.puntos>0 or i==24 and accesible)
	var trazo := c if activo or accesible or foco or id in camino else c.lerp(Color("778ba2"),.56)
	var radio := 15. if menor else 30. if i==24 else 25.
	if foco or activo or guiado:
		for j in 6: draw_circle(p,radio+5+j*3,Color(c,.075))
	if maestria or i==24: _diamante(p,radio+12,trazo)
	if foco or guiado:
		draw_arc(p,radio+6+(0. if reducido or not guiado else sin(tiempo*3.)*2),0,TAU,48,PAPEL if foco else ORO,2.5,true)
	draw_circle(p,radio,SOMBRA)
	draw_circle(p,radio,Color(c,.42 if activo else .1))
	draw_arc(p,radio,0,TAU,48,trazo,3. if activo or accesible else 2.,true)
	_simbolo(i, p, trazo)
	if activo:
		draw_circle(p+Vector2(radio*.78,-radio*.78),11.,SOMBRA)
		Iconos.pintar(self,Iconos.MARCA,p+Vector2(radio*.78,-radio*.78),2)
	if menor: return
	var rotulo := _nombre(id)
	var pos := p+Vector2(-78,49)
	if i==17: pos=p+Vector2(-78,47)
	if i==23: pos=p+Vector2(36,8)
	if i==24: pos=p+Vector2(-78,56)
	if i==7: pos.x+=30
	if i==15: pos.x-=30
	var w := Carta.TEXTO.get_string_size(rotulo,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+8.
	draw_rect(Rect2(pos+Vector2(78-w*.5,-19),Vector2(w,24)),Color("0b1c2eee"))
	_texto(rotulo,pos,23,PAPEL if activo or foco else trazo,156,Carta.TEXTO,true)

func _simbolo(i: int, p: Vector2, trazo: Color) -> void:
	if i<24 and i%2==0:
		var bonos: Array=Voluntario.EFECTOS[orden[i]]
		if bonos[1]:
			for x in [-5,2]:
				draw_polyline(PackedVector2Array([p+Vector2(x-2,-6),p+Vector2(x+3,0),p+Vector2(x-2,6)]),trazo,2.5,true)
		elif bonos[4]:
			for y in [-5,0,5]: draw_line(p+Vector2(-7,y),p+Vector2(7,y),trazo,3.)
		elif bonos[3]:
			draw_line(p-Vector2(7,0),p+Vector2(7,0),trazo,4.)
			draw_line(p-Vector2(0,7),p+Vector2(0,7),trazo,4.)
		else:
			draw_line(p-Vector2(0,7),p+Vector2(0,7),trazo,3.)
			draw_polyline(PackedVector2Array([p+Vector2(-7,1),p+Vector2(0,-6),p+Vector2(7,1)]),trazo,3.,true)
	elif i%8==7:
		for n in 4:
			var d:=Vector2.from_angle(PI*.5*n)
			draw_colored_polygon(PackedVector2Array([p+d*20,p+d.orthogonal()*6,p-d.orthogonal()*6]),trazo)
	elif i==24: _insignia(9,p,trazo)
	else: _insignia((i/8)*3+[1,3,5].find(i%8),p,trazo)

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
		_atributo(451,"Disparos / s",("%.1f" % (HZ/s.arma.intervalo)).replace(".",","))
		_atributo(497,"Objetivos / bala",str(1+s.arma.get("perforacion",0)))
		_atributo(543,"PV por soldado",str(s.max_vida))
		_atributo(589,"PV por tramo",str(s.resistencia))
		_texto("1 punto invertido = 1 de poder",Vector2(1060,626),22,LUZ,334)
		return
	var i := Voluntario.ORDEN.find(elegido)
	var c := _rama(i)
	var activo: bool = elegido in s.talentos
	var bloqueado := not activo and not Voluntario.disponible(elegido,s.talentos)
	draw_rect(Rect2(1032,208,390,520),Color("142b40"))
	draw_rect(Rect2(1032,208,390,5),c)
	_texto("ASPECTO DEFINITIVO" if _previa else ("MAESTRÍA  /  " if i%8==7 else "ATRIBUTO  /  " if i%2==0 else "EQUIPO  /  ")+Voluntario.RAMAS[i/8].to_upper(),Vector2(1060,250),21,c,310,MONO)
	_texto(Voluntario.NODOS[elegido][0],Vector2(1060,306),50,PAPEL,330,Carta.TITULO)
	if _previa:
		draw_rect(Rect2(1060,322,334,219),SOMBRA)
		for j in 3: draw_arc(Vector2(1227,430),66+j*16,0,TAU,72,Color("243e52"),1.)
		draw_line(Vector2(1100,527),Vector2(1354,527),Color("51677c"),2)
		actor.colocar(self,Vector2(1213,529),.393,Color.WHITE)
		actor.p.soldado(tiempo,3.,0.,-1.,s.mejorada,false,0.,0,vista)
		actor.soldier(s.mejorada,vista)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_texto("Equipo de este intento" if activo else "Vista previa",Vector2(1060,569),25,LUZ,333,Carta.TEXTO,true)
		_texto("Domina dos ramas   ·   %d/2" % Voluntario.dominios(s.talentos) if bloqueado else "Para todo el pelotón · Sin coste",Vector2(1059,610),22,NUBE,335,Carta.TEXTO,true)
		return
	draw_rect(Rect2(1056,316,342,153),SOMBRA)
	var nombre: String = actor.equipo.NOMBRES.get(elegido,"")
	if nombre.is_empty():
		actor.mostrar(self,Vector2(1210,457),.275,vista,tiempo)
		descripcion.text=Voluntario.NODOS[elegido][2]
		descripcion.position=Vector2(1055,470)
		descripcion.size=Vector2(346,100)
		descripcion.add_theme_font_size_override("font_size",21)
		descripcion.visible=true
		if i%8==7:
			_pista(activo,bloqueado)
			return
		descripcion.visible=false
		nombre=Voluntario.NODOS[elegido][2]
	elif not activo:
		actor.mostrar(self,Vector2(1126,460),.272,s.talentos,tiempo)
		_texto("→",Vector2(1207,399),33,ORO,40,Carta.TEXTO,true)
		actor.mostrar(self,Vector2(1309,460),.272,vista,tiempo)
	else:
		actor.mostrar(self,Vector2(1212,460),.272,vista,tiempo)
	_texto(nombre,Vector2(1060,493),23,LUZ,333,Carta.TEXTO,true)
	var arma: Dictionary = s.arma
	var delta: Array = Voluntario.EFECTOS.get(elegido,[3,0,1,0,0])
	var y := 523
	for j in 5:
		if not delta[j]: continue
		var valor: int = [arma.dano,arma.intervalo,1+arma.get("perforacion",0),s.max_vida,s.resistencia][j]
		var texto := str(valor) if activo else _cambio(valor,delta[j])
		if j==1:
			texto=(("%.1f" % (HZ/valor)) if activo else ("%.1f → %.1f" % [HZ/valor,HZ/(valor-delta[1])])).replace(".",",")
		_atributo(y,["Daño por bala","Disparos / s","Objetivos / bala","PV por soldado","PV por tramo"][j],texto)
		y+=31
	_pista(activo,bloqueado)

func _pista(activo: bool,bloqueado: bool) -> void:
	var pista := "Disponible" if s.puntos else "Sin puntos"
	if activo: pista="Activa en este intento"
	elif bloqueado: pista="Empieza por "+Voluntario.NODOS[camino.front()][0]
	elif guia==elegido: pista="Ruta sugerida"
	_texto(pista,Vector2(1060,591),24,ORO,330)
	var proximo := "Al subir de nivel   +2 puntos" if s.proxima else "Nivel máximo"
	if not s.proxima and s.has("puntos_por_zona"):
		proximo = "Siguiente zona   +%d puntos" % s.puntos_por_zona
	if bloqueado: proximo="%d puntos hasta este nodo" % camino.size()
	elif Voluntario.disponible("centinela",s.talentos): proximo="Centinela disponible"
	elif activo and not guia.is_empty(): proximo="Sigue con "+Voluntario.NODOS[guia][0]
	elif not activo and s.talentos.is_empty():
		proximo={"apoyo":"Camino a la Carabina","vigor":"Camino a Puntal","carga":"Camino a Punta de acero"}.get(elegido,proximo)
	_texto(proximo,Vector2(1060,622),22,NUBE,335)

func _draw() -> void:
	if s.is_empty(): return
	draw_rect(Rect2(165,208,851,520),Color("091a2b"))
	for j in 3:
		var color: Color=TONOS[j]
		for k in 12:
			draw_circle(MAPA[j*8+1],155-k*11,Color(color,.012))
	for i in 420:
		draw_circle(Vector2(173+i*193%835,215+(i*i*31+17*i)%501),1.+i%2,Color(.64,.83,1.,.09+.055*(i%4)))
	for j in 3: draw_arc(RAIZ,66.+j*44,0,TAU,128,Color("24394b"),1.)
	for i in 24:
		var id: String=orden[i]
		for origen in _origenes(id):
			var a: Vector2=RAIZ if origen=="" else MAPA[orden.find(origen)]
			var desde: bool=origen=="" or origen in s.talentos
			_enlace(a,MAPA[i],_rama(i),id in s.talentos and desde,id in camino and (desde or origen in camino))
	var activa: bool = orden[24] in s.talentos
	var maestrias := 0
	for j in 3:
		var punto:=Vector2(590+(j-1)*71,307)
		if j==1: punto=Vector2(590,383)
		else: draw_line(punto,MAPA[24],Color(TONOS[j],.6),2.)
		_diamante(punto,9,TONOS[j])
		if orden[j*8+7] in s.talentos:
			draw_circle(punto,6.,TONOS[j])
			maestrias += 1
	draw_circle(RAIZ,46,SOMBRA)
	draw_arc(RAIZ,45,0,TAU,60,PAPEL if elegido=="voluntario" or raiz.has_focus() or raiz.is_hovered() else ORO,3.,true)
	_retrato(activa)
	for i in MAPA.size(): _nodo(i)
	draw_rect(Rect2(165,208,851,54),Color("162b40"))
	_texto("NIVEL %d" % s.nivel,Vector2(181,242),23,PAPEL,108,MONO)
	draw_rect(Rect2(300,248,205,5),Color("405373"))
	draw_rect(Rect2(300,248,205.*s.xp/s.proxima if s.proxima else 205.,5),ORO)
	_texto("%d / %d XP" % [s.xp,s.proxima] if s.proxima else "MÁXIMO",Vector2(300,239),21,NUBE,205,MONO,true)
	_texto("PODER %d" % s.poder,Vector2(534,242),22,LUZ,135,MONO)
	_texto("1 PUNTO COMPARTIDO" if s.puntos == 1 else "%d PUNTOS COMPARTIDOS" % s.puntos,Vector2(690,242),22,ORO,306,MONO,true)
	_texto("MAESTRÍAS  %d/2" % mini(maestrias,2),Vector2(182,702),20,LUZ,205,MONO)
	_ficha()

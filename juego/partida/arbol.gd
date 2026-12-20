extends Control
## Árbol del Voluntario. El primer clic inspecciona el nodo, el botón de la ficha lo aprende.
const Voluntario := preload("res://datos/voluntario.gd")
const Base := preload("res://datos/base.gd")
var T: GDScript = Voluntario
var es_base := false
func _init(edificios := false) -> void:
	es_base = edificios
	if es_base: T = Base
const Carta := preload("res://partida/carta.gd")
const Iconos := preload("res://partida/iconos.gd")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const ORO := Color("ffbf58")
const PAPEL := Color("fff3dc")
const NUBE := Color("acc5d7")
const TONOS := [Color("ffb454"),Color("67e5c4"),Color("8ac5ff")]
const CENTRO := Vector2(315,472)
const POS := [Vector2(534,333),Vector2(823,333),Vector2(588,470),Vector2(892,470),Vector2(534,607),Vector2(823,607)]
signal aprender(id: String)
var nodos: Array[Button] = []
var aceptar := Button.new()
var elegido := ""
var s := {}
var descripcion := Label.new()

func _ready() -> void:
	name = "Base" if es_base else "Arbol"
	size = Vector2(1600,900)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in T.ORDEN.size():
		var b := Button.new()
		b.name = T.ORDEN[i]
		b.accessibility_name = T.NODOS[b.name][0]
		_colocar(b,i)
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		b.pressed.connect(_elegir.bind(i))
		for k in ["normal","hover","pressed","focus"]: b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
		for sig in [b.mouse_entered,b.mouse_exited,b.focus_entered,b.focus_exited]: sig.connect(queue_redraw)
		nodos.append(b)
		add_child(b)
	descripcion.position = Vector2(1052,386)
	descripcion.size = Vector2(335,150)
	descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	descripcion.add_theme_font_override("font",Carta.TEXTO)
	descripcion.add_theme_font_size_override("font_size",25)
	descripcion.add_theme_color_override("font_color",PAPEL)
	add_child(descripcion)
	aceptar.name = "Aprender"
	aceptar.position = Vector2(1050,616)
	aceptar.size = Vector2(334,62)
	aceptar.add_theme_font_override("font",Carta.TEXTO)
	aceptar.add_theme_font_size_override("font_size",25)
	aceptar.add_theme_color_override("font_color",Carta.TINTA)
	aceptar.add_theme_color_override("font_hover_color",Carta.TINTA)
	aceptar.add_theme_color_override("font_disabled_color",NUBE)
	for k in ["normal","hover","pressed","disabled","focus"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("233c50") if k=="disabled" else PAPEL if k=="hover" else ORO
		if k=="focus":
			estilo.bg_color = Color.TRANSPARENT
			estilo.set_border_width_all(3)
			estilo.border_color = PAPEL
		aceptar.add_theme_stylebox_override(k,estilo)
	aceptar.pressed.connect(func(): aprender.emit(elegido))
	aceptar.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	add_child(aceptar)

func _colocar(b: Button, i: int) -> void:
	b.position = POS[i]-Vector2(105,44)
	b.size = Vector2(210,123)

func controles() -> Array:
	var botones: Array = []
	botones.append_array(nodos)
	if not aceptar.disabled: botones.append(aceptar)
	return botones

func _elegir(i: int) -> void:
	elegido = T.ORDEN[i]
	actualizar(s)

func _guia(datos: Dictionary) -> String:
	if es_base: return Base.sugerir(datos.parte,datos.talentos,datos.puntos)
	return Voluntario.recomendar(datos.talentos)

func actualizar(estado: Dictionary) -> void:
	if es_base:
		estado = estado.duplicate()
		estado.talentos = estado.obras
		estado.puntos = Base.saldo(estado.veterania+estado.parte.premio,estado.obras)
	if s.is_empty() or s.get("paso")!=estado.paso or s.talentos.size()>estado.talentos.size():
		elegido = _guia(estado)
	if elegido.is_empty(): elegido=T.ORDEN[0]
	s=estado
	descripcion.text = T.NODOS[elegido][2]
	aceptar.disabled = true
	if elegido in s.talentos: aceptar.text="Construida" if es_base else "Aprendida"
	elif not es_base and s.estado!="en_curso": aceptar.text="Recluta para empezar"
	elif not T.disponible(elegido,s.talentos): aceptar.text="Ruta bloqueada"
	elif es_base:
		var coste: int = Base.NODOS[elegido][3]
		aceptar.disabled = coste>s.puntos
		aceptar.text = "Construir   ·   %d" % coste if not aceptar.disabled else "Falta %d" % (coste-s.puntos) if coste-s.puntos==1 else "Faltan %d" % (coste-s.puntos)
	elif not s.puntos: aceptar.text="Sin puntos"
	else:
		aceptar.text="Aprender   ·   1 punto"
		aceptar.disabled=false
	queue_redraw()

func _texto(t: String, p: Vector2, tam: int, color: Color, ancho: int, fuente: Font = Carta.TEXTO, centrar := false) -> void:
	while tam>17 and fuente.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>ancho: tam-=1
	draw_string(fuente,p,t,HORIZONTAL_ALIGNMENT_CENTER if centrar else HORIZONTAL_ALIGNMENT_LEFT,ancho,tam,color)

func _icono(i: int, p: Vector2, c: Color) -> void:
	if es_base:
		_icono_base(i,p,c)
		return
	match i:
		0:
			draw_arc(p,15,0,TAU,32,c,3.)
			for j in 4:
				var d := Vector2.from_angle(j*PI*.5)
				draw_line(p+d*9,p+d*23,c,3.)
			draw_circle(p,4,c)
		1:
			draw_set_transform(p,-.42)
			Iconos.fusil(self,Vector2(-30,-6),.69)
			draw_set_transform_matrix(Transform2D.IDENTITY)
		2: Iconos.pintar(self,Iconos.CORAZON,p,3)
		3:
			for j in 3:
				draw_rect(Rect2(p+Vector2(-20,j*12-16),Vector2(40,8)),c)
				draw_rect(Rect2(p+Vector2(-7 if j==1 else 4,j*12-16),Vector2(4,8)),Carta.TINTA)
		4: Iconos.pintar(self,Iconos.BALA,p,3)
		5:
			for j in [-1,0,1]: Iconos.pintar(self,Iconos.BALA,p+Vector2(j*17,abs(j)*6-4),2)

func _draw() -> void:
	if s.is_empty(): return
	_texto("Mi base" if es_base else "Voluntario",Vector2(187,258),60,PAPEL,290,Carta.TITULO)
	_texto("OBRAS  %d / 6" % s.talentos.size() if es_base else "VETERANÍA %d / %d" % [s.veterania,Voluntario.TOPE],Vector2(480,249),22,TONOS[1],300,MONO)
	_texto("%d de Veteranía" % s.puntos if es_base else "%d punto%s disponible%s" % [s.puntos,"s" if s.puntos!=1 else "","s" if s.puntos!=1 else ""],Vector2(1045,250),32,ORO,350,Carta.TEXTO,true)
	draw_rect(Rect2(188,278,819,422),Color("0e2132"))
	for i in 200:
		draw_circle(Vector2(193+i*193%808,281+(i*i*31+17*i)%410),1.+i%2,Color(.64,.83,1.,.1+.06*(i%4)))
	for j in 3: draw_arc(CENTRO,73.+j*23,0,TAU,80,Color("28445b"),1.)
	for i in POS.size():
		var p: Vector2 = POS[i]
		var origen: Vector2 = CENTRO if i%2==0 else POS[i-1]
		var tono: Color = TONOS[i/2]
		var id: String = T.ORDEN[i]
		var activo: bool = id in s.talentos
		var bloqueado: bool = not activo and not T.disponible(id,s.talentos)
		var luz := .18 if bloqueado else 1. if activo else .55
		draw_line(origen,p,Color(tono,.1),10.)
		draw_line(origen,p,Color(tono,luz),3.)
		for k in [3,5,7]: draw_circle(origen.lerp(p,k*.1),3.,Color(tono,luz))
	if es_base:
		_refugio()
	else:
		draw_texture_rect_region(Carta.RETRATOS,Rect2(262,419,106,106),Rect2(2,2,508,508))
		draw_rect(Rect2(262,419,106,106),ORO,false,3)
		_texto("Carabina" if s.mejorada else "Pistola",Vector2(204,559),26,PAPEL,222,Carta.TEXTO,true)
		_texto("%d daño  ·  %d PV" % [s.arma.dano,s.max_vida],Vector2(204,590),21,NUBE,222,Carta.TEXTO,true)
	var guia := _guia(s)
	for i in POS.size():
		var id: String = T.ORDEN[i]
		var p: Vector2 = POS[i]
		var tono: Color = TONOS[i/2]
		var activo: bool = id in s.talentos
		var bloqueado: bool = not activo and not T.disponible(id,s.talentos)
		if bloqueado: tono = Color("647f95")
		if elegido==id or nodos[i].is_hovered() or nodos[i].has_focus():
			for j in 7: draw_circle(p,43.+j*2,Color(tono,.08))
			draw_arc(p,44,0,TAU,48,PAPEL if elegido==id else tono,2.)
		draw_circle(p,36,Color("122337"))
		draw_circle(p,36,Color(tono,.32 if activo else .08))
		draw_arc(p,36,0,TAU,48,tono,4.)
		_icono(i,p,tono)
		if activo: Iconos.pintar(self,Iconos.MARCA,p+Vector2(33,-22),2)
		elif bloqueado:
			draw_rect(Rect2(p+Vector2(18,-29),Vector2(18,15)),NUBE)
			draw_arc(p+Vector2(27,-28),6,PI,TAU,12,NUBE,3.)
		elif id==guia:
			var q := p+Vector2(55,0)
			draw_colored_polygon(PackedVector2Array([q+Vector2(0,-12),q+Vector2(7,0),q+Vector2(0,12),q+Vector2(-7,0)]),ORO)
		_texto(T.NODOS[id][0],p+Vector2(-110,70),24,NUBE if bloqueado else PAPEL,220,Carta.TEXTO,true)
	var indice: int = T.ORDEN.find(elegido)
	var rama: int = indice/2
	draw_rect(Rect2(1024,278,386,422),Color("172e41"))
	draw_rect(Rect2(1024,278,386,5),TONOS[rama])
	_texto(T.RAMAS[rama].to_upper(),Vector2(1052,322),21,TONOS[rama],328,MONO)
	_texto(T.NODOS[elegido][0],Vector2(1050,369),48,PAPEL,332,Carta.TITULO)
	var previo: String = T.NODOS[elegido][1]
	var estado := "Disponible" if s.puntos else "Sin puntos"
	if elegido in s.talentos: estado="Obra permanente" if es_base else "Activa en este intento"
	elif not previo.is_empty() and not previo in s.talentos: estado="Requiere "+T.NODOS[previo][0]
	elif guia==elegido: estado="Ruta recomendada"
	if es_base:
		if Base.disponible(elegido,s.talentos) and s.puntos<Base.NODOS[elegido][3]:
			estado = "Ahorra para esta obra"
		elif estado=="Ruta recomendada":
			if elegido=="estacas" and s.parte.tramos.has(0): estado="Para resistir la brecha"
			if elegido=="botiquin" and s.parte.lider>=0: estado="Para sobrevivir al líder"
			if elegido=="almacen" and s.parte.caidos==1: estado="Para reclutar antes"
		_texto(estado,Vector2(1052,553),25,ORO,332)
		var coste: int = Base.NODOS[elegido][3]
		_texto("Coste    %d de Veteranía" % coste if elegido not in s.talentos else "Desde el próximo intento",Vector2(1052,589),22,NUBE,332)
		_texto("El rombo sugiere una obra. Puedes guardar puntos. Las mejoras duran toda la campaña.",Vector2(188,733),24,NUBE,1222)
		return
	_texto(estado,Vector2(1052,553),25,ORO,332)
	_texto("Siguiente punto a las %d bajas" % s.proxima if s.proxima else "Todos los puntos obtenidos",Vector2(1052,589),22,NUBE,332)
	_texto("El rombo dorado te guía. Las habilidades duran un intento. La Veteranía se conserva.",Vector2(188,733),24,NUBE,1222)

func _refugio() -> void:
	var p := CENTRO
	draw_rect(Rect2(p-Vector2(60,55),Vector2(120,110)),Color("112f40"))
	draw_rect(Rect2(p-Vector2(60,55),Vector2(120,110)),TONOS[1],false,3)
	draw_rect(Rect2(p+Vector2(-39,-5),Vector2(78,39)),Color("75949f"))
	draw_rect(Rect2(p+Vector2(-13,6),Vector2(26,28)),Carta.TINTA)
	for j in 5: draw_rect(Rect2(p+Vector2(-48+j*8,-7-j*6),Vector2(96-j*16,6)),ORO)
	for d in [-1,1]:
		draw_rect(Rect2(p+Vector2(26*d-6,9),Vector2(12,10)),TONOS[1] if "botiquin" in s.talentos else NUBE)
	if "estacas" in s.talentos:
		for j in 8: draw_rect(Rect2(p+Vector2(-48+j*13,23),Vector2(6,20)),ORO)
	_texto("Refugio",Vector2(204,559),29,PAPEL,222,Carta.TEXTO,true)
	_texto("Permanente",Vector2(204,590),22,TONOS[1],222,Carta.TEXTO,true)

func _icono_base(i: int,p: Vector2,c: Color) -> void:
	match i:
		0:
			for j in [-1,0,1]:
				draw_rect(Rect2(p+Vector2(13*j-4,-16),Vector2(8,33)),c)
			draw_rect(Rect2(p+Vector2(-20,-3),Vector2(40,6)),c)
		1:
			draw_set_transform(p,.65)
			draw_rect(Rect2(-4,-10,8,33),c)
			draw_rect(Rect2(-17,-18,34,13),c)
			draw_set_transform_matrix(Transform2D.IDENTITY)
		2:
			draw_rect(Rect2(p-Vector2(6,19),Vector2(12,38)),c)
			draw_rect(Rect2(p-Vector2(19,6),Vector2(38,12)),c)
		3: Iconos.pintar(self,Iconos.CORAZON,p,3)
		4: Iconos.pintar(self,Iconos.MONEDA,p,3)
		5:
			for j in [-1,1]:
				for h in [-6,7]: draw_line(p+Vector2(0,h-6),p+Vector2(17*j,h+4),c,6.)

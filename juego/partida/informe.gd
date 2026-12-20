extends Control
## Capa de presentación. El parte procede del último paso del combate.
const Sello := preload("res://vista/sellado.gd")
const Iconos := preload("res://partida/iconos.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const ORO := Color("ffbf54")
const PAPEL := Color("fff3db")
const VERDE := Color("84e7bf")
const ROJO := Color("ff8069")
const NUBE := Color("bccddb")
const TINTA := Color("0d1926")
const FONDO := Color("172b3b")
signal accion(opcion: String)
var parte := {}
var tiempo := 0.
var atajo := false
var descanso := false
var reducido := false
var listo := false
var _tono := VERDE

func _ready() -> void:
	name = "Informe"
	z_index = 6
	size = Vector2(1600,900)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for nombre in ["Principal","Repetir","Inicio","Revivir","Otra","Resumen","Base"]:
		var b := Button.new()
		b.name = nombre
		b.hide()
		add_child(b)
		b.pressed.connect(accion.emit.bind(nombre))
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		b.add_theme_font_override("font",TEXTO)
		b.add_theme_font_size_override("font_size",27)
		var destacado: bool = nombre in ["Principal","Resumen","Base"]
		for k in ["normal","hover","focus","pressed"]:
			var estilo := StyleBoxFlat.new()
			estilo.bg_color = ORO if destacado else Color("192e40")
			estilo.border_color = ORO if destacado else Color("597188")
			estilo.set_border_width_all(2)
			estilo.set_corner_radius_all(3)
			if k == "focus":
				estilo.bg_color = Color.TRANSPARENT
				estilo.border_color = PAPEL
			elif k != "normal": estilo.bg_color = estilo.bg_color.lightened(.14)
			b.add_theme_stylebox_override(k,estilo)
		for k in ["font_color","font_focus_color","font_pressed_color","font_hover_color"]:
			b.add_theme_color_override(k,TINTA if destacado else PAPEL)
	hide()

func _boton(id: String, rotulo: String, x: int, y: int, ancho: int) -> void:
	var b := get_node(id) as Button
	b.text = rotulo
	b.position = Vector2(x,y)
	b.size = Vector2(ancho,68)
	b.show()

func reiniciar() -> void:
	for b in get_children(): b.hide()
	parte = {}
	listo = false
	descanso = false
	hide()

func actualizar(datos: Dictionary, t: float, breve: bool, fijo: bool, reposo: bool) -> void:
	if parte.is_empty():
		parte = datos
		_tono = VERDE if parte.sellado else ROJO
		atajo = breve
		show()
	var fin: bool = t >= (241 if parte.sellado else 96)
	if listo and fin and descanso == reposo and reducido == fijo: return
	tiempo = t
	var cambio := listo != fin or descanso != reposo or reducido != fijo
	listo = fin
	descanso = reposo
	reducido = fijo
	if cambio:
		for b in get_children(): b.hide()
		if listo: _acciones()
	queue_redraw()

const Base := preload("res://datos/base.gd")
var obras := []
var academia_inicial := false

func actualizar_base(lista: Array) -> void:
	if lista==obras: return
	obras = lista.duplicate()
	if listo and parte.has("premio"): _boton_base()
	queue_redraw()

func _boton_base() -> void:
	var saldo := Base.saldo(parte.veterania+parte.premio,obras)
	_boton("Base","Mejorar base   ·   %d" % saldo if saldo else "Ver base    H",62 if descanso else 815,753 if descanso else 774,355)

func _acciones() -> void:
	if parte.has("premio"): _boton_base()
	if descanso:
		_boton("Resumen","Ver resumen",838,753,242)
		_boton("Repetir","R   Repetir",1100,753,212)
		_boton("Inicio","Esc   Inicio",1332,753,202)
		$Resumen.grab_focus()
		return
	_boton("Principal","Descansar" if parte.sellado else "Repetir derrota" if atajo else "Reintentar",62,774,245)
	if parte.sellado: _boton("Repetir","R   Repetir",327,774,178)
	_boton("Inicio","Esc   Inicio",525 if parte.sellado else 327,774,174)
	if parte.sellado and not reducido:
		_boton("Revivir","Ver sellado",882 if atajo else 1202 if parte.has("premio") else 1038,774,245)
	if atajo:
		_boton("Otra","Ver derrota" if parte.sellado else "Ver victoria",1149 if parte.sellado and not reducido else 1038,774,250)
	$Principal.grab_focus()

func _texto(texto: String, x: float, y: float, tam: int, color: Color, fuente: Font = TEXTO, ancho := -1, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	if ancho > 0:
		while tam > 18 and fuente.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x > ancho: tam -= 1
	draw_string(fuente,Vector2(x,y),texto,alinear,ancho,tam,color)

func _centro(texto: String, y: int, tam: int, color: Color, fuente: Font = MONO) -> void:
	_texto(texto,0,y,tam,color,fuente,1600,HORIZONTAL_ALIGNMENT_CENTER)

func _draw() -> void:
	if parte.is_empty(): return
	draw_rect(Rect2(0,821,1600,79),TINTA)
	if descanso:
		_reposo()
		return
	var entrada := smoothstep(Sello.FIN,241,tiempo) if parte.sellado else smoothstep(65.,96.,tiempo)
	if entrada <= 0.:
		_cine()
		return
	for i in 60:
		draw_rect(Rect2(0,660+i*4,1600,4),Color(TINTA,entrada*smoothstep(0,40,i)))
	draw_set_transform(Vector2(-780.*(1.-entrada),0))
	_resultado()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if entrada > .9:
		var rotulo := "ASERRADERO SELLADO" if parte.sellado else "ASERRADERO ABIERTO"
		draw_rect(Rect2(939,626,441,61),Color("0c1926f5"))
		draw_rect(Rect2(939,626,441,3),_tono)
		_texto(rotulo,940,666,25,_tono,MONO,440,HORIZONTAL_ALIGNMENT_CENTER)

func _cine() -> void:
	draw_rect(Rect2(0,0,1600,85),Color("08131e"))
	draw_rect(Rect2(0,734,1600,166),Color("08131e"))
	_texto("01   /   EL PINAR",53,54,23,ORO,MONO)
	_texto("ESPACIO   /   OMITIR",1150,54,21,NUBE,MONO,394,HORIZONTAL_ALIGNMENT_RIGHT)
	if not parte.sellado:
		_centro("El pelotón ha caído",829,68,ROJO,TITULO)
		return
	var textos := ["El Velocista ha caído","Bajando la persiana","Asegurando los cerrojos","Aserradero sellado"]
	var fase := 0 if tiempo < 78 else 1 if tiempo < Sello.CAIDA else 2 if tiempo < Sello.CIERRE else 3
	_centro(textos[fase],812,61,VERDE if fase == 3 else PAPEL,TITULO)
	for i in 3:
		draw_rect(Rect2(548+i*173,842,158,7),Color("314454"))
		var barra := clampf((tiempo-[48.,135.,170.][i])/[87.,35.,7.][i],0.,1.)
		draw_rect(Rect2(548+i*173,842,158*barra,7),VERDE if fase == 3 else ORO)

func _resultado() -> void:
	draw_rect(Rect2(-820,0,1580,900),Color("0c1926fa"))
	for i in 30:
		draw_rect(Rect2(760+i*4,0,4,900),Color(.035,.07,.12,.58*(1.-i/30.)))
	draw_rect(Rect2(0,0,9,900),_tono)
	draw_rect(Rect2(62,48,38,5),_tono)
	_texto("EL PINAR   /   RONDA 01",118,58,22,NUBE,MONO)
	var segundos: int = floori(parte.paso/60.)
	_texto("%02d:%02d" % [floori(segundos/60.),segundos%60],510,65,41,ORO,TITULO,189,HORIZONTAL_ALIGNMENT_RIGHT)
	_texto("Victoria" if parte.sellado else "Derrota",57,160,119,_tono,TITULO)
	var motivo := "El pelotón resistió el último golpe."
	var detalle := "El Velocista cayó. El acceso está a salvo."
	if not parte.sellado:
		if parte.lider < 0:
			motivo = "La horda cruzó la brecha %02d." % parte.tramo
			detalle = "Quedaban %d caminantes para llegar al duelo." % (parte.total-parte.bajas)
		elif parte.lider == 0:
			motivo = "El último zarpazo acabó con el pelotón." if parte.contraataque else "El pelotón cayó en el intercambio."
			var falta := "Faltó 1 PV" if parte.faltaron == 1 else "Faltaron %d PV" % parte.faltaron
			detalle = "El Velocista cayó. %s para sobrevivir." % falta
		else:
			motivo = "El Velocista remató al pelotón."
			detalle = "%s  ·  Al minijefe le quedaban %d PV." % [parte.ataque,parte.lider]
	_texto(motivo,62,216,34,PAPEL,TEXTO,637)
	_texto(detalle,62,257,27,NUBE,TEXTO,637)
	_texto("RESUMEN DE BATALLA",62,322,22,_tono,MONO)
	draw_rect(Rect2(324,313,375,2),Color("345064"))
	_dato(62,345,"Caminantes","%d / %d" % [parte.bajas,parte.total],PAPEL)
	_dato(388,345,"Daño infligido",str(parte.dano),PAPEL)
	_dato(62,461,"Supervivientes","%d / %d" % [parte.vivos,parte.vivos+parte.caidos],_tono)
	_dato(388,461,"Monedas disponibles" if parte.sellado else "Monedas perdidas",str(parte.monedas if parte.sellado else parte.perdidas),ORO)
	var bajas := "%d baja" % parte.caidos if parte.caidos == 1 else "%d bajas" % parte.caidos
	_texto("%s   ·   %d PV restantes   ·   %d disparos" % [bajas,parte.vida,parte.disparos],62,604,26,NUBE,TEXTO,637)
	draw_rect(Rect2(62,635,637,107),Color("152d36") if parte.sellado else Color("38232b"))
	draw_rect(Rect2(62,635,5,107),_tono)
	if parte.has("premio"):
		var nivel: int = parte.veterania+parte.premio
		var libres := Base.saldo(nivel,obras)
		var titulo := "+%d VETERANÍA   /   %d SIN GASTAR" % [parte.premio,libres] if parte.premio else "VETERANÍA MÁXIMA   /   10"
		_texto(titulo,86,673,23,ORO,MONO)
		_texto("Elige una obra en Mejorar base o guarda los puntos." if libres else "Base mejorada   ·   %d de 6 obras construidas" % obras.size(),86,718,27,PAPEL,TEXTO,590)
		var pista := "Puedes probar otra ruta del árbol." if parte.sellado else "Refuerza antes de la brecha."
		if not parte.sellado:
			if parte.talentos.is_empty(): pista = "Abre Habilidades al llegar a 6 bajas."
			elif parte.caidos==1: pista = "Reserva 31 monedas para otro Voluntario."
			elif not parte.mejorada: pista = "Prueba Pulso firme y después Carabina."
			var disponibles := int(academia_inicial)
			for meta in preload("res://datos/voluntario.gd").METAS:
				if parte.bajas>=meta: disponibles+=1
			var sin_usar: int = disponibles-preload("res://datos/voluntario.gd").gastados(parte.talentos)
			if sin_usar>1: pista = "Quedaron %d puntos de habilidad sin usar." % sin_usar
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_texto(pista,812,746,29,PAPEL,TEXTO,720,HORIZONTAL_ALIGNMENT_CENTER)
		return
	_texto("PUESTO ASEGURADO" if parte.sellado else "PARA EL SIGUIENTE INTENTO",86,673,21,_tono,MONO)
	var consejo := "Puedes descansar sin que avance el reloj."
	if not parte.sellado:
		if not parte.mejorada: consejo = "Compra la Carabina al empezar por %d monedas." % parte.precio_arma
		elif parte.vivos+parte.caidos == 1: consejo = "Recluta otro Voluntario por %d monedas." % parte.precio_refuerzo
		else: consejo = "Compra ambos refuerzos antes de la horda."
	_texto(consejo,86,718,28,PAPEL,TEXTO,590)

func _dato(x: int,y: int,nombre: String,valor: String,tono: Color) -> void:
	draw_rect(Rect2(x,y,311,105),FONDO)
	_texto(nombre,x+18,y+32,24,NUBE,TEXTO,280)
	_texto(valor,x+18,y+89,59,tono,TITULO)
	if nombre.begins_with("Monedas"): Iconos.pintar(self,Iconos.MONEDA,Vector2(x+268,y+66),3)
	if nombre == "Supervivientes": Iconos.pintar(self,Iconos.CORAZON,Vector2(x+268,y+66),3)

func _reposo() -> void:
	draw_rect(Rect2(0,687,1600,213),TINTA)
	draw_rect(Rect2(0,687,1600,4),VERDE)
	_texto("EL PINAR   /   RELOJ DETENIDO",62,741,22,VERDE,MONO)
	_texto("Descanso",59,822,85,PAPEL,TITULO)
	_texto("%d PV   ·   %d monedas" % [parte.vida,parte.monedas],397,809,32,ORO)
	draw_rect(Rect2(54,48,451,62),Color("0b1826ef"))
	Iconos.pintar(self,Iconos.MARCA,Vector2(92,78),3)
	_texto("ASERRADERO SELLADO",132,88,26,VERDE,MONO)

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
const Region=preload("res://datos/region.gd")
var zona:=0
var parte := {}
var tiempo := 0.
var atajo := false
var muestra := false
var descanso := false
var reducido := false
var listo := false
var campana_extendida := false
var campana_unica := false
var _tono := VERDE

func _ready() -> void:
	name = "Informe"
	z_index = 6
	size = Vector2(1600,900)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for nombre in ["Principal","Repetir","Inicio","Campamento","Revivir","Otra","Resumen","Base","Descubrir","Reclutar","Corredores","Avanzar","Visita","FinalCampana"]:
		var b := Button.new()
		b.name = nombre
		b.hide()
		add_child(b)
		b.pressed.connect(accion.emit.bind(nombre))
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		b.add_theme_font_override("font",TEXTO)
		b.add_theme_font_size_override("font_size",27)
		var destacado: bool = nombre in ["Principal","Campamento","Resumen","Descubrir","Reclutar","Avanzar","FinalCampana"]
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
	campana = {}
	listo = false
	descanso = false
	hide()

func actualizar(datos: Dictionary, t: float, breve: bool, fijo: bool, reposo: bool) -> void:
	if parte.is_empty():
		parte = datos
		zona=parte.get("zona",0)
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

func actualizar_base(lista: Array) -> void:
	if lista==obras: return
	obras = lista.duplicate()
	if listo and not campana_unica and parte.has("premio"): _boton_base()
	queue_redraw()

func _boton_base() -> void:
	var saldo := Base.saldo(parte.veterania+parte.premio,obras)
	var x_b := 48 if descanso else 972
	var w_b := 210 if descanso else 218
	_boton("Base","Bonus ronda · %d" % saldo if saldo else "Bonus H",x_b,753 if descanso else 774,w_b)

func _visita() -> void:
	if not campana.get("hito",0): return
	var premio:bool=campana.get("liberadas",0)>=2 and not campana.has("taller")
	_boton("Visita","Recoger mejora" if premio else "Visitar El Pinar",973,45,231)
	$Visita.add_theme_color_override("font_color",ORO if premio else VERDE)

func _acciones() -> void:
	if campana_unica:
		var titulo := "Reintentar"
		if parte.sellado: titulo = "Ver final" if zona == 11 else "Ir al Campamento"
		_boton("Principal", titulo, 62, 774, 304)
		if not parte.sellado:
			_boton("Campamento", "Campamento", 388, 774, 280)
		elif not reducido:
			_boton("Revivir", "Ver sellado", 388, 774, 280)
		$Principal.grab_focus()
		return
	_visita()
	if parte.has("premio"): _boton_base()
	if descanso:
		_boton("Resumen","Ver resumen",590,753,206)
		if parte.has("premio"):
			_boton("Campamento","Campamento ★",810,753,248)
		_boton("Repetir","R   Repetir",1072,753,210)
		_boton("Inicio","Esc   Salir" if muestra else "Esc   Inicio",1296,753,202)
		$Resumen.grab_focus()
		if not campana.is_empty(): _oferta()
		return
	_boton("Principal","Victoria final ★" if parte.sellado and zona==11 else "Ir a Piedralba" if parte.sellado and zona==2 else "Siguiente zona" if parte.sellado and zona>=3 else "Ver refuerzos" if parte.sellado and not campana.is_empty() else "Descansar" if parte.sellado else "Repetir derrota" if atajo else "Reintentar",62,774,245)
	if parte.sellado: _boton("Repetir","R   Repetir",327,774,178)
	_boton("Inicio","Esc   Salir" if muestra else "Esc   Inicio",525 if parte.sellado else 327,774,174)
	if parte.has("premio") and not atajo:
		_boton("Campamento","Campamento ★",520 if not parte.sellado else 715,774,240)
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
		if not parte.sellado and campana.has("meta"): _regreso()
		var rotulo: String = Region.CIERRES[zona].to_upper() if parte.sellado else Region.FOCOS[zona].to_upper()+(" ABIERTA" if zona==2 else " ABIERTO")
		draw_rect(Rect2(939,626,441,61),Color("0c1926f5"))
		draw_rect(Rect2(939,626,441,3),_tono)
		_texto(rotulo,940,666,25,_tono,MONO,440,HORIZONTAL_ALIGNMENT_CENTER)

func _regreso() -> void:
	draw_rect(Rect2(824,186,706,384),Color("0c1926f2"))
	draw_rect(Rect2(824,186,6,384),VERDE)
	_texto("PARA EL SIGUIENTE INTENTO",862,237,24,VERDE,MONO)
	_texto("+%d componente%s   ·   +3 méritos"%[zona+1,"s" if zona else ""],858,303,56,PAPEL,TITULO)
	_texto("Total guardado    %d componente%s   /   %d méritos"%[campana.componentes,"" if campana.componentes==1 else "s",campana.meritos],862,345,26,NUBE)
	draw_rect(Rect2(862,372,624,2),Color("365367"))
	var segundos:=floori(parte.paso/60.)
	_texto("Regreso ×12 hasta %s   %02d:%02d"%[Region.NOMBRES[zona],floori(segundos/60.),segundos%60],862,421,31,ORO)
	_texto("Los duelos se juegan a velocidad normal.",862,461,26,NUBE)
	_texto("Conservas tus obras y descubrimientos.",862,503,26,PAPEL)
	_texto("Vuelves a reclutar y a elegir habilidades.",862,539,26,PAPEL)

func _cine() -> void:
	draw_rect(Rect2(0,0,1600,85),Color("08131e"))
	draw_rect(Rect2(0,734,1600,166),Color("08131e"))
	_texto("%02d   /   %s"%[zona+1,Region.NOMBRES[zona].to_upper()],53,54,23,ORO,MONO)
	_texto("ESPACIO   /   OMITIR",1150,54,21,NUBE,MONO,394,HORIZONTAL_ALIGNMENT_RIGHT)
	if not parte.sellado:
		_centro("El pelotón ha caído",829,68,ROJO,TITULO)
		return
	var textos := [Region.LIDERES[zona]+" ha caído","Bajando la persiana","Asegurando los cerrojos",Region.CIERRES[zona]]
	var fase := 0 if tiempo < 78 else 1 if tiempo < Sello.CAIDA else 2 if tiempo < Sello.CIERRE else 3
	_centro(textos[fase],812,61,VERDE if fase == 3 else PAPEL,TITULO)
	for i in 3:
		draw_rect(Rect2(548+i*173,842,158,7),Color("314454"))
		var barra := clampf((tiempo-[48.,135.,170.][i])/[87.,35.,7.][i],0.,1.)
		draw_rect(Rect2(548+i*173,842,158*barra,7),VERDE if fase == 3 else ORO)

const TARJETA_CONSEJO := Rect2(824, 694, 706, 76)
const ANCHO_CONSEJO := 664
const TAM_CONSEJO := 26
const PISTA_HORDA := [
	"En Equipo, mejora el arma del Voluntario.",
	"La Exploradora da prioridad a los corredores.",
	"Repara el muro antes de que se abra la brecha.",
	"Refuerza el muro contra los blindados.",
	"Combina daño contra blindados y corredores.",
	"Repara el muro y reserva monedas para refuerzos.",
	"Mejora las armas para frenar a los mutantes.",
	"Combina daño en área y disparos perforantes.",
	"Refuerza el muro en el Taller del Campamento.",
	"Prueba el daño en área contra la superhorda.",
	"Revisa las especialidades de tus armas en Equipo.",
	"Usa el daño en área para contener el frente.",
]

# Solo se lee el parte. El precio indicado es el de referencia antes de descuentos.
static func consejo_derrota(datos: Dictionary) -> PackedStringArray:
	var z := int(datos.get("zona", 0))
	var lider := int(datos.lider)
	if z == 0 and datos.caidos == 1:
		return PackedStringArray([
			"Reserva %d monedas para el segundo Voluntario." % datos.precio_refuerzo,
			"Reclútalo en Unidades antes de la brecha." if lider < 0 else "Reclútalo en Unidades antes del duelo.",
		])
	var linea: String = PISTA_HORDA[z]
	if lider == 0:
		linea = "Mejora la armadura para resistir el último golpe."
	elif lider > 0:
		linea = "Mejora el daño de tus armas antes del duelo."
	if z == 3:
		return PackedStringArray([linea, "Hoguera · Clases y Equipo     Taller · Obras"])
	var paso := "En Defensas, vigila el tramo %02d." % datos.tramo
	if lider >= 0:
		paso = "Revisa Equipo en la Hoguera antes de volver."
	if datos.libres > 0:
		paso = "Te quedó un punto. Abre Habilidades con H." if datos.libres == 1 else "Te quedaron %d puntos. Abre Habilidades con H." % datos.libres
	return PackedStringArray([linea, paso])

func _resultado() -> void:
	draw_rect(Rect2(-820,0,1580,900),Color("0c1926fa"))
	for i in 30:
		draw_rect(Rect2(760+i*4,0,4,900),Color(.035,.07,.12,.58*(1.-i/30.)))
	draw_rect(Rect2(0,0,9,900),_tono)
	draw_rect(Rect2(62,48,38,5),_tono)
	_texto("%s   /   RONDA %02d"%[Region.NOMBRES[zona].to_upper(),zona+1],118,58,22,NUBE,MONO)
	var segundos: int = floori(parte.paso/60.)
	_texto("%02d:%02d" % [floori(segundos/60.),segundos%60],510,65,41,ORO,TITULO,189,HORIZONTAL_ALIGNMENT_RIGHT)
	_texto("Victoria" if parte.sellado else "Derrota",57,160,119,_tono,TITULO)
	var motivo := "El pelotón resistió el último golpe."
	var detalle: String = Region.LIDERES[zona]+" cayó. El acceso está a salvo."
	if not parte.sellado:
		if parte.lider < 0:
			motivo = "La horda cruzó la brecha %02d." % parte.tramo
			detalle = "Quedaban %d infectados para llegar al duelo." % (parte.total-parte.bajas)
			if parte.has("total_escala") and not parte.has("bajas_perimetro"):
				detalle = "Quedaban %d grupos para llegar al duelo." % (parte.total - parte.bajas)
		elif parte.lider == 0:
			motivo = "El último zarpazo acabó con el pelotón." if parte.contraataque else "El pelotón cayó en el intercambio."
			var falta := "Faltó 1 PV" if parte.faltaron == 1 else "Faltaron %d PV" % parte.faltaron
			detalle = Region.LIDERES[zona]+" cayó. %s para sobrevivir." % falta
		else:
			motivo = Region.LIDERES[zona]+" remató al pelotón."
			detalle = "%s  ·  Al líder le quedaban %d PV." % [parte.ataque,parte.lider]
	_texto(motivo,62,216,34,PAPEL,TEXTO,637)
	_texto(detalle,62,257,27,NUBE,TEXTO,637)
	_texto("RESUMEN DE BATALLA",62,322,22,_tono,MONO)
	draw_rect(Rect2(324,313,375,2),Color("345064"))
	var b_esc: int = int(parte.get("bajas_escala", parte.bajas))
	var t_esc: int = int(parte.get("total_escala", parte.total))
	var txt_inf := "%s / %s" % [Region.Mundo.formato_horda(b_esc), Region.Mundo.formato_horda(t_esc)] if t_esc >= 1000 else "%d / %d" % [parte.bajas, parte.total]
	if parte.has("bajas_perimetro"):
		txt_inf = Region.Mundo.formato_horda_exacto(b_esc)
	_dato(62,345,"Infectados" if zona else "Caminantes",txt_inf,PAPEL)
	_dato(388,345,"Daño infligido",str(parte.dano),PAPEL)
	_dato(62,461,"Supervivientes","%d / %d" % [parte.vivos,parte.vivos+parte.caidos],_tono)
	_dato(388,461,"Saldo al vencer" if parte.sellado else "Monedas perdidas",str(parte.monedas if parte.sellado else parte.perdidas),ORO)
	var bajas := "%d baja" % parte.caidos if parte.caidos == 1 else "%d bajas" % parte.caidos
	_texto("%s   ·   %d PV restantes   ·   %d disparos" % [bajas,parte.vida,parte.disparos],62,604,26,NUBE,TEXTO,637)
	draw_rect(Rect2(62,635,637,107),Color("152d36") if parte.sellado else Color("38232b"))
	draw_rect(Rect2(62,635,5,107),_tono)
	if parte.has("premio"):
		var titulo := "CAMPAMENTO LISTO  ·  COMPONENTES Y ESTRELLAS" if parte.sellado else "VUELVE AL CAMPAMENTO PARA REFORZARTE"
		_texto(titulo,86,673,22,ORO,MONO,590)
		var premio := "Usa componentes en el Taller y méritos en la Constelación."
		if parte.has("ganancia_componentes"):
			premio = "+%d componente%s   ·   +%d méritos" % [parte.ganancia_componentes, "" if parte.ganancia_componentes == 1 else "s", parte.ganancia_meritos]
			if parte.sellado: premio += "   ·   +%d monedas del líder" % parte.premio_lider
		_texto(premio,86,718,24,PAPEL,TEXTO,590)
		if campana_extendida and not parte.sellado:
			var pistas := consejo_derrota(parte)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			draw_rect(TARJETA_CONSEJO, TINTA)
			draw_rect(Rect2(TARJETA_CONSEJO.position, Vector2(5, TARJETA_CONSEJO.size.y)), ORO)
			_texto(pistas[0],846,725,TAM_CONSEJO,ORO,TEXTO,ANCHO_CONSEJO)
			_texto(pistas[1],846,756,TAM_CONSEJO,PAPEL,TEXTO,ANCHO_CONSEJO)
			return
		var pista := "Refuerza antes de la brecha."
		if parte.sellado:
			pista = Region.LIDERES[zona]+"   +%d monedas"%Despliegue.PREMIO_LIDER
			if campana.get("primera",false): pista += "    ·    +1 componente    ·    +%d méritos"%Despliegue.MERITOS
		if parte.sellado and campana_unica:
			pista = "Elige la próxima defensa en el mapa." if zona else "Descubre la Exploradora en la hoguera del Campamento."
			if zona == 11: pista = "La Reina ha caído. El valle está a salvo."
		if not parte.sellado:
			if parte.talentos.is_empty(): pista = "Al subir de nivel, abre Habilidades con H."
			elif parte.caidos==1: pista = "Reserva 31 monedas para otro Voluntario."
			elif not parte.mejorada: pista = "Sigue la ruta de Tiro hasta Carabina."
			var sin_usar: int = parte.libres
			if sin_usar>1: pista = "Perdiste %d puntos. Usa H al subir de nivel." % sin_usar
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

const Despliegue := preload("res://simulacion/despliegue.gd")
var campana := {}
var monedas := 0
var actor := preload("res://vista/cuerpos.gd").new()
var reloj_ficha := 0.

func despliegue(datos:Dictionary, saldo:int) -> void:
	if campana==datos and monedas==saldo: return
	campana=datos
	monedas=saldo
	reloj_ficha=0.
	if descanso and listo: _oferta()
	if listo: _visita()
	queue_redraw()

func _process(delta:float) -> void:
	if visible and descanso and listo and not reducido and campana.get("descubierta",false):
		reloj_ficha+=delta
		queue_redraw()

func _oferta():
	$Descubrir.hide()
	$Reclutar.hide()
	$Corredores.hide()
	$FinalCampana.hide()
	if zona==2 and not campana_extendida: return
	if zona >= 11:
		_boton("FinalCampana","Victoria final ★",272,753,304)
		$FinalCampana.grab_focus()
		return
	_boton("Avanzar","Defender "+Region.NOMBRES[zona+1],272,753,304)
	if zona >= 2:
		$Avanzar.grab_focus()
		return
	if not campana.descubierta:
		_boton("Descubrir","Descubrir   ·   1 componente",84,595,456)
		$Descubrir.grab_focus()
	elif campana.reserva.is_empty():
		var falta := Despliegue.COSTE-monedas
		_boton("Reclutar","Faltan %d monedas"%falta if falta>0 else "Reclutar   ·   %d monedas"%Despliegue.COSTE,988,595,510)
		$Reclutar.disabled=falta>0
		# La segunda pulsación permanece fuera del botón de compra con ratón y teclado.
		var foco:=get_viewport().gui_get_focus_owner()
		if foco: foco.release_focus()
	else:
		if zona==0: _boton("Corredores","Ensayar Las Eras",596,45,366)
		$Avanzar.grab_focus()

func _ficha():
	draw_rect(Rect2(0,357,1600,543),TINTA)
	draw_rect(Rect2(0,357,1600,4),VERDE)
	draw_rect(Rect2(54,48,500,62),Color("0b1826ef"))
	Iconos.pintar(self,Iconos.MARCA,Vector2(92,78),3)
	_texto(Region.NOMBRES[zona].to_upper()+"   /   DESCANSO",132,88,26,VERDE,MONO)
	draw_rect(Rect2(65,399,1470,300),FONDO)
	draw_rect(Rect2(65,399,6,300),VERDE if campana.descubierta else ORO)
	_texto("PREPARACIÓN   /   RONDA %02d"%(zona+2),85,449,23,VERDE,MONO)
	_texto("Exploradora" if campana.descubierta else "Nueva clase",82,525,81,PAPEL,TITULO)
	var contratada:bool=not campana.reserva.is_empty()
	if campana.descubierta:
		_texto("Rifle   ·   Apoyo a distancia",86,569,30,NUBE)
		_texto("EN EL PELOTÓN" if contratada else "CLASE DESCUBIERTA",85,639,27,VERDE,MONO)
		Iconos.pintar(self,Iconos.MARCA,Vector2(466,627),3)
		var t:=0. if reducido else reloj_ficha
		var tiro:=fmod(t+1.,3.2) if contratada and not reducido else 5.
		for j in 3: draw_arc(Vector2(752,550),96+j*24,0.,TAU,64,Color("28495a"),2.)
		draw_rect(Rect2(604,675,294,3),Color("4a716f"))
		actor.colocar(self,Vector2(730,676),.554,Color.WHITE)
		actor.p.soldado(t,tiro,5.,-1.,false,false,-.05,1,[],1.,t if not reducido else 10.)
		actor.soldier(false)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if tiro<.1:
			var boca:Vector2=actor.base*actor.p.muzzle
			draw_circle(boca,20,Color("ffb44664"))
			draw_line(boca,boca+actor.p.barrel*33,PAPEL,6.)
	else:
		_texto("Gasta un componente para revelarla.",86,569,27,NUBE)
		var centro:=Vector2(750,551)
		for j in 3: draw_arc(centro,92+j*21,0.,TAU,64,Color("34505b"),3.)
		for i in 12:
			var dir:=Vector2.RIGHT.rotated(TAU*i/12)
			draw_line(centro+dir*70,centro+dir*92,ORO,24)
		draw_arc(centro,62,0.,TAU,32,ORO,27.)
		_texto("?",650,584,98,PAPEL,TITULO,200,HORIZONTAL_ALIGNMENT_CENTER)
	_texto("RECURSOS",989,446,22,NUBE,MONO)
	Iconos.pintar(self,Iconos.MONEDA,Vector2(1007,492),3)
	_texto("%d monedas"%monedas,1044,507,46,ORO,TITULO)
	_texto("%d componente%s    ·    %d méritos"%[campana.componentes,"" if campana.componentes==1 else "s",campana.meritos],989,554,29,VERDE)
	if not campana.descubierta:
		_texto("El descubrimiento es permanente.",989,614,28,PAPEL)
		_texto("Reclutar después cuesta %d monedas."%Despliegue.COSTE,989,652,26,NUBE)
	elif contratada:
		_texto("Exploradora reclutada",989,614,29,PAPEL)
		_texto("Prioriza a los corredores.",989,652,26,NUBE)
	_texto("Prueba sin guardado   ·   Pulsa R para repetir el descubrimiento y la compra." if muestra else "Al repetir reinicias las tropas y las monedas. Conservas las clases, los componentes y los méritos.",62,739,25,NUBE,TEXTO,1472)
	_texto("Los méritos se reservan para las mejoras del pelotón.",62,869,22,NUBE,TEXTO,730)
	_texto("Valle Verde   ·   El Leñador ataca en tres fases" if zona else "Las Eras   ·   Primeros corredores en el segundo 22",805,869,22,VERDE,TEXTO,728,HORIZONTAL_ALIGNMENT_RIGHT)

func _piedralba() -> void:
	draw_rect(Rect2(0,342,1600,558),TINTA)
	draw_rect(Rect2(0,342,1600,4),VERDE)
	_texto("REGIÓN 02    /    DESCANSO",66,403,24,ORO,MONO)
	_texto("Piedralba",61,484,96,PAPEL,TITULO)
	_texto("Aldeas liberada",969,425,65,VERDE,TITULO,549,HORIZONTAL_ALIGNMENT_RIGHT)
	_texto("%d componentes    ·    %d méritos    ·    %d monedas"%[campana.componentes,campana.meritos,monedas],838,474,30,ORO,TEXTO,680,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		var x:=64+i*497
		draw_rect(Rect2(x,513,476,146),FONDO)
		draw_rect(Rect2(x,513,476,5),VERDE)
		Iconos.pintar(self,Iconos.MARCA,Vector2(x+45,566),3)
		_texto(Region.NOMBRES[i],x+80,584,58,PAPEL,TITULO)
		_texto(Region.CIERRES[i]+"   ·   "+Region.LIDERES[i],x+24,636,26,NUBE,TEXTO,428)
	_texto("Fin de la prueba de Aldeas. Puedes invertir la Veteranía en tu base o empezar otra expedición.",65,716,29,PAPEL)
	_texto("Repetir vuelve a El Pinar con la base y los descubrimientos permanentes.",64,868,24,NUBE)

func _descanso_mundial() -> void:
	var info_act: Dictionary = Region.Mundo.zona_info(zona)
	var reg_act: Dictionary = Region.Mundo.region_info(zona)
	draw_rect(Rect2(0,342,1600,558),TINTA)
	draw_rect(Rect2(0,342,1600,4),VERDE)
	if zona >= 11:
		_texto("ÚLTIMO BASTIÓN   /   CAMPAÑA COMPLETADA",66,403,24,ORO,MONO)
		_texto("¡La Reina ha caído!",61,484,88,VERDE,TITULO)
		_texto("El Búnker se transforma en el Centro de Mando · 24/24 lugares reconstruidos.",66,544,28,PAPEL,TEXTO,1460)
		_texto("Pulsa Victoria final ★ para ver los Créditos y comenzar una Nueva Expedición conservando tu progreso.",66,596,24,NUBE,TEXTO,1460)
		return
	var sig_info: Dictionary = Region.Mundo.zona_info(zona + 1)
	var sig_reg: Dictionary = Region.Mundo.region_info(zona + 1)
	var tag_r := "%s LIBERADA   /   SIGUIENTE REGIÓN" % str(reg_act.nombre).to_upper() if int(sig_info.region) > int(info_act.region) else "%s   /   DESCANSO ENTRE ZONAS" % str(reg_act.nombre).to_upper()
	_texto(tag_r,66,403,24,ORO,MONO)
	_texto("%02d · %s" % [zona + 2, str(sig_info.nombre)],61,484,88,PAPEL,TITULO)
	_texto("%s · %d %s" % [str(sig_reg.nombre).to_upper(), int(sig_info.carriles), "carril" if int(sig_info.carriles) == 1 else "carriles"],969,425,44,sig_reg.color,TITULO,549,HORIZONTAL_ALIGNMENT_RIGHT)
	_texto("%d comp.   ·   %d méritos   ·   %d monedas" % [int(campana.get("componentes", 0)), int(campana.get("meritos", 0)), monedas],838,474,26,ORO,TEXTO,680,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(64,518,1472,172),FONDO)
	draw_rect(Rect2(64,518,6,172),sig_reg.color)
	_texto("PRÓXIMA DEFENSA: %s (%s)" % [str(sig_info.nombre).to_upper(), str(sig_info.foco)],92,562,24,sig_reg.color,MONO,1400)
	_texto("Amenaza: %s" % str(sig_info.amenaza),92,606,27,PAPEL,TEXTO,1400)
	_texto("Líder: %s (%d PV)   ·   Enemigos: %s" % [str(sig_info.lider.nombre), int(sig_info.lider.vida), ", ".join(sig_info.enemigos).capitalize()],92,648,24,NUBE,TEXTO,1400)
	_texto("Puedes pasar por el Campamento ★ para invertir Componentes/Méritos o pulsar Defender %s para seguir." % str(sig_info.nombre),64,724,23,VERDE,TEXTO,1472)

func _reposo() -> void:
	if zona >= 2 and campana_extendida:
		_descanso_mundial()
		return
	if zona==2:
		_piedralba()
		return
	if not campana.is_empty():
		_ficha()
		return
	draw_rect(Rect2(0,687,1600,213),TINTA)
	draw_rect(Rect2(0,687,1600,4),VERDE)
	_texto("EL PINAR   /   RELOJ DETENIDO",62,741,22,VERDE,MONO)
	_texto("Descanso",59,822,85,PAPEL,TITULO)
	_texto("%d PV   ·   %d monedas" % [parte.vida,parte.monedas],397,809,32,ORO)
	draw_rect(Rect2(54,48,451,62),Color("0b1826ef"))
	Iconos.pintar(self,Iconos.MARCA,Vector2(92,78),3)
	_texto("ASERRADERO SELLADO",132,88,26,VERDE,MONO)

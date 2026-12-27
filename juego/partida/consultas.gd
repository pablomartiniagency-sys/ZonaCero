extends Control
## Consulta del pelotón y elección de habilidades. El controlador de la defensa conserva la pausa previa.
const Iconos := preload("res://partida/iconos.gd")
const Carta := preload("res://partida/carta.gd")
const TITULO := Carta.TITULO
const TEXTO := Carta.TEXTO
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const ZOMBI := preload("res://arte/zombis.png")
const ORO := Carta.ORO
const PAPEL := Carta.MARFIL
const VERDE := Carta.MENTA
const CIELO := Color("87d6ff")
const ROJO := Color("ff8c76")
const NUBE := Color("baccda")
const NEGRO := Color("0b1724")
const AZUL := Color("182e40")
const BORDE := Color("385265")
const Region=preload("res://datos/region.gd")
const Eq := preload("res://datos/equipo.gd")
const RETRATOS := preload("res://arte/equipo.png")
const PAGINAS := ["Clases","Habilidades","Estadísticas"]
const TECLAS := {KEY_C:0, KEY_H:1, KEY_D:2, KEY_S:2}
const FILTROS := ["Todo","Horda","Líder"]
const ARMAS := ["Pistola","Carabina"]
signal abrir(indice: int)
signal cerrar
signal acercar
signal aprender(id: String)
signal aprender_clase(clase: String, id: String)
var arbol := preload("res://partida/constelacion.gd").new()
var arbol_clase := preload("res://partida/arbol_clase.gd").new()
var base := preload("res://partida/arbol.gd").new(true)
var clase_hab := "voluntario"
var zoom: Button
var pagina := -1
var filtro := 0
var ejemplo := {}
var arma := 0
var reducido := false
var _tiro := 0.
var _s := {}
var _datos := {}
var _detalle := []
var _previa := false
var _reposo := false
var _fin := false
var _listo := false
var _accesos: Array[Button] = []
var _tabs: Array[Button] = []
var _clases_tabs: Array[Button] = []
var _filtros: Array[Button] = []
var _armas: Array[Button] = []
var _volver: Button
var _detalle_final: Button

func _ready() -> void:
	name = "Consultas"
	size = Vector2(1600,900)
	z_index = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		var tecla: String = ["C","H","D"][i]
		var etiqueta: String = ["Clases","Habilidades","Daño"][i]
		var acceso := _boton("Acceso"+str(i),etiqueta+"   "+tecla,[48,202,405][i],111,[144,193,127][i],50,abrir.emit.bind(i),23)
		acceso.tooltip_text = PAGINAS[i]+"  ("+tecla+")"
		_accesos.append(acceso)
		_tabs.append(_boton("Tab"+str(i),PAGINAS[i]+"    "+tecla,[188,424,716][i],108,[222,278,285][i],64,_elegir.bind(i)))
		_filtros.append(_boton("Filtro"+str(i),FILTROS[i],916+168*i,219,156,56,_filtrar.bind(i),25))
	for i in 2:
		_armas.append(_boton("Arma"+str(i),ARMAS[i],912+250*i,219,238,56,_seleccionar.bind(i),25))
	zoom = _boton("Zoom","Zoom   Z",542,111,146,50,acercar.emit,23)
	zoom.tooltip_text = "Alternar plano general y detalle del frente (Z)"
	_volver = _boton("Cerrar","Cerrar    Esc",1182,108,228,64,cerrar.emit)
	_detalle_final = _boton("Detalle","Ver estadísticas    D",1222,48,316,62,abrir.emit.bind(2))
	add_child(base)
	base.aprender.connect(aprender.emit)
	add_child(arbol)
	arbol.aprender.connect(aprender.emit)
	add_child(arbol_clase)
	arbol_clase.aprender_clase.connect(aprender_clase.emit)
	# 6 botones nativos de selector de clase encima de la constelación (nunca tapados por arbol, exactos a cualquier resolución)
	for ci in Eq.CLASES.size():
		var cl_id: String = Eq.CLASES[ci]
		var bc := _boton("ClaseTab%d" % ci, Eq.NOMBRES[cl_id], 188 + ci * 204, 177, 196, 30, _elegir_clase_hab.bind(cl_id), 17)
		bc.z_index = 6
		bc.hide()
		_clases_tabs.append(bc)
	_mostrar()

var clases_unificadas := false

func unificar_clases() -> void:
	clases_unificadas = true
	_accesos[0].hide()
	_accesos[1].tooltip_text = "Habilidades de esta expedición (H)"

func indicar(s: Dictionary) -> void:
	var rotulo := "Habilidades  H" if s.puntos==0 else "Habilidades +%d" % s.puntos
	var evolucion := preload("res://datos/voluntario.gd").disponible("centinela",s.talentos)
	if evolucion: rotulo = "Centinela   H"
	const Habilidades := preload("res://datos/habilidades_clases.gd")
	for clase in s.get("talentos_clases", {}):
		var arbol: Dictionary = Habilidades.ARBOLES[clase]
		if Habilidades.disponible(clase, arbol.nodos.back().id, s.talentos_clases[clase]):
			rotulo = arbol.evolucion_nombre + "   H"
			evolucion = true
			break
	if _accesos[1].text!=rotulo:
		_accesos[1].text=rotulo
		_estilo(_accesos[1],s.puntos>0 or evolucion)

func actualizar_arbol(s: Dictionary) -> void:
	_s=s
	if _fin:
		base.actualizar(s)
	else:
		indicar(s)
		var tc_map: Dictionary = _s.get("talentos_clases", {})
		for ci in _clases_tabs.size():
			if _clases_tabs[ci].visible:
				var cl_i: String = Eq.CLASES[ci]
				var cnt: int = int(_s.talentos.size()) if cl_i == "voluntario" else int(tc_map.get(cl_i, []).size())
				_clases_tabs[ci].text = "%s (%d)" % [str(Eq.NOMBRES[cl_i]), cnt] if cnt > 0 else str(Eq.NOMBRES[cl_i])
		if clase_hab == "voluntario":
			arbol.actualizar(s)
		else:
			arbol_clase.configurar(clase_hab, s)
	queue_redraw()

func _boton(id: String, rotulo: String, x: int, y: int, w: int, h: int, accion: Callable, tam := 28) -> Button:
	var b := Button.new()
	b.name = id
	b.text = rotulo
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.add_theme_font_override("font",TEXTO)
	b.add_theme_font_size_override("font_size",tam)
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.pressed.connect(accion)
	add_child(b)
	_estilo(b,false)
	return b

func _estilo(b: Button, elegido: bool) -> void:
	for clave in ["normal","hover","pressed","focus"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = ORO if elegido else Color("102132f7")
		estilo.border_color = ORO if elegido else Color("577188")
		if clave == "hover" or clave == "pressed":
			estilo.bg_color = estilo.bg_color.lightened(.13)
			estilo.border_color = PAPEL
		if clave == "focus":
			estilo.bg_color = Color.TRANSPARENT
			estilo.border_color = PAPEL
		estilo.set_border_width_all(3 if clave=="focus" else 2)
		estilo.set_corner_radius_all(3)
		b.add_theme_stylebox_override(clave,estilo)
	for clave in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(clave,NEGRO if elegido else PAPEL)

func situacion(fin: bool, listo: bool) -> void:
	if _fin == fin and _listo == listo: return
	_fin = fin
	if not fin:
		base.s = {}
		arbol.s = {}
	_listo = listo
	_mostrar()

func mostrar(indice: int, estado: Dictionary, datos: Dictionary, detalle: Array, previa: bool, reposo: bool) -> void:
	_s = estado
	_datos = datos
	_detalle = detalle
	_previa = previa
	_reposo = reposo
	arma = 1
	filtro = 0
	_elegir(indice)

func ocultar() -> void:
	pagina = -1
	_s = {}
	_detalle = []
	_mostrar()

func _elegir(i: int) -> void:
	if clases_unificadas and i == 0:
		cerrar.emit()
		abrir.emit(0)
		return
	pagina = i
	_tiro = 0.
	_mostrar()
	_tabs[i].grab_focus()

func _process(delta: float) -> void:
	if pagina != 1 or reducido or arbol.visible or base.visible: return
	_tiro = fmod(_tiro+delta,2.4)
	queue_redraw()

func _seleccionar(i: int) -> void:
	_tiro = 0.
	arma = i
	_mostrar()

func _filtrar(i: int) -> void:
	filtro = i
	_mostrar()

func _elegir_clase_hab(cl_id: String) -> void:
	clase_hab = cl_id
	_mostrar()

func _mostrar() -> void:
	var abierto := pagina >= 0
	mouse_filter = Control.MOUSE_FILTER_STOP if abierto else Control.MOUSE_FILTER_IGNORE
	zoom.visible = not abierto and not _fin
	_volver.visible = abierto
	_detalle_final.visible = not abierto and _fin and _listo
	for i in 3:
		_accesos[i].visible = not abierto and not _fin and (i != 0 or not clases_unificadas)
		_tabs[i].visible = abierto and (not clases_unificadas or not _fin or i == 2)
		_filtros[i].visible = pagina == 2
		if abierto: _estilo(_tabs[i],pagina == i)
		if pagina == 2: _estilo(_filtros[i],filtro == i)
	var final_base := _fin and _s.has("obras")
	_tabs[1].text = "Base    H" if final_base else "Habilidades    H"
	base.visible = pagina==1 and final_base
	if base.visible: base.actualizar(_s)
	var conocidas_h: Array = _s.get("clases_conocidas", ["voluntario"])
	if clase_hab not in conocidas_h:
		clase_hab = "voluntario"
	var mostrar_hab := pagina==1 and _s.has("talentos") and not final_base
	var mostrar_sel_clases := mostrar_hab and conocidas_h.size() > 1
	var tc_map: Dictionary = _s.get("talentos_clases", {})
	for ci in _clases_tabs.size():
		var cl_i: String = Eq.CLASES[ci]
		var vis_c: bool = mostrar_sel_clases and cl_i in conocidas_h
		_clases_tabs[ci].visible = vis_c
		if vis_c:
			var orden_c: int = conocidas_h.find(cl_i)
			_clases_tabs[ci].position = Vector2(188 + orden_c * 204, 177)
			var cnt: int = int(_s.talentos.size()) if cl_i == "voluntario" else int(tc_map.get(cl_i, []).size())
			_clases_tabs[ci].text = "%s (%d)" % [str(Eq.NOMBRES[cl_i]), cnt] if cnt > 0 else str(Eq.NOMBRES[cl_i])
			_estilo(_clases_tabs[ci], cl_i == clase_hab)
	arbol.visible = mostrar_hab and clase_hab == "voluntario"
	arbol_clase.visible = mostrar_hab and clase_hab != "voluntario"
	if arbol.visible:
		arbol.reducido = reducido
		arbol.actualizar(_s)
	if arbol_clase.visible:
		arbol_clase.reducido = reducido
		arbol_clase.configurar(clase_hab, _s)
	for i in 2:
		_armas[i].visible = pagina == 1 and not arbol.visible and not arbol_clase.visible and not base.visible
		if pagina == 1: _estilo(_armas[i],arma == i)
	queue_redraw()

func _input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	if _fin and not _listo: return
	if clases_unificadas and _fin and e.keycode in [KEY_H, KEY_C]: return
	if TECLAS.has(e.keycode):
		var i: int = TECLAS[e.keycode]
		if pagina < 0: abrir.emit(i)
		elif pagina == i: cerrar.emit()
		else: _elegir(i)
	elif pagina < 0: return
	elif e.keycode == KEY_ESCAPE: cerrar.emit()
	elif e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_TAB,KEY_UP,KEY_DOWN]:
		var grupo: Array = _tabs.filter(func(b): return b.visible)
		if pagina == 1:
			for boton in _clases_tabs:
				if boton.visible:
					grupo.append(boton)
			if arbol_clase.visible:
				grupo.append_array(arbol_clase.controles())
			else:
				grupo.append_array(base.controles() if base.visible else arbol.controles() if arbol.visible else _armas)
		if pagina == 2: grupo.append_array(_filtros)
		grupo.append(_volver)
		var sentido := -1 if e.shift_pressed or e.keycode in [KEY_LEFT,KEY_UP] else 1
		grupo[posmod(grupo.find(get_viewport().gui_get_focus_owner())+sentido,grupo.size())].grab_focus()
	elif e.keycode not in [KEY_R,KEY_SPACE,KEY_M]: return
	get_viewport().set_input_as_handled()

func _texto(t: String, x: int, y: int, tam: int, color: Color, fuente: Font = TEXTO, ancho := -1, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	if ancho > 0:
		while tam > 18 and fuente.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x > ancho: tam -= 1
	draw_string(fuente,Vector2(x,y),t,alinear,ancho,tam,color)

func _derecha(t: String, x: int, y: int, tam: int, color: Color, fuente: Font, ancho: int) -> void:
	_texto(t,x-ancho,y,tam,color,fuente,ancho,HORIZONTAL_ALIGNMENT_RIGHT)

func _placa(x: int,y: int,w: int,h: int,tono := AZUL) -> void:
	draw_rect(Rect2(x,y,w,h),tono)
	draw_rect(Rect2(x,y,w,h),BORDE,false,2)

func _retrato(x: int, y: int, lado: int, vivo := true) -> void:
	var tinta := Color.WHITE if vivo else Color("8c7d7a")
	draw_rect(Rect2(x,y,lado,lado),AZUL)
	Carta.EQUIPO.retrato(self,Rect2(x,y,lado,lado),"centinela" in _s.get("talentos",[]),tinta)
	draw_rect(Rect2(x,y,lado,lado),Color("ffdfad99"),false,2)

func _draw() -> void:
	if pagina < 0: return
	draw_rect(Rect2(0,0,1600,900),Color("030912ba"))
	draw_rect(Rect2(144,80,1328,770),Color("030912aa"))
	_placa(136,66,1328,770,NEGRO)
	draw_rect(Rect2(136,66,1328,6),ORO)
	draw_rect(Rect2(188,195,1222,2),BORDE)
	match pagina:
		0: _clases()
		1:
			if not arbol.visible and not arbol_clase.visible and not base.visible: _habilidades()
		2: _estadisticas()
	draw_rect(Rect2(188,746,1222,2),BORDE)
	var estado := "Seguirá en pausa" if _previa else "Al cerrar se reanuda el combate"
	if _s.estado == "preparacion": estado = "Preparación"
	elif _fin: estado = "Volver al descanso" if _reposo else "Volver al resumen"
	var segundos := floori(_s.paso/60.)
	_texto("%s   /   %02d:%02d" % [Region.NOMBRES[_s.get("zona",0)].to_upper(),floori(segundos/60.),segundos%60],188,800,24,ORO,MONO)
	Iconos.pintar(self,Iconos.MONEDA,Vector2(620,791),3)
	_texto(str(_s.monedas),650,803,40,PAPEL,TITULO)
	if not _fin and _s.estado != "preparacion":
		for x in [810,821]: draw_rect(Rect2(x,779,6,22),VERDE)
		_texto("PAUSA",844,799,22,VERDE,MONO)
	_derecha(estado,1410,800,26,NUBE,TEXTO,462)

func _clases() -> void:
	var voluntarios:Array=_s.defensores.filter(func(d): return not d.has("exploradora"))
	var aliado: Dictionary = _datos.aliado.duplicate()
	aliado.vida = _s.get("max_vida",aliado.vida)
	_texto("Voluntario",186,274,76,PAPEL,TITULO)
	_derecha("CLASE INICIAL    /    RONDA 01",1410,259,23,VERDE,MONO,560)
	if _s.has("talentos"):
		_placa(188,310,346,346)
		for j in 3: draw_arc(Vector2(361,478),100+j*24,0,TAU,72,BORDE,1.)
		draw_line(Vector2(233,635),Vector2(490,635),BORDE,2.)
		arbol.actor.mostrar(self,Vector2(343,637),.59,_s.talentos,0.)
	else: _retrato(188,310,346)
	_placa(550,310,860,346)
	_texto("Defensa de primera línea",582,372,51,PAPEL,TITULO)
	_texto("Dispara automáticamente y mantiene su posición.",582,415,29,NUBE)
	var armamento := "Carabina" if _s.mejorada else "Pistola"
	_texto("%d PV por soldado    ·    %s    ·    %d de 2 reclutados" % [aliado.vida,armamento,voluntarios.size()],582,459,27,ORO)
	for i in 2:
		var y := 481+i*78
		draw_rect(Rect2(582,y,794,67),NEGRO)
		_texto("PUESTO  0%d" % (i+1),603,y+42,23,NUBE,MONO)
		if voluntarios.size() > i:
			var pv: int = voluntarios[i].vida
			var tono := VERDE if pv else ROJO
			draw_rect(Rect2(825,y+27,246,14),BORDE)
			draw_rect(Rect2(825,y+27,246.*pv/aliado.vida,14),tono)
			_derecha("%d / %d PV" % [pv,aliado.vida] if pv else "Caído",1351,y+44,30,tono,TEXTO,244)
		else:
			_texto("Sin ocupar",825,y+43,27,NUBE)
			Iconos.pintar(self,Iconos.MONEDA,Vector2(1268,y+34),3)
			_derecha(str(aliado.coste if i==0 else aliado.refuerzo),1351,y+47,42,ORO,TITULO,52)
	var nota := "Usa la carta inferior para reclutar. El segundo Voluntario también dispara por su cuenta."
	if voluntarios.size() == 2: nota = "Los dos puestos comparten el arma. Cada soldado tiene su propia vida y cadencia de tiro."
	if _fin: nota = "El puesto 01 recibió los golpes primero. El segundo soldado cubre el relevo si cae el primero."
	if _s.get("campana",{}).get("descubierta",false):
		nota = "Exploradora   ·   Rifle   ·   " + ("Prioriza corredores   ·   24 de daño" if not _s.campana.reserva.is_empty() else "Disponible desde la ronda 02 por 160 monedas")
	_texto(nota,188,714,27,NUBE,TEXTO,1222)

func _habilidades() -> void:
	var base: Dictionary = _datos.arma
	var mejora: Dictionary = _datos.mejora
	var ficha: Dictionary = mejora if arma else base
	var equipada: bool = _s.mejorada == (arma == 1)
	_texto("Armamento del Voluntario",186,271,63,PAPEL,TITULO,685)
	_placa(188,310,514,346)
	_placa(720,310,690,346)
	for i in 16: draw_rect(Rect2(203+31*i,328,1,206),Color("2a4252"))
	for i in 7: draw_rect(Rect2(204,335+31*i,480,1),Color("2a4252"))
	_texto("EQUIPADA" if equipada else "MEJORA" if arma else "ARMA INICIAL",218,363,23,VERDE if equipada else ORO,MONO)
	if arma:
		draw_set_transform(Vector2(449,447),-.19)
		Iconos.fusil(self,Vector2(-180,-17),4.25)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		draw_set_transform(Vector2(443,443),-.16)
		for p in [[-104,-46,217,60,"091520"],[-86,2,70,89,"091520"],[-23,9,65,41,"091520"],[-8,10,37,29,"304858"],[-76,10,47,68,"984c2c"],[-69,14,30,56,"c57942"],[-96,-37,197,30,"9aabbb"],[-96,-37,197,8,"f3e7d2"],[70,-52,17,15,"ffbf54"],[-82,-52,28,15,"16202e"]]:
			draw_rect(Rect2(p[0],p[1],p[2],p[3]),Color(p[4]))
		draw_set_transform_matrix(Transform2D.IDENTITY)
	_texto(ARMAS[arma],217,618,64,PAPEL,TITULO)
	if arma:
		Iconos.pintar(self,Iconos.MONEDA,Vector2(607,598),3)
		_texto(str(mejora.coste),639,614,48,ORO,TITULO)
	_texto("Perforación" if arma else "Disparo simple",749,367,50,PAPEL,TITULO)
	_texto("Puede alcanzar a dos enemigos alineados." if arma else "La bala se detiene en el primer enemigo.",749,410,28,NUBE)
	# Trazado de muestra. Solo se anima el esquema, sin crear proyectiles de combate.
	var alcance: int = 1+ficha.get("perforacion",0)
	var recorrido := 300+164*(alcance-1)
	var avance := float(recorrido) if reducido else clampf((_tiro-.2)*480.,0.,recorrido)
	for i in 2:
		var x := 1088+i*164
		var desde := _tiro-.2-(300+i*164)/480.
		var golpe := 0. if reducido or desde < 0 or i>=alcance else 1.-smoothstep(0.,.24,desde)
		var tinta := Color.WHITE if i<alcance else Color("697883")
		draw_texture_rect_region(ZOMBI,Rect2(x+golpe*6,436,122,117),Rect2(4,6,311,299),tinta.lerp(ORO,golpe))
		if i<alcance: _texto("−%d" % ficha.dano,x+86,461,27,ORO,MONO)
	Iconos.pintar(self,Iconos.BALA,Vector2(795,488),4)
	draw_rect(Rect2(843,485,recorrido,5),Color("856b45"))
	draw_rect(Rect2(843,485,avance,5),ORO)
	if avance > 0 and avance < recorrido:
		draw_rect(Rect2(836+avance,482,18,11),PAPEL)
	for i in alcance: draw_rect(Rect2(1138+i*164,479,14,17),PAPEL)
	_texto("%d de daño por impacto" % ficha.dano,750,610,30,VERDE)
	_derecha(("Cada %.2f s" % (ficha.intervalo/60.)).replace(".",","),1378,610,28,NUBE,TEXTO,222)
	var nota := "La Carabina mejora a todos los Voluntarios. Se compra en la carta inferior durante el combate."
	if _s.mejorada: nota = "Carabina equipada para todo el pelotón. Las balas que ya estaban en vuelo conservan su daño."
	elif _fin: nota = "En el siguiente intento puedes comprar la Carabina en la carta inferior tras reclutar."
	_texto(nota,188,714,27,NUBE,TEXTO,1222)

func _estadisticas() -> void:
	_texto("Aporte por soldado",186,274,73,PAPEL,TITULO)
	var filas := []
	var total := 0
	var tiros := 0
	var impactos := 0
	var muertes := 0
	for d in _detalle:
		var fila := {"dano":0,"disparos":0,"impactos":0,"bajas":0}
		for grupo in ["horda","lider"]:
			if (filtro == 1 and grupo == "lider") or (filtro == 2 and grupo == "horda"): continue
			for k in fila: fila[k] += d[grupo][k]
		filas.append(fila)
		total += fila.dano
		tiros += fila.disparos
		impactos += fila.impactos
		muertes += fila.bajas
	if (clases_unificadas or filas.size() > 3) and not filas.is_empty():
		_tabla_peloton(filas, total, tiros, impactos, muertes)
		return
	_placa(188,298,600,94,Color("153336"))
	_placa(804,298,606,94,Color("342c23"))
	_texto("Daño total",208,338,38,VERDE,TITULO)
	_derecha("%d PV" % total,763,338,37,VERDE,TITULO,234)
	_texto("Suma la vida que quita cada soldado.",208,377,25,PAPEL)
	_texto("Eliminaciones",825,338,38,ORO,TITULO)
	_derecha(str(muertes),1386,338,37,ORO,TITULO,192)
	_texto("Se las lleva quien da el último golpe.",825,377,25,PAPEL)
	if filas.is_empty():
		_texto("Aún no hay soldados en el frente",188,498,48,PAPEL,TITULO,1222,HORIZONTAL_ALIGNMENT_CENTER)
		_texto("Recluta al Voluntario para iniciar la defensa.",188,545,29,NUBE,TEXTO,1222,HORIZONTAL_ALIGNMENT_CENTER)
	for i in filas.size():
		var y := 402+i*97
		var fila: Dictionary = filas[i]
		var vivo: bool = _s.defensores[i].vida > 0
		var cuota: float = float(fila.dano)/total if total else 0.
		_placa(188,y,1222,95,Color("132739"))
		var rifle:bool=_s.defensores[i].has("exploradora")
		if rifle: Iconos.pintar(self,Iconos.BALA,Vector2(236,y+48),4)
		else: _retrato(200,y+10,75,vivo)
		_texto("Exploradora" if rifle else "Voluntario 0%d" % (i+1),294,y+40,36,PAPEL,TITULO)
		_texto("En posición" if vivo else "Caído",294,y+75,23,NUBE if vivo else ROJO)
		_texto("%d PV" % fila.dano,535,y+42,30,VERDE)
		var proporcion := ("%.1f %% del daño" % (cuota*100)).replace(".",",") if total else "Sin daño"
		_derecha(proporcion,895,y+42,24,PAPEL,TEXTO,230)
		draw_rect(Rect2(535,y+59,360,14),BORDE)
		draw_rect(Rect2(535,y+59,360*cuota,14),VERDE)
		_texto("Eliminaciones",918,y+34,22,ORO,TEXTO,215,HORIZONTAL_ALIGNMENT_CENTER)
		var cuenta := "%d de %d" % [fila.bajas,muertes] if muertes else "0"
		_texto(cuenta,918,y+76,41,ORO,TITULO,215,HORIZONTAL_ALIGNMENT_CENTER)
		for j in 2:
			var x := 1135+j*130
			_texto(["Tiros","Impactos"][j],x,y+34,22,NUBE,TEXTO,130,HORIZONTAL_ALIGNMENT_CENTER)
			_texto(str([fila.disparos,fila.impactos][j]),x,y+76,40,PAPEL,TITULO,130,HORIZONTAL_ALIGNMENT_CENTER)
	if filas.size()==3: return
	var titulo := "Cómo se cuenta"
	var nota := "Si quedan 2 PV, el último tiro suma 2 de daño y 1 eliminación, aunque el arma haga más daño."
	if filtro == 2:
		titulo = Region.LIDERES[_s.get("zona",0)]
		if not _s.has("duelo"): nota = "El duelo aún no ha empezado. Aquí verás solo los disparos contra el líder."
		elif not muertes: nota = "El líder aún tiene %d PV. La eliminación se asigna al quitarle el último punto de vida." % _s.duelo.jefe.vida
		elif _s.has("zona"): nota="La eliminación se asigna al disparo que deja al líder sin vida."
		elif filas.size() == 2:
			nota = "El 01 quitó %d PV y el 02 quitó %d PV. El Voluntario 0%d dio el último golpe." % [filas[0].dano,filas[1].dano,1 if filas[0].bajas else 2]
		else: nota = "El Voluntario 01 quitó los %d PV del líder y se llevó la eliminación." % total
	elif not ejemplo.is_empty():
		titulo = "Un caminante de esta batalla"
		nota = "El 01 quitó %d PV y el 02 quitó %d PV. El 0%d dio el último golpe y se llevó la eliminación." % [ejemplo.primero,ejemplo.segundo,ejemplo.remate]
	_texto(titulo,188,653,29,CIELO)
	_derecha("%d disparos   ·   %d impactos" % [tiros,impactos],1410,653,24,NUBE,TEXTO,450)
	_texto(nota,188,705,28,PAPEL,TEXTO,1222)

func _tabla_peloton(filas: Array, total: int, tiros: int, impactos: int, bajas: int) -> void:
	var masiva := _s.has("total_escala") and filtro != 2
	_placa(188, 298, 1222, 60, Color("153336"))
	_texto("%d de daño" % total, 206, 338, 37, VERDE, TITULO, 370)
	_derecha(("%d objetivos" if masiva else "%d bajas") % bajas, 828, 336, 26, ORO, TEXTO, 250)
	_derecha("%d disparos   ·   %d impactos" % [tiros, impactos], 1384, 336, 24, PAPEL, TEXTO, 535)
	_texto("PUESTO", 204, 391, 20, NUBE, MONO)
	for j in 4:
		_derecha(["DAÑO", "APORTE", "OBJETIVOS" if masiva else "BAJAS", "TIROS"][j], [688, 1050, 1206, 1382][j], 391, 20, NUBE, MONO, 164)
	var h := mini(80, (305 if masiva else 326) / filas.size())
	if masiva and _s.has("bajas_perimetro"):
		var apoyo := Region.Mundo.formato_horda_exacto(_s.get("bajas_apoyo", 0))
		var auto := Region.Mundo.formato_horda_exacto(_s.bajas_perimetro)
		_texto("Fuera de la tabla · %s bajas por fuego de apoyo dirigido por el pelotón y %s por defensas automáticas." % [apoyo, auto], 194, 732, 22, NUBE, TEXTO, 1200)
	elif masiva:
		_texto("Cada grupo de la horda cuenta como un objetivo. El líder cuenta por separado.", 194, 732, 22, NUBE)
	var tam := mini(36, h - 8)
	for i in filas.size():
		var y := 402 + i * h
		var fila: Dictionary = filas[i]
		var d: Dictionary = _s.defensores[i]
		var clase: String = d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario")
		var indice := Eq.CLASES.find(clase)
		var lado := RETRATOS.get_size() / Vector2(3, 2)
		var celda := Rect2(Vector2(indice % 3, indice / 3) * lado, lado)
		var cuota: float = float(fila.dano) / total if total else 0.
		var centro := y + h / 2
		_placa(188, y, 1222, h - 3, Color("132739") if d.vida else Color("33232a"))
		draw_texture_rect_region(RETRATOS, Rect2(202, centro - tam / 2 - 1, tam, tam), celda, Color.WHITE if d.vida else NUBE)
		_texto(Eq.NOMBRES[clase], 252, centro + 7, 24, PAPEL, TEXTO, 220)
		if not d.vida: _texto("Baja", 466, centro + 7, 19, ROJO, MONO)
		_derecha(str(fila.dano), 688, centro + 7, 24, VERDE, MONO, 162)
		draw_rect(Rect2(722, centro - 9, 204, 14), BORDE)
		draw_rect(Rect2(722, centro - 9, 204 * cuota, 14), VERDE)
		_derecha(("%.1f %%" % (cuota * 100)).replace(".", ","), 1050, centro + 7, 21, PAPEL, MONO, 120)
		_derecha(str(fila.bajas), 1206, centro + 7, 23, ORO, MONO, 142)
		_derecha(str(fila.disparos), 1382, centro + 7, 23, NUBE, MONO, 164)

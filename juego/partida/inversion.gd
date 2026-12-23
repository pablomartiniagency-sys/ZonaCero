extends Button
const Iconos := preload("res://partida/iconos.gd")
const Carta := preload("res://partida/carta.gd")
const AZUL := Color("89ceee")
@export var refuerzo := false
var _coste := 0
var _expedicion := false
var _usos := -1
var _limite := 3
var _final := false
const Parapeto=preload("res://vista/parapeto.gd")
var _reforzado:=false
var _recuperable:=0
var _brecha:=false
var _cura := 8
var _saldo := -1
var _adquirida := false
var _dano := 0
var _vida := 0
var _faltan := false
var _anterior := -1

func _ready() -> void:
	for clave in ["normal","pressed","focus","hover","disabled"]:
		add_theme_stylebox_override(clave, StyleBoxEmpty.new())
	flat = true
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)

func configurar(config: Dictionary) -> void:
	_coste = config.aliado.refuerzo if refuerzo else config.mejora.coste
	_expedicion = config.id=="expedicion_pinar"
	if _expedicion and not refuerzo: _coste = preload("res://datos/voluntario.gd").REPARACION
	_saldo = -1
	_dano = config.mejora.dano
	_anterior = config.arma.dano
	_vida = config.aliado.vida
	accessibility_name = ("Reclutar segundo Voluntario" if refuerzo else "Equipar Carabina")+" por %d monedas" % _coste
	if _expedicion and not refuerzo: accessibility_name = "Reparar los tramos en pie por %d monedas" % _coste
	queue_redraw()

func actualizar(estado: Dictionary) -> void:
	var soldados:Array=estado.defensores.filter(func(d): return not d.has("exploradora"))
	var comprada: bool = soldados.size() == 2 if refuerzo else estado.mejorada
	var faltan: bool = estado.monedas < _coste
	var vida: int = soldados[1].vida if refuerzo and comprada else _vida
	if _expedicion:
		if _final!=("centinela" in estado.talentos):
			_final=not _final
			queue_redraw()
		if refuerzo and not comprada: vida=estado.max_vida
		if not refuerzo:
			_limite = int(estado.get("limite_reparaciones", 3))
			_coste = int(estado.get("coste_reparacion", preload("res://datos/voluntario.gd").REPARACION))
			faltan = estado.monedas < _coste
			accessibility_name = "Reparar los tramos en pie por %d monedas" % _coste
			comprada = estado.reparaciones >= _limite
			_usos = estado.reparaciones
			_cura = int(estado.get("cura_reparacion", 12 if "taller" in estado.base else 8))
			_reforzado="sacos" in estado.talentos
			_brecha=estado.tramos.has(0)
			_recuperable=0
			for pv in estado.tramos:
				if pv>0: _recuperable+=mini(_cura,estado.resistencia-pv)
			faltan = faltan or _recuperable==0
		if _saldo!=estado.monedas or not refuerzo:
			_saldo=estado.monedas
			queue_redraw()
	if _adquirida == comprada and disabled==(comprada or faltan) and _faltan == faltan and _vida == vida: return
	_adquirida = comprada
	_faltan = faltan
	_vida = vida
	disabled = comprada or faltan
	mouse_default_cursor_shape = CURSOR_ARROW if disabled else CURSOR_POINTING_HAND
	queue_redraw()

func _draw() -> void:
	var tono := Carta.MENTA if _adquirida else AZUL if refuerzo else Carta.ORO
	var activo := not disabled and (is_hovered() or has_focus())
	draw_rect(Rect2(Vector2.ZERO,size),Color("253e50") if activo else Color("172939"))
	draw_rect(Rect2(Vector2.ZERO,size),Carta.MARFIL if activo else tono,false,3)
	if _expedicion and not refuerzo:
		draw_rect(Rect2(14,14,75,75),Color("101c2a"))
		Parapeto.pintar(self,Vector2(51,80),Vector2(76,60),1.,_reforzado)
		draw_rect(Rect2(59,58,33,33),Color("0c1a21"))
		draw_rect(Rect2(71,62,8,25),Carta.MENTA)
		draw_rect(Rect2(63,70,24,8),Carta.MENTA)
		draw_string(Carta.TITULO,Vector2(103,46),"Reparar",HORIZONTAL_ALIGNMENT_LEFT,-1,38,Carta.MARFIL)
		draw_string(Carta.TEXTO,Vector2(103,79),"+%d PV en total" % _recuperable if _recuperable and not _adquirida else "+%d por tramo en pie" % _cura,HORIZONTAL_ALIGNMENT_LEFT,-1,22,tono)
		draw_rect(Rect2(13,101,311,46),Color("516070") if disabled else tono)
		var rotulo := "Reparar  ·  %d/%d" % [_limite-_usos, _limite]
		if _adquirida: rotulo="Usos agotados"
		elif not _recuperable: rotulo="Solo brechas" if _brecha else "Sin daños"
		elif _saldo<_coste: rotulo="Faltan %d" % (_coste-_saldo)
		draw_string(Carta.TEXTO,Vector2(27,133),rotulo,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Carta.MARFIL if disabled else Carta.TINTA)
		Iconos.pintar(self,Iconos.MONEDA,Vector2(231,124),3)
		draw_string(Carta.TITULO,Vector2(259,138),str(_coste),HORIZONTAL_ALIGNMENT_LEFT,-1,44,Carta.MARFIL if disabled else Carta.TINTA)
		return
	if refuerzo:
		Carta.EQUIPO.retrato(self,Rect2(14,14,75,75),_final)
	else:
		draw_rect(Rect2(14,14,75,75),Color("463126"))
		draw_set_transform(Vector2(51,54),-.56)
		Iconos.fusil(self,Vector2(-32,-8),.75)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_string(Carta.TITULO,Vector2(103,46),"Voluntario +1" if refuerzo else "Carabina",HORIZONTAL_ALIGNMENT_LEFT,-1,38,Carta.MARFIL)
	var detalle := "%d PV · Fuego propio" % _vida if refuerzo else "%d → %d · Perfora 1" % [_anterior,_dano]
	draw_string(Carta.TEXTO,Vector2(104,79),detalle,HORIZONTAL_ALIGNMENT_LEFT,-1,22,tono)
	draw_rect(Rect2(13,101,311,46),Color("1d4741") if _adquirida else Color("516070") if _faltan else tono)
	if _adquirida:
		Iconos.pintar(self,Iconos.MARCA,Vector2(58,125),2)
		draw_string(Carta.TEXTO,Vector2(82,133),"En posición" if refuerzo else "Equipada",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Carta.MENTA)
	else:
		draw_string(Carta.TEXTO,Vector2(32,133),"Faltan %d" % (_coste-_saldo) if _expedicion and _faltan else "Sin fondos" if _faltan else "Reclutar +1" if refuerzo else "Comprar arma",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Carta.MARFIL if _faltan else Carta.TINTA)
		Iconos.pintar(self,Iconos.MONEDA,Vector2(231,124),3)
		draw_string(Carta.TITULO,Vector2(259,138),str(_coste),HORIZONTAL_ALIGNMENT_LEFT,-1,44,Carta.TINTA)

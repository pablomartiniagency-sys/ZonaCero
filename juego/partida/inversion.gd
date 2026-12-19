extends Button
const Iconos := preload("res://partida/iconos.gd")
const Carta := preload("res://partida/carta.gd")
const AZUL := Color("89ceee")
@export var refuerzo := false
var _coste := 0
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
	_dano = config.mejora.dano
	_anterior = config.arma.dano
	_vida = config.aliado.vida
	accessibility_name = ("Reclutar segundo Voluntario" if refuerzo else "Equipar Carabina")+" por %d monedas" % _coste
	queue_redraw()

func actualizar(estado: Dictionary) -> void:
	var comprada: bool = estado.defensores.size() == 2 if refuerzo else estado.mejorada
	var faltan: bool = estado.monedas < _coste
	var vida: int = estado.defensores[1].vida if refuerzo and comprada else _vida
	if _adquirida == comprada and _faltan == faltan and _vida == vida: return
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
	if refuerzo:
		draw_texture_rect_region(Carta.RETRATOS,Rect2(14,14,75,75),Rect2(2,2,508,508))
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
		draw_string(Carta.TEXTO,Vector2(32,133),"Sin fondos" if _faltan else "Reclutar +1" if refuerzo else "Comprar arma",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Carta.TINTA)
		Iconos.pintar(self,Iconos.MONEDA,Vector2(231,124),3)
		draw_string(Carta.TITULO,Vector2(259,138),str(_coste),HORIZONTAL_ALIGNMENT_LEFT,-1,44,Carta.TINTA)

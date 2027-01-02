extends RefCounted
## Pies y bocas de las armas medidos en cada celda de supervivientes.png.
## El disparo y su fogonazo comparten el mismo retroceso y punto de salida.
const Campo := preload("res://../pruebas/f03_campo.gd")
const Pinar := preload("res://../pruebas/c20_pinar_campo.gd")
const Vfx := preload("res://vista/vfx_combate.gd")
const ATLAS := preload("res://arte/supervivientes.png")
const LADO := 512.
const PIES := [
	Vector2(242,495), Vector2(220,495), Vector2(216,497),
	Vector2(207,497), Vector2(199,498), Vector2(207,493)
]
const BOCAS := [
	Vector2(436,94), Vector2(404,109), Vector2(466,102),
	Vector2(458,111), Vector2(503,112), Vector2(443,124)
]
# Una cuña abierta y dos parejas en retaguardia. Cada recluta nuevo
# conserva el espacio de quienes ya disparan, incluso tras una baja.
const DESFASE_PINAR := [
	Vector2(12,-10), Vector2(-21,9), Vector2(18,3), Vector2(-17,-13),
	Vector2(2,20), Vector2(-14,15), Vector2(-12,23),
	Vector2.ZERO, Vector2(-5,0), Vector2(0,2)
]
const TINTA_SOMBRA := Color("0d111a8a")
const BOCAS_BAJAS := [Vector2(224,111),Vector2(199,114),Vector2(223,105),Vector2(218,108),Vector2(232,110),Vector2(222,112)]
const BAJOS := ["voluntario_arrodillado","exploradora_arrodillada","cazador_arrodillado","soldado_arrodillado","francotiradora_arrodillada","comando_arrodillado"]
var rodillas: Array[Texture2D] = []
var _bastion := false
var _puerto := false

func _init() -> void:
	for nombre in BAJOS:
		var ruta := ProjectSettings.globalize_path("res://../taller/c205_arte/arrodillados/"+nombre+".png")
		rodillas.append(ImageTexture.create_from_image(Image.load_from_file(ruta)))

func _agachado(d: int) -> bool:
	if _puerto: return d in [0,2,5,6,7,9,11,12,16]
	return (d%4==3 or (d%4==2 and d%12==6)) if _bastion else d in [0,2,6]

var altura := 130.
var _altura_previa := 0.
var _puestos := PackedVector2Array()
var _pies := PackedVector2Array()
var _tallas := PackedFloat32Array()
var _sombras: Array[PackedVector2Array] = []
var _orden: Array[Vector2i] = []

# Acercar por parejas y tríos, con huecos para disparar entre ellos.
# Los pies siguen dentro de los 40 px de contacto de su puesto lógico.
func _escuadra(s: Campo, d: int) -> Vector2:
	var fila := d / 4
	var col := d % 4
	var inicio := d - col
	var corte := [2,3,2,1,2,2,1,3][fila % 8] as int
	var centro := Vector2.ZERO
	var desde := 0 if col < corte else corte
	var hasta := corte if col < corte else 4
	for j in range(desde,hasta):
		centro += s.puestos[inicio+j]
	centro /= hasta-desde
	var lado := 1. if col < corte else -1.
	var ajuste := (centro-s.puestos[d]) * Vector2(.32,.23)
	ajuste.y += lado * sin(fila*2.35 + .7)*19. + cos(d*1.72)*8.
	return s.puestos[d] + ajuste.limit_length(29.)

func _preparar(s: Campo) -> void:
	if altura == _altura_previa and _puestos == s.puestos: return
	_altura_previa = altura
	_puestos = s.puestos.duplicate()
	_pies.resize(_puestos.size())
	_tallas.resize(_puestos.size())
	_sombras.resize(_puestos.size())
	_orden.clear()
	# En campaña los puestos reservados, aún vacíos, están fuera del mapa.
	var bastion := _puestos.size()==Campo.D and _puestos[-1].x >= 0.
	_bastion=bastion
	_puerto = s is Pinar and s.zona==6
	for d in _puestos.size():
		if _puestos[d].x < 0.: continue
		var pie := _puestos[d]
		if bastion:
			pie = _escuadra(s,d)
			# Evitar que dos cabezas queden superpuestas al acercar el grupo.
			for j in range(maxi(0,d-7),d):
				var delta := pie-_pies[j]
				var distancia := (delta*Vector2(1.15,1.)).length()
				if distancia < 62.:
					pie += delta.normalized()*(62.-distancia)
					pie = _puestos[d]+(pie-_puestos[d]).limit_length(30.)
		elif not _puerto:
			pie += DESFASE_PINAR[d]
		_pies[d] = pie
		_orden.append(Vector2i(roundi(pie.y),d))
		var talla := (altura*.79 if _puerto else altura)*(.945+.11*pie.y/Campo.ALTO+.034*sin(3.84*d+.3))
		_tallas[d] = talla
		var sombra := PackedVector2Array()
		for i in 16:
			sombra.append(pie + Vector2.from_angle(i*TAU/16.)*Vector2(.32,.062)*talla)
		_sombras[d] = sombra
	_orden.sort()

func _retroceso(s: Campo, d: int) -> float:
	return maxf(0., 1. - (s.paso - s.ultimo[d]) * .13)

func _boca(d: int, clase: int, giro: float) -> Vector2:
	var local: Vector2 = (BOCAS[clase] - PIES[clase]) * (_tallas[d]/484.)
	if _agachado(d): local=(BOCAS_BAJAS[clase]-Vector2(128,240))*(_tallas[d]/238.)
	return _pies[d] + local.rotated(giro)

func origen(s: Campo, d: int) -> Vector2:
	_preparar(s)
	return _boca(d,s.arma_soldado(d),-.043*_retroceso(s,d))

func soldados(c: CanvasItem, s: Campo, vista: Rect2) -> void:
	_preparar(s)
	var limite := vista.grow(altura*1.14)
	for ficha in _orden:
		if limite.has_point(_pies[ficha.y]):
			c.draw_colored_polygon(_sombras[ficha.y],TINTA_SOMBRA)
	var celda := Vector2.ONE * LADO
	for ficha in _orden:
		var d := ficha.y
		var pie := _pies[d]
		if not limite.has_point(pie): continue
		var clase := s.arma_soldado(d)
		var src := Rect2(Vector2(clase % 3, clase / 3) * LADO, celda)
		var escala := _tallas[d]/484.
		if s.salud[d] <= 0:
			c.draw_set_transform(pie, PI * .5, Vector2(.48, .92) * escala)
			c.draw_texture_rect_region(ATLAS, Rect2(-celda * .5, celda), src, Color("996660"))
			c.draw_set_transform(Vector2.ZERO)
			continue
		var golpe := _retroceso(s, d)
		var giro := -.043*golpe
		var dst := Rect2(pie - PIES[clase] * escala, celda * escala)
		if golpe > 0.:
			c.draw_set_transform(pie,giro)
			dst.position -= pie
		if _agachado(d):
			# Recortar las franjas laterales del atlas de origen de cada pose.
			var region := Rect2(24,0,211,256)
			if clase==3: region=Rect2(24,0,196,256)
			if clase==5: region=Rect2(52,0,181,256)
			var k := _tallas[d]/238.
			var origen_pie := Vector2.ZERO if golpe>0. else pie
			c.draw_texture_rect_region(rodillas[clase],Rect2(origen_pie+(region.position-Vector2(128,240))*k,region.size*k),region)
		else:
			c.draw_texture_rect_region(ATLAS, dst, src)
		if golpe > 0.: c.draw_set_transform(Vector2.ZERO)
		if golpe > .55:
			Vfx.fogonazo(c, _boca(d,clase,giro), clase, _tallas[d] * .52 * golpe)
		if s.salud[d] < 100:
			var inicio := pie + Vector2(-19, 5)
			c.draw_line(inicio, inicio + Vector2(38, 0), Color("0d1921"), 4.)
			var color := Color("81ead0") if s.salud[d] > 44 else Color("ff6953")
			c.draw_line(inicio, inicio + Vector2(.38 * s.salud[d], 0), color, 3.)

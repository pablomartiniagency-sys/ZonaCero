extends RefCounted
## Pies y bocas de las armas medidos en cada celda de supervivientes.png.
## El disparo y su fogonazo comparten el mismo retroceso y punto de salida.
const Campo := preload("res://../pruebas/f03_campo.gd")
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
var altura := 130.
var _orden: Array[Vector2i] = []
var _sombra := PackedVector2Array()

func _init() -> void:
	_sombra.resize(16)

func _retroceso(s: Campo, d: int) -> float:
	return maxf(0., 1. - (s.paso - s.ultimo[d]) * .13)

func _pie(s: Campo, d: int) -> Vector2:
	return s.puestos[d] + Vector2(sin(d*8.34),cos(d*4.82))*.078*altura - Vector2(.034, .008) * altura * _retroceso(s, d)

func origen(s: Campo, d: int) -> Vector2:
	var clase := s.arma_soldado(d)
	return _pie(s, d) + (BOCAS[clase] - PIES[clase]) * (altura / 484.)

func soldados(c: CanvasItem, s: Campo, vista: Rect2) -> void:
	var limite := vista.grow(altura)
	_orden.clear()
	for d in s.puestos.size():
		var p := _pie(s,d)
		if not limite.has_point(p): continue
		_orden.append(Vector2i(roundi(p.y), d))
		for i in _sombra.size():
			var radio := Vector2.from_angle(i * TAU / _sombra.size())
			_sombra[i] = p + radio * Vector2(.32, .062) * altura
		c.draw_colored_polygon(_sombra, Color("0d111a8a"))
	_orden.sort()
	var escala := altura / 484.
	var celda := Vector2.ONE * LADO
	for ficha in _orden:
		var d := ficha.y
		var clase := s.arma_soldado(d)
		var src := Rect2(Vector2(clase % 3, clase / 3) * LADO, celda)
		var pie := _pie(s, d)
		if s.salud[d] <= 0:
			# La silueta caída se queda sobre su propio puesto.
			c.draw_set_transform(pie, PI * .5, Vector2(.48, .92) * escala)
			c.draw_texture_rect_region(ATLAS, Rect2(-celda * .5, celda), src, Color("996660"))
			c.draw_set_transform(Vector2.ZERO)
			continue
		var dst := Rect2(pie - PIES[clase] * escala, celda * escala)
		c.draw_texture_rect_region(ATLAS, dst, src)
		var golpe := _retroceso(s, d)
		if golpe > .55:
			Vfx.fogonazo(c, origen(s, d), clase, altura * .52 * golpe)
		if s.salud[d] < 100:
			var inicio := pie + Vector2(-19, 5)
			c.draw_line(inicio, inicio + Vector2(38, 0), Color("0d1921"), 4.)
			var color := Color("81ead0") if s.salud[d] > 44 else Color("ff6953")
			c.draw_line(inicio, inicio + Vector2(.38 * s.salud[d], 0), color, 3.)

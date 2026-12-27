extends RefCounted
## Coordenadas del escenario, antes de aplicar la cámara. El umbral es compartido
## por la fachada, el suelo, las figuras, el salto del líder y los disparos.

const ASERRADERO := Rect2(1202., 161., 689., 376.)
const UMBRALES := [Vector2(1414, 516), Vector2(1464, 426), Vector2(1464, 388), Vector2(1464, 364)]
const EJES := [[590.], [484., 624.], [422., 527., 632.], [386., 468., 550., 632.]]
const ALDEAS := [Vector2(486., 544.), Vector2(442., 594.), Vector2(394., 646.)]
const CONTACTOS := [550., 516., 480.]
const TRONCOS := preload("res://arte/biblioteca/pinar/troncos.png")
const CARRO := preload("res://arte/biblioteca/pinar/carro.png")
const BOBINA := preload("res://arte/biblioteca/pinar/bobina.png")
const FAROL := preload("res://arte/biblioteca/pinar/farol.png")
const CAJA := preload("res://arte/biblioteca/pinar/caja.png")

static func carriles(tramos: int) -> int:
	return 1 if tramos <= 3 else tramos >> 1

static func centro_muro(tramos: int, tramo: int) -> Vector2:
	if tramos <= 3:
		return ALDEAS[tramo]
	var eje: float = EJES[carriles(tramos) - 1][tramo >> 1]
	return Vector2(416., eje - 8.) if tramo % 2 == 0 else Vector2(478., eje + 8.)

static func contacto(tramos: int, tramo: int) -> Vector2:
	var centro := centro_muro(tramos, tramo)
	centro.x = CONTACTOS[tramo] if tramos <= 3 else 520. + 24. * (tramo % 2)
	return centro

## El camino se ensancha desde el umbral. La tangente horizontal al entrar
## en la recta impide que una fila cambie bruscamente de dirección.
static func proyectar(muro: Vector2, salida: Vector2, u: float) -> Vector2:
	var giro := maxf(0., (u - .53) / .47)
	var x := u + .135 * giro * (1. - giro)
	return Vector2(lerpf(muro.x, salida.x, x), lerpf(muro.y, salida.y, giro * giro))

static func recorrido(tramos: int, tramo: int, id: int, distancia: float, frente: float, origen: float) -> Vector2:
	var muro := contacto(tramos, tramo)
	var n := carriles(tramos)
	var u := clampf((distancia - frente) / maxf(1., origen - frente), 0., 1.)
	var salida: Vector2 = UMBRALES[n - 1]
	# Las filas del fondo cruzan por la izquierda del vano y las cercanas por la derecha.
	salida.x += lerpf(-50., 50., float(tramo) / (tramos - 1)) + (id * 13) % 17 - 8.
	var punto := proyectar(muro, salida, u)
	if distancia < frente:
		punto.x = lerpf(298., muro.x, clampf(distancia / frente, 0., 1.))
	var desvio := Vector2((id * 23) % 35 - 17, (id * 17) % 11 - 5)
	return punto + desvio * (1. - smoothstep(.70, 1., u))

static func pie_lider(tramos: int, jefe: Dictionary, vuelo: float) -> Vector2:
	var n := carriles(tramos)
	var origen: Vector2 = UMBRALES[n - 1]
	var x: float = 304. + .91 * jefe.distancia
	var y := 614. if n == 1 else 575.
	var salto := smoothstep(0., 1., vuelo)
	var piso := origen.lerp(Vector2(x, y), salto)
	# Al cargar, encara el tramo que realmente recibe el golpe.
	if vuelo >= 1.:
		var muro := centro_muro(tramos, clampi(jefe.tramo, 0, tramos - 1))
		piso.y = lerpf(y, muro.y, 1. - smoothstep(470., 840., jefe.distancia))
	return piso

static func dibujar(canvas: CanvasItem, estado: Dictionary, luz: Color) -> void:
	var tramos: int = estado.tramos.size()
	var n := carriles(tramos)
	var ejes: Array = EJES[n - 1]
	var ancho: float = 172. if n == 1 else ejes[1] - ejes[0]
	var umbral: Vector2 = UMBRALES[n - 1]
	var anterior := PackedVector2Array()
	for borde in range(n + 1):
		var y: float = ejes[0] + (borde - .5) * ancho
		var salida := umbral + Vector2(lerpf(-84., 84., float(borde) / n), 0.)
		var camino := PackedVector2Array([Vector2(-120., y)])
		for i in 33:
			camino.append(proyectar(Vector2(505., y), salida, i / 32.))
		if borde > 0:
			var suelo := camino.duplicate()
			suelo.reverse()
			var sombra := Color("e39c4920") if n == 1 else Color("060e2048")
			canvas.draw_colored_polygon(anterior + suelo, sombra)
		anterior = camino
		if n == 1:
			_orilla_aldea(canvas, camino, borde)
		else:
			canvas.draw_polyline(camino, Color("0a0e185a"), 5.0)
			var pintura := Color("f2cf8458") if borde in [0, n] else Color("e8eef84a")
			canvas.draw_dashed_line(camino[0], camino[1], pintura, 2.5, 42.)
			for i in range(1, 33, 2):
				canvas.draw_line(camino[i], camino[i + 1], pintura, 2.5)
			for i in [3, 10, 17, 24]:
				canvas.draw_rect(Rect2(camino[i] - Vector2(3., 1.5), Vector2(6., 3.)), Color("ffd16e99"))
	if n == 1:
		_atrezo(canvas, estado.get("zona", 0))
	# Reflejo bajo la salida que desaparece al bajar la persiana.
	for i in 5:
		var p := umbral + Vector2(-14. * i, i * 6. + 2.)
		canvas.draw_rect(Rect2(p.x - 77., p.y, 154., 5.), Color(luz, luz.a * (.21 - i * .04)))
	_avisar_contacto(canvas, estado)

static func _orilla_aldea(canvas: CanvasItem, camino: PackedVector2Array, borde: int) -> void:
	# Rodadas y grava siguen el mismo giro que la horda a la salida del portal.
	var lado := 1. if borde == 0 else -1.
	for i in range(1, 32):
		var p := camino[i]
		var hacia := camino[i + 1] - p
		var grava := p + Vector2(0., (i * 13) % 19 - 9.)
		canvas.draw_rect(Rect2(grava.x, grava.y, 8 + (i * 13) % 20, 3), Color("f1ba6d60"))
		canvas.draw_rect(Rect2(grava.x + 7, grava.y + 4, 7, 3), Color("180c1a8c"))
		var surco := p + hacia.orthogonal().normalized() * 38. * lado
		canvas.draw_line(surco, surco + hacia * .80, Color("170d1846"), 8.)
		canvas.draw_line(surco + Vector2.DOWN * 5., surco + Vector2.DOWN * 5. + hacia * .66, Color("ffc8704a"), 3.)

static func _atrezo(canvas: CanvasItem, zona: int) -> void:
	if zona == 0:
		canvas.draw_texture_rect(TRONCOS, Rect2(1118., 399., 128., 128.), false, Color("cdb895"))
		canvas.draw_texture_rect(FAROL, Rect2(0., 365., 144., 144.), false)
		canvas.draw_texture_rect(CAJA, Rect2(-20., 462., 90., 90.), false, Color("dec5a4"))
		for i in 5:
			canvas.draw_circle(Vector2(96., 449.), 8. + 10. * i, Color("ff9f3b14"))
	elif zona == 1:
		canvas.draw_texture_rect(FAROL, Rect2(18., 368., 136., 136.), false, Color("f0d6b2"))
		canvas.draw_texture_rect(CAJA, Rect2(-14., 464., 88., 88.), false, Color("dec5a4"))
		canvas.draw_texture_rect(CARRO, Rect2(821., 357., 168., 168.), false, Color("e6c6ab"))
	else:
		canvas.draw_texture_rect(FAROL, Rect2(18., 368., 136., 136.), false, Color("d4c4b8"))
		canvas.draw_texture_rect(CAJA, Rect2(-14., 464., 88., 88.), false, Color("c4b2a8"))
		canvas.draw_texture_rect(BOBINA, Rect2(930., 407., 110., 110.), false, Color("b4978c"))

static func _avisar_contacto(canvas: CanvasItem, estado: Dictionary) -> void:
	var tramos: int = estado.tramos.size()
	var peligros := {}
	for z in estado.enemigos:
		if z.has("lider") or not z.has("tramo"):
			continue
		var distancia: float = z.distancia - estado.frente[z.tramo]
		if distancia < 210.:
			peligros[z.tramo] = minf(distancia, peligros.get(z.tramo, 210.))
	for i in tramos:
		var brecha: bool = estado.tramos[i] == 0
		if not brecha and not peligros.has(i):
			continue
		var pie := centro_muro(tramos, i)
		var color := Color("ff5039") if brecha else Color("ffb342")
		var intensidad := 1. if brecha else 1. - smoothstep(0., 210., peligros[i])
		var r := Rect2(pie.x - 27., pie.y + 3., 54., 7.)
		canvas.draw_rect(r.grow(6.), Color(color, intensidad * .22))
		canvas.draw_rect(r, Color(color, intensidad))
		if brecha:
			for k in 3:
				var p := pie - Vector2(42 + 21 * k, 0)
				canvas.draw_polyline(PackedVector2Array([p + Vector2(12., -10.), p, p + Vector2(12., 10.)]), color, 5.)

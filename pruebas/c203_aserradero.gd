extends RefCounted
## Aserradero de El Pinar · Fichas de los 4 niveles de C20.3.
## Alineado con pruebas/c20_reservas.gd:
##   COSTES.aserradero = [0, 1, 2, 3] Herramientas
##   Nv. 1 (0 H): +5 oro en oleadas 2–4 (tras liberar El Pinar)
##   Nv. 2 (1 H): +25 PV de resistencia inicial en los tramos del muro
##   Nv. 3 (2 H): repara +20 PV por tramo vivo al iniciar cada oleada
##   Nv. 4 (3 H): +20 PV de blindaje para todos los Voluntarios
##
## NOTA (DIRECCION_ARTISTICA.md): se han retirado los parches por código (barras
## de techo, humo de círculos lisos, chapas/focos geométricos e iconos de UI).
## Mientras se generan los 4 sprites ilustrados completos con Nano Banana, se
## dibuja únicamente el aserradero canónico limpio con sombra local.

const TEX_ASERRADERO := preload("res://arte/biblioteca/estructuras/aserradero.png")
const TEX_BANDERA := preload("res://arte/biblioteca/suministros/bandera.png")
const TEX_TRONCOS := preload("res://arte/biblioteca/pinar/troncos.png")

const SOMBRA := Color("070e14")
const ORO := Color("ffbf54")

const FICHAS := [
	{
		"nivel": 1,
		"nombre": "Aserradero recuperado",
		"coste": "Gratis en Z01",
		"bono": "+5 oro al iniciar cada oleada",
		"cambios": "Sprite final pendiente de Nano Banana",
		"acento": Color("83e7b6"),
	},
	{
		"nivel": 2,
		"nombre": "Aserradero apuntalado",
		"coste": "1 Herramienta",
		"bono": "+25 PV al muro inicial",
		"cambios": "Sprite final pendiente de Nano Banana",
		"acento": Color("ffbf54"),
	},
	{
		"nivel": 3,
		"nombre": "Carpintería activa",
		"coste": "2 Herramientas",
		"bono": "+20 PV por tramo en pie (2–4)",
		"cambios": "Sprite final pendiente de Nano Banana",
		"acento": Color("80d9ff"),
	},
	{
		"nivel": 4,
		"nombre": "Maestranza blindada",
		"coste": "3 Herramientas",
		"bono": "+20 PV por Voluntario",
		"cambios": "Sprite final pendiente de Nano Banana",
		"acento": Color("d39bff"),
	},
]

static func datos_nivel(nivel: int) -> Dictionary:
	return FICHAS[clampi(nivel, 1, 4) - 1]

static func dibujar(n: Node2D, _nivel: int, pie: Vector2, ancho: float, halo: Texture2D) -> Rect2:
	# Sombra de contacto por polígono local (no altera la matriz de cámara del padre).
	var sombra_rx := ancho * 0.50
	var sombra_ry := ancho * 0.08
	var pts := PackedVector2Array()
	for i in 16:
		var a := float(i) * TAU / 16.0
		pts.append(pie + Vector2(cos(a) * sombra_rx, sin(a) * sombra_ry - 3.0))
	n.draw_colored_polygon(pts, Color(SOMBRA, 0.56))

	var s := ancho / 747.0
	var alto := ancho * (402.0 / 747.0)
	var r := Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto)
	var sx := r.size.x / 747.0
	var sy := r.size.y / 402.0

	_sprite(n, TEX_BANDERA, Vector2(pie.x + 178.0 * s, pie.y - 308.0 * s), 52.0 * s + 8.0)
	n.draw_texture_rect(TEX_ASERRADERO, r, false)
	_sprite(n, TEX_TRONCOS, Vector2(r.position.x + 28.0 * sx, pie.y + 14.0 * sy), 116.0 * s + 16.0)
	if halo != null:
		n.draw_texture_rect(halo, Rect2(Vector2(r.position.x + 485.0 * sx, r.position.y + 188.0 * sy) - Vector2.ONE * 70.0 * sx, Vector2.ONE * 140.0 * sx), false, Color(ORO, 0.24))
	return r

static func _sprite(n: Node2D, tex: Texture2D, pie: Vector2, ancho: float, tint: Color = Color.WHITE) -> void:
	var alto := ancho * (tex.get_height() / maxf(1.0, tex.get_width()))
	n.draw_texture_rect(tex, Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto), false, tint)

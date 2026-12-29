extends RefCounted
## Aserradero de El Pinar · 5 niveles completos generados con Nano Banana (C20.3+).
## Alineado con pruebas/c20_reservas.gd (niveles jugables actuales 1–4):
##   COSTES.aserradero = [0, 1, 2, 3] Herramientas
##   Nv. 1 (0 H): +5 oro en oleadas 2–4 (tras liberar El Pinar)
##   Nv. 2 (1 H): +25 PV de resistencia inicial en los tramos del muro
##   Nv. 3 (2 H): repara +20 PV por tramo vivo al iniciar cada oleada
##   Nv. 4 (3 H): +20 PV de blindaje para todos los Voluntarios
##   Nv. 5 (Era Mando · arte preparado para expansión futura, sin efecto económico aún)
## Sprite sheet 5×1 transparente (3840×416, celdas 768×416 alineadas por base_w y baseline).

const SHEET := preload("res://arte/biblioteca/estructuras/aserradero_niveles.png")
const SOMBRA := Color("070e14")
const CELL_W := 768.0
const CELL_H := 416.0
const MAX_NIVEL := 5

const FICHAS := [
	{
		"nivel": 1,
		"nombre": "Aserradero recuperado",
		"coste": "Gratis en Z01",
		"bono": "+5 oro al iniciar cada oleada",
		"cambios": "Portón sellado, baliza verde, lona y cristales rotos",
		"acento": Color("83e7b6"),
	},
	{
		"nivel": 2,
		"nombre": "Aserradero apuntalado",
		"coste": "1 Herramienta",
		"bono": "+25 PV al muro inicial",
		"cambios": "Techo pino reparado, cristales intactos, farol y humo",
		"acento": Color("ffbf54"),
	},
	{
		"nivel": 3,
		"nombre": "Carpintería activa",
		"coste": "2 Herramientas",
		"bono": "+20 PV por tramo en pie (2–4)",
		"cambios": "Chapa nueva, cristales intactos, sierra, carro y generador",
		"acento": Color("80d9ff"),
	},
	{
		"nivel": 4,
		"nombre": "Maestranza blindada",
		"coste": "3 Herramientas",
		"bono": "+20 PV por Voluntario",
		"cambios": "Acero remachado, cristales intactos, focos y bandera",
		"acento": Color("d39bff"),
	},
	{
		"nivel": 5,
		"nombre": "Planta moderna (Era Mando)",
		"coste": "Futuro (C21+)",
		"bono": "Arte listo · sin efecto económico aún",
		"cambios": "Hormigón y acero, paneles solares, chimenea y portón blindado",
		"acento": Color("72dcff"),
	},
]

static func datos_nivel(nivel: int) -> Dictionary:
	return FICHAS[clampi(nivel, 1, MAX_NIVEL) - 1]

static func dibujar(n: Node2D, nivel: int, pie: Vector2, ancho: float, _halo: Texture2D = null) -> Rect2:
	var idx := clampi(nivel, 1, MAX_NIVEL) - 1
	# Sombra de contacto por polígono local (no altera la matriz de cámara del padre).
	var sombra_rx := ancho * 0.44
	var sombra_ry := ancho * 0.068
	var pts := PackedVector2Array()
	for i in 16:
		var a := float(i) * TAU / 16.0
		pts.append(pie + Vector2(cos(a) * sombra_rx, sin(a) * sombra_ry - 2.0))
	n.draw_colored_polygon(pts, Color(SOMBRA, 0.56))

	var alto := ancho * (CELL_H / CELL_W)
	var dest := Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto)
	var src := Rect2(float(idx) * CELL_W, 0.0, CELL_W, CELL_H)
	n.draw_texture_rect_region(SHEET, dest, src)
	return dest

extends RefCounted
## Aserradero de El Pinar · Propuesta visual en sus 4 niveles de C20.3.
## Alineado con pruebas/c20_reservas.gd:
##   COSTES.aserradero = [0, 1, 2, 3] Herramientas
##   Nv. 1 (0 H): +5 oro al iniciar cada oleada (tras liberar El Pinar)
##   Nv. 2 (1 H): +25 PV de resistencia inicial en los tramos del muro
##   Nv. 3 (2 H): repara +20 PV por tramo vivo al iniciar cada oleada
##   Nv. 4 (3 H): +20 PV de blindaje para todos los Voluntarios

const TEX_ASERRADERO := preload("res://arte/biblioteca/estructuras/aserradero.png")
const TEX_BANDERA := preload("res://arte/biblioteca/suministros/bandera.png")
const TEX_TRONCOS := preload("res://arte/biblioteca/pinar/troncos.png")
const TEX_FAROL := preload("res://arte/biblioteca/pinar/farol.png")
const TEX_CAJA := preload("res://arte/biblioteca/pinar/caja.png")
const TEX_CARRO := preload("res://arte/biblioteca/pinar/carro.png")
const TEX_BOBINA := preload("res://arte/biblioteca/pinar/bobina.png")
const TEX_GENERADOR := preload("res://arte/biblioteca/pinar/generador.png")
const TEX_PUNTAL_OK := preload("res://arte/biblioteca/barricadas/puntal_entero.png")
const TEX_MURO_OK := preload("res://arte/biblioteca/barricadas/muro_entero.png")
const TEX_GUARDIA_OK := preload("res://arte/biblioteca/barricadas/guardia_entero.png")
const TEX_SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")
const TEX_REPARAR := preload("res://arte/biblioteca/suministros/reparar.png")
const TEX_CREC := preload("res://arte/iconos/crecimiento_f6.png")

const TINTA := Color("0d1921")
const SOMBRA := Color("070e14")
const PINO := Color("83e7b6")
const ORO := Color("ffbf54")
const AZUL := Color("80d9ff")
const ACERO := Color("b6cde0")

const FICHAS := [
	{
		"nivel": 1,
		"nombre": "Aserradero recuperado",
		"coste": "0 H (al liberar Z01)",
		"bono": "+5 oro al iniciar cada oleada",
		"cambios": "Portón sellado · baliza verde · bandera · primera pila de troncos",
		"acento": Color("83e7b6"),
	},
	{
		"nivel": 2,
		"nombre": "Aserradero apuntalado",
		"coste": "1 Herramienta",
		"bono": "+25 PV al muro inicial",
		"cambios": "Techo parcheado · vigas nuevas · empalizada delantera · doble luz",
		"acento": Color("ffbf54"),
	},
	{
		"nivel": 3,
		"nombre": "Carpintería activa",
		"coste": "2 Herramientas",
		"bono": "Repara +20 PV/tramo vivo cada oleada",
		"cambios": "Muro con flejes · carro de madera · bobina · generador · sierra encendida",
		"acento": Color("80d9ff"),
	},
	{
		"nivel": 4,
		"nombre": "Maestranza blindada",
		"coste": "3 Herramientas",
		"bono": "+20 PV de blindaje a los Voluntarios",
		"cambios": "Chapas remachadas · parapeto con galones · focos dobles · escudo activo",
		"acento": Color("d39bff"),
	},
]

static func datos_nivel(nivel: int) -> Dictionary:
	return FICHAS[clampi(nivel, 1, 4) - 1]

static func dibujar(n: Node2D, nivel: int, pie: Vector2, ancho: float, halo: Texture2D) -> Rect2:
	var nv := clampi(nivel, 1, 4)
	# Sombra de contacto
	n.draw_set_transform(pie + Vector2(0, -3), 0.0, Vector2(1.0, 0.16))
	n.draw_circle(Vector2.ZERO, ancho * 0.50, Color(SOMBRA, 0.56))
	n.draw_set_transform_matrix(Transform2D.IDENTITY)

	# Bandera (detrás de la chimenea para el mástil)
	var s := ancho / 747.0
	var b_pos := Vector2(pie.x + 178.0 * s, pie.y - 266.0 * s)
	if nv >= 4:
		n.draw_line(b_pos, b_pos + Vector2(0, -56.0 * s), TINTA, 6.0 * s + 2.0)
		n.draw_line(b_pos, b_pos + Vector2(0, -56.0 * s), ACERO, 3.0 * s + 1.0)
		_sprite(n, TEX_BANDERA, b_pos + Vector2(0, -14.0 * s), 64.0 * s + 10.0, Color(1.06, 1.04, 1.08))
	else:
		_sprite(n, TEX_BANDERA, b_pos + Vector2(0, 4.0 * s), 52.0 * s + 8.0)

	# Humo ligero desde la chimenea (niveles 2–4 indican producción activa)
	if nv >= 2:
		var chim := Vector2(pie.x + 286.0 * s, pie.y - 368.0 * s)
		for i in (nv - 1):
			var puff := chim + Vector2((10.0 + i * 16.0) * s, (-14.0 - i * 15.0) * s)
			var col_h := Color(0.86, 0.90, 0.94, 0.22 - i * 0.04) if nv < 4 else Color(0.75, 0.92, 1.0, 0.26 - i * 0.04)
			n.draw_circle(puff, (13.0 + i * 6.0) * s + 3.0, col_h)

	# Base del aserradero con leve mejora de iluminación según nivel
	var tinte: Color = [Color(1.0, 0.98, 0.94), Color(1.03, 1.01, 0.96), Color(1.04, 1.04, 1.02), Color(0.98, 1.03, 1.08)][nv - 1]
	var alto := ancho * (402.0 / 747.0)
	var r := Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto)
	n.draw_texture_rect(TEX_ASERRADERO, r, false, tinte)
	var sx := r.size.x / 747.0
	var sy := r.size.y / 402.0

	# --- Portón sellado (común Nv. 1–4, reforzado en Nv. 4 con acero remachado) ---
	var porton := Rect2(r.position.x + 98.0 * sx, r.position.y + 250.0 * sy, 174.0 * sx, 138.0 * sy)
	n.draw_rect(porton, Color("1a2c33") if nv < 4 else Color("21303f"))
	var lamas := 8
	var lh := porton.size.y / float(lamas)
	for i in lamas:
		var lr := Rect2(porton.position.x + 2.0, porton.position.y + float(i) * lh + 1.0, porton.size.x - 4.0, lh - 2.0)
		var c1 := Color("36515a") if nv < 3 else (Color("486375") if nv == 3 else Color("5f768a"))
		var c2 := Color("2c444d") if nv < 3 else (Color("3a5161") if nv == 3 else Color("4a6073"))
		n.draw_rect(lr, c1 if i % 2 == 0 else c2)
		n.draw_rect(Rect2(lr.position, Vector2(lr.size.x, 1.8)), Color("7fa0b0") if nv >= 3 else Color("5c7e88"))
	var color_cerrojo: Color = PINO if nv == 1 else (ORO if nv == 2 else (AZUL if nv == 3 else Color("d39bff")))
	for cy in [0.35, 0.68]:
		var by: float = porton.position.y + porton.size.y * float(cy)
		n.draw_rect(Rect2(porton.position.x + 8.0, by - 4.5, porton.size.x - 16.0, 9.0), TINTA)
		n.draw_rect(Rect2(porton.position.x + 12.0, by - 2.5, porton.size.x - 24.0, 5.0), color_cerrojo)
	if nv >= 4:
		# Remaches y marco de acero en las esquinas del portón
		for px in [porton.position.x + 4.0, porton.end.x - 4.0]:
			for py in range(4):
				n.draw_circle(Vector2(px, porton.position.y + 16.0 + float(py) * 34.0 * sy), 2.5 * sx + 1.0, ACERO)
		n.draw_rect(porton, ACERO, false, 2.5)

	# --- Baliza sobre el portón ---
	var baliza := Vector2(r.position.x + 178.0 * sx, r.position.y + 224.0 * sy)
	_halo(n, halo, baliza, 58.0 * sx + 18.0, Color(color_cerrojo, 0.56))
	n.draw_circle(baliza, 7.5 * sx + 1.8, TINTA)
	n.draw_circle(baliza, 5.0 * sx + 1.2, color_cerrojo)
	n.draw_circle(baliza - Vector2(1.2, 1.2), 2.0 * sx + 0.6, Color("f3fff9"))

	# --- Ventanas iluminadas ---
	_halo(n, halo, Vector2(r.position.x + 485.0 * sx, r.position.y + 188.0 * sy), (70.0 + nv * 10.0) * sx, Color(ORO, 0.22 + nv * 0.05))
	_halo(n, halo, Vector2(r.position.x + 515.0 * sx, r.position.y + 292.0 * sy), (60.0 + nv * 8.0) * sx, Color(ORO, 0.18 + nv * 0.05))

	# --- Nivel 2+: Techo parcheado con tablones nuevos y doble farol ---
	if nv >= 2:
		var parche := Rect2(r.position.x + 112.0 * sx, r.position.y + 126.0 * sy, 146.0 * sx, 28.0 * sy)
		for k in 3:
			var tr := Rect2(parche.position.x, parche.position.y + float(k) * 9.0 * sy, parche.size.x, 7.5 * sy)
			n.draw_rect(tr, TINTA)
			n.draw_rect(tr.grow(-1.0), Color("8d5e37") if nv < 4 else Color("5c7084"))
			n.draw_rect(Rect2(tr.position + Vector2(1, 1), Vector2(tr.size.x - 2, 2.0)), Color("c58d58") if nv < 4 else ACERO)
		# Vigas frescas de refuerzo vertical en la fachada
		for vx in [300.0, 392.0]:
			var vr := Rect2(r.position.x + vx * sx, r.position.y + 194.0 * sy, 14.0 * sx, 190.0 * sy)
			n.draw_rect(vr, TINTA)
			n.draw_rect(vr.grow(-1.0), Color("8b5a34") if nv < 4 else Color("526577"))
		_sprite(n, TEX_FAROL, Vector2(r.end.x - 14.0 * sx, pie.y + 4.0 * sy), 58.0 * s + 10.0)
		_halo(n, halo, Vector2(r.end.x - 14.0 * sx, pie.y - 38.0 * sy), 42.0 * sx + 10.0, Color(ORO, 0.36))

	# --- Nivel 3+: Sierra iluminada, generador, carro y bobina ---
	if nv >= 3:
		var sierra := Vector2(r.position.x + 545.0 * sx, r.position.y + 322.0 * sy)
		_halo(n, halo, sierra, 62.0 * sx + 10.0, Color(ORO if nv == 3 else AZUL, 0.42))
		n.draw_texture_rect_region(TEX_REPARAR, Rect2(r.position.x + 294.0 * sx, r.position.y + 216.0 * sy, 48.0 * sx + 8.0, 48.0 * sx + 8.0), Rect2(0, 0, 128, 128))
		_sprite(n, TEX_CARRO, Vector2(r.position.x + 68.0 * sx, pie.y + 18.0 * sy), 108.0 * s + 18.0)
		_sprite(n, TEX_GENERADOR, Vector2(r.end.x + 12.0 * sx, pie.y + 16.0 * sy), 64.0 * s + 12.0)
		_sprite(n, TEX_BOBINA, Vector2(r.end.x - 58.0 * sx, pie.y + 20.0 * sy), 56.0 * s + 10.0)

	# --- Nivel 4: Chapas de acero, reflectores dobles y escudo de blindaje ---
	if nv >= 4:
		for px in [68.0, 668.0]:
			var chapa := Rect2(r.position.x + px * sx, r.position.y + 230.0 * sy, 28.0 * sx, 152.0 * sy)
			n.draw_rect(chapa, TINTA)
			n.draw_rect(chapa.grow(-1.5), Color("53697d"))
			n.draw_rect(Rect2(chapa.position + Vector2(2, 2), Vector2(4.0 * sx, chapa.size.y - 4.0)), ACERO)
		# Reflectores dobles sobre el dintel
		for rx in [335.0, 455.0]:
			var lamp := Vector2(r.position.x + rx * sx, r.position.y + 112.0 * sy)
			n.draw_rect(Rect2(lamp - Vector2(6, 5), Vector2(12, 10)), TINTA)
			n.draw_rect(Rect2(lamp - Vector2(4, 3), Vector2(8, 6)), AZUL)
			_halo(n, halo, lamp, 54.0 * sx + 12.0, Color(AZUL, 0.36))
		# Insignia de blindaje (celda 6,0 de crecimiento_f6.png)
		var cw := TEX_CREC.get_width() / 10.0
		n.draw_texture_rect_region(TEX_CREC, Rect2(r.position.x + 362.0 * sx, r.position.y + 132.0 * sy, 54.0 * sx + 10.0, 54.0 * sx + 10.0), Rect2(6.0 * cw, 0.0, cw, 64.0))

	# --- Atrezo frontal acumulativo por nivel ---
	if nv == 1:
		_sprite(n, TEX_TRONCOS, Vector2(r.position.x + 28.0 * sx, pie.y + 14.0 * sy), 116.0 * s + 16.0)
	elif nv == 2:
		_sprite(n, TEX_TRONCOS, Vector2(r.position.x + 20.0 * sx, pie.y + 16.0 * sy), 118.0 * s + 16.0)
		_sprite(n, TEX_CAJA, Vector2(r.position.x + 118.0 * sx, pie.y + 20.0 * sy), 58.0 * s + 10.0)
		_sprite(n, TEX_PUNTAL_OK, Vector2(r.position.x + 410.0 * sx, pie.y + 18.0 * sy), 130.0 * s + 20.0)
		_sprite(n, TEX_SACOS, Vector2(r.position.x + 560.0 * sx, pie.y + 20.0 * sy), 82.0 * s + 14.0)
	elif nv == 3:
		_sprite(n, TEX_MURO_OK, Vector2(r.position.x + 416.0 * sx, pie.y + 18.0 * sy), 136.0 * s + 22.0)
		_sprite(n, TEX_SACOS, Vector2(r.position.x + 296.0 * sx, pie.y + 20.0 * sy), 76.0 * s + 12.0)
	else:
		_sprite(n, TEX_GUARDIA_OK, Vector2(r.position.x + 416.0 * sx, pie.y + 18.0 * sy), 146.0 * s + 24.0)
		_sprite(n, TEX_MURO_OK, Vector2(r.position.x + 266.0 * sx, pie.y + 20.0 * sy), 124.0 * s + 18.0)

	return r

static func _halo(n: Node2D, tex: Texture2D, p: Vector2, r: float, col: Color) -> void:
	if tex == null: return
	n.draw_texture_rect(tex, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2.0), false, col)

static func _sprite(n: Node2D, tex: Texture2D, pie: Vector2, ancho: float, tint: Color = Color.WHITE) -> void:
	var alto := ancho * (tex.get_height() / maxf(1.0, tex.get_width()))
	n.draw_texture_rect(tex, Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto), false, tint)

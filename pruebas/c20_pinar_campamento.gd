extends RefCounted
## C20 · Vistas integradas de El Pinar: preparación, resultado (victoria/derrota),
## resumen de bajas, recompensas/Veteranía y campamento del asentamiento.
## Dibuja en lienzo lógico 1280×720 escalado ×1,25 al HUD 1600×900 de c20_pinar.gd.
## Solo lee la simulación (campo) y el estado de sesión; nunca modifica ni compra solo.

const TINTA := Color("0d1921")
const SOMBRA := Color("070e14")
const FONDO := Color("1a303a")
const FONDO_2 := Color("13252d")
const LINEA := Color("3c5661")
const PAPEL := Color("fff3dc")
const NIEBLA := Color("bed0d6")
const PINO := Color("83e7b6")
const ORO := Color("ffbf54")
const FUEGO := Color("ff8466")
const AZUL := Color("80d9ff")

const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")

const TEX_REFUGIO := preload("res://arte/campamento/era0_refugio.png")
const TEX_VALLE := preload("res://arte/biblioteca/fondos/valle.png")
const TEX_ASERRADERO := preload("res://arte/biblioteca/estructuras/aserradero.png")
const TEX_TORRE_CAIDA := preload("res://arte/biblioteca/estructuras/torre.png")
const TEX_PUNTAL_OK := preload("res://arte/biblioteca/barricadas/puntal_entero.png")
const TEX_PUNTAL_ROTO := preload("res://arte/biblioteca/barricadas/puntal_roto.png")
const TEX_MURO_ROTO := preload("res://arte/biblioteca/barricadas/muro_roto.png")
const TEX_TRONCOS := preload("res://arte/biblioteca/pinar/troncos.png")
const TEX_TOCON := preload("res://arte/biblioteca/pinar/tocon.png")
const TEX_PELIGRO := preload("res://arte/biblioteca/pinar/peligro.png")
const TEX_FAROL := preload("res://arte/biblioteca/pinar/farol.png")
const TEX_CAJA := preload("res://arte/biblioteca/pinar/caja.png")
const TEX_ALAMBRADA := preload("res://arte/biblioteca/pinar/alambrada.png")
const TEX_BANDERA := preload("res://arte/biblioteca/suministros/bandera.png")
const TEX_MONEDA := preload("res://arte/biblioteca/suministros/moneda.png")
const TEX_REPARAR := preload("res://arte/biblioteca/suministros/reparar.png")
const TEX_SACOS := preload("res://arte/biblioteca/habilidades/sacos.png")
const TEX_ESQUIRLAS := preload("res://arte/biblioteca/habilidades/esquirlas.png")
const TEX_PERS1 := preload("res://arte/campamento/personajes_camp_1.png")
const TEX_ROSTROS := preload("res://arte/brigada/rostros.png")
const TEX_GALONES := preload("res://arte/iconos/galones.png")
const TEX_CREC := preload("res://arte/iconos/crecimiento_f6.png")
const TEX_HUD := preload("res://arte/iconos/hud_ui_f6.png")
const TEX_VFX := preload("res://arte/vfx/vfx_combate.png")

const ROMANOS := ["", "I", "II", "III", "IV"]
const ESCALA_HUD := 1.25

# Rectángulos de interacción en coordenadas lógicas 1280×720
const FIN_BAJAS := Rect2(764, 592, 146, 50)
const FIN_RECOMP := Rect2(920, 592, 146, 50)
const FIN_CAMP := Rect2(1076, 592, 140, 50)
const FIN_REINTENTAR := Rect2(764, 650, 452, 46)

const BAJAS_RES := Rect2(726, 618, 162, 46)
const BAJAS_REC := Rect2(898, 618, 174, 46)
const BAJAS_CAMP := Rect2(1082, 618, 146, 46)

const REC_BAJAS := Rect2(762, 440, 186, 40)
const REC_CAMP := Rect2(960, 440, 262, 40)

const CAMP_VOLVER := Rect2(1022, 614, 212, 50)

const PREP_VOL := Rect2(32, 156, 392, 456)
const PREP_TOR := Rect2(444, 156, 392, 456)
const PREP_AHORRO := Rect2(856, 156, 392, 456)

var _halo: GradientTexture2D
var _torretas: Texture2D
var _n: Node2D

func _init() -> void:
	_halo = GradientTexture2D.new()
	_halo.width = 96
	_halo.height = 96
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.30, 0.65, 1.0])
	g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.0)])
	_halo.gradient = g

const BOTIQUIN := Rect2(786,544,204,138)

func hit(p_hud: Vector2, estado: String, _campo) -> String:
	var q := p_hud / ESCALA_HUD
	match estado:
		"fin":
			if FIN_BAJAS.has_point(q): return "bajas"
			if FIN_RECOMP.has_point(q): return "recompensas"
			if FIN_CAMP.has_point(q): return "campamento"
			if FIN_REINTENTAR.has_point(q): return "reiniciar"
		"bajas":
			if BAJAS_RES.has_point(q): return "fin"
			if BAJAS_REC.has_point(q): return "recompensas"
			if BAJAS_CAMP.has_point(q): return "campamento"
		"recompensas":
			if REC_BAJAS.has_point(q): return "bajas"
			if REC_CAMP.has_point(q): return "campamento"
		"campamento":
			if BOTIQUIN.has_point(q): return "botiquin"
			if CAMP_VOLVER.has_point(q): return "reiniciar"
		"preparar":
			if PREP_VOL.has_point(q): return "reclutar"
			if PREP_TOR.has_point(q): return "mejorar"
			if PREP_AHORRO.has_point(q): return "jugar"
	return ""

func dibujar(n: Node2D, estado: String, campo, sesion: Dictionary, torretas: Texture2D, aviso: String) -> void:
	_n = n
	_torretas = torretas
	_n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(ESCALA_HUD, ESCALA_HUD))
	match estado:
		"fin":
			if bool(campo.victoria):
				_p1_victoria(campo, sesion)
			else:
				_p2_derrota(campo, sesion)
		"bajas":
			_p3_bajas(campo)
		"recompensas":
			_p4_recompensas(campo, sesion)
		"campamento":
			_p5_campamento(sesion)
		"preparar":
			_p6_eleccion(campo, aviso)
	_n.draw_set_transform_matrix(Transform2D.IDENTITY)

# --- Utilidades de dibujo ---
func _fmt_tiempo(pasos: int) -> String:
	var seg := maxi(0, pasos / 60)
	return "%02d:%02d" % [seg / 60, seg % 60]

func _txt(x: float, y: float, s: String, tam: int, col: Color, fuente: Font = TEXTO, ancho: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_n.draw_string(fuente, Vector2(x, y), s, align, ancho, tam, col)

func _panel(r: Rect2, relleno: Color, borde: Color, grosor: float = 2.0, barra_sup: Color = Color(0, 0, 0, 0)) -> void:
	_n.draw_rect(Rect2(r.position + Vector2(0, 4), r.size), Color(SOMBRA, 0.55))
	_n.draw_rect(r, relleno)
	if barra_sup.a > 0.0:
		_n.draw_rect(Rect2(r.position, Vector2(r.size.x, 5.0)), barra_sup)
	_n.draw_rect(r, borde, false, grosor)

func _boton(r: Rect2, texto: String, col_fondo: Color, col_txt: Color, tam: int = 17, borde: Color = Color(0, 0, 0, 0), activo: bool = true) -> void:
	var encima := activo and r.has_point(_n.get_local_mouse_position() / ESCALA_HUD)
	var fondo := col_fondo.lightened(0.12) if encima else col_fondo
	_n.draw_rect(Rect2(r.position + Vector2(0, 3), r.size), SOMBRA)
	_n.draw_rect(r, fondo)
	_n.draw_rect(Rect2(r.position, Vector2(r.size.x, 2.0)), PAPEL if encima else Color(PAPEL, 0.28))
	if borde.a > 0.0:
		_n.draw_rect(r, borde, false, 2.0)
	_txt(r.position.x, r.position.y + r.size.y * 0.5 + tam * 0.34, texto, tam, col_txt, TEXTO, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _halo_luz(centro: Vector2, radio: float, col: Color) -> void:
	_n.draw_texture_rect(_halo, Rect2(centro - Vector2.ONE * radio, Vector2.ONE * radio * 2.0), false, col)

func _sombra_elipse(pie: Vector2, rx: float, ry: float, alfa: float = 0.48) -> void:
	_n.draw_set_transform(pie * ESCALA_HUD, 0.0, Vector2(ESCALA_HUD, ESCALA_HUD * ry / maxf(1.0, rx)))
	_n.draw_circle(Vector2.ZERO, rx, Color(SOMBRA, alfa))
	_n.draw_set_transform(Vector2.ZERO, 0.0, Vector2(ESCALA_HUD, ESCALA_HUD))

func _sprite_pie(tex: Texture2D, pie: Vector2, ancho: float, tint: Color = Color.WHITE) -> Rect2:
	var alto := ancho * (tex.get_height() / maxf(1.0, tex.get_width()))
	var r := Rect2(pie.x - ancho * 0.5, pie.y - alto, ancho, alto)
	_n.draw_texture_rect_region(tex, r, Rect2(0, 0, tex.get_width(), tex.get_height()), tint)
	return r

func _celda(tex: Texture2D, cols: int, rows: int, col: int, row: int, dest: Rect2, tint: Color = Color.WHITE) -> void:
	var cw := tex.get_width() / float(cols)
	var ch := tex.get_height() / float(rows)
	_n.draw_texture_rect_region(tex, dest, Rect2(col * cw, row * ch, cw, ch), tint)

func _torreta(nivel_idx: int, dest: Rect2, tint: Color = Color.WHITE) -> void:
	if _torretas == null:
		return
	var idx := clampi(nivel_idx, 0, 3)
	_celda(_torretas, 2, 2, idx % 2, idx / 2, dest, tint)

func _etiqueta_escena(centro_x: float, y: float, texto: String, acento: Color) -> void:
	var ancho := maxf(130.0, TEXTO.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 28.0)
	var r := Rect2(centro_x - ancho * 0.5, y, ancho, 30.0)
	_n.draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(SOMBRA, 0.65))
	_n.draw_rect(r, Color(TINTA, 0.94))
	_n.draw_rect(Rect2(r.position, Vector2(4.0, r.size.y)), acento)
	_n.draw_rect(r, acento.darkened(0.15), false, 1.5)
	_txt(r.position.x + 12.0, r.position.y + 20.0, texto, 15, PAPEL, TEXTO, r.size.x - 16.0, HORIZONTAL_ALIGNMENT_CENTER)

func _rect_discontinuo(r: Rect2, col: Color, grosor: float = 2.5, paso: float = 12.0) -> void:
	var x := r.position.x
	while x < r.end.x:
		var x2 := minf(x + paso, r.end.x)
		_n.draw_line(Vector2(x, r.position.y), Vector2(x2, r.position.y), col, grosor)
		_n.draw_line(Vector2(x, r.end.y), Vector2(x2, r.end.y), col, grosor)
		x += paso * 1.65
	var y := r.position.y
	while y < r.end.y:
		var y2 := minf(y + paso, r.end.y)
		_n.draw_line(Vector2(r.position.x, y), Vector2(r.position.x, y2), col, grosor)
		_n.draw_line(Vector2(r.end.x, y), Vector2(r.end.x, y2), col, grosor)
		y += paso * 1.65

func _fondo_cover(tex: Texture2D, tint: Color = Color.WHITE) -> void:
	_n.draw_texture_rect(tex, Rect2(0, 0, 1280, 720), false, tint)

func _dibujar_base_torreta(centro: Vector2, radio: float, tint_madera: Color) -> void:
	_n.draw_circle(centro + Vector2(0, 8), radio + 7.0, SOMBRA)
	_n.draw_circle(centro, radio + 4.0, Color("946c45").lerp(tint_madera, 0.3))
	_n.draw_circle(centro, radio - 2.0, Color("342e29"))
	_n.draw_circle(centro, radio - 10.0, Color("594132").lerp(tint_madera, 0.25))
	for i in 12:
		var p := centro + Vector2.from_angle(i * TAU / 12.0) * (radio - 6.0)
		_n.draw_circle(p, 2.5, TINTA)
		_n.draw_circle(p - Vector2.ONE, 1.2, Color("d4a467"))

func _dibujar_aserradero_recuperado(pie: Vector2, ancho: float, brillo_extra: float = 0.0) -> void:
	_sombra_elipse(pie + Vector2(0, -4), ancho * 0.48, 28.0, 0.55)
	var r := _sprite_pie(TEX_ASERRADERO, pie, ancho, Color(1.02 + brillo_extra, 1.0, 0.96))
	var sx := r.size.x / 747.0
	var sy := r.size.y / 402.0
	var porton := Rect2(r.position.x + 98.0 * sx, r.position.y + 250.0 * sy, 174.0 * sx, 138.0 * sy)
	_n.draw_rect(porton, Color("1f3339"))
	var lamas := 8
	var lh := porton.size.y / float(lamas)
	for i in lamas:
		var lr := Rect2(porton.position.x + 2.0, porton.position.y + i * lh + 1.0, porton.size.x - 4.0, lh - 2.0)
		_n.draw_rect(lr, Color("36515a") if i % 2 == 0 else Color("2c444d"))
		_n.draw_rect(Rect2(lr.position, Vector2(lr.size.x, 2.0)), Color("5c7e88"))
	for cy in [0.35, 0.68]:
		var by: float = porton.position.y + porton.size.y * float(cy)
		_n.draw_rect(Rect2(porton.position.x + 8.0, by - 5.0, porton.size.x - 16.0, 10.0), TINTA)
		_n.draw_rect(Rect2(porton.position.x + 12.0, by - 3.0, porton.size.x - 24.0, 6.0), PINO)
	var baliza := Vector2(r.position.x + 178.0 * sx, r.position.y + 224.0 * sy)
	_halo_luz(baliza, 62.0 * sx + 22.0, Color(PINO, 0.52))
	_n.draw_circle(baliza, 8.0 * sx + 2.0, TINTA)
	_n.draw_circle(baliza, 5.5 * sx + 1.5, PINO)
	_n.draw_circle(baliza - Vector2(1.5, 1.5), 2.2 * sx + 0.8, Color("eafff4"))
	_halo_luz(Vector2(r.position.x + 485.0 * sx, r.position.y + 188.0 * sy), 78.0 * sx, Color(ORO, 0.25))
	_halo_luz(Vector2(r.position.x + 515.0 * sx, r.position.y + 292.0 * sy), 66.0 * sx, Color(ORO, 0.22))

func _dibujar_cabecera(subtitulo: String, titulo: String, acento: Color, derecha: String = "") -> void:
	_n.draw_rect(Rect2(0, 0, 1280, 64), Color(TINTA, 0.96))
	_n.draw_rect(Rect2(0, 60, 1280, 4), LINEA)
	_n.draw_rect(Rect2(0, 0, 8, 64), acento)
	_txt(24, 24, subtitulo, 14, acento, MONO)
	_txt(24, 52, titulo, 30, PAPEL, TITULO)
	if not derecha.is_empty():
		_txt(760, 40, derecha, 15, NIEBLA, MONO, 496.0, HORIZONTAL_ALIGNMENT_RIGHT)

# =============================================================================
# PANTALLA 1: VICTORIA CON EL ASERRADERO RECUPERADO
# =============================================================================
func _p1_victoria(s, sesion: Dictionary) -> void:
	_fondo_cover(TEX_VALLE, Color(1.06, 0.96, 0.88))
	_n.draw_rect(Rect2(0, 0, 1280, 720), Color(0.95, 0.62, 0.30, 0.14))
	_n.draw_rect(Rect2(0, 470, 1280, 250), Color("2b2c25"))
	_n.draw_rect(Rect2(0, 470, 1280, 6), Color("586441"))
	for i in 12:
		var px: float = 28.0 + float(i) * 68.0
		_n.draw_rect(Rect2(px, 502 + (i % 3) * 28, 48, 8), Color("46372c"))
	_n.draw_rect(Rect2(130, 505, 190, 145), Color("4b392e"))
	for j in 7:
		var ty := 508.0 + float(j) * 21.0
		_n.draw_rect(Rect2(132, ty, 186, 18), Color("614736") if j % 2 == 0 else Color("563f30"))
		_n.draw_line(Vector2(132, ty), Vector2(318, ty), Color("8c6848"), 1.5)

	_dibujar_aserradero_recuperado(Vector2(368, 526), 638.0)
	_sprite_pie(TEX_BANDERA, Vector2(548, 250), 58.0)
	_sprite_pie(TEX_TRONCOS, Vector2(108, 594), 132.0)
	_sprite_pie(TEX_FAROL, Vector2(616, 558), 76.0)
	_halo_luz(Vector2(634, 512), 76.0, Color(ORO, 0.42))
	_sprite_pie(TEX_CAJA, Vector2(176, 622), 70.0)
	_dibujar_base_torreta(Vector2(398, 598), 46.0, Color("684830"))
	_torreta(int(s.nivel) - 1, Rect2(342, 554, 116, 86))
	_sprite_pie(TEX_TOCON, Vector2(262, 646), 72.0)
	_sombra_elipse(Vector2(262, 648), 38.0, 10.0)
	_celda(TEX_PERS1, 4, 2, 0, 0, Rect2(204, 502, 122, 134))
	_sprite_pie(TEX_PUNTAL_OK, Vector2(525, 628), 146.0)
	_sprite_pie(TEX_PUNTAL_OK, Vector2(656, 628), 146.0)
	_etiqueta_escena(316, 144, "ASERRADERO SELLADO  ·  ZONA 01", PINO)

	_n.draw_rect(Rect2(704, 0, 576, 720), Color(SOMBRA, 0.56))
	var derecha := "INTENTO %d · SEMILLA %d" % [maxi(1, int(sesion.get("intentos", 1))), int(sesion.get("semilla", 19026))]
	_dibujar_cabecera("ZONA 01  ·  EL PINAR  ·  RESULTADO", "VICTORIA EN EL PINAR", PINO, derecha)

	var p := Rect2(736, 82, 508, 626)
	_panel(p, Color(TINTA, 0.96), PINO.darkened(0.15), 2.5, PINO)
	_txt(p.position.x + 28, p.position.y + 38, "EXPEDICIÓN COMPLETADA", 15, PINO, MONO)
	_txt(p.position.x + 28, p.position.y + 88, "Aserradero recuperado", 48, PAPEL, TITULO)
	_txt(p.position.x + 28, p.position.y + 120, "El Velocista ha caído y el portón queda", 18, NIEBLA)
	_txt(p.position.x + 28, p.position.y + 144, "sellado para el Refugio.", 18, NIEBLA)

	var propias := int(s.total_apoyo())
	var pel := maxi(0, int(s.bajas) - propias)
	var metricas := [
		["TIEMPO", _fmt_tiempo(int(s.paso)), "4 oleadas + líder", PAPEL],
		["BAJAS TOTALES", "%d / %d" % [int(s.bajas), int(s.TOTAL)], "%d pelotón · %d apoyo" % [pel, propias], PINO],
		["PELOTÓN EN PIE", "%d / %d" % [int(s.aliados), int(s.reclutas)], "Voluntarios vivos", PINO],
		["BRECHAS", str(int(s.brechas)), "Fortificación sostenida", ORO],
	]
	var cw := 218.0
	var ch := 98.0
	for i in 4:
		var col_i: int = i % 2
		var row_i: int = i / 2
		var cr := Rect2(p.position.x + 28 + col_i * (cw + 16), p.position.y + 168 + row_i * (ch + 14), cw, ch)
		_n.draw_rect(cr, FONDO)
		_n.draw_rect(Rect2(cr.position, Vector2(4, cr.size.y)), metricas[i][3] as Color)
		_txt(cr.position.x + 14, cr.position.y + 26, str(metricas[i][0]), 14, NIEBLA, MONO)
		_txt(cr.position.x + 14, cr.position.y + 66, str(metricas[i][1]), 36, metricas[i][3] as Color, TITULO)
		_txt(cr.position.x + 14, cr.position.y + 88, str(metricas[i][2]), 15, NIEBLA)

	var br := Rect2(p.position.x + 28, p.position.y + 402, 452, 72)
	_n.draw_rect(br, FONDO_2)
	_n.draw_rect(br, LINEA, false, 1.5)
	_n.draw_texture_rect(TEX_MONEDA, Rect2(br.position.x + 12, br.position.y + 19, 34, 34), false)
	_txt(br.position.x + 54, br.position.y + 43, "%d oro" % int(s.oro), 20, ORO)
	_n.draw_texture_rect(TEX_REPARAR, Rect2(br.position.x + 146, br.position.y + 19, 34, 34), false)
	_txt(br.position.x + 188, br.position.y + 43, "+%d Herram." % int(s.herramientas), 20, AZUL)
	_celda(TEX_GALONES, 4, 2, 0, 0, Rect2(br.position.x + 306, br.position.y + 19, 34, 34))
	_txt(br.position.x + 348, br.position.y + 43, "+%d Méritos" % int(s.meritos), 20, PINO)

	_boton(FIN_BAJAS, "Bajas [B]", FONDO, PAPEL, 16, LINEA)
	_boton(FIN_RECOMP, "Recompensas [V]", FONDO, PAPEL, 16, LINEA)
	_boton(FIN_CAMP, "Campamento [C]", ORO, TINTA, 16)
	_boton(FIN_REINTENTAR, "Nuevo intento en El Pinar  [Enter]", FONDO_2, PAPEL, 17, PINO.darkened(0.15))

# =============================================================================
# PANTALLA 2: DERROTA CON LA FORTIFICACIÓN DAÑADA
# =============================================================================
func _p2_derrota(s, sesion: Dictionary) -> void:
	_fondo_cover(TEX_VALLE, Color(0.56, 0.58, 0.72))
	_n.draw_rect(Rect2(0, 0, 1280, 720), Color(0.32, 0.10, 0.10, 0.20))
	_n.draw_rect(Rect2(0, 470, 1280, 250), Color("1e2024"))
	_n.draw_rect(Rect2(0, 470, 1280, 6), Color("3c3430"))
	for i in 10:
		_n.draw_rect(Rect2(20 + i * 76, 514 + (i % 3) * 24, 52, 7), Color("2b2321"))

	_sprite_pie(TEX_ASERRADERO, Vector2(262, 490), 392.0, Color(0.76, 0.72, 0.78))
	_halo_luz(Vector2(159, 396), 62.0, Color("ff4433", 0.62))
	_sombra_elipse(Vector2(506, 540), 150.0, 24.0, 0.58)
	_sprite_pie(TEX_TORRE_CAIDA, Vector2(512, 546), 368.0, Color(0.92, 0.84, 0.82))
	_sprite_pie(TEX_ALAMBRADA, Vector2(138, 566), 116.0, Color(0.85, 0.80, 0.80))
	_dibujar_base_torreta(Vector2(304, 562), 42.0, Color("4a2e28"))
	_torreta(int(s.nivel) - 1, Rect2(252, 522, 108, 78), Color(1.06, 0.80, 0.74))
	_halo_luz(Vector2(306, 558), 58.0, Color(FUEGO, 0.40))
	_sprite_pie(TEX_PUNTAL_ROTO, Vector2(198, 636), 210.0)
	_sprite_pie(TEX_MURO_ROTO, Vector2(404, 638), 212.0)
	_sprite_pie(TEX_PUNTAL_ROTO, Vector2(602, 638), 208.0)
	_sprite_pie(TEX_PELIGRO, Vector2(66, 636), 94.0)
	_sprite_pie(TEX_SACOS, Vector2(294, 648), 88.0, Color(0.78, 0.72, 0.70))
	_etiqueta_escena(330, 144, "BRECHA EN LA EMPALIZADA  ·  %d ROTURAS" % int(s.brechas), FUEGO)

	_n.draw_rect(Rect2(704, 0, 576, 720), Color(SOMBRA, 0.62))
	var derecha := "INTENTO %d · SEMILLA %d" % [maxi(1, int(sesion.get("intentos", 1))), int(sesion.get("semilla", 19026))]
	_dibujar_cabecera("ZONA 01  ·  EL PINAR  ·  RESULTADO", "DERROTA EN EL PINAR", FUEGO, derecha)

	var p := Rect2(736, 82, 508, 626)
	_panel(p, Color(TINTA, 0.96), FUEGO.darkened(0.15), 2.5, FUEGO)
	_txt(p.position.x + 28, p.position.y + 38, "DEFENSA SUPERADA", 15, FUEGO, MONO)
	_txt(p.position.x + 28, p.position.y + 88, "Fortificación dañada", 48, PAPEL, TITULO)
	var en_pie := maxi(0, int(s.TOTAL) - int(s.bajas))
	_txt(p.position.x + 28, p.position.y + 120, "%d brechas a los %s · %d/%d abatidos" % [int(s.brechas), _fmt_tiempo(int(s.paso)), int(s.bajas), int(s.TOTAL)], 18, NIEBLA)
	_txt(p.position.x + 28, p.position.y + 144, "(%d infectados seguían en pie al caer)." % en_pie, 18, FUEGO)

	var c1 := Rect2(p.position.x + 28, p.position.y + 170, 218, 174)
	var c2 := Rect2(p.position.x + 262, p.position.y + 170, 218, 174)
	_n.draw_rect(c1, Color("291819"))
	_n.draw_rect(c1, FUEGO.darkened(0.1), false, 2.0)
	_txt(c1.position.x + 14, c1.position.y + 28, "SE REINICIA", 15, FUEGO, MONO)
	_txt(c1.position.x + 14, c1.position.y + 66, "%d oro" % int(s.oro), 36, PAPEL, TITULO)
	_txt(c1.position.x + 14, c1.position.y + 94, "Oro del intento perdido.", 16, NIEBLA)
	_txt(c1.position.x + 14, c1.position.y + 118, "El próximo intento parte", 16, NIEBLA)
	_txt(c1.position.x + 14, c1.position.y + 140, "con 36 de oro y Torreta I.", 16, ORO)

	_n.draw_rect(c2, Color("102622"))
	_n.draw_rect(c2, PINO.darkened(0.1), false, 2.0)
	_txt(c2.position.x + 14, c2.position.y + 28, "CONSERVAS", 15, PINO, MONO)
	_n.draw_texture_rect(TEX_REPARAR, Rect2(c2.position.x + 14, c2.position.y + 42, 34, 34), false)
	_txt(c2.position.x + 56, c2.position.y + 67, "+%d Herram." % int(s.herramientas), 22, AZUL)
	_celda(TEX_GALONES, 4, 2, 0, 0, Rect2(c2.position.x + 14, c2.position.y + 84, 34, 34))
	_txt(c2.position.x + 56, c2.position.y + 109, "+%d %s" % [int(s.meritos), "Mérito" if int(s.meritos) == 1 else "Méritos"], 22, PINO)
	_txt(c2.position.x + 14, c2.position.y + 144, "Progreso de sesión fijo.", 16, NIEBLA)

	var tip := Rect2(p.position.x + 28, p.position.y + 364, 452, 110)
	_n.draw_rect(tip, FONDO_2)
	_n.draw_rect(Rect2(tip.position, Vector2(5, tip.size.y)), ORO)
	_n.draw_rect(tip, LINEA, false, 1.5)
	_txt(tip.position.x + 18, tip.position.y + 28, "CÓMO PREPARAR EL SIGUIENTE INTENTO", 14, ORO, MONO)
	if int(s.reclutas) == 1 and int(s.nivel) == 1:
		_txt(tip.position.x + 18, tip.position.y + 58, "Invertir el oro inicial en 2.º Voluntario (31) o", 17, PAPEL)
		_txt(tip.position.x + 18, tip.position.y + 82, "Torreta II (35) evita que te desborde la oleada 2.", 17, PAPEL)
	elif int(s.nivel) < 3:
		_txt(tip.position.x + 18, tip.position.y + 58, "Combinar tropas con Torreta II/III y usar granadas", 17, PAPEL)
		_txt(tip.position.x + 18, tip.position.y + 82, "contra los grupos reduce las brechas del muro.", 17, PAPEL)
	else:
		_txt(tip.position.x + 18, tip.position.y + 58, "Coloca minas [M] ante la carga del Velocista y", 17, PAPEL)
		_txt(tip.position.x + 18, tip.position.y + 82, "vigila el calor de la torreta en la oleada final.", 17, PAPEL)

	_boton(FIN_BAJAS, "Bajas [B]", FONDO, PAPEL, 16, LINEA)
	_boton(FIN_RECOMP, "Recompensas [V]", FONDO, PAPEL, 16, LINEA)
	_boton(FIN_CAMP, "Campamento [C]", ORO, TINTA, 16)
	_boton(FIN_REINTENTAR, "Reintentar El Pinar  [Enter]", FONDO_2, PAPEL, 17, FUEGO.darkened(0.15))

# =============================================================================
# PANTALLA 3: RESUMEN DE BAJAS (DATOS REALES DE CAMPO)
# =============================================================================
func _p3_bajas(s) -> void:
	_fondo_cover(TEX_REFUGIO, Color(0.46, 0.50, 0.56))
	_n.draw_rect(Rect2(0, 0, 1280, 720), Color(SOMBRA, 0.58))
	var tot := int(s.bajas)
	var denom := maxi(1, tot)
	var tor := int(s.propias[0])
	var gra := int(s.propias[1])
	var mina := int(s.propias[2])
	var apoyo := tor + gra + mina
	var pel := maxi(0, tot - apoyo)
	var estado_res := "VICTORIA" if bool(s.victoria) else "DERROTA"
	_dibujar_cabecera("PARTE DE COMBATE  ·  EL PINAR", "RESUMEN DE BAJAS", PINO if bool(s.victoria) else FUEGO, "%s · %d / %d ABATIDOS" % [estado_res, tot, int(s.TOTAL)])

	var bar_panel := Rect2(32, 82, 1216, 118)
	_panel(bar_panel, Color(TINTA, 0.96), LINEA, 2.0)
	_txt(bar_panel.position.x + 24, bar_panel.position.y + 30, "REPARTO DE LAS %d BAJAS  (%s)" % [tot, estado_res], 15, ORO, MONO)
	_txt(bar_panel.position.x + 540, bar_panel.position.y + 30, "PELOTÓN %d  ·  TORRETA %d  ·  GRANADAS %d  ·  MINAS %d" % [pel, tor, gra, mina], 14, NIEBLA, MONO, 652.0, HORIZONTAL_ALIGNMENT_RIGHT)

	var br := Rect2(bar_panel.position.x + 24, bar_panel.position.y + 46, 1168, 30)
	_n.draw_rect(br, Color("21353b"))
	if tot > 0:
		var w_pel := br.size.x * (float(pel) / float(denom))
		var w_tor := br.size.x * (float(tor) / float(denom))
		var w_gra := br.size.x * (float(gra) / float(denom))
		var w_min := maxf(0.0, br.size.x - w_pel - w_tor - w_gra)
		_n.draw_rect(Rect2(br.position.x, br.position.y, w_pel, br.size.y), PINO)
		_n.draw_rect(Rect2(br.position.x + w_pel, br.position.y, w_tor, br.size.y), ORO)
		_n.draw_rect(Rect2(br.position.x + w_pel + w_tor, br.position.y, w_gra, br.size.y), FUEGO)
		_n.draw_rect(Rect2(br.position.x + w_pel + w_tor + w_gra, br.position.y, w_min, br.size.y), AZUL)
		if w_pel > 74.0: _txt(br.position.x + 10, br.position.y + 21, "%.1f %%" % (100.0 * pel / denom), 16, TINTA, TEXTO)
		if w_tor > 74.0: _txt(br.position.x + w_pel + 10, br.position.y + 21, "%.1f %%" % (100.0 * tor / denom), 16, TINTA, TEXTO)
		if w_gra > 74.0: _txt(br.position.x + w_pel + w_tor + 10, br.position.y + 21, "%.1f %%" % (100.0 * gra / denom), 16, TINTA, TEXTO)
		if w_min > 74.0: _txt(br.position.x + w_pel + w_tor + w_gra + 10, br.position.y + 21, "%.1f %%" % (100.0 * mina / denom), 16, TINTA, TEXTO)

	var jefe_txt := "El Velocista abatido (+30 oro)" if s.bajas == s.TOTAL else "El Velocista no cayó"
	_txt(bar_panel.position.x + 24, bar_panel.position.y + 102, "Tiempo: %s  ·  Brechas: %d  ·  Adelantos: %d (+%d oro)  ·  %s" % [_fmt_tiempo(int(s.paso)), int(s.brechas), int(s.adelantos), int(s.bonus), jefe_txt], 15, NIEBLA)

	var cards := [
		{
			"nombre": "PELOTÓN AUTOMÁTICO",
			"bajas": "%d %s" % [pel, "baja" if pel == 1 else "bajas"],
			"pct": "%.1f %% del total" % (100.0 * pel / denom) if tot > 0 else "0,0 % del total",
			"col": PINO,
			"l1": "%d Voluntarios reclutados (%d / %d vivos)" % [int(s.reclutas), int(s.aliados), int(s.reclutas)],
			"l2": "Fuego continuo sin apuntado manual.",
			"tipo": "peloton",
		},
		{
			"nombre": "TORRETA MANUAL",
			"bajas": "%d %s" % [tor, "baja" if tor == 1 else "bajas"],
			"pct": "%.1f %% del total" % (100.0 * tor / denom) if tot > 0 else "0,0 % del total",
			"col": ORO,
			"l1": "Torreta Nv. %s · Clic izquierdo" % ROMANOS[clampi(int(s.nivel), 1, 4)],
			"l2": "Cubre todo el claro; vigila el calor.",
			"tipo": "torreta",
		},
		{
			"nombre": "GRANADAS",
			"bajas": "%d %s" % [gra, "baja" if gra == 1 else "bajas"],
			"pct": "%.1f %% del total" % (100.0 * gra / denom) if tot > 0 else "0,0 % del total",
			"col": FUEGO,
			"l1": "Clic derecho o [G] · %d lanzadas" % int(s.usos[1]),
			"l2": "Limpia grupos apretados antes del muro.",
			"tipo": "granada",
		},
		{
			"nombre": "MINAS",
			"bajas": "%d %s" % [mina, "baja" if mina == 1 else "bajas"],
			"pct": "%.1f %% del total" % (100.0 * mina / denom) if tot > 0 else "0,0 % del total",
			"col": AZUL,
			"l1": "Tecla [M] · %d detonadas (máx. 4)" % int(s.activadas),
			"l2": "Clave para frenar la carga del Velocista.",
			"tipo": "mina",
		},
	]

	var cw := 596.0
	var ch := 180.0
	for i in 4:
		var d: Dictionary = cards[i]
		var acento: Color = d.col
		var r := Rect2(32 + (i % 2) * (cw + 24), 218 + (i / 2) * (ch + 18), cw, ch)
		_panel(r, Color(TINTA, 0.96), acento.darkened(0.25), 2.0, acento)
		var marco := Rect2(r.position.x + 22, r.position.y + 30, 120, 120)
		_n.draw_rect(marco, FONDO)
		_n.draw_rect(marco, acento.darkened(0.3), false, 2.0)
		var tipo: String = d.tipo
		if tipo == "peloton":
			_celda(TEX_ROSTROS, 6, 6, 0, 0, marco.grow(-8))
		elif tipo == "torreta":
			_torreta(int(s.nivel) - 1, marco.grow(-6))
		elif tipo == "granada":
			_celda(TEX_VFX, 8, 4, 2, 1, marco.grow(-4))
		else:
			_n.draw_texture_rect(TEX_ESQUIRLAS, marco.grow(-12), false)
		_txt(r.position.x + 162, r.position.y + 38, str(d.nombre), 15, acento, MONO)
		_txt(r.position.x + 162, r.position.y + 84, str(d.bajas), 46, PAPEL, TITULO)
		_txt(r.position.x + 370, r.position.y + 78, str(d.pct), 20, acento, TEXTO, 204.0, HORIZONTAL_ALIGNMENT_RIGHT)
		_n.draw_line(Vector2(r.position.x + 162, r.position.y + 98), Vector2(r.position.x + 572, r.position.y + 98), LINEA, 1.5)
		_txt(r.position.x + 162, r.position.y + 128, str(d.l1), 18, PAPEL)
		_txt(r.position.x + 162, r.position.y + 154, str(d.l2), 17, NIEBLA)

	var foot := Rect2(32, 608, 1216, 66)
	_panel(foot, Color(TINTA, 0.96), LINEA, 2.0)
	_txt(foot.position.x + 24, foot.position.y + 40, "Automático: %d (%.1f %%)  ·  Apoyo manual: %d (%.1f %%)" % [pel, 100.0 * pel / denom if tot > 0 else 0.0, apoyo, 100.0 * apoyo / denom if tot > 0 else 0.0], 18, PAPEL)
	_boton(BAJAS_RES, "Resultado [1]", FONDO, PAPEL, 16, LINEA)
	_boton(BAJAS_REC, "Recompensas [V]", FONDO, PAPEL, 16, LINEA)
	_boton(BAJAS_CAMP, "Campamento [C]", ORO, TINTA, 16)

# =============================================================================
# PANTALLA 4: RECOMPENSAS Y FUTURA VETERANÍA
# =============================================================================
func _p4_recompensas(s, sesion: Dictionary) -> void:
	_fondo_cover(TEX_REFUGIO, Color(0.50, 0.50, 0.54))
	_n.draw_rect(Rect2(0, 0, 1280, 720), Color(SOMBRA, 0.55))
	_dibujar_cabecera("RECOMPENSAS Y PROGRESIÓN  ·  EL PINAR", "ORO, HERRAMIENTAS Y MÉRITOS", ORO, "SOLO ESTA SESIÓN · SIN GUARDADO")

	var oro_bajas := mini(int(s.bajas), int(s.JEFE))
	var jefe_oro := 30 if s.bajas == s.TOTAL else 0
	var bonus := int(s.bonus)
	var gasto := int(sesion.get("gasto_ronda", 0))
	var desglose := "36 + %d bajas" % oro_bajas
	if jefe_oro > 0: desglose += " + 30 líder"
	if bonus > 0: desglose += " + %d adel." % bonus
	desglose += " - %d gasto" % gasto
	var res_h := int(sesion.get("herramientas", 0))
	var res_m := int(sesion.get("meritos", 0))

	var tarjetas := [
		{
			"tag": "SOLO EN ESTE INTENTO",
			"titulo": "Oro de expedición",
			"cifra": "%d oro final" % int(s.oro),
			"sub": desglose,
			"d1": "Recluta soldados y mejora la torreta",
			"d2": "dentro de El Pinar. Al volver a empezar",
			"d3": "se reinicia a 36 de oro.",
			"col": ORO,
			"fondo": Color("241e12"),
			"icono": "oro",
		},
		{
			"tag": "PERMANENTE EN SESIÓN",
			"titulo": "Herramientas",
			"cifra": "+%d %s" % [int(s.herramientas), "Herramienta" if int(s.herramientas) == 1 else "Herramientas"],
			"sub": "Acumulado en esta sesión: %d" % res_h,
			"d1": "Una por la primera victoria. Otra por",
			"d2": "la primera derrota con 90 o más bajas",
			"d3": "antes de liberar el aserradero.",
			"col": AZUL,
			"fondo": Color("112230"),
			"icono": "herram",
		},
		{
			"tag": "VETERANÍA DE SESIÓN",
			"titulo": "Méritos",
			"cifra": "+%d %s" % [int(s.meritos), "Mérito" if int(s.meritos) == 1 else "Méritos"],
			"sub": "Acumulado en esta sesión: %d" % res_m,
			"d1": "Victoria inicial +2. Derrota válida +1.",
			"d2": "Compra el botiquín en el campamento",
			"d3": "por un mérito. Se pierde al salir.",
			"col": PINO,
			"fondo": Color("102421"),
			"icono": "merito",
		},
	]

	var tw := 392.0
	for i in 3:
		var t: Dictionary = tarjetas[i]
		var acento: Color = t.col
		var r := Rect2(32 + i * (tw + 20), 88, tw, 318)
		_panel(r, Color(t.fondo, 0.96), acento, 2.5, acento)
		_txt(r.position.x + 22, r.position.y + 30, str(t.tag), 14, acento, MONO)
		var ir := Rect2(r.position.x + 22, r.position.y + 48, 72, 72)
		_n.draw_rect(ir, Color(TINTA, 0.8))
		_n.draw_rect(ir, acento.darkened(0.25), false, 1.5)
		var ico: String = t.icono
		if ico == "oro": _n.draw_texture_rect(TEX_MONEDA, ir.grow(-8), false)
		elif ico == "herram": _n.draw_texture_rect(TEX_REPARAR, ir.grow(-8), false)
		else: _celda(TEX_GALONES, 4, 2, 0, 0, ir.grow(-6))
		_txt(r.position.x + 110, r.position.y + 80, str(t.titulo), 22, PAPEL)
		_txt(r.position.x + 110, r.position.y + 116, str(t.cifra), 34, acento, TITULO)
		_txt(r.position.x + 22, r.position.y + 152, str(t.sub), 15, NIEBLA)
		_n.draw_line(Vector2(r.position.x + 22, r.position.y + 170), Vector2(r.end.x - 22, r.position.y + 170), LINEA, 1.5)
		_txt(r.position.x + 22, r.position.y + 206, str(t.d1), 17, PAPEL)
		_txt(r.position.x + 22, r.position.y + 232, str(t.d2), 17, PAPEL)
		_txt(r.position.x + 22, r.position.y + 258, str(t.d3), 17, acento if i == 0 else NIEBLA)

	var vp := Rect2(32, 426, 1216, 248)
	_panel(vp, Color(TINTA, 0.96), ORO.darkened(0.2), 2.0, ORO)
	_txt(vp.position.x + 26, vp.position.y + 32, "PROYECCIÓN FUTURA  ·  DE MÉRITOS A VETERANÍA (SIN EFECTO ECONÓMICO AÚN)", 15, ORO, MONO)
	_txt(vp.position.x + 26, vp.position.y + 62, "Tus %d Méritos actuales te situarían así en futuros rangos:" % res_m, 17, NIEBLA)

	var metas := [0, 5, 12, 24]
	var nombres := ["RANGO I · RECLUTA", "RANGO II · VIGÍA", "RANGO III · GUARDIA", "RANGO IV · VETERANO"]
	var celdas_g := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1)]
	var actual_idx := 0
	for k in 4:
		if res_m >= metas[k]: actual_idx = k

	var rw := 270.0
	var gap := 28.0
	for j in 4:
		var meta: int = metas[j]
		var activo := j == actual_idx
		var pasado := j < actual_idx
		var col_r := ORO if activo else (PINO if pasado else NIEBLA)
		var estado_txt := "ACTUAL (%d M)" % res_m if activo else ("COMPLETADO" if pasado else "FALTAN %d MÉRITOS" % (meta - res_m))
		var rr := Rect2(vp.position.x + 26 + j * (rw + gap), vp.position.y + 84, rw, 134)
		_n.draw_rect(rr, Color("20343d") if activo else FONDO_2)
		_n.draw_rect(rr, col_r, false, 2.5 if activo else 1.5)
		var cg: Vector2i = celdas_g[j]
		_celda(TEX_GALONES, 4, 2, cg.x, cg.y, Rect2(rr.position.x + 14, rr.position.y + 18, 62, 62), Color.WHITE if j <= actual_idx else Color(0.65, 0.72, 0.78))
		_txt(rr.position.x + 86, rr.position.y + 38, nombres[j], 16, col_r)
		_txt(rr.position.x + 86, rr.position.y + 68, "%d Méritos" % meta, 28, PAPEL, TITULO)
		_txt(rr.position.x + 14, rr.position.y + 114, estado_txt, 14, col_r, MONO)
		if j < 3:
			var cx: float = rr.end.x + gap * 0.5
			var cy: float = rr.position.y + rr.size.y * 0.5
			var col_f := PINO if j < actual_idx else LINEA
			_n.draw_line(Vector2(rr.end.x + 4, cy), Vector2(rr.end.x + gap - 4, cy), col_f, 3.0)
			_n.draw_colored_polygon(PackedVector2Array([Vector2(cx + 6, cy), Vector2(cx - 4, cy - 6), Vector2(cx - 4, cy + 6)]), col_f)

	_boton(REC_BAJAS, "Ver bajas [B]", FONDO, PAPEL, 16, LINEA)
	_boton(REC_CAMP, "Ir al Campamento [C]", ORO, TINTA, 17)

# =============================================================================
# PANTALLA 5: CAMPAMENTO · RECONSTRUYENDO EL ASENTAMIENTO
# =============================================================================
func _p5_campamento(sesion: Dictionary) -> void:
	var recuperado := bool(sesion.get("aserradero_recuperado", false))
	var res_h := int(sesion.get("herramientas", 0))
	var res_m := int(sesion.get("meritos", 0))
	var intentos := int(sesion.get("intentos", 0))
	var victorias := int(sesion.get("victorias", 0))

	_n.draw_texture_rect(TEX_REFUGIO, Rect2(0, 56, 1280, 466), false, Color(1.02, 1.0, 0.96))
	_n.draw_rect(Rect2(0, 56, 1280, 46), Color(SOMBRA, 0.25))

	if recuperado:
		_dibujar_aserradero_recuperado(Vector2(636, 332), 278.0, 0.04)
		_sprite_pie(TEX_BANDERA, Vector2(768, 198), 38.0)
		_sprite_pie(TEX_TRONCOS, Vector2(492, 344), 68.0)
		_sprite_pie(TEX_TOCON, Vector2(442, 354), 34.0)
		_etiqueta_escena(636, 126, "ASERRADERO · RECUPERADO (Z01)", PINO)
	else:
		var ra := _sprite_pie(TEX_ASERRADERO, Vector2(636, 332), 278.0, Color(0.80, 0.78, 0.84))
		_halo_luz(Vector2(ra.position.x + ra.size.x * 0.238, ra.position.y + ra.size.y * 0.557), 34.0, Color("ff4433", 0.58))
		_sprite_pie(TEX_PELIGRO, Vector2(492, 344), 52.0)
		_etiqueta_escena(636, 126, "ASERRADERO · PENDIENTE (Z01)", FUEGO)

	_halo_luz(Vector2(638, 412), 78.0, Color(ORO, 0.26))
	_sombra_elipse(Vector2(548, 444), 26.0, 8.0)
	_celda(TEX_PERS1, 4, 2, 0, 0, Rect2(500, 348, 96, 102))
	_etiqueta_escena(258, 170, "REFUGIO · ERA 0", ORO)

	_sprite_pie(TEX_PUNTAL_OK, Vector2(786, 404), 98.0)
	_sprite_pie(TEX_SACOS, Vector2(726, 416), 66.0)
	_dibujar_base_torreta(Vector2(772, 434), 27.0, Color("664630"))
	_torreta(0, Rect2(740, 406, 66, 50))
	_etiqueta_escena(778, 332, "TORRETA I · LISTA", PAPEL)

	var solar_taller := Rect2(68, 372, 148, 92)
	_n.draw_rect(solar_taller, Color(AZUL, 0.14))
	_rect_discontinuo(solar_taller, AZUL, 2.5, 10.0)
	_celda(TEX_CREC, 10, 2, 1, 0, Rect2(solar_taller.position.x + 49, solar_taller.position.y + 20, 50, 50))
	_etiqueta_escena(142, 468, "TALLER · OBRA FUTURA", AZUL)

	var solar_vet := Rect2(842, 152, 156, 86)
	_n.draw_rect(solar_vet, Color(ORO, 0.14))
	_rect_discontinuo(solar_vet, ORO, 2.5, 10.0)
	_celda(TEX_GALONES, 4, 2, 1, 0, Rect2(solar_vet.position.x + 51, solar_vet.position.y + 16, 54, 54))
	_etiqueta_escena(920, 244, "VETERANÍA · PRÓXIMA", ORO)

	_etiqueta_escena(1124, 474, "SIGUIENTE: PIEDRALBA", NIEBLA)

	var hitos := 1 if recuperado else 0
	var der := "RECONSTRUCCIÓN: %d RECUPERADO · %d EN PLANOS" % [hitos, 3 - hitos]
	_dibujar_cabecera("ERA 0  ·  REFUGIO  ·  ASENTAMIENTO", "CAMPAMENTO DE EL PINAR", ORO, der)
	_n.draw_rect(Rect2(0, 520, 1280, 200), SOMBRA)

	var dock := Rect2(18, 526, 1244, 174)
	_panel(dock, Color(TINTA, 0.97), LINEA, 2.0, ORO)

	var col_a := Rect2(dock.position.x + 16, dock.position.y + 18, 304, 138)
	_n.draw_rect(col_a, FONDO_2)
	_n.draw_rect(col_a, LINEA, false, 1.5)
	_txt(col_a.position.x + 14, col_a.position.y + 26, "ESTADO DEL ASENTAMIENTO", 14, ORO, MONO)
	_txt(col_a.position.x + 14, col_a.position.y + 52, "%d / 3 hitos reconstruidos" % hitos, 17, PAPEL)
	_n.draw_rect(Rect2(col_a.position.x + 14, col_a.position.y + 62, 276, 10), LINEA)
	if hitos > 0:
		_n.draw_rect(Rect2(col_a.position.x + 14, col_a.position.y + 62, 92, 10), PINO)
	_n.draw_texture_rect(TEX_REPARAR, Rect2(col_a.position.x + 14, col_a.position.y + 80, 28, 28), false)
	_txt(col_a.position.x + 48, col_a.position.y + 100, "%d Herram." % res_h, 17, AZUL)
	_celda(TEX_GALONES, 4, 2, 0, 0, Rect2(col_a.position.x + 150, col_a.position.y + 80, 28, 28))
	_txt(col_a.position.x + 184, col_a.position.y + 100, "%d %s" % [res_m, "Mérito" if res_m == 1 else "Méritos"], 17, PINO)
	_txt(col_a.position.x + 14, col_a.position.y + 128, "%d %s · %d vic. · Manual" % [intentos, "intento" if intentos == 1 else "intentos", victorias], 14, NIEBLA, MONO)

	var comprado := bool(sesion.botiquin)
	var obras := [
		["ASERRADERO", "RECUPERADO (Z01)" if recuperado else "PENDIENTE (Z01)", "Madera y portón sellado" if recuperado else "Vence al Velocista", PINO if recuperado else FUEGO, "aserradero"],
		["TALLER", "EN PLANOS (FUTURO)", "Usará Herramientas", AZUL, "taller"],
		["BOTIQUÍN", "ACTIVO" if comprado else ("[H] 1 MÉRITO" if res_m>0 else "FALTA 1 MÉRITO"), "+6 PV inicial · +2 muro", PINO if comprado else ORO, "vet"],
	]
	var ow := 204.0
	for i in 3:
		var o: Array = obras[i]
		var ac: Color = o[3]
		var orr := Rect2(dock.position.x + 336 + i * (ow + 12), dock.position.y + 18, ow, 138)
		_n.draw_rect(orr, Color("102622") if (i == 0 and recuperado) else FONDO_2)
		if (i == 0 and recuperado) or (i == 2 and comprado):
			_n.draw_rect(orr, ac, false, 2.0)
		else:
			_rect_discontinuo(orr, ac.darkened(0.15), 2.0, 9.0)
		var kind: String = o[4]
		if kind == "aserradero": _celda(TEX_CREC, 10, 2, 0, 0, Rect2(orr.position.x + 12, orr.position.y + 12, 40, 40))
		elif kind == "taller": _celda(TEX_CREC, 10, 2, 1, 0, Rect2(orr.position.x + 12, orr.position.y + 12, 40, 40))
		else: _celda(TEX_GALONES, 4, 2, 1, 0, Rect2(orr.position.x + 12, orr.position.y + 12, 40, 40))
		_txt(orr.position.x + 58, orr.position.y + 34, str(o[0]), 18, PAPEL)
		_txt(orr.position.x + 12, orr.position.y + 78, str(o[1]), 14, ac, MONO)
		_txt(orr.position.x + 12, orr.position.y + 106, str(o[2]), 16, NIEBLA)

	var cta := Rect2(dock.end.x - 252, dock.position.y + 18, 236, 138)
	_n.draw_rect(cta, Color("1d2922"))
	_n.draw_rect(cta, ORO, false, 2.0)
	_txt(cta.position.x + 14, cta.position.y + 26, "SIGUIENTE INTENTO", 14, ORO, MONO)
	_txt(cta.position.x + 14, cta.position.y + 52, "36 oro · 1 Vol. · Torreta I", 16, PAPEL)
	_boton(CAMP_VOLVER, "Preparar intento [Enter]", ORO, TINTA, 17)

# =============================================================================
# PANTALLA 6: ELECCIÓN INICIAL MANUAL (DATOS EN VIVO DE CAMPO)
# =============================================================================
func _p6_eleccion(s, aviso: String) -> void:
	# Velo semitransparente sobre el campo real de El Pinar
	_n.draw_rect(Rect2(0, 0, 1280, 720), Color(SOMBRA, 0.72))
	var oro := int(s.oro)
	var reclutas := int(s.reclutas)
	var limite := int(s.LIMITE)
	var nivel := int(s.nivel)
	var p_vol := int(s.precio)
	var p_tor := int(s.precio_torreta)
	var nom_tor: String = ROMANOS[clampi(nivel, 1, 4)]

	var estado_cab := "%d ORO · %d/%d VOL. · TORRETA %s" % [oro, reclutas, limite, nom_tor]
	_dibujar_cabecera("PREPARACIÓN SIN RELOJ  ·  EL PINAR", "ELIGE TU APERTURA MANUAL", ORO, estado_cab)

	var estado_ini := [
		["ORO DISPONIBLE", "%d oro" % oro, ORO, "oro"],
		["PELOTÓN ACTUAL", "%d / %d Voluntarios" % [reclutas, limite], PINO, "pel"],
		["TORRETA ACTUAL", "Nivel %s (manual)" % nom_tor, AZUL, "tor"],
	]
	var pw := 392.0
	for i in 3:
		var es: Array = estado_ini[i]
		var pr := Rect2(32 + i * (pw + 20), 78, pw, 62)
		_n.draw_rect(pr, Color(TINTA, 0.96))
		_n.draw_rect(Rect2(pr.position, Vector2(5, pr.size.y)), es[2] as Color)
		_n.draw_rect(pr, LINEA, false, 1.5)
		var k: String = es[3]
		if k == "oro": _n.draw_texture_rect(TEX_MONEDA, Rect2(pr.position.x + 16, pr.position.y + 11, 40, 40), false)
		elif k == "pel": _celda(TEX_ROSTROS, 6, 6, 0, 0, Rect2(pr.position.x + 16, pr.position.y + 11, 40, 40))
		else: _torreta(nivel - 1, Rect2(pr.position.x + 10, pr.position.y + 8, 56, 46))
		_txt(pr.position.x + 74, pr.position.y + 24, str(es[0]), 14, NIEBLA, MONO)
		_txt(pr.position.x + 74, pr.position.y + 52, str(es[1]), 22, es[2] as Color)

	# Tarjeta 1: Voluntario
	var vol_ok := p_vol > 0 and oro >= p_vol
	var vol_queda := "Te quedan %d oro" % (oro - p_vol) if vol_ok else ("Límite alcanzado" if p_vol == 0 else "Faltan %d oro" % (p_vol - oro))
	var vol_btn := "Contratar %d.º Vol. · %d" % [reclutas + 1, p_vol] if vol_ok else ("Pelotón lleno (%d/%d)" % [reclutas, limite] if p_vol == 0 else "Sin oro (%d/%d Vol.)" % [reclutas, limite])
	var vol_tag := "[R]  PELOTÓN AUTOMÁTICO" if vol_ok else "[R]  %d/%d DESPLEGADOS" % [reclutas, limite]

	# Tarjeta 2: Torreta
	var tor_ok := p_tor > 0 and oro >= p_tor
	var prox_tor: String = ROMANOS[clampi(nivel + 1, 1, 4)]
	var tor_queda := ("Te queda 1 oro" if oro - p_tor == 1 else "Te quedan %d oro" % (oro - p_tor)) if tor_ok else ("Nivel máximo" if p_tor == 0 else "Faltan %d oro" % (p_tor - oro))
	var tor_btn := "Mejorar Torreta %s · %d" % [prox_tor, p_tor] if tor_ok else ("Torreta %s máxima" % nom_tor if p_tor == 0 else "Torreta %s (faltan %d)" % [nom_tor, p_tor - oro])
	var tor_tag := "[T]  TORRETA MANUAL" if tor_ok else "[T]  TORRETA %s ACTIVA" % nom_tor

	# Tarjeta 3: Ahorrar / Empezar
	var intacto := reclutas == 1 and nivel == 1
	var ah_titulo := "Ahorrar los %d de oro" % oro if intacto else "Empezar la defensa"
	var ah_precio := "0 ORO" if intacto else "LISTO"
	var ah_queda := "Conservas %d oro" % oro
	var ah_mejora := "Sales con 1 Vol. + Torreta I" if intacto else "Sales con %d Vol. + Torreta %s" % [reclutas, nom_tor]
	var ah_btn := "Empezar ahorrando · %d" % oro if intacto else "Lanzar oleada 1 [Espacio]"

	var opciones := [
		{
			"rect": PREP_VOL,
			"tecla": vol_tag,
			"titulo": "%d.º Voluntario" % (reclutas + 1) if p_vol > 0 else "Pelotón completo",
			"precio": "%d ORO" % p_vol if p_vol > 0 else "MÁX.",
			"queda": vol_queda,
			"mejora": "Pelotón: %d a %d puestos (%d/%d)" % [reclutas, mini(reclutas + 1, limite), mini(reclutas + 1, limite), limite],
			"efecto": "Más fuego automático constante",
			"cuando": "Ideal si prefieres centrarte en",
			"cuando2": "granadas y minas desde la oleada 1.",
			"btn": vol_btn,
			"col": PINO,
			"ok": vol_ok,
			"tipo": "vol",
		},
		{
			"rect": PREP_TOR,
			"tecla": tor_tag,
			"titulo": "Mejorar a Torreta %s" % prox_tor if p_tor > 0 else "Torreta %s activa" % nom_tor,
			"precio": "%d ORO" % p_tor if p_tor > 0 else "MÁX.",
			"queda": tor_queda,
			"mejora": "Daño manual: %d a %d" % [[0, 14, 24, 38][clampi(nivel, 1, 3)], [0, 14, 24, 38][clampi(nivel + 1, 1, 3)]] if p_tor > 0 else "Torreta al nivel máximo (%s)" % nom_tor,
			"efecto": "Cubre todo el claro desde el inicio",
			"cuando": "Ideal si quieres frenar grupos grandes",
			"cuando2": "y adelantar oleadas con tu puntería.",
			"btn": tor_btn,
			"col": ORO,
			"ok": tor_ok,
			"tipo": "tor",
		},
		{
			"rect": PREP_AHORRO,
			"tecla": "[ESPACIO]  FLEXIBLE",
			"titulo": ah_titulo,
			"precio": ah_precio,
			"queda": ah_queda,
			"mejora": ah_mejora,
			"efecto": "Puedes comprar en directo o en pausa",
			"cuando": "Ideal para leer la 1.ª oleada y",
			"cuando2": "decidir cuándo reforzar la defensa.",
			"btn": ah_btn,
			"col": AZUL,
			"ok": true,
			"tipo": "ahorro",
		},
	]

	for op_var in opciones:
		var op: Dictionary = op_var
		var r: Rect2 = op.rect
		var ac: Color = op.col
		var ok := bool(op.ok)
		var ac_ui := ac if ok else LINEA
		_panel(r, Color(TINTA, 0.96), ac_ui, 2.5 if ok else 2.0, ac_ui)
		_txt(r.position.x + 22, r.position.y + 30, str(op.tecla), 14, ac if ok else NIEBLA, MONO)
		_txt(r.position.x + 22, r.position.y + 66, str(op.titulo), 34, PAPEL if ok else NIEBLA, TITULO)

		var marco := Rect2(r.position.x + 22, r.position.y + 82, 348, 128)
		_n.draw_rect(marco, FONDO_2)
		_n.draw_rect(marco, ac_ui.darkened(0.25), false, 1.5)
		var tp: String = op.tipo
		var tint := Color.WHITE if ok else Color(0.65, 0.70, 0.74)
		if tp == "vol":
			_celda(TEX_ROSTROS, 6, 6, 0, 0, Rect2(marco.position.x + 68, marco.position.y + 18, 92, 92), Color(0.75, 0.85, 0.82))
			_txt(marco.position.x + 166, marco.position.y + 74, "+", 32, ac_ui, TITULO)
			_celda(TEX_ROSTROS, 6, 6, clampi(reclutas, 1, 5), 0, Rect2(marco.position.x + 190, marco.position.y + 14, 100, 100), tint)
		elif tp == "tor":
			_torreta(nivel - 1, Rect2(marco.position.x + 36, marco.position.y + 26, 106, 78), Color(0.78, 0.80, 0.86))
			_txt(marco.position.x + 152, marco.position.y + 74, ">>", 28, ac_ui, MONO)
			_torreta(mini(nivel, 2), Rect2(marco.position.x + 194, marco.position.y + 16, 126, 94), tint)
		else:
			_n.draw_texture_rect(TEX_MONEDA, Rect2(marco.position.x + 88, marco.position.y + 22, 84, 84), false)
			_celda(TEX_HUD, 8, 2, 1, 0, Rect2(marco.position.x + 196, marco.position.y + 28, 72, 72))

		var price_box := Rect2(r.position.x + 22, r.position.y + 224, 348, 56)
		_n.draw_rect(price_box, Color(ac_ui, 0.14))
		_n.draw_rect(price_box, ac_ui.darkened(0.15), false, 1.5)
		_txt(price_box.position.x + 14, price_box.position.y + 40, str(op.precio), 34, ac if ok else NIEBLA, TITULO)
		_txt(price_box.position.x + 146, price_box.position.y + 36, str(op.queda), 18, PAPEL if ok else FUEGO, TEXTO, 188.0, HORIZONTAL_ALIGNMENT_RIGHT)

		_txt(r.position.x + 22, r.position.y + 308, str(op.mejora), 19, PAPEL)
		_txt(r.position.x + 22, r.position.y + 332, str(op.efecto), 16, ac if ok else NIEBLA)
		_txt(r.position.x + 22, r.position.y + 358, str(op.cuando), 16, NIEBLA)
		_txt(r.position.x + 22, r.position.y + 380, str(op.cuando2), 16, NIEBLA)
		_boton(Rect2(r.position.x + 22, r.position.y + 394, 348, 46), str(op.btn), ac if ok else FONDO, TINTA if ok else NIEBLA, 18, Color(0, 0, 0, 0) if ok else LINEA, ok)

	var pie_txt := aviso if not aviso.is_empty() else "[E] Adelanta la siguiente oleada por 5 de oro extra cuando aparezca el aviso."
	var pie_col := ORO if not aviso.is_empty() else NIEBLA
	var nota := Rect2(32, 628, 1216, 48)
	_panel(nota, Color(TINTA, 0.96), ORO if not aviso.is_empty() else LINEA, 1.5)
	_txt(nota.position.x + 24, nota.position.y + 31, pie_txt, 17, pie_col, TEXTO, 1168.0, HORIZONTAL_ALIGNMENT_CENTER)

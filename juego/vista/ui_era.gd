extends RefCounted
## Renderizador 9-slice por Era y gestor de iconografía UI / Crecimiento (Fase 6).
## Usa marcos_eras.png (4x4 celdas de 48x48 con esquinas de 12 px),
## crecimiento_f6.png (10x2 iconos de 64x64), hud_ui_f6.png (8x2 iconos de 32x32)
## y telescopio.png (192x192).

const MARCOS := preload("res://arte/ui/marcos_eras.png")
const CREC := preload("res://arte/iconos/crecimiento_f6.png")
const HUD := preload("res://arte/iconos/hud_ui_f6.png")
const TELESCOPIO := preload("res://arte/defensas/telescopio.png")

const PRINCIPAL := 0
const SECUNDARIA := 1
const ACTIVA := 2
const PELIGRO := 3

const OBRAS_COL := {
	"estacas_camp": 0,
	"taller_camp": 1,
	"almacen_camp": 2,
	"era_puesto": 3,
	"era_operaciones": 4,
	"era_mando": 5,
	"estacas": 0,
	"taller": 1,
	"almacen": 2,
	"puesto": 3,
	"operaciones": 4,
	"mando": 5,
}

const DOCTRINAS_COL := {
	"sanidad": 6,
	"balistica": 7,
	"logistica": 8,
	"tacticas": 9,
}

const ESTRELLAS_COL := {
	"menor": 0,
	"mayor": 1,
	"puente": 2,
	"omega": 3,
	"hoguera": 4,
}

const EVENTOS_COL := {
	"avalancha": 5,
	"estampida": 6,
	"muro_carne": 7,
}

const HUD_CALAVERA := 0
const HUD_RELOJ := 1
const HUD_ESTRELLA := 2
const HUD_PELOTON := 3
const HUD_GRAFICA := 4
const HUD_LUPA := 5
const HUD_PAUSA := 6
const HUD_PLAY := 7
const HUD_SONIDO := 8
const HUD_MUTE := 9
const HUD_HOGUERA := 10
const HUD_CANDADO := 11
const HUD_ENGRANAJE := 12
const HUD_ESCUDO_PAZ := 13
const HUD_RAPIDO := 14
const HUD_ALERTA := 15

## Dibuja un panel 9-slice nítido según Era (0=Refugio, 1=Puesto, 2=Operaciones, 3=Mando)
## y Variante (0=Principal, 1=Secundaria, 2=Activa, 3=Peligro).
static func panel(canvas: CanvasItem, rect: Rect2, era: int = 0, variante: int = PRINCIPAL, borde: float = 12.0, tint: Color = Color.WHITE) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	var col := clampi(variante, 0, 3)
	var fila := clampi(era, 0, 3)
	var sx := float(col) * 48.0
	var sy := float(fila) * 48.0
	var sb := 12.0
	var sm := 24.0
	var db := minf(borde, minf(rect.size.x * 0.45, rect.size.y * 0.45))
	var dx := rect.position.x
	var dy := rect.position.y
	var dw := rect.size.x
	var dh := rect.size.y
	var dmw := maxf(0.0, dw - db * 2.0)
	var dmh := maxf(0.0, dh - db * 2.0)
	# 4 esquinas sin distorsión
	canvas.draw_texture_rect_region(MARCOS, Rect2(dx, dy, db, db), Rect2(sx, sy, sb, sb), tint)
	canvas.draw_texture_rect_region(MARCOS, Rect2(dx + dw - db, dy, db, db), Rect2(sx + 36.0, sy, sb, sb), tint)
	canvas.draw_texture_rect_region(MARCOS, Rect2(dx, dy + dh - db, db, db), Rect2(sx, sy + 36.0, sb, sb), tint)
	canvas.draw_texture_rect_region(MARCOS, Rect2(dx + dw - db, dy + dh - db, db, db), Rect2(sx + 36.0, sy + 36.0, sb, sb), tint)
	# 4 bordes estirados
	if dmw > 0.0:
		canvas.draw_texture_rect_region(MARCOS, Rect2(dx + db, dy, dmw, db), Rect2(sx + sb, sy, sm, sb), tint)
		canvas.draw_texture_rect_region(MARCOS, Rect2(dx + db, dy + dh - db, dmw, db), Rect2(sx + sb, sy + 36.0, sm, sb), tint)
	if dmh > 0.0:
		canvas.draw_texture_rect_region(MARCOS, Rect2(dx, dy + db, db, dmh), Rect2(sx, sy + sb, sb, sm), tint)
		canvas.draw_texture_rect_region(MARCOS, Rect2(dx + dw - db, dy + db, db, dmh), Rect2(sx + 36.0, sy + sb, sb, sm), tint)
	# Centro
	if dmw > 0.0 and dmh > 0.0:
		canvas.draw_texture_rect_region(MARCOS, Rect2(dx + db, dy + db, dmw, dmh), Rect2(sx + sb, sy + sb, sm, sm), tint)

static func icono_crec(canvas: CanvasItem, rect: Rect2, col: int, fila: int, tint: Color = Color.WHITE) -> void:
	var c := clampi(col, 0, 9)
	var f := clampi(fila, 0, 1)
	var cw := float(CREC.get_width()) / 10.0
	var ch := float(CREC.get_height()) / 2.0
	canvas.draw_texture_rect_region(CREC, rect, Rect2(float(c) * cw, float(f) * ch, cw, ch), tint)

static func icono_obra(canvas: CanvasItem, rect: Rect2, obra_id: String, tint: Color = Color.WHITE) -> void:
	icono_crec(canvas, rect, int(OBRAS_COL.get(obra_id, 0)), 0, tint)

static func icono_doctrina(canvas: CanvasItem, rect: Rect2, doc_id: String, tint: Color = Color.WHITE) -> void:
	icono_crec(canvas, rect, int(DOCTRINAS_COL.get(doc_id, 6)), 0, tint)

static func icono_estrella(canvas: CanvasItem, rect: Rect2, tipo: String, tint: Color = Color.WHITE) -> void:
	icono_crec(canvas, rect, int(ESTRELLAS_COL.get(tipo, 0)), 1, tint)

static func icono_evento(canvas: CanvasItem, rect: Rect2, tipo: String, tint: Color = Color.WHITE) -> void:
	icono_crec(canvas, rect, int(EVENTOS_COL.get(tipo, 5)), 1, tint)

static func icono_merito(canvas: CanvasItem, rect: Rect2, tint: Color = Color.WHITE) -> void:
	icono_crec(canvas, rect, 8, 1, tint)

static func icono_xp(canvas: CanvasItem, rect: Rect2, tint: Color = Color.WHITE) -> void:
	icono_crec(canvas, rect, 9, 1, tint)

static func icono_hud(canvas: CanvasItem, rect: Rect2, idx: int, tint: Color = Color.WHITE) -> void:
	var i := clampi(idx, 0, 15)
	var c := i % 8
	var f := i / 8
	var cw := float(HUD.get_width()) / 8.0
	var ch := float(HUD.get_height()) / 2.0
	canvas.draw_texture_rect_region(HUD, rect, Rect2(float(c) * cw, float(f) * ch, cw, ch), tint)

extends RefCounted
## Hoja VFX de combate unificada en pixel-art NEAREST (Fase 9).
## vfx_combate.png (512x256 = 8x4 celdas de 64x64):
## - Fila 0: 6 fogonazos por clase (cols 0..5) + 2 chispas metálicas de Blindado (cols 6..7)
## - Fila 1: Explosión granada/obús 6f (cols 0..5) + Onda expansiva 2f (cols 6..7)
## - Fila 2: Llama persistente Napalm 4f (cols 0..3) + Ácido tóxico/charco 4f (cols 4..7)
## - Fila 3: Onda subida de nivel/evo 4f (cols 0..3) + Destello de sellado 4f (cols 4..7)

const VFX_TEX := preload("res://arte/vfx/vfx_combate.png")

static func _celda(col: int, fila: int) -> Rect2:
	return Rect2(float(clampi(col, 0, 7)) * 64.0, float(clampi(fila, 0, 3)) * 64.0, 64.0, 64.0)

static func fogonazo(canvas: CanvasItem, boca: Vector2, clase_idx: int, tam: float = 48.0, tint: Color = Color.WHITE) -> void:
	var dst := Rect2(boca.x - tam * 0.14, boca.y - tam * 0.5, tam, tam)
	canvas.draw_texture_rect_region(VFX_TEX, dst, _celda(clampi(clase_idx, 0, 5), 0), tint)

static func chispa_escudo(canvas: CanvasItem, pos: Vector2, u: float, tam: float = 44.0) -> void:
	var f := 0 if u < 0.45 else 1
	var a := clampf(1.0 - u, 0.0, 1.0)
	var s := tam * (0.75 + 0.45 * u)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(pos - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(6 + f, 0), Color(1.0, 1.0, 1.0, a))

static func explosion(canvas: CanvasItem, centro: Vector2, u: float, tam: float = 160.0, con_onda: bool = true) -> void:
	var uf := clampf(u, 0.0, 0.999)
	var f := clampi(int(floor(uf * 6.0)), 0, 5)
	var s := tam * (0.55 + 0.65 * sqrt(uf))
	var a := 1.0 - smoothstep(0.70, 1.0, uf)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(f, 1), Color(1.0, 1.0, 1.0, a))
	if con_onda and uf < 0.55:
		var sw_f := 0 if uf < 0.25 else 1
		var sw_s := tam * (0.60 + 0.85 * (uf / 0.55))
		canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(sw_s * 0.5, sw_s * 0.5), Vector2(sw_s, sw_s)), _celda(6 + sw_f, 1), Color(1.0, 1.0, 1.0, (1.0 - uf / 0.55) * 0.82))

static func llama_napalm(canvas: CanvasItem, pie: Vector2, t_anim: float, tam: float = 42.0, tint: Color = Color.WHITE) -> void:
	var f := int(floor(t_anim * 10.0)) % 4
	var dst := Rect2(pie.x - tam * 0.5, pie.y - tam * 0.92, tam, tam)
	canvas.draw_texture_rect_region(VFX_TEX, dst, _celda(f, 2), tint)

static func acido(canvas: CanvasItem, pos: Vector2, t_anim: float, tam: float = 44.0, es_charco: bool = false, tint: Color = Color.WHITE) -> void:
	var f := (2 + (int(floor(t_anim * 6.0)) % 2)) if es_charco else (int(floor(t_anim * 8.0)) % 2)
	var dst := Rect2(pos.x - tam * 0.5, pos.y - tam * (0.72 if es_charco else 0.5), tam, tam)
	canvas.draw_texture_rect_region(VFX_TEX, dst, _celda(4 + f, 2), tint)

static func subida_nivel(canvas: CanvasItem, centro: Vector2, u: float, tam: float = 96.0) -> void:
	var uf := clampf(u, 0.0, 0.999)
	var f := clampi(int(floor(uf * 4.0)), 0, 3)
	var s := tam * (0.72 + 0.45 * uf)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(f, 3), Color(1.0, 1.0, 1.0, 1.0 - uf * 0.4))

static func sello_destello(canvas: CanvasItem, centro: Vector2, u: float, tam: float = 110.0) -> void:
	var uf := clampf(u, 0.0, 0.999)
	var f := clampi(int(floor(uf * 4.0)), 0, 3)
	var s := tam * (0.65 + 0.65 * uf)
	canvas.draw_texture_rect_region(VFX_TEX, Rect2(centro - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), _celda(4 + f, 3), Color(1.0, 1.0, 1.0, 1.0 - uf * 0.45))

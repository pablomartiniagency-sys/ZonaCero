extends RefCounted
## Piedralba (Zona 2) · Fondo táctico en campo abierto generado con Nano Banana.
## Sustituye por completo el antiguo suelo procedural y los props sueltos
## cumpliendo DIRECCION_ARTISTICA.md (cero ladrillos draw_rect ni collages).
## Escala de mundo C20: 1920 × 1080 en ORIGEN (0, 170).

const FONDO := preload("res://arte/biblioteca/fondos/piedralba_campo.png")
const ORIGEN := Vector2(0, 170)
const TAM := Vector2(1920, 1080)

func dibujar(n: Node2D) -> void:
	n.draw_texture_rect(FONDO, Rect2(ORIGEN, TAM), false)

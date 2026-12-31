# C20.5 · Estado de recursos artísticos (`taller/c205_arte/`)

> **Nota:** Entrega parcial completada con Nano Banana antes de agotarse la cuota (`HTTP 429 RESOURCE_EXHAUSTED`, reset estimado en ~4 h 13 m). **Ningún script, archivo de producción, documentación ni `taller/c204_arte/` ha sido modificado.**

## Archivos completados y verificados en Vulkan (RGBA real, 0 fugas chroma)

| Archivo | Tamaño | Formato | Ancla / Pivote | Fuga chroma | Notas |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `camioneta_3.png` | `1024 × 640` | PNG RGBA | **`(768, 200)`** | `0` verde | Nivel III · 4 ruedas con cadenas, rejas parabrisas, blindaje remachado con estrella blanca, cajas oliva, pedestal vacío **sin arma**, escala `1:1` con `camioneta_1`/`camioneta_4` (`bbox=(133, 129, 916, 621)`). |
| `torreta_1.png` | `512 × 256` | PNG RGBA | **`(176, 208)`** | `0` magenta | Nivel I · ametralladora improvisada de un cañón, apuntando a la derecha, perspectiva lateral 3/4, sin fogonazos. |
| `torreta_2.png` | `512 × 256` | PNG RGBA | **`(176, 208)`** | `0` magenta | Nivel II · ametralladora pesada alimentada por cinta con escudete blindado. |
| `torreta_3.png` | `512 × 256` | PNG RGBA | **`(176, 208)`** | `0` magenta | Nivel III · doble cañón blindado superpuesto. |
| `torreta_4.png` | `512 × 256` | PNG RGBA | **`(176, 208)`** | `0` magenta | Nivel IV · cañón rotatorio pesado (6 cañones) con rejillas térmicas cálidas y manguera amarilla. |
| `comparativa_c205.png` | `1600 × 900` | PNG | — | — | Captura Vulkan con `camioneta_1 + torreta_1`, `torreta_2` (hueco `camioneta_2`), `camioneta_3 + torreta_3` y `camioneta_4 + torreta_4`. |

### Fórmula de montaje recomendada en Godot

Con la camioneta dibujada en `orig` a escala `esc` (ancla en `orig + Vector2(768, 200) * esc`):

```gdscript
var ancla := orig + Vector2(768, 200) * esc
var t_esc := esc * 0.96 # verificado visualmente en comparativa_c205.png
draw_texture_rect(torreta_tex, Rect2(ancla - Vector2(176, 208) * t_esc, Vector2(512, 256) * t_esc), false)
```

## Pendientes al renovarse la cuota de Nano Banana

1. **`camioneta_2.png`** (`1024 × 640` RGBA, ancla `(768, 200)`, restaurada + bidones + radio + ruedas todoterreno).
2. **Escuderos definitivos** (7 PNG `256 × 256` RGBA, pies en `(128, 240)`): `reposo`, `agachado`, `disparo`, `impacto`, `escudo_danado`, `escudo_roto`, `caida`.
3. **Barricadas intermedias** (6 PNG `256 × 256` RGBA, 3/4 vertical como `sacos` de C20.4): `madera_{entero,danado,roto}.png` y `madera_metal_{entero,danado,roto}.png`.
4. **Soldados arrodillados** (6 PNG `256 × 256` RGBA, opcional): variante arrodillada de las 6 clases canónicas de `juego/arte/supervivientes.png`.

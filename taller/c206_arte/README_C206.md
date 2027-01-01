# C20.6 · Campamento vivo y continuidad del convoy (`taller/c206_arte/`)

> **Estado:** Entrega **100 % completada** con **Nano Banana** y verificada en **Godot 4.8 Vulkan** (`1920 × 1080`, `1280 × 720` y `800 × 450`). **No se ha modificado ningún script, archivo de producción, prueba, laboratorio, roadmap, guardado ni las carpetas `taller/c204_arte/` o `taller/c205_arte/`. No se han hecho commits.**

## Recursos finales verificados en `taller/c206_arte/`

| Archivo | Tamaño | Formato | Pivote / Ancla | Fuga chroma | Descripción |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `refugio_sin_camioneta.png` | `1600 × 900` | PNG RGB | Idéntico a `era0_refugio.png` | — | Fondo limpio del Refugio con el vehículo gris y sus haces de luz eliminados del aparcamiento derecho. Fundido suave solo en la esquina inferior derecha (`diff_left = 0.000`, compatibilidad 100 % con `era0_mask.png`). |
| `escuderos_descanso.png` | `1024 × 256` | PNG RGBA (`4 × 1`) | **`(128, 240)`** por celda `256 × 256` | `0` magenta | Escudero canónico de C20.5 en 4 poses de campamento: `0` conversando de pie, `1` sentado junto al escudo, `2` reparando/limpiando el escudo, `3` descansando con casco en mano. Mirillas de escudo selladas en `#1e2b36`. |
| `mantenimiento_convoy.png` | `1024 × 256` | PNG RGBA (`4 × 1`) | **`(128, 240)`** por celda `256 × 256` | `0` magenta | Personal de mantenimiento alrededor del convoy (escala 1:1 con `escuderos_descanso.png`): `0` mecánico canónico agachado revisando ruedas, `1` superviviente cargando caja de suministros, `2` técnico alzando llaves para comprobar la torreta, `3` superviviente portando bidón rojo y caja de herramientas. Sin vehículos, ruedas ni torretas pegados. |
| `comparativa_c206.png` | `1920 × 1080` | PNG RGB | — | — | Comparativa renderizada en **Godot 4.8 Vulkan** (`TEXTURE_FILTER_NEAREST`) de los 3 estados dinámicos (inicial / intermedio / avanzado) + ambos atlas `1024 × 256` RGBA con guías `(128, 240)`. |

## Detalle de celdas

### `escuderos_descanso.png` (`256 × 256`, apoyo de pies en `(128, 240)`)

| Celda | Pose | Tamaño útil | Posición en celda | `y_end` | `mag_leak` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0` | De pie conversando con escudo apoyado | `106 × 208` | `(75, 32)` | `240` | `0` |
| `1` | Sentado junto a su escudo (sin tronco horneado) | `117 × 159` | `(70, 81)` | `240` | `0` |
| `2` | Arrodillado revisando/reparando su escudo | `112 × 143` | `(72, 97)` | `240` | `0` |
| `3` | De pie descansando con casco en la mano | `108 × 207` | `(74, 33)` | `240` | `0` |

### `mantenimiento_convoy.png` (`256 × 256`, apoyo de pies en `(128, 240)`)

| Celda | Pose | Tamaño útil | Posición en celda | `y_end` | `mag_leak` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0` | Mecánico canónico agachado revisando ruedas (llave y trapo, sin rueda) | `121 × 146` | `(60, 94)` | `240` | `0` |
| `1` | Superviviente cargando caja de suministros | `89 × 202` | `(82, 38)` | `240` | `0` |
| `2` | Técnico comprobando la torreta con brazos alzados (sin torreta) | `91 × 234` | `(82, 6)` | `240` | `0` |
| `3` | Superviviente portando bidón rojo de combustible y caja de herramientas | `111 × 207` | `(73, 33)` | `240` | `0` |

## Coordenadas recomendadas en `1600 × 900` y orden de dibujado (validadas en `comparativa_c206.png`)

Todos los vehículos, torretas, escuderos y operarios de mantenimiento se mantienen como **recursos separados y transparentes** para mostrarlos dinámicamente según la progresión.

- **Aparcamiento de la camioneta roja dinámica:**
  - `Nivel I`: `camioneta_1.png`, origen `Vector2(1110, 560)`, escala `0.42`.
  - `Nivel II–III`: `camioneta_2.png` / `camioneta_3.png`, origen `Vector2(1110, 560)`, escala `0.43`.
  - `Nivel IV`: `camioneta_4.png`, origen `Vector2(1082, 540)`, escala `0.46`.
  - **Torreta montada:** `ancla := orig + Vector2(768, 200) * esc`, `t_esc := esc * 0.96`, `t_pos := ancla - Vector2(176, 208) * t_esc`.
  - **Orden Y del vehículo:** `truck_bottom_y := orig.y + cam_tex.get_height() * esc * 0.96`.
- **Escuderos descansando (`escuderos_descanso.png`, pies en `(x, y)`, `draw_h = 128 px`):**
  - Sentado en tronco derecho (`celda 1`): `Vector2(898, 636)`
  - Conversando en el claro (`celda 0`): `Vector2(972, 695)`
  - Reparando su escudo (`celda 2`): `Vector2(896, 766)`
  - Casco en mano junto al convoy (`celda 3`): `Vector2(1042, 644)`
- **Personal de mantenimiento del convoy (`mantenimiento_convoy.png`, pies en `(x, y)`, `draw_h = 126–128 px`):**
  - **Detrás de la camioneta en orden Y** (`y < truck_bottom_y`):
    - `celda 2` (técnico comprobando `torreta_4`): `Vector2(1506, 706)`, `h = 126`, `flip_x = false` (sus manos quedan alineadas bajo el cañón/soporte de la torreta trasera).
  - **Delante de la camioneta en orden Y** (`y > truck_bottom_y`):
    - `celda 1` (cargando suministros desde el claro): `Vector2(1016, 818)`, `h = 128`, `flip_x = true` (`Vector2(1018, 798)` en Nivel II).
    - `celda 0` (mecánico revisando rueda delantera/central): `Vector2(1378, 848)` en Nivel IV (`Vector2(1372, 838)` en Nivel I, `Vector2(1370, 842)` en Nivel II), `h = 128`, `flip_x = false`.
    - `celda 3` (bidón rojo y caja de herramientas junto al lateral derecho): `Vector2(1538, 838)`, `h = 126`, `flip_x = false`.

### Fórmula genérica de colocación por pies (`TEXTURE_FILTER_NEAREST`)

```gdscript
var cw := float(tex.get_width()) / 4.0 # 256.0
var ch := float(tex.get_height())       # 256.0
var src := Rect2(float(col) * cw, 0.0, cw, ch)
var sc := draw_h / ch
var dw := cw * sc
var dh := ch * sc
var dst := Rect2(feet.x - dw * 0.5, feet.y - 240.0 * sc, dw, dh)
if flip_x:
    dst = Rect2(dst.position.x + dw, dst.position.y, -dw, dh)
draw_texture_rect_region(tex, dst, src, tint, false)
```

*(Para sombras de contacto, usar polígono local bajo `feet` sin reiniciar la transformada de cámara con `draw_set_transform_matrix(Transform2D.IDENTITY)`.)*

# C20.5 · Inventario completo de recursos artísticos (`taller/c205_arte/`)

> **Estado:** **COMPLETO (100 %)**. Todos los recursos han sido generados con **Nano Banana**, recortados a **PNG RGBA con transparencia real verificada** y probados visualmente en **Godot 4.8 Vulkan** (`comparativa_c205.png`). No se ha modificado código, producción, documentación compartida, laboratorio, guardados ni `taller/c204_arte/`. No se han hecho commits.

## Vista global verificada

- **`comparativa_c205.png`** (`1920 × 1080` PNG) — hoja maestra en Vulkan con las **4 camionetas (`I–IV`) + 4 torretas (`I–IV`) montadas**, los **7 escuderos sobre línea de pies `y = 240`**, las **3 familias de barricadas apiladas** (`sacos`, `madera`, `madera_metal`) y los **6 soldados arrodillados delante de `supervivientes.png`**.

---

## 1. Camionetas intermedias (`1024 × 640` RGBA · ancla exacto `(768, 200)`)

Escala `1:1` coherente con `taller/c204_arte/camioneta_1.png` y `camioneta_4.png`. Todas miran a la izquierda, **sin arma incorporada**.

| Archivo | Tamaño | Ancla torreta | BBox útil | Notas |
| :--- | :--- | :--- | :--- | :--- |
| `camioneta_2.png` | `1024 × 640` | **`(768, 200)`** | `(142, 130, 924, 609)` | Nivel II · carrocería roja restaurada, bidones verdes, radio de campaña, ruedas todoterreno, defensa ligera, caja reforzada, pedestal vacío. |
| `camioneta_3.png` | `1024 × 640` | **`(768, 200)`** | `(133, 129, 916, 621)` | Nivel III · 4 ruedas con cadenas, rejas parabrisas, blindaje remachado con estrella blanca, cajas oliva, pedestal vacío. |

*(Nivel I y Nivel IV permanecen intactos en `taller/c204_arte/camioneta_1.png` y `taller/c204_arte/camioneta_4.png`.)*

---

## 2. Torretas compatibles (`512 × 256` RGBA · pivote exacto `(176, 208)`)

Orientadas a la derecha, perspectiva lateral elevada 3/4 a juego con las camionetas, **sin fogonazos ni efectos**.

| Archivo | Tamaño | Pivote | Fuga magenta | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `torreta_1.png` | `512 × 256` | **`(176, 208)`** | `0` | Nivel I · ametralladora improvisada de un cañón. |
| `torreta_2.png` | `512 × 256` | **`(176, 208)`** | `0` | Nivel II · ametralladora pesada por cinta con escudete blindado. |
| `torreta_3.png` | `512 × 256` | **`(176, 208)`** | `0` | Nivel III · doble cañón blindado. |
| `torreta_4.png` | `512 × 256` | **`(176, 208)`** | `0` | Nivel IV · cañón rotatorio pesado (6 cañones, rejillas cálidas). |

```gdscript
# Montaje verificado en comparativa_c205.png:
var ancla := orig_camioneta + Vector2(768, 200) * esc
var t_esc := esc * 0.96
draw_texture_rect(torreta_tex, Rect2(ancla - Vector2(176, 208) * t_esc, Vector2(512, 256) * t_esc), false)
```

---

## 3. Escudero definitivo (`256 × 256` RGBA · pies en `(128, 240)`)

Mismo personaje mirando a la derecha (casco oliva, uniforme verde, escudo azul grisáceo con doble galón amarillo `>>`, pistola). Las poses de pie comparten exactamente la misma altura (`208 px`, `y = 32..239`).

| Archivo | Tamaño | Apoyo | Notas |
| :--- | :--- | :--- | :--- |
| `escudero_reposo.png` | `256 × 256` | `(128, 240)` | Guardia defensiva de pie. |
| `escudero_agachado.png` | `256 × 256` | `(128, 240)` | Protección rodilla en tierra tras el escudo. |
| `escudero_disparo.png` | `256 × 256` | `(128, 240)` | Disparo con pistola asomando por el borde del escudo. |
| `escudero_impacto.png` | `256 × 256` | `(128, 240)` | Recepción de impacto firme sobre el escudo. |
| `escudero_escudo_danado.png` | `256 × 256` | `(128, 240)` | Escudo abollado y visor agrietado (`h = 208 px`). |
| `escudero_escudo_roto.png` | `256 × 256` | `(128, 240)` | Escudo destrozado sosteniendo muñón + pistola al descubierto (`h = 208 px`). |
| `escudero_caida.png` | `256 × 256` | `(128, 240)` | Caído horizontal junto a pistola y restos del escudo. |

---

## 4. Barricadas intermedias (`256 × 256` RGBA · vertical recta `0°`, `y = 6..249`)

Misma perspectiva elevada 3/4 (~50–55°) y apilado vertical continuo que `taller/c204_arte/sacos_*.png` (verificadas a `96 × 96` con paso `71 px`).

| Familia | Archivos | Brecha central en `roto` |
| :--- | :--- | :--- |
| **Madera** | `madera_entero.png`, `madera_danado.png`, `madera_roto.png` | `mid_cov = 0.025` (abierta) |
| **Madera + Metal** | `madera_metal_entero.png`, `madera_metal_danado.png`, `madera_metal_roto.png` | `mid_cov = 0.013` (abierta) |

---

## 5. Soldados arrodillados (`256 × 256` RGBA · rodilla/pies en `(128, 240)`)

Variantes arrodilladas mirando a la derecha de las **6 clases canónicas** de `juego/arte/supervivientes.png`, diseñadas para formar una **primera fila agachada delante de los tiradores de pie**:

- `arrodillados/voluntario_arrodillado.png`
- `arrodillados/exploradora_arrodillada.png`
- `arrodillados/cazador_arrodillado.png`
- `arrodillados/soldado_arrodillado.png`
- `arrodillados/francotiradora_arrodillada.png`
- `arrodillados/comando_arrodillado.png`

*(Nota técnica: en `camioneta_2.png` el detector de verde marca los bidones oliva legítimos de la caja, y en `francotiradora_arrodillada.png` el detector de magenta marca el borgoña legítimo de su capa; los fondos exteriores son `100 %` transparentes y todos los fragmentos huérfanos entre celdas han sido eliminados.)*

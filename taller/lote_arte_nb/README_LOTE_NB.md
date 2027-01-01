# Lote integral Nano Banana (`taller/lote_arte_nb/`)

> **Estado:** **12 de 12 piezas prioritarias COMPLETADAS** (más **6/6 retratos definitivos** en `retratos_minijefes.png` y el reemplazo semi-realista de **`contratos.png`**). Se detuvo al iniciar los 9 `banners/*.png` por el límite semanal de cuota (`HTTP 429 RESOURCE_EXHAUSTED`, reset estimado: **~93 h 33 m**).
>
> **Higiene respetada:** No se ha modificado ningún script, archivo de producción, prueba, laboratorio, roadmap, guardado, `juego/arte/` ni las carpetas `taller/c204_arte/`, `taller/c205_arte/` o `taller/c206_arte/`. No se han hecho commits.

## Inventario completo y destino recomendado para Codex

### Oleada A · 4 mapas en campo abierto (`fondos_campo/`, `1920 × 1080` RGB PNG) → **cierra 12/12 mapas**

| Archivo en `taller/lote_arte_nb/fondos_campo/` | Tamaño | Región / Zona | Destino recomendado en `juego/arte/` |
| :--- | :--- | :--- | :--- |
| `rio_claro_campo.png` | `1920 × 1080` RGB | R3 · `07 Río Claro` (noche lluviosa, puente roto y presa) | `juego/arte/biblioteca/fondos/rio_claro_campo.png` |
| `costa_norte_campo.png` | `1920 × 1080` RGB | R3 · `09 Costa Norte` (noche portuaria, viaducto y grúas) | `juego/arte/biblioteca/fondos/costa_norte_campo.png` |
| `nueva_aurora_campo.png` | `1920 × 1080` RGB | R4 · `10 Nueva Aurora` (amanecer carmesí, subestación y metro) | `juego/arte/biblioteca/fondos/nueva_aurora_campo.png` |
| `ciudad_central_campo.png` | `1920 × 1080` RGB | R4 · `11 Ciudad Central` (cúpula Estación Central y museo) | `juego/arte/biblioteca/fondos/ciudad_central_campo.png` |

*(Los 4 cumplen `DIRECCION_ARTISTICA.md`: cero texto, cero vehículos/personajes/obstáculos en la calzada, plataforma izquierda despejada y paleta exacta de `santa_lucia_campo.png` y `ultimo_bastion_campo.png`.)*

### Oleada B · 4 Eras del Campamento sin vehículo (`campamento_eras/`, `1600 × 900` RGB PNG) → **cierra 5/5 Eras**

Todos fueron fundidos con máscara suave únicamente en el cuadrante inferior derecho (`x >= 980, y >= 505`), preservando **`diff_left = 0.000`** y **`diff_top = 0.000`** respecto a los originales para compatibilidad exacta al píxel con `era1_mask.png`–`era4_mask.png`.

| Archivo en `taller/lote_arte_nb/campamento_eras/` | Tamaño | Compatibilidad | Destino recomendado en `juego/arte/` |
| :--- | :--- | :--- | :--- |
| `era1_puesto_sin_camioneta.png` | `1600 × 900` RGB | `era1_mask.png` (`diff_left=0.000`) | `juego/arte/campamento/era1_puesto_sin_camioneta.png` |
| `era2_operaciones_sin_camioneta.png` | `1600 × 900` RGB | `era2_mask.png` (`diff_left=0.000`) | `juego/arte/campamento/era2_operaciones_sin_camioneta.png` |
| `era3_mando_sin_camioneta.png` | `1600 × 900` RGB | `era3_mask.png` (`diff_left=0.000`) | `juego/arte/campamento/era3_mando_sin_camioneta.png` |
| `era4_amanecer_sin_camioneta.png` | `1600 × 900` RGB | `era4_mask.png` (`diff_left=0.000`) | `juego/arte/campamento/era4_amanecer_sin_camioneta.png` |

*(Era 0 limpia está entregada en `taller/c206_arte/refugio_sin_camioneta.png`.)*

### Oleada C · 4 Minijefes definitivos (`minijefes/`, `1024 × 256` RGBA, `4 × 1` celdas `256 × 256`) → **cierra 6/6 Minijefes**

Todas las celdas miran a la **izquierda** (`0: Avance`, `1: Telegrafía/Carga`, `2: Ataque`, `3: Derrota`), alineadas en **`y_end = 244`** (idéntico a `escudero_acciones.png` y `carnicero_acciones.png`) y con **`mag_leak = 0`**. `coloso_acciones.png` se separó mediante componentes conexas 2D reales para no recortar la punta del pilar de hormigón sobre la onda de choque.

| Archivo en `taller/lote_arte_nb/minijefes/` | Tamaño | Celdas (W×H) y `y_end` | Destino recomendado en `juego/arte/` |
| :--- | :--- | :--- | :--- |
| `acechador_acciones.png` | `1024 × 256` RGBA | `155×200`, `162×174`, `200×182`, `204×79` (`y_end=244`) | `juego/arte/jefes/acechador_acciones.png` |
| `cirujano_acciones.png` | `1024 × 256` RGBA | `130×178`, `124×222`, `217×161`, `192×81` (`y_end=244`) | `juego/arte/jefes/cirujano_acciones.png` |
| `coloso_acciones.png` | `1024 × 256` RGBA | `138×152`, `142×226`, `190×151`, `163×93` (`y_end=244`) | `juego/arte/jefes/coloso_acciones.png` |
| `matriarca_acciones.png` | `1024 × 256` RGBA | `133×192`, `148×214`, `225×180`, `208×81` (`y_end=244`) | `juego/arte/jefes/matriarca_acciones.png` |
| `retratos_minijefes.png` | `384 × 64` RGBA | `6 × 64×64` (**6/6 definitivos Nano Banana**: `0=Escudero`, `1=Carnicero`, `2=Acechador`, `3=Cirujano`, `4=Coloso`, `5=Matriarca`) | `juego/arte/jefes/retratos_minijefes.png` |

### Oleada D · Reemplazo v0.8 (`reemplazos_v08/`)

| Archivo en `taller/lote_arte_nb/reemplazos_v08/` | Tamaño | Descripción | Destino recomendado en `juego/arte/` |
| :--- | :--- | :--- | :--- |
| `contratos.png` | `768 × 512` RGB | Rejilla `3 × 2` (`256 × 256` por retrato) en pixel art semi-realista canónico fiel a `supervivientes.png` (sustituye el trazo cartoon antiguo). | `juego/arte/iconos/contratos.png` |

## Láminas de revisión

- **`resumen_lote_nb.png`** (`1920 × 1080` RGB): mosaico con **12/12 piezas prioritarias** (4 mapas + 4 eras limpias + 4 minijefes definitivos + 6/6 retratos).
- **`resumen_reemplazos_v08.png`** (`1920 × 1080` RGB): comparativa Antes (cartoon) ↔ Después (semi-realista canónico) de `contratos.png` y lista de banners pendientes por cuota.

## Pendiente tras reset de cuota semanal (~93 h 33 m)

1. **9 banners en `juego/arte/iconos/banners/`** (`384 × 190` RGB, sustituir estilo cartoon/anime por semi-realista canónico):
   - Clases (6): `equipo_voluntario.png`, `equipo_exploradora.png`, `equipo_cazador.png`, `equipo_soldado.png`, `equipo_francotiradora.png`, `equipo_comando.png`.
   - Especialidades (3): `espec_rafaga.png`, `espec_perforante.png`, `espec_napalm.png`.
2. **Opcionales posteriores:** versión ilustrada final de `juego/arte/vfx/vfx_combate.png`, retoque menor de raíles en `valle_verde_campo.png` y sustitución de `aldeas.png` / `f03_peloton.png` si siguen en uso.

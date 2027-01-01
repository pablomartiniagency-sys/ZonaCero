# Zona Cero · Dirección artística y criterios de calidad

> **Principio rector:** ante la falta de un sprite o escenario a la altura del juego, **se espera a una IA dedicada de imagen (Nano Banana)** para ilustrar la pieza completa. **No se apilan parches geométricos por código sobre pixel art** ni se entregan collages provisionales que luego haya que reescribir.

Este documento es vinculante para **`codex/produccion`** y **`codex/preproduccion`**.

---

## 1. Estilo canónico y paleta

- **Estilo único:** pixel art 2D semi-realista, detallado, con contorno oscuro limpio (`#0d1921`).
- **Iluminación:** luz cálida puntual desde arriba-izquierda (`#ffbf54`) frente a sombras frías azul-pizarra (`#0d1921`–`#1a303a`).
- **Referencias cerradas del proyecto:**
  - Escenarios y atmósfera: `juego/arte/campamento/era0_refugio.png`–`era4_amanecer.png`, `juego/arte/pueblos_fondo.png`, `juego/arte/ciudades_fondo.png`, `juego/arte/metropolis_fondo.png`, `juego/arte/biblioteca/fondos/valle.png`, `juego/arte/escenarios/taller.png`.
  - Estructuras y portales: `juego/arte/biblioteca/estructuras/aserradero.png`, `juego/arte/escenarios/portales_12.png`, `juego/arte/escenarios/laterales.png`, `juego/arte/accesos.png`.
  - **Diseño canónico de las 6 clases:** `juego/arte/supervivientes.png` + `juego/arte/brigada/rostros.png` + `juego/arte/campamento/personajes_camp_1.png` y `personajes_camp_2.png` (Voluntario joven con pañuelo rojo, Exploradora, Cazador, Soldado, Francotiradora con capucha, Comando con casco táctico).

---

## 2. Siete reglas obligatorias (criterio de aceptación / rechazo)

1. **Un solo estilo visual.** Prohibido mezclar arte cartoon/chibi, trazo grueso infantil, vectores planos o collages fotográficos con el pixel art semi-realista canónico.
2. **Cero parches geométricos por código sobre arte.** Prohibido dibujar tejados, chapas, focos, humo (`draw_circle`), roturas (`sin(x)`) o suelos de ladrillos repetitivos (`draw_rect` en cuadrícula) encima o al lado de sprites ilustrados. Toda mejora de edificio o escenario se entrega como **sprite ilustrado completo de una pieza**.
3. **Cero iconos de interfaz en el mundo.** Los iconos de UI/HUD (`reparar.png`, escudos de `crecimiento_f6.png`, retratos cortados de `rostros.png`) **solo pueden usarse en paneles y HUD**, nunca pegados sobre edificios ni sustituyendo cuerpos completos en el campo de batalla.
4. **Iluminación y contraste jugable.** Los suelos de combate deben ser **orgánicos, sobrios y de bajo contraste** para que enemigos, proyectiles, granadas, minas y VFX se lean al instante. Prohibido introducir colores neón fuera de VFX o Eras avanzadas.
5. **Perspectiva e integración espacial.** Prohibidos los recortes por la cabecera superior o los vanos transparentes que muestren paredes planas falsas detrás. Toda sombra de contacto se dibuja con **polígono local** (nunca llamando `draw_set_transform_matrix(Transform2D.IDENTITY)` dentro de subfunciones que puedan estar bajo una transformada de cámara).
6. **Estándar técnico de generación (Nano Banana).** Fondo chroma sólido y uniforme sin halos ni fugas de color al recortar, cuadrículas regulares alineadas por pies/baseline, `TEXTURE_FILTER_NEAREST` en Godot y validación automática con `pruebas/validar_sprites.gd` (`0 fallos`).
7. **Puerta de calidad obligatoria.** Ninguna entrega visual se aprueba sin inspección crítica real en Vulkan a **`1280 × 720`** y **`800 × 450`**. Si algo parece pegatina, parche o bloque provisional, se descarta y se espera a la pieza ilustrada final.

---

## 3. Clasificación actual del catálogo

### Estándar aprobado (se conserva)
- **Campamento:** `era0_refugio.png`–`era4_amanecer.png`, sus máscaras `era*_mask.png`, `personajes_camp_1.png`, `personajes_camp_2.png`, `constelacion_fondo.png`.
- **Fondos modernos:** `pueblos_fondo.png`, `ciudades_fondo.png`, `metropolis_fondo.png`, `biblioteca/fondos/valle.png`, `escenarios/taller.png`.
- **Mapas en campo abierto (`1920 × 1080`, `16:9`, 8 de 12 aprobados con Nano Banana):**
  - **R1 · Aldeas (3/3):** `biblioteca/fondos/el_pinar_campo.png`, `las_eras_campo.png`, `valle_verde_campo.png`.
  - **R2 · Pueblos (3/3):** `biblioteca/fondos/piedralba_campo.png`, `san_roman_campo.png`, `puerto_viejo_campo.png`.
  - **R3 · Ciudades (1/3):** `biblioteca/fondos/santa_lucia_campo.png`.
  - **R4 · Metrópolis (1/3):** `biblioteca/fondos/ultimo_bastion_campo.png`.
- **Referencias visuales objetivo (fuera de `juego/`):** `docs/referencias/concepto_combate_ultimo_bastion.png` y `REFERENCIAS.md`.
- **Portales y laterales limpios (`K02`):** `escenarios/portales_12.png`, `escenarios/laterales.png`, `accesos.png`.
- **Defensores y equipamiento (`K01`):** `supervivientes.png`, `brigada/rostros.png`, `defensores/evoluciones/*.png`, `defensores/complementos_f3.png`, `complementos_f4.png`, `complementos_f5.png`, `pruebas/arte/f03_fortines.png`, `pruebas/arte/f03_torretas.png`.
- **Horda, jefes y VFX (`K01`):** `zombis.png` (+ variantes `arrastre`, `decapitado`, `sin_brazo`, `sin_brazos`, `una_pierna`, `restos`), `horda/*_acciones.png`, `jefes/*_acciones.png` (4 regionales + 6 minijefes), `retratos_jefes.png`, `retratos_minijefes.png`, `vfx/vfx_combate.png`.
- **Biblioteca e iconos finales:** `biblioteca/estructuras/*` (incluye `aserradero_niveles.png`, `3840 × 416`, `5 × 1`, niveles 1–5 con Nano Banana), `biblioteca/barricadas/*`, `biblioteca/pinar/*`, `biblioteca/suministros/*`, `biblioteca/habilidades/*`, `parapetos.png`, `iconos/crecimiento_f6.png`, `hud_ui_f6.png`, `galones.png`, `equipo_iconos.png`, `habilidades_cat.png`, `ui/marcos_eras.png`, `defensas/telescopio.png`.

### Eliminados en la limpieza de 2026-12-29
- `taller/piedralba_c203/` — maqueta descartada por parches geométricos, ladrillos procedurales, cabezas flotando e iconos UI sobre el edificio.
- `taller/campamento_v2/` — maqueta antigua de Economía V2 (`2–8` puestos), superada por C20.
- `taller/pinar_c20/` — maqueta ya integrada y superada por `pruebas/c20_pinar_campamento.gd`.
- `juego/arte/campamento_fondo.png` — duplicado exacto de `era0_refugio.png` sin referencias.
- `juego/arte/escenarios/portales.png` — versión antigua de 9 celdas con artefacto blanco en alfa (sustituida por `portales_12.png`).
- `juego/arte/zombis/blindado_sprite.png`, `corredor_sprite.png`, `mutante_sprite.png` — sprites antiguos sueltos sin referencias (sustituidos por `juego/arte/horda/*_acciones.png`).

### En uso hoy, marcados para sustitución futura (no borrar sin reemplazo)
- `juego/arte/iconos/contratos.png` y `juego/arte/iconos/banners/*` — estilo cartoon/trazo grueso que choca con `supervivientes.png` y `brigada/rostros.png`.
- `juego/arte/aldeas.png`, `aldeas-atlas.png`, `aldeas-libre.png` — paleta naranja/dorada supersaturada frente a la atmósfera nocturna/crepuscular del resto del juego.
- `pruebas/arte/f03_peloton.png` — buena factura técnica, pero los 6 personajes no coinciden con el diseño canónico de `supervivientes.png`.
- Suelo provisional de zona 2 (Piedralba) en `pruebas/c20_pinar_terreno.gd` y persiana provisional dibujada por código en `pruebas/c20_pinar_campamento.gd`.

---

## 4. Guía canónica de mapas en campo abierto (4 Regiones × 3 Zonas)

Todos los fondos tácticos nuevos (`1920 × 1080`, `16:9`, Nano Banana) siguen esta progresión narrativa y espacial obligatoria:

### Progresión de 4 regiones y horarios

| Región (Era) | Escala jugable objetivo | Identidad visual y horario | Qué se prohíbe |
| :--- | :--- | :--- | :--- |
| **R1 · Aldeas** (*Refugio*) | 1–7 defensores · ~180–250 zombis | Bosque rural, campos de trigo seco y mina al **atardecer crepuscular frío** (`#152631`, faroles `#ffbf54`). | Paleta naranja/dorada diurna supersaturada de `aldeas.png`. |
| **R2 · Pueblos** (*Puesto avanzado*) | 7–20 defensores · ~250–500 zombis | **Pueblo rural posapocalíptico**: casas de piedra/revoco, teja terracota, chapa oxidada, calle asfaltada/adoquín, plaza del mercado y puerto con faro. | **Castillos medievales**, almenas, torreones y escudos heráldicos. |
| **R3 · Ciudades** (*Operaciones*) | 20–45 defensores · ~500–1.200 zombis | **Noche lluviosa urbana** (`#0b1526`–`#1a3245`), farolas cian frío y ámbar, fachadas tapiadas, ambulancias, viaductos y asfalto húmedo sobrio. | Texto legible (cero `"URGENCIAS"`), rayas fuertes de lluvia y neón cyberpunk. |
| **R4 · Metrópolis** (*Mando*) | 45–80 defensores · 1.500–3.000 zombis | **Amanecer carmesí** (`#1e122c` → `#6a2841` → `#ff9b54`), rascacielos en ruinas, viaducto colapsado y gran avenida/plaza de 6 carriles. | Cristales mágicos rosas, láseres sci-fi y edificios tapando la calzada. |

### Estándar espacial, cámara y objetivo de combate

- **Cámara táctica elevada 3/4:** ~55° en Aldeas y Pueblos; **apertura progresiva hasta ~65° panorámico en Metrópolis** para alojar 80 defensores y cientos de zombis simultáneos con lectura clara.
- **Franja norte:** horizonte, bosque o fachadas compactas arriba (`y: 0%..34–37%` en R1–R3; `y: 0%..32%` en R4). El código debe respetar la banda jugable `y_min..y_max` de cada mapa para que ninguna unidad pise puertas, aceras ni la valla norte.
- **Plataforma izquierda (`x: 0%..24–27%`):** 100 % plana y despejada, separada por una línea natural en ligera perspectiva (tablón, bordillo o franja amarilla-negra). Reserva espacio limpio para:
  - la **camioneta roja de expedición** al borde izquierdo, con torreta manual giratoria desde El Pinar. Se reconocen cabina roja, faros redondos, estrella, techo crema y pañuelo. El vehículo viaja entre mapas y se refuerza durante la progresión. Se descarta el raíl obligatorio.
  - las **seis clases canónicas** detrás de un único frente. C20.5 prueba una única barrera de sacos, madera o refuerzo y un escudero con pistola por cada tramo sustituido. C20.6 usa siete poses de combate, tres estados por material y seis clases arrodilladas. Los supervivientes se sientan o toman guardia junto a la hoguera según su clase.

El asentamiento permanente conserva cabaña, hoguera y terreno mientras crece. Los altos de expedición reflejan cada región y los reclutas, incluidos los escuderos descansando con los escudos apoyados. Son criterios artísticos para producción futura.
- **Calzada central (`x: 24–27%..100%`):** 100 % plana, despejada y de bajo contraste. Prohibidos coches, fuentes, cráteres, fardos, puestos o barreras en medio del combate.
- **Franja sur:** bordillo/cuneta con atrezo (cajas, matojos, camioneta oxidada o bolardo) únicamente en las esquinas inferiores, fuera del pasillo de combate.
- **Higiene de mapa:** cero texto, letras o números legibles, cero HUD/UI pintado, cero personajes/zombis/torretas horneados en el fondo.

---

## 5. Inventario visual y siguientes entregas

- **Campo abierto.** Los ocho mapas previos y los cuatro entregados en [el lote de Nano Banana](taller/lote_arte_nb/README_LOTE_NB.md) cubren los doce escenarios. C20.10 enlaza El Pinar, Piedralba, Las Eras, San Román y Valle Verde. La pestaña Ruta presenta los doce horizontes y marca las siete zonas futuras, incluidas las vistas de Río Claro, Costa Norte, Nueva Aurora y Ciudad Central del taller.
- **Campamento y convoy.** El refugio limpio y los cuatro fondos de `taller/lote_arte_nb/campamento_eras/` se usan en el prototipo. C20.9 sustituye el calendario acelerado de C20.8 por hitos en 3, 6, 9 y 12 para cuentas nuevas, respetando la apariencia previa de perfiles v2. Mantener el anclaje de la hoguera, los escuderos y los operarios de mantenimiento. Chasis I–IV depende de las tres piezas del vehículo y la torreta refleja la mejora de armamento.
- **Minijefes.** San Román usa el Carnicero existente. El Escudero y el Carnicero se suman a las cuatro hojas nuevas revisadas en [la lámina del lote](taller/lote_arte_nb/resumen_lote_nb.png). C20.10 usa la hoja nueva del Acechador en Valle Verde y los retratos del Escudero, el Carnicero y el Acechador en la interfaz. Las cuatro hojas nuevas aún no sustituyen las de producción. El Gigante de Las Eras sigue compartiendo el arte del Coloso.
- **Contratos.** [Comparativa de los seis retratos](taller/lote_arte_nb/resumen_reemplazos_v08.png). En C20.10 las seis tarjetas de Clases usan los contratos del taller, revisados a 800 × 450 y 1280 × 720. La barra de reclutamiento conserva los bustos de supervivientes. La campaña principal mantiene su propio atlas.
- **Pendientes.** Seis banners de clase y tres de especialidad, ilustración específica de la botica de San Román y de la mina sellada de Valle Verde, y hoja propia del Gigante. Los retoques de VFX y raíles de Valle Verde son opcionales. Revisar `aldeas.png` y `f03_peloton.png` si se mantienen en uso.

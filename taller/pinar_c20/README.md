# Taller visual · Campamento de El Pinar (C20)

Propuesta visual y funcional aislada para evaluar el flujo posterior a la batalla de **El Pinar** en campo abierto (pelotón automático + torreta manual desde el inicio, Era 0 · Refugio).

- **Ubicación exclusiva:** `taller/pinar_c20/`.
- **No modifica** producción (`juego/`), prototipos (`pruebas/c20_*.gd`), laboratorio (`plan/`), roadmap (`PLAN_1_0.md` / `Plan.html`) ni guardados.
- **Sin compras automáticas ni cambios económicos.** Todas las cifras proceden de `plan/pinar.html` (semilla `19026`) y del prototipo C20 (`36` oro inicial, `1` Voluntario, `Torreta I`, `31` oro por 2.º Voluntario, `35` oro por Torreta II).

## Cómo ver la propuesta

### 1. Comparativa visual (800 × 450 y 1280 × 720)
Abre [comparativa.html](comparativa.html) en el navegador. Permite alternar entre:
- **Lado a lado** (`1280 × 720` y `800 × 450`)
- **Solo 1280 × 720** / **Solo 800 × 450**
- **Píxel nítido ON/OFF**
- **Filtro por pantalla** (`1 · Victoria` a `6 · Elección`)

### 2. Maqueta interactiva en Godot 4.8
```powershell
& '.\motor\Godot_v4.8-stable_win64.exe' --path juego --script ..\taller\pinar_c20\campamento_pinar_c20.gd
```
Atajos:
- `1`–`6`: cambiar de pantalla.
- `Izq` / `Der`: pantalla anterior / siguiente.
- En la pantalla `6 · Elección`: clic o `R` / `T` / `Espacio` solo **resalta la vista previa** (sin comprar).
- `Esc`: salir.

### 3. Regenerar las 12 capturas (Vulkan)
```powershell
& '.\motor\Godot_v4.8-stable_win64_console.exe' --path juego --script ..\taller\pinar_c20\campamento_pinar_c20.gd -- --capturar
```
Guarda 12 PNG en `taller/pinar_c20/capturas/`.

## Las 6 pantallas incluidas

| # | Archivo base | Contenido y datos mostrados |
| --- | --- | --- |
| 1 | `01_victoria_aserradero` | Victoria (`Mixto`, semilla `19026`): aserradero sellado con persiana y baliza verde, `01:10`, `181/181`, `4/4` vivos, `1` brecha, `60 oro`, `+1 Herram.`, `+2 Méritos`. |
| 2 | `02_derrota_fortificacion` | Derrota (`Apoyo`, semilla `19026`): aserradero aún con luz roja, atalaya derrumbada, brechas y `Torreta I` sobrecalentada; `163/181`, `5 brechas`, `199 oro` perdido (próximo intento `36`), conserva `+1 Herram.` y `+1 Mérito`. |
| 3 | `03_resumen_bajas` | Barra proporcional y 4 tarjetas amplias con los colores de `plan/pinar.html`: Pelotón `92` (`50,8 %`), Torreta `52` (`28,7 %`), Granadas `34` (`18,8 %`), Minas `3` (`1,7 %`). Incluye referencia de derrota `Apoyo` (`40/46/50/27`). |
| 4 | `04_recompensas_veterania` | Separación clara entre oro temporal (`60 final -> 36 al reiniciar`), Herramientas permanentes (`+1`, reserva muestra `3`) y Méritos permanentes (`+2` / `+1` en derrota, reserva muestra `5`), más la escalera futura de **Veteranía** (`Recluta`, `Vigía`, `Guardia`, `Veterano`). |
| 5 | `05_campamento_asentamiento` | Escena viva de Era 0 (`era0_refugio.png`) integrando el **Aserradero recuperado** (sprite sólido + baliza verde + bandera + troncos), cabaña, hoguera, Voluntario y `Torreta I` frente a dos **solares en planos** (`Taller · Obra futura` y `Veteranía · Próxima`). |
| 6 | `06_eleccion_inicial` | Estado inicial (`36 oro`, `1/7 Voluntarios`, `Torreta I manual`) y 3 tarjetas simétricas: **2.º Voluntario (`31`, quedan `5`)**, **Torreta II (`35`, queda `1`)** y **Ahorrar (`0`, conservas `36`)**. |

## Recursos gráficos reutilizados (solo lectura)

- `juego/arte/campamento/era0_refugio.png` — Fondo principal del Refugio (pantalla 5) y fondo atenuado de pantallas 3, 4 y 6.
- `juego/arte/biblioteca/fondos/valle.png` — Valle boscoso de pinos en pantallas 1 y 2.
- `juego/arte/biblioteca/estructuras/aserradero.png` — Aserradero recuperado (1, 5) y en alarma roja (2).
- `juego/arte/biblioteca/estructuras/torre.png` — Atalaya derrumbada en derrota (2).
- `juego/arte/biblioteca/barricadas/puntal_entero.png`, `puntal_roto.png`, `muro_roto.png` — Empalizada intacta (1, 5) y rota (2).
- `juego/arte/biblioteca/pinar/troncos.png`, `tocon.png`, `peligro.png`, `farol.png`, `caja.png`, `alambrada.png` — Atrezo de madera y señalización de El Pinar.
- `juego/arte/biblioteca/suministros/bandera.png`, `moneda.png`, `reparar.png` — Bandera, icono de oro y caja de herramientas.
- `juego/arte/biblioteca/habilidades/sacos.png`, `esquirlas.png` — Sacos de trinchera e icono de minas.
- `juego/arte/campamento/personajes_camp_1.png` — Voluntario sentado junto al fuego/aserradero (1, 5).
- `juego/arte/brigada/rostros.png` — Retratos de Voluntarios (3, 6).
- `juego/arte/iconos/galones.png` — Iconos de Méritos y rangos de Veteranía (1, 2, 4, 5).
- `juego/arte/iconos/crecimiento_f6.png` — Iconos de obras (`estacas`, `yunque/taller`) en pantalla 5.
- `juego/arte/iconos/hud_ui_f6.png` — Icono de cronómetro para la opción de ahorrar (6).
- `juego/arte/vfx/vfx_combate.png` — Explosión pixel art para granadas (3).
- `pruebas/arte/f03_torretas.png` — Torretas I, II y III (cargadas con `Image.load_from_file`, sin crear `.import`).
- `juego/fuentes/jersey-10-400.ttf`, `barlow-700.ttf`, `ibm-plex-mono-600.ttf` — Tipografías del proyecto.

## Decisiones de diseño y puntos para validar

1. **Lenguaje visual de reconstrucción:** lo conquistado o activo (`Refugio`, `Aserradero`, `Torreta I`) es sólido y cálido/esmeralda; las obras futuras (`Taller`, `Veteranía`) se dibujan como marcos discontinuos tipo plano para que se distingan de un vistazo sin dar falsa impresión de estar compradas.
2. **Progreso en derrota:** la derrota refuerza la causa concreta (`5 brechas · 163/181`) y contrasta visualmente el reinicio del oro (`199 -> 36`) frente a las reservas permanentes (`+1 Herramienta`, `+1 Mérito`).
3. **Relación futura Méritos -> Veteranía:** propuesta puramente visual sin efecto económico todavía. Queda por validar el umbral real de Méritos por rango (los valores `0 / 5 / 12 / 24` y las reservas `3` / `5` son de muestra) y qué bonos o insignias visuales activará cada rango.
4. **Legibilidad en `800 × 450`:** escalado desde lienzo lógico `1280 × 720` con `CONTENT_SCALE_MODE_CANVAS_ITEMS`, texto mínimo `14 px` mono y `16–18 px` en cuerpo y botones. Sin el glifo `→` en `IBM Plex Mono` (se evita el punto de sustitución usando `->` y `>>`).
5. **Integración futura (pendiente de aprobación):** la maqueta es independiente; antes de llevarla a `C20/C21` habría que conectar las cifras de cierre, el inventario real de Herramientas/Méritos y el estado persistente del aserradero recuperado.

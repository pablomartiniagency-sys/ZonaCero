# Taller · Campamento V2 (Propuesta visual independiente)

Propuesta visual aislada de la **Estación de Reclutamiento** entre zonas para el laboratorio de **Economía V2**.
- **Alcance estricto:** todos los archivos viven únicamente en `taller/campamento_v2/`. No se modifica código de producción, pruebas, plan, guardados ni documentación compartida.
- **No conectada al juego:** todas las cifras marcadas con `*` son **datos de muestra sin aprobar**; las cifras definitivas vendrán del laboratorio de Economía V2 (`plan/laboratorio.cjs` / `plan/simular.cjs`). Se conserva el precio real actual del **`2.º Voluntario = 31 monedas`** para la primera decisión.

## Cómo verla

### 1. Comparativa visual en navegador (recomendado)
Abrir directamente con doble clic:
- `taller/campamento_v2/comparativa.html`

Permite alternar entre **`1280×720`**, **`800×450`** y **`Lado a lado`** para las **4 Eras militares + Etapa 5 Amanecer** y las **3 variantes de estado** (`Cupo lleno`, `Saldo insuficiente`, `Después de perder`).

### 2. Maqueta interactiva en Godot 4.8 (solo lectura)
Desde la raíz del repositorio:
```powershell
& '.\motor\Godot_v4.8-stable_win64.exe' --path juego --script ..\taller\campamento_v2\estacion_reclutamiento.gd
```
Atajos en ventana (también clicables en la esquina inferior derecha):
- `1`–`4`: Eras militares (`Refugio`, `Puesto avanzado`, `Operaciones`, `Mando`).
- `5`: Etapa visual `5/5 · Amanecer` (epílogo sobre `Mando` tras `Z12`).
- `A` / `B` / `C` / `D`: estados `Normal`, `Cupo lleno`, `Saldo insuficiente` y `Después de perder`.
- `Esc`: salir.

### 3. Regenerar las 16 capturas (`800×450` y `1280×720`)
```powershell
& '.\motor\Godot_v4.8-stable_win64_console.exe' --path juego --script ..\taller\campamento_v2\estacion_reclutamiento.gd -- --capturar-v2
```

## Correspondencia: 4 Eras militares ↔ 5 Etapas visuales del Campamento actual

Se conservan intactas las 5 etapas visuales existentes **sin sustituir ningún recurso**:

| Era militar | Etapa visual actual (solo lectura) | Fortín y Torreta (bastión) | Plazas muestra* | Notas |
| --- | --- | --- | --- | --- |
| **Era 0 · Refugio** | `1/5 · era0_refugio.png` | Fortín I + Torreta I (auto) | `1/2` (1 libre) | Primera decisión: **2.º Voluntario · 31 monedas** |
| **Era 1 · Puesto avanzado** | `2/5 · era1_puesto.png` | Fortín II + Torreta II (auto) | `3/4` (1 libre) | Próxima ampliación: `Operaciones (+2 a 6)` |
| **Era 2 · Operaciones** | `3/5 · era2_operaciones.png` | Fortín III + Torreta III (auto) | `5/6` (1 libre) | Próxima ampliación: `Mando (+2 a 8)` |
| **Era 3 · Mando** | `4/5 · era3_mando.png` | Fortín IV + Torreta IV (auto) | `6/8` (2 libres) | Próxima: `Amanecer (tras Z12)` |
| **Era 3 · Mando (epílogo)** | `5/5 · era4_amanecer.png` | Fortín IV + Torreta IV (en paz) | `8/8` (completa) | Misma era militar; modo paz / nueva expedición |

## Recursos existentes reutilizados (solo lectura)

- **Fondos Campamento (5/5):** `juego/arte/campamento/era0_refugio.png` .. `era4_amanecer.png`
- **Pelotón animado:** `juego/arte/campamento/personajes_camp_1.png` y `personajes_camp_2.png`
- **Retratos (6×6):** `juego/arte/brigada/rostros.png`
- **Equipo (6×8):** `juego/arte/iconos/equipo_iconos.png`
- **Iconos de recursos/UI:** `juego/arte/iconos/componente.png`, `juego/arte/iconos/galones.png`, `juego/vista/ui_era.gd` (`marcos_eras.png`, `crecimiento_f6.png`, `hud_ui_f6.png`)
- **Bastión evolutivo:** `pruebas/arte/f03_fortines.png` y `pruebas/arte/f03_torretas.png` (leídos con `Image.load_from_file`, sin importar en `juego/`)
- **Tipografías:** `juego/fuentes/jersey-10-400.ttf`, `barlow-700.ttf`, `ibm-plex-mono-600.ttf`

No se ha añadido ningún recurso gráfico nuevo en `juego/` ni ninguna moneda nueva.

## Decisiones de diseño propuestas

1. **Separación visual de las 3 economías en la barra superior:** `Monedas (expedición, temporal)` · `Componentes (permanente)` · `Méritos (permanente)`.
2. **Barracones físicos de un vistazo:** cada plaza muestra el retrato de quien la ocupa, un signo `+ LIBRE` en ámbar o una tarjeta candada `+2 AMPLIAR` de la siguiente Era.
3. **Compra manual y disparo automático:** botón de reclutamiento manual por monedas; la torreta evolutiva se etiqueta explícitamente como `AUTO` (sin controles obligatorios de disparo).
4. **Alternativas explícitas al lado del reclutamiento:** comparar de un vistazo `Reclutar` vs `Equipo` vs `Torreta (auto)` vs `Suministros`. En **Cupo lleno** se resalta la `Torreta II`; en **Saldo insuficiente** se resalta `Suministros (12 m*)` como opción asequible con `14 m`.
5. **Bloque fijo «Al caer en expedición»:** dos columnas (`CONSERVAS` en verde vs `SE REINICIA` en coral), aclarando que los Componentes **nunca** se gastan automáticamente en reclutas.

## Cuestiones por validar con el laboratorio de Economía V2

- Confirmar el **cupo definitivo por Era** (muestra actual: `2 / 4 / 6 / 8` plazas) y si `Amanecer` mantiene `8/8` o abre un modo de refuerzo adicional.
- Validar los **precios definitivos** (`*`) de `Cazador`, `Francotiradora`, `Comando`, mejoras de `Torreta I–IV`, `Suministros` y `Equipo`.
- Confirmar la cifra exacta de **monedas iniciales tras caer** (en la maqueta se muestra `35 m` del Almacén actual).
- Decidir si esta Estación de Reclutamiento se integra dentro del panel lateral de la Hoguera/Taller existente o como vista dedicada a pantalla completa manteniendo la base animada de fondo.
- Validar si el texto de los botones a `800×450` se mantiene cómodo durante el juego real con datos variables de hasta 3 dígitos o textos localizados más largos.

## Archivos entregados en `taller/campamento_v2/`

- `taller/campamento_v2/estacion_reclutamiento.gd`
- `taller/campamento_v2/comparativa.html`
- `taller/campamento_v2/README.md`
- `taller/campamento_v2/capturas/01_era0_refugio_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/02_era1_puesto_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/03_era2_operaciones_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/04_era3_mando_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/05_variante_cupo_lleno_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/06_variante_saldo_insuf_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/07_variante_tras_perder_{1280x720,800x450}.png`
- `taller/campamento_v2/capturas/08_etapa5_amanecer_{1280x720,800x450}.png`

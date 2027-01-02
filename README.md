# Zona Cero

[Probar Puerto Viejo en C20.11](plan/c211.md) · [Laboratorio de seis zonas](plan/c211.html) · [Imágenes pendientes y provisionales](ARTE_PENDIENTE.md)

Defensa automática incremental y roguelite en **Godot 4.8 2D**. El pelotón apunta y dispara. El jugador decide en qué gastar, a quién reclutar y cómo reforzar su base para el siguiente intento. El objetivo es publicar en Steam una campaña de 12 zonas y 3 a 6 horas. Workshop queda para después de la 1.0, según la acogida.

## Estado del proyecto e incorporación

> **Versión jugable en la rama de desarrollo · 0.7.1** (sobre [0.7 · 1cc5ab4](https://github.com/pablomartiniagency-sys/ZonaCero/commit/1cc5ab4bc28ef6c3781da0ecc9b0e31de994b1ac)). Campaña de doce zonas en Windows con Campamento vivo de 5 Eras, iluminación por silueta, Taller en Directo, Gran Constelación renovada y **Nueva partida** en portada. **R03** cerrada; **R01** en curso, **K03** en revisión y siguen abiertas **R02**, **R04** y el resto de la [hoja de ruta](PLAN_1_0.md).

Para incorporarte al equipo, empieza por la [guía de traspaso](TRASPASO_0_7.md). Recoge las rutas de código y arte, las pruebas y el trabajo que falta.

## Jugar a la 0.7

Al exportar en Windows se genera la copia en `exportaciones/Zona-Cero-0.7-Windows-x64`. Abre **Probar 0.7.cmd** dentro de esa carpeta. Para jugar desde el código fuente, abre [Probar 0.7.cmd](Probar%200.7.cmd) en la raíz con el kit de Godot instalado. También puedes usar `& '.\Zona Cero.cmd' --prueba07`. El juego arranca en silencio y guarda en `user://prueba-local-07`, separado de la campaña personal. La portada ofrece **Continuar** al volver a abrirlo.

Con la ranura vacía, pulsa **Intro** en cada pantalla para pasar por Jugar, Camioneta y Combatir y reclutar al primer Voluntario. Empiezas con 30 monedas y el recluta cuesta 25. El pelotón dispara solo. Al ganar experiencia, abre **H** y elige una mejora. Si la barricada sufre daños, **B** muestra qué recuperarías y cuánto cuesta. **R** confirma la reparación con monedas. Para liberar la zona debes abatir al líder y conservar al menos un superviviente.

Consulta los [controles de campaña](MANUAL.md), las [pruebas y decisiones](GUIA_DE_PRODUCCION.md) y el [tablero](Plan.html). Los enlaces de descarga de esta página corresponden a versiones anteriores.

### Objetivos y hoja de ruta

| Hito | Alcance |
| --- | --- |
| 0.6 | Base visual y técnica consolidada: 12 zonas, 6 clases, 4 eras, catálogo de arte y pruebas de regresión. |
| 0.7 | Implementados el flujo de campaña, la economía, los pasillos y las habilidades de las seis clases. |
| 0.7.1 | En curso: Campamento vivo (5 Eras + siluetas), Gran Constelación, Taller en Directo, `Nueva partida`, R03 cerrada y avance de R01. Pendientes cierre de R01, R02 y R04. |
| 0.8 | Arte final y Campamento/Base viva. |
| 0.9 | Audio, ajustes, rendimiento, equilibrio y QA. |
| 1.0 | Empaquetado y lanzamiento tras aprobación. |

### Enlaces esenciales

- [Guía de incorporación y traspaso](TRASPASO_0_7.md)
- [Plan de producción y tablero](PLAN_1_0.md) · [Tablero local](Plan.html)
- [Guía de producción y evidencias](GUIA_DE_PRODUCCION.md)
- [Biblioteca de 107 sprites](juego/arte/biblioteca/README.md) · [Catálogo JSON](juego/arte/biblioteca/catalogo.json)
- [Reglas del proyecto y de colaboración (AGENTS.md)](AGENTS.md) · [Manual](MANUAL.md)

Godot 4.8, Windows y rama `codex/produccion`. Clona, abre `juego/project.godot` y sigue las instrucciones de instalación de abajo. Comprueba qué cambios te faltan antes de empezar. El repositorio es público para lectura; para subir código directamente se necesita permiso de escritura. No se debe compartir la rama sin coordinar los cambios ni almacenar partidas personales en Git.

## Demostraciones y entregas históricas

**D01 · Revisión 02.** [Ver la pistola y la Carabina en movimiento](plan/combate-voluntario.mp4). Con el motor instalado, ejecuta `& '.\Zona Cero.cmd' --primera-linea` en PowerShell para entrar directamente en El Pinar en silencio y sin guardado. Recluta al [primer Voluntario](plan/pinar-madera.png) y pulsa Z para verlo de cerca. Para probar las dos armas, abre Habilidades con H y sigue Apoyo, Pulso firme, Enfoque y Carabina. Para reforzar el muro, aprende Vigor, Chaleco y [Puntal](plan/pinar-puntal.png). El ZIP inferior conserva el aspecto de D01.3.

**0.4.0-d01.3 · Compañeros.** Los 50 defensores de El último puesto tienen perfiles distintos. Extrae el ZIP y abre **Ver escuadra.cmd** en silencio. Pulsa **1–6** para comparar compañeros de cada clase, **Espacio** para ver cómo se cubren al recargar y **V** para encontrarlos en la batalla de 50 contra 300. En El Pinar, recluta al segundo Voluntario y compra Puntal para ver a Leo y Bruno tras los sacos.

[Windows x64](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01-3/Zona-Cero-D01-3-Windows-x64.zip) · [Vídeo](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01-3/D01-3.mp4) · [Controles](MANUAL.md) · [Pruebas](plan/d01-3.html)

![Los soldados de El último puesto en primera línea](plan/d01-3-unidad.png)

**D01 · Campo de tiro individual.** Compara las seis clases en movimiento y elige una para verla en combate. El ensayo usa una simulación independiente. La campaña de Aldeas conserva sus dos clases y su guardado. **D02, Equipo y especializaciones**, queda pendiente mientras revisamos la formación.

[Descargar D01 para Windows x64](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01/Zona-Cero-D01-Windows-x64.zip) · [Vídeo del pelotón y las seis armas](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01/D01.mp4) · [Resultados](https://github.com/pablomartiniagency-sys/ZonaCero/releases/tag/restauracion-d01)

Extrae el ZIP y abre **Probar seis clases.cmd**. También puedes abrir **Zona Cero.exe** y elegir **Campo de tiro**. Las teclas 1–6 cambian de clase, L activa la cámara lenta y Esc vuelve al pelotón.

![Las seis clases de Zona Cero en el campo de tiro](plan/d01-peloton.png)

**Aldeas · Prueba independiente anterior (C06)**

[Descargar Aldeas con partida independiente](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-c06/Zona-Cero-C06-Windows-x64-Prueba.zip) · [Descargar el paquete completo](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-c06/Zona-Cero-C06-Windows-x64.zip) · [Resultados de las pruebas y capturas](https://github.com/pablomartiniagency-sys/ZonaCero/releases/tag/restauracion-c06)

Extrae el ZIP de prueba y abre **Jugar Aldeas.exe** sin cambiarle el nombre. El paquete completo abre la campaña habitual con **Zona Cero.exe**. Ambos empiezan en silencio.

[Kit y vídeo de C03](https://github.com/pablomartiniagency-sys/ZonaCero/releases/tag/restauracion-c03) · [Plan 1.0](PLAN_1_0.md) · [Manual y controles](MANUAL.md)

![El Pinar tras la liberación de Las Eras](plan/c06-torre.png)

## Continuar en otro PC con Windows

1. El repositorio es público. Puedes clonarlo sin iniciar sesión. Para subir cambios necesitarás una cuenta con permiso de escritura. Usa GitHub Desktop o ejecuta este comando con Git.

   ```powershell
   git clone https://github.com/pablomartiniagency-sys/ZonaCero.git
   cd ZonaCero
   ```

2. Descarga el [kit portátil de Godot 4.8 para Windows x64](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-c03/Kit-Godot-4.8-C03.zip). Copia la carpeta `motor` del ZIP junto a `juego`, en la raíz del proyecto. Comprueba que existe `motor/Godot_v4.8-stable_win64.exe`. Incluye las plantillas para exportar la versión de Windows.
3. Abre **Zona Cero.cmd** para jugar. Para editar, ejecuta `& '.\Zona Cero.cmd' --editor` en PowerShell o importa [juego/project.godot](juego/project.godot) en Godot 4.8 estándar. La primera vez se preparan los recursos.
4. Abre la carpeta **ZonaCero** en Codex. Abre `Plan.html` desde el explorador para consultar el tablero interactivo. El [plan en Markdown](PLAN_1_0.md) se puede leer directamente en GitHub.

Con el kit instalado, `& '.\Zona Cero.cmd' --comprobar` importa los recursos y ejecuta las 32 pruebas de producción. Para generar y verificar la copia local de Windows, ejecuta `.\exportar.ps1`. El ZIP y la carpeta de la 0.7 quedan en `exportaciones`. El preset `Windows` incluye la característica `prueba_local_07`, que mantiene la partida de prueba separada incluso al abrir el ejecutable directamente.

## Por dónde seguir

La campaña enlaza las 12 zonas, el final y el regreso al Campamento. Revisa [AGENTS.md](AGENTS.md), la [guía de traspaso](TRASPASO_0_7.md) y el [plan](PLAN_1_0.md). La primera tarea propuesta es R01. El equilibrio de toda la campaña, el rendimiento y la decisión comercial siguen pendientes.

### Resultados históricos de Aldeas

| Tarea | Resultado comprobado en C |
| --- | --- |
| C04 | El resumen separa pérdidas y premios. El retorno acelera hasta la caída y frena ante decisiones y duelos. |
| C05 | La cabaña se habita y la torre se repara. El Taller del Pinar se recoge una vez y reduce la XP necesaria en la siguiente expedición. |
| C06 | Recorrido automatizado desde cero, con derrota, reintento, descubrimiento y reclutamiento, recarga y llegada a Piedralba. La revisión conjunta es opcional. |

Los supervivientes se curan y se reconstruyen los tramos al viajar. El equilibrio es provisional. Hay que revisar el exceso de monedas al terminar Aldeas y cuánto tarda el Voluntario en llegar al máximo. Se han aprobado las animaciones de los tres personajes del taller y las tres fases del Leñador.

## Cambiar de equipo sin perder avances

Trabajamos sobre una rama de desarrollo común, `codex/produccion`. Antes de editar, comprueba el estado y sincroniza los cambios en un árbol limpio (`git fetch origin`, `git status`, `git pull --ff-only`). Acordad tareas distintas y usad commits pequeños; si hay cambios locales o divergencias, coordinad la integración sin forzar ni sobrescribir nada. El otro equipo solo recibirá lo que se haya subido. Consulta [el protocolo de colaboración](TRASPASO_0_7.md#7-trabajar-entre-dos-personas-sin-perder-avances).

La partida es local. Si también quieres trasladarla, cierra el juego en ambos equipos y copia `%APPDATA%\ZonaCero\Produccion\expedicion-campana` por separado. Conserva una copia de la carpeta de destino si ya existe. El repositorio excluye las partidas, el motor, la caché y las exportaciones.

- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge lo implementado y las pruebas de cada entrega.
- [Guía de diseño](GUIA_DEL_JUEGO.md) conserva las reglas de la referencia web. El juego original y los laboratorios antiguos permanecen separados.
- [Taller de personajes](taller/README.md) contiene las variantes de equipamiento y los recursos de los soldados.
- `restauracion-d01-3` es un punto de restauración histórico. Para continuar el desarrollo clona `codex/produccion`, que contiene el código y el plan más recientes que se hayan subido.

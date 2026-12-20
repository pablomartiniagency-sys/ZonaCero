# Zona Cero · Producción en Godot 2D

**0.2.0-b05 · B05 · 20 de diciembre de 2026**

Abre [Zona Cero.exe](exportaciones/Zona-Cero-B05-Windows-x64/Zona%20Cero.exe) y elige **Jugar**. El [ZIP para Windows x64](exportaciones/Zona-Cero-B05-Windows-x64.zip) incluye las licencias. Extrae su contenido antes de abrir el juego. Esta versión interna funciona sin el editor, aún no está firmada y guarda el progreso localmente.

## Ver las animaciones de El Pinar

Elige **Probar horda** para empezar en el segundo 47 con un Voluntario y la cámara cerca. Deja avanzar la horda sin comprar para ver la caída. Pulsa **R** para repetir y compra la Carabina y el refuerzo para comparar. **Probar duelo** lleva a la entrada de El Velocista. Ambas pruebas son independientes de la partida guardada.

En el frente, **Z** o el botón **Zoom** alternan entre el detalle y el plano general, también en pausa. La cámara deja sitio a la entrada del líder y al sellado. **M** reduce el movimiento y los destellos. El zoom es temporal y la campaña se carga en plano general.

[Ver el vídeo y las capturas de B05](../ZonaCero-Godot2D/plan/b05.html)

## Consultar el pelotón en El Pinar

En **Jugar**, **Continuar** o **Probar duelo**, pulsa los botones superiores o usa estos atajos.

| Tecla | Consulta |
| --- | --- |
| C | Clases muestra la vida, el equipo y los puestos del Voluntario. |
| H | Habilidades permite comparar Pistola y Carabina con un ejemplo de perforación. |
| D o S | Estadísticas desglosa el daño por soldado. Elige Todo, Horda o Minijefe. |
| Esc | Cierra la consulta y recupera el estado anterior. |

Usa Tab o las flechas para recorrer los controles e Intro para confirmar. Puedes cambiar de pestaña sin mover la horda. El pie del panel indica si la batalla se reanudará al cerrar. Las compras están bloqueadas durante las consultas. Para pensar y comprar sin que corra el reloj, pulsa **Espacio** antes de abrirlas. Al cerrarlas, las cartas inferiores seguirán disponibles con el combate en pausa.

El resumen de victoria o derrota aparece automáticamente. Pulsa **Ver estadísticas** para abrir el detalle desde el resultado o el descanso. Una bala de Carabina puede causar dos impactos. El daño suma la vida que quita cada impacto y la eliminación se atribuye al último disparo. **Todo** incluye al minijefe.

En **Aporte por soldado**, el verde indica los puntos de vida quitados y su porcentaje del daño al objetivo elegido. El ámbar cuenta a cuántos enemigos remató ese soldado. Si los dos participaron en una misma eliminación, el panel muestra un ejemplo de la ronda. En el filtro Minijefe explica quién dio el último golpe.

[Capturas y pruebas de B04](../ZonaCero-Godot2D/plan/b04.html)

## Guardar y continuar

Elige **Jugar** y recluta al Voluntario. Puedes pulsar **Guardar y salir** o **Esc** para volver a la portada o cerrar la ventana de Windows. Al abrir el juego, la portada muestra la fase, el tiempo, la vida y el saldo. Elige **Continuar**. El combate se abre en pausa. Pulsa **Espacio** o el botón **Continuar** de arriba para reanudarlo. Al volver durante el sellado, el resumen o el descanso se recupera esa vista.

Hay una ranura local. Se escribe al reclutar, comprar, pausar, perder el foco, resolver la batalla, entrar o salir del descanso y cerrar, además de cada 120 pasos de combate. Tras un cierre forzado se recupera el último punto escrito. **R** prepara otra defensa. La partida anterior se sustituye al reclutar de nuevo. Los ensayos y las pruebas automáticas están separados.

El juego guarda en `%APPDATA%\ZonaCero\Produccion\partida.json` y mantiene una copia `partida.json.bak`. Si falla el principal, la portada avisa de la recuperación y el siguiente guardado repara el archivo. Si ambas copias fallan o se detecta un formato incompatible, se bloquea la escritura. Conserva los archivos para su recuperación. Antes de probar otras versiones, copia ambos con el juego cerrado. El juego web, los puntos de restauración del código y el ZIP son independientes de la partida.

[Capturas y pruebas de B03](../ZonaCero-Godot2D/plan/b03.html)

Defiende El Pinar durante un minuto, despeja los 78 caminantes del aserradero y sobrevive a El Velocista. El duelo conserva las compras, los daños y las bajas de la oleada. Al agotarse su vida, el minijefe todavía lanza un último ataque.

**Probar duelo** arranca en el segundo 58 de un ensayo con dos Voluntarios y Carabina. Pulsa **R** para repetir desde ese momento. También se puede lanzar con `-- --duelo`. Un clic o una tecla retira el rótulo de presentación. **M** alterna la cámara fija y reduce los efectos en la defensa de El Pinar. Los avisos y el combate continúan. La primera prueba de un minuto sigue disponible en la [entrega A06](exportaciones/Zona-Cero-0.1.1-Windows-x64.zip).

## Desenlaces de El Pinar

El aserradero se sella si queda alguien en pie tras el último golpe. Puedes omitir la secuencia con un clic, Espacio o Intro. El resumen aparece automáticamente. **Ver sellado** repite la animación sin modificar el resultado. **Descansar** detiene el reloj y permite volver con **Ver resumen**. Al perder, el acceso sigue abierto y se pierde el saldo de la ronda. **Reintentar** prepara una defensa nueva.

Para comparar los finales, elige **Probar duelo**. Tras la victoria pulsa **Ver derrota**. El segundo ensayo empieza en el segundo 98 con dos Voluntarios sin Carabina. **Ver victoria** vuelve al ensayo inicial. Estos accesos solo aparecen en la prueba. [Vídeo y capturas de ambos finales](../ZonaCero-Godot2D/plan/b02.html).

## Controles de la defensa

Para jugar desde el código, abre **Zona Cero.cmd** y elige **Jugar**. En El Pinar, pulsa la carta inferior del **Voluntario** o confirma con **Intro**. Las 75 monedas iniciales pasan a 50 y empieza la defensa automática. **Espacio** pausa o reanuda el combate. **R** vuelve a la preparación con 75 monedas y **Esc** regresa a la portada. Para abrir directamente la partida o su preparación inicial usa `& '.\Zona Cero.cmd' --jugar` desde PowerShell.

Tras reclutar, usa las cartas inferiores para equipar la **Carabina** por 3 monedas o incorporar un **segundo Voluntario** por 31. Puedes comprar ambas en cualquier orden, incluso en pausa. La mejora se aplica a los dos puestos. Desde la portada, entra en **Probar asedio** y pulsa **Comparar** antes de empezar o al terminar para simular tres partidas con la misma horda. En Asedio, elige la compra en el segundo **1**, **15** o **24** y pulsa **Ver** en una fila para reproducirla. En Patrulla se ofrecen los dos primeros instantes. Durante la repetición, **R** devuelve el control a la preparación. El comparador usa partidas independientes y deja intacta la partida de origen hasta que inicies una repetición.

Para probar una oleada más ligera pulsa **Probar patrulla** antes de reclutar o al terminar. Puedes volver con **Probar asedio**. Los números 01, 02 y 03 sobre los sacos corresponden al estado de los tres tramos en el panel inferior. Un tramo a cero abre una brecha por la que los caminantes pueden alcanzar al Voluntario. El saldo, los tramos y la vida se reinician al cambiar de prueba o pulsar R.

Pulsa **Explorar El Pinar** y recorre el paisaje con el ratón o con las flechas. **Esc** vuelve al inicio desde la visita y cierra el juego desde la portada. **F11** alterna la pantalla completa. El botón principal y los demás controles admiten teclado.

En la portada, pulsa **F2**. El Voluntario ya está en su puesto frente a nueve caminantes. **Espacio** pausa o reanuda, **R** repite la oleada con la misma semilla y **Esc** vuelve a la portada. El ensayo es independiente de la campaña y no guarda progreso.

## Arranque en Windows

En esta máquina el motor portátil Godot 4.8 estable está en `motor`. Su instalación y su caché quedan fuera de Git. En una copia nueva, instala Godot 4.8 estándar de Windows y asigna la ruta de su ejecutable a la variable de entorno `GODOT4` o coloca el ejecutable `Godot_v4.8-stable_win64.exe` en la carpeta `motor`. El primer arranque importa los recursos locales.

Desde PowerShell, en la raíz del proyecto, se puede ejecutar

```powershell
& '.\Zona Cero.cmd'
& '.\Zona Cero.cmd' --editor
& '.\Zona Cero.cmd' --comprobar
& '.\Zona Cero.cmd' --comprobar-dibujo
```

El tercer comando importa el proyecto, carga la escena, comprueba los controles principales y verifica el determinismo, los tramos y la resolución de balas tras una baja sin gráficos. El cuarto repite esas pruebas y además renderiza la oleada a 30, 60 y 120 FPS controlados en ventanas sucesivas. Después prueba la compra, la pausa durante el asedio, los dos desenlaces y el reinicio mediante eventos de ratón. También prueba las compras y las repeticiones del comparador. Ambos devuelven 0 si se supera la comprobación. Para guardar imágenes de la portada, del ensayo y del reclutamiento en `capturas/` usa estos comandos con la copia portátil.

```powershell
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --script ../pruebas/inicio.gd -- --capturas
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --disable-vsync --fixed-fps 60 --script ../pruebas/ensayo.gd -- --fps=60 --capturas
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --disable-vsync --fixed-fps 60 --script ../pruebas/reclutar.gd -- --capturas
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --disable-vsync --fixed-fps 30 --script ../pruebas/compras.gd -- --capturas
```

También se puede importar [juego/project.godot](juego/project.godot) directamente en el editor y pulsar F5. El lanzador utiliza Godot. El ejecutable portátil abre directamente la portada.

## Generar y comprobar la versión de Windows

Instala las plantillas oficiales de exportación de Godot 4.8 estable en el mismo motor. En modo portátil la plantilla de Windows x64 va en `motor/editor_data/export_templates/4.8.stable/`. Ejecuta `.\exportar.ps1` desde PowerShell con el juego de destino cerrado. El script importa los recursos, genera un ejecutable con el paquete integrado, copia el EXE a una carpeta temporal vacía, prueba allí los dos desenlaces, el guardado y los paneles y prepara el ZIP con las licencias. La exportación utiliza [el perfil de Windows](juego/export_presets.cfg), incluido el catálogo JSON.

La opción `-- --prueba-arte` comprueba las poses, las armas, la cámara, la derrota, el duelo y el sellado en una partida aislada. Añade `--capturas` para guardar imágenes o `--recorrido` para la secuencia de vídeo a 30 fps. Algunos tramos se reproducen a media velocidad. El lanzador incluye [la prueba de B05](juego/pruebas/arte.gd) en `--comprobar`.

La opción `-- --prueba-paneles` usa datos de prueba sin acceder a la partida. Añade `--capturas` para guardar las vistas de B04. El lanzador incluye [el recorrido de los menús](juego/pruebas/paneles.gd) en `--comprobar`.

La opción `-- --prueba-guardado` recorre la portada, la reanudación, el duelo, el sellado, el descanso y la recuperación en un perfil aislado. Usa `--capturas` para generar las imágenes de B03. El lanzador también ejecuta [las pruebas de doble carga](pruebas/guardado.gd) con `--comprobar`.

La opción `-- --prueba-minuto` reproduce la interacción con botones. Se puede combinar con `--capturas` tras el separador para guardar las vistas en `%APPDATA%/ZonaCero/Produccion`. La prueba gráfica del lanzador incluye la defensa completa a 800 × 450 y un ensayo del duelo a 1280 × 720. Añade `--breve` al final del comando de grabación para grabar desde el segundo 58, con sellado, descanso y derrota de prueba. Para grabar el recorrido de victoria en Godot, crea antes la carpeta `capturas` y ejecuta

```powershell
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --write-movie "$PWD\capturas\Minuto.avi" --fixed-fps 30 --disable-vsync -- --prueba-minuto --recorrido
```

## Organización

- `juego/` contiene el proyecto que se abre en el editor. Su escena principal es [inicio.tscn](juego/inicio/inicio.tscn). Los recursos de la pantalla inicial son locales.
- `pruebas/` contiene comprobaciones independientes de la escena. `capturas/` y `respaldo/` se reservan para artefactos generados.
- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge las decisiones, el alcance y las pruebas. [Tablero local](../ZonaCero-Godot2D/Plan.html) y [plan de tareas](../ZonaCero-Godot2D/PLAN_1_0.md) son referencias de trabajo externas al juego.

## Recuperar un punto de control

La etiqueta local `restauracion-b05` conserva la entrega actual. `restauracion-b04-1`, `restauracion-b04`, `restauracion-b03`, `restauracion-b02`, `restauracion-b01`, `restauracion-a06`, `restauracion-a05`, `restauracion-a04`, `restauracion-a03`, `restauracion-a02` y `restauracion-a01` conservan las entregas previas. Para probarla en una ruta nueva sin modificar el directorio de trabajo, ejecuta desde la raíz

```powershell
$destino = Join-Path $env:TEMP ('ZonaCero-' + [guid]::NewGuid().ToString('N'))
$env:GODOT4 = (Resolve-Path .\motor\Godot_v4.8-stable_win64.exe).Path
git clone --branch restauracion-b05 . $destino
& (Join-Path $destino 'Zona Cero.cmd') --comprobar
& (Join-Path $destino 'Zona Cero.cmd')
```

También se puede usar el archivo `respaldo/ZonaCero-B05.bundle` en lugar del punto de origen en el comando de clonado. El respaldo local incluye el código y los recursos versionados. Conserva una copia independiente del motor si trasladas el proyecto. Esta copia local protege frente a cambios de código y depende de la disponibilidad del disco.

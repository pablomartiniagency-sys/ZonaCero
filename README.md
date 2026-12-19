# Zona Cero · Producción en Godot 2D

**0.1.0-dev · A04 · 19 de diciembre de 2026**

Abre **Zona Cero.cmd** y elige **Jugar**. En El Pinar, pulsa la carta inferior del **Voluntario** o confirma con **Intro**. Las 75 monedas iniciales pasan a 50 y empieza la defensa automática. **Espacio** pausa o reanuda el combate. **R** vuelve a la preparación con 75 monedas y **Esc** regresa a la portada. En esta prueba corta no hay guardado. Para entrar directamente en la preparación usa `& '.\Zona Cero.cmd' --jugar` desde PowerShell.

**Asedio** aparece inicialmente en Jugar. Para probar una oleada más ligera pulsa **Probar patrulla** antes de reclutar o al terminar. Puedes volver con **Probar asedio**. Los números 01, 02 y 03 sobre los sacos corresponden al estado de los tres tramos en el panel inferior. Un tramo a cero abre una brecha por la que los caminantes pueden alcanzar al Voluntario. El saldo, los tramos y la vida se reinician al cambiar de prueba o pulsar R.

Pulsa **Explorar El Pinar** y recorre el paisaje con el ratón o con las flechas. **Esc** vuelve al inicio desde la visita y cierra el juego desde la portada. **F11** alterna la pantalla completa. El botón principal y los demás controles admiten teclado.

En la portada, pulsa **F2** o elige **Ensayo**. El Voluntario ya está en su puesto frente a nueve caminantes. **Espacio** pausa o reanuda, **R** repite la oleada con la misma semilla y **Esc** vuelve a la portada. El ensayo es independiente de la campaña y no guarda progreso.

## Arranque en Windows

En esta máquina el motor portátil Godot 4.8 estable está en `motor`. Su instalación y su caché quedan fuera de Git. En una copia nueva, instala Godot 4.8 estándar de Windows y asigna la ruta de su ejecutable a la variable de entorno `GODOT4` o coloca el ejecutable `Godot_v4.8-stable_win64.exe` en la carpeta `motor`. El primer arranque importa los recursos locales.

Desde PowerShell, en la raíz del proyecto, se puede ejecutar

```powershell
& '.\Zona Cero.cmd'
& '.\Zona Cero.cmd' --editor
& '.\Zona Cero.cmd' --comprobar
& '.\Zona Cero.cmd' --comprobar-dibujo
```

El tercer comando importa el proyecto, carga la escena, comprueba los controles principales y verifica el determinismo, los tramos y la resolución de balas tras una baja sin gráficos. El cuarto repite esas pruebas y además renderiza la oleada a 30, 60 y 120 FPS controlados en ventanas sucesivas. Después prueba la compra, la pausa durante el asedio, los dos desenlaces y el reinicio mediante eventos de ratón. Ambos devuelven 0 si se supera la comprobación. Para guardar imágenes de la portada, del ensayo y del reclutamiento en `capturas/` usa estos comandos con la copia portátil.

```powershell
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --script ../pruebas/inicio.gd -- --capturas
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --disable-vsync --fixed-fps 60 --script ../pruebas/ensayo.gd -- --fps=60 --capturas
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --disable-vsync --fixed-fps 60 --script ../pruebas/reclutar.gd -- --capturas
```

También se puede importar [juego/project.godot](juego/project.godot) directamente en el editor y pulsar F5. El lanzador utiliza Godot. La primera distribución ejecutable de campaña está prevista en A06.

## Organización

- `juego/` contiene el proyecto que se abre en el editor. Su escena principal es [inicio.tscn](juego/inicio/inicio.tscn). Los recursos de la pantalla inicial son locales.
- `pruebas/` contiene comprobaciones independientes de la escena. `capturas/` y `respaldo/` se reservan para artefactos generados.
- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge las decisiones, el alcance y las pruebas. [Tablero local](../ZonaCero-Godot2D/Plan.html) y [plan de tareas](../ZonaCero-Godot2D/PLAN_1_0.md) son referencias de trabajo externas al juego.

## Recuperar un punto de control

La etiqueta local `restauracion-a04` conserva la entrega actual. `restauracion-a03`, `restauracion-a02` y `restauracion-a01` conservan las entregas previas. Para probarla en una ruta nueva sin modificar el directorio de trabajo, ejecuta desde la raíz

```powershell
$destino = Join-Path $env:TEMP ('ZonaCero-' + [guid]::NewGuid().ToString('N'))
$env:GODOT4 = (Resolve-Path .\motor\Godot_v4.8-stable_win64.exe).Path
git clone --branch restauracion-a04 . $destino
& (Join-Path $destino 'Zona Cero.cmd') --comprobar
& (Join-Path $destino 'Zona Cero.cmd')
```

También se puede usar el archivo `respaldo/ZonaCero-A04.bundle` en lugar del punto de origen en el comando de clonado. El respaldo local incluye el código y los recursos versionados. Conserva una copia independiente del motor si trasladas el proyecto. Esta copia local protege frente a cambios de código y depende de la disponibilidad del disco.

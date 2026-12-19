# Zona Cero · Producción en Godot 2D

**0.1.0-dev · A01 · 19 de diciembre de 2026**

Abre **Zona Cero.cmd** para iniciar la portada. Pulsa **Explorar El Pinar** y recorre el paisaje con el ratón o con las flechas. **Esc** vuelve al inicio desde la visita y cierra el juego desde la portada. **F11** alterna la pantalla completa. El botón principal y los demás controles admiten teclado.

## Arranque en Windows

En esta máquina el motor portátil Godot 4.8 estable está en `motor`. Su instalación y su caché quedan fuera de Git. En una copia nueva, instala Godot 4.8 estándar de Windows y asigna la ruta de su ejecutable a la variable de entorno `GODOT4` o coloca el ejecutable `Godot_v4.8-stable_win64.exe` en la carpeta `motor`. El primer arranque importa los recursos locales.

Desde PowerShell, en la raíz del proyecto, se puede ejecutar

```powershell
& '.\Zona Cero.cmd'
& '.\Zona Cero.cmd' --editor
& '.\Zona Cero.cmd' --comprobar
```

El tercer comando importa el proyecto, carga la escena, comprueba los controles principales y devuelve 0 si se supera la prueba. Para inspeccionar las capturas con renderizado real usa el siguiente comando con la copia portátil.

```powershell
.\motor\Godot_v4.8-stable_win64_console.exe --path juego --resolution 1280x720 --script ../pruebas/inicio.gd -- --capturas
```

También se puede importar [juego/project.godot](juego/project.godot) directamente en el editor y pulsar F5. El lanzador utiliza Godot. La primera distribución ejecutable de campaña está prevista en A06.

## Organización

- `juego/` contiene el proyecto que se abre en el editor. Su escena principal es [inicio.tscn](juego/inicio/inicio.tscn). Los recursos de la pantalla inicial son locales.
- `pruebas/` contiene comprobaciones independientes de la escena. `capturas/` y `respaldo/` se reservan para artefactos generados.
- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge las decisiones, el alcance y las pruebas. [Tablero local](../ZonaCero-Godot2D/Plan.html) y [plan de tareas](../ZonaCero-Godot2D/PLAN_1_0.md) son referencias de trabajo externas al juego.

## Recuperar el primer punto de control

La etiqueta local `restauracion-a01` conserva la entrega. Para probarla en una ruta nueva sin modificar el directorio de trabajo, ejecuta desde la raíz

```powershell
$destino = Join-Path $env:TEMP ('ZonaCero-' + [guid]::NewGuid().ToString('N'))
$env:GODOT4 = (Resolve-Path .\motor\Godot_v4.8-stable_win64.exe).Path
git clone --branch restauracion-a01 . $destino
& (Join-Path $destino 'Zona Cero.cmd') --comprobar
& (Join-Path $destino 'Zona Cero.cmd')
```

También se puede usar el archivo `respaldo/ZonaCero-A01.bundle` en lugar del punto de origen en el comando de clonado. El respaldo local incluye el código y los recursos versionados. Conserva una copia independiente del motor si trasladas el proyecto. Esta copia local protege frente a cambios de código y depende de la disponibilidad del disco.

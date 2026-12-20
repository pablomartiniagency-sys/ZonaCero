# Zona Cero

Defensa automática incremental y roguelite en **Godot 4.8 2D**. El pelotón apunta y dispara. El jugador decide en qué gastar, a quién reclutar y cómo reforzar su base para el siguiente intento. El objetivo es publicar en Steam una campaña de 12 zonas y 3 a 6 horas. Workshop queda para después de la 1.0, según la acogida.

**Última entrega aprobada · C03, Aldeas.** Se puede jugar desde El Pinar hasta el descanso de Piedralba. El combate de la segunda región aún está pendiente. La siguiente tarea es **C04, perder, conservar y reintentar**.

[Descargar el juego para Windows](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-c03/Zona-Cero-C03-Windows-x64.zip) · [Ver todas las descargas](https://github.com/pablomartiniagency-sys/ZonaCero/releases/tag/restauracion-c03) · [Plan 1.0](PLAN_1_0.md) · [Manual y controles](MANUAL.md)

![El Leñador en Valle Verde durante la segunda fase del duelo](plan/c03-Duelo22.png)

## Continuar en otro PC con Windows

1. El repositorio es público. Puedes clonarlo sin iniciar sesión. Para subir cambios necesitarás una cuenta con permiso de escritura. Usa GitHub Desktop o ejecuta este comando con Git.

   ```powershell
   git clone https://github.com/pablomartiniagency-sys/ZonaCero.git
   cd ZonaCero
   ```

2. Descarga el [kit portátil de Godot 4.8 para Windows x64](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-c03/Kit-Godot-4.8-C03.zip). Copia la carpeta `motor` del ZIP junto a `juego`, en la raíz del proyecto. Comprueba que existe `motor/Godot_v4.8-stable_win64.exe`. Incluye las plantillas para exportar la versión de Windows.
3. Abre **Zona Cero.cmd** para jugar. Para editar, ejecuta `& '.\Zona Cero.cmd' --editor` en PowerShell o importa [juego/project.godot](juego/project.godot) en Godot 4.8 estándar. La primera vez se preparan los recursos.
4. Abre la carpeta **ZonaCero** en Codex. Abre `Plan.html` desde el explorador para consultar el tablero interactivo. El [plan en Markdown](PLAN_1_0.md) se puede leer directamente en GitHub.

Si solo quieres jugar, extrae el ZIP del juego y abre **Zona Cero.exe**. El acceso **Probar jefe.cmd** empieza en pausa, sin sonido y sin guardado. [Vídeo del duelo de 32 segundos](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-c03/C03.mp4).

## Por dónde seguir

> Retomemos Zona Cero en Godot 2D desde C04. Lee AGENTS.md, el final de GUIA_DE_PRODUCCION.md y PLAN_1_0.md. Vamos a trabajar la derrota, las recompensas permanentes y la recuperación ×12. Prepara una prueba jugable en silencio con una partida aislada y actualiza el tablero al terminar.

| Tarea | Resultado que buscamos |
| --- | --- |
| C04 | Explicar la derrota, conservar los avances permanentes y volver al punto de caída a velocidad ×12 sin duplicar premios ni perder avisos. |
| C05 | Ver la reconstrucción de El Pinar tras liberar Las Eras y cobrar su pasiva una sola vez. |
| C06 | Comprobar con otra persona que descubre, recluta, pierde y vuelve a jugar sin instrucciones externas. |

En C03 los supervivientes se curan y se reconstruyen los tramos al viajar. El equilibrio es provisional. Hay que revisar el exceso de monedas al terminar Aldeas y cuánto tarda el Voluntario en llegar al máximo. Se han aprobado las animaciones de los tres personajes del taller y las tres fases del Leñador.

## Cambiar de equipo sin perder avances

Trabajamos en una sola rama, `codex/produccion`. Al empezar en otro equipo, pulsa **Pull origin** en GitHub Desktop o ejecuta `git pull --ff-only`. Antes de cambiar de PC, guarda los cambios en un commit y pulsa **Push origin** o ejecuta `git push`. El otro equipo solo recibirá lo que se haya subido.

La partida es local. Si también quieres trasladarla, cierra el juego en ambos equipos y copia `%APPDATA%\ZonaCero\Produccion\expedicion-campana` por separado. Conserva una copia de la carpeta de destino si ya existe. El repositorio excluye las partidas, el motor, la caché y las exportaciones.

- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge lo implementado y las pruebas de cada entrega.
- [Guía de diseño](GUIA_DEL_JUEGO.md) conserva las reglas de la referencia web. El juego original y los laboratorios antiguos permanecen separados.
- [Taller de personajes](taller/README.md) contiene las variantes de equipamiento y los recursos de los soldados.
- El punto de restauración de la última entrega jugable es `restauracion-c03`. Para continuar el desarrollo clona la rama, que también contiene este tablero y la documentación de traslado.

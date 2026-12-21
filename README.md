# Zona Cero

Defensa automática incremental y roguelite en **Godot 4.8 2D**. El pelotón apunta y dispara. El jugador decide en qué gastar, a quién reclutar y cómo reforzar su base para el siguiente intento. El objetivo es publicar en Steam una campaña de 12 zonas y 3 a 6 horas. Workshop queda para después de la 1.0, según la acogida.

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

Para generar los dos ZIP de D01.3 en Windows, ejecuta `.\exportar.ps1` con el kit instalado. Se guardan en `exportaciones`. El paquete **Prueba** solo tiene un ejecutable, **Jugar Aldeas.exe**, con partida independiente y sin campo de tiro. El completo incluye **Visitar El Pinar.cmd** para ir directamente a la reconstrucción en silencio y sin guardado.

## Por dónde seguir

> Retomemos Zona Cero en Godot 2D desde la revisión de formación D01.3. Lee AGENTS.md, el final de GUIA_DE_PRODUCCION.md y PLAN_1_0.md. Antes de avanzar a D02, revisa conmigo el acabado del primer recluta en El Pinar, su arma y su postura al disparar y recargar. Conserva la campaña y sus guardados y usa el campo de tiro de D01 como referencia visual. Actualiza el tablero y el repositorio al terminar.

| Tarea | Resultado comprobado en C |
| --- | --- |
| C04 | El resumen separa pérdidas y premios. El retorno acelera hasta la caída y frena ante decisiones y duelos. |
| C05 | La cabaña se habita y la torre se repara. El Taller del Pinar se recoge una vez y reduce la XP necesaria en la siguiente expedición. |
| C06 | Recorrido automatizado desde cero, con derrota, reintento, descubrimiento y reclutamiento, recarga y llegada a Piedralba. La revisión conjunta es opcional. |

Los supervivientes se curan y se reconstruyen los tramos al viajar. El equilibrio es provisional. Hay que revisar el exceso de monedas al terminar Aldeas y cuánto tarda el Voluntario en llegar al máximo. Se han aprobado las animaciones de los tres personajes del taller y las tres fases del Leñador.

## Cambiar de equipo sin perder avances

Trabajamos en una sola rama, `codex/produccion`. Al empezar en otro equipo, pulsa **Pull origin** en GitHub Desktop o ejecuta `git pull --ff-only`. Antes de cambiar de PC, guarda los cambios en un commit y pulsa **Push origin** o ejecuta `git push`. El otro equipo solo recibirá lo que se haya subido.

La partida es local. Si también quieres trasladarla, cierra el juego en ambos equipos y copia `%APPDATA%\ZonaCero\Produccion\expedicion-campana` por separado. Conserva una copia de la carpeta de destino si ya existe. El repositorio excluye las partidas, el motor, la caché y las exportaciones.

- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge lo implementado y las pruebas de cada entrega.
- [Guía de diseño](GUIA_DEL_JUEGO.md) conserva las reglas de la referencia web. El juego original y los laboratorios antiguos permanecen separados.
- [Taller de personajes](taller/README.md) contiene las variantes de equipamiento y los recursos de los soldados.
- El punto de restauración de la última entrega jugable es `restauracion-d01-3`. Para continuar el desarrollo clona la rama, que también contiene este tablero y la documentación de traslado.

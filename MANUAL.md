# Zona Cero · Producción en Godot 2D

## Campaña 0.7 · 23 de diciembre de 2026

Abre **Probar 0.7.cmd**. La partida de prueba se conserva entre sesiones en una ranura independiente. Sigue **Jugar → Camioneta → Combatir → Reclutar**. Cada pantalla acepta **Intro**. En El Pinar empiezas con 30 monedas y un Voluntario cuesta 25. El pelotón elige blancos y dispara por su cuenta.

| Tecla | Acción |
| --- | --- |
| C | Abre Clases y Equipo. Una pieza se paga con monedas. Descubrir una clase cuesta componentes y reclutarla cuesta monedas. |
| H | Abre los árboles de la expedición. Los puntos se comparten entre las clases. Domina dos ramas de una clase para acceder a su aspecto definitivo. |
| D | Compara el daño por soldado y filtra la horda o el líder. En las hordas masivas cada grupo cuenta como un objetivo. |
| U | Muestra las unidades que ya conoces y su coste de reclutamiento. |
| B y después R | Revisa la barricada y confirma la reparación de los tramos dañados que siguen en pie. Una brecha deja expuesto al pelotón. |
| Espacio y Z | Espacio alterna la pausa. Z cambia el zoom. |
| Esc | Cierra el panel abierto. Desde el frente permite volver al Campamento. Al continuar un combate guardado se entra en pausa. |

Tras reunir siete piezas de una clase puedes elegir **Ráfaga** para disparar más a menudo, **Perforante** para atravesar filas y blindaje o **Napalm** para infligir daño de fuego. Si aparece «Especialidad disponible», pulsa **C** y elige **Abrir equipo**. Consultar y cambiar de especialidad es gratis. Cada mejora indica el coste en monedas y las compras de las otras ramas se conservan.

Al abrir Clases, Habilidades o Daño se detiene el reloj. Cerrar el panel restaura la pausa anterior. Antes del duelo, fíjate en el número del tramo amenazado y en el riesgo previsto. Solo se sella la zona si cae el líder y alguien sobrevive al último golpe.

En el Campamento, **1** abre el pelotón en la hoguera, **2** el taller de obras, **3** el telescopio de mejoras permanentes y **4** la camioneta. En el mapa puedes recoger las pasivas disponibles y viajar al frente activo. Si caes, recibes tres méritos y tantos componentes como el número de la zona alcanzada. Conservas las clases descubiertas, la reconstrucción, las pasivas recogidas, las obras y las estrellas. Las habilidades de H y el equipo se vuelven a elegir en la nueva expedición.

## Archivo de pruebas anteriores · D01.3 · 21 de diciembre de 2026

## Compañeros

Abre **Ver escuadra.cmd** en silencio, o pulsa **V** durante la batalla de 50 contra 300. El combate queda en pausa mientras miras la plantilla completa, incluidos los caídos. Las animaciones de esta vista son demostraciones. Puedes comparar las seis clases con **1–6** o las flechas y alternar guardia y recargas con **Espacio**. Pulsa **V**, **Esc** o **Ver batalla** para volver al mismo momento.

En campaña, el pañuelo rojo identifica a los Voluntarios. Leo y Bruno mantienen sus rasgos al continuar la partida. Con **Puntal** verás los sacos mientras el tramo aguante. Los gestos y la cobertura son visuales y respetan las estadísticas de cada unidad.

## El último puesto · 50 contra 300

Abre **Ver soldados.cmd** para empezar de cerca o **Batalla 50 contra 300.cmd** para ver toda la formación. Ambos archivos están en la carpeta extraída. Desde la portada completa, pulsa **Campo de tiro** y luego **Batalla 50 × 300**. El acceso desde el código es `& '.\Zona Cero.cmd' --formacion`. El combate empieza solo y se repite. Con **Ver asedio** la horda es más resistente y rápida. Si un zombi cruza por la izquierda, cae el puesto aunque sigan vivos otros defensores.

| Control | Acción |
| --- | --- |
| 1, 2, 3 | Ver el conjunto, los soldados o la barricada |
| Rueda y arrastre con botón izquierdo | Acercar y desplazar la cámara, incluso en pausa |
| Espacio, L, R | Pausar, alternar velocidad a un cuarto y repetir |
| F3 | Ver fotogramas por segundo y figuras vivas en el área de dibujo, incluido el margen |
| Esc | Regresar al campo o salir si abriste el acceso directo |

[Vídeo de la batalla](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01-3/D01-3.mp4) · [Prueba de formación](plan/d01-3.html). Este ensayo funciona sin guardado, compras ni premios. La campaña conserva sus límites de reclutamiento.

## Probar las seis clases

[Descarga el paquete completo](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01-3/Zona-Cero-D01-3-Windows-x64.zip). Extrae los archivos y abre **Probar seis clases.cmd** en silencio o pulsa **Campo de tiro** en la portada. También puedes ejecutar `& '.\Zona Cero.cmd' --campo` desde el repositorio con Godot instalado.

El ciclo reúne guardia, disparo, recarga, impacto y caída. Pulsa una acción para repetirla. Selecciona una tarjeta para empezar una tanda de disparo automático contra cinco blancos que reaparecen. El rótulo sobre el enemigo señala la prioridad actual. El daño registrado se limita a la vida restante. La coraza reduce a la mitad el daño recibido salvo ante la Francotiradora.

| Control | Acción |
| --- | --- |
| 1–6 | Elegir clase y reiniciar la tanda |
| Flechas izquierda y derecha | Cambiar acción o clase |
| Espacio / L / R | Pausar, alternar ×0,25 o reiniciar |
| Esc | Volver al pelotón y después salir del ensayo |
| F11 | Alternar pantalla completa |

El ensayo es independiente del progreso de campaña. El paquete de prueba de Aldeas omite este acceso. [Vídeo de referencia](https://github.com/pablomartiniagency-sys/ZonaCero/releases/download/restauracion-d01/D01.mp4) y [ficha de D01](plan/d01.html). Tras importar los recursos, ejecuta `.\motor\Godot_v4.8-stable_win64_console.exe --path juego --headless -- --prueba-clases` para comprobar los seis comportamientos.

## Jugar la campaña

Extrae el ZIP de D01.3 completo y abre **Zona Cero.exe**. En el ZIP de prueba abre **Jugar Aldeas.exe** sin cambiarle el nombre. Este nombre selecciona la portada sin ensayos y la ranura independiente `prueba-externa-c06`. Si ya has jugado con ese acceso verás **Continuar**. Ambos empiezan en silencio. El ZIP incluye las licencias. Esta versión de prueba funciona sin el editor, aún no está firmada y guarda el progreso localmente.

## Reintentar y reconstruir

Si pierdes, verás las monedas perdidas y los premios. Recibes tres méritos, un componente por cada ronda alcanzada en ese intento y un punto de Veteranía si aún no has llegado al tope de diez. **Mejorar base** permite invertir la Veteranía. **Reintentar** te devuelve a El Pinar con la base, los descubrimientos, los recursos permanentes y el capital inicial. Vuelves a reclutar y a elegir habilidades. **R** durante la batalla reinicia voluntariamente sin conceder una derrota.

El botón **Regreso** o la tecla **V** alternan entre ×12 y ×1 hasta el punto de caída. Hay dos segundos a ritmo normal al subir de nivel, poder reclutar o abrirse una brecha. Los duelos se juegan a velocidad normal. **Espacio** pausa el combate.

Tras liberar El Pinar, elige **Visitar El Pinar**. Arrastra la línea o usa las flechas, Inicio y Fin para comparar los dos paisajes. Tras Las Eras, pulsa **Recoger mejora** y recoge el Taller del Pinar. En próximas expediciones el Voluntario necesita un 5 % menos de XP acumulada por nivel, con redondeo hacia arriba. El primer umbral pasa de 66 a 63. Puedes aplazar la recogida y volver desde un resumen o descanso. **Esc** cierra la visita.

**Visitar El Pinar.cmd** muestra la obra terminada en una demostración que no guarda nada. Para conservar la mejora, recógela dentro de tu partida.

## Aldeas y la llegada a Piedralba

En **Jugar** puedes recorrer El Pinar, Las Eras y Valle Verde. Tras una victoria abre **Ver refuerzos** y elige **Defender** para viajar. Los supervivientes llegan curados y la barricada vuelve a estar completa. Mantienes el saldo y las habilidades. **Repetir** empieza otra expedición en El Pinar.

- **Probar región** abre el descanso de El Pinar con 172 monedas. Puedes reservar el componente o descubrir a la Exploradora. Una vez descubierta, puedes contratarla durante el descanso o desde la carta inferior en combate.
- **Probar jefe** empieza en pausa a los 56 segundos de Valle Verde, a punto de terminar la horda. Pulsa **Continuar** para ver las tres fases de El Leñador y **Ir a Piedralba** tras sellar la mina.

Ambas pruebas son silenciosas y funcionan sin leer ni escribir la partida. **R** repite cada prueba. Para ver [el vídeo y las capturas](plan/c03.html), abre la ficha de C03. Piedralba es el descanso final de esta entrega.

## Los corredores de Las Eras

Abre **Probar corredores.cmd** para ver la prueba en silencio. También puedes pulsar **Ensayar Las Eras** tras reclutar a la Exploradora en el descanso. Los dos combates avanzan juntos. Alterna con **1**, **2** o **Tab**, pausa con **Espacio** y cambia entre velocidad normal, doble y media con **V**. **R** repite desde poco antes del primer grupo mixto y **Desde 0** recorre la oleada completa. **Esc** sale o vuelve al descanso.

El botón **Tras 3 reparaciones** inicia una comparación con 127 monedas y la clase ya descubierta. El segundo grupo simula la compra en cuanto reúne 160. Los dos grupos usan datos independientes de la campaña. La prueba no cambia el progreso ni concede recompensas. [Registro de C02](plan/historial.html#C02).

Para reproducir las 72 simulaciones, ejecuta `.\motor\Godot_v4.8-stable_win64_console.exe --headless --path juego --script ../pruebas/series_eras.gd` desde la carpeta de producción. El CSV queda en `capturas/C03-mediciones.csv`.

## Descubrir y reclutar a la Exploradora

**Probar reclutamiento.cmd** reproduce una victoria de El Pinar en silencio y sin abrir ninguna partida. Pulsa **Ver refuerzos**, **Descubrir** y después **Reclutar**. En esta demostración **R** repite la victoria inicial y **Esc** sale. [Registro de C01](plan/historial.html#C01).

En la campaña, al sellar el aserradero ganas 18 monedas por El Velocista. La primera liberación da además un componente y dos méritos. Puedes guardar el componente o gastarlo para descubrir la clase de forma permanente. Reclutar una Exploradora cuesta 160 monedas. Se incorpora al pelotón a partir de la ronda 02. Al repetir El Pinar desde cero conservas la clase y los méritos y vuelves a contratar a las unidades. La Veteranía para las obras se mantiene separada de los méritos del pelotón.

## Comparar las animaciones de los tres soldados

Abre **Ver animaciones.cmd**. El pase dura 21 segundos, se repite en silencio y no abre la partida. Pulsa una escena o arrastra el indicador. **Espacio** pausa, **L** alterna entre velocidad normal y un cuarto, las flechas cambian de escena, **R** vuelve al inicio y **Esc** sale. [Registro de B06](plan/historial.html#B06).

En El Pinar se juega con el Voluntario. El Brechador y las evoluciones Lince y Muralla aparecen solo en la demostración. La secuencia de equipo ilustra los cambios de silueta. En una partida mandan las habilidades elegidas y Centinela mantiene la pistola si no aprendiste Carabina.

## Probar la subida de nivel

Abre **Probar arbol.cmd** para entrar en la primera subida de nivel con dos puntos disponibles. La batalla está en pausa y el ensayo no guarda. Elige un destino para iluminar el camino, pulsa un nodo conectado al núcleo y usa **Aprender**. Puedes deshacer los gastos de esta pausa. **Esc** vuelve al combate, **H** abre el árbol y **R** desde el frente vuelve a la primera elección.

## Ver el equipo del Voluntario

Abre **Ver equipo.cmd** o pulsa **Ver equipo** en la portada. Las flechas izquierda y derecha cambian de etapa. Las pestañas Tiro, Resistencia y Munición permiten comparar tres combinaciones en el mismo paso. Espacio congela o reanuda la animación y Esc regresa a la portada. Es un probador de aspecto sin compras ni guardado.

En combate, **H** permite comparar las piezas que lleva el Voluntario con las que añadiría una habilidad. Elige **Aprender** para aplicarla. **C** muestra el equipo actual de cuerpo entero. Cada soldado comparte las mejoras de la clase. Tras dos maestrías, Centinela completa el conjunto y mantiene el arma elegida. [Registro de B06](plan/historial.html#B06).

## Probar el aspecto definitivo

**Probar Centinela.cmd** abre un ensayo con dos Voluntarios y dos maestrías aprendidas. También está en la portada. Pulsa **Equipar Centinela** y luego **Esc**. La batalla continúa con los dos soldados equipados. **Z** cambia el plano, **R** repite el ensayo y **Esc** desde el combate regresa a la portada. El ensayo no guarda recompensas ni compras. [Registro de B06](plan/historial.html#B06).

## Jugar El Pinar desde cero

Abre **Prueba El Pinar.cmd** para jugar en una ranura independiente. Si vuelves a abrir el acceso, **Continuar** recupera esa prueba. Para hacer otro intento usa **Reintentar** después de perder o **Repetir** tras la victoria. Con el editor puedes iniciar la misma prueba con `-- --pinar-aislado`. El guardado queda en `%APPDATA%/ZonaCero/Produccion/prueba-expedicion-campana`. El ejecutable sin argumentos usa `expedicion-campana`. Si la ranura nueva está vacía, se importa la correspondiente de B06.5.1 o B06.7 desde el sufijo `-niveles`. La partida anterior se conserva intacta. La progresión por XP cambia los requisitos y las acciones guardadas. Se conserva el perfil de B06.4 para continuar con su ejecutable, sin importar la batalla ni las obras en esta prueba.

Recluta al primer Voluntario por 25 de las 30 monedas iniciales. El segundo cuesta 31. Reparar cuesta 15 y devuelve hasta 8 PV a cada tramo que siga en pie, tres veces como máximo. Los 180 caminantes salen en tres fases de 75 segundos en total. Para sellar el aserradero hay que sobrevivir también al último ataque de El Velocista.

Cada PV quitado da 1 XP. Hay seis subidas en El Pinar y dos puntos por subida. El retrato central muestra los atributos. Pulsa **H** para decidir qué mejorar. Elige un destino para consultar el coste de llegar y ver el primer paso. El poder cuenta los puntos invertidos. Todos los Voluntarios comparten las elecciones.

| Rama | Entrada | Bifurcación |
| --- | --- | --- |
| Tiro | Pulso firme | Carabina o Ritmo de fuego |
| Resistencia | Chaleco | Bastión o Placas |
| Munición | Punta de acero | Alto calibre o Tungsteno |

Los nodos pequeños dan atributos. El equipo se refleja en la figura animada y en la vista previa. Cada mejora cuesta un punto. Las bifurcaciones convergen en una maestría por rama. Con dos maestrías, selecciona **Centinela** y confirma. Su aspecto dura este intento. Es gratuito y conserva el arma y las estadísticas. La Academia da un punto adicional al empezar.

Para comparar las rutas en 96 simulaciones, ejecuta `.\motor\Godot_v4.8-stable_win64_console.exe --headless --path juego --script ../pruebas/rutas.gd`.

Al terminar, pulsa **Mejorar base** o **H** en el resumen. Una derrota da un punto de Veteranía y una victoria da dos, hasta diez acumulados entre obras y ahorros. El rombo sugiere una compra según el desenlace. Inspecciona la mejora y confirma con **Construir** o guarda los puntos. Cierra con **Esc** y reintenta. Las obras se aplican desde el siguiente intento. Las habilidades del Voluntario y las monedas se reinician. Reiniciar antes del desenlace conserva la base sin dar premios.

| Rama | Primera obra · 1 punto | Obra avanzada |
| --- | --- | --- |
| Fortificación | Empalizada añade 3 PV a cada tramo. | Taller cuesta 2 y permite reparar 12 PV en lugar de 8. |
| Sanidad | Botiquín añade 3 PV a cada Voluntario. | Enfermería cuesta 2 y suma otros 5 PV por soldado. |
| Suministros | Almacén añade 5 monedas iniciales. | Academia cuesta 3 y da un punto de habilidad inicial. |

Los puntos del Voluntario y los de la base se gastan por separado. Las obras son permanentes en este perfil. Se puede invertir en varias ramas. Cada obra avanzada exige la anterior de su rama.

Cada sesión empieza en silencio. Para activar o silenciar el sonido, pulsa **F10** o el botón de la esquina superior derecha. La barra controla solo el juego. La primera activación usa el 25 %. Al cambiar a otra ventana, el juego deja de sonar.

[Registro de B06](plan/historial.html#B06)

## Ver las animaciones de El Pinar

En el frente, **Z** o el botón **Zoom** alternan entre el detalle y el plano general, también en pausa. La cámara deja sitio a la entrada del líder y al sellado. **M** reduce el movimiento y los destellos. El zoom es temporal y la campaña se carga en plano general.

[Registro de B05](plan/historial.html#B05)

## Consultar el pelotón en El Pinar

En **Jugar** o **Continuar expedición**, pulsa los botones superiores o usa estos atajos.

| Tecla | Consulta |
| --- | --- |
| C | Clases muestra la vida, el equipo y los puestos del Voluntario. |
| H | Habilidades abre el árbol del Voluntario y permite invertir puntos en pausa. |
| D o S | Estadísticas desglosa el daño por soldado. Elige Todo, Horda o Minijefe. |
| Esc | Cierra la consulta y recupera el estado anterior. |

Usa Tab o las flechas para recorrer los controles e Intro para confirmar. Puedes cambiar de pestaña sin mover la horda. El pie del panel indica si la batalla se reanudará al cerrar. Las compras con monedas están bloqueadas durante las consultas. Para pensar y comprar sin que corra el reloj, pulsa **Espacio** antes de abrirlas. Al cerrarlas, las cartas inferiores seguirán disponibles con el combate en pausa.

El resumen de victoria o derrota aparece automáticamente. Pulsa **Ver estadísticas** para abrir el detalle desde el resultado o el descanso. Una bala de Carabina puede causar dos impactos. El daño suma la vida que quita cada impacto y la eliminación se atribuye al último disparo. **Todo** incluye al minijefe.

En **Aporte por soldado**, el verde indica los puntos de vida quitados y su porcentaje del daño al objetivo elegido. El ámbar cuenta a cuántos enemigos remató ese soldado. Si los dos participaron en una misma eliminación, el panel muestra un ejemplo de la ronda. En el filtro Minijefe explica quién dio el último golpe.

[Registro de B04](plan/historial.html#B04)

## Guardar y continuar

Elige **Jugar** y recluta al Voluntario. Puedes pulsar **Guardar y salir** o **Esc** para volver a la portada o cerrar la ventana de Windows. Al abrir el juego, la portada muestra la fase, el tiempo, la vida y el saldo. Elige **Continuar**. El combate se abre en pausa. Pulsa **Espacio** o el botón **Continuar** de arriba para reanudarlo. Al volver durante el sellado, el resumen o el descanso se recupera esa vista.

Hay una ranura local por perfil. Se escribe al reclutar, comprar, pausar, perder el foco, resolver la batalla, entrar o salir del descanso y cerrar, además de cada 120 pasos de combate. Tras un cierre forzado se recupera el último punto escrito. **R** prepara otra defensa. La partida anterior se sustituye al reclutar de nuevo. Los ensayos y las pruebas automáticas están separados.

El juego guarda en `%APPDATA%\ZonaCero\Produccion\expedicion-campana\partida.json` y mantiene una copia `partida.json.bak`. Si falla el principal, la portada avisa de la recuperación y el siguiente guardado repara el archivo. Si ambas copias fallan o se detecta un formato incompatible, se bloquea la escritura. Conserva los archivos para su recuperación. Antes de probar otras versiones, copia ambos con el juego cerrado. El juego web, los puntos de restauración del código y el ZIP son independientes de la partida.

[Registro de B03](plan/historial.html#B03)

## Desenlaces de El Pinar

El aserradero se sella si queda alguien en pie tras el último golpe. Puedes omitir la secuencia con un clic, Espacio o Intro. El resumen aparece automáticamente. **Ver sellado** repite la animación sin modificar el resultado. **Descansar** detiene el reloj y permite volver con **Ver resumen**. Al perder, el acceso sigue abierto y se pierde el saldo de la ronda. **Reintentar** prepara una defensa nueva.

[Registro de B02](plan/historial.html#B02)

## Controles de la defensa

Para jugar desde el código, abre **Zona Cero.cmd** y elige **Jugar**. En El Pinar, pulsa la carta inferior del **Voluntario** o confirma con **Intro**. **Espacio** pausa o reanuda el combate. **R** vuelve a la preparación y **Esc** regresa a la portada. **F11** alterna la pantalla completa. Para abrir directamente la partida o su preparación inicial usa `& '.\Zona Cero.cmd' --jugar` desde PowerShell.

Los ensayos de compra directa, la horda de 78 caminantes y los accesos rápidos de B05 quedan fuera de la portada de expedición. Para reproducir el ensayo anterior de El Velocista se puede usar `-- --duelo` y para repetir el recorrido previo de B06, `-- --prueba-pinar`. Son pruebas independientes.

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

La opción `-- --prueba-expedicion` reproduce la derrota, el reintento, la salida, la recarga y la victoria en otra carpeta desechable. Para reproducir la verificación en dos procesos, abre PowerShell desde la raíz y ejecuta estos comandos. Con el controlador Dummy las pruebas no emiten sonido.

```powershell
$exe = (Resolve-Path 'exportaciones/Zona-Cero-D01-3-Windows-x64-Prueba/Jugar Aldeas.exe').Path
$serie = [guid]::NewGuid().ToString('N')
foreach ($fase in 'salida','segunda') {
    $log = Join-Path $env:TEMP "pinar-$serie-$fase.log"
    $argumentos = "--audio-driver Dummy --resolution 1280x720 --disable-vsync --fixed-fps 30 --log-file `"$log`" -- --prueba-expedicion --serie=$serie --$fase --capturas"
    $p = Start-Process -FilePath $exe -WindowStyle Hidden -ArgumentList $argumentos -Wait -PassThru
    Get-Content $log
    if ($p.ExitCode -or !(Select-String -Quiet -Path $log -Pattern 'Prueba B06\.5 .* 0 fallos')) { throw $fase }
}
```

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
- [Guía de producción](GUIA_DE_PRODUCCION.md) recoge las decisiones, el alcance y las pruebas. [Tablero local](Plan.html) y [plan de tareas](PLAN_1_0.md) se mantienen en la raíz del repositorio.

## Recuperar un punto de control

La etiqueta `restauracion-d01` conserva la entrega actual. El cierre de Aldeas queda en `restauracion-c06`. La primera campaña de Aldeas sigue en `restauracion-c03`. El ensayo de Las Eras queda en `restauracion-c02`. C01 se conserva en `restauracion-c01`. La entrega de animación se conserva en `restauracion-b06-7`. El taller está en `restauracion-b06-6` y la progresión por niveles en `restauracion-b06-5`. El equipo anterior sigue en `restauracion-b06-4`. El primer árbol está en `restauracion-b06-3`. `restauracion-b06` conserva la revisión B06.2. `restauracion-b05`, `restauracion-b04-1`, `restauracion-b04`, `restauracion-b03`, `restauracion-b02`, `restauracion-b01`, `restauracion-a06`, `restauracion-a05`, `restauracion-a04`, `restauracion-a03`, `restauracion-a02` y `restauracion-a01` conservan las entregas previas. Para probarla en una ruta nueva sin modificar el directorio de trabajo, ejecuta desde la raíz

```powershell
$destino = Join-Path $env:TEMP ('ZonaCero-' + [guid]::NewGuid().ToString('N'))
$env:GODOT4 = (Resolve-Path .\motor\Godot_v4.8-stable_win64.exe).Path
git clone --branch restauracion-d01 . $destino
& (Join-Path $destino 'Zona Cero.cmd') --comprobar
& (Join-Path $destino 'Zona Cero.cmd')
```

También se puede usar el archivo `respaldo/ZonaCero-D01-3.bundle` en lugar del punto de origen en el comando de clonado. El respaldo local incluye el código y los recursos versionados. Conserva una copia independiente del motor si trasladas el proyecto. Esta copia local protege frente a cambios de código y depende de la disponibilidad del disco.

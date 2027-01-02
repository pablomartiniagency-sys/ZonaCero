# Zona Cero · Guía de producción

**2 de enero de 2027 · C20.11 en revisión.** [Puerto Viejo y Operaciones](plan/c211.md) · [Laboratorio](plan/c211.html) · [Rendimiento](plan/c211_rend.md) · [Lista de arte](ARTE_PENDIENTE.md). El prototipo enlaza seis zonas sin carriles. En el puerto admite 20 soldados y 10 escuderos, 500 zombis y el Incendiario con escolta. El piloto con objetivo de cinco escuderos gana 347 de 348 visitas al puerto al agrupar los tres estilos. Con diez son 187 de 348 y ninguna formación recluta 20 soldados. Mantener las compras manuales y probar objetivos intermedios antes de cambiar precios. La capacidad de 20 + 10 se verificó por separado con recursos de prueba.

Pasaron 18 pruebas, doble carga de Operaciones con perfil aislado, 50 recursos de sprites, revisión en Vulkan a 800 × 450 y 1280 × 720 y decodificación completa de tres vídeos. En el puerto ninguna de 7082 imágenes superó 16,67 ms a 1080p en la RX 6800 XT. Repetir el pico aislado de 58,15 ms de Último Bastión. Se conserva la campaña principal. Toda sustitución visual temporal lleva la etiqueta `[PLACEHOLDER]` y el identificador de su ficha en el código. Los recursos ausentes se anotan como pendientes sin dibujar parches. La lista separa los encargos de las piezas ya entregadas en el taller.

**1 de enero de 2027 · C20.10 en revisión.** [Recorrido y decisiones](plan/c210.md) · [Laboratorio](plan/c210.html) · [Rendimiento](plan/c210_rend.md). El prototipo de campo abierto llega a Valle Verde, quinta zona con 300 zombis y el Acechador. El atlas distingue cinco zonas jugables y siete futuras. Contratos y retratos de Gemini se usan en la interfaz. El campamento muestra el pelotón superviviente, los escuderos y las instalaciones del convoy. Tras San Román se pueden comprar a mano Aguante y Guardia. El perfil v4 conserva el progreso anterior. Pasaron 15 pruebas, con doble carga y recuperación en rutas aisladas, e inspección de la interfaz a 800 × 450 y 1280 × 720. En 60 cuentas y 11 800 batallas la inversión combinada alarga el uso de los méritos. Validar con jugadores las dos cargas y repetir con más variedad de compras. La campaña principal conserva sus perfiles, orden y combate.

**1 de enero de 2027 · C20.9 en revisión.** [Pruebas y decisiones](plan/c209.md) · [Comparador de 40 expediciones](plan/c209.html). San Román abre diez plazas y cierra la ruta experimental de cuatro zonas. El segundo galón activa habilidades de clase. Logística y Especialización se compran a mano desde Progreso. El perfil C20 v3 conserva el aspecto ganado en v2. El calendario de las cuentas nuevas usa las zonas 3, 6, 9 y 12. Solo se puede alcanzar el primer cambio en esta prueba. Verificados trece ensayos, migraciones y dos cargas aisladas, interfaz a 800 × 450 y 1280 × 720 y tres repeticiones en vídeo. Los pilotos expertos agotan las mejoras en la salida 16. Revisar la distribución de méritos y herramientas antes de ampliar el recorrido. Los mapas, minijefes y contratos adicionales de [Nano Banana](taller/lote_arte_nb/README_LOTE_NB.md) están disponibles en el taller. La campaña principal permanece separada.


**1 de enero de 2027 · C20.8 en revisión.** [Pruebas y decisiones](plan/c208.md) · [Laboratorio](plan/c208.html) · [Tiempos de imagen](plan/c208_rend.md). El prototipo de tres zonas prueba Francotiradora a 85 y Comando a 110, nombres y bajas por soldado. Se abren cuatro evoluciones de base por liberaciones y piezas del convoy. Se mantienen los perfiles C20 v2 y el gasto manual. Probados los cinco fondos en dos resoluciones, diez pruebas de regresión y ocho ejecuciones de rendimiento frente a 7a2f203. En 1200 expediciones largas se detecta un bloqueo al adelantar sin apoyo y una acumulación de saldos en perfiles expertos. Revisar con jugadores antes de aplicar estos hitos a la campaña de doce zonas.


**1 de enero de 2027 · C20.7 en revisión.** [Pruebas y decisiones](plan/c207.md) · [Comparador de expediciones](plan/c207.html). El prototipo separado enlaza El Pinar, Piedralba y Las Eras. Los supervivientes conservan clase, identidad y experiencia durante la expedición. Las mejoras del convoy se compran manualmente con herramientas tras la primera liberación. El perfil C20 v2 admite datos v1. Se probaron dos cargas consecutivas y respaldo en perfiles aislados, la interfaz a 800 × 450 y 1280 × 720 y el Bastión de 80 contra 3.000. En 135 parejas de expediciones los pilotos ganan 80 rutas con progresión y 58 con reinicio. Antes de abrir otra zona, revisar el coste de formar especialistas y probar la plantilla mixta con jugadores. La campaña de doce zonas y sus guardados siguen separados.


**31 de diciembre de 2026 · C20.6 en revisión.** [Pruebas y decisiones](plan/c206.md) · [Laboratorio interactivo](plan/c206.html). El campamento representa supervivientes, escuderos, torreta y defensa de la sesión. F selecciona una variante de escudero para el próximo inicio en El Pinar. Se mantienen los 65 de oro al abrir el prototipo y el gasto manual. Los 45 de oro tras cuatro voluntarios y torreta II ganaron tres veces en Piedralba, al igual que los sacos con más oro final. Revisar la utilidad de la inversión. La posición de rodillas y las caídas dependen del dibujo y conservan la simulación individual.


**31 de diciembre de 2026 · C20.5 en revisión.** [Laboratorio, pruebas y controles](plan/c205.md). En El Pinar y Piedralba el jugador puede pausar con D y comprar con oro una línea de madera, refuerzo y después escuderos por tramo. Los supervivientes pasan a la villa. No se guarda la formación entre expediciones. Las tres cámaras de Último Bastión reproducen 3.000 bajas individuales. Las dos estrategias con escudero perdieron Piedralba en tres semillas cada una. Revisar el coste de oportunidad antes de trasladar estos cambios a la campaña de doce zonas.


## Decisiones y continuidad

**31 de diciembre de 2026 · C20.4 en revisión.** [Pruebas, controles y resultados](plan/c204.md). En preproducción, abrir `El Pinar - sin guardar.cmd` o `Ultimo Bastion.cmd`. El Pinar y Piedralba usan los fondos abiertos, los seis personajes canónicos y compras por retrato. Los supervivientes conservan su clase. Al abrir Clases, Habilidades o Defensa se detiene el reloj. Los perfiles de laboratorio C20.3 conservan su economía anterior. La nueva ruta de precios manuales se comprueba en `pruebas/c204_ruta.gd`. La campaña de doce zonas y sus guardados siguen separados.

Último Bastión es una prueba técnica aislada. Con Godot 4.8 y Vulkan se comprobaron 80 defensores, 3.000 bajas únicas, 3.000 cuerpos y dos brechas. Flujo completo, mando, interfaz, clases, reservas y transición verificados. El objetivo artístico sustituye el raíl por la camioneta roja. Faltan sus ilustraciones y los sacos, se mantienen los recursos de fortificación existentes. La mecánica de escuderos aliados sigue pendiente.

**19 de diciembre de 2026 · A01.** Se adopta Godot 2D para el proyecto de producción tras las pruebas de Legión. Se conservan por separado la [referencia de diseño web](GUIA_DEL_JUEGO.md), los prototipos y su [plan de trabajo](PLAN_1_0.md). El proyecto usa su propio repositorio Git, recursos locales y directorio de usuario `ZonaCero/Produccion`. La aplicación de esta entrega no genera partidas.

La meta es una campaña de defensa automática en pixel art 2D, con 12 zonas y seis clases. Los soldados mantienen su posición y los jugadores toman decisiones de compra y composición. Las monedas reclutan desde la primera unidad. Los componentes los gasta el jugador para descubrimientos y tecnología. Se mantienen los requisitos de supervivencia tras el líder y el descanso de la campaña. Una derrota debe poder explicarse y orientar la inversión siguiente.

## Entrega A01

La escena de inicio ofrece la portada y una vista ambiental de la Aldea del Pinar. Se han comprobado el arranque en Windows, la selección con teclado, la entrada y el regreso, el desplazamiento del paisaje y el encuadre en ventana estrecha y de escritorio. Las pruebas se ejecutan según [README.md](README.md). La portada es provisional y no contiene combate ni economía.

El paisaje procede de la copia local de `aldeas.png` de los prototipos de Zona Cero. Las familias Barlow, IBM Plex Mono y Jersey 10 incluyen sus licencias en `juego/fuentes/`. Mantener la revisión de procedencia y permisos de todos los recursos en la preparación comercial E01.

## 19 de diciembre de 2026 · A02

La velocidad de dibujo debe poder cambiar sin alterar las decisiones del combate ni los premios. El ensayo de El Pinar se abre con F2 desde la portada.

- [Datos](juego/datos/pinar.json) contiene el catálogo, versión 1. Los identificadores enlazan la oleada con sus unidades y al Voluntario con su arma. [Catálogo](juego/datos/catalogo.gd) valida la versión, las referencias y los valores numéricos de la configuración solicitada. Los tiempos se indican en pasos, los avances en unidades de distancia por paso y la variación de entrada se aplica a la distancia.
- [Simulación](juego/simulacion/partida.gd) parte de una copia de la configuración y una semilla local. Cada paso incorpora caminantes, dispara, resuelve balas por orden de disparo y finalmente mueve a los supervivientes de la horda y resuelve el contacto. Una baja concede el premio una vez. [Reloj](juego/simulacion/reloj.gd) acumula las fracciones de paso a 60 pasos por segundo. La pausa conserva la fracción previa.
- [Control del ensayo](juego/ensayo/control.gd) conecta la interfaz, el catálogo y el reloj. [Dibujo](juego/vista/frente.gd) recibe copias del estado y el lote de eventos de todos los pasos del fotograma. La animación de caída puede continuar después del cierre. Los atlas de supervivientes, zombis y caídas y el shader de figuras proceden de las pruebas locales de Zona Cero y se conservan aquí para que el proyecto sea autónomo.

### Comprobaciones

Con la semilla 19026, un Voluntario ya presente y 50 monedas, el ensayo termina en el paso 706 (11,77 s), con 9 bajas, 18 disparos, 25 de vida y 59 monedas. A 30, 60 y 120 FPS controlados Godot dibujó respectivamente 353, 706 y 1412 fotogramas de combate. Esta prueba evalúa la independencia de la simulación respecto al dibujo. La capacidad máxima de unidades requiere mediciones de carga aparte.

Sin gráficos se compararon los 55 eventos en orden a 30, 60, 120 y 144 FPS y con intervalos irregulares. También se probaron el cambio de semilla, la pausa, la derrota, el cruce de proyectiles, el cierre único, la modificación de copias y el rechazo de datos inválidos. En la escena se verificaron los controles de teclado, los botones y las vistas de 1280 × 720 y 800 × 450. Los comandos están en [README.md](README.md).

## 19 de diciembre de 2026 · A03

**Jugar** abre [la defensa de El Pinar](juego/partida/defensa.tscn) en preparación. El jugador puede leer la única carta visible sin que avance la oleada. La simulación valida la fase y el saldo, cobra las 25 monedas del catálogo una vez, ocupa el puesto y habilita el fuego en el siguiente paso. Un doble clic o un intento con fondos insuficientes no vuelven a descontar monedas. El reloj ignora el tiempo de espera. F2 conserva el ensayo reproducible de A02.

La [carta inferior](juego/partida/carta.gd) es un solo botón con retrato, arma, vida, daño y precio. La ficha pasa del ámbar al verde, muestra una marca y el texto «En posición» tras el despliegue. El saldo indica brevemente cada variación. El retrato procede de la primera celda de una copia local del atlas original `assets/equipo.png`. El banderín y los sacos sitúan al defensor y por ahora solo son decorativos.

Se comprobó la compra mediante ratón, doble clic, retrato, Intro y Espacio. También se probaron el reinicio, la pausa, el regreso y las vistas de 800 × 450, 1280 × 720 y 1600 × 900. Sin gráficos se verificaron los fondos insuficientes, el coste inválido, una espera de una hora simulada y la igualdad de los 55 eventos de combate con A02 a 30, 60, 120 y 144 FPS tras la compra. El saldo pasa de 75 a 50 al reclutar y a 59 tras las nueve bajas de prueba.

## 19 de diciembre de 2026 · A04

**Decisión en prueba.** Una sola barricada protege un carril. Sus tres tramos comparten nivel y resistencia máxima. El total que muestra el panel es la suma de los puntos restantes de los tramos. Cada uno empieza con 14 y pierde sus propias filas de sacos. La ruptura de uno deja expuesta esa ruta aunque quede protección en las demás. No se reparten los golpes sobrantes ni se exige reparar durante la batalla.

El [catálogo](juego/datos/pinar.json) fija los puntos de contacto, la resistencia común y las rutas de cada oleada. Las rutas 0, 1 y 2 se representan con los números 01, 02 y 03 dentro de un único carril. Los atacantes tienen vida y cadencia individuales. Se detienen en el tramo asignado y le quitan 2 puntos al llegar y cada 60 pasos mientras sigan vivos. Si cede, avanzan hasta el Voluntario para atacarlo, respetando la cadencia del último golpe. La pistola dispara al frente del carril. Cada proyectil resuelve el primer cruce o se agota. Los impactos se procesan antes que los ataques de los caminantes del mismo paso.

**Criterio de baja.** Al perder sus 25 PV, el Voluntario cae y deja de disparar. Las balas pendientes siguen resolviéndose una sola vez. Si el último tiro elimina al último caminante tras la caída, se cobra esa baja y la defensa sigue perdida. Para despejar la oleada debe sobrevivir el defensor. Al repetir o cambiar de oleada se restablecen los tres tramos, el recluta vuelve a estar disponible y se recuperan las 75 monedas de prueba. La recuperación de bajas entre rondas sigue pendiente.

### Resultados con la semilla 19026

| Prueba | Bajas | Tramos 01 / 02 / 03 | Vida | Saldo | Desenlace |
| --- | --- | --- | --- | --- | --- |
| Patrulla | 16 de 16 | 14 / 8 / 2 | 25 | 66 | Defensa sostenida en el paso 1281 |
| Asedio | 19 de 24 | 6 / 0 / 0 | 0 | 69 | Derrota en el paso 1574. Golpe final por la brecha 02 |

En Asedio se abre primero el tramo 03 en el paso 1018 y después el 02 en el 1235. Las dos oleadas usan parámetros provisionales para comparar el desgaste y la ruptura. [Pruebas del motor](pruebas/barricada.gd) compara los eventos a 30, 60, 120 y 144 FPS sin gráficos y verifica un último disparo tras la caída. [Pruebas de escena](pruebas/reclutar.gd) recorre ambos modos, la pausa, el cambio de oleada y el reinicio. El ensayo anterior sigue en F2.

## 19 de diciembre de 2026 · A05

**Primera inversión.** Tras la contratación inicial de 25 monedas se puede comprar la Carabina por 3 y un segundo Voluntario por 31. Se mantienen los precios y la mejora de arma de la referencia web. El arma aumenta el daño de 6 a 9 y permite atravesar a un enemigo para golpear a un segundo. Cada bala conserva sus propiedades al salir y solo puede golpear una vez a cada objetivo. Las bajas siguen concediendo una moneda. En la partida manual se aceptan las dos compras en cualquier orden, en combate o en pausa. El equipo se comparte entre los miembros de la clase, incluidos los que se incorporan después.

El segundo Voluntario ocupa un puesto fijo detrás del primero. Cada uno dispone de 25 PV, su propia cadencia, posición de tiro y registro de daño. Los caminantes atacan primero al defensor de primera línea. Al caer este, deben avanzar hasta el puesto de retaguardia. El pelotón puede aguantar con un superviviente. La distancia adicional modifica el tiempo de vuelo de las balas del segundo tirador.

**Comparación reproducible.** [Comparar](juego/partida/comparar.gd) ejecuta [tres simulaciones independientes](juego/simulacion/comparacion.gd) con la misma semilla y oleada. Cada fila contrata al primer Voluntario al inicio. Solo las repeticiones con una inversión adicional la aplican al final del paso correspondiente. El daño suma los PV realmente quitados. El coste mostrado excluye las 25 monedas comunes. El saldo incluye las bajas cobradas.

### Asedio de 24 caminantes · semilla 19026

| Momento | Inversión | Bajas | Daño | Tramos 01 / 02 / 03 | Saldo | Tiempo | Resultado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Sin compra extra | 0 | 19 | 215 | 6 / 0 / 0 | 69 | 26,23 s | Derrota |
| 1 s | Carabina | 24 | 264 | 14 / 14 / 14 | 71 | 18,17 s | Victoria |
| 1 s | Refuerzo | 24 | 264 | 14 / 14 / 14 | 43 | 17,35 s | Victoria |
| 15 s | Carabina | 24 | 264 | 14 / 10 / 0 | 71 | 24,05 s | Victoria |
| 15 s | Refuerzo | 24 | 264 | 14 / 12 / 2 | 43 | 23,42 s | Victoria |
| 24 s | Carabina | 20 | 238 | 6 / 0 / 0 | 67 | 26,43 s | Derrota |
| 24 s | Refuerzo | 24 | 264 | 2 / 0 / 0 | 43 | 28,10 s | Victoria |

La compra temprana favorece a la Carabina por su coste. A los 15 s el segundo defensor evita una brecha y a los 24 s consigue sobrevivir donde el arma sola resulta insuficiente. La conclusión corresponde a esta oleada y estos parámetros provisionales. Queda por evaluar el equilibrio durante una campaña completa.

[Pruebas de inversión](pruebas/inversion.gd) comprueba las entradas y eventos de la misma horda a 30, 60, 120 y 144 FPS sin gráficos, además de saldos, duplicados, perforación, disparos en vuelo y relevo. [Pruebas de interfaz](pruebas/compras.gd) comprueba las compras en pausa, las elecciones de tiempo, la coincidencia entre tabla y repeticiones y el retorno a la partida manual.

## 19 de diciembre de 2026 · A06

**Primer minuto de El Pinar.** Jugar abre la defensa con 75 monedas y una sola carta. El tiempo empieza al contratar al Voluntario. La preparación y las pausas quedan fuera del reloj. La simulación incorpora 18 caminantes en Avanzadilla, 20 en La horda y 40 en Último empuje. Las fases empiezan en los pasos 1, 1369 y 2569. El último enemigo entra en el 3544. Para vencer hay que aguantar 3600 pasos y despejar los 78 caminantes con algún defensor vivo. El contador sigue avanzando si quedan enemigos. Un puesto sin supervivientes pierde aunque falte tiempo. Repetir restablece el pelotón, el saldo, las compras y el muro. Los ensayos de A04 y A05 se conservan en Probar asedio. F2 mantiene A02.

**Prueba de comprensión.** En la primera prueba sin indicaciones externas, el jugador entendió solo la primera compra. En la revisión 0.1.1, una instrucción sobre las cartas y dos flechas muestran que se puede comprar. Los botones indican la acción y destacan las monedas. Al gastar, desaparece cada flecha y se señala solo la opción que queda. Una brecha tiene prioridad sobre la ayuda. El mismo jugador confirmó que ahora entiende la segunda compra. Esta segunda prueba se hizo tras recibir sus comentarios. Conviene repetirla con jugadores nuevos en futuras pruebas.

### Simulación reproducible con semilla 19026

| Inversión en el segundo 20 | Tiempo | Bajas | Vida total | Tramos | Monedas |
| --- | --- | --- | --- | --- | --- |
| Ninguna adicional | 56,30 s | 41 | 0 | 0 / 0 / 0 | 91 |
| Carabina | 69,78 s | 78 | 17 | 6 / 0 / 0 | 125 |
| Segundo Voluntario | 69,53 s | 78 | 46 | 14 / 0 / 0 | 97 |
| Ambas | 60,00 s | 78 | 50 | 14 / 14 / 14 | 94 |

[Pruebas de simulación](pruebas/minuto.gd) compara resultados y eventos a 30, 60, 120 y 144 FPS y rechaza fases inválidas. [Prueba de interfaz](juego/pruebas/minuto.gd) pulsa los botones, comprueba los avisos, pausa, reinicia tras victoria y derrota y vuelve al menú. Se verificaron las ventanas de 800 × 450 y 1280 × 720. A 30 FPS, la compra del arma a los 30 s y del refuerzo a los 53 s termina en victoria en el paso 3695 con 94 monedas. El vídeo reproduce esta ruta con entradas programadas y sin la pausa. El ejecutable de Windows x64 usa el paquete integrado con el catálogo JSON y se ha probado fuera del proyecto. El ZIP incluye las licencias de Godot y las fuentes. Instrucciones de reproducción en [README.md](README.md).

## 19 de diciembre de 2026 · B01

**El Velocista.** Jugar usa la oleada de A06 como base. Los 78 caminantes aparecen en el umbral del aserradero y la cámara responde a la cantidad de enemigos presentes. El duelo empieza una sola vez cuando se han cumplido los 3600 pasos y no quedan caminantes, con un defensor vivo. El equipo conserva las compras, los PV, los tramos y las cadencias. El atajo Probar duelo simula esa misma partida hasta el segundo 58 con ambas compras al segundo 20. Solo en el atajo se automatizan estas compras de monedas.

La [simulación del duelo](juego/simulacion/duelo.gd) comparte la posición del minijefe con los proyectiles y el dibujo. El minijefe sale a los 50 pasos de la transición y aterriza a los 84. Los ataques se avisan al cruzar el 85 %, 58 %, 30 % y 0 % de sus 342 PV, respetando la retirada del golpe anterior. Se alternan Carga relámpago y Zarpazo doble. Los tiempos de aviso son 84, 72, 84 y 90 pasos y los daños 14, 10, 14 y 12. Cada ataque resuelve un único golpe de daño, incluso cuando hay dos trazos de garra. El tramo 02 lo recibe mientras resista. Después lo recibe el primer defensor vivo. No se transfiere el exceso.

**Presentación.** Las copias locales de los atlas de accesos y especiales proceden de la versión web. [El aserradero](juego/vista/aserradero.gd) encuadra el frente y cambia la iluminación. [El Velocista](juego/vista/velocista.gd) usa las cuatro poses del atlas, estelas, un salto y la señal del objetivo. El rótulo dura hasta 1,65 s y se puede ocultar sin alterar el combate. M fija la cámara y reduce los efectos. El [sonido](juego/vista/sonido_duelo.gd) sintetiza las señales localmente. Tras probar el ejecutable, el jugador confirmó que la entrada impresiona y que los ataques se entienden.

### Resultados con la semilla 19026 e inversión en el segundo 20

| Compra adicional | Inicio del duelo | Golpes | Desenlace | Vida restante |
| --- | --- | --- | --- | --- |
| Ninguna | No llega | 0 | Derrota a los 56,30 s | 0 |
| Carabina | 69,78 s | 2 | Derrota a los 82,68 s | 0 |
| Refuerzo | 69,53 s | 4 | Derrota en el contraataque a los 100,93 s | 0 |
| Ambas | 60,00 s | 4 | Victoria a los 75,00 s | 25 |

[Pruebas del duelo](pruebas/duelo.gd) compara todos los eventos a 30, 60, 120 y 144 FPS y comprueba la pausa, el fin de cada bala y el golpe final. Se ha probado la copia de Windows aislada a 1280 × 720 y la partida completa del ZIP a 800 × 450, con reinicio y regreso a portada. [Registro de B01](plan/historial.html#B01).

## Entrega B02 · 19 de diciembre de 2026

La simulación resuelve las balas en vuelo y registra el parte una sola vez. Para sellar se exige que haya terminado el duelo y quede al menos un soldado vivo. Si el último Voluntario y el líder caen en el mismo paso, el resultado es derrota. El acceso sigue abierto y se pierde el saldo de la ronda, igual que al caer ante la horda. Los ensayos de Patrulla y Asedio conservan sus reglas.

Al ganar, la cámara se acerca a la entrada. La persiana cae, los cerrojos encajan y la luz pasa a verde. El resumen automático deja visible el acceso y explica el desenlace con cifras del combate. Al perder propone la siguiente compra. Omitir o repetir el sellado no vuelve a resolver la batalla. En el descanso se conservan vida, tramos y monedas con el tiempo detenido. La recuperación de tropas y la tienda quedan pendientes.

Con las dos compras en el segundo 20 se gana a los 75,00 s con un superviviente, 25 PV y 94 monedas. Solo con el segundo Voluntario se eliminan los mismos 78 caminantes y al líder, pero faltan 2 PV para resistir el contraataque a los 100,93 s y se pierden 97 monedas. Ambos ensayos están en **Probar duelo**. El jugador confirma que le gusta el sellado y entiende los dos resúmenes.

Verificados el golpe simultáneo en el paso 522 con datos aislados, las cuatro estrategias a 30, 60, 120 y 144 FPS, pausa, repetición, descanso y reinicio. Probados el ejecutable aislado a 1280 × 720 y la partida del ZIP a 800 × 450. [Registro de B02](plan/historial.html#B02).

## Entrega B03 · 19 de diciembre de 2026

**Decisión del jugador.** Empezar de cero en Godot. La campaña tiene su propia ranura local y se mantiene separada de las partidas del navegador. Los ensayos nunca escriben en ella. Se conserva la última defensa hasta que se contrata al primer soldado de la siguiente. La portada indica la fase y los recursos. Para que el jugador pueda orientarse antes del siguiente ataque, el combate se recupera en pausa. El tiempo fuera del juego no modifica la partida.

**Formato 1.** [Continuidad](juego/simulacion/continuidad.gd) reconstruye únicamente la ronda de El Pinar desde la semilla y las decisiones de compra con su paso exacto. Restituye la fracción del reloj, el descanso y el avance del sellado. Verifica una huella de la instantánea completa. Los eventos antiguos se consumen sin reproducir sonidos ni pagar otra vez. Solo los gestos recientes alimentan el dibujo. El límite de 300 segundos, dos compras adicionales y la huella de las reglas son específicos de esta ronda. Al ampliar la campaña habrá que conservar el progreso anterior por separado, versionar cada cambio de reglas y preparar migraciones compatibles.

[Guardado](juego/datos/guardado.gd) verifica el archivo temporal antes de sustituir el principal y después actualiza una copia del mismo punto. La copia permite recuperar el progreso ante daños del archivo principal. Un cambio externo detectado al escribir detiene la escritura. El guardado local no cubre la pérdida del disco ni sincroniza entre equipos. El [manual](README.md) detalla los momentos de guardado y la ubicación.

**Verificación.** Doble carga en trece situaciones, entre ellas los pasos 62 y 63 antes y después de cobrar la primera moneda, la última bala, el contraataque, ambos desenlaces, el resumen y el descanso. Se compararon los eventos futuros y el resultado con una partida continua. El cierre de ventana a 1280 × 720 y la apertura en otro proceso recuperaron el paso 3160, una bala y 99 monedas. Probados el ZIP a 800 × 450, la recuperación de un archivo truncado y el bloqueo ante archivos ilegibles o incompatibles. [Registro de B03](plan/historial.html#B03).

## Entrega B04 · 20 de diciembre de 2026

**Consultar sin perder terreno.** En El Pinar y en Probar duelo, [los paneles](juego/partida/consultas.gd) comparten una pausa. Al abrir el primero se recuerda el estado previo del reloj. Se suspenden los soldados, los proyectiles, los golpes, la presentación, el sonido de combate y las compras. Cambiar de pestaña conserva esa pausa. Al cerrar vuelve el estado anterior, incluida la pausa de una carga o de Espacio. Desde el final se regresa al resumen o al descanso. El sellado conserva sus controles hasta que se presenta el resumen.

**Alcance.** Clases muestra únicamente al Voluntario. Habilidades permite consultar el arma inicial y la mejora de perforación, su coste, daño y cadencia. El ejemplo animado usa los datos del catálogo, sin emitir balas en el frente, y se queda fijo con movimiento reducido. Las compras siguen en las cartas inferiores. Los árboles y los descubrimientos permanentes quedan para la progresión.

**Daño opcional.** La simulación registra tiros, impactos, daño efectivo y eliminaciones por puesto y por objetivo. Las balas conservan el tirador incluso tras una baja. La cuota de daño usa el total del filtro elegido. Un disparo perforante puede impactar dos veces. Solo el impacto letal recibe la eliminación. En el recorrido de prueba con dos Voluntarios y Carabina, la victoria tuvo 858 de daño a la horda y 342 al líder. Los 153 disparos produjeron 194 impactos. Se conserva el resumen automático de B02. El detalle se reconstruye al cargar sin cambiar las reglas ni la huella de la partida de B03.

**Verificación.** Probados el ejecutable a 1280 × 720 y el ZIP extraído a 800 × 450. Se comprobaron los atajos, la navegación con ratón, la preparación sin compras, la pausa manual, los cambios entre paneles, el aviso de ataque, los dos finales, el descanso y la limpieza del informe al repetir. La doble carga en trece situaciones conserva los contadores. Una partida aislada de B03 guardada en el paso 3160 se abrió en B04 con una bala en vuelo y el daño ya registrado. [Registro de B04](plan/historial.html#B04).

**Revisión B04.1 · 20 de diciembre.** Al jugador le costó distinguir daño de eliminaciones. El panel separa las dos métricas, explica cada una y vincula la cuota al daño del filtro activo. Guarda en memoria el reparto del último caminante eliminado entre ambos puestos. Por ejemplo, en el recorrido de prueba el primero quitó 9 PV, el segundo quitó los últimos 2 y solo el segundo recibió la eliminación. En el filtro del líder, los dos aportaron 171 PV y el segundo asestó el golpe final. Se comprueba que el ejemplo se reconstruye al cargar y se limpia al repetir. El sistema actual contempla los dos puestos de El Pinar. Se ampliará la atribución al introducir más puestos.

## B05 · Patrón visual de campaña · 20 de diciembre de 2026

**Referencia aprobada.** El jugador valoró positivamente los movimientos, los disparos y las caídas de la prueba de horda. Para las siguientes zonas, comprobar que el arma y la dirección de la amenaza se reconocen en el plano general y que manos, rodillas y pies mantienen el contacto en el plano cercano. Componer primero la silueta y después los efectos. Evitar que los rótulos tapen la acción.

**Personajes.** El pañuelo rojo, el pelo descubierto, la mochila y la base de las botas identifican al Voluntario. La culata y la segunda mano distinguen la Carabina. Se conservan los atlas del proyecto. Los [perfiles](juego/vista/partes.gd) y las [poses](juego/vista/poses.gd) adaptan el trabajo del laboratorio al reloj de la partida. El caminante varía la zancada, la inclinación, la mandíbula y los brazos según el recorrido y su identificador. Se prepara para atacar, extiende el brazo y reacciona al impacto. Las caídas separan el impulso, la flexión, el contacto con el suelo y el rebote. El Voluntario suelta el arma. El Velocista mantiene su atlas propio y sus avisos.

**Disparo y sonido.** La pistola lleva traza ámbar y la Carabina azul claro. La bala se dibuja desde el cañón y los impactos se marcan sobre las víctimas, incluida la segunda perforación cuando corresponde. El retroceso y la expulsión del casquillo siguen al disparo. El gesto de recarga cada seis tiros cabe en el intervalo existente. Es solo visual. La simulación comunica el arma y el estado del caminante al caer. Se mantienen los precios, el daño, la cadencia y el formato de guardado. La síntesis local separa los efectos de combate de los canales de avisos y del sellado. Los eventos recuperados al cargar se dibujan en silencio.

**Cámara y ensayo.** El encuadre general sigue la presión de la horda. Z alterna el detalle de los puestos y la vista general, incluso en pausa. El zoom deja paso a la entrada y al cierre del aserradero y se limita durante el duelo. El rótulo de ataque se mantiene en pantalla. El modo M quita las sacudidas y reduce los destellos. El zoom no se guarda. Probar horda reconstruye el segundo 47 sin asociar archivo de campaña. R repite la prueba. Probar duelo sigue disponible.

**Verificación.** El [recorrido B05](juego/pruebas/arte.gd) comprueba las poses, las armas, la cámara, la prueba aislada, la caída, el duelo y la persiana. Ejecutable de Windows a 1280 × 720 y ZIP extraído a 800 × 450 sin errores. La ruta de B02 con compras a los 30 y 53 segundos conserva la victoria en el paso 4598 con 78 bajas y 25 PV. Sin compras tras el reclutamiento, derrota en el paso 3378 con 41 bajas. Se repitieron también las pruebas de guardado y de los paneles. [Registro de B05](plan/historial.html#B05). La validación corresponde a los dos puestos de El Pinar. La carga de una batalla de cientos de unidades con este dibujo queda por medir.

## B06 · El Pinar desde cero · 20 de diciembre de 2026

**Prueba de jugador.** El sonido interrumpió el primer intento. Cada sesión arranca en silencio, F10 recupera un 25 % la primera vez, el mezclador limita el nivel máximo y al perder el foco se silencia. Se retiró el tintineo y se suavizaron los disparos. En la repetición con el saldo anterior, el jugador compró la Carabina a los 6,92 s y acabó perdiendo a los 82,63 s. El saldo para comprarlo todo al comienzo eliminaba la decisión. También pidió más enemigos, un árbol pequeño y guiado por campeón y progreso al reintentar.

**Regla de campaña B06.1.** La defensa es automática. El Pinar pasa a 180 caminantes en 75 s, en grupos de 24, 42 y 114, más el duelo. El saldo inicial baja de 75 a 30. El primer Voluntario cuesta 25 y el segundo 31. Reparar cuesta 15, suma hasta ocho PV por tramo en pie y tiene tres usos. Las armas se consiguen a través del árbol propio de la clase. El [Voluntario](juego/datos/voluntario.gd) es el único campeón jugable. Las clases futuras quedan ocultas y tendrán recorridos propios. Los automatismos nunca eligen talentos ni gastan componentes.

**Decisiones durante el intento.** La consulta H pausa y permite elegir un nodo. Se confirma con Aprender. Tiro lleva de Pulso firme a Carabina, Resistencia de Chaleco a Bastión y Munición de Punta de acero a Alto calibre. Un rombo recomienda según la primera rama sin bloquear otras rutas. Cada nodo cuesta un punto. Las metas de 6, 18, 34 y 98 bajas obligan a elegir cuatro de los seis nodos en la primera partida. Los soldados de la misma clase comparten el árbol.

**Ensayo B06.1 sustituido por B06.2.** Al terminar, el parte registra una ganancia de un nivel por derrota o dos por victoria hasta diez. Cada nivel otorga un PV adicional por recluta y desde nivel tres hay un punto inicial extra. Al reintentar, la nueva semilla y el rango se derivan una sola vez del resultado. Se reinician talentos, saldo y reparaciones. Un reinicio durante el asedio conserva el rango sin premio. El guardado registra decisiones, semilla y Veteranía. Las ranuras expedicion y prueba-expedicion son nuevas para evitar reconstruir partidas antiguas con otras reglas. No hay migración automática.

**Comprobaciones.** [Recorrido B06.1](juego/pruebas/expedicion.gd). Sin intervenir tras reclutar, derrota en el paso 2234. Se ha ganado con pistolas y con Carabina. Se comprobó el bloqueo del arma, las reparaciones, la doble carga de cada final, el punto inicial de nivel tres y la reanudación a los 48 s en dos procesos del ZIP extraído. Ver [Registro de B06](plan/historial.html#B06). Los resultados de la horda de 78 corresponden a la prueba histórica.

## B06.2 · Elegir las mejoras permanentes · 20 de diciembre de 2026

El jugador probó Pulso firme y un segundo Voluntario. Perdió ante un caminante por la brecha 02 tras 59,20 s y 79 bajas. Valoró bien la dificultad y la primera versión del árbol. Pidió elegir también la recompensa y recibir orientación sobre las próximas compras. Se conserva el equilibrio inicial de B06.1. El resumen avisa si quedan varios puntos de habilidad sin usar.

**Base persistente.** En el resumen y el descanso se abre el [árbol de la base](juego/datos/base.gd). Se gana un punto de Veteranía al perder y dos al vencer, hasta diez en total. El saldo disponible se calcula descontando las obras construidas. No se gasta automáticamente. El primer clic inspecciona el nodo, Construir confirma la compra y guarda al instante. La sugerencia tiene en cuenta la brecha, el número de caídos, la llegada al líder, el resultado y el saldo. Es posible reservar puntos. Las elecciones son permanentes dentro del perfil.

**Efectos desde el intento siguiente.** Empalizada da 3 PV por tramo y Taller aumenta la reparación de 8 a 12. Botiquín y Enfermería añaden 3 y 5 PV por Voluntario. Almacén añade 5 monedas y Academia da un punto de habilidad inicial. Cada obra básica cuesta uno y las avanzadas cuestan dos, dos y tres respectivamente. Se elimina el aumento automático por nivel de B06.1. El dibujo del Refugio en el árbol incorpora la empalizada y la iluminación sanitaria. La evolución completa del escenario está pendiente en D06.

**Compatibilidad.** El formato 2 conserva la base inicial de la batalla y la lista ampliada al finalizar. Se valida el orden, la ausencia de duplicados y el presupuesto antes de aceptar las obras. Al primer arranque en expedicion-base o prueba-expedicion-base se lee el perfil correspondiente de B06.1 si existe. El combate ya iniciado conserva sus bonificaciones antiguas para mantener el resultado exacto. Los puntos acumulados quedan disponibles para elegir. Ni los perfiles anteriores ni el navegador se sobrescriben.

**Comprobaciones.** Dos cargas de derrota tras comprar Botiquín. Victoria con dos supervivientes y 64 PV en el paso 5085 tras recuperar el mismo estado en el paso 2880. Compra de Empalizada, reserva de un punto y doble carga del descanso. Se verifican seis obras juntas, coste, dependencias, límite, reparación y rechazo de una base inválida.

## B06.3 · El Voluntario y Centinela · 20 de diciembre de 2026

**Decisión.** El jugador quiere un núcleo, varias bifurcaciones que mejoren los atributos y una última rama que cambie el aspecto del personaje. El [árbol del Voluntario](juego/partida/constelacion.gd) es el primer caso. La base sigue siendo una inversión permanente e independiente.

**Rutas.** El retrato central resume el equipo, daño, intervalo, objetivos por proyectil, vida máxima y resistencia de los tramos. Hay tres entradas y seis opciones avanzadas. Pulso firme abre Carabina y Ritmo de fuego (+1 daño, 0,10 s menos entre disparos). Chaleco abre Bastión y Placas (+14 PV y +2 daño). Punta de acero abre Alto calibre y Tungsteno (+1 objetivo y +2 daño). Los bonos de arma se suman al disparar. Los requisitos y efectos están en [voluntario.gd](juego/datos/voluntario.gd).

**Aspecto definitivo.** Se ha elegido un requisito de cuatro habilidades y una activación gratuita para que sea alcanzable en El Pinar con cualquier rama. El nodo superior anticipa el resultado. El casco, la capa, las placas y la hombrera acompañan las articulaciones de cada Voluntario en la [representación de combate](juego/vista/cuerpos.gd). Se actualizan el nodo central, la carta de refuerzo y los retratos. El aspecto se mantiene durante la ronda y se reinicia junto con las habilidades. Conserva el arma y los atributos. La quinta elección de la Academia sigue libre.

**Pruebas.** Probar Centinela abre un ensayo sin guardado en el paso 3474 con dos puestos ocupados y cuatro elecciones. Se verificaron los tres requisitos nuevos, sus atributos, el bloqueo y la activación única del aspecto, su recuperación al continuar y el reinicio. La victoria de referencia mantiene 180 bajas, 64 PV y el paso 5085. Se comprobaron la salida y la recarga desde el ZIP en procesos independientes a 1280 × 720 y la interfaz a 800 × 450. [Registro de B06](plan/historial.html#B06).

**Guardado.** Al iniciar por primera vez, expedicion-arbol y prueba-expedicion-arbol recuperan el perfil equivalente de B06.2 o, si no existe, el de B06.1. Solo se aceptan partidas que reproduzcan el estado original. El perfil anterior se conserva. Los demás campeones y el equilibrio de las combinaciones avanzadas a lo largo de toda la campaña quedan pendientes.

## B06.4 · Equipo progresivo del Voluntario · 20 de diciembre de 2026

**Decisión.** Cada habilidad se refleja al aprenderla en la ropa o en el arma de todos los Voluntarios. Las piezas se calculan a partir de las habilidades del intento. Se mantienen los requisitos, estadísticas, economía, tiempos y archivos de partida de B06.3. Al reintentar se vuelve al aspecto inicial. El árbol permanente de la base conserva su función.

| Habilidad | Pieza visible |
| --- | --- |
| Pulso firme | Muñequera de tiro |
| Carabina | Fusil con mira |
| Ritmo de fuego | Brazal de cadencia |
| Chaleco | Chaleco y cinturón |
| Bastión | Mochila blindada con antena |
| Placas | Hombrera y rodilleras |
| Punta de acero | Cartuchera de muslo |
| Alto calibre | Caja de munición |
| Tungsteno | Cañón reforzado adaptado a la pistola o a la Carabina |

**Centinela.** Tras cuatro habilidades se puede completar la armadura con casco, visor, capa y grebas. Las piezas siguen las articulaciones y el arma elegida, incluso durante la recarga y la caída. Una apariencia completa no concede ventajas de habilidades que no se hayan aprendido. La vista previa se dibuja sobre una copia de la lista de habilidades y no gasta puntos. Clases muestra el equipo real de cuerpo entero.

**Comprobaciones.** El [probador](juego/inicio/probador.gd) muestra tres combinaciones de ejemplo con seis etapas cada una. Usa el dibujo del frente con una animación de exhibición y no está vinculado a la partida. Se verificaron los pasos adelante y atrás, el regreso a la portada y las nueve previsualizaciones. La prueba de Windows conserva las habilidades al cargar en el paso 2880, restaura Centinela y termina en victoria en el paso 5085 con 64 PV. Sin compras tras el reclutamiento se pierde en el paso 2234. Se comprobaron las resoluciones 1280 × 720 y 800 × 450. [Registro de B06](plan/historial.html#B06). El equipo de otras clases queda pendiente.

## B06.5 · Niveles y maestrías del Voluntario · 20 de diciembre de 2026

**Revisión abierta.** El jugador valora el equipo acumulado de B06.4. Cuatro habilidades cualesquiera resultan demasiado superficiales. El Pinar sirve como modelo para probar las reglas de las demás zonas. Esta prueba solo incluye El Pinar y al Voluntario. La validación para la versión 1.0 sigue pendiente.

**Experiencia.** 1 XP por cada PV que el pelotón quita de verdad, también si el objetivo sigue vivo. Las balas compartidas y la perforación se contabilizan por daño efectivo. El nivel inicial es 1. Los umbrales de 66, 198, 374, 682, 1100 y 1584 XP acumulada dan dos puntos cada uno. La barra muestra lo ganado desde la última subida y conserva el excedente. El poder cuenta los puntos invertidos. La Academia añade un punto inicial.

**Decisiones.** El núcleo abre tres constelaciones de ocho nodos. Cada rama combina cuatro atributos, tres piezas y una maestría. Dos caminos convergen antes de la maestría. Una ruta directa cuesta seis puntos. Se puede inspeccionar el recorrido y su coste sin gastar. Mientras la simulación siga en el mismo paso, Deshacer revierte la última habilidad y su registro. El efecto se consolida al avanzar el reloj. Se necesitan dos maestrías para activar Centinela gratis, lo que permite alcanzar el aspecto en el último empuje si se han concentrado los doce puntos en dos rutas. Quien invierte en una tercera rama conserva sus efectos. Las elecciones y su aspecto se reinician al comenzar otro intento. Las obras permanecen.

- **Salva** duplica el daño de cada cuarto disparo de cada Voluntario.
- **Auxilio** recupera 5 PV por soldado vivo y 3 por tramo en pie cada diez bajas. Si un tramo tiene el 50 % o menos de su resistencia, las balas nuevas atraviesan un enemigo adicional.
- **Metralla** alcanza un enemigo más y suma 4 de daño tras cada impacto del proyectil.

**Cómo repetirlo.** [Datos del Voluntario](juego/datos/voluntario.gd) contiene requisitos, umbrales y bonificaciones. La [simulación](juego/simulacion/partida.gd) aplica las acciones. La [vista](juego/partida/constelacion.gd) muestra los caminos. La experiencia usa el daño de la simulación sin depender de un enemigo, el tiempo o la frecuencia de dibujo. Al añadir zonas habrá que calibrar la curva con la vida total de la horda y decidir cómo conservar niveles al viajar. Al incorporar clases habrá que separar la experiencia por clase. El árbol de la base mantiene sus reglas.

**Pruebas.** [Comparación](pruebas/rutas.gd) con semilla 19026, sin obras ni reparaciones, comprando en cuanto se alcanza el umbral y comprobando cada décima de segundo. Las 24 combinaciones ordenadas ganaron con refuerzo inmediato. Esperando 6 o 12 bajas adicionales ganaron 20 en cada grupo. Sin refuerzo ganaron 4. Son recorridos programados. Antes de ajustar Auxilio, perdían los ocho recorridos que empezaban por Resistencia. Se comprueban bifurcaciones, devolución, requisitos de Centinela, conservación al continuar, reinicio y ambos finales en [la prueba de expedición](juego/pruebas/expedicion.gd). El ZIP se probó en dos procesos, con el mismo estado en el paso 2880 y victoria en el 5067. Se probaron 800 × 450 y 1280 × 720.

**Corrección B06.5.1.** Al devolver Punta de acero, la pistola recupera exactamente el estado inicial. Se comprueba la igualdad del estado tras devolver los dos primeros nodos de cada rama. La versión distribuida con el tablero incluye esa corrección.

**Perfiles independientes.** Las partidas de B06.4 se reproducen con su ejecutable. B06.5 emplea expedicion-niveles y prueba-expedicion-niveles. No se trasladan compras, niveles ni obras entre versiones en esta revisión. [Registro de B06](plan/historial.html#B06).

## B06.6 · Dirección visual aprobada para los soldados · 20 de diciembre de 2026

**Decisión del jugador.** Le gustan los tres diseños y quiere seguir con este estilo. Adoptar las [láminas del taller](taller/atlas/) para el arte de los soldados. Mantener el pixel art de contorno oscuro, luces cálidas, siluetas distintas y equipamiento reconocible en vista lateral. La calidad de referencia se evalúa en el tamaño del combate y también con el personaje ampliado.

| Personaje | Identidad visual | Conjunto definitivo propuesto |
| --- | --- | --- |
| Voluntario | Pañuelo rojo, pelo castaño, vaqueros y acero azulado | Centinela con casco marfil, visor cian y capa roja |
| Exploradora | Coleta, pañuelo turquesa, rifle fino y verdes | Lince con capucha, monocular y capa de hojas |
| Brechador | Complexión ancha, barba blanca, escopeta y protecciones industriales | Muralla con visera ámbar, escudo y placas amarillas |

**Material de referencia.** El [taller independiente de Godot](taller/README.md) permite comparar seis conjuntos por personaje, alternar cinco accesorios sobre cada uniforme inicial y revisar los tres a la vez en el fondo de El Pinar. [Regiones y anclajes](taller/atlas.gd) y [Registro de B06](plan/historial.html#B06). Verificados el paquete extraído a 800 × 450 y la aplicación a 1280 × 720, con 15 vistas en cada tamaño. Hay 18 figuras y 15 piezas independientes. Los 96 montajes exportados son distintos y conservan la transparencia.

**Alcance.** Se valida la dirección visual. Las figuras son poses estáticas. Quedan por preparar las articulaciones, probar la posición de las manos y el cañón en cada disparo, recarga y caída, y comprobar legibilidad con una horda. Comparar las animaciones con estas láminas antes de sustituir al Voluntario en producción. La Exploradora y el Brechador permanecen fuera del reclutamiento. Los nombres de las evoluciones nuevas y sus reglas de clase siguen siendo propuestas. El taller no carga la partida ni altera el juego web.

## 20 de diciembre de 2026 · B06.7 · El pelotón en movimiento

**Decisión.** El jugador eligió el estilo del taller para la campaña. Se conserva la silueta de cada personaje y se reutilizan sus láminas como piezas articuladas. El Voluntario ya se ve en la carta, el árbol, Clases, el probador y la batalla. La Exploradora y el Brechador se pueden comparar en el [Registro de B06](plan/historial.html#B06). Sus tiempos de disparo, equipo y formas Lince y Muralla son ilustrativos. No definen precios, árbol ni estadísticas.

**Integración.** Las cuatro texturas de juego/arte/brigada proceden del taller de B06.6. recortes.gd define contornos y anclajes en coordenadas del atlas. poses.gd sitúa las articulaciones, la segunda mano, la recámara y la salida de cada arma. cuerpos.gd dibuja las piezas, el retroceso, el recambio, el golpe, la caída y la entrada del equipo. El frente toma el paso del combate y el intervalo del arma. La representación de la recarga no añade demora. Las mejoras visibles respetan el arma y las elecciones del intento. El cambio de ropa se anima al volver al frente. La demostración usa su propio reloj y se abre antes de leer perfiles.

**Verificado.** En Windows x64, seis pruebas del ejecutable y dos procesos sucesivos de la copia extraída del ZIP sin fallos. El recorrido de control pierde por zarpazo en el paso 2234. El reintento conserva el estado exacto al salir y cargar en el paso 2880, derrota a El Velocista y sella el aserradero en el 5067 con dos supervivientes y 64 PV. Coincide con B06.5.1. Comprobados la horda, el zoom, el duelo, las cartas, ambas formas, la posición de las manos y el cañón, los controles de reproducción y las capturas a 800 × 450 y 1280 × 720. La prueba de arte comprueba también los anclajes de los tres personajes. No se modifican la economía, el daño, el guardado ni el juego web.

El jugador ha aprobado las animaciones de los tres personajes. Se cierra B06 y se pasa a C01.

## 20 de diciembre de 2026 · C01 · Descubrir y reclutar

**Decisión e implementación.** Se recupera el premio del líder de la referencia web, el 10 % de 180 caminantes. Sellar el aserradero suma 18 monedas en cada victoria. Antes del cambio, la ruta de control terminaba con 154 monedas, seis por debajo del coste de la Exploradora. Ahora llega a 172, o 157 con una reparación. Con el Almacén, los cinco extra pueden cambiar esa decisión. No se modifican el combate ni los precios de El Pinar.

La primera liberación entrega un componente y dos méritos una vez. Los méritos quedan reservados para el pelotón, mientras la Veteranía de B06 permite seguir construyendo obras. El descanso mantiene el reloj detenido. **Descubrir** consume un componente y revela permanentemente el nombre y la figura de la Exploradora. **Reclutar** ocupa otro sitio, cuesta 160 monedas y añade una unidad a la reserva de la segunda ronda. Ni el primer clic ni un segundo clic sobre el mismo sitio reclutan. El resumen conserva el saldo al vencer y la ficha muestra el saldo actual. Repetir la expedición conserva el descubrimiento y los recursos permanentes. Las monedas y la unidad contratada corresponden al intento. En la demostración con --reclutas se repite la victoria entera para practicar sin guardado.

**Continuidad.** El formato 3 guarda el hito de partida y las decisiones del descanso. Al reconstruir solo admite acciones válidas, con saldo suficiente y en orden. Se comprueba el estado completo. La primera apertura de cada ranura -campana puede importar el perfil -niveles, que queda sin modificar. Las versiones antiguas carecen de historial de zonas. Una victoria guardada se reconoce como primera liberación y en los demás casos se espera al próximo sellado. Un error de escritura del archivo principal revierte la operación. Si solo falla la copia se avisa y se conserva la compra del principal.

**Pruebas.** [Registro de C01](plan/historial.html#C01). Se verificaron los seis recorridos del ejecutable, victoria y derrota, saldo insuficiente, doble clic con el ratón, reinicio, reaperturas sucesivas antes y después de contratar y dos procesos del ZIP extraído a 1280 × 720. Recorrido adicional a 800 × 450. Se cargó una partida de prueba creada con el ejecutable B06.7 en el paso 2880 y se verificó la migración de una victoria de formato 2. El juego web queda independiente.

**Límite.** La reserva queda guardada. La pose de tiro de la ficha es una previsualización. El segundo mapa y el gasto de méritos siguen pendientes de C03 y D03.

## 20 de diciembre de 2026 · C02 · Corredores en Las Eras

**Elección de diseño.** Tras la aprobación de C01, El Pinar conserva solo caminantes en la oleada. Las Eras presenta al Corredor a los 21,6 s en la muestra de la segunda ronda. Da tiempo a conocer el mapa y a pagar la Exploradora si se reservó el componente para descubrirla. Un grupo sin ella debe poder resistir. Antes del primer grupo mixto salen 36 caminantes. Luego entran cuatro grupos de 12 caminantes y 6 corredores. En total son 108 enemigos, 24 de ellos corredores.

**Implementado.** En el [Registro de C02](plan/historial.html#C02) se comparan dos Voluntarios con carabinas y los mismos dos con una Exploradora en altura. Comparten calendario, posiciones iniciales y resistencia de los tres tramos. Cada simulación usa proyectiles y enemigos independientes. El Corredor lleva chaqueta roja con reflectantes y dos flechas. Corre a velocidad 8 frente a 2 del caminante, tiene 24 PV y golpea por 5 cada 0,8 s al llegar. El rifle de la Exploradora causa 24 de daño cada 0,7 s. Busca corredores antes que caminantes y prioriza los que aún tienen más vida. A igualdad de vida elige el más alejado para dejar las primeras filas a las carabinas. La estela verde señala el disparo dirigido. La bala puede perderse si su blanco ya murió.

**Economía y comprobación.** Las 160 monedas se alcanzan en los pasos 0, 83, 460 y 857 con saldos iniciales de 172, 157, 142 y 127. En 24 semillas con 127 monedas, la compra se pudo pagar entre los pasos 854 y 857, al menos 7,31 s antes del primer corredor. El grupo sin Exploradora sobrevivió en las 24 y recibió de 12 a 14 golpes de corredor. Con la Exploradora y selección de blanco no recibió ninguno. Con el mismo rifle al objetivo más cercano recibió de 1 a 3. Total de 72 simulaciones. Verificados a 800 × 450 y 1280 × 720, seis pruebas del ejecutable, carga en un segundo proceso del ZIP, entrada desde el descanso y vuelta sin alterar la partida.

**Alcance.** La comparación usa dos grupos de referencia. El saldo del descanso se toma antes de contratar y el ensayo descuenta la unidad solo en su propia copia. El modo con 127 monedas presupone la clase descubierta y simula la compra al primer paso posible. No gasta componentes ni monedas de la campaña. El acceso desde el descanso requiere tener ya la Exploradora en reserva. La prueba directa permite comparar las dos opciones sin una partida. No hay líder, sellado, recompensas ni transición de zona en el ensayo. La inmunidad práctica a este grupo con el rifle es un resultado de la prueba. Antes de fijar la dificultad de toda la zona habrá que contrastar distintas habilidades, compañeros supervivientes y tiempo de reacción de jugadores reales.

## 20 de diciembre de 2026 · C03 · Aldeas

El jugador dio el visto bueno a la comparación de C02. El ensayo permanece aislado. La campaña ahora lleva los supervivientes de El Pinar al granero de Las Eras y a la mina de Valle Verde. En el descanso se elige si gastar un componente en descubrir a la Exploradora. Contratarla cuesta 160 monedas y sigue siendo posible durante ambas defensas. Las habilidades de tiro y los aumentos de salud del Voluntario no modifican el rifle ni la vida de la Exploradora.

**Reglas provisionales de viaje.** Los supervivientes recuperan su salud, los tramos se reconstruyen y hay tres reparaciones por defensa. Los puestos de los caídos quedan libres al viajar. Se conservan las monedas, los talentos y los puntos libres. Cada líder entrega 18 monedas. Cada primera liberación da un componente y dos méritos. La Veteranía mantiene el límite de diez y las obras afectan al siguiente intento. Las ganancias y el ritmo están sujetos a nuevas pruebas de economía. El nivel máximo del Voluntario aún puede alcanzarse en El Pinar.

**Defensas.** El Pinar conserva sus 180 caminantes. Las Eras tiene 198 infectados, incluidos 54 corredores, y El Gigante anuncia tres ataques. Valle Verde reúne 416 infectados, incluidos 100 corredores. Las marcas al 66 % y al 33 % de vida del Leñador separan Tala, Astillas y Furia. El segundo tramo del duelo encadena impactos separados por 16 pasos y en el último se reducen los avisos y aumenta el daño. Los dos nuevos líderes reservan vida para completar los ataques pendientes. Solo se sella un acceso si el líder ha caído y al menos un soldado sigue en pie. Terminar permite descansar en Piedralba. Su combate queda fuera de C03.

**Guardado y pruebas.** El formato 4 añade las decisiones de hasta dos defensas previas y el máximo de liberaciones al inicio. Reconstruye cada ronda y verifica el estado final antes de reanudar. Las versiones anteriores siguen su validación de origen. Se comprobaron la migración del descanso de C02, la compra durante la oleada, el rechazo de un salto de zona sin descanso, dos cargas por ataque seleccionado y una derrota forzada ante el jefe. La ruta de referencia con Botiquín y Exploradora termina con 38 PV, 662 monedas, dos componentes y seis méritos. La demostración directa sin Botiquín termina con 35 PV. Los accesos de prueba reproducen decisiones en memoria sin abrir el guardado. La ficha de [C03](plan/c03.html) muestra el resultado.

## Traslado entre equipos · 20 de diciembre de 2026

El repositorio contiene el juego, el taller, las pruebas y el tablero vigente. Mantener una sola rama de trabajo y usar una etiqueta para cada entrega recuperable. La guía web es una referencia de diseño. Su código y los prototipos quedan aparte. Los ejecutables y el motor de Windows se descargan desde [la entrega de C03](https://github.com/pablomartiniagency-sys/ZonaCero/releases/tag/restauracion-c03). Las partidas se quedan en cada equipo.

## Visibilidad en GitHub · 20 de diciembre de 2026

Por decisión del propietario, Zona Cero es público. El código, los recursos, el historial y las descargas de C03 están disponibles sin iniciar sesión. Los permisos de escritura se mantienen. La siguiente tarea en ese momento era C04.

## C04 a C06 · Cierre de Aldeas · 20 de diciembre de 2026

**Decisión de alcance.** Por indicación del propietario, completamos C antes de enseñar el juego juntos. C06 cubre el recorrido reproducible desde cero, la corrección de bloqueos técnicos y una versión jugable independiente. Nadie externo tiene que aprobar este hito. La conversación posterior puede orientar los ajustes. No hay observaciones nuevas de un jugador externo. La beta de F05 conserva su propósito.

**C04.** Al caer, se pierden las monedas de la expedición, las unidades y los talentos temporales. Cada derrota da tres méritos, un componente por ronda alcanzada y una Veteranía hasta el tope de diez. El premio de primera liberación se mantiene separado. Al reintentar, se recuperan los recursos permanentes, el descubrimiento de la Exploradora, la mejor marca de liberaciones, la reconstrucción, las obras y el depósito inicial. Un reinicio voluntario en combate no recompensa. El regreso ×12 se limita a las oleadas previas al punto de la última caída. V cambia el ritmo. Una oportunidad de reclutar, una brecha o un nivel nuevo devuelve el reloj a ×1 durante dos segundos. Se conservan todos los pasos de la simulación. Los duelos transcurren a ×1.

**C05.** Dos panoramas del material de Aldeas permiten comparar la cabaña y la torre de agua con su estado anterior. El primer sellado recupera la cabaña. El segundo completa la obra. El jugador decide cuándo recoger la pasiva. Adaptación del Taller del Pinar al árbol de puntos enteros de Godot, pendiente de equilibrado comercial. A partir del siguiente intento, cada umbral de XP acumulada del Voluntario se multiplica por 0,95 y se redondea hacia arriba. Los primeros umbrales cambian de 66 y 198 a 63 y 189. Es independiente del nodo Taller de las obras de Veteranía.

**Continuidad.** El formato 5 guarda los premios históricos por derrota al iniciar el intento, el punto de regreso, el freno y su modo, la preparación anterior al primer reclutamiento y si el Taller se recogió o ya estaba activo. El premio actual se deriva del parte. La pasiva pendiente no altera los combates que hay que reconstruir. Las versiones 1 a 4 comprueban su estado original antes de migrar. Una derrota abierta de C03 recibe el nuevo premio una vez. No se inventan derrotas antiguas ausentes del archivo.

**Pruebas.** Consulta la [ficha de C](plan/c06.html) y [el recorrido reproducible](juego/pruebas/expedicion.gd). Se verificaron la velocidad a 30, 60 y 120 Hz, una derrota migrada, la doble carga antes de reclutar, el rechazo de un saldo imposible, la contratación de la Exploradora, los tres sellados y la pasiva sin duplicar, incluso tras volver al combate. Pruebas a 800 × 450 y 1280 × 720 con perfiles de prueba. El ejecutable llamado Jugar Aldeas.exe selecciona la ranura prueba-externa-c06 y oculta los ensayos de portada. El paquete completo mantiene los accesos de demostración. La ruta de referencia con una derrota termina en Piedralba con 38 PV, 662 monedas, tres componentes y nueve méritos. Es una ruta automatizada, sin medición humana de dificultad.

## Publicación de C06 en GitHub · 20 de diciembre de 2026

Por indicación del propietario, la [versión de prueba de Aldeas](https://github.com/pablomartiniagency-sys/ZonaCero/releases/tag/restauracion-c06) es pública. Incluye los resultados automatizados, las capturas y dos ZIP para Windows x64. La etiqueta `restauracion-c06` identifica el código probado. El kit de Godot sigue en la entrega C03.

## D01 · Campo de tiro · 21 de diciembre de 2026

**Implementado.** [Pelotón de seis clases](plan/d01.html) en un ensayo separado de la expedición. Voluntario y Exploradora conservan sus siluetas. El Cazador usa el cuerpo del Brechador del taller con cartuchos y corredera. Soldado, Francotiradora y Comando tienen cabezas, chalecos y armas propias en el nuevo atlas de piezas, generado para el proyecto con el taller como referencia. Las extremidades aprovechan los anclajes ya probados. El arma guía las dos manos. Disparo, recarga, daño y caída se pueden inspeccionar a velocidad normal o a un cuarto.

**Funciones.** Pistola al blanco más cercano, rifle contra corredores, cinco postas repartidas entre blancos próximos, ráfagas de tres con cambio de objetivo, rifle de precisión que busca blindados e ignora su coraza, y granada dirigida al grupo más numeroso. Cada impacto se resuelve en su paso de llegada. El campo mantiene cinco blancos, registra daño efectivo y bajas, y reemplaza a los caídos. Los enemigos se detienen en la línea. No hay ataque a la base, premios ni compras. Las cifras de esta prueba son provisionales y no predicen el equilibrio de campaña.

**Separación y pruebas.** [Catálogo](juego/datos/clases.gd), [simulación a 60 pasos por segundo](juego/simulacion/galeria.gd), [actor](juego/vista/especialistas.gd) y [panel](juego/inicio/campo.gd). Las siete pruebas del ejecutable pasaron. Comprobados el ZIP a 800 × 450 y 1280 × 720, los mismos recuentos a 30, 60 y 120 Hz, el regreso a portada y la campaña. El acceso directo usa --campo y se abre en silencio sin acceder a partidas. El perfil independiente de Aldeas conserva la portada sin ensayos. La campaña mantiene Voluntario y Exploradora. La defensa con seis clases corresponde a D06.

**Valoración del 21 de diciembre.** El jugador distingue bien las seis clases y aprueba el estilo del campo de tiro. Conservar las siluetas y la lectura del disparo al diseñar las ramas de equipo. Esta valoración se refiere al aspecto visual. Los costes y el equilibrio de campaña siguen pendientes.

## D01.1 · El último puesto · 21 de diciembre de 2026

**Petición.** Revisar la colocación y el movimiento de muchos soldados a la vez antes de avanzar. [Prueba con 50 soldados y 300 zombis](plan/d01-1.html) desde Campo de tiro o con `--formacion`. Se retoma la escala del ensayo de Legión dentro del proyecto de producción.

**Implementado.** Diez filas de cinco defienden diez tramos. La retaguardia concentra precisión y explosivos. Las primeras posiciones dan espacio a las armas cortas. Alternar el desplazamiento lateral entre filas mantiene visibles las caras. En campaña, la atalaya es más alta y ancha. La escala y el orden de dibujo de los defensores dependen del puesto, incluso si se recluta a la Exploradora antes que al segundo Voluntario. Sin cambios en costes, tiempos ni partidas.

**Alcance del ensayo.** [Simulación](juego/simulacion/formacion.gd) independiente a 60 pasos por segundo. Cada combatiente tiene vida propia y cada tirador mantiene su cadencia, prioridad y cargador. El daño se resuelve al llegar el proyectil al objetivo seleccionado. Las trayectorias se representan visualmente, sin colisiones entre compañeros. Con Ver asedio aumentan vida y velocidad de la horda. Si un enemigo atraviesa la línea izquierda, termina la prueba. No sustituye a la regla de supervivencia y líder de campaña. Siguen pendientes el reclutamiento de las demás clases, el equilibrio de masas y la integración de D06.

**Dibujo.** A partir de los actores articulados de D01, [hoja.gd](pruebas/hoja.gd) genera 456 fotogramas para el plano general y otros 288 a mayor resolución para los soldados de cerca. Para regenerarlos, con el proyecto importado, usa `& '.\motor\Godot_v4.8-stable_win64_console.exe' --path juego --audio-driver Dummy --script ../pruebas/hoja.gd` y vuelve a importar. El generador comprueba el contorno de cada celda. Mantener las anclas de cañón y vaina alineadas con los fotogramas de retroceso.

**Comprobado.** Ocho pruebas de Windows, acceso desde la portada y regreso sin alterar la campaña, ZIP a 800 × 450 y 1280 × 720, pausa, cámara lenta, reinicio y ambos resultados a 30, 60 y 120 Hz. Defensa en el paso 787 con 50 supervivientes y 801 disparos. Brecha en el paso 1056 con 32 supervivientes, 15 zombis y 890 disparos.

**Rendimiento local.** Dos pasadas de 240 fotogramas por plano con el ejecutable de Windows, Vulkan y Radeon RX 6800 XT, en ventana fuera de pantalla a 1920 × 1080. Argumentos `--resolution 1920x1080 --disable-vsync --audio-driver Dummy -- --formacion --rendimiento-formacion`. Repite la apertura hasta el paso 96, a un paso por cuadro. General 309–327 FPS, Soldados 488–493 FPS y Barricada 406–411 FPS. El plano Soldados con articulaciones en directo daba 22–23 FPS. Los acercamientos dibujan solo las figuras dentro del encuadre y su margen. Son medidas breves del coste de dibujo y simulación en este equipo. Queda por medir una campaña larga en equipos modestos.

## D01.2 · Los personajes en combate · 21 de diciembre de 2026

**Criterio.** El jugador pide otro pulido dentro del juego. Comprobar la lectura de las figuras al tamaño de la batalla y en movimiento. El [comparador](plan/d01-2.html) muestra los pasos 92 y 155 en ambas versiones. Incluye una captura de la campaña en el segundo 51.

**En Aldeas.** Al entrar el segundo Voluntario, el primero baja la rodilla en 0,34 segundos y deja libre la línea de tiro del compañero. El gesto se aplica también con la armadura de Centinela. La mano, el cargador y las salidas de bala y casquillo siguen la postura. Los caminantes tienen variaciones de tono y se separan en la parte central del recorrido. La dispersión adicional desaparece antes del contacto. Solo afecta a la proyección visual, incluidos los blancos, los impactos y las caídas.

**En el ensayo.** Se han reforzado las caras, las telas, los distintivos de las mangas, las ópticas y los cartuchos. Los blindados llevan casco, visera y placas. Un filtro sobre los sprites suaviza el parpadeo al reducirlos y recorta la silueta con luz cálida y fría. Los diez puestos delanteros y cuatro puestos de precisión usan la postura baja. El generador de D01.1 añade una cuarta hoja de 144 poses de rodilla para Voluntario, Cazador y Francotiradora. Las cuatro hojas suman 888 fotogramas, incluidas las repeticiones a otra resolución. El acceso **Ver soldados.cmd** usa `--formacion --detalle` y abre la cámara de soldados. No se han cambiado la simulación, los desbloqueos, las compras ni el guardado.

**Verificación.** Sin recortes en las celdas. Se comprueban las posiciones de las caras, la rodilla fija durante el retroceso, el agarre y la salida de los proyectiles. Ocho pruebas del ejecutable sin fallos y ZIP verificado a 800 × 450 y 1280 × 720. Defensa y asedio conservan los mismos desenlaces y disparos de D01.1 a 30, 60 y 120 Hz. El comparador carga las cinco imágenes y los dos controles de comparación funcionan a ambas anchuras.

**Coste visual.** Cuatro pasadas locales de 240 cuadros por plano con los parámetros de D01.1, RX 6800 XT y 1080p sin sincronización vertical. General 149–175 FPS, Soldados 180–211 y Barricada 236–268. Las dos primeras coincidieron con las pruebas del ZIP. El coste de los contornos y el filtrado reduce el margen frente a D01.1. Falta medir en hardware más modesto. Estas cifras corresponden al ensayo de apertura.

## D01.3 · Compañeros · 21 de diciembre de 2026

El jugador pide distinguir a compañeros de una misma clase incluso durante la batalla, con gestos en las pausas y recargas a cubierto. La [galería](plan/d01-3.html) permite comparar las seis clases en guardia y recarga, la formación y El Pinar.

**Identidad en combate.** Los 50 puestos de El último puesto tienen nombre, perfil y variaciones de talla y tejido. Se conserva el arma y el color de clase. Las dos láminas transparentes de perfiles generadas para Zona Cero, `rostros.png` y `refuerzos.png`, se montan sobre el cuello animado. El ordinal de clase se asigna por fila fija en el ensayo y por orden de reclutamiento en campaña, contando también a los caídos. Así la cara no cambia al perder un compañero o continuar la partida. La campaña sigue con Leo y Bruno como Voluntarios y Vera como Exploradora. Centinela cubre el rostro y distingue el casco por color y marca. Al ampliar la plantilla, revisar los límites de las tablas en `identidad.gd`.

**Animación.** En los descansos los defensores miran al frente, acercan la mano al oído o revisan el arma, a destiempo. En campaña el movimiento reducido omite esos gestos. Con Puntal, el tirador del primer tramo repliega el cuerpo al recargar detrás de los sacos, que acusan el daño y desaparecen al romperse el tramo. En el ensayo la primera línea ya tiene cobertura. Se mantienen los tiempos, el daño, las compras y el guardado.

**Prueba.** Abrir Ver escuadra.cmd en el ZIP o usar V en la batalla. La plantilla completa se anima con un reloj independiente mientras la simulación espera. Cambiar de clase con 1–6 y de postura con Espacio. V devuelve el mismo encuadre. Las ocho pruebas del ejecutable pasaron. Comprobados 50 recortes diferentes, anclajes, pausa y vuelta, reanudación de campaña y aparición de los sacos. Formación y Aldeas se probaron a 800 × 450 y 1280 × 720 con datos aislados. La defensa termina en el paso 787 con 801 disparos y el asedio en el 1056 con 890, iguales a 30, 60 y 120 Hz.

**Rendimiento.** Dos pasadas de apertura de 240 cuadros por plano con los 350 actores vivos, a 1080p sin sincronización vertical en RX 6800 XT. Medias de 101 y 150 FPS en General, 139 y 176 en Soldados y 208 y 222 en Barricada. Había otras versiones abiertas. La variabilidad aconseja repetir la medición en un equipo menos potente y sin otras instancias activas.

## Revisión de D01 · El primer recluta · 21 de diciembre de 2026

**Criterio del jugador.** La prioridad es que cada soldado se vea bien desde el momento de reclutarlo, incluso si es el único en pantalla. Revisar la lectura del rostro, la silueta, las manos, el arma y el equipo durante una partida normal y con zoom. Conservar las variantes existentes como recurso secundario. La cantidad de perfiles y los nombres no son criterios de calidad para la 1.0.

**Aplicado en el código tras D01.3.** El primer Voluntario usa el perfil de su carta. En El Pinar se atenúa el fondo detrás de cada defensor y el destello ilumina el arma, los guantes y el rostro. El Centinela cubre ambos antebrazos. Los sacos dejan espacio a la mano de apoyo. Las texturas de los modelos articulados cuentan con versiones reducidas para suavizar el parpadeo al moverse. La formación conserva su propio filtro y tiene variaciones de uniforme más discretas.

**Prueba.** Ejecutar `& '.\Zona Cero.cmd' --primera-linea` desde la raíz con Godot instalado. Abre la campaña de El Pinar desde el reclutamiento, en silencio y sin abrir un archivo de partida. Reclutar y alternar Z. [Primer Voluntario en el segundo 9](plan/primer-recluta.png). Se verificaron el primer reclutamiento aislado y los recorridos de arte, Aldeas, clases y formación a 800 × 450 y 1280 × 720. El ZIP de D01.3 corresponde a la entrega anterior.

## Revisión de D01 · Una sola línea de defensa · 21 de diciembre de 2026

**Criterio.** El jugador vio un montón aislado delante del tirador y una pérdida de detalle al acercar la cámara. Tratar la defensa con el mismo cuidado que las figuras. Cada mejora debe poder localizarse en el tramo al que afecta.

**Aplicado.** Se ha retirado la columna de sacos que se dibujaba a los pies del primer soldado. Ahora Puesto dibuja los tres tramos con una misma lámina transparente generada para Zona Cero. Los módulos comparten los bordes en perspectiva. Al comprar Puntal, el acero y los sacos se integran en cada tramo que sigue en pie. El tirador conserva el gesto de recarga y el arma queda libre. [Defensa de madera](plan/pinar-madera.png) · [Puntal en primer plano](plan/pinar-puntal.png).

**Daños.** Al primer daño se muestra la barra. Hasta el 65 % inclusive se ven astillas o chapa doblada. Al llegar al 30 % queda la base de madera y con cero queda una brecha. La base sigue anclada al suelo al cambiar de estado. Los golpes levantan astillas o chispas según el material. La opción de movimiento reducido desactiva esos efectos en la campaña. El ensayo 50 contra 300 y las recargas de Compañeros usan el mismo dibujo. Los datos del combate y las posiciones lógicas de contacto se mantienen.

**Pruebas.** Se comprobó el daño por tramo, la recarga de la partida antes de Puntal, la compra y el cambio de aspecto. Aldeas, animación y formación pasaron a 800 × 450 y 1280 × 720 y la prueba de barricada conservó los resultados. Para verlo desde la rama, iniciar `& '.\Zona Cero.cmd' --primera-linea`, reclutar y aprender Vigor, Chaleco y Puntal. Pulsar Z para acercar la cámara. El ZIP de D01.3 sigue siendo anterior a estas revisiones.

## Revisión de D01 · Una sesión con el Voluntario · 21 de diciembre de 2026

**Decisión.** Pulir El Pinar desde la primera contratación. El jugador debe poder ver quién dispara, qué le protege y qué ganó con su última decisión. La variedad de rostros y la revisión de sus tonos de piel quedan para la pasada final. Se mantienen los retratos actuales y el reclutamiento normal.

**Aplicado.** El primer Voluntario apoya la rodilla desde que llega. La madera tapa la pierna adelantada, deja libre la boca del arma y permite bajar el cuerpo durante la recarga. Al perder el primer tramo deja de hacer el gesto de protección. El refuerzo y Puntal conservan el sitio del tirador. Se retiró el banderín que se cruzaba con el personaje y se integraron las barras de daño en las traviesas.

**Decisiones durante el combate.** La franja inferior explica la XP y avisa al poder elegir mejoras sin abrir el menú automáticamente. Cada primera ruta señala una meta. La ficha y el combate expresan la cadencia en disparos por segundo. Al gastar el último punto se confirma brevemente el efecto si no hay avisos prioritarios. La carta de reparación usa el dibujo del muro y anticipa los PV recuperables de los tramos aún en pie. Se mantienen los precios, el daño y los tiempos de la simulación.

**Cómo probarlo.** Lanzar `& '.\Zona Cero.cmd' --primera-linea` y contratar un Voluntario. Sin comprar el segundo, comparar [Apoyo y Pulso firme](plan/pinar-madera.png) con [guardar los puntos hasta el primer contacto](plan/pinar-contacto.png). En ese segundo intento, al segundo 25 el tramo 03 tiene 12 de 14 PV. Reparar devuelve 2 PV por 15 monedas. El menú de Habilidades pausa la acción. Con Z se comprueba la postura en detalle.

**Verificación.** La prueba automatizada de Aldeas recorre la derrota, el reintento, la carga, las tres zonas y sus líderes. Incluye la cobertura en solitario, el aviso de nivel, la primera mejora, la reparación y la posición tras reforzar. La prueba humana de esta revisión sigue pendiente. El ZIP de D01.3 es anterior a estos cambios.

## D01 · Revisión 02 · Combate del Voluntario · 21 de diciembre de 2026

**Criterio.** El jugador tiene que distinguir la pistola de la Carabina, seguir la bala y distinguir una herida de una baja sin abrir las estadísticas. Se mantiene la defensa automática y se pospone la variedad de rostros.

**Aplicado en el frente.** La muñeca sube con la pistola. La Carabina carga el retroceso en el hombro. El cierre, el fogonazo, el humo y la vaina acompañan el disparo. En el sexto tiro, la mano de apoyo busca el repuesto en el cinturón y lo encaja con la rodilla fija. La recarga sigue siendo una animación dentro del intervalo de tiro. Cada proyectil conserva su salida y, cuando atraviesa un enemigo, el nuevo tramo empieza en el impacto anterior. Las balas, el daño, las compras y el guardado siguen bajo control de la misma simulación.

**Reacción.** El pecho acusa el impacto antes que la cabeza y los brazos. Los heridos flexionan las piernas al recuperar la postura. Los abatidos pierden el apoyo y caen con variaciones en los brazos y el desplazamiento. La barra deja una marca breve de la vida perdida. Con movimiento reducido se omiten el humo, las vainas y los fragmentos y se suaviza la sacudida. Se mantiene el audio anterior. La formación de 50 contra 300 conserva sus hojas de animación.

**Prueba reproducible.** [Vídeo del combate](plan/combate-voluntario.mp4) con dos tramos a media velocidad, grabado en Godot. La prueba [combate.gd](pruebas/combate.gd) recluta una unidad, deja que la horda alcance el muro y compra Apoyo, Pulso firme, Enfoque y Carabina en el paso 1654. No añade monedas ni puntos. En 2020 pasos se registraron 53 disparos, 31 bajas y 11 impactos sobre un segundo enemigo. Comprueba también el cierre de la recarga, el apoyo de la rodilla y la pausa durante una perforación. Está incluida en `& '.\Zona Cero.cmd' --comprobar`. Para jugar sin guardado ni sonido, usar `& '.\Zona Cero.cmd' --primera-linea`. Pulsar Z para acercar la cámara.

**Verificado.** El lanzador completó la batería sin interfaz. Se probaron la campaña de Aldeas, las animaciones y la formación a 800 × 450 y 1280 × 720 con audio desactivado. La prueba del Voluntario dio el mismo número de disparos, bajas y perforaciones al grabar y sin interfaz.

**Pendiente.** Valorar con el jugador si el cambio de arma y el resultado de cada impacto se entienden a velocidad normal. La revisión 03 sobre evolución visual del equipo sigue como propuesta. El ZIP de D01.3 es anterior a estas revisiones.

## D01 · Revisión 02.1 · Spritesheets de pixel art en El Pinar · 21 de diciembre de 2026

**Decisión.** Sustituir en el frente de campaña el dibujo de recortables rotados y el torso procedural (`_pecho`) por hojas de fotogramas completas en pixel art nítido (`TEXTURE_FILTER_NEAREST`), manteniendo exactamente la calidad y estilo de las láminas aprobadas ([voluntario.png](juego/arte/brigada/voluntario.png), [zombis.png](juego/arte/zombis.png) y [caidas.png](juego/arte/caidas.png)).

**Aplicado.** Generado el atlas transparente [voluntario_rodilla.png](juego/arte/brigada/voluntario_rodilla.png) (`1792 × 896`, 4 × 2 celdas de `448 × 448` con rodillas y botas alineadas): fila superior con pistola (guardia, retroceso, recarga cogiendo cargador y encajándolo) y fila inferior con Carabina. [cuadros.gd](juego/vista/cuadros.gd) y [frente.gd](juego/vista/frente.gd) renderizan al primer Voluntario desde ese atlas con bocas de cañón y casquillos anclados a cada fotograma, al refuerzo/Centinela y Exploradora desde sus sprites completos de brigada, y a los caminantes con los cuatro modelos completos de `zombis.png` y sus reacciones de impacto y caídas en cuatro fotogramas desde `caidas.png`. Sin cambios en simulación, economía ni guardado.

**Verificado y pendiente.** Superadas con 0 fallos las pruebas headless de inicio, determinismo, barricada, inversión, minuto, duelo, paneles, combate (`Prueba R02 · 0 fallos`), arte (`Prueba B05 · 0 fallos`), seis clases (`Prueba D01 · 0 fallos`) y formación (`Prueba D01.3 · 0 fallos`), más `--prueba-arte` renderizada a `800 × 450` y `1280 × 720`. Aprobado visualmente por el jugador el 21 de diciembre de 2026.

## D01 · Revisión 02.2 · Sistema anatómico y desmembramiento de zombis · 21 de diciembre de 2026

**Decisión.** Implantar daño localizado y desmembramiento adulto sobre los caminantes de campaña manteniendo la calidad de pixel art nítido (`TEXTURE_FILTER_NEAREST`), sin alterar la economía, el equilibrio de las oleadas ni el juego web.

**Simulación (`anatomia.gd`, `partida.gd`, `continuidad.gd`).** Cada caminante regular de campaña lleva máscara de partes amputadas (`faltan`: `BRAZO_I`, `BRAZO_D`, `PIERNA_I`, `PIERNA_D`, `CABEZA`) y heridas (`heridas`, incluyendo `TORSO`). Un impacto inicial por debajo del umbral hiere la extremidad y el siguiente disparo sobre ella la separa. Perder una pierna reduce la velocidad al 54 % (`76 %` herida); perder ambas piernas deja al zombi arrastrándose al 32 % (`19 %` si además pierde un brazo). Perder brazos reduce el daño al muro (`base - 1` con un brazo, `base >> 1` sin brazos). La muerte ocurre solo por disparo a la cabeza o al perder las cuatro extremidades. Los patrones deterministas (`PATRONES`) se incluyen en la huella de reglas de `continuidad.gd`.

**Arte y presentación (`juego/arte/zombis/`, `cuadros.gd`, `frente.gd`, `fuego.gd`).** Generadas seis hojas transparentes en pixel art para los cuatro modelos de caminante (`sin_brazo.png`, `sin_brazos.png`, `una_pierna.png`, `arrastre.png`, `decapitado.png` y `restos.png`). `cuadros.gd` elige la hoja y cadencia según el estado anatómico (cojeo con cabeceo, arrastre pegado al suelo con rastro de sangre, colapso decapitado con sangre arterial y marcas oscuras de herida). `frente.gd` baja el punto de mira y la barra de vida cuando un zombi se arrastra, localiza cada impacto a la altura real de la parte alcanzada y lanza restos amputados con parábola y rebote (desactivados con movimiento reducido).

**Verificado.** Superadas con 0 fallos 15 comprobaciones locales: [anatomia.gd](pruebas/anatomia.gd) (herida → amputación en 2.º tiro, velocidades exactas, daño reducido, reglas de muerte y determinismo a 30/60/120 Hz con 34 decapitaciones, 18 amputaciones de extremidad, 11 cojeos y 5 arrastres en El Pinar), `inicio`, `determinismo`, `barricada`, `inversion`, `minuto`, `duelo`, `--prueba-paneles`, `combate.gd -- --primera-linea` (`Prueba R02 · 0 fallos`), `--prueba-arte` (headless, `800 × 450` y `1280 × 720`), `--prueba-clases`, `--prueba-formacion`, `rutas.gd` y `node plan/generar.cjs --comprobar`. Revisadas visualmente todas las hojas generadas y capturas reales del frente a `1280 × 720` y `800 × 450`.

**Pendiente.** Validación visual en juego por el jugador (`& '.\Zona Cero.cmd' --primera-linea`, pulsar `Z` para zoom), ejecución local de la batería completa con guardado en `%APPDATA%` (`& '.\Zona Cero.cmd' --comprobar`) y decidir commit/entrega cuando dé el visto bueno. Los corredores, los líderes y la formación 50 contra 300 conservan su comportamiento actual.

## D01 · Revisión 02.3 · Campo de batalla 2.5D y barricada en profundidad · 21 de diciembre de 2026

**Decisión del jugador.** Reordenar la perspectiva del campo de batalla en **El Pinar** (como base para replicar después en **Las Eras** y **Valle Verde**) para que los tramos `01 / 02 / 03` bloqueen el camino en profundidad en vez de quedar en fila hacia la derecha y cruzarse con los zombis, ampliando el suelo con proporciones creíbles respecto a la cabaña, la camioneta y el aserradero y manteniendo todo en pixel art nítido (`TEXTURE_FILTER_NEAREST`).

**Aplicado (solo presentación; cero cambios en simulación, economía ni guardado).**
- [atardecer.gdshader](juego/inicio/atardecer.gdshader): horizonte elevado (`altura = 576`) para ampliar el camino de batalla a ~200 px de profundidad útil; textura orgánica de tierra y gravilla pixel art (sin patrón de cuadrícula), arcén cálido en el borde superior y sutiles rodadas convergiendo hacia el acceso; farol de la cabaña reajustado.
- [aserradero.gd](juego/vista/aserradero.gd), [velocista.gd](juego/vista/velocista.gd) y [frente.gd](juego/vista/frente.gd): filtrado `TEXTURE_FILTER_NEAREST` en accesos y jefes; en **El Pinar** el aserradero lateral 3/4 en doble capa ([aserradero_lateral_fondo.png](juego/arte/aserradero_lateral_fondo.png) y [aserradero_lateral_frente.png](juego/arte/aserradero_lateral_frente.png)) queda fuera de pantalla al inicio de la oleada (`LATERAL_RECT.x = 1780`) para dar máxima amplitud al camino abierto; al despertar el jefe (`El Velocista`), la cámara hace un paneo hacia la derecha que revela por primera vez el aserradero con el cartel del minijefe fijo en pantalla (`global_transform.affine_inverse()`) y al líder saltando desde el umbral; durante el duelo la cámara se abre para encuadrar defensores + barricada + aserradero lateral a la derecha, y al vencer (`Sello.INICIO`) pasa a la vista frontal ([accesos.png](juego/arte/accesos.png)) donde baja y bloquea la persiana metálica. Marco del granero de Las Eras y vías de Valle Verde referenciados a `PUERTA`, atalaya reubicada y encuadre de zoom `Z` recalibrado.
- [puesto.gd](juego/partida/puesto.gd), [frente.gd](juego/vista/frente.gd) y [cuadros.gd](juego/vista/cuadros.gd): barricada en diagonal 2.5D real (`01` fondo → `02` centro → `03` primer plano) con filtrado `TEXTURE_FILTER_NEAREST`, sombras ancladas al suelo y números `01 / 02 / 03` legibles en cada tramo. Ordenación unificada por profundidad Y en `_personajes()` intercalando barricadas, defensores, zombis, caídos y restos amputados; proyección por tramos `_pie(z)` para que cada carril contacte exactamente con la cara delantera de su tramo; escala de defensores (`ESCALA_R = 0.54`, `ESCALA_PIE = 0.48`) y caminantes (`146 + tramo * 16`) equilibrada con la arquitectura de fondo.

**Verificado y pendiente.** Superadas con 0 fallos las 14 comprobaciones locales (`inicio`, `determinismo`, `barricada`, `inversion`, `minuto`, `duelo`, `anatomia`, `--prueba-paneles`, `combate.gd -- --primera-linea`, `--prueba-arte` headless / `800 × 450` / `1280 × 720`, `--prueba-clases`, `--prueba-formacion`) y `node plan/generar.cjs --comprobar`. Revisadas visualmente capturas reales en plano general, contacto simultáneo en los 3 carriles y zoom `Z` a `1280 × 720` y `800 × 450`. Pendiente: aprobación visual del jugador en `--primera-linea` y comprobación dedicada de **Las Eras** y **Valle Verde** (incluidos duelos y atalaya de la Exploradora) para ajustar cualquier detalle específico de esos dos mapas antes de hacer commit.

## D01 · Revisión 02.4 · Mejora visual de zombis y sistema de sangre · 21 de diciembre de 2026

**Decisión del jugador.** Mejorar la presencia y contraste de los zombis en combate y añadir un sistema de sangre maduro en pixel art acorde al tono adulto del juego.

**Aplicado (solo presentación; cero cambios en simulación, economía ni guardado).**
- [sangre.gd](juego/vista/sangre.gd), [fuego.gd](juego/vista/fuego.gd) y [puesto.gd](juego/partida/puesto.gd): módulo determinista de sangre y gore en pixel art ("Masacre zombi") con memoria acotada (`240` manchas, `60` charcos, `56` chorros, `64` trozos/esquirlas, `16` fuentes arteriales):
  - Salpicaduras balísticas direccionales en cada impacto, niebla carmesí, **fuentes arteriales pulsantes** brotando en tres pulsos desde el cuello al decapitar, y **trozos de carne y esquirlas de hueso (gibs)** con contorno oscuro y rebote en tierra; retiradas las líneas vectoriales rojas de `fuego.gd` sobre caminantes para mantener coherencia pixel art.
  - Charcos crecientes bajo cadáveres compuestos por lóbulos irregulares absorbidos en la tierra (sin bandas horizontales) con ligero brillo húmedo inicial, salpicadura baja al estrellarse el cadáver en el suelo (`golpe_suelo`) y permanencia en el camino tras desvanecerse el cuerpo.
  - Rastro continuo de sangre arrastrada tras zombis sin piernas, goteo en cojos/heridos, doble bote de cabezas/extremidades amputadas con manchas al rebotar y salpicaduras acumulables sobre la cara delantera de la barricada cuando hay fuego a quemarropa.
  - Respeto estricto al modo de movimiento reducido (`reducido`), omitiendo chorros, fuentes, gibs y goteos dinámicos.
- [cuadros.gd](juego/vista/cuadros.gd), [frente.gd](juego/vista/frente.gd), [aserradero.gd](juego/vista/aserradero.gd) y hojas en `juego/arte/zombis/`:
  - **Coreografías de muerte variadas:** latigazo y tambaleo con fuente arterial y rebote al caer en decapitaciones; empujón violento con vuelo corto e inclinación al caer por Carabina; desplome dramático de rodillas en variante de horda; sacudida final y aplastamiento en arrastre; permanencia extendida de cadáveres apilados (`4,2 s`, hasta `24` simultáneos) y micro-golpe sutil de cámara (`0,26`) en remates a la cabeza.
  - Escurrimientos orgánicos de sangre sobre la ropa y piel bajo cada muñón, jirones irregulares en la cintura rasgada de `arrastre.png` y suavizado del borde del cuello en `decapitado.png`.
  - Paleta de iluminación cálida más limpia para los caminantes, sombras de contacto más ceñidas al suelo, barra de vida centrada sobre zombis arrastrándose, destello carmesí cálido en impactos, inclinación al atacar la barricada, sacudida de retroceso, caída progresiva al perder ambas piernas (`derribo`) y rayos del despertar del jefe acotados al umbral del aserradero.
- [Zona Cero.cmd](Zona%20Cero.cmd) y [exportar.ps1](exportar.ps1): añadida `pruebas/anatomia.gd` a `--comprobar` y preparada la siguiente carpeta de exportación `exportaciones/Zona-Cero-D01-4-Windows-x64` (conservando `Zona-Cero-D01-3-Windows-x64`) con acceso directo silencioso `Probar primera linea.cmd`.

**Verificado y pendiente.** Superadas con 0 fallos las 14 comprobaciones locales y `node plan/generar.cjs --comprobar`, más inspección visual directa en combate real, revelación del jefe, zoom `Z` (`1280 × 720`) y resolución mínima (`800 × 450`). Pendiente: ejecutar en local `& '.\Zona Cero.cmd' --comprobar` y `.\exportar.ps1` para generar y verificar el paquete portable `Zona-Cero-D01-4-Windows-x64` (con pruebas de guardado en `user://`), valoración del jugador y replicar los accesos laterales a **Las Eras** y **Valle Verde**.

## D02 · Equipo y especializaciones · 21 de diciembre de 2026

**Implementado.** [Catálogo de Equipo y habilidades](juego/datos/equipo.gd) y [simulación de armamento](juego/simulacion/armamento.gd) para las seis clases (`Voluntario / Centinela`, `Exploradora / Lince`, `Cazador / Muralla`, `Soldado / Bastión`, `Francotiradora / Halcón` y `Comando / Titán`). Cada clase dispone de núcleo, tres ramas de atributos, nodo de habilidad que desbloquea el arma avanzada, aspecto definitivo propio, siete piezas de Equipo con requisitos diferenciados por clase (suma exacta de `+350 %` de daño; trío inicial del Voluntario a `3 + 3 + 2 = 8` monedas) y combinación gratuita de dos piezas (rombos). Completar las siete piezas desbloquea **Ráfaga**, **Perforante** y **Napalm** (4 nodos cada una, remate con requisito doble), con cambio gratuito que conserva todas las inversiones y aplica exclusivamente la rama activa.

**Proyectiles en vuelo e interfaz.** [galeria.gd](juego/simulacion/galeria.gd) congela el perfil de cada disparo dentro del proyectil al crearlo, de modo que cambiar de especialización en pleno vuelo jamás altera los disparos ya lanzados. [campo.gd](juego/inicio/campo.gd) incorpora el panel interactivo de Equipo y Especialidades (tecla `E` o botón en la barra de combate, pausando el combate y restaurando el estado previo al cerrar) y colorea estelas y quemaduras según cada proyectil.

**Verificado.** [pruebas/d02_equipo.gd](pruebas/d02_equipo.gd) supera con 0 fallos el catálogo de 6 clases, `+350 %`, requisitos propios, armas por habilidades, aspectos definitivos, las 6 combinaciones, cambio gratuito entre ramas, proyectil Napalm en vuelo tras cambiar a Perforante, determinismo a `30 / 60 / 120 Hz` (`[300, 281, 33, 11, 11, 1, 6]`) y guardado/carga con rechazo de datos inválidos. Incluido en `& '.\Zona Cero.cmd' --comprobar`. Verificado `--prueba-clases` sin regresiones (`0 fallos`). [Registro de D02](plan/hito-04.html#D02).

## D03 · Veteranía y tecnología · 21 de diciembre de 2026

**Implementado.** [veterania.gd](juego/datos/veterania.gd) traslada las **72 mejoras permanentes de Veteranía** (6 clases × 3 ramas × 4 niveles ordenados por `1, 2, 2, 3` méritos con descubrimiento por ronda). [tecnologia.gd](juego/datos/tecnologia.gd) traslada las **43 mejoras del árbol de Componentes**: `Base` (`12` niveles de rango + `7` proyectos originales) y las cuatro ramas especializadas (*Sanidad*, *Balística*, *Logística* y *Tácticas*, `6` nodos y `10` componentes cada una, abiertas por zona liberada sin exigir completar Base) con sus **4 doctrinas** (*Evacuación*, *Caza mayor*, *Recuperación* y *Fuego en línea*). [maestria.gd](juego/simulacion/maestria.gd) integra también el árbol de 6 obras de [base.gd](juego/datos/base.gd), deriva méritos y componentes desde eventos únicos idempotentes, equipa automáticamente la primera doctrina, guarda las demás en reserva con cambio gratuito, aplica los efectos de Veteranía una sola vez por clase desplegada y calcula los puntos de rango (`medallas regionales + niveles de Base`).

**Verificado.** [pruebas/d03_progresion.gd](pruebas/d03_progresion.gd) comprueba con 0 fallos los recuentos exactos (`72` Veteranía, `43` Tecnología, `19` Base, `10` componentes por rama), bloqueo por ronda, aplicación única por clase, las 4 doctrinas y su ronda mínima, obras de Base, puntos de rango, dos cargas consecutivas sin duplicar premios y rechazo de guardados corruptos. Incluido en `& '.\Zona Cero.cmd' --comprobar`. [Registro de D03](plan/hito-04.html#D03).

## D04 · Automatizar y ocultar lo desconocido · 21 de diciembre de 2026

**Implementado.** [descubrimiento.gd](juego/simulacion/descubrimiento.gd) aplica el desbloqueo secuencial estricto (`Voluntario` inicial y las 5 clases siguientes por `1, 2, 3, 4, 5` componentes con rondas mínimas `1, 2, 4, 6, 8`), protección de doble clic tras descubrir para no gastar monedas accidentalmente y vistas filtradas que ocultan toda identidad desconocida en barra de reclutamiento, Clases, Habilidades (incluyendo Veteranía futura por ronda), Análisis, Tienda y vistas previas. [automatizacion.gd](juego/simulacion/automatizacion.gd) gestiona auto-reclutamiento y cola de encargos de Equipo/Especialidad gastando **únicamente monedas**, respetando pausas manuales y paneles abiertos (Clases / Habilidades / Estadísticas), evitando compras con saldo insuficiente y cancelando encargos sin cobrar al cambiar de rama sin perder compras ya pagadas.

**Verificado.** [pruebas/d04_auto.gd](pruebas/d04_auto.gd) confirma con 0 fallos que componentes, méritos, obras de Base, habilidades de XP y descubrimientos permanecen intactos ante la automatización, además de validar pausas, doble clic, cambio de rama, ocultación en las seis vistas y persistencia con rechazo de saltos de orden. Incluido en `& '.\Zona Cero.cmd' --comprobar`. [Registro de D04](plan/hito-04.html#D04).

## D05 · Simular el tiempo ausente · 21 de diciembre de 2026

**Implementado.** [ausente.gd](juego/simulacion/ausente.gd) simula el tiempo transcurrido fuera de sesión ejecutando exactamente el mismo paso entero de 60 Hz sobre `Reloj` y [partida.gd](juego/simulacion/partida.gd) (donde se añade el modo `tranquilo`, que evita todo daño a barricadas y defensores sin alterar el comportamiento normal por defecto). Respeta pausa manual, paneles abiertos (Clases / Habilidades / Estadísticas) y el descanso entre rondas (deteniéndose por defecto al entrar en descanso, o avanzando entre zonas si el jugador activa `omitir_descanso`), y drena eventos visuales cada 600 pasos para acotar memoria en ausencias largas.

**Diferencias y coste del cálculo prolongado.** Al usar el mismo reloj discreto de 60 Hz no existe deriva numérica respecto a una partida activa ni frente a la recuperación ×12 (0 diferencias en semilla `19026`). En el PC de referencia, [pruebas/d05_ausente.gd](pruebas/d05_ausente.gd) registró `176,3 ms` para `10 min` (`36 000` pasos), `1 059,3 ms` para `1 h` (`216 000` pasos) y `4 367,9 ms` para `4 h` (`864 000` pasos); una expedición completa de 3 zonas en Aldeas con un Voluntario sin mejoras en modo tranquilo tardó `23,2 s` de CPU. Para ausencias largas (> 1 h) en interfaz de campaña se recomienda trocear el bloque entre fotogramas y mantener el tope por defecto de `4 h`. Incluido en `& '.\Zona Cero.cmd' --comprobar`. [Registro de D05](plan/hito-04.html#D05).

## D06 · Evolucionar de Refugio a Mando · 21 de diciembre de 2026

**Implementado.** [mando.gd](juego/datos/mando.gd) define las cuatro eras de fortificación e interfaz según lugares reconstruidos (`0–4` *Refugio*, `5–10` *Puesto avanzado*, `11–16` *Operaciones*, `17–24` *Mando*) y los ocho rangos del jugador (*Recluta* a *General*, calculados con `medallas regionales + niveles de Base`, explicando el siguiente ascenso). [defensa_mando.gd](juego/simulacion/defensa_mando.gd) y la escena jugable [inicio/mando.gd](juego/inicio/mando.gd) demuestran a las **seis clases defendiendo juntas** tres tramos de barricada, separando explícitamente el **nivel construido** (madera/sacos → chapa/alambre → hormigón/cian → búnker/oro) del **daño actual** (`intacto`, `desgastado`, `critico`, `brecha`) de modo que una fortificación de Mando dañada conserva su arquitectura blindada incluso tras guardar y cargar dos veces. Acceso directo silencioso sin perfil: `& '.\Zona Cero.cmd' --mando` (`1–4` cambia era y rango, `D` simula daño, `F` repara, `Espacio` pausa, `R` reinicia).

**Verificado.** [pruebas/d06_mando.gd](pruebas/d06_mando.gd) supera con 0 fallos las 4 eras, los 8 rangos, la persistencia separada de nivel construido frente a daño actual en dos cargas consecutivas (rechazando PV incoherentes) y el determinismo a `30 / 60 / 120 Hz` con las 6 clases disparando a la vez (`[480, 62, 22, 1246, [140, 140, 140]]`). `--prueba-mando` verificado con 0 fallos y capturas revisadas a `800 × 450` y `1280 × 720`. Incluido en `& '.\Zona Cero.cmd' --comprobar`. [Registro de D06](plan/hito-04.html#D06).

**Integración en campaña (`Jugar` / `--primera-linea`).** Conectados D02–D06 directamente en la campaña jugable ([partida.gd](juego/simulacion/partida.gd), [defensa.gd](juego/partida/defensa.gd), [ejercito_panel.gd](juego/partida/ejercito_panel.gd), [marcador.gd](juego/partida/marcador.gd), [puesto.gd](juego/partida/puesto.gd), [ejercito_guardado.gd](juego/datos/ejercito_guardado.gd) e [inicio.gd](juego/inicio/inicio.gd)): botón **Ejército · Base (`E`)** en campaña con las cuatro pestañas pausables (**Equipo D02**, **Veteranía 72**, **Tecnología 43 + Doctrinas**, **Clases/Auto/Tranquilo/Ausencia**), placa **Era + Rango (D06)** en la cabecera superior, franja de nivel construido en barricada separada del daño actual, simulación automática de tiempo ausente al reanudar y acceso **Mando · 6 clases** desde la portada. Verificado con 0 fallos en [pruebas/campana_d.gd](pruebas/campana_d.gd) (headless, `800 × 450` y `1280 × 720`).

## Versión 0.5 · Campamento, 12 Zonas, Eventos de Oleada y Auditoría UX · 22 de diciembre de 2026

**Implementado (en revisión antes de cerrar E02–E06).**
- **Campamento interactivo y Gran Constelación** ([campamento.gd](juego/campamento/campamento.gd), [mapa_estelar.gd](juego/campamento/mapa_estelar.gd), [constelacion_campamento.gd](juego/datos/constelacion_campamento.gd), [mejoras_campamento.gd](juego/datos/mejoras_campamento.gd), [campamento_fondo.png](juego/arte/campamento_fondo.png)): claro nocturno con hoguera animada, estaciones clicables, obras físicas del Campamento exclusivas con **Componentes** (sin gastar Veteranía en base), Gran Constelación navegable de **28 estrellas + 6 puentes** con reembolso 100 % gratuito y bucle de retorno post-batalla (`Campamento ★`).
- **Árboles de habilidades en partida (`H`) para las 6 clases** ([habilidades_clases.gd](juego/datos/habilidades_clases.gd), [arbol_clase.gd](juego/partida/arbol_clase.gd), [consultas.gd](juego/partida/consultas.gd)): las 6 clases comparten el nivel de ronda y muestran su propia constelación con evolución definitiva (*Centinela*, *Lince*, *Muralla*, *Bastión*, *Halcón*, *Titán*).
- **Campaña continua de 4 regiones y 12 zonas (`1 → 2 → 3 → 4` carriles)** ([campana_mundial.gd](juego/datos/campana_mundial.gd), [region.gd](juego/datos/region.gd), [partida.gd](juego/simulacion/partida.gd), [progreso.gd](juego/simulacion/progreso.gd), [continuidad.gd](juego/simulacion/continuidad.gd), [mapa_campana.gd](juego/campamento/mapa_campana.gd)):
  - Regiones: *Aldeas* (`1` carril), *Pueblos* (`2` carriles, Blindados, *El Incendiario*), *Ciudades* (`3` carriles, Mutantes, *El Alcaide*) y *Metrópolis* (`4` carriles, superhorda hasta **24,0 M** de infectados, **La Reina** en 3 fases).
  - Reconstrucción de **24/24 lugares**, **12 pasivas únicas**, transformación `Búnker → Centro de Mando`, pantalla de Victoria Final y Créditos, guardado continuo formato `v6` (`continuidad.gd`) verificado en zonas 4, 7 y 12, y Atlas interactivo (`--mapa05`).
  - Nuevos fondos panorámicos ([pueblos_fondo.png](juego/arte/pueblos_fondo.png), [ciudades_fondo.png](juego/arte/ciudades_fondo.png), [metropolis_fondo.png](juego/arte/metropolis_fondo.png)) y sprite de jefe final ([reina_jefe.png](juego/arte/reina_jefe.png)).
- **Salto visual multi-carril y eventos periódicos de oleada** ([partida.gd](juego/simulacion/partida.gd), [frente.gd](juego/vista/frente.gd), [puesto.gd](juego/partida/puesto.gd), [aserradero.gd](juego/vista/aserradero.gd), [marcador.gd](juego/partida/marcador.gd)):
  - Escala panorámica (`0,56×`) y formación horizontal limpia de defensores y barricadas por carril en zonas `4–12` (`zona >= 3`, dejando El Pinar `0–2` intacto para pruebas heredadas), con líneas viales discontinuas y sin iconos flotantes ruidosos sobre enemigos.
  - Tres eventos reales a 60 Hz: **AVALANCHA** (`11 s`), **ESTAMPIDA** (`9 s`) y **MURO DE CARNE** (`12 s`, desde Zona 7 · *Río Claro*), con cartel biselado en el cielo superior y contador de ritmo (`zombis/s` / `K z/s`).
  - Sprites pixel art dedicados para enemigos especiales: [corredor_sprite.png](juego/arte/zombis/corredor_sprite.png) (chándal rojo con rayas blancas), [blindado_sprite.png](juego/arte/zombis/blindado_sprite.png) (antidisturbios con escudo vertical y visor limpio) y [mutante_sprite.png](juego/arte/zombis/mutante_sprite.png) (mole verde-amarillenta con espinas dorsales verde neón).

**Verificado (0 fallos en local):**
- `pruebas/campana_v05.gd` a `1280 × 720` y `800 × 450` (4 regiones, 12 zonas, 1–4 carriles, 8 minijefes + 4 regionales, 24/24 lugares, 12 pasivas, campaña continua Zona 1 → 12, doble carga `v6` sin duplicar recompensas, capturas visuales revisadas sin solapamiento del banner de evento ni de `zombis/s`).
- `pruebas/campamento_estrellas.gd`, `pruebas/campana_d.gd`, `pruebas/determinismo.gd`, `pruebas/barricada.gd`, `pruebas/minuto.gd`, `pruebas/duelo.gd`, `pruebas/anatomia.gd` (todas con `0 fallos`).
- **Pendiente en PC con acceso a `user://`:** pasar `& '.\Zona Cero.cmd' --comprobar` completo (incluidas pruebas de disco en `%APPDATA%`).

## Auditoría del 22 de diciembre de 2026 · Requisitos previos a la 0.7

Tras probar el juego completo desde portada como un jugador normal (auditoría UX del 22 de diciembre de 2026), el jugador ha aprobado la siguiente **pasada prioritaria de limpieza de interfaz y flujo único** antes de cerrar `0.5` o empezar `0.7`:

### 1. Reestructurar el flujo en un único bucle real (prioridad alta)
- **Portada minimalista (`juego/inicio/inicio.gd`):** dejar solo **`Jugar / Continuar`**, **`Pantalla completa`** y **`Salir`** (y volumen discreto). Retirar de la portada visible las demos de desarrollo (`Campo de tiro`, `Mando · 6 clases`, `Campamento ★`, `12 Zonas · 0.5`, `Probar Centinela`, `Ver equipo`, `Explorar El Pinar`) dejándolas accesibles únicamente mediante flags CLI (`--campo`, `--mando`, `--campamento`, `--mapa05`, `--oro1000`, etc.).
- **Conectar una sola partida guardada de principio a fin (`Portada → Campamento → Mapa de Zonas → Combate → Campamento`):** hoy `Jugar`, `Campamento ★` y `12 Zonas · 0.5` abren partidas separadas con datos demo distintos. Al pulsar `Jugar`, entrar a la partida real unificada y hacer que la **Camioneta** del Campamento abra el **Mapa de Zonas real** (con las zonas desbloqueadas según el progreso real del jugador).
- **Simplificar el Campamento a 4 estaciones distintas (`juego/campamento/campamento.gd`):** actualmente `[2] Caja de herramientas` y `[3] Ingeniero y Generador` abren exactamente la misma pestaña (`3 · Campamento`), no hay ningún ingeniero dibujado y todas las estaciones muestran `!` a la vez. Consolidar en 4 estaciones limpias: (1) **Hoguera** → Pelotón y Equipo, (2) **Taller / Generador** → Obras del Campamento (Componentes), (3) **Telescopio** → Gran Constelación (Méritos), (4) **Camioneta** → Mapa de Zonas. Mostrar `!` únicamente cuando haya algo realmente comprable/reclamable.
- **Limpiar el Mapa de Zonas (`juego/campamento/mapa_campana.gd`):** quitar textos de versión/debug (`VERSIÓN 0.5`, botón `Mapa 0.5` en HUD, `Final · Créditos` siempre visible, `Duelo directo`, `Simular Campaña 12/12`) del flujo normal de campaña y dejar un botón claro **`Combatir`** y **`Volver al Campamento`** (manteniendo los atajos de demo solo cuando se arranque con `--mapa05`).
- **Simplificar el combate y quitar duplicados (`juego/partida/consultas.gd`, `defensa.gd`, `ejercito_panel.gd`):**
  - Eliminar la duplicidad entre el botón antiguo `Clases C` (que solo enseña la ficha del Voluntario) y `Centro de Mando E` (que lista las 6 clases).
  - Retirar los controles de laboratorio/debug (`LABORATORIO EL PINAR`, `Simular ausencia +2 min / +10 min`) del panel de una partida normal (dejarlos solo en modos ensayo/debug).
  - Dejar una barra superior limpia en batalla: **Zona/Tiempo**, **Horda + `zombis/s`**, **Monedas**, **`Habilidades (H)`** (renombrado desde `Ronda · Hab.`), **`Daño (D)`**, **`Zoom (Z)`**, **`Pausa`** y **`Campamento`**, aclarando visualmente la diferencia entre habilidades temporales de ronda (`H`) y constelación permanente del Campamento.
  - Revisar también la carga cognitiva de recursos en el minuto 1 (Monedas / Componentes / Méritos / XP / Veteranía) para introducir cada recurso solo cuando aparezca por primera vez.

### 2. Bugs visuales concretos detectados en auditoría UX (corregir en la misma pasada)
1. **Combate (`inicio/volumen.gd` vs `partida/marcador.gd`):** el control **`Sin sonido F10`** arriba a la derecha tapa por completo la placa `REFUGIO · 0/24 / [I] Recluta` al iniciar combate desde `Jugar`. Mover volumen a una esquina libre o integrarlo dentro de `Pausa` / barra superior sin solapar.
2. **Portada (`inicio/inicio.gd`):** abajo a la izquierda, el rótulo **`Aldea del Pinar`** choca contra el borde izquierdo del botón `Explorar El Pinar`.
3. **Gran Constelación (`campamento/mapa_estelar.gd`):**
   - El texto derecho `"Enciende estrellas conectadas a La Hoguera para activar bonos..."` se **corta a mitad de palabra** (`"...bonos p"`).
   - En el borde inferior, el nodo **`Legión del Alba`** se **solapa** sobre el rótulo **`SUR · PELOTÓN`**.
   - El fondo superior deja transparentar ligeramente las tarjetas de recursos del Campamento detrás de la cabecera de la Constelación.

### 3. Pendientes de arte, contenido y equilibrio hacia 0.7 / 1.0
- Sustituir los activos provisionales de la consolidación 0.6 con arte final Nano Banana en 0.8 (detallados abajo).
- Calibrar equilibrio real de campaña de 3 a 6 horas (`F01`), economía de monedas/componentes/méritos entre las 12 zonas, audio completo y opciones de accesibilidad (`F02`), y rendimiento en equipos modestos con superhordas (`F03`).
- Revisar el botón/acceso de pruebas en `pruebas/expedicion.gd` (`--prueba-expedicion`) cada vez que se simplifique la portada o los botones de combate para mantener compatibilidad o actualizar las pruebas al nuevo flujo aprobado.

## Versión 0.6 · Base visual unificada (Fases 0–9) y nueva hoja de ruta · 22 de diciembre de 2026

**Justificación del corte v0.6.** Esta entrega consolida toda la arquitectura visual y de recursos del juego en un catálogo unificado, validado automáticamente e integrado en escena, dejando un punto estable y verificable en GitHub antes de diseñar a fondo la jugabilidad (`0.7`) y ejecutar la pasada artística definitiva con Nano Banana (`0.8`).

**Implementado (Fases 0–9):**
- **Infraestructura, Escaparate y validador automático (Fases 0–1):** [manifiesto_arte.gd](juego/datos/manifiesto_arte.gd) centraliza todos los activos del proyecto; [taller_visual.gd](juego/inicio/taller_visual.gd) ofrece el Escaparate de revisión visual (`& '.\Zona Cero.cmd' --taller`, 6 pestañas: *Defensores*, *Horda & VFX*, *Jefes Regionales & Minijefes*, *Vehículos & Arsenal*, *Escenarios & 12 Portales*, *UI, Eras & Crecimiento*); [validar_sprites.gd](pruebas/validar_sprites.gd) audita existencia, dimensiones, celdas no vacías, transparencia, anclajes y mapeos de iconos. Normalizadas 34 hojas útiles procedentes de `Incremental` (conservando la carpeta de origen intacta).
- **Horda especial y 6 clases × 8 evoluciones (Fases 2–5):** hojas animadas `4×1` de *Corredor*, *Blindado* y *Mutante* (`juego/arte/horda/`), sistema evolutivo de las 6 clases con 8 aspectos + **48 complementos anclados** + **Helicóptero y Tanque** animados ([defensor_evo.gd](juego/vista/defensor_evo.gd), [anclas_defensores.json](juego/datos/anclas_defensores.json), `juego/arte/defensores/`). Reparada la regresión de `C06` en [inicio.gd](juego/inicio/inicio.gd), [partida.gd](juego/simulacion/partida.gd) e [informe.gd](juego/partida/informe.gd).
- **Marcos 9-slice de 4 eras e iconografía (Fase 6):** [ui_era.gd](juego/vista/ui_era.gd), [marcos_eras.png](juego/arte/ui/marcos_eras.png), [crecimiento_f6.png](juego/arte/iconos/crecimiento_f6.png), [hud_ui_f6.png](juego/arte/iconos/hud_ui_f6.png) y [telescopio.png](juego/arte/defensas/telescopio.png) integrados en [marcador.gd](juego/partida/marcador.gd), [campamento.gd](juego/campamento/campamento.gd), [mapa_estelar.gd](juego/campamento/mapa_estelar.gd) y [ejercito_panel.gd](juego/partida/ejercito_panel.gd) (6 iconos distintos de Obras y 4 sellos de Doctrinas).
- **4 Jefes Regionales completos (Fase 7):** [jefes_vista.gd](juego/vista/jefes_vista.gd) + hojas `4×1` generadas con Nano Banana (*Telegrafía / Ataque / Fase 3 Furia / Derrota*) para *El Leñador*, *El Incendiario*, *El Alcaide* y *La Reina* + [retratos_jefes.png](juego/arte/jefes/retratos_jefes.png), integrados en [velocista.gd](juego/vista/velocista.gd) y en la barra metálica de 3 fases de [marcador.gd](juego/partida/marcador.gd).
- **12 Portales sellables, subzonas y comparador Antes ↔ Después (Fase 8):** [portales_vista.gd](juego/vista/portales_vista.gd) + [portales_12.png](juego/arte/escenarios/portales_12.png) integrados en [aserradero.gd](juego/vista/aserradero.gd) (sellado animado con persiana, laterales y perfiles atmosféricos por subzona) y [mapa_campana.gd](juego/campamento/mapa_campana.gd) (dossier 9-slice, miniatura de portal y comparador modal `Antes ↔ Después`).
- **6 Minijefes (`Z04–Z11`) y hoja VFX unificada (Fase 9):** [escudero_acciones.png](juego/arte/jefes/escudero_acciones.png) y [carnicero_acciones.png](juego/arte/jefes/carnicero_acciones.png) generados con Nano Banana; hojas provisionales de 32 bits para *El Acechador*, *El Cirujano*, *El Coloso* y *La Matriarca* + [retratos_minijefes.png](juego/arte/jefes/retratos_minijefes.png); hoja unificada [vfx_combate.png](juego/arte/vfx/vfx_combate.png) (`512×256`, `8×4` = 32 celdas) y gestor [vfx_combate.gd](juego/vista/vfx_combate.gd) conectados a [frente.gd](juego/vista/frente.gd), [velocista.gd](juego/vista/velocista.gd) y [marcador.gd](juego/partida/marcador.gd).

**Activos provisionales marcados explícitamente para sustitución artística con Nano Banana en v0.8:**
- 4 minijefes intermedios (`acechador_acciones.png`, `cirujano_acciones.png`, `coloso_acciones.png`, `matriarca_acciones.png` — generados provisionalmente por límite temporal de cuota de generación de imagen en Fase 9).
- Hoja procedural `vfx_combate.png` y revisión artística de los 48 complementos pequeños (`complementos_f3/f4/f5.png`) y de los iconos de HUD/crecimiento (`crecimiento_f6.png`, `hud_ui_f6.png`, `marcos_eras.png`) para garantizar coherencia exacta de densidad de píxel con el resto del juego.

**Verificado en Windows (`0 fallos` completos):**
- Batería completa `& '.\Zona Cero.cmd' --comprobar` ejecutada en el PC del propietario con **`0 fallos`** en todas las suites: `Prueba de inicio`, `Pruebas del motor`, `Barricada`, `Inversión`, `Minuto de El Pinar`, `Duelo y cierre B02`, `OK anatomia`, `D02`, `D03`, `D04`, `D05`, `D06`, `Campaña D02–D06`, `Campamento y Constelación`, `Campaña v0.5 (E02–E06)`, **`Validación de sprites Fase 0–9 (0 fallos · 51 recursos auditados · 327 celdas OK · 48/48 anclas + 4/4 vehículos OK · Escaparate 6 pestañas OK)`**, `Guardado B03`, `B03`, `B04`, `R02`, `B05`, `B06`, `C06`, `D01`, `D01.3` y `D06 Vista`.
- Capturas visuales revisadas a `1280 × 720` y `800 × 450` en Fases 6, 7, 8 y 9.

**Hoja de ruta aprobada desde v0.6 hacia v1.0:**
1. **v0.7 · Núcleo jugable, escalado, pasillos y árboles `H`:** flujo único limpio (`Portada → Campamento → Mapa → Combate → Campamento`) + primeros 3 minutos guiados sin muro de menús; diseño de diversión y curva real de escalado económico; rediseño táctico de pasillos y bocas de salida de zombis hacia la base; árboles de habilidades `H` de las 5 clases restantes elevados al nivel del Voluntario.
2. **v0.8 · Revisión gráfica profunda + Base viva:** pasada completa con Nano Banana sobre todos los activos provisionales y de baja coherencia visual revisados en `--taller`, más construcción del **Campamento / Base viva** a la que volver tras cada misión y que evoluciona físicamente con las Obras y la Era.
3. **v0.9 · Audio completo, ajustes, rendimiento 24M, QA y balance:** SFX + música por región/jefe, menú de Ajustes (resolución, pantalla completa, volumen, movimiento reducido, perfiles), optimización de 60 FPS en la superhorda de 24M en 4 carriles, caza de bugs y ajuste de combate/progresión.
4. **v1.0 · Empaquetado y lanzamiento:** icono ejecutable, paquete Windows limpio (`exportar.ps1`) probado en PC limpio, créditos finales y decisión sobre distribución pública/Steam.

## Versión 0.7 · Campaña local de principio a fin · 23 de diciembre de 2026

**Alcance.** El código de [0.7 · 1cc5ab4](https://github.com/pablomartiniagency-sys/ZonaCero/commit/1cc5ab4bc28ef6c3781da0ecc9b0e31de994b1ac) se desarrolló sobre `62826ae` y se integró con la documentación de `5349639` en la rama `codex/produccion`. [Probar 0.7.cmd](Probar%200.7.cmd) abre la partida de prueba en silencio. El preset de Windows incluye `prueba_local_07` para que el ejecutable abra la misma ranura independiente `user://prueba-local-07`. Las pruebas automáticas usan carpetas distintas por proceso. El perfil habitual queda aparte. E06 documenta la comprobación interna de la campaña. Se ha separado de la decisión comercial E01, que sigue abierta y es requisito de G01. Se mantienen los criterios de juego de E02 a E06.

### J01 · Una expedición y un guardado

- La portada normal ofrece Jugar o Continuar, pantalla completa, volumen y salir. Los ensayos se invocan por argumentos del lanzador. La hoguera reúne pelotón y equipo, el taller permite construir, el telescopio abre las estrellas permanentes y la camioneta lleva al mapa. Los avisos se vinculan a acciones disponibles.
- Con la ranura vacía, cuatro pulsaciones de Intro llevan hasta el primer disparo. De 30 monedas se pagan 25 por el Voluntario. La guía inicial presenta XP, habilidades y reclutamiento a medida que se pueden usar. El detalle de recursos permanentes aparece con el progreso. Se despejaron los avisos del jefe, la cabecera de la Constelación, el nodo del sur y el control de volumen del frente.
- En **C** se gestionan las clases y piezas. **H** permite invertir puntos compartidos de la expedición y **D** separa daño, objetivos, disparos e impactos de cada soldado. Estos paneles restauran la pausa anterior. **B** abre Defensas, **R** confirma la reparación y **U** vuelve a Unidades. El gasto de componentes requiere una elección expresa. Los encargos autorizados solo gastan monedas.
- La sesión viaja del Campamento al mapa y a la defensa con el mismo reloj de 60 pasos por segundo. Salir al Campamento conserva el combate. Al volver se reanuda en pausa. Se guardan pelotón, progreso del mapa, compras y estado de combate. La primera lectura admite los datos de ejército separados de la 0.6. Se conserva la copia de seguridad.

### J02 · Decisiones y escalado

El Pinar enfrenta la segunda unidad con la mejora del arma y el refuerzo del muro. En las zonas siguientes hay que decidir entre diversificar el pelotón, especializar una clase o invertir en la base. La oleada anuncia su evento. Al llegar al 80 % de bajas se anticipan el tramo del líder y el riesgo con el pelotón actual. El cálculo simula sus ataques pendientes contra el muro y las vidas disponibles. Los cambios de equipo, la reparación y las bajas posteriores pueden cambiar el resultado. Una brecha queda abierta hasta el viaje. La victoria exige derribar al líder y sobrevivir a su último golpe.

| Región | Zonas | Monedas base del líder, en orden | Componentes de primera liberación | Méritos base |
| --- | --- | --- | --- | --- |
| Aldeas | 1–3 | 30, 65, 160 | 1, 2, 2 | 2, 2, 2 |
| Pueblos | 4–6 | 170, 240, 450 | 1, 2, 2 | 2, 2, 2 |
| Ciudades | 7–9 | 480, 620, 950 | 1, 2, 2 | 2, 2, 2 |
| Metrópolis | 10–12 | 1000, 1250, 1600 | 1, 1, 2 | 2, 2, 8 |

El primer recorrido sin derrotas entrega 19 componentes y al menos 30 méritos. Si se reservan los 15 primeros componentes para los descubrimientos de coste 1, 2, 3, 4 y 5, se puede llevar al Comando a Nueva Aurora. La derrota da 3 méritos y tantos componentes como el número de la zona alcanzada. La expedición siguiente conserva clases descubiertas, obras, estrellas, pasivas y reconstrucción. Se vuelven a elegir equipo y habilidades de combate.

[Tres recorridos reproducibles](pruebas/economia_v07.gd) usan la semilla 19026, la economía normal y las [decisiones de un jugador de prueba](juego/pruebas/jugador07.gd) una vez por segundo. Son tiempos de combate simulado que excluyen lectura, pausas, planificación, derrotas y navegación. Cada ruta superó los 12 líderes y detectó avisos en las nueve zonas de varios carriles.

| Prioridad | Combate | Impactos de la horda en el muro | Impactos en Z12 | Pelotón ante la Reina | PV antes y después del duelo | Saldo final |
| --- | --- | --- | --- | --- | --- | --- |
| Reclutar y equipar | 957,5 s | 595 | 117 | 7 | 496 → 272 | 11 289 |
| Fortificar y potenciar Ráfaga | 952,9 s | 97 | 7 | 5 | 332 → 276 | 16 719 |
| Reclutar y especializar desde Z10 | 956,3 s | 381 | 1 | 7 | 496 → 270 | 1741 |

En las tres rutas la Reina abrió el tramo 03. El muro reforzado compensó la menor plantilla en esta semilla. La tercera ruta repite la de reclutamiento hasta Costa Norte. Desde Nueva Aurora gasta las monedas disponibles en Perforante para Voluntario y Soldado, Napalm para Comando y Ráfaga para las demás clases. Los golpes de la horda en la última zona se redujeron de 117 a 1. La diferencia de 9548 monedas en el saldo final muestra cuánto cambia el gasto al aprovechar las ramas. Se añadió una recomendación que abre Equipo en la clase correspondiente sin comprar la mejora ni activar una rama. Quedan por revisar el exceso de oro al priorizar la defensa y la facilidad de las últimas hordas con especialidades. F01 deberá contrastar el peso de las obras y de los especialistas, las derrotas, el tiempo de decisión y la diversión con jugadores nuevos. La duración objetivo de 3 a 6 horas sigue sin validar.

Como comprobación adicional, [ritmo_v07.gd](pruebas/ritmo_v07.gd) invierte en habilidades y unidades cada 10 segundos y revisa el equipo cada 40. Se mantuvo la misma semilla y se variaron únicamente el uso de estrellas y los intentos de reparar. Sin estrellas, las dos rutas cayeron en Costa Norte a los 60,6 s y 60,1 s. Con estrellas, las dos superaron a la Reina y terminaron con 229 PV al prescindir de reparaciones y 267 PV al reparar. El resultado depende del orden de las compras y de la semilla. Se puede repetir con `--headless --path juego --script ../pruebas/ritmo_v07.gd`.

### J03 · Pasillos y rendimiento observado

La [geometría común](juego/vista/pasillos.gd) enlaza cada umbral con los puntos de contacto, los disparos y el salto del líder. Aldeas usa tres tramos en un solo camino. Pueblos, Ciudades y Metrópolis usan dos por carril. Se verificaron [las doce salidas](pruebas/pasillos.gd). A partir de Pueblos cada grupo representa parte de la horda. En Último Bastión se combaten 2224 grupos que representan 24 millones de infectados. El líder cuenta por separado en Daño.

En el proyecto con Vulkan y Radeon RX 6800 XT, la muestra de 300 fotogramas de la estampida de la zona 12 alcanzó 65 enemigos simultáneos. Antes de optimizar, la medición inicial con captura incluida dio 27,0 ms de media a 1280 × 720 y 31,1 ms a 800 × 450. Se reutilizan las sombras, se agrupan búsquedas de blancos por carril, se limita la superposición de efectos a distancia y se actualizan las marcas de suelo cada seis pasos. El modo silencioso con controlador Dummy omite la creación de reproductores. Se eliminaron los avisos de audio pendiente al salir de las pruebas visuales.

| Muestra tras los ajustes, excluida la escritura de la captura | Media | Percentil 95 |
| --- | --- | --- |
| 800 × 450 | 15,0 ms | 22,9 ms |
| 1280 × 720 | 16,4 ms | 34,2 ms |

El reloj de esta prueba avanza un paso por imagen y espera la señal de dibujo. En la última pasada del proyecto las medias fueron 16,9 y 16,6 ms respectivamente. En el ejecutable de Windows a 1920 × 1080, dos pasadas de desarrollo dieron medias de 16,3 y 14,0 ms y percentiles 95 de 34,6 y 21,1 ms. En la copia final del ZIP se midieron 12,3 ms de media y 17,3 ms en el percentil 95. Hay picos por encima de los 16,67 ms y variación entre muestras. Queda para F03 medir el peor frente de forma sostenida y alcanzar el objetivo también en el percentil 95.

### J04 · Rutas de las seis clases

Exploradora, Cazador, Soldado, Francotiradora y Comando tienen cada uno tres ramas de ocho nodos y un aspecto definitivo. Las rutas se bifurcan y vuelven a unirse antes de la maestría. Dominar dos ramas permite activar el aspecto definitivo sin gastar otro punto. La XP del Voluntario permite obtener doce puntos y cada nueva zona aporta cuatro más. Se puede deshacer la última elección antes de reanudar. Las maestrías del formato anterior conservan su validez. Equipo y H combinan sus efectos, incluida la carabina, y el aspecto muestra piezas e insignia de dominio.

[Prueba de habilidades](pruebas/habilidades_v07.gd) comprobó los 125 nodos nuevos o revisados, condiciones, devolución, evolución y diez configuraciones en combate. Con la misma semilla, las dos configuraciones de Comando infligieron 19 179 y 11 554 de daño y dejaron 14 y 20 PV máximos por tramo. Los ensayos de estas configuraciones usan un pelotón deliberadamente pequeño para aislar diferencias. Las victorias completas se comprobaron por separado.

En Equipo las tarjetas muestran el daño y el efecto adicional de cada pieza. La recomendación lleva a la clase concreta cuando dispone de las siete piezas y de dinero para invertir. La prueba comprueba que la consulta conserva las monedas y la rama, y visita la ficha de cada clase.

### Verificación local

- `& '.\Zona Cero.cmd' --comprobar` completó las 32 pruebas de producción. [El recorrido del juego](juego/pruebas/flujo07.gd) usa entradas del teclado, botones y decisiones automatizadas sobre la simulación del juego. Comprobó portada, Campamento, mapa, derrota sin mejoras, premio y reintento, 12 líderes, créditos, 24 lugares, 12 pasivas y otra expedición. En el recorrido visual sobrevivieron cuatro de los siete defensores al final.
- Se hicieron dos cargas consecutivas en El Pinar, zonas 4, 7 y 12, el duelo con la Reina y el regreso tras los créditos. Se comparó el estado inmediato y la evolución posterior de los combates. Las pruebas de interfaz en 800 × 450 y 1280 × 720 terminaron sin fallos. Las capturas del proyecto quedan en `capturas/j01-*.png` y se regeneran pasando `-- --prueba-flujo07 --capturas` a Godot con dibujo.
- La carpeta de la entrega para Windows es `exportaciones/Zona-Cero-0.7-Windows-x64`. El exportador usa una copia aislada para nueve pruebas, incluida la campaña completa con `--prueba-flujo07`. El arranque directo comprueba la selección de la ranura de prueba. El ZIP incluye el juego, el acceso en silencio y las licencias. Las exportaciones anteriores se conservan.

- En este PC, `capturas/Recorrido-0.7.html` permite revisar treinta escenas en las dos resoluciones del proyecto. Se verificaron los enlaces a las 60 imágenes y los controles de navegación. La copia de código de esta entrega es `respaldo/ZonaCero-0.7-local-sobre-62826ae.zip`. Contiene solo los archivos modificados o nuevos del proyecto sobre la base indicada. Se verificó que el ejecutable empaquetado coincide con el de la carpeta de exportación.

<a id="prueba-jugador-07"></a>

## Prueba con jugador en El Pinar y Las Eras · 23 de diciembre de 2026

Se observó una partida independiente de Windows, desde el final de El Pinar hasta el regreso al Campamento tras Las Eras. Las imágenes puntuales se contrastaron con el guardado de prueba. Los primeros gastos de El Pinar se reconstruyeron a partir de ese registro. No se recogió una valoración verbal del jugador sobre dificultad o diversión.

### Qué ocurrió

| Momento | Resultado |
| --- | --- |
| El Pinar | Dos Voluntarios. Se eligieron Apoyo, Pulso firme, Enfoque, Carabina, Temple y Salva, después Carga y Punta de acero. El Velocista llegó a 0 PV y se mantuvo el aviso de su último zarpazo. La zona se liberó tras 180 bajas con 184 monedas. |
| Primera vuelta al Campamento | Se construyó el Almacén de Suministros y se encendieron Pólvora Seca y Bolsillos Hondos. En esta ruta se aplazó la Exploradora hasta después de Las Eras. |
| Las Eras | Segundo Voluntario hacia el segundo 2. A los 9 segundos se veían 22/198 bajas, nivel 7 máximo y 8 puntos de habilidad disponibles. Al entrar el Gigante seguían disponibles los 8 puntos, con 351 monedas, 42/42 de barricada y ambos defensores a 25 PV. |
| Duelo y resultado | El Gigante abrió la brecha 02. En el ataque 3 de 3 cayó un Voluntario. La victoria a 01:23 mostró 198/198 infectados, 3700 de daño, un superviviente con 25 PV y 416 monedas. El resultado explicó que se resistió el último golpe. |
| Segundo regreso | Se descubrió la Exploradora, se activó la doctrina de Balística y se encendió Calibre Pesado. La interfaz distinguía la obra construida de la doctrina activa. |

### Incidencias abiertas

| Tarea | Evidencia y reproducción | Resultado esperado |
| --- | --- | --- |
| R01 · Resistencia | Abrir Campamento con el Refugio y entrar en Las Eras sin mejoras de muro. La ficha anuncia 45 PV por tramo y la barricada muestra 14 por tramo. Además, el texto de Puesto avanzado anuncia 65 y la ficha de la era define 70. Esta segunda diferencia se comprobó en código. | La vista previa debe coincidir con la resistencia que se aplica, diferenciando los bonos del daño recibido. |
| R02 · Ayuda de combate | Tras la baja de un Voluntario, con el Gigante aún en pantalla y a 1/820 PV, apareció «Aguanta hasta el líder». [La barra táctica](juego/partida/barra_tactica.gd#L331) elige el mensaje de baja sin distinguir el duelo. | Indicar cómo sobrevivir al duelo actual y cuándo se puede ocupar la vacante. Aclarar a quién pertenecen los valores de «0 + 25 PV». |
| R03 · Redacción | Con una unidad de cada recurso se ven «1 Componentes», «1 Comp. disponibles», «Faltan 1 Comp. (2)» y «1 Méritos». La mejora de Operaciones dice «a acero Operaciones». | Usar singular cuando corresponda y separar el coste total de lo que falta. Revisar la descripción de la era. |
| K02 · Escenario | En Las Eras, con la cámara general, se ve un borde vertical abrupto en el encuentro del tejado y el campo junto al carro. | Revisar el recorte a varias resoluciones durante la pasada artística. |

Para R01, comparar [la ficha de eras](juego/datos/mando.gd), [los textos de obras](juego/datos/mejoras_campamento.gd), [el panel](juego/partida/ejercito_panel.gd#L692) y [el cálculo al iniciar la ronda](juego/simulacion/partida.gd#L1925). La era inicial conserva la resistencia del catálogo. Subir de 14 a 45 sin medir el efecto cambiaría el combate.

### R04 · Cuestiones de diseño que requieren más partidas

- En Las Eras transcurrió casi toda la oleada sin otra compra tras el refuerzo. Los impactos se concentraban cerca del granero en las muestras de 00:09 y 00:38. Contrastar esa ruta con otra que incluya a la Exploradora. Medir el tiempo hasta la siguiente decisión y preguntar al jugador cómo vivió la espera.
- El Almacén y Bolsillos Hondos suman 35 monedas al comenzar una expedición nueva. Comprobar si se entiende la diferencia entre iniciar otra expedición y avanzar de zona dentro de la misma.
- El cambio de arma, el cuarto disparo de Salva y la relación entre PV y posición del defensor merecen una prueba de lectura sin indicaciones. No se ha comprobado si el jugador los reconoció.

**Estado de la entrega.** La batería de 32 comprobaciones de Windows se repitió con `& '.\Zona Cero.cmd' --comprobar` sobre el código de `1cc5ab4` y terminó con código 0. Las incidencias quedan documentadas y abiertas en el [plan](PLAN_1_0.md). La propuesta 0.7.1 empieza por R01. El equilibrio general y la duración siguen en F01. El repositorio conserva el código, las pruebas y la documentación. La partida, las capturas y los paquetes de Windows permanecen locales.

<a id="revision-071"></a>

## Revisión 0.7.1 · Campamento vivo, siluetas, Gran Constelación y portada · 24 de diciembre de 2026

Esta revisión mantiene el juego en la rama **0.7** y publica los arreglos visuales, de usabilidad y de progresión del Campamento y la portada antes de cerrar el resto de incidencias hacia la 0.8.

### Qué se implementa en 0.7.1

- **Campamento vivo en 5 Eras (Nano Banana):** nuevos fondos pixel art en perspectiva 3/4 (`era0_refugio.png` a `era4_amanecer.png`, `1600×900`, con la hoguera alineada en `(799, 636)`), dos hojas de personajes relajados/animados (`personajes_camp_1.png` y `personajes_camp_2.png`: Voluntario, Exploradora tomando café con vapor, Cazador fumando con brasa y humo, Soldado, Francotiradora, Comando, Ingeniero martilleando con chispas sincronizadas y Perro del campamento), iconos renovados (`crecimiento_f6.png`, `hud_ui_f6.png`, `telescopio.png`) y marcos `9-slice` (`marcos_eras.png`).
- **Iluminación real por silueta:** cinco máscaras (`era0_mask.png` a `era4_mask.png`) y el shader [campamento_resalte.gdshader](juego/campamento/campamento_resalte.gdshader) iluminan el contorno completo de la Hoguera, el Edificio/Taller, el Observatorio y el Vehículo al pasar el ratón. Se retiran los circulitos permanentes `[1]..[4]`; solo queda un aviso `!` discreto cuando hay una compra o desbloqueo disponible y tooltips contextuales (con amenaza y jefe en el Vehículo).
- **Gran Constelación:** nuevo fondo astrolábico Nano Banana (`constelacion_fondo.png`) con brújula de latón, nebulosas cardinales y aurora, pulsos de energía en aristas encendidas y encuadre limpio a `1280×720` y `800×450`.
- **Evolución de Eras, Taller en Directo y portada:** las Eras suben automáticamente al liberar cada región (`Z03 → Puesto Avanzado`, `Z06 → Operaciones`, `Z09 → Mando`, `Z12 → Amanecer`). Se impide gastar Componentes en Eras ya alcanzadas por campaña (`"Alcanzada por campaña ✓"`). El Taller se abre como panel lateral derecho manteniendo visible la base para ver la transformación y destello en directo al construir. La vista previa `--campamento` arranca en Era 0 con 8 Componentes para probar la evolución paso a paso y sincroniza el título superior al pulsar `F5`. En la portada (`inicio.gd`), junto a **Continuar** aparece **Nueva partida** con confirmación y respaldo `.respaldo-anterior`.
- **Cierre de R03 y avance parcial de R01:** se corrige singular/plural en Componentes, Méritos y avisos de coste (`Falta 1 Comp.` / `Faltan N Comp.`) y la redacción `"a Centro de Operaciones"`. En R01 se unifica el texto de Puesto avanzado (`65 → 70 PV/tramo`) y el Taller lateral muestra la resistencia efectiva real.
- **Pulido quirúrgico del Campamento y la Gran Constelación (25 de diciembre, commit `698cd1b`):** máscaras de silueta guiadas por contorno real (`era0_mask.png`..`era4_mask.png`), halo difuminado y barrido dorado de evolución en shader, luces radiales suaves (`_glow_tex` 128×128) sustituyendo discos planos, retirada de stickers `!` y caja flotante sobre los pinos, insignias movidas a la barra superior, bocadillos/banner en paneles 9-slice, perro interactivo, cámara suavizada e ignición cinematográfica en la Gran Constelación.
- **Cierre de R01 y R02 (25 de diciembre):**
  - **R01:** `ERAS[0].resistencia_base` pasa de `45` a `14` en [mando.gd](juego/datos/mando.gd) y [defensa_mando.gd](juego/simulacion/defensa_mando.gd) para coincidir con `pinar.json` sin alterar el equilibrio de Aldeas. [partida.gd](juego/simulacion/partida.gd) centraliza `desglose_muro()` (base, bonos planos/porcentuales/habilidades, daño actual y brechas) y `estado_ejercito()` usa `era_efectiva()`. [ejercito_panel.gd](juego/partida/ejercito_panel.gd) muestra el desglose unificado en Taller lateral, Taller completo y tarjeta de Clases. Se corrige el singular/plural restante en rango (`Falta 1 pt`), méritos (`1 mérito`) y descubrimiento (`Falta 1 Comp.`).
  - **R02:** [marcador.gd](juego/partida/marcador.gd) incorpora `resumen_peloton()` (elimina `"0 + 25 PV"` e identifica al superviviente y la baja, p. ej. `"En pie: Vol. 2 (25 PV) · Vol. 1 caído"`), con ajuste automático de fuente en `360 px`. [barra_tactica.gd](juego/partida/barra_tactica.gd) añade `texto_ayuda_refuerzo()` para mostrar `"Sobrevive al duelo"` o `"Resiste el último golpe"` durante el duelo (retirando `"Aguanta hasta el líder"` cuando el jefe ya está presente), identificar al superviviente/PV y explicar la vacante. [velocista.gd](juego/vista/velocista.gd) acota progreso, anchura y tamaño de fuente del aviso de ataque.

### Qué queda pendiente

- **0.7.1:** **R04** (medición de ritmo entre decisiones en Aldeas con jugador).
- **0.8 (pausado hasta recuperar capacidad de Nano Banana):** **K01** (sustitución artística restante; no se crea arte provisional a mano), **K02** (coherencia de píxel y corte del granero en Las Eras) y cierre definitivo de **K03** tras K02.
- **0.9–1.0:** **F01–F05**, **G01–G04**, **H01–H02** y la decisión comercial **E01**.

### Verificación local de 0.7.1

- Capturas reales en Godot 4.8 (Vulkan) a `1280×720` y `800×450` comprobando las 5 Eras, hover por silueta en Hoguera/Cabaña/Observatorio/Vehículo, evolución en directo `Refugio → Puesto Avanzado`, Gran Constelación, portada (`Continuar` + `Nueva partida`), último golpe de El Gigante con un Voluntario caído y paneles de Taller/Clases con desglose de muro `20 PV/tramo (Base 14 + 6 bonos) · Daño -5 PV`.
- Nueva prueba de regresión [pruebas/r01_r02_revision.gd](pruebas/r01_r02_revision.gd) añadida a `Zona Cero.cmd`: comprueba `[14, 70, 100, 140]`, coincidencia con `mejoras_campamento.gd`, bonos planos y porcentuales, daño/brecha y doble carga `v6` en las 4 eras, además de todos los casos de `resumen_peloton()` y `texto_ayuda_refuerzo()`.
- Batería completa de 33 comprobaciones de producción verificada con `& '.\Zona Cero.cmd' --comprobar` el 25 de diciembre de 2026 con **código de salida 0** (3m46s).

<a id="f02-audio-ajustes"></a>

## F02 · Audio completo, ajustes y accesibilidad · 25 de diciembre de 2026

Sin tocar arte nuevo mientras Nano Banana no tiene capacidad, se completa la infraestructura de audio, menú de Ajustes, accesibilidad y gestión de perfiles de la **0.9**.

### Qué se implementa en F02

- **Ajustes persistentes y buses ([ajustes.gd](juego/datos/ajustes.gd)):** guardado atómico `.tmp` + rename con saneado estricto de JSON corrupto o fuera de rango, modo aislado para pruebas, buses dedicados `Musica` y `SFX` enviados a `Master`, arranque seguro en silencio con activación suave al **`25 %`** (`< -21 dB`, preservando el criterio `B06`), resoluciones `1280×720`, `1920×1080` y `2560×1440` + pantalla completa, y toggles independientes de **vibración de cámara** y **movimiento reducido**.
- **Gestión de 3 perfiles:** `Perfil 1 · Principal` (`expedicion-campana`, compatible con las partidas ya existentes), `Perfil 2` (`expedicion-campana-p2`) y `Perfil 3` (`expedicion-campana-p3`), con resumen real de campaña, cambio de ranura desde portada, duplicado hacia ranura vacía y reinicio con confirmación en dos pasos y copia `.respaldo-anterior`.
- **Música procedural local ([musica.gd](juego/vista/musica.gd)):** 7 temas loopables `AudioStreamWAV` de 16 bits (`campamento`, `region_0..3`, `jefe_mini`, `jefe_regional`) sintetizados bajo demanda con crossfade entre dos reproductores en el bus `Musica` y atenuación suave en pausa. En `headless`/`Dummy` no crea reproductores.
- **SFX completos ([sonido_duelo.gd](juego/vista/sonido_duelo.gd)):** enrutados al bus `SFX` con perfiles diferenciados para las armas de las 6 clases (`pistola`, `carabina`, `rifle`, `escopeta`, `rafaga`, `francotirador`, `granada`) y 6 acentos de interfaz (`clic`, `compra`, `mejora`, `reparar`, `era`, `error`).
- **Menú de Ajustes ([ajustes_panel.gd](juego/inicio/ajustes_panel.gd)) e integración:** panel de 3 pestañas (`1 · Audio`, `2 · Pantalla y Acces.`, `3 · Perfiles`) accesible desde la portada (`Ajustes`), el Campamento y durante el combate (`F9`, pausando reloj y audio y restaurando el estado previo al cerrar). Integrado también en [volumen.gd](juego/inicio/volumen.gd), [inicio.gd](juego/inicio/inicio.gd) (corrigiendo guardas `if nodo is CanvasItem:` al ocultar/mostrar hijos para no tocar el nodo `Musica`), [aserradero.gd](juego/vista/aserradero.gd), [defensa.gd](juego/partida/defensa.gd) y [campamento.gd](juego/campamento/campamento.gd).

### Verificación de F02

- **Prueba automatizada [pruebas/f02_audio_ajustes.gd](pruebas/f02_audio_ajustes.gd):** `0 fallos` (valores por defecto, saneado de JSON corrupto, doble carga atómica, buses `Master`/`Musica`/`SFX`, silencio por defecto y al perder el foco, 7 temas loopables audibles, 7 SFX de armas, 6 SFX de UI y los 3 perfiles aislados).
- **Capturas reales en Vulkan:** 12 capturas revisadas a `800×450`, `1280×720` y `1920×1080` (portada con botón `Ajustes` y las 3 pestañas del panel) sin solapamientos ni recortes.
- **Batería completa de 34 pruebas:** `& '.\Zona Cero.cmd' --comprobar` ejecutada el 25 de diciembre de 2026 con **código de salida `0`** (3m19s), incluyendo `B06` (`Activación suave`), `C06`, `D01`, `D01.3`, `D06 Vista`, `R01/R02` y `F02`.

<a id="f03-f04-r04"></a>

## Integración F03 + F04 y comparador de ritmo/builds (R04/F01) · 26 de diciembre de 2026

### F03 · Rendimiento 24M y 4 carriles (Revisión)

Integrado el commit paralelo de Codex (`e70c96b`) en [frente.gd](juego/vista/frente.gd), [sangre.gd](juego/vista/sangre.gd), [vfx_combate.gd](juego/vista/vfx_combate.gd) y [f03_rendimiento.gd](pruebas/f03_rendimiento.gd), reutilizando proyecciones y anclas de sprites, ordenando por profundidad y añadiendo el modo de detalle bajo (`--graficos=bajo`). Se ha enlazado además **`Calidad de efectos en batalla` (`NORMAL` / `BAJA`)** en [ajustes.gd](juego/datos/ajustes.gd), [ajustes_panel.gd](juego/inicio/ajustes_panel.gd) y [frente.gd](juego/vista/frente.gd) (verificado visualmente en `1280×720` y `800×450`).

| Escenario (`1920×1080`, Vulkan RX 6800 XT, i7-8700K, sin VSync) | P95 Normal (debug) | P95 Bajo (debug) | P95 Normal (release Codex) | P95 Bajo (release Codex) |
| --- | --- | --- | --- | --- |
| 50 contra 300 (360 cuadros) | 7,982 ms | 7,620 ms | 8,986 ms | 6,115 ms |
| 24M Estampida (pico 120 grupos) | 13,592 ms | 12,829 ms | 14,955 ms | 9,120 ms |
| 24M Avalancha (pico 144 grupos) | 16,145 ms | 14,398 ms | 12,088 ms | 11,008 ms |

Queda en **Revisión** únicamente para revalidarlo tras los cambios artísticos de `K02`.

### F04 · Blindaje de progreso y guardado (Revisión)

- [guardado.gd](juego/datos/guardado.gd) y [ejercito_guardado.gd](juego/datos/ejercito_guardado.gd): limpieza automática de archivos `.tmp` / `.bak.tmp` huérfanos tras cierre inesperado, validación real en bytes UTF-8, verificación de lectura de `.bak.tmp` antes de renombrar y preservación estricta del invariante de `B03` (una versión futura firmada bloquea para no sobrescribirla con `.bak`).
- [continuidad.gd](juego/simulacion/continuidad.gd): validación estricta de `vista`, `paso`, `freno` y `rapido` en `_recuperar_v6()`.
- [ausente.gd](juego/simulacion/ausente.gd): saneado de `max_segundos`, bloqueo si `automatizacion.pausado()` está activo y `clampf(..., 0.0, 0.999999)` en `_pendiente`.
- Verificado en [pruebas/f04_blindaje.gd](pruebas/f04_blindaje.gd) (`0 fallos`) y en la batería completa.

### R04 y base cuantitativa de F01 ([pruebas/r04_f01_builds.gd](pruebas/r04_f01_builds.gd))

Mediciones sobre 3 semillas (`19026`, `20261`, `7741`) sin alterar ningún número del juego:

**Las Eras (`Z02`, capital inicial `+35` único verificado en `Z01`):**
- **2 Voluntarios:** 4 compras, hueco máximo **`69,0 s`**, 1.er golpe al muro en **`68,4 s`**, 3 golpes totales, 70 PV finales.
- **+ Exploradora:** 6 compras, hueco máximo **`60,0 s`**, 1.er golpe en **`68,4 s`**, 3 golpes totales, 94 PV finales.

**Matriz de 6 builds (`Z01..Z12` / 24M):**

| Build | Limpia 24M | Zona media | Tiempo medio | Hueco máx. | Golpes Z12 | Oro final medio | Notas |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `pasiva` | 0/3 | Z01 | 40,4 s | 44,0 s | 0,0 | 0 | Cae en Z01 (esperado) |
| `solo_voluntarios` | 0/3 | Z11 | 773,9 s | 69,0 s | 0,0 | 0 | Llega hasta Ciudad Central solo con 2 Voluntarios |
| `sin_estrellas` | 3/3 | Z12 | 959,6 s | 93,0 s | 151,0 | 10 406 | Supera 24M sin Constelación comprando equipo rápido |
| `muro_rafaga` | 3/3 | Z12 | 953,4 s | 112,0 s | 8,0 | 8 809 | Muy segura, gran excedente de oro |
| `dps_perforante` | 3/3 | Z12 | 954,7 s | 98,0 s | 3,0 | 2 005 | La más eficiente contra Z12 |
| `control_napalm` | 3/3 | Z12 | 955,9 s | 100,0 s | 71,0 | 2 095 | Viable y distinta a Ráfaga/Perforante |

**Conclusiones para `F01`:** las tres especialidades funcionan y se diferencian (`3` vs `8` vs `71` golpes en Z12). Los tres ajustes a diseñar tras probarlo con jugador son: (1) reducir los huecos de `60–112 s` sin decisiones, (2) añadir presión real antes del jefe en Aldeas (`Z02`) y sumideros útiles para el oro sobrante en `sin_estrellas` / `muro_rafaga`, y (3) revisar si `solo_voluntarios` debería frenarse antes de `Z11` y si `sin_estrellas` debería requerir Constelación.

### Verificación completa

- Batería completa de **36 pruebas** ejecutada con `& '.\Zona Cero.cmd' --comprobar` el 26 de diciembre de 2026 con **código de salida `0`** (4m14s), incluyendo `F03`, `F04`, `R01/R02`, `F02`, `B03`, `B06`, `C06`, `D05` y `validar_sprites`.

<a id="k01-arte-final"></a>

## K01 · Sustitución artística Nano Banana (cerrada) · 27 de diciembre de 2026

Se sustituyeron al **100 %** todos los activos provisionales pendientes de `K01` con **14 láminas pixel art** generadas en Nano Banana (reemplazo previo de `crecimiento_f6.png`, `hud_ui_f6.png`, `marcos_eras.png` y `telescopio.png` ya hecho en `0.7.1`).

### Sustituidos y verificados

- **4 minijefes provisionales (`1024×256`, `4×1`, mirando a la izquierda, escala uniforme y pies en `y=244`):**
  - [acechador_acciones.png](juego/arte/jefes/acechador_acciones.png) (Z07 · acento `#4DE1C1`, `chroma_leak=0`)
  - [cirujano_acciones.png](juego/arte/jefes/cirujano_acciones.png) (Z08 · acento `#79FF9E`, `chroma_leak=1`)
  - [coloso_acciones.png](juego/arte/jefes/coloso_acciones.png) (Z10 · acento `#C786FF`, `chroma_leak=5`)
  - [matriarca_acciones.png](juego/arte/jefes/matriarca_acciones.png) (Z11 · acento `#FF5CC8`, `chroma_leak=3`)
- **Retratos de minijefes (`384×64`, `6×1`):** [retratos_minijefes.png](juego/arte/jefes/retratos_minijefes.png) conserva intactas las columnas `0–1` (`Escudero`, `Carnicero`) y reconstruye las columnas `2–5` desde los nuevos bustos con el mismo marco pixel art exacto (`0/63` transparente, `1/62` y `4/59` negro `(10,14,22)`, `2..3/60..61` color acento).
- **Hoja VFX unificada (`512×256`, `8×4` = 32 sprites):** [vfx_combate.png](juego/arte/vfx/vfx_combate.png) completo (`magenta_leak=0`, `green_leak_r0r1=0`): 6 fogonazos por clase apuntando a la derecha + 2 chispas de escudo, 6 frames de explosión + 2 ondas expansivas, 4 llamas Napalm + 4 ácido/charcos y 4 subida de nivel + 4 sellado de foco.
- **48 de 48 complementos tácticos (`1024×256`, `8×2`, `128×128` por pieza, apuntando a la derecha):**
  - [complementos_f3.png](juego/arte/defensores/complementos_f3.png): **Voluntario** (fila 0) + **Exploradora** (fila 1).
  - [complementos_f4.png](juego/arte/defensores/complementos_f4.png): **Cazador** (fila 0, `8` píxeles verdes residuales eliminados) + **Soldado** (fila 1, `0` fugas magenta; cierre de contorno izquierdo en guardamanos `(0,0)`).
  - [complementos_f5.png](juego/arte/defensores/complementos_f5.png): **Francotiradora** (fila 0, `0` fugas verdes) + **Comando** (fila 1, `0` fugas verdes).

### Verificación de K01

- Reimportación headless de Godot 4.8: todos los PNG actualizados importados sin errores (`complementos_f3/f4/f5`, `vfx_combate`, 4 hojas de minijefes y `retratos_minijefes`).
- [validar_sprites.gd](pruebas/validar_sprites.gd): código `0` — `0 fallos · 51 recursos auditados · 327 celdas OK · 48/48 anclas + 4/4 vehículos + 4 skins Era + 10 Jefes + 12 Portales + 32 VFX OK · Escaparate 6 pestañas OK`.
- Capturas reales en Vulkan (Radeon RX 6800 XT) del Escaparate `--taller` revisadas visualmente a `1280×720` y `800×450`: `01_minijefes_ataque_1280x720.png`, `02_minijefes_marcha_800x450.png`, `03_vfx_1280x720.png`, `04_voluntario_comps_1280x720.png`, `05_cazador_comps_1280x720.png`, `06_soldado_comps_1280x720.png`, `07_francotiradora_comps_1280x720.png`, `08_comando_comps_1280x720.png` y `09_comando_comps_800x450.png` (cohesión plena, anclajes limpios y cero halos).
- **Entrega en Git:** los 9 PNG, `PLAN_1_0.md`, `GUIA_DE_PRODUCCION.md` y `Plan.html` se integran en `codex/produccion` (`.vscode/` permanece local sin rastrear).

<a id="k02-coherencia-visual"></a>

## K02 y cierre de 0.8 (`K02` + `K03`) · 27 de diciembre de 2026

Sin consumir cuota adicional de Nano Banana, se corrigieron los 6 puntos detectados en la auditoría visual de los 12 escenarios, defensores, horda y jefes, cerrando también **`K03`** (cuya única condición abierta era `K02`). Con esto el hito **`0.8`** queda **completo (`3/3`)**.

### Qué se implementa en K02

- **Limpieza de 3 bocas en canal alfa ([portales_12.png](juego/arte/escenarios/portales_12.png) y [accesos.png](juego/arte/accesos.png)):** el mosaico gris/blanco de `Z01 Aserradero`, `Z03 Mina` y `Z08 Urgencias` estaba codificado en el canal alfa semitransparente; se reemplazó el interior exacto de cada vano por caverna oscura opaca limpia con degradado sutil, preservando faroles, vagonetas y luces fluorescentes (verificado en `qa_portales_k02.png`).
- **Unión de Las Eras (`Z02`), retirada de `_atalaya()` y Exploradora en suelo:**
  - En [aserradero.gd](juego/vista/aserradero.gd) se sustituyó el recorte poligonal `TEJADO` de `aldeas.png` y las vigas `draw_rect` por el **Granero completo con silueta transparente** de `portales_12.png` (`z=1`, `580×435`) con su persiana ajustada (`_persiana.self_modulate.a = 1. if zona in [0, 2] else 0.`), eliminando por completo el corte vertical junto al carro.
  - Se retiró la llamada a `_atalaya()` en `Z02` y `Z03` y se añadió atrezo pixel art (`FAROL` + `CAJA`) en [pasillos.gd](juego/vista/pasillos.gd) coherente con `El Pinar`.
  - En [frente.gd](juego/vista/frente.gd#L827-L828) se bajó la posición de la **Exploradora** en `Z02/Z03` de `Vector2(184, 434)` a `Vector2(168, 578)` para que apoye firmemente en el suelo igual que en `El Pinar`.
- **Portales, laterales y carriles en `Z04–Z12` ([portales_vista.gd](juego/vista/portales_vista.gd), [aserradero.gd](juego/vista/aserradero.gd), [pasillos.gd](juego/vista/pasillos.gd)):** textura radial suave `128×128` cacheada (`glow_tex()`), sombras elípticas suaves de contacto bajo cada portal, escala de portales ajustada (`alto 312/274`, `+18 px`), laterales pegados al margen exterior real (`x=-164` / `x=1542`, opacidad `0.96` sin efecto fantasma) y líneas de carril refinadas (`5.0 px` oscuro suave + discontinua `2.5 px` + catadióptricos `6×3`) sin modificar ninguna constante ni función geométrica.
- **Auras radiales suaves y sombras de contacto ([jefes_vista.gd](juego/vista/jefes_vista.gd), [defensor_evo.gd](juego/vista/defensor_evo.gd)):** se sustituyeron los discos planos `draw_circle` por brillo radial suave `128×128` cacheado y sombras suaves bajo los pies de los 4 jefes regionales y 6 minijefes.

### Verificación de K02 y revalidación de F03

- **Reimportación y sprites:** [validar_sprites.gd](pruebas/validar_sprites.gd) con código `0` — `0 fallos · 51 recursos auditados · 327 celdas OK · 48/48 anclas + 4/4 vehículos + 4 skins Era + 10 Jefes + 12 Portales + 32 VFX OK · Escaparate 6 pestañas OK`.
- **Capturas reales en Vulkan (`800×450`, `1280×720` y `1920×1080`):** revisadas `z01_pinar_1280x720.png`, `z02_eras_{800x450,1280x720,1920x1080}.png`, `z03_presa_1280x720.png`, `z04_piedralba_1280x720.png`, `z07_rioclaro_1280x720.png`, `z08_urgencias_1280x720.png`, `z12_bastion_1920x1080.png`, `taller_jefes_reg_1280x720.png` y `taller_portales_1280x720.png` (cero corte vertical, Exploradora en suelo, 12 portales limpios y auras suaves).
- **Revalidación `F03` a `1920×1080` Vulkan (`--disable-vsync --exigir-p95`, RX 6800 XT):**
  - **Normal (`0 fallos`):** `50×300` media `6,551 ms` / P95 **`9,622 ms`** · `24M estampida` media `10,448 ms` / P95 **`13,986 ms`** · `24M avalancha` media `10,510 ms` / P95 **`12,757 ms`**.
  - **Bajo (`0 fallos`):** `50×300` media `6,032 ms` / P95 **`7,766 ms`** · `24M estampida` media `8,347 ms` / P95 **`9,519 ms`** · `24M avalancha` media `9,367 ms` / P95 **`11,896 ms`**.
- **Batería de pruebas:** pasaron con **`0 fallos`** todas las pruebas ejecutadas relacionadas (`f03_rendimiento`, `pasillos`, `validar_sprites`, `d06_mando`, `r01_r02_revision`, `f02_audio_ajustes`, `f04_blindaje`, `flujo07`, `economia_v07` ×3, `habilidades_v07`, `guardado`, `--prueba-guardado`, `--prueba-paneles`, `combate`, `--prueba-arte`, `--prueba-pinar`, `--prueba-expedicion`, `--prueba-clases`, `--prueba-formacion`, `--prueba-mando`).
- **Incidencia preexistente detectada (no modificada en K02):** `pruebas/campana_v05.gd` falla en `Z12 · Último Bastión` (`4 fallos`) porque su atajo interno (`_salidos`/`_bajas = cantidad`, líneas `155–160`) no actualiza `_perimetro`, introducido en el commit previo `bb29466` (`F03 · Simular 24 millones de infectados individuales`). Por ello `F03` permanece en `Revisión` hasta decidir si actualizar ese atajo de prueba.

Al retomar, consultar el [tablero](Plan.html) y el estado de Git del repositorio de producción. Revisar cambios concurrentes, conservar el juego web y los prototipos y trabajar solo en la tarea acordada. Al cerrar una tarea, registrar evidencia fechada y actualizar el plan y el tablero en la raíz del repositorio. Mantener una referencia de recuperación por entrega.

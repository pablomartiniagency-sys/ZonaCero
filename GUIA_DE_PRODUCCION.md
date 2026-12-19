# Zona Cero · Guía de producción

## Decisiones y continuidad

**19 de diciembre de 2026 · A01.** Se adopta Godot 2D para el proyecto de producción tras las pruebas de Legión. Se conservan por separado la [referencia de diseño web](../Incremental/GUIA_DEL_JUEGO.md), los prototipos y su [plan de trabajo](../ZonaCero-Godot2D/PLAN_1_0.md). El proyecto usa su propio repositorio Git, recursos locales y directorio de usuario `ZonaCero/Produccion`. La aplicación de esta entrega no genera partidas.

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

## Siguiente trabajo

En A06 preparar el primer minuto jugable en Windows sin editor y comprobar si se entiende la compra sin explicación. La apertura actual dura una oleada corta y no guarda progreso. En A06 incluir el catálogo JSON en el paquete exportado y comprobar su lectura desde el ejecutable.

Al retomar, consultar el [tablero](../ZonaCero-Godot2D/Plan.html) y el estado de Git del repositorio de producción. Revisar cambios concurrentes, conservar el juego web y los prototipos y trabajar solo en la tarea acordada. Al cerrar una tarea, registrar evidencia fechada y actualizar el plan y el tablero desde la carpeta de planificación. Mantener una referencia de recuperación por entrega.

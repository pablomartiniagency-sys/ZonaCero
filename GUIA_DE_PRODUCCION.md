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

## Siguiente trabajo

En A04 definir la protección, las bajas y la brecha. La mejora o el segundo Voluntario por 31 monedas corresponden a A05. La apertura actual dura una oleada corta y no guarda progreso. En A06 incluir el catálogo JSON en el paquete exportado y comprobar su lectura desde el ejecutable.

Al retomar, consultar el [tablero](../ZonaCero-Godot2D/Plan.html) y el estado de Git del repositorio de producción. Revisar cambios concurrentes, conservar el juego web y los prototipos y trabajar solo en la tarea acordada. Al cerrar una tarea, registrar evidencia fechada y actualizar el plan y el tablero desde la carpeta de planificación. Mantener una referencia de recuperación por entrega.

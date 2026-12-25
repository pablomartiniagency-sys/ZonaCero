# Zona Cero · Plan de producción 1.0

Propuesta de trabajo del 19 de diciembre de 2026. Abre [el tablero local](Plan.html) para ver el avance. Este archivo es la fuente de las tareas. Los números corresponden a entregas internas propuestas y no fijan una fecha comercial.

**Punto actual · 0.7.1 jugable en Windows.** La campaña enlaza portada (`Continuar` + `Nueva partida`), Campamento vivo de 5 Eras con iluminación real por silueta, Taller en Directo, Gran Constelación renovada, mapa, combate, doce líderes, créditos y una nueva expedición. En la revisión 0.7.1 quedan cerradas R01, R02 y R03, además del pulido visual del Campamento y la Constelación; K03 sigue en revisión y siguen abiertas R04 (prueba de jugador), K01–K02 (en espera de Nano Banana), F01–F05, G01–G04, H01–H02 y E01.

**Siguiente paso propuesto · validar R04 con jugador y retomar K01–K02 cuando vuelva Nano Banana.** Con R01, R02 y R03 cerradas y la batería completa de 33 pruebas en `0 fallos`, no se crea arte nuevo mientras Nano Banana no esté disponible. Cuando esté disponible, cerrar K01–K02 (y con ello K03). F01 y F03 conservan la validación de duración y rendimiento. E06 verifica la campaña interna y E01 sigue abierta antes de G01.

## La partida que queremos entregar

En Windows, en español, el jugador empieza con un Voluntario y termina defendiendo cuatro carriles contra La Reina. Apunta y dispara el pelotón. El jugador decide a quién reclutar, qué mejorar y cuándo invertir a largo plazo. Cada derrota se puede explicar y permite volver más fuerte. Al acabar una campaña de 3 a 6 horas se pueden visitar las doce zonas liberadas y sus 24 lugares reconstruidos. El final tiene valor aunque nunca haya una ampliación.

**Motor de producción.** Zona Cero se desarrolla en Godot 2D en su [propio repositorio](README.md). La web se conserva como referencia de reglas, equilibrio, contenido y pruebas. Los experimentos se mantienen separados. Ningún prototipo se convierte por sí solo en una versión de campaña. Las mediciones corresponden a un único PC.

**Primer objetivo visible.** Abrir un ejecutable, gastar 25 de las 30 monedas en el primer Voluntario, ver el primer disparo y elegir una habilidad al llegar a seis bajas. Después completar El Pinar, caer o sobrevivir al líder, elegir una obra de la base o ahorrar la Veteranía y volver a entrar. Esta experiencia decide si merece la pena producir las otras once zonas con el mismo diseño.

## Cómo trabajaremos

1. Abrir este plan y el registro del último cierre. Elegir la primera tarea disponible del hito activo. Mantener una entrega jugable prioritaria cada vez. Si colaboran varias conversaciones, cada una reserva un código y unos archivos distintos. La integración y el guardado tienen una sola persona responsable por cambio.
2. Antes de programar, escribir el resultado que se verá y cómo se probará. Cada tarea tiene un área y un criterio. Dividir una tarea grande si requiere varias entregas, conservar su identificador en el historial y explicar el cambio de alcance.
3. Pasar de Pendiente a En curso, luego a Revisión y a Cerrada. Bloqueada exige anotar la causa y la acción para resolverla. Si una prueba falla, reabrir la tarea y revisar lo que dependa de ella. El tablero señala las dependencias pendientes.
4. Cerrar solo con el criterio cumplido, una comprobación repetible y evidencia fechada. En cambios visuales, abrir una versión que se pueda jugar, enseñar una captura o vídeo y recoger la valoración del jugador cuando esté disponible. La revisión conjunta de C06 es opcional. Dejar una versión recuperable al completar cada hito. La aprobación del lanzamiento y las acciones externas corresponden al propietario.
5. Terminar cada sesión con el código cerrado, el resultado, la prueba, un enlace para verlo, los bloqueos y el siguiente código. Al completar el hito, jugar de principio a fin su recorrido antes de abrir el siguiente. Los fallos que impidan avanzar, pierdan partidas o dupliquen premios impiden cerrarlo.
6. Actualizar la fila aquí y ejecutar `node plan/generar.cjs` en la carpeta de Godot. Las referencias de cierre usan una fecha AAAA-MM-DD seguida de una ruta relativa a la evidencia. El generador comprueba códigos, dependencias, estados y evidencias. No editar Plan.html a mano.

El avance cuenta entregas verificadas y tareas cerradas. Las tareas tienen tamaños distintos. El recuento no estima horas, coste ni porcentaje de tiempo consumido. Tras las dos primeras entregas podremos estimar el calendario con el tiempo realmente empleado, separando programación, arte y pruebas.

## Decisiones que conviene probar pronto

| Cuándo | Propuesta inicial | Cómo elegir |
| --- | --- | --- |
| Antes de A04 | Inversión común en armadura y tramos que se rompen por carril. Recuperar al descansar a los caídos de una ronda ganada, manteniendo el coste de perder la expedición. | Comparar dos partidas con un hueco visible y otra con recuperación parcial. Elegir la que invite a reforzar sin obligar a reparar manualmente. Registrar la decisión. |
| B03 · 19 dic 2026 | El jugador elige empezar de cero en Godot. Guardado local versionado e independiente. | Continuar en el mismo paso y en pausa, con copia de seguridad. Comparar dos cargas con el combate ininterrumpido sin acceder al navegador. |
| B06 · 20 dic 2026 | Las habilidades del campeón se eligen durante cada intento. Al terminar se invierte Veteranía en la base o se reserva. | El rombo orienta sin gastar. Probar rutas distintas, saldo al reintentar y doble carga. Revisar con la Exploradora el excedente de monedas al final de El Pinar. |
| Antes de C02 | Empezar con caminantes. Introducir cada amenaza nueva cuando pueda conseguirse una respuesta. | Medir si una persona que priorizó tecnología puede recuperarse y entender por qué cayó. |
| Antes de producir los mapas restantes | Un escenario, un líder y una pareja de personajes con calidad final como patrón de coste. | Evaluar legibilidad en plano general, manos y apoyos con zoom, y tiempo real necesario por zona. |
| Antes de E01 | Windows y español como primera plataforma e idioma. Preparar materiales de Steam en paralelo al contenido. | Revisar público objetivo, idiomas, precio, coste y capacidad de soporte. Ninguna compra, alta o publicación está autorizada por este plan. |

## Fuera del compromiso inicial

Reservar para después de la 1.0, según la acogida, la integración de Steam Workshop, el editor de contenido y nuevas campañas. Probar primero identificadores estables y un paquete local de oleadas validado. El coche explosivo queda como candidato si la campaña y sus señales se entienden bien. Logros de Steam, guardado en la nube y la exportación avanzada del diario se valorarán antes de ampliar el alcance. No retrasar el final de campaña por estas propuestas.

## Ruta de entregas

### Técnica · Viabilidad en Godot

Ver el duelo, ampliar el frente y reproducir dos desenlaces con cientos de unidades. Esta fase se contabiliza aparte.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| T01 | Cerrada | Animación | Duelo articulado | Revisar el agarre, los apoyos, la recarga, el zarpazo y la caída en las 828 poses del duelo. | — | 2026-12-19 plan/historial.html#T01 |
| T02 | Cerrada | Combate | Batalla de 50 contra 300 | Ver 350 unidades, bajas, proyectiles y brechas. Reproducir defensa y asedio con desenlaces distintos. | T01 | 2026-12-19 plan/historial.html#T02 |
| T03 | Cerrada | Rendimiento | Mantener 350 vivos a 1080p | Medir carga sostenida por separado de una ronda con bajas. Conservar datos del equipo y tiempos por fotograma. | T02 | 2026-12-19 plan/historial.html#T03 |
| T04 | Cerrada | Rendimiento | Comprobar la resolución nativa | Repetir la carga a 2560 × 1440 y comprobar que el mínimo y el máximo de vivos son 350. | T02 | 2026-12-19 plan/historial.html#T04 |

### 0.1 · El primer disparo

Abrir el juego fuera del editor, contratar al primer Voluntario y notar la diferencia entre ahorrar y mejorar.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| A01 | Cerrada | Dirección | Crear el proyecto de producción | Proyecto Godot 2D independiente, repositorio propio, instrucciones de arranque y versión recuperable. Las tres pruebas y la web siguen abriendo. | T04 | 2026-12-19 plan/historial.html#A01 |
| A02 | Cerrada | Motor | Separar simulación, datos y dibujo | Una misma semilla reproduce los mismos saldos, bajas y tiempos con dibujo a 30, 60 y 120 FPS. Datos versionados de unidad, arma y oleada. | A01 | 2026-12-19 plan/historial.html#A02 |
| A03 | Cerrada | Interfaz | Reclutar al Voluntario | Se ven 75 monedas y una sola clase abajo. Un clic cobra 25 una vez, deja 50 y empieza el fuego automático desde una posición fija. | A02 | 2026-12-19 plan/historial.html#A03 |
| A04 | Cerrada | Combate | Defender un carril | Registrar el criterio de bajas y protección. Caminantes con vida individual golpean hasta morir. Cada bala resuelve una vez incluso si cae su tirador. Se ve la brecha. | A03 | 2026-12-19 plan/historial.html#A04 |
| A05 | Cerrada | Economía | Hacer que la primera compra importe | Poder comprar una mejora o un segundo Voluntario por 31. Comparar dos repeticiones con igual semilla y mostrar el cambio de resultado o daño. | A04 | 2026-12-19 plan/historial.html#A05 |
| A06 | Cerrada | Entrega | Entregar el primer minuto jugable | Un ejecutable para Windows abre sin editor, permite jugar y reiniciar. Mostrar el minuto de juego y registrar si se entiende la compra sin explicación. | A05 | 2026-12-19 plan/historial.html#A06 |

### 0.2 · El Pinar completo

Terminar la primera ronda, sobrevivir o caer, entender el motivo y poder cerrar y volver al juego.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| B01 | Cerrada | Combate | Completar la oleada y el duelo | El aserradero origina la horda. La cámara abre el plano, espera a despejar la barricada y muestra la entrada, aviso y ataque del minijefe. | A06 | 2026-12-19 plan/historial.html#B01 |
| B02 | Cerrada | Campaña | Resolver victoria y derrota | Sellar solo si se vence al líder y se sobrevive a su último golpe. Probar también el golpe simultáneo, el resumen, el descanso y la derrota sin sellado. | B01 | 2026-12-19 plan/historial.html#B02 |
| B03 | Cerrada | Guardado | Volver al mismo combate | Registrar la decisión de importación. Guardar y cargar dos veces en combate, descanso y premio sin duplicar balas, monedas ni recompensas. Recuperar copia si el archivo falla. | B02 | 2026-12-19 plan/historial.html#B03 |
| B04 | Cerrada | Interfaz | Pausar y consultar sin perder terreno | Clases y Habilidades detienen combate y compras. Al cerrarlas se mantiene el estado anterior. Hay resumen automático y detalle opcional del daño. | B03 | 2026-12-20 plan/historial.html#B04 |
| B05 | Cerrada | Arte | Fijar el patrón visual de la campaña | Voluntario y caminante distinguibles, muerte articulada del defensor, disparos legibles, acceso y sellado del aserradero, audio y cámara revisados en general y con zoom. | B02 | 2026-12-20 plan/historial.html#B05 |
| B06 | Cerrada | Entrega | Jugar El Pinar desde cero | Observar una victoria y una derrota en el ejecutable, una salida y una recarga. Anotar primera decisión, tiempo, causa de derrota y coste artístico de la zona. | B04 B05 | 2026-12-20 plan/historial.html#B06 |

### 0.3 · Las tres aldeas

Liberar El Pinar, Las Eras y Valle Verde, derrotar al Leñador y volver más fuerte tras una derrota.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| C01 | Cerrada | Economía | Separar descubrimiento y reclutamiento | La primera liberación da 1 componente y 2 méritos. Descubrir Exploradora cuesta 1 componente. Reclutarla cuesta 160 monedas. El doble clic no compra otra cosa. | B06 | 2026-12-20 plan/historial.html#C01 |
| C02 | Cerrada | Diseño | Presentar la primera amenaza diferente | Definir en qué zona entra el segundo tipo. Probar el acceso económico a su respuesta y dos composiciones frente a la misma oleada. | C01 | 2026-12-20 plan/historial.html#C02 |
| C03 | Cerrada | Campaña | Cerrar la primera región | Las Eras y Valle Verde tienen accesos, oleadas y líderes propios. El Leñador muestra tres fases. Se puede llegar al descanso de la siguiente región. | C02 | 2026-12-20 plan/c03.html |
| C04 | Cerrada | Progresión | Perder, conservar y reintentar | Reiniciar la expedición según la guía. Mantener descubrimientos y avances permanentes. Verificar bonificación de derrota y recuperación ×12 sin duplicaciones ni saltos de avisos. | C03 | 2026-12-20 plan/c06.html#C04 |
| C05 | Cerrada | Mundo | Ver la primera reconstrucción | Visitar el antes y el después de El Pinar, completar la obra al liberar Las Eras y recoger su pasiva una sola vez incluso tras cargar. | C03 | 2026-12-20 plan/c06.html#C05 |
| C06 | Cerrada | Entrega | Completar la prueba de Aldeas | Recorrer desde cero el reclutamiento, la derrota, el regreso, el descubrimiento y la victoria regional. Verificar el guardado entre procesos y preparar un ejecutable con perfil independiente para la revisión conjunta. | C04 C05 | 2026-12-20 plan/c06.html#C06 |
### 0.4 · El ejército y la base

Probar seis clases, construir una defensa especializada y delegar compras sin perder el control de los componentes.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| D01 | Cerrada | Combate | Diferenciar las seis clases | Voluntario, Exploradora, Cazador, Soldado, Francotiradora y Comando tienen silueta, arma, animación y función propias. Probarlos solos y en una formación de 50 contra 300. | C06 | 2026-12-21 plan/d01-3.html |
| D02 | Cerrada | Economía | Trasladar Equipo y especializaciones | Cada clase tiene un núcleo, ramas de atributos, un aspecto definitivo propio y siete piezas con su combinación. Las armas se desbloquean por habilidades. Ráfaga, Perforante y Napalm conservan inversiones y aplican solo la rama activa. Comprobar proyectiles en vuelo. | D01 | 2026-12-21 plan/hito-04.html#D02 |
| D03 | Cerrada | Progresión | Recuperar Veteranía y tecnología | Contrastar las 72 mejoras de Veteranía y 43 de tecnología con la referencia o documentar cambios aprobados. Integrar el árbol de obras. Méritos, doctrinas y niveles persisten una vez. | D01 | 2026-12-21 plan/hito-04.html#D03 |
| D04 | Cerrada | Interfaz | Automatizar y ocultar lo desconocido | Reclutas y encargos gastan solo monedas. El sistema automático nunca elige habilidades ni obras. Probar pausas, saldo insuficiente, cambio de rama y ocultación en análisis, tienda y habilidades. | D02 D03 | 2026-12-21 plan/hito-04.html#D04 |
| D05 | Cerrada | Motor | Simular el tiempo ausente | Comparar una misma semilla activa, acelerada y tras cerrar. Respetar pausa, descanso y modo tranquilo. Documentar diferencias y coste del cálculo prolongado. | D04 | 2026-12-21 plan/hito-04.html#D05 |
| D06 | Cerrada | Arte | Evolucionar de Refugio a Mando | Cambiar la fortificación y la interfaz con el rango. Distinguir daño actual y nivel construido, incluso al cargar. Demostrar las seis clases en una defensa. | D05 | 2026-12-21 plan/hito-04.html#D06 |

### 0.5 · La campaña de principio a fin

Vencer a La Reina, recorrer las cuatro regiones y ver la reconstrucción completa.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| E01 | En curso | Publicación | Preparar la ruta comercial | Dejar inventario de activos y permisos, idiomas, plataforma, precio propuesto, necesidades de la cuenta y materiales de tienda. Verificar los requisitos vigentes antes de fijar fechas. | C06 | Inventario técnico y hoja de ruta visual v0.5 listos; pendiente decisión comercial del propietario |
| E02 | Cerrada | Campaña | Pueblos y dos carriles | Piedralba, San Román y Puerto Viejo jugables. Introducir blindados y su respuesta en el orden probado. Vencer al Incendiario y comprobar los dos carriles. | D06 | 2026-12-23 pruebas/campana_v05.gd |
| E03 | Cerrada | Campaña | Ciudades y tres carriles | Río Claro, Santa Lucía y Costa Norte jugables. Probar mutantes, oleadas especiales y tres fases del Alcaide con avisos legibles. | E02 | 2026-12-23 pruebas/campana_v05.gd |
| E04 | Cerrada | Campaña | Metrópolis y cuatro carriles | Nueva Aurora, Ciudad Central y Último Bastión jugables. Los cuatro carriles intervienen en la superhorda y en las tres fases de La Reina. | E03 | 2026-12-23 pruebas/campana_v05.gd |
| E05 | Cerrada | Mundo | Terminar la reconstrucción | Visitar 12 focos y 24 lugares, comprobar pasivas, rango y cierre de obras. El búnker se convierte en centro de mando tras la victoria. | E04 | 2026-12-23 juego/pruebas/flujo07.gd |
| E06 | Cerrada | Entrega | Verificar la primera campaña completa en local | Desde partida limpia se pueden superar 12 zonas, 8 minijefes y 4 jefes regionales. Probar final, créditos, resumen y otra expedición sin duplicar premios. | E05 | 2026-12-23 juego/pruebas/flujo07.gd |

### 0.6 · Base visual y catálogo unificado

Unificar toda la biblioteca de sprites, anclajes, marcos de eras, jefes, portales, VFX y herramientas de validación (`--taller` y `validar_sprites.gd`) como cimiento estable para construir la jugabilidad de 0.7 y la pasada artística final de 0.8.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| V01 | Cerrada | Arte | Manifiesto, Escaparate y validador | Centralizar recursos en `manifiesto_arte.gd`, abrir `--taller` de 6 pestañas y validar rejillas/transparencias/anclajes automáticamente en `pruebas/validar_sprites.gd`. | D06 | 2026-12-22 pruebas/validar_sprites.gd |
| V02 | Cerrada | Arte | Defensores, evoluciones y horda especial | Normalizar 34 hojas de `Incremental`, animar `Corredor`/`Blindado`/`Mutante` y cablear 6 clases × 8 evoluciones + 48 complementos anclados + Helicóptero y Tanque (`defensor_evo.gd`). | V01 | 2026-12-22 pruebas/validar_sprites.gd |
| V03 | Cerrada | Arte | Marcos de 4 eras, iconos y Jefes Regionales | Integrar 9-slice por era (`ui_era.gd`), iconografía de HUD/Obras/Doctrinas/Constelación y los 4 Jefes Regionales en 4 estados + retratos (`jefes_vista.gd`). | V02 | 2026-12-22 pruebas/validar_sprites.gd |
| V04 | Cerrada | Arte | 12 Portales con sellado, Minijefes y VFX | Integrar los 12 portales sellables (`portales_vista.gd`), laterales, subzonas, comparador `Antes ↔ Después`, 6 Minijefes (`Z04–Z11`) y la hoja unificada `vfx_combate.png`. | V03 | 2026-12-22 pruebas/validar_sprites.gd |
| V05 | Cerrada | Calidad | Consolidar v0.6 y batería `--comprobar` | Reparar regresión C06 y verificar todas las suites de `& '.\Zona Cero.cmd' --comprobar` en Windows con `0 fallos` (51 recursos, 327 celdas) dejando lista la relación de provisionales para 0.8. | V04 | 2026-12-22 pruebas/validar_sprites.gd |

### 0.7 · Núcleo jugable, escalado, pasillos y árboles H

Definir cómo se juega y se disfruta una partida completa: flujo único sin fricción, curva de escalado económico, diseño táctico de pasillos y salidas hacia la base, y árboles de habilidades `H` al nivel del Voluntario para las seis clases.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| J01 | Cerrada | Interfaz | Flujo único y primeros 3 minutos | Unificar `Portada → Campamento → Mapa → Combate → Campamento` en una sola partida guardada, retirar demos de la portada visible, corregir solapamientos de HUD/Constelación e introducir recursos de forma progresiva. | V05 E06 | 2026-12-23 juego/pruebas/flujo07.gd |
| J02 | Cerrada | Diseño | Bucle divertido y curva de escalado | Definir qué hace divertida cada ronda, cómo escala la economía (monedas/componentes/méritos) de Zona 1 a Zona 12 y verificar que cada compra cambia el ritmo de combate y la tensión con el jefe. | J01 | 2026-12-23 pruebas/economia_v07.gd |
| J03 | Cerrada | Campaña | Pasillos, carriles y salidas hacia la base | Diseñar con claridad espacial los pasillos de avance, la boca de salida de zombis desde cada foco/portal y la defensa progresiva hacia la barricada en mapas de 1, 2, 3 y 4 carriles. | J02 | 2026-12-23 pruebas/pasillos.gd |
| J04 | Cerrada | Combate | Árboles `H` de las 5 clases al nivel del Voluntario | Igualar Exploradora, Cazador, Soldado, Francotiradora y Comando a la profundidad de rutas, sinergias, piezas visibles y aspecto definitivo del Voluntario, validando builds distintas en combate real. | J02 | 2026-12-23 pruebas/habilidades_v07.gd |

### 0.7.1 · Revisión de las primeras partidas

Corregir la información que contradice al combate y comprobar cuándo hace falta volver a decidir. Las cuatro tareas nacen de la prueba del 23 de diciembre y siguen abiertas.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | Cerrada | Interfaz | Unificar la resistencia por tramo | Contrastar ficha, precio de la mejora y PV reales al entrar y tras dos cargas en cada era. Separar PV base, bonificaciones y daños. Resolver Refugio 45/14 y Puesto avanzado 65/70 sin alterar el equilibrio por accidente. | J01 | 2026-12-25 pruebas/r01_r02_revision.gd |
| R02 | Cerrada | Combate | Adaptar la ayuda al duelo y a las bajas | Repetir el último golpe del Gigante con un caído. Identificar al superviviente y sus PV, explicar la vacante y retirar la espera del líder cuando ya está presente. Comprobar el aviso de ataque a 800 × 450 y 1280 × 720. | J01 | 2026-12-25 pruebas/r01_r02_revision.gd |
| R03 | Cerrada | Interfaz | Revisar textos y costes del Campamento | Verificar singular y plural con 0, 1 y 2 componentes y méritos, aclarar cuánto falta y corregir el texto de Operaciones. Comprobar también la Constelación. | J01 | 2026-12-24 GUIA_DE_PRODUCCION.md#revision-071 |
| R04 | Pendiente | Diseño | Medir el tiempo entre decisiones en Aldeas | Repetir Las Eras con dos Voluntarios y con Exploradora. Registrar compras, puntos sin gastar, primer daño, bajas y valoración del jugador. Verificar cuándo espera cobrar los bonos iniciales. Llevar resultados a F01 antes de ajustar cifras. | J02 J04 | 2026-12-23 · 198 bajas y ocho puntos sin gastar al llegar al Gigante |

### 0.8 · Revisión gráfica profunda y Base viva

Alcanzar el estándar artístico final con Nano Banana en todo el catálogo visible y convertir el Campamento en una base viva a la que volver tras cada misión.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| K01 | Pendiente | Arte | Sustitución artística Nano Banana de provisionales | Reemplazar con arte pixel-art final los 4 minijefes provisionales (`Acechador`, `Cirujano`, `Coloso`, `Matriarca`), `vfx_combate.png`, los 48 complementos pequeños y los iconos de crecimiento/HUD revisados en `--taller`. | V05 J03 | — |
| K02 | Pendiente | Arte | Revisión gráfica integral y coherencia de píxel | Unificar densidad de píxel, paletas, siluetas, iluminación y acabados en los 12 escenarios, defensores, horda y jefes. Revisar la unión del granero con el campo junto al carro de Las Eras. Validar en `--taller` y en combate a 720p y 1080p. | K01 | 2026-12-23 · Corte vertical en Las Eras |
| K03 | Revisión | Mundo | Base / Campamento vivo entre misiones | Construir la base interactiva a la que se regresa tras cada misión con 4 estaciones diferenciadas, personajes vivos y evolución arquitectónica visible conforme se construyen Obras y se avanza de Era. | J01 K02 | 2026-12-24 · Base viva 5 Eras, personajes Nano Banana, siluetas y Constelación en 0.7.1; pendiente cierre de K02 |

### 0.9 · Audio, ajustes, rendimiento 24M, balance y QA

Cerrar audio completo, menú de ajustes, rendimiento sólido en la superhorda de 24M, equilibrio de campaña, caza de bugs y preparación de candidata de lanzamiento.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| F01 | Pendiente | Equilibrio | Medir la duración real y ajustar combate | Comparar simulaciones y sesiones de jugadores nuevos (objetivo 3 a 6 horas en normal y tranquilo). Ajustar curvas de daño, horda, jefes y estrategias dominantes en las 12 zonas. | J04 R04 K03 | — |
| F02 | Pendiente | Interfaz | Audio completo, ajustes y accesibilidad | Incorporar SFX completos y música por región/jefe junto con menú de Ajustes (volumen, silencio, vibración, movimiento reducido, resolución/pantalla completa y gestión de perfiles a 720p, 1080p y 1440p). | J01 | — |
| F03 | Pendiente | Rendimiento | Verificar el peor frente (24M y 4 carriles) | Medir 50 contra 300, superhorda de 24M en 4 carriles y VFX en el ejecutable. Objetivo P95 ≤ 16,67 ms a 1080p en equipo de referencia y modos gráficos para equipos modestos. | K02 | — |
| F04 | Pendiente | Calidad | Caza de bugs y blindaje de progreso | Cargar versiones anteriores, simular cierre inesperado, copia dañada y tiempo ausente prolongado. Cerrar todos los bugs bloqueantes y verificar cero duplicaciones al cargar dos veces. | F01 F02 F03 | — |
| F05 | Pendiente | Entrega | Completar la beta externa | Preparar una versión privada. Tras autorizar su distribución, recoger pruebas de principio a fin, cerrar fallos bloqueantes y documentar los menores pendientes. | F04 | — |
| G01 | Pendiente | Publicación | Preparar la ficha y los materiales | Descripción, capturas, tráiler de juego real, imágenes de tienda, créditos, soporte e idiomas revisados. Resolver derechos y condiciones comerciales con el propietario. | E01 F05 | — |
| G02 | Pendiente | Publicación | Probar instalación limpia | En otro PC sin editor (paquete Windows / entorno privado de Steam), instalar, arrancar, cerrar, actualizar y recuperar la partida sin errores. | G01 | — |
| G03 | Pendiente | Calidad | Ensayar actualización y recuperación | Congelar una candidata identificable, archivar versión y símbolos necesarios, probar actualizaciones y recuperación de versión y guardado. Cero bloqueos o pérdidas conocidos. | G02 | — |
| G04 | Pendiente | Dirección | Revisar la salida | Comprobar ficha, versión, requisitos vigentes de publicación, revisiones y calendario. Documentar incidencias aceptadas y obtener decisión expresa de lanzamiento. | G03 | — |

### 1.0 · Empaquetado y lanzamiento

Entregar la versión definitiva con icono propio, créditos, instalable limpio en Windows y soporte tras la publicación aprobada.

| Código | Estado | Área | Tarea | Cierre verificable | Requiere | Evidencia o incidencia |
| --- | --- | --- | --- | --- | --- | --- |
| H01 | Pendiente | Publicación | Empaquetar y publicar la versión aprobada | Generar paquete final con `exportar.ps1`, icono ejecutable y créditos, y publicar la versión identificada tras autorización expresa del propietario. | G04 | — |
| H02 | Pendiente | Soporte | Verificar la edición pública | Instalar la entrega pública, jugar la apertura y cargar una partida avanzada. Comprobar canal de soporte, registrar incidencias y preparar la primera revisión. | H01 | — |

## Referencias para la migración

| Trabajo | Referencia | Prueba de continuidad |
| --- | --- | --- |
| Simulación y economía | [Guía web](GUIA_DEL_JUEGO.md), engine.js, progression.js y balance.js | Comparar momentos de la primera partida y estrategias completas. Registrar desvíos deliberados al pasar de PV compartidos a individuales. |
| Combate y animación | [Duelo](plan/historial.html#T01), [Legión](plan/historial.html#T02), proyecto/duelo y proyecto/legion | Mantener las dos escenas de ensayo. La fila de diez carriles de la prueba de carga es independiente de los cuatro carriles finales de campaña. |
| Guardado e interfaz | game.js, journal.js, armory.js, command.js y market.js de la web | Probar las mismas secuencias de acciones y dos cargas. Las claves del navegador quedan aisladas. |
| Escenarios | Galería web original, entrances.js, recovery.js y visits.js | Comparar entrada, horda, líder, sellado, derrota y visita en cada zona. |

## Registro de cierres y decisiones

- 2026-12-19 · T01 a T04. Comprobados el duelo, las dos variantes de Legión y la carga sostenida. En el PC de referencia se midieron 101,6 FPS medios a 1080p y 92,8 a 1440p con 350 vivos. Los cinco perfiles de tiro comparten modelo y falta la caída articulada del soldado.
- 2026-12-19 · Propuesta de producción. Tomar Godot 2D como destino, comenzar por el primer minuto y conservar la web intacta. El alcance comercial y los cambios de diseño se validarán durante las entregas.
- 2026-12-19 · [A01 cerrada](plan/historial.html#A01). Base de producción en Godot 4.8, revisión 11f295a y recuperación comprobada desde restauracion-a01. El juego web y las escenas de laboratorio siguen arrancando. Siguiente tarea disponible A02, separar simulación, datos y dibujo.
- 2026-12-19 · [A02 cerrada](plan/historial.html#A02). Revisión d7cbbc6, catálogo versión 1 y simulación a 60 pasos por segundo. La semilla 19026 termina en el paso 706 con 9 bajas y 59 monedas a 30, 60 y 120 FPS. Recuperación comprobada desde restauracion-a02. Siguiente tarea disponible A03, reclutar al Voluntario.
- 2026-12-19 · [A03 cerrada](plan/historial.html#A03). Revisión 13f351e. Jugar abre la carta del Voluntario con 75 monedas. La compra única deja 50 e inicia el fuego automático desde el puesto fijo. Comprobados el doble clic, los controles de teclado y la recuperación desde restauracion-a03. Siguiente tarea disponible A04, defender un carril.
- 2026-12-19 · [A04 cerrada](plan/historial.html#A04). Revisión 84a6574. Una barricada común con tres tramos protege un carril. Patrulla resiste con 14, 8 y 2 puntos. Asedio abre dos brechas y provoca la derrota. Comprobados el último disparo y la recuperación desde restauracion-a04. Siguiente tarea disponible A05, comparar la primera mejora con un segundo Voluntario.
- 2026-12-19 · [A05 cerrada](plan/historial.html#A05). Revisión 75c59bc. El comparador repite el mismo Asedio al comprar en los segundos 1, 15 y 24. Al inicio compensa la Carabina de 3 monedas. En el segundo 24 solo el refuerzo de 31 salva la defensa. Recuperación comprobada desde restauracion-a05. Siguiente tarea disponible A06, entregar el primer minuto jugable.
- 2026-12-19 · [A06 cerrada](plan/historial.html#A06). Versión 0.1.1, revisión 3565870. El ejecutable de Windows x64 completa la defensa de 78 caminantes, la derrota y el reinicio sin editor. En la primera prueba solo se entendió el reclutamiento inicial. Tras destacar las cartas y los precios, el jugador confirmó que se entiende la segunda compra. Vídeo y recuperación comprobados desde el proyecto y restauracion-a06. Hito 0.1 completado. Siguiente tarea disponible B01, aserradero y duelo con el minijefe.
- 2026-12-19 · [B01 cerrada](plan/historial.html#B01). Revisión bb43d39. El aserradero origina la horda. El Velocista entra tras despejar a los 78 caminantes y alterna cuatro ataques con aviso. El jugador confirma que la entrada impresiona y los ataques se entienden. Verificados el contraataque, los dos desenlaces, el ejecutable y la recuperación desde restauracion-b01. Siguiente tarea disponible B02, sellado, resumen y descanso.
- 2026-12-19 · [B02 cerrada](plan/historial.html#B02). Revisión 79eebd5. El aserradero se sella al sobrevivir al último golpe. El resumen explica el desenlace y permite descansar tras la victoria. El jugador confirma que le gusta el sellado y entiende los dos resúmenes. Verificados el golpe simultáneo, la derrota sin sellado, la versión de Windows y la recuperación de la entrega restauracion-b02. Siguiente tarea disponible B03, guardar y reanudar el combate.
- 2026-12-19 · [B03 cerrada](plan/historial.html#B03). Revisión d5c6ff5. El jugador elige empezar de cero en Godot. Reanudación en pausa, guardado local y copia de seguridad. Doble carga en trece situaciones, incluidos la primera moneda, la última bala, el golpe final, ambos resúmenes y el descanso. Cierre y reapertura de Windows en el paso 3160. Recuperación desde restauracion-b03 verificada. La valoración del jugador sobre los controles queda pendiente. Siguiente tarea disponible B04, pausa en Clases y Habilidades y detalle opcional del daño.
- 2026-12-20 · B04 en curso. Clases, Habilidades y Estadísticas se podrán consultar sin avanzar el reloj ni gastar. Se contrastarán la pausa manual y la automática, el cambio de panel, los totales por soldado y objetivo, ambos finales y la carga desde B03.
- 2026-12-20 · [Primera revisión de B04](plan/historial.html#B04). Revisión f2f6a0c. Clases, Habilidades y Estadísticas conservan la pausa anterior y bloquean las compras. El resumen mantiene el detalle opcional por soldado y objetivo. Verificados ambos finales, la carga de B03, Windows y la recuperación desde restauracion-b04. El jugador indica que cuesta interpretar el daño y las eliminaciones. Se reabre B04 para aclarar el reparto y el último golpe.
- 2026-12-20 · [B04 cerrada con la revisión B04.1](plan/historial.html#B04). Revisión 5cb7c19. Tras la observación del jugador, el panel distingue los puntos de vida quitados de las eliminaciones y explica el último golpe con un caminante de la propia ronda. Comprobados el reparto 9 + 2, el filtro del líder, la doble carga, la limpieza al repetir y la recuperación desde restauracion-b04-1. Siguiente tarea disponible B05, fijar el patrón visual de campaña.
- 2026-12-20 · B05 en curso. Adaptar el movimiento articulado al combate de El Pinar. Revisar fuego, caídas, acceso, sellado, cámara y sonido en plano general y con zoom. Comprobar la simulación y el ejecutable de Windows.
- 2026-12-20 · [B05 cerrada](plan/historial.html#B05). Revisión 5a78f37. El jugador aprueba el movimiento de los combatientes, los disparos y las caídas como referencia de campaña. Probar horda abre el segundo 47 sin guardar. Z alterna los dos planos. Verificados los dos finales, el sonido, el acceso y el cierre del aserradero, el ejecutable y el ZIP de Windows, y la recuperación desde restauracion-b05. Siguiente tarea disponible B06, jugar El Pinar desde cero.
- 2026-12-20 · B06 en curso. Abrir la portada con una partida aislada y recoger la primera decisión sin adelantar la estrategia. Reproducir ambos finales, salir y abrir de nuevo el ejecutable, contrastar tiempos, compras y saldos y estimar el trabajo artístico con sus límites.
- 2026-12-20 · B06 reabierta. El jugador pide decisiones de gasto, habilidades por campeón, una horda más numerosa y progreso entre intentos. Revisar la primera zona y probar reintento, persistencia y premios sin duplicación antes de cerrar.
- 2026-12-20 · [B06 en revisión](plan/historial.html#B06). El jugador valora la dificultad y el árbol del Voluntario en B06.1. En B06.2 elige las mejoras de la base tras la batalla. Verificados ambos finales, la recarga, el ahorro de Veteranía y la recuperación de la revisión 633364d. Queda valorar la orientación del árbol permanente.
- 2026-12-20 · B06.3 en curso. Partir del Voluntario central, abrir tres ramas con bifurcaciones, mostrar los atributos y alcanzar un aspecto definitivo con varias combinaciones. Comprobar la vista previa, el frente, la recarga y el reinicio.
- 2026-12-20 · [B06.3 en revisión](plan/historial.html#B06). Revisión 8a026e3. Tres bifurcaciones, nueve habilidades, consulta de atributos y aspecto Centinela tras cuatro elecciones. El ensayo no guarda. Comprobados el vídeo, el ZIP, dos recargas y la recuperación desde restauracion-b06-3. En 24 recorridos simulados hubo 16 victorias. Revisar la supervivencia de las rutas que abren con Chaleco y Placas.
- 2026-12-20 · B06.4 en curso. Cada habilidad del Voluntario añade equipo visible al personaje. Verificar los cambios en el árbol, en combate, al continuar y al reiniciar. Conservar los atributos y reglas de B06.3.
- 2026-12-20 · [B06.4 en revisión](plan/historial.html#B06). Revisión 395abf7. Nueve habilidades con equipo visible, comparación en Habilidades y tres recorridos de seis etapas en Ver equipo. Comprobados victoria, derrota, recarga, reinicio, ZIP de Windows y recuperación desde restauracion-b06-4. Esperando la valoración visual del jugador. Tras cerrar B06, el siguiente paso es C01, descubrir y reclutar a la Exploradora.
- 2026-12-20 · B06 reabierta. Al jugador le gusta la evolución visible del Voluntario. La progresión por cuatro compras es demasiado superficial para la primera versión. Probar experiencia, reparto de puntos, rutas y efectos en el frente, sin perder el equipo acumulado.
- 2026-12-20 · [B06.5.1 en revisión](plan/historial.html#B06). Revisión d9ac692. Seis subidas de dos puntos, 24 nodos y Centinela tras dos maestrías. En 96 recorridos simulados la hora de reclutar al segundo Voluntario cambió las victorias de 24/24 a 4/24 al prescindir de él. Corregida la devolución de Punta de acero. Comprobados ambos desenlaces, la carga en dos procesos del ZIP de Windows y la recuperación desde restauracion-b06-5. El Pinar sirve como modelo de prueba. Falta validar la progresión con el jugador antes de extenderla. C01 permanece pendiente.
- 2026-12-20 · Prueba visual B06.6 en curso. El jugador valora la mejora de los niveles y las rutas y pide comparar tres combatientes, sus variantes y las piezas de equipo. Revisar siluetas y legibilidad en El Pinar antes de sustituir arte. Las clases futuras siguen fuera de la campaña.
- 2026-12-20 · [B06.6 · Dirección visual aprobada](plan/historial.html#B06). Revisión b484a72. El jugador ha aprobado el estilo del Voluntario, la Exploradora y el Brechador. Taller independiente con 18 variantes, 15 accesorios y 96 montajes transparentes. Probado a 1280 × 720 y 800 × 450. Respaldo restauracion-b06-6. Pendiente contrastar las poses en movimiento con los diseños aprobados. Se mantiene la revisión de B06 y el reclutamiento de campaña sin cambios.
- 2026-12-20 · B06.7 en curso. Animar respiración, puntería, armas, recarga, daño, caída y evolución. Contrastar el frente, el guardado y los dos finales. Volver a la ruta de la 1.0 al cerrar la prueba.
- 2026-12-20 · [B06 cerrada](plan/historial.html#B06). El jugador aprobó los tres soldados en movimiento y pidió pasar a C01. Verificados ambos finales y continuidad en dos procesos del ZIP. Revisión 4452ddd, punto restauracion-b06-7.
- 2026-12-20 · C01 en curso. Primera liberación, méritos, componente y decisión de descubrir y reclutar a la Exploradora. Revisar doble clic, carga y acceso económico.
- 2026-12-20 · [C01 en revisión](plan/historial.html#C01). Revisión 40b5325, punto restauracion-c01. Premio del líder de 18 monedas. La ruta comprobada deja 172 antes de comprar o 157 con una reparación. Verificados doble clic, permanencia del descubrimiento, reserva de la unidad, migración y doble carga. Pendiente la valoración del jugador. La siguiente tarea es C02.
- 2026-12-20 · C01 cerrada tras la aprobación del jugador. [Pruebas](plan/historial.html#C01) y respaldo restauracion-c01.
- 2026-12-20 · C02 en curso. Comparar en la misma oleada el daño a la barricada y la llegada de los corredores, con y sin Exploradora. Comprobar el margen con tres reparaciones antes de presentar la primera amenaza.
- 2026-12-20 · [C02 en revisión](plan/historial.html#C02). Revisión 3ec40d0 y punto restauracion-c02. Corredores en Las Eras a los 21,6 s. Los dos Voluntarios resisten en 24 semillas. La Exploradora evita todos los golpes de corredor con prioridad. Con 127 monedas se alcanza el precio antes del segundo 14,3. Probados ZIP, descanso y retorno sin gastar ni generar premios. Pendiente la valoración visual del jugador. C03 integrará la región completa.
- 2026-12-20 · C02 cerrada con el visto bueno del jugador. [Comparación](plan/historial.html#C02) y respaldo restauracion-c02.
- 2026-12-20 · C03 en curso. Encadenar las tres zonas en campaña, conservar decisiones y probar la carga en cada defensa, el sellado tras sobrevivir y la llegada al descanso de la segunda región.
- 2026-12-20 · [C03 en revisión](plan/c03.html). Revisión 441ee1d y restauracion-c03 comprobada. Las tres defensas enlazadas, el granero, la mina, los líderes y el descanso de Piedralba funcionan en el ZIP de Windows. Doble carga sin duplicar recompensas y derrota sin sellado.
- 2026-12-20 · [C03 cerrada](plan/c03.html). El jugador entiende las tres fases del Leñador y el cierre. Quedan por equilibrar la economía y la dificultad. Siguiente tarea propuesta C04, derrota, conservación del progreso y recuperación ×12.
- 2026-12-20 · [C04 cerrada](plan/c06.html#C04). Bonificación de derrota, progreso permanente, doble carga al reintentar y regreso ×12 con freno ante decisiones y duelos. Mismo resultado a 30, 60 y 120 Hz.
- 2026-12-20 · [C05 cerrada](plan/c06.html#C05). Cabaña y torre visitables. Se puede aplazar la recogida del Taller del Pinar y activarlo una sola vez desde el intento siguiente.
- 2026-12-21 · [D02 cerrada](plan/hito-04.html#D02). Catálogo de 6 clases (`equipo.gd`), simulación (`armamento.gd`) e instantánea inmutable de proyectiles en `galeria.gd` + panel pausable en `--campo` (`E`). Verificados `+350 %`, 6 combinaciones, armas por habilidades, 6 aspectos definitivos, cambio gratuito entre Ráfaga/Perforante/Napalm, proyectiles en vuelo a 30/60/120 Hz y persistencia sin corrupción. Siguiente tarea: D03, Veteranía y tecnología.
- 2026-12-21 · [D03 cerrada](plan/hito-04.html#D03). Contrastadas e implementadas las 72 mejoras de Veteranía (`veterania.gd`), 43 mejoras de Tecnología con 4 Doctrinas (`tecnologia.gd`) y la integración del árbol de obras (`base.gd`) en `maestria.gd`. Comprobados saldos derivados, cambio gratuito de doctrina, aplicación única por clase y dos cargas consecutivas sin duplicación en `pruebas/d03_progresion.gd`. Siguiente tarea: D04, automatización y ocultación.
- 2026-12-21 · [D04 cerrada](plan/hito-04.html#D04). Implementados `descubrimiento.gd` y `automatizacion.gd`. Verificado en `pruebas/d04_auto.gd` (0 fallos): gasto exclusivo de monedas, cero consumo automático de componentes/méritos/habilidades/obras, pausa en Clases/Habilidades con restauración, saldo insuficiente, doble clic seguro, cancelación de encargos al cambiar de rama y ocultación estricta en barra, Clases, Habilidades, Análisis, Tienda y vistas previas. Siguiente tarea: D05, simular el tiempo ausente.
- 2026-12-21 · [D05 cerrada](plan/hito-04.html#D05). Implementado `ausente.gd` y soporte de modo tranquilo en `partida.gd`. Comprobado en `pruebas/d05_ausente.gd` (0 fallos): misma semilla idéntica en activa (60 Hz), acelerada (×12) y ausente; respeto de pausa, paneles, descanso y modo tranquilo; coste medido de 176,3 ms (10 min), 1,06 s (1 h) y 4,37 s (4 h). Siguiente tarea: D06, evolución de Refugio a Mando.
- 2026-12-21 · [D06 cerrada](plan/hito-04.html#D06). Hito `0.4 · El ejército y la base` completado (6/6). Implementados `mando.gd` (4 eras Refugio→Mando y 8 rangos Recluta→General), `defensa_mando.gd` y escena interactiva `inicio/mando.gd` (`--mando`). Verificados en `pruebas/d06_mando.gd` y `--prueba-mando` (0 fallos a `800×450` y `1280×720`): distinción estricta entre nivel construido y daño actual tras doble carga, y defensa conjunta determinista de las 6 clases a 30/60/120 Hz. Siguiente hito disponible: `0.5 · La campaña de principio a fin` (E01/E02).
- 2026-12-20 · [C06 cerrada](plan/c06.html#C06). El propietario ha pedido completar el bloque antes de la revisión conjunta. Se sustituye la condición de un jugador externo por el recorrido reproducible de toda la región y una copia independiente para jugar. Dos procesos de Windows recuperan el mismo estado. No se ha realizado una prueba humana externa. C completa. Continúa D01.
- 2026-12-21 · [D01 cerrada](plan/d01.html). Seis clases en el campo de tiro con selección de blanco, disparo, recarga y caída. ZIP probado a dos resoluciones y campaña verificada. El jugador confirma que distingue bien las seis clases y aprueba el estilo visual. El siguiente paso es D02, Equipo y especializaciones.
- 2026-12-21 · [D01.1 · El último puesto](plan/d01-1.html). El jugador pide otra ronda visual antes de D02. El campo reúne las seis clases en diez filas de cinco, permite acercar la cámara y simula defensa y asedio contra 300 zombis. En la campaña mejora la colocación del pelotón en la atalaya. Queda por valorar la formación en movimiento.
- 2026-12-21 · [D01.2 · Personajes en combate](plan/d01-2.html). El jugador pide pulir las figuras dentro del juego antes de D02. Mejoradas las siluetas de las seis clases, el contraste de la horda y el apoyo de rodilla en formación y en campaña. El comparador muestra los mismos pasos de D01.1 y D01.2.
- 2026-12-21 · [D01.3 · Compañeros](plan/d01-3.html). Cada puesto de la formación conserva su propio rostro. Se añaden gestos de guardia, recargas a cubierto y una vista por clase. En campaña se distinguen los dos Voluntarios y la Exploradora. Los sacos de Puntal reflejan el estado del tramo.
- 2026-12-21 · Revisión de D01 tras Compañeros. Ajustados el perfil del primer recluta, la luz del disparo y la altura de los sacos. Se conserva la variedad existente. Prueba en el código con `--primera-linea`, sin guardado.
- 2026-12-21 · Revisión de D01 en El Pinar. Se sustituye el montón de sacos del soldado por un refuerzo de cada tramo. La madera, las placas y la rotura comparten dibujo con el ensayo de formación. Verificado en los dos planos.
- 2026-12-21 · Revisión de D01 centrada en un Voluntario. Se cubre desde el reclutamiento, el árbol muestra el destino de las primeras rutas y la carta anticipa cuánta vida recuperará el muro. Comprobada la campaña en dos resoluciones. Pendiente valorar la sesión en juego antes de pasar a D02.
- 2026-12-21 · D01 · [Revisión 02 del Voluntario](plan/combate-voluntario.mp4). Pistola y Carabina con retroceso diferenciado, recarga a cubierto y continuidad entre los impactos de una misma bala. El caminante reacciona al daño antes de recuperarse o caer. Prueba aislada con un Voluntario incorporada al lanzador. Pendiente valoración del jugador.
- 2026-12-22 · Versión 0.5 en revisión (`E02`–`E06` implementadas y publicadas en rama `codex/produccion`). Añadidos Campamento con hoguera, Gran Constelación de 28 estrellas + 6 puentes, obras del Campamento exclusivas con Componentes (`mejoras_campamento.gd`), árboles de habilidades de las 6 clases en `H`, campaña continua de 12 zonas y 4 regiones de 1 a 4 carriles (`campana_mundial.gd`, guardado `v6`), fondos pixel art de Pueblos, Ciudades y Metrópolis, sprite de La Reina (`reina_jefe.png`), reconstrucción 24/24 + 12 pasivas + `Búnker → Centro de Mando`, pantalla de Victoria/Créditos, escala panorámica multi-carril, eventos de oleada (`AVALANCHA`, `ESTAMPIDA`, `MURO DE CARNE`) con `zombis/s` y sprites pixel art dedicados de Corredor, Blindado y Mutante. Verificado en `pruebas/campana_v05.gd` y batería de regresión (`0 fallos` a `1280×720` y `800×450`).
- 2026-12-22 · **Versión 0.6 cerrada (`V01`–`V05` cerradas) y nueva hoja de ruta aprobada (`0.6 → 0.7 → 0.8 → 0.9 → 1.0`).** Completadas las Fases 0–9 de consolidación visual e infraestructura: manifiesto central (`juego/datos/manifiesto_arte.gd`), Escaparate `--taller` de 6 pestañas (`juego/inicio/taller_visual.gd`), validador `pruebas/validar_sprites.gd` (**51 recursos auditados · 327 celdas OK · 48/48 anclas + 4/4 vehículos**), 34 hojas normalizadas de `Incremental`, horda especial animada, 6 clases × 8 evoluciones + 48 complementos anclados (`defensor_evo.gd`), marcos 9-slice de 4 eras e iconografía (`ui_era.gd`), 4 Jefes Regionales en 4 estados + retratos (`jefes_vista.gd`), 12 Portales con sellado + laterales + comparador `Antes ↔ Después` (`portales_vista.gd`), 6 Minijefes (`Z04–Z11`), hoja VFX unificada (`vfx_combate.gd`) y reparación de la regresión C06. Batería completa `& '.\Zona Cero.cmd' --comprobar` verificada en Windows por el propietario con **`0 fallos`** en todas las suites. Los activos provisionales/scripted (4 minijefes `Acechador`/`Cirujano`/`Coloso`/`Matriarca`, `vfx_combate.png`, complementos pequeños e iconos a refinar) quedan listados explícitamente en `GUIA_DE_PRODUCCION.md` para su sustitución artística con Nano Banana en **0.8**. Se reorganiza el tramo final a petición del jugador: **0.7** (núcleo jugable, escalado, pasillos/salidas y árboles `H`), **0.8** (revisión gráfica profunda + Base viva), **0.9** (audio, ajustes, rendimiento 24M, balance y QA) y **1.0** (empaquetado y lanzamiento).
- 2026-12-23 · **[0.7 · 1cc5ab4](https://github.com/pablomartiniagency-sys/ZonaCero/commit/1cc5ab4bc28ef6c3781da0ecc9b0e31de994b1ac) · J01–J04 y E02–E06 cerradas.** [Recorrido de la campaña](juego/pruebas/flujo07.gd), [comparación de estrategias](pruebas/economia_v07.gd), [doce salidas](pruebas/pasillos.gd) y [árboles de las cinco clases](pruebas/habilidades_v07.gd). Verificados el reintento, la doble carga hasta el duelo con la Reina y tras los créditos, la reconstrucción, el cambio de expedición y las 32 comprobaciones del lanzador. La comprobación de campaña E06 se separa de la decisión comercial E01, que mantiene su lugar antes de G01.
- 2026-12-23 · **Revisión propuesta para la 0.7.1.** La [sesión con jugador](GUIA_DE_PRODUCCION.md#prueba-jugador-07) abre R01–R04. La unión del granero con el campo se revisará en K02. Una partida en Aldeas no permite concluir que la dificultad sea adecuada ni estimar la duración de la campaña.
- 2026-12-24 · **Revisión 0.7.1 · Campamento vivo, siluetas interactivas, Gran Constelación y portada.** [Detalle y capturas](GUIA_DE_PRODUCCION.md#revision-071). Se cierra **R03** (singular/plural en Componentes, Méritos y avisos de coste, y texto `"a Centro de Operaciones"`), avanza **R01** (`65 → 70 PV/tramo` y PV efectivos en Taller lateral) y pasa **K03** a **Revisión** (5 Eras Nano Banana, personajes vivos animados, Ingeniero, perro, máscaras/shader de silueta sin circulitos fijos, evolución en directo desde Era 0 con bloqueo de gasto en Eras ya alcanzadas por campaña, fondo astrolábico de la Gran Constelación y botones `Continuar` + `Nueva partida` con respaldo). Siguen abiertas R01 (contraste 45/14 y doble carga), R02, R04, K01–K02, F01–F05, G01–G04, H01–H02 y E01.
- 2026-12-25 · **Revisión 0.7.1 · Pulido visual del Campamento/Constelación y cierre de R01 y R02.** [Detalle](GUIA_DE_PRODUCCION.md#revision-071). Se integra el pulido quirúrgico del Campamento y la Gran Constelación (commit `698cd1b`: máscaras exactas por píxel, luces radiales suaves, eliminación de stickers `!` y caja flotante sobre los pinos). Se cierra **R01** (`ERAS[0].resistencia_base` `45 → 14` alineado con `pinar.json` sin alterar el equilibrio de Aldeas, `desglose_muro()` separando base/bonos/daño en Taller lateral, Taller completo y Clases, más singular/plural restante y doble carga v6 en las 4 eras). Se cierra **R02** (`Marcador.resumen_peloton()` sin `"0 + 25 PV"`, `BarraTactica.texto_ayuda_refuerzo()` contextual durante el duelo y el último golpe del líder explicando la vacante, y ajuste del aviso de ataque en `velocista.gd`). Verificados con [pruebas/r01_r02_revision.gd](pruebas/r01_r02_revision.gd), capturas Vulkan a `800×450` y `1280×720` y la batería completa `& '.\Zona Cero.cmd' --comprobar` (33 pruebas, `0 fallos`). K01–K02 quedan pausadas sin crear arte provisional hasta que Nano Banana vuelva a tener capacidad; R04 sigue pendiente de sesión con jugador.

# Zona Cero · Guía de diseño y continuidad

> Referencia de diseño de la versión web. Los nombres de archivos JavaScript y los ajustes de equilibrio pertenecen a esa versión. Para saber qué funciona ya en Godot consulta [la guía de producción](GUIA_DE_PRODUCCION.md).

**Base del proyecto · 17 de diciembre de 2026**
Documento interno de diseño. Contiene detalles del final de la campaña.

> Empiezas con dinero para reclutar a un voluntario en una aldea abandonada. Horas después, tu pelotón defiende cuatro carriles frente a la última horda. Al volver al mapa puedes reconocer el lugar donde empezaste y ver cómo ha vuelto la vida.

**Zona Cero** es un juego incremental de defensa contra zombis, en español, con combate automático y un final alcanzable. La meta es liberar a la humanidad y ver cómo se reconstruye el mundo. Queremos que resulte agradable tanto dejar al pelotón trabajando como pasar un rato calculando qué combinación de mejoras funciona mejor.

Esta guía recoge las decisiones de diseño y el motivo de cada una. Las cifras describen la versión actual y se pueden ajustar al probarla. Los valores que ejecuta el juego están en progression.js y engine.js.

## 1. Qué debe sentir el jugador

**Dirección del proyecto.** De un Voluntario a un ejército de supervivientes y soldados contra una horda, en pixel art 2D detallado. Queremos mostrar tantos combatientes de ambos bandos como permitan la fluidez y la claridad del frente. Incluso en el último mapa se debe distinguir quién dispara, quién alcanza la barricada y dónde empieza a ceder la defensa.

**Qué significa «relajado».** El jugador piensa y compra. El pelotón apunta, elige blancos y dispara por su cuenta. La batalla puede ser intensa y difícil. La derrota debe poder explicarse por la composición o el desgaste de la defensa y orientar la siguiente compra. Mantener el modo tranquilo como opción aparte.

**Publicación y comunidad.** Queremos terminar una campaña completa para Steam y darle continuidad comercial si encuentra público. Nos interesa que la comunidad pueda añadir contenido mediante Steam Workshop si hay demanda. La tecnología de escritorio y la integración de Workshop siguen abiertas. Como preparación, se propone probar paquetes locales de oleadas con identificadores estables, versión y datos validados antes de integrar la distribución por Steam.

| Principio | Cómo se reconoce al jugar |
|---|---|
| Puedo apartar la vista | El pelotón combate solo. Puedo automatizar compras, dejar un encargo y decidir si quiero parar entre rondas. |
| Quiero saber qué viene después | Una clase desconocida muestra un candado y el coste de descubrirla. Su identidad sigue siendo una sorpresa. |
| Mi decisión cambia lo que veo | Al mejorar una clase cambian su equipo y sus disparos. Al recuperar terreno cambian los edificios y la propia interfaz. |
| Entiendo por qué he perdido | Antes del jefe puedo consultar el riesgo y la vida del equipo. Al caer veo el resumen, lo que conservo y cómo preparar el regreso. |
| Puedo profundizar cuando quiera | Las cifras detalladas son opcionales. Quien quiera optimizar puede consultar perforación, fuego, blindaje y aportación por clase. |

Una buena mejora ofrece una decisión que se entiende de un vistazo. Si obliga a vigilar la pantalla cada pocos segundos, revisemos qué puede resolver el pelotón por su cuenta.

## 2. La primera partida

1. **Reclutar.** Empiezas con 75 monedas y solo conoces al Voluntario. Al reclutarlo por 25 comienza el combate. Los soldados mantienen su posición.
2. **Probar el árbol.** Quedan 50 monedas. Carabina, Chaleco civil y Punto rojo cuestan juntos 8. Un segundo Voluntario cuesta 31. Esta diferencia invita a experimentar con el primero antes de llenar el campo de soldados.
3. **Sobrevivir.** Cada zombi que alcanza la barricada vivo sigue golpeando hasta que lo eliminas. Los siguientes se suman a la pelea. Si el equipo actual va a caer, el reloj indica cuánto tiempo queda para reforzarlo. La cámara abre el encuadre al llegar la horda. Al terminar el contador, el pelotón despeja la barricada antes de enfrentarse al minijefe y su posible contraataque.
4. **Descansar.** Si sobrevives, recibes el premio y ves el cierre de ronda. En el descanso puedes gastar todo el saldo disponible y preparar la siguiente defensa sin que corra el reloj.
5. **Descubrir.** La primera liberación da un componente y dos méritos de Veteranía. Gastarlo revela la siguiente clase de forma permanente. Su primera unidad cuesta 160 monedas. Puedes dejar esa compra para más adelante.
6. **Volver al mapa.** Al liberar otra zona termina la reconstrucción de la anterior. Puedes visitarla, comparar el antes y el después y recoger su primera pasiva.

La primera ronda debe dar tiempo para ver disparar al Voluntario, abrir el árbol y probar mejoras. Si al ajustar precios desaparece esa oportunidad, hay que revisar también el ritmo de la oleada.

## 3. Economía y permanencia

**Desbloquear una clase y reclutar una unidad son dos decisiones distintas.** La primera descubre contenido para todas las expediciones. La segunda añade un soldado al pelotón actual.

| Acción | Se paga con | Qué se conserva al volver a empezar |
|---|---|---|
| Descubrir la siguiente clase | Componentes, una vez | La clase y su retrato. Se mantiene la ronda mínima de reclutamiento. |
| Reclutar una o varias unidades | Monedas, desde la primera unidad | El acceso a la clase. El equipo se vuelve a formar. |
| Comprar armas, curación, equipo y maestrías | Monedas | Estas compras duran una expedición. |
| Aprender una mejora de Veteranía | Méritos del pelotón | Los niveles de cada clase, las mejoras descubiertas y los méritos sin gastar. |
| Elegir o cambiar de especialidad | Gratis al completar el árbol básico | Durante esa expedición se recuerdan las compras de cada rama. |
| Investigar tecnología y proyectos | Componentes | Los niveles de Base y todas las investigaciones de las cuatro ramas. |
| Cambiar de doctrina | Gratis en la tienda | La doctrina activa y las demás en reserva. |
| Reconstruir y recoger pasivas | Liberar zonas y recoger el objeto | Lugares reconstruidos, pasivas activas y objetos pendientes. |

### Cómo mantener el descubrimiento

- Solo el Voluntario empieza desbloqueado. Las otras cinco clases se descubren por orden. Sus costes actuales son 1, 2, 3, 4 y 5 componentes. Se pueden reclutar desde las rondas 1, 2, 4, 6 y 8 respectivamente, si ya se han descubierto.
- La barra de **Reclutar** va abajo y solo muestra clases conocidas. El panel **Clases** indica los dos precios, el progreso y la ronda necesaria. Ocultar también las identidades en habilidades, análisis y vistas previas.
- El engranaje azul representa la moneda. Los personajes usan los retratos de equipo.png, sin componentes en las manos. Las imágenes de antiguos contratos son material histórico.
- Solo el jugador gasta componentes. La automatización puede reclutar con monedas y comprar armas. Abrir **Clases** o **Habilidades** pausa el combate y las compras automáticas. Un doble clic al revelar una clase debe dejar las monedas intactas.
- Hay una recompensa independiente al final del juego. La pasiva Radio del bastión permite empezar con un Voluntario. Ningún desbloqueo de clase concede refuerzos gratis.

### De dónde sale el progreso

Cada baja da una moneda. Los líderes añaden un premio al terminar la ronda. Las primeras liberaciones entregan en total **19 componentes**, incluidos los de las victorias regionales. Descubrir las cinco clases cuesta **15**. Quien priorice tecnología tardará más en completar el pelotón. Esa elección es parte del juego.

**Méritos.** Cada zona liberada por primera vez da 2, cada derrota da 3 y cada victoria final da 6 adicionales. El jugador los reparte manualmente entre las clases conocidas en Habilidades → Veteranía. El saldo se calcula con el máximo de zonas liberadas, los premios de fin de expedición y el coste acumulado de las ramas. Las partidas anteriores reciben los méritos correspondientes a las zonas ya liberadas una sola vez.

**Al caer**, se pierde todo el saldo de monedas y se obtiene un componente por ronda alcanzada, incluida la de la derrota. Se vuelve a la ronda 1 con el capital inicial del depósito y las bonificaciones permanentes. Se mantienen los desbloqueos, la tecnología, los componentes restantes, las medallas y la reconstrucción. Las rondas ya alcanzadas se recorren a velocidad ×12 hasta superar el punto de la caída.

**Al ganar**, el resumen cierra la campaña. Si se empieza otra, se conservan los avances permanentes y se vuelve al capital inicial. Tras liberar las doce zonas, cada minijefe entrega 2 componentes y cada jefe regional, 4. Así se puede completar el árbol sin buscar derrotas.

### Cómo elegir una inversión

La tienda abre al superar la ronda. Saltar el descanso también salta la tienda. Tras la victoria final quedan las inversiones permanentes. El árbol de Componentes tiene **43 mejoras**. Base reúne los 12 niveles que dan puntos de rango y los 7 proyectos originales. Las demás ramas dependen de la mejor zona liberada entre todas las expediciones. Las compras de una rama no exigen haber completado Base ni haber descubierto una clase.

| Rama | Se abre al superar | Dos caminos | Doctrina final | Ronda mínima para la doctrina |
|---|---|---|---|---|
| Sanidad | 2 · Las Eras | Vida y armadura o curación | Evacuación reduce un 30 % el daño de los contraataques | 6 |
| Balística | 3 · Valle Verde | Perforación o daño y fuego | Caza mayor suma un 25 % de daño durante los duelos | 8 |
| Logística | 4 · Piedralba | Armería y habilidades o reclutas y capital | Recuperación suma un 50 % al premio de los líderes | 9 |
| Tácticas | 6 · Puerto Viejo | Control de carriles o especialización | Fuego en línea atraviesa un blanco adicional | 12 |

Cada rama nueva cuesta 10 componentes. La entrada cuesta 1, cada camino cuesta 1 y luego 2, y la doctrina cuesta 3 tras completar ambos caminos. Solo hay una doctrina activa. La primera se equipa al investigar y las siguientes se guardan en reserva hasta que el jugador las seleccione. Cambiar es gratis en la tienda. La previsión usa una copia de la partida. Los premios cobrados se conservan aunque cambie la doctrina.

## 4. Campaña, hordas y cámara

### Dirección acordada para el próximo combate · pendiente de implementación

- **Desgaste del ejército.** Cada soldado y cada zombi tendrán vida propia. Cuando cae un defensor, se ve el hueco y cesan sus próximos disparos. Queda por decidir cómo se recuperan las bajas y qué se conserva al pasar de ronda.
- **Proyectiles individuales.** Cada bala tendrá un recorrido y un final propios. Se propone que conserve el daño y la perforación que le quedan, incluso si cae quien la disparó. Un impacto se resuelve una sola vez en la simulación, también al reanudar la partida.
- **Enemigos y compras.** En los primeros mapas habrá un único tipo de zombi común. Después, cada enemigo nuevo planteará un problema que una tropa al alcance del jugador resuelva especialmente bien. Comprobar el coste real de descubrirla y reclutarla. Mantener ocultas las clases futuras. Quedan por fijar los mapas de introducción, incluidas las estampidas y las escoltas de los líderes.
- **Fortificación.** Los ataques desgastarán la protección. Al mejorar la armadura, la barricada crecerá hasta parecer una base militar. Se debe distinguir el nivel construido del daño recibido. Sigue abierta la elección entre una defensa común y protecciones individuales. Como prueba se propone una mejora común con tramos que se rompen por carril, sin exigir reparaciones manuales durante el ataque.

**Evento propuesto.** Un coche lleno de zombis irrumpe en una oleada. Si alcanza la defensa, explota y causa mucho daño. Probar un aviso y fuego automático contra el vehículo para que el resultado dependa de la preparación del ejército.

### Combate que funciona hoy

El motor aún comparte los PV del pelotón y agrupa las descargas por clase. La primera línea de atacantes ya tiene PV individuales. El resto de la columna ilustra la batalla. En la primera aldea aún pueden salir corredores durante la Estampida. Las reglas y límites siguientes describen esta versión.

En modo normal hay un **cerco** en el primer asalto a las rondas 6, 9 y 12. Aumenta la amenaza y el daño que puede sufrir el pelotón. La Munición experimental debilita ambos efectos hasta eliminarlos a nivel 5. Si se pierde, el pelotón reconoce el terreno y en el siguiente intento se enfrenta a la amenaza ordinaria de esa ronda. Se puede sobrevivir desde el primer intento con suficiente fuerza o vida. El modo tranquilo queda libre de cercos.

Cada región añade un carril. El equipo se reparte automáticamente. Los carriles sin cubrir elevan la amenaza y dan valor a reclutar refuerzos o invertir en Dispersión.

| Rondas | Región | Carriles | Jefe regional |
|---|---|---|---|
| 1–3 | Aldeas | 1 | El Leñador |
| 4–6 | Pueblos | 2 | El Incendiario |
| 7–9 | Ciudades | 3 | El Alcaide |
| 10–12 | Metrópolis | 4 | La Reina |

**Secuencia de una ronda**
Limpieza → horda visible → despejar los atacantes restantes → salida del líder por el foco → duelo y golpe final → sellado si sobrevive el pelotón → descanso o victoria final. Si cae el pelotón, se muestra la derrota sin sellar el foco.

- La horda entra al 80 % de la limpieza, o al 70 % en rondas de jefe regional. Combina grupos de zombis con corredores, policías blindados y mutantes gigantes a medida que avanza la campaña.
- Durante la limpieza debe verse un flujo continuo. Los refuerzos parten de un acceso fijo más allá del encuadre. Los zombis cruzan deprisa el fondo de la carretera y acortan el paso cerca de la defensa. Los corredores pueden adelantar incluso durante la patrulla y siguen abalanzándose contra las defensas al llegar. En pantallas estrechas se limita la cantidad simultánea para mantener legibles los disparos.
- **Origen de la horda.** Al comenzar la horda final se abre el plano hasta mostrar el edificio y la salida de los enemigos por todos los carriles. Se mantiene la vista completa hasta el duelo. El panel identifica el lugar mientras no haya un aviso de ataque o perjuicio. entrances.js comparte las coordenadas del umbral con la cámara y el combate. Los enemigos en espera dentro del edificio quedan fuera de la línea de tiro. Ver pruebas de accesos y corredores.
- En orden de campaña, las aldeas tienen aserradero, granero y mina. Los pueblos tienen puerta de la villa, mercado y almacén del muelle. Las ciudades tienen paso del puente, acceso de ambulancias y aparcamiento. La metrópolis tiene metro, estación central y búnker.
- Durante la limpieza, la **Avalancha** llena todos los carriles durante 11 s y la **Estampida** lanza corredores que adelantan al resto durante 9 s. Desde Río Claro (zona 7), el **Muro de carne** añade 12 s de mutantes seguidos de caminantes. Cada ataque se anuncia 2 s antes mediante un icono, un sonido y la apertura de la cámara. Siguen entrando refuerzos por detrás aunque el frente se atasque.
- El primer aviso de estos grupos llega a los 12 s de combate. Se repite cada 34 s en aldeas, 38 s en pueblos y 42 s en el resto de zonas, alternando el tipo de ataque. El reloj de la ronda permite reanudar al cargar sin acumular avisos. La horda final y el líder tienen prioridad. Los ataques intermedios son automáticos y mantienen el balance de campaña. Ver pruebas de intensidad.
- Para ajustar la sensación de presión, modificar la llegada y el movimiento en firefight.js y comprobar el primer minuto y los cuatro carriles con las pruebas de flujo. Los enemigos dibujados son una muestra del combate. Las bajas de campaña, las monedas y el daño al pelotón se calculan en el motor.
- Hay ocho minijefes y cuatro jefes regionales. Los regionales pasan por tres fases. En el Último Bastión, la superhorda y La Reina deben aprovechar los cuatro carriles y dejar tiempo para distinguir las fases.
- La vida máxima suma los PV de los reclutas y sus mejoras. Los impactos descuentan PV del fondo común. La defensa suficiente bloquea el ácido y los ataques del líder. El modo tranquilo evita el daño y los perjuicios.
- **Zarpazos por contacto.** Cada atacante de primera línea tiene carril, distancia, velocidad y PV propios. Golpea al llegar y permanece en la barricada hasta que el pelotón lo mata. Cada caminante repite el golpe cada segundo de combate, cada corredor a los 0,8 s, cada blindado a los 1,4 s y cada mutante a los 1,6 s. Si coinciden un disparo y un zarpazo, se resuelve primero el disparo. Eliminar al zombi antes de que llegue evita todo su daño.
- **Acumulación.** Las nuevas filas se suman a los supervivientes sin restaurar sus PV ni reiniciar las recargas. El pelotón dispara primero a quienes llegaron antes. El contador junto al corazón indica cuántos atacan la barricada y el aviso muestra los golpes y el daño. Los atacantes vivos conservan su próximo golpe al guardar. Al abrir un guardado de la versión anterior se respeta el primer golpe ya cobrado y se inicia la espera para el siguiente.
- **Final de horda.** Al completar el contador dejan de entrar refuerzos. Si quedan atacantes, aparece «Despeja la barricada». Siguen luchando hasta morir o derrotar al pelotón. Esta fase no concede bajas ni monedas extra. El líder solo entra con la línea despejada.
- Los corredores pueden adelantar y los blindados y mutantes resisten más. La horda acelera el avance y aumenta un 40 % el daño base por atacante antes del redondeo. La protección y las coberturas reducen ese daño. El grupo de primera línea se guarda en `front`, con sus impactos, disparos pendientes y llegadas ya resueltas. La columna de fondo sigue siendo una muestra visual. Los cambios de pantalla, la pausa y la carga respetan el resultado del combate. La recuperación ×12 acelera tanto los disparos como el avance.
- Los zarpazos y el ácido pueden quitar el último PV. Al caer se registra la parte completada de la ronda, se entregan los méritos y componentes de la derrota y se muestra el resumen. Ver pruebas de contacto.
- Desde Valle Verde, los zombis lanzan de tres a seis escupitajos durante la horda. Si falta defensa, el ácido añade un 8 % del menor valor entre el daño previsto del líder y la vida máxima, redondeado hacia arriba y repartido entre los impactos. La toxina reduce el daño y la curación un 20 % durante tres segundos.
- assaults.js recoge los repertorios y los ocho perjuicios. Los dos primeros minijefes tienen dos ataques, los seis siguientes tienen tres y cada jefe regional tiene cinco. Se alternan en cuatro golpes por minijefe, ocho por jefe y doce para La Reina. El daño intermedio del duelo se limita al 60 % del menor valor entre la amenaza de daño y la vida máxima. Dentro del duelo se reserva al menos 1 PV hasta el golpe final, que aplica el resto. El indicador de riesgo estima el daño pendiente de zarpazos, ácido y líder con el equipo actual.
- attacks.js anima la entrada, la preparación del ataque, el blanco y el impacto. En el mapa se puede elegir un ataque y reproducirlo con daño de muestra. El motor activa los zarpazos al alcanzar la barricada, el ácido por bajas y los ataques del líder por su vida restante. Los zarpazos no causan perjuicios. El ácido y los ataques del líder solo aplican su perjuicio si quitan PV antes del desenlace. El más reciente reemplaza al anterior. Se guarda el instante de expiración en tiempo de campaña para respetar pausas y progreso sin conexión. La recuperación acelerada acorta también los perjuicios.
- leader-poses.js articula los 42 ataques sobre la primera postura de cada líder. Las piernas sostienen el cambio de peso y el torso, el cuello y el brazo anticipan el golpe, lo ejecutan y vuelven al reposo. El punto de salida se calcula sobre la misma postura que se dibuja. Al cambiar una ilustración hay que revisar las articulaciones y comprobar en el mapa el agarre, el instante de salida y la recuperación. El daño se sigue aplicando cuando lo confirma el motor.
- En cada paso de firefight.js, la trayectoria de las balas se cruza con el pecho animado del líder. La posición de marcha se conserva para el regreso. En combate cuerpo a cuerpo se elige un puesto terrestre expuesto si lo hay. Se ajusta la inclinación del atacante a la altura de la cobertura y se deja tiempo para frenar y recuperar el equilibrio según su peso. La retirada del Acechador es un salto corto.
- Los efectos de quemadura, descarga, toxina, aturdimiento, inmovilización, herida, humo y fatiga siguen al puesto alcanzado mientras dura el perjuicio. El bloqueo tiene una reacción breve. La elección visual del defensor no modifica los PV compartidos, la duración del perjuicio ni los puestos del pelotón.
- **El pelotón defiende una posición fija.** Antes de reclutar ya se ve la primera barricada. Los refuerzos van primero a los carriles menos ocupados y eligen un puesto según su clase. Unos se arrodillan tras sacos, cajas o barreras y otros cubren de pie. Los que ya tienen puesto lo conservan al llegar un compañero. La entrada de un vehículo puede exigir espacio adicional. Las coberturas son visuales y no otorgan PV ni reducen el daño.
- Se muestran hasta 6, 8, 12 o 16 defensores según el número de carriles. Todos los reclutas cuentan para el motor. En pantallas estrechas se limita la cantidad de enemigos dibujados para mantener legibles los disparos.
- **Calma y amenaza.** direction.js mide la llegada de grupos, la densidad visible por encima del flujo habitual y la cercanía a los sacos. La cámara abre el plano para enseñar la oleada, vuelve a la línea de defensa cuando hay contacto y se relaja gradualmente cuando baja la presión. El número de bajas o reclutas por sí solo no cambia el zoom. Los puestos se mantienen anclados al suelo y los planos del paisaje se desplazan a velocidades distintas.
- La calma conserva la paleta propia de la zona. atmosphere.js oscurece el fondo cuando llega una horda y concentra la luz en los jefes. Las siluetas del fondo son ambientales. Los casquillos, las marcas de impacto, las brasas y los desperfectos de las coberturas ilustran el avance de la ronda. El desgaste se reconstruye a partir del progreso y se limpia al cambiar de ronda. Las ventanas se rompen y se encienden focos de fuego en los dos primeros impactos de ácido o, en las dos primeras zonas, del líder. En el duelo pueden caer farolas, cajas o bidones. La posición de los efectos sigue la ilustración al cambiar el encuadre.
- El pelotón se protege por filas al recibir un ataque y se reincorpora. El brazo y la munición se animan entre disparos si hay tiempo para completar la recarga. Son gestos visuales que respetan la cadencia y los puestos de cada clase.
- **Entrada de los líderes.** El líder asoma por la puerta del foco y avanza o salta hacia el pelotón. entrances.js comparte el recorrido con los disparos, la cámara y las animaciones. La presentación dura hasta 1,65 s para un minijefe y 2,65 s para un jefe regional, en paralelo al combate. Un clic o una tecla la omiten. Se mantienen los PV y los avisos de ataque. El movimiento reducido conserva una iluminación estable por fase y omite la presentación, las sacudidas y las partículas ambientales.
- **Sellado.** Al sobrevivir al golpe final se guarda el resultado antes de la animación. Tras la caída del líder, la cámara vuelve al acceso, baja la persiana, se cierran los cerrojos y la luz pasa a verde. Dura 2,65 s y se puede omitir. Si hay derrota, el acceso queda abierto. El progreso sin conexión y el movimiento reducido llevan directamente al resultado.
- El sonido opcional combina ambiente por región, pulsos de aviso y señales del jefe. soundscape.js comparte el control de sonido del juego. El ambiente se interrumpe al abrir un panel o salir de la pestaña.
- El jugador puede saltar los descansos. Con la configuración inicial, el progreso sin conexión se detiene en el siguiente descanso. Las pausas de los paneles también se respetan al volver.

## 5. Habilidades y expresión visual

Las compras afectan a todos los reclutas de la clase. **Equipo** y **Especialidad** duran una expedición. **Veteranía** ofrece 72 mejoras permanentes. Cada una de sus 18 ramas exige aprender los cuatro niveles en orden por 1, 2, 2 y 3 méritos. Antes de alcanzar la ronda indicada, la casilla solo muestra cuándo se descubrirá. Los efectos de pelotón se aplican una vez al desplegar la clase. Los datos se definen en careers.js.

| Clase | Tres ramas de Veteranía | Rondas de descubrimiento |
|---|---|---|
| Voluntario | Rescate, Milicia y Taller | 1, 3, 6, 9 |
| Exploradora | Sigilo, Rastreo y Vanguardia | 2, 4, 7, 10 |
| Cazador | Batida, Rastreador y Supervivencia | 3, 5, 8, 11 |
| Soldado | Baluarte, Supresión y Mando | 4, 6, 8, 11 |
| Francotiradora | Tiradora, Balística y Apoyo aéreo | 6, 8, 10, 12 |
| Comando | Blindados, Demolición y Artillería | 8, 9, 11, 12 |

En **Equipo** cada clase tiene su propio árbol de siete piezas, con requisitos, reparto del daño y combinación propios. Los rombos señalan las dos piezas que activan la ventaja sin coste adicional, en cualquier orden permitido. Se pueden seleccionar desde el encabezado. La combinación dura una expedición y beneficia a todos los reclutas de esa clase. Cada árbol completo suma 350 puntos porcentuales de daño base antes de las ventajas. Los precios y las rondas mínimas se comparten por tipo de pieza, con el retraso de cada clase.

| Clase | Combinación | Piezas | Efecto |
|---|---|---|---|
| Voluntario | Guardia vecinal | Chaleco civil y Carabina | +10 % de daño durante la horda final. |
| Exploradora | Fuego en marcha | Cargador y Colimador | Cadencia al 175 % de la inicial y +8 % de daño contra líderes. |
| Cazador | Lluvia de postas | Doble cañón y Postas | Cinco proyectiles por salva y +8 % de daño en hordas con dos o más carriles. |
| Soldado | Fuego de supresión | Placas y Cinta rápida | Conserva 8 puntos porcentuales más al perforar. Perforante usa su propio porcentaje. |
| Francotiradora | Punto vital | Óptica 8× y Antimaterial | Ignora 20 puntos porcentuales adicionales de blindaje, hasta el 100 %. |
| Comando | Carga térmica | Batería y Magma | Convierte 30 puntos del daño base de impacto en fuego que ignora el blindaje. |

Arma I, Armadura y Puntería son los puntos de entrada. La tabla `kits` de progression.js define las conexiones distintas de cada árbol sobre los requisitos comunes de `tree`. Por ejemplo, la Exploradora puede comprar Cadencia tras Arma I, el Soldado tras Armadura y el Cazador puede abrir Dispersión sin Puntería. La carga conserva las piezas ya pagadas y cancela los encargos sin cobrar que hayan perdido un requisito. Ver pruebas de Equipo.

La vista previa y el combate usan el mismo modelo. El uniforme depende del arma y del blindaje. Puntería añade una óptica y conserva el cañón. Los accesorios de Veteranía crecen con cada rama. Las flechas permiten comparar la mejora seleccionada con el equipo actual antes de pagar.

Al completar las siete compras se elige entre **Ráfaga**, **Perforante** y **Napalm**. Cada especialización tiene cuatro mejoras, con una inicial, dos caminos y un remate que exige ambos. Solo se aplica la rama activa. Cambiarla conserva las compras y cancela el encargo avanzado de la anterior.

El jugador debe distinguir a las clases por su silueta, su entrada, el retroceso y la trayectoria de sus disparos. En las etapas avanzadas la Francotiradora dispara desde un helicóptero y el Comando opera un tanque. Ambos vehículos requieren las seis piezas de las dos primeras filas. Quemadura mejora el vehículo a Infernal y, si se compra antes, mantiene el equipo de infantería hasta completar esas filas.

Los disparos conservan la forma y el color de su clase al mejorar. El Voluntario lanza una bala corta, la Exploradora deja una estela verde bifurcada, el Cazador dispara en abanico y el Soldado deja trazos segmentados. La Francotiradora marca el impacto con una mira y el Comando genera ondas concéntricas. A partir de Solar, el helicóptero lanza cohetes y el tanque dispara obuses.

En weapons.js, la etapa del equipo da color a los detalles. La potencia ofensiva modula la estela, el fogonazo y la reacción del enemigo. Las perforaciones pierden intensidad según el daño retenido. Cada proyectil conserva la especialidad que tenía al salir, incluidos los pulsos de fuego. Los destellos y fragmentos son visuales. El motor calcula las bajas y el daño de la campaña por separado.

Las balas tienen una punta iluminada y una estela fina que pierde intensidad hacia atrás. El brillo del impacto deja ver la silueta del blanco. En attacks.js, el hacha, las granadas y los cristales se reconocen por el perfil y los reflejos. El fuego y las descargas siguen al jefe mientras se mueve. Los objetos que ya ha lanzado mantienen su punto de partida.

El golpe mortal determina la caída de los caminantes, corredores, blindados y mutantes. falls.js usa el arma, la potencia, el ángulo, las perforaciones previas y el blindaje para graduar el desplazamiento, la altura y el rebote. Una quemadura mortal provoca un desplome. El cuerpo deja de bloquear disparos al morir. Al reducir el movimiento se muestra la postura final directamente.

Los blindados vuelan menos que los caminantes. Los mutantes gigantes apenas se levantan incluso con un obús, ceden bajo su peso y no rebotan. leaders.js define la caída de cada líder en dos tiempos, primero las rodillas y después el cuerpo. Los jefes regionales desprenden astillas, brasas, chispas o cristales. El motor resuelve y guarda el duelo al agotarse la vida. En combate visible, la escena termina antes de abrir la tienda o el resumen. Se puede omitir con un clic o una tecla. Reducir movimiento y el progreso sin conexión llevan directamente al resultado.

La mejora de Armadura se consulta en Habilidades. Las siluetas de soldados y vehículos quedan libres de insignias flotantes permanentes.

## 6. Reconstrucción, interfaz y sonido

Cada zona tiene dos lugares reconocibles. Al liberarla se recupera uno y al liberar la siguiente se completa el otro. La victoria termina las obras pendientes hasta alcanzar **24 lugares**. Desde el mapa se puede volver a la zona y comparar sus dos estados.

El mapa incluye un enlace directo desde cada edificio liberado a su nuevo uso. También se puede elegir **Visitar → Foco sellado** y alternar Antes, Sellado, Comparar y Ahora. Las doce transformaciones y sus ilustraciones están en recovery.js. La reutilización se muestra desde la primera liberación de la zona usando el registro permanente de zonas liberadas. Es independiente del contador de 24 lugares y conserva la economía de pasivas. El resumen de victoria enlaza directamente al centro de mando del antiguo búnker. Ver pruebas de focos.

La galería de paisajes permite recorrer los doce escenarios con una partida de demostración en memoria, sin leer ni escribir el guardado. **Ver secuencia** recorre Calma, Pelotón, Horda, Jefe, Derrumbe y Sellado con el mismo dibujo de combate de art.js. La galería controla el tiempo de cada fase y la vida del líder. Permite pausar y repetir cada fase. En los pilotos y en Último Bastión, **Ver antes** congela el directo y permite deslizar la frontera con la captura de la misma fase de la galería anterior. Hay referencias independientes para escritorio y móvil. En las otras zonas conserva las capturas de campaña. En campaña solo se sella el foco si el pelotón sobrevive al líder.

**Accesos y terreno de las doce zonas.** outposts.js monta cada fachada en dos planos con los atlas de los tres pilotos y las nueve entradas restantes. El segundo necesita las máscaras de silueta de `facade` para excluir el fondo semitransparente. Los dos postes comparten cota. Al abrir el plano debe verse la señal del poste derecho incluso en móvil. Los zombis salen del umbral y se distribuyen visualmente hacia los carriles. Las coordenadas de disparo y la boca del foco siguen en entrances.js y el sistema de combate. La visita utiliza la misma fachada para el lugar infectado, sellado y recuperado.

ground.js reúne 48 composiciones de píxeles, cuatro por zona. Comparte sus materiales y colores entre el borde de la calzada y las bases de los accesos. Los motivos se pintan con semillas fijas al componer la escena. Conservar espacios despejados y evitar que el detalle invada los pies del pelotón. Para revisar una zona en la galería, elegir **Acceso** y desplegar **Detalles del terreno**. Esta vista de inspección omite los combatientes y queda fuera de la secuencia automática. No tiene una captura histórica equivalente. Alternar con **Horda** y **Sellado** para comprobar la iluminación, la salida de los enemigos y el cierre.

La revisión del 19 de diciembre cubrió los doce accesos en la galería a 1440 y 390 píxeles de ancho, con muestras de campaña en Las Eras, Santa Lucía y Último Bastión. Se guardaron referencias del granero, la horda del búnker y la galería móvil.

**Pilotos de paisaje.** En Aldea del Pinar, Valle Verde y Santa Lucía el encuadre deja espacio para el aserradero, la mina o urgencias. En móvil se priorizan el porche, la rueda y la ambulancia. Estos tres escenarios conservan además el atlas de orillas con transiciones suaves entre recortes. Las coberturas combinan troncos, piedra, hormigón y suministros según el puesto. Las luces alcanzan los bordes de los enemigos y la fachada cede por tramos al llegar el golpe de mitad del duelo.

Durante la entrada del jefe se completan visualmente las últimas caídas y estelas de la horda sin colisiones ni daño adicional. En combates densos se agrupan impactos recientes del mismo objetivo y tipo, se limita la cantidad de rótulos por carril y se acortan estelas sobre el jefe. **Último Bastión** sirve de prueba con cuatro carriles, tanque y helicóptero. Conserva su búnker. La Reina lleva un contorno iluminado, con menos destellos superpuestos. En móvil se muestran como máximo dos rótulos de impacto a la vez en combate denso. Ver pruebas de encuadre y derrumbe, revisión anterior y vídeo de la primera versión de los pilotos.

El entorno debe moverse de acuerdo con su forma y sus apoyos. En el Pinar, las cajas se apoyan junto al porche y el viento hace girar las hojas. En Las Eras, las ráfagas recorren el trigo sin mover las pacas ni las vallas. En Valle Verde el agua acelera al caer, levanta espuma y sigue corriendo tras romperse la rueda. En Piedralba se prolongan las orillas del propio paisaje en pantalla ancha para evitar cortes en el puente y el caserío.

living.js anima cada lugar a 15 fotogramas por segundo con el reloj de combate. La capa ambiental se mueve con el dibujo. En movimiento reducido se conserva la ilustración fija. Las luces locales alcanzan el suelo y los personajes toman la paleta de su zona. El golpe que deja al líder a media vida cambia el fondo a la versión en ruinas. La rueda y el reloj dejan de funcionar al romperse, y el río y los molinos lejanos siguen en movimiento. El estado se deduce de la vida del jefe al cargar.

Cada zona debe poder reconocerse con el título oculto. La luz pasa del atardecer al anochecer y vuelve al amanecer en el Último Bastión. Las doce ilustraciones de combate incluyen el cielo, la arquitectura y el paisaje de cada lugar. El encuadre se centra en el hito de cada zona en móvil. En pantalla ancha se añaden márgenes regionales cuando hace falta. El paisaje y el suelo conservan su cuadrícula de 415 píxeles de alto. La capa de combatientes y efectos adapta su resolución al tamaño del campo y a la densidad de pantalla para suavizar los bordes de los proyectiles y las partículas. El firme y las coberturas mantienen su anclaje durante el zoom. En el descanso se ve el primer lugar recuperado de la zona recién liberada. Las miniaturas del mapa abren el recorrido en la zona elegida. Las 24 paradas se identifican por el centro de la vista. En las visitas, el antes y el después comparten proporción, ampliación y desplazamiento.

| Lugares recuperados | Interfaz |
|---|---|
| 0–4 | Refugio |
| 5–10 | Puesto avanzado |
| 11–16 | Operaciones |
| 17–24 | Mando |

El cambio de interfaz acompaña a la reconstrucción. El **rango del jugador** sigue una progresión aparte, con ocho rangos desde Recluta hasta General. Cada medalla regional y cada nivel de tecnología aportan un punto. El retrato debe explicar el siguiente ascenso.

- **Escenarios.** Mantener el pixel art detallado y los fondos de alta resolución por capas. Variar edificios y puntos de referencia sin perder continuidad entre zonas. Reservar las luces habitadas y los signos de actividad para los lugares recuperados.
- **Pasivas.** Hay una diferente por zona. Mostrar su caída, permitir recogerla con un clic y confirmar la recogida con una animación. Si queda pendiente, seguirá disponible en el mapa. Una vez activa, su icono en combate explica el efecto al pasar el ratón o tocarlo.
- **Interfaz.** Dar protagonismo al combate y mantener el reclutamiento abajo. Diferenciar las monedas doradas de los componentes azules con texto e iconos. Usar un corazón para la salud. Hacer legibles las transiciones de fase, los premios, los ascensos y el fin de ronda.
- **Accesibilidad.** Conservar la opción de reducir movimiento, el control del sonido y los textos legibles en pantallas pequeñas. Comunicar las recompensas también en pantalla.
- **Estadísticas.** H abre las habilidades, D el análisis de daño y S las estadísticas. El resumen aparece automáticamente al ganar o perder. Los números flotantes y el análisis detallado quedan a elección del jugador.

## 7. Cómo evaluar un cambio

**La campaña debería durar entre 3 y 6 horas.** También importa cuánto se tarda en tomar la primera decisión, descubrir una clase y ver la primera horda. Una mejora permanente debe sentirse útil sin volver irrelevantes las rondas posteriores.

Resultados de referencia del 19 de diciembre de 2026, con el total de campaña redondeado al minuto. Se obtienen con `node balance.js`.

| Estrategia simulada | Primera ronda | Campaña | Expediciones |
|---|---|---|---|
| Tranquilo | 4 min 19 s | 5 h 26 min | 1 |
| Normal con reintentos | 4 min 21 s | 4 h 56 min | 9 |
| Con árbol | 3 min 52 s | 3 h 46 min | 3 |
| Con árbol y Veteranía | 3 min 52 s | 3 h 43 min | 3 |
| Árbol y daño máximo | 2 min 30 s | 3 h 13 min | 1 |

En la prueba del 19 de diciembre de 2026 con un Voluntario sin mejoras, dos de los tres primeros zombis llegaron juntos y quitaron 2 PV. Uno sobrevivió para volver a golpear. La defensa cayó a los 27,8 s, tras 12 bajas. Dos Voluntarios de inicio abatieron al primer grupo completo y sobrevivieron a la ronda con 20 de 50 PV. La simulación normal pasó de 4 h 55 min 52 s a 4 h 55 min 54 s y la primera ronda pasó de 4 min 20 s a 4 min 21 s.

Se verificaron los contactos individuales y simultáneos, la repetición de golpes, la incorporación de otra fila, dos recargas seguidas y el avance sin conexión. En Puerto Viejo, con doce Voluntarios de prueba, los dos primeros atacantes seguían en la barricada al incorporarse otros tres. En la primera aldea se comprobó que la última fila puede derrotar al pelotón y que el líder espera a que se despeje el frente. La galería solo muestra el combate de ejemplo. Queda por observar con jugadores el margen de reacción durante los reintentos a velocidad ×12.

El simulador suma tiempo de combate, incluidos los reintentos. Procesa los descansos sin consumir tiempo, recoge pasivas al instante y simula que el jugador prioriza descubrir clases. Con árbol se encarga una mejora por minuto de combate simulado antes de aplicar la recuperación ×12. La primera columna de tiempos indica la primera visita a la ronda 1. La fila Aldea del Pinar de la consola también cuenta las repeticiones. El escenario con Veteranía añade una ruta de entrenamiento por clase. El tiempo real dependerá de las decisiones y las pausas.

La segunda tabla de `node balance.js` repite una campaña con todas las tecnologías y proyectos, las seis clases y una doctrina distinta en cada prueba. El 19 de diciembre de 2026 la primera ronda duró entre 1 min 56 s y 1 min 57 s. La campaña completa duró entre 3 h 3 min 19 s y 3 h 3 min 28 s. Para comparar doctrinas conviene mirar también los PV, las monedas y la defensa antes de cada líder, ya que el tiempo de combate con todo al máximo es muy parecido.

Una prueba aparte con modo tranquilo, reclutamiento automático y todos los descansos omitidos desde el comienzo tardó 119 h 51 min con solo el Voluntario y 5 h 28 min con todas las clases disponibles desde el inicio. En ambos casos se dejó la partida sin intervención y sin recoger pasivas. El primer caso queda fuera del objetivo. Conviene revisar cómo se avisa de los desbloqueos al saltar descansos, manteniendo el gasto manual de componentes.

### Contrastar partidas con las simulaciones

En **Estadísticas (S) → Historial de partidas** se puede revisar cada intento, pausar el registro o exportar los datos a Excel. El historial pausa el combate. El registro está activo por defecto, es local y se guarda con la partida. Conserva hasta 20 expediciones y 700 acciones detalladas por expedición. Los totales incluyen las compras que excedan ese límite. Si falta espacio se da prioridad al progreso. El reinicio completo borra también el historial.

El Excel contiene Expediciones, Rondas, Compras, Clases y Guía. Comparar el tiempo de combate sumado de todos los intentos hasta la victoria con la campaña simulada. Solo comparar intentos completos y separar los modos normal y tranquilo. Una partida que ya estaba en marcha puede tener cobertura parcial.

- El tiempo sin interacción incluye el avance sin conexión y los tramos sin pulsaciones durante el último minuto. Es una aproximación que incluye a quien mira el combate sin intervenir.
- Los PV se registran después del contraataque y antes de la curación. El gasto del descanso pertenece a la ronda recién terminada.
- El motor reparte las bajas según la fuerza de cada clase y los PV que pierde cada líder según el daño de cada clase en cada fase. No se cuentan las balas dibujadas ni las previsualizaciones.

### Comprobaciones al iterar

**Prueba propuesta para elegir motor.** Repetir la misma oleada con el mismo presupuesto y dos composiciones. Observar si se identifica qué enemigo abrió la brecha, qué bajas redujeron el fuego y qué compra evitó el derrumbe. Aumentar ambos ejércitos y registrar por separado unidades simuladas, unidades visibles, proyectiles en vuelo y tiempo por fotograma. Comparar bajas, PV, recompensas y tiempo de ronda al cambiar la frecuencia de dibujo, minimizar y volver a cargar. Aún no se ha medido el límite de esta batalla.

- **Economía.** Con 1 componente y 212 monedas, descubrir la segunda clase deja 0 componentes, 212 monedas y 0 unidades de esa clase. Reclutar una deja 52 monedas y 1 unidad, sin descuentos. Comprobar también qué ocurre si falta dinero.
- **Combate.** Ver una ronda inicial y una horda de cuatro carriles. Comprobar que se distinguen los proyectiles y que el jefe sigue vivo después de la última baja ordinaria.
- **Continuidad.** Probar pausa, cierre, carga, derrota y regreso con una partida de prueba. Verificar que recoger una pasiva dos veces o volver a liberar una zona no duplica el premio permanente.
- **Interfaz.** Revisar el estado inicial con una sola clase, el pelotón completo y los diseños Refugio y Mando. Comprobar que las clases futuras siguen ocultas.

### Registro de decisiones

| Fecha | Decisión | Motivo |
|---|---|---|
| 19 dic 2026 | Orientar el combate hacia dos ejércitos con bajas y disparos individuales, fortificaciones que evolucionan y enemigos que se descubren por etapas. | Que la presión se vea en el frente y se resuelva con compras y composición, sin exigir puntería ni reflejos. Pendiente de implementación. |
| 19 dic 2026 | Dar prioridad a una campaña completa para Steam y contemplar Workshop según la acogida. | Permitir que la comunidad amplíe el juego sin condicionar el primer lanzamiento. |
| 19 dic 2026 | Mantener el combate en 2D y centrarlo en supervivientes y soldados contra zombis. | Priorizar la lectura de la defensa y de la horda al evaluar mejoras y una futura versión para Steam. |
| 19 dic 2026 | Mantener a cada atacante en la barricada hasta su muerte y sumar los refuerzos a la lucha. | Hacer visible la acumulación cuando el pelotón pierde terreno y evitar que el cambio de fila o la llegada del líder elimine enemigos vivos. |
| 19 dic 2026 | Sustituir los zarpazos periódicos por un golpe por cada atacante vivo que llega a la barricada. | Premiar la eliminación temprana, reflejar las llegadas en grupo y conservar el mismo daño en móvil, escritorio y sin conexión. |
| 19 dic 2026 | Aplicar daño y permitir derrotas desde la limpieza, con avisos y previsión de caída. | Dar consecuencias a los ataques contra la barricada y hacer que los refuerzos y la Veteranía cambien el resultado del reintento. |
| 19 dic 2026 | Dar a cada clase un árbol de Equipo y una combinación de dos piezas propios. | Diferenciar las decisiones de compra y el combate sin añadir monedas ni retrasar la especialización. |
| 19 dic 2026 | Hacer coincidir puntería, lanzamiento y contacto con el cuerpo animado y separar la retirada de la embestida. | Evitar disparos al vacío, hacer visible el peso de los líderes y reconocer al defensor afectado. |
| 19 dic 2026 | Coordinar las posturas de los doce líderes con el origen y el instante de cada ataque. | Anticipar el golpe con el cuerpo y evitar proyectiles suspendidos o separados del arma. |
| 19 dic 2026 | Dibujar los disparos y ataques con bordes suavizados, estelas finas y reflejos según el material. | Evitar los bloques de color al ampliar el combate y distinguir qué llega a cada personaje. |
| 18 dic 2026 | Hacer que el líder salga del foco, sellarlo al sobrevivir y mostrar su nuevo uso en el mapa. | Conectar cada victoria con una mejora visible para la población y conservar las liberaciones de las partidas anteriores. |
| 18 dic 2026 | Fijar un origen para cada zona, revelarlo en la horda final y separar a los corredores de la cola de caminantes. | Dar sentido al recorrido, evitar que los refuerzos aparezcan donde termina el zoom y mantener la carrera hasta la defensa. |
| 18 dic 2026 | Alternar avalanchas, estampidas y muros de carne dentro de la limpieza. | Crear picos de intensidad que se reconozcan por la formación y el movimiento de los zombis, manteniendo el flujo entre ataques y el protagonismo de la horda final. |
| 18 dic 2026 | Mantener refuerzos continuos y acercar el frente desde la primera aldea. | Evitar carreteras vacías entre grupos y conservar la duración y las recompensas de cada ronda. |
| 18 dic 2026 | Incorporar las ramas permanentes de Veteranía, los cercos de los jefes y el equipo por piezas. | Dar valor a los reintentos y a la elección de clase, y evitar que al instalar una mira se pierda el fusil. |
| 18 dic 2026 | Añadir cuatro ramas con desbloqueos por zona y una doctrina activa. | Dar usos alternativos a los componentes y permitir cambiar de estrategia entre rondas sin perder lo investigado. |
| 18 dic 2026 | Documentar la tienda tras la victoria y la pérdida de monedas al caer. | Mantener el coste de la derrota y el valor del progreso permanente solicitado por el jugador. |
| 18 dic 2026 | Repartir el daño del duelo entre ataques propios de cada líder y añadir ácido en las hordas desde la zona 3. | Identificar al atacante y al defensor, reaccionar ante perjuicios temporales y mantener la última oportunidad de curación. |
| 18 dic 2026 | Dar una caída propia a los doce líderes y reducir el vuelo de los enemigos pesados. | Transmitir el peso en el impacto y dejar ver el desenlace del duelo antes del cambio de pantalla. |
| 18 dic 2026 | Incorporar historial local y exportación opcional a Excel. | Comparar las decisiones de los jugadores con las simulaciones sin cambiar el equilibrio. |
| 17 dic 2026 | Separar descubrimiento y reclutamiento, retirar los retratos con engranajes y mantener la barra abajo. | Proteger la sorpresa y explicar en qué se gasta cada moneda. |
| 17 dic 2026 | Mantener fija la defensa y ampliar la vista con la horda. | Mostrar la escala de la oleada sin dar la impresión de que el pelotón recorre la carretera. |
| 17 dic 2026 | Vincular la evolución de la interfaz a los lugares recuperados. | Hacer visible fuera del combate lo que ha conseguido el jugador. |
| 17 dic 2026 | Dar un disparo propio a cada clase y vehículo y graduar su impacto con las mejoras ofensivas. | Permitir que el jugador reconozca el arma, su potencia y el blanco incluso sin cifras flotantes. |
| 17 dic 2026 | Retirar el escudo azul flotante de Armadura. | Evitar que se confunda con un aviso de subida de nivel y despejar la escena. |
| 17 dic 2026 | Vincular la caída al golpe mortal y al peso del enemigo. | Distinguir la potencia del disparo y la resistencia del zombi incluso con el daño flotante oculto. |
| 18 dic 2026 | Hacer reconocibles las doce zonas en combate y enlazar sus paisajes con las visitas y la reconstrucción. | Mostrar el avance de la expedición y el resultado de cada liberación. |
| 18 dic 2026 | Repartir el pelotón entre puestos fijos con distintas posturas y coberturas. | Hacer visible cómo se organiza la defensa al reclutar sin introducir órdenes manuales ni bonificaciones. |
| 18 dic 2026 | Mantener el color durante la calma, oscurecer el fondo en hordas y duelos y acercar la cámara cuando el frente llega a las defensas. | Hacer visible la diferencia entre cantidad de enemigos y peligro inmediato sin alterar el ritmo de campaña. |
| 18 dic 2026 | Dar a cada combate su propia ilustración, unificar el tamaño de píxel y vincular el gesto del pelotón y el deterioro del entorno a los ataques. | Evitar halos de recorte y hacer legible el avance de la amenaza en cada lugar. |
| 18 dic 2026 | Incorporar movimiento ambiental, iluminación de personajes por zona y una segunda ilustración con daños en el duelo. | Mostrar que el lugar está vivo y que los ataques cambian sus edificios sin variar la simulación. |
| 18 dic 2026 | Compartir los doce focos y su cierre entre galería y combate e integrar los detalles ambientales en el paisaje. | Mantener reconocible el origen de la horda y dar movimiento al entorno sin tapar sus elementos principales. |
| 18 dic 2026 | Probar accesos propios, encuadre, defensa y derrumbe en tres paisajes y revisar el combate con vehículos en Último Bastión. | Conservar los hitos visibles y seguir la llegada del jefe incluso con fuego simultáneo en cuatro carriles. |
| 19 dic 2026 | Integrar fachadas y bordes ilustrados en los tres pilotos, variar coberturas y separar la Reina del fuego cruzado. | Evitar cortes en el terreno y mantener reconocibles los cuatro carriles al jugar en móvil. |
| 19 dic 2026 | Extender los accesos ilustrados a las doce zonas y enlazar los umbrales con 48 composiciones de terreno. | Integrar cada entrada con el firme y permitir revisar el resultado sin combatientes en escritorio y móvil. |

Cuando cambie una decisión, actualizar su sección y anotar aquí el motivo. Las ideas pendientes de probar deben identificarse como propuestas para que otra sesión pueda distinguirlas de las decisiones acordadas.

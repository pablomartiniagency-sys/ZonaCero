# Zona Cero · Registro del laboratorio de equilibrio

[Abrir el informe interactivo](equilibrio.html) · [Tablero de producción](../Plan.html) · [Plan y criterios de cierre](../PLAN_1_0.md)

**[C20.11 · Puerto Viejo](c211.html)** · [Interpretación y control de compra](c211.md) · [Batallas](c211.csv) · [Rendimiento](c211_rend.md). En 1440 expediciones y 8464 batallas, los objetivos de uno, tres y cinco escuderos ganan 347 de 348 visitas al puerto cada uno. Con diez, 187 de 348. Solo se alcanzan diez escuderos simultáneos en 117 visitas. El experto completa sus 120 expediciones con cada objetivo. Comparar metas de seis a ocho y el momento de reponer bajas antes de tocar precios.

**[C20.10 · Valle Verde y Veteranía V2](c210.html)** · [Interpretación](c210.md) · [Batallas](c210.csv) · [Rendimiento](c210_rend.md). Simuladas 2400 salidas y 11 800 batallas. Las dos ramas juntas dejan al experto con 30 méritos frente a los 175 del control. Valle Verde registra 2327 victorias en 2328 visitas. Probar otras formaciones y más escuderos antes de ajustar precios o resistencia del líder.

**[C20.9 · San Román y 40 expediciones](c209.html)** · [Resultados y decisiones](c209.md) · [Serie principal](c209.csv) · [Control de riesgo medio](c209_moderado.csv). En 8798 batallas, la formación combinada con apoyo ocasional completa 170/200 rutas frente a 70/200 con cuatro Voluntarios antes de los especialistas. Los pilotos mixtos sin apoyo completan 193/200 aceptando riesgo medio y 187/200 esperando siempre. Los expertos llegan al tope de mejoras en la salida 16 de cada semilla.

**[C20.8 · Campaña a 5, 10 y 20 salidas](c208.html)** · [Método y decisiones](c208.md) · [Rendimiento](c208_rend.md). El piloto mixto sin apoyo completa 52/60 rutas esperando las oleadas y 0/60 adelantándolas siempre. Los especialistas a 85/110 pasan a 58/60 con apoyo experto y 7/60 con apoyo ocasional. Los datos largos abarcan 60 cuentas y 2693 batallas. El barrido inicial de precios se informa aparte.

**[C20.7 · ¿Qué aporta repetir la expedición?](c207.html)** · [Pruebas y decisiones](c207.md) · [374 batallas con progresión](c207.csv) · [357 de control](c207_control.csv). Al conservar las mejoras y los saldos permanentes, los pilotos completan 80 de 135 rutas frente a 58 al reiniciar. La plantilla mixta ya completa 44 de 45 en el control. El primer ajuste a estudiar es la llegada de los especialistas a Piedralba.

**[C20.6 · ¿Cuándo comprar el escudero?](c206.html)** · [Método y decisiones](c206.md) · [282 batallas en CSV](c206.csv). Hay 47 series de tres expediciones con las mismas semillas. La plantilla, la torreta y el momento de compra cambian el resultado. La referencia con sacos sigue ganando en las seis expediciones.


**[C20.5 · Convoy y escuderos](c205.md)** · 15 expediciones, cinco prioridades de gasto y tres semillas. La referencia vence 3/3 veces en Piedralba y las dos rutas con escudero pierden las seis partidas. Los ensayos de cámara y el vídeo con oro extra quedan fuera de la economía.


## 29 de diciembre de 2026 · C20.3 en revisión

[Abrir el laboratorio de progresión](progresion.html) · [Jugar la ruta](../El%20Pinar.cmd)

**Alcance.** La ruta experimental enlaza El Pinar con la puerta de Piedralba, cuarta zona del juego original. Se mantienen los perfiles y el orden de la campaña original. Pulsa 0 para probar sin guardar o 1–3 para conservar desbloqueos, saldos y compras en `user://c203/`. No se guarda una defensa en curso. El campamento permite gastar a mano antes de cruzar con P o empezar de nuevo con Enter. Desde la victoria de El Pinar, Enter continúa directamente y C visita el campamento.

**Inversiones.** Ejército (A) suma 12 % de daño por nivel y Artillería (T) suma 15 % a la torreta. Cada rama cuesta 1, 2, 2 y 3 méritos. Botiquín (H) cuesta uno. Aserradero (M) se libera al ganar El Pinar. La madera aporta 5 de oro al inicio de cada oleada 2–4. Las mejoras cuestan 1, 2 y 3 herramientas. Añaden 25 PV al parapeto, reparan 20 PV por tramo en pie entre oleadas y dan 20 PV a cada defensor, respectivamente. El oro, los supervivientes curados y la torreta pasan a la villa. Al repetir una victoria, adelantar al menos una oleada paga una herramienta y conservar todas las tropas paga un mérito.

**Método.** Ejecutar `node plan/progresion.cjs` con el kit importado. Las 21 cuentas en memoria usan siete perfiles y tres semillas base. Los cortes de 5, 10 y 20 intentos son acumulativos. Las compras de los bots se hacen al terminar la expedición, con un máximo de una por moneda. El jugador puede invertir entre zonas. Duración sin tiempo de compra ni campamento. Tres rondas de 420 expediciones cada una. Solo la última alimenta el informe.

| PV extra por caminante de Piedralba, fase desde 0 | Resultado |
| --- | --- |
| 106 + 23 × fase | Todos los perfiles ganaron las 420 expediciones. |
| 275 + 32 × fase | El control mixto solo completó 2 de 60. |
| 230 + 30 × fase | Ajuste elegido para probar. El Pinar 420/420 y Piedralba 327/420. |

| Perfil | 5 intentos × 3 | 10 × 3 | 20 × 3 |
| --- | ---: | ---: | ---: |
| Ejército | 9 | 24 | 54 |
| Artillería | 15 | 30 | 60 |
| Mixto | 13 | 28 | 58 |
| Mixto sin compras permanentes | 10 | 25 | 44 |
| Pausado | 13 | 28 | 58 |
| Novato con Ejército | 8 | 23 | 53 |
| Novato sin compras permanentes | 0 | 0 | 0 |

**Decisión pendiente.** Medir con personas si se entiende el valor de Ejército antes de ir a Piedralba. Revisar la diferencia entre ahorrar y gastar para el novato, el oro sobrante al completar siete plazas y la falta de destinos para méritos tras agotar las ramas. Las victorias del perfil Artillería incluyen puntería perfecta y decisiones cada segundo. No permiten atribuir el efecto exclusivamente a esa rama.

**Verificación.** Godot 4.8, pruebas c20_reservas_test y c20_transicion_test sin fallos, recuperación de respaldo, perfiles temporales y dos cargas consecutivas. Repetidas las 66 defensas C20 y el flujo gráfico a 800 × 450 y 1280 × 720 con `--capturar-flujo`. Pendientes pruebas humanas y p95 gráfico.

## 29 de diciembre de 2026 · El Pinar V2 en prueba

[Comparar las 66 defensas](pinar.html) · [Jugar la versión aislada](../El%20Pinar.cmd)

Con el kit importado, ejecutar `node plan/pinar.cjs`. La prueba usa cinco perfiles con tres semillas. Las 3 partidas mixtas también forman parte de los 27 pares de estrategia mixta. Cada par mantiene la semilla, la demora y el error de puntería. Solo cambia la orden de adelantar al primer instante permitido. La primera compra se hace en preparación. El error radial máximo de la torreta es 0, 65 o 120 px y cambia cada 25 pasos. Los explosivos siguen la misma regla en las dos ramas.

| Intervalo de compras | Sin adelantar | Adelantando | Supervivientes al adelantar |
| --- | ---: | ---: | ---: |
| 1 s | 71,2 s | 56,9 s | 5 |
| 6 s | 71,3 s | 57,0 s | 5 |
| 12 s | 71,2 s | 61,3 s | 4 |

Los 27 pares vencieron en ambos casos. El promedio pasó de 71,2 a 58,4 s, con 15 de oro extra y 0,85 brechas frente a 1. Adelantar parece demasiado ventajoso en esta muestra. Contrastar con jugadores antes de modificar precios. Comparar después un bono variable según el tiempo adelantado frente a los 5 fijos. La puntería del bot no modela la atención que exige apuntar mientras se compra.

**Reglas actuales.** E o clic tras salir el último grupo, si quedan como máximo dos tercios de la oleada. Se permiten tres adelantos. El Velocista avisa durante 1,5 s, embiste el tramo más débil y acelera al 35 % de vida. La demo usa la semilla 19026, con 105 bajas del pelotón y 76 de apoyo. Saldo final de 41 tras ingresar 36 iniciales, 180 por bajas, 30 por líder y 15 por adelantos y gastar 220.

**Sesión.** El campamento integrado reutiliza los premios de V2.2. Primera victoria +1 herramienta y +2 méritos. Primera derrota con al menos 90 bajas antes de liberar +1 y +1. Botiquín rápido se compra en el campamento con H o clic por un mérito y suma 6 PV al Voluntario inicial y 2 por parapeto desde el siguiente intento. Las reservas se pierden al cerrar. Las obras y rangos proyectados siguen pendientes. Sin acceso a perfiles.

**Verificación.** `pruebas/c20_reservas_test.gd` comprueba umbral, cobro único, compra y reinicio. El modo `--capturar-flujo=<carpeta>` de `pruebas/c20_pinar.gd` cubre derrota y victoria, campamento, compra y reintento. Falta comparar el efecto del botiquín en combates completos. Los resultados siguientes corresponden a la versión anterior.

## 28 de diciembre de 2026 · C20 en curso

[Abrir El Pinar por semilla](pinar.html) · [Jugar la prueba local](../El%20Pinar.cmd)

La prueba aislada arranca con 36 de oro, un Voluntario y torreta I. La preparación no consume tiempo. Reclutar cuesta de 31 a 36 por unidad y mejorar la torreta cuesta 35 y 55. Las cuatro oleadas de 30, 38, 48 y 64 enemigos se desplazan por el claro. El Velocista sale tras la baja 180. Cada baja normal da un oro y el líder da 30. Hay que abatirlo con algún superviviente. Una victoria da 1 herramienta y 2 méritos, una derrota da 1 y 1. Son premios provisionales de sesión, sin conversión a Veteranía ni escritura en perfiles.

Ejecutar `node plan/pinar.cjs` desde la raíz con el kit importado. Para regenerar el informe con la medición local basta `node plan/pinar.cjs --reunir`. Se verifica cada baja, saldo, supervivencia, líder y bloqueo de compras y premios tras el cierre. Los bots revisan compras cada segundo. Se mide el paso a 60 Hz sin dibujo. El tiempo de preparación queda fuera.

| Estrategia | Victorias | Lectura |
| --- | --- | --- |
| Sin órdenes | 0/3 | 38–41 bajas. |
| Reclutar sin apuntar | 3/3 | Siete supervivientes en cada semilla. |
| Usar las tres armas sin comprar | 0/3 | 163–180 bajas. No supera al líder. |
| Priorizar torreta y luego reclutar | 3/3 | La torreta logra 87–91 bajas sin explosivos. |
| Mixta | 3/3 | El apoyo logra 255 de 543 bajas. Cuatro supervivientes en cada defensa. |

La grabación de la semilla 19026 y la comprobación a 800 × 450 terminaron en el paso 4199 con 181 cuerpos. A 1280 × 720 la grabación a 30 fps en RX 6800 XT informó de 0,66 ms CPU y 0,59 ms GPU de renderizado medio. Falta medir p95 gráfico en tiempo real con un escenario equivalente.

**Decisión provisional.** Mantener viable el pelotón autónomo. La ruta mixta cambia la distribución de bajas pero apenas acorta la defensa porque el calendario de oleadas marca el ritmo. Probar adelantar la siguiente oleada cuando el claro quede limpio. Antes de cambiar daño o precios, cruzar las mismas compras con y sin puntería, demoras de 6 y 12 segundos y sesiones humanas. Falta comprobar el incentivo a perder pronto si se conservan los premios. La campaña V2.2 sigue separada.

## 28 de diciembre de 2026 · Economía V2.2

[Combate completo y tiempos](controles.html) · [Proyección de compras permanentes](largo.html). Las muestras usan tres semillas de cuenta (19026, 20261 y 7741) y veinte expediciones consecutivas por perfil y semilla. Cada corte de 5, 10 y 20 observa las mismas cuentas. La V2.2 sustituye ambos paneles anteriores. La revisión de Git `bc203c7` conserva los originales.

### Cambios jugables en preproducción

- Descubrir la Exploradora tras una derrota ya no registra la liberación de El Pinar al volver. Se conservan las recompensas ya guardadas. Se verificaron tres semillas con dos cargas consecutivas, la victoria posterior y el comportamiento clásico.
- El parte de derrota de la campaña extendida ofrece consejos sobre el próximo intento según la zona, el líder, las bajas y los puntos libres. Las compras siguen siendo manuales. Se probó a 800 × 450 y 1280 × 720. La captura de Piedralba usa un parte adaptado para verificar el diseño.

### Controles de combate · 36 cuentas y 720 expediciones

Las reglas de compra y cobertura de V2.2 pertenecen al laboratorio. Todas las victorias finales se verifican con líder derrotado, supervivientes y 24 millones de bajas en Z12. Se suma el tiempo de combate a 60 pasos por segundo desde la primera salida hasta la primera victoria, incluyendo derrotas previas. Los tiempos de lectura y planificación humana quedan pendientes de R04.

| Perfil | Victorias de 60 | Mediana de combate hasta vencer | Oro al cierre del intento 20 | Reclutas | Equipo | Mando y órdenes |
|---|---:|---:|---:|---:|---:|---:|
| Ritmo | 57 | 19 min 50 s | 13.693 | 20.931 | 1.314 | 115 |
| Reclutar | 60 | 15 min 45 s | 3.373 | 18.968 | 5.614 | 0 |
| Especialista | 60 | 15 min 45 s | 8.021 | 14.332 | 3.036 | 2.575 |
| Fortificar | 60 | 15 min 43 s | 6.155 | 13.769 | 6.422 | 0 |

Oro y gastos son medias del intento 20. Los otros ocho perfiles no ganan en veinte intentos. Testigo y Aprendiz caen en Z1. Guiado cae en Z3. Cobertura, Parcial, Mentor, Taller y Relevos caen en Z4.

**L01 y L02.** Mentor acepta tras perder recomendaciones de descubrimiento, Veteranía, obras y despliegue. Taller prioriza piezas al volver tras caer en Z4 y Relevos intenta desplegar dos soldados por clase. Ninguno supera Piedralba a una decisión cada 12 s. Ritmo cambia únicamente el intervalo de Mentor a 6 s desde la primera derrota en Z4. Las tres cuentas ganan en el segundo intento. En el intento 20, Mentor hace tres acciones de gestión en Z4 con cinco puestos y Ritmo hace siete con trece puestos. Probar una fase de preparación para que una compra pausada sea viable. Los perfiles avanzados que compran cada segundo pueden hacer varias compras por consulta.

**L03.** Cobertura intercepta un ataque completo. Parcial requiere al menos 12 pasos desde el aviso, reduce el daño un 65 % antes del redondeo y cuesta 20, 35, 50 o 65 de oro por región. Hasta Z3 inclusive, los controles de 60 intentos registran 240 caídos para Guiado, 6 para Cobertura y 9 para Parcial. Especialista termina con 189 bajas acumuladas frente a las 252 de Reclutar. También cambia sus compras y usa explosivos y torreta, por lo que la diferencia no aísla el efecto de la orden. Falta medir la reacción humana.

**L04.** Los controles avanzados no recorren todos los árboles. Reclutar termina con 628 herramientas y 124 méritos en el intento 20. Ritmo compra 68 niveles de Veteranía de media y conserva 595 herramientas y 6 méritos. La siguiente prueba debe comparar rutas de inversión permanente con el mismo ritmo de compras.

### Proyección · 21 cuentas y 420 expediciones

Se añadieron la Constelación, las doctrinas de Campamento, las obras de Base con puntos propios y las obras de era según disponibilidad. Las doctrinas de tecnología ya cuentan entre los 43 nodos. Se reparte inicialmente la mitad de los méritos para estrellas y la otra mitad para Veteranía. Las pasivas y diferencias de daño se aproximan mediante una fórmula agregada, sin reproducir el combate completo. La primera victoria proyectada de Reclutar ocurre en los intentos 6, 6 y 7. En Godot gana al primero en las tres semillas. **La curva aún no permite predecir la duración de la campaña.**

Excedente replica a Reclutar y puede comprar un distintivo conmemorativo por 24 herramientas tras una victoria cuando completa clases, tecnologías y doctrinas de Campamento y reserva el coste de las estrellas y obras pendientes. En 60 parejas se mantiene el progreso funcional. Al intento 20 el saldo medio baja de 368 a 96 herramientas. Con 32 por victoria repetida sobran ocho incluso al comprar el distintivo. Este gasto opcional sigue en evaluación.

### Reproducción

Con el kit importado, ejecutar `node plan/largo.cjs` desde la raíz para recalcular ambas matrices. El motor procesa seis trabajos en paralelo. Se puede recalcular solo la proyección con `--proyeccion` o las ocho estrategias de inicio con `--inicio` (informe aislado en `capturas/v22/inicio.html`). Usar `--reunir` con los datos ya calculados de la misma versión. Ejecutar `node plan/comprobar-largo.cjs` para comprobar los dos informes, filtros y tiempos hasta la primera victoria. Los HTML incluyen los resultados resumidos y funcionan sin servidor.

## 28 de diciembre de 2026 · Seguimiento de 20 expediciones

[Combate en Godot](controles.html) · [Proyección económica](largo.html). Tres semillas iniciales (19026, 20261 y 7741) y veinte expediciones consecutivas por cuenta. Los cortes de 5, 10 y 20 siguen las mismas cuentas. Cada intento usa la semilla inicial más el índice desde cero. El oro de expedición empieza en 30. Herramientas representa componentes y Veteranía disponible representa méritos. Los niveles de Veteranía se cuentan aparte.

### Controles completos · 240 expediciones

Testigo y Aprendiz caen en Z1. Guiado acepta el segundo Voluntario y cae en Z3. Cobertura usa la misma política, con una intercepción de 20 monedas en el primer ataque del líder contra un defensor expuesto por duelo. Los 60 intentos con Cobertura llegan a Z4 y caen allí. Hasta Z3 inclusive hay 240 caídos con Guiado y 6 con Cobertura. En Z4 se añaden 120. Son cifras acumuladas de bajas de unidades en combates programados. No miden la puntería humana.

**Incidencia reproducida en las tres semillas.** Aprendiz descubre la Exploradora en el segundo intento. Al reiniciar, `visitar()` considera el hito inicial de despliegue y `sincronizar_ejercito()` registra la primera liberación aunque la cuenta ha perdido siempre en Z1. La diferencia de +1 herramienta y +2 méritos del intento 3 queda identificada en el informe y en los campos de ajuste. Revisar la compatibilidad con partidas antiguas antes de cambiar producción.

### Proyección · 360 expediciones

El modelo usa los catálogos, hitos y costes de Godot. Reutiliza ingresos, decisiones y tiempos del primer intento de Reclutar V2 por zona y semilla. Cada zona proyectada cuenta el botín del frente y solo paga el premio del líder si se supera. El presupuesto, el riesgo, la cuota de mando y los caídos son hipótesis. No se simulan proyectiles, anatomía, pasivas ni la Constelación. El escenario asigna presión creciente de 0,87, 1,08, 1,28 y 1,51 por región, incrementos por zona y variación por semilla. Los perfiles comparten las tiradas. Ninguno compra fuera del laboratorio.

| Prueba | Lectura provisional | Qué queda por validar |
|---|---|---|
| 5, 10 y 20 | Reclutar dispone de 3, 12 y 308 herramientas de media. Al final las 18 cuentas tienen las 43 tecnologías. | Incluir otros destinos de componentes antes de ajustar precios. |
| Curva regional | Reclutar gana por primera vez en los intentos 9, 9 y 7. | Comparar el tiempo total de juego con sesiones humanas. |
| Órdenes | Dividir el mayor hueco con órdenes de 20 monedas deja un máximo de 30 s por construcción. | Probar aceptación parcial, utilidad y fatiga en combate. |
| Mando | Reserva y Especialista presupuestan lo mismo por zona. Se ensaya una reducción de presión con probabilidad del 70 % y una cuota de bajas supuesta del 10 %. | Medir el beneficio real en zonas avanzadas. |
| Estrategias | Equipar, Fortificar y Reclutar ganan 38 de 60 veces cada uno. | Su fuerza deriva de coeficientes del modelo. Contrastar las tres rutas en Godot. |

Ejecutar `node plan/largo.cjs` para regenerar ambos informes desde la referencia V2. `--reunir` reutiliza las series de `capturas/largo/`. Se validan semillas, número de expediciones, continuidad de los saldos permanentes y liquidación del oro. Los resultados son experimentales.

## 28 de diciembre de 2026 · [Piloto V2.1](economia21.html)

Una semilla (19026), dos intentos consecutivos, once perfiles. Se compara cada perfil existente con la misma cuenta de V2. Guiado y Equipar son variantes nuevas. Los cambios se ensayan juntos en memoria. Esta muestra sirve para detectar problemas y requiere más semillas y jugadores antes de elegir precios definitivos.

| Pregunta | Regla ensayada |
|---|---|
| ¿Ayuda el aviso inicial? | Guiado acepta el segundo Voluntario en su próxima decisión de 12 segundos si puede pagarlo. Aprendiz conserva su política. La aceptación se simula, queda diseñar el aviso. |
| ¿Peligra el muro? | Desde Z4 uno de cada ocho enemigos del frente cercano aparece al 35 % de la distancia habitual. |
| ¿Compensa equipar? | Recargo compartido del 2 % por soldado extra hasta el 20 %. Equipar reserva para completar piezas antes de repetir una clase. |
| ¿Ayuda apuntar? | Se ensaya un aumento de daño según la zona y el arma. Se mantienen los objetivos, el calor y los costes de V2. |
| ¿Compensa completar la campaña? | Ocho componentes adicionales solo en la primera victoria final. Comparar por minuto de combate y al repetir. |
| ¿Se reducen las esperas? | Desde Z4 los perfiles rápidos vuelven a consultar el taller al segundo siguiente tras gastar en piezas de una clase. Se mide el mayor intervalo sin gestión, sin contar disparos. |

Ejecutar `node plan/piloto.cjs` desde la raíz tras actualizar la referencia V2. El comando usa Godot en memoria, valida las filas y publica la tabla local. Usar `--reunir` únicamente para reconstruirla con los mismos datos de `capturas/f21/`. El informe principal conserva la matriz de tres semillas de Actual y V2.

**Resultados de las 22 expediciones de 06968a1.** Guiado alcanza Z3 dos veces, Aprendiz cae en Z1. Equipar pierde en Z1 y gana al repetir. Fortificar pasa de cero golpes al muro a 14 y 15. Reclutar obtiene 35 y 32 componentes, con 2,22 por minuto en la primera vuelta frente a 2,13 de Voluntarios. Especialista aporta 10,03 % y 10,06 % de las bajas, pero pierde ocho y cuatro defensores igual que Reclutar. Las pausas de Reclutar se mantienen en 102 y 100 segundos. Revisar la primera compra de equipo, la protección de unidades y las decisiones tardías antes de ampliar la muestra.

## 28 de diciembre de 2026 · Economía V2 en el laboratorio

**Decisión provisional.** Mantener V2 en pruebas. El pelotón crece y absorbe más monedas, pero la primera derrota sigue sin enseñar a progresar y algunos ejércitos anulan el peligro del muro. La campaña jugable, sus compras manuales y los guardados siguen intactos.

En **Actual frente a V2**, filtra por perfil, semilla e intento. Cada punto de la gráfica cuenta solo las parejas que alcanzaron esa zona. Consulta también los resultados finales para detectar quién se quedó atrás. En **V2 experimental** se pueden revisar las compras y bajas de una expedición concreta. El ensayo del Bastión con 3.000 zombis se presenta aparte.

### Las cinco reglas que se ensayan juntas

1. **Crecimiento del ejército.** Cada puesto tiene un combatiente individual. El cupo base por zona es 4, 6, 9, 10, 15, 21, 25, 34, 43, 50, 62 y 70. Cada avance de era y cada obra añaden dos plazas, con techo regional de 10, 25, 50 y 80. Hay límites por clase. Una baja bloquea su puesto hasta la zona siguiente.
2. **Reclutar o equipar.** Cada clase conserva el precio de su primera unidad. Los refuerzos parten de 31, 60, 100, 160, 330 y 550 monedas según clase. Cada refuerzo posterior encarece el siguiente un 12 % en Voluntarios y un 6,5 % en las demás clases. Al comprar equipo común o especialización se suma un 5 % por cada miembro vivo adicional de la clase, hasta un 50 %.
3. **Presión de la horda y del líder.** La dificultad depende de la zona. La vida del frente cercano alcanza 5,4 veces la inicial de referencia de Z12 y la del líder se multiplica por 6 en esa zona. También aumentan los golpes. Se mantiene la simulación exterior de producción.
4. **Premios de expedición.** El primer cierre de cada región aporta un componente extra y la primera victoria final añade otros cuatro. Al caer se premian las regiones completadas y el récord de derrota. El retorno usa la progresión de la cuenta en memoria. Se distingue el premio bruto de lo que queda tras invertir.
5. **Mando opcional.** Ocasional dispara un segundo cada 16. Activo dispara hasta dos cada siete y recibe una granada y una mina por zona. Especialista puede comprar niveles de torreta por 160, 420 y 950 monedas durante la expedición y un lote adicional por zona desde Z4 por 40, 90 o 180 según región. Se modela el calor y se apunta por programa al frente cercano. Quedan fuera los duelos y las bajas del perímetro exterior.

### Resultados emparejados

Referencia de campaña de la medición del día 27, reutilizada del informe de `67b7856`. Simulación V2 en `cd3819a`. Diez perfiles comunes, semillas 19026, 20261 y 7741 y dos expediciones consecutivas por cuenta. A las 60 expediciones actuales y 60 V2 se suman 18 V2 con mando. En total, 1.239 zonas y otros 21 asedios del Bastión. Los tiempos cuentan combate simulado y excluyen lectura, menús y planificación. Las decisiones son programadas. Al variar cinco reglas a la vez, queda pendiente aislar la contribución de cada una.

| Indicador | Actual | V2 |
| --- | ---: | ---: |
| Victorias en las 60 parejas | 36 | 36 |
| Media del mayor intervalo sin decidir en las 60 parejas | 72,3 s | 70,6 s |
| Puestos ocupados en Z12, incluidos caídos, en las 36 victorias comunes | 6,6 | 77,0 |
| Monedas al entrar en Z12 en esas victorias | 7.987 | 4.276 |
| Monedas al cerrar esas victorias | 10.614 | 5.728 |
| Gasto en reclutas por victoria | 6.887 | 15.272 |
| Gasto en equipo por victoria | 9.787 | 6.306 |
| Golpes al muro antes de los duelos por expedición ganada | 203,3 | 17,9 |

**L01 · Primera compra.** Aprendiz vuelve a caer en Z1 las seis veces. Refuerzo llega a Z3 al repetir, frente a Z4 antes. Probar si se entiende cuándo comprar el segundo Voluntario por 31 monedas, compararlo con una mejora y explicar la próxima vacante. Validar con jugadores nuevos en R04.

**L02 · Presión y gasto.** Reclutar, semilla 19026, primer intento, ocupa 2, 5, 7, 10, 17, 23, 29, 38, 47, 56, 68 y 76 puestos. Fortificar llega a 80 en las seis expediciones y evita todos los golpes al muro previos a los duelos. Perforante y Napalm terminan su primer intento con más dinero que antes. Probar por separado el coste de los refuerzos y la presión tardía. Revisar si hay motivos para comprar equipo cuando crece el pelotón.

**L03 · Mando.** Las seis expediciones de cada variante ganan, igual que Reclutar V2 sin intervención. Ocasional, Activo y Especialista aportan el 0,11 %, 0,88 % y 4,16 % de las bajas del frente cercano. En Z12 aportan el 0,07 %, 0,39 % y 3,29 %. Especialista gasta 2.460 monedas de media y reduce los golpes previos a los duelos de 62 a 54,3. Los defensores caídos se mantienen en seis de media. De 63 granadas se atribuyen 14 remates y de 126 minas, 124. Medir también daño previo al remate, probar otra selección de objetivos y comparar a igual gasto. Quedan la puntería humana y el tiempo de fotograma P95 en juego.

**L04 · Volver a jugar.** Reclutar obtiene 27 + 32 componentes brutos frente a 19 + 32 antes. Voluntarios cae en Z7 en vez de Z11 y recibe 15 + 2 frente a 27 + 11. La primera victoria da más por expedición, aunque en la primera vuelta Voluntarios aún consigue unos 2,1 componentes por minuto de combate frente a 1,7 de Reclutar. Testigo recibe un componente y un mérito al caer en Z1 y cero de ambos al repetir. Comprobar la recuperación del principiante, el rendimiento por minuto con tiempos de retorno reales y un objetivo territorial opcional.

### Cómo mantener la comparación

Desde la raíz, `node plan/simular.cjs` recalcula las dos economías y el Bastión, valida compras, saldos, formaciones y continuidad y regenera el informe. Para iterar con una selección sin sustituir el informe completo, ejecutar por ejemplo

```powershell
node plan/simular.cjs --perfiles=aprendiz,refuerzo,especialista --semillas=19026 --intentos=2
```

Se añade Reclutar como control de mando y se escribe `capturas/f01-parcial/informe.html`. Solo si la referencia sigue vigente, añadir `--referencia=plan/equilibrio.html` para reutilizar la campaña actual y el Bastión. Para recomponer el HTML de una ejecución existente, repetir sus opciones con `--reunir` y la misma carpeta de datos. En Godot directo, `f01_campana.gd` usa la economía actual salvo que se indique `--economia=v2` después de `--`.

Pasaron las pruebas de ejército, mando y premios con doble carga en memoria, además de las comprobaciones de la matriz y de los filtros del informe. Antes de integrar, probar guardados en perfiles aislados. [Encargo visual para Gemini](encargo_gemini_v2.md).

## 27 de diciembre de 2026 · Primera medición de F01

La referencia de juego es `39c65fe`. El laboratorio ejecuta la campaña en memoria y conserva sus resultados en el HTML. Se mantienen los precios, la dificultad y el límite actual de siete puestos de campaña. La torreta, las minas y las granadas manuales están en el ensayo independiente del Bastión.

Elige **Intento 1** para ver la primera expedición. En **Recursos por expedición** compara el valor de avanzar y de repetir. La gráfica permite cambiar de indicador, destacar una curva y abrir una tabla de medias con su número de muestras. El detalle muestra hasta qué zona llegó cada cuenta y qué hizo con sus recursos.

### Qué probar a continuación

| Orden | Evidencia medida | Experimento propuesto y señal de mejora |
| --- | --- | --- |
| 1 · L01 y R04 | Aprendiz cae en El Pinar las seis veces. Refuerzo juega idéntico al principio. En el segundo intento prioriza al segundo Voluntario con el mismo límite de una acción cada 12 s y llega a Piedralba en 3/3 cuentas. | Enseñar qué cambia por 31 monedas cuando se pueda contratar y explicar la vacante al perder. Probar si una persona nueva descubre la opción, cuándo la usa y si entiende cómo pasar El Pinar sin compras forzadas. |
| 2 · L04 | Caer en Ciudad Central con Voluntarios otorga **27 componentes brutos** en la primera expedición frente a **19** por completar las doce zonas con Reclutar. Al repetir son 11 frente a 32. En dos vueltas, 38 frente a 51. | Comparar el premio de la primera victoria con la compensación de derrota. Probar un incentivo al primer cierre regional y final, conservando una recuperación útil. Medir también intentos cortos y los tiempos reales de regreso. |
| 3 · L02 | Logística vence con cuatro puestos en Z12 del primer intento. Llega a esa batalla con 20.843 monedas de media. Voluntarios con obras llega a Z11 en las seis expediciones sin otra clase. | Comparar más plazas y una mejora de equipo alternativa en Pueblos. Medir en qué zonas el nuevo recluta reduce bajas, gasto antes del último jefe y saldo sin uso. Separar el efecto de las mejoras globales de Base y Veteranía del de la doctrina. |
| 4 · L03 | Bastión sin apoyo conserva 75,3 de 80 soldados. Tres ráfagas dirigidas conservan 80 de 80 y causan 32 bajas propias de media. Con explosivos solos hay 3,3 brechas nuevas, frente a 3 con la demostración completa. | Variar el frente inicial y medir puntería humana, calentamiento y explosivos por separado. Tras integrar el mando, comparar equipo básico y especializado con igual presupuesto, comprobar premios, ayudas por cada diez bajas, duelo, automatización, tiempo ausente y P95. Mantener viable el combate automático. |

### Economía de la primera expedición

Tres semillas por fila. Promedios redondeados de monedas. Los puestos incluyen los caídos de esa zona. El saldo se mide después de los premios y de la liquidación por derrota.

| Perfil | Resultado | Puestos al final | Entrada a su última zona | Saldo al cierre | Mayor intervalo sin decisión |
| --- | --- | ---: | ---: | ---: | ---: |
| Voluntarios | 3 derrotas en Z11 | 2 | 14.804 | 0 | 69 s |
| Reclutar | 3 victorias | 7 | 5.586 | 11.702 | 104 s |
| Tranquilo | 3 victorias | 7 | 5.996 | 12.159 | 114,2 s |
| Fortificar | 3 victorias | 6 | 11.126 | 9.025 | 103 s |
| Perforante | 3 victorias | 7 | 4.174 | 1.961 | 93 s |
| Napalm | 3 victorias | 7 | 4.500 | 2.294 | 100 s |
| Logística | 3 victorias | 4 | 20.843 | 27.908 | 104 s |

La diferencia entre Logística y Perforante combina varias decisiones a la vez. Atribuirla únicamente a un arma o a una doctrina exigiría repetir el ensayo cambiando una sola variable. Parte del saldo llega cuando ya terminó el combate. Por eso se registra también el dinero a la entrada de cada zona.

El perfil Testigo solo realiza la compra inicial. Su primera derrota rápida proporciona 4,46 méritos por minuto simulado frente a 1,89 en Reclutar. Se excluyen cargas, menús y decisiones humanas. Conviene verificar este posible incentivo antes de modificar las recompensas. En el segundo intento de Reclutar se ganan 32 componentes y quedan 36 disponibles. Su política no invierte en tecnologías una vez descubiertas las clases. El remanente no demuestra que falten tecnologías disponibles.

### Método y límites

- **Campaña** · 10 perfiles × 3 semillas base (19026, 20261 y 7741) × 2 expediciones consecutivas. 525 zonas jugadas y 36 victorias finales de 60 expediciones. El reparto de estrategias es experimental. Estas proporciones no estiman la dificultad para el público.
- **Continuidad** · Cada pareja de expediciones usa un Reloj en memoria. Tras victoria o derrota se llama a `nueva_expedicion()`, que conserva progreso y aumenta la semilla. Cada cuenta empieza desde cero. El perfil recoge las pasivas disponibles al viajar, incluida Radio del Bastión antes de repetir una victoria. El intento 2 cambia tanto el progreso como el azar. Para aislar la decisión de compra, comparar Aprendiz y Refuerzo en el mismo intento y semilla.
- **Decisiones** · Las políticas usan las acciones de la simulación. Se cuentan habilidades, compras, reparación y elección de rama aceptadas durante el combate. Varias pueden coincidir en un mismo paso. Se excluyen los menús, las compras permanentes entre zonas y el reclutamiento inicial obligatorio. El intervalo máximo incluye la apertura y el cierre. Puede haber opciones sin usar. Las horas reales del objetivo de F01 requieren sesiones de jugadores.
- **Contabilidad** · Entrada con bonos antes de contratar, más ingresos, menos reclutamiento, equipo, reparaciones y retirada al caer, igual a saldo final. El rescate se registra por separado dentro de la retirada. Componentes y méritos muestran premios brutos y saldos tras cada zona antes de las próximas compras. En Z12 se incluyen las bajas exteriores en el total, con las reglas de botín del juego.
- **Bastión** · 7 perfiles × 3 semillas. La colocación inicial de 80 defensores y 3.000 infectados permanece fija. Las semillas varían la secuencia de combate. Las órdenes están programadas, incluida la puntería ideal. Se miden golpes a soldados y brechas nuevas. En campaña se miden golpes al muro previos al duelo. No se suman ambos ensayos.
- **Repetibilidad** · Una segunda ejecución de la primera expedición con 19026 reprodujo los 86 registros de campaña y los 7 del Bastión campo por campo. Revisado el informe en Chrome a 800 y 1280 píxeles de ancho. Comprobados filtros, indicadores, saldos y transiciones.

### Repetir y comparar

Desde la raíz, después de importar el proyecto en Godot 4.8, con Node disponible, ejecutar en PowerShell.

```powershell
node plan/simular.cjs
```

Por defecto ejecuta hasta cuatro procesos en paralelo, escribe JSON y registros en `capturas/f01/` y actualiza `plan/equilibrio.html` al validar la matriz. Usa el motor de consola del kit de Windows o la ruta del ejecutable en la variable de entorno `GODOT`. Para comparar un cambio sin reemplazar la referencia, elegir rutas independientes.

```powershell
node plan/simular.cjs --datos=capturas/variante --salida=capturas/variante/informe.html --tareas=2
node plan/simular.cjs --datos=capturas/rapida --salida=capturas/rapida/informe.html --semillas=19026 --intentos=1
```

Para regenerar el informe con los JSON ya calculados se añade `--reunir` al mismo comando. Usar una carpeta por versión para no mezclar ejecuciones. Los dos ensayos también se ejecutan sin Node y muestran el resumen por consola.

```powershell
& '.\motor\Godot_v4.8-stable_win64_console.exe' --headless --path juego --script ../pruebas/f01_campana.gd -- --perfiles=aprendiz,refuerzo --semillas=19026 --intentos=2
& '.\motor\Godot_v4.8-stable_win64_console.exe' --headless --path juego --script ../pruebas/f01_apoyo.gd -- --semillas=19026
```

En cada revisión añadir aquí la fecha, revisión del juego, variable modificada, perfiles afectados, resultados comparables, decisión y tarea pendiente. Actualizar el estado del [plan](../PLAN_1_0.md) y regenerar el tablero. A fecha del 27 de diciembre, los experimentos de cupo, armamento, contratos, veteranos individuales y nuevas dificultades eran propuestas.

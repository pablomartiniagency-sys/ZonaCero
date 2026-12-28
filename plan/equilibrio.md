# Zona Cero · Registro del laboratorio de equilibrio

[Abrir el informe interactivo](equilibrio.html) · [Tablero de producción](../Plan.html) · [Plan y criterios de cierre](../PLAN_1_0.md)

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

En cada revisión añadir aquí la fecha, revisión del juego, variable modificada, perfiles afectados, resultados comparables, decisión y tarea pendiente. Actualizar el estado del [plan](../PLAN_1_0.md) y regenerar el tablero. Los experimentos de cupo, armamento, contratos, veteranos individuales y nuevas dificultades siguen como propuestas.

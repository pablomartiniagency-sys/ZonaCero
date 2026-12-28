# Zona Cero · Segunda revisión visual para Gemini

## Encargo listo para copiar

Continúa la maqueta de la Estación de Reclutamiento que ya está en `taller/campamento_v2/`. Trabaja solo en esa carpeta y conserva la primera propuesta para comparar. Revisa AGENTS.md y el laboratorio `plan/equilibrio.html` en modo V2 experimental. No edites la campaña, las pruebas, el tablero, los guardados ni el laboratorio. No hagas commits ni publiques cambios.

Adapta la estación a una guarnición de hasta 80 soldados. Agrúpalos visualmente por clase con retrato y cantidad, deja ver las vacantes y distingue puestos ocupados, supervivientes y caídos. Un caído bloquea su puesto hasta la zona siguiente. Evita dibujar 80 tarjetas. Distingue cupo total y tope de clase. El pelotón dispara automáticamente y la torreta del jugador es opcional, con mira manual, calor y cuatro niveles. La era militar y el nivel de la torreta son independientes. Conserva Amanecer como etapa visual de epílogo.

Usa estos ejemplos experimentales del laboratorio. Son cierres de batalla del perfil Especialista, primera expedición con semilla 19026. El saldo ya incluye el premio. Los importes de torreta y lote indican el gasto realizado durante la zona. Separa la vista de cierre de la vista de compra para que no parezca que ese dinero se vuelve a cobrar.

| Zona | Puestos ocupados / cupo | Vivos | Saldo | Componentes | Méritos | Torreta | Lote |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: |
| El Pinar | 2/4 | 1 | 176 | 1 | 2 | I de inicio | 0 |
| Piedralba | 10/12 | 10 | 178 | 1 | 2 | II por 160 | 40 |
| Río Claro | 29/29 | 29 | 1.113 | 3 | 2 | III por 420 | 90 |
| Nueva Aurora | 56/56 | 56 | 3.320 | 4 | 3 | IV por 950 | 180 |
| Último Bastión | 76/76 | 73 | 5.531 | 12 | 10 | IV ya adquirida | 180 |

Añade el caso Fortificar en Último Bastión, semilla 19026 e intento 1, con 80/80, 77 vivos, 2.721 monedas, 11 componentes y 10 méritos. En este perfil no hay intervención de mando. Para la primera decisión muestra 1/4 puestos y un segundo Voluntario por 31 monedas, con alternativa de equipo. Enseña un caso con dinero insuficiente. Tras caer se conserva la progresión permanente. Los niveles comprados de torreta duran una expedición y el lote de granada y mina dura una zona. Las cifras son hipótesis, no precios aprobados. Marca como ejemplo todo reparto de clases que no figure en el laboratorio.

En las capturas pequeñas revisa especialmente el encabezado, los precios dentro de las tres tarjetas de equipo y el texto de recuperación al caer. Entrega la comparativa antes y después a 800 × 450 y 1280 × 720 con texto legible, sin recortes y sin integrar código de producción.

---

## Encargo inicial archivado

Trabajamos en paralelo en la rama local `codex/produccion`. Lee AGENTS.md y revisa el estado sin cambiar de rama. Codex está implementando el laboratorio experimental de Economía V2. Tu tarea es una propuesta visual independiente para que el jugador entienda cómo crece su ejército entre zonas.

Trabaja exclusivamente en la carpeta nueva `taller/campamento_v2/`. Deja ahí las maquetas, los recursos nuevos y un README con la forma de verlos. No edites archivos de producción, pruebas, plan, laboratorio, guardados ni documentación compartida. No hagas commits, pull, push, cambios de rama ni limpieza del repositorio. Usa recursos existentes en lectura y respeta el arte y la escala de píxel del Campamento.

Prepara una vista de la estación de reclutamiento en las cuatro eras militares (Refugio, Puesto avanzado, Operaciones y Mando). Conserva las cinco etapas visuales del Campamento actual. Propón cómo se corresponden sin sustituir sus recursos. Muestra barracones que se ocupan, el pelotón, el puesto de mando y una torreta que evoluciona con el bastión. Usa datos de muestra claramente rotulados. Las cifras definitivas las dará el laboratorio.

En cada vista deben entenderse las plazas ocupadas y libres, la próxima ampliación, el precio de un nuevo soldado, el equipo disponible y la alternativa de invertir en la torreta o en suministros. Separa monedas de expedición, componentes y méritos permanentes. Explica qué se conserva al caer. Para la primera decisión usa el segundo Voluntario por 31 monedas. Incluye una variante con cupo lleno, otra con saldo insuficiente y otra después de perder. No añadas moneda nueva, gasto automático ni controles obligatorios de disparo.

Entrega una comparativa visual legible a 800 × 450 y 1280 × 720, con una lista de recursos reutilizados, propuestas y cuestiones por validar. No conectes el diseño al juego ni presupongas que los nuevos precios están aprobados. Al terminar indica las rutas exactas para que Codex pueda revisar e integrar la propuesta después.

# Zona Cero · Traspaso de desarrollo de la 0.7

**Actualizado: 23/12/2026.** Esta guía permite que otra persona se incorpore al proyecto sin tener que reconstruir todo el contexto de las entregas anteriores.

## 1. Punto de partida real

- Rama de desarrollo y rama predeterminada: `codex/produccion`.
- Código de campaña [0.7 · 1cc5ab4](https://github.com/pablomartiniagency-sys/ZonaCero/commit/1cc5ab4bc28ef6c3781da0ecc9b0e31de994b1ac), sobre la [base visual 0.6](https://github.com/pablomartiniagency-sys/ZonaCero/commit/62826ae72868023d1c8317349c4beee3b838654e).
- J01–J04 y E02–E06 tienen pruebas de cierre. Quedan abiertas las [incidencias de El Pinar y Las Eras](GUIA_DE_PRODUCCION.md#prueba-jugador-07). Consultar R01–R04 en el plan antes de empezar la 0.8.
- El proyecto indica `0.7.0`. El kit de Windows permite comprobar la campaña y generar una copia con perfil de prueba aislado.
- Los ejecutables, las partidas y las capturas quedan en local. La publicación comercial sigue pendiente.

Fuentes de verdad: [Plan de producción](PLAN_1_0.md), [Guía de producción](GUIA_DE_PRODUCCION.md) y [AGENTS.md](AGENTS.md). Para jugar, [manual](MANUAL.md). Las versiones antiguas del README y de las descargas sirven como referencia histórica, no como base de desarrollo.

## 2. Qué juego estamos construyendo

Zona Cero es un juego de defensa incremental y roguelite en Godot 4.8 (2D), inicialmente para Windows. El pelotón combate automáticamente; las decisiones del jugador consisten en reclutar, elegir habilidades, mejorar la defensa, invertir recursos y progresar con cada intento.

La campaña tiene cuatro regiones (Aldeas, Pueblos, Ciudades y Metrópolis), doce zonas, de uno a cuatro carriles y 24 lugares reconstruibles. La meta comercial es una campaña de 3 a 6 horas para Steam. Duración, equilibrio y rendimiento del extremo final aún no se consideran cerrados.

## 3. Qué hereda la 0.7 de las entregas anteriores

| Frente | Estado disponible en 0.6 |
| --- | --- |
| Campaña | Progresión continua por 12 zonas, 24 lugares y 12 pasivas. Guardado continuo v6 y victoria final. |
| Combate | Seis clases, equipo, especializaciones, habilidades de ronda y eventos de oleada. La 0.7 amplía las rutas de las cinco clases que acompañan al Voluntario. |
| Progresión | Campamento, Gran Constelación de 28 estrellas y 6 puentes, 72 mejoras de Veteranía, 43 de Tecnología, cuatro doctrinas, obras y cuatro eras de fortificación. |
| Automatización | Reclutamiento y encargos automáticos con monedas, descubrimiento secuencial, simulación de ausencia y recuperación. |
| Arte | Manifiesto central, escaparate de seis pestañas, 34 hojas normalizadas, seis clases × ocho evoluciones, 48 complementos, vehículos, cuatro jefes regionales, seis minijefes integrados, doce portales y VFX. Existen activos provisionales reservados a 0.8. |
| Calidad | La guía registra la batería completa de Windows de 0.6 con cero fallos, validación de 51 recursos y 327 celdas, y revisiones a 800×450 y 1280×720. Es evidencia histórica de ese corte, no una nueva ejecución ni una beta externa. |

## 4. Criterios de la 0.7 y pruebas para futuras regresiones

La prioridad de 0.7 es que el juego resulte claro, divertido y coherente antes de dedicar más tiempo al acabado gráfico. Los cuatro bloques mantienen las referencias del plan.

### J01 · Flujo único y primeros tres minutos

- Portada limpia: Jugar/Continuar, Pantalla completa, Salir y volumen discreto. Las demos quedan accesibles desde los argumentos de desarrollo, no como partidas normales.
- Un solo perfil que conecte Portada → Campamento → Mapa de zonas → Combate → Campamento. La camioneta debe abrir el mapa correspondiente al progreso de ese perfil.
- Cuatro estaciones diferenciadas: Hoguera (pelotón/equipo), Taller/Generador (obras con componentes), Telescopio (Constelación con méritos) y Camioneta (mapa). Avisos solo cuando haya una acción real disponible.
- Eliminar controles duplicados y de prueba en mapa y combate; arreglar el volumen que tapa la placa de rango y los textos/solapamientos detectados en portada y Constelación.
- Presentar los recursos cuando resulten relevantes. Primer objetivo: reclutar el Voluntario, entender el disparo automático, llegar a una primera habilidad y elegir qué hacer sin un muro de menús.

**Cierre:** un recorrido desde perfil nuevo con entrada y retorno al Campamento, derrota/reintento o avance, guardado y dos cargas consecutivas sin duplicar recompensas; probar interfaz en dos resoluciones. Las pruebas antiguas deben adaptarse al flujo, no desactivarse.

Archivos de entrada: [inicio](juego/inicio/inicio.gd), [Campamento](juego/campamento/campamento.gd), [mapa](juego/campamento/mapa_campana.gd), [defensa](juego/partida/defensa.gd), [marcador](juego/partida/marcador.gd), [consultas](juego/partida/consultas.gd), [continuidad](juego/simulacion/continuidad.gd).

### J02 · Bucle divertido y curva de escalado

- Revisar la economía de monedas, componentes y méritos desde Zona 1 hasta Zona 12. Definir qué decisión es significativa en cada ronda, con las compras, el riesgo y las recompensas legibles.
- Medir cuánto tarda en acceder el jugador a nuevas decisiones y cómo modifica cada mejora el combate. Evitar estrategias dominantes y exceso de monedas; los números finales se equilibrarán en 0.9.

**Cierre:** registrar recorridos/semillas representativas con tiempos, recursos, compras y resultados antes y después; demostrar decisiones diferentes con consecuencias y sin bloqueo económico accidental.

Archivos: [partida](juego/simulacion/partida.gd), [progreso](juego/simulacion/progreso.gd), [campaña mundial](juego/datos/campana_mundial.gd), [región](juego/datos/region.gd), [maestría](juego/simulacion/maestria.gd).

### J03 · Pasillos, carriles y salidas hacia la base

- Diseñar recorridos legibles y con separación visual, de los focos de la derecha hacia la posición del jugador; diferenciar caminos, accesos, defensas y zonas de combate. Hacer que la cámara acompañe la aproximación sin perder contexto.
- Validar escenarios desde uno hasta cuatro carriles, progresión de barricadas y objetos de escenario. Las variantes de madera, acero y tierra y los estados entero/dañado/roto ya tienen referencias visuales en la biblioteca.
- No convertir automáticamente el arte de prototipo en una mecánica terminada: distinguir decorado, interacción y colisión.

**Cierre:** comparación visual de los cuatro tipos de frente, sin superposición ilegible ni cortes al cambiar la cámara; pruebas de rutas, estados de defensa y continuidad de la campaña.

Archivos: [frente](juego/vista/frente.gd), [aserradero](juego/vista/aserradero.gd), [portales](juego/vista/portales_vista.gd), [puesto](juego/partida/puesto.gd), [biblioteca de arte](juego/arte/biblioteca/README.md).

### J04 · Árboles H al nivel del Voluntario

- Usar el Voluntario como referencia para profundizar las rutas de Exploradora, Cazador, Soldado, Francotiradora y Comando, con decisiones y sinergias diferenciadas.
- Mostrar el resultado de cada elección en el juego, no únicamente en una ficha: evolución visual, complementos y aspecto definitivo coherentes con el catálogo.
- H contiene habilidades temporales de ronda; no duplicar la progresión permanente del Campamento.

**Cierre:** probar opciones distintas para cada una de las seis clases, su efecto en partida, sus desbloqueos, pausa del panel y persistencia sin duplicaciones. Registrar qué se probó y qué queda pendiente.

Archivos: [habilidades de clases](juego/datos/habilidades_clases.gd), [árbol de clase](juego/partida/arbol_clase.gd), [Voluntario](juego/datos/voluntario.gd), [defensor evolutivo](juego/vista/defensor_evo.gd).

Los registros de cierre y los límites de las pruebas están en la [guía de producción](GUIA_DE_PRODUCCION.md). Para revisar una regresión, repetir las pruebas correspondientes al bloque afectado.

## 5. Arrancar y probar en otro PC

1. Instalar Git o GitHub Desktop. El repositorio es público y se puede clonar sin permiso de escritura. Para contribuir directamente se necesita acceso concedido por el propietario; mientras tanto se puede preparar una propuesta de cambios desde un fork.
2. En PowerShell:

   ```powershell
   git clone --branch codex/produccion https://github.com/pablomartiniagency-sys/ZonaCero.git
   cd ZonaCero
   git log -5 --oneline
   git status --short --branch
   ```

3. Utilizar Godot 4.8. Las instrucciones y el enlace del kit de Windows están en [README](README.md#continuar-en-otro-pc-con-windows). Copiar `motor` junto a `juego`, o configurar `GODOT4` con la ruta al ejecutable de Godot. No subir el motor ni la caché.
4. Abrir la raíz del repositorio en Codex si se utiliza IA. Importar [juego/project.godot](juego/project.godot) en el editor, o usar:

   ```powershell
   & '.\Zona Cero.cmd' --editor
   & '.\Zona Cero.cmd' --taller
   & '.\Zona Cero.cmd' --primera-linea
   & '.\Probar 0.7.cmd'
   & '.\Zona Cero.cmd' --comprobar
   ```

   `--taller` inspecciona el catálogo y `--primera-linea` prueba El Pinar sin guardado normal. Para jugar la campaña en silencio, usa `Probar 0.7.cmd`. Guarda en `user://prueba-local-07`. Los accesos `--campo`, `--mando`, `--campamento` y `--mapa05` se reservan al desarrollo.

5. Leer los resultados de la batería, no darla por válida solo porque arranca. Las pruebas están en [pruebas/](pruebas) y [juego/pruebas/](juego/pruebas). Comprobar especialmente guardado, determinismo, campaña y sprites. No usar partidas personales para ensayos.

## 6. Mapa del código y recursos reutilizables

| Ruta | Responsabilidad |
| --- | --- |
| [juego/inicio/](juego/inicio/) | Portada, acceso a campañas y laboratorios. |
| [juego/campamento/](juego/campamento/) | Campamento, mapa mundial y Gran Constelación. |
| [juego/datos/](juego/datos/) | Definiciones de campaña, progresión, clases, reglas y catálogo de arte. |
| [juego/simulacion/](juego/simulacion/) | Estado y lógica determinista a 60 pasos por segundo; economía, combate, continuidad y ausencia. |
| [juego/partida/](juego/partida/) | Escenas jugables, HUD, paneles, árboles y resultado. |
| [juego/vista/](juego/vista/) | Representación de personajes, frente, portales, efectos y marcos. |
| [juego/arte/](juego/arte/) | Recursos gráficos de producción. |
| [pruebas/](pruebas/) y [juego/pruebas/](juego/pruebas/) | Regresión de simulación, guardado, campaña y visual. |
| [plan/](plan/) | Tablero generado y evidencias históricas. |

La [biblioteca de 107 sprites](juego/arte/biblioteca/README.md) y su [catálogo JSON](juego/arte/biblioteca/catalogo.json) permiten localizar habilidades, arsenal, suministros, zombis, decorados, estructuras, fondos, pasarelas, barricadas y poses. Ver también [manifiesto de producción](juego/datos/manifiesto_arte.gd) y [anclajes](juego/datos/anclas_defensores.json). Reusar antes de generar, conservar ID y rutas, anclar por el centro inferior, usar filtrado Nearest donde corresponda y validar transparencia, cuadrículas y pivotes. Referencias y prototipos no son por sí mismos activos finales.

## 7. Trabajar entre dos personas sin perder avances

- Antes de editar, revisar estado local y remoto, y acordar quién se ocupa de cada tarea J. No trabajar simultáneamente sobre los mismos archivos críticos sin coordinarlo.
- La rama de desarrollo acordada es `codex/produccion`. Utilizar commits pequeños por tarea. Si se usa PR para revisar un cambio, el destino es esa rama; no introducir otra rama permanente de desarrollo sin acordarlo.
- Antes de comenzar, hacer `git fetch origin` y revisar `git status` y `git log -5 --oneline`. Con árbol limpio y rama sin divergencias: `git pull --ff-only`. Si hay divergencias o trabajo ajeno, detenerse y coordinar la integración; nunca hacer force-push, reset destructivo ni sobrescribir cambios no propios.
- Comparar `git log --oneline origin/codex/produccion..HEAD` tras el fetch y revisar `git diff` y `git diff --staged`. Actualizar la guía, el plan y las evidencias con el commit que se haya comprobado.
- Mantener separados datos, simulación y presentación. Monedas para reclutar; componentes para descubrimiento/tecnología/obras según la regla; ningún gasto automático de componentes. El juego se pausa al abrir Clases o Habilidades. La victoria requiere derribar al líder y sobrevivir.
- No subir perfiles, exportaciones, cachés ni archivos con claves. No copiar partidas personales de otro PC sin consentimiento y respaldo.
- Antes de cerrar cada tarea: prueba funcional, revisión en 800×450 y 1280×720 si hay cambios de interfaz, regresión y dos cargas si cambia progreso. Registrar fecha, commit, comandos, resultado real y cuestiones sin verificar.
- El plan es la fuente del tablero: al cerrar una tarea, actualizar [PLAN_1_0.md](PLAN_1_0.md), la [guía](GUIA_DE_PRODUCCION.md) y ejecutar `node plan/generar.cjs` y `node plan/generar.cjs --comprobar`. Conservar referencias de restauración anteriores. No modificar código y documentación de entregas ajenas para simular que todas las tareas están terminadas.

## 8. Qué vendrá después

- **0.8:** revisión de arte y Base viva; sustituir los cuatro minijefes provisionales (Acechador, Cirujano, Coloso, Matriarca), VFX, complementos e iconos que recoge la guía. Evolución física del Campamento.
- **0.9:** audio, ajustes, accesibilidad, rendimiento, equilibrio real de duración y QA; beta externa autorizada.
- **1.0:** empaquetado, pruebas de instalación, créditos y decisión de distribución.

**Para empezar hoy**, reproduce R01 en una ranura de prueba. Compara los PV por tramo del Refugio con los de la barricada al entrar en Las Eras. R02, R03 y R04 se pueden abordar por separado.

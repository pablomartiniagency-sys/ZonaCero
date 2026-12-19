# Zona Cero · Guía de producción

## Decisiones y continuidad

**19 de diciembre de 2026 · A01.** Se adopta Godot 2D para el proyecto de producción tras las pruebas de Legión. Se conservan por separado la [referencia de diseño web](../Incremental/GUIA_DEL_JUEGO.md), los prototipos y su [plan de trabajo](../ZonaCero-Godot2D/PLAN_1_0.md). El proyecto usa su propio repositorio Git, recursos locales y directorio de usuario `ZonaCero/Produccion`. La aplicación de esta entrega no genera partidas.

La meta es una campaña de defensa automática en pixel art 2D, con 12 zonas y seis clases. Los soldados mantienen su posición y los jugadores toman decisiones de compra y composición. Las monedas reclutan desde la primera unidad. Los componentes los gasta el jugador para descubrimientos y tecnología. Se mantienen los requisitos de supervivencia tras el líder y el descanso de la campaña. Una derrota debe poder explicarse y orientar la inversión siguiente.

## Entrega A01

La escena de inicio ofrece la portada y una vista ambiental de la Aldea del Pinar. Se han comprobado el arranque en Windows, la selección con teclado, la entrada y el regreso, el desplazamiento del paisaje y el encuadre en ventana estrecha y de escritorio. Las pruebas se ejecutan según [README.md](README.md). La portada es provisional y no contiene combate ni economía.

El paisaje procede de la copia local de `aldeas.png` de los prototipos de Zona Cero. Las familias Barlow, IBM Plex Mono y Jersey 10 incluyen sus licencias en `juego/fuentes/`. Mantener la revisión de procedencia y permisos de todos los recursos en la preparación comercial E01.

## Siguiente trabajo

En A02, separar simulación, datos versionados y presentación. Comprobar con una semilla común los saldos, bajas y tiempos con dibujo a 30, 60 y 120 FPS. El reclutamiento corresponde a A03. El ejecutable exportado corresponde a A06.

Al retomar, consultar el [tablero](../ZonaCero-Godot2D/Plan.html) y el estado de Git del repositorio de producción. Revisar cambios concurrentes, conservar el juego web y los prototipos y trabajar solo en la tarea acordada. Al cerrar una tarea, registrar evidencia fechada y actualizar el plan y el tablero desde la carpeta de planificación. Mantener una referencia de recuperación por entrega.

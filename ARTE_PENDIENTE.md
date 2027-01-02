# Zona Cero · Imágenes pendientes

Revisión de C20.11 · 2 de enero de 2027 · [Dirección artística](DIRECCION_ARTISTICA.md) · [Lote entregado](taller/lote_arte_nb/README_LOTE_NB.md) · [Tablero](Plan.html)

**Próximo lote de generación** · 9 banners, 3 edificios, 2 piezas del Gigante y 1 aserradero sellado. Son 15 archivos propuestos. Antes de pedir el aserradero, comprobar si uno de los cinco niveles ya sirve para la pantalla de victoria.

## Cómo mantener la lista

- **[PLACEHOLDER]** Hay una imagen o dibujo temporal visible. Marcar también el punto de uso con un comentario `# [PLACEHOLDER] ID · ARTE_PENDIENTE.md`. El jugador no ve la etiqueta. No renombrar recursos de Godot.
- **[PENDIENTE]** Falta la pieza. Dejar el espacio libre o mantener la información en la interfaz. No improvisar un edificio con iconos o formas.
- **[INTEGRAR]** El arte ya existe. Revisar la entrega y conectarla donde corresponda. Si se sigue viendo la versión antigua, conservar también su etiqueta provisional.
- **[REVISAR]** Falta decidir si se conserva el uso. **[OPCIONAL]** Mejora que puede esperar.

Al añadir una sustitución temporal, registrar en este archivo su ID, ruta, uso y condición de retirada en el mismo cambio. Al cerrar una pieza, comprobar todos sus usos, anclaje, transparencia y lectura en Vulkan a 800 × 450 y 1280 × 720. Retirar los comentarios correspondientes y dejar constancia de la prueba en la guía. Para localizar las marcas, ejecutar `git grep -n -F '[PLACEHOLDER]' -- '*.gd' '*.md'`.

## Lote para Nano Banana

### Prioridad 1 · Siluetas y edificios de las seis zonas jugables

Los nombres y tamaños de piezas nuevas son propuestas de entrega en el taller. Confirmar el encuadre antes de generarlas. Para edificios, PNG RGBA, perspectiva elevada 3/4, apoyo en el centro inferior, luz cálida localizada y sombras de contacto suaves. Sin personajes, texto, vehículos ni marcas de interfaz.

| ID | Estado | Pieza propuesta | Qué sustituye o completa |
|---|---|---|---|
| Z01 | [PLACEHOLDER] | `aserradero_sellado.png` · 747 × 402 | Victoria de El Pinar. La persiana y cerrojos se dibujan sobre `aserradero.png` en [el resultado](pruebas/c20_pinar_campamento.gd). Integrar el cierre en la ilustración y retirar el dibujo antiguo. Conservar los niveles del campamento. |
| Z03-A | [PLACEHOLDER] | `gigante_acciones.png` · 1024 × 256 | Las Eras usa la celda de personaje del Coloso en [combate](pruebas/c20_pinar.gd). Cuatro poses de 256 × 256, pies a y=244. Diferenciar su silueta del Coloso y conservar a este último para su zona. |
| Z03-B | [PENDIENTE] | `gigante_retrato.png` · 64 × 64 | Mismo diseño que Z03-A para aviso, ruta y resultado. Hoy no tiene retrato asignado en `HUD.CARA`. Mantener intactas las seis celdas del atlas existente. |
| Z04 | [PENDIENTE] | `botica_recuperada.png` · 768 × 416 | San Román. Fachada de pueblo, botiquín visible tras el cristal, contraventanas reparadas. |
| Z05 | [PENDIENTE] | `mina_sellada.png` · 768 × 416 | Valle Verde. Entrada entibada y cerrada, lámpara de inspección. |
| Z06 | [PENDIENTE] | `almacen_muelle_recuperado.png` · 768 × 416 | Puerto Viejo. Chapa, madera húmeda, portón asegurado y baliza. Comprobar el hueco en Operaciones sin tapar la camioneta. |

### Prioridad 2 · Contratación y especialidades

Todas estas imágenes existen en [la carpeta de banners](juego/arte/iconos/banners/). Sustituir cada una por PNG RGB de **384 × 190**, sin texto. Igualar caras, equipo, ropa y proporciones de [supervivientes](juego/arte/supervivientes.png) y [contratos nuevos](taller/lote_arte_nb/reemplazos_v08/contratos.png). Conservar espacio para la interfaz. Revisar las nueve juntas antes de cambiar producción.

| ID | Estado | Archivo | Motivo |
|---|---|---|---|
| B01 | [PLACEHOLDER] | `equipo_voluntario.png` | Voluntario |
| B02 | [PLACEHOLDER] | `equipo_exploradora.png` | Exploradora |
| B03 | [PLACEHOLDER] | `equipo_cazador.png` | Cazador |
| B04 | [PLACEHOLDER] | `equipo_soldado.png` | Soldado |
| B05 | [PLACEHOLDER] | `equipo_francotiradora.png` | Francotiradora |
| B06 | [PLACEHOLDER] | `equipo_comando.png` | Comando |
| B07 | [PLACEHOLDER] | `espec_napalm.png` | Napalm |
| B08 | [PLACEHOLDER] | `espec_perforante.png` | Munición perforante |
| B09 | [PLACEHOLDER] | `espec_rafaga.png` | Ráfaga |

## Recursos que ya tenemos

| ID | Estado | Uso actual y acción |
|---|---|---|
| C01 | [PLACEHOLDER] [INTEGRAR] | `juego/arte/iconos/contratos.png` de producción. El [reemplazo de 768 × 512](taller/lote_arte_nb/reemplazos_v08/contratos.png) ya se usa en las tarjetas de C20. Verificar los recortes de producción antes de sustituirlo. |
| J01 | [INTEGRAR] | [Hojas y retratos](taller/lote_arte_nb/minijefes/) de Acechador, Cirujano, Coloso y Matriarca, más el atlas de seis retratos. C20 usa la hoja del Acechador y tres retratos. Escudero y Carnicero conservan sus hojas aprobadas. El Incendiario ya tiene hoja y retrato regional. |
| M01 | [INTEGRAR] | 12/12 horizontes disponibles. Ocho en producción y [cuatro en el taller](taller/lote_arte_nb/fondos_campo/) para Río Claro, Costa Norte, Nueva Aurora y Ciudad Central. Piedralba ya usa su suelo definitivo. La ruta C20 tiene seis batallas jugables y seis destinos futuros. |
| E01 | [INTEGRAR] | 5/5 fondos limpios de campamento. [Refugio](taller/c206_arte/refugio_sin_camioneta.png) y [cuatro etapas](taller/lote_arte_nb/campamento_eras/) disponibles en C20. Conservar anclajes al migrar a producción. |

## Revisar antes de encargar más

| ID | Estado | Archivo o decisión |
|---|---|---|
| A01 | [PLACEHOLDER] [REVISAR] | `juego/arte/aldeas.png` · 1536 × 1024. Fondo antiguo del frente con carriles. Si sigue en producción, enfriar la luz y comprobar los recortes. |
| A02 | [PLACEHOLDER] [REVISAR] | `juego/arte/aldeas-atlas.png` y `aldeas-libre.png` · 1086 × 1448 cada uno. Revisar como pareja las seis filas del mapa antes y después de liberar una zona. |
| F01 | [PLACEHOLDER] [REVISAR] | `pruebas/arte/f03_peloton.png` · 1536 × 1024. Solo la prueba antigua de fortificación. C20 usa las seis clases canónicas. |
| Z02–03 | [REVISAR] | Puerta de la villa y Granero. Verificar si basta el arte de `juego/arte/escenarios/portales_12.png` antes de pedir variantes recuperadas para la base. |
| V01 | [OPCIONAL] | `juego/arte/vfx/vfx_combate.png` · 512 × 256. Mantener el atlas aprobado salvo mejora probada en movimiento. |
| V02 | [OPCIONAL] | `valle_verde_campo.png` · 1920 × 1080. Revisar los raíles del paisaje sin alterar la banda jugable. |

## Encargo para Gemini mientras no haya cuota

> Trabaja solo en `taller/c211_revision/README.md`, sin generar imágenes ni hacer commits. Lee ARTE_PENDIENTE.md y DIRECCION_ARTISTICA.md. Revisa la lectura de los 20 soldados y 10 escuderos y los avisos del Incendiario en Puerto Viejo. Propón posiciones, tamaños, iluminación y punto de apoyo para Z04, Z05 y Z06 en Operaciones. Comprueba si el arte existente resuelve Z01 y Z02–03. Indica qué conservarías y qué hay que generar. No cambies código, producción, laboratorio ni roadmap.

# Zona Cero · Biblioteca de sprites

Consulta [catalogo.json](catalogo.json) antes de crear una pieza. Contiene 107 PNG únicos de la biblioteca 01 y la prueba de El Pinar. Busca por `id`, `uso` o `ruta`. En Godot, añade la ruta relativa a `res://arte/biblioteca/`. Por ejemplo, `res://arte/biblioteca/barricadas/puntal_danado.png`.

| Carpeta | PNG | Contenido |
|---|---:|---|
| habilidades | 25 | Iconos del árbol del Voluntario. El ID sacos corresponde a Puntal. |
| arsenal | 7 | Iconos de armas. |
| suministros | 10 | Recursos y herramientas. |
| horda | 6 | Retratos de enemigos. |
| pinar | 12 | Decorado y objetos reutilizables, incluidos barril, farol y troncos. |
| estructuras | 4 | Puesto, aserradero, camión y torre. |
| fondos | 1 | Valle panorámico. |
| pasarelas | 12 | Madera, acero y tierra. Coloca entrada, alterna recta y parche, y termina en salida. |
| barricadas | 12 | Muro, Puntal, Bastión y Guardia. Cada uno tiene estado entero, danado y roto. |
| voluntario | 2 | Poses con pistola y carabina hacia la derecha. |
| caminantes | 16 | En zXY, X indica la variante y Y el fotograma de marcha hacia la izquierda. Ambos van de 0 a 3. |

Usa filtrado Nearest. Los pivotes numéricos se miden en píxeles desde la esquina superior izquierda. Alinea combatientes y barricadas por el centro inferior. Usa los PNG de pinar también en otras zonas cuando encajen. Las trampas, colisiones y mejoras se programan en la escena.

Para ampliar la biblioteca, conserva los ID y rutas existentes, usa nombres en minúsculas sin tildes y añade cada PNG nuevo al catálogo.

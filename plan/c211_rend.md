# C20.11 · Rendimiento de Puerto Viejo

[Datos por pasada](c211_rend.csv) · [Laboratorio](c211.html) · [Decisiones](c211.md)

Godot 4.8 estable, Vulkan Mobile, Radeon RX 6800 XT, 1920 × 1080, cámara táctica, sin sincronización vertical, audio simulado. Se mide el tiempo entre finales de dibujo con un paso fijo por imagen. La simulación se cronometra también por separado. Sin grabación ni laboratorio en paralelo durante las pasadas B1, B2 y A2.

Orden A1, B1, B2, A2. A corresponde al commit `96125cf` de C20.10, B a C20.11. Cada celda muestra las dos pasadas en orden, en milisegundos. El p95 es el tiempo por debajo del que queda el 95 % de las imágenes de esa pasada.

| Escena | Media A | Media B | p95 A | p95 B | Más de 16,67 ms en B |
|---|---:|---:|---:|---:|---:|
| El Pinar | 1,961 / 1,725 | 1,692 / 1,738 | 2,888 / 2,536 | 2,338 / 2,423 | 0/1904 |
| Entrada a la base | 1,909 / 1,613 | 1,601 / 1,618 | 2,817 / 2,630 | 2,504 / 2,409 | 0/120 |
| Campamento | 1,597 / 1,368 | 1,387 / 1,459 | 2,391 / 2,280 | 2,224 / 2,267 | 0/1440 |
| Valle Verde | 2,320 / 1,887 | 1,946 / 1,873 | 4,280 / 2,766 | 2,894 / 2,719 | 0/4314 |
| Último Bastión | 5,380 / 4,634 | 4,751 / 4,645 | 9,171 / 6,561 | 6,439 / 6,513 | 1/2806 |
| Puerto Viejo | — | 2,452 / 2,447 | — | 3,302 / 3,617 | 0/7082 |
| Con el Incendiario activo | — | 2,536 / 2,606 | — | 3,433 / 3,923 | 0/1940 |

En Puerto Viejo se repite la ruta experta de cinco escuderos. Se calienta la escena durante 45 imágenes en el paso 810 y se mide desde el 811 hasta el 4351, incluida la última caída. Las dos ejecuciones cierran en el paso 4303 con 501 cuerpos, 20 supervivientes y 38 de oro. La simulación consume de media 0,179 y 0,178 ms. El máximo total es 12,271 ms. La fila del líder es un subconjunto del puerto.

En Último Bastión, B1 registró una imagen de **58,150 ms**. De ese total, 58,148 ms transcurrieron fuera del cálculo de la simulación. B2 llegó a 14,641 ms. La referencia A excedió 16,67 ms en 5 de 2806 imágenes, con un máximo de 18,538 ms. El pico de B1 queda pendiente de reproducción. Las medias y el p95 no muestran una pérdida sostenida en este equipo. Dos pasadas no permiten atribuir el pico a una causa ni garantizar 60 FPS en otros equipos.

## Repetición

Ejecutar en cada versión con los recursos importados. Omitir el último caso en C20.10. La precarga del convoy se mide aparte y figura en el CSV.

```powershell
$motor = '.\motor\Godot_v4.8-stable_win64_console.exe'
foreach ($caso in 'c208_rend_pinar','c208_rend_bastion','c210_rend_valle','c211_rend_puerto') {
    & $motor --path juego --audio-driver Dummy --disable-vsync --resolution 1920x1080 --script "../pruebas/$caso.gd" -- --medir --camara=tactica
    if ($LASTEXITCODE) { throw "Falló $caso" }
}
```

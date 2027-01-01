# C20.10 · Medición a 1920 × 1080

[Datos por pasada](c210_rend.csv) · [Laboratorio](c210.html) · [Decisiones](c210.md)

Godot 4.8 estable, Vulkan Mobile, AMD Radeon RX 6800 XT, sin sincronización vertical, sonido simulado. Las pruebas se ejecutaron después de terminar el laboratorio y la grabación. Se mide el tiempo entre finales de dibujo con un paso fijo de combate por imagen. La parte de simulación se mide aparte. Las esperas del motor, la presentación y el trabajo de dibujo forman parte del total.

| Escena | Media C20.9 | Media C20.10 | p95 C20.9 | p95 C20.10 | Imágenes de más de 16,67 ms en C20.10 |
|---|---:|---:|---:|---:|---:|
| El Pinar | 2,366 ms | 2,615 ms | 3,601 ms | 3,583 ms | 0/1904 |
| Entrada a la base | 2,910 ms | 2,662 ms | 3,433 ms | 3,117 ms | 2/120 |
| Campamento | 2,281 ms | 2,318 ms | 3,177 ms | 3,100 ms | 0/1440 |
| Último Bastión | 6,719 ms | 6,605 ms | 12,769 ms | 11,948 ms | 3/2806 |
| Valle Verde | — | 2,660 ms | — | 4,002 ms | 3/6471 |

Cada columna presenta la media de los valores por pasada, también para los percentiles. El orden fue A1, B1, B2, A2. A corresponde al commit `4447d2e` en una copia aislada con el mismo proyecto importado. B corresponde a C20.10. Se añadió una tercera pasada de Valle Verde tras observar un pico. El juego con este mapa no existía en C20.9.

### Interpretación

- En El Pinar sube la media 0,249 ms. Las dos pasadas de C20.10 difieren en 1,047 ms entre sí. El p95 se mantiene cerca del anterior y ninguna imagen de esta escena supera el presupuesto de 60 FPS. Las cuatro pasadas terminan en el paso 3504 con 181 cuerpos, cuatro soldados y 35 de oro.
- La primera imagen al entrar en la base tarda entre 17,66 y 23,06 ms en C20.10. También superó el objetivo en ambas pasadas anteriores. El tramo estable mide las mismas tres pestañas en ambas versiones, Base, Convoy y Pelotón. Quedan fuera el primer acceso al atlas y la pestaña Progreso.
- En Último Bastión las cuatro pasadas terminan en el paso 1233 con 80 aliados, 3000 bajas únicas, 3000 cuerpos y dos brechas. El número de imágenes por encima del presupuesto pasa de nueve a tres. El máximo de C20.10 fue 21,22 ms.
- En Valle Verde se simula la ruta completa desde El Pinar y se mide desde el paso 2321 hasta el 4477, incluido el Acechador. Las tres pasadas terminan con 301 bajas, diez supervivientes y 405 de oro. La primera tuvo tres imágenes por encima del presupuesto y un máximo de 70,93 ms. Las dos siguientes dieron máximos de 5,34 y 5,49 ms. La simulación nunca superó 0,85 ms. No se ha aislado el origen del pico. Conviene registrar trazas de presentación si reaparece.

### Reproducción

Ejecuta cada caso por separado desde la raíz de la versión importada. La medición de Valle Verde solo está disponible en C20.10.

```powershell
$motor = '.\motor\Godot_v4.8-stable_win64_console.exe'
foreach ($caso in 'c208_rend_pinar','c208_rend_bastion','c210_rend_valle') {
    & $motor --path juego --audio-driver Dummy --disable-vsync --resolution 1920x1080 --script "../pruebas/$caso.gd" -- --medir --camara=tactica
    if ($LASTEXITCODE) { throw "Revisar $caso" }
}
```

# Rendimiento de C20.8 frente a C20.7

[Resultados por ejecución](c208_rend.csv) · [Laboratorio](c208.html) · [Rodaje y decisiones](c208.md)

En este equipo, la mayor diferencia se concentra al preparar los fondos del campamento. El tiempo de preparación del convoy pasa de 31,20 a 149,59 ms. La apertura del campamento tras la victoria tarda 14,62 ms en C20.7 y 14,99 ms en C20.8. Se cargan las cinco imágenes al iniciar el prototipo para evitar decodificar otro PNG en cada cambio de etapa.

| Escena | Media anterior | Media actual | p95 anterior | p95 actual | Imágenes >16,67 ms en C20.8 |
|---|---:|---:|---:|---:|---:|
| El Pinar | 1,593 ms | 1,582 ms | 2,129 ms | 2,118 ms | 0/1904 |
| Entrada a la base | 1,612 ms | 1,782 ms | 1,826 ms | 2,048 ms | 0/120 |
| Campamento | 1,211 ms | 1,282 ms | 1,722 ms | 1,817 ms | 0/1440 |
| Último Bastión | 4,769 ms | 4,726 ms | 7,222 ms | 7,075 ms | 1/2806 |

Cada cifra es el promedio de dos ejecuciones, incluidos los dos percentiles 95 de cada escena. Un fotograma del Bastión superó el presupuesto de 60 FPS en cada versión. El máximo fue 25,69 ms con C20.7 y 19,68 ms con C20.8. El tiempo medio del campamento aumenta unos 0,07 ms. Las diferencias del combate caen dentro de la variación entre pasadas. No se garantiza el mismo rendimiento en otros equipos.

## Protocolo

Godot 4.8 estable, Vulkan Mobile, AMD Radeon RX 6800 XT, 1920 × 1080, sonido simulado, sin sincronización vertical, grabaciones ni tandas simultáneas. Orden de ejecución A1, B1, B2, A2. A corresponde al commit `7a2f203` en una copia aislada con los mismos scripts de medición que B. Se usó un paso de 1/60 s por imagen y tiempo real entre finales de dibujo. El CSV separa el paso de simulación y el resto del intervalo. El resto incluye trabajo del motor, presentación y esperas.

- El Pinar parte del paso 2600. En ambas versiones llega al 3504 con 181 cuerpos, cuatro soldados y 35 de oro. Se registran 952 imágenes por pasada, incluido el final de las caídas.
- La entrada abarca 60 imágenes. La estancia incluye otras 240 por pestaña tras calentar cada una. La primera imagen y la preparación del convoy se miden por separado.
- Último Bastión usa cámara táctica y 1403 imágenes por pasada. Las cuatro repeticiones terminan en el paso 1233 con 80 aliados, 3000 bajas únicas, 3000 cuerpos y dos brechas. Son 3000 enemigos a lo largo de la batalla.

Desde la raíz de cada copia importada, con ambos scripts de medición disponibles en `pruebas/`, ejecutar por separado.

```powershell
$motor = '.\motor\Godot_v4.8-stable_win64_console.exe'
& $motor --path juego --audio-driver Dummy --disable-vsync --resolution 1920x1080 --script ../pruebas/c208_rend_pinar.gd -- --medir --camara=tactica
& $motor --path juego --audio-driver Dummy --disable-vsync --resolution 1920x1080 --script ../pruebas/c208_rend_bastion.gd -- --medir --camara=tactica
```

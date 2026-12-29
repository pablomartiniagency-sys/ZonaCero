# Retomar Zona Cero

Responde en español. Trabaja en el proyecto de producción Godot 2D de `juego/`. Consulta [README.md](README.md), [el plan](PLAN_1_0.md) y las decisiones más recientes de [la guía de producción](GUIA_DE_PRODUCCION.md). La [guía de diseño web](GUIA_DEL_JUEGO.md) orienta las reglas que faltan por migrar. Distingue las propuestas de los cambios implementados. Conserva el juego web original fuera de este repositorio.

## Continuidad

- Una sola rama de trabajo y commits pequeños por entrega. Revisa estado, historial y diferencias antes de editar. Conserva el trabajo ajeno. Para cambiar de PC comprueba qué cambios se han enviado y cuáles siguen locales.
- La fuente del tablero es `PLAN_1_0.md`. Al cerrar una tarea registra la prueba y las decisiones en la guía. Si el usuario cambia un criterio, actualízalo en la misma tarea. Regenera el tablero con `node plan/generar.cjs` y comprueba `node plan/generar.cjs --comprobar`. Node solo se necesita para el tablero.
- Mantén el combate automático y las decisiones de compra manuales. Las monedas reclutan unidades, los componentes descubren clases o compran tecnología. Nunca gastes componentes automáticamente. Al abrir Clases o Habilidades debe pausarse el juego. La victoria exige derribar al líder y sobrevivir.
- Separa datos, simulación a 60 pasos por segundo y presentación. Prueba los cambios de guardado con perfiles aislados y dos cargas consecutivas. No sobrescribas partidas personales. Prueba la interfaz a 800 × 450 y 1280 × 720 cuando cambie el dibujo.
- Con el kit instalado, `& '.\Zona Cero.cmd' --comprobar` ejecuta las pruebas. Para comprobar solo la campaña tras importar, usa `& '.\motor\Godot_v4.8-stable_win64_console.exe' --headless --path juego --fixed-fps 15 -- --prueba-expedicion`. Para Windows, `.\exportar.ps1` genera y comprueba el paquete. Al crear otra entrega usa una carpeta de exportación nueva y conserva las etiquetas de restauración anteriores.
- Para pruebas del jugador, ofrece acceso directo en silencio y sin tocar su perfil. Presenta qué se ha verificado y qué falta. La distribución pública y Steam se decidirán aparte.
- Sigue siempre [DIRECCION_ARTISTICA.md](DIRECCION_ARTISTICA.md) para cualquier activo o cambio visual: diseño canónico de las 6 clases en `juego/arte/supervivientes.png`, cero parches geométricos por código sobre pixel art, cero iconos de UI pegados en el mundo y esperar a IA dedicada (Nano Banana) cuando falte arte en lugar de improvisar collages provisionales.

# Zona Cero · Referencias de diseño

> [!NOTE]
> Este documento recopila **referencias externas y propuestas futuras para valorar**. Nada de lo descrito aquí está implementado por sí solo ni sustituye a [PLAN_1_0.md](PLAN_1_0.md), [GUIA_DE_PRODUCCION.md](GUIA_DE_PRODUCCION.md) ni [DIRECCION_ARTISTICA.md](DIRECCION_ARTISTICA.md).

---

## Here Comes the Horde

- **Estudio / Plataforma:** Polished Games · Steam
- **Género:** Auto-battler incremental / defensa de bastión a gran escala
- **Fecha de registro:** 30 de diciembre de 2026
- **Resumen del bucle:** combate completamente automático contra oleadas masivas de no-muertos (sin micromanagement individual), compra de unidades y mejoras económicas/defensivas entre oleadas, habilidades activas puntuales de gran impacto sobre el campo, campaña de 30 niveles crecientes hasta jefe final y sistema de prestigio (*Update 1.2.0*: reinicio tras la victoria final a cambio de *Corrupted Hearts* y 10 talentos permanentes de calidad de vida y automatización).

### Conceptos propuestos para adaptar a Zona Cero

1. **Fantasía de escala masiva legible**
   - Llevar el contraste desde una escaramuza pequeña hasta un asedio multitudinario en pantalla (`El Pinar` con pocos defensores → `Metrópolis` con **80 defensores frente a miles de infectados**).
   - Mantener la legibilidad visual mediante suelos sobrios y apertura progresiva de cámara (alineado con [DIRECCION_ARTISTICA.md](DIRECCION_ARTISTICA.md)).
2. **Auto-combate + apoyos activos de alto impacto**
   - Conservar el pelotón automático y sumar apoyos tácticos manuales opcionales en picos de presión (torreta, granadas, minas y posibles futuras habilidades de mando).
3. **Bucle incremental fluido y calidad de vida en reintentos**
   - Sensación clara de volver más fuerte tras cada intento sin repetir tramos tediosos: mejoras frecuentes y legibles de cadencia, coste y resistencia del bastión, velocidad ×2 y conservación de desbloqueos clave.
4. **Inspiración para Prestigio / Nueva Expedición tras *La Reina***
   - Tomar la idea del reinicio voluntario post-campaña (tipo *Corrupted Hearts*) para reforzar la rejugabilidad en Zona Cero mediante talentos o modificadores permanentes tras completar la campaña.

### Qué evitar (lecciones de reseñas de Steam y reglas de Zona Cero)

1. **Prestigio que solo acelera sin añadir reto ni nuevas decisiones:** si los talentos permanentes únicamente quitan espera, el final de partida se vuelve pasivo. En Zona Cero, cualquier futura segunda vuelta debería ofrecer también mayor presión o decisiones tácticas nuevas.
2. **Una única composición dominante (*spam*):** evitar que saturar una sola unidad barata anule el valor de nuestras 6 clases y de los contraataques específicos contra *Corredores*, *Blindados*, *Mutantes* y *Jefes* por fases.
3. **Gasto automático de recursos estratégicos:** en Zona Cero, los Componentes/Méritos y las compras clave permanecen siempre bajo decisión manual del jugador.
4. **Estética medieval fantástica:** usar únicamente referencias estructurales de ritmo/escala; el universo visual sigue siendo posapocalíptico (`Bosque rural → Pueblo rural → Ciudad → Gran Ciudad`).

### Notas del propietario

- **Objetivo visual aprobado para el combate (propuesta futura, aún no implementada en simulación):** ver [concepto_combate_ultimo_bastion.png](docs/referencias/concepto_combate_ultimo_bastion.png).
  - Ciudadela/bastión limpia en el borde izquierdo sin solapar soldados.
  - **Torreta móvil justificada físicamente sobre un raíl blindado** de arriba abajo de la línea defensiva (evolución de *vías de mina* → *raíl hidráulico* → *monorraíl pesado* en Metrópolis).
  - **Combate en dos escalones** frente a horda masiva: línea de fuego detrás (tiradores escalonados) y vanguardia de choque delante (escudos antidisturbios / escopetas), manteniendo explosiones y trazadoras muy legibles sobre suelo sobrio.

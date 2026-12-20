# Zona Cero · Taller de sprites · B06.6

Ejecuta **Taller.exe**. Funciona sin Godot instalado. No accede a los perfiles de campaña. Es un estudio de siluetas y equipo en una pose fija. Los nombres, las clases y los conjuntos son propuestas de arte. No se han cambiado el equilibrio ni las animaciones de combate.

- **Escuadra** compara los tres personajes. Selecciona una variante abajo.
- **Variantes** muestra los seis conjuntos de un personaje. Los iconos son muestras de la familia de equipo. Cada conjunto es una ilustración completa.
- **Montaje** permite poner y quitar cinco piezas sobre la figura inicial de cada personaje. Las elecciones se conservan hasta cerrar. Puedes comprobar los bordes sobre fondo claro u oscuro.
- **El Pinar** muestra el fondo de la zona y dos tamaños de referencia. Pulsa **Usar montaje** para ver tu combinación. Pulsa una variante para regresar a los conjuntos completos.
- **Tab** cambia de sección, **← →** alternan opciones, **Z** cambia el plano, **F11** alterna pantalla completa y **Esc** sale.

## Archivos

**Atlas** contiene las cuatro láminas originales de 1536 × 1024 con transparencia. **Sprites** contiene 18 figuras y 15 accesorios independientes, con las coordenadas de recorte en regiones.json. La única rodillera se coloca dos veces. El nombre interno casco incluye la capucha de la Exploradora.

**Combinaciones** contiene 32 montajes por soldado en PNG transparente de 576 × 576. Los pies se anclan en (288, 564). Los números 1, 2, 4, 8 y 16 representan mira, hombrera, cartuchera, rodilleras y casco. Se suman para formar el número de cada archivo. El 00 reproduce la figura inicial y el 31 lleva los cinco añadidos. Las combinaciones corresponden al uniforme inicial. Los otros cinco conjuntos se dibujaron enteros y no son capas intercambiables.

## Regeneración desde el repositorio

Desde la raíz de ZonaCero ejecuta `.\taller\preparar.ps1` con Godot 4.8 y las plantillas de Windows del proyecto. El script reutiliza el paisaje, el shader y las fuentes de producción en una carpeta local del taller. El paquete se crea en exportaciones/Taller-B06.6.zip. El material gráfico se generó con la herramienta integrada de imágenes. Las instrucciones utilizadas están en prompts.md.

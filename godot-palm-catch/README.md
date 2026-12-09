# Palm Catch (Godot 3.5)

Juego 3D de estilo retro para PC hecho con Godot 3.5.

## Cómo abrirlo

1. Abre Godot 3.5 y pulsa **Importar**.
2. Selecciona el archivo `project.godot` de esta carpeta.
3. Pulsa **Ejecutar** (F5).

## Controles

- **Flechas izquierda / derecha**: mover la canasta.
- **Enter**: reiniciar después de perder.

Atrapa los cocos con la canasta. Pierdes una vida por cada coco que cae a la arena. La velocidad sube cada 5 puntos.

## Qué hay en el juego

- **Dither Bayer 8x8** en todos los objetos 3D, en `dither.shader`. Cuantiza la luz en tres tonos y usa una matriz de Bayer 8x8 para el patrón de puntos.
- **Modelos 3D procedurales** construidos en código (`main.gd`): palmera con tronco segmentado, frondas, cocos y canasta. No hay archivos `.glb` externos.
- **Animaciones**: la copa de la palmera se mueve, los cocos giran, la canasta rebota y se aplasta al atrapar, hay partículas al atrapar un coco y la cámara tiembla al perder una vida.

## Notas para Windows 7

- Usa Godot 3.5 de 64 bits. Godot 3.5 se ejecuta en Windows 7, pero no lo he probado en tu equipo.
- El proyecto usa el renderizador **GLES2** (`project.godot`), que funciona con GPUs más antiguas.
- Si el juego exportado no abre en Windows 7, instala el **Visual C++ Redistributable 2015-2019** y el **Platform Update para Windows 7** (KB2670838). No lo he verificado.
- Si el juego se ve muy lento, baja la resolución en `project.godot` (`window/size`) o sube `pixel_size` en `dither.shader`.

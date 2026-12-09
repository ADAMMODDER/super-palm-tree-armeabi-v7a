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

- **Gráficos** en `assets/graphics/` (PNG): arena, corteza, hoja, tejido de canasta y coco.
- **Sonidos** en `assets/sounds/` (WAV): atrapar, fallar y fin de juego.
- **Dither Bayer 8x8** sobre las texturas, en `dither.shader`.
- **Formas 3D** construidas en código (`main.gd`): palmera, cocos y canasta. Usan las texturas de `assets/graphics`.
- Para regenerar gráficos y sonidos, ejecuta `python tools/generate_assets.py` (requiere `pip install pillow numpy`). También puedes reemplazar cualquier archivo por el tuyo con el mismo nombre.
- **Animaciones**: la copa de la palmera se mueve, los cocos giran, la canasta rebota y se aplasta al atrapar, hay partículas al atrapar un coco y la cámara tiembla al perder una vida.

## Notas para Windows 7

- Usa Godot 3.5 de 64 bits. Godot 3.5 se ejecuta en Windows 7, pero no lo he probado en tu equipo.
- El proyecto usa el renderizador **GLES2** (`project.godot`), que funciona con GPUs más antiguas.
- Si el juego exportado no abre en Windows 7, instala el **Visual C++ Redistributable 2015-2019** y el **Platform Update para Windows 7** (KB2670838). No lo he verificado.
- Si el juego se ve muy lento, baja la resolución en `project.godot` (`window/size`) o sube `pixel_size` en `dither.shader`.

#!/bin/bash
# Genera la imagen de lock screen combinada para multi-monitor.
# Uso: ./gen_lockscreen.sh <imagen>
# Ejemplo: ./gen_lockscreen.sh ~/Pictures/nueva_foto.jpg
#
# La imagen de salida siempre queda en ~/Pictures/block_screen_lock.png
# y el config de i3 ya apunta a ese archivo.

set -e

INPUT="${1:-$HOME/Pictures/block_screen.png}"
OUTPUT="$HOME/Pictures/block_screen_lock.png"

if [ ! -f "$INPUT" ]; then
  echo "Error: no se encuentra el archivo '$INPUT'"
  exit 1
fi

python3 - "$INPUT" "$OUTPUT" <<'EOF'
import sys
from PIL import Image
import subprocess

def get_monitors():
    result = subprocess.run(['xrandr'], capture_output=True, text=True)
    monitors = []
    for line in result.stdout.splitlines():
        if ' connected' in line:
            # Extrae resolución y posición: ej. 1920x1080+0+0
            parts = line.split()
            for part in parts:
                if 'x' in part and '+' in part:
                    res, x, y = part.replace('+', 'x').split('x')[0], *part.split('+')[1:]
                    w, h = part.split('+')[0].split('x')
                    monitors.append((int(w), int(h), int(x), int(y)))
                    break
    return monitors

input_path, output_path = sys.argv[1], sys.argv[2]
monitors = get_monitors()

total_w = max(m[2] + m[0] for m in monitors)
total_h = max(m[3] + m[1] for m in monitors)

img = Image.open(input_path)
canvas = Image.new('RGB', (total_w, total_h), (0, 0, 0))

for w, h, x, y in monitors:
    resized = img.resize((w, h), Image.LANCZOS)
    canvas.paste(resized, (x, y))

canvas.save(output_path)
print(f"Lock screen generado: {output_path} ({total_w}x{total_h})")
EOF

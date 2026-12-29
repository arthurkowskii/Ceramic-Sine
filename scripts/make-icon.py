"""Generates assets/icon.ico and assets/icon.png for Ceramic Sine."""
from pathlib import Path
import math

from PIL import Image, ImageDraw

root = Path(__file__).resolve().parent.parent
assets = root / "assets"
assets.mkdir(exist_ok=True)
size = 1024
image = Image.new("RGBA", (size, size), (26, 27, 29, 255))
draw = ImageDraw.Draw(image)
draw.rounded_rectangle((24, 24, size - 24, size - 24), radius=180, fill=(18, 19, 21, 255),
                       outline=(67, 69, 72, 255), width=24)

colors = [(242, 163, 97), (109, 211, 170), (128, 174, 255)]
for row, color in enumerate(colors):
    points = []
    mid = 270 + row * 242
    amplitude = 142 - row * 12
    phase = row * 1.25
    for i in range(205):
        x = 128 + i * (size - 256) / 204
        y = mid + amplitude * (0.88 ** row) * math.sin(i / 204 * 2 * math.pi * 2.0 + phase)
        points.append((x, y))
    draw.line(points, fill=color, width=44, joint="curve")

image.resize((256, 256), Image.Resampling.LANCZOS).save(assets / "icon.png")
image.save(assets / "icon.ico", sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])

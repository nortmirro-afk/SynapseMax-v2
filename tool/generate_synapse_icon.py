#!/usr/bin/env python3
"""Create the SynapseMax launcher icon before flutter_launcher_icons runs."""
from pathlib import Path
from PIL import Image, ImageDraw

SIZE = 1024
SCALE = 4
image = Image.new("RGB", (SIZE * SCALE, SIZE * SCALE), (0, 0, 0))
draw = ImageDraw.Draw(image)
points = [(512, 132), (842, 322), (842, 702), (512, 892), (182, 702), (182, 322)]
points = [(x * SCALE, y * SCALE) for x, y in points]
draw.line(points + [points[0]], fill=(229, 9, 20), width=42 * SCALE, joint="curve")
image = image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)
output = Path("branding/synapsemax_icon.png")
output.parent.mkdir(parents=True, exist_ok=True)
image.save(output, format="PNG", optimize=True)
print(f"Generated {output}")

"""Cut the small square face tiles for the character-select grid.

Each tile is cropped from the fighter's call-out close-up (assets/portraits/<id>_callout.jpg)
around his face, so the select screen never has to load the full-size close-ups.

usage: python3 tools/make_faces.py            (run after adding a fighter's portraits)
"""
import os
from PIL import Image

# where each fighter's face sits in his call-out close-up, as fractions of the image
FACE_FOCUS = {
    "rustam": (0.6, 0.38), "babasher": (0.6, 0.38), "tiago": (0.62, 0.3), "meilin": (0.4, 0.3),
    "jameel": (0.5, 0.32), "samandar": (0.55, 0.3), "finn": (0.58, 0.32), "laxman": (0.55, 0.28),
    "buck": (0.5, 0.3), "lekan": (0.5, 0.3),
}
SIZE = 192
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "portraits")

for fid, (fx, fy) in FACE_FOCUS.items():
    im = Image.open(os.path.join(ROOT, f"{fid}_callout.jpg")).convert("RGB")
    w, h = im.size
    side = h * 0.78
    x = min(max(w * fx - side / 2, 0), w - side)
    y = min(max(h * fy - side / 2, 0), h - side)
    face = im.crop((round(x), round(y), round(x + side), round(y + side))).resize((SIZE, SIZE), Image.LANCZOS)
    face.save(os.path.join(ROOT, f"{fid}_face.jpg"), quality=90)
    print(fid, "ok")

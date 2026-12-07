"""Cut a character out of a green-screen clip.
usage: python3 tools/key_green.py <raw_dir> <cut_dir>
Green dominance (g - max(r, b)) sets the alpha; green spill on the edges is pulled back to neutral.
Shadows on the green floor are dark green, so they go with the backdrop."""
import glob, os, sys
import numpy as np
from PIL import Image

raw, cut = sys.argv[1], sys.argv[2]
os.makedirs(cut, exist_ok=True)
for p in sorted(glob.glob(f"{raw}/*.png")):
    a = np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    dom = g - np.maximum(r, b)
    t = np.clip((dom - 14.0) / (58.0 - 14.0), 0.0, 1.0)
    alpha = 1.0 - t * t * (3.0 - 2.0 * t)
    g2 = np.minimum(g, np.maximum(r, b) + 6.0)          # despill
    out = np.dstack([r, g2, b, alpha * 255.0]).clip(0, 255).astype(np.uint8)
    Image.fromarray(out, "RGBA").save(os.path.join(cut, os.path.basename(p)))
print("keyed", len(glob.glob(f"{cut}/*.png")))

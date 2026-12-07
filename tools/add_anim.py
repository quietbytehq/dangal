"""Add one extra clip to a fighter whose sheets are already packed.

pack_char.py builds a fighter from all of his clips at once. This adds a single new
clip (a throw, a leaping special) to the packed set without touching the others.

The new clip's first frame must show the fighter in his standing pose (the clip was
generated from his reference picture). That frame is matched to the packed idle
frame: same height, same feet point. Every other frame follows with the same scale
and shift, so the new clip lines up with the fighter's other moves.

If the new clip reaches outside the fighter's cell (arms overhead, a long dive), the
cell grows and the json offsets of the other clips are shifted to match; their sheets
are not repacked.

usage: python3 tools/add_anim.py <cut_dir> <id> <anim> [--recentre] [--stance-first]
  <cut_dir>     RGBA frames with the backdrop already removed, in playing order
  --stance-first  the first frame is only the standing pose for matching; the clip
                starts at the second frame
  --init N      start a new fighter from this clip (his idle): body height N cell pixels
  --no-shadow   the frames have no floor shadow to remove (green-screen clips)
  --loop        the clip loops (idle, walk)
  --recentre    keep the body's centre on the feet point in every frame (for dives
                that travel inside the clip: the game moves the fighter instead)
"""
import glob, json, os, subprocess, sys
import numpy as np
from PIL import Image
from scipy import ndimage

cut_dir, fid, anim = sys.argv[1], sys.argv[2], sys.argv[3]
recentre = "--recentre" in sys.argv
stance_first = "--stance-first" in sys.argv
no_shadow = "--no-shadow" in sys.argv
init = int(sys.argv[sys.argv.index("--init") + 1]) if "--init" in sys.argv else 0
DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", fid)
meta_path = f"{DIR}/{fid}_sprites.json"
if init and not os.path.exists(meta_path):
    os.makedirs(DIR, exist_ok=True)
    json.dump({"frame_width": 2, "frame_height": 2, "fps": 12, "format": 2, "feet_anchor": {"x": 0, "y": 0}, "body_height": init,
               "card": f"{fid}_card.png", "animations": {}}, open(meta_path, "w"))
meta = json.load(open(meta_path))
fw, fh = meta["frame_width"], meta["frame_height"]
ax, ay = meta["feet_anchor"]["x"], meta["feet_anchor"]["y"]
body_h = meta["body_height"]
PAD = 6


def shadow_like(rgb):
    """Grey, darker than the backdrop, no colour: the soft shadow on the studio floor."""
    chroma = rgb.max(axis=2) - rgb.min(axis=2)
    lum = rgb.mean(axis=2)
    return (chroma < 22) & (lum > 78) & (lum < 186)


def floor_line(im):
    """The row the feet stand on in the standing frame (the shadow below them not counted)."""
    a = np.asarray(im)
    body = a[..., 3] > 100
    if not no_shadow:
        body &= ~shadow_like(a[..., :3].astype(int))
    rows = np.where(body.sum(axis=1) > 3)[0]
    return int(rows[-1])


def clean(im, floor):
    """Drop the floor shadow and anything not attached to the fighter (dust, specks)."""
    a = np.asarray(im).copy()
    alpha = a[..., 3]
    if not no_shadow:
        band = slice(max(floor - 24, 0), a.shape[0])
        alpha[band][shadow_like(a[band][..., :3].astype(int))] = 0
    solid = alpha > 100
    lab, n = ndimage.label(solid)
    if n == 0:
        return Image.fromarray(a)
    sizes = ndimage.sum(solid, lab, range(1, n + 1))
    big = int(np.argmax(sizes)) + 1
    keep = lab == big
    # loose parts close to the body (a staff end, a scarf tail, the other foot) stay; far specks go
    near = ndimage.binary_dilation(keep, iterations=14)
    for k in range(1, n + 1):
        if k != big and sizes[k - 1] > 60 and (near & (lab == k)).any():
            keep |= lab == k
    # soft edge pixels belong to whatever solid part they touch
    keep = ndimage.binary_dilation(keep, iterations=3) & (alpha > 0)
    alpha[~keep] = 0
    a[..., 3] = alpha
    return Image.fromarray(a)


def bbox(im):
    return im.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox()


def load(p):
    im = Image.open(p).convert("RGBA")
    # Grok returns 1280x704 for a 1280x720 start frame: the picture is squeezed, not cropped
    if im.size == (1280, 704):
        im = im.resize((1280, 720), Image.LANCZOS)
    return im


files = sorted(glob.glob(f"{cut_dir}/*.png"))
raw = [load(p) for p in files]
floor = floor_line(raw[0])
frames = [clean(im, floor) for im in raw]
b0 = bbox(frames[0])
s = body_h / (b0[3] - b0[1])                 # source pixels -> cell pixels
feet_x, feet_y = (b0[0] + b0[2]) / 2, b0[3]
if stance_first:
    frames = frames[1:]
print(f"{fid} {anim}: {len(frames)} frames, scale {s:.3f}, feet at {feet_x:.0f},{feet_y}")

placed = []      # (image at cell scale, x, y in cell space)
for im in frames:
    bb = bbox(im)
    if bb is None:
        continue
    bb = (max(bb[0] - PAD, 0), max(bb[1] - PAD, 0), min(bb[2] + PAD, im.width), min(bb[3] + PAD, im.height))
    piece = im.crop(bb)
    w, h = max(round(piece.width * s), 1), max(round(piece.height * s), 1)
    piece = piece.resize((w, h), Image.LANCZOS)
    fx = (bb[0] + bb[2]) / 2 if recentre else feet_x
    x = round(ax + (bb[0] - fx) * s)
    y = round(ay + (bb[1] - feet_y) * s)
    placed.append((piece, x, y))

# a few stray pixels over the cell edge are trimmed; a real overhang grows the cell
TOL = 4
def fit(piece, x, y):
    l = -x if -TOL <= x < 0 else 0
    t = -y if -TOL <= y < 0 else 0
    r = x + piece.width - fw if 0 < x + piece.width - fw <= TOL else 0
    b = y + piece.height - fh if 0 < y + piece.height - fh <= TOL else 0
    if l or t or r or b:
        piece = piece.crop((l, t, piece.width - r, piece.height - b))
    return piece, x + l, y + t
placed = [fit(*p) for p in placed]

# grow the cell when the clip reaches outside it
left = max(0, -min(x for _, x, _ in placed))
top = max(0, -min(y for _, _, y in placed))
right = max(0, max(x + p.width for p, x, _ in placed) - fw)
bottom = max(0, max(y + p.height for p, _, y in placed) - fh)
if left or top or right or bottom:
    left, top = -(-left // 2) * 2, -(-top // 2) * 2
    print(f"  cell grows: left {left} top {top} right {right} bottom {bottom}")
    for a in meta["animations"].values():
        for r in a.get("rects", []):
            r[4] += left
            r[5] += top
    meta["feet_anchor"] = {"x": ax + left, "y": ay + top}
    card_path = f"{DIR}/{meta.get('card', fid + '_card.png')}"
    if os.path.exists(card_path):
        card = Image.open(card_path).convert("RGBA")
        grown = Image.new("RGBA", (fw + left + right, fh + top + bottom), (0, 0, 0, 0))
        grown.paste(card, (left, top))
        grown.save(card_path, optimize=True)
    fw, fh = fw + left + right, fh + top + bottom
    meta["frame_width"], meta["frame_height"] = fw, fh
    placed = [(p, x + left, y + top) for p, x, y in placed]

cols = min(len(placed), 8)
rows = -(-len(placed) // cols)
sheet = Image.new("RGBA", (cols * fw, rows * fh), (0, 0, 0, 0))
for i, (p, x, y) in enumerate(placed):
    sheet.paste(p, ((i % cols) * fw + x, (i // cols) * fh + y))
sheet.save(f"{DIR}/{fid}_{anim}.png")
meta["animations"][anim] = {"file": f"{fid}_{anim}.png", "frames": len(placed), "columns": cols,
                            "rows": rows, "loop": "--loop" in sys.argv}
json.dump(meta, open(meta_path, "w"), indent=1)
card_path = f"{DIR}/{meta.get('card', fid + '_card.png')}"
if not os.path.exists(card_path):
    sheet.crop((0, 0, fw, fh)).save(card_path, optimize=True)      # the first frame, as the select-screen card
subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "trim_sheets.py"),
                DIR, fid, anim], check=True)

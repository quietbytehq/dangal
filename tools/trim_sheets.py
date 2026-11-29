"""Repack a fighter's sprite sheets so each frame keeps only its visible pixels.

The packed sheets from pack_char.py use one fixed cell per frame, and most of each
cell is empty. This cuts every frame down to its own bounding box, packs the pieces
tightly, and records where each piece sits inside the full cell, so the game can
draw it at exactly the same spot (AtlasTexture margin).

Also writes <prefix>_card.png: the first idle frame at full cell size, which the
select screen draws without loading the fighter's sheets.

usage: python3 tools/trim_sheets.py assets/<id> [<id>]
Safe to run twice: sheets already in the trimmed format are left alone.
"""
import json, os, sys
from PIL import Image

DIR = sys.argv[1].rstrip("/")
ID = sys.argv[2] if len(sys.argv) > 2 else os.path.basename(DIR)
MAX_W = 4096
PAD = 1          # transparent gutter around each piece, so filtering never bleeds
ALPHA_MIN = 2    # pixels at or below this alpha count as empty

meta_path = f"{DIR}/{ID}_sprites.json"
meta = json.load(open(meta_path))
if meta.get("format") == 2:
    print(ID, "already trimmed")
    sys.exit(0)

fw, fh = meta["frame_width"], meta["frame_height"]
before = after = 0
for name, a in meta["animations"].items():
    sheet = Image.open(f"{DIR}/{a['file']}").convert("RGBA")
    before += sheet.size[0] * sheet.size[1]
    pieces = []
    for i in range(a["frames"]):
        c, r = i % a["columns"], i // a["columns"]
        cell = sheet.crop((c * fw, r * fh, c * fw + fw, r * fh + fh))
        bb = cell.getchannel("A").point(lambda v: 255 if v > ALPHA_MIN else 0).getbbox()
        if bb is None:
            bb = (0, 0, 1, 1)
        pieces.append((cell.crop(bb), bb[0], bb[1]))
        if name == "idle" and i == 0:
            cell.save(f"{DIR}/{ID}_card.png", optimize=True)

    # shelf packing, tallest pieces first
    order = sorted(range(len(pieces)), key=lambda k: -pieces[k][0].size[1])
    x = y = shelf = 0
    width = 0
    spots = [None] * len(pieces)
    for k in order:
        w, h = pieces[k][0].size
        if x + w + PAD * 2 > MAX_W:
            x, y, shelf = 0, y + shelf, 0
        spots[k] = (x + PAD, y + PAD)
        x += w + PAD * 2
        shelf = max(shelf, h + PAD * 2)
        width = max(width, x)
    height = y + shelf
    out = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    rects = []
    for k, (img, ox, oy) in enumerate(pieces):
        px, py = spots[k]
        out.paste(img, (px, py))
        rects.append([px, py, img.size[0], img.size[1], ox, oy])
    out.save(f"{DIR}/{a['file']}", optimize=True)
    after += width * height
    meta["animations"][name] = {"file": a["file"], "frames": a["frames"], "loop": a["loop"],
                                "rects": rects}

meta["format"] = 2
meta["card"] = f"{ID}_card.png"
json.dump(meta, open(meta_path, "w"), indent=1)
print(f"{ID}: {before * 4 / 2**20:.0f} MB -> {after * 4 / 2**20:.0f} MB of pixels")

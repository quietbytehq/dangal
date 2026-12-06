"""Pack a fighter's sprite sheets so each frame keeps only its visible pixels.

The sheets from pack_char.py use one fixed cell per frame, and most of each cell is
empty. This cuts every frame down to its own bounding box, packs the pieces tightly
(skyline packing, several sheet widths tried, smallest sheet wins) and records where
each piece sits inside the full cell, so the game can draw it at exactly the same
spot (AtlasTexture margin).

Also writes <prefix>_card.png: the first idle frame at full cell size, which the
select screen draws without loading the fighter's sheets.

usage: python3 tools/trim_sheets.py assets/<id> [<id>] [<clip> ...]
Name one or more clips to pack only those (add_anim.py does this for a new clip).
Sheets that are already trimmed are packed again from their own pieces (no quality
loss), so running it twice is safe.
"""
import json, os, sys
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
DIR = sys.argv[1].rstrip("/")
ID = sys.argv[2] if len(sys.argv) > 2 else os.path.basename(DIR)
ONLY = sys.argv[3:]
MAX_SIDE = 4096  # widest / tallest sheet: every GPU from the last 15 years takes this
PAD = 1          # transparent gutter around each piece, so filtering never bleeds
ALPHA_MIN = 2    # pixels at or below this alpha count as empty


def skyline_pack(sizes, width):
    """Place rectangles (w, h) bottom-left on a skyline. Returns (height, [(x, y)])."""
    sky = [[0, 0, width]]            # segments: x, y, w
    spots = [None] * len(sizes)
    order = sorted(range(len(sizes)), key=lambda k: (-sizes[k][1], -sizes[k][0]))
    top = 0
    for k in order:
        w, h = sizes[k]
        best = None
        for i, (sx, _sy, _sw) in enumerate(sky):
            if sx + w > width:
                break
            # the rect rests on the highest segment it covers
            y, need, j = 0, w, i
            while need > 0 and j < len(sky):
                y = max(y, sky[j][1])
                need -= sky[j][2]
                j += 1
            if need > 0:
                continue
            if best is None or (y, sx) < (best[0], best[1]):
                best = (y, sx, i)
        if best is None:
            return None, None
        y, x, i = best
        spots[k] = (x, y)
        top = max(top, y + h)
        # raise the skyline under the rect
        new = [x, y + h, w]
        end = x + w
        j = i
        tail = []
        while j < len(sky) and sky[j][0] < end:
            seg_end = sky[j][0] + sky[j][2]
            if seg_end > end:
                tail = [[end, sky[j][1], seg_end - end]]
            j += 1
        sky[i:j] = [new] + tail
        # merge neighbours at the same height
        m = 0
        while m + 1 < len(sky):
            if sky[m][1] == sky[m + 1][1]:
                sky[m][2] += sky[m + 1][2]
                del sky[m + 1]
            else:
                m += 1
    return top, spots


def pack(sizes):
    """Smallest sheet over a range of widths. Returns (width, height, spots)."""
    widest = max(w for w, _ in sizes)
    best = None
    for width in range(max(widest, 1024), MAX_SIDE + 1, 128):
        height, spots = skyline_pack(sizes, width)
        if height is None or height > MAX_SIDE:
            continue
        used = max(x + sizes[k][0] for k, (x, _y) in enumerate(spots))
        if best is None or used * height < best[0] * best[1]:
            best = (used, height, spots)
    if best is None:
        sys.exit(f"{ID}: frames do not fit a {MAX_SIDE}x{MAX_SIDE} sheet")
    return best


meta_path = f"{DIR}/{ID}_sprites.json"
meta = json.load(open(meta_path))
fw, fh = meta["frame_width"], meta["frame_height"]
before = after = 0
for name, a in meta["animations"].items():
    if ONLY and name not in ONLY:
        continue
    sheet = Image.open(f"{DIR}/{a['file']}").convert("RGBA")
    before += sheet.size[0] * sheet.size[1]
    pieces = []      # (image, offset x, offset y inside the full cell)
    if "rects" in a:
        for x, y, w, h, ox, oy in a["rects"]:
            pieces.append((sheet.crop((x, y, x + w, y + h)), ox, oy))
    else:
        for i in range(a["frames"]):
            c, r = i % a["columns"], i // a["columns"]
            cell = sheet.crop((c * fw, r * fh, c * fw + fw, r * fh + fh))
            bb = cell.getchannel("A").point(lambda v: 255 if v > ALPHA_MIN else 0).getbbox()
            if bb is None:
                bb = (0, 0, 1, 1)
            pieces.append((cell.crop(bb), bb[0], bb[1]))
            if name == "idle" and i == 0:
                cell.save(f"{DIR}/{ID}_card.png", optimize=True)

    sizes = [(img.size[0] + PAD * 2, img.size[1] + PAD * 2) for img, _, _ in pieces]
    width, height, spots = pack(sizes)
    out = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    rects = []
    for k, (img, ox, oy) in enumerate(pieces):
        px, py = spots[k][0] + PAD, spots[k][1] + PAD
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

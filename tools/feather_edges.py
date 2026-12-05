"""Soften effect art that was cut off in a straight line.

Energy blasts, dust and speed lines in the special and ultra clips often ran past
the edge of the source video or of the sprite cell, which leaves a ruler-straight
edge on the glow: it reads as a cropped picture pasted over the fight. This finds
long, perfectly straight horizontal or vertical alpha edges in each frame and fades
the art out towards them instead.

usage: python3 feather_edges.py [--check] [fighter ...]     (default: every fighter)
Works in place on the trimmed sheets (rects are not changed). Safe to run twice:
a faded edge is no longer a hard edge.
"""
import json, os, sys
import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
ANIMS = ["special", "kick_special", "ultra"]
RUN = 56        # px of dead-straight edge before it counts as a cut
FADE = 40       # px the art fades over, at least
FADE_MAX = 90
HAIR = 6        # px: thinner than this is a hairline
SOLID, CLEAR = 70, 14
THICK = 26      # px of art behind the edge before it counts as a cut picture


def runs(mask):
    """(start, end) of each stretch of True at least RUN long."""
    out, n, i = [], len(mask), 0
    while i < n:
        if mask[i]:
            j = i
            while j < n and mask[j]:
                j += 1
            if j - i >= RUN:
                out.append((i, j))
            i = j
        else:
            i += 1
    return out


def feather(a):
    """a: float alpha (h, w) 0..255 of one frame, as cut from the sheet. Returns (new, edges found)."""
    h, w = a.shape
    pad = np.zeros((h + 2, w + 2), np.float32)
    pad[1:-1, 1:-1] = a
    gain = np.ones((h, w), np.float32)
    found = 0
    for axis in (0, 1):                      # 0: horizontal edges, 1: vertical edges
        P = pad if axis == 0 else pad.T
        G = gain if axis == 0 else gain.T
        hh, ww = G.shape
        for direction in (1, -1):            # art below (right of) the edge / above (left of) it
            if axis == 0 and direction == -1:
                continue                     # a flat underside is the ground the effect sits on
            for y in range(hh):
                row = P[y + 1, 1:-1]
                out = P[y + 1 - direction, 1:-1]
                edge = (row >= SOLID) & (out <= CLEAR)
                if edge.sum() < RUN:
                    continue
                for x0, x1 in runs(edge):
                    room = hh - y if direction == 1 else y + 1
                    # how deep the art goes behind the edge: thin streaks are lines, not a cut picture
                    ys = [y + k * direction for k in range(min(THICK + 1, room))]
                    solid = P[np.array(ys) + 1, x0 + 1:x1 + 1] >= SOLID * 0.5
                    thick = np.where(solid.all(axis=0), len(ys), solid.argmin(axis=0))
                    if np.median(thick) < THICK:
                        # a hairline standing dead upright is the edge of the source video showing: drop it
                        if axis == 1 and direction == 1 and np.median(thick) <= HAIR and (x1 - x0) >= RUN * 2:
                            far = P[y + 1 + HAIR + 2, x0 + 1:x1 + 1] if y + HAIR + 2 < hh else np.zeros(x1 - x0)
                            if np.median(far) <= CLEAR:
                                for k in range(min(HAIR + 2, room)):
                                    G[y + k, x0:x1] = 0.0
                                found += 1
                        continue
                    found += 1
                    # a long cut (a whole blast sliced off) needs a longer fade than a clipped corner
                    depth = int(min(np.clip((x1 - x0) * 0.4, FADE, FADE_MAX), room))
                    xs = np.arange(x0, x1)
                    # full fade along the cut, tapering off towards both ends so no notch shows
                    taper = np.clip(np.minimum(xs - x0, x1 - 1 - xs) / 26.0 + 0.2, 0.0, 1.0)
                    for k in range(depth):
                        yy = y + k * direction
                        ramp = np.clip((k + 0.5) / np.maximum(depth * taper, 1.0), 0.0, 1.0)
                        G[yy, x0:x1] = np.minimum(G[yy, x0:x1], ramp)
    return a * gain, found


def main():
    args = [x for x in sys.argv[1:] if not x.startswith("--")]
    check = "--check" in sys.argv
    ids = args or sorted(d for d in os.listdir(ROOT) if os.path.exists(f"{ROOT}/{d}/{d}_sprites.json"))
    for cid in ids:
        meta = json.load(open(f"{ROOT}/{cid}/{cid}_sprites.json"))
        for mv in ANIMS:
            an = meta["animations"].get(mv)
            if not an or "rects" not in an:
                continue
            path = f"{ROOT}/{cid}/{an['file']}"
            sheet = np.array(Image.open(path).convert("RGBA"))
            hit = []
            for i, (x, y, w, h, _ox, _oy) in enumerate(an["rects"]):
                a = sheet[y:y + h, x:x + w, 3].astype(np.float32)
                new, found = feather(a)
                if found:
                    hit.append((i, found))
                    sheet[y:y + h, x:x + w, 3] = np.clip(new, 0, 255).astype(np.uint8)
            if hit:
                print(f"{cid:9s} {mv:13s} {len(hit):3d}/{an['frames']} frames:", " ".join(f"{i}({n})" for i, n in hit[:14]),
                      "..." if len(hit) > 14 else "", flush=True)
                if not check:
                    Image.fromarray(sheet, "RGBA").save(path, optimize=True)


main()

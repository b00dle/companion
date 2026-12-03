"""Generates app/src/_RES/cracked_stone.jpg (default tile background) and its inverse cracked_stone_inv.jpg.

A procedural texture (MIT, like the rest of the repository); it replaced a photo of unknown origin.
usage (repo root, Python with numpy and Pillow): python tools/cracked_stone.py app/src/_RES 11
"""
import sys, os
import numpy as np
from PIL import Image, ImageFilter, ImageDraw

out = sys.argv[1]
seed = int(sys.argv[2]) if len(sys.argv) > 2 else 7
rng = np.random.default_rng(seed)
W = H = 1024


def value_noise(scale, octaves=4, persistence=0.5):
    """Smooth noise in [0,1] from upsampled random grids."""
    acc = np.zeros((H, W), np.float32)
    amp, total = 1.0, 0.0
    for o in range(octaves):
        n = max(2, int(scale * 2 ** o))
        grid = (rng.random((n, n)) * 255).astype(np.uint8)
        up = np.asarray(Image.fromarray(grid).resize((W, H), Image.BICUBIC), np.float32) / 255
        acc += amp * up
        total += amp
        amp *= persistence
    return acc / total


yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)

# domain warp, so cell borders meander like real cracks
warp = 26.0
wx = xx + (value_noise(2, 3) - 0.5) * 2 * warp + (value_noise(30, 3) - 0.5) * 5
wy = yy + (value_noise(2, 3) - 0.5) * 2 * warp + (value_noise(30, 3) - 0.5) * 5

# seed points: a jittered grid gives slabs of similar but uneven size
pts = []
cells = 4
for i in range(cells):
    for j in range(cells):
        pts.append(((i + 0.15 + 0.7 * rng.random()) * W / cells, (j + 0.15 + 0.7 * rng.random()) * H / cells))
pts += [(rng.random() * W, rng.random() * H) for _ in range(5)]
pts = np.array(pts, np.float32)

d = np.stack([np.hypot(wx - px, wy - py) for px, py in pts])
order = np.argsort(d, axis=0)
f1 = np.take_along_axis(d, order[:1], 0)[0]
f2 = np.take_along_axis(d, order[1:2], 0)[0]
cell = order[0]
edge = f2 - f1  # 0 on a crack

# crack width varies along the crack; a few hairline cracks inside slabs
width = 1.8 + 3.4 * value_noise(6, 3) ** 2
crack = np.clip(1 - edge / width, 0, 1)
hair_img = Image.new('L', (W, H), 0)
dr = ImageDraw.Draw(hair_img)
for _ in range(6):
    x, y = rng.random() * W, rng.random() * H
    ang = rng.random() * np.pi
    length = 120 + rng.random() * 260
    pts_line = []
    for t in np.linspace(0, 1, 12):
        jx, jy = rng.normal(0, 2.5, 2)
        pts_line.append((x + np.cos(ang) * length * t + jx, y + np.sin(ang) * length * t + jy))
    dr.line(pts_line, fill=150, width=1)
hair = np.asarray(hair_img.filter(ImageFilter.GaussianBlur(0.7)), np.float32) / 255
crack = np.maximum(crack, hair)

# chipped spots: a wider, softer zone along some cracks
chip_mask = value_noise(5, 3) > 0.74
chip = np.clip(1 - edge / 10.0, 0, 1) ** 1.5 * chip_mask

# stone surface: base tone per slab, gentle tilt, grain and pits
slab_tone = rng.normal(0, 0.012, len(pts)).astype(np.float32)[cell]
tilt_x = rng.normal(0, 0.00004, len(pts)).astype(np.float32)[cell]
tilt_y = rng.normal(0, 0.00004, len(pts)).astype(np.float32)[cell]
surface = 0.80 + slab_tone + tilt_x * (xx - W / 2) + tilt_y * (yy - H / 2)
surface += (value_noise(60, 3) - 0.5) * 0.07          # mottling
surface += (rng.random((H, W)).astype(np.float32) - 0.5) * 0.05  # grain
pits = value_noise(160, 2)
surface -= np.clip(pits - 0.74, 0, 1) * 0.35          # small dark pits

# shading next to cracks: slabs sit at slightly different heights
shade = np.clip(1 - edge / 6.0, 0, 1) * rng.choice([-1, 1], len(pts)).astype(np.float32)[cell] * 0.04
img = surface + shade
img = img * (1 - 0.5 * chip) + 0.5 * 0.95 * chip   # chipped edges catch the light
img = img * (1 - crack) + 0.06 * crack

# thin frame, like a tile set into a floor
m = 10
frame = np.zeros((H, W), bool)
frame[:m, :] = frame[-m:, :] = frame[:, :m] = frame[:, -m:] = True
img[frame] = 0.55 + (rng.random(frame.sum()).astype(np.float32) - 0.5) * 0.06
line = np.zeros((H, W), bool)
line[m:m + 2, m:-m] = line[-m - 2:-m, m:-m] = line[m:-m, m:m + 2] = line[m:-m, -m - 2:-m] = True
img[line] = 0.08

g = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8), 'L').filter(ImageFilter.GaussianBlur(0.6))
rgb = g.convert('RGB')
rgb.save(os.path.join(out, 'cracked_stone.jpg'), quality=88, optimize=True)
Image.eval(rgb, lambda v: 255 - v).save(os.path.join(out, 'cracked_stone_inv.jpg'), quality=88, optimize=True)
print('ok')

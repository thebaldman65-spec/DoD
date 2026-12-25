#!/usr/bin/env python3
"""v3 finishing pass on the PixelLab outputs (deterministic cleanup only; the art is PixelLab's).

Sources (in _src_v3/):
  panel_guide.png               hand-laid 48x48 layout guide (band widths, rivet slots) fed to PixelLab
  panel_pixellab_edit_pass1.png edit_image on the guide ("heavy wrought iron, gothic corners")
  panel_pixellab_edit.png       edit_image on pass 1 ("battle-worn: pits, scratches, bolder corners")
  centre_texture_pixellab.png   create_image_pro 24x24 slate texture (only its grain specks are used)
  stunned_guide.png             hand-laid 16x16 layout (3 stars on an orbit) fed to PixelLab
  stunned_pixellab_pixen.png    edit_image_pixen on the guide
  ../button/button_normal_v2.png  v2 button (PixelLab create_image_pro + v2 finish)

Writes: panel_frame/panel_frame_9slice_v3{,_alt}.png, button/button_{normal,hover,pressed}_v3{,_alt}.png,
status_icons/icon_{bleed,slowed,stunned}_v3.png (bleed and slowed are byte copies of v2).
"_v3" = near-black centre (chosen), "_v3_alt" = cool dark grey centre (the losing variant).
Never touches v1/v2 files; refuses to overwrite v3 files unless --force.

usage: python3 finish_v3.py <assets/ui/test> [--force]
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngio_v3 import read_png, write_png, T
from collections import Counter

R = sys.argv[1]
OUT = lambda *a: os.path.join(R, *a)
SRC = os.path.join(R, '_src_v3')
hx = lambda s: (int(s[1:3], 16), int(s[3:5], 16), int(s[5:7], 16), 255)
d2 = lambda p, q: sum((a - b) ** 2 for a, b in zip(p[:3], q[:3]))
lum = lambda c: 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def quantize(im, th=10):
    """Merge PixelLab's near-duplicate colours (within th) into one palette entry each."""
    c = Counter(p for r in im for p in r if p[3]); pal = []
    for p, n in c.most_common():
        if all(d2(p, q) > th * th for q in pal): pal.append(p)
    return [[min(pal, key=lambda q: d2(p, q)) if p[3] else T for p in r] for r in im]


# ------------------------------------------------------------------ panel
p = quantize(read_png(os.path.join(SRC, 'panel_pixellab_edit.png')))
OL = hx('#0f0e12')
for i in range(48):
    p[0][i] = p[47][i] = p[i][0] = p[i][47] = OL

# Four edge strips, each read as (t along the edge 12..35, d depth from the outer edge 0..11).
EDGES = {
    'top': lambda t, d: (d, t), 'bottom': lambda t, d: (47 - d, t),
    'left': lambda t, d: (t, d), 'right': lambda t, d: (t, 47 - d),
}
BRONZE = lambda c: c[0] - c[2] > 25          # warm = bronze (rivets, trim)
for name, at in EDGES.items():
    src = {(t, d): p[at(t, d)[0]][at(t, d)[1]] for t in range(12, 36) for d in range(12)}
    base = {d: Counter(src[(t, d)] for t in range(12, 36)).most_common(1)[0][0] for d in range(12)}
    dev = {(t, d) for (t, d), c in src.items() if c != base[d]}
    # connected clusters (8-neighbour) of deviating pixels
    seen, keep = set(), set()
    for s in sorted(dev):
        if s in seen: continue
        stack, cl = [s], []
        seen.add(s)
        while stack:
            t, d = stack.pop(); cl.append((t, d))
            for dt in (-1, 0, 1):
                for dd in (-1, 0, 1):
                    n = (t + dt, d + dd)
                    if n in dev and n not in seen: seen.add(n); stack.append(n)
        ts = [t for t, _ in cl]; ds = [d for _, d in cl]
        rivet = any(BRONZE(src[c]) for c in cl) and min(ds) >= 2 and max(ds) <= 8
        if rivet:
            keep.update(cl)                    # rivets sit at t=18 and t=30: a 12 px rhythm that tiles
        elif len(cl) <= 3 and min(ts) >= 14 and max(ts) <= 33 and min(ds) >= 2 and max(ds) <= 7:
            keep.update(cl)                    # small pits/nicks well inside the strip: fine grain
        # everything else (corner leak at the strip ends, long diagonal seams) goes back to the band
    for t in range(12, 36):
        for d in range(12):
            y, x = at(t, d)
            p[y][x] = src[(t, d)] if (t, d) in keep else base[d]

CENTRE = {  # base, darker speck, lighter speck
    'main': (hx('#141317'), hx('#0e0d11'), hx('#1c1b20')),   # near-black, faint violet-cool cast
    'alt':  (hx('#25272c'), hx('#1c1e22'), hx('#2f3137')),   # cool dark grey
}
# Grain: the isolated single-pixel specks of five PixelLab slate swatches, each swatch's 18x18 interior
# placed at its own offset in the 24x24 tile (wrapping), so specks are many, small and even:
# nothing larger than one pixel, so no mark stands out when the centre tiles.
SWATCHES = [(9, 0, 0), (16, 12, 6), (17, 6, 14), (25, 18, 18), (33, 3, 9), (40, 15, 1)]


def centre_tile(key):
    b, dk, lt = CENTRE[key]
    tile = [[b] * 24 for _ in range(24)]
    for n, ox, oy in SWATCHES:
        tex = read_png(os.path.join(SRC, f'centre_texture_pixellab_{n}.png'))
        tb = Counter(tex[y][x] for y in range(3, 19) for x in range(3, 19)).most_common(1)[0][0]
        odd = lambda x, y: tex[y][x] != tb and lum(tex[y][x]) < 90
        for y in range(3, 19):                 # the swatch's own light frame is skipped
            for x in range(3, 19):
                if odd(x, y) and not any(odd(x + a, y + c) for a in (-1, 0, 1) for c in (-1, 0, 1) if a or c):
                    tile[(y + oy) % 24][(x + ox) % 24] = dk if lum(tex[y][x]) < lum(tb) else lt
    return tile


def panel(key):
    out = [list(r) for r in p]
    tile = centre_tile(key)
    for y in range(24):
        for x in range(24):
            out[12 + y][12 + x] = tile[y][x]
    return out, tile


# ------------------------------------------------------------------ button
b = read_png(os.path.join(R, 'button', 'button_normal_v2.png'))
LEATHER = ['#1e1614', '#2a1f1a', '#36281f', '#44332a', '#523e31']
FACE = {   # same 5-step ramp role, re-pitched one step above the panel centre so a light label reads
    'main': ['#131216', '#1c1b20', '#24232a', '#2f2e35', '#3a3941'],
    'alt':  ['#1d1f23', '#2a2c32', '#33363c', '#3e4148', '#4a4d55'],
}
iron = ['#1f1d24', '#2b2930', '#3a3840', '#4c4a52', '#625e66', '#7a757c', '#958f96']
bron = ['#3d2c1c', '#5a4329', '#7a5d38', '#9a7a4a', '#b59660', '#d0b27a']
OUTL = hx('#16121a')


def button_states(key):
    face = FACE[key]
    m = {hx(a): hx(c) for a, c in zip(LEATHER, face)}
    normal = [[m.get(px, px) for px in row] for row in b]
    up = {}
    for ramp in (iron, bron, face + ['#45444c'] if key == 'main' else face + ['#565961']):
        for a, c in zip(ramp, ramp[1:]): up[hx(a)] = hx(c)
    hover = [[up.get(px, px) if px[3] and px != OUTL else px for px in row] for row in normal]
    down = {v: k for k, v in up.items()}
    for ramp in (iron, bron, face): down[hx(ramp[0])] = OUTL
    inner = lambda y, x: normal[y][x][3] and normal[y][x] != OUTL
    pressed = [list(r) for r in normal]
    for y in range(24):
        for x in range(96):
            if not inner(y, x): continue
            srcp = normal[y - 1][x] if y > 0 and inner(y - 1, x) else hx(face[0])
            pressed[y][x] = down.get(srcp, srcp)
    return normal, hover, pressed


# ------------------------------------------------------------------ stunned
GOLD = [hx(c) for c in ['#241a0a', '#3e2e12', '#5c4619', '#7e6226', '#9e7e38', '#bea054', '#d4bc78']]
st = read_png(os.path.join(SRC, 'stunned_pixellab_pixen.png'))
stun = [[min(GOLD, key=lambda g: d2(px, g)) if px[3] else T for px in row] for row in st]
O, D, M, Ml, L, W = GOLD[0], GOLD[2], GOLD[3], GOLD[4], GOLD[5], GOLD[6]
# Hand clean (stars must read at 1x): fill each star's four inner diagonals so it is a chunky
# 3x3-bodied four-point star, lit top-left / shaded bottom-right, instead of a thin cross.
STARS = [(4, 8), (11, 5), (8, 11)]  # star centres (x, y), as laid out in stunned_guide.png
for cx, cy in STARS:
    stun[cy][cx] = W
    for (dx, dy), c in {(-1, 0): W, (0, -1): W, (1, 0): L, (0, 1): L,
                        (-2, 0): L, (0, -2): L, (2, 0): Ml, (0, 2): Ml,
                        (-1, -1): Ml, (1, -1): M, (-1, 1): M, (1, 1): D}.items():
        stun[cy + dy][cx + dx] = c
    for dx, dy in ((-3, 0), (3, 0), (0, -3), (0, 3), (-2, -1), (-1, -2), (1, -2), (2, -1),
                   (-2, 1), (-1, 2), (1, 2), (2, 1)):
        x, y = cx + dx, cy + dy
        if 0 <= x < 16 and 0 <= y < 16 and stun[y][x] not in (W, L, Ml, M, D) or (0 <= x < 16 and 0 <= y < 16 and stun[y][x] == T):
            stun[y][x] = O

if __name__ == '__main__':
    for key, suf in (('main', '_v3'), ('alt', '_v3_alt')):
        pn, tile = panel(key)
        write_png(OUT('panel_frame', f'panel_frame_9slice{suf}.png'), pn)
        nb, hb, pb = button_states(key)
        for n, im in (('normal', nb), ('hover', hb), ('pressed', pb)):
            write_png(OUT('button', f'button_{n}{suf}.png'), im)
    write_png(OUT('status_icons', 'icon_stunned_v3.png'), stun)
    for n in ('bleed', 'slowed'):              # carried over unchanged
        dst = OUT('status_icons', f'icon_{n}_v3.png')
        if os.path.exists(dst) and '--force' not in sys.argv: raise SystemExit('refusing to overwrite ' + dst)
        open(dst, 'wb').write(open(OUT('status_icons', f'icon_{n}_v2.png'), 'rb').read()); print(dst)

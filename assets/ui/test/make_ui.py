#!/usr/bin/env python3
"""Hand-authored pixel art for the DoD UI test set. Pure python PNG writer."""
import os, struct, sys, zlib

ROOT = sys.argv[1]  # .../assets/ui/test
PREVIEW = sys.argv[2] if len(sys.argv) > 2 else None  # scratch folder for big inspection previews

def hx(s):
    s = s.lstrip('#')
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), 255)

T = (0, 0, 0, 0)

def write_png(path, img):
    h = len(img); w = len(img[0])
    raw = b''.join(b'\x00' + b''.join(struct.pack('4B', *p) for p in row) for row in img)
    def chunk(t, d):
        c = struct.pack('>I', len(d)) + t + d
        return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    data = (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))
    with open(path, 'wb') as f:
        f.write(data)

def scale(img, k):
    out = []
    for row in img:
        r = [p for p in row for _ in range(k)]
        for _ in range(k):
            out.append(list(r))
    return out

def save(folder, name, img):
    d = os.path.join(ROOT, folder)
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, name + '.png')
    for q in (p, os.path.join(d, name + '_2x.png')):
        if os.path.exists(q):
            raise SystemExit('refusing to overwrite ' + q)
    write_png(p, img)
    write_png(os.path.join(d, name + '_2x.png'), scale(img, 2))
    if PREVIEW:
        write_png(os.path.join(PREVIEW, name + '_8x.png'), scale(img, 8))
    print(p, len(img[0]), 'x', len(img))

# ---------------- palette (shared by frame + button) ----------------
OL   = hx('1b1519')   # tinted outer outline
SEP  = hx('241e22')   # internal separation line (darker than iron, not the outline)
I0   = hx('2c2a30')   # iron shadow
I1   = hx('3a3840')   # iron mid
I2   = hx('4c4a52')   # iron light
I3   = hx('615d63')   # iron highlight (top-left edge only)
B0   = hx('4a3522')   # bronze dark
B1   = hx('6f5434')   # bronze mid
B2   = hx('947344')   # bronze light (tarnished)
SH   = hx('1f191a')   # inset shadow on the leather
L0   = hx('2b211b')   # leather dark (panel centre)
L1   = hx('382a21')   # leather mid (button face)

def frame_px(x, y, W, H, layers):
    """Bevelled border by distance to the nearest edge. layers[d] = (lit, unlit) colours."""
    dt, dl, db, dr = y, x, H - 1 - y, W - 1 - x
    d = min(dt, dl, db, dr)
    if d >= len(layers):
        return None
    lit_side = min(dt, dl) <= min(db, dr)
    # bottom-left / top-right corner diagonals: give the tie to the lit side above the diagonal
    if min(dt, dl) == min(db, dr):
        lit_side = (dt == d) or (dl == d and db != d)
    lit, unlit = layers[d]
    return lit if lit_side else unlit

PANEL_LAYERS = [
    (OL, OL),
    (I3, I0),
    (I2, I1),
    (I1, I0),
    (B2, B0),   # bronze bead
    (I0, I0),
    (SH, L0),   # inset shadow cast by the frame onto the leather (top/left only)
]

def corner_plate(W, H):
    """Gothic corner plate with a chamfered (pointed) inner corner and a bronze rivet.
    Returns dict (x,y)->colour, all inside the 12x12 corner squares."""
    out = {}
    local = set()
    for y in range(10):
        for x in range(10):
            if x + y <= 14:
                local.add((x, y))
    corners = [(0, 0, 1, 1), (W - 1, 0, -1, 1), (0, H - 1, 1, -1), (W - 1, H - 1, -1, -1)]
    for ox, oy, sx, sy in corners:
        mask = {(ox + sx * x, oy + sy * y) for (x, y) in local}
        for (gx, gy) in mask:
            dt, dl, db, dr = gy, gx, H - 1 - gy, W - 1 - gx
            if min(dt, dl, db, dr) == 0:
                continue  # keep the frame's own outer outline
            n_up = (gx, gy - 1) in mask or gy - 1 < 0
            n_dn = (gx, gy + 1) in mask or gy + 1 > H - 1
            n_lf = (gx - 1, gy) in mask or gx - 1 < 0
            n_rt = (gx + 1, gy) in mask or gx + 1 > W - 1
            if not (n_up and n_dn and n_lf and n_rt):
                out[(gx, gy)] = SEP
                continue
            # one step in: light from top-left
            up2 = (gx, gy - 2) in mask or gy - 2 < 0 or min(gy - 1, gx, H - gy, W - 1 - gx) == 0
            lf2 = (gx - 2, gy) in mask or gx - 2 < 0
            dn2 = (gx, gy + 2) in mask or gy + 2 > H - 1
            rt2 = (gx + 2, gy) in mask or gx + 2 > W - 1
            if not dn2 or not rt2:
                out[(gx, gy)] = I0
            elif min(gy, gx) == 1 or min(H - 1 - gy, W - 1 - gx) == 1:
                out[(gx, gy)] = I3 if (gy == 1 or gx == 1) else I0
            else:
                out[(gx, gy)] = I2 if (not up2 or not lf2) else I1
        # rivet, 3x3 with a rim, centred at local (4,4)
        cx, cy = ox + sx * 4, oy + sy * 4
        riv = {(-1, -1): B1, (0, -1): B2, (1, -1): B1,
               (-1, 0): B2, (0, 0): B2, (1, 0): B0,
               (-1, 1): B1, (0, 1): B0, (1, 1): B0}
        for (dx, dy), c in riv.items():
            out[(cx + dx, cy + dy)] = c
        # rivet rim shadow (bottom-right, global light)
        for dx, dy in [(2, 0), (2, 1), (0, 2), (1, 2), (2, 2)]:
            out[(cx + dx, cy + dy)] = SEP
        out[(cx - 1, cy - 1)] = B2
    return out

def panel(W, H):
    img = [[T] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            c = frame_px(x, y, W, H, PANEL_LAYERS)
            img[y][x] = L0 if c is None else c
    for (x, y), c in corner_plate(W, H).items():
        img[y][x] = c
    return img

def nine_slice(src, W, H, c=12):
    sw, sh = len(src[0]), len(src)
    def sx(x):
        if x < c: return x
        if x >= W - c: return sw - (W - x)
        return c + (x - c) % (sw - 2 * c)
    def sy(y):
        if y < c: return y
        if y >= H - c: return sh - (H - y)
        return c + (y - c) % (sh - 2 * c)
    return [[src[sy(y)][sx(x)] for x in range(W)] for y in range(H)]

# ---------------- button ----------------
BTN_LAYERS = [
    (OL, OL),
    (I3, I0),
    (I1, I0),
    (B2, B0),   # bronze trim
    (SH, L1),   # inset shadow
]

def button(state):
    W, H = 96, 24
    img = [[T] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            c = frame_px(x, y, W, H, BTN_LAYERS)
            img[y][x] = L1 if c is None else c
    # pointed gothic end caps: small bronze lozenge with a rivet at each end, inside the face
    for cx in (10, W - 11):
        cy = 11
        loz = {}
        for dy in range(-4, 5):
            span = 4 - abs(dy)
            for dx in range(-span, span + 1):
                loz[(dx, dy)] = True
        for (dx, dy) in loz:
            edge = any((dx + a, dy + b) not in loz for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                col = SEP
            elif dx + dy < -1:
                col = B2
            elif dx + dy > 1:
                col = B0
            else:
                col = B1
            img[cy + dy][cx + dx] = col
        # rivet head
        img[cy][cx] = B2; img[cy - 1][cx] = B2; img[cy][cx - 1] = B2
        img[cy + 1][cx] = B0; img[cy][cx + 1] = B0
    if state == 'normal':
        return img
    if state == 'hover':
        lift = {OL: OL, SEP: hx('2a2327'), I0: hx('35333a'), I1: hx('45434c'), I2: hx('57555e'),
                I3: hx('726e74'), B0: hx('57402a'), B1: hx('7f623d'), B2: hx('a6844f'),
                SH: hx('261f1d'), L1: hx('4a382c')}
        return [[lift.get(p, p) for p in row] for row in img]
    # pressed: same outline box; contents shifted 1 px down, darker, top inner edge in shadow
    dark = {SEP: hx('1d181b'), I0: hx('242228'), I1: hx('2e2c33'), I2: hx('3d3b42'), I3: hx('2e2c33'),
            B0: hx('3c2b1c'), B1: hx('5a4430'), B2: hx('7a5e3a'), SH: hx('181314'), L1: hx('2d221b')}
    out = [list(r) for r in img]
    for y in range(H - 2, 1, -1):
        for x in range(1, W - 1):
            out[y][x] = dark.get(img[y - 1][x], img[y - 1][x])
    for x in range(1, W - 1):
        out[1][x] = I0 if x > 0 else I0
    # the bottom rows keep the frame's unlit bevel so the footprint and outline are identical
    for x in range(1, W - 1):
        out[H - 2][x] = dark[I0]
    for y in range(1, H - 1):
        out[y][1] = I0
        out[y][W - 2] = dark[I0]
    return out

# ---------------- icons ----------------
def grid(rows, pal):
    assert len(rows) == 16, len(rows)
    img = []
    for r in rows:
        assert len(r) == 16, (r, len(r))
        img.append([T if ch == '.' else pal[ch] for ch in r])
    return img

BLEED = grid([
    "................",
    ".......OO.......",
    "......OLMO......",
    "......OLMO......",
    ".....OLMMDO.....",
    ".....OLHMDO.....",
    "....OLHMMMDO....",
    "....OLHMMMDO....",
    "...OLHMMMMMDO...",
    "...OLHMMMMMDO...",
    "...OLMMMMMMDO...",
    "...OMMMMMMDDO...",
    "...ODMMMMDDDO...",
    "....ODDDDDDO....",
    ".....OOOOOO.....",
    "................",
], {'O': hx('2a0b0e'), 'D': hx('5a1317'), 'M': hx('8a1f23'), 'L': hx('a8302f'), 'H': hx('c4574b')})

SLOWED = grid([
    "................",
    "..OOOOOOOOOOOO..",
    "..OHLLLLLLLLMO..",
    "..ODDDDDDDDDDO..",
    "...OLGGGGGGDO...",
    "...OLHHHHHHDO...",
    "....OLHHHHDO....",
    ".....OLHGDO.....",
    ".....OLHGDO.....",
    "....OLGHGGDO....",
    "...OLGHHHHGDO...",
    "...OLHHHHHHDO...",
    "..OLLLLLLLLLMO..",
    "..ODDDDDDDDDDO..",
    "..OOOOOOOOOOOO..",
    "................",
], {'O': hx('1c2733'), 'G': hx('2c3e4e'), 'D': hx('3d5568'), 'M': hx('62809a'), 'L': hx('8eaec4'), 'H': hx('c2d6e2')})

STUNNED = grid([
    "................",
    ".......OO.......",
    "......OLMO......",
    "......OLMO......",
    ".....OLHMDO.....",
    "....OLHHMMDO....",
    ".OOOLHHHMMMDOOO.",
    ".OLLHHHHMMMMMDO.",
    ".OMMMMMMMMDDDDO.",
    ".OOODMMMMDDDOOO.",
    "....ODMMDDDO....",
    ".....ODMDDO.....",
    "......ODDO......",
    "......ODDO......",
    ".......OO.......",
    "................",
], {'O': hx('30240c'), 'D': hx('5c4619'), 'M': hx('86692b'), 'L': hx('a6873e'), 'H': hx('c2a55c')})

def paste(dst, src, ox, oy):
    for y, row in enumerate(src):
        for x, p in enumerate(row):
            if p[3]:
                dst[oy + y][ox + x] = p

if __name__ == '__main__':
    frame = panel(48, 48)
    save('panel_frame', 'panel_frame_9slice', frame)
    for st in ('normal', 'hover', 'pressed'):
        save('button', 'button_' + st, button(st))
    save('status_icons', 'icon_bleed', BLEED)
    save('status_icons', 'icon_slowed', SLOWED)
    save('status_icons', 'icon_stunned', STUNNED)
    # mockup: 9-slice to 300x160, icons and button inside
    mock = nine_slice(frame, 300, 160)
    for i, ic in enumerate((BLEED, SLOWED, STUNNED)):
        paste(mock, ic, 24 + i * 22, 22)
    paste(mock, button('normal'), (300 - 96) // 2, 160 - 24 - 22)
    save('panel_mockup', 'panel_mockup_300x160', mock)

"""Pure-python PNG read/write and 9-slice helpers for the v3 UI scripts (from make_ui_v2.py). Refuses to overwrite unless --force."""
import os, struct, sys, zlib
FORCE = "--force" in sys.argv
T=(0,0,0,0)
def read_png(path):
    d = open(path, 'rb').read()
    assert d[:8] == b'\x89PNG\r\n\x1a\n', path
    i, idat, plte, trns = 8, b'', None, None
    while i < len(d):
        n, t = struct.unpack('>I4s', d[i:i + 8]); c = d[i + 8:i + 8 + n]; i += 12 + n
        if t == b'IHDR': w, h, bd, ct, _, _, il = struct.unpack('>IIBBBBB', c)
        elif t == b'IDAT': idat += c
        elif t == b'PLTE': plte = c
        elif t == b'tRNS': trns = c
    assert bd == 8 and il == 0, (path, bd, il)
    bpp = {6: 4, 2: 3, 3: 1, 0: 1, 4: 2}[ct]
    raw = zlib.decompress(idat); stride = w * bpp; out = []; prev = bytearray(stride); p = 0
    for _ in range(h):
        f = raw[p]; line = bytearray(raw[p + 1:p + 1 + stride]); p += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0; b = prev[x]; cc = prev[x - bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pp = a + b - cc; pa, pb, pc = abs(pp - a), abs(pp - b), abs(pp - cc)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else (b if pb <= pc else cc))) & 255
        prev = line; row = []
        for x in range(w):
            q = line[x * bpp:(x + 1) * bpp]
            if ct == 6: row.append(tuple(q))
            elif ct == 2: row.append((q[0], q[1], q[2], 255))
            elif ct == 3:
                k = q[0]; row.append((plte[3 * k], plte[3 * k + 1], plte[3 * k + 2], trns[k] if trns and k < len(trns) else 255))
            elif ct == 0: row.append((q[0],) * 3 + (255,))
            elif ct == 4: row.append((q[0], q[0], q[0], q[1]))
        out.append(row)
    return out


def write_png(path, img):
    if os.path.exists(path) and not FORCE:
        raise SystemExit('refusing to overwrite ' + path + ' (pass --force)')
    h = len(img); w = len(img[0])
    raw = b''.join(b'\x00' + b''.join(struct.pack('4B', *p) for p in row) for row in img)
    def chunk(t, d):
        c = struct.pack('>I', len(d)) + t + d
        return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
                + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))
    print(path, w, 'x', h)


def scale(img, k):
    out = []
    for row in img:
        r = [p for p in row for _ in range(k)]
        for _ in range(k):
            out.append(list(r))
    return out


def nine_slice_tile(src, W, H, c=12):
    """Corners copied, edge strips and centre tiled from their start (Godot TILE)."""
    sw, sh = len(src[0]), len(src)
    def m(v, size, out):
        if v < c: return v
        if v >= out - c: return size - (out - v)
        return c + (v - c) % (size - 2 * c)
    return [[src[m(y, sh, H)][m(x, sw, W)] for x in range(W)] for y in range(H)]


def paste(dst, src, ox, oy):
    for y, row in enumerate(src):
        for x, p in enumerate(row):
            if p[3]:
                dst[oy + y][ox + x] = p




def nine_slice_tile(src, W, H, c=12):
    """Corners copied, edge strips and centre tiled from their start (Godot TILE)."""
    sw, sh = len(src[0]), len(src)
    def m(v, size, out):
        if v < c: return v
        if v >= out - c: return size - (out - v)
        return c + (v - c) % (size - 2 * c)
    return [[src[m(y, sh, H)][m(x, sw, W)] for x in range(W)] for y in range(H)]


def paste(dst, src, ox, oy):
    for y, row in enumerate(src):
        for x, p in enumerate(row):
            if p[3]:
                dst[oy + y][ox + x] = p



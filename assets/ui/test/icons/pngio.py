"""Tiny dependency-free PNG read/write for the icon test set (no PIL on this machine).
Images are lists of rows of (r, g, b, a) tuples."""
import struct, zlib


def read_png(path):
    data = open(path, 'rb').read()
    assert data[:8] == b'\x89PNG\r\n\x1a\n', path
    pos, idat, plte, trns = 8, b'', None, None
    while pos < len(data):
        ln, = struct.unpack('>I', data[pos:pos + 4]); typ = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + ln]; pos += 12 + ln
        if typ == b'IHDR':
            w, h, bd, ct, _, _, il = struct.unpack('>IIBBBBB', body)
        elif typ == b'PLTE':
            plte = [tuple(body[i:i + 3]) for i in range(0, len(body), 3)]
        elif typ == b'tRNS':
            trns = body
        elif typ == b'IDAT':
            idat += body
    assert bd == 8 and il == 0, (path, bd, il)
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
    raw = zlib.decompress(idat); stride = w * ch
    rows, prev, i = [], bytearray(stride), 0
    for _ in range(h):
        f = raw[i]; line = bytearray(raw[i + 1:i + 1 + stride]); i += 1 + stride
        for x in range(stride):
            a = line[x - ch] if x >= ch else 0
            b = prev[x]; c = prev[x - ch] if x >= ch else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + ((a + b) >> 1)) & 255
            elif f == 4:
                p = a + b - c; pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append(line); prev = line
    img = []
    for line in rows:
        row = []
        for x in range(w):
            px = line[x * ch:(x + 1) * ch]
            if ct == 6: row.append(tuple(px))
            elif ct == 2: row.append(tuple(px) + (255,))
            elif ct == 0: row.append((px[0], px[0], px[0], 255))
            elif ct == 4: row.append((px[0], px[0], px[0], px[1]))
            else:
                k = px[0]; a = trns[k] if trns and k < len(trns) else 255
                row.append(plte[k] + (a,))
        img.append(row)
    return img


def write_png(path, img):
    h = len(img); w = len(img[0])
    raw = b''.join(b'\x00' + b''.join(struct.pack('4B', *p) for p in row) for row in img)
    def chunk(t, d):
        c = struct.pack('>I', len(d)) + t + d
        return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
                + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))


def scale(img, k):
    out = []
    for row in img:
        r = [p for p in row for _ in range(k)]
        out.extend(list(r) for _ in range(k))
    return out


def blank(w, h, c=(0, 0, 0, 0)):
    return [[c] * w for _ in range(h)]


def paste(dst, src, ox, oy):
    """Alpha-over paste (hard pixels: alpha 0 skipped, otherwise blended)."""
    for y, row in enumerate(src):
        for x, p in enumerate(row):
            if p[3] == 0: continue
            X, Y = ox + x, oy + y
            if 0 <= Y < len(dst) and 0 <= X < len(dst[0]):
                if p[3] == 255: dst[Y][X] = p
                else:
                    d = dst[Y][X]; a = p[3] / 255
                    dst[Y][X] = tuple(round(p[i] * a + d[i] * (1 - a)) for i in range(3)) + (max(d[3], p[3]),)
    return dst


def save_with_2x(path, img):
    write_png(path, img)
    write_png(path[:-4] + '_2x.png', scale(img, 2))

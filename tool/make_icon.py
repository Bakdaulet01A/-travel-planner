"""Draws the Travel Planner icon and splash images with no dependencies.

Shapes are signed distance functions, so edges are anti-aliased.
Run from the project root:  python tool/make_icon.py
"""
import math
import struct
import zlib

TEAL = (14, 124, 134)
DEEP = (11, 79, 108)
WHITE = (255, 255, 255)


def write_png(path, size, pixel):
    rows = bytearray()
    for y in range(size):
        rows.append(0)
        for x in range(size):
            rows.extend(pixel(x + 0.5, y + 0.5))
    def chunk(tag, data):
        body = tag + data
        return struct.pack('>I', len(data)) + body + struct.pack('>I', zlib.crc32(body))
    header = struct.pack('>IIBBBBB', size, size, 8, 6, 0, 0, 0)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', header)
                + chunk(b'IDAT', zlib.compress(bytes(rows), 9)) + chunk(b'IEND', b''))


def seg(px, py, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - ax - t * dx, py - ay - t * dy)


def polygon(px, py, pts):
    d = min(seg(px, py, *pts[i], *pts[(i + 1) % len(pts)]) for i in range(len(pts)))
    inside = False
    j = len(pts) - 1
    for i in range(len(pts)):
        xi, yi = pts[i]
        xj, yj = pts[j]
        if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return -d if inside else d


def emblem(x, y, s):
    """Distance to the white emblem (globe + paper plane), drawn in a
    1024 box and scaled by s around the centre."""
    x = (x - 512) / s + 512
    y = (y - 512) / s + 512
    cx, cy, r, w = 480, 560, 280, 34
    dc = math.hypot(x - cx, y - cy)
    ring = abs(dc - r) - w / 2
    inner = dc - r
    equator = max(seg(x, y, cx - r, cy, cx + r, cy) - w * 0.4, inner)
    rx, ry = 115, r
    fx, fy = (x - cx) / rx, (y - cy) / ry
    f = fx * fx + fy * fy - 1
    g = math.hypot(2 * (x - cx) / rx ** 2, 2 * (y - cy) / ry ** 2) or 1
    meridian = max(abs(f / g) - w * 0.4, inner)
    plane = polygon(x, y, [(620, 250), (900, 130), (790, 400), (735, 315)])
    return min(ring, equator, meridian, plane) * s


def cover(d):
    return max(0.0, min(1.0, 0.5 - d))


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def icon(x, y):
    bg = mix(TEAL, DEEP, (x + y) / 2048)
    return mix(bg, WHITE, cover(emblem(x, y, 0.78))) + (255,)


def foreground(x, y):
    return WHITE + (round(255 * cover(emblem(x, y, 0.55))),)


def splash(x, y):
    return WHITE + (round(255 * cover(emblem(x * 1024 / 1152, y * 1024 / 1152, 0.5))),)


if __name__ == '__main__':
    write_png('assets/icon/app_icon.png', 1024, icon)
    write_png('assets/icon/app_icon_foreground.png', 1024, foreground)
    write_png('assets/splash/splash_android12.png', 1152, splash)
    print('done')

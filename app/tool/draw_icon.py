"""Draws the Renewly launcher icon artwork (icon, Android foreground and background).

Needs Pillow. From app/:
    python3 tool/draw_icon.py assets/icon && dart run flutter_launcher_icons
Then undo the tool's change to ios/Runner.xcodeproj/project.pbxproj (it rewrites an
unrelated asset-symbol setting).
"""
import math, sys
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
S = 4  # supersampling
N = 1024 * S
DEEP, TEAL, LIGHT = (0x0A, 0x6B, 0x61), (0x0E, 0x8C, 0x7F), (0x2F, 0xB4, 0x9A)
MINT = (0x8C, 0xF0, 0xD2)
WHITE = (255, 255, 255)

def lerp(a, b, t): return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))

def background():
    small = Image.new('RGB', (256, 256))
    px = small.load()
    for y in range(256):
        for x in range(256):
            t = (x + y) / 510
            c = lerp(DEEP, TEAL, t / 0.5) if t < 0.5 else lerp(TEAL, LIGHT, (t - 0.5) / 0.5)
            # soft glow in the top-left
            g = max(0, 1 - math.hypot(x - 70, y - 50) / 190) * 0.10
            px[x, y] = lerp(c, WHITE, g)
    return small.resize((N, N), Image.BICUBIC)

def glyph(scale):
    img = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = N / 2
    u = S * scale
    R, w = 262 * u, 74 * u

    def pt(deg, r):
        a = math.radians(deg)
        return (c + r * math.cos(a), c + r * math.sin(a))

    for start, end in ((-160, -28), (20, 152)):
        box = (c - R, c - R, c + R, c + R)
        d.arc(box, start, end, fill=WHITE, width=int(w))
        # rounded tail
        tx, ty = pt(start, R - w / 2)
        d.ellipse((tx - w / 2, ty - w / 2, tx + w / 2, ty + w / 2), fill=WHITE)
        # arrowhead at the end, pointing clockwise
        a = math.radians(end)
        tan = (-math.sin(a), math.cos(a))
        mid = R - w / 2
        back = end - 3  # tuck the base into the arc so no seam shows
        o, i = pt(back, mid + w * 0.98), pt(back, mid - w * 0.98)
        bx, by = pt(back, mid)
        tip = (bx + tan[0] * w * 1.35, by + tan[1] * w * 1.35)
        d.polygon([o, i, tip], fill=WHITE)

    # check mark in the middle
    pts = [(-74, 4), (-22, 56), (80, -50)]
    pts = [(c + x * u, c + y * u) for x, y in pts]
    cw = 56 * u
    d.line(pts, fill=MINT, width=int(cw), joint='curve')
    for x, y in (pts[0], pts[-1]):
        d.ellipse((x - cw / 2, y - cw / 2, x + cw / 2, y + cw / 2), fill=MINT)
    return img

def shadowed(g):
    sh = Image.new('RGBA', g.size, (0, 0, 0, 0))
    alpha = g.split()[3].filter(ImageFilter.GaussianBlur(18 * S))
    sh.putalpha(alpha.point(lambda v: v * 0.22))
    sh = sh.transform(sh.size, Image.AFFINE, (1, 0, 0, 0, 1, -10 * S))
    out = Image.new('RGBA', g.size, (0, 0, 0, 0))
    out.alpha_composite(sh)
    out.alpha_composite(g)
    return out

def down(img): return img.resize((1024, 1024), Image.LANCZOS)

bg = background()
full = bg.convert('RGBA'); full.alpha_composite(shadowed(glyph(1.0)))
down(full).convert('RGB').save(f'{OUT}/icon.png')
down(bg).save(f'{OUT}/background.png')
down(shadowed(glyph(1.05))).save(f'{OUT}/foreground.png')
print('ok')

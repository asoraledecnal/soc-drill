"""Draws the app icon in every size. Run from the project folder."""
from PIL import Image, ImageDraw

BLUE, WHITE, AMBER = "#0B5C8A", "#FFFFFF", "#F2B65A"


def icon(size, art=0.62, rounded=True, bg=True):
    s = 1024
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if bg:
        d.rounded_rectangle((0, 0, s - 1, s - 1), s // 5 if rounded else 0, fill=BLUE)
    # Shield, with coordinates from -1 to 1 around the centre.
    p = lambda x, y: (s / 2 + x * s * art / 2, s / 2 + y * s * art / 2)
    pts = [p(0, -1), p(0.82, -0.7), p(0.82, 0.05)]
    for i in range(21):  # right curve down to the tip
        t = i / 20
        pts.append(p(0.82 * (1 - t) ** 2 + 2 * 0.74 * t * (1 - t), 0.05 * (1 - t) ** 2 + 2 * 0.68 * t * (1 - t) + t * t))
    pts += [(s - x, y) for x, y in reversed(pts[1:-1])]
    d.polygon(pts, fill=WHITE)
    # Three alert rows. The amber one is the alert that matters.
    for y, w, c in ((-0.42, 0.5, BLUE), (-0.08, 0.5, AMBER), (0.26, 0.34, BLUE)):
        d.rounded_rectangle((*p(-w, y - 0.09), *p(w, y + 0.09)), s * art * 0.045, fill=c)
    return im.resize((size, size), Image.LANCZOS)


res = "android/app/src/main/res"
for name, n in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
    icon(n).save(f"{res}/mipmap-{name}/ic_launcher.png")
    # Adaptive layers are 108dp; only the middle 66dp is always visible.
    icon(n * 108 // 48, art=0.44, bg=False).save(f"{res}/mipmap-{name}/ic_launcher_foreground.png")
for n in (192, 512):
    icon(n).save(f"web/icons/Icon-{n}.png")
    icon(n, art=0.5, rounded=False).save(f"web/icons/Icon-maskable-{n}.png")
icon(48).save("web/favicon.png")

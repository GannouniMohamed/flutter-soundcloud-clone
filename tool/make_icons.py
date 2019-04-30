"""Draws the app icon and the splash logo into assets/images/.

Run from the project root: python3 tool/make_icons.py
Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create
"""
from PIL import Image, ImageDraw

SCALE = 4  # draw large, then shrink, for smooth edges
ORANGE_TOP = (255, 122, 26)
ORANGE_BOTTOM = (240, 60, 0)
BAR_HEIGHTS = [0.26, 0.48, 0.78, 1.0, 0.64, 0.86, 0.42, 0.24]


def gradient(size):
    image = Image.new("RGB", (size, size))
    draw = ImageDraw.Draw(image)
    for y in range(size):
        t = y / (size - 1)
        color = tuple(round(a + (b - a) * t) for a, b in zip(ORANGE_TOP, ORANGE_BOTTOM))
        draw.line([(0, y), (size, y)], fill=color)
    return image


def draw_bars(draw, size, color, span):
    """Draws the waveform centred in a square of `size`, `span` of it wide."""
    count = len(BAR_HEIGHTS)
    width = size * span
    step = width / count
    bar = step * 0.56
    left = (size - width) / 2 + (step - bar) / 2
    for i, height in enumerate(BAR_HEIGHTS):
        h = max(size * span * 0.9 * height, bar)
        x = left + i * step
        y = (size - h) / 2
        draw.rounded_rectangle([x, y, x + bar, y + h], radius=bar / 2, fill=color)


def app_icon(size, rounded):
    big = size * SCALE
    image = gradient(big).convert("RGBA")
    draw_bars(ImageDraw.Draw(image), big, (255, 255, 255, 255), span=0.56)
    if rounded:
        mask = Image.new("L", (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, big, big], radius=big * 0.22, fill=255)
        image.putalpha(mask)
    return image.resize((size, size), Image.LANCZOS)


def splash_logo(size):
    big = size * SCALE
    image = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw_bars(ImageDraw.Draw(image), big, ORANGE_BOTTOM + (255,), span=0.8)
    return image.resize((size, size), Image.LANCZOS)


app_icon(1024, rounded=False).convert("RGB").save("assets/images/app_icon.png")
app_icon(1024, rounded=True).save("assets/images/app_icon_rounded.png")
splash_logo(256).save("assets/images/icon.png")

"""Draws the ShiftClock app icon (source for all platform icons).

    python tool/make_icon.py
    dart run flutter_launcher_icons

Writes assets/icon/:
  icon.png             full-bleed square (iOS, web, Android legacy)
  icon_rounded.png     rounded square with transparent corners (Windows)
  icon_foreground.png  clock only, transparent, inside the Android
                       adaptive-icon safe zone (background colour in pubspec)
and windows/runner/resources/app_icon.ico (all sizes).
"""

import math
import os

from PIL import Image, ImageDraw

BROWN = (139, 58, 30, 255)  # #8B3A1E, the app's seed colour
DARK = (92, 36, 16, 255)
CREAM = (255, 248, 246, 255)  # #FFF8F6
AMBER = (232, 160, 48, 255)

SIZE = 1024
SS = 4  # supersampling for smooth edges
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icon')


def clock(draw, cx, cy, r):
    """Clock face of radius r centred on (cx, cy), all in supersampled px."""
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=CREAM)
    # Hour ticks: long at 12/3/6/9, short dots in between.
    for i in range(12):
        a = math.radians(i * 30 - 90)
        if i % 3 == 0:
            w = r * 0.07
            p1 = (cx + math.cos(a) * r * 0.70, cy + math.sin(a) * r * 0.70)
            p2 = (cx + math.cos(a) * r * 0.86, cy + math.sin(a) * r * 0.86)
            draw.line((p1, p2), fill=BROWN, width=int(w))
            for p in (p1, p2):
                draw.ellipse((p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2), fill=BROWN)
        else:
            d = r * 0.035
            p = (cx + math.cos(a) * r * 0.80, cy + math.sin(a) * r * 0.80)
            draw.ellipse((p[0] - d, p[1] - d, p[0] + d, p[1] + d), fill=BROWN)

    def hand(minutes_on_dial, length, width, colour):
        a = math.radians(minutes_on_dial * 6 - 90)
        end = (cx + math.cos(a) * r * length, cy + math.sin(a) * r * length)
        w = r * width
        draw.line(((cx, cy), end), fill=colour, width=int(w))
        draw.ellipse((end[0] - w / 2, end[1] - w / 2, end[0] + w / 2, end[1] + w / 2), fill=colour)

    hand(50.8, 0.42, 0.11, DARK)   # hour hand at ~10
    hand(10, 0.62, 0.075, BROWN)   # minute hand at 2 -> 10:10
    c = r * 0.09
    draw.ellipse((cx - c, cy - c, cx + c, cy + c), fill=AMBER)


def render(background, rounded, clock_ratio):
    s = SIZE * SS
    img = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    if background:
        if rounded:
            draw.rounded_rectangle((0, 0, s - 1, s - 1), radius=int(s * 0.22), fill=BROWN)
        else:
            draw.rectangle((0, 0, s, s), fill=BROWN)
    clock(draw, s / 2, s / 2, s * clock_ratio / 2)
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    os.makedirs(OUT, exist_ok=True)
    render(True, False, 0.66).save(os.path.join(OUT, 'icon.png'))
    render(True, True, 0.66).save(os.path.join(OUT, 'icon_rounded.png'))
    # Android adaptive icons show the middle 72/108 of the foreground.
    render(False, False, 0.50).save(os.path.join(OUT, 'icon_foreground.png'))
    # Windows wants every size in one .ico, so small taskbar icons stay sharp.
    ico = os.path.join(os.path.dirname(__file__), '..', 'windows', 'runner', 'resources', 'app_icon.ico')
    sizes = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256]
    render(True, True, 0.66).save(ico, sizes=[(s, s) for s in sizes])


if __name__ == '__main__':
    main()

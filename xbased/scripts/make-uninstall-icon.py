#!/usr/bin/env python3
"""The uninstaller's F1 icon: xbased's own icon (from the AppImage) with a
red trashcan badge in its bottom-right corner. Uses Pillow, which Batocera
ships; without it the plain trashcan is used instead."""
import shutil
import sys

SHARE = "/userdata/system/add-ons/xbased/extra"
APP_ICON = f'{SHARE}/xbased.png'
BADGE = f'{SHARE}/trash-badge.png'
OUT = f'{SHARE}/xbased-uninstall.png'

try:
    from PIL import Image, ImageFilter

    size = 256
    base = Image.open(APP_ICON).convert('RGBA').resize((size, size), Image.LANCZOS)
    badge = Image.open(BADGE).convert('RGBA')
    bs = int(size * 0.58)
    badge = badge.resize((bs, bs), Image.LANCZOS)

    # a white outline and soft shadow so the badge stands out on any icon
    alpha = badge.getchannel('A')
    outline = Image.new('RGBA', badge.size, (255, 255, 255, 255))
    outline.putalpha(alpha.filter(ImageFilter.MaxFilter(9)))
    shadow = Image.new('RGBA', badge.size, (0, 0, 0, 150))
    shadow.putalpha(alpha.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(5)).point(lambda a: a * 0.6))

    x = y = size - bs
    out = base.copy()
    out.alpha_composite(shadow, (x + 3, y + 4))
    out.alpha_composite(outline, (x, y))
    out.alpha_composite(badge, (x, y))
    out.save(OUT)
except Exception as e:  # no Pillow, or no app icon yet
    print(f'xbased: plain trashcan icon used ({e})', file=sys.stderr)
    shutil.copyfile(BADGE, OUT)

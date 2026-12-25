#!/usr/bin/env python3
"""Rebuild the v3 UI test previews, mockups and comparison from the v3 PNGs (run finish_v3.py first).

Writes: <asset>_2x.png beside every v3 asset (incl. _v3_alt),
        panel_mockup/panel_mockup_300x160_v3.png (+_2x)      near-black centre (chosen)
        panel_mockup/panel_mockup_300x160_v3_alt.png (+_2x)  cool grey centre (alternative)
        panel_mockup/compare_v1_v2_v3_2x.png                 v1 | v2 | v3 at 2x
Same layout as v1/v2 (make_ui.py / make_ui_v2.py); the 9-slice TILES edges and centre
(Godot NinePatchRect axis stretch = TILE, 12 px margins). Pure python, no Pillow.

usage: python3 make_ui_v3.py <assets/ui/test> [--force]
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngio_v3 import read_png, write_png, scale, nine_slice_tile, paste

ROOT = sys.argv[1]
P = lambda *a: os.path.join(ROOT, *a)
assets = {}
for suf in ('_v3', '_v3_alt'):
    assets['panel' + suf] = P('panel_frame', f'panel_frame_9slice{suf}.png')
    for s in ('normal', 'hover', 'pressed'):
        assets[s + suf] = P('button', f'button_{s}{suf}.png')
for k in ('bleed', 'slowed', 'stunned'):
    assets[k] = P('status_icons', f'icon_{k}_v3.png')
img = {k: read_png(v) for k, v in assets.items()}
for k, v in assets.items():
    write_png(v[:-4] + '_2x.png', scale(img[k], 2))


def mockup(suf):
    m = nine_slice_tile(img['panel' + suf], 300, 160)
    for i, k in enumerate(('bleed', 'slowed', 'stunned')):
        paste(m, img[k], 24 + i * 22, 22)
    paste(m, img['normal' + suf], (300 - 96) // 2, 160 - 24 - 22)
    return m


for suf in ('_v3', '_v3_alt'):
    m = mockup(suf)
    write_png(P('panel_mockup', f'panel_mockup_300x160{suf}.png'), m)
    write_png(P('panel_mockup', f'panel_mockup_300x160{suf}_2x.png'), scale(m, 2))
    if suf == '_v3': v3 = m

v1 = read_png(P('panel_mockup', 'panel_mockup_300x160.png'))
v2 = read_png(P('panel_mockup', 'panel_mockup_300x160_v2.png'))
BG, GAP = (12, 10, 12, 255), 8
c = [[BG] * (300 * 3 + GAP * 4) for _ in range(160 + GAP * 2)]
for i, m in enumerate((v1, v2, v3)):
    paste(c, m, GAP + i * (300 + GAP), GAP)
write_png(P('panel_mockup', 'compare_v1_v2_v3_2x.png'), scale(c, 2))

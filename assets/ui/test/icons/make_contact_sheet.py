#!/usr/bin/env python3
"""Rebuild contact_sheet_2x.png for the icon test set.
Row 1: the 8 ability icons, each inside its class frame (42x42 frame, 32x32 opening at 5,5).
Row 2: the 4 rune tokens (24x24). Assembled at 1x, then scaled 2x nearest-neighbour.
Uses pngio.py beside it (pure python; PIL is not installed on this machine).
Run: python3 make_contact_sheet.py   (from anywhere)"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from pngio import read_png, write_png, scale, blank, paste

ABILITIES = [('shield_slam', 'warrior'), ('reckless_abandon', 'warrior'),
             ('cinderfall', 'mage'), ('rimebinding', 'mage'),
             ('covenant_of_ash', 'cleric'), ('vow_of_suffering', 'cleric'),
             ('snare_line', 'hunter'), ('called_volley', 'hunter')]
RUNES = ['red_sacrament', 'seared_veins', 'pale_prey', 'old_wrath']
FRAME, OPEN_AT, GAP, PAD = 42, 5, 8, 10
BG = (0x1c, 0x1a, 0x1d, 255)  # dark neutral

def load(n):
    return read_png(os.path.join(HERE, n + '.png'))

W = PAD * 2 + len(ABILITIES) * FRAME + (len(ABILITIES) - 1) * GAP
H = PAD * 2 + FRAME + GAP * 2 + 24
sheet = blank(W, H, BG)
for i, (ab, cls) in enumerate(ABILITIES):
    x = PAD + i * (FRAME + GAP)
    paste(sheet, load('ability_' + ab), x + OPEN_AT, PAD + OPEN_AT)
    paste(sheet, load('frame_' + cls), x, PAD)
# runes: one under each of the four middle frames (columns 3-6), centre on centre
first = (len(ABILITIES) - len(RUNES)) // 2
for i, r in enumerate(RUNES):
    cx = PAD + (first + i) * (FRAME + GAP) + FRAME // 2
    paste(sheet, load('rune_' + r), cx - 12, PAD + FRAME + GAP * 2)
write_png(os.path.join(HERE, 'contact_sheet_2x.png'), scale(sheet, 2))
print('wrote', os.path.join(HERE, 'contact_sheet_2x.png'), W * 2, 'x', H * 2)

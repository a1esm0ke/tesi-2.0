"""Vector fallback art: exercise stickers, food stickers and cart catcher.

Run from tesi/tesi_fitness:
  python tool/assets/make_stickers.py [--only pushup,good_food1,...]

Outputs:
  assets/images/exercises/<name>.png   (512x512 exercises, 256x256 foods)
  assets/images/cart.png               (512x512)

Raw generation was unavailable (image tool failed twice with Invalid credential),
so every sticker is authored as bold vector-style art in the DESIGN.md palette.
"""
from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vector_lib import *  # noqa: E402,F401,F403

OUT_EX = Path("assets/images/exercises")
OUT_CART = Path("assets/images/cart.png")

EX_OW = 8.0


# ---------------------------------------------------------------------------
# Reusable toy figure parts (coordinates in the 512 sticker space)
# ---------------------------------------------------------------------------
def limb(art: Art, pts, widths, color, ow=EX_OW, hi=0.2, **kw):
    m = art.mask().limb(pts, widths)
    art.paint(m, color, ow=ow, hi=hi, **kw)


def floor_bar(art: Art, x0=58, x1=454, y=446, h=15, color=INK):
    m = art.mask().rr(x0, y, x1, y + h, r=h / 2)
    art.paint(m, color, ow=0, flat=True)


def toy_head(art: Art, cx, cy, r=27, facing="right", skin=SKIN, ow=7.0,
             mood="happy", open_smile=False, look_down=False):
    """Simple vinyl toy head with hair cap, eyes, brows and mouth."""
    # head
    art.paint(art.mask().ell(cx, cy, r, r * 1.03), skin, ow=ow, light=0.26, dark=0.24, hi=0.42)
    # ear (side view)
    if facing in ("right", "left"):
        ex = cx - (1 if facing == "right" else -1) * r * 0.86
        art.paint(art.mask().ell(ex, cy + r * 0.06, r * 0.22, r * 0.28), SKIN_DEEP, ow=ow * 0.8, flat=False, hi=0.1)
    # hair cap + quiff
    hm = art.mask().ell(cx, cy - r * 0.52, r * 1.05, r * 0.68)
    if facing == "right":
        hm.poly([
            (cx - r * 0.25, cy - r * 1.10), (cx + r * 0.70, cy - r * 1.02),
            (cx + r * 1.10, cy - r * 0.62), (cx + r * 0.45, cy - r * 0.48),
            (cx - r * 0.30, cy - r * 0.62),
        ], smooth=2)
    elif facing == "left":
        hm.poly([
            (cx + r * 0.25, cy - r * 1.10), (cx - r * 0.70, cy - r * 1.02),
            (cx - r * 1.10, cy - r * 0.62), (cx - r * 0.45, cy - r * 0.48),
            (cx + r * 0.30, cy - r * 0.62),
        ], smooth=2)
    else:
        hm.poly([
            (cx - r * 0.55, cy - r * 1.03), (cx + r * 0.05, cy - r * 1.28),
            (cx + r * 0.72, cy - r * 1.00), (cx + r * 0.25, cy - r * 0.72),
            (cx - r * 0.30, cy - r * 0.75),
        ], smooth=2)
    cut = art.mask().ell(cx, cy + r * 0.30, r * 0.92, r * 0.72)
    hm.cut(cut)
    art.paint(hm, INK, ow=0, light=0.35, dark=0.05, hi=0.45,
              hi_pos=(-0.45, -0.55), hi_size=(0.45, 0.30), hi_color=AZZURRO_LT, flat=False)
    # face
    if facing == "right":
        ex, ey = cx + r * 0.40, cy + (r * 0.14 if not look_down else r * 0.20)
        art.paint(art.mask().ell(ex, ey, r * 0.13, r * 0.20), INK, flat=True)
        art.paint(art.mask().ell(ex - r * 0.05, ey - r * 0.08, r * 0.055, r * 0.07), WHITE, flat=True)
        art.paint(art.mask().cap((cx + r * 0.16, cy - r * 0.22), (cx + r * 0.62, cy - r * 0.28), r * 0.13), INK, flat=True)
        if open_smile:
            art.paint(art.mask().ell(cx + r * 0.46, cy + r * 0.46, r * 0.24, r * 0.20), INK, flat=True)
            art.paint(art.mask().rr(cx + r * 0.25, cy + r * 0.34, cx + r * 0.67, cy + r * 0.44, r * 0.04), WHITE, flat=True)
        elif mood == "effort":
            art.paint(art.mask().cap((cx + r * 0.26, cy + r * 0.50), (cx + r * 0.58, cy + r * 0.46), r * 0.11), INK, flat=True)
        else:
            m = art.mask().arc(cx + r * 0.44, cy + r * 0.36, r * 0.22, r * 0.20, 20, 140, r * 0.11)
            art.paint(m, INK, flat=True)
        art.paint(art.mask().ell(cx + r * 0.10, cy + r * 0.38, r * 0.20, r * 0.13), BLUSH, flat=True, alpha=0.45, blur=1.2)
    elif facing == "front":
        for s in (-1, 1):
            ex, ey = cx + s * r * 0.34, cy + (r * 0.12 if not look_down else r * 0.18)
            art.paint(art.mask().ell(ex, ey, r * 0.12, r * 0.19), INK, flat=True)
            art.paint(art.mask().ell(ex - r * 0.045, ey - r * 0.075, r * 0.05, r * 0.065), WHITE, flat=True)
            if mood == "effort":
                art.paint(art.mask().cap((ex - s * r * 0.24, ey - r * 0.34), (ex + s * r * 0.20, ey - r * 0.26), r * 0.13), INK, flat=True)
            else:
                art.paint(art.mask().cap((ex - s * r * 0.22, ey - r * 0.34), (ex + s * r * 0.20, ey - r * 0.38), r * 0.12), INK, flat=True)
            art.paint(art.mask().ell(cx + s * r * 0.56, cy + r * 0.40, r * 0.19, r * 0.13), BLUSH, flat=True, alpha=0.45, blur=1.2)
        # nose hint
        art.paint(art.mask().ell(cx, cy + r * 0.24, r * 0.08, r * 0.10), SKIN_DEEP, flat=True, alpha=0.9)
        if open_smile:
            art.paint(art.mask().ell(cx, cy + r * 0.48, r * 0.32, r * 0.24), INK, flat=True)
            art.paint(art.mask().rr(cx - r * 0.28, cy + r * 0.32, cx + r * 0.28, cy + r * 0.43, r * 0.05), WHITE, flat=True)
            art.paint(art.mask().ell(cx, cy + r * 0.62, r * 0.16, r * 0.08), ROSSO_LT, flat=True)
        elif mood == "effort":
            art.paint(art.mask().cap((cx - r * 0.22, cy + r * 0.48), (cx + r * 0.22, cy + r * 0.48), r * 0.11), INK, flat=True)
        else:
            m = art.mask().arc(cx, cy + r * 0.34, r * 0.30, r * 0.24, 20, 160, r * 0.12)
            art.paint(m, INK, flat=True)


def sneaker(art: Art, cx, cy_bottom, w=64, h=26, accent=AZZURRO, ow=7.0, tilt=0):
    """Chunky toy sneaker: cream upper + ink sole accent."""
    cy = cy_bottom - h / 2
    body = art.mask().rr(cx - w / 2, cy_bottom - h, cx + w / 2, cy_bottom, r=h * 0.48)
    if tilt:
        body = art.mask().poly([rot((cx - w / 2, cy_bottom - h), (cx, cy), tilt),
                                rot((cx + w / 2, cy_bottom - h), (cx, cy), tilt),
                                rot((cx + w / 2, cy_bottom), (cx, cy), tilt),
                                rot((cx - w / 2, cy_bottom), (cx, cy), tilt)], smooth=3)
    art.paint(body, CARTONCINO, ow=ow, light=0.18, dark=0.22, hi=0.35)
    sole = art.mask().rr(cx - w / 2 - 1, cy_bottom - h * 0.38, cx + w / 2 + 1, cy_bottom, r=h * 0.19)
    art.paint(sole, accent, ow=0, light=0.15, dark=0.20, hi=0.15)
    # laces
    for i in range(2):
        lx = cx - w * 0.14 + i * w * 0.17
        art.paint(art.mask().cap((lx, cy_bottom - h * 0.82), (lx + w * 0.10, cy_bottom - h * 0.62), h * 0.10), INK_SOFT, flat=True)


def hand(art: Art, cx, cy, r=14, color=SKIN, ow=7.0):
    art.paint(art.mask().ell(cx, cy, r, r), color, ow=ow, light=0.25, dark=0.22, hi=0.4)


# ---------------------------------------------------------------------------
# Exercise stickers (512x512)
# ---------------------------------------------------------------------------
def ex_pushup():
    a = Art(512, 512, ss=3)
    floor_bar(a, 54, 460, 442)
    # legs
    limb(a, [(208, 330), (160, 352), (112, 372)], [40, 32, 26], SKIN, ow=EX_OW)
    sneaker(a, 94, 398, 62, 26, accent=AZZURRO, tilt=-48)
    # torso
    limb(a, [(208, 322), (350, 254)], [74, 82], AZZURRO, ow=EX_OW, hi=0.34)
    # shorts
    limb(a, [(212, 324), (262, 300)], [72, 68], AZZURRO_DEEP, ow=EX_OW, hi=0.2)
    # arm (bent, hand on floor)
    limb(a, [(352, 262), (300, 326)], [40, 34], SKIN, ow=EX_OW)
    limb(a, [(300, 326), (392, 408)], [34, 28], SKIN, ow=EX_OW)
    hand(a, 396, 408, 15, ow=EX_OW - 1)
    # head
    toy_head(a, 402, 236, 29, facing="right", mood="effort")
    return a


def ex_squat():
    a = Art(512, 512, ss=3)
    floor_bar(a, 54, 460, 444)
    # back/front leg (side view)
    sneaker(a, 244, 444, 74, 28, accent=OCRA)
    limb(a, [(246, 424), (346, 316)], [34, 42], SKIN, ow=EX_OW)
    limb(a, [(346, 316), (204, 328)], [48, 52], OCRA, ow=EX_OW, hi=0.3)  # thigh (shorts colour ocra)
    hand(a, 448, 214, 15, ow=EX_OW - 1)
    limb(a, [(428, 216), (310, 220)], [28, 34], SKIN, ow=EX_OW)
    # torso leaning forward
    limb(a, [(212, 330), (296, 200)], [86, 94], OCRA, ow=EX_OW, hi=0.35)
    # shorts overlay at hip/thigh top
    limb(a, [(208, 322), (286, 292)], [90, 84], OCRA_DEEP, ow=EX_OW, hi=0.22)
    # head
    toy_head(a, 340, 162, 30, facing="right", mood="effort")
    # sweat
    a.paint(a.mask().poly([(390, 132), (398, 150), (390, 160), (382, 150)], smooth=2), AZZURRO_LT, ow=4)
    return a


def ex_plank():
    a = Art(512, 512, ss=3)
    floor_bar(a, 54, 462, 446)
    # legs
    limb(a, [(214, 332), (166, 356), (114, 384)], [38, 32, 26], SKIN, ow=EX_OW)
    sneaker(a, 96, 412, 60, 25, accent=VERDE, tilt=-50)
    # forearm on floor
    limb(a, [(352, 388), (444, 394)], [30, 26], SKIN, ow=EX_OW)
    hand(a, 450, 394, 14, ow=EX_OW - 1)
    # upper arm
    limb(a, [(348, 388), (346, 270)], [32, 38], SKIN, ow=EX_OW)
    # torso
    limb(a, [(212, 322), (346, 264)], [78, 86], VERDE, ow=EX_OW, hi=0.34)
    # shorts
    limb(a, [(214, 324), (264, 304)], [76, 70], VERDE_DEEP, ow=EX_OW, hi=0.2)
    # head
    toy_head(a, 400, 240, 29, facing="right", mood="effort")
    return a


def ex_burpee():
    a = Art(512, 512, ss=3)
    floor_bar(a, 58, 454, 462, 14)
    # jump marks
    for x, y0, y1 in ((176, 404, 438), (256, 414, 446), (336, 404, 438)):
        a.paint(a.mask().cap((x, y0), (x, y1), 10), OCRA_LT, ow=0, flat=True)
    # legs tucked
    for s in (-1, 1):
        limb(a, [(256 + s * 22, 318), (256 + s * 86, 368), (256 + s * 54, 414)], [40, 34, 27], SKIN, ow=EX_OW)
        sneaker(a, 256 + s * 54, 430, 58, 25, accent=ROSSO, tilt=s * 16)
    # arms raised V
    for s in (-1, 1):
        limb(a, [(256 + s * 32, 196), (256 + s * 116, 80)], [32, 26], SKIN, ow=EX_OW)
        hand(a, 256 + s * 124, 68, 16, ow=EX_OW - 1)
    # torso
    limb(a, [(256, 200), (256, 300)], [88, 80], ROSSO, ow=EX_OW, hi=0.36)
    # shorts
    limb(a, [(256, 292), (256, 336)], [84, 76], ROSSO_DEEP, ow=EX_OW, hi=0.22)
    # head
    toy_head(a, 256, 132, 32, facing="front", mood="happy", open_smile=True)
    return a


def ex_mountain_climber():
    a = Art(512, 512, ss=3)
    floor_bar(a, 54, 462, 446)
    # extended back leg
    limb(a, [(208, 334), (160, 354), (108, 380)], [38, 32, 26], SKIN, ow=EX_OW)
    sneaker(a, 90, 406, 60, 25, accent=AZZURRO, tilt=-50)
    # driven knee (front leg)
    limb(a, [(218, 330), (322, 330), (350, 382)], [42, 38, 28], SKIN, ow=EX_OW)
    sneaker(a, 372, 398, 58, 25, accent=AZZURRO, tilt=20)
    # supporting arm straight to floor
    limb(a, [(350, 264), (394, 402)], [36, 28], SKIN, ow=EX_OW)
    hand(a, 398, 404, 15, ow=EX_OW - 1)
    # torso
    limb(a, [(208, 326), (346, 260)], [82, 90], AZZURRO, ow=EX_OW, hi=0.35)
    # shorts
    limb(a, [(212, 326), (270, 312)], [80, 72], AZZURRO_DEEP, ow=EX_OW, hi=0.2)
    # head
    toy_head(a, 402, 234, 30, facing="right", mood="effort")
    return a


def ex_jumping_jacks():
    a = Art(512, 512, ss=3)
    floor_bar(a, 58, 454, 462, 14)
    # legs apart
    for s in (-1, 1):
        limb(a, [(256 + s * 22, 334), (256 + s * 62, 396), (256 + s * 78, 440)], [40, 34, 27], SKIN, ow=EX_OW)
        sneaker(a, 256 + s * 80, 456, 58, 25, accent=OCRA, tilt=-s * 26)
    # arms up V
    for s in (-1, 1):
        limb(a, [(256 + s * 34, 200), (256 + s * 118, 94)], [32, 26], SKIN, ow=EX_OW)
        hand(a, 256 + s * 128, 84, 16, ow=EX_OW - 1)
    # torso
    limb(a, [(256, 202), (256, 304)], [88, 78], OCRA, ow=EX_OW, hi=0.36)
    # shorts
    limb(a, [(256, 298), (256, 342)], [84, 74], OCRA_DEEP, ow=EX_OW, hi=0.22)
    # head
    toy_head(a, 256, 136, 32, facing="front", mood="happy", open_smile=True)
    return a


def ex_lunges():
    a = Art(512, 512, ss=3)
    floor_bar(a, 50, 464, 446)
    # back leg kneeling (knee lowered, rear foot behind)
    limb(a, [(226, 322), (186, 398), (120, 420)], [46, 38, 28], SKIN, ow=EX_OW)
    sneaker(a, 98, 430, 58, 25, accent=VERDE, tilt=-34)
    # front leg: thigh forward, shin vertical
    limb(a, [(226, 322), (344, 314), (350, 402)], [50, 42, 29], SKIN, ow=EX_OW)
    sneaker(a, 376, 432, 72, 27, accent=VERDE)
    # arm hanging
    limb(a, [(286, 210), (304, 300)], [32, 27], SKIN, ow=EX_OW)
    hand(a, 308, 314, 15, ow=EX_OW - 1)
    # torso upright
    limb(a, [(222, 324), (246, 196)], [92, 100], VERDE, ow=EX_OW, hi=0.35)
    # shorts
    limb(a, [(226, 318), (298, 322)], [96, 86], VERDE_DEEP, ow=EX_OW, hi=0.22)
    # head
    toy_head(a, 254, 152, 31, facing="right", mood="happy")
    return a


def ex_situp():
    a = Art(512, 512, ss=3)
    floor_bar(a, 50, 464, 446)
    # arm behind head (drawn first so it tucks behind head/torso)
    limb(a, [(276, 292), (196, 268), (262, 212)], [32, 28, 25], SKIN, ow=EX_OW)
    hand(a, 274, 208, 14, ow=EX_OW - 1)
    # legs: thigh in shorts colour, shin down to planted foot
    limb(a, [(204, 386), (330, 296)], [58, 50], ROSSO_DEEP, ow=EX_OW, hi=0.22)
    limb(a, [(330, 296), (340, 398)], [44, 30], SKIN, ow=EX_OW)
    sneaker(a, 368, 440, 72, 27, accent=ROSSO)
    # torso curled up
    limb(a, [(204, 392), (254, 284)], [94, 100], ROSSO, ow=EX_OW, hi=0.36)
    # head
    toy_head(a, 292, 234, 31, facing="right", mood="effort")
    # crunch motion arcs in front of torso
    for k in range(2):
        m = a.mask().arc(366 + k * 12, 262, 34 + k * 10, 34 + k * 10, -68, -20, 8)
        a.paint(m, OCRA_LT, ow=0, flat=True)
    return a


def ex_dips():
    a = Art(512, 512, ss=3)
    floor_bar(a, 54, 460, 464, 14)
    # dip station: two posts + bar behind figure
    posts = a.mask()
    posts.rr(118, 322, 142, 464, r=8)
    posts.rr(370, 322, 394, 464, r=8)
    posts.rr(108, 318, 404, 342, r=12)
    a.paint(posts, CARTONCINO, ow=EX_OW, light=0.16, dark=0.22, hi=0.25)
    # legs bent and lifted off the floor
    for s in (-1, 1):
        limb(a, [(256 + s * 20, 336), (256 + s * 44, 386), (256 + s * 34, 422)], [40, 34, 27], SKIN, ow=EX_OW)
        sneaker(a, 256 + s * 36, 438, 56, 24, accent=AZZURRO, tilt=s * 10)
    # torso
    limb(a, [(256, 206), (256, 310)], [90, 80], AZZURRO, ow=EX_OW, hi=0.36)
    # shorts
    limb(a, [(256, 300), (256, 348)], [84, 74], AZZURRO_DEEP, ow=EX_OW, hi=0.22)
    # arms pushing on the bar
    for s in (-1, 1):
        limb(a, [(256 + s * 36, 214), (256 + s * 104, 270), (256 + s * 84, 320)], [34, 30, 26], SKIN, ow=EX_OW)
        hand(a, 256 + s * 82, 324, 15, ow=EX_OW - 1)
    # head
    toy_head(a, 256, 144, 32, facing="front", mood="effort")
    return a


def ex_wall_sit():
    a = Art(512, 512, ss=3)
    floor_bar(a, 54, 462, 446)
    # wall on the left
    wall = a.mask().rr(58, 70, 110, 446, r=10)
    a.paint(wall, CARTONCINO, ow=EX_OW, light=0.12, dark=0.2, hi=0.15)
    for wy in (140, 220, 300, 380):
        a.paint(a.mask().rr(70, wy, 100, wy + 7, r=3), INK_SOFT, flat=True, alpha=0.55)
    # shin
    limb(a, [(324, 334), (328, 410)], [40, 28], SKIN, ow=EX_OW)
    sneaker(a, 350, 440, 68, 26, accent=VERDE)
    # thigh horizontal (skin then shorts overlay)
    limb(a, [(152, 344), (324, 334)], [48, 42], SKIN, ow=EX_OW)
    limb(a, [(150, 344), (258, 338)], [58, 52], VERDE_DEEP, ow=EX_OW, hi=0.24)
    # torso upright against wall
    limb(a, [(158, 348), (162, 212)], [94, 102], VERDE, ow=EX_OW, hi=0.35)
    # arm forward
    limb(a, [(176, 220), (296, 240)], [34, 28], SKIN, ow=EX_OW)
    hand(a, 310, 242, 15, ow=EX_OW - 1)
    # head
    toy_head(a, 196, 168, 31, facing="right", mood="effort")
    # sweat drop
    a.paint(a.mask().poly([(236, 122), (244, 140), (236, 150), (228, 140)], smooth=2), AZZURRO_LT, ow=4)
    return a


# ---------------------------------------------------------------------------
# Food stickers (256x256)
# ---------------------------------------------------------------------------
FW = 6.0


def food_ellipse_leaf(art: Art, cx, cy, rx, ry, deg, color, ow=FW):
    m = art.mask()
    pts = []
    for i in range(20):
        t = 2 * math.pi * i / 20
        # pointed leaf
        x = rx * math.cos(t)
        y = ry * math.sin(t) * (1 - 0.35 * abs(math.cos(t)) ** 2)
        pts.append(rot((cx + x, cy + y), (cx, cy), deg))
    m.poly(pts, smooth=1)
    art.paint(m, color, ow=ow, light=0.24, dark=0.22, hi=0.32, hi_pos=(-0.4, -0.45), hi_size=(0.5, 0.3))


def food_good1_apple():
    a = Art(256, 256, ss=3)
    # apple body: two lobes + bottom
    body = a.mask()
    body.ell(104, 138, 46, 62)
    body.ell(152, 138, 46, 62)
    body.ell(128, 168, 60, 44)
    cut = a.mask().ell(128, 92, 26, 24)
    body.cut(cut)
    a.paint(body, (0x4E, 0x9C, 0x52), ow=FW, light=0.30, dark=0.26, hi=0.42, hi_pos=(-0.42, -0.50), hi_size=(0.5, 0.34))
    # highlight streak
    a.paint(a.mask().ell(92, 118, 12, 24), WHITE, flat=True, alpha=0.38, blur=2.5)
    # stem + leaf
    a.paint(a.mask().cap((128, 90), (138, 54), 11), INK, ow=2)
    food_ellipse_leaf(a, 168, 62, 34, 15, -24, (0x6F, 0xB8, 0x4A), ow=FW)
    a.paint(a.mask().cap((150, 64), (190, 54), 4), VERDE_DEEP, flat=True, alpha=0.7)
    return a


def food_good2_carrot():
    a = Art(256, 256, ss=3)
    # leaves
    food_ellipse_leaf(a, 92, 72, 26, 12, -38, VERDE, ow=FW)
    food_ellipse_leaf(a, 130, 56, 16, 34, 4, (0x2F, 0x86, 0x5E), ow=FW)
    food_ellipse_leaf(a, 172, 72, 26, 12, 42, VERDE, ow=FW)
    # carrot cone
    cone = a.mask().poly([(98, 94), (158, 94), (146, 150), (132, 214), (124, 222), (114, 214), (108, 150)], smooth=2)
    a.paint(cone, OCRA, ow=FW, light=0.30, dark=0.28, hi=0.42, hi_pos=(-0.42, -0.52), hi_size=(0.5, 0.36))
    # ridges
    for y, w in ((126, 44), (154, 34), (180, 22), (200, 12)):
        a.paint(a.mask().arc(128, y, w, 10, 20, 160, 5), OCRA_DEEP, flat=True, alpha=0.85)
    a.paint(a.mask().ell(112, 118, 9, 20), WHITE, flat=True, alpha=0.35, blur=2.1)
    return a


def food_good3_broccoli():
    a = Art(256, 256, ss=3)
    # stem
    stem = a.mask().poly([(108, 140), (148, 140), (152, 204), (136, 224), (120, 224), (104, 204)], smooth=2)
    a.paint(stem, (0xA9, 0xCC, 0x84), ow=FW, light=0.22, dark=0.24, hi=0.3)
    # florets crown
    crown = a.mask()
    for cx, cy, r in ((84, 124, 40), (128, 92, 48), (174, 122, 42), (106, 150, 38), (152, 150, 38)):
        crown.ell(cx, cy, r, r * 0.94)
    a.paint(crown, VERDE, ow=FW, light=0.34, dark=0.28, hi=0.42, hi_pos=(-0.35, -0.5), hi_size=(0.55, 0.4),
            hi_color=VERDE_LT)
    # floret texture dots
    for cx, cy, r in ((94, 104, 9), (140, 76, 10), (176, 104, 9), (120, 140, 8), (158, 138, 8), (70, 132, 7)):
        a.paint(a.mask().ell(cx, cy, r, r * 0.8), VERDE_DEEP, flat=True, alpha=0.45)
    for cx, cy, r in ((84, 96, 6), (128, 66, 7), (166, 94, 6)):
        a.paint(a.mask().ell(cx, cy, r, r * 0.7), VERDE_LT, flat=True, alpha=0.6)
    return a


def food_good4_yogurt():
    a = Art(256, 256, ss=3)
    # cup body
    cup = a.mask().poly([(72, 98), (184, 98), (168, 220), (88, 220)], smooth=2)
    a.paint(cup, CARTONCINO, ow=FW, light=0.14, dark=0.24, hi=0.32, hi_pos=(-0.5, -0.45), hi_size=(0.35, 0.5))
    # label band clipped to cup
    band = a.mask().poly([(74, 136), (182, 136), (176, 190), (80, 190)], smooth=1)
    band.intersect(cup.copy())
    a.paint(band, VERDE, ow=0, light=0.26, dark=0.22, hi=0.22)
    # fruit emblem on band (peach/apricot)
    a.paint(a.mask().ell(128, 162, 17, 17), OCRA_LT, ow=3, light=0.2, dark=0.18, hi=0.4)
    food_ellipse_leaf(a, 146, 148, 11, 5, -30, VERDE_LT, ow=2.5)
    # cream stripe
    a.paint(a.mask().cap((84, 132), (172, 132), 5), CARTONCINO, flat=True, alpha=0.9)
    # foil lid
    lid = a.mask().rr(60, 70, 196, 104, r=13)
    a.paint(lid, OCRA, ow=FW, light=0.28, dark=0.26, hi=0.42)
    # lid tab
    a.paint(a.mask().rr(186, 80, 212, 96, r=6), OCRA_LT, ow=FW, light=0.2, dark=0.2, hi=0.3)
    a.paint(a.mask().cap((74, 84), (152, 80), 5), OCRA_LT, flat=True, alpha=0.7)
    return a


def food_good5_salad():
    a = Art(256, 256, ss=3)
    # leaves / veggies sticking out above bowl (bright fresh greens + ocra accents)
    food_ellipse_leaf(a, 84, 108, 30, 21, -40, VERDE, ow=FW)
    food_ellipse_leaf(a, 172, 108, 30, 21, 40, VERDE, ow=FW)
    food_ellipse_leaf(a, 128, 82, 32, 24, -6, LIME, ow=FW)
    food_ellipse_leaf(a, 102, 122, 25, 18, 16, VERDE_LT, ow=FW)
    food_ellipse_leaf(a, 156, 122, 25, 18, -16, VERDE_LT, ow=FW)
    # tomato + corn kernels
    a.paint(a.mask().ell(160, 130, 16, 16), OCRA_LT, ow=FW, light=0.25, dark=0.2, hi=0.45)
    a.paint(a.mask().ell(98, 132, 15, 15), OCRA, ow=FW, light=0.25, dark=0.2, hi=0.45)
    # bowl (lower half ellipse)
    bowl = a.mask().ell(128, 138, 92, 70)
    topcut = a.mask().rect(0, 0, 256, 138)
    bowl.cut(topcut)
    a.paint(bowl, CARTONCINO, ow=FW, light=0.2, dark=0.26, hi=0.35, hi_pos=(-0.5, 0.0), hi_size=(0.3, 0.5))
    # bowl stripe + rim
    band = a.mask().rr(32, 162, 224, 182, r=10)
    band.intersect(bowl.copy())
    a.paint(band, AZZURRO, ow=0, flat=False, light=0.15, dark=0.18, hi=0.0)
    rim = a.mask().rr(30, 126, 226, 148, r=11)
    a.paint(rim, OCRA, ow=FW, light=0.24, dark=0.22, hi=0.35)
    # foot
    a.paint(a.mask().rr(102, 200, 154, 220, r=8), VERDE_DEEP, ow=FW, light=0.15, dark=0.15, hi=0.1)
    return a


def food_bad1_burger():
    a = Art(256, 256, ss=3)
    # top bun dome
    top = a.mask().ell(128, 106, 82, 60)
    top.cut(a.mask().rect(0, 110, 256, 256))
    a.paint(top, OCRA, ow=FW, light=0.30, dark=0.26, hi=0.42, hi_pos=(-0.42, -0.5), hi_size=(0.5, 0.36))
    # sesame
    for cx, cy, d in ((94, 82, -20), (128, 68, 0), (162, 84, 20), (112, 96, 10), (148, 96, -12)):
        a.paint(a.mask().ell(cx, cy, 6, 3.4), CARTONCINO, flat=True)
    # lettuce ruffle
    let = a.mask()
    for cx in range(56, 206, 24):
        let.ell(cx, 116 + (6 if (cx // 24) % 2 else 0), 18, 12)
    a.paint(let, VERDE_LT, ow=FW, light=0.2, dark=0.2, hi=0.25)
    # patty (junk red accent)
    a.paint(a.mask().rr(48, 128, 208, 158, r=15), ROSSO_DEEP, ow=FW, light=0.22, dark=0.22, hi=0.28,
            hi_pos=(-0.4, 0.1), hi_size=(0.5, 0.3))
    # cheese slice with drips
    ch = a.mask().poly([(44, 154), (212, 154), (200, 174), (158, 170), (146, 190), (104, 174), (44, 178)], smooth=1)
    a.paint(ch, OCRA_LT, ow=FW, light=0.18, dark=0.18, hi=0.25)
    # bottom bun
    a.paint(a.mask().rr(48, 182, 208, 222, r=20), OCRA, ow=FW, light=0.22, dark=0.26, hi=0.3,
            hi_pos=(-0.4, 0.1), hi_size=(0.45, 0.3))
    return a


def food_bad2_fries():
    a = Art(256, 256, ss=3)
    # fries sticking out
    fries = [(80, 52, -12, OCRA_LT), (100, 34, -6, OCRA), (122, 24, 0, OCRA_LT), (144, 30, 5, OCRA),
             (166, 46, 10, OCRA_LT), (88, 76, -15, OCRA), (172, 74, 14, OCRA), (132, 44, 2, OCRA), (112, 56, -4, OCRA_LT)]
    for x, y, tilt, col in fries:
        p0 = (x, 130)
        p1 = (x + math.sin(math.radians(tilt)) * (130 - y), y)
        a.paint(a.mask().cap(p0, p1, 17), col, ow=FW, light=0.22, dark=0.22, hi=0.3, hi_pos=(-0.3, -0.4), hi_size=(0.4, 0.4))
    # carton
    carton = a.mask().poly([(66, 108), (190, 108), (174, 226), (82, 226)], smooth=2)
    a.paint(carton, ROSSO, ow=FW, light=0.28, dark=0.28, hi=0.38, hi_pos=(-0.42, -0.5), hi_size=(0.4, 0.5))
    # cream band with chevron
    band = a.mask().poly([(70, 140), (186, 140), (184, 162), (72, 162)], smooth=1)
    band.intersect(carton.copy())
    a.paint(band, CARTONCINO, ow=0, light=0.12, dark=0.16, hi=0.0)
    for x in range(84, 176, 22):
        a.paint(a.mask().poly([(x, 160), (x + 11, 146), (x + 22, 160), (x + 16, 160), (x + 11, 153), (x + 6, 160)], smooth=1),
                ROSSO, flat=True)
    # front lip highlight
    a.paint(a.mask().rr(72, 114, 184, 124, r=4), ROSSO_LT, flat=True, alpha=0.65)
    return a


def food_bad3_soda():
    a = Art(256, 256, ss=3)
    # straw behind lid
    a.paint(a.mask().cap((142, 84), (178, 30), 15), CARTONCINO, ow=FW, light=0.15, dark=0.18, hi=0.2)
    for t in (0.25, 0.55, 0.85):
        p = lerp((142, 84), (178, 30), t)
        a.paint(a.mask().cap((p[0] - 8, p[1] + 5), (p[0] + 8, p[1] - 5), 6), ROSSO, flat=True)
    # cup
    cup = a.mask().poly([(72, 98), (184, 98), (168, 226), (88, 226)], smooth=2)
    a.paint(cup, ROSSO, ow=FW, light=0.30, dark=0.28, hi=0.4, hi_pos=(-0.45, -0.5), hi_size=(0.35, 0.55))
    # cream wave band
    wave = []
    for i in range(13):
        x = 76 + i * 8.8
        wave.append((x, 152 + (10 if i % 2 else -4)))
    wm = a.mask().stroke([(x - 6, y - 8) for x, y in wave], 16)
    wm.stroke(wave, 16)
    wm.intersect(cup.copy())
    a.paint(wm, CARTONCINO, ow=0, light=0.1, dark=0.15, hi=0.1)
    # bubbles
    for cx, cy, r in ((108, 122, 8), (148, 112, 10), (128, 196, 7), (152, 188, 6)):
        a.paint(a.mask().ell(cx, cy, r, r), ROSSO_LT, ow=0, flat=True, alpha=0.8)
        a.paint(a.mask().ell(cx - r * 0.3, cy - r * 0.3, r * 0.3, r * 0.3), WHITE, flat=True, alpha=0.8)
    # lid
    lid = a.mask().rr(62, 72, 194, 106, r=14)
    a.paint(lid, CARTONCINO, ow=FW, light=0.2, dark=0.22, hi=0.35)
    a.paint(a.mask().rr(84, 62, 172, 78, r=8), CARTONCINO, ow=FW, light=0.18, dark=0.18, hi=0.25)
    return a


def food_bad4_donut():
    a = Art(256, 256, ss=3)
    dough = a.mask().ell(128, 138, 86, 78)
    hole = a.mask().ell(128, 142, 28, 24)
    dough.cut(hole)
    a.paint(dough, OCRA, ow=FW, light=0.26, dark=0.28, hi=0.36, hi_pos=(-0.45, -0.5), hi_size=(0.5, 0.4))
    # rosso icing: upper blob with drips, clipped to dough
    ic = a.mask().ell(128, 114, 86, 62)
    for cx, cy, r in ((56, 138, 16), (84, 158, 15), (118, 150, 14), (150, 162, 16), (186, 146, 17), (200, 126, 14)):
        ic.ell(cx, cy, r, r * 0.92)
    ic.cut(a.mask().ell(128, 150, 27, 22))
    ic.intersect(dough.copy())
    a.paint(ic, ROSSO, ow=0, light=0.30, dark=0.26, hi=0.45, hi_pos=(-0.42, -0.55), hi_size=(0.5, 0.35))
    # glossy highlight
    a.paint(a.mask().arc(128, 110, 56, 32, 200, 260, 9), WHITE, flat=True, alpha=0.55, blur=1.5)
    # sprinkles
    sprinkles = [(86, 92, 20, CARTONCINO), (112, 78, -15, OCRA_LT), (142, 76, 25, VERDE_LT), (168, 88, -30, CARTONCINO),
                 (76, 118, 65, OCRA_LT), (180, 118, -65, VERDE_LT), (104, 108, 35, AZZURRO_LT), (154, 104, -20, OCRA_LT),
                 (126, 96, 80, CARTONCINO), (66, 132, -10, AZZURRO_LT), (190, 136, 20, CARTONCINO)]
    for cx, cy, deg, col in sprinkles:
        p0 = rot((cx - 9, cy), (cx, cy), deg)
        p1 = rot((cx + 9, cy), (cx, cy), deg)
        a.paint(a.mask().cap(p0, p1, 7), col, ow=2, light=0.1, dark=0.1, hi=0.1)
    return a


def food_bad5_hotdog():
    a = Art(256, 256, ss=3)
    # top bun behind
    a.paint(a.mask().cap((58, 112), (198, 104), 44), OCRA, ow=FW, light=0.28, dark=0.26, hi=0.36,
            hi_pos=(-0.4, -0.6), hi_size=(0.5, 0.4))
    # sausage
    a.paint(a.mask().cap((46, 136), (210, 126), 40), ROSSO_DEEP, ow=FW, light=0.28, dark=0.26, hi=0.42,
            hi_pos=(-0.4, -0.55), hi_size=(0.55, 0.28))
    a.paint(a.mask().cap((76, 124), (170, 117), 6), ROSSO_LT, flat=True, alpha=0.65, blur=1.2)
    # mustard zigzag
    zz = []
    for i in range(11):
        x = 84 + i * 9
        zz.append((x, 134 + (7 if i % 2 else -7)))
    a.paint(a.mask().stroke(zz, 8), OCRA_LT, ow=2.5, light=0.15, dark=0.12, hi=0.25)
    # bottom bun front
    a.paint(a.mask().cap((56, 168), (200, 160), 46), OCRA, ow=FW, light=0.28, dark=0.28, hi=0.36,
            hi_pos=(-0.4, -0.5), hi_size=(0.5, 0.4))
    a.paint(a.mask().cap((74, 152), (178, 146), 7), OCRA_LT, flat=True, alpha=0.65, blur=1.2)
    return a


# ---------------------------------------------------------------------------
# Cart / basket catcher (512x512)
# ---------------------------------------------------------------------------
def cart():
    a = Art(512, 512, ss=3)
    # handles (behind)
    for s in (-1, 1):
        hx = 256 + s * 176
        m = a.mask().rr(hx - 26, 168, hx + 26, 252, r=22)
        m.cut(a.mask().rr(hx - 11, 190, hx + 11, 250, r=9))
        a.paint(m, AZZURRO_DEEP, ow=9, light=0.25, dark=0.25, hi=0.3)
    # basket body
    body = a.mask().poly([(104, 214), (408, 214), (378, 408), (344, 446), (168, 446), (134, 408)], smooth=2)
    a.paint(body, CARTONCINO, ow=9, light=0.16, dark=0.24, hi=0.3, hi_pos=(-0.55, -0.4), hi_size=(0.35, 0.5),
            bottom_ao=0.22)
    # weave lines clipped to body
    for y in range(258, 430, 34):
        wm = a.mask().arc(256, y, 190, 20, 12, 168, 7)
        wm.intersect(body.copy())
        a.paint(wm, INK_SOFT, ow=0, flat=True, alpha=0.55)
    for x in range(150, 380, 46):
        wm = a.mask().cap((x, 236), (256 + (x - 256) * 0.82, 436), 5)
        wm.intersect(body.copy())
        a.paint(wm, INK_SOFT, ow=0, flat=True, alpha=0.28)
    # azzurro band with cream chevrons
    band = a.mask().poly([(96, 268), (416, 268), (408, 318), (104, 318)], smooth=1)
    band.intersect(body.copy())
    a.paint(band, AZZURRO, ow=0, light=0.28, dark=0.24, hi=0.26, hi_pos=(-0.4, -0.5), hi_size=(0.4, 0.5))
    for x in range(128, 396, 36):
        ch = a.mask().poly([(x, 312), (x + 18, 278), (x + 36, 312), (x + 26, 312), (x + 18, 294), (x + 10, 312)], smooth=1)
        ch.intersect(body.copy())
        a.paint(ch, CARTONCINO, ow=0, flat=True)
    # verde emblem: circle + star
    a.paint(a.mask().ell(256, 344, 34, 34), VERDE, ow=7, light=0.25, dark=0.24, hi=0.35)
    star = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rr = 20 if i % 2 == 0 else 9
        star.append((256 + rr * math.cos(ang), 346 + rr * math.sin(ang)))
    a.paint(a.mask().poly(star), OCRA_LT, ow=3, light=0.15, dark=0.12, hi=0.3)
    # rim
    rim = a.mask().rr(76, 176, 436, 232, r=28)
    a.paint(rim, AZZURRO, ow=9, light=0.30, dark=0.28, hi=0.42, hi_pos=(-0.45, -0.55), hi_size=(0.5, 0.5))
    a.paint(a.mask().rr(96, 188, 416, 204, r=8), CARTONCINO, flat=True, alpha=0.35, blur=2)
    # foot
    a.paint(a.mask().rr(156, 442, 356, 468, r=12), AZZURRO_DEEP, ow=9, light=0.2, dark=0.25, hi=0.25)
    return a


# ---------------------------------------------------------------------------
# Registry / main
# ---------------------------------------------------------------------------
EXERCISES = {
    "pushup": (ex_pushup, AZZURRO),
    "squat": (ex_squat, OCRA),
    "plank": (ex_plank, VERDE),
    "burpee": (ex_burpee, ROSSO),
    "mountain_climber": (ex_mountain_climber, AZZURRO),
    "jumping_jacks": (ex_jumping_jacks, OCRA),
    "lunges": (ex_lunges, VERDE),
    "situp": (ex_situp, ROSSO),
    "dips": (ex_dips, AZZURRO),
    "wall_sit": (ex_wall_sit, VERDE),
}

FOODS = {
    "good_food1": food_good1_apple,
    "good_food2": food_good2_carrot,
    "good_food3": food_good3_broccoli,
    "good_food4": food_good4_yogurt,
    "good_food5": food_good5_salad,
    "bad_food1": food_bad1_burger,
    "bad_food2": food_bad2_fries,
    "bad_food3": food_bad3_soda,
    "bad_food4": food_bad4_donut,
    "bad_food5": food_bad5_hotdog,
}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--out-root", default=".")
    args = ap.parse_args(argv)
    only = {s.strip() for s in args.only.split(",") if s.strip()}
    root = Path(args.out_root)
    results = {}
    for name, (fn, _ink) in EXERCISES.items():
        if only and name not in only:
            continue
        art = fn()
        out = root / "assets/images/exercises" / f"{name}.png"
        sz, mode = finalize_sticker(art, out, 512, 50000)
        results[name] = (sz, mode)
    for name, fn in FOODS.items():
        if only and name not in only:
            continue
        art = fn()
        out = root / "assets/images/exercises" / f"{name}.png"
        sz, mode = finalize_sticker(art, out, 256, 50000, cream=9, ink_outer=3, ink_inner=3, margin_frac=0.025)
        results[name] = (sz, mode)
    if not only or "cart" in only:
        art = cart()
        out = root / "assets/images/cart.png"
        sz, mode = finalize_sticker(art, out, 512, 50000)
        results["cart"] = (sz, mode)
    for k, v in results.items():
        print(f"{k}: {v[0]} bytes ({v[1]})")


if __name__ == "__main__":
    main()

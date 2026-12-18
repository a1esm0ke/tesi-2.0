"""Vector fallback renders for the six figurine PNGs (3 tiers x idle/celebrate).

Raw image generation was unavailable (image tool failed twice with Invalid
credential), so the character is authored as parametric vector art in the
DESIGN.md palette: collectible soft-vinyl toy look, studio key light top-left,
glossy highlights, crisp silhouette, die-cut Cartoncino keyline.

Character: one athletic young adult champion (androgynous presentation, short
navy quiff, friendly determined face) across all six renders and both poses.
Tiers are three celebratory print runs, never a body caricature:
  lean   = rookie azzurro kit (tank + shorts, cream trim)
  normal = starter kit (short-sleeve azzurro jersey, ocra trim)
  heavy  = champion kit (azzurro jersey + gold foil trim, star, title belt)
Poses: idle (standing, relaxed hands; champion akimbo fists on hips) and
celebrate (arms raised in victory V, chest out, open smile).

Run from tesi/tesi_fitness:
  python tool/assets/make_figurines.py [--only lean,normal,heavy]
"""
from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from vector_lib import *  # noqa: E402,F401,F403

OUT_DIR = Path("assets/images/avatars")
W, H, GROUND = 1024, 1280, 1240
CX = 512
OW = 7.0

TIERS = {
    "lean": dict(sh=150, ch=124, wa=98, hp=114, arm_w=56, thigh_w=72, shin_w=52,
                 shoe_w=104, hip_dx=42, knee_x=62, ankle_x=68),
    "normal": dict(sh=170, ch=146, wa=116, hp=132, arm_w=66, thigh_w=86, shin_w=62,
                   shoe_w=116, hip_dx=50, knee_x=80, ankle_x=90),
    "heavy": dict(sh=198, ch=174, wa=138, hp=152, arm_w=82, thigh_w=104, shin_w=76,
                  shoe_w=132, hip_dx=58, knee_x=102, ankle_x=120),
}

KITS = {
    "lean": dict(jersey=AZZURRO, shorts=AZZURRO, trim=CARTONCINO, trim_dark=CARTA_SCURA,
                 wrist=CARTONCINO, sock=CARTONCINO, shoe=AZZURRO, shoe_hi=AZZURRO_LT),
    "normal": dict(jersey=AZZURRO, shorts=AZZURRO, trim=OCRA, trim_dark=OCRA_DEEP,
                   wrist=OCRA, sock=CARTONCINO, shoe=OCRA, shoe_hi=OCRA_LT),
    "heavy": dict(jersey=AZZURRO, shorts=AZZURRO, trim=GOLD, trim_dark=GOLD_DEEP,
                  wrist=GOLD, sock=CARTONCINO, shoe=GOLD, shoe_hi=GOLD_LT),
}


def star_pts(cx, cy, r_out, r_in, n=5, rot=-90.0):
    pts = []
    for i in range(2 * n):
        rr = r_out if i % 2 == 0 else r_in
        ang = math.radians(rot + i * 180.0 / n)
        pts.append((cx + rr * math.cos(ang), cy + rr * math.sin(ang)))
    return pts


def limb(a: Art, pts, widths, color, ow=OW, hi=0.2, **kw):
    m = a.mask().limb(pts, widths)
    a.paint(m, color, ow=ow, hi=hi, **kw)


def paint_torso_mask(a: Art, p: dict) -> Mask:
    sh, ch, wa, hp = p["sh"], p["ch"], p["wa"], p["hp"]
    left = [
        (CX, 340),
        (CX - sh * 0.48, 346),
        (CX - sh * 0.88, 378),
        (CX - sh, 430),
        (CX - ch * 0.98, 500),
        (CX - ch, 560),
        (CX - (ch * 0.55 + wa * 0.45), 640),
        (CX - wa, 702),
        (CX - hp * 0.98, 760),
        (CX - hp, 798),
        (CX, 804),
    ]
    pts = left + [(2 * CX - x, y) for x, y in reversed(left[:-1])]
    return a.mask().poly(pts, smooth=3)


# ---------------------------------------------------------------------------
# Shoes, legs, shorts
# ---------------------------------------------------------------------------
def fig_sneaker(a: Art, cx: float, bottom: float, w: float, kit: dict, dirn: int):
    """Chunky sneaker: kit-colour upper, cream toe cap/heel/collar/sole."""
    accent, acc_hi = kit["shoe"], kit["shoe_hi"]
    h = 66.0
    # padded ankle collar (cream, peeks above the upper at the back)
    cx0, cx1 = sorted((cx - dirn * w * 0.36, cx + dirn * w * 0.08))
    collar = a.mask().rr(cx0, bottom - h - 12, cx1, bottom - h * 0.45, r=18)
    a.paint(collar, CARTONCINO, ow=6, light=0.2, dark=0.24, hi=0.35)
    # upper
    upper = a.mask().rr(cx - w / 2, bottom - h, cx + w / 2, bottom - 20, r=h * 0.42)
    upper.ell(cx + dirn * w * 0.16, bottom - h * 0.42, w * 0.34, h * 0.36)
    upper.cut(a.mask().rect(cx - w, bottom - 24, cx + w, bottom + 4))
    a.paint(upper, accent, ow=OW, light=0.28, dark=0.28, hi=0.42, hi_color=acc_hi)
    # toe cap (cream)
    toe = a.mask().ell(cx + dirn * w * 0.37, bottom - h * 0.30, w * 0.23, h * 0.27)
    toe.intersect(upper.copy())
    a.paint(toe, CARTONCINO, ow=0, light=0.2, dark=0.22, hi=0.35)
    # heel counter (cream)
    hx0, hx1 = sorted((cx - dirn * w * 0.50 - dirn * 2, cx - dirn * w * 0.25))
    heel = a.mask().rr(hx0, bottom - h * 0.60, hx1, bottom - h * 0.20, r=12)
    heel.intersect(upper.copy())
    a.paint(heel, CARTONCINO, ow=0, light=0.18, dark=0.2, hi=0.25)
    # laces
    for i in range(2):
        ly = bottom - h * 0.88 + i * h * 0.17
        a.paint(a.mask().cap((cx + dirn * w * 0.02, ly), (cx + dirn * w * 0.24, ly + h * 0.05), 8),
                CARTONCINO, ow=3, light=0.1, dark=0.1, hi=0.2)
    # sole slab
    sole = a.mask().rr(cx - w / 2 - 4, bottom - 27, cx + w / 2 + 4, bottom, r=13)
    a.paint(sole, CARTONCINO, ow=OW, light=0.16, dark=0.24, hi=0.22)
    # midsole accent line
    a.paint(a.mask().rr(cx - w * 0.30, bottom - 20, cx + w * 0.30, bottom - 13, r=4), accent,
            flat=True, alpha=0.9)


def draw_legs(a: Art, tier: str, p: dict, kit: dict):
    for s in (-1, 1):
        hipx = CX + s * p["hip_dx"]
        kneex = CX + s * p["knee_x"]
        anklex = CX + s * p["ankle_x"]
        # thigh + shin
        limb(a, [(hipx, 792), (kneex, 992)], [p["thigh_w"], p["thigh_w"] * 0.80], SKIN, ow=OW,
             hi=0.24, light=0.24, dark=0.24)
        limb(a, [(kneex, 992), (anklex, 1188)], [p["shin_w"], p["shin_w"] * 0.72], SKIN, ow=OW,
             hi=0.24, light=0.24, dark=0.24)
        a.paint(a.mask().ell(kneex, 998, p["thigh_w"] * 0.22, p["thigh_w"] * 0.14), SKIN_LT, flat=True,
                alpha=0.30, blur=4)
        # sock (cream) from shin 68% to ankle
        sock_top = lerp((kneex, 992), (anklex, 1188), 0.68)
        limb(a, [sock_top, (anklex, 1186)], [p["shin_w"] * 0.88, p["shin_w"] * 0.88], kit["sock"], ow=6, hi=0.2)
        # sock accent band at the top
        st0 = lerp((kneex, 992), (anklex, 1188), 0.69)
        st1 = lerp((kneex, 992), (anklex, 1188), 0.775)
        limb(a, [st0, st1], [p["shin_w"] * 0.92, p["shin_w"] * 0.92], kit["trim"], ow=4, hi=0.15,
             hi_color=(GOLD_LT if tier == "heavy" else None))
        # sneaker
        fig_sneaker(a, anklex + s * 4, GROUND, p["shoe_w"], kit, s)


def draw_shorts(a: Art, tier: str, p: dict, kit: dict):
    sm = a.mask()
    sm.rr(CX - p["hp"] - 8, 692, CX + p["hp"] + 8, 812, r=46)
    for s in (-1, 1):
        sm.limb([(CX + s * p["hip_dx"] * 0.85, 756), (CX + s * p["knee_x"] * 0.94, 906)],
                [p["thigh_w"] + 36, p["thigh_w"] + 24])
    notch = a.mask().poly([(CX, 838), (CX - 48, 962), (CX, 990), (CX + 48, 962)], smooth=1)
    sm.cut(notch)

    foil_hi = GOLD_LT if tier == "heavy" else None
    a.paint(sm, kit["shorts"], ow=OW, light=0.26, dark=0.28, hi=0.36, hi_color=foil_hi)

    trim = kit["trim"]
    for s in (-1, 1):
        p_top = (CX + s * p["hip_dx"] * 0.85, 756)
        p_bot = (CX + s * p["knee_x"] * 0.94, 906)
        dx, dy = p_bot[0] - p_top[0], p_bot[1] - p_top[1]
        ln = math.hypot(dx, dy)
        nx, ny = s * dy / ln, -s * dx / ln  # outward normal
        hw_top, hw_bot = (p["thigh_w"] + 36) / 2 - 17, (p["thigh_w"] + 24) / 2 - 15
        st = a.mask().cap((p_top[0] + nx * hw_top, p_top[1] + ny * hw_top),
                          (p_bot[0] + nx * hw_bot, p_bot[1] + ny * hw_bot), 17)
        st.intersect(sm.copy())
        a.paint(st, trim, ow=0, light=0.25, dark=0.22, hi=0.3, hi_color=foil_hi)
        # hem band across the bottom of the leg opening (clipped to shorts)
        end_r = (p["thigh_w"] + 24) / 2
        ex = p_bot[0]
        hb = a.mask().rr(ex - end_r - 6, 908, ex + end_r + 6, 908 + 34, r=17)
        hb.intersect(sm.copy())
        a.paint(hb, trim, ow=0, light=0.22, dark=0.2, hi=0.26, hi_color=foil_hi)

    # waistband
    if tier != "heavy":
        wb = a.mask().rr(CX - p["wa"] - 9, 684, CX + p["wa"] + 9, 730, r=20)
        a.paint(wb, trim, ow=OW, light=0.3, dark=0.26, hi=0.38)
        a.paint(a.mask().cap((CX - p["wa"] + 10, 714), (CX + p["wa"] - 10, 714), 4), kit["trim_dark"],
                flat=True, alpha=0.7)


def draw_champion_belt(a: Art, p: dict):
    wa = p["wa"]
    belt = a.mask().rr(CX - wa - 16, 684, CX + wa + 16, 752, r=22)
    a.paint(belt, GOLD, ow=OW, light=0.42, dark=0.38, hi=0.55, hi_pos=(-0.4, -0.6), hi_size=(0.5, 0.6),
            hi_color=GOLD_LT)
    for sx in (-0.80, -0.56, 0.56, 0.80):
        a.paint(a.mask().ell(CX + sx * (wa + 16), 718, 8, 8), CARTONCINO, ow=4, light=0.2, dark=0.15, hi=0.3)
    a.paint(a.mask().ell(CX, 720, 42, 40), CARTONCINO, ow=OW, light=0.25, dark=0.25, hi=0.4)
    a.paint(a.mask().ell(CX, 720, 31, 30), AZZURRO_DEEP, ow=5, light=0.25, dark=0.25, hi=0.3)
    a.paint(a.mask().poly(star_pts(CX, 722, 22, 9.5)), GOLD_LT, ow=4, light=0.25, dark=0.2, hi=0.4)


def draw_torso(a: Art, tier: str, p: dict, kit: dict):
    tm = paint_torso_mask(a, p)
    sh, ch, wa, hp = p["sh"], p["ch"], p["wa"], p["hp"]
    trim = kit["trim"]
    foil_hi = GOLD_LT if tier == "heavy" else None

    # skin base (visible through the neck opening)
    a.paint(tm, SKIN, ow=OW, light=0.24, dark=0.24, hi=0.3)

    # garment = torso minus rounded neck opening
    neck_open = a.mask().ell(CX, 424, 46, 56)
    neck_open.rect(CX - 46, 150, CX + 46, 424)
    gm = tm.copy().cut(neck_open)
    a.paint(gm, kit["jersey"], ow=OW, light=0.30, dark=0.30, hi=0.42, hi_color=foil_hi)

    if tier != "lean":
        # sporty side panels clipped to the garment
        for s in (-1, 1):
            side = a.mask().cap((CX + s * (ch - 12), 512), (CX + s * (wa - 2), 714), 24)
            side.intersect(gm.copy())
            a.paint(side, trim, ow=0, light=0.26, dark=0.24, hi=0.3, hi_color=foil_hi)

    # collar ring around the neck opening (lower half only)
    ring = a.mask().ell(CX, 426, 63, 70).cut(a.mask().ell(CX, 424, 46, 56))
    ring.cut(a.mask().rect(0, 0, 1024, 402))
    ring.intersect(tm.copy())
    a.paint(ring, trim, ow=6, light=0.28, dark=0.24, hi=0.34, hi_color=foil_hi)

    if tier == "lean":
        # rookie star crest on the chest (viewer's left)
        star = a.mask().poly(star_pts(CX - 50, 592, 25, 11))
        a.paint(star, trim, ow=5, light=0.2, dark=0.2, hi=0.3)
    elif tier == "normal":
        # starter crest: ocra roundel + cream star
        a.paint(a.mask().ell(CX - 56, 592, 32, 32), OCRA, ow=6, light=0.28, dark=0.26, hi=0.4)
        star = a.mask().poly(star_pts(CX - 56, 594, 20, 8.6))
        a.paint(star, CARTONCINO, ow=0, light=0.15, dark=0.15, hi=0.3)
    else:
        # champion: gold foil chest band + big star
        band = a.mask().poly([(CX - 126, 512), (CX + 126, 512), (CX + 116, 548), (CX - 116, 548)])
        band.intersect(gm.copy())
        a.paint(band, GOLD, ow=0, light=0.42, dark=0.34, hi=0.5, hi_pos=(-0.4, -0.5), hi_size=(0.5, 0.5),
                hi_color=GOLD_LT)
        star = a.mask().poly(star_pts(CX, 598, 50, 21))
        a.paint(star, GOLD, ow=6, light=0.42, dark=0.36, hi=0.52, hi_color=GOLD_LT)
        inner = a.mask().poly(star_pts(CX, 598, 25, 10.5))
        a.paint(inner, GOLD_LT, ow=0, light=0.3, dark=0.2, hi=0.4)


def draw_neck(a: Art):
    limb(a, [(CX, 270), (CX, 372)], [88, 100], SKIN, ow=OW, light=0.22, dark=0.26, hi=0.3)
    a.paint(a.mask().ell(CX, 306, 52, 18), SKIN_DEEP, flat=True, alpha=0.55, blur=5)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------
def draw_head(a: Art, celebrate: bool):
    for s in (-1, 1):
        a.paint(a.mask().ell(CX + s * 96, 214, 20, 28), SKIN, ow=6, light=0.24, dark=0.24, hi=0.35)
        a.paint(a.mask().ell(CX + s * 96, 214, 9, 14), SKIN_DEEP, flat=True, alpha=0.6)
    hm = a.mask()
    hm.ell(CX, 192, 96, 102)
    hm.ell(CX, 238, 82, 66)
    a.paint(hm, SKIN, ow=OW, light=0.30, dark=0.25, hi=0.45, hi_pos=(-0.4, -0.5), hi_size=(0.5, 0.4))
    a.paint(a.mask().ell(CX - 44, 236, 26, 16), SKIN_LT, flat=True, alpha=0.45, blur=8)
    a.paint(a.mask().ell(CX + 42, 158, 34, 16), SKIN_LT, flat=True, alpha=0.4, blur=9)

    # hair: cap + swept quiff, open face cut
    hair = a.mask()
    hair.ell(CX, 140, 102, 76)
    hair.poly([(CX - 104, 162), (CX - 82, 100), (CX - 30, 62), (CX + 34, 52), (CX + 92, 84),
               (CX + 110, 142), (CX + 68, 164), (CX + 24, 120), (CX - 40, 118), (CX - 74, 150)], smooth=3)
    for s in (-1, 1):
        hair.ell(CX + s * 92, 190, 14, 34)
    hair.cut(a.mask().ell(CX, 224, 86, 72))
    a.paint(hair, INK, ow=OW, light=0.38, dark=0.1, hi=0.5, hi_pos=(-0.38, -0.52), hi_size=(0.5, 0.34),
            hi_color=AZZURRO_LT)
    a.paint(a.mask().stroke([(CX - 42, 102), (CX - 8, 80), (CX + 30, 72)], 9), AZZURRO_LT, flat=True,
            alpha=0.55, blur=1.5)

    # brows
    if celebrate:
        a.paint(a.mask().cap((CX - 60, 182), (CX - 22, 170), 15), INK, flat=True)
        a.paint(a.mask().cap((CX + 22, 170), (CX + 60, 182), 15), INK, flat=True)
    else:
        a.paint(a.mask().cap((CX - 60, 182), (CX - 22, 178), 15), INK, flat=True)
        a.paint(a.mask().cap((CX + 22, 176), (CX + 60, 182), 15), INK, flat=True)

    # eyes
    for s in (-1, 1):
        ex, ey = CX + s * 36, 212
        a.paint(a.mask().ell(ex, ey, 14, 21), INK, flat=True)
        a.paint(a.mask().ell(ex - 5, ey - 7, 6, 8), WHITE, flat=True)
        a.paint(a.mask().ell(ex + 4, ey + 7, 3, 4), AZZURRO_LT, flat=True, alpha=0.8)

    # nose
    a.paint(a.mask().cap((CX - 2, 232), (CX + 4, 246), 6), SKIN_DEEP, flat=True, alpha=0.85)
    a.paint(a.mask().ell(CX + 2, 250, 8, 5), SKIN_DEEP, flat=True, alpha=0.55)

    # cheeks
    for s in (-1, 1):
        a.paint(a.mask().ell(CX + s * 58, 254, 24, 15), BLUSH, flat=True, alpha=0.42, blur=8)

    # mouth
    if celebrate:
        mouth = a.mask().ell(CX, 274, 32, 24)
        a.paint(mouth, INK, flat=True)
        teeth = a.mask().rr(CX - 26, 256, CX + 26, 268, r=5)
        teeth.intersect(mouth.copy())
        a.paint(teeth, WHITE, flat=True)
        tongue = a.mask().ell(CX, 286, 15, 8)
        tongue.intersect(mouth.copy())
        a.paint(tongue, ROSSO_LT, flat=True)
    else:
        m = a.mask().stroke(quad_bezier((CX - 32, 264), (CX, 282), (CX + 32, 262), 14), 11)
        a.paint(m, INK, flat=True)
        a.paint(a.mask().ell(CX, 282, 16, 6), SKIN_DEEP, flat=True, alpha=0.5)


# ---------------------------------------------------------------------------
# Arms
# ---------------------------------------------------------------------------
def arm_poses(tier: str, celebrate: bool):
    p = TIERS[tier]
    sh, hp, wa = p["sh"], p["hp"], p["arm_w"]
    out = []
    for s in (-1, 1):
        if celebrate:
            S = (CX + s * (sh - 34), 428)
            E = (CX + s * (sh + 58), 286)
            hr = wa * 0.58 + 5
            hcy = 44 + 7 + hr * 1.06
            Wr = (CX + s * (sh + 86), hcy + 36)
            Hc = (CX + s * (sh + 90), hcy)
            kind = "fist"
        elif tier == "heavy":
            S = (CX + s * (sh - 38), 436)
            E = (CX + s * (sh + 48), 606)
            Wr = (CX + s * (hp + 36), 772)
            Hc = (CX + s * (hp + 12), 790)
            hr = wa * 0.52 + 5
            kind = "fist"
        else:
            S = (CX + s * (sh - 30), 428)
            E = (CX + s * (sh + 26), 600)
            Wr = (CX + s * (sh + 18), 782)
            Hc = (CX + s * (sh + 18), 818)
            hr = wa * 0.50 + 5
            kind = "mitt"
        out.append(dict(s=s, S=S, E=E, Wr=Wr, Hc=Hc, hr=hr, kind=kind))
    return out


def draw_hand(a: Art, Hc, hr: float, s: int, kind: str):
    if kind == "fist":
        hm = a.mask().ell(Hc[0], Hc[1], hr, hr * 1.06)
        hm.ell(Hc[0] - s * hr * 0.60, Hc[1] + hr * 0.26, hr * 0.50, hr * 0.56)
    else:
        hm = a.mask().ell(Hc[0], Hc[1], hr * 0.86, hr * 1.20)
        hm.ell(Hc[0] - s * hr * 0.52, Hc[1] + hr * 0.14, hr * 0.46, hr * 0.64)
    a.paint(hm, SKIN, ow=OW, light=0.20, dark=0.20, hi=0.34, hi_pos=(-0.35, -0.5), hi_size=(0.5, 0.45))
    if kind == "fist":
        for k in (-1, 1):
            kx = Hc[0] + k * hr * 0.34
            a.paint(a.mask().cap((kx, Hc[1] - hr * 0.42), (kx, Hc[1] - hr * 0.12), 5), SKIN_DEEP, flat=True,
                    alpha=0.65)


def draw_arms(a: Art, tier: str, kit: dict, celebrate: bool):
    wa = TIERS[tier]["arm_w"]
    jersey = kit["jersey"]
    trim = kit["trim"]
    foil_hi = GOLD_LT if tier == "heavy" else None
    for arm in arm_poses(tier, celebrate):
        s, S, E, Wr, Hc, hr, kind = arm["s"], arm["S"], arm["E"], arm["Wr"], arm["Hc"], arm["hr"], arm["kind"]
        # upper arm + forearm
        limb(a, [S, E], [wa, wa * 0.90], SKIN, ow=OW, hi=0.24, light=0.24, dark=0.24)
        limb(a, [E, Wr], [wa * 0.86, wa * 0.66], SKIN, ow=OW, hi=0.24, light=0.24, dark=0.24)
        # elbow gloss
        a.paint(a.mask().ell(E[0], E[1], wa * 0.20, wa * 0.16), SKIN_LT, flat=True, alpha=0.30, blur=3)
        # wristband near the wrist
        wb0 = lerp(E, Wr, 0.62)
        wb1 = lerp(E, Wr, 0.80)
        w_here = wa * 0.78
        limb(a, [wb0, wb1], [w_here, w_here * 0.94], kit["wrist"], ow=6, hi=0.28, hi_color=foil_hi)
        # short sleeve for jersey tiers (over the upper arm)
        if tier in ("normal", "heavy"):
            sl_end = lerp(S, E, 0.60)
            limb(a, [S, sl_end], [wa + 28, wa + 20], jersey, ow=OW, hi=0.32, hi_color=foil_hi)
            ca = lerp(S, E, 0.50)
            cb = lerp(S, E, 0.665)
            limb(a, [ca, cb], [wa + 25, wa + 22], trim, ow=6, hi=0.28, hi_color=foil_hi)
        # hand
        draw_hand(a, Hc, hr, s, kind)


# ---------------------------------------------------------------------------
# Main compose
# ---------------------------------------------------------------------------
def draw_figurine(tier: str, celebrate: bool) -> Art:
    p = TIERS[tier]
    kit = KITS[tier]
    a = Art(W, H, ss=2)
    draw_legs(a, tier, p, kit)
    draw_shorts(a, tier, p, kit)
    draw_neck(a)
    draw_torso(a, tier, p, kit)
    if tier == "heavy":
        draw_champion_belt(a, p)
    draw_arms(a, tier, kit, celebrate)
    draw_head(a, celebrate)
    return a


def finalize(img: Image.Image, out_path: Path, max_bytes: int = 350000):
    cream, outer = 10, 4
    pad = cream + outer + 2
    canvas = Image.new("RGBA", (img.width + 2 * pad, img.height + 2 * pad), (0, 0, 0, 0))
    canvas.alpha_composite(img, (pad, pad))
    keyed = add_diecut_keyline(canvas, cream_px=cream, ink_outer_px=outer, ink_inner_px=0)
    aa = np.asarray(keyed.getchannel("A"))
    ys, xs = np.nonzero(aa > 8)
    crop = keyed.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    baseline = GROUND + cream + outer  # keyline bottom edge, same for all six
    top_margin, side_margin = 26, 26
    avail_h = baseline - top_margin
    avail_w = W - 2 * side_margin
    sc = min(1.0, avail_h / crop.height, avail_w / crop.width)
    if sc < 1.0:
        crop = crop.resize((max(1, round(crop.width * sc)), max(1, round(crop.height * sc))), Image.LANCZOS)
    final = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    final.alpha_composite(crop, (CX - crop.width // 2, baseline - crop.height))
    a2 = np.asarray(final.getchannel("A"))
    ys2, xs2 = np.nonzero(a2 > 8)
    print(f"  bbox x {xs2.min()}..{xs2.max()} y {ys2.min()}..{ys2.max()} "
          f"(w {xs2.max() - xs2.min() + 1}, h {ys2.max() - ys2.min() + 1})")
    return save_optimised(final, out_path, max_bytes)


NAMES = {
    ("lean", False): "avatar_lean",
    ("normal", False): "avatar_normal",
    ("heavy", False): "avatar_heavy",
    ("lean", True): "figurina_lean_celebrate",
    ("normal", True): "figurina_normal_celebrate",
    ("heavy", True): "figurina_heavy_celebrate",
}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--out-root", default=".")
    args = ap.parse_args(argv)
    only = {s.strip() for s in args.only.split(",") if s.strip()}
    root = Path(args.out_root)
    for (tier, celebrate), name in NAMES.items():
        if only and tier not in only:
            continue
        print(f"{name}:")
        art = draw_figurine(tier, celebrate)
        img = art.finish()
        sz, mode = finalize(img, root / "assets/images/avatars" / f"{name}.png")
        print(f"  -> {sz} bytes ({mode})")


if __name__ == "__main__":
    main()

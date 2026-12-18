"""Vector illustration toolkit for the Album dei Campioni fallback art.

Everything is drawn with Pillow + numpy at a supersampled resolution and
downsampled with LANCZOS, giving crisp anti-aliased cut-outs with ink linework
and soft-vinyl shading (top-left key light, bottom-right shade, glossy spec).

No external SVG rasteriser is required.
"""
from __future__ import annotations

from typing import Iterable, Sequence

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

# ---------------------------------------------------------------------------
# Palette (DESIGN.md tokens + tints)
# ---------------------------------------------------------------------------
CARTA = (0xF3, 0xEA, 0xD8)
CARTA_SCURA = (0xE7, 0xD9, 0xBF)
CARTONCINO = (0xFB, 0xF5, 0xE9)
INK = (0x15, 0x22, 0x38)
INK_SOFT = (0x44, 0x53, 0x6B)
AZZURRO = (0x1D, 0x4F, 0xBF)
AZZURRO_DEEP = (0x14, 0x3A, 0x91)
AZZURRO_LT = (0x8F, 0xB0, 0xFF)
ROSSO = (0xC9, 0x34, 0x2A)
ROSSO_DEEP = (0xA3, 0x26, 0x1F)
ROSSO_LT = (0xFF, 0x7A, 0x6E)
OCRA = (0xE2, 0xA7, 0x2E)
OCRA_DEEP = (0xB0, 0x77, 0x16)
OCRA_LT = (0xF0, 0xBE, 0x4A)
GOLD = (0xF2, 0xC2, 0x4C)
GOLD_DEEP = (0xC2, 0x84, 0x1A)
GOLD_LT = (0xFF, 0xE7, 0x9E)
VERDE = (0x24, 0x74, 0x5A)
VERDE_DEEP = (0x1B, 0x5A, 0x45)
VERDE_LT = (0x62, 0xC9, 0x9F)
LIME = (0x8C, 0xB5, 0x3A)
SKIN = (0xE8, 0xB7, 0x8C)
SKIN_DEEP = (0xC9, 0x8E, 0x62)
SKIN_LT = (0xF6, 0xD2, 0xAE)
WHITE = (0xFF, 0xFF, 0xFF)
BLUSH = (0xE8, 0x8B, 0x74)


def clamp(v: float, lo: float = 0.0, hi: float = 255.0) -> float:
    return max(lo, min(hi, v))


def mix(c1, c2, t: float):
    t = max(0.0, min(1.0, t))
    return tuple(int(round(c1[i] + (c2[i] - c1[i]) * t)) for i in range(3))


def lighten(c, t: float):
    return mix(c, WHITE, t)


def darken(c, t: float):
    return mix(c, INK, t)


def hexc(h: str):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


# ---------------------------------------------------------------------------
# geometry helpers
# ---------------------------------------------------------------------------
def chaikin(pts: Sequence[tuple[float, float]], iters: int = 3, closed: bool = True):
    """Chaikin corner-cutting smooth curve through a control polygon."""
    p = [tuple(map(float, q)) for q in pts]
    for _ in range(iters):
        out = []
        n = len(p)
        rng = range(n) if closed else range(n - 1)
        if not closed:
            out.append(p[0])
        for i in rng:
            a = p[i]
            b = p[(i + 1) % n]
            out.append((a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25))
            out.append((a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75))
        if not closed:
            out.append(p[-1])
        p = out
    return p


def lerp(p, q, t):
    return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)


def quad_bezier(p0, p1, p2, n: int = 16):
    out = []
    for i in range(n + 1):
        t = i / n
        a = lerp(p0, p1, t)
        b = lerp(p1, p2, t)
        out.append(lerp(a, b, t))
    return out


def rot(p, c, deg):
    import math

    a = math.radians(deg)
    ca, sa = math.cos(a), math.sin(a)
    x, y = p[0] - c[0], p[1] - c[1]
    return (c[0] + x * ca - y * sa, c[1] + x * sa + y * ca)


def dilate_np(mask: np.ndarray, radius: int) -> np.ndarray:
    if radius <= 0:
        return mask
    out = mask.copy()
    for _ in range(radius):
        p = np.pad(out, 1, mode="constant", constant_values=False)
        out = (
            p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
            | p[:-2, :-2] | p[:-2, 2:] | p[2:, :-2] | p[2:, 2:]
        )
    return out


# ---------------------------------------------------------------------------
# Supersampled drawing surface
# ---------------------------------------------------------------------------
class Mask:
    """Drawing surface for an alpha mask in final-pixel coordinates."""

    def __init__(self, art: "Art", fill: int = 0):
        self.art = art
        self.s = art.ss
        self.img = Image.new("L", (art.W, art.H), fill)

    # -- primitives (coordinates in final px) --------------------------------
    def _d(self):
        return ImageDraw.Draw(self.img)

    def ell(self, cx, cy, rx, ry=None, fill=255, mask: Image.Image | None = None):
        ry = rx if ry is None else ry
        s = self.s
        d = ImageDraw.Draw(mask if mask is not None else self.img)
        d.ellipse([(cx - rx) * s, (cy - ry) * s, (cx + rx) * s, (cy + ry) * s], fill=fill)
        return self

    def ellb(self, x0, y0, x1, y1, fill=255, mask: Image.Image | None = None):
        s = self.s
        d = ImageDraw.Draw(mask if mask is not None else self.img)
        d.ellipse([x0 * s, y0 * s, x1 * s, y1 * s], fill=fill)
        return self

    def rect(self, x0, y0, x1, y1, fill=255):
        s = self.s
        self._d().rectangle([x0 * s, y0 * s, x1 * s, y1 * s], fill=fill)
        return self

    def rr(self, x0, y0, x1, y1, r, fill=255, mask: Image.Image | None = None):
        s = self.s
        r = max(0.0, min(r, (x1 - x0) / 2, (y1 - y0) / 2))
        d = ImageDraw.Draw(mask if mask is not None else self.img)
        d.rounded_rectangle([x0 * s, y0 * s, x1 * s, y1 * s], radius=r * s, fill=fill)
        return self

    def poly(self, pts: Iterable[tuple[float, float]], fill=255, smooth: int = 0, mask: Image.Image | None = None):
        pts = list(pts)
        if smooth:
            pts = chaikin(pts, smooth)
        s = self.s
        d = ImageDraw.Draw(mask if mask is not None else self.img)
        d.polygon([(x * s, y * s) for x, y in pts], fill=fill)
        return self

    def cap(self, p1, p2, w, fill=255, mask: Image.Image | None = None):
        """Capsule between two points with round caps; w = full width."""
        target = mask if mask is not None else self.img
        d = ImageDraw.Draw(target)
        s = self.s
        d.line([p1[0] * s, p1[1] * s, p2[0] * s, p2[1] * s], fill=fill, width=max(1, int(round(w * s))))
        r = w * s / 2.0
        for p in (p1, p2):
            d.ellipse([p[0] * s - r, p[1] * s - r, p[0] * s + r, p[1] * s + r], fill=fill)
        return self

    def limb(self, pts, widths, fill=255, mask: Image.Image | None = None):
        """Polyline with variable width (widths per point, linearly blended)."""
        target = mask if mask is not None else self.img
        for i in range(len(pts) - 1):
            p, q = pts[i], pts[i + 1]
            w0, w1 = widths[i], widths[i + 1]
            steps = max(2, int(abs(q[1] - p[1]) + abs(q[0] - p[0])) // 4 + 2)
            prev = p
            for k in range(1, steps + 1):
                t = k / steps
                cur = lerp(p, q, t)
                w = w0 + (w1 - w0) * t
                self.cap(prev, cur, w, fill=fill, mask=target)
                prev = cur
        return self

    def stroke(self, pts, w, fill=255, mask: Image.Image | None = None, closed: bool = False):
        pts = list(pts)
        if closed:
            pts = pts + [pts[0]]
        target = mask if mask is not None else self.img
        for i in range(len(pts) - 1):
            self.cap(pts[i], pts[i + 1], w, fill=fill, mask=target)
        return self

    def arc(self, cx, cy, rx, ry, a0, a1, w, fill=255, mask: Image.Image | None = None, steps: int = 24):
        import math

        pts = []
        for i in range(steps + 1):
            a = math.radians(a0 + (a1 - a0) * i / steps)
            pts.append((cx + rx * math.cos(a), cy + ry * math.sin(a)))
        return self.stroke(pts, w, fill=fill, mask=mask)

    # -- boolean ops ----------------------------------------------------------
    def union(self, other: "Mask") -> "Mask":
        self.img = ImageChops.lighter(self.img, other.img)
        return self

    def cut(self, other: "Mask") -> "Mask":
        self.img = ImageChops.subtract(self.img, other.img)
        return self

    def cut_img(self, other_img: Image.Image) -> "Mask":
        self.img = ImageChops.subtract(self.img, other_img)
        return self

    def intersect(self, other: "Mask") -> "Mask":
        self.img = ImageChops.darker(self.img, other.img)
        return self

    def copy(self) -> "Mask":
        m = Mask(self.art)
        m.img = self.img.copy()
        return m

    def blur(self, radius: float) -> "Mask":
        if radius > 0:
            self.img = self.img.filter(ImageFilter.GaussianBlur(radius * self.s))
        return self


class Art:
    def __init__(self, w: int, h: int, ss: int = 3):
        self.w, self.h, self.ss = w, h, ss
        self.W, self.H = w * ss, h * ss
        self.img = Image.new("RGBA", (self.W, self.H), (0, 0, 0, 0))

    def mask(self) -> Mask:
        return Mask(self)

    # -- shading -------------------------------------------------------------
    @staticmethod
    def _shade(
        w: int,
        h: int,
        color,
        light: float,
        dark: float,
        hi: float,
        hi_pos,
        hi_size,
        flat: bool,
        bottom_ao: float = 0.0,
    ) -> np.ndarray:
        c = np.array(color, dtype=np.float32)
        if flat or (light == 0 and dark == 0 and hi == 0):
            return np.ones((h, w, 3), dtype=np.float32) * c
        ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
        nx = (xs / max(1, w - 1)) * 2.0 - 1.0
        ny = (ys / max(1, h - 1)) * 2.0 - 1.0
        # top-left key light
        t = -(nx * 0.60 + ny * 0.80)
        t = np.clip(t, -1.0, 1.0)
        factor = 1.0 + np.where(t > 0, light * t, dark * t)
        if hi > 0:
            hx, hy = hi_pos
            sx, sy = hi_size
            spec = np.exp(-(((nx - hx) / sx) ** 2 + ((ny - hy) / sy) ** 2) * 1.6)
            factor = factor + hi * spec
        if bottom_ao > 0:
            factor = factor * (1.0 - bottom_ao * np.clip(ny, 0, 1) ** 2)
        rgb = c[None, None, :] * factor[..., None]
        return np.clip(rgb, 0, 255)

    def paint(
        self,
        mask: Mask | Image.Image,
        color,
        ow: float = 0.0,
        ink=INK,
        light: float = 0.22,
        dark: float = 0.26,
        hi: float = 0.30,
        hi_pos=(-0.42, -0.55),
        hi_size=(0.55, 0.40),
        flat: bool = False,
        blur: float = 0.0,
        alpha: float = 1.0,
        bottom_ao: float = 0.0,
        hi_color=None,
    ):
        """Composite a shaded shape with optional outer ink line."""
        m_img = mask.img if isinstance(mask, Mask) else mask
        bb = m_img.getbbox()
        if not bb:
            return self
        ow_s = ow * self.ss
        pad = int(ow_s + blur * self.ss * 3) + 2
        x0, y0, x1, y1 = bb
        X0, Y0 = max(0, x0 - pad), max(0, y0 - pad)
        X1, Y1 = min(self.W, x1 + pad), min(self.H, y1 + pad)
        m = np.asarray(m_img.crop((X0, Y0, X1, Y1))).astype(np.float32) / 255.0
        h, w = m.shape
        if blur > 0:
            mb = Image.fromarray((m * 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(blur * self.ss))
            m = np.asarray(mb).astype(np.float32) / 255.0
        rgb = self._shade(w, h, color, light, dark, hi, hi_pos, hi_size, flat, bottom_ao)
        if hi_color is not None:
            # tint highlight blob toward hi_color
            ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
            nx = (xs / max(1, w - 1)) * 2.0 - 1.0
            ny = (ys / max(1, h - 1)) * 2.0 - 1.0
            hx, hy = hi_pos
            sx, sy = hi_size
            spec = hi * np.exp(-(((nx - hx) / sx) ** 2 + ((ny - hy) / sy) ** 2) * 1.6)
            hc = np.array(hi_color, dtype=np.float32)
            rgb = rgb * (1 - spec[..., None]) + (hc * (0.55 + 0.45 * np.clip(rgb / 255.0, 0, 1))) * spec[..., None]
            rgb = np.clip(rgb, 0, 255)

        layer = np.zeros((h, w, 4), dtype=np.float32)
        if ow > 0:
            md = dilate_np(m > 0.5, max(1, int(round(ow_s)))).astype(np.float32)
            # soften/AA the outline edge by 1px box blur
            mdi = Image.fromarray((md * 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(0.6))
            md = np.asarray(mdi).astype(np.float32) / 255.0
            layer[..., 0:3] = np.array(ink, dtype=np.float32)
            layer[..., 3] = md * 255.0
            a = m[..., None]
            layer[..., 0:3] = rgb * a + layer[..., 0:3] * (1 - a)
            layer[..., 3] = np.maximum(layer[..., 3], a[..., 0] * 255.0)
        else:
            layer[..., 0:3] = rgb
            layer[..., 3] = m * 255.0
        layer[..., 3] *= alpha
        lay = Image.fromarray(np.clip(layer, 0, 255).astype(np.uint8), "RGBA")
        base = self.img.crop((X0, Y0, X1, Y1))
        comp = Image.alpha_composite(base, lay)
        self.img.paste(comp, (X0, Y0))
        return self

    def paint_flat(self, mask, color, alpha: float = 1.0, blur: float = 0.0):
        """Soft un-outlined fill (shadows, highlights, blush)."""
        return self.paint(mask, color, ow=0, flat=True, alpha=alpha, blur=blur)

    def line(
        self,
        pts: Sequence[tuple[float, float]],
        w: float,
        color=INK,
        ow: float = 0.0,
        eps: float = 0.3,
        alpha: float = 1.0,
        closed: bool = False,
        blur: float = 0.0,
    ) -> "Art":
        """Ink/colour stroke along a polyline with round caps."""
        m = self.mask().stroke(pts, w, closed=closed)
        if eps > 0 and ow <= 0:
            # subtle soft vinyl highlight: draw slightly lighter core at top-left offset
            mh = self.mask()
            off = (-w * 0.18, -w * 0.22)
            mh.stroke([(p[0] + off[0], p[1] + off[1]) for p in pts], max(1.0, w * 0.32), closed=closed)
            mh.intersect(m)
            self.paint(m, color, ow=ow, flat=True, alpha=alpha, blur=blur)
            if eps > 0:
                self.paint(mh, lighten(color, 0.45), ow=0, flat=True, alpha=0.55 * alpha * eps / 0.3, blur=blur)
        else:
            self.paint(m, color, ow=ow, flat=True, alpha=alpha, blur=blur)
        return self

    def dot(self, cx, cy, r, color, alpha: float = 1.0, blur: float = 0.0, ry=None):
        m = self.mask().ell(cx, cy, r, r if ry is None else ry)
        self.paint(m, color, flat=True, alpha=alpha, blur=blur)
        return self

    def finish(self) -> Image.Image:
        """Downsample to final resolution with LANCZOS."""
        if self.ss == 1:
            return self.img
        return self.img.resize((self.w, self.h), Image.LANCZOS)


# ---------------------------------------------------------------------------
# Die-cut keyline (matches build_assets.add_keyline semantics)
# ---------------------------------------------------------------------------
def add_diecut_keyline(
    img: Image.Image,
    cream_px: int = 14,
    ink_outer_px: int = 4,
    ink_inner_px: int = 4,
    cream=CARTONCINO,
    ink=INK,
) -> Image.Image:
    """Wrap RGBA art with [ink outer][Cartoncino border][ink inner keyline][art]."""
    arr = np.asarray(img).astype(np.float32)
    a = arr[..., 3] / 255.0
    h, w = a.shape
    m_art = a > 0.35
    total = cream_px + ink_outer_px + ink_inner_px
    if total <= 0:
        return img
    pad = total + 2
    ph, pw = h + 2 * pad, w + 2 * pad
    art = np.zeros((ph, pw, 4), dtype=np.float32)
    art[pad : pad + h, pad : pad + w] = arr
    a_pad = art[..., 3] / 255.0
    m_art_p = a_pad > 0.35
    out = np.zeros((ph, pw, 4), dtype=np.float32)

    layer = dilate_np(m_art_p, total)
    out[layer, 0:3] = cream
    out[layer, 3] = 255.0
    if ink_outer_px > 0:
        inner = ~dilate_np(~layer, ink_outer_px)
        # erode: pixels whose ink_outer neighbourhood is all inside layer
        er = layer.copy()
        for _ in range(ink_outer_px):
            p = np.pad(er, 1, mode="constant", constant_values=True)
            er = (
                p[1:-1, 1:-1] & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]
                & p[:-2, :-2] & p[:-2, 2:] & p[2:, :-2] & p[2:, 2:]
            )
        ring = layer & ~er
        out[ring, 0:3] = ink
        out[ring, 3] = 255.0
    if ink_inner_px > 0:
        inn = dilate_np(m_art_p, ink_inner_px)
        ring = inn & ~m_art_p
        out[ring, 0:3] = ink
        out[ring, 3] = 255.0
    # composite original art (soft alpha) on top
    aa = a_pad[..., None]
    out[..., 0:3] = art[..., 0:3] * aa + out[..., 0:3] * (1 - aa)
    out[..., 3] = np.maximum(out[..., 3], art[..., 3])
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


def fit_on_canvas(img: Image.Image, w: int, h: int, fill: float = 0.94, thresh: int = 8) -> Image.Image:
    """Trim transparent margin and paste centred at target size."""
    a = np.asarray(img.getchannel("A"))
    ys, xs = np.nonzero(a > thresh)
    if len(xs) == 0:
        return img.resize((w, h), Image.LANCZOS)
    crop = img.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    max_w, max_h = w * fill, h * fill
    sc = min(max_w / crop.width, max_h / crop.height)
    nw, nh = max(1, round(crop.width * sc)), max(1, round(crop.height * sc))
    rs = crop.resize((nw, nh), Image.LANCZOS) if (nw, nh) != crop.size else crop
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    canvas.alpha_composite(rs, ((w - nw) // 2, (h - nh) // 2))
    return canvas


def save_optimised(img: Image.Image, out_path, max_bytes: int) -> tuple[int, str]:
    from pathlib import Path

    out_path = Path(out_path)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, "PNG", optimize=True, compress_level=9)
    size = out_path.stat().st_size
    if size <= max_bytes:
        return size, "rgba"
    for colors in (256, 192):
        q = img.quantize(colors=colors, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG)
        q.save(out_path, "PNG", optimize=True, compress_level=9)
        sz = out_path.stat().st_size
        if sz <= max_bytes:
            return sz, f"palette{colors}"
    # last resort: slight downscale + palette
    for factor in (0.9, 0.8):
        rs = img.resize((round(img.width * factor), round(img.height * factor)), Image.LANCZOS)
        q = rs.quantize(colors=192, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG)
        q.save(out_path, "PNG", optimize=True, compress_level=9)
        sz = out_path.stat().st_size
        if sz <= max_bytes:
            return sz, f"palette192@{rs.width}x{rs.height}"
    return out_path.stat().st_size, "over-budget"


# ---------------------------------------------------------------------------
# Sticker finalisation: die-cut contour on a square canvas
# ---------------------------------------------------------------------------
def finalize_sticker(
    art: Art,
    out_path,
    size: int,
    max_bytes: int,
    cream: int = 14,
    ink_outer: int = 4,
    ink_inner: int = 4,
    margin_frac: float = 0.022,
) -> tuple[int, str]:
    """Add the die-cut contour (Cartoncino + ink keyline) and save."""
    img = art.finish()
    a = np.asarray(img.getchannel("A"))
    ys, xs = np.nonzero(a > 8)
    crop = img.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    border = cream + ink_outer + ink_inner
    margin = max(5, round(size * margin_frac))
    box = size - 2 * (border + margin)
    sc = min(box / crop.width, box / crop.height)
    nw, nh = max(1, round(crop.width * sc)), max(1, round(crop.height * sc))
    rs = crop.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(rs, ((size - nw) // 2, (size - nh) // 2))
    keyed = add_diecut_keyline(canvas, cream_px=cream, ink_outer_px=ink_outer, ink_inner_px=ink_inner)
    # re-centre after growth
    a = np.asarray(keyed.getchannel("A"))
    ys, xs = np.nonzero(a > 8)
    kc = keyed.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    final = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    final.alpha_composite(kc, ((size - kc.width) // 2, (size - kc.height) // 2))
    return save_optimised(final, out_path, max_bytes)

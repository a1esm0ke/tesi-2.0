"""Reproducible asset pipeline for the Album dei Campioni rework.

Subcommands:
  cutout   chroma-key a raw render on #00FF00, despill, optionally add a
           die-cut keyline, normalise to a canvas, optimise PNG.
  preview  compose contact sheets of shipped assets on Carta and Notte.

Usage examples (run from tesi/tesi_fitness):
  python tool/assets/build_assets.py cutout --raw docs/rework/assets/raw/figurina_lean_idle_raw.png \
      --out assets/images/avatars/avatar_lean.png --width 1024 --height 1280 \
      --max-h 1190 --max-w 880 --keyline 10 --ink-outline 4 --max-bytes 350000
  python tool/assets/build_assets.py cutout --raw ... --out assets/images/exercises/pushup.png \
      --width 512 --height 512 --sticker --max-bytes 50000
  python tool/assets/build_assets.py preview

Requires: Pillow, numpy.
"""
from __future__ import annotations

import argparse
import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

# Palette (DESIGN.md)
CARTA = (0xF3, 0xEA, 0xD8)
CARTA_SCURA = (0xE7, 0xD9, 0xBF)
CARTONCINO = (0xFB, 0xF5, 0xE9)
INCHIOSTRO = (0x15, 0x22, 0x38)
INCHIOSTRO_MORBIDO = (0x44, 0x53, 0x6B)
NOTTE = (0x0E, 0x18, 0x28)
AZZURRO = (0x1D, 0x4F, 0xBF)
ROSSO = (0xC9, 0x34, 0x2A)
OCRA = (0xE2, 0xA7, 0x2E)
VERDE = (0x24, 0x74, 0x5A)
KEY = np.array([0.0, 255.0, 0.0])


# ----------------------------------------------------------------------------
# Chroma key
# ----------------------------------------------------------------------------
def _border_components(mask: np.ndarray) -> np.ndarray:
    """Return mask of True pixels that are 4-connected to the image border."""
    h, w = mask.shape
    out = np.zeros_like(mask, dtype=bool)
    dq: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if mask[y, x] and not out[y, x]:
                out[y, x] = True
                dq.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if mask[y, x] and not out[y, x]:
                out[y, x] = True
                dq.append((y, x))
    while dq:
        y, x = dq.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not out[ny, nx]:
                out[ny, nx] = True
                dq.append((ny, nx))
    return out


def _dilate(mask: np.ndarray, radius: int) -> np.ndarray:
    """Chebyshev dilation using cumulative shifts (fast enough for our sizes)."""
    if radius <= 0:
        return mask
    out = mask.copy()
    for _ in range(radius):
        p = np.pad(out, 1, mode="constant", constant_values=False)
        out = (
            p[1:-1, 1:-1]
            | p[:-2, 1:-1]
            | p[2:, 1:-1]
            | p[1:-1, :-2]
            | p[1:-1, 2:]
            | p[:-2, :-2]
            | p[:-2, 2:]
            | p[2:, :-2]
            | p[2:, 2:]
        )
    return out


def _erode(mask: np.ndarray, radius: int) -> np.ndarray:
    return ~_dilate(~mask, radius)


def _label_components(mask: np.ndarray):
    """4-connected component labels. Returns (labels int array, sizes dict)."""
    h, w = mask.shape
    labels = np.zeros((h, w), dtype=np.int32)
    sizes: dict[int, int] = {}
    cur = 0
    ys, xs = np.nonzero(mask)
    for y0, x0 in zip(ys.tolist(), xs.tolist()):
        if labels[y0, x0]:
            continue
        cur += 1
        labels[y0, x0] = cur
        dq = deque([(y0, x0)])
        n = 0
        while dq:
            y, x = dq.popleft()
            n += 1
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not labels[ny, nx]:
                    labels[ny, nx] = cur
                    dq.append((ny, nx))
        sizes[cur] = n
    return labels, sizes


def key_green(raw: Image.Image) -> Image.Image:
    """Cut the subject out of a flat #00FF00 background into RGBA."""
    if raw.mode in ("RGBA", "LA", "P"):
        rgba = raw.convert("RGBA")
        bg = Image.new("RGBA", rgba.size, (0, 255, 0, 255))
        raw = Image.alpha_composite(bg, rgba).convert("RGB")
    else:
        raw = raw.convert("RGB")
    arr = np.asarray(raw).astype(np.float32)
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    mx = np.maximum(r, b)
    excess = g - mx  # 255 for pure key, <=0 for non-green subject colours

    # 1) hard green candidate: strongly key-coloured pixels.
    cand = (g > 140) & (excess > 70) & (r < 160) & (b < 160)
    # 2) background = candidate regions 4-connected to the border.
    bg = _border_components(cand)
    # also drop fully saturated green anywhere (stray islands between legs etc.
    # are usually connected; isolated saturated key specks are artifacts).
    star = (g > 235) & (excess > 170) & (r < 40) & (b < 40)
    labels, sizes = _label_components(star & ~bg)
    if sizes:
        biggest_bg = int(bg.sum()) or 1
        for lab, n in sizes.items():
            if n < biggest_bg * 0.5:
                bg |= labels == lab

    # 3) soft matte band around the background (2-3 px) to remove halos.
    band_outer = _dilate(bg, 3) & ~bg
    band_inner = _erode(bg, 1) & bg
    alpha = np.ones(g.shape, dtype=np.float32)
    alpha[bg] = 0.0
    # edge band: alpha from how green the pixel still is
    soft = np.clip(1.0 - (excess - 18.0) / 120.0, 0.0, 1.0)
    alpha = np.where(band_outer, np.minimum(alpha, soft), alpha)
    alpha = np.where(band_inner, 0.0, alpha)

    # 4) despill: remove green cast on edge band and remaining green spill.
    spill = band_outer | band_inner
    g_desp = np.minimum(g, mx + 6.0)
    g_out = np.where(spill & (g > mx + 6.0), g_desp, g)
    # gentle global despill for saturated key-ish contamination
    g_out = np.where((excess > 45) & (g > 120), np.minimum(g_out, mx + 25.0), g_out)
    rgb = np.stack([r, g_out, b], axis=-1)

    rgba = np.dstack([rgb, alpha * 255.0]).clip(0, 255).astype(np.uint8)

    # 5) remove tiny floating specks (area < 0.04% of frame) in the alpha mask.
    solid = rgba[..., 3] > 24
    labels, sizes = _label_components(solid)
    min_area = max(40, int(solid.size * 0.0004))
    if sizes:
        keep = np.zeros(len(sizes) + 1, dtype=bool)
        for lab, n in sizes.items():
            keep[lab] = n >= min_area
        # always keep the largest component
        keep[max(sizes, key=sizes.get)] = True
        drop = ~keep[labels]
        rgba[drop, 3] = 0

    # 6) alpha edge cleanup: light 3x3 blur on alpha only in non-solid zones.
    out = Image.fromarray(rgba, "RGBA")
    return out


# ----------------------------------------------------------------------------
# Die-cut keyline
# ----------------------------------------------------------------------------
def add_keyline(
    rgba: Image.Image,
    cream_px: int = 0,
    ink_outer_px: int = 0,
    ink_inner_px: int = 0,
    cream=CARTONCINO,
    ink=INCHIOSTRO,
) -> Image.Image:
    """Wrap the cut-out alpha with: [ink outer][Cartoncino][ink inner][art]."""
    arr = np.asarray(rgba).astype(np.float32)
    a = arr[..., 3] / 255.0
    h, w = a.shape
    solid = a > 0.35
    # start from any keyline metrics
    total = cream_px + ink_outer_px + ink_inner_px
    if total <= 0:
        return rgba
    pad = total + 2
    # work on padded canvas
    pw, ph = w + 2 * pad, h + 2 * pad
    art = np.zeros((ph, pw, 4), dtype=np.float32)
    art[pad : pad + h, pad : pad + w] = arr
    a_pad = art[..., 3] / 255.0
    m_art = a_pad > 0.35

    out = np.zeros((ph, pw, 4), dtype=np.float32)
    if cream_px > 0:
        m_cream = _dilate(m_art, cream_px + ink_inner_px + ink_outer_px)
        out[m_cream, :3] = cream
        out[m_cream, 3] = 255.0
        m_outer = m_cream
    else:
        m_outer = m_art
    if ink_outer_px > 0:
        layer = _dilate(m_art, cream_px + ink_inner_px + ink_outer_px)
        inner = _erode(layer, ink_outer_px)
        ring = layer & ~inner
        out[ring, :3] = ink
        out[ring, 3] = 255.0
        m_outer = layer
    if ink_inner_px > 0:
        layer = _dilate(m_art, ink_inner_px)
        ring = layer & ~m_art
        out[ring, :3] = ink
        out[ring, 3] = 255.0
    # composite original art (with its soft alpha) on top
    aa = a_pad[..., None]
    out[..., :3] = art[..., :3] * aa + out[..., :3] * (1 - aa)
    out[..., 3] = np.maximum(out[..., 3], art[..., 3])
    res = Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA")
    return res


def bbox_of_alpha(img: Image.Image, thresh: int = 24) -> tuple[int, int, int, int]:
    a = np.asarray(img.getchannel("A"))
    ys, xs = np.nonzero(a > thresh)
    if len(xs) == 0:
        raise ValueError("empty alpha")
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def place_on_canvas(
    img: Image.Image,
    width: int,
    height: int,
    max_w: int,
    max_h: int,
    baseline_y: int | None = None,
    center_y: bool = False,
) -> Image.Image:
    """Scale img to fit (max_w, max_h), center horizontally, align feet/center."""
    x0, y0, x1, y1 = bbox_of_alpha(img)
    crop = img.crop((x0, y0, x1, y1))
    cw, ch = crop.size
    scale = min(max_w / cw, max_h / ch)
    nw, nh = max(1, round(cw * scale)), max(1, round(ch * scale))
    resized = crop.resize((nw, nh), Image.LANCZOS)
    canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    px = (width - nw) // 2
    if center_y:
        py = (height - nh) // 2
    else:
        by = baseline_y if baseline_y is not None else height
        py = by - nh
    canvas.alpha_composite(resized, (px, py))
    return canvas


def save_png(img: Image.Image, out_path: Path, max_bytes: int) -> tuple[int, str]:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, "PNG", optimize=True, compress_level=9)
    size = out_path.stat().st_size
    if size <= max_bytes:
        return size, "rgba"
    # Try 256-colour RGBA palette (FASTOCTREE keeps alpha palette).
    q = img.quantize(colors=256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG)
    q.save(out_path, "PNG", optimize=True, compress_level=9)
    size_q = out_path.stat().st_size
    if size_q <= max_bytes:
        return size_q, "palette256"
    # Try progressively smaller scales until it fits (keep aspect, never below 75%).
    base = img
    for factor in (0.92, 0.85, 0.78):
        w = round(base.width * factor)
        h = round(base.height * factor)
        rs = base.resize((w, h), Image.LANCZOS)
        q = rs.quantize(colors=192, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG)
        q.save(out_path, "PNG", optimize=True, compress_level=9)
        sz = out_path.stat().st_size
        if sz <= max_bytes:
            return sz, f"palette192@{w}x{h}"
    return out_path.stat().st_size, "over-budget"


# ----------------------------------------------------------------------------
# CLI
# ----------------------------------------------------------------------------
def cmd_cutout(args: argparse.Namespace) -> None:
    raw_path = Path(args.raw)
    out_path = Path(args.out)
    raw = Image.open(raw_path)
    keyed = key_green(raw)
    W, H = args.width, args.height

    if args.sticker:
        # Sticker pipeline: trim art, leave room for the keyline inside canvas.
        total_border = args.cream + args.ink_outer + max(args.ink_inner, 0)
        max_side = int(round(min(W, H) * args.fill)) - 2 * total_border
        x0, y0, x1, y1 = bbox_of_alpha(keyed)
        crop = keyed.crop((x0, y0, x1, y1))
        scale = min(max_side / crop.width, max_side / crop.height)
        nw, nh = max(1, round(crop.width * scale)), max(1, round(crop.height * scale))
        resized = crop.resize((nw, nh), Image.LANCZOS)
        canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        canvas.alpha_composite(resized, ((W - nw) // 2, (H - nh) // 2))
        if args.keyline:
            canvas = add_keyline(canvas, args.cream, args.ink_outer, args.ink_inner)
            # trim/recenter with padding of args.pad px
            x0, y0, x1, y1 = bbox_of_alpha(canvas)
            crop = canvas.crop((x0, y0, x1, y1))
            canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            canvas.alpha_composite(crop, ((W - crop.width) // 2, (H - crop.height) // 2))
        out_img = canvas
    else:
        # Figurine pipeline: keyline is added AFTER normalisation so the
        # keyline thickness stays constant and the silhouette fits the frame.
        work = keyed
        if args.keyline:
            work = add_keyline(work, args.cream, args.ink_outer, args.ink_inner)
            work = work.crop(bbox_of_alpha(work, 4))
        out_img = place_on_canvas(
            work,
            W,
            H,
            max_w=args.max_w,
            max_h=args.max_h,
            baseline_y=args.baseline,
            center_y=args.center_y,
        )

    size, mode = save_png(out_img, out_path, args.max_bytes)
    print(f"{out_path}: {size} bytes ({mode})")


def _load_font(size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for name in ("Archivo-SemiBold.ttf", "Archivo-Bold.ttf", "Archivo-Medium.ttf"):
        p = Path("assets/fonts") / name
        if p.exists():
            try:
                return ImageFont.truetype(str(p), size)
            except OSError:
                pass
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


def _sheet(
    items: list[tuple[str, Image.Image]],
    cols: int,
    cell_w: int,
    cell_h: int,
    bg: tuple[int, int, int],
    fg: tuple[int, int, int],
    out_path: Path,
    title: str,
    small_cells: bool = False,
) -> None:
    pad = 16
    label_h = 30
    rows = (len(items) + cols - 1) // cols
    W = pad + cols * (cell_w + pad)
    H = 60 + pad + rows * (cell_h + label_h + pad)
    sheet = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(sheet)
    f_title = _load_font(26)
    f_label = _load_font(14)
    d.text((pad, 14), title, fill=fg, font=f_title)
    for i, (name, img) in enumerate(items):
        cx = pad + (i % cols) * (cell_w + pad)
        cy = 60 + pad + (i // cols) * (cell_h + label_h + pad)
        d.rectangle([cx, cy, cx + cell_w, cy + cell_h], outline=fg, width=1)
        im = img.copy()
        im.thumbnail((cell_w - 16, cell_h - 16), Image.LANCZOS)
        sheet.paste(im, (cx + (cell_w - im.width) // 2, cy + (cell_h - im.height) // 2), im)
        d.text((cx + 2, cy + cell_h + 6), name, fill=fg, font=f_label)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path, "PNG", optimize=True)
    print(f"preview {out_path} {sheet.size}")


def cmd_preview(args: argparse.Namespace) -> None:
    root = Path(".")
    img_dir = root / "assets/images"
    out_dir = root / "docs/rework/assets/preview"
    fig_names = [
        ("avatar_lean", "avatars/avatar_lean.png"),
        ("avatar_normal", "avatars/avatar_normal.png"),
        ("avatar_heavy", "avatars/avatar_heavy.png"),
        ("figurina_lean_celebrate", "avatars/figurina_lean_celebrate.png"),
        ("figurina_normal_celebrate", "avatars/figurina_normal_celebrate.png"),
        ("figurina_heavy_celebrate", "avatars/figurina_heavy_celebrate.png"),
    ]
    ex_names = [
        "pushup", "squat", "plank", "burpee", "mountain_climber",
        "jumping_jacks", "lunges", "situp", "dips", "wall_sit",
    ]
    food_names = [f"good_food{i}" for i in range(1, 6)] + [f"bad_food{i}" for i in range(1, 6)]
    cat = [("cart", "cart.png")]

    def load(rel: str) -> Image.Image | None:
        p = img_dir / rel
        if not p.exists():
            return None
        return Image.open(p).convert("RGBA")

    figs = [(n, load(rel)) for n, rel in fig_names]
    figs = [(n, im) for n, im in figs if im is not None]
    exs = [(n, load(f"exercises/{n}.png")) for n in ex_names]
    exs = [(n, im) for n, im in exs if im is not None]
    foods = [(n, load(f"exercises/{n}.png")) for n in food_names]
    foods = [(n, im) for n, im in foods if im is not None]
    cats = [(n, load(rel)) for n, rel in cat]
    cats = [(n, im) for n, im in cats if im is not None]

    for bg_name, bg, fg in (("carta", CARTA, INCHIOSTRO), ("notte", NOTTE, CARTA)):
        if figs:
            _sheet(figs, 3, 300, 375, bg, fg, out_dir / f"contact-sheet-figurines-{bg_name}.png",
                   f"Figurine renders on {bg_name}")
        if exs:
            _sheet(exs, 5, 190, 190, bg, fg, out_dir / f"contact-sheet-exercises-{bg_name}.png",
                   f"Exercise stickers on {bg_name}")
        if foods:
            _sheet(foods, 5, 150, 150, bg, fg, out_dir / f"contact-sheet-foods-{bg_name}.png",
                   f"Food stickers on {bg_name}")
        if cats:
            _sheet(cats, 1, 256, 256, bg, fg, out_dir / f"contact-sheet-cart-{bg_name}.png",
                   f"Cart catcher on {bg_name}")

    # Combined "everything" sheet on Carta for quick viewing (no labels overlap).
    all_items = figs + exs + foods + cats
    if all_items:
        _sheet(all_items, 6, 170, 200, CARTA, INCHIOSTRO, out_dir / "contact-sheet-all-carta.png",
               "All assets on Carta")

    # Small-scale readability check: render stickers at 56dp @3x xxhdpi = 168px and 56px logical.
    if exs:
        small = []
        for n, im in exs + foods + cats:
            px = 168 if n not in [f for f, _ in foods] else 120
            sm = im.resize((px, px), Image.LANCZOS)
            small.append((n, sm))
        # build custom sheet with fixed 56dp-ish cells on Carta and Notte
        for bg_name, bg, fg in (("carta", CARTA, INCHIOSTRO), ("notte", NOTTE, CARTA)):
            cell = 128
            cols = 6
            rows = (len(small) + cols - 1) // cols
            W = 16 + cols * (cell + 12)
            H = 50 + rows * (cell + 26)
            sh = Image.new("RGB", (W, H), bg)
            dr = ImageDraw.Draw(sh)
            dr.text((16, 12), f"56dp readability (carta={bg_name})", fill=fg, font=_load_font(18))
            for i, (n, _) in enumerate(small):
                rel = f"cart.png" if n == "cart" else f"exercises/{n}.png"
                im = Image.open(img_dir / rel).convert("RGBA")
                px = 56 * 3 if bg_name == "carta" else 56 * 3
                # 56dp at ~2.75x density = 154px -> representative small size
                dim = 112
                im = im.resize((dim, dim), Image.LANCZOS)
                cx = 16 + (i % cols) * (cell + 12)
                cy = 50 + (i // cols) * (cell + 26)
                sh.paste(im, (cx + (cell - dim) // 2, cy + (cell - dim) // 2), im)
                dr.text((cx + 2, cy + cell + 2), n, fill=fg, font=_load_font(11))
            sh.save(out_dir / f"readability-112px-{bg_name}.png", "PNG", optimize=True)
            print(f"preview readability-112px-{bg_name}.png {sh.size}")


def main(argv: list[str]) -> None:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)

    c = sub.add_parser("cutout")
    c.add_argument("--raw", required=True)
    c.add_argument("--out", required=True)
    c.add_argument("--width", type=int, required=True)
    c.add_argument("--height", type=int, required=True)
    c.add_argument("--max-w", type=int, default=900)
    c.add_argument("--max-h", type=int, default=1180)
    c.add_argument("--baseline", type=int, default=None)
    c.add_argument("--center-y", action="store_true")
    c.add_argument("--fill", type=float, default=0.9, help="sticker art fill fraction of canvas")
    c.add_argument("--sticker", action="store_true")
    c.add_argument("--keyline", action="store_true")
    c.add_argument("--cream", type=int, default=12)
    c.add_argument("--ink-outer", type=int, default=4)
    c.add_argument("--ink-inner", type=int, default=4)
    c.add_argument("--max-bytes", type=int, default=350000)
    c.set_defaults(func=cmd_cutout)

    p = sub.add_parser("preview")
    p.set_defaults(func=cmd_preview)

    args = ap.parse_args(argv)
    args.func(args)


if __name__ == "__main__":
    main(sys.argv[1:])

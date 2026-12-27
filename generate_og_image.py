"""Generate og-image.png (1200x630) for Lean11 social previews.

Cross-platform: prefers system serif/sans/mono fonts on Linux, macOS, and Windows.
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

WIDTH, HEIGHT = 1200, 630

INK = (0x0A, 0x1D, 0x2E)
WASH = (0x40, 0x78, 0xAA)
PAPER = (0xEF, 0xED, 0xE6)
TEXT = (0x16, 0x22, 0x2D)
MUTED = (0x4C, 0x5A, 0x66)
RULE = (0xBD, 0xB7, 0xA7)
RULE_SOFT = (0xD3, 0xCE, 0xC1)
STAMP = (0xB3, 0x26, 0x1E)
ON_INK = (0xED, 0xEA, 0xE1)
ON_INK_MUTED = (0xAE, 0xBE, 0xCC)
ON_INK_BODY = (0xC9, 0xD5, 0xDF)
MINT = (0x7F, 0xD1, 0xA8)

FONT_CANDIDATES = {
    "serif_bold": [
        "/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",
        "/System/Library/Fonts/Supplemental/Georgia Bold.ttf",
        "C:/Windows/Fonts/georgiab.ttf",
    ],
    "sans": [
        "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "C:/Windows/Fonts/segoeui.ttf",
    ],
    "sans_bold": [
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "C:/Windows/Fonts/segoeuib.ttf",
    ],
    "mono": [
        "/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/System/Library/Fonts/Supplemental/Courier New.ttf",
        "C:/Windows/Fonts/cour.ttf",
    ],
    "mono_bold": [
        "/usr/share/fonts/truetype/liberation/LiberationMono-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
        "/System/Library/Fonts/Supplemental/Courier New Bold.ttf",
        "C:/Windows/Fonts/courbd.ttf",
    ],
}


def load_font(kind: str, size: int) -> ImageFont.ImageFont:
    for path in FONT_CANDIDATES[kind]:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default(size=size)


def make_background() -> Image.Image:
    # Build radial wash at 1/10 scale and upscale smoothly (much faster than putpixel)
    sw, sh = 120, 63
    small = Image.new("RGB", (sw, sh), INK)
    px = small.load()
    cx, cy = sw * 0.12, -sh * 0.08
    max_d = math.hypot(sw, sh) * 0.68
    for y in range(sh):
        for x in range(sw):
            d = math.hypot(x - cx, y - cy)
            if d < max_d:
                t = (1.0 - d / max_d) ** 1.4
                a = 0.28 * t
                px[x, y] = (
                    int(INK[0] + (WASH[0] - INK[0]) * a),
                    int(INK[1] + (WASH[1] - INK[1]) * a),
                    int(INK[2] + (WASH[2] - INK[2]) * a),
                )
    return small.resize((WIDTH, HEIGHT), Image.Resampling.BICUBIC)


def draw_spaced(draw: ImageDraw.ImageDraw, xy, text, font, fill, tracking=1.0, anchor="la"):
    """Draw text with simple horizontal letter-spacing."""
    if not text:
        return
    widths = [draw.textlength(ch, font=font) for ch in text]
    total_w = sum(widths) + tracking * (len(text) - 1)
    x, y = xy
    if anchor.startswith("r"):
        x -= total_w
    elif anchor.startswith("m"):
        x -= total_w / 2
    cur_x = x
    for ch, w in zip(text, widths):
        draw.text((cur_x, y), ch, font=font, fill=fill, anchor="l" + anchor[1])
        cur_x += w + tracking


def build() -> Image.Image:
    img = make_background().convert("RGBA")
    draw = ImageDraw.Draw(img)

    f_h1 = load_font("serif_bold", 60)
    f_lede = load_font("sans", 22)
    f_mono_sm = load_font("mono", 13)
    f_mono_xs = load_font("mono", 11)
    f_mono_b = load_font("mono_bold", 12)
    f_sheet_title = load_font("serif_bold", 28)
    f_item = load_font("sans_bold", 16)
    f_stamp = load_font("mono_bold", 16)
    f_stamp_sm = load_font("mono", 10)

    # Left column: headline & meta
    lx = 72
    draw_spaced(draw, (lx, 134), "LEAN11 · FORM 11-02", f_mono_sm, ON_INK_MUTED, tracking=2.0, anchor="lm")
    draw.text((lx, 162), "Every change,", font=f_h1, fill=ON_INK)
    draw.text((lx, 232), "on the record.", font=f_h1, fill=ON_INK)
    draw.text((lx, 326), "A free Windows 11 tune-up you can", font=f_lede, fill=ON_INK_BODY)
    draw.text((lx, 356), "read before you run it — with undo.", font=f_lede, fill=ON_INK_BODY)

    draw.line([(lx, 424), (534, 424)], fill=(*ON_INK, 72), width=1)
    draw_spaced(draw, (lx, 452), "WINDOWS 11 · 22000+", f_mono_sm, ON_INK_MUTED, tracking=1.4, anchor="lm")
    draw_spaced(draw, (308, 452), "FREE · PERSONAL", f_mono_sm, ON_INK_MUTED, tracking=1.4, anchor="lm")
    draw_spaced(draw, (lx, 484), "PREVIEW FIRST · ROLLBACK INCLUDED", f_mono_sm, MINT, tracking=1.3, anchor="lm")

    # Right column: Service Order sheet with soft shadow
    sx, sy, sw, sh = 604, 58, 520, 514
    shadow = Image.new("RGBA", (WIDTH, HEIGHT), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rectangle([sx, sy + 16, sx + sw, sy + sh + 16], fill=(0, 0, 0, 145))
    shadow = shadow.filter(ImageFilter.GaussianBlur(18))
    img = Image.alpha_composite(img, shadow)

    sheet = Image.new("RGBA", (sw, sh), (*PAPER, 255))
    sd = ImageDraw.Draw(sheet)

    # Perforated edges
    for x in range(7, sw, 14):
        sd.ellipse([x - 5, -5, x + 5, 5], fill=(*INK, 255))
        sd.ellipse([x - 5, sh - 5, x + 5, sh + 5], fill=(*INK, 255))

    # Sheet header
    sd.text((34, 30), "Service order", font=f_sheet_title, fill=TEXT)
    draw_spaced(sd, (34, 76), "NO. 11-0001 · SHEET 1 OF 1", f_mono_xs, MUTED, tracking=1.2, anchor="lm")
    sd.line([(34, 96), (486, 96)], fill=TEXT, width=2)

    # Meta row
    draw_spaced(sd, (34, 118), "WINDOWS 11 · BALANCED", f_mono_xs, MUTED, tracking=1.1, anchor="lm")
    draw_spaced(sd, (486, 118), "PREVIEW ONLY", f_mono_xs, MUTED, tracking=1.1, anchor="rm")
    sd.line([(34, 136), (486, 136)], fill=RULE, width=1)

    # Services group
    draw_spaced(sd, (34, 162), "SERVICES", f_mono_xs, MUTED, tracking=1.6, anchor="lm")
    sd.line([(114, 162), (486, 162)], fill=RULE_SOFT, width=1)
    services = [
        "Diagnostics Tracking",
        "Maps Broker",
        "Xbox services (4)",
        "Push To Install",
    ]
    for i, name in enumerate(services):
        iy = 188 + i * 32
        sd.rectangle([34, iy - 6, 47, iy + 7], outline=MUTED, width=2)
        sd.text((58, iy), name, font=f_item, fill=TEXT, anchor="lm")
        draw_spaced(sd, (486, iy), "OFF", f_mono_b, STAMP, tracking=1.0, anchor="rm")

    # Bundled apps group
    draw_spaced(sd, (34, 326), "BUNDLED APPS", f_mono_xs, MUTED, tracking=1.6, anchor="lm")
    sd.line([(152, 326), (486, 326)], fill=RULE_SOFT, width=1)
    apps = [
        "Bing News",
        "Clipchamp",
        "Solitaire Collection",
        "Office Hub",
    ]
    for i, name in enumerate(apps):
        iy = 352 + i * 32
        sd.rectangle([34, iy - 6, 47, iy + 7], outline=MUTED, width=2)
        sd.text((58, iy), name, font=f_item, fill=TEXT, anchor="lm")
        draw_spaced(sd, (486, iy), "REMOVE", f_mono_b, STAMP, tracking=1.0, anchor="rm")

    # Sheet footer
    sd.line([(34, 470), (486, 470)], fill=TEXT, width=2)
    draw_spaced(sd, (34, 490), "FULL LIST IN PREVIEW.CMD", f_mono_xs, MUTED, tracking=0.8, anchor="lm")
    draw_spaced(sd, (486, 490), "L11-BAL-0001", f_mono_xs, MUTED, tracking=0.8, anchor="rm")

    # Stamp overlay
    stamp_w, stamp_h = 184, 62
    stamp_img = Image.new("RGBA", (stamp_w, stamp_h), (0, 0, 0, 0))
    st = ImageDraw.Draw(stamp_img)
    st.rectangle([2, 2, stamp_w - 3, stamp_h - 3], fill=(*PAPER, 232), outline=(*STAMP, 230), width=3)
    draw_spaced(st, (stamp_w / 2, 22), "NOT APPLIED", f_stamp, (*STAMP, 235), tracking=1.6, anchor="mm")
    st.line([(18, 35), (stamp_w - 18, 35)], fill=(*STAMP, 220), width=1)
    draw_spaced(st, (stamp_w / 2, 48), "NOTHING CHANGED", f_stamp_sm, (*STAMP, 230), tracking=1.1, anchor="mm")
    stamp_rot = stamp_img.rotate(7, expand=True, resample=Image.Resampling.BICUBIC)
    sheet.alpha_composite(stamp_rot, (404 - stamp_rot.width // 2, 54 - stamp_rot.height // 2))

    img.alpha_composite(sheet, (sx, sy))
    return img.convert("RGB")


if __name__ == "__main__":
    out = build()
    out.save("og-image.png", optimize=True)
    print(f"PNG created successfully: og-image.png ({out.size[0]}x{out.size[1]})")
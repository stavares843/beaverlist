# Draws the README animation. Usage: python3 scripts/make_readme_gif.py Cases/inputs.json docs/beaverlist.gif
"""Draws an animated GIF of the Beaverlist main screen from the app's real data and layout."""
import json, sys
from PIL import Image, ImageDraw, ImageFont

CASES = json.load(open(sys.argv[1]))
OUT = sys.argv[2]
S = 2                      # draw at 2x, downscale at the end
W, H = 390, 640
BG = (242, 242, 247)
ACCENT = (137, 37, 62)     # #89253e
G1, G2 = (58, 97, 134), (137, 37, 62)
GROUPS = ["Characters", "Formats", "Languages", "Numbers and length", "Security"]

def font(size, weight="Regular"):
    f = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", size * S)
    f.set_variation_by_name(weight)
    return f

MONO = ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", 15 * S)
FALLBACK = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", 15 * S)
from fontTools.ttLib import TTCollection
MONO_CMAP = set(TTCollection("/System/Library/Fonts/Menlo.ttc").fonts[0].getBestCmap())

def mono_text(d, xy, text, fill):
    """Draws text in Menlo, falling back to SF for characters Menlo doesn't have."""
    x, y = xy
    for ch in text:
        f = MONO if ord(ch) in MONO_CMAP else FALLBACK
        d.text((x, y), ch, font=f, fill=fill)
        x += d.textlength(ch, font=f)
F_TITLE, F_ROW, F_CHIP = font(34, "Bold"), font(15, "Semibold"), font(13, "Medium")
F_SEARCH, F_HEAD, F_TOAST = font(17), font(13), font(15, "Semibold")

def gradient(w, h):
    g = Image.new("RGB", (w, h))
    px = g.load()
    for y in range(h):
        for x in range(w):
            t = (x / max(w - 1, 1) + y / max(h - 1, 1)) / 2
            px[x, y] = tuple(int(G1[i] + (G2[i] - G1[i]) * t) for i in range(3))
    return g

GRAD_CACHE = {}
def pill(img, box, radius):
    x0, y0, x1, y1 = [int(v) for v in box]
    key = (x1 - x0, y1 - y0)
    if key not in GRAD_CACHE:
        GRAD_CACHE[key] = gradient(*key)
    mask = Image.new("L", key, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, key[0] - 1, key[1] - 1), radius, fill=255)
    img.paste(GRAD_CACHE[key], (x0, y0), mask)

def visible(v):
    out = ""
    for ch in v:
        c = ord(ch)
        if c == 9: out += "⇥"
        elif c == 10: out += "↵"
        elif c < 32 or c == 0x7F or 0x200B <= c <= 0x200F or 0x202A <= c <= 0x202E or 0x2066 <= c <= 0x2069 or c in (0xFEFF, 0xAD):
            out += "[U+%04X]" % c
        else: out += ch
    return out

def rows_for(group, query):
    items = [c for c in CASES if (group is None or c["group"] == group)]
    if query:
        q = query.lower()
        items = [c for c in items if q in c["title"].lower() or q in c["value"].lower() or q in c["group"].lower()]
    return items

def draw_screen(group, query, chip_scroll=0.0, caret=False, toast=None, toast_t=0.0, tap=None):
    img = Image.new("RGB", (W * S, H * S), BG)
    d = ImageDraw.Draw(img)
    # palette button
    cx, cy = (W - 27) * S, 70 * S
    d.ellipse((cx - 10 * S, cy - 10 * S, cx + 10 * S, cy + 10 * S), outline=ACCENT, width=2 * S)
    for ox, oy in ((-4, -2), (0, -5), (4, -2)):
        d.ellipse((cx + (ox - 1.5) * S, cy + (oy - 1.5) * S, cx + (ox + 1.5) * S, cy + (oy + 1.5) * S), fill=ACCENT)
    d.text((16 * S, 88 * S), "Beaverlist", font=F_TITLE, fill=(0, 0, 0))
    # search field
    d.rounded_rectangle((16 * S, 138 * S, (W - 16) * S, 174 * S), 10 * S, fill=(227, 227, 232))
    d.ellipse((26 * S, 149 * S, 37 * S, 160 * S), outline=(138, 138, 142), width=int(2.2 * S))
    d.line((35 * S, 158 * S, 40 * S, 163 * S), fill=(138, 138, 142), width=int(2.2 * S))
    if query or caret:
        d.text((48 * S, 146 * S), query, font=F_SEARCH, fill=(0, 0, 0))
        if caret:
            tw = d.textlength(query, font=F_SEARCH)
            d.rectangle((48 * S + tw + 2 * S, 145 * S, 48 * S + tw + 4 * S, 167 * S), fill=ACCENT)
    else:
        d.text((48 * S, 146 * S), "Search %d inputs" % len(CASES), font=F_SEARCH, fill=(138, 138, 142))
    # chips
    x = 16 * S - chip_scroll * S
    for name in ["All"] + GROUPS:
        selected = (name == "All" and group is None) or name == group
        tw = d.textlength(name, font=F_CHIP)
        w = tw + 24 * S
        d.rounded_rectangle((x, 186 * S, x + w, 216 * S), 15 * S, fill=ACCENT if selected else (255, 255, 255))
        d.text((x + 12 * S, 193 * S), name, font=F_CHIP, fill=(255, 255, 255) if selected else (0, 0, 0))
        x += w + 8 * S
    # list
    y = 236 * S
    items = rows_for(group, query)
    for g in GROUPS:
        sect = [c for c in items if c["group"] == g]
        if not sect: continue
        if y > H * S: break
        d.text((32 * S, y), g.upper(), font=F_HEAD, fill=(109, 109, 114))
        y += 24 * S
        top = y
        heights = []
        for c in sect:
            heights.append(76 * S)
        d.rounded_rectangle((16 * S, top, (W - 16) * S, top + sum(heights)), 10 * S, fill=(255, 255, 255))
        for i, c in enumerate(sect):
            if y > H * S: break
            d.text((32 * S, y + 10 * S), c["title"], font=F_ROW, fill=(0, 0, 0))
            pill(img, (32 * S, y + 34 * S, (W - 32) * S, y + 66 * S), 10 * S)
            text = visible(c["value"])
            while d.textlength(text, font=MONO) > (W - 84) * S:
                text = text[:-2] + "…"
            mono_text(d, (42 * S, y + 41 * S), text, (255, 255, 255))
            if i < len(sect) - 1:
                d.line((32 * S, y + heights[i], (W - 16) * S, y + heights[i]), fill=(209, 209, 214), width=1)
            y += heights[i]
        y += 22 * S
    # tap indicator
    if tap:
        tx, ty, r, a = tap
        overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
        ImageDraw.Draw(overlay).ellipse(((tx - r) * S, (ty - r) * S, (tx + r) * S, (ty + r) * S), fill=(0, 0, 0, int(70 * a)))
        img = Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")
        d = ImageDraw.Draw(img)
    # toast
    if toast:
        text = "Copied: " + toast
        tw = d.textlength(text, font=F_TOAST)
        w, h = tw + 32 * S, 40 * S
        yb = (H - 42) * S + (1 - toast_t) * 80 * S
        x0 = (W * S - w) / 2
        pill(img, (x0, yb - h, x0 + w, yb), 20 * S)
        ImageDraw.Draw(img).text((x0 + 16 * S, yb - h + 9 * S), text, font=F_TOAST, fill=(255, 255, 255))
    return img.resize((W, H), Image.LANCZOS)

frames, durations = [], []
def add(img, ms):
    frames.append(img); durations.append(ms)

ease = lambda t: t * t * (3 - 2 * t)
# 1. list
add(draw_screen(None, ""), 1400)
# 2. scroll chips, tap Security
for i in range(1, 9):
    add(draw_screen(None, "", chip_scroll=ease(i / 8) * 205), 50)
sec_x = 336
for i in range(4):
    add(draw_screen(None, "", chip_scroll=205, tap=(sec_x, 201, 10 + i * 5, 1 - i / 4)), 60)
add(draw_screen("Security", "", chip_scroll=205), 1000)
# 3. tap SQL injection, toast
for i in range(4):
    add(draw_screen("Security", "", chip_scroll=205, tap=(195, 300, 12 + i * 8, 1 - i / 4)), 60)
for i in range(1, 7):
    add(draw_screen("Security", "", chip_scroll=205, toast="SQL injection", toast_t=ease(i / 6)), 40)
add(draw_screen("Security", "", chip_scroll=205, toast="SQL injection", toast_t=1), 1600)
for i in range(5, -1, -1):
    add(draw_screen("Security", "", chip_scroll=205, toast="SQL injection", toast_t=ease(i / 6)), 40)
# 4. search "password"
add(draw_screen("Security", "", chip_scroll=205, tap=(195, 156, 14, 0.8)), 120)
add(draw_screen("Security", "", chip_scroll=205, caret=True), 300)
word = "password"
for i in range(1, len(word) + 1):
    add(draw_screen("Security", word[:i], chip_scroll=205, caret=True), 110)
add(draw_screen("Security", word, chip_scroll=205, caret=True), 1800)

pal = [f.convert("P", palette=Image.ADAPTIVE, colors=96) for f in frames]
pal[0].save(OUT, save_all=True, append_images=pal[1:], duration=durations, loop=0, optimize=True, disposal=2)
print(len(frames), "frames,", sum(durations) / 1000, "s")

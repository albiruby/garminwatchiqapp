# Builds the PAWTRAIL Connect IQ Store images from docs/screens captures.
#   docs/store/master/N-name.png   1600x1000 (source)
#   docs/store/SCREEN_N_name.jpg   1440x900, < 120 KB
#   docs/store/HERO_1440x720.jpg   hero banner
#   docs/store/COVER_500x500.jpg   square cover, < 250 KB
# Style reference: Fish Tank three-watch rhythm, rebuilt with PawTrail's warm cream,
# terracotta, espresso and amber palette.
# Usage (from the project folder): python -I tools/store/compose-store.py
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SHOTS = os.path.join(ROOT, "docs", "screens")
OUT = os.path.join(ROOT, "docs", "store")
MASTER = os.path.join(OUT, "master")
FONT = os.path.join(ROOT, "tools", "store", "PixelifySans.ttf")

TOP, BOT = (247, 234, 210), (226, 198, 158)
TITLE = (166, 66, 43)
KICKER = (112, 86, 64)
SUB = (74, 52, 38)
CAPTION = (140, 82, 34)
ACCENT = (150, 80, 55)


def font(px, weight=500):
    f = ImageFont.truetype(FONT, px)
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def paw(d, cx, cy, s, col):
    d.rectangle([cx - s, cy, cx + s, cy + int(s * 1.5)], fill=col)
    for dx, dy in [(-s * 2, -s * 1.7), (-s * 0.7, -s * 2.2), (s * 0.7, -s * 2.2), (s * 2, -s * 1.7)]:
        d.rectangle([cx + int(dx) - s // 2, cy + int(dy) - s // 2,
                     cx + int(dx) + s // 2, cy + int(dy) + s // 2], fill=col)


def canvas(w, h):
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        t = y / (h - 1)
        d.line([(0, y), (w, y)], fill=tuple(int(TOP[i] + (BOT[i] - TOP[i]) * t) for i in range(3)))

    # Hollow pixel accents at the edges, matching the reference rhythm.
    for fx, fy, s in [(0.045, 0.30, 16), (0.055, 0.55, 10), (0.955, 0.30, 16), (0.945, 0.58, 10)]:
        x, y = int(fx * w), int(fy * h)
        d.rectangle([x - s, y - s, x + s, y + s], outline=ACCENT, width=2)

    # Subtle paw prints instead of fish bubbles.
    for fx, fy, s in [(0.07, 0.84, 5), (0.93, 0.84, 5)]:
        paw(d, int(fx * w), int(fy * h), s, (122, 72, 46))
    return im, d


def shot(name):
    im = Image.open(os.path.join(SHOTS, name + ".png")).convert("RGBA")
    return im.crop(im.getbbox())


def paste_h(im, src, cx, top, h):
    w = int(src.width * h / src.height)
    r = src.resize((w, h), Image.Resampling.LANCZOS)
    im.paste(r, (int(cx - w / 2), int(top)), r)


def text_c(d, s, f, col, cx, y):
    w = d.textlength(s, font=f)
    d.text((cx - w / 2, y), s, font=f, fill=col)


def save_jpg(im, path, max_bytes):
    for q in range(94, 40, -2):
        im.save(path, "JPEG", quality=q, optimize=True, progressive=True)
        if os.path.getsize(path) <= max_bytes:
            print("saved %-38s %dx%d  %7d bytes  q%d" % (os.path.basename(path), im.width, im.height, os.path.getsize(path), q))
            return
    raise SystemExit("%s still too large" % path)


SCREENS = [
    ("1-pocket-sanctuary", "A COZY CAT SANCTUARY", "A little home for every cat",
     "36 rescue cats, 5 rooms, 6 themes - all living on your wrist",
     [("theme-warm-oak", "Warm Oak"), ("theme-sage", "Sage Sunroom"), ("theme-midnight", "Midnight Attic")]),
    ("2-run-to-earn", "MOVE TO CARE", "Move more, purr more",
     "Steps, runs and strength become coins, catnip and cozy upgrades",
     [("run-reward", "Run rewards"), ("quests", "Daily quests"), ("league", "Paw League")]),
    ("3-collect-cats", "MEET THE CLOWDER", "Thirty-six ways to say meow",
     "Adopt, raise, evolve and breed cats from five different habitats",
     [("catdex", "CatDex"), ("cat-profile", "Cat profile"), ("adopt", "Adopt & shop")]),
    ("4-build-explore", "NEST & NURTURE", "Build them a forever home",
     "Place furniture, unlock five habitats, and pick the perfect room theme",
     [("build", "Build mode"), ("theme-sakura", "Room themes"), ("habitats", "Habitat unlock")]),
    ("5-events-games", "LIVE & PLAY", "A new tail every week",
     "Seasonal events, daily quests, a weekly paw league and three quick games",
     [("events", "Events"), ("event-card", "Event quest"), ("box-hunt", "Mini-games")]),
]


def screen_master(key, kicker, title, sub, items):
    W, H = 1600, 1000
    im, d = canvas(W, H)
    text_c(d, kicker, font(24, 500), KICKER, W / 2, 44)
    text_c(d, title, font(64, 600), TITLE, W / 2, 78)
    text_c(d, sub, font(28, 400), SUB, W / 2, 162)
    cell, gap, top, h = 470, 30, 226, 620
    x0 = (W - (3 * cell + 2 * gap)) / 2
    for i, (name, cap) in enumerate(items):
        cx = x0 + i * (cell + gap) + cell / 2
        paste_h(im, shot(name), cx, top, h)
        text_c(d, cap, font(30, 600), CAPTION, cx, top + h + 16)
    path = os.path.join(MASTER, key + ".png")
    im.save(path)
    print("saved master", os.path.basename(path))
    return im


def hero():
    W, H = 1440, 720
    im, d = canvas(W, H)
    for name, cx in [("theme-sage", 180), ("theme-midnight", 690), ("theme-warm-oak", 435)]:
        paste_h(im, shot(name), cx, 50, 620)
    x = 960
    d.text((x, 190), "A COZY CAT SANCTUARY FOR YOUR WRIST", font=font(20, 500), fill=KICKER)
    d.text((x - 4, 222), "PAWTRAIL", font=font(84, 700), fill=TITLE)
    d.text((x, 330), "Adopt. Play. Purr.", font=font(34, 400), fill=SUB)
    d.text((x, 372), "Your cozy corner.", font=font(34, 400), fill=SUB)
    d.text((x, 446), "36 cats  -  5 habitats  -  6 room themes", font=font(22, 600), fill=CAPTION)
    d.text((x, 480), "Seasonal events  -  daily quests  -  mini-games", font=font(20, 500), fill=KICKER)
    save_jpg(im, os.path.join(OUT, "HERO_1440x720.jpg"), 1900000)


def cover():
    W, H = 500, 500
    im, d = canvas(W, H)
    paste_h(im, shot("theme-warm-oak"), W / 2, 12, 372)
    text_c(d, "PAWTRAIL", font(52, 700), TITLE, W / 2, 384)
    text_c(d, "A COZY CAT SANCTUARY  -  FOR YOUR WRIST", font(15, 600), SUB, W / 2, 448)
    save_jpg(im, os.path.join(OUT, "COVER_500x500.jpg"), 250000)


os.makedirs(MASTER, exist_ok=True)
for n, s in enumerate(SCREENS, 1):
    m = screen_master(*s)
    save_jpg(m.resize((1440, 900), Image.Resampling.LANCZOS),
             os.path.join(OUT, "SCREEN_%d_%s.jpg" % (n, s[0][2:])), 120000)
hero()
cover()

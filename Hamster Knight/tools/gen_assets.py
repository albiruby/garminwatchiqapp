#!/usr/bin/env python3
"""Regenerates every resource plus source/core/GameData.mc and docs/PHASE0_CONTENT.md.

Usage: python3 tools/gen_assets.py   (needs Pillow)
"""
import json
import os
from xml.sax.saxutils import escape

from PIL import Image, ImageDraw, ImageFont

import gamedata as G
from sprites import *

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "resources")
FONT_SIZES = {"PixelS": 28, "PixelM": 33, "PixelL": 44}   # 11 px = one font pixel row


def write(path, text):
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def by_colour(px):
    return sorted(px.packed(), key=lambda v: v >> 20)


# ------------------------------------------------------------------- sprites
def sprites():
    items = {}
    for i, f in enumerate(WEAPONS + SHIELDS + HELMS):
        items[f"Gear{i:02d}"] = by_colour(f())
    for i in range(4):
        items[f"Hamster{i}"] = by_colour(hamster(i))
    for i, f in enumerate(BOSSES):
        items[f"Boss{i}"] = by_colour(f())
    for n, f in UI.items():
        items[n] = by_colour(f())
    for i, (sky, tint, hi, lo, far, near) in enumerate(BIOME_ART):
        items[f"Biome{i}"] = [[sky, tint, hi, lo], by_colour(far()), by_colour(near())]
    xml = ["<resources>"]
    for n, data in items.items():
        write(f"resources/sprites/{n}.json", json.dumps(data, separators=(",", ":")))
        xml.append(f'    <jsonData id="{n}" filename="{n}.json"/>')
    write("resources/sprites/sprites.xml", "\n".join(xml + ["</resources>", ""]))
    return items


# ------------------------------------------------------------------- strings
def strings():
    for lang, folder in ((0, "resources"), (1, "resources-ind")):
        xml = ["<resources>", "    <strings>"]
        for k, v in G.STRINGS.items():
            scope = ' scope="glance"' if k[0] == "@" else ""
            xml.append(f'        <string id="{k.lstrip("@")}"{scope}>{escape(v[lang])}</string>')
        for i, v in enumerate(G.BIOMES):
            xml.append(f'        <string id="Biome{i}" scope="glance">{escape(v[lang])}</string>')
        for i, v in enumerate(G.BOSSES):
            xml.append(f'        <string id="Boss{i}">{escape(v[lang])}</string>')
        for i, v in enumerate(G.GEAR):
            xml.append(f'        <string id="Gear{i:02d}">{escape(v[lang])}</string>')
        write(f"{folder}/strings/strings.xml", "\n".join(xml + ["    </strings>", "</resources>", ""]))


# --------------------------------------------------------------------- fonts
# Pixelify Sans draws 5 like S, 7 like a mirrored 1 and C almost like O. Numbers carry
# this game, so these glyphs are redrawn on the font's own 5x7 grid.
CLEAR_GLYPHS = {
    "0": "01110 10001 10001 10001 10001 10001 01110", "1": "00100 01100 00100 00100 00100 00100 01110",
    "2": "01110 10001 00001 00110 01000 10000 11111", "3": "11110 00001 00001 01110 00001 00001 11110",
    "4": "00010 00110 01010 10010 11111 00010 00010", "5": "11111 10000 11110 00001 00001 10001 01110",
    "6": "01110 10000 10000 11110 10001 10001 01110", "7": "11111 00001 00010 00100 00100 00100 00100",
    "8": "01110 10001 10001 01110 10001 10001 01110", "9": "01110 10001 10001 01111 00001 00001 01110",
    "B": "11110 10001 10001 11110 10001 10001 11110", "C": "01111 10000 10000 10000 10000 10000 01111",
    "G": "01111 10000 10000 10011 10001 10001 01111", "S": "01111 10000 10000 01110 00001 00001 11110",
}


def clear_glyph(ch, size):
    """Grayscale 5x7 glyph with cells of size/11 px, smoothed by 8x downsampling."""
    w, h = round(size * 5 / 11), round(size * 7 / 11)
    big = Image.new("L", (w * 8, h * 8), 0)
    d = ImageDraw.Draw(big)
    for y, row in enumerate(CLEAR_GLYPHS[ch].split()):
        for x, on in enumerate(row):
            if on == "1":
                d.rectangle((x * w * 8 / 5, y * h * 8 / 7, (x + 1) * w * 8 / 5 - 1, (y + 1) * h * 8 / 7 - 1), fill=255)
    return big.resize((w, h), Image.BOX)


def fonts(ttf):
    text = "0123456789/x+-%()?!.,&: " + "".join(a + b for a, b in [*G.STRINGS.values(), *G.GEAR, *G.BIOMES, *G.BOSSES])
    chars = sorted(set(text) - {"$"})
    xml = ["<resources>", "    <fonts>"]
    for name, size in FONT_SIZES.items():
        font = ImageFont.truetype(ttf, size)
        font.set_variation_by_axes([500])
        ascent, descent = font.getmetrics()
        W, x, y, row, cells = 256, 1, 1, 0, []
        for ch in chars:
            l, t, r, b = font.getbbox(ch, anchor="ls")
            if ch in CLEAR_GLYPHS:
                g = clear_glyph(ch, size)
                l, t, r, b = round(size * 0.06), -g.height, round(size * 0.06) + g.width, 0
            w, h = max(1, r - l), max(1, b - t)
            if x + w + 1 > W:
                x, y, row = 1, y + row + 1, 0
            cells.append((ch, x, y, w, h, l, ascent + t, round(size * 0.586) if ch in CLEAR_GLYPHS else round(font.getlength(ch))))
            x, row = x + w + 1, max(row, h)
        H = y + row + 1
        im = Image.new("L", (W, H), 0)
        d = ImageDraw.Draw(im)
        for ch, cx, cy, w, h, l, t, adv in cells:
            if ch in CLEAR_GLYPHS:
                im.paste(clear_glyph(ch, size), (cx, cy))
                continue
            d.text((cx - l, cy - (t - ascent)), ch, fill=255, font=font, anchor="ls")
        os.makedirs(f"{RES}/fonts", exist_ok=True)
        im.save(f"{RES}/fonts/{name}.png")
        out = [f'info face="Pixelify Sans" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
               f"common lineHeight={ascent + descent} base={ascent} scaleW={W} scaleH={H} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
               f'page id=0 file="{name}.png"', f"chars count={len(cells)}"]
        for ch, cx, cy, w, h, l, t, adv in cells:
            out.append(f"char id={ord(ch)} x={cx} y={cy} width={w} height={h} xoffset={l} yoffset={t} xadvance={adv} page=0 chnl=15")
        write(f"resources/fonts/{name}.fnt", "\n".join(out) + "\n")
        xml.append(f'        <font id="{name}" filename="{name}.fnt" antialias="true"/>')
    write("resources/fonts/fonts.xml", "\n".join(xml + ["    </fonts>", "</resources>", ""]))
    return chars


# ---------------------------------------------------------------------- icon
def icon():
    """27x27 art doubled to 54x54, the launcher size of the Forerunner 165."""
    art = Image.new("RGBA", (27, 27), (0, 0, 0, 0))
    ImageDraw.Draw(art).ellipse((0, 0, 26, 26), fill=(75, 42, 123, 255))
    face = knight(1, None, None, HELMS[0], ox=1, oy=7, w=27, h=27).image()
    mask = Image.new("L", (27, 27), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, 26, 26), fill=255)
    art.paste(face, (0, 0), Image.composite(face.getchannel("A"), Image.new("L", (27, 27), 0), mask))
    os.makedirs(f"{RES}/drawables", exist_ok=True)
    art.resize((54, 54), Image.NEAREST).save(f"{RES}/drawables/launcher_icon.png")
    write("resources/drawables/drawables.xml",
          '<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n</drawables>\n')


# --------------------------------------------------------------- GameData.mc
def game_data():
    arr = lambda v: "[" + ", ".join(str(x) for x in v) + "]"
    ids = lambda pre, n, fmt="{}": "[\n            " + ",\n            ".join(
        ", ".join(f"Rez.{pre}{fmt.format(i)}" for i in range(a, min(a + 5, n))) for a in range(0, n, 5)) + "\n        ]"
    pal = ",\n        ".join(", ".join(f"0x{c:06X}" for c in PALETTE[i:i + 8]) for i in range(0, 32, 8))
    flat = lambda rows: "[\n        " + ",\n        ".join(", ".join(str(v) for v in r) for r in rows) + "\n    ]"
    write("source/core/GameData.mc", f"""// GENERATED by tools/gen_assets.py from tools/gamedata.py and tools/sprites.py. Do not edit.
import Toybox.Lang;

//! Static content tables: palette, anchors, gear, biomes and bosses.
module GameData {{
    const GEAR_COUNT = {len(G.GEAR)};
    const GEAR_PER_SLOT = 15;
    const BONUS_CHESTS = {G.BONUS_CHESTS};
    const NEW_GEAR_FACTOR = {G.NEW_GEAR_FACTOR};
    const SPECIAL_CHEST_PRICE = {G.SPECIAL_CHEST_PRICE};

    // Indexed by tier: 0 Common, 1 Rare, 2 Epic.
    const TIER_WEIGHT as Array<Number> = {arr(G.TIER_WEIGHT)};
    const DUPLICATE_COINS as Array<Number> = {arr(G.DUPLICATE_COINS)};
    const CRAFT_PRICE as Array<Number> = {arr(G.CRAFT_PRICE)};

    // Indexed by gear position inside its slot (gearId % 15).
    const SLOT_POWER as Array<Number> = {arr(G.SLOT_POWER)};
    const SLOT_TIER as Array<Number> = {arr(G.SLOT_TIER)};

    // Indexed by biome.
    const BIOME_TARGETS as Array<Number> = {arr(G.BIOME_TARGETS)};
    const BOSS_POWER as Array<Number> = {arr(G.BOSS_POWER)};

    // Per walk frame: weapon x,y / shield x,y / helm x,y in hamster pixels.
    const ANCHORS as Array<Number> = {flat(ANCHORS)};
    // Gear pixel that lands on the anchor, per slot: x,y.
    const PIVOTS as Array<Number> = {arr([v for s in ("weapon", "shield", "helm") for v in PIVOT[s]])};
    // Gear sprite size per slot: w,h.
    const GEAR_SIZE as Array<Number> = [16, 16, 12, 12, 16, 12];

    const PALETTE as Array<Number> = [
        {pal}
    ];

    function gearSlot(gearId as Number) as Number {{
        return gearId / GEAR_PER_SLOT;
    }}

    function gearTier(gearId as Number) as Number {{
        return SLOT_TIER[gearId % GEAR_PER_SLOT];
    }}

    function gearPower(gearId as Number) as Number {{
        return gearId < 0 ? 0 : SLOT_POWER[gearId % GEAR_PER_SLOT];
    }}

    function gearSprite(gearId as Number) as ResourceId {{
        return ({ids("JsonData.Gear", 45, "{:02d}")} as Array<ResourceId>)[gearId];
    }}

    function gearName(gearId as Number) as ResourceId {{
        return ({ids("Strings.Gear", 45, "{:02d}")} as Array<ResourceId>)[gearId];
    }}

    function hamsterSprite(frame as Number) as ResourceId {{
        return ({ids("JsonData.Hamster", 4)} as Array<ResourceId>)[frame];
    }}

    function bossSprite(biome as Number) as ResourceId {{
        return ({ids("JsonData.Boss", 5)} as Array<ResourceId>)[biome];
    }}

    function bossName(biome as Number) as ResourceId {{
        return ({ids("Strings.Boss", 5)} as Array<ResourceId>)[biome];
    }}

    function biomeArt(biome as Number) as ResourceId {{
        return ({ids("JsonData.Biome", 5)} as Array<ResourceId>)[biome];
    }}

    function biomeName(biome as Number) as ResourceId {{
        return ({ids("Strings.Biome", 5)} as Array<ResourceId>)[biome];
    }}
}}
""")


# ---------------------------------------------------------------------- docs
def docs():
    tier = ["Common", "Rare", "Epic"]
    o = ["# Fase 0: konten terkunci", "", "Dibuat otomatis oleh `tools/gen_assets.py`; ubah angkanya di `tools/gamedata.py`.", ""]
    for s, n in enumerate(("Weapon", "Shield", "Helm")):
        o += [f"## {n}", "", "| ID | EN | ID (Indonesia) | Tier | Power |", "|---|---|---|---|---|"]
        for i in range(15):
            en, idn = G.GEAR[s * 15 + i]
            o.append(f"| {s * 15 + i} | {en} | {idn} | {tier[G.SLOT_TIER[i]]} | {G.SLOT_POWER[i]} |")
        o.append("")
    o += ["## Bioma dan bos", "", "| # | Bioma | Target langkah | Bos | Power dibutuhkan |", "|---|---|---|---|---|"]
    for i in range(5):
        o.append(f"| {i + 1} | {G.BIOMES[i][0]} / {G.BIOMES[i][1]} | {G.BIOME_TARGETS[i]} | {G.BOSSES[i][0]} / {G.BOSSES[i][1]} | {G.BOSS_POWER[i]} |")
    o += ["", "## Ekonomi", "", "| Tier | Bobot per gear (belum punya / sudah punya) | Koin duplikat | Harga craft |", "|---|---|---|---|"]
    for i in range(3):
        o.append(f"| {tier[i]} | {G.TIER_WEIGHT[i] * G.NEW_GEAR_FACTOR} / {G.TIER_WEIGHT[i]} | {G.DUPLICATE_COINS[i]} | {G.CRAFT_PRICE[i]} |")
    o += ["", f"Peti Khusus: {G.SPECIAL_CHEST_PRICE} koin, pasti gear baru. Bonus menang bos: {G.BONUS_CHESTS} peti.", "",
          "## Tabel anchor (piksel sprite hamster 24x24)", "", "| Frame | Weapon | Shield | Helm |", "|---|---|---|---|"]
    for i, a in enumerate(ANCHORS):
        o.append(f"| {i} | {a[0]},{a[1]} | {a[2]},{a[3]} | {a[4]},{a[5]} |")
    o += ["", f"Pivot gear: weapon {PIVOT['weapon']}, shield {PIVOT['shield']}, helm {PIVOT['helm']}.", ""]
    write("docs/PHASE0_CONTENT.md", "\n".join(o))


if __name__ == "__main__":
    items = sprites()
    strings()
    chars = fonts(os.path.join(ROOT, "tools", "PixelifySans.ttf"))
    icon()
    game_data()
    docs()
    print(len(items), "sprites,", len(chars), "glyphs:", "".join(chars))

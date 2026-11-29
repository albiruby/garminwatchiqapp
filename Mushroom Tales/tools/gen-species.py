# Regenerates source/data/SpeciesData.mc and the species palette column in
# docs/CONTENT-BIBLE.md from the Vibrant Meadow palette.
# Usage: python -I tools/gen-species.py
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOC = ROOT / "docs" / "CONTENT-BIBLE.md"
OUT = ROOT / "source" / "data" / "SpeciesData.mc"

CREAM = (0xFF, 0xF1, 0xC2)
CORAL = (0xFF, 0x65, 0x4F)
VIOLET = (0x98, 0x62, 0xE8)
SUN = (0xFF, 0xC8, 0x3D)
TURQ = (0x38, 0xCD, 0xBB)
CAP_BASE = [CORAL, VIOLET, CORAL, SUN, VIOLET]
GLOW = [TURQ, TURQ, VIOLET, SUN, TURQ]

CAP = {"BELL": 0, "ROUND": 1, "CONE": 2, "FLAT": 3, "SHELF": 4,
       "CLUSTER": 5, "PUFF": 6, "LANTERN": 7, "CROWN": 8, "VEIL": 9}
STEM = {"STRAIGHT": 0, "CURVED": 1, "BULB": 2, "SPLIT": 3, "ROOT": 4, "NONE": 5}
DISC = {"STARTER": 0, "EP 100": 1, "EP 250": 2, "EP 400": 3,
        "NIGHT": 4, "BIOME CLEAR": 5, "RARE": 6}
RAR = {"C": 0, "U": 1, "R": 2, "E": 3, "L": 4}
HAB = {"MOSS": 0, "BARK": 1, "STONE": 2, "CAVE": 3,
       "WATER": 4, "MUD": 5, "ASH": 6, "MOON": 7}
BIOME = {"MOS": 0, "GLO": 1, "RAI": 2, "EMB": 3, "MOO": 4}


def hx(c):
    return "#%02X%02X%02X" % c


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def variant(s):
    u = s.upper()
    if "NOCTURNAL" in u:
        return 1
    if "SEASONAL" in u:
        return 2
    return 0


def arr(name, vals, quote=False):
    body = ", ".join(('"' + str(v).replace('"', '') + '"') if quote else str(v) for v in vals)
    return "    const %s = [%s];\n" % (name, body)


def main():
    text = DOC.read_text(encoding="utf-8")
    rows = []
    for line in text.splitlines():
        m = re.match(r"^\| ((MOS|GLO|RAI|EMB|MOO)-\d{2}) \|", line)
        if not m:
            continue
        p = [x.strip() for x in line.strip("|").split("|")]
        sid, name, rar, capstem, pal, hab, disc, var, launch, lore = p[:10]
        cap, stem = capstem.split("/")
        b = BIOME[m.group(2)]
        r = RAR[rar]
        triple = [hx(lerp(CAP_BASE[b], CREAM, 0.10 * r)), hx(CREAM), hx(GLOW[r])]
        rows.append(dict(id=sid, name=name, b=b, r=r, cap=CAP[cap.upper()],
                         stem=STEM[stem.upper()], pal=triple, hab=HAB[hab.upper()],
                         disc=DISC[disc.upper()], var=variant(var),
                         launch=0 if launch == "P0" else 1, lore=lore))

    # Keep the content bible truthful: rewrite the palette column.
    out = []
    for line in text.splitlines():
        m = re.match(r"^\| ((MOS|GLO|RAI|EMB|MOO)-\d{2}) \|", line)
        if m:
            d = next(x for x in rows if x["id"] == m.group(1))
            parts = line.split("|")
            parts[5] = " `" + " ".join(d["pal"]) + "` "
            line = "|".join(parts)
        out.append(line)
    DOC.write_text("\n".join(out) + "\n", encoding="utf-8")

    lines = ["import Toybox.Lang;",
             "// Generated from docs/CONTENT-BIBLE.md by tools/gen-species.py.",
             "// Authentic pixel art: parallel arrays, no dictionaries.",
             "module SpeciesData {",
             "    const COUNT = %d;" % len(rows)]
    lines.append(arr("NAME", [r["name"] for r in rows], True))
    for key, attr in (("BIOME", "b"), ("RARITY", "r"), ("CAP", "cap"), ("STEM", "stem"),
                      ("HAB", "hab"), ("DISC", "disc"), ("VAR", "var"), ("LAUNCH", "launch")):
        lines.append(arr(key, [r[attr] for r in rows]))
    lines.append("    const PAL = [\n" + ",\n".join(
        "        [0x%s, 0x%s, 0x%s]" % (r["pal"][0][1:], r["pal"][1][1:], r["pal"][2][1:])
        for r in rows) + "\n    ];")
    lines.append(arr("LORE", [r["lore"] for r in rows], True))
    lines.append("""    function pool(biome as Number, launchOnly as Boolean) as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < COUNT; i++) {
            if (BIOME[i] == biome && (!launchOnly || LAUNCH[i] == 0)) { out.add(i); }
        }
        return out;
    }
    function countLaunch() as Number {
        var n = 0;
        for (var i = 0; i < COUNT; i++) { if (LAUNCH[i] == 0) { n++; } }
        return n;
    }
}""")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("species", len(rows), "launch", sum(1 for r in rows if r["launch"] == 0))


if __name__ == "__main__":
    main()

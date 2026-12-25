"""Reads breeds.txt: every dog is an archetype plus what makes the breed look different.

Vocabulary (any archetype value can be overridden on the breed's line)
  build : toy small terrier medium large giant heavy mastiff sight low corgi spitz
  f: fur    short long wire curly corded        s: snout  flat short mid long
  e: ears   prick bat small semi button rose drop long feather wing
  t: tail   sabre whip otter flag brush curl curlthin plume up bob none
  kind  : solid tan saddle sable merle brindle spots roan patch husky
  w: white areas   blaze muzzle bib belly paws socks collar tailtip brows
  m: dark mask     muzzle ears
  +extra: beard mop topknot tongue              eye=RRGGBB
Colours: base first, then dark (or the patch colour), then tan or head colour.
"""
import csv
import os

HERE = os.path.dirname(os.path.abspath(__file__))
REGIONS = ["BI", "FR", "IB", "IT", "AL", "NO", "CE", "RU", "ME", "SA", "EA", "OC", "LA", "NA"]
TYPES = ["Guardian", "Hound", "Sighthound", "Terrier", "Spitz", "Herder", "Gundog", "Companion", "Working", "Primitive"]
BUILDS = "toy small terrier medium large giant heavy mastiff sight low corgi spitz".split()
KINDS = "solid tan saddle sable merle brindle spots roan patch husky".split()

ARCH = {  # name: (type, traits, default colours)
    "lgd": (0, "giant f:long s:mid e:drop t:plume solid", "ivory"),
    "mast": (0, "mastiff f:short s:short e:button t:sabre solid m:muzzle", "fawn"),
    "bull": (7, "heavy f:short s:flat e:rose t:bob solid", "fawn"),
    "apbt": (3, "large f:short s:short e:rose t:whip solid", "fawn"),
    "hound": (1, "medium f:short s:mid e:long t:sabre saddle w:blaze,muzzle,bib,belly,socks,tailtip", "tan,black"),
    "griff": (1, "medium f:wire s:mid e:long t:sabre solid +beard", "tan"),
    "basset": (1, "low f:short s:mid e:long t:sabre saddle w:blaze,muzzle,bib,belly,socks,tailtip", "chestnut,black"),
    "scent": (1, "medium f:short s:mid e:long t:sabre tan", "black,tan"),
    "sight": (2, "sight f:short s:long e:rose t:whip solid", "fawn"),
    "podenco": (2, "sight f:short s:long e:bat t:sabre solid w:bib,socks", "red"),
    "terr": (3, "terrier f:wire s:mid e:button t:up solid +beard", "tan"),
    "rat": (3, "terrier f:short s:mid e:button t:up patch", "white,black"),
    "spitz": (4, "spitz f:long s:mid e:small t:plume solid", "white"),
    "laika": (4, "spitz f:short s:mid e:prick t:curl solid", "red"),
    "sled": (8, "large f:long s:mid e:small t:plume husky w:brows,muzzle,belly,socks,bib", "grey"),
    "collie": (5, "medium f:long s:mid e:semi t:brush solid w:blaze,muzzle,bib,collar,belly,socks,tailtip", "black"),
    "gsd": (5, "large f:short s:long e:prick t:brush saddle m:muzzle", "tan,black"),
    "shag": (5, "medium f:long s:mid e:feather t:brush solid +beard", "grey"),
    "point": (6, "large f:short s:mid e:drop t:otter roan", "white,liver,liver"),
    "setter": (6, "large f:long s:mid e:feather t:flag solid", "red"),
    "span": (6, "medium f:long s:mid e:feather t:flag patch", "white,liver"),
    "water": (6, "medium f:curly s:mid e:feather t:sabre solid", "brown"),
    "toy": (7, "toy f:long s:short e:feather t:plume solid", "white"),
    "pinsch": (7, "toy f:short s:mid e:prick t:sabre tan", "black,tan"),
    "pariah": (9, "medium f:short s:mid e:prick t:curl solid", "tan"),
    "cur": (8, "large f:short s:mid e:drop t:sabre solid", "tan"),
    "swiss": (8, "large f:short s:mid e:drop t:sabre tan w:blaze,muzzle,bib,paws", "black,rust"),
    "corgi": (5, "corgi f:short s:mid e:prick t:bob solid w:blaze,muzzle,bib,belly,paws", "orange"),
    "dalm": (8, "large f:short s:mid e:drop t:sabre spots", "white,black"),
}
COL = dict(
    white=0xF8F4EC, ivory=0xF6EAD0, cream=0xF0DCB4, yellow=0xE8C284, wheat=0xDDB478, sand=0xD8B48C, fawn=0xD8A868,
    gold=0xD89A48, golden=0xC88440, goldliver=0xA8703C, lemon=0xE8C46C, tan=0xC48044, orange=0xD8843C, red=0xBC5C2C,
    rust=0xB4602C, chestnut=0x9C5030, mahogany=0x8C3C28, brown=0x7C5238, liver=0x6E4434, brindlebrown=0x9A7048,
    wolfbrown=0x8C7458, sable=0xA87C50, taupe=0xA89888, ash=0xB8B0A4, silver=0xB8BCC4, grey=0x8C909C, pepper=0x787C84,
    wolf=0xA09484, iron=0x6C7078, slate=0x5C6474, paleblue=0x94A2B8, blueroan=0xA4B0C4, charcoal=0x484650,
    black=0x34323C, pink=0xE8C0B0, pinkgrey=0x9C8480)
MOP = {"Old English Sheepdog", "Puli", "Komondor", "Bergamasco Shepherd Dog", "Schapendoes", "South Russian Ovcharka",
       "Romanian Mioritic Shepherd Dog", "Spanish Water Dog", "Polish Lowland Sheepdog"}
COMMON = set("""Beagle|Border Collie|Bulldog|English Cocker Spaniel|Golden Retriever|Labrador Retriever|Jack Russell Terrier
|Pembroke Welsh Corgi|Yorkshire Terrier|West Highland White Terrier|Poodle|French Bulldog|Bichon Frise|Malinois|Brittany|Dogue de Bordeaux
|Ibizan Hound|Spanish Water Dog|Galgo Espanol|Portuguese Water Dog|Maltese|Cane Corso|Italian Greyhound|Lagotto Romagnolo|Dachshund|German Shepherd
|Rottweiler|Boxer|Great Dane|Pug|Pomeranian|Dobermann|Miniature Schnauzer|Bernese Mountain Dog|Finnish Spitz|Newfoundland|Icelandic Sheepdog
|Finnish Lapphund|Dalmatian|Vizsla|Puli|Kuvasz|Siberian Husky|Samoyed|Borzoi|Basenji|Saluki|Rhodesian Ridgeback|Coton de Tulear|Afghan Hound
|Shih Tzu|Lhasa Apso|Indian pariah dog|Tibetan Mastiff|Shiba Inu|Akita|Chow Chow|Kintamani|Pekingese|Australian Cattle Dog|Australian Kelpie
|Australian Silky Terrier|Chihuahua|Havanese|Dogo Argentino|Xoloitzcuintle|Australian Shepherd|Basset Hound|Boston Terrier|Alaskan Malamute
|American Cocker Spaniel""".replace("\n", "").split("|"))
SECOND = dict(tan="a", saddle="dark", sable="dark", merle="dark", brindle="dark", spots="dark", roan="dark", patch="a")
THIRD = dict(saddle="a", merle="a", roan="b")


def rgb(h):
    return (h >> 16) & 255, (h >> 8) & 255, h & 255


def shade(h, k):
    """k > 0 lightens, k < 0 darkens."""
    to = 255 if k > 0 else 20
    r, g, b = (int(c + (to - c) * abs(k)) for c in rgb(h))
    return (r << 16) | (g << 8) | b


def parse(line, region):
    name, arch, changes, colours = ([v.strip() for v in line.split(";")] + ["", ""])[:4]
    kind_no, traits, default = ARCH[arch]
    d = dict(name=name, region=region, type=kind_no, whites=set(), mask=set(), extra=set(), eye=0x8A5428)
    for tok in traits.split() + changes.split():
        if tok[0] == "+":
            d["extra"].add(tok[1:])
        elif tok[:4] == "eye=":
            d["eye"] = int(tok[4:], 16)
        elif tok[1:2] == ":":
            key, val = tok[0], tok[2:]
            if key in "wm":
                d["whites" if key == "w" else "mask"] = set(v for v in val.split(",") if v)
            else:
                d[{"f": "fur", "s": "snout", "e": "ears", "t": "tail"}[key]] = val
        elif tok in BUILDS:
            d["build"] = tok
        elif tok in KINDS:
            d["kind"] = tok
        else:
            raise ValueError("%s: %s" % (name, tok))
    if name in MOP:
        d["extra"].add("mop")
    cs = [COL[c.strip()] for c in (colours or default).split(",")]
    k = d["kind"]
    if len(cs) == 1:
        cs.append(shade(cs[0], -0.55) if k == "brindle" else COL["black"])
    col = dict(base=cs[0], white=COL["white"], mask_c=0x3A3034)
    if k in SECOND:
        col[SECOND[k]] = cs[1]
    if k in THIRD and len(cs) > 2:
        col[THIRD[k]] = cs[2]
    elif k == "roan":
        col["b"] = cs[1]
    if "ears" in d["mask"] and "muzzle" not in d["mask"]:
        col["mask_c"] = COL["yellow"] if cs[0] == COL["white"] else shade(cs[0], -0.5)
    d["col"] = col
    return d


def load():
    dogs, region = [], None
    for line in open(os.path.join(HERE, "breeds.txt"), encoding="utf8"):
        line = line.strip()
        if line.startswith("@"):
            region = REGIONS.index(line[1:])
        elif line and line[0] != "#":
            dogs.append(parse(line, region))
    names = {r["name"].lower(): r for r in csv.DictReader(open(os.path.join(HERE, "..", "..", "docs", "breeds.csv"), encoding="utf8"))}
    assert len(dogs) == len(names) and all(d["name"].lower() in names for d in dogs)
    dogs.sort(key=lambda d: (d["region"], d["name"].lower()))
    seen = {}
    for i, d in enumerate(dogs):
        src = names[d["name"].lower()]
        d["name"], d["fci"] = src["name"], src["fci_no"]
        d["rarity"] = 0 if d["name"] in COMMON else 1 if src["source"] == "FCI" else 2
        d["seed"] = i * 7 + 3
        # breeds that share build and coat in real life still get their own shade
        sig = repr([(k, sorted(v) if isinstance(v, set) else v) for k, v in sorted(d.items())
                    if k not in ("name", "region", "type", "fci", "rarity", "seed")])
        n = seen[sig] = seen.get(sig, -1) + 1
        if n:
            step = (0.09 if n % 2 else -0.09) * ((n + 1) // 2)
            for k in ("base", "a", "dark", "b"):
                if k in d["col"] and d["col"][k] != COL["white"]:
                    d["col"][k] = shade(d["col"][k], step)
            if d["col"]["base"] == COL["white"]:
                d["col"]["base"] = shade(COL["white"], -0.05 * n)
    return dogs


DOGS = load()

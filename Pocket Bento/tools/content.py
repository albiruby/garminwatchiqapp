"""Phase 0 content lock for Pocket Bento. Single source of truth.

Dish id = position in DISHES (0..47): 0-15 carb, 16-31 main, 32-47 side.
Each row: (sprite key, English name, Indonesian name).
"""
CARB = [
    ("bear_rice", "Bear Rice", "Nasi Beruang"),
    ("panda_onigiri", "Panda Onigiri", "Onigiri Panda"),
    ("cat_rice", "Cat Rice", "Nasi Kucing"),
    ("mini_udon", "Mini Udon", "Mi Udon Mini"),
    ("sando", "Sando Bread", "Roti Sando"),
    ("bunny_rice", "Bunny Rice", "Nasi Kelinci"),
    ("sesame_onigiri", "Sesame Onigiri", "Onigiri Wijen"),
    ("omurice", "Omurice", "Omurice"),
    ("inari", "Inari Sushi", "Sushi Inari"),
    ("maki", "Maki Roll", "Maki Gulung"),
    ("soba", "Soba Noodles", "Mi Soba"),
    ("yakisoba_bun", "Yakisoba Bun", "Roti Yakisoba"),
    ("sakura_rice", "Sakura Rice", "Nasi Sakura"),
    ("curry_rice", "Curry Rice", "Nasi Kari"),
    ("frog_onigiri", "Frog Onigiri", "Onigiri Katak"),
    ("fried_rice", "Fried Rice", "Nasi Goreng"),
]
MAIN = [
    ("octopus_sausage", "Octopus Sausage", "Sosis Gurita"),
    ("tamago", "Rolled Tamago", "Tamago Gulung"),
    ("tempura", "Shrimp Tempura", "Udang Tempura"),
    ("karaage", "Karaage", "Karaage"),
    ("salmon", "Grilled Salmon", "Salmon Panggang"),
    ("crab_sausage", "Crab Sausage", "Sosis Kepiting"),
    ("hambagu", "Mini Hambagu", "Hambagu Mini"),
    ("tonkatsu", "Tonkatsu", "Tonkatsu"),
    ("naruto", "Naruto Fishcake", "Kue Ikan Naruto"),
    ("meatballs", "Meatballs", "Bakso Saus"),
    ("gyoza", "Gyoza", "Gyoza"),
    ("takoyaki", "Takoyaki", "Takoyaki"),
    ("heart_tamago", "Heart Tamago", "Tamago Hati"),
    ("teriyaki", "Teriyaki Chicken", "Ayam Teriyaki"),
    ("croquette", "Croquette", "Kroket"),
    ("whale_nugget", "Whale Nugget", "Nugget Paus"),
]
SIDE = [
    ("broccoli", "Mini Broccoli", "Brokoli Mini"),
    ("cherry_tomato", "Cherry Tomato", "Tomat Ceri"),
    ("strawberry", "Strawberry", "Stroberi"),
    ("yuzu", "Yuzu", "Jeruk Yuzu"),
    ("sakura_mochi", "Sakura Mochi", "Mochi Sakura"),
    ("dango", "Dango", "Dango"),
    ("flower_carrot", "Flower Carrot", "Wortel Bunga"),
    ("edamame", "Edamame", "Edamame"),
    ("apple_bunny", "Apple Bunny", "Apel Kelinci"),
    ("grapes", "Grapes", "Anggur"),
    ("kiwi", "Kiwi", "Kiwi"),
    ("melon", "Melon", "Melon"),
    ("blueberry", "Blueberry", "Bluberi"),
    ("corn", "Sweet Corn", "Jagung Manis"),
    ("pudding", "Pudding", "Puding"),
    ("matcha_mochi", "Matcha Mochi", "Mochi Matcha"),
]
DISHES = CARB + MAIN + SIDE
CATEGORIES = [("Carb", "Karbo"), ("Main", "Lauk Utama"), ("Side", "Pelengkap")]

# One free dish per category, so the box is never empty on first launch.
STARTERS = ["sesame_onigiri", "tamago", "cherry_tomato"]

# (key, EN name, ID name, carb, main, side, EN hint, ID hint)
SETS = [
    ("bear_picnic", "Bear Picnic", "Piknik Beruang", "bear_rice", "octopus_sausage", "strawberry",
     "A bear, eight legs and a red berry", "Beruang, delapan kaki, buah merah"),
    ("sakura_lunch", "Sakura Lunch", "Bekal Sakura", "sakura_rice", "naruto", "sakura_mochi",
     "Everything is pink today", "Semuanya merah muda"),
    ("ocean_bento", "Ocean Bento", "Bento Laut", "maki", "whale_nugget", "blueberry",
     "Seaweed, a big swimmer, blue pearls", "Rumput laut, perenang besar, biru"),
    ("panda_garden", "Panda Garden", "Taman Panda", "panda_onigiri", "gyoza", "broccoli",
     "Black and white under little trees", "Hitam putih di bawah pohon mini"),
    ("cat_cafe", "Cat Cafe", "Kafe Kucing", "cat_rice", "salmon", "pudding",
     "Meow! Fish first, then dessert", "Meong! Ikan dulu, lalu manisan"),
    ("bunny_meadow", "Bunny Meadow", "Padang Kelinci", "bunny_rice", "heart_tamago", "flower_carrot",
     "Long ears love orange flowers", "Telinga panjang suka bunga oranye"),
    ("matsuri_night", "Matsuri Night", "Malam Matsuri", "yakisoba_bun", "takoyaki", "dango",
     "Festival street food on sticks", "Jajanan festival bertusuk"),
    ("frog_pond", "Frog Pond", "Kolam Katak", "frog_onigiri", "tempura", "matcha_mochi",
     "Ribbit! Green, crunchy, green", "Kwok! Hijau, renyah, hijau"),
    ("beach_day", "Beach Day", "Hari di Pantai", "sando", "crab_sausage", "melon",
     "A sandwich with tiny claws", "Roti lapis dan capit mungil"),
    ("classic_bento", "Classic Bento", "Bento Klasik", "sesame_onigiri", "karaage", "cherry_tomato",
     "Start simple, add fried chicken", "Mulai sederhana, tambah ayam"),
    ("autumn_udon", "Autumn Udon", "Udon Musim Gugur", "mini_udon", "croquette", "grapes",
     "Warm noodles and purple fruit", "Mi hangat dan buah ungu"),
    ("nusantara", "Nusantara", "Nusantara", "fried_rice", "meatballs", "corn",
     "Fried rice from the islands", "Nasi goreng khas kepulauan"),
]

KEYS = [d[0] for d in DISHES]


def dish_id(key):
    return KEYS.index(key)


def validate():
    assert len(CARB) == len(MAIN) == len(SIDE) == 16
    assert len(set(KEYS)) == 48
    assert len(SETS) == 12
    combos = [(dish_id(s[3]), dish_id(s[4]), dish_id(s[5])) for s in SETS]
    assert len(set(combos)) == 12
    for c, m, s in combos:
        assert 0 <= c < 16 <= m < 32 <= s < 48
    assert [dish_id(k) // 16 for k in STARTERS] == [0, 1, 2]


validate()

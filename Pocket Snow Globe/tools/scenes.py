"""Data 36 tema: nama EN/ID, partikel bawaan, alas, latar, dan palet langit."""

SNOW, SAKURA, STAR, LEAF, BUBBLE = range(5)
WOOD, GOLD = range(2)
HILLS, PINES, PEAKS, SKYLINE, CANOPY, SEA, SPACE, CLOUDS = range(8)

CATEGORIES = [("Winter", "Musim Dingin"), ("Blossom", "Musim Bunga"),
              ("Cozy Town", "Kota Nyaman"), ("Cosmic", "Kosmik")]

# Palet langit: (siang atas, siang bawah, malam atas, malam bawah)
ICE = (0x5FA9DD, 0xCDE9F7, 0x0E1A3E, 0x34508A)
PINK = (0x86C5EA, 0xFFDCE6, 0x241B4A, 0x7A4A86)
FALL = (0xF2A65A, 0xFFE3B0, 0x2A1B3F, 0x8A4A4E)
TOWN = (0x74BFE8, 0xFFE9C4, 0x14183C, 0x4A3F78)
OCEAN = (0x55AEE3, 0xD5F1F8, 0x0B1B40, 0x2C5E8C)
NIGHT = (0x10122E, 0x3B2F66, 0x10122E, 0x3B2F66)
SPACE_A = (0x070A1E, 0x2B1F55, 0x070A1E, 0x2B1F55)
SPACE_B = (0x04121F, 0x143F57, 0x04121F, 0x143F57)
SPACE_C = (0x160824, 0x5A2560, 0x160824, 0x5A2560)

SNOWY = (0xF2F8FF, 0xC6DBEE)
GRASS = (0x7CC576, 0x5AA55C)
EARTH = (0xB98352, 0x94633B)
STONE = (0x8D93A6, 0x6C7288)
WATER = (0x3F93C9, 0x9FDCF5)
MOON = (0x9BA3BD, 0x757D99)
VIOLET = (0x5C4A96, 0x463778)

# (en, id, partikel, alas, latar, langit, (latar siang, latar malam), tanah, langit otomatis)
THEMES = [
    ("Snow Village", "Desa Salju", SNOW, WOOD, PINES, ICE, (0x7FA9C4, 0x24406B), SNOWY, 1),
    ("Penguin Igloo", "Iglo Penguin", SNOW, WOOD, PEAKS, ICE, (0xA9CDE4, 0x2B4A7C), SNOWY, 1),
    ("Snowman Hill", "Bukit Boneka Salju", SNOW, WOOD, HILLS, ICE, (0xE2F0FA, 0x3F5D92), SNOWY, 1),
    ("Pine Forest", "Hutan Pinus", SNOW, WOOD, PINES, ICE, (0x6E9FA8, 0x1D3F55), SNOWY, 1),
    ("Polar Bear", "Beruang Kutub", SNOW, WOOD, PEAKS, ICE, (0x9CC5DF, 0x2A4878), SNOWY, 1),
    ("Ski Cabin", "Kabin Ski", SNOW, WOOD, PEAKS, ICE, (0x8DB4D2, 0x2A426F), SNOWY, 1),
    ("Reindeer", "Rusa Kutub", SNOW, WOOD, PINES, ICE, (0x7BA7B8, 0x21425F), SNOWY, 1),
    ("Ice Castle", "Istana Es", SNOW, GOLD, PEAKS, NIGHT, (0x34508A, 0x34508A), SNOWY, 0),
    ("Aurora Peak", "Puncak Aurora", STAR, GOLD, PINES, NIGHT, (0x1C2A55, 0x1C2A55), SNOWY, 0),

    ("Sakura Cafe", "Kafe Sakura", SAKURA, WOOD, CANOPY, PINK, (0xFFB7CE, 0x7B4A7E), GRASS, 1),
    ("Stone Lantern", "Lentera Batu", SAKURA, WOOD, CANOPY, PINK, (0xF7A8C4, 0x6B4075), GRASS, 1),
    ("Red Bridge", "Jembatan Merah", SAKURA, WOOD, CANOPY, PINK, (0xFFC0D4, 0x75497F), WATER, 1),
    ("Pagoda", "Pagoda Mekar", SAKURA, GOLD, HILLS, PINK, (0xA6CFA3, 0x3F4A72), GRASS, 1),
    ("Tulip Windmill", "Kincir Tulip", SAKURA, WOOD, CLOUDS, PINK, (0xFFFFFF, 0x6C5C93), GRASS, 1),
    ("Butterfly Garden", "Taman Kupu-Kupu", SAKURA, WOOD, HILLS, PINK, (0x9AD29A, 0x3F5B70), GRASS, 1),
    ("Autumn Maple", "Maple Gugur", LEAF, WOOD, CANOPY, FALL, (0xE88B4A, 0x6E3B4C), EARTH, 1),
    ("Mushroom House", "Rumah Jamur", LEAF, WOOD, PINES, FALL, (0xC98A4E, 0x55344E), GRASS, 1),
    ("Fox Shrine", "Kuil Rubah", LEAF, GOLD, CANOPY, FALL, (0xD9774A, 0x613549), EARTH, 1),

    ("Night Cat City", "Kota Kucing Malam", STAR, WOOD, SKYLINE, NIGHT, (0x252B57, 0x252B57), STONE, 0),
    ("Mini Lighthouse", "Mercusuar Mini", BUBBLE, WOOD, SEA, OCEAN, (0x4FA3D4, 0x1C4470), WATER, 1),
    ("Candy Island", "Pulau Permen", BUBBLE, GOLD, CLOUDS, PINK, (0xFFFFFF, 0x7A5A95), WATER, 1),
    ("Little Bakery", "Toko Roti Kecil", SNOW, WOOD, SKYLINE, TOWN, (0xD9B48F, 0x2C2F5E), STONE, 1),
    ("Book Nook", "Pojok Buku", LEAF, WOOD, HILLS, FALL, (0xD98E54, 0x5C3850), EARTH, 1),
    ("Ramen Stall", "Kedai Ramen", SNOW, WOOD, SKYLINE, TOWN, (0xC9A58C, 0x2A2C5A), STONE, 1),
    ("Flower Shop", "Toko Bunga", SAKURA, WOOD, SKYLINE, TOWN, (0xE3BFA0, 0x33325F), GRASS, 1),
    ("Harbor Boat", "Perahu Pelabuhan", BUBBLE, WOOD, SEA, OCEAN, (0x4FA3D4, 0x1C4470), WATER, 1),
    ("Clock Tower", "Menara Jam", LEAF, GOLD, SKYLINE, TOWN, (0xD1AC8C, 0x2B2D5C), STONE, 1),

    ("Ringed Planet", "Planet Cincin", STAR, GOLD, SPACE, SPACE_A, (0xFFE9B0, 0xFFE9B0), VIOLET, 0),
    ("Rocket Pad", "Landasan Roket", STAR, WOOD, SPACE, SPACE_A, (0xBFD3FF, 0xBFD3FF), MOON, 0),
    ("Moon Base", "Pangkalan Bulan", STAR, WOOD, SPACE, SPACE_B, (0x8FD8FF, 0x8FD8FF), MOON, 0),
    ("UFO Meadow", "Padang UFO", STAR, WOOD, HILLS, SPACE_B, (0x1B4A4C, 0x1B4A4C), GRASS, 0),
    ("Star Whale", "Paus Bintang", BUBBLE, GOLD, SPACE, SPACE_B, (0xBFE8FF, 0xBFE8FF), WATER, 0),
    ("Moon Bunny", "Kelinci Bulan", STAR, GOLD, SPACE, SPACE_C, (0xFFD9EC, 0xFFD9EC), MOON, 0),
    ("Observatory", "Observatorium", STAR, WOOD, PEAKS, SPACE_A, (0x232B5C, 0x232B5C), VIOLET, 0),
    ("Comet Trail", "Jejak Komet", STAR, GOLD, SPACE, SPACE_B, (0xBFF3FF, 0xBFF3FF), MOON, 0),
    ("Galaxy Jellyfish", "Ubur-Ubur Galaksi", BUBBLE, GOLD, SPACE, SPACE_C, (0xF0C9FF, 0xF0C9FF), VIOLET, 0),
]

# id string: (EN, ID)
STRINGS = [
    ("MenuTitle", "Snow Globe", "Bola Salju"),
    ("Gallery", "Gallery", "Galeri"),
    ("Workshop", "Workshop", "Bengkel"),
    ("Settings", "Settings", "Pengaturan"),
    ("Shake", "Shake", "Kocok"),
    ("Themes", "Globe themes", "Tema globe"),
    ("Particles", "Particles", "Partikel"),
    ("Bases", "Bases", "Alas"),
    ("Particle0", "Snow", "Salju"),
    ("Particle1", "Sakura", "Sakura"),
    ("Particle2", "Stars", "Bintang"),
    ("Particle3", "Leaves", "Daun Gugur"),
    ("Particle4", "Bubbles", "Gelembung"),
    ("Base0", "Wood", "Kayu"),
    ("Base1", "Gold", "Emas"),
    ("FollowTheme", "Follow theme", "Ikuti tema"),
    ("InUse", "In use", "Dipakai"),
    ("Owned", "Owned", "Dimiliki"),
    ("Locked", "Locked", "Terkunci"),
    ("OnDisplay", "On display", "Sedang dipajang"),
    ("TapToDisplay", "Select: display", "Pilih: pajang"),
    ("BuyAsk", "Buy $1$ for $2$ Starflakes?", "Beli $1$ seharga $2$ Starflakes?"),
    ("NotEnough", "Too few Starflakes", "Starflakes kurang"),
    ("Bought", "Unlocked!", "Terbuka!"),
    ("AllOwned", "All 36 unlocked!", "36 tema terbuka!"),
    ("SeeWorkshop", "Buy it in Workshop", "Beli di Bengkel"),
    ("FavoriteOn", "Added to favorites", "Masuk favorit"),
    ("FavoriteOff", "Removed favorite", "Favorit dilepas"),
    ("Haptic", "Haptic", "Getaran"),
    ("AutoSky", "Auto-time sky", "Langit otomatis"),
    ("ResetSave", "Reset save", "Hapus data"),
    ("ResetTitle", "Reset save?", "Hapus data?"),
    ("ResetCancel", "Cancel", "Batal"),
    ("ResetGo", "Delete everything", "Hapus semuanya"),
    ("ResetConfirm", "Really delete all globes?", "Yakin hapus semua globe?"),
    ("ResetDone", "Save deleted", "Data terhapus"),
    ("On", "On", "Aktif"),
    ("Off", "Off", "Mati"),
]

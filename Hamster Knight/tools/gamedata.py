"""Single source of truth for Hamster Knight content (Phase 0 lock)."""

STEPS_PER_CHEST = 1000                          # BR-001
MAX_CHESTS = 10                                 # BR-001
BONUS_CHESTS = 2                                # FR-004
BIOME_TARGETS = [3000, 5000, 7000, 10000, 12000]  # BR-002
BOSS_POWER = [8, 26, 39, 47, 52]                # BR-004
TIER_WEIGHT = [6, 4, 2]                         # per gear; x3 while not owned (BR-003)
NEW_GEAR_FACTOR = 3
DUPLICATE_COINS = [15, 30, 60]                  # BR-003
CRAFT_PRICE = [150, 250, 400]                   # pick one missing gear in the shop
SPECIAL_CHEST_PRICE = 200                       # random missing gear, guaranteed new
SLOT_POWER = [5, 5, 6, 6, 7, 7, 8, 10, 11, 12, 13, 14, 17, 18, 20]
SLOT_TIER = [0] * 7 + [1] * 5 + [2] * 3

GEAR = [  # (English, Indonesian), index = gear id
    ("Carrot Sword", "Pedang Wortel"), ("Baguette Staff", "Tongkat Roti"), ("Soup Spoon", "Sendok Sup"),
    ("Wooden Fork", "Garpu Kayu"), ("Celery Club", "Pentung Seledri"), ("Candy Cane", "Tongkat Permen"),
    ("Rolling Pin", "Penggilas Roti"), ("Corn Mace", "Gada Jagung"), ("Spatula Blade", "Pedang Spatula"),
    ("Fish Sword", "Pedang Ikan"), ("Lolly Hammer", "Palu Lolipop"), ("Chili Dagger", "Belati Cabai"),
    ("Pineapple Mace", "Gada Nanas"), ("Star Whisk", "Kocokan Bintang"), ("Carrotcalibur", "Wortelkalibur"),
    ("Waffle Shield", "Perisai Wafel"), ("Pot Lid", "Tutup Panci"), ("Biscuit Buckler", "Tameng Biskuit"),
    ("Toast Guard", "Tameng Roti"), ("Lettuce Leaf", "Daun Selada"), ("Paper Plate", "Piring Kertas"),
    ("Pancake Shield", "Perisai Panekuk"), ("Donut Shield", "Perisai Donat"), ("Pizza Shield", "Perisai Pizza"),
    ("Cheese Wheel", "Roda Keju"), ("Melon Shield", "Perisai Semangka"), ("Sunny Egg", "Telur Ceplok"),
    ("Acorn Aegis", "Aegis Biji Ek"), ("Honey Guard", "Tameng Madu"), ("Starlight Pie", "Pai Bintang"),
    ("Bucket Helm", "Helm Ember"), ("Mushroom Hat", "Topi Jamur"), ("Saucepan Helm", "Helm Panci"),
    ("Walnut Cap", "Topi Kenari"), ("Party Hat", "Topi Pesta"), ("Leaf Cap", "Topi Daun"),
    ("Chef Hat", "Topi Koki"), ("Strawberry Hat", "Topi Stroberi"), ("Teacup Helm", "Helm Cangkir"),
    ("Cupcake Helm", "Helm Cupcake"), ("Pumpkin Helm", "Helm Labu"), ("Croissant Helm", "Helm Kroisan"),
    ("Cheese Crown", "Mahkota Keju"), ("Wizard Hat", "Topi Penyihir"), ("Acorn Crown", "Mahkota Ek"),
]
BIOMES = [("Pantry Woods", "Hutan Pantry"), ("Cheese Cavern", "Gua Keju"), ("Pillow Fort", "Benteng Bantal"),
          ("Tea Swamp", "Rawa Teh"), ("Starry Castle", "Kastil Bintang")]
BOSSES = [("Broccoli Brute", "Brokoli Galak"), ("Baron Gouda", "Baron Gouda"), ("Count Pillow", "Raja Bantal"),
          ("Teapot Toad", "Kodok Teko"), ("Star Dragon", "Naga Bintang")]

# id: (EN, ID)   -- a leading "@" marks strings the glance also needs
STRINGS = {
    "@AppName": ("Hamster Knight", "Hamster Knight"),
    "@GlanceChest": ("1 Chest Ready!", "1 Peti Siap!"),
    "@GlanceChests": ("$1$ Chests Ready!", "$1$ Peti Siap!"),
    "@GlanceSteps": ("$1$ steps left", "$1$ langkah lagi"),
    "OpenChest": ("Open Chest", "Buka Peti"),
    "StepsToChest": ("$1$ steps left", "$1$ langkah lagi"),
    "Boss": ("BOSS!", "BOSS!"),
    "Armory": ("Armory", "Koleksi"),
    "MapShop": ("Map & Shop", "Peta & Toko"),
    "Settings": ("Settings", "Pengaturan"),
    "Weapon": ("Weapon", "Senjata"),
    "Shield": ("Shield", "Perisai"),
    "Helm": ("Helm", "Helm"),
    "TierCommon": ("Common", "Biasa"),
    "TierRare": ("Rare", "Langka"),
    "TierEpic": ("Epic", "Epik"),
    "PowerOf": ("$1$ - Power $2$", "$1$ - Power $2$"),
    "Equip": ("Equip", "Pakai"),
    "Keep": ("Keep", "Simpan"),
    "Equipped": ("Equipped", "Dipakai"),
    "Next": ("Next $1$", "Lagi $1$"),
    "Done": ("Done", "Selesai"),
    "NewGear": ("NEW GEAR!", "GEAR BARU!"),
    "Duplicate": ("Duplicate", "Duplikat"),
    "Coins": ("+$1$ Acorn Coins", "+$1$ Acorn Coins"),
    "Locked": ("Not found", "Belum ada"),
    "Victory": ("VICTORY!", "MENANG!"),
    "TryAgain": ("TRY AGAIN!", "COBA LAGI!"),
    "BonusChests": ("+$1$ chests", "+$1$ peti"),
    "BiomeOpen": ("$1$ is open!", "$1$ terbuka!"),
    "NeedPower": ("Need $1$ more Power", "Kurang $1$ Power"),
    "HintEquip": ("Wear a better $1$", "Pakai $1$ terkuat"),
    "HintFind": ("Find a better $1$", "Cari $1$ baru"),
    "Claim": ("Claim", "Ambil"),
    "Ok": ("OK", "OK"),
    "Map": ("Map", "Peta"),
    "Shop": ("Shop", "Toko"),
    "BiomeLocked": ("Locked", "Terkunci"),
    "BiomeHere": ("You are here", "Kamu di sini"),
    "BiomeCleared": ("Cleared", "Tuntas"),
    "BossReady": ("Boss is waiting!", "Bos menunggu!"),
    "SpecialChest": ("Special Chest", "Peti Khusus"),
    "NoCoins": ("Not enough coins", "Koin belum cukup"),
    "AllOwned": ("All 45 found!", "45 gear lengkap!"),
    "Haptic": ("Haptic", "Getaran"),
    "On": ("On", "Nyala"),
    "Off": ("Off", "Mati"),
    "ResetSave": ("Reset Save", "Hapus Data"),
    "ResetHint": ("Start over", "Mulai dari awal"),
    "ResetAsk1": ("Erase all progress?", "Hapus semua progres?"),
    "ResetAsk2": ("Really sure? No undo!", "Yakin? Tak bisa batal!"),
    "Yes": ("Yes", "Ya"),
    "No": ("No", "Tidak"),
    "HeroTitle1": ("Hero of", "Pahlawan"),
    "HeroTitle2": ("the Pantry!", "Pantry!"),
    "HeroBody": ("All 5 bosses beaten", "5 bos sudah takluk"),
    "HeroGear": ("$1$/45 Gear", "$1$/45 Gear"),
    "Continue": ("Continue", "Lanjut"),
}

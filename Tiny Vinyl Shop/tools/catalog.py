"""Fase 0: 6 genre x 8 album + 6 hewan DJ. Judul maksimal 12 karakter."""
GENRES = [  # key, EN, ID, DJ EN, DJ ID
    ("jazz", "Jazz", "Jazz", "Cat", "Kucing"),
    ("lofi", "Lo-Fi", "Lo-Fi", "Frog", "Kodok"),
    ("disco", "Disco", "Disko", "Duck", "Bebek"),
    ("synth", "Synth", "Synth", "Ghost", "Hantu"),
    ("citypop", "City Pop", "City Pop", "Fox", "Rubah"),
    ("acoustic", "Acoustic", "Akustik", "Capybara", "Kapibara"),
]
TITLES = [
    # Jazz
    ("Blue Meow", "Meong Biru"), ("Sax Alley", "Gang Sax"), ("Moon Paws", "Cakar Bulan"),
    ("Cool Cat", "Kucing Kalem"), ("Velvet Purr", "Purr Beludru"), ("Rainy Bar", "Bar Hujan"),
    ("Top Hat Trio", "Trio Topi"), ("Milk & Swing", "Susu & Swing"),
    # Lo-Fi
    ("Lily Study", "Daun Teratai"), ("Tea Steam", "Uap Teh"), ("Late Bus", "Bus Malam"),
    ("Cozy Hoodie", "Hudi Hangat"), ("Tape Hiss", "Desis Kaset"), ("Cloud Nap", "Tidur Awan"),
    ("Rain Window", "Kaca Hujan"), ("Pond Beats", "Irama Kolam"),
    # Disco
    ("Mirror Duck", "Bebek Cermin"), ("Gold Quack", "Kwek Emas"), ("Roller Pond", "Sepatu Roda"),
    ("Funk Feather", "Bulu Funk"), ("Star Floor", "Lantai Nyala"), ("Pink Groove", "Groove Pink"),
    ("Fever Flap", "Kepak Demam"), ("Glitter Egg", "Telur Kilau"),
    # Synth
    ("Neon Boo", "Boo Neon"), ("Grid Haunt", "Hantu Grid"), ("Laser Fog", "Kabut Laser"),
    ("Boo Machine", "Mesin Boo"), ("Pixel Soul", "Jiwa Piksel"), ("Void Arp", "Arp Hampa"),
    ("Chrome Moon", "Bulan Krom"), ("Ghost Drive", "Laju Hantu"),
    # City Pop
    ("Sunset Tail", "Ekor Senja"), ("Harbor Fox", "Rubah Teluk"), ("Palm Avenue", "Jalan Palem"),
    ("Night Taxi", "Taksi Malam"), ("Cola Summer", "Musim Soda"), ("Neon Rain", "Hujan Neon"),
    ("Rooftop Dusk", "Atap Senja"), ("Blue Highway", "Tol Biru"),
    # Acoustic
    ("Campfire", "Api Unggun"), ("Orange Bath", "Mandi Jeruk"), ("Wood & Wind", "Kayu & Angin"),
    ("River Strum", "Petik Sungai"), ("Meadow Hum", "Rumput Hijau"), ("Slow Porch", "Teras Santai"),
    ("Leaf Letter", "Surat Daun"), ("Star Blanket", "Kemah Malam"),
]
assert len(TITLES) == 48 and all(len(s) <= 12 for t in TITLES for s in t)

UI = [  # id, EN, ID, glance?
    ("AppName", "Tiny Vinyl Shop", "Tiny Vinyl Shop", True),
    ("Crates", "Crates", "Peti", False), ("Shelf", "Shelf", "Rak", False),
    ("Shop", "Shop", "Toko", False), ("Settings", "Settings", "Setelan", False),
    ("Menu", "Menu", "Menu", False), ("DjTab", "DJ Pets", "Hewan DJ", False),
    ("Dig", "Dig", "Gali", False), ("NoToken", "Walk for tokens", "Jalan dulu ya", False),
    ("NewVinyl", "New!", "Baru!", False), ("ColoredVinyl", "Colored!", "Berwarna!", False),
    ("Duplicate", "Duplicate", "Duplikat", False), ("SpinNow", "Spin Now", "Putar", False),
    ("Close", "Close", "Tutup", False), ("Joined", "joined!", "gabung!", False),
    ("Locked", "Locked", "Terkunci", False), ("Active", "Active", "Aktif", False),
    ("Use", "Select: use", "Select: pakai", False), ("Owned", "Owned", "Dimiliki", False),
    ("Buy", "Select: buy", "Select: beli", False), ("Confirm", "Sure? Select", "Yakin? Select", False),
    ("NotEnough", "Not enough", "Koin kurang", False), ("Bought", "Bought!", "Terbeli!", False),
    ("SoldOut", "All owned", "Sudah lengkap", False),
    ("Haptic", "Haptic", "Haptic", False), ("Speed", "Speed", "Putaran", False),
    ("Tonearm", "Tonearm", "Tonearm", False), ("Reset", "Reset Save", "Hapus Data", False),
    ("On", "On", "On", False), ("Off", "Off", "Off", False),
    ("ArmSilver", "Silver", "Perak", False), ("ArmGold", "Gold", "Emas", False), ("ArmNeon", "Neon", "Neon", False),
    ("ResetDone", "Save reset", "Data dihapus", False),
    ("Golden1", "Golden", "Golden", False), ("Golden2", "Record!", "Record!", False), ("Golden3", "48/48 done!", "48/48 beres!", False),
]

"""Phase 0 content lock: 48 Harbor Log entries, 12 bottle messages, UI text (EN, ID).
Order is the storage bit order. Do not reorder after release."""

ENTRIES = [
    # Sea creatures 01-20 (five per lamp: Warm Gold, Cyan Tide, Sakura Glow, Aurora Beam)
    ('Sailor Duck', 'Bebek Pelaut'), ('Lantern Crab', 'Kepiting Lentera'), ('Golden Seahorse', 'Kuda Laut Emas'),
    ('Baby Whale', 'Paus Mini'), ('Honey Starfish', 'Bintang Laut Madu'),
    ('Neon Jellyfish', 'Ubur-ubur Neon'), ('Bubble Puffer', 'Buntal Gelembung'), ('Tide Turtle', 'Penyu Pasang'),
    ('Glow Squid', 'Cumi Berpijar'), ('Moon Seal', 'Anjing Laut Bulan'),
    ('Blossom Axolotl', 'Aksolotl Sakura'), ('Pink Octopus', 'Gurita Merah Muda'), ('Petal Ray', 'Pari Kelopak'),
    ('Coral Shrimp', 'Udang Koral'), ('Sleepy Otter', 'Berang Mengantuk'),
    ('Aurora Narwhal', 'Narwhal Aurora'), ('Star Dolphin', 'Lumba Bintang'), ('Friendly Angler', 'Ikan Senter Ramah'),
    ('Comet Eel', 'Belut Komet'), ('Little Sea Dragon', 'Naga Laut Kecil'),
    # Ships 21-36 (four per lamp)
    ('Paper Boat', 'Kapal Kertas'), ('Duck Boat', 'Perahu Bebek'), ('Yellow Sub', 'Kapal Selam Kuning'), ('Fishing Boat', 'Perahu Nelayan'),
    ('Little Sailboat', 'Perahu Layar'), ('Tiny Tugboat', 'Kapal Tunda Mini'), ('Blue Kayak', 'Kayak Biru'), ('Ice Floe Raft', 'Rakit Es'),
    ('Blossom Gondola', 'Gondola Sakura'), ('Teacup Boat', 'Perahu Cangkir'), ('Swan Boat', 'Perahu Angsa'), ('Lantern Boat', 'Perahu Lampion'),
    ('Mini Pinisi', 'Pinisi Mini'), ('Tiny Longship', 'Kapal Viking Mini'), ('Shy Ghost Ship', 'Kapal Hantu Malu'), ('Moon Boat', 'Perahu Bulan'),
    # Message bottles 37-48 (three per lamp)
    ('Sunny Bottle', 'Botol Mentari'), ('Honey Bottle', 'Botol Madu'), ('Sleepy Bottle', 'Botol Ngantuk'),
    ('Tide Bottle', 'Botol Pasang'), ('Rain Bottle', 'Botol Hujan'), ('Mint Bottle', 'Botol Mint'),
    ('Petal Bottle', 'Botol Kelopak'), ('Ribbon Bottle', 'Botol Pita'), ('Peach Bottle', 'Botol Persik'),
    ('Star Bottle', 'Botol Bintang'), ('Galaxy Bottle', 'Botol Galaksi'), ('Aurora Bottle', 'Botol Aurora'),
]

MESSAGES = [
    ("You lit up someone's night.", 'Kamu menerangi malam seseorang.'),
    ('Slow is still forward.', 'Pelan pun tetap maju.'),
    ('Rest is part of the trip.', 'Istirahat juga bagian perjalanan.'),
    ('The tide always comes back.', 'Air pasang selalu kembali.'),
    ('Drink some water, sailor.', 'Minum air dulu, pelaut.'),
    ('Breathe in. Breathe out. Good.', 'Tarik napas. Hembuskan. Bagus.'),
    ('Small steps bloom too.', 'Langkah kecil pun mekar.'),
    ('Someone is glad you exist.', 'Ada yang senang kamu ada.'),
    ('Be soft with yourself today.', 'Lembutlah pada dirimu hari ini.'),
    ('Even the dark has stars.', 'Gelap pun punya bintang.'),
    ('You are far, not lost.', 'Kamu jauh, bukan tersesat.'),
    ('Thank you for keeping the light.', 'Terima kasih sudah menjaga cahaya.'),
]

# scope "g" strings are also available to the Glance.
UI = {
    'AppName': ('g', 'Tiny Lighthouse', 'Tiny Lighthouse'),
    'GlBottle': ('g', '$1$ Bottle Ashore!', '$1$ Botol di Pantai!'),
    'GlVisitors': ('g', '$1$ at sea', '$1$ tamu di laut'),
    'GlCalm': ('g', 'Calm sea', 'Laut tenang'),
    'Greet': ('', 'Say hi!', 'Sapa!'),
    'WaitBeam': ('', 'Wait for the light', 'Tunggu cahayanya'),
    'StepsToGo': ('', '$1$ steps to go', '$1$ langkah lagi'),
    'MenuLog': ('', 'Harbor Log', 'Harbor Log'),
    'MenuShop': ('', 'Keeper Shop', 'Toko Penjaga'),
    'MenuLamp': ('', 'Lamp', 'Lampu'),
    'MenuSettings': ('', 'Settings', 'Pengaturan'),
    'New': ('', 'New!', 'Baru!'),
    'Again': ('', 'Hello again!', 'Halo lagi!'),
    'TabCreatures': ('', 'Creatures', 'Makhluk'),
    'TabShips': ('', 'Ships', 'Kapal'),
    'TabBottles': ('', 'Bottles', 'Botol'),
    'Lamp0': ('', 'Warm Gold', 'Warm Gold'), 'Lamp1': ('', 'Cyan Tide', 'Cyan Tide'),
    'Lamp2': ('', 'Sakura Glow', 'Sakura Glow'), 'Lamp3': ('', 'Aurora Beam', 'Aurora Beam'),
    'Tower0': ('', 'Classic Tower', 'Menara Klasik'), 'Tower1': ('', 'Mossy Tower', 'Menara Lumut'),
    'Tower2': ('', 'Crystal Tower', 'Menara Kristal'),
    'Decor0': ('', 'Palm Tree', 'Pohon Kelapa'), 'Decor1': ('', 'Umbrella', 'Payung Pantai'),
    'Decor2': ('', 'Campfire', 'Api Unggun'), 'Decor3': ('', 'Sand Castle', 'Istana Pasir'),
    'InUse': ('', 'In use', 'Dipakai'),
    'Use': ('', 'Select to use', 'Select: pakai'),
    'Placed': ('', 'Select to hide', 'Select: simpan'),
    'Place': ('', 'Select to place', 'Select: pasang'),
    'NeedMore': ('', '$1$ more shells', 'Kurang $1$ kerang'),
    'HapticOn': ('', 'Haptic: On', 'Haptic: On'), 'HapticOff': ('', 'Haptic: Off', 'Haptic: Off'),
    'Reset': ('', 'Reset save', 'Reset data'),
    'ResetArm': ('', 'Sure? Select again', 'Yakin? Select lagi'),
    'ResetConfirm': ('', 'Erase all progress for good?', 'Hapus semua progres selamanya?'),
    'ResetDone': ('', 'Fresh start!', 'Mulai baru!'),
    'KeeperTitle': ('', 'Keeper of the Sea!', 'Penjaga Lautan!'),
    'KeeperBody': ('', 'All 48 friends know your light.', 'Semua 48 kawan kenal cahayamu.'),
}

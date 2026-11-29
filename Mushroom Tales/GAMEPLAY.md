# MUSHROOM TALES: Gameplay

Mushroom Tales adalah game koleksi jamur pixel-art untuk Garmin Forerunner 165
dan 165m. Aktivitas harian menjadi Expedition Points (EP), EP memberi tiket,
dan tiket dipakai untuk menemukan jamur. Garden tumbuh dari dekorasi yang
dibeli; MycoDex menyimpan semua penemuan.

Versi v1.0 memakai model **Watch-First** yang minimal: tujuh surface utama,
satu mata uang (Coins), tanpa XP, level, quest, achievement, Spore Lab, atau
Sanctuary.

## 1. Core loop

1. Jalan, lari, atau jalani hari seperti biasa.
2. Aktivitas berubah menjadi EP untuk biome aktif.
3. EP memberi tiket pada milestone 100, 250, 400 dan 600.
4. Tiket dipakai untuk encounter Quick Find atau Pick 1 of 3.
5. Spesies baru masuk MycoDex; varian dan duplikat memberi Coins.
6. Coins membeli gear pasif dan dekorasi garden.
7. Trail biome selesai membuka biome berikutnya.

Tidak ada timer ketat, energi, atau kegagalan permanen. Jawaban Pick yang salah
hanya memotong bonus, bukan menghilangkan jamur.

## 2. Surface dan navigasi

| Surface | Isi |
|---|---|
| Forest | HUD, garden diorama, dock DEX / FIND / MENU |
| Encounter | Quick Find atau Pick 1 of 3 |
| Field Note | Kartu cream berisi spesimen, rarity, habitat, lore, reward |
| MycoDex | Grid 3 x 2, dua halaman per biome, overlay detail |
| Gear & Decor | 4 gear dan 20 dekorasi, auto-placed di garden |
| Biomes | 5 trail, status open/lock/active |
| Settings | Vibration, low animation, night mode, reset, disclaimer |
| Menu overlay | Biomes, Gear & Decor, Settings |
| Specimen overlay | Detail jamur dari MycoDex |

## 3. Kontrol

| Aksi | Touch | Tombol |
|---|---|---|
| Pilih dock Forest | Tap DEX / FIND / MENU | UP / DOWN, START |
| Buka jamur di garden | Tap jamur | - |
| Buka menu | Tap MENU atau swipe up | Tombol menu |
| Pindah baris list | Tap baris | UP / DOWN |
| Pilih baris | Tap baris yang sama lagi; footer menjelaskan aksi | START |
| Pindah halaman MycoDex | Tap panah atau swipe | UP / DOWN melewati ujung grid |
| Kembali | Swipe kanan | BACK |
| Keluar app | - | BACK di Forest |

Semua aksi penting bisa dilakukan tanpa touch.

## 4. EP dan tiket

| Sumber | Nilai |
|---|---|
| Langkah | 1 EP per 40 langkah |
| Jarak | 1 EP per 50 meter |
| Langkah dan jarak | Diambil yang lebih besar, bukan dijumlah |
| Aktivitas sedang | 2 EP per menit |
| Aktivitas berat | 4 EP per menit |
| Daily trek | +20 EP sekali per hari |
| Soft cap | 800 EP penuh per hari, sisa hari dibayar 25% |

Langkah dan jarak menggambarkan gerakan yang sama, jadi tidak dihitung dua
kali. Hari yang terlewat dihitung saat app dibuka kembali (backfill).

**Run history tidak pernah memberi EP.** Riwayat lari hanya memberi bonus tiket,
pity, dan Coins:

- Lari 3 km: +1 tiket.
- Lari 10 km: +1 tiket.
- Lari 5 km: +1 pity Rare.
- Lari pertama dalam seminggu: +20 Coins.
- Rekor pace baru: +50 Coins.

Setiap biome punya trail 600 EP:

| EP | Hadiah |
|---:|---|
| 100 | +1 tiket |
| 250 | +1 tiket |
| 400 | +1 tiket |
| 600 | +1 tiket, +80 Coins, trail selesai |

Kapasitas tiket 5. Specimen Basket menaikkannya menjadi 7.

## 5. Encounter

Satu encounter menghabiskan satu tiket.

| Tipe | Peluang | Interaksi |
|---|---:|---|
| Quick Find | 55% | Tap COLLECT |
| Pick 1 of 3 | 45% | Tiga bush pixel-art; bush yang benar berkilau 2,5 detik, lalu pilih dari ingatan |

Rare adalah **modifier 8%**, bukan tipe encounter. Saat aktif, bobot rarity naik
dan reward Coins bertambah 10.

| Rarity | Bobot normal | Bobot Rare |
|---|---:|---:|
| Common | 55% | 0% |
| Uncommon | 25% | 0% |
| Rare | 12% | 45% |
| Epic | 6% | 40% |
| Legendary | 2% | 15% |

Pity menjamin minimal Rare setelah 8 encounter, Epic setelah 25, dan Legendary
setelah 50. Magnifying Glass menaikkan bobot Rare ke atas sebesar 10 poin.
BACK saat encounter yang belum selesai mengembalikan tiket.

Reward dasar per rarity:

| Rarity | Coins |
|---|---:|
| Common | 8 |
| Uncommon | 12 |
| Rare | 20 |
| Epic | 35 |
| Legendary | 60 |

Tambahan:

- Pick yang benar: +10 Coins dan 10% peluang dekorasi gratis.
- Pick yang salah: reward dasar dibagi dua.
- Duplikat: +5 / 10 / 18 / 30 / 50 Coins sesuai rarity.
- Varian baru: +5 Coins.
- Rare: +10 Coins.

Tidak ada Spore Dust dan tidak ada XP.

## 6. Koleksi dan varian

Hasil encounter bisa berupa:

- **Spesies baru:** masuk MycoDex dan menambah progress biome.
- **Varian:** variasi nokturnal atau seasonal. Peluang dasar 25%; Lantern
  menambah 15%. Varian nokturnal butuh waktu setelah 19:00.
- **Duplikat:** memberi Coins tambahan sesuai rarity.

Setiap biome berisi 12 spesies: 10 launch dan 2 hidden. Setelah 10 spesies
launch biome itu lengkap, dua spesies hidden masuk ke pool dan pemain mendapat
100 Coins sekali.

MycoDex menampilkan 12 slot per biome dalam dua halaman 3 x 2. Spesies yang
belum ditemukan tampil sebagai `?`; spesies hidden yang belum terbuka tampil
sebagai sel terkunci. Detail spesimen memakai plate gelap dan label varian
Nocturnal/Seasonal. Halaman 2 memberi petunjuk bahwa arrow kanan pindah biome.

## 7. Biome

| Biome | Syarat terbuka | Hadiah pembukaan |
|---|---|---|
| Mosswood | Awal permainan | - |
| Glowcap | 6 spesies Mosswood | +50 Coins |
| Rainroot | Selesaikan trail Glowcap 600 EP | +50 Coins |
| Emberbark | 20 spesies di Mosswood + Glowcap | +50 Coins |
| Moonveil | 40 spesies total | +50 Coins |

Trail aktif bisa diganti kapan saja. EP tiap biome disimpan terpisah dan tidak
hilang saat berpindah biome. Baris locked menampilkan syarat trail per biome;
Field Compass membuka teks syarat yang tepat.

## 8. Ekonomi

Coins adalah satu-satunya mata uang. Tidak ada Spore Dust.

Equipment:

| Item | Harga | Efek |
|---|---:|---|
| Lantern | 250 | Peluang varian +15% |
| Specimen Basket | 300 | Kapasitas tiket 5 menjadi 7 |
| Field Compass | 400 | Membuka syarat unlock tiap trail; tanpa Compass baris locked hanya memberi petunjuk umum |
| Magnifying Glass | 600 | Bobot Rare ke atas +10 |

20 dekorasi garden berharga 40 sampai 250 Coins. Dekorasi yang dibeli otomatis
ditempatkan di garden dengan pergeseran kecil agar tidak menutupi dua jamur hero.
Setelah semua gear dan dekorasi dimiliki, **Forest Blessing** (100 Coins) menjadi
sink repeatable dan menambah firefly sementara. Tidak ada slot, rating, atau decay.

## 9. Save dan migrasi

Progress disimpan lokal dengan versi, checksum, dan backup. Kegagalan save saat
membeli gear/dekorasi atau mengganti setting ditampilkan di list, bukan sebagai
sukses palsu. Save v1 dari build
lama diverifikasi checksum-nya lalu dimigrasikan ke v2:

- `coins + spore * 10` menjadi Coins.
- XP, level, quest, achievement, lab, dan slot Sanctuary dibuang.
- Spesies, varian, gear, dekorasi, EP, dan tiket dipertahankan.

Tidak ada GPS, jaringan, akun, atau cloud. Reset progress ada di Settings.

## 10. Visual dan status

Seluruh panel, tombol, chip, kartu, dan ellipse garden memakai hard pixel edge.
Tidak ada rounded rectangle atau ellipse anti-aliased di UI. Tiga bush Pick
di-generate sebagai run 32x32 di `source/render/BushRuns.mc`.

## 11. Status

Build fr165 dan fr165m lolos tanpa warning, 22 unit test lulus, dan sepuluh
state simulator sudah diverifikasi. Validasi di jam fisik, baterai, dan peak
memory masih pending.

# PIXEL SUMMIT

Connect IQ watch app untuk Forerunner 165 dan 165 Music (390×390 AMOLED). Langkah dan lantai harian menjadi meter pendakian: hewan kecil naik jalur zig-zag, singgah di 3 camp, dan menancapkan bendera di 12 puncak (500 m sampai 8.848 m). 100% offline, tanpa akun, tanpa izin tambahan, dan progres tidak pernah turun.

| Mendaki | Camp | Puncak |
|---|---|---|
| ![](docs/screens/climb-half.png) | ![](docs/screens/camp.png) | ![](docs/screens/summit.png) |

| Camp Shop | Bendera | Grand Mountaineer |
|---|---|---|
| ![](docs/screens/shop.png) | ![](docs/screens/flags.png) | ![](docs/screens/grand.png) |

Gambar di atas dirender dari kode layar di luar simulator, jadi tampilan di jam bisa sedikit berbeda.

## Fitur
- **Mountain Climb:** gunung prosedural, langit makin gelap dan berbintang seiring ketinggian, cincin progres di bezel, salju atau gerimis ringan.
- **Camp & Summit:** hadiah koin, minuman hangat, bendera, getaran, dan halaman Grand Mountaineer setelah puncak ke-12.
- **Peak Map, Log & Gear, Camp Shop:** 12 puncak, 12 bendera, 24 perlengkapan, 4 hewan, getaran nyala/mati, dan Reset Save.
- **Glance:** gunung kecil, persentase, dan sisa meter ke camp berikutnya.
- Bahasa Inggris dan Indonesia.

## Kontrol
UP/DOWN atau swipe memilih menu bawah, START atau tap membuka, BACK kembali. START di layar gunung menghitung langkah terbaru dan mengklaim camp.

## Aturan main

- 4 langkah = 1 m, 1 lantai = 50 m. Lantai `null` dihitung 0.
- Sisa langkah di bawah 1 m disimpan untuk sinkronisasi berikutnya.
- Hari yang terlewat diambil dari `getHistory()`, maksimal 7 hari.
- Saat pertama kali dibuka, langkah hari itu langsung dihitung; hari sebelumnya tidak.
- Jika tanggal jam mundur, tidak ada meter yang ditambah dan hitungan mulai lagi dari situ.
- Tiap camp 20 koin, tiap puncak 100 koin.
- Meter di atas puncak disimpan dan dipakai saat gunung berikutnya dipilih. Setelah puncak ke-12, tiap 100 m menjadi 5 koin.
- Gunung terbuka berurutan.
- Reset menghapus progres, koin, dan gear. Pengaturan haptic dan catatan langkah hari itu tetap.
- Gear yang baru dibeli langsung dipakai.

## Daftar puncak, gear, dan hewan
Id dipakai di data simpanan, jadi urutannya jangan diubah.

### 12 puncak

| Id | Nama (ID) | Nama (EN) | Target |
|---|---|---|---|
| 0 | Bukit Kelinci | Bunny Hill | 500 m |
| 1 | Bukit Jamur | Mushroom Hill | 1250 m |
| 2 | Gunung Madu | Honey Mountain | 2000 m |
| 3 | Gunung Semangka | Watermelon Mountain | 2800 m |
| 4 | Puncak Kucing | Cat Peak | 3550 m |
| 5 | Gunung Donat | Donut Mountain | 4300 m |
| 6 | Puncak Berang-berang | Otter Peak | 5050 m |
| 7 | Gunung Es Krim | Ice Cream Mountain | 5800 m |
| 8 | Puncak Pinguin | Penguin Peak | 6600 m |
| 9 | Gunung Paus | Whale Mountain | 7350 m |
| 10 | Puncak Bintang | Star Peak | 8100 m |
| 11 | Puncak Awan | Cloud Peak | 8848 m |

Total 56148 m. Camp 1-3 ada di 25%, 50%, dan 75%.

### 24 gear

| Id | Slot | Nama (ID) | Nama (EN) | Koin |
|---|---|---|---|---|
| 0 | Jaket | Jas Hujan Daun | Leaf Raincoat | 20 |
| 1 | Jaket | Jaket Angin Merah | Red Windbreaker | 40 |
| 2 | Jaket | Jaket Denim | Denim Jacket | 50 |
| 3 | Jaket | Rompi Madu | Honey Vest | 70 |
| 4 | Jaket | Sweter Rajut | Knit Sweater | 80 |
| 5 | Jaket | Jaket Tebal Biru | Blue Puffer | 100 |
| 6 | Jaket | Parka Salju | Snow Parka | 120 |
| 7 | Jaket | Baju Bintang | Starlight Suit | 160 |
| 8 | Topi | Topi Daun | Leaf Hat | 20 |
| 9 | Topi | Topi Merah | Red Cap | 40 |
| 10 | Topi | Topi Jerami | Straw Hat | 50 |
| 11 | Topi | Topi Jamur | Mushroom Hat | 70 |
| 12 | Topi | Kupluk Pompom | Pompom Beanie | 80 |
| 13 | Topi | Penutup Telinga | Fluffy Earmuffs | 100 |
| 14 | Topi | Helm Pendaki | Climbing Helmet | 120 |
| 15 | Topi | Mahkota Bintang | Star Crown | 160 |
| 16 | Tongkat | Tongkat Ranting | Twig Stick | 20 |
| 17 | Tongkat | Tongkat Bambu | Bamboo Pole | 40 |
| 18 | Tongkat | Tongkat Wortel | Carrot Pole | 50 |
| 19 | Tongkat | Tongkat Permen | Candy Cane | 70 |
| 20 | Tongkat | Tongkat Trekking | Trekking Pole | 80 |
| 21 | Tongkat | Kapak Es | Ice Axe | 100 |
| 22 | Tongkat | Tongkat Lentera | Lantern Staff | 120 |
| 23 | Tongkat | Tongkat Bintang | Star Staff | 160 |

Total harga 1.920 koin, sama dengan total hadiah 12 puncak.

### 4 hewan

| Id | Nama (ID) | Nama (EN) |
|---|---|---|
| 0 | Rubah | Fox |
| 1 | Kapibara | Capybara |
| 2 | Kambing Gunung | Mountain Goat |
| 3 | Panda | Panda |

## Build & test

```powershell
.\tools\build.ps1        # build fr165 dan fr165m ke bin\
.\tools\build.ps1 -Run   # build dan jalankan di simulator
.\tools\build.ps1 -Test  # unit test di simulator
```

Setelah mengubah teks jalankan `python -I tools/make-fonts.py` (font hanya memuat huruf yang dipakai). Sprite dibuat oleh `python -I tools/make-sprites.py`.

## Status
- Kompilasi `fr165` dan `fr165m` dengan type-check ketat (`-l 3`) lolos di SDK 9.3.0, memakai definisi perangkat yang disusun dari data di dalam SDK.
- Unit test dan alur layar baru dijalankan lewat penerjemah Monkey C ke JavaScript, **belum** di simulator Garmin.
- Belum dicek: jam fisik, memori glance, baterai, dan paket `.iq`.

Font: Pixelify Sans oleh Stefie Justprince, SIL Open Font License 1.1 ([`fonts/src/OFL.txt`](fonts/src/OFL.txt)).

# Yuzu Onsen - Product Requirements Document

| | |
|---|---|
| Versi | 0.1.0, 24 Desember 2026 |
| Status | Terimplementasi. Compile, simulator, dan jam fisik belum diuji (lihat bagian 9) |
| Tipe app | Connect IQ `watch-app` + `(:glance)`, API 4.2.0 ke atas |
| Data | 100% offline di jam. Tanpa akun, server, atau izin jaringan |

## 1. Keputusan yang dikunci

Tiga pertanyaan terbuka di draf awal (bagian 14.4) sudah dijawab pemilik produk:

| Pertanyaan | Keputusan |
|---|---|
| Tamat atau endless | **Endless**, dan tidak sering di-update. Fitur Should, Could, dan ekspansi musiman dibuat sekalian di v1 |
| Perangkat v1 | **Langsung multi-AMOLED**: 40 jam bulat 360, 390, 416, dan 454 px |
| Sprite | **RLE di kode**: sel 24x24, palet 7 warna, tanpa PNG per karakter |

## 2. Produk

Ruang kecil untuk rehat: seekor kapibara berendam di kolam bulat, bezel jam jadi bibir kolamnya. Pembedanya ada di suasana, rehat singkat, dan koleksi tamu dari kombinasi **waktu x dekorasi x camilan**.

Bukan pet sim, akuarium, farming, atau battle. Hanya hewan, tidak ada manusia. Tidak ada klaim medis.

| Use case | Alur |
|---|---|
| UC-001 | Lirik glance: suasana kolam, jumlah tamu, saldo |
| UC-002 | Langkah harian jadi Yuzu, lempar camilan, tamu datang |
| UC-003 | Napas satu menit |
| UC-004 | Belanja dekorasi dan melengkapi buku tamu |

## 3. Cakupan

| Prioritas | Isi | v1 |
|---|---|---|
| Must | Kolam utama, 4 periode, langkah ke Yuzu, air hangat dan lempar, toko dekorasi 2 tempat, buku tamu, Napas, glance, simpan data, tombol + sentuh, EN dan ID | ada |
| Should | Stress / Body Battery, perayaan milestone, pengaturan getar dan durasi napas | ada |
| Could | 3 gaya kolam (Batu Gunung, Kayu Hinoki, Salju Musim Dingin), tamu akhir pekan dan hari khusus | ada |
| Future | Tamu dan pemandangan musiman dari kalender lokal, lebih banyak perangkat | ada |
| Future | Watch face terpisah dengan AOD | tidak: tipe app lain, jadi project sendiri |
| Di luar v1 | Cloud, sosial, minigame arcade di atas 10 FPS, layar kotak atau MIP | - |

## 4. Layar

| Kode | Layar | Isi |
|---|---|---|
| SCR-00 | Glance | Kolam prosedural, jumlah tamu, saldo, Yuzu yang menunggu dari langkah |
| SCR-01 | Kolam | Kapibara + maksimal 2 tamu, saldo, kehangatan, suasana, 3 aksi |
| SCR-02 | Lempar | Air hangat gratis dan 4 camilan |
| SCR-03 | Napas | Tarik 4 detik, tahan 2, hembuskan 4 |
| SCR-04 | Buku Tamu | 36 tamu, siluet dengan petunjuk, stempel, jumlah kunjungan |
| SCR-05 | Toko | Camilan, dekorasi, gaya kolam |
| SCR-06 | Pengaturan | Getar, durasi napas 60/90 detik, hapus progres dengan dua konfirmasi |
| SCR-07 | Perayaan | Milestone buku tamu dan peringkat onsen |

UP/DOWN pindah pilihan, START pilih, BACK kembali. Ketuk dan geser melakukan hal yang sama. Animasi 5 FPS (timer 200 ms), semua timer berhenti di `onHide`.

## 5. Aturan main

**Waktu (FR-001).** Pagi 05:00-10:59, Siang 11:00-15:59, Sore 16:00-18:59, Malam 19:00-04:59, menurut jam lokal.

**Langkah ke Yuzu (FR-002, BR-001).** `floor((langkah - terakhir + sisa) / 100)`. Contoh: 1000 ke 1450 langkah = +4 Yuzu, 50 disimpan. Tanggal baru mulai lagi dari 0. Sensor kosong = tidak ada perubahan. Hitungan yang turun di hari yang sama = 0, tidak pernah minus. Langkah setelah app terakhir dibuka di suatu hari tidak ikut dihitung besoknya.

**Lempar (FR-003).** Mengurangi stok 1, atau langsung beli kalau stok habis. Air kembali 100% hangat, efek camilan 2 jam dan ikut tersimpan. Air hangat saja gratis dan tidak memanggil tamu.

**Tanpa hukuman (BR-002).** Uap habis setelah 6 jam dan bisa dihangatkan gratis. Tidak ada yang sakit, pergi, atau hilang.

**Tamu (FR-004, BR-003, BR-005).** Datang kalau sudah 30 menit sejak kedatangan terakhir, atau saat camilan dilempar. Satu tamu pasti datang; tamu kedua 75%, atau pasti kalau ada camilan aktif. Dua tamu selalu beda jenis. Bobot tamu yang belum pernah datang x3. Setiap waktu punya minimal dua tamu tanpa syarat dekorasi atau camilan.

**Napas (FR-007, BR-004).** 6 siklus dalam 60 detik (9 dalam 90). Selesai = kolam hangat dan +5 Yuzu, maksimal 3x sehari. BACK langsung menghentikan timer dan getar: tanpa bonus, tanpa penalti.

**Suasana (BR-006).** Stress 60 ke atas atau Body Battery 25 ke bawah: "Tarik napas?" dan pilihan awal pindah ke Napas sekali. Di luar itu "Rileks". Tanpa data: "Tenang". Angkanya tidak pernah ditampilkan atau dikarang.

**Endless.**

| Tujuan | Syarat | Hadiah |
|---|---|---|
| Stempel tamu | 1 / 5 / 15 / 40 kunjungan | 0 / 10 / 25 / 60 Yuzu |
| Buku tamu | 9 / 18 / 27 / 36 tamu | 25 / 50 / 75 / 200 Yuzu |
| Peringkat onsen | peringkat r di total 5 x r x (r + 1) kunjungan, tanpa batas | 10 + 5r Yuzu, maksimal 100 |

## 6. Konten

Modal awal: 30 Yuzu, 3 camilan Yuzu, 1 Dango.

| Camilan | Harga | | Gaya kolam | Harga |
|---|---:|---|---|---:|
| Yuzu | 5 | | Batu Gunung | gratis |
| Dango | 8 | | Kayu Hinoki | 300 |
| Matcha | 10 | | Salju Musim Dingin | 450 |
| Kelopak Sakura | 12 | | | |

| Dekorasi | Decor | Harga |
|---|---|---:|
| Lentera Bambu | Bamboo Lantern | 60 |
| Ember Kayu | Wooden Bucket | 40 |
| Bonsai Sakura | Sakura Bonsai | 90 |
| Pancuran Bambu | Bamboo Spout | 120 |
| Bunga Teratai | Lotus Bowl | 100 |
| Lentera Batu | Stone Lantern | 160 |
| Gerbang Torii | Torii Gate | 260 |
| Meja Teh | Tea Table | 150 |
| Lonceng Angin | Wind Chime | 110 |
| Daruma | Daruma | 200 |

Musim: Semi Mar-Mei, Panas Jun-Agu, Gugur Sep-Nov, Dingin Des-Feb. Kalendernya sama di semua negara.

Semua syarat dalam satu baris harus terpenuhi bersamaan.

| # | Tamu (ID) | Guest (EN) | Waktu | Syarat lain | Bobot |
|---:|---|---|---|---|---:|
| 1 | Kapi Handuk | Towel Capy | Kapan saja | - | 10 |
| 2 | Kapi Sakura | Blossom Capy | Kapan saja | Bonsai Sakura | 16 |
| 3 | Kapi Syal | Scarf Capy | Kapan saja | Musim Dingin | 14 |
| 4 | Kodok Kolam | Pond Frog | Pagi, Siang | - | 10 |
| 5 | Kodok Caping | Straw Frog | Pagi, Siang, Sore | Bunga Teratai | 16 |
| 6 | Kodok Emas | Golden Frog | Kapan saja | Daruma + Yuzu | 24 |
| 7 | Monyet Salju | Snow Monkey | Pagi, Malam | - | 10 |
| 8 | Monyet Handuk | Towel Monkey | Sore, Malam | Dango | 18 |
| 9 | Monyet Sepuh | Elder Monkey | Kapan saja | Musim Dingin + Lentera Batu | 22 |
| 10 | Berang Sungai | River Otter | Siang, Sore | - | 10 |
| 11 | Berang Yuzu | Yuzu Otter | Kapan saja | Yuzu | 18 |
| 12 | Berang Festival | Festival Otter | Sore, Malam | Lonceng Angin | 16 |
| 13 | Tanuki | Tanuki | Sore, Malam | - | 10 |
| 14 | Tanuki Daun | Leaf Tanuki | Kapan saja | Musim Gugur | 14 |
| 15 | Tanuki Teh | Tea Tanuki | Kapan saja | Meja Teh + Matcha | 24 |
| 16 | Bebek Karet | Rubber Duck | Pagi, Siang, Sore | - | 10 |
| 17 | Kapten Bebek | Captain Duck | Kapan saja | Ember Kayu | 16 |
| 18 | Bebek Ningrat | Royal Duck | Kapan saja | Akhir pekan | 20 |
| 19 | Kucing Handuk | Towel Cat | Pagi, Malam | - | 10 |
| 20 | Kucing Hoki | Lucky Cat | Kapan saja | Daruma | 16 |
| 21 | Kucing Malam | Midnight Cat | Malam | Lentera Bambu | 18 |
| 22 | Kelinci Salju | Snow Rabbit | Pagi, Malam | - | 10 |
| 23 | Kelinci Bulan | Moon Rabbit | Malam | Dango | 20 |
| 24 | Kelinci Sakura | Petal Rabbit | Kapan saja | Musim Semi + Kelopak Sakura | 24 |
| 25 | Panda Merah | Red Panda | Siang, Sore | Pancuran Bambu | 16 |
| 26 | Panda Maple | Maple Panda | Kapan saja | Musim Gugur + Matcha | 22 |
| 27 | Panda Ngantuk | Sleepy Panda | Malam | Lentera Batu | 18 |
| 28 | Pinguin Syal | Scarf Penguin | Pagi, Siang | Musim Dingin | 14 |
| 29 | Pinguin Pantai | Sunny Penguin | Kapan saja | Musim Panas + Lonceng Angin | 22 |
| 30 | Pinguin Sakura | Petal Penguin | Pagi | Musim Semi | 16 |
| 31 | Anak Beruang | Bear Cub | Pagi, Siang | Dango | 18 |
| 32 | Beruang Yuzu | Yuzu Bear | Sore, Malam | Yuzu | 18 |
| 33 | Beruang Festival | Festival Bear | Sore, Malam | Musim Panas | 14 |
| 34 | Rubah Kuil | Shrine Fox | Sore, Malam | Gerbang Torii | 16 |
| 35 | Rubah Putih | White Fox | Malam | Gerbang Torii + Kelopak Sakura | 24 |
| 36 | Rubah Tahun Baru | New Year Fox | Kapan saja | Tahun Baru (31 Des - 3 Jan) | 40 |

## 7. Data tersimpan

`Application.Storage`, empat record. Disimpan langsung setiap ada perubahan. Field yang rusak kembali ke nilai awal satu per satu; field lain tetap selamat.

| Record | Field |
|---|---|
| `schemaVersion` | 1 |
| `eco` | yuzuCoins, lastStepDate (YYYY-MM-DD), lastRecordedSteps, carrySteps, breatheRewardCountToday |
| `pool` | waterLastWarmedEpoch, lastSpawnEpoch, activeDecorSlot1, activeDecorSlot2, activeSnackId, activeSnackExpiryEpoch, activeGuestIds, poolTheme |
| `col` | ownedDecorBitmask, ownedThemeBitmask, snackInventory, guestVisitCounts, rankRewarded, bookRewarded |
| `pref` | hapticEnabled, breatheDurationSec |

Izin yang diminta cuma `SensorHistory` (Stress dan Body Battery).

## 8. Visual

- Kisi 390 px, diskalakan ke lebar layar. Blok sprite 3 px, 4 px di layar 430 px ke atas. Draf awal mengusulkan 2 px; di jam aslinya karakter jadi terlalu kecil.
- Teks dan tombol minimal 12% dari tepi atas dan bawah, dan tidak ada yang keluar lingkaran.
- Karakter di-cache jadi bitmap kecil berpalet; latar kolam jadi satu bitmap. Kalau memori tidak cukup, keduanya digambar langsung.
- Glance digambar dari kotak-kotak, tanpa bitmap.

Jam bulat 466 px dan layar kotak tidak termasuk v1.

## 9. Pengujian

| Lapisan | Isi | Status |
|---|---|---|
| Alat uji di komputer (parser Monkey C + tiruan Toybox) | 25 unit test di `test/`; 22 skenario: tiga journey, tombol saja, sentuh saja, toko, reset, restart, mati mendadak, lewat tengah malam, sensor kosong, 15 menit nonstop, input acak, memori gambar habis; 360/390/416/454 px, EN dan ID | lolos |
| Compile `monkeyc` semua perangkat | `tools\build.ps1` | belum |
| Simulator: unit test, memori, kecepatan, glance | `tools\build.ps1 -Test` dan `-Run` | belum |
| Jam fisik: getar, baterai, kejelasan di luar ruangan | sideload `.prg` | belum |

Penghalang rilis: kehabisan memori, Yuzu minus atau hilang, teks terpotong di EN/ID, timer atau getar yang masih jalan setelah keluar.

# Fase 0 — Konten & Keputusan Terkunci

Melengkapi PRD v0.1.0. Semua angka berstatus `PROPOSED` sampai direview.

## 1. Keputusan

| Topik | Keputusan |
|---|---|
| Karakter | Bebek saja untuk v1 |
| Perangkat | `fr165` dan `fr165m` (390×390), minimum API 4.2.0 |
| Nama | Swole Duck Gym |
| BR-001 | Riwayat jam tidak memuat sub-sport. Semua `SPORT_TRAINING` dan `SPORT_HIIT` menjadi Power, `SPORT_RUNNING` menjadi Cardio, sisanya Agility |
| BR-002 | Bonus berikutnya paling cepat 7 hari setelah bonus terakhir, agar workout yang sama tidak dibayar dua kali |
| BR-004 | Berlaku di hari tanpa workout, dan menggantikan fallback Agility/Cardio di FR-001 |
| Sync pertama | Hanya mengklaim workout 7 hari terakhir |
| JNY-001 | Medali tampil di SCR-02; stat tampil di SCR-01 |

## 2. 12 Turnamen Mini Olympics

Dibuka berurutan. Syarat adalah total XP dan tidak dipotong saat bertanding.

| # | Nama EN | Nama ID | Cardio | Power | Agility | Koin |
|---|---|---|---|---|---|---|
| 1 | Rookie Duck | Bebek Pemula | 10 | 10 | 10 | 50 |
| 2 | Pond Sprint | Sprint Kolam | 40 | 20 | 30 | 60 |
| 3 | Donut Lift | Angkat Donat | 60 | 70 | 50 | 70 |
| 4 | Puddle Relay | Estafet Genangan | 110 | 90 | 90 | 80 |
| 5 | Bread Bowl Cup | Piala Roti | 170 | 130 | 130 | 100 |
| 6 | Feather Triathlon | Triatlon Bulu | 240 | 170 | 190 | 120 |
| 7 | Iron Beak Open | Paruh Besi Open | 310 | 260 | 250 | 140 |
| 8 | Golden Egg Games | Pesta Telur Emas | 400 | 330 | 320 | 160 |
| 9 | Quack Marathon | Maraton Kwek | 540 | 400 | 400 | 180 |
| 10 | Titan Wing Classic | Sayap Titan | 650 | 530 | 500 | 200 |
| 11 | Grand Pond Finals | Final Kolam Agung | 800 | 650 | 630 | 250 |
| 12 | Gold Decathlon | Dasalomba Emas | 1000 | 800 | 800 | 400 |

Dasar perhitungan (asumsi): sekitar 90 Cardio, 60 Power, dan 60 Agility per minggu,
sehingga medali ke-12 tercapai dalam kira-kira 13–14 minggu.

## 3. 24 Kostum Atlet

ID adalah posisi bit di `ownedCostumesBitmask`. Total harga 3.780 koin.

| Harga | Head (slot 0) | Body (slot 1) | Gear (slot 2) |
|---|---|---|---|
| 40 | 0 Red Headband / Ikat Kepala Merah | 8 Gym Tank / Kaus Kutung | 16 Mini Running Shoes / Sepatu Lari Mini |
| 60 | 1 Sweat Cap / Topi Olahraga | 9 Running Jersey / Jersey Lari | 17 Wristbands / Gelang Keringat |
| 80 | 2 Swim Goggles / Kacamata Renang | 10 Swim Suit / Baju Renang | 18 Jump Rope / Lompat Tali |
| 120 | 3 Swim Cap / Topi Renang | 11 Cycling Jersey / Jersey Sepeda | 19 Boxing Gloves / Sarung Tinju |
| 160 | 4 Bike Helmet / Helm Sepeda | 12 Hoodie / Hoodie | 20 Lifting Belt / Sabuk Angkat Beban |
| 200 | 5 Sport Shades / Kacamata Sport | 13 Karate Gi / Baju Karate | 21 Gold Sneakers / Sepatu Emas |
| 260 | 6 Laurel Crown / Mahkota Laurel | 14 Team Jacket / Jaket Tim | 22 Champion Belt / Sabuk Juara |
| 340 | 7 Gold Crown / Mahkota Emas | 15 Champion Cape / Jubah Juara | 23 Olympic Torch / Obor Olimpiade |

## 4. Tiga Set Animasi

Kanvas bebek 28×28 px, palet 3-bit, digambar 5× (140 px) di SCR-01.
Kecepatan 5 FPS (timer 200 ms), 6 frame per putaran.

Palet: transparan, hitam `#141414`, kuning `#FFD228`, kuning tua `#E6A014`,
oranye `#FF821E`, putih `#FFFFFF`, merah `#E63232`, biru `#2896FF`.

Pose bitmap: `P0` diam, `P1` langkah kiri, `P2` langkah kanan, `P3` jongkok,
`P4` sayap ke atas, `P5` kaki terlipat. `dy` adalah geseran bebek dalam piksel kanvas
(negatif = naik). Alat digambar prosedural sehingga tidak menambah bitmap.

| Frame | Treadmill (Cardio) | Barbel Donat (Power) | Lompat Tali (Agility) |
|---|---|---|---|
| 0 | P1, dy 0, sabuk 0 | P3, dy 0, barbel di lantai | P0, dy 0, tali di atas |
| 1 | P0, dy -1, sabuk 1 | P3, dy 0, barbel di lutut | P0, dy 0, tali di depan |
| 2 | P2, dy 0, sabuk 2 | P0, dy 0, barbel di dada | P5, dy -3, tali di bawah |
| 3 | P1, dy 0, sabuk 0 | P4, dy -1, barbel di atas | P5, dy -4, tali di bawah |
| 4 | P0, dy -1, sabuk 1 | P4, dy 0, barbel di atas | P0, dy -1, tali di belakang |
| 5 | P2, dy 0, sabuk 2 | P0, dy 0, barbel di dada | P0, dy 0, tali di atas |
| Pose dimuat | P0, P1, P2 | P0, P3, P4 | P0, P5 |

Titik jangkar kostum mengikuti pose: Head (14, 6), Body (13, 18), Gear (14, 25);
di `P3` semuanya turun 3 px. Kostum ikut bergeser sebesar `dy`.

## 5. Masih perlu diputuskan

1. **Koin hari istirahat lebih besar daripada hari workout.** Menurut BR-001 satu workout
   memberi 5 koin, sedangkan 8.000 langkah di hari istirahat memberi 40 koin (BR-004).
2. **Dekorasi gym.** SCR-04 menyebutnya, tetapi belum ada daftar item maupun field data di DR.
3. **Workout yang masuk terlambat.** Dedup memakai satu timestamp (DR-002), jadi workout dari
   perangkat Garmin lain yang baru tersinkron setelah workout lebih baru diklaim akan terlewat.

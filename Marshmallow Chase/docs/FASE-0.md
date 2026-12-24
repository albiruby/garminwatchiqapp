# Fase 0: Konten Terkunci & Keputusan

Dasar: PRD Marshmallow Chase v0.1.0. Status: menunggu tinjauan.

## 1. Keputusan atas PRD

| Topik | Keputusan |
|---|---|
| Sumber gerak (Open Question 1) | Langkah vs waktu saja. Tanpa bonus active minutes. |
| Perangkat (Open Question 2) | `fr165` dan `fr165m`. |
| Nama (Open Question 3) | Marshmallow Chase. |
| BR-001 | Memakai `chaseStartHour`/`chaseEndHour` dan menit, bukan 6 dan 16 yang tetap. Jam selesai harus lebih besar dari jam mulai, dalam hari yang sama. |
| BR-002 | Target tercapai selalu `SAFE`. Selain itu ambang tetap: gap ≥ 0.05 `SAFE`, 0 sampai < 0.05 `CLOSE!`, < 0 `HUGGED!`. BR-002 berlaku di atas kriteria FR-001 dan FR-002. |
| Satuan jarak | Langkah, bukan meter. |
| "Boost" di SCR-01 | Dihapus karena tidak didefinisikan. |
| Escape Streak | Hari berturut-turut dengan target tercapai. Tidak terpengaruh `HUGGED!`. Bila satu hari terlewat, hitungan mulai lagi; koin, skin, dan monster tidak berubah. |
| Streak tanpa membuka aplikasi | Dipulihkan dari riwayat jam, maksimal 7 hari ke belakang. |
| Peti yang tidak diklaim | Hangus saat ganti hari. |
| Jam atau zona waktu berubah | Memundurkan tanggal tidak membuka peti yang sudah diklaim. |

## 2. Runner (24)

ID = spesies × 6 + kostum. Kelinci Polos (ID 0) dimiliki sejak awal.

| Kostum (ID/EN) | Tier | Kelinci / Bunny | Rubah / Fox | Bebek / Duck | Hamster | Harga |
|---|---|---|---|---|---|---|
| Polos / Classic | Common | 0 (awal) | 6 | 12 | 18 | 200 |
| Syal / Scarf | Common | 1 | 7 | 13 | 19 | 200 |
| Piyama / Pajamas | Common | 2 | 8 | 14 | 20 | 200 |
| Jas Hujan / Raincoat | Rare | 3 | 9 | 15 | 21 | 400 |
| Astronaut / Astronaut | Rare | 4 | 10 | 16 | 22 | 400 |
| Mahkota / Crown | Epic | 5 | 11 | 17 | 23 | 800 |

## 3. Monster (6)

| ID | Nama | Harga |
|---|---|---|
| 0 | Marshmallow Putih / White Marshmallow | Awal |
| 1 | Choco Puff | 300 |
| 2 | Matcha Mochi | 400 |
| 3 | Rainbow Mallow | 600 |
| 4 | Ghost Mallow | 800 |
| 5 | Golden Mallow | 1.000 |

## 4. Ekonomi

- Peti 50%: 30 koin. Peti 100%: 70 koin dan peluang 15% mendapat skin.
- Tier skin dari peti: Common 70%, Rare 25%, Epic 5%.
- Undian hanya memilih skin yang belum dimiliki, jadi tidak ada duplikat. Tier yang sudah lengkap dilanjutkan ke tier berikutnya. Setelah 24 skin lengkap, peti hanya berisi koin.
- Total harga: 8.600 (runner) + 3.100 (monster) = 11.700 koin.

Waktu melengkapi semua koleksi, dari 1.500 simulasi per baris. Asumsi: hari lain tetap mencapai 50%, dan pemain selalu membeli yang termurah.

| Target 100% tercapai | Median | Rentang p10–p90 |
|---|---|---|
| Setiap hari | 73 hari | 63–83 |
| 5 dari 7 hari | 96 hari | 82–112 |
| Separuh hari | 122 hari | 105–140 |

## 5. Palet

| Kelompok | Nama | Hex |
|---|---|---|
| Jalur | Background | `#000000` |
| | Grass / Grass Dark | `#7BC96F` / `#3E7D4A` |
| | Wood / Wood Dark | `#B07A4A` / `#6E4527` |
| Karakter | Outline | `#3A2A3F` |
| | Mallow / Mallow Shade | `#FFF4EC` / `#F3CFD6` |
| | Blush | `#FF8FA3` |
| | Carrot | `#FF9838` |
| Status | SAFE | `#7CE38B` |
| | CLOSE! | `#FFD166` |
| | HUGGED! | `#FF9EC4` |

Warna khusus tiap kostum dan monster ditentukan saat sprite digambar.

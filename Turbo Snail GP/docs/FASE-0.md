# Turbo Snail GP: keputusan Fase 0

## Mobil (24)

ID = posisi bit di `ownedCarsBitmask`. Urutannya tidak boleh diubah setelah rilis.

| ID | Nama (ID) | Nama (EN) | Harga (Coins) |
|---|---|---|---|
| 0 | Siput Turbo | Turbo Snail | 0 |
| 1 | Kura-Kura Helm | Helmet Turtle | 60 |
| 2 | Mobil Pisang | Banana Car | 60 |
| 3 | Kotak Susu | Milk Carton | 60 |
| 4 | Roti Panggang | Toast Racer | 60 |
| 5 | Bebek Karet | Rubber Duck | 60 |
| 6 | Donut Racer | Donut Racer | 60 |
| 7 | Semangka | Watermelon | 60 |
| 8 | Telur Ceplok | Fried Egg | 60 |
| 9 | Sepatu Lari Raksasa | Giant Running Shoe | 120 |
| 10 | Keju Beroda | Cheese Wheels | 120 |
| 11 | Es Krim Cone | Ice Cream Cone | 120 |
| 12 | Cangkir Kopi | Coffee Mug | 120 |
| 13 | Sushi Gulung | Sushi Roll | 120 |
| 14 | Bak Mandi | Bathtub | 120 |
| 15 | Kaktus Pot | Potted Cactus | 120 |
| 16 | Kaleng Sarden | Sardine Can | 120 |
| 17 | Roket Mini | Mini Rocket | 200 |
| 18 | UFO Mini | Mini UFO | 200 |
| 19 | Mangkuk Ramen | Ramen Bowl | 200 |
| 20 | Kapal Selam | Submarine | 200 |
| 21 | Hiu Beroda | Shark on Wheels | 200 |
| 22 | Robot Vakum | Robot Vacuum | 200 |
| 23 | Siput Emas | Golden Snail | 200 |

## Sirkuit (6)

| ID | Nama (ID) | Nama (EN) | Harga (Coins) |
|---|---|---|---|
| 0 | Aspal | Asphalt | 0 |
| 1 | Pantai | Beach | 100 |
| 2 | Salju | Snow | 150 |
| 3 | Sakura | Sakura | 150 |
| 4 | Neon Night | Neon Night | 200 |
| 5 | Lava | Lava | 250 |

Total semua item 3690 Coins. Kalau tiap minggu P1 (+150) koleksi lengkap dalam 25 minggu, kalau tiap minggu P2 (+100) dalam 37 minggu.

## Lintasan

- Sudut searah jarum jam dari jam 12, dihitung dengan tabel sinus integer (`TrackLut`).
- Garis start di 8°, garis finis di 352°. Keduanya dipisah supaya mobil di 100% tidak menumpuk dengan mobil di 0%.
- Mobil berhenti di garis finis saat 100%. Menit di atas target ditampilkan sebagai angka.

## Aturan yang dikunci

- **Sumber menit:** `activeMinutesWeek`. Kalau `null`, `floor(langkah mingguan / 400)`, dengan langkah dijumlah dari `getHistory()` + hari ini.
- **Seri:** menit sama dengan rival berarti pemain di depan, kecuali pemain masih 0 menit.
- **Akhir minggu:** menit terakhir yang terbaca ditambah aktivitas setelahnya dari `getHistory()` (maksimal 7 hari).
- **Minggu yang dilewati:** hanya balapan terakhir yang tersimpan yang dinilai. Minggu tanpa buka app sama sekali tidak dapat hadiah.
- **Trofi:** P1 emas, P2 perak, P3 perunggu (mengikuti UC-002 dan DR-003).
- **Target baru** berlaku mulai minggu berikutnya.

- **Posisi di trek** memakai menit yang sudah di-BOOST. Hasil akhir minggu menghitung semua menit, termasuk yang belum di-BOOST.
- **Rival** memakai mobil Roket Mini, Mobil Pisang, dan Kotak Susu. Kalau pemain memakai salah satunya, rival itu ganti ke Kura-Kura Helm.

## Tambahan data di luar DR-001 s.d. DR-005

- `nextTargetMinutes`: target yang menunggu minggu depan.
- `lastSeenMinutes`, `lastSeenDay`, `lastSeenDayMinutes`: untuk menghitung hasil akhir minggu dengan benar.

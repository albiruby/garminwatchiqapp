# Konten terkunci (Fase 0)

Dihasilkan oleh `tools/build_resources.py` dari `tools/content.py`. Tanda ★ = lauk awal gratis.

## Slot 1: Carb / Karbo

| ID | EN | ID |
|---|---|---|
| 0 | Bear Rice | Nasi Beruang |
| 1 | Panda Onigiri | Onigiri Panda |
| 2 | Cat Rice | Nasi Kucing |
| 3 | Mini Udon | Mi Udon Mini |
| 4 | Sando Bread | Roti Sando |
| 5 | Bunny Rice | Nasi Kelinci |
| 6 | Sesame Onigiri ★ | Onigiri Wijen |
| 7 | Omurice | Omurice |
| 8 | Inari Sushi | Sushi Inari |
| 9 | Maki Roll | Maki Gulung |
| 10 | Soba Noodles | Mi Soba |
| 11 | Yakisoba Bun | Roti Yakisoba |
| 12 | Sakura Rice | Nasi Sakura |
| 13 | Curry Rice | Nasi Kari |
| 14 | Frog Onigiri | Onigiri Katak |
| 15 | Fried Rice | Nasi Goreng |

## Slot 2: Main / Lauk Utama

| ID | EN | ID |
|---|---|---|
| 16 | Octopus Sausage | Sosis Gurita |
| 17 | Rolled Tamago ★ | Tamago Gulung |
| 18 | Shrimp Tempura | Udang Tempura |
| 19 | Karaage | Karaage |
| 20 | Grilled Salmon | Salmon Panggang |
| 21 | Crab Sausage | Sosis Kepiting |
| 22 | Mini Hambagu | Hambagu Mini |
| 23 | Tonkatsu | Tonkatsu |
| 24 | Naruto Fishcake | Kue Ikan Naruto |
| 25 | Meatballs | Bakso Saus |
| 26 | Gyoza | Gyoza |
| 27 | Takoyaki | Takoyaki |
| 28 | Heart Tamago | Tamago Hati |
| 29 | Teriyaki Chicken | Ayam Teriyaki |
| 30 | Croquette | Kroket |
| 31 | Whale Nugget | Nugget Paus |

## Slot 3: Side / Pelengkap

| ID | EN | ID |
|---|---|---|
| 32 | Mini Broccoli | Brokoli Mini |
| 33 | Cherry Tomato ★ | Tomat Ceri |
| 34 | Strawberry | Stroberi |
| 35 | Yuzu | Jeruk Yuzu |
| 36 | Sakura Mochi | Mochi Sakura |
| 37 | Dango | Dango |
| 38 | Flower Carrot | Wortel Bunga |
| 39 | Edamame | Edamame |
| 40 | Apple Bunny | Apel Kelinci |
| 41 | Grapes | Anggur |
| 42 | Kiwi | Kiwi |
| 43 | Melon | Melon |
| 44 | Blueberry | Bluberi |
| 45 | Sweet Corn | Jagung Manis |
| 46 | Pudding | Puding |
| 47 | Matcha Mochi | Mochi Matcha |

## 12 Set Bento Spesial

| # | EN / ID | Karbo | Lauk utama | Pelengkap | Petunjuk (EN / ID) |
|---|---|---|---|---|---|
| 01 | Bear Picnic / Piknik Beruang | Bear Rice | Octopus Sausage | Strawberry | A bear, eight legs and a red berry / Beruang, delapan kaki, buah merah |
| 02 | Sakura Lunch / Bekal Sakura | Sakura Rice | Naruto Fishcake | Sakura Mochi | Everything is pink today / Semuanya merah muda |
| 03 | Ocean Bento / Bento Laut | Maki Roll | Whale Nugget | Blueberry | Seaweed, a big swimmer, blue pearls / Rumput laut, perenang besar, biru |
| 04 | Panda Garden / Taman Panda | Panda Onigiri | Gyoza | Mini Broccoli | Black and white under little trees / Hitam putih di bawah pohon mini |
| 05 | Cat Cafe / Kafe Kucing | Cat Rice | Grilled Salmon | Pudding | Meow! Fish first, then dessert / Meong! Ikan dulu, lalu manisan |
| 06 | Bunny Meadow / Padang Kelinci | Bunny Rice | Heart Tamago | Flower Carrot | Long ears love orange flowers / Telinga panjang suka bunga oranye |
| 07 | Matsuri Night / Malam Matsuri | Yakisoba Bun | Takoyaki | Dango | Festival street food on sticks / Jajanan festival bertusuk |
| 08 | Frog Pond / Kolam Katak | Frog Onigiri | Shrimp Tempura | Matcha Mochi | Ribbit! Green, crunchy, green / Kwok! Hijau, renyah, hijau |
| 09 | Beach Day / Hari di Pantai | Sando Bread | Crab Sausage | Melon | A sandwich with tiny claws / Roti lapis dan capit mungil |
| 10 | Classic Bento / Bento Klasik | Sesame Onigiri | Karaage | Cherry Tomato | Start simple, add fried chicken / Mulai sederhana, tambah ayam |
| 11 | Autumn Udon / Udon Musim Gugur | Mini Udon | Croquette | Grapes | Warm noodles and purple fruit / Mi hangat dan buah ungu |
| 12 | Nusantara / Nusantara | Fried Rice | Meatballs | Sweet Corn | Fried rice from the islands / Nasi goreng khas kepulauan |

## Geometri rantang (FR-001)

Sudut dihitung berlawanan jarum jam dari arah jam 3. Angka piksel untuk layar 390x390; radius dan jarak slot ikut ukuran layar.

| Bagian | Nilai |
|---|---|
| Bingkai kayu | 22 px dari tepi layar (22/195 radius) |
| Radius area makanan | 173 px |
| Sekat | 3 batang di 90°, 210°, 330°, tebal tetap 14 px termasuk garis tepi |
| Slot 1 Karbo | sektor 210°-330°, sprite berpusat di 270° (bawah) |
| Slot 2 Lauk utama | sektor 330°-90°, sprite berpusat di 30° (kanan atas) |
| Slot 3 Pelengkap | sektor 90°-210°, sprite berpusat di 150° (kiri atas) |
| Jarak pusat layar ke pusat slot | 95 px |
| Sprite | 24x24, maks. 7 warna + transparan, skala 4 (96 px); skala 5 bila radius >= 220 px |

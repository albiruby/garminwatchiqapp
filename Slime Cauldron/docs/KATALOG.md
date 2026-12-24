# Katalog Komponen Slime Cauldron

Daftar eksak 34 komponen yang dirakit jam menjadi 3.456 slime (Fase 0 di `PRD.md`). Sumber datanya `tools/build_sprites.py`; ubah seni di sana, lalu jalankan `python3 tools/build_sprites.py` untuk membuat ulang file JSON dan gambar pratinjau.

## Aturan kanvas

- Kanvas logis 32×32. Telapak slime di baris 31, sumbu tengah di antara kolom 15 dan 16.
- Tiap kotak warna dikemas 24 bit: `x5 | y5 | (lebar-1)5 | (tinggi-1)5 | warna4`.
- Dua frame badan: normal dan *squash*. Pantulan 4 langkah: normal, squash, normal, normal + naik 2 piksel.
- Seluruh data komponen dan ikon hanya 1.119 angka.

## 6 bentuk (`shapeId`)

![Enam bentuk, frame normal dan squash](img/bentuk.png)

Koordinat ditulis `x,y` untuk frame normal / squash.

| ID | Nama EN | Nama ID | Ukuran | Kepala | Wajah 14×6 | Sayap kiri |
|---|---|---|---|---|---|---|
| 0 | Classic Blob | Gumpal Klasik | 22×17 / 24×15 | 16,15 / 16,17 | 9,20 / 9,21 | 1,14 / 0,16 |
| 1 | Flat Mochi | Mochi Pipih | 28×12 / 30×10 | 16,20 / 16,21 | 9,22 / 9,23 | 1,15 / 0,16 |
| 2 | Cat-Eared | Telinga Kucing | 22×19 / 24×17 | 16,17 / 16,18 | 9,20 / 9,21 | 0,15 / 0,17 |
| 3 | Tall Pudgy | Gembul Tinggi | 18×21 / 20×19 | 16,11 / 16,13 | 9,15 / 9,17 | 2,12 / 1,14 |
| 4 | Star-Base | Kaki Bintang | 30×18 / 32×15 | 16,14 / 16,16 | 9,18 / 9,19 | 2,11 / 1,13 |
| 5 | Jelly Cube | Kubus Jeli | 20×18 / 22×16 | 16,14 / 16,16 | 9,19 / 9,20 | 0,14 / 0,16 |

Slot pola elemen (A = 4×4, B = 2×2), titik kiri atas pada frame normal / squash:

| ID | Slot A | Slot B |
|---|---|---|
| 0 | (8,26) (20,26) / (7,26) (21,26) | (14,28) (17,17) (13,17) / (14,28) (18,19) (12,19) |
| 1 | (4,24) (24,24) / (3,25) (25,25) | (11,29) (15,29) (19,29) / (10,29) (15,29) (20,29) |
| 2 | (8,26) (20,26) / (7,26) (21,26) | (14,28) (17,18) (13,18) / (14,28) (18,19) (12,19) |
| 3 | (9,23) (18,25) / (8,24) (20,25) | (14,28) (15,23) (15,13) / (14,28) (15,24) (15,15) |
| 4 | (9,25) (19,25) / (8,26) (20,26) | (5,23) (25,23) (15,25) / (5,24) (25,24) (15,26) |
| 5 | (8,25) (20,25) / (7,26) (21,26) | (15,27) (19,16) (22,16) / (15,28) (19,18) (22,18) |

## 12 elemen (`elementId`)

![Dua belas elemen pada dua bentuk](img/elemen.png)

| ID | Nama EN | Nama ID | Pola | Outline, bayangan, utama, terang, kilap | Warna pola |
|---|---|---|---|---|---|
| 0 | Water | Air | Gelembung | `#154A8C` `#1E7FD0` `#3DB8F5` `#8FE4FF` `#FFFFFF` | `#D9F7FF` `#FFFFFF` |
| 1 | Fire | Api | Bara | `#8A240A` `#DB4A10` `#FF7D1C` `#FFB64A` `#FFF3B0` | `#FFE75C` `#C92A0A` |
| 2 | Matcha | Matcha | Daun | `#35591A` `#64932F` `#98C64E` `#C9E68C` `#F6FFDC` | `#3F6E1C` `#DFF2B4` |
| 3 | Berry | Beri | Bintik | `#6B1242` `#B8266E` `#EE4E97` `#FF96C5` `#FFE6F1` | `#8F1650` `#FFC7E0` |
| 4 | Galaxy | Galaksi | Bintang kelip | `#3A2C94` `#2B1E70` `#4D38AE` `#7F63E6` `#EBE2FF` | `#FFE680` `#FFFFFF` |
| 5 | Honey | Madu | Tetesan | `#85500A` `#D48E14` `#F9BD2C` `#FFE070` `#FFF9DB` | `#B56A08` `#FFF0A8` |
| 6 | Ice | Es | Kristal | `#4A93B3` `#8FD3EA` `#C5F2FC` `#EAFDFF` `#FFFFFF` | `#5FAECF` `#FFFFFF` |
| 7 | Coffee | Kopi | Buih | `#4F2F1A` `#5F3B22` `#8C5C38` `#BC8659` `#F3DFC4` | `#F3E2C6` `#DDBB90` |
| 8 | Sakura | Sakura | Kelopak | `#B34F74` `#F08FB2` `#FFBFD5` `#FFE2EC` `#FFFFFF` | `#E4588A` `#FFF2F6` |
| 9 | Ghost | Hantu | Sapuan lembut | `#8087AD` `#C6CBE2` `#EFF1FB` `#FFFFFF` `#FFFFFF` | `#A4ABCF` `#D3D7EC` |
| 10 | Lava | Lava | Retakan | `#B32A17` `#2A181D` `#4B2A2F` `#7C3C37` `#FFC68E` | `#FF4A20` `#FFB02E` |
| 11 | Prism | Prisma | Pelangi | `#6A58A0` `#AD90E4` `#DCCBFF` `#F5EEFF` `#FFFFFF` | `#FF6B6B` `#FFC145` `#6FDD62` `#45BDF5` `#B06CFF` |

## 12 topping (`toppingId`)

![Dua belas topping pada enam bentuk](img/topping.png)

Geser dihitung dari titik jangkar bentuk: kepala = sisi bawah topping duduk di sana, mata dan sayap = pojok kiri atas.

| ID | Nama EN | Nama ID | Ukuran | Jangkar | Geser x,y | Warna |
|---|---|---|---|---|---|---|
| 0 | Plain | Polos | - | - | - | - |
| 1 | Sprout | Kecambah | 10×7 | Kepala | 0,1 | `#2C7A1E` `#7FDB45` `#D2FFAE` `#3F9A2A` |
| 2 | Yuzu Orange | Jeruk Yuzu | 8×9 | Kepala | 0,1 | `#A85E00` `#FFC531` `#F09A14` `#FFF4C2` `#2C7A1E` `#7FD040` |
| 3 | Latte Foam | Busa Latte | 14×7 | Kepala | 0,2 | `#C9A47C` `#FFF8EC` `#B8733A` |
| 4 | Gold Crown | Mahkota Emas | 12×7 | Kepala | 0,1 | `#7D5200` `#FFD23F` `#FF3B5C` `#FFF8C4` |
| 5 | Witch Hat | Topi Penyihir | 16×10 | Kepala | 0,2 | `#35206B` `#7A4BDB` `#A880FF` `#FFC83D` |
| 6 | Sakura Bloom | Bunga Sakura | 9×9 | Kepala | 6,2 | `#CC3F79` `#FFC9DD` `#FFE16B` |
| 7 | Mini Mushroom | Jamur Mini | 10×9 | Kepala | 0,1 | `#7A1420` `#F0393F` `#FFFFFF` `#F7E6CB` `#C9A884` |
| 8 | Red Bow | Pita Merah | 12×7 | Kepala | 0,2 | `#7A0F1E` `#FF3348` `#FF9FAA` |
| 9 | Black Shades | Kacamata Hitam | 14×4 | Mata | 0,0 | `#08080D` `#2A2A48` `#B9C8FF` |
| 10 | Tiny Wings | Sayap Kecil | 7×7 | Sayap, kanan dicerminkan | 0,0 | `#8297D6` `#FFFFFF` `#CFDBFF` |
| 11 | Angel Halo | Halo Malaikat | 12×5 | Kepala | 0,-2 | `#B88400` `#FFD84A` `#FFF9CF` |

## 4 ekspresi (`expressionId`)

![Empat ekspresi, polos dan dengan Kacamata Hitam](img/ekspresi.png)

| ID | Nama EN | Nama ID | Mulut |
|---|---|---|---|
| 0 | Happy | Ceria | Senyum lebar |
| 1 | Sleepy | Mengantuk | Garis datar + air liur |
| 2 | Wink | Kedip | Garis lebar + lidah |
| 3 | Surprised | Kaget | Bulat terbuka |

Mulut selalu berbeda, jadi ekspresi tetap terbaca saat mata tertutup Kacamata Hitam.

## Shiny (varian bonus)

![Shiny pada dua belas elemen](img/shiny.png)

Outline diganti `#FFC93C`, warna terang diganti `#FFF6C8`, ditambah tiga kilau yang berpindah di tiap langkah pantulan.

## Pemeriksaan otomatis

`build_sprites.py` berhenti dengan galat bila wajah atau pola keluar dari badan, pola menimpa wajah, atau topping menimpa wajah maupun keluar dari kanvas, untuk semua kombinasi bentuk dan frame.

# Fase 0: konten terkunci

Dibuat otomatis oleh `tools/gen_assets.py`; ubah angkanya di `tools/gamedata.py`.

## Weapon

| ID | EN | ID (Indonesia) | Tier | Power |
|---|---|---|---|---|
| 0 | Carrot Sword | Pedang Wortel | Common | 5 |
| 1 | Baguette Staff | Tongkat Roti | Common | 5 |
| 2 | Soup Spoon | Sendok Sup | Common | 6 |
| 3 | Wooden Fork | Garpu Kayu | Common | 6 |
| 4 | Celery Club | Pentung Seledri | Common | 7 |
| 5 | Candy Cane | Tongkat Permen | Common | 7 |
| 6 | Rolling Pin | Penggilas Roti | Common | 8 |
| 7 | Corn Mace | Gada Jagung | Rare | 10 |
| 8 | Spatula Blade | Pedang Spatula | Rare | 11 |
| 9 | Fish Sword | Pedang Ikan | Rare | 12 |
| 10 | Lolly Hammer | Palu Lolipop | Rare | 13 |
| 11 | Chili Dagger | Belati Cabai | Rare | 14 |
| 12 | Pineapple Mace | Gada Nanas | Epic | 17 |
| 13 | Star Whisk | Kocokan Bintang | Epic | 18 |
| 14 | Carrotcalibur | Wortelkalibur | Epic | 20 |

## Shield

| ID | EN | ID (Indonesia) | Tier | Power |
|---|---|---|---|---|
| 15 | Waffle Shield | Perisai Wafel | Common | 5 |
| 16 | Pot Lid | Tutup Panci | Common | 5 |
| 17 | Biscuit Buckler | Tameng Biskuit | Common | 6 |
| 18 | Toast Guard | Tameng Roti | Common | 6 |
| 19 | Lettuce Leaf | Daun Selada | Common | 7 |
| 20 | Paper Plate | Piring Kertas | Common | 7 |
| 21 | Pancake Shield | Perisai Panekuk | Common | 8 |
| 22 | Donut Shield | Perisai Donat | Rare | 10 |
| 23 | Pizza Shield | Perisai Pizza | Rare | 11 |
| 24 | Cheese Wheel | Roda Keju | Rare | 12 |
| 25 | Melon Shield | Perisai Semangka | Rare | 13 |
| 26 | Sunny Egg | Telur Ceplok | Rare | 14 |
| 27 | Acorn Aegis | Aegis Biji Ek | Epic | 17 |
| 28 | Honey Guard | Tameng Madu | Epic | 18 |
| 29 | Starlight Pie | Pai Bintang | Epic | 20 |

## Helm

| ID | EN | ID (Indonesia) | Tier | Power |
|---|---|---|---|---|
| 30 | Bucket Helm | Helm Ember | Common | 5 |
| 31 | Mushroom Hat | Topi Jamur | Common | 5 |
| 32 | Saucepan Helm | Helm Panci | Common | 6 |
| 33 | Walnut Cap | Topi Kenari | Common | 6 |
| 34 | Party Hat | Topi Pesta | Common | 7 |
| 35 | Leaf Cap | Topi Daun | Common | 7 |
| 36 | Chef Hat | Topi Koki | Common | 8 |
| 37 | Strawberry Hat | Topi Stroberi | Rare | 10 |
| 38 | Teacup Helm | Helm Cangkir | Rare | 11 |
| 39 | Cupcake Helm | Helm Cupcake | Rare | 12 |
| 40 | Pumpkin Helm | Helm Labu | Rare | 13 |
| 41 | Croissant Helm | Helm Kroisan | Rare | 14 |
| 42 | Cheese Crown | Mahkota Keju | Epic | 17 |
| 43 | Wizard Hat | Topi Penyihir | Epic | 18 |
| 44 | Acorn Crown | Mahkota Ek | Epic | 20 |

## Bioma dan bos

| # | Bioma | Target langkah | Bos | Power dibutuhkan |
|---|---|---|---|---|
| 1 | Pantry Woods / Hutan Pantry | 3000 | Broccoli Brute / Brokoli Galak | 8 |
| 2 | Cheese Cavern / Gua Keju | 5000 | Baron Gouda / Baron Gouda | 26 |
| 3 | Pillow Fort / Benteng Bantal | 7000 | Count Pillow / Raja Bantal | 39 |
| 4 | Tea Swamp / Rawa Teh | 10000 | Teapot Toad / Kodok Teko | 47 |
| 5 | Starry Castle / Kastil Bintang | 12000 | Star Dragon / Naga Bintang | 52 |

## Ekonomi

| Tier | Bobot per gear (belum punya / sudah punya) | Koin duplikat | Harga craft |
|---|---|---|---|
| Common | 18 / 6 | 15 | 150 |
| Rare | 12 / 4 | 30 | 250 |
| Epic | 6 / 2 | 60 | 400 |

Peti Khusus: 200 koin, pasti gear baru. Bonus menang bos: 2 peti.

## Tabel anchor (piksel sprite hamster 24x24)

| Frame | Weapon | Shield | Helm |
|---|---|---|---|
| 0 | 21,17 | 4,18 | 12,6 |
| 1 | 22,16 | 4,17 | 12,5 |
| 2 | 21,17 | 5,18 | 12,6 |
| 3 | 20,16 | 5,17 | 12,5 |

Pivot gear: weapon (4, 11), shield (6, 6), helm (8, 9).

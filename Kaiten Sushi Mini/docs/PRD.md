# PRD: Kaiten Sushi Mini (Garmin Connect IQ Watch App)

- **Status:** sudah diimplementasikan, menunggu uji simulator resmi dan perangkat fisik
- **Versi:** 0.2.0
- **Tanggal:** 2026-12-24
- **Platform:** Connect IQ `watch-app` dengan view `(:glance)`
- **Mode operasi:** 100% offline di jam, tanpa akun, server, atau jaringan
- **Label bukti:** `CONFIRMED` (disepakati pengguna), `PROPOSED` (dipilih saat implementasi, boleh diubah), `VERIFY` (perlu dicek di simulator resmi atau jam)

## Perubahan dari v0.1.0

| Topik | v0.1.0 | v0.2.0 |
|---|---|---|
| Piring yang tidak cocok | Hanya diambil tamu yang cocok, rel bisa macet permanen | Tamu menerima semua piring; menu favorit memberi +50% (`CONFIRMED`) |
| Serve | Wajib atau opsional belum jelas | Otomatis di ujung jendela; SELECT di dalam jendela memberi +50% (`CONFIRMED`) |
| Tombol layar utama | SELECT dipakai untuk Serve dan menu | SELECT = Serve; UP, DOWN, atau ketuk "Menu" = buka menu (`CONFIRMED`) |
| Tabel sudut | 36-72 langkah, lompatan 13-26 px | 180 langkah, sekitar 5 px per frame, satu putaran 36 detik |
| Jumlah tamu | 20, 16-20, dan 16 | 16 (`CONFIRMED`) |
| Safe zone 12% | Berlaku untuk semua | Hanya untuk teks dan HUD; piring boleh lebih dekat ke tepi, tidak pernah terpotong |
| Ekonomi | Isi paket, resep, dan harga kosong | Bagian 7 dan Lampiran A-C (`PROPOSED`) |
| Data | Tanpa jumlah sajian, dekorasi terpasang, tamu kedua | Ditambahkan di bagian 8 |
| Perangkat | Belum final | `fr165` dan `fr165m` (`CONFIRMED`) |

## 1. Ringkasan

Game pixel art santai bertema sushi berputar untuk jam Garmin AMOLED bulat. Tepi layar menjadi rel konveyor yang membawa piring sushi mengitari tamu hewan. Sesi bermain 15-30 detik, terhubung dengan langkah harian, tanpa hukuman, tanpa karakter manusia.

## 2. Tujuan

| ID | Tujuan |
|---|---|
| OBJ-001 | Rel melingkar yang mulus pada 5 FPS di layar bulat |
| OBJ-002 | Langkah harian menjadi bahan untuk membuka 48 menu dan 16 tamu |
| OBJ-003 | Aset tambahan Glance di bawah 8 KB; bebas Out-Of-Memory di semua layar |
| OBJ-004 | Spesifikasi siap implementasi tanpa fitur karangan |

**Non-tujuan:** sistem kasir, timer marah, akun/cloud, karakter manusia, leaderboard, Watch Face, layar MIP.

## 3. Alur utama

1. **Glance:** mini-rel bergerak dan progres `X/48 Sushi`. SELECT membuka aplikasi.
2. **Klaim bahan:** langkah sejak kunjungan terakhir langsung menjadi paket bahan dan Coins; HUD menampilkan `+N paket`.
3. **Masak:** Menu > Masak > kategori > resep > SELECT. Piring muncul di rel.
4. **Sajikan:** piring melewati tamu. Tekan SELECT saat penanda berwarna emas untuk bonus, atau biarkan tersaji sendiri.
5. **Koleksi:** menu baru memunculkan kartu selebrasi dan tercatat di SushiDex.
6. **Kembangkan kedai:** Coins membeli dekorasi, dekorasi mengundang tamu baru.

**Bahan kurang (JNY-002):** kartu resep menampilkan `Kurang N langkah`; SELECT menjadi pintasan ke Toko pada bahan yang kurang.

## 4. Layar

| ID | Layar | Aksi |
|---|---|---|
| SCR-00 | Sushi Glance | SELECT/ketuk membuka SCR-01 |
| SCR-01 | Conveyor Main | SELECT/ketuk = Serve; UP/DOWN/"Menu" = menu; BACK = keluar |
| SCR-02 | Dapur: 6 kategori, lalu 8 kartu resep | SELECT = masak atau ke Toko |
| SCR-03 | Kartu selebrasi: menu baru, tamu baru, Grand Sushi Master | Tombol apa saja menutup |
| SCR-04 | SushiDex: 6 kategori + buku tamu | UP/DOWN menggulir |
| SCR-05 | Toko: 4 paket bahan + 6 dekorasi | SELECT = beli, lalu pasang/simpan |
| SCR-06 | Setelan: getar, hapus data (dua konfirmasi, awal di "Batal") | SELECT |

## 5. Persyaratan fungsional

| ID | Persyaratan | Kriteria terima |
|---|---|---|
| FR-001 | Rel melingkar, maksimal 6 piring | Timer 200 ms; piring tidak menabrak HUD atau terpotong tepi |
| FR-002 | Langkah menjadi bahan dan Coins | 300 langkah = 1 paket + 3 Coins, sisa 50 tersimpan; tengah malam tidak menghasilkan delta negatif |
| FR-003 | Masak, saji, reaksi tamu | Salmon Nigiri di depan Beruang: hati, getar singkat, Coins bertambah, menu tercatat |
| FR-004 | SushiDex 48 menu dan 16 tamu | Status dan jumlah sajian tetap ada setelah restart |
| FR-005 | Toko, dekorasi, Glance prosedural | Glance tanpa bitmap; SELECT membuka SCR-01 |
| FR-006 | EN/ID dan setelan | Semua teks muat di 390x390 px dalam kedua bahasa |
| FR-007 | Bonus timing (Should Have) | SELECT di dalam jendela memberi +50% |
| FR-008 | Grand Sushi Master (Should Have) | Muncul sekali saat 48/48 |

Menu spesial malam (Could Have) tidak dikerjakan di v0.2.

## 6. UX dan visual

- Pixel art di atas kayu gelap; di luar rel hitam murni untuk AMOLED.
- Piring 20x20 dan sushi 16x16 pada skala 2; tamu 24x24 pada skala 3. Warna bibir piring menandai kelangkaan: biru umum, merah langka, emas spesial.
- Font Pixelify Sans (lisensi OFL). Glyph `1 2 5 7 B C E G S T e` digambar ulang karena bentuk aslinya mudah tertukar.
- Teks HUD layar utama selalu di dalam lingkaran rel.

## 7. Ekonomi (`PROPOSED`)

### Langkah (BR-001)

- `paket = floor((delta + carrySteps) / 250)`, `coins = floor((delta + carryCoinSteps) / 100)`; sisanya disimpan.
- Satu paket = 1 beras + 1 bahan dari putaran ikan, topping, nori, ikan, topping.
- Pergantian tanggal mengatur `lastRecordedSteps = 0`. Bila hitungan jam sesaat turun di hari yang sama, angka tertinggi dipertahankan supaya langkah tidak dibayar dua kali.
- Pemain baru menerima 5 paket awal supaya langsung bisa memasak.
- Langkah setelah kunjungan terakhir hari itu tidak terbawa ke hari berikutnya.

### Aturan

| ID | Aturan |
|---|---|
| BR-002 | Tanpa hukuman: tamu tidak marah, sushi tidak basi, SELECT di luar jendela tidak berakibat apa-apa |
| BR-003 | Jendela saji +/-15 derajat (7 langkah = 14 derajat): Coins +50% |
| BR-004 | Maksimal 6 piring, berjarak 60 derajat |
| BR-005 | Menu yang sudah terbuka tetap memberi Coins |
| BR-006 | Menu favorit memberi +50%; bonus dijumlahkan, maksimal 2x harga dasar |
| BR-007 | Tamu berganti setelah 3 sajian; tamu undangan yang belum pernah datang didahulukan |
| BR-008 | Meja Hinoki membuka kursi kedua |

### Tempo

Simulasi pemain rajin (buka 4x sehari, mengutamakan menu baru): 48/48 tercapai pada hari ke-19 (4.000 langkah/hari), ke-11 (7.000), atau ke-8 (10.000).

## 8. Data tersimpan

Satu entri Storage `save`, ditulis setiap penyajian, masak, dan pembelian (NFR-004). Kolom rusak atau hilang memakai nilai awal.

| ID | Kolom |
|---|---|
| DR-001 | `schemaVersion` = 1 |
| DR-002 | `sushiCoins`, `lastStepDate`, `lastRecordedSteps`, `carrySteps`, `carryCoinSteps`, `packCursor` |
| DR-003 | `ingredientStock` (4), `activeBeltPlates` (6), `activeGuestIds` (2), `visitDishes` (2) |
| DR-004 | `discoveredSushiBitmask` (2 x 30 bit), `servedCount` (48), `discoveredGuestsBitmask`, `ownedDecorBitmask`, `shownDecorBitmask` |
| DR-005 | `hapticEnabled` (awal `true`), `masterSeen` |

## 9. Teknis

- Target `fr165` dan `fr165m`, `minApiLevel` 4.2.2 (transformasi bitmap). Tanpa izin apa pun.
- Profil perangkat di SDK 9.3.1: batas memori aplikasi 786.432 byte, Glance 65.536 byte, Glance mendukung `live_update`.
- Glance diperbarui tiap 1,5 detik karena Garmin menyarankan di bawah 1 Hz.
- `onSelect` tidak dipakai di layar utama dan daftar: ia juga dipicu ketukan, dan bila mengembalikan `true`, `onTap` tidak dipanggil.

## 10. Persyaratan non-fungsional

| ID | Persyaratan | Hasil |
|---|---|---|
| NFR-001 | 4-6 FPS tanpa jitter HUD | Timer 200 ms = 5 FPS; `VERIFY` di jam |
| NFR-002 | Glance < 8 KB, sprite lazy-load | Glance 1.923 byte tanpa bitmap; aplikasi 29.264 byte (3,72%) menurut kompilator, sebelum objek runtime |
| NFR-003 | Timer berhenti di `onHide()` | Lolos di penguji lokal |
| NFR-004 | State segera tersimpan | Lolos di penguji lokal |
| NFR-005 | Offline, nol telemetri | Tanpa izin dan tanpa kode jaringan |

## 11. Status pengujian

| Pemeriksaan | Hasil |
|---|---|
| Kompilator resmi SDK 9.3.1, type-check strict, `fr165` dan `fr165m` | Lolos |
| 20 unit test | Lolos di penguji lokal; `VERIFY` di simulator resmi |
| Alur semua layar, EN dan ID, batas teks | Lolos di penguji lokal |
| Sentuhan dan tombol | Lolos di penguji lokal sesuai urutan event di dokumentasi |
| Simulator resmi dan Memory Viewer | **Belum** |
| Jam fisik | **Belum** |

Penguji lokal menerjemahkan kode Monkey C ini ke JavaScript dan meniru API Garmin. Ia membuktikan logika dan tata letak, bukan kinerja, memori runtime, atau perilaku firmware.

### Daftar uji di simulator atau jam

1. Jalankan unit test, lalu buka semua layar dalam EN dan ID.
2. Ketuk "Menu", baris daftar, dan kartu; pastikan sentuhan dan tombol sama-sama benar.
3. Pastikan gambar besar di kartu resep dan selebrasi terpusat dan tajam (`drawBitmap2`).
4. Pantau Memory Viewer di Glance, SushiDex, dan layar utama dengan semua dekorasi.
5. Ubah jumlah langkah dan lewati tengah malam di simulator.
6. Di jam: kelancaran rel, kuat getar, keterbacaan font kecil, dan baterai.

**Release blocker:** OOM, piring menabrak HUD, delta langkah negatif, timer bocor.

## Lampiran A: 48 menu

| ID | EN | ID (Indonesia) | Kategori | Kelangkaan | Beras / Ikan / Nori / Topping | Coins | Favorit |
|---|---|---|---|---|---|---|---|
| 0 | Salmon Nigiri | Nigiri Salmon | Nigiri | Umum | 2 / 2 / 0 / 0 | 4 | Beruang |
| 1 | Tuna Nigiri | Nigiri Tuna | Nigiri | Umum | 2 / 2 / 0 / 0 | 4 | Kucing |
| 2 | Tamago Nigiri | Nigiri Tamago | Nigiri | Umum | 2 / 2 / 0 / 0 | 4 | Kelinci |
| 3 | Ebi Nigiri | Nigiri Udang | Nigiri | Umum | 2 / 2 / 0 / 0 | 4 | Berang-berang |
| 4 | Squid Nigiri | Nigiri Cumi | Nigiri | Langka | 4 / 4 / 0 / 0 | 10 | Burung Hantu |
| 5 | Scallop Nigiri | Nigiri Kerang | Nigiri | Langka | 4 / 4 / 0 / 0 | 10 | Berang-berang |
| 6 | Unagi Nigiri | Nigiri Unagi | Nigiri | Langka | 4 / 4 / 0 / 0 | 10 | Axolotl |
| 7 | Otoro Nigiri | Nigiri Otoro | Nigiri | Spesial | 8 / 8 / 0 / 0 | 24 | Kucing |
| 8 | Cucumber Maki | Maki Timun | Maki | Umum | 2 / 1 / 1 / 1 | 4 | Kodok |
| 9 | Tuna Maki | Maki Tuna | Maki | Umum | 2 / 1 / 1 / 1 | 4 | Burung Hantu |
| 10 | Natto Maki | Maki Natto | Maki | Umum | 2 / 1 / 1 / 1 | 4 | Shiba |
| 11 | California Roll | Roll California | Maki | Umum | 2 / 1 / 1 / 1 | 4 | Axolotl |
| 12 | Avocado Maki | Maki Alpukat | Maki | Langka | 4 / 2 / 2 / 2 | 10 | Koala |
| 13 | Futomaki | Futomaki | Maki | Langka | 4 / 2 / 2 / 2 | 10 | Shiba |
| 14 | Ikura Gunkan | Gunkan Ikura | Maki | Langka | 4 / 2 / 2 / 2 | 10 | Penguin |
| 15 | Dragon Roll | Roll Naga | Maki | Spesial | 8 / 4 / 4 / 4 | 24 | Kodok |
| 16 | Salmon Onigiri | Onigiri Salmon | Onigiri | Umum | 3 / 0 / 1 / 1 | 4 | Beruang |
| 17 | Ume Onigiri | Onigiri Ume | Onigiri | Umum | 3 / 0 / 1 / 1 | 4 | Panda Merah |
| 18 | Tuna Mayo | Tuna Mayo | Onigiri | Umum | 3 / 0 / 1 / 1 | 4 | Kucing |
| 19 | Kombu Onigiri | Onigiri Kombu | Onigiri | Umum | 3 / 0 / 1 / 1 | 4 | Panda |
| 20 | Grilled Onigiri | Onigiri Bakar | Onigiri | Langka | 6 / 0 / 2 / 2 | 10 | Kapibara |
| 21 | Mixed Onigiri | Onigiri Campur | Onigiri | Langka | 6 / 0 / 2 / 2 | 10 | Tanuki |
| 22 | Tenmusu | Tenmusu | Onigiri | Langka | 6 / 0 / 2 / 2 | 10 | Axolotl |
| 23 | Panda Onigiri | Onigiri Panda | Onigiri | Spesial | 12 / 0 / 4 / 4 | 24 | Panda |
| 24 | Ebi Tempura | Tempura Udang | Tempura | Umum | 1 / 1 / 0 / 2 | 4 | Penguin |
| 25 | Yam Tempura | Tempura Ubi | Tempura | Umum | 1 / 1 / 0 / 2 | 4 | Kapibara |
| 26 | Kabocha Tempura | Tempura Labu | Tempura | Umum | 1 / 1 / 0 / 2 | 4 | Hamster |
| 27 | Mushroom Tempura | Tempura Jamur | Tempura | Umum | 1 / 1 / 0 / 2 | 4 | Tanuki |
| 28 | Lotus Tempura | Tempura Teratai | Tempura | Langka | 2 / 2 / 0 / 4 | 10 | Kapibara |
| 29 | Eggplant Tempura | Tempura Terong | Tempura | Langka | 2 / 2 / 0 / 4 | 10 | Panda |
| 30 | Kakiage | Kakiage | Tempura | Langka | 2 / 2 / 0 / 4 | 10 | Hamster |
| 31 | Crab Tempura | Tempura Kepiting | Tempura | Spesial | 4 / 4 / 0 / 8 | 24 | Penguin |
| 32 | Hanami Dango | Hanami Dango | Penutup | Umum | 1 / 0 / 0 / 3 | 4 | Koala |
| 33 | Dorayaki | Dorayaki | Penutup | Umum | 1 / 0 / 0 / 3 | 4 | Rubah |
| 34 | Sakura Mochi | Mochi Sakura | Penutup | Umum | 1 / 0 / 0 / 3 | 4 | Kelinci |
| 35 | Purin | Puding Purin | Penutup | Umum | 1 / 0 / 0 / 3 | 4 | Panda Merah |
| 36 | Ichigo Daifuku | Daifuku Stroberi | Penutup | Langka | 2 / 0 / 0 / 6 | 10 | Kelinci |
| 37 | Taiyaki | Taiyaki | Penutup | Langka | 2 / 0 / 0 / 6 | 10 | Rubah |
| 38 | Matcha Ice | Es Matcha | Penutup | Langka | 2 / 0 / 0 / 6 | 10 | Kodok |
| 39 | Anmitsu | Anmitsu | Penutup | Spesial | 4 / 0 / 0 / 12 | 24 | Panda Merah |
| 40 | Uni Gunkan | Gunkan Uni | Spesial | Langka | 4 / 4 / 2 / 2 | 10 | Berang-berang |
| 41 | Temaki | Temaki | Spesial | Langka | 4 / 4 / 2 / 2 | 10 | Hamster |
| 42 | Chirashi Bowl | Mangkuk Chirashi | Spesial | Langka | 4 / 4 / 2 / 2 | 10 | Tanuki |
| 43 | Seared Salmon | Salmon Bakar | Spesial | Langka | 4 / 4 / 2 / 2 | 10 | Rubah |
| 44 | Rainbow Roll | Roll Pelangi | Spesial | Spesial | 8 / 8 / 4 / 4 | 24 | Koala |
| 45 | Wagyu Nigiri | Nigiri Wagyu | Spesial | Spesial | 8 / 8 / 4 / 4 | 24 | Shiba |
| 46 | Salmon Rose | Mawar Salmon | Spesial | Spesial | 8 / 8 / 4 / 4 | 24 | Beruang |
| 47 | Golden Toro | Toro Emas | Spesial | Spesial | 8 / 8 / 4 / 4 | 24 | Burung Hantu |

## Lampiran B: 16 tamu

| ID | Tamu | Hadir sejak | Tiga menu favorit |
|---|---|---|---|
| 0 | Beruang (Bear) | Awal | Nigiri Salmon, Onigiri Salmon, Mawar Salmon |
| 1 | Kucing (Cat) | Awal | Nigiri Tuna, Nigiri Otoro, Tuna Mayo |
| 2 | Kodok (Frog) | Awal | Maki Timun, Roll Naga, Es Matcha |
| 3 | Kelinci (Rabbit) | Awal | Nigiri Tamago, Mochi Sakura, Daifuku Stroberi |
| 4 | Rubah (Fox) | Lentera Noren | Dorayaki, Taiyaki, Salmon Bakar |
| 5 | Tanuki (Tanuki) | Lentera Noren | Onigiri Campur, Tempura Jamur, Mangkuk Chirashi |
| 6 | Kapibara (Capybara) | Teko Ocha | Onigiri Bakar, Tempura Ubi, Tempura Teratai |
| 7 | Panda (Panda) | Teko Ocha | Onigiri Kombu, Onigiri Panda, Tempura Terong |
| 8 | Shiba (Shiba) | Meja Hinoki | Maki Natto, Futomaki, Nigiri Wagyu |
| 9 | Hamster (Hamster) | Meja Hinoki | Tempura Labu, Kakiage, Temaki |
| 10 | Berang-berang (Otter) | Maneki Neko | Nigiri Udang, Nigiri Kerang, Gunkan Uni |
| 11 | Panda Merah (Red Panda) | Maneki Neko | Onigiri Ume, Puding Purin, Anmitsu |
| 12 | Burung Hantu (Owl) | Bonsai | Nigiri Cumi, Maki Tuna, Toro Emas |
| 13 | Koala (Koala) | Bonsai | Maki Alpukat, Hanami Dango, Roll Pelangi |
| 14 | Penguin (Penguin) | Bendera Koi | Gunkan Ikura, Tempura Udang, Tempura Kepiting |
| 15 | Axolotl (Axolotl) | Bendera Koi | Nigiri Unagi, Roll California, Tenmusu |

## Lampiran C: toko

| Bahan | Isi paket | Harga |
|---|---|---|
| Beras | 5 | 12 |
| Ikan | 3 | 15 |
| Nori | 3 | 10 |
| Topping | 3 | 15 |

| Dekorasi | Harga | Mengundang |
|---|---|---|
| Lentera Noren | 60 | Rubah, Tanuki |
| Teko Ocha | 120 | Kapibara, Panda |
| Meja Hinoki | 200 | Shiba, Hamster + membuka kursi kedua |
| Maneki Neko | 320 | Berang-berang, Panda Merah |
| Bonsai | 480 | Burung Hantu, Koala |
| Bendera Koi | 700 | Penguin, Axolotl |

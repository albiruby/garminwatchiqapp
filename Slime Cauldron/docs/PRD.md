# Product Requirements Document: Slime Cauldron (Garmin Connect IQ Watch App)

## Metadata Dokumen
- **Status:** IMPLEMENTATION-READY
- **Versi:** 0.2.0 (perubahan dari 0.1.0 tercatat di Bagian 14.3)
- **Tanggal Pembaruan:** 2026-12-24
- **Platform:** Garmin Connect IQ Watch App (`watch-app`) dengan `(:glance)` View
- **Mode Operasi:** 100% Offline, On-Watch Only (tanpa akun, tanpa server, tanpa jaringan)
- **Target Audiens:** Developer, Desainer Sprite/Pixel Art, QA, dan AI Coding Agent
- **Skema Label Bukti:** `CONFIRMED` (disepakati pengguna), `ASSUMPTION` (asumsi sementara berbasis konteks proyek sebelumnya), `PROPOSED` (rekomendasi yang perlu persetujuan), `OPEN QUESTION` (keputusan belum final)

## 1. Ringkasan Eksekutif
- **Produk:** Slime Cauldron adalah game koleksi pixel art untuk smartwatch Garmin berlayar bulat AMOLED di mana bezel jam berfungsi sebagai bibir kuali ajaib (*top-down*). Pemain meracik kombinasi bahan dari langkah harian untuk mengoleksi **3.456 slime lucu yang berbeda secara visual** ke dalam SlimeDex. (`CONFIRMED`)
- **Masalah:** Game koleksi di smartwatch biasanya terbatas pada puluhan aset karena keterbatasan RAM dan ukuran paket `.prg` Garmin Connect IQ, sementara sistem gacha acak penuh sering terasa tidak adil bagi pengguna yang mengumpulkan progres dari aktivitas fisik harian. (`PROPOSED`)
- **Proposisi Nilai:** Menggunakan **Modular Layered Pixel Engine** (merakit 4 lapisan komponen pixel art secara real-time) untuk menghadirkan **3.456 slime unik** hanya dari 34 komponen ringan, dipadukan dengan sistem racik 3 slot yang terarah, bebas *failed brew*, dan penyimpanan koleksi ultra-ringkas berbasis *bitmask*. (`PROPOSED`)
- **Hasil yang Diharapkan:** Game koleksi jangka panjang yang terasa segar di setiap sesi 15–30 detik, ringan di memori Garmin, mendukung navigasi tombol maupun sentuh, dan tidak memiliki mekanik hukuman (*zero-punishment*). (`PROPOSED`)
- **Batasan Utama:** 100% offline di jam, tanpa karakter manusia, tanpa menyimpan 1.000+ file PNG terpisah, dan ramah baterai AMOLED. (`CONFIRMED` / `ASSUMPTION`)

## 2. Konteks Produk & Arsitektur 3.456 Slime
### 2.1 Mengapa Modular Layered Pixel Engine?
Menyimpan 1.000+ sprite PNG terpisah tidak layak di Garmin Connect IQ karena batas ukuran paket `.prg`, tabel resource, dan RAM perangkat. Sebagai solusi, setiap slime dirender dinamis dari **4 lapisan visual modular** (`PROPOSED`):
1. **Body Shape / Cetakan (`shapeId: 0..5` — 6 jenis):** Classic Blob, Flat Mochi, Cat-Eared, Tall Pudgy, Star-Base, Jelly Cube.
2. **Element / Warna & Pola Jeli (`elementId: 0..11` — 12 jenis):** Water (gelembung), Fire (bara), Matcha (daun), Berry (bintik), Galaxy (bintang kelip), Honey (tetesan), Ice (kristal), Coffee (buih), Sakura (kelopak), Ghost (putih lembut), Lava (retakan merah), Prism (aksen pelangi).
3. **Topping / Aksesoris Kepala (`toppingId: 0..11` — 12 jenis):** Polos, Kecambah, Jeruk Yuzu, Busa Latte, Mahkota Emas, Topi Penyihir, Bunga Sakura, Jamur Mini, Pita Merah, Kacamata Hitam, Sayap Kecil, Halo Malaikat.
4. **Ekspresi (`expressionId: 0..3` — 4 jenis):** Ceria, Mengantuk, Kedip, Kaget.

**Shiny / Holo** (`isShiny: 0..1`, kilau *sparkle* prosedural & palet aksen berkilau) adalah varian bonus di atas keempat lapisan. Status Shiny dicatat terpisah dan **tidak** dihitung dalam 3.456.

**Total Kombinasi Unik Eksak:**
`6 Bentuk × 12 Elemen × 12 Topping × 4 Ekspresi = 3.456 Slime Unik`.

### 2.2 Bukti & Ketidakpastian
- **CONFIRMED:** Tema *Slime Cauldron*, gaya pixel art lucu, koleksi v1 dikunci di 3.456 slime (6×12×12×4), semua jam bulat AMOLED 360–454 px, bahan dari *Forage Drop* langkah + Shop.
- **ASSUMPTION:** Perangkat acuan desain adalah Garmin Forerunner 165 / 165 Music (390×390 AMOLED), font pixel bergaya Pixelify Sans, lokalisasi EN + ID, dan 100% offline.

## 3. Tujuan, Non-Tujuan & Kriteria Keberhasilan
### 3.1 Tujuan Produk (Objectives)
| ID | Tujuan | Status |
|---|---|---|
| OBJ-001 | Menghadirkan 3.456 slime pixel art yang secara visual mudah dibedakan tanpa melampaui batas memori/storage Garmin Connect IQ. | CONFIRMED |
| OBJ-002 | Menyediakan loop meracik kuali 3 slot yang cepat (15–30 detik), terarah, bebas gagal (*no trash brew*), dan terhubung langsung dengan langkah harian pengguna. | PROPOSED |
| OBJ-003 | Menyediakan navigasi SlimeDex berhirarki (12 Album Elemen) dan sistem Rank Milestone agar progres 3.456 koleksi tetap nyaman dan memuaskan di layar jam bulat. | PROPOSED |
| OBJ-004 | Menyediakan spesifikasi yang self-contained, teruji, dan siap langsung masuk tahap desain komponen sprite serta implementasi Monkey C. | CONFIRMED |

### 3.2 Kriteria Keberhasilan & Rencana Pengukuran
Catatan: Tidak ada metrik bisnis atau angka retensi yang dikarang. Keberhasilan MVP diukur melalui validasi teknis dan fungsional:
- **Keunikan & Integritas Engine (`MEASUREMENT PLAN`):** Seluruh 3.456 `slimeId` (`0..3455`) dapat dirender tanpa crash, tanpa artefak *layer offset*, dan bitmask penyimpanan memetakan setiap ID 1-ke-1 secara deterministik.
- **Kepatuhan Memori (`PROPOSED TARGET`):** Glance view prosedural `< 8 KB` aset tambahan; Watch App bebas *Out-Of-Memory* saat menelusuri seluruh 12 Album SlimeDex dan melakukan 20 kali *brew* beruntun di simulator.
- **Ergonomi Layar Bulat (`MEASUREMENT PLAN`):** Semua aksi (pilih 3 bahan, Brew, buka Album, pin Buddy) dapat dijalankan penuh dengan tombol fisik maupun sentuh tanpa teks terpotong di 390×390 px.

### 3.3 Non-Tujuan (Non-Goals)
- Tidak menyediakan akun, cloud save, trading online antar pemain, atau koneksi internet/BLE.
- Tidak menyertakan sistem pertarungan/RPG (*battle stats*) pada slime di v1; fokus murni pada *brewing & collecting*.
- Tidak menyertakan karakter manusia.
- Tidak mendukung jam layar persegi/MIP memori rendah pada v1 (`ASSUMPTION`).

## 4. Pengguna & Alur Penggunaan
### 4.1 Kelompok Pengguna
- **USR-001 — Pemilik Garmin AMOLED Penyuka Game Koleksi (Provisional):** Suka progres koleksi jangka panjang (*completionist*) yang bisa dimainkan sebentar-sebentar sepanjang hari memakai hasil langkah harian.

### 4.2 Use Case Utama
- **UC-001 — Klaim Bahan dari Langkah Harian:** Pengguna membuka app setelah berjalan/berlari → langkah otomatis dikonversi menjadi *Forage Drops* (bahan acak Elemen/Cetakan/Topping) + *Jelly Coins*.
- **UC-002 — Meracik 3 Slot di Kuali (Brew):** Pengguna memilih 1 Elemen, 1 Cetakan, dan 1 Topping → menekan **BREW** → cairan kuali berubah warna & bergelembung + getaran haptic *blub-blub-POP!* → Slime baru melompat keluar dan langsung tercatat di SlimeDex.
- **UC-003 — Menjelajah SlimeDex & Pasang Buddy:** Pengguna membuka salah satu dari 12 Album Elemen (masing-masing 288 slime) → melihat detail slime yang sudah terbuka → menekan *Pin as Buddy* agar slime tersebut tampil memantul di layar utama dan Glance.
- **UC-004 — Beli Bahan Spesifik / Lucky Charm di Shop:** Pengguna memakai *Jelly Coins* (dari langkah atau duplikat slime) untuk membeli bahan yang kurang atau *Lucky Charm* guna meningkatkan peluang varian **Shiny**.

### 4.3 Alur Pengguna Inti & Pemulihan (Core User Journeys)
- **JNY-001 (Happy Path Brew Baru):** Buka Glance → Masuk Cauldron Main (`SCR-01`) → Klaim "+21 Bahan & +15 Coins dari langkah" (1.500 langkah) → Pilih Elemen, Cetakan, Topping di `SCR-02` → Tekan BREW → Animasi masak + haptic → Layar Reveal (`SCR-03`) menampilkan "NEW SLIME! #0412" → Bitmask tersimpan → Kembali ke `SCR-01`.
- **JNY-002 (Duplikat Slime):** Pengguna meracik kombinasi yang sudah dimiliki → Layar Reveal menampilkan "DUPLICATE! +10 Jelly Coins" (atau menaikkan counter *Brewed Count*) → Tidak ada langkah/bahan yang sia-sia.
- **JNY-003 (Stok Bahan Habis):** Salah satu slot bahan berjumlah `0` → Tombol BREW nonaktif dengan label ringkas "Bahan kurang" dan pintasan cepat ke Shop (`SCR-05`) atau info sisa langkah menuju drop berikutnya.

## 5. Ruang Lingkup Produk (Scope) & Batas MVP
Prioritas menggunakan **MoSCoW** (*Must Have, Should Have, Could Have, Won't Have* di v1).

### 5.1 In Scope (MVP v1)
- **Must Have:** Layar Cauldron Main bulat dengan animasi cairan & gelembung prosedural + Buddy Slime aktif; Modular Layered Pixel Engine untuk 3.456 slime (6 bentuk × 12 elemen × 12 topping × 4 ekspresi) + varian bonus Shiny; sistem racik 3 slot + tombol BREW + layar Reveal dengan haptic; konversi langkah harian ke Bahan & Jelly Coins; penyimpanan bitmask 116 integer (`464 byte`) untuk 3.456 slime + bitmask Shiny berukuran sama; SlimeDex berhirarki 12 Album Elemen; Rak Favorit/Showcase (maks 10 pin + 1 Buddy aktif); Shop bahan dasar & Lucky Charm; sistem 6 Rank Milestone (50, 150, 300, 600, 1.000, 3.456); `(:glance)` prosedural; kontrol tombol + sentuh; lokalisasi EN & ID.
- **Should Have:** Indikator "Belum Pernah Diracik" (tanda bintang kecil/titik pada kombinasi yang belum terbuka saat memilih 3 bahan agar pemain tidak menebak membabi buta); filter album (*All / Discovered / Shiny*); efek waktu (Pagi/Malam) ringan pada probabilitas drop bahan tertentu.
- **Could Have:** Bonus *Daily Streak* (3 hari berturut-turut buka app = 1 Lucky Charm gratis); 3 tema warna bingkai kuali (Besi Klasik, Emas Alkimia, Kristal Malam).

### 5.2 Out of Scope (v1)
- Fitur pertarungan slime, feeding/care stat (lapar/sakit), atau mini-game refleks tambahan.
- Cloud backup, leaderboard, atau transfer slime lewat Bluetooth/Wi-Fi.
- Watch Face terpisah.

### 5.3 Future Scope (Pasca-v1, Bukan Komitmen)
- Ekspansi di atas 3.456 slime (penambahan bentuk & ekspresi koleksi).
- Watch Face pendamping "Slime Buddy Watchface" yang menampilkan Buddy Slime dari aplikasi utama.
- Event musiman offline berbasis kalender lokal.

## 6. Arsitektur Informasi & Inventaris Layar
| Screen ID | Nama Layar | Tujuan Utama | Aksi Utama | Transisi |
|---|---|---|---|---|
| SCR-00 | Cauldron Glance (`(:glance)`) | Cuplikan kuali ngebul + Buddy Slime + progres `X/3456` | Tap / Select untuk buka SCR-01 | → SCR-01 |
| SCR-01 | Main Cauldron | Kuali bulat utama, Buddy Slime memantul, saldo Coins & stok bahan | Pilih aksi: Brew, SlimeDex, Shop, Showcase | → SCR-02, SCR-04, SCR-05, SCR-06, SCR-07 |
| SCR-02 | 3-Slot Mixer | Memilih 1 Elemen, 1 Cetakan, 1 Topping (+ toggle Lucky Charm) & indikator kombinasi baru | Up/Down ubah bahan, Select lanjut slot / BREW | → SCR-03, ↔ SCR-01 |
| SCR-03 | Brew & Reveal | Animasi gelembung kuali + haptic *POP!* + tampilan Slime hasil racikan (New / Duplicate / Shiny) | Pin as Buddy / Brew Again / Close | ↔ SCR-01, SCR-02 |
| SCR-04 | SlimeDex (12 Album) | Daftar 12 Album Elemen (`X/288` tiap album) → grid/list detail slime di dalam album | Pilih Album → scroll slime → Pin / Detail | ↔ SCR-01 |
| SCR-05 | Ingredient Shop | Membeli bahan spesifik (Elemen/Cetakan/Topping) atau Lucky Charm memakai Jelly Coins | Beli item | ↔ SCR-01 |
| SCR-06 | Showcase & Ranks | Menampilkan maks 10 slime favorit (pilih Buddy aktif) + progres 6 Rank Milestone | Set Buddy / Lihat Rank | ↔ SCR-01 |
| SCR-07 | Settings | Haptic On/Off, Bahasa/Info, Reset Save (konfirmasi 2 langkah) | Toggle opsi | ↔ SCR-01 |

## 7. Persyaratan Fungsional (Functional Requirements)

### FR-001 — Modular Layered Slime Renderer (`3.456` Kombinasi) (Must Have)
- **Deskripsi:** Merender slime dari 4 komponen `slimeId` (`shapeId`, `elementId`, `toppingId`, `expressionId`) + penanda `isShiny` secara dinamis menggunakan komponen RLE/bitmap ringan + *palette swap* warna elemen.
- **Perilaku Utama:** Mendukung animasi *idle bounce* 2–4 frame (*squash & stretch*) dengan titik jangkar (*anchor*) topping yang selalu mengikuti gerakan kepala bentuk tubuh terkait.
- **Acceptance Criteria:**
  - **Given** sembarang `slimeId` dari `0` hingga `3455`, **When** fungsi render dipanggil di SCR-01, SCR-03, atau SCR-04, **Then** tubuh, pola elemen, wajah, topping, dan efek Shiny (jika `isShiny == 1`) tergambar presisi tanpa keluar batas kotak sprite dan tanpa crash memori.

### FR-002 — Konversi Langkah Harian ke Bahan & Jelly Coins (Must Have)
- **Deskripsi:** Membaca pertambahan langkah dari `Toybox.ActivityMonitor` dan mengubahnya menjadi *Forage Drops* (paket bahan acak) serta *Jelly Coins*.
- **Aturan Bisnis:** Mengikuti `BR-001`.
- **Edge Case:** Pergantian tanggal tengah malam (langkah lebih kecil dari `lastRecordedSteps`) dihitung dari `0`; nilai `steps == null` ditangani aman sebagai 0 delta.
- **Acceptance Criteria:**
  - **Given** pengguna menambah 600 langkah sejak terakhir buka app di hari yang sama, **When** app dibuka, **Then** sistem menambahkan 3 *Forage Drops* (rasio 200 langkah/drop) dan +6 Jelly Coins (rasio 100 langkah/coin), lalu menampilkan ringkasan klaim singkat.

### FR-003 — Sistem Racik 3 Slot & Indikator Resep Baru (Must Have)
- **Deskripsi:** Pemain memilih 1 Elemen, 1 Cetakan, dan 1 Topping dari stok yang dimiliki, lalu mengeksekusi **BREW**.
- **Perilaku Utama:** Sebelum menekan BREW, UI menampilkan berapa dari 4 ekspresi kombinasi 3 bahan tersebut yang sudah tercatat di SlimeDex (membantu perburuan 3.456 koleksi tanpa menebak buta). Setelah BREW, stok ketiga bahan masing-masing berkurang 1.
- **Acceptance Criteria:**
  - **Given** stok Elemen, Cetakan, dan Topping terpilih masing-masing `>= 1`, **When** pengguna menekan BREW, **Then** stok ketiganya berkurang 1, animasi masak + haptic berjalan, dan hasil deterministik (`shapeId`, `elementId`, `toppingId`) + ekspresi (`BR-009`) + roll Shiny ditampilkan di SCR-03.

### FR-004 — Mekanik Varian Shiny & Lucky Charm (Must Have)
- **Deskripsi:** Setiap proses BREW memiliki peluang dasar menghasilkan varian **Shiny** (`isShiny = 1`), yang dapat ditingkatkan menggunakan item **Lucky Charm** dari Shop.
- **Aturan Bisnis:** Mengikuti `BR-004` (peluang dasar 10%, naik menjadi 50% jika Lucky Charm dipakai; sistem *pity*: setelah 10 kali brew tanpa Shiny, brew berikutnya dijamin Shiny dan tidak memakan Lucky Charm).
- **Acceptance Criteria:**
  - **Given** `nonShinyStreak` mencapai 10, **When** pengguna melakukan BREW berikutnya, **Then** sistem menghasilkan varian `isShiny = 1` dan mereset `nonShinyStreak = 0`.

### FR-005 — Penanganan Duplikat Tanpa Hukuman (Must Have)
- **Deskripsi:** Jika `slimeId` hasil racikan sudah berstatus terbuka di bitmask (dan bukan Shiny pertamanya), sistem mengonversi duplikat tersebut menjadi **Jelly Coins** (lebih besar untuk duplikat Shiny).
- **Acceptance Criteria:**
  - **Given** `slimeId` sudah bernilai `1` di bitmask, **When** hasil BREW menghasilkan ID yang sama, **Then** status koleksi tidak berubah, saldo Jelly Coins bertambah sesuai `BR-005`, dan SCR-03 menampilkan label "Duplicate → +Coins".

### FR-006 — SlimeDex Berhirarki 12 Album Elemen (Must Have)
- **Deskripsi:** Menampilkan koleksi 3.456 slime yang dikelompokkan dalam 12 Album Elemen (masing-masing 288 slime = 72 resep × 4 ekspresi). Satu halaman album = satu resep dengan keempat ekspresinya.
- **Perilaku Utama:** Menampilkan progres per album (`24/288`) dan progres global (`312/3456`). Slime yang belum ditemukan tampil sebagai siluet/tanda tanya dengan label nama Elemen+Bentuk atau terkunci rapi.
- **Acceptance Criteria:**
  - **Given** pengguna membuka SCR-04 dan memilih Album "Galaxy", **When** pengguna menggulir daftar slime, **Then** hanya 288 entri Galaxy yang dimuat/dirender secara dinamis (lazy rendering per halaman/viewport) tanpa lag atau crash memori.

### FR-007 — Showcase Favorit, Buddy Slime & Rank Milestone (Must Have)
- **Deskripsi:** Pemain dapat menyimpan hingga 10 slime favorit di Showcase, memilih 1 di antaranya sebagai **Buddy Slime** yang tampil di SCR-01 dan Glance, serta membuka 6 gelar **Rank Milestone** berdasarkan total slime unik yang terkumpul.
- **Acceptance Criteria:**
  - **Given** pengguna menekan "Pin as Buddy" pada slime `#0412` di SCR-03 atau SCR-04, **When** pengguna kembali ke SCR-01 dan Glance (`SCR-00`), **Then** slime `#0412` tampil sebagai Buddy aktif dan tetap bertahan setelah app ditutup dan dibuka lagi.

### FR-008 — Ingredient Shop (Must Have)
- **Deskripsi:** Memungkinkan pemain membeli bahan spesifik (Elemen, Cetakan, Topping) atau Lucky Charm menggunakan Jelly Coins agar pemain dapat menargetkan sisa koleksi yang belum lengkap.
- **Acceptance Criteria:**
  - **Given** saldo Jelly Coins mencukupi harga item, **When** pengguna mengonfirmasi pembelian, **Then** saldo berkurang sesuai harga dan stok bahan/Lucky Charm langsung bertambah serta tersimpan di Storage.

### FR-009 — Glance View Prosedural (`(:glance)`) (Must Have)
- **Deskripsi:** Menampilkan visual ringkas kuali ngebul + siluet/mini Buddy Slime secara prosedural beserta progres `X/3456` dan indikator jika ada *Forage Drops* siap klaim.
- **Acceptance Criteria:**
  - **Given** pengguna melihat Glance di daftar widget, **When** Glance dirender, **Then** tidak memuat bitmap besar, RAM tetap dalam batas Glance, dan mengetuk/Select langsung membuka SCR-01.

### FR-010 — Pengaturan & Lokalisasi EN/ID (Must Have)
- **Deskripsi:** Toggle Haptic On/Off, Reset Save dengan konfirmasi 2 tahap, dan dukungan string bahasa Inggris (`resources/strings/strings.xml`) serta Indonesia (`resources-ind/strings/strings.xml`).
- **Acceptance Criteria:**
  - **Given** bahasa sistem jam adalah Bahasa Indonesia, **When** aplikasi dibuka, **Then** seluruh nama Elemen, Bentuk, Topping, Menu, dan Rank tampil dalam Bahasa Indonesia tanpa terpotong di layar 390×390 px.

## 8. Aturan Bisnis & Formula Domain (Business Rules)
| Rule ID | Aturan | Detail & Formula (`PROPOSED`) |
|---|---|---|
| BR-001 | Konversi Langkah | `dropsEarned = floor((deltaSteps + carryDropSteps) / 200)`; `coinsEarned = floor((deltaSteps + carryCoinSteps) / 100)`. Setiap 1 Drop memberi 3 bahan acak (1 Elemen + 1 Cetakan + 1 Topping). Reset tengah malam mengatur `lastRecordedSteps = 0`. |
| BR-002 | Pemetaan `slimeId` Eksak | `slimeId = (((elementId * 6) + shapeId) * 12 + toppingId) * 4 + expressionId`. Rentang valid: `0..3455` (3.456 ID unik). |
| BR-003 | Penyimpanan Bitmask Aman | Disimpan dalam array `116` integer, masing-masing memakai **30 bit** (`115 × 30 + 6 = 3.456` bit) untuk menghindari masalah *sign bit* 32-bit di Monkey C: `wordIdx = slimeId / 30`, `mask = 1 << (slimeId % 30)`. Status Shiny memakai array kedua dengan bentuk yang sama. |
| BR-004 | Peluang Shiny & Pity | Peluang dasar Shiny = `10%`; dengan Lucky Charm = `50%`. Jika `nonShinyStreak >= 10`, brew berikutnya dijamin `isShiny = 1` lalu streak reset ke `0`. Lucky Charm tidak terpakai saat Shiny sudah dijamin. |
| BR-005 | Reward Duplikat | Duplikat Normal = `+10 Jelly Coins`; Duplikat Shiny = `+30 Jelly Coins`. Slime baru pertama kali = `+15 Jelly Coins` (Normal) atau `+40 Jelly Coins` (Shiny). Shiny pertama dari slime yang sudah dimiliki dihitung baru (`+40`). |
| BR-006 | Rank Milestone | 6 tingkatan: Apprentice (`50`), Brewer (`150`), Alchemist (`300`), Sage (`600`), Grandmaster (`1.000`), Slime Sovereign (`3.456` — 100% Complete). |
| BR-007 | Zero-Punishment | Bahan tidak pernah busuk, slime tidak pernah mati/kabur, dan tidak ada *Failed Brew*. |
| BR-008 | Inventaris Awal Pemain Baru | Instalasi pertama memberi paket awal: 3 bahan acak tiap kategori (9 bahan) + 30 Jelly Coins agar pemain langsung bisa melakukan minimal 3× BREW di sesi pertama tanpa menunggu langkah. |
| BR-009 | Pemilihan Ekspresi | Acak di antara ekspresi yang **belum** dimiliki untuk kombinasi 3 bahan itu, sehingga satu resep lengkap dalam 4 brew. Jika keempatnya sudah dimiliki, hasil Shiny mendahulukan ekspresi yang belum punya Shiny; selain itu acak merata. |
| BR-010 | Harga Shop | Bahan apa pun = `30 Jelly Coins`; Lucky Charm = `60 Jelly Coins`. Satu brew baru rata-rata memberi 18,6 koin (maks. 40), jadi membeli 3 bahan (90) tidak pernah bisa berputar gratis. |
| BR-011 | Efek Waktu (Should Have) | Bobot drop elemen ×2: pagi `05.00–10.59` untuk Matcha, Coffee, Sakura; malam `19.00–04.59` untuk Galaxy, Ice, Ghost. |
| BR-012 | Daily Streak (Could Have) | Setiap 3 hari berturut-turut membuka app = `+1 Lucky Charm`, lalu hitungan mulai lagi dari 0. |

## 9. Spesifikasi Visual, Modular Sprite Engine & Ergonomi Garmin
- **Arah Visual (`PROPOSED`):** 100% pixel art retro cerah di atas latar kuali gelap (kontras tinggi & hemat daya di AMOLED). Ukuran kanvas logis slime `32×32` (skala blok bulat 2–5 px mengikuti ukuran layar).
- **Struktur Komponen Modular (34 Aset Kecil, rincian di `docs/KATALOG.md`):**
  - 6 bentuk tubuh (masing-masing 2 frame *squash & stretch* + 1 *highlight* jeli) dalam format RLE / indeks palet dinamis (warna utama, warna bayangan, warna *outline*, warna *specular*).
  - 12 pola tekstur/efek elemen prosedural (titik bintang, gelembung, daun, retakan lava) yang digambar di dalam area tubuh.
  - 12 topping RLE/pixel kecil (`12×12` atau `16×16`) dengan tabel koordinat `(anchorX, anchorY)` per bentuk tubuh dan per frame bounce.
  - 4 ekspresi wajah pixel sederhana (mulut selalu berbeda agar terbaca di balik Kacamata Hitam) (digambar langsung via `dc.fillRectangle` agar super ringan dan tajam).
- **Tipografi (`ASSUMPTION`):** Custom bitmap font pixel (**Pixelify Sans** terfilter glyph, dengan 2, 5, 7, B, E, G, Z digambar ulang agar angka tidak rancu) dalam 3 ukuran (Judul, Body, Micro-HUD), selalu diukur dengan `dc.getTextWidthInPixels`.
- **Animasi & Daya:** 4–6 FPS (`Timer` 180–250 ms) hanya saat SCR-01 atau SCR-03 aktif; seluruh `Timer` wajib dihentikan di `onHide()`.
- **Kontrol Hybrid (Tombol + Sentuh):** `UP/DOWN` (atau swipe) untuk memilih bahan/album, `SELECT/START` (atau tap) untuk konfirmasi/BREW, `BACK` (atau swipe kanan) untuk kembali.
- **Safe Zone Layar Bulat:** Margin aman atas/bawah minimal 12% dari diameter layar agar HUD progres `X/3456` dan tombol aksi tidak terpotong lengkungan bezel.

## 10. Persyaratan Data & Persistensi Lokal
### 10.1 Sumber Data
- `Toybox.ActivityMonitor` (Read-Only): `steps` harian.
- `Toybox.Time.Gregorian` / `System.getClockTime()`: Tanggal lokal untuk reset harian dan opsional bonus waktu.
- `Toybox.Application.Storage`: Penyimpanan state game lokal.

### 10.2 Skema Storage (`DR-001`..`DR-006`)
- **DR-001 (Schema Version):** `schemaVersion` (Integer, mulai `1`).
- **DR-002 (Economy & Steps):** `jellyCoins`, `lastStepDate` (`YYYY-MM-DD`), `lastRecordedSteps`, `carryDropSteps`, `carryCoinSteps`, `nonShinyStreak`, `luckyCharms`.
- **DR-003 (Inventory):** `elementStock` (array 12 int), `shapeStock` (array 6 int), `toppingStock` (array 12 int).
- **DR-004 (Collection Bitmask):** `slimeBitmask` (array 116 int × 30 bit = 3.456 slime, ~464 byte), `shinyBitmask` (bentuk sama) + `totalDiscoveredCount` (cache int agar tidak perlu menghitung bit di setiap frame).
- **DR-005 (Showcase & Buddy):** `buddySlimeId` (int `-1` jika belum ada, atau `0..3455`), `showcaseIds` (array maks 10 int).
- **DR-006 (Preferences):** `hapticEnabled` (Boolean, default `true`), `cauldronTheme` (int `0..2`), `streakDays` (int `0..2`).

### 10.3 Integritas & Privasi
- Tidak ada data pengguna yang keluar dari jam.
- Jika field Storage rusak/`null`, sistem melakukan fallback aman per field tanpa menghapus bitmask koleksi yang masih valid.

## 11. Kompatibilitas Garmin Connect IQ & Batasan Teknis
- **Tipe Aplikasi:** `watch-app` dengan `(:glance)` view. (`CONFIRMED`)
- **Perangkat Acuan Desain (`ASSUMPTION`):** Garmin Forerunner 165 / 165 Music (`fr165`, `fr165m`, 390×390 bulat AMOLED).
- **Target Perangkat v1 (`CONFIRMED`):** Semua jam bulat AMOLED 360–454 px (mis. FR265/265s, FR965, Venu 3, Epix Pro, Fenix 8 AMOLED; daftar lengkap di `manifest.xml`), ditambah satu model 466 px (DEC-010), dengan koordinat relatif terhadap `dc.getWidth()`/`dc.getHeight()`. Seluruh product ID wajib diverifikasi terhadap SDK terpasang.
- **Minimum API Level (`PROPOSED`):** `4.2.0` (diverifikasi ulang terhadap target perangkat & SDK saat setup proyek).
- **Izin (Least Privilege):** Hanya izin minimum yang dibutuhkan (tanpa `Positioning`, `Communications`, `SensorHistory`, atau `FitContributor`).
- **Optimasi Memori:** Tidak memuat seluruh 3.456 objek slime ke RAM. Slime hanya di-decode dari integer `slimeId` tepat saat akan digambar (on-the-fly rendering).

## 12. Persyaratan Non-Fungsional (NFR)
| ID | Kategori | Persyaratan Terukur | Status |
|---|---|---|---|
| NFR-001 | Performa | Render SCR-01 & SCR-03 stabil 4–6 FPS; perpindahan item di SlimeDex `< 100 ms` tanpa lag. | PROPOSED |
| NFR-002 | Memori | Total data koleksi 3.456 slime + Shiny `< 1 KB` di Storage (`2 × 464 byte`); Glance view `< 8 KB` aset tambahan; bebas OOM saat scroll 12 album. | PROPOSED |
| NFR-003 | Baterai | Semua `Timer` dan haptic berhenti di `onHide()`; tanpa background service aktif terus-menerus. | MUST HAVE |
| NFR-004 | Reliabilitas | Setiap hasil BREW dan pembelian Shop langsung ditulis ke `Storage` agar progres tidak hilang jika app tertutup mendadak. | MUST HAVE |
| NFR-005 | Privasi | 100% offline, tanpa izin jaringan, tanpa analitik pihak ketiga. | CONFIRMED |
| NFR-006 | Maintainability | Modul `SlimeCodec`, `BitmaskStore`, `BrewEngine`, dan `StepEconomy` dipisah dari `View` agar dapat diuji otomatis via `Toybox.Test`. | PROPOSED |

## 13. Strategi Pengujian & Kriteria Penerimaan Rilis
### 13.1 Pemetaan Pengujian
- **Unit Test (`Toybox.Test`):**
  - Verifikasi bijective mapping `encode(e, s, t, x) ↔ decode(slimeId)` untuk seluruh 3.456 nilai (`0..3455`).
  - Verifikasi `BitmaskStore` set/get/count pada batas kata (`slimeId = 0, 29, 30, 59, 3455`) tanpa *overflow/sign-bit bug*.
  - Verifikasi `BR-001` (steps carry, reset tengah malam, `null` steps), `BR-004` (brew ke-11 setelah 10 tanpa Shiny), dan `BR-005` (duplikat → coins).
- **Simulator Test (Connect IQ Simulator):** Uji di `fr165` (wajib) dan profil 360, 416, 454 px: audit Memory Viewer saat membuka Glance, 20× BREW, dan scroll seluruh Album SlimeDex; uji navigasi tombol penuh & sentuh penuh; uji lokalisasi EN & ID.
- **Physical Device Test:** Uji di jam fisik untuk merasakan ketajaman pixel modular, keseimbangan warna AMOLED, rasa haptic *blub-blub-POP!*, dan kenyamanan scroll Album.

### 13.2 Release Blockers
- Tabrakan ID atau bitmask korup yang menyebabkan slime salah terbuka/tertimpa.
- Crash OOM di Glance atau saat membuka Album SlimeDex.
- Teks/tombol terpotong bezel bulat pada bahasa EN atau ID.
- Timer animasi tetap berjalan setelah keluar dari aplikasi.

## 14. Risiko, Asumsi, Keputusan & Pertanyaan Terbuka
### 14.1 Register Risiko
| Risk ID | Risiko | Dampak | Mitigasi |
|---|---|---|---|
| RISK-001 | Kombinasi modular terasa "mirip-mirip" kalau cuma ganti warna | Daya tarik koleksi 3.456 turun | Bedakan siluet 6 bentuk secara tegas, tambahkan pola elemen unik di dalam jeli, dan buat 12 topping ikonik dengan warna kontras. |
| RISK-002 | Pemain bosan karena koleksi 3.456 terasa terlalu jauh | Retensi turun | Pasang 6 Rank Milestone mulai dari 50 slime + indikator "Belum Pernah Diracik" di Mixer + Shop bahan spesifik. |
| RISK-003 | Bug bitwise 32-bit signed integer di Monkey C | Data SlimeDex rusak | Gunakan skema 30-bit per integer (`BR-003`) dan wajibkan unit test batas kata. |
| RISK-004 | Offset topping meleset di salah satu bentuk tubuh | Visual berantakan | Definisikan tabel anchor `(anchorX, anchorY)` eksplisit per `shapeId` dan per frame bounce. |

### 14.2 Register Asumsi
- **ASM-001:** Perangkat acuan desain adalah Forerunner 165 / 165m (390×390 AMOLED).
- **ASM-002:** Font menggunakan custom bitmap font Pixelify Sans (atau pixel font sejenis) dengan EN + ID.
- **ASM-003:** Game 100% gratis dan offline tanpa IAP/backend.

### 14.3 Keputusan Produk (Decision Log)
- **DEC-001:** Menggunakan Modular Layered Pixel Engine alih-alih 1.000+ file PNG — Status: **Proposed**.
- **DEC-002:** Menggunakan sistem racik 3 slot (Elemen × Cetakan × Topping) tanpa *failed brew* — Status: **Proposed**.
- **DEC-003:** Menyimpan progres 3.456 slime dalam bitmask 116 integer (30 bit/int) — Status: **Proposed**.
- **DEC-004:** Koleksi v1 = 3.456 slime (6 Bentuk × 12 Elemen × 12 Topping × 4 Ekspresi) — Status: **Confirmed** (2026-12-24). Bentuk ke-6 = Jelly Cube — **Proposed**.
- **DEC-005:** v1 mendukung semua jam bulat AMOLED 360–454 px — Status: **Confirmed** (2026-12-24).
- **DEC-006:** Bahan didapat dari *Forage Drop* langkah + Shop — Status: **Confirmed** (2026-12-24).
- **DEC-007:** Shiny tetap ada sebagai varian bonus dengan bitmask sendiri, di luar hitungan 3.456 — Status: **Proposed**.
- **DEC-008:** Aturan ekspresi (BR-009) dan harga Shop (BR-010) — Status: **Proposed**. Simulasi 8.000 langkah/hari: koleksi lengkap ~69 hari; dengan ekspresi acak murni ~152 hari.
- **DEC-009:** Lima ambang rank pertama dipertahankan; hanya rank terakhir yang mengikuti total baru — Status: **Proposed**.
- **DEC-010:** `fenix9pro51mm` (466 px) ikut didukung karena termasuk "semua jam bulat AMOLED", walau di luar rentang 360–454 px — Status: **Proposed**.

### 14.4 Pertanyaan Terbuka (Open Questions)
1. **[TERJAWAB] Target Jumlah Koleksi Final:** 3.456 slime → DEC-004.
2. **[TERJAWAB] Cakupan Perangkat v1:** semua jam bulat AMOLED → DEC-005.
3. **[TERJAWAB] Mekanisme Dapat Bahan:** *Forage Drop* langkah + Shop → DEC-006.
4. **[DEFERRABLE] Nama Final Aplikasi:** memakai **Slime Cauldron** sampai diputuskan lain.
5. **[DEFERRABLE] Langkah di hari app tidak dibuka:** hangus, karena konversi hanya membaca langkah hari ini. Perlu ikut diklaim atau dibiarkan?

## 15. Handoff Implementasi & Rencana Fase
### 15.1 Aturan Handoff untuk AI Coding Agent
- Jangan mengarang API Connect IQ atau menyimpan ratusan file PNG terpisah; wajib gunakan arsitektur komponen modular + *palette swap*.
- Pisahkan modul logika (`SlimeCodec`, `BitmaskStore`, `StepEconomy`, `BrewEngine`, `StorageManager`) dari layer UI (`CauldronView`, `MixerView`, `RevealView`, `SlimeDexView`, `CauldronGlanceView`).
- Simpan seluruh string UI di `resources/strings/` dan `resources-ind/strings/`.
- Laporkan status kompilasi `monkeyc`, uji unit `Toybox.Test`, uji simulator, dan uji perangkat fisik secara jujur dan terpisah.

### 15.2 Fase Implementasi (Usulan)
- **Fase 0 — Penguncian Desain & Katalog Komponen:** Finalisasi Open Questions, daftar eksak 6 Bentuk, 12 Elemen (palet hex + pola), 12 Topping (RLE 12×12/16×16), 4 Ekspresi, dan tabel anchor.
- **Fase 1 — Core Engine & Unit Test:** Implementasi `SlimeCodec`, `BitmaskStore` (116×30-bit), `StepEconomy`, `BrewEngine`, `StorageManager`, dan lulus seluruh unit test `Toybox.Test`.
- **Fase 2 — Modular Renderer, Kuali Utama & Glance:** Implementasi renderer 4-layer, animasi bounce + gelembung prosedural, Buddy Slime, dan `(:glance)` view.
- **Fase 3 — Mixer 3 Slot, Reveal, SlimeDex 12 Album, Shop & EN/ID:** Implementasi seluruh layar, haptic brew, indikator kombinasi baru, Showcase, Rank Milestone, dan lokalisasi.
- **Fase 4 — QA Simulator, Audit Memori & Uji Perangkat Fisik:** Audit Memory Viewer, uji seluruh batas bitmask & edge case, polish visual, dan ekspor `.iq`.

## 16. Status Kesiapan PRD
- **Status Saat Ini:** `IMPLEMENTATION-READY`
- **Langkah Berikutnya:** Implementasi Fase 0–4 sesuai Bagian 15.2. Status verifikasi ada di `README.md`.

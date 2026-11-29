> **Historical planning document.** The shipped v1.0 uses the minimal Watch-First model: 7 surfaces, Coins only, 2 encounter types plus a Rare modifier, generated 32x32 run sprites and the Night Forest palette. Sections describing XP, quests, achievements, Spore Lab, Sanctuary or the Vibrant Storybook palette are superseded. See `GAMEPLAY.md`, `docs/STYLE-BIBLE.md` and `docs/FINAL-REPORT.md`.

# MUSHROOM TALES : Implementation Plan v1.0

Nov 27, 2026 · @albos

## 1. Ringkasan dan keputusan terkunci

MUSHROOM TALES dibangun sebagai satu Connect IQ device app untuk Garmin Forerunner 165, dengan tiga arah yang sudah dikunci: Forest Explorer, Mystical Pixel Art, dan fitness berbasis ekspedisi. Game selalu bisa dimainkan tanpa olahraga; aktivitas hanya mempercepat dan memperkaya progression.

| Keputusan | Pilihan terkunci | Alasan |
| --- | --- | --- |
| Gameplay | Forest Explorer: jelajah biome, temukan jamur, buka wilayah | Berbeda dari FISH TANK (merawat hewan); loop-nya pendek dan cocok untuk jam tangan |
| Art direction | Mystical Pixel Art: gelap, bioluminescent | Layar AMOLED FR165 membuat warna terang di latar gelap tampil kuat dan hemat daya |
| Fitness | Exploration-based: aktivitas menghasilkan Expedition Points (EP), discovery tetap lewat gameplay | Aktivitas fisik punya makna tematis tanpa memaksa pemain berolahraga |
| Koneksi | Offline-first, tanpa GPS, tanpa internet | Hemat baterai dan tidak bergantung pada ponsel |
| Target rilis | v1.0: 5 biome, 60 spesies, 5 rarity, 4 resource | Sesuai target scope final yang Anda setujui |
| Konten | Semua spesies adalah fungi fantasi | Tidak ada klaim identifikasi atau keamanan konsumsi jamur nyata |

**Prinsip desain yang mengikat semua keputusan berikutnya**

- Satu interaksi selesai dalam 30–90 detik; tidak ada input cepat atau gerakan kompleks.
- Layar utama menampilkan hutan dan karakter, bukan dashboard angka.
- Setiap fitur harus jalan lewat touchscreen dan tombol fisik.
- Setiap batas memori dan baterai diukur di simulator dan di perangkat sebelum konten ditambah.

**Catatan penyelarasan dengan draft sebelumnya.** Draft v0.1 menyebut 3 biome dan 30 spesies serta menunda breeding; ringkasan terakhir menaikkan target ke 5 biome, 60 spesies, dan menambah Spore Laboratory. Rencana ini memakai target 5/60, tetapi Spore Laboratory dibatasi pada resep tetap (tanpa genetika), dan jumlah spesies dikunci lewat gerbang G2 di roadmap (bagian 10).

## 2. Scope v1.0

v1.0 mencakup 12 fitur inti; semua yang membutuhkan jaringan, simulasi kompleks, atau konten live ditunda ke v1.1+.

| Fitur | Batas scope v1.0 |
| --- | --- |
| Biome | 5, dengan data siap menambah lebih banyak |
| Spesies | 60 fungi fantasi (12 per biome), 5 rarity |
| Encounter | 4 tipe interaksi: Common Find, Pattern Match, Spore Trail, Treasure Spot; Rare Encounter memakai animasi khusus di atas tipe yang sama |
| MycoDex | Halaman per biome, status ditemukan/belum, progress, reward per halaman |
| Expedition | Satu ekspedisi aktif per biome, 600 EP per jalur (angka awal, dapat di-tuning) |
| Spore Laboratory | Kombinasi dua jenis spora dengan 10 resep tetap, tanpa genetika |
| Forest Sanctuary | Grid display 12 slot, sekitar 20 dekorasi |
| Equipment | 4 item: Lantern, Specimen Basket, Field Compass, Magnifying Glass |
| Quest dan achievement | 3 daily, 3 weekly, sekitar 25 achievement/badge |
| Integrasi aktivitas | Langkah, jarak, dan active minutes harian dari ActivityMonitor |
| Save dan tutorial | Penyimpanan lokal, onboarding 5 layar |

**Di luar scope v1.0:** breeding atau genetika jamur, cuaca real-time, GPS dan peta, leaderboard atau fitur sosial, sinkronisasi ke ponsel, in-app purchase, dan mini-game yang menuntut refleks cepat.

## 3. Batasan platform dan sumber data aktivitas

Aplikasi hanya boleh memakai data yang benar-benar disediakan Connect IQ; ia tidak bisa membaca riwayat Garmin Connect atau daftar aktivitas lari secara langsung. Mekanisme EP karena itu dibangun dari selisih (delta) data harian yang bisa dibaca saat aplikasi dibuka.

**Sumber data dan cara pemakaian**

| Data | API Connect IQ (verifikasi di SDK target) | Dipakai untuk |
| --- | --- | --- |
| Langkah dan jarak hari ini | `ActivityMonitor.getInfo()` | Delta EP sejak pembukaan terakhir |
| Active minutes hari ini | `ActivityMonitor.getInfo().activeMinutesDay` | Bonus EP untuk aktivitas intensitas sedang/tinggi |
| Riwayat harian (sekitar 7 hari) | `ActivityMonitor.getHistory()` | Menutup hari-hari yang terlewat saat aplikasi tidak dibuka |
| Jam lokal | `System.getClockTime()` dan `Time.now()` | Spesies nokturnal, reset quest harian |
| Penyimpanan | `Application.Storage` | Save game lokal |

**Konsekuensi desain**

- Lari tidak dideteksi sebagai "aktivitas lari"; ia terbaca sebagai lonjakan langkah, jarak, dan active minutes. Bonus lari dihitung dari active minutes, bukan dari tipe aktivitas.
- Penanda anti-klaim ganda: simpan `lastDayKey`, `lastSteps`, `lastDistance`, `lastActiveMin`. EP hanya dari delta positif; saat hari berganti, baseline di-reset.
- Batas harian EP (soft cap) mencegah eksploitasi, misalnya setelah jam direset atau data aneh dari sensor.
- Aplikasi tidak berjalan saat aktivitas direkam. Ekspedisi bergerak ketika pemain membuka game, jadi UI harus menampilkan "EP yang baru diklaim" sebagai momen reward.
- Data field atau widget pendamping ditunda; semuanya ada di satu device app agar sederhana.

**Hal yang wajib diverifikasi di M0** (nilai tidak diasumsikan dari memori):

1. API level dan fitur Connect IQ yang didukung `fr165` dan `fr165m` di SDK Manager.
2. Batas memori aplikasi untuk tipe device app di FR165 (baca dari simulator dan `devices.json`).
3. Batas ukuran dan jumlah key `Application.Storage`.
4. Permission manifest yang dibutuhkan untuk `ActivityMonitor` dan `Storage`.
5. Perilaku `onUpdate`, timer animasi, dan mode hemat daya saat layar mati atau dimmed.

## 4. Arsitektur aplikasi

Aplikasi dibagi tiga lapisan: UI yang hanya mengirim event, logika game murni yang menghitung hasil, dan lapisan data yang membungkus semua akses ke Garmin API. Pemisahan ini membuat EP, rarity, pity, dan migrasi save bisa diuji tanpa UI.

&#91;embedded content: arsitektur · 3 lapisan, 12 modul\]

UI hanya mengirim event ke logika murni; akses ActivityMonitor, Storage, dan jam dibungkus di lapisan data supaya logika bisa diuji tanpa simulator.

### 4.1 State machine layar

- **Boot:** muat save, migrasi jika versi lama, klaim EP dari delta aktivitas.
- **Onboarding:** hanya pada peluncuran pertama (5 layar).
- **Forest (home):** titik asal; dari sini menuju Expedition, MycoDex, Sanctuary, Journal, Spore Laboratory, dan Shop.
- **Encounter:** dibuka dari tiket; selesai menuju layar Reward lalu kembali ke Forest.
- **Modal:** dialog kecil (konfirmasi pembelian, detail spesies) yang tidak mengubah state utama.

### 4.2 Struktur proyek

```text
mushroom-tales/
  manifest.xml
  monkey.jungle
  source/
    App.mc                  AppBase, inisialisasi
    core/                   StateMachine, Events
    logic/                  ExpeditionEngine, EncounterEngine,
                            CollectionService, EconomyService, QuestService
    platform/               ActivityAdapter, SaveManager, TimeService
    ui/                     ForestView, ExpeditionView, EncounterView,
                            MycoDexView, SanctuaryView, JournalView,
                            LabView, ShopView, Input
    render/                 SpriteManager, Animator
  resources/
    data/                   spesies, biome, quest, resep, item
    drawables/              sprite sheet per biome, ikon UI
    strings/                teks UI dan lore
  tests/                    unit test logika (EP, cap, pity, migrasi)
```

## 5. Spesifikasi gameplay

Loop utamanya enam langkah: pilih ekspedisi, kumpulkan EP, picu encounter, lakukan discovery, catat ke MycoDex, lalu pakai reward untuk unlock. Semua angka di bawah adalah nilai awal untuk balancing, disimpan di tabel data agar mudah diubah tanpa mengubah logika.

### 5.1 Expedition Points (EP)

| Sumber | Aturan awal | Catatan |
| --- | --- | --- |
| Langkah | 1 EP per 40 langkah | Dihitung dari delta sejak pembukaan terakhir |
| Jarak | 1 EP per 50 meter, tanpa dobel hitung dengan langkah | Pakai nilai yang lebih besar dari dua sumber per interval, bukan jumlah keduanya |
| Active minutes | +2 EP per menit moderat, +4 EP per menit vigorous | Menjadi bonus "lari" tanpa mendeteksi tipe aktivitas |
| Soft cap harian | Penuh sampai 800 EP, setelahnya 25% | Reset saat hari lokal berganti |
| Tanpa olahraga | 20 EP per hari dari "daily trek" yang diklaim sekali | Memastikan game tetap berjalan |

### 5.2 Ekspedisi dan milestone

| EP | Kejadian |
| --- | --- |
| 0 | Mulai jalur |
| 100 | Encounter pertama |
| 250 | Discovery point |
| 400 | Treasure Spot |
| 600 | Jalur selesai, reward Coins dan peluang spesies langka |

Milestone memberi "tiket encounter" yang disimpan, sehingga pemain tidak kehilangan kesempatan jika tidak membuka game saat milestone tercapai. Tiket menumpuk sampai 5.

### 5.3 Tipe encounter

| Encounter | Interaksi | Input |
| --- | --- | --- |
| Common Find | Tap atau tekan tombol untuk mengumpulkan | 1 input |
| Pattern Match | Pilih 1 dari 3 bentuk atau pola yang cocok dengan petunjuk | Sentuh atau tombol atas/bawah + konfirmasi |
| Spore Trail | Ikuti urutan 3–4 simbol sederhana, tanpa batas waktu | Sentuh atau tombol |
| Treasure Spot | Pilih 1 dari 3 lokasi | Sentuh atau tombol |
| Rare Encounter | Salah satu tipe di atas dengan animasi dan reward khusus | Sama seperti tipe dasar |

Tidak ada timer ketat dan tidak ada kegagalan keras: jawaban salah hanya mengurangi bonus Spore Dust, bukan membatalkan discovery. Hal ini penting karena pemain mungkin sedang berjalan.

### 5.4 Discovery condition dan rarity

| Kondisi | Hasil |
| --- | --- |
| Ekspedisi pertama | Spesies pemula pasti muncul |
| Milestone EP | Spesies khas biome |
| Sesi malam (jam lokal 19:00–05:00) | Varian nokturnal |
| Melengkapi koleksi biome | Spesies tersembunyi |
| Daily quest | Spesimen khusus |
| Rare Encounter | Peluang Epic atau Legendary |

Bobot rarity awal: Common 55%, Uncommon 25%, Rare 12%, Epic 6%, Legendary 2%, dengan *pity counter* agar pemain tidak menunggu terlalu lama untuk Rare dan di atasnya.

### 5.5 Progression dan ekonomi

- **Empat jalur progress:** MycoDex, Expedition, Research (Spore Dust), dan Sanctuary.
- **Dua currency:** Forest Coins (equipment, dekorasi) dan Spore Dust (Spore Laboratory, unlock clue dan varian).
- **Dua resource non-currency:** XP untuk level pemain, dan Discovery Badges untuk achievement; keduanya tidak bisa dibelanjakan.
- **Equipment memberi akses, bukan kewajiban:** Lantern menaikkan peluang nokturnal, Specimen Basket menambah tiket encounter yang dapat disimpan, Field Compass membuka petunjuk lokasi, Magnifying Glass membuka clue spesies tersembunyi.
- **Unlock biome berbasis pencapaian**, bukan total jarak: Mosswood (awal), Glowcap Grotto (sejumlah temuan Mosswood), Rainroot Marsh (ekspedisi gua selesai), Emberbark Grove (koleksi dua biome lengkap), Moonveil Forest (milestone koleksi besar).

## 6. Konten: biome, spesies, quest

Konten v1.0 terdiri dari 5 biome dengan 12 spesies masing-masing (24 Common, 15 Uncommon, 10 Rare, 6 Epic, 5 Legendary). Nama dari konsep awal dipertahankan; sisanya adalah nama kerja yang boleh diganti tanpa memengaruhi kode karena semuanya berasal dari tabel data.

### 6.1 Biome dan palet

| Biome | Identitas visual | Palet dominan | Mekanik khas |
| --- | --- | --- | --- |
| Mosswood Forest | Lumut, akar, jamur warna cerah | Hijau tua, kuning pucat, ungu aksen | Tutorial dan discovery dasar |
| Glowcap Grotto | Gua gelap, jamur biru dan ungu bercahaya | Biru tinta, cyan, magenta | Clue visual lewat cahaya |
| Rainroot Marsh | Rawa, air dangkal, akar | Teal, cokelat lumpur, hijau limau | Jalur bercabang dan Treasure Spot |
| Emberbark Grove | Hutan oranye, merah, cokelat | Oranye bara, merah karat, cokelat | Varian warna dan spesies musiman |
| Moonveil Forest | Wilayah misterius, tanaman bercahaya | Indigo, perak, putih lunar | Encounter langka dan endgame |

### 6.2 Daftar 60 spesies (nama kerja)

| Biome | Common | Uncommon | Rare | Epic | Legendary |
| --- | --- | --- | --- | --- | --- |
| Mosswood Forest | Mossbell, Acorn Cap, Little Toadstool, Dewdrop Cap, Fernling | Lichen Lantern, Bark Button, Mossling Crown | Hollow Whisper, Sunbeam Cap | Elderstump | Heartwood Sovereign |
| Glowcap Grotto | Glowcap, Pebble Puff, Dripcap, Cavebell, Blue Wisp | Moon Jelly Fungus, Crystal Cap, Echo Shelf | Starspore, Lumen Veil | Deepglow Bloom | Abyssal Crown |
| Rainroot Marsh | Bubblecap, Marshbell, Reed Cap, Puddle Puff, Mudskirt | Rainroot, Frogsong Cap, Mistcap | Lily Shelf, Drizzle Crown | Stormroot Bloom | Tidecaller |
| Emberbark Grove | Embercap, Autumn Puff, Leafcurl, Cinder Button, Russet Cap | Flame Crown, Ashveil, Maple Shelf | Sparkgill, Harvest Lantern | Inferno Bloom | Phoenix Cap |
| Moonveil Forest | Moonveil, Dusk Puff, Silverthread, Nightbell | Pale Wisp, Lunar Shelf, Dreamdust Cap | Eclipse Cap, Twilight Crown | Astral Bloom, Voidspore | Worldroot |

Setiap spesies di tabel data punya: id, biome, rarity, bentuk dan ukuran sprite, warna, pola, habitat favorit, kondisi discovery, teks lore satu atau dua kalimat, dan flag varian (nokturnal atau musiman). Teks lore bersifat fiksi dan tidak boleh meniru informasi identifikasi jamur nyata.

### 6.3 Quest, achievement, Spore Laboratory

| Sistem | Isi v1.0 | Reward |
| --- | --- | --- |
| Daily Field Report | 3 misi per hari dari kumpulan 12, misalnya temukan 2 jamur, kumpulkan 300 EP, lengkapi 1 koleksi habitat | Coins, XP, Spore Dust |
| Weekly quest | 3 misi per minggu dari kumpulan 8 | Equipment atau dekorasi |
| Achievement | Sekitar 25 badge: koleksi per biome, rarity, streak, ekspedisi selesai | Discovery Badge dan entri khusus |
| Spore Laboratory | 10 resep tetap dua jenis spora menjadi varian atau spesies tersembunyi | Spesies baru atau varian visual |
| Forest Sanctuary | 12 slot display, sekitar 20 dekorasi dari toko Coins | Kosmetik dan rasa kepemilikan |

## 7. Screen flow dan UI untuk FR165

Aplikasi punya lima layar utama yang dapat dicapai dari layar Forest, dan setiap layar bisa dioperasikan lewat touchscreen maupun tombol. Layar FR165 bulat/AMOLED dengan sentuhan dan lima tombol, jadi semua target sentuh dibuat besar dan area aman dijaga dari tepi layar.

### 7.1 Layar dan fungsinya

| Layar | Fungsi | Konten utama |
| --- | --- | --- |
| Onboarding (5 layar) | Premis, cara EP bekerja, encounter, MycoDex, izin data | Karakter Field Keeper, 1 ilustrasi per layar |
| Forest (home) | Scene hutan aktif | Latar biome, karakter kecil, 1 indikator EP, jamur beranimasi |
| Expedition | Progress jalur dan biome | Persentase jalur, EP hari ini, milestone berikutnya |
| Encounter | Interaksi discovery | Petunjuk, 3 pilihan, hasil dengan animasi |
| MycoDex | Koleksi per biome | Grid spesies, halaman progress, detail spesies |
| Sanctuary | Area pribadi | Grid 12 slot, mode dekorasi |
| Journal | Quest, achievement | Daftar misi, badge, riwayat temuan |
| Spore Laboratory | Eksperimen spora | 2 slot spora, tombol gabung, hasil |
| Inventory dan Shop | Equipment, dekorasi | Daftar item, harga Coins |

### 7.2 Aturan navigasi

- **Tombol atas/bawah:** pindah antar item atau halaman; **tombol start/enter:** konfirmasi; **tombol kembali:** keluar satu level.
- **Sentuhan:** tap untuk pilih, geser vertikal untuk daftar, geser horizontal untuk berpindah halaman MycoDex.
- **Menu utama:** dibuka dari Forest lewat tahan tombol atau ikon kecil, bukan dashboard yang selalu tampil.
- **Teks:** maksimal dua baris per elemen; ukuran font minimum ditentukan saat pengujian keterbacaan di perangkat.
- **Layar malam:** palet Forest lebih gelap setelah jam malam lokal dan membantu menghemat daya pada AMOLED.

### 7.3 Alur utama pemain

1. Buka aplikasi dan Forest menampilkan EP yang baru diklaim sejak pembukaan terakhir.
2. Jika EP melewati milestone, muncul tiket encounter pada indikator.
3. Pemain membuka Encounter, menyelesaikan interaksi, dan melihat animasi discovery.
4. Spesies baru masuk ke MycoDex; reward (XP, Spore Dust, Coins) ditampilkan satu layar.
5. Kembali ke Forest; progress jalur dan unlock biome diperbarui.

## 8. Data model, save system, anggaran memori

Semua konten statis (spesies, biome, quest, resep, item) hidup sebagai tabel data di resource, sedangkan save game hanya menyimpan status pemain dalam bentuk padat. Angka anggaran di bawah adalah target desain konservatif; batas sebenarnya dibaca dari SDK di M0.

### 8.1 Save data

| Blok save | Isi | Bentuk penyimpanan |
| --- | --- | --- |
| meta | versi save, hari terakhir, baseline langkah/jarak/active minutes | Dictionary kecil |
| progress | level, XP, Coins, Spore Dust, biome terbuka, EP per ekspedisi, tiket encounter, pity counter | Array angka |
| mycodex | 60 spesies × status (belum, ditemukan, varian) | Bitfield atau byte array, 2 bit per spesies |
| inventory | equipment dimiliki dan dipasang, dekorasi dimiliki | Bitfield |
| sanctuary | 12 slot berisi id spesimen atau dekorasi | Array 12 angka |
| quests | misi harian dan mingguan aktif, progress, tanggal reset | Array kecil |
| achievements | 25 flag | Bitfield |

- **Versioning:** setiap save membawa nomor versi dan fungsi migrasi, agar pembaruan aplikasi tidak menghapus progres.
- **Integritas:** checksum sederhana per blok; jika gagal, pakai salinan cadangan sebelumnya.
- **Waktu simpan:** tulis hanya saat ada perubahan bermakna (akhir encounter, klaim EP, keluar aplikasi), bukan setiap frame.
- **Anti-exploit:** EP hanya dari delta positif, ada soft cap harian, dan perubahan jam sistem mundur tidak mereset quest atau cap.

### 8.2 Anggaran memori (target, diverifikasi di M0 dan M2)

| Area | Strategi |
| --- | --- |
| Kode | Modul kecil, hindari objek bertingkat dalam; tabel data memakai array angka, bukan dictionary besar |
| Sprite | Sprite sheet per biome dimuat saat biome aktif dan dilepas saat berpindah; paletnya dibatasi |
| Data spesies | Disimpan dalam array angka dan string lore dimuat saat dibutuhkan, bukan semuanya sekaligus |
| Save | Target di bawah 64 KB total; format padat dan tanpa string panjang |
| Animasi | Jumlah partikel dibatasi dan hanya berjalan saat layar aktif |

Jika pengukuran M2 menunjukkan 60 spesies tidak muat, fallback bertahap: kurangi variasi sprite, perkecil sprite epic/legendary, lalu turunkan menjadi 48 spesies (10 per biome) dan sisanya menjadi update v1.1.

## 9. Pipeline aset pixel art dan performa

Aset dibuat sebagai sprite modular dengan palet terbatas, sehingga satu spesies dapat memakai bentuk dasar yang sama dengan warna berbeda dan memori tetap terkendali. Animasi hanya berjalan saat layar aktif dan dihentikan saat aplikasi di latar belakang atau layar redup.

### 9.1 Spesifikasi aset

| Aset | Spesifikasi awal | Catatan |
| --- | --- | --- |
| Sprite jamur | 32×32 px, 8–12 warna per sprite | Bentuk dasar dibagi antar spesies, ditambah recolor |
| Ikon di grid MycoDex | 24×24 px | Versi siluet untuk spesies belum ditemukan |
| Latar biome | Satu latar utama per biome, sekitar 3 lapisan sederhana | Lapisan depan, tengah, belakang untuk kesan kedalaman |
| Karakter Field Keeper | 4–6 frame untuk idle, jalan, dan temuan | Dipakai di Forest dan Encounter |
| Partikel | Titik cahaya dan spora, sekitar 8–12 sekaligus | Hanya di layar aktif |
| Ikon UI | 16×16 px untuk coin, spore, XP, badge, equipment | Satu sprite sheet bersama |

Semua ukuran di atas adalah titik awal untuk diuji; ukuran akhir mengikuti hasil keterbacaan di jam fisik dan anggaran memori M2.

### 9.2 Aturan performa dan baterai

- **Frame rate rendah:** animasi 4–8 fps via timer dan hanya saat layar menyala; tidak ada loop terus-menerus di latar belakang.
- **Gambar ulang parsial:** hindari menggambar ulang seluruh layar jika hanya partikel yang berubah.
- **Lazy loading:** muat sprite sheet biome saat dibutuhkan dan lepaskan saat tidak dipakai.
- **AMOLED:** latar dominan gelap, hindari area putih besar, dan kurangi kecerahan palet pada jam malam.
- **Tanpa GPS dan jaringan:** satu-satunya sensor yang dipakai adalah data harian ActivityMonitor.

### 9.3 Pembuatan aset

Aset dapat dibuat dengan editor pixel art (misalnya Aseprite atau Pixelorama) dan diekspor ke sprite sheet. Tahap 0 menyiapkan satu biome sebagai *vertical slice* untuk memvalidasi gaya, ukuran, dan memori sebelum empat biome lain dikerjakan. Gambar referensi dari internet dipakai hanya sebagai inspirasi mood; semua aset akhir harus orisinal atau berlisensi yang jelas.

## 10. Roadmap milestone

Pengerjaan berjalan dalam sembilan milestone (M0 sampai M8) yang dikelompokkan menjadi empat fase dan dipisahkan tiga gerbang keputusan. Belum ada tanggal karena kapasitas pengerjaan belum ditentukan; urutan dan acceptance criteria-lah yang mengikat.

&#91;embedded content: roadmap · 4 fase, 3 gerbang\]

Setiap gerbang adalah titik berhenti: pekerjaan fase berikutnya tidak dimulai sebelum kriterianya terpenuhi.

| Milestone | Tugas utama | Acceptance criteria |
| --- | --- | --- |
| M0 Verifikasi SDK | Siapkan proyek untuk fr165 dan fr165m; baca batas memori, API level, dan Storage; spike delta ActivityMonitor dan Storage | Build dan jalan di simulator dan jam fisik; laporan batas platform tertulis; delta EP benar melewati pergantian hari |
| M1 Engine dan save | State machine, tabel data, ExpeditionEngine (EP, soft cap), SaveManager dengan versi, checksum, migrasi, unit test | Semua unit test EP, cap, dan migrasi lulus; save-load-migrasi bekerja; belum perlu UI akhir |
| M2 Vertical slice | Biome Mosswood: layar Forest, sprite, encounter Common Find dan Pattern Match, MycoDex minimal | Loop pilih, jelajah, discovery, catat berjalan penuh; memori puncak terukur sebagai dasar keputusan G2 |
| M3 Ekspedisi penuh | Milestone EP, tiket encounter, 4 tipe encounter, Rare Encounter, rarity dan pity, reward | Uji 3 hari aktivitas nyata di jam; tidak ada klaim ganda; semua tipe encounter bisa disentuh dan lewat tombol |
| M4 MycoDex dan 3 biome | MycoDex lengkap dengan halaman dan reward, XP dan level, unlock biome, konten Mosswood, Glowcap Grotto, Rainroot Marsh | Unlock biome mengikuti aturan; progress halaman benar; memori tetap di bawah anggaran |
| M5 Quest dan equipment | Daily dan weekly quest, equipment, inventory, shop, achievement | Quest reset benar saat hari berganti; equipment memengaruhi encounter sesuai desain; badge terbuka tepat |
| M6 Spore Lab dan Sanctuary | 10 resep Spore Lab, Sanctuary 12 slot, dekorasi | Setiap resep menghasilkan hasil yang benar; Sanctuary tersimpan dan terbaca ulang; feature freeze |
| M7 Konten lengkap | Emberbark Grove dan Moonveil Forest, seluruh 60 spesies, lore, varian nokturnal, balancing | 60 spesies dapat ditemukan; simulasi 14 hari untuk tiga profil aktivitas masuk target tuning; memori dan baterai lulus |
| M8 Polish dan rilis | Onboarding, tutorial, performa, uji jam fisik, aset toko, rilis | Daftar periksa Connect IQ Store terpenuhi; tidak ada crash pada soak test 30 menit; disclaimer fiksi terpasang |

**Tiga gerbang**

- **G1 setelah M1:** batas SDK, memori, dan delta EP terbukti; jika tidak, ubah desain sumber data sebelum membuat UI.
- **G2 setelah M3:** memori final dan data aktivitas stabil; putuskan 60 atau 48 spesies.
- **G3 setelah M6:** feature freeze; M7 hanya mengisi konten dan menyetel angka.

## 11. Risiko, mitigasi, dan testing

Tiga risiko terbesar adalah memori, ketergantungan pada data aktivitas, dan scope konten; ketiganya diuji lebih awal lewat gerbang G1, G2, dan G3 di roadmap.

### 11.1 Risiko

| Risiko | Dampak | Mitigasi |
| --- | --- | --- |
| Memori tidak cukup untuk 5 biome dan 60 spesies | Crash atau aplikasi tidak bisa dimuat | Ukur di M0 dan M2; lazy loading sprite; fallback ke 48 spesies |
| Data aktivitas tidak sesuai harapan (lompatan, reset, jeda sinkron) | EP salah atau hilang | Hitung dari delta positif; simpan baseline; uji skenario hari berganti dan aplikasi tidak dibuka beberapa hari |
| Eksploitasi EP | Progression terlalu cepat | Soft cap harian, aturan satu klaim, unlock berbasis pencapaian |
| Scope membengkak (Spore Lab, Sanctuary) | Rilis molor | Spore Lab dengan 10 resep tetap, Sanctuary hanya grid 12 slot; fitur dibekukan setelah M6 |
| Keterbacaan di layar kecil | UX buruk | Uji di jam fisik sejak M1; ukuran font dan target sentuh diverifikasi |
| Boros baterai | Pengguna berhenti memakai | Animasi hanya layar aktif, fps rendah, ukur konsumsi dalam sesi 10 menit |
| Aset tidak konsisten atau bermasalah lisensi | Citra dan hukum | Satu vertical slice dulu; hanya aset orisinal atau berlisensi jelas |
| Konten yang menyerupai edukasi jamur nyata | Salah paham keamanan | Semua spesies fiksi, disclaimer di onboarding dan MycoDex |

### 11.2 Strategi testing

- **Unit test logika:** perhitungan EP, soft cap, pity counter, unlock, migrasi save (dapat dijalankan sebagai fungsi murni di simulator).
- **Skenario data aktivitas:** hari berganti, langkah turun (reset), aplikasi tidak dibuka beberapa hari, jam sistem mundur.
- **Uji perangkat:** FR165 fisik untuk sentuh, tombol, keterbacaan, baterai, dan memori puncak.
- **Soak test:** sesi 30 menit membuka dan menutup layar berulang tanpa kebocoran memori.
- **Playtest balancing:** simulasi 14 hari dengan profil aktivitas rendah, sedang, tinggi untuk menyetel kurva EP dan rarity.
- **Rilis:** daftar periksa Connect IQ Store (ikon, deskripsi, tangkapan layar, kebijakan data) sebelum pengiriman.

## 12. Master prompt untuk AI coding agent

Prompt di bawah dipakai sebagai instruksi tetap untuk seluruh pengerjaan; setiap milestone kemudian diberikan sebagai tugas terpisah dengan merujuk bagian dokumen ini.

```markdown
# PERAN
Kamu adalah engineer Garmin Connect IQ (Monkey C) senior sekaligus game developer.
Kamu membangun MUSHROOM TALES, device app untuk Garmin Forerunner 165 (fr165, fr165m).

# TUJUAN
Satu aplikasi game offline: cozy exploration + koleksi jamur fantasi + MycoDex.
Arah terkunci: Forest Explorer, Mystical Pixel Art, fitness berbasis ekspedisi.
Game HARUS bisa dimainkan tanpa olahraga; aktivitas hanya menambah Expedition Points (EP).

# ATURAN KERAS
1. Jangan mengarang API. Sebelum memakai API Connect IQ, cek dokumentasi SDK
   dan simulator. Jika tidak yakin, tulis asumsi dan cara memverifikasinya.
2. Hanya pakai data yang tersedia: ActivityMonitor (langkah, jarak, active minutes,
   riwayat harian), System/Time (jam lokal), Application.Storage (save).
   Jangan mengasumsikan akses ke riwayat Garmin Connect atau tipe aktivitas.
3. EP dihitung dari DELTA POSITIF terhadap baseline tersimpan, dengan soft cap harian.
   Satu aktivitas tidak boleh diklaim dua kali. Tangani hari berganti dan langkah reset.
4. Offline-first. Tanpa GPS, tanpa jaringan, tanpa fitur sosial.
5. Semua spesies adalah fungi fantasi. Tidak ada klaim identifikasi atau keamanan
   konsumsi jamur nyata.
6. Semua konten (spesies, biome, quest, resep, item) berada di tabel data, bukan di
   logika. Angka balancing ada di satu file konfigurasi.
7. Input harus bisa lewat sentuh DAN tombol. Tidak ada timer ketat atau refleks cepat.
8. Hemat memori dan baterai: sprite dimuat per biome, animasi 4-8 fps hanya saat
   layar aktif, simpan hanya saat ada perubahan bermakna.
9. Save punya nomor versi, checksum, dan migrasi.
10. Jangan menambah fitur di luar scope v1.0 (lihat bagian 2).

# CARA KERJA
- Kerjakan SATU milestone per sesi (M0 sampai M8 di bagian 10).
- Di awal: ringkas rencana, file yang akan diubah, dan risiko.
- Di akhir: jalankan build dan test, laporkan hasil, ukuran memori, dan apa yang
  belum selesai. Jangan menyatakan selesai jika build atau test gagal.
- Setelah tiap milestone beri: daftar file, cara menjalankan di simulator, dan
  checklist acceptance criteria yang lulus atau gagal.
- Jika ada keputusan desain yang belum ditentukan, ajukan maksimal 3 pilihan
  dengan rekomendasi; jangan menebak diam-diam.

# STRUKTUR
Ikuti arsitektur di bagian 4: modul state machine, data (resource), game logic,
activity, save, UI, dan rendering terpisah. Logika murni harus bisa diuji tanpa UI.

# DEFINISI SELESAI (per milestone)
Build tanpa warning kritis, acceptance criteria milestone terpenuhi, memori puncak
di bawah anggaran, dan tidak ada regresi pada milestone sebelumnya.
```

**Template tugas per milestone** (ditempel setelah master prompt):

```markdown
MILESTONE: M<n> - <nama>
Rujukan: bagian <nomor> dokumen Implementation Plan
Kerjakan: <daftar tugas dari tabel milestone>
Acceptance criteria: <salin dari tabel milestone>
Batasan tambahan: <jika ada>
```

Product Requirements Document: Tiny Birdhouse (Garmin Connect IQ Watch App)
Metadata Dokumen
- Status: DRAFT — REVIEW REQUIRED
- Versi: 0.1.0
- Tanggal Pembaruan: 2026-12-24
- Platform: Garmin Connect IQ Watch App (watch-app) dengan (:glance) View
- Mode Operasi: 100% Offline, On-Watch Only (tanpa akun, tanpa server, tanpa jaringan)
- Target Audiens: Developer, Desainer Pixel Art, QA, dan AI Coding Agent
- Skema Label Bukti: CONFIRMED, ASSUMPTION, PROPOSED, OPEN QUESTION
1. Ringkasan Eksekutif
- Produk: Tiny Birdhouse adalah game koleksi burung pixel art lucu (borbs — burung bulat gemuk menggemaskan) untuk smartwatch Garmin berlayar bulat AMOLED. Pinggiran layar bulat berfungsi sebagai lubang jendela kayu rumah burung yang menghadap dahan pohon; langkah harian diubah menjadi biji/buah untuk mengundang 40+ spesies burung bulat (pipit, cockatiel, robin, burung hantu mini, burung sakura) sesuai jam dunia nyata ke dalam BirdBook. (CONFIRMED)
- Masalah: Pengguna menginginkan game cozy bird-watching singkat di jam tangan yang punya alasan organik untuk dicek di pagi, sore, dan malam hari tanpa mekanik perawatan yang membebani. (PROPOSED)
- Proposisi Nilai: Bingkai kayu bulat di tepi bezel menciptakan efek mengintip jendela rumah burung yang sangat imut di layar bundar Garmin, dengan animasi burung melompat kecil/miringkan kepala dan sistem koleksi berbasis Waktu × Jenis Pakan. (PROPOSED)
- Batasan Utama: 100% offline, tanpa karakter manusia, bebas mekanik burung mati/kelaparan, dan hemat RAM/baterai. (ASSUMPTION)
2. Konteks Produk & Diferensiasi
- Framing Bezel Bulat: Tepi layar bulat = bingkai lubang kayu rumah burung; di bagian bawah bingkai terdapat wadah pakan (feeder tray) dan dahan tempat hingga 2 burung bulat bertengger bersamaan. (PROPOSED)
- Koleksi Berbasis Waktu & Pakan: Kombinasi 3 Waktu Hari (Pagi, Siang/Sore, Malam) × 4 Jenis Pakan (Biji Bunga Matahari, Beri Hutan, Biji Kacang, Madu Bunga) mengundang 40 Spesies Burung Bulat yang berbeda.
3. Tujuan, Non-Tujuan & Kriteria Keberhasilan
ID
Tujuan
Status
OBJ-001
Menghadirkan pengalaman bird-watching pixel art 15–30 detik dengan bingkai jendela bulat dan langit prosedural sesuai waktu.
PROPOSED
OBJ-002
Menghubungkan langkah harian menjadi stok pakan & Feather Coins untuk melengkapi 40 spesies di BirdBook.
PROPOSED
OBJ-003
Menjaga Glance prosedural < 8 KB aset tambahan dan bebas OOM.
PROPOSED
OBJ-004
Menyediakan PRD lengkap siap implementasi untuk Monkey C.
CONFIRMED

- Kriteria Keberhasilan (MEASUREMENT PLAN): 100% alur (Glance → Window View → Refill Seed → Bird Visit → BirdBook → Shop → Persistence) lolos uji simulator fr165 dan perangkat fisik.
- Non-Tujuan: Tanpa mekanik berburu/menangkap burung, tanpa suara kicau MP3, tanpa cloud/akun, tanpa karakter manusia.
4. Pengguna & Alur Penggunaan
- USR-001 — Pemilik Garmin AMOLED Penyuka Hewan Imut & Cozy Idle (Provisional): Suka mengintip jam beberapa kali sehari untuk melihat burung baru apa yang mampir ke jendelanya.
- UC-001 (Isi Pakan dari Langkah): Langkah harian berubah menjadi Feather Coins & stok biji → buka app → pilih jenis pakan untuk ditaruh di wadah jendela → burung yang menyukai pakan + jam saat itu mampir bertengger.
- UC-002 (Catat & Foto di BirdBook): Burung baru yang mampir otomatis tercatat di BirdBook (atau tekan Select untuk "Spot / Chirp!" dengan animasi not balok lucu + haptic lembut + bonus Coins).
- UC-003 (Hias Dahan & Rumah Burung): Beli dekorasi dahan (Bunga Sakura, Lonceng Angin, Lentera Malam, Sarang Lumut) yang menaikkan peluang burung langka.
- JNY-001 (Happy Path): Buka Glance → Lihat siluet burung bertengger → Masuk Window (SCR-01) → Tekan Select (Chirp!) → Badge "New Bird: Sakura Finch!" → Tersimpan di BirdBook (SCR-03).
5. Ruang Lingkup Produk (Scope) & Batas MVP
Prioritas menggunakan MoSCoW.
- Must Have: Layar jendela kayu bulat dengan langit Pagi/Sore/Malam prosedural + dahan + wadah pakan + maks 2 burung aktif; 40 Spesies Burung Bulat (borbs, 2–3 frame animasi melompat/berkedip); 4 Jenis Pakan; konversi langkah harian ke Feather Coins & stok biji; aksi "Chirp / Spot" + haptic halus; BirdBook (X/40) dengan petunjuk waktu/pakan untuk siluet terkunci; Shop pakan & 6 dekorasi jendela; layar tamat Master Birdwatcher!; (:glance) prosedural; kontrol tombol + sentuh; lokalisasi EN & ID.
- Should Have: Burung khusus malam hari (Burung Hantu Mini, Nightjar, Burung Bintang) saat jam 19:00–04:59.
- Could Have: 3 warna cat kayu rumah burung (Oak Hangat, Mint Pastel, Malam Gelap).
- Out of Scope (v1): Audio kicauan nyata, cloud sync, Watch Face terpisah, perangkat MIP 16-warna.
6. Arsitektur Informasi & Inventaris Layar
Screen ID
Nama Layar
Tujuan Utama
Aksi Utama
Transisi
SCR-00
Bird Glance ((:glance))
Siluet burung bulat di dahan + status pakan + X/40
Tap / Select buka SCR-01
→ SCR-01
SCR-01
Birdhouse Window
Jendela bulat, langit sesuai jam, maks 2 burung, wadah pakan
Select = Chirp/Spot; Up/Down = menu bawah (Feed, Book, Shop)
→ SCR-02, SCR-03, SCR-04, SCR-05
SCR-02
Seed Tray (Feed)
Memilih 1 dari 4 jenis pakan untuk ditaruh di jendela
Pilih pakan → SCR-01
↔ SCR-01
SCR-03
BirdBook (X/40)
Daftar 40 burung (terbuka + hitungan kunjungan; siluet + hint)
Scroll & lihat detail
↔ SCR-01
SCR-04
Woodland Shop
Membeli 4 jenis pakan & 6 dekorasi dahan memakai Feather Coins
Beli / Pasang dekorasi
↔ SCR-01
SCR-05
Settings
Haptic On/Off, Reset Save (konfirmasi 2 tahap)
Toggle opsi
↔ SCR-01

7. Persyaratan Fungsional (Functional Requirements)
FR-001 — Jendela Rumah Burung & Langit Waktu Nyata (Must Have)
- Deskripsi: Merender bingkai lubang kayu melingkar di tepi bezel, latar langit prosedural 3 waktu hari (Pagi 05:00–11:59, Sore 12:00–18:59, Malam 19:00–04:59), dan hingga 2 burung bertengger pada 2 titik tetap dahan.
- Acceptance Criteria: Given jam lokal pukul 20:00, When SCR-01 dibuka, Then langit Malam gelap ramah AMOLED tampil aktif dan maksimal 2 burung dirender tanpa saling menumpuk.
FR-002 — Konversi Langkah Harian ke Feather Coins & Biji (Must Have)
- Deskripsi: Mengonversi delta langkah Toybox.ActivityMonitor menjadi Feather Coins (BR-001), aman terhadap reset tengah malam dan nilai null.
- Acceptance Criteria: Given delta langkah 400 pada hari yang sama, When app dibuka, Then saldo Coins bertambah +4 tanpa error negatif saat pergantian tanggal.
FR-003 — Sistem Spawn 40 Burung (Waktu × Pakan × Dekorasi) (Must Have)
- Deskripsi: Mengevaluasi kandidat burung berdasarkan jam lokal, pakan aktif di wadah (durasi 3 jam real-time), dan dekorasi terpasang, dengan bobot 3× untuk burung yang belum ada di BirdBook (BR-003).
- Acceptance Criteria: Given pakan "Beri Hutan" aktif pada pagi hari, When evaluasi spawn berjalan, Then burung kategori Pagi/Beri muncul dan tercatat permanen di bitmask BirdBook saat terlihat/di-Spot.
FR-004 — Glance Prosedural & Lokalisasi EN/ID (Must Have)
- Acceptance Criteria: Given Glance ditampilkan, When dirender, Then aset tambahan < 8 KB dan seluruh nama burung/menu tampil rapi dalam EN & ID di 390×390 px.
8. Aturan Bisnis & Ekonomi Domain
Rule ID
Aturan
Detail & Formula (PROPOSED)
BR-001
Konversi Langkah
featherCoins = floor((deltaSteps + carrySteps) / 100). Biji dasar (Biji Bunga Matahari) selalu dapat diisi ulang dengan biaya sangat murah atau gratis per hari agar jendela tidak pernah macet.
BR-002
Zero-Punishment
Tidak ada burung sakit/mati; jika pakan habis, burung umum tetap sesekali mampir menyapa.
BR-003
Prioritas Burung Baru
Kandidat burung yang belum ada di BirdBook berbobot 3×; aksi "Chirp!" memberi +5 Feather Coins (maks 1× per kunjungan burung).
BR-004
Pembagian Koleksi
40 Spesies: 14 Pagi, 14 Sore, 12 Malam (termasuk 8 spesies langka yang dipicu dekorasi khusus).

9. Persyaratan UX, Visual & Ergonomi Garmin
- Arah Visual (PROPOSED): Burung bulat chubby 24×24 (skala blok 2 px, palet cerah 3-bit/RLE), bingkai kayu hangat gelap di tepi bezel, mode malam dominan gelap AMOLED.
- Tipografi (ASSUMPTION): Pixelify Sans terfilter glyph.
- Kontrol Hybrid: Select untuk Chirp/Spot, Up/Down pilih menu, Back kembali. Animasi 4–6 FPS berhenti di onHide().
10. Persyaratan Data & Persistensi Lokal
- DR-001: schemaVersion (1).
- DR-002: featherCoins, lastStepDate, lastRecordedSteps, carrySteps.
- DR-003: activeSeedId, seedExpiryEpoch, activeDecorId, activeBirdIds (array maks 2 ID), chirpedFlags.
- DR-004: birdBookBitmask (2 int × 30 bit = 60 slot untuk 40 burung), ownedDecorBitmask, seedStock (array 4 int).
- DR-005: hapticEnabled.
11. Kompatibilitas Garmin Connect IQ & Batasan Teknis
- Tipe: watch-app + (:glance). (CONFIRMED)
- Target Utama (ASSUMPTION): fr165 / fr165m (390×390 AMOLED), opsional bulat AMOLED 360–454 px (PROPOSED).
- Minimum API Level (OPEN QUESTION): Direkomendasikan 4.2.0 (verifikasi SDK).
- Izin: Least privilege, tanpa GPS/jaringan/FIT.
12. Persyaratan Non-Fungsional (NFR)
ID
Kategori
Persyaratan
Status
NFR-001
Performa
Animasi burung berkedip/melompat stabil 4–6 FPS.
PROPOSED
NFR-002
Memori
Lazy-load maks 2 sprite burung aktif; Glance < 8 KB.
PROPOSED
NFR-003
Baterai
Hentikan seluruh timer saat onHide().
MUST HAVE
NFR-004
Reliabilitas
Simpan Storage langsung tiap burung baru tercatat/beli item.
MUST HAVE
NFR-005
Privasi
100% offline, nol telemetri.
CONFIRMED

13. Strategi Pengujian & Release Blockers
- Unit Test (Toybox.Test): BR-001 (steps/reset/null), BR-003 (filter waktu × pakan + bobot baru), bitmask 40 burung.
- Simulator & Fisik: Uji 3 waktu hari di fr165, Memory Viewer, EN/ID, tombol/sentuh.
- Release Blockers: OOM di BirdBook/Glance, bingkai kayu memotong teks HUD, timer tetap menyala saat keluar app.
14. Risiko, Asumsi & Pertanyaan Terbuka
- RISK-001: 40 sprite burung memakan ruang .prg → Mitigasi: kuantisasi 3-bit / RLE 24×24 + lazy-load maks 2 burung aktif.
- Open Questions: (1) [BLOCKING] Burung otomatis tercatat begitu buka app, atau harus tekan Select ("Spot!") dulu? (2) [IMPORTANT] Fokus fr165 dulu atau multi-AMOLED? (3) [DEFERRABLE] Target 40 atau 50 spesies burung?
15. Handoff Implementasi & Fase
- Fase 0: Kunci 40 spesies burung bulat, 4 pakan, 6 dekorasi, dan palet 3 waktu hari.
- Fase 1: StorageManager, StepEconomy, BirdSpawnEngine + unit test.
- Fase 2: Layar jendela kayu + langit prosedural + Glance.
- Fase 3: Seed Tray, BirdBook, Shop, Haptic, EN/ID.
- Fase 4: QA simulator, uji fisik, ekspor .iq.
- Status Kesiapan: DRAFT — REVIEW REQUIRED.

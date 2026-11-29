# MUSHROOM TALES: UI/UX and Layout Audit

**Tanggal:** 28 November 2026
**Build yang diaudit:** v1.0.0 Night Forest, 22/22 test, 0 warning
**Cakupan:** 7 surface utama, 2 overlay, 10 screenshot final, 12 screenshot edge state,
source layout, delegate input, copy, dan state data.
**Metode:** inspeksi visual 1:1 dan zoom, pembacaan source, pencocokan layout ke
`Safe.fits`, dan pemeriksaan state kosong, locked, penuh, malam, serta nama panjang.

## Ringkasan

Identitas visualnya kuat. Night Forest, garden diorama, kartu cream, coral untuk
aksi, dan sprite hasil generate sudah terasa seperti satu game, bukan template.
Layout utama juga aman: tidak ada rectangle yang keluar dari circle 390 px dan
tidak ada horizontal overflow.

Namun build ini **belum layak disebut polish release**. Ada tiga kelompok masalah:

1. **Teks terpotong di layar pertama dan detail**: onboarding step 3 dan lore
   Dex detail.
2. **Informasi penting tidak tampil**: efek gear, progress biome, hint unlock,
   dan progress EP yang tidak punya fill bar.
3. **Interaksi yang tidak jujur**: Pick 1 of 3 selalu memperlihatkan jawaban,
   BACK di encounter menghilangkan tiket, dan list butuh dua tap tanpa penjelasan.

Total temuan: **18 prioritas + 7 polish**. Tidak ada perubahan kode final yang
dilakukan pada audit ini. Semua state audit dibuat lewat preview sementara, lalu
source produksi dikembalikan dan package di-build ulang.

## Yang sudah kuat

- Palet Night Forest konsisten dan kontras teks utama aman: CREAM 13.99:1,
  MUTED 8.12:1, LOCKED 4.96:1, CORAL 5.00:1, GOLD 10.06:1, AQUA 8.89:1.
- Tujuh surface jelas dan tidak ada menu mati. Dock DEX / FIND / MENU langsung.
- Selected row coral, quiet row gelap, value kanan, dan rail list konsisten.
- Kartu Field Note punya hierarki yang baik: tag, nama, plate gelap, detail,
  reward, OK.
- State tanpa tiket sudah benar: TIX 0 muted dan FIND disabled.
- MycoDex page 2 membedakan sealed, unknown, dan known dengan baik.
- Layout 390 px aman. `layoutFitsRoundScreen` lulus dan 21 screenshot tidak
  menunjukkan clipping di tepi circle.
- Sprite run 32x32 tampil crisp di 2x/3x/4x. Tidak ada PNG sprite runtime.
- Save v1 migration, checksum, backup, dan 19 test sudah berjalan.

## Temuan prioritas

| ID | Prioritas | Temuan | Bukti | Dampak |
|---|---|---|---|---|
| A1 | HIGH | Onboarding step 3 memotong judul dan body | `audit/audit-onboard-3-fr165.png` | Layar pertama terlihat rusak; disclaimer "fictional" hilang |
| A2 | HIGH | Lore Dex detail tertutup tombol CLOSE | `audit/audit-dex-detail-fr165.png` | Lore tidak bisa dibaca |
| A3 | HIGH | Efek gear, progress biome, dan hint unlock tidak dirender | `final-gear`, `final-biomes`, `audit-gear-decor`, `audit-biomes-locked` | User membeli gear tanpa tahu efek; tidak tahu syarat unlock |
| A4 | HIGH | EP bar solid aqua, tidak menunjukkan progress | `final-forest` | 350/600 terlihat seperti bar penuh |
| A5 | HIGH | Pick 1 of 3 selalu menandai jawaban benar | `final-encounter-pick` | Pilihan palsu; cabang salah dan bonus dekor tidak pernah tercapai |
| A6 | HIGH | BACK saat encounter menghilangkan tiket | `GameEngine.handleBack` | Tiket hilang tanpa konfirmasi, bertentangan dengan no hard failure |
| A7 | HIGH | Field Compass tidak punya efek | `ItemData` vs `ExpeditionEngine` | Gear 400 coin adalah pembelian mati |
| A8 | HIGH | Garden penuh 20 dekorasi bertumpuk dan menutupi hero | `audit/audit-forest-full-decor-fr165.png` | Garden terlihat seperti debris, bukan taman |
| A9 | HIGH | List butuh dua tap, footer bilang satu tap | `final-gear`, `audit-gear-decor` | Tap pertama tidak melakukan apa-apa; pembelian tidak terduga |
| A10 | HIGH | Dex detail tidak punya plate gelap; jamur cream menyatu dengan kartu | `audit/audit-dex-detail-fr165.png` | Kontras sprite rendah, tidak konsisten dengan Field Note |
| A11 | HIGH | Varian hanya ditandai warna dan varian gold tidak pernah muncul | `audit/audit-dex-detail-fr165.png`, `SpriteFactory` | Tipe varian tidak terbaca; kode gold dead |
| A12 | HIGH | Lore dan status varian bisa terpotong di kartu | `UIKit.card`, max 2 detail | Informasi spesies hilang |
| A13 | MEDIUM | Settings menghitung 18/50, padahal total 60 | `final-settings` | User mengira 50 adalah total; hidden species tidak terhitung |
| A14 | MEDIUM | Flash konfirmasi list tidak pernah auto-dismiss | `PixelList._flashT` tidak pernah turun | Panel menutup baris sampai user tap lagi |
| A15 | MEDIUM | Save gagal bisa tetap menampilkan sukses | `GameEngine.save` void; list flash sukses | Pembelian bisa hilang setelah restart |
| A16 | MEDIUM | Nama panjang membuat tag dan nama kartu berdempetan | `audit/audit-card-long-fr165.png` | Kartu legendary terlihat sesak |
| A17 | MEDIUM | EP bisa melewati 600 dan HUD menampilkan 650/600 | `ExpeditionEngine.addEp`, `GameView.drawHud` | Fraksi mustahil; progress membingungkan |
| A18 | MEDIUM | Semua locked biome memakai hint yang sama | `Screens.BiomesScreen.rows` memanggil `hint(e)` tanpa indeks | Hint per biome salah saat ditampilkan |
| A19 | MEDIUM | Night mode hampir tidak terlihat | `audit/audit-forest-night-fr165.png` vs `final-forest` | Setting terasa tidak berfungsi |
| A20 | MEDIUM | Harga dan reward memakai glyph kecil yang ambigu | `final-forest` 240C, `final-card` +25 | 240C terbaca 2400; 25 bisa terbaca 28 |
| A21 | MEDIUM | Onboarding tidak menjelaskan DEX atau tap garden | `final-onboarding`, `audit-onboard-3` | User bisa melewatkan collection dan Field Note |
| A22 | MEDIUM | Reset save tidak terlihat sebagai aksi destruktif | `audit/audit-settings-reset-fr165.png` | Berisiko, meski sudah ada konfirmasi |
| A23 | MEDIUM | Paging Dex berpindah biome tanpa label | `DexView.nextPage/prevPage` | User tidak tahu arrow berubah fungsi di ujung halaman |

### Polish, prioritas rendah

| ID | Temuan | Rekomendasi |
|---|---|---|
| B1 | Gear dan 20 dekorasi tidak dipisah section | Tambah header GEAR / DECOR atau filter |
| B2 | Semua ikon biome memakai pohon yang sama | Pakai ikon biome atau hapus ikon |
| B3 | Kartu duplikat menampilkan bonus dua kali | Hapus baris "Already recorded: +X coins" atau reward chip |
| B4 | `TextData` PICK/RARE/EMPTY/ERR dan statistik streak/bestSteps tidak dipakai | Hapus atau tampilkan di Settings/Profile |
| B5 | Menu CLOSE visual hanya 26 px | Naikkan ke 32 px, tap area sudah 36 px |
| B6 | Any-tap di onboarding bisa mempercepat tanpa sengaja | Hanya NEXT/BEGIN yang advance |
| B7 | Garden mushroom tidak punya affordance tap | Tambah hint sekali di onboarding atau sparkle halus |
| B8 | Empty forest tidak punya pesan | Tidak user-reachable; tambah fallback text bila perlu |
| B9 | Haptics hanya bunyi saat biome unlock | Tambah tick saat pilih/beli atau perjelas label |
| B10 | Coin sink habis setelah semua gear/dekor dibeli | Tidak urgent untuk v1.0; catat untuk update |

## Detail temuan utama

### A1. Onboarding step 3 terpotong

Judul "Your Watch, Your Garden" dirender sebagai "Your Watch, Your G.." dan body
"Progress stays on the watch. All mushrooms are..." kehilangan kata "fictional".
Penyebab: `UIKit.fit` maksimum 270 px untuk judul dan `UIKit.wrap` maksimum 2
baris untuk body di panel 290 x 96. Dampak: layar pertama terlihat belum selesai
dan disclaimer penting hilang.

Rekomendasi: pendekkan judul ("Your Garden") dan body ("Progress stays on the
watch. Mushrooms are fictional."), atau izinkan 3 baris dan naikkan panel. Uji
ketiga step dengan teks terpanjang.

### A2. Dex detail: lore tertutup CLOSE

Kartu detail 266 x 246 px menaruh lore di y=252 dengan line height 25 px, lalu
tombol CLOSE di y=292. Baris kedua lore berada di bawah tombol. Dampak: lore
tidak terbaca dan kartu terlihat rusak.

Rekomendasi: pakai layout Field Note (kartu 246 x 294, plate 128, detail maksimal
2 baris, tombol di bawah) atau pindahkan CLOSE ke y=306 dan batasi lore 1 baris.
Uji lore terpanjang dari 60 species.

### A3. Informasi gear dan biome tidak dirender

`GearScreen.rows`, `BiomesScreen.rows`, dan `SettingsScreen.rows` mengisi
`r[1]` dengan deskripsi, progress, atau hint. `PixelList.drawRow` hanya membaca
`r[0]`, `r[2]`, `r[3]`, dan `r[4]`. Akibatnya:

- Lantern tampil "OWNED" tanpa "Variant +15%".
- Biomes tampil "ACTIVE / OPEN / LOCK" tanpa "8/12 350 EP" atau syarat unlock.
- Settings tidak menampilkan deskripsi toggle.

Rekomendasi: tampilkan `rows[sel][1]` di footer dinamis, atau tambah strip detail
di bawah selected row. Untuk Biomes, tampilkan count + EP di value kanan dan
hint di footer. Ini perbaikan dengan nilai UX tertinggi dan perubahan kecil.

### A4. EP bar bukan progress bar

`GameView.drawHud` menggambar panel aqua penuh 278 x 28. Angka "EP 350/600"
adalah satu-satunya indikator progress. Dampak: user tidak bisa melihat progress
sekilas, dan bar penuh memberi kesan trail selesai.

Rekomendasi: track gelap `PANEL2` + fill aqua `ep/600`, plus tick milestone
100/250/400/600. Cap tampilan di 600 atau tampilkan "600+".

### A5. Pick 1 of 3 memperlihatkan jawaban

`GameView.drawBush` menggambar sparkle dan ellipse emas hanya pada
`i == eng.encCorrect`. Dampak: pemain selalu bisa memilih benar, sehingga cabang
salah, bonus dekor, dan penalti setengah tidak pernah terjadi. Pilihan menjadi
dekorasi, bukan gameplay.

Rekomendasi: sparkle halus di semua bush dengan satu petunjuk temporal, atau
sparkle baru muncul setelah pilihan dikunci. Uji kedua hasil.

### A6. BACK di encounter menghilangkan tiket

`openEncounter` mengurangi tiket saat encounter dibuka. `handleBack` hanya
mengubah mode ke FOREST dan menampilkan "Encounter left", tanpa refund.
Dampak: tiket bisa hilang karena BACK tidak sengaja.

Rekomendasi: refund tiket bila belum ada pilihan, atau tampilkan konfirmasi
"Leave and lose 1 ticket?" sebelum keluar.

### A7. Field Compass tidak berfungsi

`ItemData.EQUIP_DESC[2]` berbunyi "Biome unlock hints", tetapi tidak ada kode yang
memeriksa `equip[2]`. `ExpeditionEngine.hint` bebas diakses dari layar Biomes.
Dampak: pembelian 400 coin tidak mengubah apa pun.

Rekomendasi: gate hint di balik Compass, atau ganti efek menjadi sesuatu yang
terukur (misalnya +1 rare weight atau +5% variant). Uji keempat gear.

### A8. Garden penuh bertumpuk

Dengan 20 dekorasi aktif, beberapa posisi hampir berimpit:

- Mushroom Ring (160,280) hanya 7.8 px dari hero 1 (165,286).
- Fallen Log (250,280) hanya 7.8 px dari hero 2 (245,274).
- Stone Lantern dan Glowcap Cluster berjarak 11.2 px.
- Glow Fern dan Worldroot Shard berjarak 15.8 px.
- Crystal Cluster dan Moonstone berjarak 18 px.

Dampak: dekorasi kecil saling menempel, sebagian tampak seperti serpihan di kaki
hero, dan taman kehilangan komposisi. Rekomendasi: slot penempatan dengan
collision radius, prioritaskan hero, atau kelompokkan dekorasi per area. Uji
state "semua dekorasi" sebagai acceptance test.

### A9. Dua tap tanpa penjelasan

`PixelList.pickAt` memilih baris pada tap pertama dan baru membeli/mengaktifkan
pada tap kedua. Footer berbunyi "Tap to buy and place", seolah satu tap. Dampak:
tap pertama terasa tidak responsif; tap kedua bisa tidak sengaja membeli.

Rekomendasi: footer dinamis "Tap again to buy" setelah selected, atau tambah
tombol USE/BUY di bawah list. Alternatif: tap pertama membuka detail item,
tombol detail yang membeli.

### A10 dan A11. Dex detail dan varian

Dex detail memakai kartu cream tanpa plate gelap. Jamur cream seperti Mossbell
memiliki stem cream yang menyatu dengan kartu; hanya outline tipis yang
memisahkan. Field Note sudah benar dengan plate gelap, jadi detail sebaiknya
konsisten.

Varian dirender lewat `e.vars[sp]` yang hanya bernilai 0/1. Akibatnya semua varian
mendapat sparkle violet; cabang gold untuk `variant == 2` tidak pernah terjadi.
Metadata hanya "Common - Moss", tanpa label varian. Rekomendasi: teruskan
`SpeciesData.VAR[sp]` ke `SpriteFactory`, dan tambahkan "Nocturnal variant" atau
"Seasonal variant" di metadata.

### A12. Kartu memotong lore dan varian

`UIKit.card` membungkus setiap baris menjadi maksimal 2 baris, lalu memotong
total detail menjadi 2 baris. Untuk species dengan lore panjang, baris varian
hilang. Untuk duplikat, bonus muncul di detail dan di reward chip.

Rekomendasi: prioritaskan rarity, habitat, lalu varian; tampilkan lore di Dex
detail, bukan di kartu reward. Hapus baris bonus duplikat dari detail.

### A13, A15, A16, A17, A18

- Settings memakai `launchDexCount` / `countLaunch` (50), bukan total 60.
  Ganti ke `dexCount` / `COUNT` atau label "LAUNCH 18/50".
- `GameEngine.save` tidak mengembalikan hasil. Gear, Biomes, dan Settings
  menampilkan sukses walau storage gagal. Kembalikan Boolean dan tampilkan error
  yang persisten di layar aktif.
- Nama panjang membuat tag dan nama berdempetan. Tambah jarak vertikal atau
  kecilkan tag untuk nama lebih dari 16 karakter.
- `ExpeditionEngine.addEp` tidak membatasi `ep[b]` di 600, sementara HUD
  menampilkan nilai mentah. Cap nilai atau tampilkan "600+".
- `ExpeditionEngine.hint(e)` tidak menerima indeks biome, jadi semua locked row
  mendapat hint yang sama. Buat `hintFor(eng, i)`.

### A19 dan A20

Night mode hanya menggeser ground 16% dan foliage 12%, sehingga screenshot malam
hampir identik dengan siang. Naikkan shift, ubah sky, atau tambah bintang.
Harga dan reward memakai PixS 12 px; glyph C/0 dan 5/8 mudah tertukar. Gunakan
PixM untuk angka penting, atau ganti suffix C dengan ikon coin.

## Rekomendasi urutan perbaikan

1. **Text safety:** A1, A2, A16. Uji semua teks terpanjang.
2. **Informasi dan ekonomi:** A3, A4, A7, A17, A18. Ini yang paling terasa
   sebelum store.
3. **Interaksi:** A5, A6, A9, A14, A15. Jangan biarkan pilihan atau tiket
   menipu pemain.
4. **Visual garden dan kartu:** A8, A10, A11, A12, A19, A20.
5. **Polish:** A13, A21, A22, A23, lalu B1 sampai B10.

## Verifikasi

- Build fr165 dan fr165m: sukses, 0 warning.
- Test: 22/22 PASS.
- Package final: `bin/MushroomTales-v1.0.0.iq`, 179,396 byte.
- Screenshot final: 10 state di `docs/screens/`.
- Screenshot audit: 12 state di `docs/audit/`.
- Physical FR165, battery, outdoor readability, dan peak memory masih pending.

Audit awal tidak mengubah kode final. Source produksi dikembalikan setelah
screenshot audit, lalu package di-build ulang. Semua temuan sudah diperbaiki
pada pass remediasi; lihat tabel Status pasca-remediasi di bawah.

## Status pasca-remediasi

Semua temuan HIGH, MEDIUM dan polish sudah dikerjakan. Audit di atas tetap
disimpan sebagai catatan temuan awal; tabel ini adalah status build setelah
perbaikan dan build ulang.

| ID | Status | Perbaikan |
|---|---|---|
| A1 | Fixed | Onboarding step 3 memakai panel 290 x 104, judul "Your Night Garden", body 3 baris 18 px. |
| A2 | Fixed | Dex detail memakai kartu 246 x 294, plate gelap 128 px, CLOSE di bawah lore. |
| A3 | Fixed | Footer list menampilkan deskripsi row dan aksi dua tap; efek gear, progress biome, hint dan deskripsi setting terlihat. |
| A4 | Fixed | EP bar punya track gelap dan fill aqua; teks di-clip dua warna; nilai dibatasi 600. |
| A5 | Fixed | Glow bush hanya 2,5 detik, lalu hint berubah menjadi "Trust your memory". |
| A6 | Fixed | BACK pada encounter yang belum selesai mengembalikan tiket. |
| A7 | Fixed | Field Compass membuka hint syarat per trail; tanpa Compass hanya hint umum. |
| A8 | Fixed | Dekorasi digeser deterministik menjauhi dua hero dan dekorasi lain. |
| A9 | Fixed | Baris kedua footer menjelaskan aksi dua tap. |
| A10 | Fixed | Dex detail memakai plate gelap; tile known memakai jendela gelap. |
| A11 | Fixed | Varian memakai tipe species (nocturnal/seasonal), label di tag, dan sparkle gold benar. |
| A12 | Fixed | Kartu bisa 3 detail tanpa reward; inspect memakai tag varian; bonus duplikat tidak dobel. |
| A13 | Fixed | Settings memakai dex total / 60 dan streak. |
| A14 | Fixed | Flash list memakai Timer 2 detik dan panel banner atas. |
| A15 | Fixed | Save mengembalikan Boolean; Gear/Biomes/Settings menampilkan error save. |
| A16 | Fixed | Tag, nama, plate, detail, chip dan tombol kartu diberi jarak baru. |
| A17 | Fixed | Trail EP dan tampilan HUD dibatasi 600. |
| A18 | Fixed | `hintFor(eng, i)` memberi syarat per biome. |
| A19 | Fixed | Night mode memakai shift cool palette yang lebih kuat. |
| A20 | Fixed | Nilai list memakai PixM, reward chip PixM, suffix C HUD dihapus. |
| A21 | Fixed | Onboarding step 3 menjelaskan tap garden, DEX dan disclaimer. |
| A22 | Fixed | Nilai RESET memakai coral dan konfirmasi tetap ada. |
| A23 | Fixed | Halaman 2 menampilkan "ARROW FOR NEXT BIOME". |
| B1 | Fixed | Deskripsi row gear/decor memakai prefix GEAR/DECOR. |
| B2 | Fixed | Ikon biome berbeda: tree, mushroom, water, spore, moon. |
| B3 | Fixed | Baris bonus duplikat dihapus; reward chip tetap total. |
| B4 | Fixed | Teks mati dihapus; streak ditampilkan di Settings. |
| B5 | Fixed | CLOSE menu 32 px. |
| B6 | Fixed | Onboarding hanya maju lewat tombol NEXT/BEGIN. |
| B7 | Fixed | Onboarding menjelaskan tap garden. |
| B8 | Fixed | Forest kosong menampilkan "Find your first mushroom". |
| B9 | Fixed | Haptics pendek pada pilih, beli, buka detail, dan halaman. |
| B10 | Fixed | Forest Blessing 100 Coins menjadi sink repeatable setelah semua gear/dekor. |
| UI | Fixed | Semua panel/tombol/chip/kartu memakai pixel chamfer; semua ellipse garden memakai pixel ellipse; bush Pick adalah run 32x32. |

Build setelah remediasi: 22/22 test, 0 warning. Monitor capture dipindahkan ke
monitor kiri (monitor 2, X=-1260 Y=266) sejak simulator start. Package final
dicatat di `docs/FINAL-REPORT.md`.

# FISH TANK: Handover Context

**Snapshot:** 30 November 2026  
**Project:** `D:\Garmin\Fish Tank App`  
**Repository:** `https://github.com/albiruby/garminwatchiqapp`  
**Branch:** `main`  
**Status:** implemented, simulator-audited, real-device acceptance and store upload pending

Dokumen ini merangkum project dari awal sampai kondisi terakhir. Gunakan bersama `README.md`, `docs/FISH-TANK-REPORT.md`, `docs/store-listing.md`, dan `bin/BUILD-REPORT.txt`.

---

## 1. Ringkasan produk

FISH TANK adalah **Connect IQ device app** untuk jam Garmin bulat. Pemain merawat akuarium pixel-art, mengoleksi 36 spesies ikan, membangun tank, mengikuti quest, dan menjalankan mini-game. Ekonomi utamanya berasal dari lari:

- Lari dengan app Run bawaan Garmin.
- Buka FISH TANK setelah lari.
- Setiap lari baru dibayar sekali: 100 m = 1 koin, maksimal 300 koin per hari.
- Lari dan langkah dari minggu yang sama sebelum app dipasang ikut dihitung.
- Tidak ada akun, HP, internet, atau cloud. Semua data tersimpan di jam.

---

## 2. Fakta rilis saat ini

| Item | Nilai |
|---|---|
| Nama app | FISH TANK: Pocket Aquarium |
| Tipe | Watch app / device app |
| App ID | `f15a7c2e8b4d4e6a9c3d1b0e5a7f2c91` |
| Versi | **1.1.0** |
| minApiLevel | 4.2.0 |
| Permission | `UserProfile` |
| Manifest target | **63 device** |
| Package sekarang | **59 device** |
| Package store | `bin\FishTank-v1.1.0-59devices.iq` |
| Ukuran package | **9,45 MB** |
| Binary dalam package | **72** |
| Device ID terpetakan | **59** |
| Unit test | **50/50 PASS** |
| Compile 59 device | **59/59 OK** |
| Sideload | `bin\FishTank-sideload-fr165-fr57047.zip` |
| Signing key | `%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der` |
| MD5 key tercatat | `606dc14c68e85256773b44df148f49a3` |
| Git Fish Tank | source `6f3db93`, docs `33e3e33`, handover ini setelahnya |
| Status store | **belum upload** |
| Real-device test | **belum** |

Catatan git: repo dipakai beberapa project. HEAD repository saat snapshot bisa lebih baru dari commit Fish Tank karena ada commit project lain. Untuk Fish Tank, acuan source adalah `6f3db93`; docs sebelum handover ini adalah `33e3e33`.

---

## 3. Artefak yang harus diserahkan

| Artefak | Path | Status |
|---|---|---|
| Store package | `bin\FishTank-v1.1.0-59devices.iq` | siap, belum upload |
| Sideload FR165/FR570 47 | `bin\FishTank-sideload-fr165-fr57047.zip` | siap |
| Build report | `bin\BUILD-REPORT.txt` | ada |
| Arsip v1.0.0 | `bin\_archive\FishTank-v1.0.0.iq` | ada |
| Source reference | `D:\Garmin\FishTank-source-reference.zip` | ada, 0,23 MB |
| Laporan produk | `docs\FISH-TANK-REPORT.md` | ada |
| Store listing | `docs\store-listing.md` | ada, checklist belum dicentang |
| Screenshot audit | `docs\screens\` | 47 file, sebagian dari v1.0.0 |
| Store images | `docs\store\` | masih v1.0.0, belum menampilkan glance |

`bin` sengaja dijaga minimal 4 item: package, sideload zip, build report, dan `_archive`.

---

## 4. Fitur lengkap

### Move

- Run-to-Earn dari riwayat aktivitas.
- Lari sebelum install dalam minggu yang sama tetap dihitung.
- Kartu `RUN FOUND` / `RUN REWARD`.
- Step Hunter 3k/5k/8k/10k.
- Consistency streak mingguan.
- Distance milestone 25 sampai 500 km.
- Activity Journal.
- Fallback jarak harian kalau riwayat lari tidak tersedia.

### Collect

- 36 spesies di 5 habitat: Tropical, Freshwater, Fantasy, Frozen, Deep Sea.
- Fishdex.
- Telur, hatch, lari mempercepat hatch.
- Varian Shiny, Golden, Ghost, Giant.
- Personality, level, evolusi, breeding.

### Care dan Build

- Feed dengan makanan favorit per spesies.
- Clean kaca.
- Pet ikan.
- Ikan tidak mati.
- 16 dekorasi.
- Habitat synergy.
- Aquarium level 1 sampai 5, kapasitas sampai 8 ikan.
- Rating sampai 5 bintang.

### Explore dan mini-game

- 5 region ekspedisi, 2 region membuka tema baru.
- Bubble Pop: 20 detik, tap atau lane UP/DOWN + START.
- Treasure Dive: 5 kedalaman, 3 cave, 3 nyawa.
- Fish Racing: pilih ikan, boost, reward.

### Compete

- Quest harian dan mingguan.
- 33 trophy.
- Aquarium League mingguan.

### Events

- 15 event tahunan, berulang tanpa update.
- Ramadan, Idul Fitri, Imlek dengan tanggal otomatis dan koreksi Hijriah.
- Race Day, ulang tahun, anniversary tank.
- Arus Minggu Ini: aturan, ikan diskon, pengunjung langka, mini-game sorotan.
- Ikan edisi khusus per event.

### Display, glance, performa

- 3 art style: Modern Pixel, Minimalist, Pseudo-3D.
- 6 tema.
- Font Pixelify Sans per resolusi.
- Touch dan tombol.
- Glance di daftar UP/DOWN dari watch face: koin, level, mini tank.
- Frame rate adaptif 15/12/10/7,5 fps.
- Gerakan berbasis waktu nyata.
- Pekerjaan per menit dan autosave dipecah ke beberapa frame.

---

## 5. Arsitektur kode

| Area | File utama | Fungsi |
|---|---|---|
| Entry app | `source/FishTankApp.mc` | lifecycle, load engine, `getGlanceView` |
| Input | `source/FishTankDelegate.mc` | tap, swipe, select, back, menu |
| Layar utama | `source/FishTankView.mc` | render tank, kartu, build, input |
| State game | `source/Aquarium/AquariumEngine.mc` | semua state, save, tick, reward |
| Ikan | `source/Aquarium/FishEntity.mc`, `FishMovement.mc` | data ikan, gerak, target, clamp Y |
| Renderer | `source/Aquarium/AquariumRenderer.mc` | grid, sprite, cache, bounds |
| Style | `source/Render/ModernRenderer.mc`, `MinimalRenderer.mc`, `DepthRenderer.mc`, `PlantKit.mc` | 3 art style |
| Data | `source/Data/FishDatabase.mc`, `ItemDatabase.mc`, `SpriteData.mc`, `ThemeDatabase.mc` | tabel dan sprite |
| Save | `source/Data/SaveManager.mc` | versi save, migrasi, part keys |
| UI | `source/UI/Screens.mc`, `PixelList.mc`, `FishScreens.mc`, `EventScreens.mc`, `AquariumHUD.mc` | menu, list, HUD, dialog |
| Glance | `source/GlanceView.mc` | glance preview |
| Mini-game | `source/Minigames/MiniGames.mc` | 3 game |
| Gameplay | `source/Gameplay/*.mc` | activity, economy, quest, trophy, event, league, habitat, health |
| Scaling | `source/UI/Scale.mc` | canvas 390 ke resolusi asli |
| Preview | `source/Preview.mc` | screenshot mode, `ON = false` |

### Data penting

| Data | File | Nilai |
|---|---|---|
| Spesies | `source/Data/FishDatabase.mc` | `COUNT = 36`, `NAME`, `HAB`, `RARITY`, `SHAPE`, `TAIL`, `COLORS`, `MARKS`, `SPEED`, `SYN` |
| Dekorasi | `source/Data/ItemDatabase.mc` | `DECOR_COUNT = 16` |
| Habitat | `FishDatabase.HABITAT` | 5 nama |
| Region | `source/Gameplay/ExpeditionSystem.mc` | 5 region, `KM`, `DESC` |
| Quest | `source/Gameplay/QuestSystem.mc` | template `DAILY`, `WEEKLY` |
| Trophy | `source/Gameplay/AchievementSystem.mc` | `COUNT = 33` |
| Event | `source/Gameplay/EventSystem.mc` | `COUNT = 15` |
| Kalender | `source/Gameplay/Calendar.mc` | event tetap, Ramadan, Eid, LNY |
| Ekonomi | `source/Gameplay/EconomySystem.mc`, `RewardSystem.mc` | harga, grant, ledger |

### Sprite dan batas gerak

- `SpriteData`: grid **18 x 12**.
- Palet: `0` outline, `1` body, `2` shade, `3` highlight, `4` fin, `5` white, `6` eye, `7` accent, `8+` marks.
- Ikan dibuat dari parameter `SHAPE`, `TAIL`, `COLORS`, `MARKS`, bukan bitmap.
- Dekorasi dan icon memakai character grid.
- `AquariumRenderer.bounds(f, eng)`:
  - X: `70 - r` sampai `320 + r`
  - Y: `92 - r` sampai `floorY - 16`
  - `floorY = 300` untuk Modern/Minimal
  - `floorY = 318` untuk Depth
  - `r` berasal dari `HabitatSystem.room(eng)`
- `FishMovement`:
  - `CX = 195`, `CY = 195`
  - `R2 = 158 * 158`
  - posisi di-clamp ke `renderer.bounds` setiap frame
- `FishEntity`: posisi awal `y = 120.0` sampai `240.0`.
- Kalau sprite kucing lebih tinggi, ubah `bounds`, `floorY`, dan `FishMovement` bersama-sama.

### Persistence

`SaveManager` memakai beberapa key:

- `tank`: state inti.
- `tank_tx`: reward ledger.
- `tank_x`: bagian tambahan.

Masing-masing nilai dibatasi 32 KB. Save punya versi dan migrasi. `AquariumEngine.save()` memangkas ledger kalau storage penuh. Jangan mengubah format tanpa menambah migrasi.

### Scaling

- Semua layout ditulis untuk canvas **390 x 390**.
- `Scale.init()` membaca lebar layar.
- `Scale.on = true` kalau lebar bukan 390.
- `ScaledDc` memetakan draw dan hit test.
- Font tidak diskalakan; setiap resolusi punya set font sendiri.
- `Scale.mip = true` untuk layar di bawah 300 px.
- Cache bitmap icon hanya dipakai saat `!Scale.on`. `ScaledDc` tidak bisa menskalakan bitmap, jadi cache dimatikan di layar non-390.
- Dock MIP memakai cell 32 px dan icon 2 px; AMOLED memakai cell 40 px dan icon 3 px.
- Dock berada di `0.83 h`.

### Glance

- `FishTankApp.getGlanceView()` mengembalikan `FishTankGlanceView`.
- `source/GlanceView.mc` memakai font `PixG` 14 px, scope `glance`.
- Glance membaca key `tank` untuk koin dan level.
- Glance tidak memuat engine atau sprite atlas.
- `onStart` berhenti sebelum `Scale.init()` saat `isGlanceModeEnabled`, karena glance punya budget memori kecil.
- HUD glance memakai strip terukur, inset atas 10 px dan kiri 18 px di canvas besar, margin kanan aman.
- Teks nama app pada fallback sistem memakai font Garmin dan tidak bisa diganti. Glance custom yang menggantikannya.

---

## 6. Riwayat pekerjaan

| Tanggal | Commit | Peristiwa |
|---|---|---|
| 24 Nov 2026 | `4c54773` | FISH TANK pertama untuk Forerunner 165 |
| 24 Nov 2026 | `2a4eb84` | README fitur dan screenshot |
| 24 Nov 2026 | `5aba428` | Event tahunan, event pribadi, rotasi mingguan |
| 24 Nov 2026 | `1f6a68e` | Audit, fallback progression, storage safety |
| 24 Nov 2026 | `defa423` | Fix text overflow dan tutorial focus |
| 24 Nov 2026 | `25d1902` | Paket v1.0.0 untuk Connect IQ Store |
| 24 Nov 2026 | `37f6880` | v1.1.0: run sebelum install, adaptive frame pacing |
| 25 Nov 2026 | `fa78a34` | Audit jangka panjang |
| 25 Nov 2026 | `c2c2542` | Dukungan AMOLED bulat 360-454 px |
| 25 Nov 2026 | `a711b77` | Dukungan MIP 218-280 px dan Venu 2 |
| 26 Nov 2026 | `fac9778` | Performa multi-device tanpa mengubah art |
| 27 Nov 2026 | `5f66ce7` | Manifest 63 device dan UI fit fixes |
| 27 Nov 2026 | `d05efbb` | Bubble Pop HUD di atas gelembung |
| 27 Nov 2026 | `4c4f31a` | Laporan produk dan fitur |
| 27 Nov 2026 | `6f3db93` | Glance preview dan dock MIP lebih kecil |
| 27 Nov 2026 | `6ad07e4` | Update laporan ke build glance |
| 27 Nov 2026 | `33e3e33` | Rapikan EOF laporan |

---

## 7. Audit UI/UX dan perbaikan

Audit visual FR165: 26 layar.

- Tank, Main, Shop Fish, Inventory, Fish Profile, Quests, Activity, Expedition.
- Games, Fishdex, Trophies, League, Profile, Settings, Shop Decor, Events.
- Bubble Pop, Treasure Dive, Fish Racing.
- Card Gift, Card Run, Card Event, Build, Coach.
- Style picker, theme picker, Bubble Pop fixed.

Device matrix yang sudah di-capture: 240, 280, 360, 416 px (tank, main, settings), plus dock penuh FR165 dan fenix 7X, plus glance FR165 261x124 dan fenix 7X 191x63.

Perbaikan yang sudah dilakukan:

| Temuan | Perbaikan |
|---|---|
| Footer Activity terpotong | Footer ke `0.85 h`, teks dipendekkan |
| Footer Games terpotong | Teks menjadi `3 plays a day` |
| Deskripsi Expedition terpotong | Deskripsi diperpendek |
| Featured Events terpotong | Pakai nama ikan, sublabel harga |
| Bubble Pop tertutup gelembung | HUD dan banner digambar setelah playfield, pill gelap |
| Feed/clean sempat menghapus tampilan AMOLED | Scene rebuild guard hanya MIP |
| Glance terpotong di layar bulat | Font `PixG` 14 px, strip terukur, inset aman |
| Icon dock MIP kegedean | Cache bitmap dimatikan saat `Scale.on`, cell 32, icon 2 |
| Dock Fenix terlalu mepet bezel | Dock `0.83 h` |

Catatan: style/theme picker memang menutup bagian bawah tank sebagai modal preview, bukan tabrakan teks.

---

## 8. Build, test, dan packaging

### Prasyarat

- Windows.
- Garmin Connect IQ SDK **9.3.0**.
- Developer key di `%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der`.
- PowerShell.
- Untuk 63 device: definisi 4 device legacy harus terpasang di SDK Manager.

### Test

```powershell
cd "D:\Garmin\Fish Tank App"
.\tools\build.ps1 -Test
```

Hasil terakhir: **50/50 PASS**.

### Build semua device yang tersedia

```powershell
.\tools\build.ps1
```

Kalau manifest masih 63 dan 4 device legacy belum terpasang, build akan berhenti di `enduro2`. Untuk package 59, filter sementara 4 device legacy dari `manifest.xml`, build, lalu restore manifest.

### Package store 59 device

```powershell
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
$key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der"
& "$sdk\bin\monkeyc.bat" -e -r -f "monkey.jungle" `
  -o "bin\FishTank-v1.1.0-59devices.iq" -y $key
```

Package harus dibangun dengan manifest 59 device. Setelah selesai, restore `manifest.xml` ke 63.

### Sideload

```powershell
.\tools\build.ps1 -Only fr165,fr57047mm
Compress-Archive -Path bin\FishTank-fr165.prg,bin\FishTank-fr57047mm.prg `
  -DestinationPath bin\FishTank-sideload-fr165-fr57047.zip -Force
```

Sideload zip hanya untuk testing di jam, bukan untuk store.

### Setelah build

- Hapus `*.log`, `*.prg`, `*.prg.debug.xml`, `gen`, `mir`, dan folder build sementara.
- Sisakan 4 item di `bin`: `.iq`, sideload zip, `BUILD-REPORT.txt`, `_archive`.
- Perbarui `bin\BUILD-REPORT.txt`.

---

## 9. Status release dan gate

### Sudah selesai

- 63 device di manifest.
- 59 device buildable.
- Package 59 device, 9,45 MB, 72 binary.
- 50/50 unit test.
- 59/59 compile.
- Audit visual FR165 26 layar.
- Fix Bubble Pop, footer, Expedition, Events.
- Feed/clean guard MIP-only.
- Glance preview.
- Dock MIP lebih kecil.
- README, laporan produk, store listing, build report.
- `main` = `origin/main` untuk Fish Tank.

### Belum selesai

1. **Real-device acceptance** FR165 dan fenix.
2. **Store upload** dan checklist.
3. **Store screenshots** masih v1.0.0 dan belum menampilkan glance.
4. **Interactive audit**: beli, hatch, claim, semua slot Build, mini-game intro/result/BACK, save/reload, onboarding.
5. **Empty/extreme state**: 0 ikan, 8 ikan, 36 Fishdex, 33 trophy, 10 Settings, long text.
6. **Device matrix** lanjutan: MIP memory, button-only Instinct/D2, touch-only Venu/vivoactive.
7. **4 device legacy**: `enduro2`, `venu2`, `venu2plus`, `venu2s` belum ada definisi SDK 9.3.
8. **Glance real-device**: posisi daftar glance, masking layar bulat, fresh install tanpa save, save penuh.

### Gate real-device yang wajib

- Sideload `bin\FishTank-sideload-fr165-fr57047.zip` (ekstrak PRG) atau build PRG dengan `tools\build.ps1 -Only fr165,fr57047mm`.
- Lari 2 km atau 5 km pagi dengan app Run bawaan.
- Install atau buka FISH TANK malam.
- Pastikan kartu `RUN FOUND` muncul dan quest 2 km / 1 run selesai.
- Cek Activity Journal.
- Cek feed, clean, pet, menu, Build, satu mini-game.
- Cek glance dari UP/DOWN, tap masuk app.
- Cek FPS dan battery.
- Cek migrasi save lama.

### Gate store

- [ ] Real-device test selesai.
- [ ] Versi 1.1.0 belum pernah diupload. Kalau sudah, naikkan ke 1.1.1.
- [ ] Screenshot store diperbarui.
- [ ] Checklist di `docs/store-listing.md` dicentang.
- [ ] Upload `bin\FishTank-v1.1.0-59devices.iq`.
- [ ] Isi title, deskripsi EN/ID, What's New, kategori, permission note.
- [ ] Backup `developer_key.der`.

---

## 10. Batasan dan risiko

1. Empat device legacy belum masuk package 59.
2. Lima device Batik-only tidak ditambahkan: `fenix9pro51mm` (font 466), `venux1` (persegi), `instinct3solar45mm`, `instincte40mm`, `instincte45mm` (semioctagon).
3. Real-device `getUserActivityHistory()` belum diverifikasi.
4. Glance baru diverifikasi di simulator.
5. Pada MIP 218-280, scene rebuild guard masih aktif. Feed/clean bisa menyembunyikan overlay sebentar.
6. Interactive dan empty/extreme state belum lengkap.
7. Store screenshot masih v1.0.0.
8. UI app berbahasa Inggris; store copy tersedia EN/ID.
9. Kalau v1.1.0 sudah diupload, package ini tidak bisa dipakai lagi.
10. Project belum punya `.gitignore`. Jangan commit key, log, `gen`, `mir`, atau artefak build.
11. Repo dipakai beberapa project. Jangan revert commit project lain saat merge.

---

## 11. Keamanan, privasi, lisensi

- Permission hanya `UserProfile`.
- Data dibaca: tanggal, jenis olahraga, jarak, durasi lari.
- Tujuan: membayar reward lari.
- Tidak ada network, akun, HP, atau cloud.
- Data disimpan lokal di jam.
- Signing key ada di luar repo. Backup key. Jangan pernah commit `developer_key.der`.
- Font Pixelify Sans oleh Stefie Justprince, SIL Open Font License 1.1.
- Jangan mengganti App ID FISH TANK untuk versi kucing. Buat App ID baru.

---

## 12. Mulai dari mana untuk penerus

1. Clone repo.
2. Buka `D:\Garmin\Fish Tank App`.
3. Install Connect IQ SDK 9.3.
4. Pastikan `developer_key.der` tersedia.
5. Jalankan `.\tools\build.ps1 -Test`.
6. Baca `README.md`, `docs/FISH-TANK-REPORT.md`, `docs/store-listing.md`.
7. Cek `bin\BUILD-REPORT.txt`.
8. Lakukan real-device test.
9. Perbarui screenshot store.
10. Upload package atau naikkan versi ke 1.1.1.

---

## 13. Peta file penting

| Kebutuhan | File |
|---|---|
| Entry app | `source/FishTankApp.mc` |
| Layar utama | `source/FishTankView.mc` |
| Input | `source/FishTankDelegate.mc` |
| State dan save | `source/Aquarium/AquariumEngine.mc`, `source/Data/SaveManager.mc` |
| Sprite | `source/Data/SpriteData.mc` |
| Renderer | `source/Aquarium/AquariumRenderer.mc` |
| Gerak dan Y limit | `source/Aquarium/FishMovement.mc`, `FishEntity.mc` |
| Data 36 ikan | `source/Data/FishDatabase.mc` |
| Data 16 dekorasi | `source/Data/ItemDatabase.mc` |
| Quest | `source/Gameplay/QuestSystem.mc` |
| Trophy | `source/Gameplay/AchievementSystem.mc` |
| Event | `source/Gameplay/EventSystem.mc`, `Calendar.mc` |
| Region | `source/Gameplay/ExpeditionSystem.mc` |
| Scaling | `source/UI/Scale.mc` |
| Glance | `source/GlanceView.mc` |
| String resource | `resources/strings/strings.xml` |
| Font config | `resources*/fonts/fonts.xml` |
| Build config | `monkey.jungle` |
| Manifest | `manifest.xml` |
| Store copy | `docs/store-listing.md` |
| Laporan lengkap | `docs/FISH-TANK-REPORT.md` |
| Build report | `bin/BUILD-REPORT.txt` |

---

## 14. Status handover

| Area | Status |
|---|---|
| Source code | siap |
| Data tables | siap |
| Renderer dan movement | siap |
| UI labels | siap, sebagian hardcoded |
| Font per resolusi | siap |
| Package 59 | siap |
| Sideload | siap |
| Unit test | 50/50 |
| Real device | belum |
| Store upload | belum |
| Store screenshot | belum diperbarui |
| 63-device package | belum, butuh 4 definisi legacy |

Handover ini bukan pengganti real-device test. Jangan upload ke store sebelum gate di bagian 9 selesai.

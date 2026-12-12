# Dino Clash (Garmin Connect IQ Device App)

Game pertarungan dinosaurus *turn-based* 1v1 orisinal bergaya pixel art retro 4-bit (60 dinosaurus = 20 lini × 3 evolusi, 35 skill termasuk 7 jurus pamungkas Tahap 3), 100% gratis & *offline*, terintegrasi dengan langkah harian (*steps*) dan riwayat aktivitas Garmin (lari/kardio & *strength*).

## Fitur Utama
* **Renderer Dino Prosedural (`DinoSprites.mc` + `DinoRenderer.mc`)**: 60 dinosaurus digambar dari span piksel 24×24 + palet 7 warna per spesies. Tidak ada lagi 60 file PNG; sprite diskalakan 3× (72×72) di layar ≥360 dan 2× (48×48) di 218–280, plus arena pad di bawah karakter.
* **Battle VFX & animasi**: serangan bergerak, layar bergetar, flash putih saat kena hit, popup damage, dan efek partikel per elemen (api, air, daun, petir, batu, bayangan, baja).
* **Custom Pixel Font (BMFont)**: seluruh teks memakai Pixelify Sans (`resources/fonts/pixelify_xs/sm/lg.fnt`), tanpa fallback ke font sistem Garmin.
* **Responsive Safe-Zone Engine (`UiLayout.mc`)**: Menghitung *inscribed safe bounds* secara matematis (`sqrt(R^2 - dy^2)`) untuk seluruh layar bulat (218×218 hingga 454×454), baik tombol fisik maupun layar sentuh.
* **Integrasi Kebugaran Offline (`FitnessSync.mc`)**:
  * `ActivityMonitor.getInfo().steps` → 100 langkah = 1 Coin (aman reset tengah malam).
  * `UserProfile.getUserActivityHistory()` (API 3.3.0+) → bonus Coins & Evo Token dari aktivitas Lari/Kardio (`SPORT_RUNNING`, `SPORT_CYCLING`, `SPORT_SWIMMING`, `SPORT_WALKING`) dan Strength (`SPORT_TRAINING`, `SPORT_FITNESS_EQUIPMENT`).
  * Riwayat aktivitas dibungkus `try/catch`: perangkat/simulator tanpa data aktivitas tidak akan menggagalkan startup.

## Cara Build & Uji di VS Code (Connect IQ SDK)
1. Buka folder proyek di **Visual Studio Code** dengan ekstensi **Monkey C**.
2. Jalankan `Monkey C: Edit Products` untuk menyesuaikan daftar perangkat dengan SDK lokal yang terpasang.
3. Jalankan `Monkey C: Build Current Project` lalu uji di Simulator pada 3 profil:
   * **AMOLED Round:** `fr165` (390×390) atau `epix2pro47mm` (416×416)
   * **MIP Round:** `fr255` atau `fenix7` (260×260)
   * **Touch:** `venu3` (454×454) dan `vivoactive5` (390×390)

## Build via CLI (Connect IQ SDK 9.3.0)
```powershell
$mc  = "C:\Users\ALBIREO\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.0-2026-10-20-95888f262\bin\monkeyc.bat"
$key = "C:\Users\ALBIREO\developer_key.der"
& $mc -d fr165 -f monkey.jungle -o bin\DinoClash_fr165.prg -y $key -l 3 -w
```
`-l 3` = strict typecheck, `-w` = tampilkan warning. Launcher icon per-device di-routing lewat `monkey.jungle` (`resources-icon40/54/56/60/65/70`).

## Font Pixelify Sans (BMFont)
Seluruh teks memakai custom bitmap pixel font. Jika ingin me-render ulang dari file TTF resmi `PixelifySans-Bold.ttf`:
```bash
python3 scripts/build_pixelify_bmfont.py /path/to/PixelifySans-Bold.ttf
```

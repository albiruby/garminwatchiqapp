# Yuzu Onsen

Game onsen pixel-art yang santai untuk jam Garmin bulat AMOLED. Seekor kapibara berendam di kolam yang bentuknya ngikutin bezel jam. Langkah harianmu jadi Yuzu Coin, Yuzu dipakai buat melempar camilan dan menghias kolam, lalu hewan lain datang berendam sesuai jam, dekorasi, dan camilannya.

100% offline di jam: tanpa akun, tanpa server, tanpa izin jaringan, dan tidak ada data kesehatan yang keluar dari jam.

![Kolam di empat waktu, tiga gaya](docs/screens/pool.png)

![Lempar, Napas, Buku Tamu, Dekorasi, Perayaan](docs/screens/screens.png)

![Glance](docs/screens/glance.png)

> Gambar di atas dirender dari kode app oleh alat uji di komputer, bukan tangkapan simulator Connect IQ.

## Isi game

- **Kolam utama**: 4 periode waktu (Pagi 05:00, Siang 11:00, Sore 16:00, Malam 19:00), 4 musim, uap yang menipis pelan-pelan selama 6 jam. Air hangat selalu gratis.
- **Langkah jadi Yuzu**: 100 langkah = 1 Yuzu, sisanya disimpan untuk berikutnya.
- **36 tamu**: 12 hewan x 3 kostum, termasuk tamu musiman, akhir pekan, dan Tahun Baru. Yang belum pernah datang peluangnya 3x.
- **Lempar**: 4 camilan yang memikat tamu tertentu selama 2 jam.
- **Toko**: 10 dekorasi untuk 2 tempat, 3 gaya kolam. Yang sudah dibeli bebas dipasang dan dilepas.
- **Napas**: 4-2-4 detik, 60 atau 90 detik, dipandu getar. +5 Yuzu, maksimal 3x sehari.
- **Tanpa tamat**: tiap tamu punya 4 stempel (1, 5, 15, 40 kunjungan) dan peringkat onsen naik terus tanpa batas.
- **Suasana**: Stress dan Body Battery cuma mengubah kata "Rileks" / "Tarik napas?". Kalau datanya tidak ada, tulisannya "Tenang", bukan angka nol.
- Bahasa Inggris dan Indonesia, ikut bahasa jam.

Aturan lengkap, angka, dan tabel tamu ada di [docs/PRD.md](docs/PRD.md).

## Kontrol

| | Tombol | Sentuh |
|---|---|---|
| Pindah pilihan | UP / DOWN | geser atas / bawah |
| Pilih | START | ketuk |
| Kembali | BACK | geser kanan |

## Build

Butuh Connect IQ SDK dan developer key di komputer.

```powershell
tools\build.ps1            # semua jam di manifest.xml ke bin\
tools\build.ps1 -Run       # build fr165 lalu buka di simulator
tools\build.ps1 -Test      # unit test (:test) di simulator
tools\build.ps1 -Only fr165,venu3
```

Kodenya sengaja sebagian besar tanpa tipe, seperti Fish Tank, jadi jangan pakai `-l 3` (strict).

## Status pengujian

| Pemeriksaan | Status |
|---|---|
| Parser Monkey C + unit test + skenario penuh lewat tiruan Toybox di komputer | lolos: 25 unit test, 22 skenario, 360/390/416/454 px, EN dan ID |
| Compile `monkeyc` | **belum dijalankan** |
| Simulator Connect IQ | **belum dijalankan** |
| Jam fisik | **belum dijalankan** |

Tiruan itu tidak membuktikan batas memori, kecepatan gambar, atau perbedaan API tiap jam. Sebelum rilis, jalankan `tools\build.ps1` lalu `-Test` dan `-Run`.

## Struktur

| Folder | Isi |
|---|---|
| `source/Core` | aturan main tanpa UI: `OnsenState`, `StepEconomy`, `SpawnEngine`, `Milestones`, `StorageManager`, `Biometrics`, `BreathGuide`, `DayClock`. Semua angka ada di `Config.mc` |
| `source/Data` | tamu, dekorasi, camilan, dan `SpriteData.mc` (hasil generate) |
| `source/Render` | sprite RLE dan gambar kolam |
| `source/UI` | semua layar dan glance |
| `test` | unit test |
| `tools` | `sprite_art.py` (sumber gambar), `make-sprites.py`, `make-icon.py`, `make-fonts.py`, `build.ps1` |

Mengubah gambar: edit `tools/sprite_art.py`, lalu `python -I tools/make-sprites.py preview.png` (butuh Pillow).

![36 tamu](docs/screens/guests.png)

Font: [Pixelify Sans](https://github.com/eifetx/Pixelify-Sans), lisensi SIL OFL 1.1 (`fonts/src/OFL.txt`). Angka 2, 3, 5, 7 dan huruf B, C, c, f digambar ulang supaya harga mudah dibaca.

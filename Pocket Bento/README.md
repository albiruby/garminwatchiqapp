# Pocket Bento

Watch app Garmin Connect IQ untuk **Forerunner 165 / 165 Music** (AMOLED 390×390). Rantang bento piksel di layar bundar: langkah harian menjadi Bento Coins, koin dimasak menjadi lauk, dan kombinasi tertentu membuka set spesial. 100% offline, tanpa izin apa pun.

Status v0.1.0: kompilasi `fr165` / `fr165m` sukses dengan strict typecheck, memakai definisi perangkat yang disusun dari data di dalam SDK (bukan unduhan SDK Manager). **Belum pernah dijalankan di simulator Garmin maupun jam fisik**, lihat [Wajib diuji sebelum rilis](#wajib-diuji-sebelum-rilis).

Isi 48 lauk, 12 set, petunjuk, dan geometri rantang ada di [docs/CONTENT.md](docs/CONTENT.md).

## Tampilan

Dirender dari kode sumber di browser, bukan dari simulator Garmin.

| Rantang | Arrange | Kitchen |
|---|---|---|
| ![](docs/screens/box-first-launch.png) | ![](docs/screens/arrange.png) | ![](docs/screens/kitchen.png) |

| Lauk baru | Set ditemukan | BentoDex |
|---|---|---|
| ![](docs/screens/new-dish.png) | ![](docs/screens/set-found.png) | ![](docs/screens/bentodex.png) |

## Kontrol

| Layar | Tombol | Sentuh |
|---|---|---|
| Rantang | UP/DOWN buka dan geser menu, START buka pilihan (tanpa menu: Arrange) | ketuk slot = ganti lauk slot itu, ketuk kotak koin = menu |
| Arrange | UP/DOWN ganti lauk, START simpan lalu ke slot berikutnya, BACK selesai | ketuk slot menyala = simpan, ketuk slot lain = pindah |
| Lauk baru | START langsung memasang lauk ke slotnya, BACK kembali memasak | ketuk = sama dengan START |
| Kitchen, BentoDex, Settings | UP/DOWN pilih, START buka, BACK kembali | geser dan ketuk |

## Build & test

Perlu Connect IQ SDK 9.3 dan perangkat `fr165` serta `fr165m` dari SDK Manager. Jalankan dari folder ini:

```powershell
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
$key = "<developer_key>.der"

# build dan jalankan di simulator
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\PocketBento.prg -y $key -w
& "$sdk\bin\connectiq.bat"
& "$sdk\bin\monkeydo.bat" bin\PocketBento.prg fr165

# unit test (13 test)
& "$sdk\bin\monkeyc.bat" -t -d fr165 -f monkey.jungle -o bin\Test.prg -y $key -w
& "$sdk\bin\monkeydo.bat" bin\Test.prg fr165 -t

# paket Store
& "$sdk\bin\monkeyc.bat" -e -r -f monkey.jungle -o bin\PocketBento.iq -y $key -w
```

Sideload: build dengan `-r`, lalu salin `PocketBento.prg` ke `GARMIN/APPS` lewat USB.

## Mengubah konten

Lauk, set, dan petunjuk ada di `tools/content.py`, gambar di `tools/sprites.py`, teks layar di `tools/ui_strings.py`. Setelah mengubahnya (perlu Python 3 dan Pillow):

```powershell
python tools/build_resources.py
```

Skrip ini menulis ulang `resources/strings`, `resources-ind`, `resources/jsonData`, `resources/fonts`, ikon, `source/data`, dan `docs/CONTENT.md`, serta gagal bila ada teks yang terlalu lebar.

ID lauk adalah posisi bit di data simpanan. Jangan mengubah urutannya setelah rilis.

## Wajib diuji sebelum rilis

- [ ] Unit test lewat `monkeydo ... -t`
- [ ] Tampilan semua layar, menu bawaan, dan Glance di simulator `fr165`, EN dan ID
- [ ] Glance di bawah 8 KB saat berjalan (Memory Viewer)
- [ ] Animasi uap 4 FPS dan pemakaian baterai
- [ ] Getaran, tombol, dan sentuh di jam fisik
- [ ] Langkah setelah tengah malam di jam fisik

Font: Pixelify Sans, SIL Open Font License (`tools/fonts/OFL.txt`), enam glyph digambar ulang.

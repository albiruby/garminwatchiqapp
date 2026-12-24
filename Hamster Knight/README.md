# Hamster Knight

Game auto-loot pixel art untuk Garmin Forerunner 165 / 165 Music (Connect IQ `watch-app` + glance).
100% offline, tanpa izin khusus, bahasa Inggris dan Indonesia. Versi 0.1.0.

Status 0.1.0: build `fr165` / `fr165m` sukses dengan SDK 9.3.1 (`-l 3`), tetapi memakai definisi device buatan sendiri dari dokumentasi publik, bukan file device resmi. Unit test 22/22 dan alur penuh lulus pada terjemahan otomatis kode ke JavaScript. **Simulator Garmin, jam fisik, dan ekspor `.iq` belum diuji.**

## Tampilan

Dirender dari kode project di 390x390, bukan dari simulator Garmin.

| Adventure | Buka peti | Boss Clash |
|---|---|---|
| ![](docs/screens/adventure.png) | ![](docs/screens/chest-reveal.png) | ![](docs/screens/boss-clash.png) |

| Koleksi | Toko | Tamat |
|---|---|---|
| ![](docs/screens/armory.png) | ![](docs/screens/shop.png) | ![](docs/screens/hero.png) |

## Build & test

Butuh Connect IQ SDK dan device Forerunner 165 / 165 Music dari SDK Manager.

```powershell
cd "Hamster Knight"
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
$key = "<developer_key>.der"
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\HamsterKnight.prg -y $key -l 3 -w   # build
& "$sdk\bin\connectiq.bat"                                                                    # simulator
& "$sdk\bin\monkeydo.bat" bin\HamsterKnight.prg fr165                                         # jalankan
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\test.prg -y $key -t                 # build unit test
& "$sdk\bin\monkeydo.bat" bin\test.prg fr165 -t                                               # jalankan unit test
& "$sdk\bin\monkeyc.bat" -e -r -f monkey.jungle -o bin\HamsterKnight.iq -y $key               # ekspor .iq
```

## Kontrol

| Input | Fungsi |
|---|---|
| Start / tap | Aksi utama (Buka Peti, BOSS!, Pakai, Beli) |
| Up / Down / swipe | Pindah menu atau pilihan |
| Tahan Up | Tab berikutnya di Koleksi dan di Peta & Toko |
| Back | Kembali |

## Struktur

| Folder | Isi |
|---|---|
| `source/core` | Save, ekonomi langkah, loot, bos, tabel data (tanpa UI) |
| `source/ui` | Font, tombol, sprite RLE, latar bioma, input |
| `source/views` | SCR-01 sampai SCR-06 dan layar tamat |
| `source/tests` | 22 unit test (`Toybox.Test`) |
| `tools` | Sumber pixel art, teks, angka keseimbangan, dan generatornya |
| `docs/PHASE0_CONTENT.md` | Daftar 45 gear, bioma, bos, ekonomi, tabel anchor |

`resources/sprites`, `resources/fonts`, semua `strings.xml`, `source/core/GameData.mc`, dan `docs/PHASE0_CONTENT.md`
dibuat otomatis. Ubah `tools/gamedata.py` atau `tools/sprites.py`, lalu jalankan `python3 tools/gen_assets.py`.
Cek keseimbangan dengan `python3 tools/balance_sim.py`.

## Keputusan yang melengkapi PRD

- Langkah di atas batas 10 peti menunggu di `carrySteps` dan menjadi peti saat antrean kosong lagi.
- Langkah hari yang terlewat diambil dari riwayat `ActivityMonitor` (sejauh yang disimpan jam).
- `biomeStepsProgress` berisi satu angka per bioma. Langkah selalu masuk ke bioma yang bosnya belum kalah; kelebihannya dibawa ke bioma berikutnya.
- Bit 5 di `unlockedBiomesBitmask` berarti game tamat.
- Save disimpan sebagai satu dictionary supaya tidak pernah tersimpan setengah.
- Angka 0-9 dan huruf B, C, G, S digambar ulang di grid Pixelify Sans, karena aslinya 5 sama dengan S.

## Checklist sebelum rilis

- [ ] Unit test dan alur penuh di simulator `fr165` resmi
- [ ] Memory Viewer saat Boss Clash
- [ ] Kelancaran 5-6 FPS, keterbacaan, dan haptic di jam fisik
- [ ] Ukuran dan animasi glance di jam fisik, EN dan ID
- [ ] Ekspor `.iq`

Font: Pixelify Sans, SIL Open Font License 1.1 (`tools/PixelifySans-OFL.txt`).

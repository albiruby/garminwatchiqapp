# Pocket Snow Globe

Watch app Garmin Connect IQ: layar bulat jam menjadi bola salju pixel art. 100% offline, tanpa izin.

## Build

Butuh Connect IQ SDK, berkas perangkat dari SDK Manager, dan developer key.

```sh
# Simulator
monkeyc -f monkey.jungle -d fr165 -o bin/globe.prg -y developer_key.der
monkeydo bin/globe.prg fr165

# Unit test
monkeyc -f monkey.jungle -d fr165 -o bin/test.prg -y developer_key.der --unit-test
monkeydo bin/test.prg fr165 -t

# Paket Connect IQ Store
monkeyc -e -r -f monkey.jungle -o bin/globe.iq -y developer_key.der
```

## Kontrol

| Layar | Select / tap | Up / Down (geser) | Menu / tekan lama |
| --- | --- | --- | --- |
| Globe | Shake | Ganti globe favorit (tanpa favorit: semua yang dimiliki) | Galeri, Bengkel, Pengaturan |
| Galeri | Pajang | Tema lain | Tandai favorit |
| Bengkel | Beli & pasang | Tema terkunci lain | - |

## Struktur

- `source/core` - penyimpanan, ekonomi langkah, fisika partikel, katalog 36 tema
- `source/ui` - renderer prosedural, layar, dan menu
- `source/GlobeGlanceView.mc` - Glance
- `source/test` - unit test `Toybox.Test`
- `tools` - sumber figurin, adegan, dan teks EN/ID

`resources/themes`, `resources*/strings`, `resources/fonts`, dan ikon dibuat oleh skrip; ubah sumbernya di `tools`, lalu jalankan:

```sh
python3 tools/build_assets.py                      # tema, teks, ikon
python3 tools/build_assets.py PixelifySans.ttf     # termasuk font (perlu bila ada huruf baru)
```

Font: Pixelify Sans, SIL Open Font License (`resources/fonts/OFL.txt`); angka 5 digambar ulang.

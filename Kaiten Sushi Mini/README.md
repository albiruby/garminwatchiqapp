# Kaiten Sushi Mini

Game sushi berputar untuk Garmin Forerunner 165 / 165 Music. Spesifikasi lengkap: [docs/PRD.md](docs/PRD.md).

![Layar](docs/screens.png)

## Menjalankan di komputer

1. Pasang [Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/), masuk dengan akun Garmin, lalu unduh SDK terbaru dan perangkat **Forerunner 165** serta **165 Music**.
2. Pasang VS Code dengan ekstensi **Monkey C**, lalu buka folder ini.
3. Jalankan perintah **Monkey C: Generate a Developer Key** sekali. Simpan kuncinya: pembaruan aplikasi di toko harus memakai kunci yang sama.
4. Tekan F5 untuk menjalankan di simulator. Unit test: **Monkey C: Run Tests**.

## Memasang di jam

1. **Monkey C: Build for Device**, pilih `fr165` atau `fr165m`.
2. Sambungkan jam lewat USB dan salin berkas `.prg` ke folder `GARMIN/APPS`.

Untuk toko: **Monkey C: Export Project** menghasilkan `.iq`.

## Isi folder

| Folder | Isi |
|---|---|
| `source/` | Kode Monkey C. `Game`, `StepEconomy`, `ConveyorMath`, `StorageManager` bebas dari kode tampilan |
| `test/` | Unit test |
| `resources/`, `resources-ind/` | Sprite, font, dan teks. **Hasil generator, jangan diedit langsung** |
| `tools/` | Sumber pixel art (`sushi_art.py`, `guest_art.py`), teks (`strings.json`), dan `gen_assets.py` |

Setelah mengubah gambar atau teks: `python3 tools/gen_assets.py` (butuh Pillow).

Font Pixelify Sans berlisensi OFL, lihat `tools/fonts/OFL.txt`.

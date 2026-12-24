# Tiny Beehive

Game koleksi santai untuk Garmin bulat AMOLED (`fr165`, `fr165m`): langkah harian menjadi Nektar, Nektar mengisi
sel madu, sel penuh dipanen menjadi 36 jenis madu dan Honey Drops untuk menetaskan 24 lebah.
100% offline, tanpa izin apa pun. Bahasa: Inggris dan Indonesia.

## Menjalankan

1. Pasang Connect IQ SDK Manager, unduh SDK terbaru dan perangkat **Forerunner 165**.
2. Buka folder ini di VS Code dengan ekstensi Monkey C, lalu tekan F5. Atau lewat terminal:

```
monkeyc -f monkey.jungle -d fr165 -y developer_key.der -o bin/TinyBeehive.prg -w -l 3
connectiq
monkeydo bin/TinyBeehive.prg fr165
```

Unit test: tambahkan `-t` pada `monkeyc` dan `monkeydo`.
Paket untuk Connect IQ Store: `monkeyc -e -r -f monkey.jungle -y developer_key.der -o bin/TinyBeehive.iq`.
Pakai developer key milik Anda dan simpan baik-baik: pembaruan di Store harus ditandatangani kunci yang sama.

Pasang langsung di jam: salin `.prg` ke folder `GARMIN/APPS` lewat USB.

## Kontrol

| Tombol | Sentuh | Aksi |
|---|---|---|
| Select | Tap sarang | Panen semua sel penuh, atau jalankan menu yang disorot |
| Up / Down | Tap ikon bawah, geser atas/bawah | Pilih menu: Panen, Taman, HoneyDex, Penetasan, Setelan |
| Tahan Up | Geser kiri | Di HoneyDex: ganti tab Madu / Lebah |
| Back | Geser kanan | Kembali |

## Struktur

| Folder | Isi |
|---|---|
| `source/logic` | `StepEconomy` (langkah ke Nektar), `HiveLogic` (panen, tetas, toko) |
| `source/model` | `GameState`, `StorageManager`, `Game` |
| `source/data` | Tabel madu, lebah, taman |
| `source/ui` | Layar SCR-01 sampai SCR-07, `HexGrid`, `Ui` |
| `source/glance` | SCR-00 |
| `source/test` | Unit test `Toybox.Test` |
| `tools/generate_assets.py` | Membuat ulang sprite, ikon, dan font. Jalankan lagi setelah mengubah teks. |

Aturan dan angka yang belum ada di PRD tercatat di `docs/PRD-ADDENDUM.md`.
Font: Pixelify Sans (SIL OFL 1.1, `tools/fonts/OFL.txt`); angka digambar ulang agar 2/8 dan 5/S mudah dibedakan.

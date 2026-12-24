# Tiny Vinyl Shop

Game koleksi piringan hitam pixel art untuk Garmin `fr165` / `fr165m`. 100% offline, tanpa izin khusus.
Ini game koleksi visual dan haptic, bukan pemutar musik.

## Build

Butuh Connect IQ SDK 9.3.1 atau lebih baru, file perangkat `fr165` dan `fr165m` dari SDK Manager, serta developer key milik Anda.

```bash
# Buat key sekali saja, lalu simpan baik-baik: update di Store harus memakai key yang sama
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt

# Jalankan di simulator
connectiq &
monkeyc -d fr165 -f monkey.jungle -o bin/app.prg -y developer_key.der -w -l 3
monkeydo bin/app.prg fr165

# Unit test
monkeyc -d fr165 -f monkey.jungle -o bin/test.prg -y developer_key.der -t
monkeydo bin/test.prg fr165 -t

# Paket Store
monkeyc -e -r -f monkey.jungle -o bin/TinyVinylShop.iq -y developer_key.der
```

## Kontrol

| Layar | Select / tap | Up / geser ke bawah | Down / geser ke atas | Back / geser ke kanan |
|---|---|---|---|---|
| Turntable | Play / Pause | Menu | Vinyl berikutnya | Keluar |
| Daftar | Pilih | Naik | Turun | Turntable |
| Peti | Gali (1 token) | Genre sebelumnya | Genre berikutnya | Turntable |
| Reveal | Tombol terpilih | Ganti tombol | Ganti tombol | Tutup |
| Isi Rak / Toko | Pakai / beli (tekan dua kali) | Sebelumnya | Berikutnya | Daftar |

## Angka ekonomi

| Aturan | Nilai | Lokasi |
|---|---|---|
| Langkah per Crate Token | 2.500 | `StepEconomy.STEPS_PER_TOKEN` |
| Langkah per Vinyl Coin | 100 | `StepEconomy.STEPS_PER_COIN` |
| Bobot vinyl baru : dimiliki | 3 : 1 | `CrateEngine.WEIGHT_*` |
| Peluang Colored Vinyl | 10% | `CrateEngine.COLORED_PERCENT` |
| Coins duplikat biasa / berwarna | 20 / 40 | `CrateEngine.DUP_*` |
| Harga vinyl / DJ | 200 / 300 | `CrateEngine.PRICE_*` |
| DJ bergabung | 4 dari 8 album genre | `CrateEngine.DJ_UNLOCK_COUNT` |

Langkah yang terjadi setelah app terakhir dibuka sampai tengah malam tidak ikut dihitung (BR-001).

## Struktur

- `source/`: `StorageManager`, `StepEconomy`, `CrateEngine` (logika); `*View.mc` (layar); `VinylArt.mc` (piringan dan tonearm)
- `source/tests/`: 16 unit test
- `tools/`: `catalog.py` (judul dan teks EN/ID) dan `gen_assets.py` (pixel art dan font). Setelah mengubahnya, jalankan `python3 tools/gen_assets.py`
- `docs/CONTENT.md`: daftar 48 vinyl dan 6 DJ

Font: Pixelify Sans (SIL OFL 1.1, `tools/PixelifySans-OFL.txt`), dengan glyph 2, 5, B, C, G digambar ulang.

## Checklist sebelum rilis (simulator dan jam fisik)

- [ ] Unit test lulus di simulator resmi
- [ ] Putaran stabil sekitar 5 FPS, tonearm tidak menutupi teks
- [ ] Timer berhenti saat Pause dan saat keluar layar
- [ ] Memory Viewer: puncak memori saat menelusuri Rak dan Toko
- [ ] Glance tampil benar, teks tidak terpotong (EN dan ID)
- [ ] Tombol, tap, dan geser sesuai tabel kontrol
- [ ] Getaran jarum turun terasa pas, dan mati saat Haptic Off
- [ ] Token bertambah dari langkah asli, termasuk setelah tengah malam

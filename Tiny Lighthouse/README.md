# Tiny Lighthouse

Watch-app Garmin Connect IQ + Glance, 100% offline, untuk Garmin AMOLED bundar 360–454 px.
Isi: kode Fase 0–3 dari PRD v0.1.0. Fase 4 (simulator, jam fisik, `.iq`) belum dikerjakan.

Status v0.1.0: compile lolos di 49 device, tapi memakai profil device tiruan. Unit test 14/14 dan cek layout EN/ID lolos di emulasi buatan sendiri. **Simulator Garmin, jam fisik, haptic, memori saat jalan, dan baterai belum diuji.**

![Preview](docs/preview.png)

Gambar di atas berasal dari emulasi itu, bukan simulator Garmin. Font Glance-nya hanya pengganti.

## Menjalankan

1. Pasang Connect IQ SDK Manager, login akun Garmin, unduh SDK 9.x dan device **fr165** (390×390).
2. VS Code + ekstensi Monkey C → *Generate a Developer Key*. Simpan key itu; update di Store harus memakai key yang sama.
3. Build dari folder ini, lalu jalankan di simulator:

```powershell
cd "Tiny Lighthouse"
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
& "$sdk\bin\connectiq.bat"
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\TinyLighthouse.prg -y <developer_key>.der
& "$sdk\bin\monkeydo.bat" bin\TinyLighthouse.prg fr165
```

Unit test (14):

```powershell
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\test.prg -y <developer_key>.der -t
& "$sdk\bin\monkeydo.bat" bin\test.prg fr165 -t
```

Kalau compiler menolak suatu device id, unduh device itu di SDK Manager atau hapus barisnya dari `manifest.xml`.

## Kontrol

| Input | Aksi |
|---|---|
| Tap / START di layar utama | Sapa pengunjung yang sedang tersorot |
| UP / DOWN | Pilih menu bawah: Log, Shop, Lamp, Settings |
| Tahan UP (menu) | Settings |
| BACK | Batal pilih menu, lalu keluar |

## Keputusan yang dikunci

- 500 langkah = 1 pengunjung, maksimal 3 menunggu; kelebihannya hangus. Sea Shells tetap dihitung penuh.
- Klaim hanya saat tersorot (±30°). Meleset tidak ada penalti.
- Tiap lampu membawa 12 entri: 5 makhluk, 4 kapal, 3 botol.

## Tempat mengubah

| Yang diubah | File |
|---|---|
| Harga | `source/core/KeeperShop.mc` (`PRICES`) |
| Hadiah dan peluang entri baru | `source/core/HarborSpawnEngine.mc` |
| Aturan langkah | `source/core/StepEconomy.mc` |
| Nama, pesan botol, teks EN/ID | `tools/content.py` |
| Gambar piksel | `tools/sprites.py` |

Setelah mengubah `tools/`, jalankan `pip install pillow` (sekali) lalu `python3 tools/build_assets.py`.
Jangan menyunting `resources/` yang bertanda *Generated*.

## Cek Fase 4

- [ ] 14 unit test di simulator fr165
- [ ] Glance EN dan ID di 390×390: teks utuh, memori di bawah 64 KB
- [ ] Memory Viewer: buka-tutup Harbor Log berulang, angka tidak terus naik
- [ ] Beam 5 FPS mulus, berhenti saat aplikasi ditutup
- [ ] Tap, swipe, tombol, dan haptic di jam fisik
- [ ] Baterai

## Lisensi font

Pixelify Sans, SIL Open Font License 1.1 (`tools/PixelifySans-OFL.txt`). Bentuk 2, 5, B, dan C digambar ulang agar terbaca di jam.

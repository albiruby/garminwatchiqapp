# Turbo Snail GP (Garmin Connect IQ Device App)

Balapan sirkuit mingguan bergaya pixel art untuk Forerunner 165 / 165 Music (390×390 AMOLED). Bezel bulat jam adalah treknya, dan active minutes mingguan adalah bahan bakar turbonya. 100% offline: tanpa akun, tanpa izin, tanpa jaringan.

![Pratinjau](docs/preview.png)

*Pratinjau ini digambar dari kode View dengan renderer uji, bukan tangkapan layar simulator atau jam.*

## Cara main
* Olahraga menambah `activeMinutesWeek`. Buka app, tekan **BOOST**, dan mobil melaju sesuai menit baru.
* 3 rival bergerak otomatis menuju 95%, 75%, dan 45% dari target mingguan.
* Tiap Senin balapan mulai lagi. P1 dapat 150 Coins, P2 100, P3 60, P4 30, plus trofi untuk P1–P3.
* Coins dipakai membeli 24 mobil dan 6 sirkuit.

| Tombol | Sentuh | Aksi |
|---|---|---|
| Select | Tap | Jalankan tombol yang tampil (awalnya BOOST) |
| Up / Down | Swipe | Pilih BOOST, Klasemen, Garasi, Sirkuit, Setelan |
| Back | Swipe kanan | Kembali |

## Struktur
* `source/Core/`: aturan game tanpa UI (minggu ISO, bahan bakar, rival, hadiah, penyimpanan).
* `source/UI/`: layar, Glance, dan penggambar sprite.
* `source/Tests/`: unit test `Toybox.Test`.
* `tools/sprites.txt`: gambar 24 mobil. Setelah mengubahnya atau mengubah teks, jalankan `python3 tools/build_assets.py path/ke/PixelifySans.ttf` (perlu Pillow).
* `docs/FASE-0.md`: daftar mobil, harga, dan aturan yang dikunci.

## Build dan uji
```powershell
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\TurboSnailGP.prg -y <developer_key>.der -l 3 -w

# Unit test (simulator harus terbuka)
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\Test.prg -y <developer_key>.der -l 3 -t
& "$sdk\bin\monkeydo.bat" bin\Test.prg fr165 -t
```

## Status
Build strict lolos untuk `fr165` dan `fr165m`. Belum diuji di simulator Garmin maupun jam asli. Yang perlu dicek di sana: hari reset `activeMinutesWeek` (diasumsikan Senin), kelancaran animasi BOOST, memori, dan ukuran teks Glance.

Font Pixelify Sans berlisensi OFL (`docs/PixelifySans-OFL.txt`); glyph 2, 5, dan B digambar ulang supaya mudah dibaca.

# SWEAT ROCKET

Connect IQ watch app (dengan glance) untuk Forerunner 165 / 165 Music (390×390 AMOLED). Jarak dan kalori aktif harian menjadi bahan bakar roket untuk menerbangkan astronot kucing atau Shiba dari Bulan sampai Pluto. 100% offline, tanpa akun.

> Status: v0.1.0, draft. Unit test, simulator, dan jam fisik belum dijalankan untuk versi ini.

## Fitur
- **Flight Deck:** bintang bergulir, cincin progres planet, tombol IGNITE! dengan animasi 1,5 detik dan getar.
- **8 planet, 24 suvenir:** Bulan 5 km, Mars 10, Sabuk Asteroid 12, Jupiter 15, Saturnus 18, Uranus 20, Neptunus 25, Pluto 30.
- **Space Log:** album suvenir, yang belum didapat tampil sebagai siluet.
- **Hangar:** 12 upgrade (5 bodi, 4 api, 3 helm), pilihan kru, getar, dan hapus progres.
- **Glance:** sisa jarak ke planet, termasuk bahan bakar yang belum dibakar.
- Bahasa Inggris dan Indonesia; satuan km atau mil mengikuti setelan jam.

## Aturan bahan bakar
- `fuelKm = jarak(km) + kalori aktif × 0,002`.
- `calories` dari jam diperkirakan termasuk kalori istirahat, jadi dikurangi estimasi Mifflin-St Jeor dari `UserProfile`. Kalau profil tidak lengkap, hanya jarak yang dihitung.
- Hari yang terlewat diambil dari `ActivityMonitor.getHistory()`.
- Ganti planet mengembalikan progres menjadi bahan bakar.

## Kontrol
| Tombol | Flight Deck | Daftar |
|---|---|---|
| Select | IGNITE! | Pilih |
| Up / Down | Solar Map / Menu | Geser |
| Back | Keluar | Kembali |

Di layar sentuh: tap untuk IGNITE!. Di daftar, tap sekali untuk menyorot dan sekali lagi untuk memilih.

## Build & test
```powershell
.\tools\build.ps1            # build semua jam di manifest ke bin\
.\tools\build.ps1 -Run       # build dan jalankan di simulator
.\tools\build.ps1 -Test      # unit test di simulator
```

Sprite dan font dibuat ulang dengan `python -I tools/make-sprites.py` dan `python -I tools/make-fonts.py` (butuh Pillow). Jalankan `make-fonts.py` setiap kali teks berubah, karena font hanya berisi huruf yang dipakai.

Font: Pixelify Sans oleh Stefie Justprince, SIL Open Font License 1.1 ([`fonts/src/OFL.txt`](fonts/src/OFL.txt)).

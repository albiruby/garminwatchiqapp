# Aquathlon 165 v1.2

Watch-app Garmin Connect IQ untuk **Forerunner 165 / 165 Music** (AMOLED 390×390): **Run 1 → T1 → Pool Swim → T2 → Run 2**.

Status v1.2: build `fr165` / `fr165m` sukses, unit test 7/7 lulus, tampilan EN/ID sudah dicek di simulator. **Tombol fisik, pengabaian sentuhan, Undo Length, Discard Leg, dan jam fisik belum diuji.**

## Kontrol

| Layar | Tombol | Aksi |
|---|---|---|
| READY | `START` | Mulai race. Kalau GPS belum lock, tekan sekali lagi dalam 3 detik untuk tetap mulai. |
| READY | `UP` | Setup pool length dan mode FIT. |
| Run 1 / Run 2 | `START` | Pause + menu (Resume / Finish Race / Discard Leg). |
| Run 1 | `BACK`/`LAP` | Selesai Run 1 → T1. |
| Run 2 | `BACK`/`LAP` | Manual lap. |
| T1 | `BACK`/`LAP` | Mulai swim. |
| Swim | `BACK`/`LAP` | **Hitung 1 panjang kolam** (25/50/20/33.3 m). |
| Swim | `START` | Pause + menu; pilih **Go to T2** untuk pindah ke T2, atau **Undo Length** kalau salah hitung. |
| T2 | `BACK`/`LAP` | Mulai Run 2. |
| Summary | `START` / `BACK` | Keluar dari app. |

Layar sentuh tidak dipakai sama sekali selama app terbuka (tap, swipe, hold diabaikan); semua kontrol lewat tombol. Di swim, petunjuk di bawah bergantian `LAP +1 LEN` dan `START: MENU` tiap 3 detik; pilih `Go to T2` dari menu untuk pindah ke T2.

## Tampilan (HUD)

Semua layar race memakai susunan yang sama: ring tipis di bezel, judul, satu angka besar, satu baris status, dua nilai yang dipisah garis tipis, dan footer.

| Layar | Ring | Angka besar | Dua nilai |
|---|---|---|---|
| Ready | penuh, warna status GPS | `AQUATHLON` | kolam, jumlah FIT |
| Run (hal. 1) | progres km berjalan | waktu leg | jarak, pace |
| Run (hal. 2) | progres km berjalan | lap pace | jarak lap, waktu leg |
| T1 / T2 | satu putaran per menit | waktu transisi | total, leg sebelumnya + jarak |
| Swim (hal. 1) | progres 100 m berjalan | jarak | waktu, pace /100 m |
| Swim (hal. 2) | progres 100 m berjalan | waktu | jarak, length |
| Swim (hal. 3) | progres 100 m berjalan | HR | HR rata-rata, HR maks |
| Summary | penuh, hijau | total waktu | tabel split |

Warna aksen: lari teal, renang biru, transisi oranye. Zona HR tampil sebagai `Z1`–`Z5` berwarna di sebelah angka HR.

## Fitur

- **Manual swim length counter:** setiap tekan `LAP` menambah satu panjang kolam, menghitung distance, dan memanggil `Session.addLap()`.
- **GPS start guard:** Run 1 tidak langsung mulai saat `GPS WAIT`; tekan `START` dua kali dalam 3 detik untuk override.
- **T2 GPS re-lock:** GPS dinyalakan lagi di T2, badge `GPS WAIT / GPS LOCK`, getar + tone saat lock.
- **HR fresh-only:** HR dari sensor dianggap valid maksimal 10 detik; nilai beku tidak dipakai lagi.
- **Auto-lap 1 km** di Run 1/Run 2, plus manual lap di Run 2.
- **3 FIT / 5 FIT:** Run 1, Swim, Run 2 selalu disimpan. T1/T2 disimpan sebagai activity terpisah kalau `Save T1/T2 FIT` diaktifkan.
- **Pause menu context-aware:** di swim ada opsi `Go to T2` dan `Undo Length`; discard memakai menu konfirmasi (bukan `WatchUi.Confirmation`) agar tombol BACK tidak menutup app.
- **Pengaturan tersimpan** di `Application.Storage`.

## Batasan penting

- **Swim distance di FIT bisa 0 m.** Connect IQ tidak mengekspos event length/turn untuk pool swim. App menghitung distance sendiri untuk layar/summary, dan memanggil `addLap()` per length; Garmin Connect tetap bisa menampilkan native distance 0 m atau lap yang tidak presisi. Summary di jam adalah acuan utama.
- **HR optik biasanya tidak bekerja di dalam air.** Halaman HR swim bisa `--` atau kosong. Gunakan chest strap bila ingin HR swim.
- **Tidak ada satu activity aquathlon.** Hasil race terbagi menjadi 3 atau 5 activity; total race time dan split hanya ada di layar summary, tidak ditulis ke FIT.
- **Summary tidak disimpan** setelah app ditutup.
- **T1/T2 sebagai activity transition** bisa tampil berbeda di Garmin Connect; uji di device.
- Tombol `BACK` pada dialog/menu di FR165 bisa berperilaku berbeda dari simulator; uji manual.

## Changelog v1.2

- **Input:** delegate utama sekarang `InputDelegate` + `onKey` (START/ENTER, BACK/LAP, UP, DOWN, MENU). Tap, hold, swipe, flick dan drag ditelan di semua layar, jadi layar basah atau tersentuh tidak lagi bisa pause, membuka menu, mengakhiri Run 1 atau menambah length.
- **Pengaman LAP:** tekan LAP dalam 2 detik setelah ganti leg tidak mengganti leg lagi; length renang dihitung paling cepat tiap 4 detik.
- **Undo Length** di menu pause swim (hanya angka di layar/summary; lap FIT yang sudah tertulis tetap).
- **Kolam 33.3 m** dihitung sebagai 33⅓ m: 3 length = 100 m, 30 length = 1000 m. Nilai lama 33.3 otomatis dimigrasi.
- **Discard leg:** leg yang dibuang tidak masuk split dan total; summary menulis DISCARDED, leg yang belum dicapai `--`, total = jumlah split yang tampil.
- **Layout bulat 390 px:** semua teks diukur dengan font asli dan dibatasi lebar lingkaran di barisnya; angka turun font otomatis kalau tidak muat.
- **Tampilan HUD:** grid merah/biru/amber dan busur zona HR diganti ring progres + satu angka besar. Toast menggantikan judul, jadi tidak menutupi teks lain. Jarak leg sebelumnya selalu tampil di T1/T2 (nama leg dipendekkan kalau perlu). Petunjuk swim bergantian.
- **Menu:** judul dipendekkan (Resume, Go to T2, Finish Race, Discard Leg) dan detail pindah ke sub-label, supaya tidak terpotong di Menu2.
- **Bahasa:** semua teks di `resources/strings` (EN) dan `resources-ind/strings` (ID).
- **Struktur:** `AquathlonMath` (fungsi murni), `AquathlonLayout` (geometri layar bulat), `AquathlonMenus`, `AquathlonText`; unit test di `AquathlonTests.mc`.
- Pace kosong tampil `--:--` (bukan `0:00`); auto-lap mengejar kalau GPS melompat lebih dari 1 km; `onSelect` lama yang tidak punya return sudah hilang.

## Unit test

```powershell
& "$sdk\bin\monkeyc.bat" -f monkey.jungle -d fr165 -o bin\Aquathlon165-test.prg -y "$env:USERPROFILE\.garmin\ConnectIQ\developer_key.der" -t
& "$sdk\bin\monkeydo.bat" "bin\Aquathlon165-test.prg" fr165 /t
```

## Build

Dari folder ini:

```powershell
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
& "$sdk\bin\monkeyc.bat" -f monkey.jungle -d fr165 -o bin\Aquathlon165.prg -y "$env:USERPROFILE\.garmin\ConnectIQ\developer_key.der"
& "$sdk\bin\monkeyc.bat" -f monkey.jungle -d fr165m -o bin\Aquathlon165m.prg -y "$env:USERPROFILE\.garmin\ConnectIQ\developer_key.der"
```

Simulator:

```powershell
Start-Process "$sdk\bin\simulator.exe"
Start-Sleep -Seconds 8
& "$sdk\bin\monkeydo.bat" "bin\Aquathlon165.prg" fr165
```

## Struktur

```
manifest.xml
monkey.jungle
resources/
  drawables/launcher_icon.png (54×54)
  strings/strings.xml
resources-ind/strings/strings.xml
source/
  AquathlonApp.mc       entry + sensor/GPS lifecycle
  AquathlonModel.mc     state, timing, metrics, FIT sessions, HR/GPS
  AquathlonMath.mc      fungsi murni (format, pace, jarak kolam, zona HR)
  AquathlonLayout.mc    geometri layar bulat + text fitting
  AquathlonView.mc      UI HUD 390×390
  AquathlonDelegate.mc  input tombol, sentuh diabaikan
  AquathlonMenus.mc     settings, pause, konfirmasi discard
  AquathlonText.mc      teks dari resources (EN/ID)
  AquathlonTests.mc     unit test (:test)
```

## Checklist uji fisik

1. Swim 100–200 m: hitung length, cek distance/pace, cek FIT swim di Garmin Connect.
2. HR swim: tanpa dan dengan chest strap.
3. GPS start guard: mulai saat `GPS WAIT`, lalu double-START.
4. T2: pastikan GPS lock alert muncul sebelum Run 2.
5. Save 3 FIT vs 5 FIT, cek jumlah activity dan transition.
6. Discard flow: BACK di menu konfirmasi tidak boleh menutup app.
7. Auto-lap 1 km dan manual lap Run 2.
8. Pause/resume di setiap leg; cek total race dan split.
9. Tap dan swipe di setiap layar (Ready, Run, T1, Swim, T2, Summary): tidak boleh ada efek apa pun.
10. Swipe kanan saat Run 1: pastikan tidak terbaca sebagai BACK/LAP.
11. Tekan LAP dua kali cepat di Run 1 dan T1: hanya pindah satu leg.
12. Kolam 33.3 m: 3 length harus tampil 100 m.
13. Bahasa jam Indonesia: cek semua teks muat.

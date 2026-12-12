# Aquathlon 165 v1.1

Watch-app Garmin Connect IQ untuk **Forerunner 165 / 165 Music** (AMOLED 390×390): **Run 1 → T1 → Pool Swim → T2 → Run 2**.

Status: build `fr165` / `fr165m` sukses, sebagian flow simulator sudah dicoba. **Belum diuji di jam fisik.**

## Kontrol

| Layar | Tombol | Aksi |
|---|---|---|
| READY | `START` | Mulai race. Kalau GPS belum lock, tekan sekali lagi dalam 3 detik untuk tetap mulai. |
| READY | `UP` | Setup pool length dan mode FIT. |
| Run 1 / Run 2 | `START` | Pause + menu (Resume / Finish Race & Save / Finish Race Discard). |
| Run 1 | `BACK`/`LAP` | Selesai Run 1 → T1. |
| Run 2 | `BACK`/`LAP` | Manual lap. |
| T1 | `BACK`/`LAP` | Mulai swim. |
| Swim | `BACK`/`LAP` | **Hitung 1 panjang kolam** (25/50/20/33.3 m). |
| Swim | `START` | Pause + menu; pilih **Finish Swim > T2** untuk pindah ke T2. |
| T2 | `BACK`/`LAP` | Mulai Run 2. |
| Summary | `START` / `BACK` | Keluar dari app. |

Di swim, layar menampilkan jumlah length dan distance manual. `LAP=LEN | START=MENU` adalah petunjuk tetap di bagian bawah; pilih `Finish Swim > T2` dari menu untuk pindah ke T2.

## Fitur

- **Manual swim length counter:** setiap tekan `LAP` menambah satu panjang kolam, menghitung distance, dan memanggil `Session.addLap()`.
- **GPS start guard:** Run 1 tidak langsung mulai saat `GPS WAIT`; tekan `START` dua kali dalam 3 detik untuk override.
- **T2 GPS re-lock:** GPS dinyalakan lagi di T2, badge `GPS WAIT / GPS LOCK`, getar + tone saat lock.
- **HR fresh-only:** HR dari sensor dianggap valid maksimal 10 detik; nilai beku tidak dipakai lagi.
- **Auto-lap 1 km** di Run 1/Run 2, plus manual lap di Run 2.
- **3 FIT / 5 FIT:** Run 1, Swim, Run 2 selalu disimpan. T1/T2 disimpan sebagai activity terpisah kalau `Save T1/T2 FIT` diaktifkan.
- **Pause menu context-aware:** di swim ada opsi `Finish Swim > T2`; discard memakai menu konfirmasi (bukan `WatchUi.Confirmation`) agar tombol BACK tidak menutup app.
- **Pengaturan tersimpan** di `Application.Storage`.

## Batasan penting

- **Swim distance di FIT bisa 0 m.** Connect IQ tidak mengekspos event length/turn untuk pool swim. App menghitung distance sendiri untuk layar/summary, dan memanggil `addLap()` per length; Garmin Connect tetap bisa menampilkan native distance 0 m atau lap yang tidak presisi. Summary di jam adalah acuan utama.
- **HR optik biasanya tidak bekerja di dalam air.** Halaman HR swim bisa `--` atau kosong. Gunakan chest strap bila ingin HR swim.
- **Tidak ada satu activity aquathlon.** Hasil race terbagi menjadi 3 atau 5 activity; total race time dan split hanya ada di layar summary, tidak ditulis ke FIT.
- **Summary tidak disimpan** setelah app ditutup.
- **T1/T2 sebagai activity transition** bisa tampil berbeda di Garmin Connect; uji di device.
- Tombol `BACK` pada dialog/menu di FR165 bisa berperilaku berbeda dari simulator; uji manual.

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
source/
  AquathlonApp.mc       entry + sensor/GPS lifecycle
  AquathlonModel.mc     state, timing, metrics, FIT sessions, HR/GPS
  AquathlonView.mc      UI 390×390
  AquathlonDelegate.mc  input, settings, pause, discard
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

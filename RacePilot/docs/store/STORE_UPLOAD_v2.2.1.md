# RacePilot v2.2.1 - Store Upload Notes

Paket: `bin/_archive/RacePilot-v2.2.1.iq`

Gunakan title dan description lengkap dari `STORE_UPLOAD_v2.2.0.md`. Ganti paket dan What's New dengan teks di bawah.

## Title

```
RacePilot - Race Pace Predictor
```

## What's New (EN)

```
v2.2.1
- Added Auto Pause (RacePilot) setting: turn off the internal stop detection that freezes projections when you stop.
- The watch's own activity Auto Pause still applies separately.
- Pause state resets cleanly when the setting is changed.
```

## What's New (ID)

```
v2.2.1
- Menambahkan setting Auto Pause (RacePilot): matikan deteksi berhenti internal yang membekukan proyeksi saat kamu berhenti.
- Auto Pause dari activity Garmin tetap berlaku terpisah.
- State pause direset dengan bersih saat setting diubah.
```

## Setting note

Nama setting: **Auto Pause (RacePilot)**  
Default: **ON**  
Fungsi: mematikan `STATE_PAUSED` internal RacePilot. Pause dari timer activity Garmin tetap menghasilkan `PAUSED`.

## Upload checklist

- [x] Build `RacePilot-v2.2.1.iq`
- [x] Unit test 23/23 PASS
- [ ] Test di FR165 fisik
- [ ] Pastikan versi store sebelumnya 2.2.0
- [ ] Upload package
- [ ] Isi What's New EN/ID
- [ ] Screenshot store tidak perlu diubah kecuali ada perubahan visual
- [ ] Submit review


# Swole Duck Gym (Garmin Connect IQ Watch App)

Game melatih atlet bebek untuk **Forerunner 165 / 165 Music** (AMOLED 390×390), 100% offline. Jenis olahraga nyata menaikkan stat yang berbeda: lari jadi Cardio, strength jadi Power, olahraga lain jadi Agility.

Status v0.1.0: **baru logika inti (Fase 0–1), belum ada layar.** App terbuka ke layar kosong. Build `fr165` / `fr165m` sukses dengan strict typecheck. **Unit test belum dijalankan di simulator Garmin, dan app belum diuji di jam fisik.**

## Isi

| File | Fungsi |
|---|---|
| `source/StorageManager.mc` | Simpan dan baca progres (stat, koin, medali, kostum, setting) |
| `source/WorkoutSyncEngine.mc` | Riwayat workout dan langkah → XP dan Quack Coins, tanpa hitung dobel |
| `source/OlympicsLogic.mc` | 12 turnamen Mini Olympics: syarat, medali, hadiah |
| `source/tests/` | 24 unit test (`Toybox.Test`) |
| `docs/FASE-0.md` | Turnamen, 24 kostum, 3 set animasi, dan keputusan yang masih terbuka |

## Aturan main

- **Workout:** 1 XP per menit (minimal 5) dan 5 koin. Tiap workout hanya diklaim sekali.
- **Pemetaan:** `SPORT_RUNNING` → Cardio; `SPORT_TRAINING` dan `SPORT_HIIT` → Power; lainnya → Agility. Riwayat jam tidak memuat sub-sport, jadi yoga atau cardio yang dicatat sebagai `SPORT_TRAINING` ikut masuk Power.
- **Balanced Week:** 2 kategori berbeda dalam 7 hari memberi 50 koin.
- **Langkah:** di hari tanpa workout, tiap 2.000 langkah memberi 2 Agility dan 10 koin.
- **Stat tidak pernah turun.**

## Build via CLI

```powershell
cd "Swole Duck Gym"
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\SwoleDuckGym.prg -y <developer_key>.der -l 3 -w
```

Unit test (simulator harus sudah terbuka):

```powershell
& "$sdk\bin\monkeyc.bat" -t -d fr165 -f monkey.jungle -o bin\SwoleDuckGym-test.prg -y <developer_key>.der -l 3 -w
& "$sdk\bin\monkeydo.bat" bin\SwoleDuckGym-test.prg fr165 -t
```

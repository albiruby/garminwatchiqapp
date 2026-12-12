# LanePilot (Garmin Connect IQ Watch App)

Aplikasi **Custom Pool Swim Workout** mandiri untuk **Garmin Forerunner 165** (`fr165`) dan **Garmin Forerunner 165 Music** (`fr165m`), dirancang mengikuti antarmuka AMOLED high-contrast 3 layar: **Workout Ready**, **Active Interval**, dan **Rest Countdown**.

## Fitur Utama

1. **Native Pool Swim FIT Recording**
   - Menggunakan `ActivityRecording.createSession` dengan `SPORT_SWIMMING`, `SUB_SPORT_LAP_SWIMMING`, dan `:poolLength` (`20m`, `25m`, `33.3m`, `50m`).
   - Tersimpan sebagai aktivitas **Pool Swim** di Garmin Connect lengkap dengan custom FIT fields (`Workout Step`, `Drill Distance`, `Planned Distance`).
2. **3 Cara Mengatur Custom Workout**
   - **4 Preset Bawaan:** `8x100m FREE` (1200m), `CSS 6x200m` (1600m), `Speed & Drill` (900m), dan `Pyramid 1500m`.
   - **On-Watch Quick Builder:** Atur jumlah repetisi, jarak per rep, durasi rest, serta Warmup/Cooldown langsung dari jam (`UP/MENU` → `Quick Builder`).
   - **Custom Workout DSL via Garmin Connect IQ (HP):** Tulis pola latihan bebas di menu Settings HP, contoh:
     ```
     WU 200 R20 | 8x100 FREE R20 | 4x50 KICK R15 | CD 200
     ```
     Token yang didukung: `WU`/`WARMUP`, `CD`/`COOLDOWN`, `NxDIST` (misal `8x100`), gaya (`FREE`, `BACK`, `BREAST`, `FLY`, `IM`, `PULL`, `DRILL`, `KICK`, `EASY`), dan rest (`R0`–`R300` detik).
3. **Antarmuka AMOLED & Kontrol Aman di Air**
   - **Auto Touch Lock:** Input layar sentuh otomatis diblokir selama `SWIMMING` dan `RESTING` agar tetesan air tidak salah pencet.
   - **Rest Countdown Ring + HR Recovery:** Cincin progres *amber* (berubah merah di 5 detik terakhir), hitung mundur getar/bunyi 3-2-1, selisih *HR recovery*, dan preview set berikutnya.
   - **Drill/Kick Support:** Set bertanda `DRILL` / `KICK` otomatis mencatat jarak rencana ke ringkasan dan custom FIT field saat tombol `LAP` ditekan.

## Kontrol Tombol Fisik

| Layar | `START•STOP` | `BACK•LAP` | `UP / MENU` | `DOWN` |
|---|---|---|---|---|
| **Pre-Start** | Mulai Workout | Keluar App | Buka Swim Setup Menu | Ganti Preset Cepat |
| **Swimming** | Pause & Menu Save | Selesai Set → Rest | Ganti Halaman (Interval / Total) | Ganti Halaman |
| **Resting** | Pause & Menu Save | Skip Rest → Set Berikut | — | — |
| **Paused** | Buka Menu Save/Discard | Resume Swim | — | — |
| **Summary** | Kembali ke Pre-Start | Kembali ke Pre-Start | — | — |

## Cara Build & Uji di Connect IQ SDK (VS Code / CLI)

1. Ekstrak `LanePilot.zip` dan buka folder `LanePilot` di **VS Code** dengan ekstensi resmi **Monkey C** (Garmin Connect IQ SDK 7.x/8.x + device profile `fr165` / `fr165m`).
2. Pastikan developer key (`developer_key.der`) sudah dikonfigurasi di VS Code Monkey C settings.
3. Build & jalankan di Simulator:
   - VS Code: `Ctrl+Shift+P` → `Monkey C: Build Current Project` → pilih `fr165` → tekan `F5`.
   - CLI:
     ```bash
     monkeyc -d fr165 -f monkey.jungle -o bin/LanePilot.prg -y /path/to/developer_key.der -l 2
     connectiq
     monkeydo bin/LanePilot.prg fr165
     ```
4. Untuk sideload ke jam Forerunner 165 via USB, salin file `.prg` hasil build ke folder `GARMIN/APPS/` pada perangkat, atau ekspor `.iq` untuk Connect IQ Store.

## Catatan & Status Verifikasi

- **Kompilasi `monkeyc` & Simulator:** `BLOCKED` di lingkungan pembuatan (SDK Garmin tidak terpasang di sandbox); validasi XML, struktur resource, dan analisis statis sintaks Monkey C sudah dijalankan.
- **Keterbatasan Platform Connect IQ:** Jarak set `DRILL`/`KICK` dicatat pada custom FIT field (`Drill Distance`) dan total layar jam karena Connect IQ tidak mengizinkan penimpaan langsung field `total_distance` native FIT.

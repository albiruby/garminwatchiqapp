# RacePilot - Roadmap

> Dokumen ini melacak rencana update RacePilot agar tidak terlupa.
> **Versi terakhir:** v2.2.4 (multi-device, 71 device)
> **Status rilis:** v2.2.4 vibration spacing, package siap; hardware test dan store upload pending.

---

## Status Saat Ini (v2.1.0)

- Unified pacing architecture (`RPDisplaySnapshot` single source of truth)
- 3 engine: Outdoor GPS, Track, Treadmill
- 46 race presets + Custom
- Multi-device: 71 device (3 Instinct 1-bit/32KB dikecualikan)
- 8 settings (Race Preset, Custom Dist, Custom Time, Run Type, Treadmill Calib, Track Length, Pace Smoothing, Debug)
- 15 unit test, zero warning build
- Package: `bin/RacePilot-multidevice.iq`

---

## v2.2 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â "Polish & Fundamentals"  *(dikerjakan 15 Nov 2026 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â diverifikasi simulator + 15 unit test)*

> Tanpa permission baru kecuali FitContributor (deklarasi manifest). Risiko rendah, dampak user besar.

| Fitur | Value | Status |
|-------|-------|--------|
| Metric/Imperial units | Setting Units: Auto/Metric/Imperial; pace & dist otomatis | ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ |
| Pilihan layout Standard / Focus | Setting LayoutMode; Focus = pace besar + dist/time sebaris | ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ |
| Theme + warna aksen | Setting Theme (Dark/HighContrast) + Accent (5 warna) | ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ |
| Alerts getar off-target | Vibrate saat behind >5 detik, throttle 30 detik, bisa dimatikan | ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ |
| FIT custom fields (projFinish, aheadBehind, needPace) | Direkam per detik, bisa dianalisa di Garmin Connect | ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ |
| Debug overlay lengkap (engine + GPS quality + conf/rej/lock) | Strip bawah, kode pendek, auto-resize dari tinggi font | ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ |

**Effort:** rendahÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œsedang

---

## v2.2.1 - "Auto Pause Toggle"  (2 Dec 2026)

> Patch dari review user: auto pause internal RacePilot tidak bisa dimatikan dan berbeda dari auto pause activity Garmin.

| Item | Status |
|---|---|
| Setting `Auto Pause (RacePilot)` default on | Implemented |
| Plumbing setting ke `RunStateMachine` | Implemented |
| Watch timer pause tetap `MANUAL_PAUSED` | Implemented |
| Unit test on/off/manual | Added, compile OK |
| Package `bin/RacePilot-v2.2.1.iq` | Built, 85 PRG |
| Runtime unit test | 23/23 PASS |
| Hardware test | Pending |
| Store upload | Pending |

Catatan: setting ini hanya mematikan stop detection internal RacePilot. Auto pause activity Garmin tetap berlaku.

---

## v2.2.2 - "Alert and Standard Readability"  (3 Dec 2026)

> Follow-up review Dave: getaran Behind Target terlalu mirip lap alert dan teks Standard terlalu kecil di Vivoactive 6.

| Item | Status |
|---|---|
| Behind Target: 3 pulse pendek dengan jeda | Implemented |
| Standard: font Ahead/Behind/Finished lebih besar dengan fallback aman | Implemented |
| Unit test vivoactive6 | 23/23 PASS |
| Package `bin/RacePilot-v2.2.2.iq` | Built, 85 PRG |
| Hardware vibration test | Pending |
| Hardware Standard readability test | Confirmed by Dave on Vivoactive 6 |
| Store upload | Pending |

Catatan: pola getar hanya untuk alert Behind Target internal RacePilot. Alert lain dan lap alert Garmin tidak diubah.

---

## v2.2.3 - "Vibration Separation"  (4 Dec 2026)

> Follow-up Dave: pola 3 pulse v2.2.2 terasa seperti satu getaran karena jeda terlalu rapat.

| Item | Status |
|---|---|
| Behind Target: 180 ms pulse, 220 ms gap, 3 pulses | Implemented |
| Start-to-start interval sekitar 400 ms, total sekitar 1 detik | Implemented |
| Unit test vivoactive6 | 23/23 PASS |
| Package `bin/RacePilot-v2.2.3.iq` | Built, 85 PRG |
| Hardware vibration feel | Pending |
| Store upload | Pending |

Catatan: teks Standard sudah dikonfirmasi Dave di Vivoactive 6 pada build v2.2.2. Perubahan v2.2.3 hanya pada jarak pulse getar.

---

## v2.2.4 - "Longer Vibration Pulses"  (5 Dec 2026)

> Follow-up Dave: pola 180/220 ms masih terasa seperti satu pulse dengan amplitudo berubah.

| Item | Status |
|---|---|
| Behind Target: 300 ms pulse, 400 ms gap, 3 pulses | Implemented |
| Start-to-start interval 700 ms, total sekitar 1,7 detik | Implemented |
| Unit test vivoactive6 | 23/23 PASS |
| Package `bin/RacePilot-v2.2.4.iq` | Built, 85 PRG |
| Hardware vibration feel | Pending |
| Store upload | Pending |

Catatan: jika Vivoactive 6 masih menggabungkan profile, fallback berikutnya adalah pemisahan pulse dengan timer, bukan memperpanjang gap lagi.

---

## v2.3 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â "Accuracy Upgrade"

| Fitur | Catatan | Status |
|-------|---------|--------|
| GAP (Minetti cost model) | Pace disesuaikan tanjakan/turunan (butuh barometer) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Late-race fade model | Proyeksi menyesuaikan kelelahan (marathon) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Negative / Positive split strategy | Target pace per segmen | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Interval/workout awareness | `getCurrentWorkoutStep()` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ auto target per step | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Lane-aware track length (lane 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ8) | Lap efektif lebih akurat | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Auto-calibrate treadmill | Kalibrasi otomatis dari beberapa run | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| typecheck 3 + unit test expansion | Kualitas kode | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |

**Effort:** sedang

---

## v2.4 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â "Expansion"

| Fitur | Permission/Catatan | Status |
|-------|--------------------|--------|
| Cycling/Edge power pacing | `info.currentPower` (butuh power meter) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| HR-based suggestion / cardiac drift | `UserProfile` ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã¢â‚¬Å“ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ sudah ada | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Touch page cycling | Device touch (tombol fisik terbatas) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Localization (ID/DE/FR/ES/JP) | Resource strings | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Instinct 1-bit support (32KB/monokrom) | Optimasi memori berat (opsional) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |

**Effort:** sedangÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œbesar

---

## v3.0 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â "Platform / Big Bets"

| Fitur | Catatan | Status |
|-------|---------|--------|
| Weather-adjusted pacing | Permission **Weather** + HP tersambung | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Course-aware strategy | Investigasi API course (kemungkinan terbatas di data field) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Companion glance/widget | Tipe app **terpisah** (app kedua) | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Optional cloud analytics | Butuh `Communications` + privacy policy | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |
| Advanced telemetry dashboard | Tuning berbasis data lapangan | ÃƒÆ’Ã‚Â¢Ãƒâ€šÃ‚Â¬Ãƒâ€¦Ã¢â‚¬Å“ |

**Effort:** besar ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· butuh review Garmin untuk permission/network

---

## R&D / Investigasi (belum masuk versi)

- [ ] Course elevation profile ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â cek apakah API navigasi bisa diakses data field
- [ ] Multi-source sensor fusion (footpod + GPS) untuk hybrid indoor/outdoor
- [ ] Fatigue/power model untuk ultra & trail
- [ ] A/B tuning confidence thresholds via telemetry internal

---

## Catatan Permission & Keterbatasan (penting)

### Tanpa permission tambahan (aman di data field)
- Units, layout, theme (render)
- GAP (altitude ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â butuh hardware barometer, bukan permission)
- Lane-aware, treadmill calib, fade model, split strategy (math)
- FIT custom fields (`FitContributor`, limit 255 byte/message)
- Alerts (`Attention` + `DataFieldAlert`)
- Baca HR (`info.currentHeartRate`)

### Butuh permission tambahan
- HR zones / max HR ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ **UserProfile** (sudah ada)
- Weather ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ **Weather** (belum; butuh HP + dukungan device)
- Network ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ **Communications** (data field umumnya tidak boleh network)

### Terbatas / tidak ideal di data field
- Course elevation profile (API navigasi tidak penuh diekspos)
- Multi-page via tombol fisik (touch tap bisa)
- Cycling power (hardware power meter)
- Instinct 1-bit (butuh optimasi memori berat)

### Butuh tipe app berbeda
- Glance/widget (tipe app terpisah)
- Background/network sync

---

## Prinsip Tiap Rilis

1. Tidak merusak yang stabil ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â regression test terus ditambah (mulai 15).
2. Permission minimal ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â tambah hanya bila perlu + alasan jelas.
3. Uji multi-device minimal 4 family: AMOLED, MIP, Edge, Instinct.
4. Store metadata rapi tiap rilis (What's New akurat).
5. Build: zero warning, `-O2`, package multi-device.

---

## Urutan Kerja Disarankan

```
v2.1.1 (hotfix bila ada feedback lapangan)
   ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ bug dari user

v2.2  ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ units, layout, theme, alerts, FIT fields, debug
v2.3  ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ GAP, fade model, split strategy, interval, lane, treadmill calib
v2.4  ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ cycling power, HR drift, touch pages, i18n, Instinct 1-bit
v3.0  ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ weather, glance, cloud (opsional)
```

---

## Ide dari Feedback / Referensi (backlog)

- Tambah opsi Track Length 250m & 500m ke Settings Guide (sudah ada di implementasi)
- Samakan Settings Guide: ganti "Pace Response: Auto" ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ "Pace Smoothing: 50 (Balanced)"
- Debug Mode: tampilkan active engine + GPS quality (sesuai guide)
- Screenshot store dengan data nyata (simulasi lari), bukan placeholder `0.00`

---

_Last updated: v2.2.4._

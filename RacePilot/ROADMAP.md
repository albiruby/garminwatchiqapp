# RacePilot â€” Roadmap

> Dokumen ini melacak rencana update RacePilot agar tidak terlupa.
> **Versi terakhir:** v2.2.1 (multi-device, 71 device)
> **Status rilis:** v2.2.1 auto-pause patch, package siap; hardware test dan store upload pending.

---

## Status Saat Ini (v2.1.0)

- Unified pacing architecture (`RPDisplaySnapshot` single source of truth)
- 3 engine: Outdoor GPS, Track, Treadmill
- 46 race presets + Custom
- Multi-device: 71 device (3 Instinct 1-bit/32KB dikecualikan)
- 8 settings (Race Preset, Custom Dist, Custom Time, Run Type, Treadmill Calib, Track Length, Pace Smoothing, Debug)
- 15 unit test, zero warning build
- Package: `build/RacePilot-multidevice.iq`

---

## v2.2 â€” "Polish & Fundamentals"  *(dikerjakan 15 Nov 2026 â€” diverifikasi simulator + 15 unit test)*

> Tanpa permission baru kecuali FitContributor (deklarasi manifest). Risiko rendah, dampak user besar.

| Fitur | Value | Status |
|-------|-------|--------|
| Metric/Imperial units | Setting Units: Auto/Metric/Imperial; pace & dist otomatis | âœ… |
| Pilihan layout Standard / Focus | Setting LayoutMode; Focus = pace besar + dist/time sebaris | âœ… |
| Theme + warna aksen | Setting Theme (Dark/HighContrast) + Accent (5 warna) | âœ… |
| Alerts getar off-target | Vibrate saat behind >5 detik, throttle 30 detik, bisa dimatikan | âœ… |
| FIT custom fields (projFinish, aheadBehind, needPace) | Direkam per detik, bisa dianalisa di Garmin Connect | âœ… |
| Debug overlay lengkap (engine + GPS quality + conf/rej/lock) | Strip bawah, kode pendek, auto-resize dari tinggi font | âœ… |

**Effort:** rendahâ€“sedang

---

## v2.2.1 - "Auto Pause Toggle"  (2 Dec 2026)

> Patch dari review user: auto pause internal RacePilot tidak bisa dimatikan dan berbeda dari auto pause activity Garmin.

| Item | Status |
|---|---|
| Setting `Auto Pause (RacePilot)` default on | Implemented |
| Plumbing setting ke `RunStateMachine` | Implemented |
| Watch timer pause tetap `MANUAL_PAUSED` | Implemented |
| Unit test on/off/manual | Added, compile OK |
| Package `build/RacePilot-v2.2.1.iq` | Built, 85 PRG |
| Runtime unit test | Pending, simulator busy |
| Hardware test | Pending |
| Store upload | Pending |

Catatan: setting ini hanya mematikan stop detection internal RacePilot. Auto pause activity Garmin tetap berlaku.

---

## v2.3 â€” "Accuracy Upgrade"

| Fitur | Catatan | Status |
|-------|---------|--------|
| GAP (Minetti cost model) | Pace disesuaikan tanjakan/turunan (butuh barometer) | â¬œ |
| Late-race fade model | Proyeksi menyesuaikan kelelahan (marathon) | â¬œ |
| Negative / Positive split strategy | Target pace per segmen | â¬œ |
| Interval/workout awareness | `getCurrentWorkoutStep()` â†’ auto target per step | â¬œ |
| Lane-aware track length (lane 1â€“8) | Lap efektif lebih akurat | â¬œ |
| Auto-calibrate treadmill | Kalibrasi otomatis dari beberapa run | â¬œ |
| typecheck 3 + unit test expansion | Kualitas kode | â¬œ |

**Effort:** sedang

---

## v2.4 â€” "Expansion"

| Fitur | Permission/Catatan | Status |
|-------|--------------------|--------|
| Cycling/Edge power pacing | `info.currentPower` (butuh power meter) | â¬œ |
| HR-based suggestion / cardiac drift | `UserProfile` âœ… sudah ada | â¬œ |
| Touch page cycling | Device touch (tombol fisik terbatas) | â¬œ |
| Localization (ID/DE/FR/ES/JP) | Resource strings | â¬œ |
| Instinct 1-bit support (32KB/monokrom) | Optimasi memori berat (opsional) | â¬œ |

**Effort:** sedangâ€“besar

---

## v3.0 â€” "Platform / Big Bets"

| Fitur | Catatan | Status |
|-------|---------|--------|
| Weather-adjusted pacing | Permission **Weather** + HP tersambung | â¬œ |
| Course-aware strategy | Investigasi API course (kemungkinan terbatas di data field) | â¬œ |
| Companion glance/widget | Tipe app **terpisah** (app kedua) | â¬œ |
| Optional cloud analytics | Butuh `Communications` + privacy policy | â¬œ |
| Advanced telemetry dashboard | Tuning berbasis data lapangan | â¬œ |

**Effort:** besar Â· butuh review Garmin untuk permission/network

---

## R&D / Investigasi (belum masuk versi)

- [ ] Course elevation profile â€” cek apakah API navigasi bisa diakses data field
- [ ] Multi-source sensor fusion (footpod + GPS) untuk hybrid indoor/outdoor
- [ ] Fatigue/power model untuk ultra & trail
- [ ] A/B tuning confidence thresholds via telemetry internal

---

## Catatan Permission & Keterbatasan (penting)

### Tanpa permission tambahan (aman di data field)
- Units, layout, theme (render)
- GAP (altitude â€” butuh hardware barometer, bukan permission)
- Lane-aware, treadmill calib, fade model, split strategy (math)
- FIT custom fields (`FitContributor`, limit 255 byte/message)
- Alerts (`Attention` + `DataFieldAlert`)
- Baca HR (`info.currentHeartRate`)

### Butuh permission tambahan
- HR zones / max HR â†’ **UserProfile** (sudah ada)
- Weather â†’ **Weather** (belum; butuh HP + dukungan device)
- Network â†’ **Communications** (data field umumnya tidak boleh network)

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

1. Tidak merusak yang stabil â€” regression test terus ditambah (mulai 15).
2. Permission minimal â€” tambah hanya bila perlu + alasan jelas.
3. Uji multi-device minimal 4 family: AMOLED, MIP, Edge, Instinct.
4. Store metadata rapi tiap rilis (What's New akurat).
5. Build: zero warning, `-O2`, package multi-device.

---

## Urutan Kerja Disarankan

```
v2.1.1 (hotfix bila ada feedback lapangan)
   â””â”€ bug dari user

v2.2  â†’ units, layout, theme, alerts, FIT fields, debug
v2.3  â†’ GAP, fade model, split strategy, interval, lane, treadmill calib
v2.4  â†’ cycling power, HR drift, touch pages, i18n, Instinct 1-bit
v3.0  â†’ weather, glance, cloud (opsional)
```

---

## Ide dari Feedback / Referensi (backlog)

- Tambah opsi Track Length 250m & 500m ke Settings Guide (sudah ada di implementasi)
- Samakan Settings Guide: ganti "Pace Response: Auto" â†’ "Pace Smoothing: 50 (Balanced)"
- Debug Mode: tampilkan active engine + GPS quality (sesuai guide)
- Screenshot store dengan data nyata (simulasi lari), bukan placeholder `0.00`

---

_Last updated: v2.1.0 re-release._

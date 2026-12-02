# RacePilot Ã¢â‚¬â€ Roadmap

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

## v2.2 Ã¢â‚¬â€ "Polish & Fundamentals"  *(dikerjakan 15 Nov 2026 Ã¢â‚¬â€ diverifikasi simulator + 15 unit test)*

> Tanpa permission baru kecuali FitContributor (deklarasi manifest). Risiko rendah, dampak user besar.

| Fitur | Value | Status |
|-------|-------|--------|
| Metric/Imperial units | Setting Units: Auto/Metric/Imperial; pace & dist otomatis | Ã¢Å“â€¦ |
| Pilihan layout Standard / Focus | Setting LayoutMode; Focus = pace besar + dist/time sebaris | Ã¢Å“â€¦ |
| Theme + warna aksen | Setting Theme (Dark/HighContrast) + Accent (5 warna) | Ã¢Å“â€¦ |
| Alerts getar off-target | Vibrate saat behind >5 detik, throttle 30 detik, bisa dimatikan | Ã¢Å“â€¦ |
| FIT custom fields (projFinish, aheadBehind, needPace) | Direkam per detik, bisa dianalisa di Garmin Connect | Ã¢Å“â€¦ |
| Debug overlay lengkap (engine + GPS quality + conf/rej/lock) | Strip bawah, kode pendek, auto-resize dari tinggi font | Ã¢Å“â€¦ |

**Effort:** rendahÃ¢â‚¬â€œsedang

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
| Runtime unit test | 23/23 PASS |
| Hardware test | Pending |
| Store upload | Pending |

Catatan: setting ini hanya mematikan stop detection internal RacePilot. Auto pause activity Garmin tetap berlaku.

---

## v2.3 Ã¢â‚¬â€ "Accuracy Upgrade"

| Fitur | Catatan | Status |
|-------|---------|--------|
| GAP (Minetti cost model) | Pace disesuaikan tanjakan/turunan (butuh barometer) | Ã¢Â¬Å“ |
| Late-race fade model | Proyeksi menyesuaikan kelelahan (marathon) | Ã¢Â¬Å“ |
| Negative / Positive split strategy | Target pace per segmen | Ã¢Â¬Å“ |
| Interval/workout awareness | `getCurrentWorkoutStep()` Ã¢â€ â€™ auto target per step | Ã¢Â¬Å“ |
| Lane-aware track length (lane 1Ã¢â‚¬â€œ8) | Lap efektif lebih akurat | Ã¢Â¬Å“ |
| Auto-calibrate treadmill | Kalibrasi otomatis dari beberapa run | Ã¢Â¬Å“ |
| typecheck 3 + unit test expansion | Kualitas kode | Ã¢Â¬Å“ |

**Effort:** sedang

---

## v2.4 Ã¢â‚¬â€ "Expansion"

| Fitur | Permission/Catatan | Status |
|-------|--------------------|--------|
| Cycling/Edge power pacing | `info.currentPower` (butuh power meter) | Ã¢Â¬Å“ |
| HR-based suggestion / cardiac drift | `UserProfile` Ã¢Å“â€¦ sudah ada | Ã¢Â¬Å“ |
| Touch page cycling | Device touch (tombol fisik terbatas) | Ã¢Â¬Å“ |
| Localization (ID/DE/FR/ES/JP) | Resource strings | Ã¢Â¬Å“ |
| Instinct 1-bit support (32KB/monokrom) | Optimasi memori berat (opsional) | Ã¢Â¬Å“ |

**Effort:** sedangÃ¢â‚¬â€œbesar

---

## v3.0 Ã¢â‚¬â€ "Platform / Big Bets"

| Fitur | Catatan | Status |
|-------|---------|--------|
| Weather-adjusted pacing | Permission **Weather** + HP tersambung | Ã¢Â¬Å“ |
| Course-aware strategy | Investigasi API course (kemungkinan terbatas di data field) | Ã¢Â¬Å“ |
| Companion glance/widget | Tipe app **terpisah** (app kedua) | Ã¢Â¬Å“ |
| Optional cloud analytics | Butuh `Communications` + privacy policy | Ã¢Â¬Å“ |
| Advanced telemetry dashboard | Tuning berbasis data lapangan | Ã¢Â¬Å“ |

**Effort:** besar Ã‚Â· butuh review Garmin untuk permission/network

---

## R&D / Investigasi (belum masuk versi)

- [ ] Course elevation profile Ã¢â‚¬â€ cek apakah API navigasi bisa diakses data field
- [ ] Multi-source sensor fusion (footpod + GPS) untuk hybrid indoor/outdoor
- [ ] Fatigue/power model untuk ultra & trail
- [ ] A/B tuning confidence thresholds via telemetry internal

---

## Catatan Permission & Keterbatasan (penting)

### Tanpa permission tambahan (aman di data field)
- Units, layout, theme (render)
- GAP (altitude Ã¢â‚¬â€ butuh hardware barometer, bukan permission)
- Lane-aware, treadmill calib, fade model, split strategy (math)
- FIT custom fields (`FitContributor`, limit 255 byte/message)
- Alerts (`Attention` + `DataFieldAlert`)
- Baca HR (`info.currentHeartRate`)

### Butuh permission tambahan
- HR zones / max HR Ã¢â€ â€™ **UserProfile** (sudah ada)
- Weather Ã¢â€ â€™ **Weather** (belum; butuh HP + dukungan device)
- Network Ã¢â€ â€™ **Communications** (data field umumnya tidak boleh network)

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

1. Tidak merusak yang stabil Ã¢â‚¬â€ regression test terus ditambah (mulai 15).
2. Permission minimal Ã¢â‚¬â€ tambah hanya bila perlu + alasan jelas.
3. Uji multi-device minimal 4 family: AMOLED, MIP, Edge, Instinct.
4. Store metadata rapi tiap rilis (What's New akurat).
5. Build: zero warning, `-O2`, package multi-device.

---

## Urutan Kerja Disarankan

```
v2.1.1 (hotfix bila ada feedback lapangan)
   Ã¢â€â€Ã¢â€â‚¬ bug dari user

v2.2  Ã¢â€ â€™ units, layout, theme, alerts, FIT fields, debug
v2.3  Ã¢â€ â€™ GAP, fade model, split strategy, interval, lane, treadmill calib
v2.4  Ã¢â€ â€™ cycling power, HR drift, touch pages, i18n, Instinct 1-bit
v3.0  Ã¢â€ â€™ weather, glance, cloud (opsional)
```

---

## Ide dari Feedback / Referensi (backlog)

- Tambah opsi Track Length 250m & 500m ke Settings Guide (sudah ada di implementasi)
- Samakan Settings Guide: ganti "Pace Response: Auto" Ã¢â€ â€™ "Pace Smoothing: 50 (Balanced)"
- Debug Mode: tampilkan active engine + GPS quality (sesuai guide)
- Screenshot store dengan data nyata (simulasi lari), bukan placeholder `0.00`

---

_Last updated: v2.1.0 re-release._


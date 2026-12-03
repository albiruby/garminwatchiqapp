# RacePilot - Roadmap

> Dokumen ini melacak rencana update RacePilot agar tidak terlupa.
> **Versi terakhir:** v2.2.2 (multi-device, 71 device)
> **Status rilis:** v2.2.2 alert dan Standard readability, package siap; hardware test dan store upload pending.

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

## v2.2 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â "Polish & Fundamentals"  *(dikerjakan 15 Nov 2026 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â diverifikasi simulator + 15 unit test)*

> Tanpa permission baru kecuali FitContributor (deklarasi manifest). Risiko rendah, dampak user besar.

| Fitur | Value | Status |
|-------|-------|--------|
| Metric/Imperial units | Setting Units: Auto/Metric/Imperial; pace & dist otomatis | ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ |
| Pilihan layout Standard / Focus | Setting LayoutMode; Focus = pace besar + dist/time sebaris | ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ |
| Theme + warna aksen | Setting Theme (Dark/HighContrast) + Accent (5 warna) | ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ |
| Alerts getar off-target | Vibrate saat behind >5 detik, throttle 30 detik, bisa dimatikan | ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ |
| FIT custom fields (projFinish, aheadBehind, needPace) | Direkam per detik, bisa dianalisa di Garmin Connect | ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ |
| Debug overlay lengkap (engine + GPS quality + conf/rej/lock) | Strip bawah, kode pendek, auto-resize dari tinggi font | ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ |

**Effort:** rendahÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“sedang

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

## v2.2.2 - "Alert and Standard Readability"  (3 Dec 2026)

> Follow-up review Dave: getaran Behind Target terlalu mirip lap alert dan teks Standard terlalu kecil di Vivoactive 6.

| Item | Status |
|---|---|
| Behind Target: 3 pulse pendek dengan jeda | Implemented |
| Standard: font Ahead/Behind/Finished lebih besar dengan fallback aman | Implemented |
| Unit test vivoactive6 | 23/23 PASS |
| Package `build/RacePilot-v2.2.2.iq` | Built, 85 PRG |
| Hardware vibration test | Pending |
| Hardware Standard readability test | Pending |
| Store upload | Pending |

Catatan: pola getar hanya untuk alert Behind Target internal RacePilot. Alert lain dan lap alert Garmin tidak diubah.

---

## v2.3 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â "Accuracy Upgrade"

| Fitur | Catatan | Status |
|-------|---------|--------|
| GAP (Minetti cost model) | Pace disesuaikan tanjakan/turunan (butuh barometer) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Late-race fade model | Proyeksi menyesuaikan kelelahan (marathon) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Negative / Positive split strategy | Target pace per segmen | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Interval/workout awareness | `getCurrentWorkoutStep()` ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ auto target per step | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Lane-aware track length (lane 1ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“8) | Lap efektif lebih akurat | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Auto-calibrate treadmill | Kalibrasi otomatis dari beberapa run | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| typecheck 3 + unit test expansion | Kualitas kode | ÃƒÂ¢Ã‚Â¬Ã…â€œ |

**Effort:** sedang

---

## v2.4 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â "Expansion"

| Fitur | Permission/Catatan | Status |
|-------|--------------------|--------|
| Cycling/Edge power pacing | `info.currentPower` (butuh power meter) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| HR-based suggestion / cardiac drift | `UserProfile` ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ sudah ada | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Touch page cycling | Device touch (tombol fisik terbatas) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Localization (ID/DE/FR/ES/JP) | Resource strings | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Instinct 1-bit support (32KB/monokrom) | Optimasi memori berat (opsional) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |

**Effort:** sedangÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“besar

---

## v3.0 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â "Platform / Big Bets"

| Fitur | Catatan | Status |
|-------|---------|--------|
| Weather-adjusted pacing | Permission **Weather** + HP tersambung | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Course-aware strategy | Investigasi API course (kemungkinan terbatas di data field) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Companion glance/widget | Tipe app **terpisah** (app kedua) | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Optional cloud analytics | Butuh `Communications` + privacy policy | ÃƒÂ¢Ã‚Â¬Ã…â€œ |
| Advanced telemetry dashboard | Tuning berbasis data lapangan | ÃƒÂ¢Ã‚Â¬Ã…â€œ |

**Effort:** besar Ãƒâ€šÃ‚Â· butuh review Garmin untuk permission/network

---

## R&D / Investigasi (belum masuk versi)

- [ ] Course elevation profile ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â cek apakah API navigasi bisa diakses data field
- [ ] Multi-source sensor fusion (footpod + GPS) untuk hybrid indoor/outdoor
- [ ] Fatigue/power model untuk ultra & trail
- [ ] A/B tuning confidence thresholds via telemetry internal

---

## Catatan Permission & Keterbatasan (penting)

### Tanpa permission tambahan (aman di data field)
- Units, layout, theme (render)
- GAP (altitude ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â butuh hardware barometer, bukan permission)
- Lane-aware, treadmill calib, fade model, split strategy (math)
- FIT custom fields (`FitContributor`, limit 255 byte/message)
- Alerts (`Attention` + `DataFieldAlert`)
- Baca HR (`info.currentHeartRate`)

### Butuh permission tambahan
- HR zones / max HR ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ **UserProfile** (sudah ada)
- Weather ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ **Weather** (belum; butuh HP + dukungan device)
- Network ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ **Communications** (data field umumnya tidak boleh network)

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

1. Tidak merusak yang stabil ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â regression test terus ditambah (mulai 15).
2. Permission minimal ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â tambah hanya bila perlu + alasan jelas.
3. Uji multi-device minimal 4 family: AMOLED, MIP, Edge, Instinct.
4. Store metadata rapi tiap rilis (What's New akurat).
5. Build: zero warning, `-O2`, package multi-device.

---

## Urutan Kerja Disarankan

```
v2.1.1 (hotfix bila ada feedback lapangan)
   ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ bug dari user

v2.2  ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ units, layout, theme, alerts, FIT fields, debug
v2.3  ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ GAP, fade model, split strategy, interval, lane, treadmill calib
v2.4  ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ cycling power, HR drift, touch pages, i18n, Instinct 1-bit
v3.0  ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ weather, glance, cloud (opsional)
```

---

## Ide dari Feedback / Referensi (backlog)

- Tambah opsi Track Length 250m & 500m ke Settings Guide (sudah ada di implementasi)
- Samakan Settings Guide: ganti "Pace Response: Auto" ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ "Pace Smoothing: 50 (Balanced)"
- Debug Mode: tampilkan active engine + GPS quality (sesuai guide)
- Screenshot store dengan data nyata (simulasi lari), bukan placeholder `0.00`

---

_Last updated: v2.1.0 re-release._

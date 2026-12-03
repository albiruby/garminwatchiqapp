# RacePilot v2.2.2 - Connect IQ Store Metadata Draft

> Draft siap pakai untuk Connect IQ Store submission.
> Isi bagian `<isi>` (support email/URL) sebelum submit.

---

## 1. Basic Info

| Field | Value |
|-------|-------|
| **App Name** | RacePilot |
| **Tagline** | Smarter Pace. Stronger Finish. |
| **Category** | Data Fields |
| **Sub-category** | Running |
| **Price** | (gratis / berbayar ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â tentukan) |
| **Version** | 2.2.0 |
| **Min SDK** | 3.2.0 |
| **Languages** | English |
| **Package** | `bin/RacePilot-v2.2.2.iq` |

---

## 2. Short Description (max ~150 char)

```
Race pacing data field: live projected finish, ahead/behind, need pace and a progress ring. 3 layouts. Outdoor, Track & Treadmill.
```

---

## 3. Full Description

```
RacePilot answers the one question every runner asks mid-race:
"Will I hit my target finish time ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â and what pace do I need to run?"

Instead of just showing current pace, RacePilot projects your finish time
in real time and tells you exactly how far ahead or behind you are.

WHAT YOU SEE
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Projected Finish ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â estimated finish time, updated live
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Ahead / Behind ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â how much time you're ahead of or behind target
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Need Pace ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â the pace you must hold to hit your goal
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Lap Pace ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â smoothed, stable pace (no jitter)
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Progress ring ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â distance covered toward your race distance

PICK YOUR LAYOUT
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Standard (HUD) ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â projected finish hero with a progress ring
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Delta ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â giant +/- time vs target with a color status bar
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Grid ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â classic split grid: lap pace, need pace, distance, time
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Focus ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â big pace with distance and time in one line

THREE RUN MODES
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Outdoor GPS ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â spike rejection, corner protection, tunnel hold,
  GPS recovery
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Track Run ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â pace per lap (/400m or custom), lap counter,
  lap blending
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Treadmill Run ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 3-phase warmup that fixes early-pace errors,
  single-point calibration (x100)

46 RACE PRESETS
5K (Sub 18ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“35), 10K (Sub 40ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“70), Half Marathon (Sub 1:20ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“2:30),
Marathon (Sub 2:30ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“5:00), and Custom distance/time.

MORE
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Metric / Imperial units (auto from watch)
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Dark or High Contrast theme, 5 accent colors
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Off-target vibration alert (can be turned off)
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Projected finish, ahead/behind and need pace recorded to your
  activity ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â view the charts in Garmin Connect

WHO IT'S FOR
Runners chasing a specific goal time ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â PR attempts, race day,
tempo runs, and interval sessions on the track.
```

---

## 4. "What's New" (v2.2.2)

```
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ New UI: Suunto-style HUD with distance progress ring
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Two new layouts: Delta (big +/- vs target) and Grid
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Metric / Imperial units, Dark / High Contrast theme, 5 accent colors
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Projected finish, ahead/behind and need pace charts in Garmin Connect
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Fixed: projected finish could stop updating mid-race
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Fixed: Auto run type could switch to treadmill when GPS dropped
  (e.g. tunnels), causing distance jumps
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ Smarter off-target alert: vibrates when you fall behind, then
  reminds at most every 2 minutes
ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ 20 automated tests, zero code warnings
```

---

## 5. Screenshots

Siap pakai (dipotong dari simulator, < 150 KB): folder `docs/screens/v2.2.2/store/`.

| # | File | Scene |
|---|------|-------|
| 1 | `01_projected_finish.jpg` | Standard HUD - projected 24:09, +0:51 ahead |
| 2 | `02_ahead_behind.jpg` | Delta layout - +0:51, status bar |
| 3 | `03_grid.jpg` | Grid layout |
| 4 | `04_amoled.jpg` | AMOLED |
| 5 | `05_edge.jpg` | Edge |

Catatan: angka berasal dari simulasi (target 5K sub-25). Untuk store yang lebih meyakinkan, bisa diganti screenshot dari lari nyata.

---

## 6. Hero / Cover Images

| Asset | Spec | Status |
|-------|------|--------|
| Hero image | 1440x720, JPG/PNG/GIF, max 2048 KB | `docs/screens/v2.2.2/hero/hero.jpg` (152 KB) |
| Cover image | 500ÃƒÆ’Ã¢â‚¬â€500, max 300 KB | `docs/store/portal/CoverImageIcons.jpg` |

---

## 7. Permissions Justification

| Permission | Alasan |
|------------|--------|
| **Positioning** | Membaca GPS untuk pace & jarak outdoor |
| **UserProfile** | Menyesuaikan unit pace (metric/imperial) |
| **FitContributor** | Merekam projected finish, ahead/behind, need pace ke file aktivitas |

---

## 8. Privacy

- Data stays on device ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â **tidak ada pengiriman ke server**.
- Tidak mengumpulkan data pribadi.
- Privacy policy URL: `<isi bila diperlukan oleh store>`

---

## 9. Support / Contact

| Field | Value |
|-------|-------|
| Support email | `<isi>` |
| Support URL | `<isi>` |

---

## 10. Pre-Submit Checklist

- [x] Build clean (0 code warnings; hanya info icon auto-scale)
- [x] Store package `bin/RacePilot-v2.2.2.iq` (85 device build)
- [x] 20 unit test lulus
- [x] Version bump 2.2.0
- [x] Description + What's New
- [x] 5 screenshot store
- [x] FIT contributions (chart di Garmin Connect)
- [ ] **Hardware test di jam fisik** (docs/HARDWARE_TEST_CHECKLIST.md) ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â wajib, tidak bisa disimulasikan
- [x] Hero image v2.2.2 dengan footer donasi
- [ ] Support email / URL
- [ ] Privacy policy (jika diminta)

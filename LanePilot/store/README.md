# LanePilot — Store Assets

Generated from the live app running in the Connect IQ simulator (Forerunner 165, 390×390).

## Upload files

| Slot | File | Size | Notes |
|---|---|---|---|
| Cover | `cover-500x500.png` | 500×500 · 90.6 KB | PNG |
| Hero | `hero-1440x720.jpg` | 1440×720 · 104.6 KB | JPEG q88 |
| Screen 1 | `screens/screen-1-ready.png` | 390×390 · 38.1 KB | Workout Ready |
| Screen 2 | `screens/screen-2-interval.png` | 390×390 · 32.5 KB | Active Interval |
| Screen 3 | `screens/screen-3-rest.png` | 390×390 · 39.5 KB | Rest Countdown |

All files are **under the 150 KB per-image limit** of the Connect IQ Store.

## Source / rebuild

- `_build/cover.html`, `_build/hero.html` — layouts (render at exactly 500×500 and 1440×720).
- `_build/hero-master.png` — uncompressed hero (554 KB), do not upload.
- Screens are cropped from raw simulator captures, then de-chromed: the simulator's bezel
  labels (LIGHT / UP / DOWN / START-STOP / BACK / GARMIN) are removed by a colour filter that
  blacks out desaturated pixels outside 93% radius, keeping the cyan progress ring intact.

## Brand

- Accent cyan `#20DCFF`
- Background `#04070A`
- Typeface Bahnschrift

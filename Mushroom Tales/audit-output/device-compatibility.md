# MUSHROOM TALES: Multi-Device Compatibility Check

> **Implementation update (29 Nov 2026):** this report captured the v1.0.0
> fixed-390 baseline. The implementation now ships v1.1.0 with `Scale`, baked
> per-resolution fonts, per-device icons, staged caches and 60 round products.
> See `docs/MULTI-DEVICE.md` for the implemented matrix and evidence.

**Date:** 29 November 2026  
**Mode:** Verification only. Production manifest was restored to `fr165` and `fr165m`.  
**SDK:** Connect IQ 9.3.0, compiler 9.3.0  
**Test manifest:** `manifest-compat.xml` with 20 device profiles  
**Production manifest:** `manifest.xml` with 2 device profiles  
**Build result:** 20 of 20 profiles built, 0 errors, 12 launcher-icon warnings  
**Layout result:** only 390 x 390 is safe  
**Runtime result:** representative 390 devices pass; 260 x 260 Dex crashes; 218, 360, 416 and 454 are not release-safe

## 1. Short answer

The game builds for many Garmin watches, but it is **not responsive**. The UI is
drawn on a fixed 390 x 390 canvas with fixed coordinates in `source/ui/Safe.mc`
and dozens of hard-coded positions. A successful build does not mean the watch
is supported.

| Screen class | Example | Build | Layout | Runtime smoke | Release status |
|---|---|---|---|---|---|
| 390 x 390 | fr165, fr70, marq2, epix2pro42mm | PASS | 0 of 26 checks fail | PASS on sampled models | safe for current release |
| 360 x 360 | fr265s | PASS | 15 of 26 checks fail | renders, but off-center and dock clipped | not safe |
| 416 x 416 | fr265 | PASS | 1 of 26 checks fail | 390 canvas anchored top-left | not acceptable |
| 454 x 454 | venu3 | PASS | 1 of 26 checks fail | 390 canvas anchored top-left | not acceptable |
| 260 x 260 | fr255 | PASS | 24 of 26 checks fail | forest clipped; Dex watchdog crash | broken |
| 218 x 218 | fr255s | PASS | 24 of 26 checks fail | forest severely clipped | broken |

The production manifest stays at `fr165` and `fr165m`. The other profiles are
compatibility candidates, not supported products.

## 2. Build matrix

All builds used `monkey-compat.jungle` and `manifest-compat.xml`. The signed
production package was not rebuilt.

### 390 x 390 profiles

| Device | Build | PRG bytes | Launcher icon | Notes |
|---|---|---:|---|---|
| fr165 | PASS | 309,100 | 54 x 54, exact | current release device |
| fr165m | PASS | 309,100 | 54 x 54, exact | current release device |
| fr70 | PASS | 309,100 | 54 x 54, exact | no warning |
| fr170 | PASS | 304,460 | 54 x 54, exact | no warning |
| fr170m | PASS | 304,460 | 54 x 54, exact | no warning |
| fr57042mm | PASS | 304,460 | 54 x 54, exact | no warning |
| venu441mm | PASS | 304,460 | 54 x 54, exact | no warning |
| vivoactive6 | PASS | 304,460 | 54 x 54, exact | no warning |
| instinct3amoled45mm | PASS | 314,076 | 60 x 60 requested | icon scaled |
| marq2 | PASS | 305,228 | 60 x 60 requested | icon scaled |
| marq2aviator | PASS | 305,228 | 60 x 60 requested | icon scaled |
| epix2pro42mm | PASS | 305,228 | 60 x 60 requested | icon scaled |
| vivoactive5 | PASS | 312,684 | 56 x 56 requested | icon scaled |
| instinctcrossoveramoled | PASS | 301,196 | 38 x 38 requested | icon scaled |
| venu3s | PASS | 308,748 | 70 x 70 requested | icon scaled |

### Other screen classes

| Device | Screen | Build | PRG bytes | Launcher icon | Notes |
|---|---|---:|---:|---|---|
| fr265s | 360 x 360 | PASS | 305,228 | 60 x 60 requested | icon scaled |
| fr265 | 416 x 416 | PASS | 305,228 | 60 x 60 requested | icon scaled |
| venu3 | 454 x 454 | PASS | 308,748 | 70 x 70 requested | icon scaled |
| fr255 | 260 x 260 | PASS | 304,876 | 40 x 40 requested | icon scaled |
| fr255s | 218 x 218 | PASS | 304,876 | 40 x 40 requested | icon scaled |

**Build warning total:** 12 warnings, all launcher-icon size mismatches. No
compiler or type errors. The warning is not cosmetic for a pixel-art app: the
54 x 54 icon is resampled to 38, 40, 56, 60 or 70 pixels, which can blur the
pixel logo.

## 3. Layout evidence

`Safe.mc` declares `W = 390`, `H = 390`, `CX = 195`, `CY = 195`, `R = 195`.
Every screen uses those coordinates. `layoutFitsRoundScreen` in
`test/GameTests.mc` checks the fixed 390 geometry only, so it passes on every
device even when the real screen is smaller.

The 26 layout rectangles asserted by the test were checked against the real
circle of each screen size:

| Screen | Failing rectangles | Count |
|---|---|---:|
| 390 x 390 | none | 0 |
| 360 x 360 | forest EP bar, forest scene, DEX dock, MENU dock, menu, card, onboarding, onboarding button, encounter CTA, Dex detail, Dex prev/view/next | 15 |
| 416 x 416 | card corner (because the 390 canvas is not centered) | 1 |
| 454 x 454 | card corner (because the 390 canvas is not centered) | 1 |
| 260 x 260 | 24 of 26, including forest, dock, menu, card, onboarding, encounter, Dex grid and Dex buttons | 24 |
| 218 x 218 | 24 of 26, same list | 24 |

The 360 case is the most deceptive. The UI looks almost usable, but it is
shifted 15 px to the right because the code uses `CX = 195` where the real
center is 180. The bottom-right MENU control falls outside the visible circle.

The 416 and 454 cases render the 390 canvas at the top-left, not at the screen
center. The watch shows a 390 px island with 26 or 64 px of unused space at the
right and bottom.

## 4. Runtime evidence

Screenshots are in `docs/compat/<device>/`.

| Device | Screen | State | Result |
|---|---|---|---|
| fr165 | 390 | Forest, Dex, all surfaces | PASS from the previous UI audit |
| fr70 | 390 | Forest | PASS, centered |
| vivoactive5 | 390 | Forest, Dex | PASS, centered |
| instinct3amoled45mm | 390 | Forest | PASS, centered |
| epix2pro42mm | 390 | Dex | PASS, centered |
| marq2 | 390 | Dex | PASS, centered |
| venu3s | 390 | Dex | PASS, centered |
| fr170 | 390 | Dex | PASS, centered |
| fr265s | 360 | Forest, Dex | Renders, but 15 layout checks fail; dock off-center and clipped |
| fr265 | 416 | Forest, Dex | Renders, but 390 canvas anchored top-left; visibly off-center |
| venu3 | 454 | Forest, Dex | Renders, but 390 canvas anchored top-left; visibly off-center |
| fr255 | 260 | Forest | Renders but severely clipped |
| fr255 | 260 | Dex | **CRASH**: watchdog timeout |
| fr255s | 218 | Forest | Renders but severely clipped |

### fr255 Dex crash

The 260 x 260 build opens the forest, but opening MycoDex crashes:

```
Error: Watchdog Tripped Error - Code Executed Too Long
Details: Failed invoking <symbol>
Stack:
  - rects() at source/ui/IconFactory.mc:47
  - draw() at source/ui/IconFactory.mc:112
  - drawTile() at source/ui/DexView.mc:205
  - onUpdate() at source/ui/DexView.mc:158
Encountered an app crash.
```

The Dex screen draws six tiles, panels, sprites, metadata and buttons in one
`onUpdate`. On the 260 x 260 platform that exceeds the watch face watchdog
budget. This is a performance defect, not only a layout defect. The same code
passes on the faster 390 devices sampled, so it may also affect older 390
models under load.

## 5. Findings

### COMPAT-001: Fixed 390 x 390 layout (High)

- **Evidence:** `Safe.W/H/CX/CY/R` are constants; layout coordinates are fixed
  across `GameView`, `DexView`, `Screens`, `SceneRenderer` and `UIKit`.
- **Impact:** 360, 416, 454, 260 and 218 devices clip or misalign the UI. The
  app cannot claim support for them.
- **Fix:** derive geometry from `dc.getWidth()` and `dc.getHeight()`, or add a
  scaling/centering layer. This is a product feature, not a build fix.

### COMPAT-002: Dex watchdog crash on 260 x 260 (High)

- **Evidence:** `audit-output/fr255-dex-watchdog.log` and the crash screenshot
  `docs/compat/fr255/final-dex-fr255.png`.
- **Impact:** MycoDex, a core surface, is unusable on fr255. The crash happens
  after a successful build, so build-only qualification would miss it.
- **Fix:** pre-render Dex tiles and icons into buffered bitmaps, reduce draw
  calls, cache icon geometry before the first frame, or split the update. Add a
  watchdog regression test on the slowest supported device.

### COMPAT-003: Launcher icon size mismatch (Medium)

- **Evidence:** 12 of 20 builds warn that the 54 x 54 icon is scaled to the
  device's required size: 38, 40, 56, 60 or 70 px.
- **Impact:** the pixel logo may blur on store shelves and launchers.
- **Fix:** provide per-device `resources-<device>/drawables/launcher_icon.png`
  at the requested sizes, or a device-qualified drawable set.

### COMPAT-004: Layout test gives false confidence (Medium)

- **Evidence:** `layoutFitsRoundScreen` asserts fixed 390 rectangles only.
- **Impact:** tests pass on 360, 416, 454, 260 and 218 while the real layout is
  clipped or off-center.
- **Fix:** parameterize `Safe` by screen size and add layout assertions for each
  supported screen class. Mark unsupported sizes as expected failures.

### COMPAT-005: Multi-device manifest is not a support claim (Informational)

- **Evidence:** 20 profiles build with a test manifest, but only 390 sampled
  devices were smoke-tested and no physical device was tested.
- **Impact:** adding device IDs to `manifest.xml` without per-device validation
  would overstate support.
- **Fix:** only list devices that pass build, layout, runtime and physical
  checks. Keep the test manifest separate from the release manifest.

## 6. Recommendation

1. **Keep v1.0 at fr165 and fr165m.** The production manifest is restored to
   those two products. The signed package matches that manifest.
2. **If expanding, add only 390 x 390 models first.** They share the layout.
   Fix the launcher icon set and run the Dex smoke test on every model before
   adding it to `manifest.xml`.
3. **Do not add 360, 416, 454, 260 or 218 devices yet.** A 390 canvas rendered
   at the top-left is not acceptable, and 360 and smaller screens need real
   geometry.
4. **Optimize Dex before any multi-device release.** The 260 watchdog crash is a
   core-surface failure. Buffered tiles or cached icon bitmaps are the likely
   fix.
5. **Re-run this matrix after the layout and Dex changes.** Update the coverage
   matrix and findings ledger with the new evidence.

## 7. Evidence files

- `audit-output/compat-build.csv`
- `audit-output/compat-warnings.json`
- `audit-output/compat-layout.csv`
- `audit-output/fr255-dex-watchdog.log`
- `docs/compat/fr255/final-forest-fr255.png`
- `docs/compat/fr255/final-dex-fr255.png`
- `docs/compat/fr255s/final-forest-fr255s.png`
- `docs/compat/fr265s/final-forest-fr265s.png`
- `docs/compat/fr265s/final-dex-fr265s.png`
- `docs/compat/fr265/final-forest-fr265.png`
- `docs/compat/venu3/final-forest-venu3.png`
- `docs/compat/venu3/final-dex-venu3.png`
- `docs/compat/fr70/final-forest-fr70.png`
- `docs/compat/vivoactive5/final-forest-vivoactive5.png`
- `docs/compat/vivoactive5/final-dex-vivoactive5.png`
- `docs/compat/epix2pro42mm/final-dex-epix2pro42mm.png`
- `docs/compat/marq2/final-dex-marq2.png`
- `docs/compat/venu3s/final-dex-venu3s.png`
- `docs/compat/fr170/final-dex-fr170.png`
- `docs/compat/instinct3amoled45mm/final-forest-instinct3amoled45mm.png`

## 8. Limitations

- Simulator evidence only. No physical watch, touch, button, sunlight, battery
  or memory measurements were made.
- The 20-profile build used a test manifest, not the release manifest.
- The 390 runtime sample covers several models, not all 15. Every claimed model
  still needs its own smoke run.
- The 260 crash is reproducible in the simulator; physical fr255 behavior was
  not tested.
- The `instinctcrossoveramoled` screenshot is a partial window capture; it is
  not used as a pass/fail signal.

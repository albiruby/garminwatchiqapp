# MUSHROOM TALES: UI/UX Re-Audit

**Mode:** Audit + Repair (authorized by "re-audit dan modifikasi UI/UX, Layout, dll")
**Date:** 29 November 2026
**Build:** v1.0.0 Night Forest, fr165, 390 x 390
**Evidence:** 10 final screenshots, 12 edge-state audit screenshots, source, 22 unit tests

## 1. Scope and coverage

Target: Garmin Forerunner 165 watch app. The UI is a native Monkey C canvas, not
HTML/CSS. Evidence is therefore rendered frames plus source coordinates, not a
DOM or browser accessibility tree.

| Surface | States checked | Evidence | Result |
|---|---|---|---|
| Forest | default, no tickets, full decor, night, empty | `final-forest`, `audit-forest-*` | inspected |
| Encounter Quick | default, rare glow | `final-encounter-quick` | inspected |
| Encounter Pick | default, timed glow, no glow | `final-encounter-pick`, source | inspected |
| Field Note | new species, long name, duplicate/variant paths | `final-card`, `audit-card-long` | inspected |
| MycoDex | page 1, page 2, detail, sealed, unknown, variant | `final-dex`, `audit-dex-*` | inspected |
| Gear & Decor | default, decor selected, all owned blessing | `final-gear`, `audit-gear-*` | inspected |
| Biomes | default, locked selected | `final-biomes`, `audit-biomes-locked` | inspected |
| Settings | default, reset selected | `final-settings`, `audit-settings-reset` | inspected |
| Menu overlay | default | `final-menu` | inspected |
| Onboarding | step 1, step 3 | `final-onboarding`, `audit-onboard-3` | inspected |
| Physical watch | brightness, touch, battery, memory | none | blocked |

Not inspected: physical FR165, real AMOLED outdoor readability, battery, peak
memory, haptic feel, and store listing assets.

## 2. Environment and tools

- Simulator: fr165, 390 x 390, Night Forest, 100% scale.
- Window: monitor 2 (left monitor), `X=-1260`, `Y=266`, 760 x 900, moved there
  at simulator launch, not only at capture time.
- Capture: `tools/capture.ps1` (10 final), `tools/audit-capture.ps1` (12 edge
  states), `tools/CapWin.ps1`.
- Source: `source/ui`, `source/render`, `source/logic`, `source/data`.
- Measurements: source coordinates, `Safe.fits`, PIL color/contrast checks,
  build output, test output.
- Test: `tools/build.ps1 -Test`, 22/22 PASS.
- Package: `tools/package.ps1`.

## 3. Re-audit findings and repairs

Severity uses P0-P3 per the shared standard. All items below are closed except
the explicitly documented platform exceptions and physical-device checks.

### RA-01: Smooth rounded and ellipse primitives

- **Category:** visual design system / pixel craft
- **Severity:** P1
- **Evidence:** old Pick and list screenshots showed anti-aliased card corners,
  rounded panels, and smooth garden ellipses. Source used
  `fillRoundedRectangle`, `drawRoundedRectangle`, and `fillEllipse`.
- **Observed fact:** the UI mixed pixel fonts and sprites with vector-smooth
  surfaces, so it did not read as a pixel-art game.
- **Fix:** added `UIKit.shape`, `UIKit.frame`, and `UIKit.pixelEllipse`; all
  panels, buttons, chips, cards, list rows, and scene ellipses now use hard
  1 px stair steps. No shipped source calls the smooth primitives.
- **Verification:** source scan, final Forest/Dex/Gear/Biomes/Settings, Pick,
  card, onboarding, menu screenshots. `final-encounter-pick` and
  `final-forest` show hard pixel surfaces.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-02: Pick cards and vector-like bushes

- **Category:** visual / game art
- **Severity:** P1
- **Evidence:** old `final-encounter-pick` showed three rounded cards with flat
  trapezoid bushes.
- **Fix:** removed the cards. Added `source/render/BushRuns.mc` and
  `BushRenderer.mc`: three generated 32x32 pixel motifs with outline, dark/mid/
  light greens, berries, 3x scale, stepped shadow, and 2.5 s timed sparkle.
- **Verification:** `final-encounter-pick` shows three organic pixel bushes at
  centers 95/195/295, 96 px wide, with number buttons at 67/167/267 and hint at
  306.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-03: List status values and names truncated

- **Category:** typography / layout
- **Severity:** P1
- **Evidence:** old Gear showed `PLAC..` for PLACED and `Specimen Bask...`
  for Specimen Basket; old Biomes showed `ACTI..` for ACTIVE.
- **Fix:** status words use PixS, prices use PixM; quiet rows widened from
  x56..334 to x48..342; selected names use PixM only when the measured width is
  at most 190 px, otherwise PixS.
- **Verification:** `final-gear` shows Specimen Basket, Field Compass,
  Magnifying Glass, PLACED, 400C, 600C; `final-biomes` shows ACTIVE, OPEN, LOCK.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-04: Forest Blessing name and value collision

- **Category:** layout / microcopy
- **Severity:** P1
- **Evidence:** `audit-gear-blessing` previously showed Forest Blessing running
  into GIVE, and the footer action said buy/place instead of give.
- **Fix:** selected-name width cap, `GearScreen.actionAt` returns "Tap again to
  give" for the blessing row.
- **Verification:** new `audit-gear-blessing` shows a clear gap and the correct
  action.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-05: Field Note details under reward chip

- **Category:** layout / clipping
- **Severity:** P1
- **Evidence:** `final-card` showed "Recorded in MycoDex" touching or slipping
  under the gold reward chip.
- **Fix:** card tag top 52..68, name center 96, plate 110..234, sprite center
  172, details centers 249 and 269, chip top 277, button 308.
- **Verification:** new `final-card` and `audit-card-long` show both detail
  lines fully above the chip.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-06: Card tag too close to the card border

- **Category:** micro-detail / spacing
- **Severity:** P3
- **Evidence:** tag top was 2 px from the card top, visually kissing the 2 px
  outline.
- **Fix:** tag top at `y0 + 4`; name at `y0 + 48`; plate at `y0 + 62`.
- **Verification:** `final-card` and `audit-card-long` show a clear cream inset.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-07: Dex detail plate and meta clearance

- **Category:** layout / typography
- **Severity:** P2
- **Evidence:** detail meta at y216 had its glyph top at y210 while the plate
  ended at y212; the text touched the dark plate.
- **Fix:** plate reduced to 104 x 100 at y108..208; sprite 3x at y160; details
  at y216, 236, 256, 276; CLOSE at 292.
- **Verification:** `audit-dex-detail` shows the full 3-line lore and clean
  meta/plate clearance.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-08: Dex page 2 subtitle truncated

- **Category:** content / layout
- **Severity:** P2
- **Evidence:** old page 2 subtitle was `PAGE 2/2 - ARROW FOR NEXT BIOM..`.
- **Fix:** copy changed to `PAGE 2/2 - NEXT BIOME`.
- **Verification:** `audit-dex-page2` fits.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-09: Locked biome hint truncation and action

- **Category:** content / interaction
- **Severity:** P2
- **Evidence:** `audit-biomes-locked` showed `Compass unlocks trail hin..` and
  the action said "Tap again to set active" for a locked row.
- **Fix:** shorter generic hint; `BiomesScreen.actionAt` returns
  "Tap for trail hint" for locked rows.
- **Verification:** new `audit-biomes-locked` shows the full hint and correct
  action.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-10: Settings reset action said toggle

- **Category:** content / interaction
- **Severity:** P2
- **Evidence:** reset row footer said "Tap again to toggle".
- **Fix:** `SettingsScreen.actionAt` returns "Tap again to reset" for the reset
  row and "Tap again to read" for the disclaimer.
- **Verification:** new `audit-settings-reset` shows the reset action.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-11: Empty forest message overflow

- **Category:** content / layout
- **Severity:** P2
- **Evidence:** `audit-empty-forest` showed "Find your first mushroom" wider
  than its 214 px panel.
- **Fix:** panel 200 px wide, copy "Find a mushroom".
- **Verification:** new `audit-empty-forest`.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-12: Final Settings screenshot selected the wrong row

- **Category:** capture state / documentation
- **Severity:** P3
- **Evidence:** `final-settings` showed Low animation selected instead of the
  first row.
- **Fix:** preview-only state hook selects row 0 for the final capture; the
  product default is already 0.
- **Verification:** new `final-settings` shows Vibration selected.
- **Status:** `FIXED_AND_VERIFIED`.

### RA-13: Full decoration density

- **Category:** composition / garden layout
- **Severity:** P2
- **Evidence:** `audit-forest-full-decor` with all 20 items remains busy.
- **Fix:** deterministic collision shift moves pieces away from the two hero
  mushrooms and from each other; the heroes stay readable.
- **Verification:** new `audit-forest-full-decor` shows both heroes clear.
- **Status:** `FIXED_AND_VERIFIED` for hero separation. The completionist state
  is intentionally dense; a curated slot system would be a design decision, not
  a defect.

### RA-14: PixS body size 12 px

- **Category:** typography / platform
- **Severity:** P3
- **Observed fact:** `PixS` renders a 12 px glyph height; the shared web default
  for dense UI is 14 px.
- **Decision:** accepted platform exception. This is a 390 x 390 watch, not a
  web page. Primary titles are 20 px, selected rows 16 px, and the 12 px tier is
  used for dense secondary copy. Physical sunlight readability remains a
  device-pass item.
- **Status:** `ACCEPTED_PLATFORM_EXCEPTION`.

### RA-15: Touch targets below 44 px

- **Category:** interaction / platform
- **Severity:** P3
- **Observed fact:** visual back 30 px, menu close 32 px, numbers 40 px, quiet
  rows 28 px high. WCAG 2.2 SC 2.5.8 floor is 24 x 24 px.
- **Decision:** all primary actions meet or exceed the 24 px floor; effective
  tap zones are larger (back 64 px band, menu close 36 px, pick number zone 52 px,
  bush 100 x 114 px, dock FIND 94 x 44 px). Physical watch buttons cover every
  essential action. iOS 44 pt / Android 48 dp do not map directly to a 390 px
  Garmin canvas.
- **Status:** `ACCEPTED_PLATFORM_EXCEPTION`; physical tap test pending.

## 4. Repairs completed

- `source/ui/UIKit.mc`: hard pixel `shape`, `frame`, `pixelEllipse`; card tag,
  plate, details, chip, button positions; chip and card font sizes.
- `source/ui/PixelList.mc`: two-line footer, status/price font routing, quiet
  row width, selected-name cap, actionAt, flash timer, haptics.
- `source/ui/DexView.mc`: dark inner tiles, 246 x 294 detail card, dark plate,
  full lore, variant tag, page 2 copy.
- `source/ui/GameView.mc`: pixel HUD, EP fill, onboarding panel, pick layout,
  empty state, encounter refund, haptics.
- `source/ui/Screens.mc`: gear/decor descriptions, blessing row, biome icons and
  per-row hints, settings count/streak/action.
- `source/render/BushRuns.mc`, `BushRenderer.mc`: generated pixel bushes.
- `source/render/SceneRenderer.mc`, `DecorRenderer.mc`: pixel ellipses and hard
  island/path shapes; decoration collision shift; stronger night palette.
- `source/logic/GameEngine.mc`, `ExpeditionEngine.mc`, `CollectionService.mc`:
  save result, ticket refund, Compass gating, EP cap, variant type, blessing.
- `source/data/TextData.mc`: onboarding copy, shorter disclaimer, dead text
  removal.
- `test/GameTests.mc`: 22 tests including EP cap, Compass gating, variant type.
- `tools/gen-bushes.py`, `tools/audit-capture.ps1`, `tools/CapWin.ps1`,
  `tools/capture.ps1`: generation and monitor 2 capture.

## 5. Verification

| Check | Result | Evidence |
|---|---|---|
| fr165 build | PASS, 0 warnings | build output |
| fr165m build | PASS, 0 warnings | build output |
| Unit tests | 22/22 PASS | `build.ps1 -Test` |
| `.prg` size | 309,100 bytes | `bin/MushroomTales-fr165.prg` |
| Signed `.iq` | 179,396 bytes | `bin/MushroomTales-v1.0.0.iq` |
| Final screenshots | 10 | `docs/screens/` |
| Audit screenshots | 12 | `docs/audit/` |
| Monitor 2 | moved at launch | `X=-1260 Y=266` |
| Smooth primitive scan | 0 runtime calls | source scan |
| Contrast (BG) | CREAM 13.99, MUTED 8.12, LOCKED 4.96, CORAL 5.00, GOLD 10.06, AQUA 8.89 | computed |
| Tag contrast | OUTLINE on CORAL 5.77, CREAM on VIOLET 4.82 | computed |
| Safe circle | `Safe.fits` tests pass | `layoutFitsRoundScreen` |
| Physical watch | not measured | blocked |

## 6. Limitations

- Physical FR165, real AMOLED brightness, battery, peak memory, and haptic feel
  are not measured.
- Screenshot evidence is visual-only for pixel fonts and native canvas; there
  is no DOM or accessibility tree to inspect.
- The full-decor completionist garden is dense by design; a curated slot system
  would be a product decision.
- PixS 12 px and sub-44 px visual targets are documented wearable exceptions,
  not web conformance claims.
- Store listing, cover art, and final physical screenshots remain to do.

## 7. Next actions

1. Physical FR165 pass: touch, all five buttons, sunlight, battery, memory.
2. Store assets and listing.
3. No open UI/UX repair item remains from this re-audit.

**Final verdict:** `PASS_WITH_PLATFORM_EXCEPTIONS` for the simulator build.
Physical-device validation remains `UNABLE_TO_VERIFY`.

# MUSHROOM TALES: Final Report

**Version:** 1.1.0
**Devices:** 60 round profiles, 218 x 218 to 466 x 466
**Status:** Feature complete, builds clean, 22/22 tests pass, simulator verified,
physical device pass pending
**Palette:** Night Forest
**Re-audit:** `docs/UI-UX-REAUDIT.md`, PASS_WITH_PLATFORM_EXCEPTIONS
**Multi-device:** `docs/MULTI-DEVICE.md`
**Package:** `bin/MushroomTales-v1.1.0-60devices.iq`, 6,753,267 bytes, signed

## 1. What was built

A complete Connect IQ `watch-app` with the minimal Watch-First loop:

- **Forest:** dark forest diorama, bright moss island, two discovered mushrooms,
  auto-placed decorations, ticket/coin HUD, EP trail bar, DEX / FIND / MENU dock.
- **Encounter:** Quick Find and Pick 1 of 3, with an 8% Rare modifier.
- **Field Note:** cream specimen card with generated sprite, rarity, habitat,
  lore, reward and OK/confirm actions.
- **MycoDex:** 3 x 2 grid, two pages per biome, 12 slots, locked/hidden/unknown
  states, specimen overlay.
- **Gear & Decor:** 4 passive gear items and 20 auto-placed decorations.
- **Biomes:** five trails with lock/open/active state and EP progress.
- **Settings:** haptics, low animation, night mode, reset and disclaimer.
- **Overlays:** three-row menu and specimen detail.

| Content | Count |
|---|---:|
| Biomes | 5 |
| Species | 60 (50 launch, 10 hidden) |
| Species per biome | 12 (10 launch + 2 hidden) |
| Rarity tiers | 5 |
| Encounter types | 2 plus Rare modifier |
| Equipment | 4 |
| Decorations | 20 |
| Top-level surfaces | 7 |
| Overlays | 2 |
| Onboarding cards | 3 |
| Unit tests | 22 |

## 2. Night Forest redesign

The old light 18-screen UI was replaced with the dark seven-surface model.

- Palette: `BG #172722`, `PANEL #1E3329`, `CREAM #FCF4C5`, `CORAL #FA5D52`,
  `GOLD #FFC83D`, `AQUA #50D8C8`, `VIOLET #A6439E`, `OUTLINE #0B1A12`.
- The Forest garden is the only busy scene: pond, lantern stump, stone arch,
  path, bushes, ground cover, two hero mushrooms and owned decorations.
- Lists show five rows at once. The selected row is the only coral surface;
  quiet rows keep a 1 px separator, icon accent and status value.
- Cards and medallions use a dark specimen plate so cream mushrooms do not
  disappear into a cream background.
- Buttons use a 2 px cream focus ring; no gradients, glass or soft shadows.
- `Safe.fits` checks every fixed layout against the 390 px circle.

## 3. Generated sprite pipeline

The mushroom art is **generated**, not sliced from runtime PNGs.

1. `tools/gen-sprites.py` reads the 60 reference 128x128 masters.
2. Each master is sampled to 32x32 with nearest-neighbour.
3. Opaque pixels snap to one shared 64-colour palette.
4. The silhouette is centred and its content bottom normalised to row 30.
5. Horizontal runs are encoded as printable strings (`x, y, width-1, colour-1`,
   each +48) in `source/data/SpriteRuns.mc`.
6. `SpriteFactory` decodes a species once into a byte array and draws rectangles
   at integer scale: 2x for garden and Dex tiles, 3x for encounters/onboarding,
   4x for the Field Note and specimen detail.
7. `tools/gen-bushes.py` generates three 32x32 bush motifs for Pick 1 of 3;
   `BushRenderer` draws them at 3x with a stepped shadow and timed sparkle.
7. Variants get a violet or gold sparkle; the sprite is never recoloured.

Result: 60 mushroom sprites, **15,129 runs**, **64 colours**, 64,523 bytes of
source, plus three bush motifs in `BushRuns.mc` (2,376 bytes). No
per-species bitmap resources, no `drawScaledBitmap`, no runtime sheet slicing.
The `.prg` ranges from 310,940 bytes (240 px) to 323,980 bytes (416 px),
depending on the device resource set.

## 4. Economy and save

- Coins are the only currency. Gear and decorations are the only sinks.
- EP: 1 per 40 steps or 1 per 50 m (larger), plus 2 per moderate and 4 per
  vigorous active minute. Soft cap 800/day, then 25 percent.
- Run history gives bonus tickets, pity and Coins; never EP.
- Trail milestones: 100/250/400/600 EP, one ticket each; 600 also gives 80 Coins.
- Encounter rewards: 8/12/20/35/60 Coins by rarity; duplicate bonus
  5/10/18/30/50; correct Pick +10; rare +10.
- Save v2: checksum, full backup, v1 fingerprint verification, then
  `coins + spore * 10`; XP, levels, quests, achievements, lab and placed slots
  are dropped; species, variants, gear, decor, EP and tickets are kept.

## 5. Build and package

```
60 device profiles                 -> BUILD SUCCESSFUL, 0 warnings, 0 errors
monkeyc -f monkey.jungle --unit-test -> 22 passed, 0 failed, 0 errors (fr165, fr255)

bin/MushroomTales-v1.1.0-60devices.iq  6,753,267 bytes (signed)
```

Package command: `.\tools\package.ps1`. The signing key is
`%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der`.

## 6. Tests

`test/GameTests.mc` covers:

- EP step, distance, active-minute and soft-cap math.
- Stable EP totals and negative deltas.
- Deterministic RNG.
- Save checksum detection, missing-key migration and v1 currency migration.
- Every generated sprite string: 60 sprites, 64 colours, valid runs inside 32x32.
- Round-screen layout for HUD, island, dock, menu, card, onboarding, encounter,
  Dex grid, detail overlay and list rows.
- Species tables, rarity counts and rarity weights.
- Encounter types are exactly Quick Find and Pick 1 of 3.
- Biome unlock thresholds, hidden species after launch completion, magnifier
  rare weight, content counts and minimal save defaults.
- Trail EP cap at 600, Compass-gated per-trail hints and variant type retention.

## 7. Screenshots

All ten are 535 x 770 simulator captures of the full watch (fr165).

| File | State |
|---|---|
| `docs/screens/final-forest-fr165.png` | Forest garden, HUD and dock |
| `docs/screens/final-dex-fr165.png` | MycoDex page 1, selected specimen |
| `docs/screens/final-gear-fr165.png` | Gear & Decor, selected Lantern |
| `docs/screens/final-biomes-fr165.png` | Five biome trails |
| `docs/screens/final-settings-fr165.png` | Five settings rows |
| `docs/screens/final-encounter-quick-fr165.png` | Quick Find |
| `docs/screens/final-encounter-pick-fr165.png` | Pick 1 of 3 |
| `docs/screens/final-card-fr165.png` | NEW SPECIES Field Note |
| `docs/screens/final-onboarding-fr165.png` | Onboarding card 1 of 3 |
| `docs/screens/final-menu-fr165.png` | Menu overlay |

Capture command: `.\tools\capture.ps1`. It rebuilds a preview PRG, runs on
monitor 2, and restores `Preview.ON = false`.

## 8. Palette and accessibility

- `CREAM` 13.99:1, `MUTED` 8.12:1, `LOCKED` 4.96:1, `CORAL` 5.00:1,
  `GOLD` 10.06:1, `AQUA` 8.89:1 against `BG`.
- `VIOLET` is 2.90:1 and is used only as a rare badge/sparkle with cream text.
- Selected focus is a 2 px cream ring, not color alone.
- Status values include words: `ON`, `OFF`, `OPEN`, `LOCK`, `OWNED`, `PLACED`.
- Haptics, low animation and night mode are user-controlled.
- Palette exports: `docs/palette/master_palette.gpl`, `.hex`,
  `palette_swatches.png`.

## 9. Files changed

- `source/render/Palette.mc` : Night Forest tokens.
- `source/ui/UIKit.mc`, `PixelList.mc`, `GameView.mc`, `DexView.mc`,
  `Screens.mc` : dark seven-surface UI.
- `source/render/SceneRenderer.mc`, `DecorRenderer.mc`, `SpriteFactory.mc` :
  diorama and generated run renderer.
- `source/data/SpriteRuns.mc` : generated 60-sprite run data.
- `source/logic/GameEngine.mc`, `EncounterEngine.mc`, `ExpeditionEngine.mc`,
  `CollectionService.mc`, `EconomyService.mc` : minimal model.
- `source/platform/SaveManager.mc` : v2 save and v1 migration.
- `test/GameTests.mc` : 22 tests.
- `tools/gen-sprites.py`, `gen-bushes.py`, `make-icon.py`, `make-palette.py`,
  `package.ps1`, `audit-capture.ps1`.
- `README.md`, `GAMEPLAY.md`, `docs/STYLE-BIBLE.md`, `GAME-README.md`,
  `PROJECT-BRIEF.md`, `CONTENT-BIBLE.md`, `RELEASE-CHECKLIST.md`,
  `FINAL-REPORT.md`, `UI-UX-AUDIT.md`, `docs/palette/`, `docs/screens/`,
  `docs/audit/`.

## 10. UI/UX remediation pass

The UI/UX audit findings were fixed before this package:

- Onboarding step 3 title/body now fit in a 290 x 104 panel with three 18 px lines.
- Dex detail uses the 246 x 294 cream card, a dark 128 px plate and a CLOSE button
  below the lore.
- Lists render the selected row description in the footer plus the two-tap action,
  so gear effects, biome progress and unlock hints are visible.
- The EP bar now fills to the 600 EP trail and clips its label between outline-on-aqua
  and cream-on-dark. Display and stored trail EP cap at 600.
- Pick 1 of 3 no longer marks the answer permanently; the glow lasts 2.5 s. The
  bushes are generated 32x32 pixel runs in `BushRuns.mc`, not vector cards.
- BACK on an unresolved encounter returns the ticket.
- The Field Compass gates the exact per-trail hints; all four gear effects work.
- The garden shifts decorations away from the two hero mushrooms; Forest Blessing
  is a repeatable 100-coin sink after all gear/decor are owned.
- Night mode uses a stronger cool palette shift. Variant type is labelled and the
  gold sparkle branch is used.
- Numeric values use PixM; the HUD coin suffix was removed. The reward chip uses
  the larger font. Settings shows total dex and streak.
- Every panel, button, chip and card uses `UIKit.shape`/`frame` pixel chamfers;
  every garden ellipse uses `UIKit.pixelEllipse`. No anti-aliased rounded
  primitives remain in shipped source.
- 22 unit tests pass.

## 11. Remaining limits

- Physical FR165 validation, outdoor readability, battery and peak memory are
  still unmeasured.
- Store listing, cover/hero art and final screenshots for the store are pending.
- English UI only in v1.0.
- The launcher icon is a generated pixel mark, not a final brand identity.

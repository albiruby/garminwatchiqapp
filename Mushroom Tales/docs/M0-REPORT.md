> Historical M0 report. The color system was later replaced by Vibrant Meadow.
> See `docs/STYLE-BIBLE.md` for the final palette.

# MUSHROOM TALES - M0 Report

**Status:** Scaffold, simulator run, unit tests, and screenshots complete.
Real-device validation and memory profiling are still pending.

## 1. Project identity

| Item | Value |
|---|---|
| App ID | `d5d4dc5a217147d2af78b43c3101bcfa` |
| Version | 0.1.0 |
| App type | `watch-app` |
| Entry | `MushroomTalesApp` |
| Products | `fr165`, `fr165m` |
| minApiLevel | 4.2.0 |
| Permission | `UserProfile` (activity-history spike; model C) |
| Language | `eng` |
| Launcher icon | 54 × 54, generated with the Mushroom Tales palette |

## 2. Verified SDK facts (device definitions)

| Item | fr165 | fr165m |
|---|---|---|
| Screen | 390 × 390 round, AMOLED, 16 bpp | same |
| API level | 5.2 (Connect IQ 5.2.0) | same |
| watch-app memory | 786,432 bytes (768 KB) | same |
| App storage | 10,485,760 bytes (10 MB) | same |
| Graphics pool | 2,097,152 bytes (2 MB) | same |
| Max PRG filespace | 67,108,864 bytes (64 MB) | same |
| Watchdog | 240,000 | same |
| Launcher icon | 54 × 54 | same |
| Extra | - | `audioContentProvider`, yuv/jpg image formats |

Both devices share the same 390 px canvas. No per-resolution font sets and no `Scale` wrapper are needed yet.

## 3. Files created

| Path | Purpose |
|---|---|
| `manifest.xml` | App definition, 2 devices, UserProfile permission |
| `monkey.jungle` | `source;test` source path |
| `resources/strings/strings.xml` | `AppName = Mushroom Tales` |
| `resources/drawables/drawables.xml` | Launcher icon reference |
| `resources/drawables/launcher_icon.png` | Generated 54 × 54 pixel mushroom |
| `resources/fonts/*` | Pixelify Sans `PixS/PixM/PixL` (20/26/34 px, no AA) |
| `fonts/src/PixelifySans.ttf`, `fonts/src/OFL.txt` | Font source + license |
| `fonts/README.md` | Attribution and regeneration instructions |
| `source/App.mc` | `AppBase`, initial view |
| `source/Delegate.mc` | Touch + 5-button input mapping |
| `source/FontProbeView.mc` | Font, safe-area, activity-data, and input probe |
| `source/platform/ActivitySpike.mc` | Guarded reads of `ActivityMonitor` and `UserProfile` |
| `source/logic/EpMath.mc` | Pure EP math (delta, max, cap, active minutes) |
| `source/render/Palette.mc` | **MUSHROOM TALES original color system** |
| `test/SmokeTests.mc` | 5 `(:test)` functions |
| `tools/make-fonts.py` | Font bake pipeline (SCREENS empty for 390 only) |
| `tools/make-icon.py` | Launcher icon generator, new palette |
| `tools/build.ps1` | Build / run / test driver |
| `tools/capture.ps1`, `tools/CapWin.ps1` | Simulator screenshot capture |
| `docs/CONTENT-BIBLE.md` | 60 species, 10 recipes, quests, achievements, economy, copy, palette |
| `docs/screens/final-forest-fr165.png` | v1.0 Night Forest screenshot, fr165 |
| `docs/screens/final-forest-fr165.png` | v1.0 Night Forest screenshot (fr165 capture) |
| `docs/M0-REPORT.md` | This report |

## 4. Color system - original, not FISH TANK

Per project decision, Mushroom Tales does **not** reuse FISH TANK's navy / cyan / gold.
`source/render/Palette.mc` defines `MushroomPalette`:

| Token | Hex | Role |
|---|---|---|
| `VOID` | `#0B0910` | near-black plum background |
| `DEEP` | `#180F1B` | deep aubergine lower background |
| `PANEL` | `#1D1424` | panel fill |
| `PANEL_HI` | `#2E2036` | selected panel |
| `BORDER` | `#4B3557` | muted plum border |
| `TEXT` | `#F3E9F5` | warm off-white |
| `DIM` | `#9C8AA6` | mauve grey |
| `GLOW` | `#B6F45C` | chartreuse bioluminescence, primary accent |
| `GLOW_SOFT` | `#7CFFB2` | mint bioluminescence |
| `EMBER` | `#FFB347` | amber lantern, warm highlight |
| `VIOLET` | `#D9A3FF` | violet glow |
| `DANGER` | `#FF6B7A` / `GOOD` | `#8CE99A` |

Rarity: `#A89F91`, `#8CE99A`, `#8C9EFF`, `#D9A3FF`, `#FFB347`.
Five biome palettes are derived from this identity in `docs/CONTENT-BIBLE.md` section 4.1.
The probe view, launcher icon, and content bible all use this palette.

## 5. Build results

```
python -I tools/make-icon.py ...        -> OK
.\tools\build.ps1                       -> OK
  fr165    BUILD SUCCESSFUL, 0 warnings
  fr165m   BUILD SUCCESSFUL, 0 warnings
monkeyc --unit-test ...                 -> BUILD SUCCESSFUL
monkeydo ... /t                         -> PASSED 5/5
```

Artifacts:

```
bin\MushroomTales-fr165.prg    114,316 bytes
bin\MushroomTales-fr165m.prg   114,316 bytes
bin\MushroomTales-test.prg     117,612 bytes
```

Type-check warnings from the first compile were removed by typing `ActivitySpike.read() as Dictionary` and the probe view fields.

The first unit-test run found one wrong expectation: `applyCap(40, 770)` returns `32`
(30 full + 25% of the remaining 10), not `30`. The test was corrected and all 5 pass.

## 6. Simulator results

Both devices launched successfully via `monkeydo`. Screenshots were captured.

### 6.1 Visual

- `PixS` 20px, `PixM` 26px, `PixL` 34px render sharply with Pixelify Sans, no blur.
- Title pill, three font samples, and five info lines fit inside the 390 round glass.
- The original footer string was clipped at the round edge; shortened to
  `TAP START UP DOWN BACK` and now fits.
- New plum / chartreuse / violet / amber palette is clearly distinct from FISH TANK.

### 6.2 Input

A captured frame showed `UserProfile yes  DOWN`, confirming the DOWN button reached
`FontProbeView` and updated the `Last` field. Tap, START, UP, long-press UP, swipe, and
BACK are wired through `MushroomTalesDelegate`; BACK returns `false` to exit cleanly.

### 6.3 Activity data (from the probe screen)

| Field | Value | Interpretation |
|---|---|---|
| Screen | `390x390` | device profile correct |
| Steps | `0` | simulator has no simulated steps |
| Dist | `0` | `ActivityMonitor.distance` in cm, not null |
| Mod | `0` | `activeMinutesDay.moderate` exists, currently zero |
| Vig | `0` | `activeMinutesDay.vigorous` exists, currently zero |
| History | `7` | `ActivityMonitor.getHistory()` returns 7 days |
| Runs | `9` | `getUserActivityHistory()` returns 9 sampled entries |
| UserProfile | `yes` | API + permission available on fr165 |
| Last | `BOOT` / `DOWN` | input state |

**Conclusion:** `getUserActivityHistory()` is available and returns entries;
`activeMinutesDay.moderate/vigorous` are real fields, not null. Model C is viable:
EP from `ActivityMonitor`, run history for bonus tickets / pity / Spore Dust.
`UserProfile` permission should be kept.

Caveat: `Runs 9` counts all activity entries in the simulator's history, not only
`Activity.SPORT_RUNNING`. Real-device filtering still needs verification. Zero steps /
distance / active minutes in the simulator are expected without injected activity;
they do not indicate a missing API.

## 7. Deferred / still pending

- [ ] Measure peak memory with simulator File > View Memory (manual, not automated).
- [ ] Inject simulated steps / distance / run in the simulator and confirm delta EP values.
- [ ] Verify `getUserActivityHistory()` returns only running activities after filtering.
- [ ] Real FR165 device: touch, buttons, font readability, battery, memory.
- [ ] Store screenshots and assets (later milestone).
- [ ] Confirm 50 `P0` + 10 `P1` at G2.
- [ ] Confirm English UI, EN + ID store listing.
- [ ] Check `Mushroom Tales` name/trademark before store assets.
- [ ] Tune pity 8 / 25 / 50 after balance simulation.

## 8. Decisions after M0

1. **Model C confirmed**: keep `ActivityMonitor` as EP source, run history as bonus.
2. **Keep `UserProfile`** permission.
3. **Color system locked**: `MushroomPalette`, not FISH TANK.
4. **Proceed to M1**: engine, save with checksum/backup, reward ledger, EP adapter, tests.

## 9. Rebuild commands

```powershell
.\tools\build.ps1                 # compile only
.\tools\build.ps1 -Run            # run in simulator
.\tools\build.ps1 -Test           # run 5 unit tests
.\tools\capture.ps1               # screenshot fr165
.\tools\capture.ps1 -Device fr165m
python -I tools/make-fonts.py     # regenerate font atlas
python -I tools/make-icon.py resources/drawables/launcher_icon.png
```

Signing key: `%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der` - keep it backed up;
every update must use the same key.

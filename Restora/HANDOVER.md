# RESTORA — Handover

Context for continuing RESTORA in a new session, for example Claude Code running locally in `D:\Garmin\Restora`.

## Product

RESTORA is a Garmin Connect IQ **watch app** for 5-button round AMOLED watches: **Forerunner 165 / 165 Music** (the base, 390×390), Forerunner 265 / 965 / 970 / 570, epix Pro (Gen 2) and fēnix 8 AMOLED (416×416 and 454×454), API 5.x. It is an offline-first guided recovery companion. Tagline: *Breathe. Move. Restore.*

It has fourteen modules: BREATHE, MIND, CIRCULATE (lymphatic-support movement and leg elevation), MOBILITY, SLEEP, RECOVER, WARM UP, PREHAB, TRAVEL, RUNNING DRILLS, CORE, DESK BREAK, HIP OPENER and MORNING WAKE-UP. The app is in English and Bahasa Indonesia (follows the watch language).

It is **not** a medical app:
- no detox or lymphatic-drainage claims,
- no made-up health scores,
- missing data is shown as `--`, never estimated,
- every metric is labelled `Garmin` (measured) or `RESTORA calc` (derived).

The user writes in Indonesian; reply in Indonesian.

## Repo and branch

- GitHub: `albiruby/garminwatchiqapp`, folder `Restora/`. The December 2026 work is on branch `restora/natural-figure-and-polish` (on top of `main`).
- Clone into the local folder:
  `git clone -b restora/natural-figure-and-polish https://github.com/albiruby/garminwatchiqapp.git D:\Garmin\garminwatchiqapp`

## Status

| Area | State |
|---|---|
| Calculation Engine (`source/Calculation/`) | done; unit tests written |
| Session Engine (`source/Engine/SessionEngine.mc`) | done; state machine driven by real time (`System.getTimer` deltas); unit tests written |
| Content: 80 exercises (incl. custom breathing and Breath Coach), 57 sessions, 3–7 per module (`source/Content/`) | done |
| Breathing library (December 2026): 24 more breathing exercises and 54 sessions in five purpose groups (Calm & De-stress, Breathe for Sleep, Focus & Energy, Run & Recovery, Work Breaks), 10–11 each, in `SessionLibrary.groupIds`. Breathe lists all groups above its classic sessions; Mind, Sleep, Morning Wake-Up, Recover and Desk Break show the group that fits. Session detail shows the purpose line above the step table for sessions of 1–3 steps. Holds stay at 7 s or less and no cycle is shorter than 5 s (`testBreathingGroups`) | written, l10n width checks pass; **not compiled**, check the group menus and the detail purpose lines in the simulator |
| Screen check on every watch (December 2026): `tools/screens/render_screens.py` draws the main screens at 390, 416 and 454 px (all 12 devices) in English and Indonesian with the real fonts and flags cut text, text at the bezel, overlaps and text touching the progress ring; `compare.py` makes before/after pictures. Fixes from it: the phase label under the figure drops spaces, then the rep count, to stay inside the ring (`Hud.ringLabel`); workout move names try the short name and two small lines (`Theme.wrapWidths`) before cutting (title cuts 876 → 7, rest-screen preview 1005 → 63 of 1846 at 390 px); pills grow to fit their label; shorter phase words ("EASE DOWN", TURUNKAN, GESER LUAR, KAKI MUNDUR/MASUK, PUTAR DALAM/LUAR) | own renders only, **not compiled**; check the HUD screens in the simulator on fr165, fr265 and fenix8 47 mm |
| Personal features (`source/Personal/`, December 2026): Today's pick (Body Battery, stress, recovery time, last run), Breath Coach (heart-rate paced breathing), sore-spot map, two custom routines set in Garmin Connect settings, streaks/badges/weekly summary, glance, adaptive sessions (Settings → Adaptive). New permissions SensorHistory and UserProfile. `tools/personal/gen_personal.py` regenerates `MuscleIndex.mc`, `RoutineCatalog.mc` and the routine settings (keep `routine_catalog.txt` append-only) | written, 14 unit tests in `PersonalTests.mc`; **not compiled**, needs a real watch for sensor history, Breath Coach and the glance |
| UI: sport-tech style (Oswald, green accent, central ring HUD, RESTORA logo) | done; checked in the simulator (Home, module lists, session detail, breathing and Calf Stretch HUD) |
| Motion: 49 animated exercise figures, natural shaded figure by default (X-ray style in Settings) | done; all poses pass `motion_model.py` validation |
| Sensors: HR and HRV (RMSSD from Garmin beat intervals), optional; the sensor is switched on before the first read and off at the end | done; unit tests; **not yet verified on a real sensor** |
| Garmin Connect: each session is recorded as a Training activity (`ActivityRecording`, sub-sport per module, a lap per exercise, saved or discarded with the session); Settings → Garmin Connect | done; **needs a real watch** to confirm the activity appears in Garmin Connect |
| Haptics: one cue exactly at every breathing phase change (separate timer at the phase edge), optional tones (Settings → Sound cues) | done; **feel on a real watch** |
| First launch: intro + health note accepted with START (`OnboardingView`), again from Settings → About & safety | done |
| Languages: English + Bahasa Indonesia. UI strings in `resources*/strings/strings.xml`; content translations through `ContentText` (generated by `tools/l10n/l10n.py`, which also checks every Indonesian text fits) | done |
| Devices: fr165, fr165m, fr265, fr965, fr970, fr570 42/47 mm, epix Pro 42/47/51 mm, fēnix 8 43/47 mm AMOLED. Fonts scaled per screen size (`resources-round-416x416`, `-454x454`), launcher icons per device (`resources-icon60/65`) | done; **compile for every device** and check the fr970 / fr570 icon size warning |
| History: weekly dashboard, last 20 sessions, detail page | done |
| Store material (`docs/store/`: listing, privacy, release notes, screenshots), version 1.0.0 | done |
| Build | compiled for fr165 and fr165m before the December 2026 changes (42/42 tests then). Everything from December 2026 is **not compiled yet**: rebuild for every device and run the 61 unit tests |
| Physical FR165 test, battery measurement | **not done** |

Animated: calf_stretch, cat_cow, ankle_pumps, heel_raises, knee_bends (heel slides), childs_pose, legs_wall, legs_chair, seated_march, walk_cool, hamstring, quad_stretch, hip_flexor, knee_chest, hip_mobility (figure four), transition, relax (savasana), supine_elev. Breathing exercises use the breathing ring instead of a figure. Every movement exercise is animated. neck_side and shoulder_rolls use the front-view bust (`view: 1`, outlines in `BUST_*`). Engine: optional rest between exercises (Settings → Rest). Custom breathing pattern in Settings → Custom. Running Drills, Core, Desk Break and Hip Opener moves are side views, except side_plank (front view rolled onto its side with `F_ROLL` about `:pivot`) and chin_tuck and wrist_stretch (upper-body close-ups with `:parts` and `:clip`).

Build notes: `monkey.jungle` pins `base.sourcePath`/`resourcePath`, because the repo also holds other watch projects under `projects/`. Python 3.12 + Pillow is installed for the generators. `developer_key.der` is a local test key; use your permanent key for store uploads.

## Next steps (in order)

1. Build for every device in the manifest and run the unit tests (see `/mnt` guide `panduan-build-dan-uji-restora.md` or the commands below). Fix any compile error first.
2. Sideload `bin\restora.prg` to a physical watch (copy to `GARMIN\APPS`), then check: the phase-edge vibration and tones, the activity appearing in Garmin Connect, HR before/after, readability on AMOLED, buttons and battery during a 20-minute session. For the personal features also check: Today's pick readings (Body Battery, stress, last run), Breath Coach pace changes with real heart rate, the glance in the widget loop, the routine settings in the Garmin Connect app, and that the update asks for the new permissions.
3. Set the simulator (and watch) to Bahasa Indonesia and walk through Home, a module, a session and History.
4. Go through every session in the simulator once (all 41), using the QA checklist in `docs/DESIGN_SYSTEM.md`.
5. Retake `01-home`, `02-module`, `03-detail`, `04-breathing` and `05-summary` in the simulator (the summary now says "Saved to Garmin Connect"). `07`, `08`, `09`, `11`, `12` are rendered from the motion model (`docs/store/screenshots`); replace them with simulator captures if the watch drawing differs. Then run `python tools/store/make_store_images.py`.
6. Store listing: screenshots, description, and the permanent signing key.

```powershell
# repeat -d for fr265, fr965, fr970, fr57047mm, epix2pro47mm, fenix847mm ...
monkeyc -f monkey.jungle -d fr165 -o bin\restora-test.prg -y developer_key.der --unit-test
monkeydo bin\restora-test.prg fr165 /t
monkeyc -f monkey.jungle -d fr165 -o bin\restora.prg -y developer_key.der
monkeydo bin\restora.prg fr165
monkeyc -f monkey.jungle -e -r -o bin\RESTORA.iq -y developer_key.der
```

## Architecture (`source/`)

```
RestoraApp.mc            entry: Onboarding (first launch) or HomeMenu
Calculation/             pure metrics (Metric, MetricValidator, *Calculator, CalculationEngine facade)
Engine/                  SessionEngine (state machine + EVT_* bitmask), HapticEngine, ActivityLog (Garmin Connect FIT)
Content/                 ExerciseLibrary, SessionLibrary (English source), ContentText (GENERATED by tools/l10n)
Data/                    Models (keys, ids), HistoryRepository (Storage, 100 records), SettingsRepository
Sensors/                 optional HR before/after (off by default)
Motion/                  MotionConfig, Easing, Tween, FrameClock, MotionController,
                         BreathingPulse, CompletionAnimation
Motion/Exercise/         Skeleton (FK), PoseSampler, FigureRenderer,
                         ExercisePoseData.mc + FigureShapes.mc  <- GENERATED, do not edit by hand
UI/                      MenuKit (CustomMenu), Home/Module/Settings menus, SessionDetail,
                         SessionPlayerView (HUD), SessionSummary, History, Hud, Icons
Utils/                   Theme (palette, fonts, 390-px grid, safe circles), TimeFormatter, Tr (translations)
Tests/                   CalculationTests, SessionEngineTests, MotionTests, MotionGolden (generated)
```

## Rules to keep

- **Animation never owns time.** The Session Engine measures real time, animations only read it, and pausing freezes them. A test proves session state is the same at any frame rate.
- **Layout runs on a 390-px grid** (`Theme.px`) with safe circles: HUD r160, pages r170, menus r164 (with a mask). Nothing may press against the bezel; the user is strict about this.
- **Exercise names are at most 18 characters and cues at most 26** (`testContentFitsHud`); `testExerciseNamesFitHudWidth` checks the real pixel width.
- **Do not hand-edit the poses or shape data.** Edit `tools/motion/motion_model.py`, then run it. The script:
  - validates the biomechanics (floor contact, joint ranges, hands at the wall, body outline above the floor),
  - checks that every frame stays inside the HUD ring,
  - generates the `.mc` data, the golden test values and the previews.
- **Screens are checked on simulator screenshots** (`docs/store/screenshots/`); the old HTML mockups are reference only.
- **Fonts are generated** from `tools/fonts/Oswald-VF.ttf` (SIL OFL) by `python tools/make_fonts.py` (390, 416 and 454 px sets).
- **Text goes through `Tr`.** Add a UI string to the table in `tools/l10n/l10n.py` (English + Indonesian), run it, then use `Tr.s(Rez.Strings.X)`. New exercises and sessions need an Indonesian entry there too; the script fails if one is missing or too wide.

## Tools

| Command | Needs |
|---|---|
| `python tools\motion\motion_model.py` | Python 3 + Pillow |
| `python tools\store\make_store_images.py` (Store / marketing images from the screenshots) | Python 3 + Pillow |
| `powershell -File tools\release.ps1 -Key <key>` (tests + signed `dist\RESTORA-<ver>.iq`) | Connect IQ SDK, Java |
| `python tools\make_fonts.py` | Python 3 + Pillow |
| `python tools\l10n\l10n.py` (strings + `ContentText.mc`, width check) | Python 3 |
| `python tools\screens\render_screens.py build\screens` (every screen at 390/416/454, report.md) | Python 3, Pillow, numpy |

## Documentation

- `README.md`: overview and build steps.
- `docs/CALCULATION_ENGINE.md`: every metric formula and the null rules.
- `docs/DESIGN_SYSTEM.md`: fonts, palette, grid, safe circles, screens.
- `docs/MOTION_ENGINE.md`: motion architecture, events, prototypes, settings, completed and deferred work.
- `docs/mockups/`: UI and motion previews.

## User's design decisions

- **Visual direction**: Suunto-inspired HUD × COROS-inspired performance UI. Sport-tech, AMOLED black, green accent, condensed typography. The user's reference image: home list with icons and chevrons, a ring HUD showing "Inhale 4", and a summary with metric rows.
- **Exercise figures**: anatomical, not stickmen, and smooth.
- **Motion work order**: prototypes first, validate on the simulator, then expand to the other modules and exercises.

# RESTORA — Recovery, Mind & Movement

*Breathe. Move. Restore.*

An offline-first guided recovery companion for Garmin Connect IQ. The base target is the **Forerunner 165 / 165 Music** (API 5.x, 390×390 AMOLED); the app also runs on Forerunner 265/965/970/570, epix Pro (Gen 2) and fēnix 8 AMOLED (416 and 454 px), in English and Bahasa Indonesia.

RESTORA is a wellness app, not a medical device. It does not diagnose, treat or claim detox or lymphatic-drainage effects.

## Modules

| Module | Content (seed set) |
|---|---|
| BREATHE | Box, 4-7-8, Extended Exhale, Resonance |
| MIND | Mindful Breathing, Body Scan, Focus Reset |
| CIRCULATE | Leg Reset, Leg Relief, Desk Break (ankle pumps/circles, leg elevation, Legs Up the Wall) |
| MOBILITY | Lower Body, Spine, Neck & Shoulders |
| SLEEP | 5-Min Wind Down, Evening Restore |
| RECOVER | Post-Run Downshift, Workout Cooldown |
| WARM UP | Quick Warm Up, Mobile Warm Up, Pre-Run Warm Up (leg swings, side leg swings, high-knee march, butt kicks, reverse lunge, ankle bounces) |
| PREHAB | Foot & Ankle Strength, Hip & Glute Strength, Runner Prehab (glute bridge, bird dog, slow calf raises, single-leg balance, wall sit) |
| TRAVEL | In-Seat Reset, Long Trip Routine, After the Trip (seated heel-toe, seated knee hug, plus Circulate and Mobility moves) |

Module ids (`Models.CAT_*`) are stored in every history record, so new modules are appended (6 Warm Up, 7 Prehab, 8 Travel, 9 Running Drills, 10 Core, 11 Desk Break, 12 Hip Opener, 13 Morning Wake-Up) and existing ids never change. Home lists the modules in id order.

## Personal features

- **Today's pick** (`SmartPick`): a rule table over the time of day, Body Battery and stress (`SensorHistory`, API 3.3), recovery time (`ActivityMonitor.Info.timeToRecovery`) and the last run (`UserProfile.getUserActivityHistory`). Each reading is optional; the screen shows `--` and the rules fall back to the clock. A session already done today is swapped for its alternate.
- **Breath Coach** (`hr_paced`, `BreathPacer`): starts at 4-5, takes a 20 s heart-rate baseline, and at the end of a breath moves to a slower, longer-exhale pace when heart rate settles (2 bpm below baseline) or back when it climbs (3 bpm above). Without heart rate it stays at 4-5.
- **Sore-spot map** (`SoreMap`): nine areas, shown on the exercise figure in its natural style with the chosen area in the target-muscle red (`FigureRenderer.drawBodyMap`, mirrored by `body_map()` in the motion model; back, glutes, hamstrings and calves show the figure from behind); each session is a slow-breathing minute plus up to four gentle moves whose figure targets that area (`MuscleIndex`, generated from the motion model).
- **Custom routines** (`Routines`): two routines in the Garmin Connect app settings, each a name, up to five moves and the seconds per move.
- **Progress** (`Progress`, `ProgressStore`): streak (days in a row with a saved session, not reset until a full day is missed), 12 badges counting completed sessions, and this week vs last week.
- **Glance** (`GlanceView`): today's pick and the streak, using glance-scoped code and strings only.
- **Adaptive** (`Adapt`, Settings → Adaptive): moves skipped at least 3 times and twice as often as finished are left out of library sessions except every third day; holds, sides and repetitions grow 10 % after 6 completed sessions in 14 days and 20 % after 10. Routines are never changed.

## Architecture

```
source/
  RestoraApp.mc        app entry
  UI/                  Custom-drawn menus, session detail, session HUD, summary, history, settings, icons
  Engine/              SessionEngine (state machine), HapticEngine
  Content/             ExerciseLibrary, SessionLibrary
  Data/                Models, HistoryRepository (Storage, 100 records), SettingsRepository (Properties)
  Sensors/             SensorManager, HeartRateProvider, SensorAvailability (all optional)
  Calculation/         Calculation Engine (pure, unit-tested) — see docs/CALCULATION_ENGINE.md
  Motion/              Motion & Animation Engine: frame clock, easing, tweens, breathing pulse,
                       procedural exercise figures (Exercise/) — see docs/MOTION_ENGINE.md
  Utils/               TimeFormatter, Theme (palette, Roboto Condensed fonts, layout helpers)
  Tests/               (:test) unit tests
```

- **Session Engine.** One state machine runs every exercise type: breathing phases, holds, repetitions, alternating left/right, rest and transitions. The states are IDLE → COUNTDOWN → RUNNING ⇄ PAUSED → (AWAITING_NEXT) → COMPLETED / CANCELLED. Elapsed time comes from `System.getTimer()` deltas, not from counting ticks.
- **Calculation Engine.** Derives metrics from session data. Each value is labelled *Garmin* (measured) or *RESTORA calc* (derived). Missing data shows as `--` and is never estimated.
- **Haptics.** Forerunner devices have a single vibration strength, so cues differ by count and spacing: 1 pulse for a phase, 2 for the next exercise, a long pulse for a side change, 3 for complete.

## Controls (in a session)

START pauses or resumes (in manual mode it moves to the next exercise). DOWN skips the exercise. BACK asks for confirmation, then ends the session.

## Build & test

Requires the Connect IQ SDK and a developer key.

```sh
# Unit tests
monkeyc -f monkey.jungle -d fr165 -o bin/restora-test.prg -y developer_key.der --unit-test
connectiq &
monkeydo bin/restora-test.prg fr165 /t

# App in the simulator
monkeyc -f monkey.jungle -d fr165 -o bin/restora.prg -y developer_key.der
monkeydo bin/restora.prg fr165
```

In VS Code you can use **Monkey C: Run Tests** and **Monkey C: Run** instead.

## Settings

Haptics (on), countdown 3/5/10 s, auto-advance (on), HR before/after (off). You can change them on the watch or in Connect IQ app settings.

## Safety

Each session shows a safety note. Warm Up, Prehab and Travel have their own notes (start easy and hold a wall for balance; slow and controlled, skip a move that hurts a joint; move often on long trips and ask a doctor about clot risk). Elevation and inversion sessions carry a specific warning: Legs Up the Wall is not suitable for everyone, for example people with glaucoma, heart or kidney failure, or uncontrolled blood pressure. Stop if you feel pain, dizziness, shortness of breath or more swelling.

## Design

The design is a sport-tech recovery look: Roboto Condensed, AMOLED black, one green accent, a segmented progress ring and bar, and safe-circle layouts. See `docs/DESIGN_SYSTEM.md`.

- Fonts: `python3 tools/make_fonts.py` regenerates `resources/fonts/` from `tools/fonts/RobotoCondensed-VF.ttf` (SIL OFL).
- Motion model: `python3 tools/motion/motion_model.py` validates exercise poses and regenerates
  `source/Motion/Exercise/ExercisePoseData.mc`, test golden values and previews.
- Screens: real simulator screenshots in `docs/store/screenshots/`; marketing images built from them by `tools/store/make_store_images.py`. The older HTML mockups (`tools/mockups/`, Roboto) are kept for reference only.

![RESTORA hero](docs/store/marketing/hero-1920x1080.png)

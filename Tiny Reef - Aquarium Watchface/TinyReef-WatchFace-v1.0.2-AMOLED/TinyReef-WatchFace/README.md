# Tiny Reef - Aquarium Watchface (v1.0.2)

![Tiny Reef](docs/previews/01_main_classic_reef.png)

Retro pixel-art aquarium Watch Face for round AMOLED Garmin watches, featuring custom **Pixelify Sans**-style bitmap fonts, `<10%` active-pixel AMOLED Always-On Display (AOD), 12 selectable sea creatures, customizable themes/ornaments and 3 custom metric slots via Connect IQ Store Settings, and a 5-stage step-reactive reef progression.

## Features
- **3 Aquarium Themes + Auto Day/Night:** Classic Reef, Bioluminescent Night, Tropical Lagoon, and Auto Day/Night (06:00–18:59 Day, 19:00–05:59 Night).
- **12 Selectable Fish / Sea Creatures (3 Slots):** Clownfish, Regal Blue Tang, Yellow Tang, Fancy Goldfish, Neon Jellyfish, Neon Tetra, Angelfish, Pufferfish, Betta Fish, Seahorse, Mini Shark, Koi Fish (or None).
- **Customizable Left & Right Ornaments:** Green Seaweed, Sunken Treasure Chest, Glowing Seagrass, Purple Coral & Rock, Kelp & Orange Coral, Glowing Coral & Crystal.
- **3 Custom Bottom Metric Slots (v1.0.1+):** Pick any three metrics — Heart Rate, Steps, Battery, Calories, Distance, Floors Climbed, Active Minutes, Notifications, or Stress Score (or `None`). Icons and values share an exact **16 px** height (1:1) and the row is auto-centered in the lower pocket.
- **5-Stage Step-Reactive Reef (`ActivityMonitor.getInfo()`):**
  1. `0–24%` *Quiet Morning* — calmer dimmer water, minimal bubbles, fish resting low near gravel.
  2. `25–49%` *Waking Up* — fish swimming mid-water, gentle normal bubbles.
  3. `50–74%` *Lively Tank* — active swim, livelier bubbles, bonus **Red Pixel Crab** on gravel.
  4. `75–99%` *Thriving Reef* — diagonal pixel sunlight shafts, fuller seaweed, blooming coral tips.
  5. `100%+` *Goal Reached!* — special guest **Green Sea Turtle**, golden bubbles, and golden step counter.
- **Battery-First Animation & AMOLED AOD:**
  - *Eco (default)*: 1 FPS using system `onUpdate()` in High-Power mode (zero `Timer` overhead).
  - *Smooth*: 4 FPS 6-second burst on wrist wake, auto-stopped before sleep and guaranteed stopped in `onEnterSleep()` / `onHide()`.
  - *Static*: updates once per minute.
  - *AOD Mode*: pure `#000000` background, thin hollow-outline time (`pixelify_time_outline_56`), no seconds, minute-based anti-burn-in shift, and optional dim mini clownfish (`<10%` active pixels).
- **Localization:** English (`eng`) and Bahasa Indonesia (`ind`).

## Settings
- Aquarium Theme (Classic / Bioluminescent / Tropical / Auto Day-Night)
- Fish Slot 1, 2, 3 (12 species or None)
- Left Ornament and Right Ornament (3 variants each, or None)
- Bottom Metric Left / Center / Right (HR, Steps, Battery, Calories, Distance, Floors, Active Minutes, Notifications, Stress, None)
- Animation & Battery Mode (Smooth / Eco / Static)
- AMOLED Always-On Style (Outline Time + Mini Fish / Outline Time Only)
- Step-Reactive Reef (on/off), Show Seconds (on/off)
- Seasonal & Ocean Events (All / Ocean & Full Moon Only / Off)

## v1.0.2 Changes
- Added 6 new fish species (12 total + None): Angelfish, Pufferfish, Betta Fish, Seahorse, Mini Shark, and Koi Fish, each with a 2-frame swim animation.
- Refined species names: Regal Blue Tang and Fancy Goldfish (EN), Blue Tang (Dory), Ikan Mas Koki, Ikan Manfish, Ikan Buntal, Ikan Cupang, Kuda Laut, Hiu Mini, Ikan Koi (ID).
- Kept the v1.0.1 custom metric slots and all compile fixes from the v1.0.0 merge.

## v1.0.1 Changes
- Replaced the fixed metrics bar with **3 configurable metric slots** (9 metric types + None).
- Added `pixelify_metric_16` bitmap font; metric icons are now drawn on an 8-row grid at `px = 2`, giving an exact **16 px** icon and value height (1:1).
- Fish slots now start in separated swim lanes to reduce overlap right after wake.
- Merged the v1.0.0 compile fixes: local variable typing, `Gregorian.Info` month/day typing (FORMAT_MEDIUM returns names), and nullable renderer narrowing.

## Visual References (`docs/previews/`)
All generated visual references are bundled in `docs/previews/`. Note: these captures show the v1.0.0 metrics bar; the v1.0.1+ 16 px metric row and the v1.0.2 fish still need fresh captures.
- `00_tiny_reef_showcase_grid.png` — 3×3 overview sheet of all views.
- `01_main_classic_reef.png` — Approved Full-View Classic Reef main layout.
- `02_aod_mode.jpg` — AMOLED AOD (`<10%` active pixels).
- `03_theme_bioluminescent_night.jpg` — Bioluminescent Night theme.
- `04_theme_tropical_lagoon.jpg` — Tropical Lagoon theme.
- `05_step_stage1_quiet_morning.jpg` through `09_step_stage5_goal_reached.jpg` — 5-stage step progression references.
- `10_fish_roster_12_species.png` — v1.0.2 roster sheet of all 12 selectable fish.

## Target Devices (`minApiLevel="4.2.0"`)
Pre-configured for round AMOLED Garmin devices: Forerunner 165 / 165 Music, Forerunner 265 / 265s, Forerunner 965, Epix (Gen 2) / Pro (42/47/51mm), Fenix 8 AMOLED (43/47mm), Venu 3 / 3s, Vivoactive 5, MARQ (Gen 2), and D2 Mach 1. Additional AMOLED models (e.g., FR570/FR970/Fenix 9) can be added in VS Code via `Monkey C: Edit Products`.

## Local Build & Simulator Instructions
1. Open the `TinyReef-WatchFace` folder in **VS Code** with the official **Monkey C** extension and Connect IQ SDK installed.
2. Run **Monkey C: Build Current Project** targeting `fr165` (or your target AMOLED watch).
3. Launch **Connect IQ Simulator**, then verify:
   - High-Power wake & transition to Low-Power / AOD (`Settings -> Display -> Always On` + `Low Power Mode`).
   - Connect IQ App Settings (`File -> Edit Persistent Storage -> Edit Application.Properties data`) for themes, fish slots, ornaments, metric slots, and animation modes.
   - Step progression (`Simulation -> Activity Monitoring -> Set Activity Monitor Info`) across 1,200 / 3,450 / 5,800 / 8,900 / 10,250 steps.

## Validation Status
- **Resource XML, BMFont metrics, resource IDs, and Monkey C structure:** PASS.
- **`monkeyc` build (Connect IQ SDK 9.3.0, `fr165`, strict type check):** PASS — output at `bin/TinyReef-v1.0.2-fr165.prg`.
- **Simulator runtime check:** main view and theme/stage rendering PASS; the v1.0.1+ 16 px metric row, all 12 fish, AOD, and all metric types still need a dedicated capture/test pass.
- **Store screenshots (`docs/previews/`)** are v1.0.0 mockups and must be re-captured from the simulator before submission.

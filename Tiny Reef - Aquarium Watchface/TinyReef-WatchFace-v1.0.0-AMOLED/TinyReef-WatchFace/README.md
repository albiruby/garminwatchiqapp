# Tiny Reef - Aquarium Watchface (v1.0.0)

![Tiny Reef](docs/previews/01_main_classic_reef.png)

Retro pixel-art aquarium Watch Face for round AMOLED Garmin watches, featuring custom **Pixelify Sans**-style bitmap fonts, `<10%` active-pixel AMOLED Always-On Display (AOD), customizable themes/fish/ornaments via Connect IQ Store Settings, and a 5-stage step-reactive reef progression.

## Features
- **3 Aquarium Themes + Auto Day/Night:** Classic Reef, Bioluminescent Night, Tropical Lagoon, and Auto Day/Night (06:00–18:59 Day, 19:00–05:59 Night).
- **6 Selectable Fish / Sea Creatures (3 Slots):** Clownfish, Blue Fish, Yellow Tang, Goldfish, Neon Jellyfish, Neon Tetra (or None).
- **Customizable Left & Right Ornaments:** Green Seaweed, Sunken Treasure Chest, Glowing Seagrass, Purple Coral & Rock, Kelp & Orange Coral, Glowing Coral & Crystal.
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

## Visual References (`docs/previews/`)
All generated visual references are bundled in `docs/previews/`:
- `00_tiny_reef_showcase_grid.png` — 3×3 overview sheet of all views.
- `01_main_classic_reef.png` — Approved Full-View Classic Reef main layout.
- `02_aod_mode.jpg` — AMOLED AOD (`<10%` active pixels).
- `03_theme_bioluminescent_night.jpg` — Bioluminescent Night theme.
- `04_theme_tropical_lagoon.jpg` — Tropical Lagoon theme.
- `05_step_stage1_quiet_morning.jpg` through `09_step_stage5_goal_reached.jpg` — 5-stage step progression references.

## Target Devices (`minApiLevel="4.2.0"`)
Pre-configured for round AMOLED Garmin devices: Forerunner 165 / 165 Music, Forerunner 265 / 265s, Forerunner 965, Epix (Gen 2) / Pro (42/47/51mm), Fenix 8 AMOLED (43/47mm), Venu 3 / 3s, Vivoactive 5, MARQ (Gen 2), and D2 Mach 1. Additional AMOLED models (e.g., FR570/FR970/Fenix 9) can be added in VS Code via `Monkey C: Edit Products`.

## Local Build & Simulator Instructions
1. Open the `TinyReef-WatchFace` folder in **VS Code** with the official **Monkey C** extension and Connect IQ SDK installed.
2. Run **Monkey C: Build Current Project** targeting `fr165` (or your target AMOLED watch).
3. Launch **Connect IQ Simulator**, then verify:
   - High-Power wake & transition to Low-Power / AOD (`Settings -> Display -> Always On` + `Low Power Mode`).
   - Connect IQ App Settings (`File -> Edit Persistent Storage -> Edit Application.Properties data`) for themes, fish slots, ornaments, and animation modes.
   - Step progression (`Simulation -> Activity Monitoring -> Set Activity Monitor Info`) across 1,200 / 3,450 / 5,800 / 8,900 / 10,250 steps.

## Validation Status
- **Static XML, BMFont, resource ID, and Monkey C structure validation:** PASS.
- **`monkeyc` compilation & Connect IQ Simulator / physical watch test:** NOT TESTED in cloud environment (`monkeyc` SDK is not installed in the sandbox); run locally in VS Code before Connect IQ Store export.

# Pawtrail v2.0 — AMOLED-First Cozy Cat Sanctuary (Garmin Connect IQ)

![PawTrail](docs/store/HERO_1440x720.jpg)

Fresh ground-up Monkey C implementation (`minApiLevel="4.2.0"`) designed specifically for modern round **AMOLED** Garmin watches (360–454 px).

## Highlights
- **36 Cat Species across 5 Room Habitats:** Living Room, Sunroom, Mystic Attic, Snowy Cabin, Night Rooftop — each with a unique 7-color 16-bit palette and `#1A1008` dark pixel outline.
- **True 7-Frame Quadruped Animation (15 FPS):**
  - `F0`: Breed-styled idle pose (classic, fluffy/tufted, folded/sleek, spotted/bobtail)
  - `F1–F4`: True side-profile 4-legged quadruped walk cycle (level head/spine, zero micro-hopping, alternating legs & swaying tail)
  - `F5`: Curled breed-colored sleep (`zZz`)
  - `F6`: Mid-air parabolic leap
  - Larger cats: **48×48 px Kitten (`s=2`)** and **72×72 px Young/Adult (`s=3`)**, bottom-aligned feet snapped to a uniform `3 px` pixel grid.
- **Realistic 6-Platform Jump Graph:** Floor & Oval Rug ↔ Low Step Shelf ↔ Centered 4-Pane Window Sill ↔ Left Wall Shelf ↔ Right Cat Tree (Lower & Upper) with 3-phase jump (`crouch` → `parabola` → `landing settle`).
- **Sanctuary Daily Interactions (4-Button Dock + Tap Cat):**
  - **Feed:** Grounded wide flat Cat Food Bowls (Kibble, Tuna, Salmon) with rising pixel steam & 3 servings — immediately wakes & calls cats down to eat.
  - **Groom:** Grooming brush (`"All groomed!"` / `"Fur & room tidy!"` + `♥` particles).
  - **Play:** Toss bouncing **Yarn Ball** on the floor or activate the erratic **Red Laser Dot** on the floor & lower wall.
  - **Pet:** Tap directly on any cat for purrs & hearts.
- **Full Endless Gameplay Loop:** 12 Menus, 3 Playable Mini-Games (**Yarn Pop**, **Box Hunt**, **Zoomies Race**), Build Mode (16 furniture items, 6 room themes, 3 art styles), Daily & Weekly Quests, 33 Trophies, Personal Weekly Paw League, 15 Auto-Computed Yearly Events, Breed & Evolve, Race Day, Adoption Carriers sped up by **Steps + Run + Strength** (`ActivityMonitor` + `UserProfile.getUserActivityHistory()`), and lightweight `(:glance)` view.
- **Automatic EN + ID Localization:** Follows system watch language via `resources/strings/strings.xml` (EN default) and `resources-ind/strings/strings.xml` (ID).

## Target Devices (AMOLED Round, 4.2.0+)
Enabled out of the box in `manifest.xml`:
`fr165`, `fr165m`, `fr265`, `fr265s`, `fr965`, `epix2`, `epix2pro42mm`, `epix2pro47mm`, `epix2pro51mm`, `fenix843mm`, `fenix847mm`, `venu3`, `venu3s`, `vivoactive5`, `marq2`, `marq2aviator`, `d2mach1`.

*(Optional SDK 8.x+ products such as `fr57042mm`, `fr57047mm`, `fr970`, `venu441mm`, `venu445mm`, `vivoactive6`, `instinct3amoled45mm`, `instinct3amoled50mm`, and `fenix8pro47mm` are included as a commented block in `manifest.xml` ready to uncomment if installed in your SDK Manager.)*

## Build & Simulator Run (VS Code Monkey C Extension / CLI)
1. Extract `Pawtrail-v2.0/` and open the folder in VS Code with the official **Garmin Monkey C** extension installed.
2. Press `Cmd/Ctrl + Shift + P` → **Monkey C: Build for Device** → select **Forerunner 165 (`fr165`)** (or any supported AMOLED watch).
3. Run in the Connect IQ Simulator (`F5`) to test:
   - Smooth 4-legged quadruped walk & realistic shelf/window/cat-tree platform jumps
   - Feed bowl wake-up & 3-serving consumption
   - Groom brush (`All groomed!` / `Fur & room tidy!`)
   - Play mode (Yarn Ball & Red Laser Dot)
   - Language switch (English ↔ Bahasa Indonesia in Simulator Settings → Language)
   - Glance preview (Simulator → Simulation → Glance View)

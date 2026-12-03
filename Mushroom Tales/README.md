# MUSHROOM TALES — v1.0.0 (2x2 Zen Garden Edition)

![Mushroom Tales](store/store_hero_1440x720.png)

A cozy, beatable 4-bit retro pixel-art mushroom care & collection game for **Garmin Forerunner 165 / 165m** and modern round AMOLED Garmin watches.

Plant spores in your 2x2 greenhouse pots, water them or walk/run to help them bloom, harvest 60 unique fantasy mushrooms across 5 biomes, complete 25 one-time quests, and reach **TALE COMPLETE!**.

## Highlights
- **Platform:** Garmin Connect IQ (`watch-app`, Monkey C, `minApiLevel="4.2.0"`).
- **100% Offline & Privacy-First:** No GPS, no network, no account, zero intrusive manifest permissions.
- **2x2 Zen Garden Layout:** Responsive circular safe-zone engine (`Layout.mc`) with both **touchscreen** and **physical button** navigation.
- **Retro 4-Bit Pixel Art:** 60 quantized 32x32 transparent sprites, procedural greenhouse backdrop & text-free `(:glance)` mini-diorama (`< 8 KB` RAM), and custom Pixelify-style BMFonts.
- **Localization:** English (`eng`) for v1.0.0. Indonesian string resources are prepared but not wired to the UI yet.

## Project Structure
```text
mushroom-tales-v1.0.0/
  manifest.xml                  # Connect IQ manifest (12 round AMOLED targets)
  monkey.jungle                 # Build & localization config
  source/
    MushroomTalesApp.mc         # AppBase lifecycle + Glance entry
    core/                       # GameState, ActivityEngine, SaveManager (CRC + backup)
    data/                       # SpeciesData (60 species), GameConfig (balancing & 25 quests)
    glance/                     # GardenGlanceView (procedural text-free diorama)
    render/                     # SpriteLoader (lazy RAM-safe bitmap cache)
    ui/                         # Theme, Layout, PixelWidgets + all 9 views & delegates
    tests/                      # Toybox.Test unit tests (6 core tests)
  resources/
    drawables/                  # 60 quantized 4-bit PNG sprites + 60x60 & 80x80 launcher icons
    fonts/                      # 4 Pixelify BMFont sizes (.fnt + .png)
    strings/                    # English strings
  localization/ind/strings/     # Indonesian draft strings (not wired yet)
  fonts/OFL.txt                 # Pixelify Sans license
  store/                        # Ready-to-upload Connect IQ Store kit (512x512, 1440x720, 9x 390x390)
  tools/                        # build.ps1 (Windows) & build.sh (macOS/Linux)
```

## Build, Test & Export (.iq)

### Windows (PowerShell)
```powershell
# Compile every product in manifest.xml
.\tools\build.ps1 -All

# Compile one device
.\tools\build.ps1 -Device fr165

# Build the unit-test PRG (and run it if the simulator is already open)
.\tools\build.ps1 -Device fr165 -Test

# Export signed .iq package for Garmin Connect IQ Store
.\tools\build.ps1 -ExportIq
```

If Windows blocks the script, run PowerShell with `-ExecutionPolicy Bypass`.
The default signing key is `%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der`.

### macOS / Linux
```bash
bash tools/build.sh fr165
bash tools/build.sh fr165 --test
bash tools/build.sh fr165 --export
```

## Credits
Font: Pixelify Sans by Stefie Justprince, SIL Open Font License 1.1
(see [`fonts/OFL.txt`](fonts/OFL.txt)).

## Disclaimer
All 60 mushrooms are purely fictional fantasy species. Never use this game to identify, forage, or eat real mushrooms.

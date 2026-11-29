# MUSHROOM TALES

A cozy pixel-art mushroom collection game for round Garmin watches.
Walk, run, or simply live: daily movement becomes Expedition Points, tickets
become mushroom discoveries, and a small night garden grows around you.

The v1.1 release keeps the **Watch-First** redesign: a dark forest, seven
surfaces, one currency, and no level/quest/lab clutter. It runs on 60 round
profiles from 218 x 218 MIP to 466 x 466 AMOLED.

- **Platform:** Garmin Connect IQ, Monkey C, `watch-app`
- **Devices:** 60 round profiles, 218-466 px; see [`docs/MULTI-DEVICE.md`](docs/MULTI-DEVICE.md)
- **Style:** Night Forest pixel art, hard-edged pixel UI, generated 32x32 run sprites
- **Offline:** no GPS, no network, no account
- **Status:** v1.1.0, simulator verified on 218/240/260/280/360/390/416/454/466, physical device pass pending

## Start here

| Document | Purpose |
|---|---|
| [`docs/PROJECT-BRIEF.md`](docs/PROJECT-BRIEF.md) | Pitch, pillars, scope, risks |
| [`docs/CONTENT-BIBLE.md`](docs/CONTENT-BIBLE.md) | 60 species, biomes, lore and item canon |
| [`docs/STYLE-BIBLE.md`](docs/STYLE-BIBLE.md) | Night Forest palette, layout, pixel rules, UI |
| [`docs/GAME-README.md`](docs/GAME-README.md) | How to play, controls, build, file layout |
| [`docs/RELEASE-CHECKLIST.md`](docs/RELEASE-CHECKLIST.md) | Store and device checklist |
| [`docs/FINAL-REPORT.md`](docs/FINAL-REPORT.md) | Build, test and delivery report |
| [`docs/MULTI-DEVICE.md`](docs/MULTI-DEVICE.md) | Device matrix, scaling rules and small-screen caches |
| [`docs/UI-UX-AUDIT.md`](docs/UI-UX-AUDIT.md) | First UI/UX and layout audit with edge-state evidence |
| [`docs/UI-UX-REAUDIT.md`](docs/UI-UX-REAUDIT.md) | Re-audit and repair pass with the UI/UX God workflow |

## Build

```powershell
.\tools\build.ps1                 # every device in manifest.xml
.\tools\build.ps1 -Only fr165     # one or more devices
.\tools\build.ps1 -Test           # 22 unit tests on fr165
.\tools\package.ps1               # signed .iq for every product
.\tools\capture.ps1 -Device fr265s
```

## Quick facts

- 7 surfaces: Forest, Encounter, Field Note, MycoDex, Gear & Decor, Biomes, Settings;
  menu and specimen detail are overlays
- 5 biomes, 60 species (50 launch, 10 hidden), 12 species per biome
- 2 encounter types (Quick Find, Pick 1 of 3) plus an 8% Rare modifier
- Coins are the only currency; no XP, levels, quests, achievements or Spore Lab
- 4 gear items, 20 auto-placed garden decorations
- 10 current screenshots in `docs/screens/`
- 60 buildable device profiles, 0 build warnings, 22 unit tests

## Sprites

Mushroom art is generated, not sliced from runtime PNGs. `tools/gen-sprites.py`
reads the 128x128 masters, takes a clean 32x32 nearest-neighbour sample, snaps
the pixels to one shared 64-colour palette, normalises the baseline and writes
`source/data/SpriteRuns.mc`. The renderer scales the same run data at 2x, 3x and
4x, so the game needs no per-species bitmap resources. The Pick 1 of 3 bushes
are generated the same way in `source/render/BushRuns.mc`. Panels, buttons,
chips and cards use pixel chamfers, and the garden uses stepped pixel ellipses.
No anti-aliased rounded primitives are shipped.

## Credits

Font: Pixelify Sans by Stefie Justprince, SIL Open Font License 1.1.
All mushrooms are fictional. Never use this game to identify, pick or eat a real mushroom.

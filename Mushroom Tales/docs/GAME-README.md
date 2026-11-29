# MUSHROOM TALES: Game README

A cozy pixel-art forest for Garmin Forerunner 165 and 165m. Movement becomes
Expedition Points, tickets become mushroom encounters, and the garden grows as
you collect. v1.0 is the Watch-First redesign: dark Night Forest art, seven
surfaces, one currency and generated run sprites.

## Play

1. Open the app. Three onboarding cards explain EP, tickets, the MycoDex and the
   data permission.
2. The Forest shows tickets, Coins, the active biome and its EP trail, a garden
   diorama, and the DEX / FIND / MENU dock.
3. Walk, run or live your day. On the next open, the delta becomes EP.
4. Press **FIND** to spend a ticket on Quick Find or Pick 1 of 3.
5. Press **DEX** for MycoDex: twelve slots per biome, two pages of six.
6. Press **MENU** for Biomes, Gear & Decor, and Settings.
7. Fill the active trail to 600 EP to complete it and unlock the next biome.

## Controls

| Action | Touch | Buttons |
|---|---|---|
| Move dock focus | Tap a dock button | UP / DOWN |
| Open dock action | Tap DEX / FIND / MENU | START |
| Inspect a garden mushroom | Tap the mushroom | - |
| Move list selection | Tap a row | UP / DOWN |
| Activate a list row | Tap the selected row again | START |
| Switch MycoDex page | Tap the arrows / swipe left | UP / DOWN past the grid edge |
| Back | Swipe right | BACK |
| Exit | - | BACK on the Forest |

Every essential action works without touch.

## Layout

- The display is a circle. `source/ui/Safe.mc` exposes the chord width at any y
  and a four-corner fit test; `layoutFitsRoundScreen` locks the HUD, island,
  dock, card, Dex grid, list rows and encounter buttons to that geometry.
- Forest: ticket/coin row at y=42, EP bar at y=80, island from y=118 to 292,
  dock at y=302 to 346.
- Dock: DEX 68 x 36, FIND 94 x 44, MENU 68 x 36. Focus is a 2 px cream ring.
- List screens show five rows at once; the focused row is a 36 px coral surface,
  neighbours are 28 px dark rows with a 1 px separator and a gold/aqua value.
- The list footer shows the selected row description and the two-tap action,
  for example "Variant +15%" and "Tap again to buy or place".
- Field Note and specimen detail are 246 x 294; MycoDex is a 3 x 2 grid of
  78 x 72 tiles with a dark inner specimen window; menu is a 270 x 218 overlay;
  onboarding panel is 290 x 104 with the button at 334..364.
- Menu and specimen detail are overlays, not extra top-level screens.

## Systems

- **EP:** 1 per 40 steps or 1 per 50 m (larger, never both), plus 2 per moderate
  and 4 per vigorous active minute. Soft cap 800/day, then 25 percent. The daily
  trek adds 20 EP once. Missed days are backfilled. The HUD bar fills to the
  600 EP trail and caps the displayed value at 600.
- **Tickets:** trail milestones at 100, 250, 400 and 600 EP. Cap 5, or 7 with the
  Specimen Basket. Run history adds bonus tickets, pity and Coins, never EP.
- **Encounters:** Quick Find 55%, Pick 1 of 3 45%. Rare is an 8% modifier.
  Rarity weights 55 / 25 / 12 / 6 / 2; rare weights 0 / 0 / 45 / 40 / 15.
  Pity guarantees Rare+ after 8, Epic+ after 25, Legendary after 50. The correct
  bush glows for 2.5 s, then the choice relies on memory. BACK refunds the ticket
  if the encounter was not resolved.
- **Discovery:** new species, variant, or duplicate Coins. Ten launch species per
  biome plus two hidden species after the launch set is complete. Variant type is
  labelled Nocturnal or Seasonal in the Dex detail; the sparkle uses the species
  type, not the found flag.
- **Garden:** 20 decorations are auto-placed when bought. A small deterministic
  shift avoids the two hero mushrooms when many pieces are owned. Four gear items
  are passive. The Field Compass gates the exact trail hints. After all gear and
  decor are owned, Forest Blessing gives 100 Coins back to the garden and adds a
  temporary firefly burst. No Sanctuary slots, rating or decay.
- **Currency:** Coins only. No XP, levels, quests, achievements or Spore Lab.
- **Biomes:** five trails; unlock by collection count or by finishing the previous
  600 EP trail. Locked rows show the per-trail requirement once the Field Compass
  is owned; before that they explain what the Compass unlocks.
- **Save:** versioned, checksum, full backup, corrupt-save recovery, v1 migration
  (`coins + spore * 10`). Gear, biome and setting writes report a failed save in
  the active list instead of showing a false success.

## Build

```powershell
.\tools\build.ps1                 # compile every device in manifest.xml
.\tools\build.ps1 -Only fr165     # one or more devices
.\tools\build.ps1 -Run            # load in the simulator
.\tools\build.ps1 -Test           # run the 22 unit tests
.\tools\package.ps1               # signed .iq for all products
.\tools\capture.ps1 -Device fr265s # capture all 10 preview states on monitor 2
.\tools\audit-capture.ps1 -Device fr255 # capture edge-state audit screens
python -I tools\make-fonts.py     # regenerate every per-resolution font set
python -I tools\make-device-icons.py # regenerate the 60 device launcher icons
python -I tools\make-icon.py resources\drawables\launcher_icon.png
python -I tools\gen-species.py    # regenerate SpeciesData.mc from the content bible
python tools\gen-sprites.py       # bake SpriteRuns.mc from the 128x128 masters
python tools\gen-bushes.py        # bake the three Pick 1 of 3 pixel bushes
python tools\make-palette.py      # export palette files and swatches
```

The signing key is `%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der`. Back it
up; every store update must use the same key.

## Sprites

No runtime mushroom PNGs, no sheet slicing, and no anti-aliased round shapes.
All panels use `UIKit.shape`/`frame` with a 3 px pixel chamfer, all scene
ellipses use `UIKit.pixelEllipse`, and the Pick bushes are generated 32x32 run
motifs in `BushRuns.mc`. `tools/gen-sprites.py` reads the
128x128 masters, takes a 32x32 nearest-neighbour sample, snaps opaque pixels to a
shared 64-colour palette, normalises the baseline and writes a compact printable
run string per species. `SpriteFactory` decodes a species once into a byte array
and draws horizontal rectangles at 2x (Dex tiles and garden), 3x (encounters and
onboarding) or 4x (Field Note and specimen detail). Variants get a violet or gold
sparkle; the underlying sprite is never recoloured.

## Project layout

```
manifest.xml              app id, devices, permission
monkey.jungle             source + test source path
source/
  App.mc                  AppBase, preview state, initial view
  Globals.mc              Globals, Modes, TimeUtil, Util, Rng
  Preview.mc              screenshot mode (ON = false in production)
  Delegate.mc             touch and button routing
  data/                   species, biomes, items, text, generated SpriteRuns
  platform/               ActivityAdapter, SaveManager
  logic/                  EpMath, ExpeditionEngine, EncounterEngine,
                          CollectionService, EconomyService, GameEngine
  render/                 Palette, SpriteFactory, BushRenderer, SceneRenderer,
                          DecorRenderer
  ui/                     Safe, UIKit, IconFactory, PixelList, Screens,
                          GameView, DexView
test/GameTests.mc         22 tests
docs/                     content bible, style bible, reports, 10 screenshots
tools/                    build, capture, font, icon, species, sprite, palette
```

## Content counts

| Content | Count |
|---|---:|
| Biomes | 5 |
| Species | 60 (50 launch, 10 hidden) |
| Species per biome | 12 (10 launch + 2 hidden) |
| Encounter types | 2 plus Rare modifier |
| Equipment | 4 |
| Decorations | 20 |
| Top-level surfaces | 7 |
| Overlays | 2 (menu, specimen detail) |
| Onboarding cards | 3 |

## Known limitations

- Physical FR165 validation is still pending. Simulator only so far.
- Peak memory and battery are not measured on hardware yet.
- Store screenshots and listing still need a final pass.
- English UI only in v1.0.

## Credits

Font: Pixelify Sans by Stefie Justprince, SIL Open Font License 1.1.
All mushrooms are fictional. Never use this game to identify, pick or eat a real mushroom.

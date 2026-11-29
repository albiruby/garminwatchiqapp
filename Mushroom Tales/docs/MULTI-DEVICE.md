# MUSHROOM TALES: Multi-Device Support

**Version:** 1.1.0  
**Manifest:** 60 round products, `minApiLevel 4.2.0`  
**SDK used:** Connect IQ 9.3.0  
**Status:** simulator verified on every supported screen class; physical device pass pending

## 1. Supported devices

The app targets round Garmin watches only. The 60 products are grouped by display
size below. Every ID was compiled with `tools/build.ps1` with 0 errors and 0
warnings.

| Screen | Products |
|---|---|
| 218 x 218 | fr255s, fr255sm |
| 240 x 240 | fenix7s, fenix7spro |
| 260 x 260 | fenix7, fenix7pro, fenix7pronowifi, fenix8solar47mm, fenix9prosolar47mm, fr255, fr255m, fr955 |
| 280 x 280 | enduro3, enduro4, fenix7x, fenix7xpro, fenix7xpronowifi, fenix8solar51mm, fenix9prosolar51mm |
| 360 x 360 | fr265s |
| 390 x 390 | epix2pro42mm, fr165, fr165m, fr170, fr170m, fr57042mm, fr70, instinct3amoled45mm, instinctcrossoveramoled, marq2, marq2aviator, venu3s, venu441mm, vivoactive5, vivoactive6 |
| 416 x 416 | approachs7243mm, d2mach1, epix2, epix2pro47mm, fenix843mm, fenix943mm, fenix9pro43mm, fenixe, fr265, instinct3amoled50mm |
| 454 x 454 | approachs7247mm, d2mach2, d2mach2pro, epix2pro51mm, fenix847mm, fenix8pro47mm, fenix947mm, fenix9pro47mm, fr57047mm, fr965, fr970, marq3, venu3, venu445mm |
| 466 x 466 | fenix9pro51mm |

Deliberate exclusions:

- **Rectangle screens** (Venu X1, Edge) need a different layout, not a scaled
  square. They are not in the manifest.
- **Semi-octagon screens** (Instinct E 40/45, Instinct 3 Solar 45) are 166-176 px
  and cut the square corners. The game would be unreadable at that size.
- **Legacy products** `enduro2`, `venu2`, `venu2plus`, `venu2s` have no installed
  device definition in SDK 9.3 on this machine. They are omitted rather than
  shipping a package that cannot build.

## 2. How scaling works

`source/ui/Scale.mc` keeps every screen on a 390 x 390 canvas.

- On a 390 screen, `Scale.wrap(dc)` returns the real `Graphics.Dc`. There is no
  wrapper and no performance cost.
- On every other round screen, `ScaledDc` maps draw calls from 390 canvas units
  to the real screen. Rectangle edges are scaled independently so neighbouring
  pixel blocks still meet.
- Touch points from `WatchUi.ClickEvent` are mapped back with `Scale.canvas()`.
- `getTextWidthInPixels` and `getFontHeight` report canvas units, so `fit`,
  `wrap` and every layout calculation continue to work.

Fonts are not stretched. `tools/make-fonts.py` bakes a Pixelify Sans BMFont set
for each supported resolution under `resources-round-WxH/fonts`. Small MIP
screens use a minimum readable size (13/16/20 px), so text is sometimes shorter
than on 390; `fit` shortens it with `..` instead of letting it overflow.

## 3. Small-screen rendering

The full Night Forest diorama is too many draw calls for a 260 px watchdog. The
app uses these fallbacks on every scaled screen:

- **Forest:** `SceneRenderer.drawLite()` draws a reduced scene. `GameView`
  builds the static background into a screen-sized `BufferedBitmap` in four
  stages, one stage per update, then draws the hero, HUD and dock on top. The
  cache is released in `onHide`.
- **MycoDex:** `DexView` builds the page into a screen-sized bitmap one tile at
  a time, then draws the selection border, subtitle, metadata and buttons live.
  The detail overlay draws only itself, not the grid behind it.
- **Pick 1 of 3:** three compact bushes replace the generated bush runs on
  scaled screens.
- **Field Note:** uses a plain Night Forest background instead of redrawing the
  garden behind the card.
- **Encounter Quick / Onboarding / Menu / List screens:** use the normal scaled
  drawing path; these fit the watchdog budget.

On 390 screens none of these fallbacks are used: the original full scene and
live Dex path remain.

## 4. Launcher icons

The base icon is 54 x 54. Each product gets its own
`resources-<device>/drawables/launcher_icon.png` at the exact size the device
requests: 38, 40, 54, 56, 60, 65 or 70 px. This removes the compiler warning and
avoids launcher scaling.

## 5. Verification

| Screen | Device | Forest | MycoDex | Detail | Pick | Card | Lists |
|---|---|---|---|---|---|---|---|
| 218 | fr255s | PASS | PASS | PASS | PASS | PASS | PASS |
| 240 | fenix7s | PASS | PASS | - | - | - | - |
| 260 | fr255 | PASS | PASS | PASS | PASS | PASS | PASS |
| 280 | fenix8solar51mm | PASS | PASS | - | - | - | - |
| 360 | fr265s | PASS | PASS | - | - | - | - |
| 390 | fr165 | PASS | PASS | PASS | PASS | PASS | PASS |
| 416 | fr265 | PASS | PASS | - | - | - | - |
| 454 | venu3 | PASS | PASS | PASS | PASS | PASS | - |
| 466 | fenix9pro51mm | PASS | PASS | - | - | - | - |

`PASS` means a simulator capture rendered the screen without the Connect IQ
crash screen. It does not replace a physical device test. Screenshots are in
`docs/multidevice/<device>/` and the edge-state detail captures are in
`docs/audit/`.

## 6. Build and package

```powershell
.\tools\build.ps1                  # all 60 products into bin\
.\tools\build.ps1 -Only fr165,fr255
.\tools\build.ps1 -Test            # 22 tests on fr165
.\tools\build.ps1 -Test -Device fr255
.\tools\package.ps1                # signed bin\MushroomTales-v1.1.0-60devices.iq
```

`package.ps1` refuses to build if `source/Preview.mc` does not contain
`const ON = false`, so a preview capture cannot be shipped by mistake.

## 7. Known compromises

- 218 px screens truncate long labels more aggressively: "Specimen Bas..",
  "Magnifying Gl..", "Tap again to buy or pla..". The key values remain visible.
- The lite forest has fewer bushes, flowers and no companion specimen. The 390
  build keeps the full diorama.
- MIP colors are quantized by the watch; the Night Forest palette remains
  readable but is less nuanced than on AMOLED.
- The 466 profile is included because it is round and has a device definition in
  SDK 9.3. It uses the same 390 canvas scaled up.
- Physical button/touch, sunlight readability, battery and peak memory are still
  unverified on hardware.

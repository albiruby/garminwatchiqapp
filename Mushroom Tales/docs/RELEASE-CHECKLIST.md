# MUSHROOM TALES: Release Checklist

## Build

- [x] `manifest.xml` app id `d5d4dc5a217147d2af78b43c3101bcfa`, version 1.1.0.
- [x] Products: 60 round profiles from 218 x 218 to 466 x 466.
- [x] `minApiLevel` 4.2.0.
- [x] Permission `UserProfile` with a store description note.
- [x] All 60 products compile with zero warnings and zero errors.
- [x] 22 unit tests pass on fr165 and fr255.
- [x] Re-audit completed with the UI/UX God workflow (`docs/UI-UX-REAUDIT.md`).
- [x] Re-audit verdict: PASS_WITH_PLATFORM_EXCEPTIONS for simulator.
- [x] Hard pixel UI: no `fillRoundedRectangle`, `drawRoundedRectangle` or
  `fillEllipse` in shipped source; Pick bushes are generated run sprites.
- [x] Launcher icon regenerated per device at 38/40/54/56/60/65/70 px.
- [x] Mushroom sprites generated as 32x32 run data; no runtime sprite PNGs.
- [x] Signed `.iq` package rebuilt: `bin/MushroomTales-v1.1.0-60devices.iq`,
  6,753,267 bytes.
- [ ] Signing key backed up (`developer_key.der`).

## Real device

- [ ] Sideload on a physical FR165 and at least one 218/260/360/454 class.
- [ ] Touch and all five buttons on every screen, including a button-only watch.
- [ ] Readability outdoors and at night.
- [ ] Battery over a 10 minute session.
- [ ] Peak memory while opening MycoDex, Gear & Decor and an encounter.
- [ ] ActivityMonitor steps and distance on a real day.
- [ ] Run history bonus on a real run.
- [ ] Save survives app close, watch reboot and a day rollover.
- [ ] 30 minute soak test without crash or leak.

## Content and QA

- [x] 7 surfaces: Forest, Encounter, Field Note, MycoDex, Gear & Decor, Biomes,
  Settings; menu and specimen detail are overlays.
- [x] 60 species, 50 launch, 10 hidden, 12 per biome, 5 biomes, 5 rarity tiers.
- [x] 2 encounter types (Quick Find, Pick 1 of 3) plus an 8% Rare modifier.
- [x] 4 equipment items and 20 auto-placed decorations.
- [x] Coins are the only currency; no XP, levels, quests, achievements, Spore Lab
  or Sanctuary slots.
- [x] Night Forest palette only; no pure white or neon.
- [x] Body text is CREAM/MUTED on dark or OUTLINE on cream/coral/gold.
- [x] 10 current simulator screenshots in `docs/screens/`, captured on monitor 2.
- [x] 12 baseline edge-state audit screenshots in `docs/audit/`, plus
  per-device captures in `docs/multidevice/`.
- [x] 15,129 generated sprite runs validated by `everySpriteBuilds`.
- [x] Disclaimer in onboarding, Settings and docs.
- [ ] Empty and full states on a physical watch.
- [ ] Night variant and seasonal variant visual check.

## Store

- [ ] Title: `MUSHROOM TALES`.
- [ ] Short and long description EN and ID.
- [ ] What's New for 1.1.0 (multi-device support).
- [ ] Category: Games, or Health and Fitness if Games is unavailable.
- [ ] Cover 500 x 500 and hero 1440 x 720.
- [ ] Four to six screenshots from the final build.
- [ ] Privacy note: activity and optional run history stay on the watch.
- [ ] Fictional-mushroom disclaimer in the listing.
- [ ] Font attribution: Pixelify Sans, SIL OFL 1.1.
- [ ] Name and trademark check before upload.
- [ ] Store checklist reviewed on the developer portal.

## Known limitations to disclose

- Physical device validation is pending.
- Peak memory and battery are not measured on hardware yet.
- Store screenshots and listing still need a final pass.
- English UI only in v1.1.
- 10 hidden species unlock after a biome's launch set is complete.

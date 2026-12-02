# MUSHROOM TALES v1.0.0 - Release Readiness Checklist

## Static and Asset Checks

- [x] `manifest.xml` valid XML, new app ID, `type="watch-app"`, `minApiLevel="4.2.0"`,
  12 round AMOLED targets, zero intrusive permissions.
- [x] All 60 species sprites quantized to 32x32 transparent PNGs and mapped 1:1
  in `drawables.xml` and `SpeciesData.mc`.
- [x] 4 Pixelify BMFont sets (`.fnt` + `.png`) generated and registered in
  `fonts.xml`.
- [x] English UI. Indonesian string resources are prepared but not wired yet.
- [x] Connect IQ Store assets: 512x512 icon, 1440x720 hero, 9x 390x390
  screenshots, and `STORE-LISTING.md`.
- [x] All 9 views plus `GardenGlanceView` use the responsive `Layout` safe zones
  and support touch and physical buttons.
- [x] Font attribution and OFL license added (`fonts/OFL.txt`).

## Build and Package

- [x] All 12 manifest products compile with zero warnings and zero errors.
- [x] Unit-test PRG builds with all 6 tests included.
- [ ] Run the 6 unit tests in the simulator. Deferred because the simulator
  window is in use.
- [ ] Inspect all 9 screens and Glance on 390/416/454 px in the simulator.
  Deferred with the simulator test pass.
- [x] Signed `.iq` exported: `bin/MushroomTales-v1.0.0.iq` (741,021 bytes,
  12 products).
- [ ] Sideload on a physical watch.
- [ ] Touch, button ergonomics, midnight step rollover and battery on hardware.
- [ ] Peak RAM under the device ceiling on hardware.

## Store

- [ ] Upload the signed `.iq` and `store/` assets to the Garmin Connect IQ
  Developer Portal.
- [ ] Final store screenshots from the tested build.
- [ ] Privacy note: local ActivityMonitor steps/active minutes only, no network.
- [ ] Fictional-mushroom disclaimer in the listing.
- [ ] Name and trademark check before upload.

## Known Limitations

- v1.0.0 ships an English UI. Indonesian strings are prepared for a later
  localized release.
- The current device scope is 12 round AMOLED products (360/390/416/454 px);
  MIP and 466 px products are not included yet.
- Physical-device validation is pending.

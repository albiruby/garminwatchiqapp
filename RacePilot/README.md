# RacePilot

Premium race-pacing data field for Garmin Connect IQ. Target utama: Forerunner 165 dan Vivoactive 6, dengan dukungan multi-device.

RacePilot menampilkan lap pace, distance/time, projected finish, dan need pace. Tiga engine: Outdoor GPS, Track, dan Treadmill. Tersedia 46 race preset, layout Standard/Delta/Grid/Focus, unit metric/imperial, alert getar, FIT fields, dan setting Auto Pause (RacePilot).

## Struktur folder

- `source/` - engine dan logika inti: GPS, track, treadmill, state machine, confidence, prediction, layout, rendering.
- `test/` - unit test `UnitTestRunner.mc`, hanya aktif saat build `-t`.
- `resources/` - strings, settings, drawables, fit contributions.
- `bin/` - package dan build artifact. Release lama ada di `bin/_archive/`.
- `docs/` - architecture, roadmap, checklist hardware, store copy, screenshot, dan referensi visual.
  - `docs/store/` - store listing, upload notes, metadata, aset portal.
  - `docs/screens/` - screenshot redesign dan multi-device.
  - `docs/reference/` - referensi UI dan visual.
  - `docs/branding/` - logo.
- `tools/` - helper build, simulator, dan capture.

## Galeri

![RacePilot v2.2.0](<docs/screens/redesign/Hero v2.2.0/HeroImage_v2.2.0.jpg>)

| ![Projected finish](<docs/screens/redesign/Store v2.2.0/01_projected_finish.jpg>) | ![Ahead / behind](<docs/screens/redesign/Store v2.2.0/02_ahead_behind.jpg>) | ![Grid](<docs/screens/redesign/Store v2.2.0/03_grid.jpg>) |
|---|---|---|
| ![AMOLED](<docs/screens/redesign/Store v2.2.0/04_amoled.jpg>) | ![Edge](<docs/screens/redesign/Store v2.2.0/05_edge.jpg>) | ![Forerunner 165](<docs/screens/multi-device/RacePilot_fr165_390x390.png>) |

## Build

```sh
monkeyc -f monkey.jungle -d fr165 -o bin/RacePilot.prg -y "%USERPROFILE%\developer_key.der"
monkeydo bin/RacePilot.prg fr165
```

Helper Windows:

- `tools\buildandsim.bat` - build FR165 lalu buka simulator.
- `tools\RunSimulator.bat` - jalankan simulator dengan `bin\RacePilot.prg`.
- `tools\start.bat` - start simulator dan load app.
- `tools\capture_devices.ps1` - capture screenshot multi-device ke `docs/screens/multi-device`.

## Test

Unit test ada di `test/UnitTestRunner.mc`. Build test dan jalankan dengan flag `/t`:

```sh
monkeyc -t -f monkey.jungle -d vivoactive6 -o bin/RacePilot-test.prg -y "%USERPROFILE%\developer_key.der"
monkeydo bin/RacePilot-test.prg vivoactive6 /t
```

## Status

Versi v2.2.2 menambahkan tiga getaran pendek untuk alert Behind Target dan memperbesar teks Ahead/Behind serta FINISHED di layout Standard. Setting Auto Pause (RacePilot) dari v2.2.1 tetap tersedia.

- Package: `bin/RacePilot-v2.2.2.iq`
- Unit test: 23/23 PASS di vivoactive6
- Hardware vibration test: pending
- Hardware Standard readability test: pending
- Store upload: pending

## Dokumentasi

- `docs/ARCHITECTURE.md`
- `docs/ROADMAP.md`
- `docs/HARDWARE_TEST_CHECKLIST.md`
- `docs/store/STORE_UPLOAD_v2.2.2.md`
- `docs/store/STORE_METADATA_DRAFT.md`

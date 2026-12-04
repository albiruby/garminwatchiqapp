# RacePilot

Premium race-pacing data field for Garmin Connect IQ. Target utama: Forerunner 165 dan Vivoactive 6, dengan dukungan multi-device.

RacePilot menampilkan lap pace, distance/time, projected finish, dan need pace. Tiga engine: Outdoor GPS, Track, dan Treadmill. Tersedia 46 race preset, layout Standard/Delta/Grid/Focus, unit metric/imperial, alert getar, FIT fields, dan setting Auto Pause (RacePilot).

## Struktur folder

- `source/` - engine dan logika inti: GPS, track, treadmill, state machine, confidence, prediction, layout, rendering.
- `test/` - unit test `UnitTestRunner.mc`, hanya aktif saat build `-t`.
- `resources/` - strings, settings, drawables, fit contributions.
- `bin/` - package dan build artifact. Release lama ada di `bin/_archive/`.
- `docs/` - architecture, roadmap, checklist hardware, store copy, dan dokumentasi.
  - `docs/images/` - semua gambar dokumentasi. Tidak ada folder versi.
    - `docs/images/screens/` - screenshot aplikasi dan multi-device.
    - `docs/images/store/` - hero, cover, dan screenshot untuk upload store.
    - `docs/images/reference/` - referensi UI dan visual.
    - `docs/images/logo-racepilot.png` - logo aplikasi.
  - `docs/store/` - store listing, upload notes, metadata, dan settings portal.
- `tools/` - helper build, simulator, dan capture.

## Galeri

![RacePilot v2.2.3](<docs/images/store/hero.jpg>)

| ![Projected finish](<docs/images/store/01_projected_finish.jpg>) | ![Ahead / behind](<docs/images/store/02_ahead_behind.jpg>) | ![Grid](<docs/images/store/03_grid.jpg>) |
|---|---|---|
| ![AMOLED](<docs/images/store/04_amoled.jpg>) | ![Edge](<docs/images/store/05_edge.jpg>) | ![Forerunner 165](<docs/images/screens/fr165_standard_hud.png>) |

## Build

```sh
monkeyc -f monkey.jungle -d fr165 -o bin/RacePilot.prg -y "%USERPROFILE%\developer_key.der"
monkeydo bin/RacePilot.prg fr165
```

Helper Windows:

- `tools\buildandsim.bat` - build FR165 lalu buka simulator.
- `tools\RunSimulator.bat` - jalankan simulator dengan `bin\RacePilot.prg`.
- `tools\start.bat` - start simulator dan load app.
- `tools\capture_devices.ps1` - capture screenshot multi-device ke `docs/images/screens`.

## Test

Unit test ada di `test/UnitTestRunner.mc`. Build test dan jalankan dengan flag `/t`:

```sh
monkeyc -t -f monkey.jungle -d vivoactive6 -o bin/RacePilot-test.prg -y "%USERPROFILE%\developer_key.der"
monkeydo bin/RacePilot-test.prg vivoactive6 /t
```

## Status

Versi v2.2.3 memakai tiga getaran pendek yang lebih jelas terpisah untuk alert Behind Target, plus teks Ahead/Behind dan FINISHED yang lebih besar di layout Standard. Setting Auto Pause (RacePilot) dari v2.2.1 tetap tersedia.

- Package: `bin/RacePilot-v2.2.3.iq`
- Unit test: 23/23 PASS di vivoactive6
- Hardware vibration test: pending
- Hardware Standard readability test: confirmed by Dave on Vivoactive 6
- Store upload: pending

## Dokumentasi

- `docs/ARCHITECTURE.md`
- `docs/ROADMAP.md`
- `docs/HARDWARE_TEST_CHECKLIST.md`
- `docs/store/STORE_UPLOAD_v2.2.3.md`
- `docs/store/STORE_METADATA_DRAFT.md`

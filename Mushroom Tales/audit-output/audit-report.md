# MUSHROOM TALES: Production Readiness Audit

> **Post-audit implementation (29 Nov 2026):** v1.1.0 now supports 60 round
> profiles from 218 to 466 px with `Scale`, per-resolution fonts, per-device
> launcher icons, staged forest/Dex caches and small-screen fallbacks. See
> `docs/MULTI-DEVICE.md`. The findings below remain the audit evidence for the
> v1.0.0 baseline; physical-device, store and key items are still open.

**Mode:** Audit-Only, Production Readiness  
**Date:** 29 November 2026  
**Project:** Garmin Connect IQ watch app, Monkey C  
**Devices in manifest:** fr165, fr165m  
**Build audited:** v1.0.0, Night Forest, signed `.iq` 179,396 bytes  
**Auditor:** AI agent using `production-readiness-audit` plus relevant `pra-*` checks

## 1. Executive summary

Mushroom Tales is feature complete and simulator-verified. The source builds for
both devices with zero warnings, 22/22 unit tests pass, the signed package is
present, and the product is offline with no account, network, or third-party
data transmission.

It is **not production-ready for store launch** yet. The blockers are release
process and evidence gaps, not a broken game loop:

1. The project is untracked in Git. There is no commit history, release tag, or
   source rollback for this app.
2. Signing key backup is not verified. The key exists in the user profile, but
   the release checklist still marks backup as unchecked.
3. Store listing assets are incomplete: cover, hero, screenshots, description,
   privacy note, and trademark check are unchecked.
4. Physical FR165 validation, battery, peak memory, ActivityMonitor, run history,
   reboot persistence, and soak testing are not measured.
5. The package script does not fail if `Preview.ON` is left true. A preview build
   seeds data and disables saving, so it could be uploaded by mistake.
6. There is no CI or pinned SDK workflow. A clean-checkout build is not proven.
7. Art provenance/license and the store privacy note need confirmation.

**Verdict: NOT READY.** The simulator build is stable. The production release
process is not. No Critical security issue was found.

## 2. Scope and environment

### Inspected

- Repository layout, `manifest.xml`, `monkey.jungle`, resources, tools, docs.
- Source modules: game loop, save, activity adapter, encounter, collection,
  expedition, economy, rendering, UI, delegate, preview.
- Build scripts, package script, generated assets.
- 22 unit tests execution.
- 10 final screenshots and 12 edge-state screenshots.
- Signed `.iq` contents: `manifest.xml`, `manifest.sig2`, `dev_key.pub`,
  device PRGs and debug XML. No private key is inside.
- Git status for the app directory.
- SDK documentation for `ActivityMonitor.Info.distance` (cm) and
  `UserProfile.UserActivity.distance` (m) to verify EP units.

### Not inspected or not verifiable

- Physical FR165 hardware, touch, buttons, sunlight readability.
- Real ActivityMonitor and UserProfile history on a device.
- Battery over a session.
- Peak memory and 30-minute soak.
- Garmin developer portal/store account, upload review, signing-key backup.
- Art ownership/license beyond the provided pack and the font OFL file.
- Trademark availability for "Mushroom Tales".

### Environment

- SDK: connectiq-sdk-win-9.3.0-2026-10-20-95888f262, compiler 9.3.0.
- Simulator: fr165, 390 x 390, monitor 2, Night Forest.
- Build command: `.\tools\build.ps1`.
- Test command: `.\tools\build.ps1 -Test`.
- Package command: `.\tools\package.ps1`.
- Signing key: `%USERPROFILE%\.Garmin\ConnectIQ\developer_key.der`, present,
  contents not read.

## 3. Findings

Full records are in `findings-ledger.md`. Severity follows the shared standard.

| ID | Severity | Status | Finding |
|---|---|---|---|
| DISC-001 | High | Confirmed | App folder is untracked in Git; no commits, tag, remote, or `.gitignore` |
| SEC-001 | High | Confirmed | Signing key backup is unchecked and unverified |
| INFRA-001 | High | Confirmed | Store listing and assets are incomplete |
| TEST-001 | High | Not Verifiable | Physical FR165, touch, buttons, ActivityMonitor, run history, reboot, soak not tested |
| PERF-001 | High | Not Verifiable | Battery and peak memory are not measured |
| CODE-001 | High | Confirmed | `package.ps1` can ship a `Preview.ON=true` build |
| DEP-001 | Medium | Confirmed | SDK is not pinned and there is no CI/clean-checkout build |
| GOV-001 | Medium | Confirmed | Release ownership, key custody, and store account process are not documented |
| PRIV-001 | Medium | Confirmed | No in-app or store privacy note for activity/run data |
| PRIV-002 | Medium | Suspected | Mushroom art license/provenance is not documented |
| FUNC-001 | Medium | Confirmed | ActivityMonitor/UserProfile failures are swallowed; user gets no status |
| FUNC-002 | Medium | Confirmed | Corrupt save and backup fall back to defaults with no recovery message |
| TEST-002 | Medium | Confirmed | No E2E, UI interaction, or UAT coverage; 22 unit tests only |
| A11Y-001 | Medium | Not Verifiable | 12 px dense text and sub-44 px visual targets are accepted platform exceptions; sunlight readability untested |
| MON-001 | Low | Confirmed | No crash or error telemetry; no post-release monitoring path |
| REP-001 | Low | Confirmed | Release checklist says 11 audit screenshots; 12 exist |
| CODE-002 | Low | Confirmed | Preview QA states are compiled into the production package (dormant) |
| DEP-002 | Low | Confirmed | Python/Pillow generator tooling is not version-pinned |
| INFO-001 | Informational | Confirmed | Offline design: no network, no account, no third-party data transfer |
| INFO-002 | Informational | Confirmed | Build 0 warnings, 22/22 tests, signed package present |

### Confirmed top blockers

#### DISC-001: No source history for the app

- **Evidence:** `git status --short .` returns `?? ./`; `git log -- .` returns no
  app commits; no `.gitignore` exists.
- **Impact:** no source rollback, no tag matching the signed package, no clean
  checkout, and no evidence that the uploaded package came from this exact
  source tree.
- **Fix:** initialize/commit the app, add `.gitignore` for `bin`, `preview.prg`,
  `run-out.txt`, and temporary captures, tag `v1.0.0`, push to a protected remote.

#### SEC-001: Signing key backup not verified

- **Evidence:** `docs/RELEASE-CHECKLIST.md` line 18 is unchecked. The key file is
  present; its contents were not read.
- **Impact:** if the key is lost, the developer cannot ship updates under the same
  app identity. This is an update-continuity blocker.
- **Fix:** back up the key in two secure offline locations, record a masked
  checksum, and test signing with a restored copy.

#### INFRA-001: Store package is not store-ready

- **Evidence:** `docs/RELEASE-CHECKLIST.md` store section, all items unchecked:
  title, descriptions, What's New, category, cover 500 x 500, hero 1440 x 720,
  screenshots, privacy note, disclaimer, font attribution, trademark.
- **Impact:** the app cannot be submitted as a complete store listing.
- **Fix:** produce store copy and assets, verify dimensions, add privacy and
  fictional-mushroom notes, check the name, and review the portal checklist.

#### TEST-001 and PERF-001: Physical evidence missing

- **Evidence:** `docs/RELEASE-CHECKLIST.md` real-device items are unchecked;
  `docs/FINAL-REPORT.md` says "physical device pass pending"; the 22 tests run
  in the simulator; no battery, peak-memory, or soak numbers exist.
- **Impact:** ActivityMonitor units and deltas, run-history rewards, touch/button
  mapping, save after reboot, and AMOLED readability are unproven on hardware.
- **Fix:** complete a scripted physical pass with real step/run data, close and
  reopen the app, reboot the watch, roll over a day, measure battery for 10
  minutes, record peak memory, and run a 30-minute soak.

#### CODE-001: Preview mode can be shipped

- **Evidence:** `source/Preview.mc` is `ON = false` now, but `tools/package.ps1`
  and `tools/build.ps1` do not assert it. `source/App.mc` applies preview data
  when `Preview.ON` is true; `GameEngine.save` returns without saving in preview.
  A capture interrupted before the `finally` block can leave `ON = true`.
- **Impact:** a store package could boot into seeded preview data and never save.
- **Fix:** make the package script fail unless `Preview.ON` is false, or move
  preview into a separate source set/build flavor. Add a release test.

## 4. What is working

- Two-device build: fr165 and fr165m, 0 warnings.
- 22/22 unit tests: EP math, caps, negative deltas, deterministic RNG, save
  checksum, missing-key migration, v1 currency migration, sprites, layout,
  species/rarity, encounter types, biome unlock, hidden species, magnifier,
  content counts, EP cap, Compass hints, variant type.
- Signed package with both devices and `manifest.sig2`.
- Offline privacy posture: no network, account, cloud, GPS, ads, or IAP.
- Local save with checksum, backup, v1 to v2 migration, reset.
- 60 species, 5 biomes, 12 per biome, 4 gear, 20 decor, 7 surfaces plus overlays.
- Night Forest UI and hard pixel primitives are implemented and re-audited.
- Documentation is extensive and mostly accurate.

## 5. Evidence summary

| Evidence | Result |
|---|---|
| `tools/build.ps1` | BUILD SUCCESSFUL, fr165 and fr165m, 0 warnings |
| `tools/build.ps1 -Test` | 22 passed, 0 failed, 0 errors |
| `bin/MushroomTales-v1.0.0.iq` | 179,396 bytes, signed |
| `bin/MushroomTales-fr165.prg` | 309,100 bytes |
| `source/Preview.mc` | `ON = false`, but no package guard |
| `git status --short .` | app folder untracked |
| `git log -- .` | no app commits |
| `.gitignore` | absent |
| Signing key | present, backup unverified |
| Store checklist | store section unchecked |
| Physical checklist | unchecked |
| Privacy note | unchecked |
| Art license | no license file in `Referensi Design Baru`; font OFL present |

## 6. Verdict

**NOT READY.**

The simulator build and unit-tested game logic are stable. Production launch is
blocked by missing source control/release provenance, unverified key backup,
incomplete store assets, unverified physical behavior, unmeasured battery and
memory, and the absent preview release guard.

**Audit completed:** yes, for the simulator, repository, source, and documentation.
**Tests passed:** yes, the 22 tests that were run.
**Production ready:** no.

## 7. Conditions for READY WITH CONDITIONS

After the High findings are resolved, the app can move to READY WITH CONDITIONS
with these conditions:

1. Git repository, commit, tag, remote, and clean-checkout build proven.
2. Signing key backed up and restore-tested.
3. Store listing and assets complete.
4. Physical pass completed, including battery, memory, ActivityMonitor, run
   history, reboot, and soak.
5. Preview guard added and verified.
6. CI or documented pinned SDK build.
7. Privacy note and art license/trademark resolved.

Medium findings (permission failure feedback, corrupt-save message, E2E/UAT,
governance, monitoring) can be scheduled after launch only if the owner accepts
the risk in writing.

## 8. Limitations

- No physical hardware access.
- No Garmin developer portal or store account access.
- No signing-key backup access.
- No art license or trademark documentation.
- Screenshots are simulator captures, not store-ready assets.
- No runtime ActivityMonitor or UserProfile data was available.
- No battery, memory, or soak measurements.

No secrets or personal data are included in this report. The key file was only
checked for presence, not read.

## 9. Multi-device addendum (29 November 2026)

A follow-up compatibility check is in `audit-output/device-compatibility.md`.

- 20 device profiles build with 0 errors; 12 have launcher-icon size warnings.
- The layout is fixed at 390 x 390. 360, 416, 454, 260 and 218 screens clip or
  misalign the UI.
- fr255 (260 x 260) crashes on MycoDex with a watchdog timeout.
- Representative 390 devices render correctly in the simulator.
- The production manifest remains `fr165` and `fr165m`; the multi-device matrix
  is evidence, not a claim of store support.
- Physical device, battery, memory and store checks remain unverified.

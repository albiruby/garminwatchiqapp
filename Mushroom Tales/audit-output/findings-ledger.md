# MUSHROOM TALES: Findings Ledger

**Audit:** Production Readiness, 29 November 2026  
**Mode:** Audit-Only. No source code was modified.  
**Status values:** Confirmed, Suspected, Not Verifiable, Resolved, Deferred, Accepted Risk.

## DISC-001: App source is not tracked in Git

- **Category:** Discovery / governance / recovery
- **Severity:** High
- **Status:** Confirmed
- **Surface:** repository
- **Environment:** local `D:\Garmin` repo, app folder `Mushroom Tales`
- **Evidence:** `git status --short .` returns `?? ./`; `git log -- .` returns no app commits; `.gitignore` is absent.
- **Observed fact:** the entire app folder is untracked in the parent repository.
- **Impact:** no source rollback, no release tag matching the signed package, no clean-checkout build, no provenance for the uploaded `.iq`.
- **Reproduction:** run `git status --short .` and `git log -- .` in the app folder.
- **Suspected cause:** development happened outside version control; the parent repo has unrelated projects.
- **Recommended fix:** add `.gitignore`, commit the app, tag `v1.0.0`, push to a protected remote, and build from a clean checkout.
- **Verification:** `git status` clean, `git tag` contains `v1.0.0`, clean-checkout build succeeds, package hash recorded.

## SEC-001: Signing key backup is unverified

- **Category:** Security / release continuity
- **Severity:** High
- **Status:** Confirmed
- **Surface:** release process
- **Evidence:** `docs/RELEASE-CHECKLIST.md` line 18 is unchecked. The key path exists; its contents were not read.
- **Observed fact:** the signing key is present on this machine, but no backup or restore evidence exists.
- **Impact:** losing the key prevents updates under the same app identity.
- **Reproduction:** inspect the release checklist and key path presence.
- **Suspected cause:** not yet backed up.
- **Recommended fix:** copy the key to two secure offline locations, record a masked checksum, and test signing with a restored copy.
- **Verification:** restore test signs a build successfully; backup owner and date recorded.

## INFRA-001: Store listing and assets are incomplete

- **Category:** Infrastructure / launch
- **Severity:** High
- **Status:** Confirmed
- **Surface:** Garmin Connect IQ Store
- **Evidence:** `docs/RELEASE-CHECKLIST.md` store section lines 53-63: title, descriptions, What's New, category, cover, hero, screenshots, privacy note, disclaimer, font attribution, trademark, portal review are all unchecked.
- **Observed fact:** the signed package exists, but the store listing package does not.
- **Impact:** the app cannot be submitted as a complete store product.
- **Recommended fix:** produce the store copy and assets, verify dimensions, add privacy and fictional-mushroom notes, check the name, and complete the portal review.
- **Verification:** store draft contains all items; asset dimensions and copy checked; portal checklist complete.

## TEST-001: Physical device behavior is unverified

- **Category:** Testing / acceptance
- **Severity:** High
- **Status:** Not Verifiable
- **Surface:** physical FR165 and FR165m
- **Evidence:** `docs/RELEASE-CHECKLIST.md` real-device items lines 21-29 are unchecked; `docs/FINAL-REPORT.md` says physical device pass pending.
- **Observed fact:** the app is tested in the simulator only.
- **Impact:** touch and all five buttons, ActivityMonitor steps/distance/active minutes, run-history bonuses, save after reboot/day rollover, and empty/full states are unproven on hardware.
- **Recommended fix:** run a scripted physical pass with real step and run data, close/reopen the app, reboot the watch, roll over a day, and record results.
- **Verification:** signed checklist with device, firmware, date, and observations.

## PERF-001: Battery and peak memory are unmeasured

- **Category:** Performance / platform
- **Severity:** High
- **Status:** Not Verifiable
- **Surface:** physical FR165
- **Evidence:** release checklist lines 25-26; final report "battery and peak memory not measured".
- **Observed fact:** the 4 fps Forest timer, run sprites, and save writes have no hardware measurements.
- **Impact:** a battery drain or memory spike could surface only on the watch.
- **Recommended fix:** measure a 10-minute session, peak memory while opening MycoDex, Gear & Decor, and an encounter, and run a 30-minute soak.
- **Verification:** numbers recorded against the target and compared with a baseline.

## CODE-001: Preview mode can be shipped

- **Category:** Release safety / build
- **Severity:** High
- **Status:** Confirmed
- **Surface:** build and package
- **Evidence:** `source/Preview.mc` is `ON = false` now; `tools/package.ps1` and `tools/build.ps1` do not assert it; `source/App.mc` applies `applyPreview` when `Preview.ON`; `source/logic/GameEngine.mc` skips saving in preview.
- **Observed fact:** a capture process interrupted before its `finally` block can leave `Preview.ON` true, and the package script would still build a signed `.iq`.
- **Impact:** a store package could boot with seeded data and never save.
- **Recommended fix:** make `package.ps1` fail unless `Preview.ON` is false, or separate preview code into a test-only source set; add a release check.
- **Verification:** package script rejects a temporary `ON = true` source and accepts production source.

## DEP-001: SDK is not pinned and CI is absent

- **Category:** Dependencies / build / CI
- **Severity:** Medium
- **Status:** Confirmed
- **Evidence:** `tools/build.ps1` and `tools/package.ps1` read `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg`; current compiler 9.3.0; no `.github/workflows`; no SDK version file.
- **Observed fact:** builds depend on the developer machine's currently selected SDK.
- **Impact:** a future SDK change can alter behavior or break the build; release reproducibility is unproven.
- **Recommended fix:** pin the SDK version in docs/scripts, add a clean-checkout build script or CI, and record the compiler version in the release report.
- **Verification:** clean checkout builds with the pinned SDK and the recorded version.

## GOV-001: Release ownership and key custody are undocumented

- **Category:** Governance
- **Severity:** Medium
- **Status:** Confirmed
- **Evidence:** README credits the font only; no owner/contact, store account, key custodian, or release approver is documented.
- **Observed fact:** the release process is a solo, local workflow with no named owner or rollback authority.
- **Impact:** handoff, key recovery, and incident response are unclear.
- **Recommended fix:** document the owner, backup owner, store account, key custodian, release approver, and rollback procedure.
- **Verification:** a one-page ownership and release runbook exists.

## PRIV-001: Activity and run data privacy note is missing

- **Category:** Privacy / legal
- **Severity:** Medium
- **Status:** Confirmed
- **Evidence:** `manifest.xml` requests `UserProfile`; `source/platform/ActivityAdapter.mc` reads steps, distance, active minutes, and run history; the app stores derived values locally. `docs/RELEASE-CHECKLIST.md` line 58 privacy note is unchecked.
- **Observed fact:** the app has a strong offline design but no in-app/store privacy note explaining local activity use.
- **Impact:** users may not know why activity permission is requested; store review may require disclosure.
- **Recommended fix:** add a short Settings/onboarding note and a store privacy note: activity and run history stay on the watch, no network, no account.
- **Verification:** note appears in app and store draft; no claim of external transmission.

## PRIV-002: Mushroom art license/provenance not documented

- **Category:** Legal / asset provenance
- **Severity:** Medium
- **Status:** Suspected
- **Evidence:** `Referensi Design Baru/Design Mushrooms/manifest.json` has no license field; no license/attribution file was found in the reference pack. `fonts/src/OFL.txt` covers only the font.
- **Observed fact:** the shipped sprites are derived from the provided masters, but ownership/license is not recorded.
- **Impact:** store review or a rights dispute could block distribution.
- **Recommended fix:** confirm the owner created or licensed the art; record the license/attribution; keep the source pack and generation tool.
- **Verification:** written rights statement or license file in the project.

## FUNC-001: Activity failures are silent

- **Category:** Functionality / error state
- **Severity:** Medium
- **Status:** Confirmed
- **Evidence:** `source/platform/ActivityAdapter.mc` lines 35-50, 51-67, and 76-89 catch exceptions and return zeros/empty arrays; no UI status is set.
- **Observed fact:** if ActivityMonitor or UserProfile permission is unavailable, the app silently stops earning EP or run bonuses.
- **Impact:** the player may think the game is broken.
- **Recommended fix:** detect empty/denied data once and show a Settings/Forest status note; keep the game playable.
- **Verification:** simulator/permission test shows the status message; normal path unaffected.

## FUNC-002: Corrupt save resets without a message

- **Category:** Functionality / error state / data recovery
- **Severity:** Medium
- **Status:** Confirmed
- **Evidence:** `source/platform/SaveManager.mc` lines 181-191 returns `null` if both primary and backup fail verification; `source/logic/GameEngine.mc` lines 101-104 falls back to defaults; `App.onStart` shows onboarding.
- **Observed fact:** a corrupt primary and backup silently discards progress and starts onboarding.
- **Impact:** the user sees unexplained progress loss.
- **Recommended fix:** keep a raw recovery copy or show a one-time "save could not be read, starting a new forest" card; add a corruption test.
- **Verification:** test simulates corrupt keys and observes the message/recovery.

## TEST-002: No E2E, UI interaction, or UAT coverage

- **Category:** Testing
- **Severity:** Medium
- **Status:** Confirmed
- **Evidence:** `test/GameTests.mc` contains 22 unit tests; no E2E/UI test folder; no physical UAT; screenshots are visual states only.
- **Observed fact:** core math and data are tested; complete flows and hardware integration are not.
- **Impact:** regressions in navigation, purchase, encounter, save/reboot, and permission flows could ship.
- **Recommended fix:** add a manual UAT script and, where possible, scripted UI taps; run on device.
- **Verification:** UAT checklist signed; findings closed.

## A11Y-001: Dense text and target sizes need physical confirmation

- **Category:** Accessibility / platform
- **Severity:** Medium
- **Status:** Not Verifiable
- **Evidence:** `docs/UI-UX-REAUDIT.md` documents 12 px PixS and visual targets below 44 px as wearable platform exceptions; physical sunlight readability is untested.
- **Observed fact:** the app meets the 24 px WCAG 2.2 target floor and uses physical buttons, but real readability and tap accuracy are unmeasured.
- **Impact:** some users may struggle outdoors or with small targets.
- **Recommended fix:** physical readability check; consider a larger-text option or slightly taller rows if needed.
- **Verification:** physical test results; no regression to layout.

## MON-001: No post-release monitoring

- **Category:** Monitoring / operations
- **Severity:** Low
- **Status:** Confirmed
- **Evidence:** no network, analytics, crash reporting, or logging path in source; only local toasts and store review.
- **Observed fact:** after release, there is no telemetry or alert channel.
- **Impact:** defects are discovered only through store reviews or user reports.
- **Recommended fix:** for an offline app, monitor store reviews and keep a local debug log option; add crash reporting only if the platform supports it and privacy allows.
- **Verification:** documented monitoring owner and routine.

## REP-001: Release checklist screenshot count is stale

- **Category:** Reporting / documentation
- **Severity:** Low
- **Status:** Confirmed
- **Evidence:** `docs/RELEASE-CHECKLIST.md` line 44 says 11 edge-state screenshots; `docs/audit/` contains 12.
- **Observed fact:** the checklist count does not match the evidence folder.
- **Impact:** minor audit trail inconsistency.
- **Recommended fix:** update the count and list the 12 states.
- **Verification:** checklist matches the folder.

## CODE-002: Preview QA states are compiled into production

- **Category:** Code hygiene / release
- **Severity:** Low
- **Status:** Confirmed
- **Evidence:** `source/App.mc` lines 18-77 contain preview state branches; `source/Preview.mc`; `tools/audit-capture.ps1` uses them.
- **Observed fact:** dormant preview code is part of the signed package.
- **Impact:** extra code and a latent release risk; no runtime effect with `ON = false`.
- **Recommended fix:** separate preview code into a test source set or strip it in the release build.
- **Verification:** release package has no preview branches; screenshots still generated by the QA build.

## DEP-002: Generator tooling is not version-pinned

- **Category:** Dependencies / reproducibility
- **Severity:** Low
- **Status:** Confirmed
- **Evidence:** `tools/gen-sprites.py`, `tools/gen-bushes.py`, `tools/make-fonts.py`, and `tools/make-palette.py` require Python/Pillow; no requirements file or version record.
- **Observed fact:** generated assets are committed, so the app build does not need Python, but regeneration is environment-dependent.
- **Impact:** regenerating sprites/fonts may differ on another machine.
- **Recommended fix:** add a `requirements.txt` or documented Python/Pillow versions; record the generator hash.
- **Verification:** regenerate on a clean machine and compare outputs.

## Positive observations

- **INFO-001:** Offline: no network, account, cloud, ads, IAP, or third-party data transfer.
- **INFO-002:** Build 0 warnings, 22/22 tests, signed `.iq` 179,396 bytes, both fr165 and fr165m.
- **INFO-003:** Save v1 to v2 migration with checksum and backup is implemented and tested.
- **INFO-004:** 7 surfaces, 60 species, 5 biomes, 4 gear, 20 decor, 10 final and 12 audit screenshots are present.

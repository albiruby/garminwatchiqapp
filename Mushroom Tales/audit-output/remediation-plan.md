# MUSHROOM TALES: Remediation Plan

**Audit verdict:** NOT READY for store launch  
**Current release:** signed `.iq` 179,396 bytes, build 0 warnings, 22/22 tests  
**Mode:** Audit-Only. No remediation has been executed. Approval required before code, build, store, or key actions.

## 1. Launch blockers

### R-01: Put the app under version control

**Addresses:** DISC-001, GOV-001  
**Owner:** project owner  
**Priority:** P1, launch blocker  
**Actions:**

1. Add `.gitignore` for `bin/`, `*.prg`, `*.debug.xml`, `preview.prg`,
   `run-out.txt`, temporary captures, and local SDK paths.
2. Commit the app source, tests, tools, docs, resources, font license, and
   generated data.
3. Tag the exact signed package source as `v1.0.0`.
4. Push to a protected remote; require a clean checkout build before store upload.
5. Record the package hash and commit hash in the release report.

**Acceptance criteria:** clean checkout builds both devices, 22/22 tests pass,
tag `v1.0.0` exists, package hash matches the tag.  
**Rollback:** previous tag and package remain available.

### R-02: Back up the signing key

**Addresses:** SEC-001  
**Owner:** project owner  
**Priority:** P1, launch blocker for updates  
**Actions:**

1. Copy `developer_key.der` to two secure offline locations.
2. Record a masked fingerprint and backup date.
3. Restore one copy to a temporary path and sign a test package.
4. Document the key custodian and recovery procedure.

**Acceptance criteria:** restored key signs a package; no key material in the
repo, reports, or chat.  
**Rollback:** keep the original key untouched.

### R-03: Add a preview-build guard

**Addresses:** CODE-001  
**Owner:** build engineer  
**Priority:** P1, release safety  
**Actions:**

1. In `tools/package.ps1`, fail if `source/Preview.mc` does not contain
   `const ON = false` or if any preview state is enabled.
2. Better: move preview code to a test-only source set and keep production
   source free of `applyPreview` branches.
3. Add a package test that tries a temporary `ON = true` source and expects a
   non-zero exit.

**Acceptance criteria:** production package cannot be produced with preview on;
release package contains no preview seed data.  
**Rollback:** revert the guard only with a new release review.

### R-04: Complete physical device validation

**Addresses:** TEST-001, PERF-001, A11Y-001  
**Owner:** QA / project owner  
**Priority:** P1, launch blocker  
**Actions:**

1. Sideload the signed `.iq` on FR165 and FR165m.
2. Test touch and all five buttons on every surface.
3. Walk and run with real ActivityMonitor and UserProfile history; verify EP,
   tickets, run bonuses, pity, save, and day rollover.
4. Close/reopen, reboot the watch, and verify the save checksum and backup.
5. Measure 10-minute battery, peak memory while opening MycoDex, Gear, and an
   encounter, and a 30-minute soak.
6. Check sunlight readability, night mode, and low animation.
7. Record device model, firmware, date, and results.

**Acceptance criteria:** no crash, no data loss, EP math matches the spec,
battery/memory within the project budget, and all screens usable.  
**Rollback:** previous package or store version.

### R-05: Finish store assets and listing

**Addresses:** INFRA-001  
**Owner:** project owner  
**Priority:** P1, launch blocker  
**Actions:**

1. Write EN and ID short/long descriptions and What's New 1.0.0.
2. Produce cover 500 x 500, hero 1440 x 720, and four to six store screenshots
   from the final build.
3. Add the privacy note: activity and optional run history stay on the watch;
   no network, account, or cloud.
4. Add the fictional-mushroom disclaimer and Pixelify Sans OFL attribution.
5. Check "Mushroom Tales" name/trademark.
6. Complete the Garmin developer portal checklist.

**Acceptance criteria:** store draft complete, dimensions correct, claims match
the implementation, portal review done.  
**Rollback:** keep the store draft unpublished.

### R-06: Pin the SDK and prove a clean build

**Addresses:** DEP-001  
**Owner:** build engineer  
**Priority:** P1, recommended before launch  
**Actions:**

1. Record Connect IQ SDK 9.3.0 and compiler version in the README and release
   report.
2. Add a clean-checkout build script or CI job that installs the pinned SDK,
   builds both devices, runs 22 tests, and signs or verifies the package.
3. Store the build log and package hash.

**Acceptance criteria:** clean checkout build and test pass with the pinned SDK.  
**Rollback:** previous SDK/package.

## 2. Post-launch or scheduled

| Item | Addresses | Priority | Action |
|---|---|---|---|
| Privacy note in app | PRIV-001 | P2 | Add a Settings/onboarding line about local activity data |
| Art license | PRIV-002 | P2 | Confirm and record ownership/license for the mushroom pack |
| Activity failure status | FUNC-001 | P2 | Detect unavailable activity/history and show a non-blocking note |
| Corrupt save message | FUNC-002 | P2 | Preserve a raw copy or show "save could not be read" |
| UAT and interaction tests | TEST-002 | P2 | Scripted physical flow test and sign-off |
| Monitoring routine | MON-001 | P3 | Watch store reviews and keep a local debug path |
| Docs screenshot count | REP-001 | P3 | Update 11 to 12 in the release checklist |
| Preview code separation | CODE-002 | P3 | Remove QA branches from the release source set |
| Tool pinning | DEP-002 | P3 | Add Python/Pillow versions to the docs |
| Changelog | GOV-001 | P3 | Add a versioned changelog |

## 3. Verification sequence

1. Fix R-01, R-02, R-03.
2. Build from a clean checkout with the pinned SDK.
3. Run 22 tests and a physical pass.
4. Produce store assets and privacy note.
5. Re-run this audit's High checks.
6. Re-audit touched areas and update the ledger.
7. Only then change the verdict to READY WITH CONDITIONS or READY.

## 4. Rollback strategy

- Keep the previous signed `.iq` and Git tag available.
- Keep the signing-key backups offline and tested.
- Do not overwrite the only copy of the app save format; keep v2 migration tests.
- If a store update fails, restore the previous store version and package.
- If a physical test reveals a blocker, stop the release; do not ship with a
  known High finding.

## 5. Approval gate

No remediation has been performed. The next step requires explicit approval to
enter Remediation Mode, with the scope limited to the approved finding IDs.

Recommended first approval batch: **DISC-001, SEC-001, CODE-001, DEP-001**
because they are release-process fixes that do not change game behavior. The
physical pass and store assets need the owner's device and store access.

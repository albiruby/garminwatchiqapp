# MUSHROOM TALES: Coverage Matrix

**Audit:** Production Readiness, 29 November 2026  
**Mode:** Audit-Only  
**Project type:** Garmin Connect IQ watch app, Monkey C, local-only

## 1. Domain disposition

All 99 production-readiness domains were triaged. A = applicable and examined,
N/A = not applicable, NV = applicable but not verifiable in this environment.

| Part | Domains | Status | Reason / evidence |
|---|---|---|---|
| Discovery | 1-4 | A | inventory, requirements, docs, Git checked |
| Codebase / architecture | 5-6 | A | Monkey C modules, state, platform boundaries |
| Framework-specific code | 7-9 | N/A | no Next.js, React, or TypeScript |
| Design system / UI code | 10-11 | A | palette, UIKit, screens, 10+12 screenshots |
| Dependencies / build | 12-13 | A | SDK 9.3.0, builds, package, generated assets |
| CI/CD | 14 | NV | no workflow or CI configuration found |
| Security architecture | 15 | A | offline, local save, no API/network |
| Secrets / credentials | 16 | A | no secrets in repo; signing key outside repo, backup unverified |
| Auth / authorization | 17 | N/A | no accounts, roles, or login |
| Application / API security | 18 | A | local app, no API; input is platform activity data |
| Input / output security | 19 | A | numeric activity parsing, no HTML/SQL/shell |
| Browser/HTTP security | 20 | N/A | no browser or HTTP layer |
| Infrastructure/deploy security | 21 | A | signing key, `.iq`, store process |
| Supply chain | 22 | A | no third-party runtime packages; font OFL; art provenance open |
| Privacy / personal data | 23 | A | activity/run data read locally; privacy note missing |
| Legal / compliance | 24 | A | font license present; art/trademark unresolved |
| CMS / Sanity | 25-32 | N/A | no CMS, dataset, or content API |
| Navigation / functional | 33-34 | A | 7 surfaces + 2 overlays; 22 unit tests; screenshots |
| Forms / external integration | 35-36 | N/A | no forms, network, or external service |
| UX | 37 | A | UI/UX audit and re-audit; physical pending |
| Accessibility | 38 | A/NV | contrast and layout checked; physical readability unverified |
| Responsive / cross-browser | 39 | A/NV | fixed 390 x 390 watch; no browser matrix |
| Web performance | 40-41 | N/A | no web pages or media delivery |
| Font/rendering performance | 42 | A/NV | baked fonts and sprites; hardware timing unmeasured |
| JS/bundle performance | 43 | N/A | no JavaScript bundle |
| Backend/data performance | 44 | N/A | no backend |
| Caching/CDN | 45 | N/A | no CDN |
| SEO / structured data / content SEO | 46-48 | N/A | not a web property |
| Internationalization | 49 | A | English UI; store EN/ID planned |
| Hosting/DNS/SSL | 50-52 | N/A | Garmin store distribution, no domain |
| Vercel configuration | 53 | N/A | no Vercel |
| Environment configuration | 54 | A | local SDK/key path; not pinned |
| Deployment strategy | 55-56 | A | signed `.iq`, version 1.0.0; store assets missing |
| Monitoring architecture | 57-64 | A/NV | no telemetry; local app; store review only |
| Backup / restore / DR | 65-67 | A | local save backup; source/key backup gaps |
| Rollback / incident | 68-69 | A/NV | package can be rebuilt; no source tag/key backup |
| Cost / billing | 70 | N/A | no hosting or paid runtime |
| Resource usage | 71 | A/NV | package 179 KB, PRG 309 KB; memory unmeasured |
| Scalability / capacity | 72-73 | A/NV | single-user local app; no load test needed |
| Maintenance | 74-78 | A | docs, generators, SDK update path |
| Ownership / access | 79 | A | no documented owner/key custodian |
| Technical debt | 80 | A | preview code, SDK pin, docs counts |
| Testing strategy / unit | 81-82 | A | 22 unit tests |
| Integration / E2E / visual | 83-85 | A/NV | no integration/E2E; visual screenshots only |
| Security / performance testing | 86-87 | NV | no device security/performance testing |
| Smoke / UAT | 88-89 | A/NV | simulator smoke; no physical UAT |
| Audit methodology / risk / evidence / coverage / remediation / verdict | 90-95 | A | this report and ledger |
| Audit modes / execution / safety / verification | 96-99 | A | Audit-Only, no source changes |

## 2. Surface coverage

| Surface | States checked | Evidence | Result |
|---|---|---|---|
| Forest | default, no tickets, full decor, night, empty | 5 screenshots + source | inspected |
| Encounter Quick | default, rare modifier | screenshot + source | inspected |
| Encounter Pick | default, timed glow, no glow | screenshot + source | inspected |
| Field Note | new species, long name, duplicate/variant | 2 screenshots + source | inspected |
| MycoDex | page 1, page 2, detail, sealed, unknown, variant | 3 screenshots + source | inspected |
| Gear & Decor | default, decor selected, all-owned blessing | 2 screenshots + source | inspected |
| Biomes | default, locked selected | 2 screenshots + source | inspected |
| Settings | default, reset selected | 2 screenshots + source | inspected |
| Menu overlay | default | screenshot | inspected |
| Onboarding | step 1, step 3 | 2 screenshots | inspected |
| Physical FR165 | touch, buttons, sunlight, activity, battery, memory, soak | none | blocked |

## 3. Checks actually run

| Check | Result | Evidence |
|---|---|---|
| Build fr165 | PASS, 0 warnings | build output |
| Build fr165m | PASS, 0 warnings | build output |
| Unit tests | 22/22 PASS | test output |
| Signed package | present, 179,396 bytes | `bin/MushroomTales-v1.0.0.iq` |
| Git status | app folder untracked | `git status` |
| Git history | no app commits | `git log -- .` |
| `.gitignore` | absent | filesystem |
| Secret scan | no committed secrets found; key path only | source/docs scan |
| Package key check | `dev_key.pub` present; no private key | `.iq` listing |
| Activity units | `ActivityMonitor.Info.distance` cm; run history m | SDK docs |
| Smooth primitive scan | no runtime rounded/ellipse calls | source scan |
| Contrast | all key text passes; tag exceptions documented | computed |
| Physical validation | not run | no device access |
| Battery / memory / soak | not run | no device access |
| Store portal | not inspected | no access |
| CI / clean checkout | not run | no CI or clean copy |

## 4. Verification accounting

| Finding class | Count | Verified | Not verified |
|---|---:|---:|---:|
| Confirmed code/process findings | 14 | 14 | 0 |
| Suspected findings | 1 | 0 | 1 |
| Not Verifiable findings | 3 | 0 | 3 |
| Positive observations | 4 | 4 | 0 |
| Critical findings | 0 | 0 | 0 |
| High findings | 6 | 4 | 2 |
| Medium findings | 8 | 6 | 2 |
| Low findings | 4 | 4 | 0 |

High findings not verifiable: TEST-001 (physical behavior) and PERF-001
(battery/memory). High findings confirmed: DISC-001, SEC-001, INFRA-001,
CODE-001. No Critical finding was confirmed.

## 5. Evidence limitations

- The simulator is not the physical watch.
- Visual screenshots prove pixels, not ActivityMonitor, touch, haptics, battery,
  or memory.
- No Garmin portal, store account, or signing-key backup was available.
- No art license or trademark record was found.
- No runtime ActivityMonitor or UserProfile data was available.
- The parent repository contains unrelated projects; the app folder is untracked.

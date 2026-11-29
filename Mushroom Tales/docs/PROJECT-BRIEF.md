# MUSHROOM TALES: Project Brief

## 1. Pitch

A cozy pixel-art night forest on your wrist. Walk, run, or simply live, and the
forest turns your daily movement into Expedition Points. Spend tickets to meet
fantasy mushrooms, fill the MycoDex, grow a small garden, and open five biomes.
The game is fully playable without exercise; activity only makes progression
richer.

## 2. Intake answers

| Question | Answer |
|---|---|
| Genre | Cozy collection / exploration, idle-friendly |
| Fantasy | A field keeper cataloguing bioluminescent fantasy mushrooms |
| Platforms | Garmin Connect IQ device app |
| Devices | Forerunner 165 and Forerunner 165m |
| View | Dark forest diorama with a bright garden island, round 390 x 390 screen |
| Team | Solo developer, AI-assisted implementation |
| Goal | Complete, shippable v1.0, not a prototype |
| Monetization | None. No ads, no IAP, no account, no network |
| Session | 30 to 90 seconds per visit |
| Input | Touch and five physical buttons |

## 3. Design pillars

1. **The forest is the screen.** The home view is a living garden, not a dashboard.
2. **Every movement counts.** Steps, distance and active minutes become EP.
3. **No hard failure.** A wrong Pick answer only reduces the bonus.
4. **Collection is the reward.** Discovery, lore, garden growth and biome
   completion drive play.
5. **Small and honest.** Offline, local-only, no fabricated claims, no dark patterns.

## 4. Core loop

1. Open the app. Daily activity is converted to EP.
2. EP fills the active biome trail and earns encounter tickets.
3. Spend a ticket, meet a mushroom, record it in the MycoDex.
4. Earn Coins; buy passive gear and auto-placed garden decorations.
5. Complete a trail, unlock the next biome, repeat.

## 5. Scope

### v1.0 in scope

- 7 surfaces: Forest, Encounter, Field Note, MycoDex, Gear & Decor, Biomes,
  Settings. Menu and specimen detail are overlays.
- 5 biomes, 60 species (50 launch, 10 hidden), 12 species per biome, 5 rarity tiers.
- 2 encounter types (Quick Find, Pick 1 of 3) plus an 8% Rare modifier.
- MycoDex 3 x 2 grid, two pages per biome, cream specimen overlay.
- 4 passive equipment items, 20 auto-placed garden decorations.
- Coins as the only currency. No XP, levels, quests, achievements, Spore Lab or
  Sanctuary slots.
- ActivityMonitor EP plus run-history bonuses (tickets, pity, Coins only).
- Local save with checksum and backup, v1 currency migration, 3-card onboarding.
- Night Forest pixel-art style, generated run sprites, English UI.

### Out of scope

- Breeding or genetics, real-time weather, GPS or maps.
- Leaderboards, social features, phone sync, cloud saves.
- In-app purchases, ads, accounts, network calls.
- Reflex mini-games and strict timers.
- XP, levels, quests, achievements, recipes, Spore Lab, Sanctuary slots.

## 6. Technical decisions

| Decision | Choice |
|---|---|
| Language | Monkey C |
| App type | `watch-app` |
| minApiLevel | 4.2.0 |
| EP source | ActivityMonitor delta |
| Run history | Bonus only, never EP |
| Permission | `UserProfile` |
| Save | Versioned dictionary, checksum, full backup, v1 migration |
| Rendering | Generated 32x32 run sprites, shared 64-colour palette, 2x/3x/4x |
| Font | Pixelify Sans, baked BMFont |
| Test | `(:test)` suite, 19 tests |

## 7. Risks

| Risk | Mitigation |
|---|---|
| Bright garden on AMOLED costs power | Compact island, sparse ambient motion, dark surround, low-animation option |
| 60 species memory | Generated runs (64 KB source), decode-on-use byte arrays; no per-species bitmaps |
| Palette drift | One shared 64-colour sprite palette and one UI token module |
| Activity data quirks | Delta clamp, day rollover, backfill, forward-only markers |
| Run history unavailable | Graceful fallback to ActivityMonitor only |
| Save corruption | Checksum plus full backup; v1 fingerprint check before migration |
| Content volume | Data-driven tables, one list renderer, shared UI kit |
| Name collision | Check store and trademark before store assets |

## 8. Milestones

| Milestone | State |
|---|---|
| M0 scaffold and platform spike | Done |
| M1 engine, save, EP, tests | Done |
| M2 vertical slice | Done |
| M3 expedition, encounters, rarity | Done |
| M4 MycoDex, 3 biomes | Done |
| M5 gear, decor, minimal economy | Done |
| M6 Night Forest redesign, 60 generated sprites | Done |
| M7 full content, 5 biomes, 19 tests | Done |
| M8 polish, device pass, store | In progress: simulator verified, physical watch pending |

## 9. Skill chain used

- `game-dev-skills`: intake, pillars, core loop, milestone framing.
- `garmin-connect-iq-ultimate`: strict typing, `has` guards, flat arrays, storage,
  `:test` suite, device lifecycle, input delegate, pixel UI.
- `pixel-master` + `pixel-art-palette-color-specialist`: authentic pixel-art rules,
  palette ramps, value hierarchy, QA.
- `antislop`: purpose test, identity, contrast, verification, delivery gate.

## 10. Definition of done

Build succeeds on both devices with zero warnings, all tests pass, the simulator
loop works, the Night Forest palette and generated sprites are implemented, and
every screen is usable by touch and buttons. Physical-device battery and memory
measurements remain the final gate.

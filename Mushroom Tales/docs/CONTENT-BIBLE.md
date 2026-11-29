# MUSHROOM TALES - Content Bible v1.0

**Status:** Canonical species and biome reference for the Night Forest release
**Date:** 28 November 2026
**Scope:** v1.0, Forerunner 165 / 165m, offline-first

> **Gameplay model note:** The v1.0 Watch-First redesign ships a minimal game:
> seven surfaces (Forest, Encounter, Field Note, MycoDex, Gear & Decor, Biomes,
> Settings), menu and specimen overlays, two encounter types plus an 8% Rare
> modifier, and **Coins as the only currency**. XP, levels, quests, achievements,
> the Spore Lab, Sanctuary slots, recipes and the old multi-currency economy are
> **not implemented**. Sections below that describe those retired systems are
> historical planning notes. The species, biome, item, text and lore tables in
> this document remain the source of truth for names and content.

## 1. Locked decisions (v1.0)

| Decision | Value |
|---|---|
| Biomes | 5 |
| Species | 60: 50 launch + 10 hidden, 12 per biome |
| Rarity tiers | Common, Uncommon, Rare, Epic, Legendary |
| Encounter types | Quick Find, Pick 1 of 3; Rare is an 8% modifier |
| EP source | `ActivityMonitor` delta (steps, distance, active minutes) |
| Run history | Bonus only: tickets, pity, Coins; never EP |
| Currency | Coins only |
| Progression | MycoDex + biome trails + gear + garden; no XP or levels |
| Equipment | 4 passive items |
| Decorations | 20, auto-placed in the garden |
| Top-level surfaces | 7; menu and specimen detail are overlays |
| Onboarding | 3 cards |
| Art | Night Forest pixel art + 5 biome palettes |
| Sprites | Generated 32x32 run data, shared 64-colour palette, 2x/3x/4x |
| UI language | English; store listing EN + ID |
| Target session | 30-90 seconds |

---

## 2. Content counts

| Content | Count | Notes |
|---|---:|---|
| Biomes | 5 | Mosswood, Glowcap, Rainroot, Emberbark, Moonveil |
| Species | 60 | 50 launch, 10 hidden |
| Common | 24 | 19 at launch |
| Uncommon | 15 | 10 at launch |
| Rare | 10 | all at launch |
| Epic | 6 | all at launch |
| Legendary | 5 | all at launch |
| Encounter types | 4 + rare | Rare is a modifier, not a fifth interaction |
| Spore Lab recipes | 10 | fixed combinations |
| Daily quests | 12 | 3 drawn per day |
| Weekly quests | 8 | 3 drawn per week |
| Achievements | 25 | badges + Spore Dust |
| Equipment | 4 | passive effects |
| Decorations | 20 | cosmetic |
| Sanctuary slots | 12 | 4 × 3 grid |
| Onboarding screens | 5 | first launch only |

---

## 3. Data schema

### 3.1 Species

```
id:        "MOS-01"          // biome prefix + number
name:      "Mossbell"
biome:     0                 // 0..4
rarity:    0                 // 0 Common .. 4 Legendary
cap:       BELL              // BELL, ROUND, CONE, FLAT, SHELF, CLUSTER, PUFF, LANTERN, CROWN, VEIL
stem:      CURVED            // STRAIGHT, CURVED, BULB, SPLIT, ROOT, NONE
palette:   [0xFF654F, 0xFFF1C2, 0x38CDBB]   // cap, stem, glow/accent
habitat:   MOSS              // MOSS, BARK, STONE, CAVE, WATER, MUD, ASH, MOON
discovery: STARTER           // STARTER, EP100, EP250, EP400, NIGHT, BIOME_CLEAR, RARE
variant:   NOCTURNAL         // NONE, NOCTURNAL, SEASONAL
launch:    0                 // 0 = launch pool, 1 = hidden after biome completion
lore:      "..."             // one sentence, fictional
```

### 3.2 Biome

```
id, name, palette[6], unlockRule, mechanic, plantKinds, decorSet
```

### 3.3 Recipe

```
id, inputA, inputB, outputKind, outputId, costSpore
```

### 3.4 Quest

```
id, type, target, coins, spore, xp, weekly
```

### 3.5 Achievement

```
id, name, description, type, target, rewardSpore
```

---

## 4. Biomes

### 4.1 Color system: Night Forest

The shipped v1.0 palette is **Night Forest**: deep green surfaces, a bright moss
garden, cream paper cards, coral actions, gold values, aqua progress and a violet
rare accent. No pure white, no neon, no pure black.

| Token | Hex | Role |
|---|---|---|
| `BG` | `#172722` | deep forest background |
| `PANEL` | `#1E3329` | raised panel / card backing |
| `PANEL2` | `#243D31` | second panel step |
| `CREAM` | `#FCF4C5` | primary text |
| `MUTED` | `#A9C39A` | secondary text |
| `LOCKED` | `#7C9A6B` | disabled / locked |
| `CORAL` | `#FA5D52` | action and selected row |
| `GOLD` | `#FFC83D` | value, price, secondary action |
| `AQUA` | `#50D8C8` | progress and discovery |
| `GREEN` | `#58D753` | success and ON |
| `VIOLET` | `#A6439E` | rare accent |
| `OUTLINE` | `#0B1A12` | panels and sprite outline |
| `MOSS` | `#72E23E` | sunlit garden grass |
| `MOSS_D` | `#3E8E2A` | shaded garden grass |
| `PATH` | `#C8E39A` | garden path |
| `WATER` | `#4FA8E8` | pond |
| `STONE` | `#8A9A8C` | stone and arch |
| `BARK` | `#8A5A3A` | stump and wood |
| `LIGHT` | `#FFF8DD` | sparkle and highlight |

Source of truth: `source/render/Palette.mc`, `docs/STYLE-BIBLE.md` and
`docs/palette/master_palette.hex`.

## 5. Species

**Legend**

- Rarity: `C` Common, `U` Uncommon, `R` Rare, `E` Epic, `L` Legendary.
- Discovery: `Starter`, `EP 100`, `EP 250`, `EP 400`, `Night`, `Biome clear`, `Rare`.
- Launch: `P0` normal pool, `P1` hidden after the biome's 10 P0 species are found.
- Palette: cap / stem / glow.

### 5.1 Mosswood Forest

| ID | Name | R | Cap/Stem | Palette | Habitat | Discovery | Variant | Launch | Lore |
|---|---|---|---|---|---|---|---|---|---|
| MOS-01 | Mossbell | C | Bell/Curved | `#FF654F #FFF1C2 #38CDBB` | Moss | Starter | Nocturnal | P0 | A shy bell that rings only when the rain stops. |
| MOS-02 | Acorn Cap | C | Round/Straight | `#FF654F #FFF1C2 #38CDBB` | Bark | Starter | - | P0 | Its cap is a tiny acorn that never falls. |
| MOS-03 | Little Toadstool | C | Round/Straight | `#FF654F #FFF1C2 #38CDBB` | Moss | EP 100 | - | P0 | A storybook toadstool with a polite little bow. |
| MOS-04 | Dewdrop Cap | C | Flat/Curved | `#FF654F #FFF1C2 #38CDBB` | Moss | EP 100 | - | P0 | It collects morning dew and glows at dusk. |
| MOS-05 | Fernling | C | Cone/Curved | `#FF654F #FFF1C2 #38CDBB` | Moss | EP 250 | - | P1 | A fern that decided to become a mushroom. |
| MOS-06 | Lichen Lantern | U | Lantern/Straight | `#FF735A #FFF1C2 #38CDBB` | Bark | EP 250 | Nocturnal | P0 | A lantern of lichen that lights the way home. |
| MOS-07 | Bark Button | U | Flat/None | `#FF735A #FFF1C2 #38CDBB` | Bark | EP 400 | - | P1 | A button of bark that holds the forest together. |
| MOS-08 | Mossling Crown | U | Crown/Curved | `#FF735A #FFF1C2 #38CDBB` | Moss | EP 400 | - | P0 | A tiny crown for the moss king nobody has met. |
| MOS-09 | Hollow Whisper | R | Veil/Curved | `#FF8166 #FFF1C2 #9862E8` | Stone | Night | Nocturnal | P0 | It whispers the names of lost travelers. |
| MOS-10 | Sunbeam Cap | R | Flat/Straight | `#FF8166 #FFF1C2 #9862E8` | Moss | Night | - | P0 | A cap that stores a single sunbeam for winter. |
| MOS-11 | Elderstump | E | Shelf/None | `#FF8F71 #FFF1C2 #FFC83D` | Bark | Biome clear | - | P0 | An elder stump that remembers every footstep. |
| MOS-12 | Heartwood Sovereign | L | Crown/Root | `#FF9D7D #FFF1C2 #38CDBB` | Bark | Rare | - | P0 | The heart of the forest, beating once a year. |

### 5.2 Glowcap Grotto

| ID | Name | R | Cap/Stem | Palette | Habitat | Discovery | Variant | Launch | Lore |
|---|---|---|---|---|---|---|---|---|---|
| GLO-01 | Glowcap | C | Round/Straight | `#9862E8 #FFF1C2 #38CDBB` | Cave | Starter | - | P0 | A blue cap that glows brighter when someone is near. |
| GLO-02 | Pebble Puff | C | Puff/None | `#9862E8 #FFF1C2 #38CDBB` | Stone | Starter | - | P1 | A puffball that pretends to be a pebble. |
| GLO-03 | Dripcap | C | Bell/Curved | `#9862E8 #FFF1C2 #38CDBB` | Cave | EP 100 | - | P0 | It drips light instead of water. |
| GLO-04 | Cavebell | C | Bell/Straight | `#9862E8 #FFF1C2 #38CDBB` | Stone | EP 100 | Nocturnal | P0 | A bell that rings in colors, not sounds. |
| GLO-05 | Blue Wisp | C | Veil/None | `#9862E8 #FFF1C2 #38CDBB` | Cave | EP 250 | - | P0 | A wisp of blue that follows curious explorers. |
| GLO-06 | Moon Jelly Fungus | U | Puff/Curved | `#A270E4 #FFF1C2 #38CDBB` | Cave | EP 250 | - | P0 | A soft jelly that hums to the moon. |
| GLO-07 | Crystal Cap | U | Cone/Straight | `#A270E4 #FFF1C2 #38CDBB` | Stone | EP 400 | - | P0 | Its cap grows in perfect, impossible angles. |
| GLO-08 | Echo Shelf | U | Shelf/None | `#A270E4 #FFF1C2 #38CDBB` | Stone | EP 400 | - | P1 | It repeats the last kind word it heard. |
| GLO-09 | Starspore | R | Crown/Curved | `#AC7EE0 #FFF1C2 #9862E8` | Cave | Night | Nocturnal | P0 | Its spores are tiny stars that only fall at night. |
| GLO-10 | Lumen Veil | R | Veil/None | `#AC7EE0 #FFF1C2 #9862E8` | Cave | Night | - | P0 | A veil of light that hides the grotto's deepest door. |
| GLO-11 | Deepglow Bloom | E | Cluster/Root | `#B68CDC #FFF1C2 #FFC83D` | Cave | Biome clear | - | P0 | A bloom that only opens where the cave is darkest. |
| GLO-12 | Abyssal Crown | L | Crown/Root | `#C19BD8 #FFF1C2 #38CDBB` | Cave | Rare | - | P0 | A crown worn by something that has never seen the sun. |

### 5.3 Rainroot Marsh

| ID | Name | R | Cap/Stem | Palette | Habitat | Discovery | Variant | Launch | Lore |
|---|---|---|---|---|---|---|---|---|---|
| RAI-01 | Bubblecap | C | Round/Straight | `#FF654F #FFF1C2 #38CDBB` | Water | Starter | - | P0 | It blows tiny bubbles to say hello. |
| RAI-02 | Marshbell | C | Bell/Curved | `#FF654F #FFF1C2 #38CDBB` | Mud | Starter | - | P0 | A bell that sounds like a frog's dream. |
| RAI-03 | Reed Cap | C | Cone/Straight | `#FF654F #FFF1C2 #38CDBB` | Water | EP 100 | - | P0 | A cap that sways with the reeds, even when there is no wind. |
| RAI-04 | Puddle Puff | C | Puff/None | `#FF654F #FFF1C2 #38CDBB` | Water | EP 100 | - | P1 | A puffball that lives in a puddle and dreams of the sea. |
| RAI-05 | Mudskirt | C | Flat/Curved | `#FF654F #FFF1C2 #38CDBB` | Mud | EP 250 | - | P0 | A modest cap with a skirt of mud. |
| RAI-06 | Rainroot | U | Shelf/Root | `#FF735A #FFF1C2 #38CDBB` | Mud | EP 250 | - | P0 | Its roots remember every rain that ever fell. |
| RAI-07 | Frogsong Cap | U | Round/Curved | `#FF735A #FFF1C2 #38CDBB` | Water | EP 400 | Nocturnal | P0 | It hums along with the frogs after dark. |
| RAI-08 | Mistcap | U | Veil/None | `#FF735A #FFF1C2 #38CDBB` | Water | EP 400 | - | P1 | A cap made of mist that never quite disappears. |
| RAI-09 | Lily Shelf | R | Shelf/None | `#FF8166 #FFF1C2 #9862E8` | Water | Night | - | P0 | A shelf of lily-light floating on black water. |
| RAI-10 | Drizzle Crown | R | Crown/Straight | `#FF8166 #FFF1C2 #9862E8` | Water | Night | Nocturnal | P0 | It wears the first drizzle of the season as a crown. |
| RAI-11 | Stormroot Bloom | E | Cluster/Root | `#FF8F71 #FFF1C2 #FFC83D` | Mud | Biome clear | - | P0 | A bloom that opens only when thunder is close. |
| RAI-12 | Tidecaller | L | Crown/Root | `#FF9D7D #FFF1C2 #38CDBB` | Water | Rare | - | P0 | The marsh listens when it calls. |

### 5.4 Emberbark Grove

| ID | Name | R | Cap/Stem | Palette | Habitat | Discovery | Variant | Launch | Lore |
|---|---|---|---|---|---|---|---|---|---|
| EMB-01 | Embercap | C | Round/Straight | `#FFC83D #FFF1C2 #38CDBB` | Ash | Starter | - | P0 | A warm cap that never burns out. |
| EMB-02 | Autumn Puff | C | Puff/None | `#FFC83D #FFF1C2 #38CDBB` | Ash | Starter | - | P0 | A puff of autumn that smells like the last warm day. |
| EMB-03 | Leafcurl | C | Flat/Curved | `#FFC83D #FFF1C2 #38CDBB` | Bark | EP 100 | - | P1 | A cap that curls like a leaf avoiding the cold. |
| EMB-04 | Cinder Button | C | Flat/None | `#FFC83D #FFF1C2 #38CDBB` | Ash | EP 100 | - | P0 | A small button that stays warm for days. |
| EMB-05 | Russet Cap | C | Round/Curved | `#FFC83D #FFF1C2 #38CDBB` | Bark | EP 250 | - | P0 | A russet cap that matches the oldest trees. |
| EMB-06 | Flame Crown | U | Crown/Straight | `#FFCC4A #FFF1C2 #38CDBB` | Ash | EP 250 | - | P0 | A crown of flame that gives light without heat. |
| EMB-07 | Ashveil | U | Veil/None | `#FFCC4A #FFF1C2 #38CDBB` | Ash | EP 400 | Nocturnal | P0 | A veil of ash that hides the grove's quiet heart. |
| EMB-08 | Maple Shelf | U | Shelf/None | `#FFCC4A #FFF1C2 #38CDBB` | Bark | EP 400 | - | P1 | A shelf of maple light for small forest guests. |
| EMB-09 | Sparkgill | R | Cone/Curved | `#FFD057 #FFF1C2 #9862E8` | Ash | Night | - | P0 | Its gills spark when the wind changes. |
| EMB-10 | Harvest Lantern | R | Lantern/Straight | `#FFD057 #FFF1C2 #9862E8` | Bark | Night | Seasonal | P0 | A lantern that ripens with the harvest moon. |
| EMB-11 | Inferno Bloom | E | Cluster/Root | `#FFD464 #FFF1C2 #FFC83D` | Ash | Biome clear | - | P0 | A bloom that burns brightest at the end of autumn. |
| EMB-12 | Phoenix Cap | L | Crown/Root | `#FFD872 #FFF1C2 #38CDBB` | Ash | Rare | - | P0 | It leaves a trail of warm ash and returns every year. |

### 5.5 Moonveil Forest

| ID | Name | R | Cap/Stem | Palette | Habitat | Discovery | Variant | Launch | Lore |
|---|---|---|---|---|---|---|---|---|---|
| MOO-01 | Moonveil | C | Veil/None | `#9862E8 #FFF1C2 #38CDBB` | Moon | Starter | Nocturnal | P0 | A veil of moonlight that drifts between the trees. |
| MOO-02 | Dusk Puff | C | Puff/None | `#9862E8 #FFF1C2 #38CDBB` | Moon | Starter | - | P1 | A puff that holds the last color of dusk. |
| MOO-03 | Silverthread | C | Cone/Curved | `#9862E8 #FFF1C2 #38CDBB` | Moon | EP 100 | - | P0 | A thread of silver that hums when the moon is full. |
| MOO-04 | Nightbell | C | Bell/Straight | `#9862E8 #FFF1C2 #38CDBB` | Moon | EP 100 | Nocturnal | P0 | A bell that only rings for those who are awake. |
| MOO-05 | Pale Wisp | U | Veil/None | `#A270E4 #FFF1C2 #38CDBB` | Moon | EP 250 | - | P0 | A pale wisp that guides lost dreams home. |
| MOO-06 | Lunar Shelf | U | Shelf/None | `#A270E4 #FFF1C2 #38CDBB` | Moon | EP 250 | - | P0 | A shelf of moonstone for the forest's smallest guests. |
| MOO-07 | Dreamdust Cap | U | Round/Curved | `#A270E4 #FFF1C2 #38CDBB` | Moon | EP 400 | - | P1 | A cap that sheds dreamdust when touched. |
| MOO-08 | Eclipse Cap | R | Flat/Straight | `#AC7EE0 #FFF1C2 #9862E8` | Moon | EP 400 | - | P0 | A cap that holds a tiny eclipse in its center. |
| MOO-09 | Twilight Crown | R | Crown/Curved | `#AC7EE0 #FFF1C2 #9862E8` | Moon | Night | Nocturnal | P0 | A crown for the hour between day and night. |
| MOO-10 | Astral Bloom | E | Cluster/Root | `#B68CDC #FFF1C2 #FFC83D` | Moon | Biome clear | - | P0 | A bloom that maps constellations on its gills. |
| MOO-11 | Voidspore | E | Puff/None | `#B68CDC #FFF1C2 #FFC83D` | Moon | Biome clear | - | P0 | A spore from the quiet place between stars. |
| MOO-12 | Worldroot | L | Crown/Root | `#C19BD8 #FFF1C2 #38CDBB` | Moon | Rare | - | P0 | The root that holds every forest in its dream. |

### 5.6 Hidden species (P1)

These 10 appear only after a biome's P0 set is complete. They are part of v1.0 content, not a deferred update.

`MOS-05 Fernling`, `MOS-07 Bark Button`, `GLO-02 Pebble Puff`, `GLO-08 Echo Shelf`,
`RAI-04 Puddle Puff`, `RAI-08 Mistcap`, `EMB-03 Leafcurl`, `EMB-08 Maple Shelf`,
`MOO-02 Dusk Puff`, `MOO-07 Dreamdust Cap`.

Each biome keeps 4 Common, 2 Uncommon, 2 Rare, 1 Epic, 1 Legendary at 10 species
(Moonveil keeps 3 Common, 2 Uncommon, 2 Rare, 2 Epic, 1 Legendary).

---

## 6. Rarity, pity, and duplicates

### 6.1 Base weights

| Rarity | Weight |
|---|---:|
| Common | 55% |
| Uncommon | 25% |
| Rare | 12% |
| Epic | 6% |
| Legendary | 2% |

### 6.2 Rare Encounter

- Trigger: 8% chance per ticket, or guaranteed at 600 EP biome completion.
- Weights: Common 0%, Uncommon 0%, Rare 45%, Epic 40%, Legendary 15%.
- Uses a special reveal animation and a unique card.

### 6.3 Pity

| Guarantee | Threshold | Reset |
|---|---:|---|
| Rare or better | 8 encounters without Rare+ | On any Rare+ |
| Epic or better | 25 encounters without Epic+ | On any Epic+ |
| Legendary | 50 encounters without Legendary | On any Legendary |

Pity counters persist across sessions and biomes. They are stored as three small integers.

### 6.4 Duplicates and variants

1. If the species is undiscovered: discover it.
2. If discovered and its variant is not unlocked: 25% chance to unlock the variant.
   - Lantern adds +15% to nocturnal variant chance.
   - Otherwise: duplicate.
3. If both are unlocked: duplicate.

Duplicate conversion:

| Rarity | Spore Dust |
|---|---:|
| Common | 2 |
| Uncommon | 4 |
| Rare | 8 |
| Epic | 15 |
| Legendary | 30 |

### 6.5 Discovery priority

When several conditions apply, use the first match:

1. Rare Encounter
2. Daily quest specimen
3. Biome completion hidden species
4. Night variant
5. EP milestone species
6. Default biome pool

Only one species is discovered per encounter. Unused conditions stay available for later.

---

## 7. Encounter types

| Type | Interaction | Input | Target duration | Failure effect |
|---|---|---|---|---|
| Common Find | Tap or confirm to collect | 1 input | 5-10 s | None |
| Pattern Match | Pick 1 of 3 patterns matching the clue | Tap or UP/DOWN + START | 20-30 s | −50% Spore Dust bonus |
| Spore Trail | Repeat a 3-4 symbol sequence | Tap or buttons | 30-45 s | −50% Spore Dust bonus |
| Treasure Spot | Pick 1 of 3 hollows | Tap or UP/DOWN + START | 15-20 s | Smaller reward, no discovery loss |
| Rare Encounter | Any type above with special animation | Same | 30-45 s | None |

Type weights per ticket: Common Find 50%, Pattern Match 25%, Spore Trail 15%, Treasure Spot 10%.
Rare Encounter overrides the type weights when triggered.

### 7.1 Prompt examples

**Common Find**
- "A faint glow behind the roots."
- "Something small is breathing under the moss."
- "The cap trembles when you look at it."

**Pattern Match**
- Clue: "Three caps answer the same light."
- Options: spotted cap, ringed cap, striped cap.
- Correct option matches the spore pattern shown above.

**Spore Trail**
- Clue: "Follow the spore trail."
- Sequence: moon, leaf, drop, star (3-4 symbols).
- Player repeats the sequence in order.

**Treasure Spot**
- Clue: "Three hollows. One holds something."
- Options: root hollow, stone hollow, water hollow.
- Rewards: coins, Spore Dust, or a decoration.

**Rare Encounter**
- "The forest holds its breath."
- Screen dims, spores gather, then the species reveal card appears.

### 7.2 Rewards

| Rarity | Coins | Spore Dust | XP |
|---|---:|---:|---:|
| Common | 8 | 1 | 5 |
| Uncommon | 12 | 2 | 8 |
| Rare | 20 | 4 | 12 |
| Epic | 35 | 8 | 20 |
| Legendary | 60 | 15 | 40 |

Treasure Spot adds 10-40 coins or 2-6 Spore Dust, with a 15% decoration chance.

---

## 8. EP and expedition

### 8.1 EP sources

| Source | Rule |
|---|---|
| Steps | 1 EP per 40 steps |
| Distance | 1 EP per 50 m; use `max(stepEp, distEp)` per interval |
| Moderate active minutes | +2 EP per minute |
| Vigorous active minutes | +4 EP per minute |
| Soft cap | Full until 800 EP/day, then 25% |
| Daily trek | 20 EP, claim once per day |

### 8.2 Milestones per biome

| EP | Reward |
|---:|---|
| 100 | +1 encounter ticket |
| 250 | +1 ticket, +1 clue for an undiscovered species |
| 400 | +1 ticket, Treasure Spot unlocked |
| 600 | Expedition complete: 80 coins, 8 Spore Dust, 50 XP, Rare Encounter chance |

Tickets stack to 5. Specimen Basket raises the cap to 7.

### 8.3 Run history bonuses

| Run condition | Bonus |
|---|---|
| ≥ 3 km | +1 ticket |
| ≥ 5 km | +1 pity count toward Rare+ |
| ≥ 10 km | +1 extra ticket |
| First run of the week | +2 Spore Dust |
| Pace PR | +5 Spore Dust |

Run bonuses never add EP. The run's distance is already inside the ActivityMonitor delta.

---

## 9. Economy

### 9.1 Sources

| Source | Coins | Spore Dust | XP |
|---|---:|---:|---:|
| Encounter | 8-60 | 1-15 | 5-40 |
| Duplicate | 0 | 2-30 | 0 |
| Expedition completion | 80 | 8 | 50 |
| Daily quest | 20-40 | 2-4 | 10-20 |
| Weekly quest | 90-180 | 6-12 | 40-80 |
| Achievement | 0 | 1-8 | 0 |
| Treasure Spot | 10-40 | 2-6 | 5-15 |

### 9.2 Sinks

| Sink | Cost |
|---|---|
| Equipment | 250-600 coins |
| Decorations | 40-250 coins |
| Spore Lab recipe | 10-30 Spore Dust |
| Species clue | 5-15 Spore Dust |
| Variant unlock | 20-40 Spore Dust |

### 9.3 XP and levels

- Max level 10.
- `need(lv) = 60 + 40 × (lv − 1)`.
- Level unlocks:

| Level | Unlock |
|---:|---|
| 1 | Common |
| 2 | Uncommon, first equipment |
| 3 | More decorations |
| 4 | Rare |
| 5 | Second equipment |
| 6 | Epic |
| 7 | Third equipment |
| 8 | Legendary |
| 9 | Fourth equipment |
| 10 | Master Field Keeper title |

---

## 10. Equipment

| Item | Price | Unlock | Effect |
|---|---:|---|---|
| Lantern | 250 coins | After Glowcap Grotto | +15% nocturnal variant chance |
| Specimen Basket | 300 coins | After Rainroot Marsh | Ticket cap 5 → 7 |
| Field Compass | 400 coins | After Emberbark Grove | Shows the next biome unlock requirement and one species hint per day |
| Magnifying Glass | 600 coins | After Moonveil Forest | +10% Rare-or-better chance |

All equipment is passive and stacks. There are no equip slots.

---

## 11. Spore Lab

The Lab combines two spore essences. Essences are recipe categories, not inventory items;
each recipe costs Spore Dust. Invalid combinations consume nothing.

| # | Input A | Input B | Output | Cost |
|---:|---|---|---|---:|
| 1 | Glow | Root | Luminous Mossbell variant | 10 |
| 2 | Glow | Mist | Glowcap variant | 10 |
| 3 | Root | Mist | Rainroot variant | 12 |
| 4 | Ember | Root | Embercap variant | 12 |
| 5 | Ember | Glow | Sparkgill variant | 15 |
| 6 | Moon | Glow | Moonveil variant | 18 |
| 7 | Moon | Mist | Pale Wisp variant | 18 |
| 8 | Moon | Ember | Eclipse Cap variant | 20 |
| 9 | Ember | Mist | Cinder Button variant | 20 |
| 10 | Moon | Root | Dreamdust Cap variant | 25 |

Invalid combination: "The spores fizzle. Nothing happens." No cost, no output.

---

## 12. Sanctuary

12 slots in a 4 × 3 grid, cosmetic only. All 12 slots are available from the start;
decorations unlock through coins and progression.

| # | Decoration | Price | Unlock | Tag |
|---:|---|---:|---|---|
| 1 | Moss Carpet | 40 | Start | Moss |
| 2 | Stone Lantern | 60 | Start | Stone |
| 3 | Twisted Root | 50 | Start | Root |
| 4 | Glow Fern | 80 | Level 2 | Glow |
| 5 | Mushroom Ring | 90 | Level 2 | Moss |
| 6 | Fallen Log | 70 | Level 2 | Bark |
| 7 | Crystal Cluster | 120 | Level 3 | Crystal |
| 8 | Spore Fountain | 150 | Level 3 | Glow |
| 9 | Root Arch | 130 | Level 3 | Root |
| 10 | Moonstone | 180 | Level 4 | Moon |
| 11 | Ember Brazier | 160 | Level 4 | Ember |
| 12 | Mist Pool | 140 | Level 4 | Water |
| 13 | Ancient Stump | 200 | Level 5 | Bark |
| 14 | Lantern Tree | 220 | Level 5 | Glow |
| 15 | Marsh Reed | 110 | Level 5 | Water |
| 16 | Ash Cairn | 170 | Level 6 | Ash |
| 17 | Silver Web | 190 | Level 6 | Moon |
| 18 | Glowcap Cluster | 210 | Level 7 | Glow |
| 19 | Heartwood Idol | 250 | Level 8 | Root |
| 20 | Worldroot Fragment | 250 | Level 9 | Moon |

Placement: tap a slot, choose a decoration, confirm. Moving a placed decoration is allowed;
removing returns it to the inventory. No rating, no synergy, no decay.

---

## 13. Quests

### 13.1 Daily pool (12, draw 3)

| # | Quest | Target | Coins | Spore | XP |
|---:|---|---:|---:|---:|---:|
| 1 | Walk 4,000 steps | 4,000 | 20 | 2 | 10 |
| 2 | Walk 8,000 steps | 8,000 | 30 | 3 | 15 |
| 3 | Earn 100 EP | 100 | 25 | 2 | 10 |
| 4 | Earn 250 EP | 250 | 35 | 3 | 15 |
| 5 | Complete 1 encounter | 1 | 20 | 2 | 10 |
| 6 | Complete 3 encounters | 3 | 30 | 3 | 15 |
| 7 | Discover 1 species | 1 | 30 | 3 | 15 |
| 8 | Discover 2 species | 2 | 40 | 4 | 20 |
| 9 | Visit a night session | 1 | 25 | 3 | 10 |
| 10 | Use the Spore Lab once | 1 | 20 | 2 | 10 |
| 11 | Change a Sanctuary decoration | 1 | 15 | 2 | 10 |
| 12 | Claim the daily trek | 1 | 15 | 2 | 10 |

### 13.2 Weekly pool (8, draw 3)

| # | Quest | Target | Coins | Spore | XP |
|---:|---|---:|---:|---:|---:|
| 1 | Earn 1,500 EP | 1,500 | 120 | 8 | 50 |
| 2 | Walk 50,000 steps | 50,000 | 100 | 8 | 50 |
| 3 | Complete 15 encounters | 15 | 120 | 10 | 60 |
| 4 | Discover 6 species | 6 | 150 | 12 | 70 |
| 5 | Complete 1 biome expedition | 1 | 180 | 15 | 80 |
| 6 | Use the Spore Lab 3 times | 3 | 100 | 8 | 50 |
| 7 | Place 3 different decorations | 3 | 90 | 6 | 40 |
| 8 | Complete 3 daily quests | 3 | 120 | 8 | 50 |

Quest selection is deterministic from the local day/week, like Fish Tank:
`seed = day × 31 + 7` for daily, `week × 17 + 3` for weekly.

---

## 14. Achievements (25)

| # | Name | Description | Target | Spore |
|---:|---|---|---:|---:|
| 1 | First Find | Discover 1 species | 1 | 1 |
| 2 | Mosswood Initiate | Discover 6 Mosswood species | 6 | 2 |
| 3 | Glowcap Wanderer | Discover 6 Glowcap species | 6 | 2 |
| 4 | Marsh Walker | Discover 6 Rainroot species | 6 | 2 |
| 5 | Emberkeeper | Discover 6 Emberbark species | 6 | 2 |
| 6 | Moonveil Dreamer | Discover 6 Moonveil species | 6 | 2 |
| 7 | Collector I | Discover 10 species | 10 | 2 |
| 8 | Collector II | Discover 25 species | 25 | 3 |
| 9 | Collector III | Discover 40 species | 40 | 5 |
| 10 | MycoDex Complete | Discover all 50 launch species | 50 | 8 |
| 11 | First Expedition | Complete 1 expedition | 1 | 2 |
| 12 | Trailblazer | Complete 3 expeditions | 3 | 3 |
| 13 | Pathfinder | Complete all 5 expeditions | 5 | 6 |
| 14 | First Encounter | Complete 1 encounter | 1 | 1 |
| 15 | Encounter Adept | Complete 25 encounters | 25 | 3 |
| 16 | Encounter Master | Complete 100 encounters | 100 | 6 |
| 17 | Night Owl | Discover 3 nocturnal variants | 3 | 3 |
| 18 | Lab Apprentice | Craft 1 recipe | 1 | 2 |
| 19 | Lab Alchemist | Craft 5 recipes | 5 | 4 |
| 20 | Lab Master | Craft all 10 recipes | 10 | 6 |
| 21 | Decorator | Place 3 decorations | 3 | 2 |
| 22 | Sanctuary Keeper | Fill all 12 slots | 12 | 5 |
| 23 | Step Starter | 10,000 steps in a day | 10,000 | 2 |
| 24 | Step Streak | 7 days with 8,000+ steps | 7 | 5 |
| 25 | Level 10 | Reach player level 10 | 10 | 8 |

---

## 15. Onboarding (5 screens)

| # | Title | Body | Visual | Button |
|---:|---|---|---|---|
| 1 | Welcome, Field Keeper | The forest keeps its stories in mushrooms. Your job is to find them. | Field Keeper under a giant glowing cap | NEXT |
| 2 | Every Step Counts | Steps, distance, and active minutes become Expedition Points. Walk, run, or simply live - the forest notices. | EP meter filling as a path unwinds | NEXT |
| 3 | Spend a Ticket | EP earns encounter tickets. Spend one to meet a mushroom. There is no wrong answer, only a smaller bonus. | Three tickets and a glowing trail | NEXT |
| 4 | Fill the MycoDex | Every discovery is recorded. Complete a biome to reveal its hidden species. | MycoDex grid with silhouettes | NEXT |
| 5 | Your Data Stays Here | Mushroom Tales reads daily activity and, if allowed, run history. Nothing leaves your watch. All mushrooms are fictional. | Watch with a closed padlock and a leaf | START |

Permission disclosure on screen 5:
- ActivityMonitor: steps, distance, active minutes.
- UserProfile: run history for bonus tickets and Spore Dust, only if allowed.
- No network, no account, no GPS.

---

## 16. UI copy

### 16.1 Buttons

`START EXPEDITION`, `CLAIM`, `OPEN`, `PLACE`, `COMBINE`, `EQUIP`, `BACK`, `NEXT`, `SKIP`.

### 16.2 Empty states

- MycoDex: "No species yet. Start an expedition."
- Sanctuary: "No decorations yet. Visit the shop."
- Tickets: "No tickets. Earn EP to find an encounter."
- Lab: "Combine two spores to begin."
- Journal: "No quests yet. Check back tomorrow."

### 16.3 Errors

- "Not enough coins."
- "Not enough Spore Dust."
- "Sanctuary slot is occupied."
- "This species is already recorded."
- "That combination does nothing."
- "The trail is not ready yet."

### 16.4 Night and weather

- "The forest glows after 19:00."
- "The spores are restless tonight."
- "A rare light moves between the trees."

### 16.5 Disclaimer

> All mushrooms in Mushroom Tales are fictional. Never use this game to identify, pick, or eat a real mushroom.

---

## 17. Balance targets

| Target | Value |
|---|---|
| First discovery | 1-2 minutes |
| First biome unlock | 2-3 days of normal activity |
| All 5 biomes | 14-21 days |
| 50 launch species | 30-45 days |
| Level 10 | 14-21 days |
| Daily EP, low activity | 150-250 |
| Daily EP, medium activity | 400-600 |
| Daily EP, high activity | 800-1,200 |
| Daily coins, early | 100-200 |
| Daily coins, late | 300-600 |
| Daily Spore Dust | 10-30 |
| Session length | 30-90 seconds |

Simulation profiles for M3/M7:

- Low: 3,000 steps/day, no runs.
- Medium: 8,000 steps/day, 2 runs/week of 5 km.
- High: 15,000 steps/day, 5 runs/week of 8 km.

---

## 18. Validation checklist (v1.0)

- [x] 60 species, 50 launch, 10 hidden, 12 per biome.
- [x] Rarity counts: 24 Common, 15 Uncommon, 10 Rare, 6 Epic, 5 Legendary.
- [x] Every species has a unique ID, name, palette, lore and discovery rule.
- [x] Every biome has 10 launch species, 2 hidden species, and a starter set.
- [x] Every biome has at least 1 Rare, 1 Epic and 1 Legendary.
- [x] 4 equipment prices and effects are set.
- [x] 20 decorations have prices and fixed garden coordinates.
- [x] Biome unlock thresholds are monotonic and reachable.
- [x] `MushroomPalette` uses the Night Forest tokens.
- [x] All 5 biome palettes use Night Forest hues.
- [x] Rarity colors come from `MushroomPalette.RARITY`.
- [x] No pure white or neon hex in the shipped UI.
- [x] No real mushroom identification names or claims.
- [x] Disclaimer appears in onboarding, Settings and README.
- [x] Font attribution is in the README and store listing.
- [x] 22 unit tests pass and both devices build with zero warnings.

---

## 19. Resolved decisions (v1.0)

1. **50 vs 60 at launch.** 50 launch + 10 hidden, 12 per biome.
2. **UI language.** English UI, EN + ID store listing.
3. **Pity thresholds.** 8 / 25 / 50.
4. **Variant unlock.** 25% base, Lantern +15%, nocturnal after 19:00.
5. **Lab outputs.** Retired; no Spore Lab in v1.0.
6. **Sanctuary coordinates.** Retired; 20 decorations are auto-placed in the garden.
7. **Name and trademark.** Still check before store upload.
8. **Store copy.** Still to draft after the final physical pass.

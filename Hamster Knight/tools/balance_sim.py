#!/usr/bin/env python3
"""Monte-Carlo check of the BR-001..BR-004 numbers from tools/gamedata.py.

Usage: python3 tools/balance_sim.py [runs]
"""
import random
import statistics as st
import sys

from gamedata import (BIOME_TARGETS as TARGETS, BONUS_CHESTS, BOSS_POWER, DUPLICATE_COINS as COINS,
                      SLOT_POWER as POWER, SLOT_TIER as TIER, SPECIAL_CHEST_PRICE as SPECIAL_CHEST,
                      STEPS_PER_CHEST, TIER_WEIGHT)


def play(rng):
    owned = set()
    coins = steps = chests = 0
    biome, progress = 0, 0
    waits, clear_steps = [], []
    first_try = []
    ready_at = None

    def best():
        return sum(max((POWER[g % 15] for g in owned if g // 15 == s), default=0) for s in range(3))

    def open_chest():
        nonlocal coins
        ws = [TIER_WEIGHT[TIER[g % 15]] * (1 if g in owned else 3) for g in range(45)]
        g = rng.choices(range(45), ws)[0]
        if g in owned:
            coins += COINS[TIER[g % 15]]
        else:
            owned.add(g)

    while len(owned) < 45 or biome < 5:
        steps += STEPS_PER_CHEST
        open_chest()
        chests += 1
        if coins >= SPECIAL_CHEST and len(owned) < 45:
            coins -= SPECIAL_CHEST
            free = [g for g in range(45) if g not in owned]
            owned.add(rng.choices(free, [TIER_WEIGHT[TIER[g % 15]] for g in free])[0])
        if biome < 5:
            progress += STEPS_PER_CHEST
            while biome < 5 and progress >= TARGETS[biome]:
                if ready_at is None:
                    ready_at = steps
                    first_try.append(best() >= BOSS_POWER[biome])
                if best() < BOSS_POWER[biome]:
                    break
                waits.append(steps - ready_at)
                clear_steps.append(steps)
                progress -= TARGETS[biome]
                biome += 1
                ready_at = None
                for _ in range(BONUS_CHESTS):
                    open_chest()
    return first_try, waits, clear_steps, steps


runs = int(sys.argv[1]) if len(sys.argv) > 1 else 4000
rng = random.Random(1)
data = [play(rng) for _ in range(runs)]
print("max power:", 3 * max(POWER))
for b in range(5):
    w = sorted(d[1][b] for d in data)
    print(f"B{b+1} need {BOSS_POWER[b]:>2} | first-try win {100*sum(d[0][b] for d in data)/runs:5.1f}% "
          f"| extra steps mean {st.mean(w):6.0f} p95 {w[int(.95*runs)]:6d} | cleared at mean {st.mean(d[2][b] for d in data):7.0f}")
allg = sorted(d[3] for d in data)
print(f"all 45 gear: mean {st.mean(allg):.0f} steps, p95 {allg[int(.95*runs)]}")

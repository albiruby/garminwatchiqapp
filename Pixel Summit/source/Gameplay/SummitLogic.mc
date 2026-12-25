import Toybox.Lang;

//! Peak progress, camps, flags and overflow (BR-002, BR-003, BR-004).
(:glance)
module SummitLogic {
    const CAMP_COUNT = 3;
    const CAMP_COINS = 20;
    const SUMMIT_COINS = 100;
    const BONUS_METERS = 100;
    const BONUS_COINS = 5;
    const ALL_PEAKS_MASK = 0xFFF;

    //! Bits returned by claimRewards(). Camps 1-3 are bits 0-2.
    enum {
        REWARD_NONE = 0,
        REWARD_SUMMIT = 8,
        REWARD_ALL_PEAKS = 16
    }

    //! Moves the climber up. Anything above the summit is kept as overflow;
    //! once all 12 peaks are done it becomes coins instead.
    function addMeters(state as ClimbState, meters as Number) as Void {
        if (meters <= 0) {
            return;
        }
        var room = PeakCatalog.targetMeters(state.activePeakId) - state.peakProgressMeters;
        var climbed = meters < room ? meters : room;
        state.peakProgressMeters += climbed;
        state.overflowMeters += meters - climbed;
        payBonus(state);
    }

    //! Pays every camp and summit reached but not yet paid. Returns the
    //! REWARD_ bits of what was new, so SCR-02 knows what to show.
    function claimRewards(state as ClimbState) as Number {
        var rewards = REWARD_NONE;
        for (var camp = 0; camp < CAMP_COUNT; camp++) {
            var bit = 1 << camp;
            if ((state.claimedCampMask & bit) == 0
                    && state.peakProgressMeters >= campMeters(state.activePeakId, camp)) {
                state.claimedCampMask |= bit;
                state.summitCoins += CAMP_COINS;
                rewards |= bit;
            }
        }
        if (isAtSummit(state) && !isSummited(state, state.activePeakId)) {
            state.summitedPeaksBitmask |= (1 << state.activePeakId);
            state.summitCoins += SUMMIT_COINS;
            rewards |= REWARD_SUMMIT;
            if (allPeaksDone(state)) {
                rewards |= REWARD_ALL_PEAKS;
                payBonus(state);
            }
        }
        return rewards;
    }

    //! Starts another peak and spends the saved overflow on it. Only an
    //! unlocked peak without a flag can be chosen, so progress is never lost.
    function selectPeak(state as ClimbState, peakId as Number) as Boolean {
        if (peakId == state.activePeakId || !isUnlocked(state, peakId) || isSummited(state, peakId)) {
            return false;
        }
        var carried = state.overflowMeters;
        state.activePeakId = peakId;
        state.peakProgressMeters = 0;
        state.claimedCampMask = 0;
        state.overflowMeters = 0;
        addMeters(state, carried);
        return true;
    }

    function isUnlocked(state as ClimbState, peakId as Number) as Boolean {
        if (peakId < 0 || peakId >= PeakCatalog.COUNT) {
            return false;
        }
        return peakId == 0 || isSummited(state, peakId - 1);
    }

    function isSummited(state as ClimbState, peakId as Number) as Boolean {
        return (state.summitedPeaksBitmask & (1 << peakId)) != 0;
    }

    function allPeaksDone(state as ClimbState) as Boolean {
        return state.summitedPeaksBitmask == ALL_PEAKS_MASK;
    }

    function isAtSummit(state as ClimbState) as Boolean {
        return state.peakProgressMeters >= PeakCatalog.targetMeters(state.activePeakId);
    }

    //! Height of camp 0-2 (25%, 50%, 75%), rounded up to a whole meter.
    function campMeters(peakId as Number, camp as Number) as Number {
        return (PeakCatalog.targetMeters(peakId) * (camp + 1) + CAMP_COUNT) / (CAMP_COUNT + 1);
    }

    //! Next goal above this height: 0-2 for a camp, 3 for the summit.
    function nextGoal(peakId as Number, meters as Number) as Number {
        for (var camp = 0; camp < CAMP_COUNT; camp++) {
            if (meters < campMeters(peakId, camp)) {
                return camp;
            }
        }
        return CAMP_COUNT;
    }

    function metersToNextGoal(peakId as Number, meters as Number) as Number {
        return campMeters(peakId, nextGoal(peakId, meters)) - meters;
    }

    //! Coins paid for a claimRewards() result.
    function rewardCoins(rewards as Number) as Number {
        var coins = (rewards & REWARD_SUMMIT) != 0 ? SUMMIT_COINS : 0;
        for (var camp = 0; camp < CAMP_COUNT; camp++) {
            if ((rewards & (1 << camp)) != 0) {
                coins += CAMP_COINS;
            }
        }
        return coins;
    }

    //! The unlocked peak that has no flag yet, or -1 when all are done.
    function openPeak(state as ClimbState) as Number {
        for (var id = 0; id < PeakCatalog.COUNT; id++) {
            if (!isSummited(state, id)) {
                return id;
            }
        }
        return -1;
    }

    //! After the 12th flag: every full 100 m pays 5 coins.
    function payBonus(state as ClimbState) as Void {
        if (allPeaksDone(state)) {
            state.summitCoins += (state.overflowMeters / BONUS_METERS) * BONUS_COINS;
            state.overflowMeters %= BONUS_METERS;
        }
    }
}

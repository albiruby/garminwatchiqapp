import Toybox.Lang;

module SwimModels {

    // High-level Watch App states
    enum AppState {
        STATE_PRE_START = 0,
        STATE_SWIMMING = 1,
        STATE_RESTING = 2,
        STATE_PAUSED = 3,
        STATE_SUMMARY = 4
    }

    // Step category for UI badges, stroke labels, and drill distance handling
    enum StepKind {
        KIND_WARMUP = 0,
        KIND_MAIN = 1,
        KIND_DRILL = 2,
        KIND_COOLDOWN = 3
    }

    class WorkoutStep {
        public var title as String;         // e.g. "SET 3/8 • FREE" or "WARMUP • FREE"
        public var shortLabel as String;    // e.g. "4/8 • 100m" or "CD • 200m"
        public var stroke as String;        // e.g. "FREE", "KICK", "DRILL", "PULL", "IM"
        public var distanceMeters as Number;
        public var restSeconds as Number;
        public var kind as StepKind;
        public var isDrill as Boolean;      // True for DRILL / KICK (accelerometer won't count strokes)
        public var repIndex as Number;      // 1-based within group
        public var repTotal as Number;      // Total reps in group

        public function initialize(
            pTitle as String,
            pShortLabel as String,
            pStroke as String,
            pDist as Number,
            pRest as Number,
            pKind as StepKind,
            pIsDrill as Boolean,
            pRepIdx as Number,
            pRepTotal as Number
        ) {
            title = pTitle;
            shortLabel = pShortLabel;
            stroke = pStroke;
            distanceMeters = pDist;
            restSeconds = pRest;
            kind = pKind;
            isDrill = pIsDrill;
            repIndex = pRepIdx;
            repTotal = pRepTotal;
        }
    }

    class WorkoutPlan {
        public var name as String;          // Headline shown on Pre-Start, e.g. "8x100m FREE"
        public var subtitle as String;      // Subtitle shown on Pre-Start, e.g. "REST 20s • 1200m"
        public var totalMeters as Number;
        public var steps as Array<WorkoutStep>;

        public function initialize(
            pName as String,
            pSubtitle as String,
            pTotalMeters as Number,
            pSteps as Array<WorkoutStep>
        ) {
            name = pName;
            subtitle = pSubtitle;
            totalMeters = pTotalMeters;
            steps = pSteps;
        }
    }

    class QuickBuilderConfig {
        public var reps as Number;          // e.g. 8
        public var repDistance as Number;   // e.g. 100
        public var restSeconds as Number;   // e.g. 20
        public var includeWuCd as Boolean;  // +200m WU & +200m CD

        public function initialize(
            pReps as Number,
            pRepDistance as Number,
            pRestSeconds as Number,
            pIncludeWuCd as Boolean
        ) {
            reps = pReps;
            repDistance = pRepDistance;
            restSeconds = pRestSeconds;
            includeWuCd = pIncludeWuCd;
        }
    }

    class SessionSummary {
        public var workoutName as String = "";
        public var totalElapsedSec as Number = 0;
        public var measuredDistanceM as Number = 0;
        public var drillDistanceM as Number = 0;
        public var combinedDistanceM as Number = 0;
        public var stepsCompleted as Number = 0;
        public var totalSteps as Number = 0;
        public var avgPaceSecPer100 as Number = 0;
        public var avgHr as Number = 0;
        public var maxHr as Number = 0;
        public var savedToFit as Boolean = false;
    }
}

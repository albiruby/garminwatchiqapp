import Toybox.Lang;

//! Exercise definitions. Each entry:
//! [name, type, tag, cue, breathingPattern [in, hold, out, pause] or null]
//! Names <= 18 chars and cues <= 26 chars so they fit the round HUD without
//! truncation (testContentFitsHud; testExerciseNamesFitHudWidth measures the
//! names with the real fonts).
module ExerciseLibrary {

    const F_NAME = 0;
    const F_TYPE = 1;
    const F_TAG = 2;
    const F_CUE = 3;
    const F_PATTERN = 4;

    var _all = null;

    function get(id as String) {
        if (id.equals("custom")) {
            // built on each call so Settings changes apply immediately
            return [Tr.s(Rez.Strings.CustomBreathing), Models.TYPE_BREATHING, Models.TAG_BREATH,
                Tr.s(Rez.Strings.CustomCue), SettingsRepository.customPattern()];
        }
        if (_all == null) {
            _all = build();
            if (Tr.indonesian()) {
                localize(_all);
            }
        }
        return _all.get(id);
    }

    //! Swap names and cues for the watch language.
    function localize(all as Dictionary) as Void {
        var text = ContentText.exercises();
        var keys = text.keys();
        for (var i = 0; i < keys.size(); i++) {
            var e = all.get(keys[i]);
            if (e != null) {
                var t = text.get(keys[i]);
                e[F_NAME] = Tr.load(t[0]);
                e[F_CUE] = Tr.load(t[1]);
            }
        }
    }

    function build() as Dictionary {
        var B = Models.TYPE_BREATHING;
        var H = Models.TYPE_HOLD;
        var P = Models.TYPE_REPETITION;
        var A = Models.TYPE_ALTERNATING;
        var R = Models.TYPE_REST;
        var T = Models.TYPE_TRANSITION;
        return {
            // BREATHE
            "box" => ["Box Breathing", B, Models.TAG_BREATH, "Follow the circle", [4, 4, 4, 4]],
            "b478" => ["4-7-8 Breathing", B, Models.TAG_BREATH, "Slow exhale through mouth", [4, 7, 8, 0]],
            "equal" => ["Equal Breathing", B, Models.TAG_BREATH, "Same length in and out", [4, 0, 4, 0]],
            "extexh" => ["Extended Exhale", B, Models.TAG_BREATH, "Let the exhale be longer", [4, 0, 6, 0]],
            "resonance" => ["Resonance Breath", B, Models.TAG_BREATH, "Slow, smooth rhythm", [5, 0, 5, 0]],
            // Breath Coach: the pattern is the starting level; BreathPacer slows or
            // eases it from the heart rate during the session.
            "hr_paced" => ["Breath Coach", B, Models.TAG_BREATH, "Pace follows your heart", [4, 0, 5, 0]],
            "diaphragm" => ["Belly Breathing", B, Models.TAG_BREATH, "Hand on belly, breathe low", [4, 0, 6, 0]],
            "slowbreath" => ["Slow Breathing", B, Models.TAG_BREATH, "Breathe gently and slowly", [4, 1, 6, 1]],
            // BREATHE by purpose (calm, sleep, focus, running, work)
            "sigh" => ["Physiological Sigh", B, Models.TAG_BREATH, "Two sniffs in, long sigh", [3, 0, 6, 0]],
            "ratio21" => ["2-to-1 Breathing", B, Models.TAG_BREATH, "Breathe out twice as long", [4, 0, 8, 0]],
            "box3" => ["Gentle Box", B, Models.TAG_BREATH, "Soft 3-count on each side", [3, 3, 3, 3]],
            "hum" => ["Humming Breath", B, Models.TAG_BREATH, "Hum softly as you exhale", [4, 0, 6, 0]],
            "pursed" => ["Pursed-Lip Breath", B, Models.TAG_BREATH, "Nose in, pursed lips out", [2, 0, 4, 0]],
            "count" => ["Counted Breath", B, Models.TAG_BREATH, "Count exhales 1 to 10", [4, 1, 5, 1]],
            "triangle" => ["Triangle Breath", B, Models.TAG_BREATH, "In, hold, out: all equal", [4, 4, 4, 0]],
            "b478_lite" => ["4-7-8 Beginner", B, Models.TAG_BREATH, "Short counts, same rhythm", [3, 5, 6, 0]],
            "s36" => ["3-6 Breath", B, Models.TAG_BREATH, "Slow, soft exhale", [3, 0, 6, 0]],
            "countdown" => ["Breath Countdown", B, Models.TAG_BREATH, "Count down from 10 to 1", [4, 0, 6, 0]],
            "moon" => ["Moon Breath", B, Models.TAG_BREATH, "Breathe via left nostril", [4, 0, 6, 0]],
            "sleep_res" => ["Sleep Resonance", B, Models.TAG_BREATH, "Slow and smooth, no effort", [5, 0, 7, 0]],
            "box5" => ["Box Breathing 5", B, Models.TAG_BREATH, "Steady 5-count, all sides", [5, 5, 5, 5]],
            "energize" => ["Energizing 4-2-4", B, Models.TAG_BREATH, "Fill up, hold, let go", [4, 2, 4, 0]],
            "wake" => ["Wake-Up Breath", B, Models.TAG_BREATH, "Deep in, brisk out", [4, 0, 2, 0]],
            "alt_nostril" => ["Alternate Nostril", B, Models.TAG_BREATH, "In one side, out the other", [4, 0, 4, 0]],
            "sunrise" => ["Sunrise Breath", B, Models.TAG_BREATH, "Arms up in, arms down out", [4, 1, 4, 0]],
            "recover_br" => ["Recovery Breath", B, Models.TAG_BREATH, "Let your heart rate settle", [3, 0, 5, 0]],
            "int_recover" => ["Between Intervals", B, Models.TAG_BREATH, "Long, easy out-breaths", [2, 0, 4, 0]],
            "rhythm32" => ["3:2 Rhythm", B, Models.TAG_BREATH, "In 3 steps, out 2 steps", [3, 0, 2, 0]],
            "nasal" => ["Nasal Breathing", B, Models.TAG_BREATH, "Nose only, in and out", [4, 0, 4, 0]],
            "screen" => ["Screen Break", B, Models.TAG_BREATH, "Look far, soften the eyes", [4, 0, 6, 0]],
            "tall_seat" => ["Tall Seat Breath", B, Models.TAG_BREATH, "Sit tall, widen the ribs", [4, 1, 5, 0]],
            "shoulder_drop" => ["Shoulder Drop", B, Models.TAG_BREATH, "Shrug up in, drop on out", [4, 0, 6, 0]],
            // MIND
            "mindful" => ["Mindful Breathing", R, Models.TAG_MIND, "Rest on the breath", null],
            "bodyscan" => ["Body Scan", R, Models.TAG_MIND, "Attention: feet to head", null],
            "present" => ["Present Moment", R, Models.TAG_MIND, "Sounds, then the body", null],
            "unwind" => ["Mental Unwind", R, Models.TAG_MIND, "Let thoughts pass by", null],
            "tension" => ["Tension Awareness", R, Models.TAG_MIND, "Notice tension, soften", null],
            "gratitude" => ["Gratitude Pause", R, Models.TAG_MIND, "Recall three good things", null],
            "quiet" => ["Quiet Sitting", R, Models.TAG_MIND, "Sit comfortably and rest", null],
            // CIRCULATE
            "supine_elev" => ["Legs Elevated", H, Models.TAG_ELEV, "Legs on pillows, relax", null],
            "toe_curls" => ["Toe Curls", P, Models.TAG_ANKLE, "Curl, then spread the toes", null],
            "legs_wall" => ["Legs Up the Wall", H, Models.TAG_ELEV, "Hips near wall, legs up", null],
            "legs_chair" => ["Legs on Chair", H, Models.TAG_ELEV, "Calves resting on a chair", null],
            "ankle_pumps" => ["Ankle Pumps", P, Models.TAG_ANKLE, "Point and flex your feet", null],
            "ankle_circles" => ["Ankle Circles", A, Models.TAG_ANKLE, "Circle the ankle slowly", null],
            "heel_raises" => ["Heel Raises", P, Models.TAG_MOVE, "Up on toes, lower slowly", null],
            "seated_march" => ["Seated Marching", P, Models.TAG_MOVE, "Lift knees, alternate", null],
            "knee_bends" => ["Gentle Knee Bends", P, Models.TAG_MOVE, "Slide heel in and out", null],
            // MOBILITY
            "calf_stretch" => ["Calf Stretch", A, Models.TAG_STRETCH, "Heel down, lean gently", null],
            "hip_mobility" => ["Hip Mobility", A, Models.TAG_STRETCH, "Figure four, ease into it", null],
            "cat_cow" => ["Cat-Cow", P, Models.TAG_STRETCH, "Round, then arch the spine", null],
            "childs_pose" => ["Child's Pose", H, Models.TAG_STRETCH, "Sink hips back, arms long", null],
            "thoracic_rot" => ["Thoracic Rotation", A, Models.TAG_STRETCH, "Open the chest to the side", null],
            "neck_side" => ["Neck Side Stretch", A, Models.TAG_STRETCH, "Ear toward shoulder, soft", null],
            "hamstring" => ["Hamstring Stretch", A, Models.TAG_STRETCH, "Hinge at hips, back long", null],
            "quad_stretch" => ["Quad Stretch", A, Models.TAG_STRETCH, "Heel to glute, knees close", null],
            "hip_flexor" => ["Hip Flexor Stretch", A, Models.TAG_STRETCH, "Tuck pelvis, shift forward", null],
            "knee_chest" => ["Knee to Chest", A, Models.TAG_STRETCH, "Hug knee in, back relaxed", null],
            "walk_cool" => ["Walking Cooldown", P, Models.TAG_MOVE, "Easy pace, loose arms", null],
            "shoulder_mob" => ["Shoulder Mobility", P, Models.TAG_STRETCH, "Slow circles, easy range", null],
            "ankle_mob" => ["Ankle Mobility", A, Models.TAG_ANKLE, "Knee over toes, heel down", null],
            "hip_9090" => ["90/90 Hip Rotation", P, Models.TAG_STRETCH, "Knees side to side, slow", null],
            "worlds_greatest" => ["World's Greatest", A, Models.TAG_STRETCH, "Lunge, hand down, reach up", null],
            "hip_circles" => ["Hip Circles", P, Models.TAG_MOVE, "Slow circles, knees soft", null],
            "knee_raise" => ["Knee Raises", P, Models.TAG_MOVE, "Lift knee, stand tall", null],
            "cross_body" => ["Cross-Arm Stretch", A, Models.TAG_STRETCH, "Arm across, gentle hold", null],
            "chest_opener" => ["Chest Opener", H, Models.TAG_STRETCH, "Open arms, lift the chest", null],
            "thoracic_ext" => ["Thoracic Extension", P, Models.TAG_STRETCH, "Lean back over the chair", null],
            "open_book" => ["Open Book Twist", A, Models.TAG_STRETCH, "Top arm opens behind you", null],
            "reclined_butterfly" => ["Reclined Butterfly", H, Models.TAG_REST, "Soles together, knees open", null],
            "supine_twist" => ["Supine Twist", A, Models.TAG_STRETCH, "Knees to one side, breathe", null],
            "supported_rest" => ["Supported Rest", H, Models.TAG_REST, "Pillow under calves, rest", null],
            "shoulder_rolls" => ["Shoulder Rolls", P, Models.TAG_STRETCH, "Roll shoulders back slowly", null],
            // WARM UP (dynamic, before a run)
            "leg_swings" => ["Leg Swings", A, Models.TAG_MOVE, "Swing through, hold a wall", null],
            "leg_swings_side" => ["Side Leg Swings", A, Models.TAG_MOVE, "Swing out and across", null],
            "high_knees" => ["High-Knee March", P, Models.TAG_MOVE, "Brisk march, arms drive", null],
            "butt_kicks" => ["Butt Kicks", P, Models.TAG_MOVE, "Light hops, heels up fast", null],
            "reverse_lunge" => ["Reverse Lunge", A, Models.TAG_MOVE, "Front knee over the ankle", null],
            "ankle_bounce" => ["Ankle Bounces", P, Models.TAG_MOVE, "Small, quick and light", null],
            // PREHAB / STRENGTH
            "glute_bridge" => ["Glute Bridge", P, Models.TAG_MOVE, "Squeeze glutes, ribs down", null],
            "bird_dog" => ["Bird Dog", A, Models.TAG_MOVE, "Back level, reach long", null],
            "slow_calf_raise" => ["Slow Calf Raises", P, Models.TAG_MOVE, "Up in 1, down in 3", null],
            "single_leg_balance" => ["Single-Leg Balance", A, Models.TAG_MOVE, "Soft knee, eyes ahead", null],
            "wall_sit" => ["Wall Sit", H, Models.TAG_MOVE, "Knees over ankles, breathe", null],
            // TRAVEL (in a seat)
            "seated_heel_toe" => ["Seated Heel-Toe", P, Models.TAG_ANKLE, "Rock heels, then toes", null],
            "seated_knee_hug" => ["Seated Knee Hug", A, Models.TAG_STRETCH, "Sit tall, hug the knee", null],
            // RUNNING DRILLS (after an easy jog)
            "a_skip" => ["A-Skip", P, Models.TAG_MOVE, "Knee up, quick hop", null],
            "b_skip" => ["B-Skip", P, Models.TAG_MOVE, "Knee up, extend, paw back", null],
            "straight_leg_bounds" => ["Straight-Leg Bound", P, Models.TAG_MOVE, "Legs long, light contacts", null],
            "quick_feet" => ["Quick Feet", P, Models.TAG_MOVE, "Tiny fast steps on toes", null],
            "strides" => ["Strides", P, Models.TAG_MOVE, "Relaxed, fast, tall", null],
            // CORE
            "plank" => ["Plank", H, Models.TAG_MOVE, "Body in one straight line", null],
            "dead_bug" => ["Dead Bug", P, Models.TAG_MOVE, "Low back stays down", null],
            "hollow_hold" => ["Hollow Hold", H, Models.TAG_MOVE, "Low back pressed down", null],
            "reverse_crunch" => ["Reverse Crunch", P, Models.TAG_MOVE, "Curl hips up, lower slow", null],
            "side_plank" => ["Side Plank", A, Models.TAG_MOVE, "Hips high, body in line", null],
            // DESK BREAK
            "chin_tuck" => ["Chin Tuck", P, Models.TAG_STRETCH, "Chin back, eyes level", null],
            "back_extension" => ["Standing Backbend", P, Models.TAG_STRETCH, "Hips forward, lift chest", null],
            "wrist_stretch" => ["Wrist Stretch", A, Models.TAG_STRETCH, "Fingers back, arm long", null],
            // HIP OPENER
            "pigeon" => ["Pigeon Stretch", A, Models.TAG_STRETCH, "Square hips, fold forward", null],
            "frog" => ["Frog Stretch", P, Models.TAG_STRETCH, "Knees wide, rock hips back", null],
            // REST / TRANSITION
            "relax" => ["Relaxation", R, Models.TAG_REST, "Lie still, soften the body", null],
            "transition" => ["Slow Transition", T, Models.TAG_TRANS, "Exit the position slowly", null]
        };
    }
}

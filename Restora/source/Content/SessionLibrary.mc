import Toybox.Lang;

//! Session (program) definitions. Each entry:
//! [name, category, [[exerciseId, seconds], ...], description, safety note]
module SessionLibrary {

    const F_NAME = 0;
    const F_CAT = 1;
    const F_STEPS = 2;
    const F_DESC = 3;
    const F_SAFETY = 4;

    const SAFETY_GENERAL = "Stop if you feel pain, dizziness or shortness of breath.";
    const SAFETY_ELEVATION = "Skip with heart, kidney or eye (glaucoma) issues. Not a treatment.";
    const SAFETY_BREATH = "Breathe comfortably. Stop if light-headed.";
    const SAFETY_WARMUP = "Start easy, hold a wall if needed. Stop if anything hurts.";
    const SAFETY_STRENGTH = "Slow and controlled. Skip any move that hurts a joint.";
    const SAFETY_TRAVEL = "Move often on long trips. Ask a doctor about clot risk.";
    const SAFETY_DRILLS = "Do these after an easy jog. Stop if anything hurts.";
    const SAFETY_CORE = "Keep breathing. Stop if your back hurts.";
    const SAFETY_HIP = "Ease in slowly. Skip any pose that strains a knee.";

    var _all = null;

    function all() as Dictionary {
        if (_all == null) {
            _all = build();
            if (Tr.indonesian()) {
                localize(_all);
            }
        }
        return _all;
    }

    //! Swap names, descriptions and safety notes for the watch language.
    function localize(all as Dictionary) as Void {
        var text = ContentText.sessions();
        var safety = ContentText.safety();
        var safeText = {};
        var keys = all.keys();
        for (var i = 0; i < keys.size(); i++) {
            var def = all.get(keys[i]);
            var t = text.get(keys[i]);
            if (t != null) {
                def[F_NAME] = Tr.load(t[0]);
                def[F_DESC] = Tr.load(t[1]);
            }
            var en = def[F_SAFETY];
            var loc = safeText.get(en);
            if (loc == null && safety.get(en) != null) {
                loc = Tr.load(safety.get(en));
                safeText.put(en, loc);
            }
            if (loc != null) {
                def[F_SAFETY] = loc;
            }
        }
    }

    //! Safety note in the watch language.
    function safetyText(en as String) as String {
        if (!Tr.indonesian()) {
            return en;
        }
        var id = ContentText.safety().get(en);
        return (id != null) ? Tr.load(id) : en;
    }

    function get(id) {
        if (id == null) {
            return null;
        }
        if (id.equals("custom_breath")) {
            return custom();
        }
        var def = all().get(id);
        if (def == null) {
            def = SoreMap.session(id);
        }
        if (def == null) {
            def = Routines.session(id);
        }
        return def;
    }

    //! The session as it will be played today: library and sore-spot
    //! sessions go through the adaptive changes (when on); custom breathing
    //! and the user's own routines play as set.
    function planned(id) {
        var def = get(id);
        if (def == null || !Adapt.enabled() || id.equals("custom_breath") || Routines.numberOf(id) != null) {
            return def;
        }
        return Adapt.apply(def);
    }

    //! Custom breathing session from the pattern and length in Settings.
    function custom() as Array {
        var p = SettingsRepository.customPattern();
        var name = p[0].toString() + "-" + p[1].toString() + "-" + p[2].toString() + "-" + p[3].toString();
        return [Tr.f(Rez.Strings.CustomSession, [name]), Models.CAT_BREATHE,
            [["custom", SettingsRepository.customMinutes() * 60]],
            Tr.s(Rez.Strings.CustomDesc), safetyText(SAFETY_BREATH)];
    }

    //! Session ids for a module, in display order.
    function idsFor(cat as Number) as Array {
        var order = [
            ["box_5", "b478_4", "extexh_5", "resonance_10", "breath_coach_8", "custom_breath"],
            ["mindful_5", "bodyscan_10", "focus_3", "unwind_8", "gratitude_5"],
            ["leg_reset_5", "leg_relief_10", "desk_break_5", "circulation_8"],
            ["lower_body_8", "spine_6", "neck_shoulder_5", "joint_mobility_6", "full_mobility_10", "upper_body_6"],
            ["wind_down_5", "bedtime_breath_6", "sleep_relax_10", "night_mobility_8", "legs_rest_10", "deep_rest_10", "evening_restore_20"],
            ["cooldown_5", "lower_reset_10", "easy_day_12", "post_run_15", "full_recovery_15", "long_run_20"],
            ["warmup_5", "warmup_mobile_6", "prerun_8"],
            ["prehab_feet_7", "prehab_hips_8", "prehab_runner_12"],
            ["travel_seat_5", "travel_after_8", "travel_long_10"],
            ["drills_5", "drills_speed_6", "drills_form_8"],
            ["core_quick_3", "core_5", "core_runner_8"],
            ["desk_reset_3", "desk_standup_5", "desk_full_6"],
            ["hips_open_6", "hips_post_run_8", "hips_deep_10"],
            ["morning_3", "morning_flow_6", "morning_runner_8"]
        ];
        return (cat >= 0 && cat < order.size()) ? order[cat] : [];
    }

    //! Planned total seconds of a session definition.
    function totalSeconds(def) as Number {
        var steps = def[F_STEPS];
        var total = 0;
        for (var i = 0; i < steps.size(); i++) {
            total += steps[i][1];
        }
        return total;
    }

    function build() as Dictionary {
        var BR = Models.CAT_BREATHE;
        var MI = Models.CAT_MIND;
        var CI = Models.CAT_CIRCULATE;
        var MO = Models.CAT_MOBILITY;
        var SL = Models.CAT_SLEEP;
        var RE = Models.CAT_RECOVER;
        var WU = Models.CAT_WARMUP;
        var PR = Models.CAT_PREHAB;
        var TR = Models.CAT_TRAVEL;
        var DR = Models.CAT_DRILLS;
        var CO = Models.CAT_CORE;
        var DE = Models.CAT_DESK;
        var HI = Models.CAT_HIPS;
        var MW = Models.CAT_MORNING;
        return {
            "box_5" => ["Box Breathing", BR, [["box", 300]], "4-4-4-4 structured breathing", SAFETY_BREATH],
            "b478_4" => ["4-7-8", BR, [["b478", 240]], "Relaxing 4-7-8 rhythm", SAFETY_BREATH],
            "extexh_5" => ["Extended Exhale", BR, [["extexh", 300]], "4-6 gentle downshift", SAFETY_BREATH],
            "resonance_10" => ["Resonance", BR, [["resonance", 600]], "Slow 5-5 paced breathing", SAFETY_BREATH],
            "breath_coach_8" => ["Breath Coach", BR, [["hr_paced", 480]], "Pace adapts to your heart rate", SAFETY_BREATH],

            "gratitude_5" => ["Gratitude", MI, [["slowbreath", 60], ["gratitude", 240]],
                "Settle, then three good things", SAFETY_GENERAL],
            "unwind_8" => ["Mental Unwind", MI, [["slowbreath", 60], ["tension", 180], ["unwind", 240]],
                "Release the day", SAFETY_GENERAL],
            "mindful_5" => ["Mindful Breathing", MI, [["mindful", 300]], "Breath awareness", SAFETY_GENERAL],
            "bodyscan_10" => ["Body Scan", MI, [["bodyscan", 600]], "Feet to head awareness", SAFETY_GENERAL],
            "focus_3" => ["Focus Reset", MI, [["present", 180]], "Short present-moment reset", SAFETY_GENERAL],

            "leg_reset_5" => ["Leg Reset", CI, [["ankle_pumps", 60], ["ankle_circles", 60], ["legs_chair", 180]],
                "Ankle movement and elevation", SAFETY_ELEVATION],
            "leg_relief_10" => ["Leg Relief", CI, [["diaphragm", 120], ["ankle_pumps", 60], ["ankle_circles", 60],
                ["legs_wall", 300], ["transition", 60]], "Breathing, ankles, legs up the wall", SAFETY_ELEVATION],
            "desk_break_5" => ["Desk Break", CI, [["seated_march", 90], ["ankle_pumps", 60], ["heel_raises", 60],
                ["ankle_circles", 60], ["slowbreath", 30]], "Seated movement for long sitting", SAFETY_GENERAL],

            "circulation_8" => ["Circulation Boost", CI, [["ankle_pumps", 60], ["toe_curls", 60], ["ankle_circles", 60],
                ["heel_raises", 60], ["supine_elev", 240]], "Feet, ankles, elevation", SAFETY_ELEVATION],

            "joint_mobility_6" => ["Joint Mobility", MO, [["ankle_mob", 90], ["shoulder_mob", 90], ["hip_mobility", 90],
                ["thoracic_rot", 90]], "Ankles, hips, shoulders", SAFETY_GENERAL],
            "full_mobility_10" => ["Full Body Mobility", MO, [["hip_circles", 60], ["worlds_greatest", 120], ["hip_9090", 90],
                ["open_book", 120], ["thoracic_ext", 60], ["cross_body", 90], ["chest_opener", 60]],
                "Hips, spine and shoulders", SAFETY_GENERAL],
            "upper_body_6" => ["Upper Body Release", MO, [["shoulder_rolls", 60], ["cross_body", 120], ["chest_opener", 60],
                ["thoracic_ext", 60], ["neck_side", 60]], "Shoulders, chest, upper back", SAFETY_GENERAL],
            "lower_body_8" => ["Lower Body Mobility", MO, [["calf_stretch", 120], ["hip_mobility", 180],
                ["knee_bends", 60], ["childs_pose", 120]], "Calves, hips and back", SAFETY_GENERAL],
            "spine_6" => ["Spine Mobility", MO, [["cat_cow", 120], ["thoracic_rot", 120], ["childs_pose", 120]],
                "Gentle spinal movement", SAFETY_GENERAL],
            "neck_shoulder_5" => ["Neck & Shoulders", MO, [["shoulder_rolls", 60], ["neck_side", 120], ["slowbreath", 120]],
                "Release upper-body tension", SAFETY_GENERAL],

            "bedtime_breath_6" => ["Bedtime Breathing", SL, [["b478", 180], ["extexh", 180]],
                "Slow breathing for sleep", SAFETY_BREATH],
            "sleep_relax_10" => ["Sleep Relaxation", SL, [["bodyscan", 300], ["relax", 300]],
                "Body scan, then stillness", SAFETY_GENERAL],
            "night_mobility_8" => ["Gentle Night Mobility", SL, [["cat_cow", 90], ["childs_pose", 120], ["knee_chest", 120],
                ["hip_mobility", 120], ["relax", 30]], "Easy stretches before bed", SAFETY_GENERAL],
            "legs_rest_10" => ["Legs Elevated Rest", SL, [["slowbreath", 60], ["legs_wall", 420], ["transition", 60],
                ["relax", 60]], "Legs up, slow breathing", SAFETY_ELEVATION],
            "deep_rest_10" => ["Deep Rest", SL, [["reclined_butterfly", 180], ["supine_twist", 120],
                ["supported_rest", 300]], "Open hips, twist, rest", SAFETY_GENERAL],
            "wind_down_5" => ["5-Min Wind Down", SL, [["extexh", 180], ["relax", 120]], "Calm breathing before bed", SAFETY_BREATH],
            "evening_restore_20" => ["Evening Restore", SL, [["diaphragm", 180], ["cat_cow", 120], ["knee_chest", 120],
                ["legs_wall", 300], ["bodyscan", 300], ["relax", 180]], "Full evening routine", SAFETY_ELEVATION],

            "lower_reset_10" => ["Lower Body Reset", RE, [["calf_stretch", 120], ["quad_stretch", 120], ["hamstring", 120],
                ["hip_flexor", 120], ["knee_chest", 120]], "Calves, quads, hamstrings, hips", SAFETY_GENERAL],
            "easy_day_12" => ["Easy Day Recovery", RE, [["walk_cool", 120], ["cat_cow", 120], ["hip_mobility", 120],
                ["childs_pose", 120], ["legs_wall", 180], ["relax", 60]], "Gentle movement and rest", SAFETY_ELEVATION],
            "long_run_20" => ["Long Run Recovery", RE, [["walk_cool", 180], ["calf_stretch", 120], ["quad_stretch", 120],
                ["hamstring", 120], ["hip_flexor", 120], ["ankle_pumps", 60], ["legs_wall", 300], ["extexh", 180]],
                "Cooldown, stretch, elevate, breathe", SAFETY_ELEVATION],
            "full_recovery_15" => ["Full Body Recovery", RE, [["walk_cool", 120], ["knee_raise", 60], ["hip_circles", 60],
                ["worlds_greatest", 120], ["hamstring", 120], ["supine_twist", 120], ["chest_opener", 60],
                ["reclined_butterfly", 120], ["supported_rest", 120]], "Head-to-toe cooldown", SAFETY_GENERAL],
            "post_run_15" => ["Post-Run Downshift", RE, [["walk_cool", 120], ["calf_stretch", 120], ["quad_stretch", 120],
                ["hamstring", 120], ["hip_flexor", 120], ["legs_chair", 180], ["relax", 120]],
                "Cooldown, stretching, elevation", SAFETY_ELEVATION],
            "cooldown_5" => ["Workout Cooldown", RE, [["walk_cool", 120], ["calf_stretch", 120], ["relax", 60]],
                "Short gradual cooldown", SAFETY_GENERAL],

            "warmup_5" => ["Quick Warm Up", WU, [["walk_cool", 60], ["leg_swings", 60], ["high_knees", 60],
                ["butt_kicks", 60], ["ankle_bounce", 60]], "Raise the pulse before an easy run", SAFETY_WARMUP],
            "warmup_mobile_6" => ["Mobile Warm Up", WU, [["hip_circles", 60], ["worlds_greatest", 60], ["leg_swings", 60],
                ["leg_swings_side", 60], ["ankle_mob", 60], ["knee_raise", 60]], "Open hips and ankles first", SAFETY_WARMUP],
            "prerun_8" => ["Pre-Run Warm Up", WU, [["walk_cool", 60], ["hip_circles", 60], ["leg_swings", 60], ["leg_swings_side", 60],
                ["reverse_lunge", 90], ["high_knees", 60], ["butt_kicks", 60], ["ankle_bounce", 30]],
                "Dynamic routine before a run", SAFETY_WARMUP],

            "prehab_feet_7" => ["Foot & Ankle Strength", PR, [["slow_calf_raise", 120], ["single_leg_balance", 120],
                ["toe_curls", 60], ["ankle_circles", 60], ["ankle_mob", 60]], "Calves, ankles and balance", SAFETY_STRENGTH],
            "prehab_hips_8" => ["Hip & Glute Strength", PR, [["glute_bridge", 120], ["bird_dog", 120],
                ["single_leg_balance", 120], ["wall_sit", 60], ["glute_bridge", 60]], "Bridges, bird dog, balance",
                SAFETY_STRENGTH],
            "prehab_runner_12" => ["Runner Prehab", PR, [["walk_cool", 60], ["glute_bridge", 120], ["bird_dog", 120],
                ["reverse_lunge", 120], ["wall_sit", 60], ["slow_calf_raise", 120], ["single_leg_balance", 120]],
                "Light strength, 2-3 times a week", SAFETY_STRENGTH],

            "travel_seat_5" => ["In-Seat Reset", TR, [["seated_heel_toe", 60], ["ankle_circles", 60], ["seated_march", 60],
                ["shoulder_rolls", 60], ["neck_side", 60]], "Feet, legs and neck in your seat", SAFETY_TRAVEL],
            "travel_after_8" => ["After the Trip", TR, [["walk_cool", 120], ["calf_stretch", 120], ["hip_flexor", 120],
                ["chest_opener", 60], ["thoracic_ext", 60]], "Loosen up after long sitting", SAFETY_GENERAL],
            "travel_long_10" => ["Long Trip Routine", TR, [["seated_heel_toe", 90], ["seated_march", 90],
                ["seated_knee_hug", 120], ["ankle_circles", 60], ["shoulder_rolls", 60], ["neck_side", 60],
                ["cross_body", 60], ["slowbreath", 60]], "Every hour or two in your seat", SAFETY_TRAVEL],

            "drills_5" => ["Drill Primer", DR, [["walk_cool", 60], ["a_skip", 45], ["b_skip", 45], ["quick_feet", 30],
                ["straight_leg_bounds", 45], ["strides", 75]], "Form drills after an easy jog", SAFETY_DRILLS],
            "drills_speed_6" => ["Speed Prep", DR, [["walk_cool", 60], ["leg_swings_side", 45], ["ankle_bounce", 30],
                ["quick_feet", 45], ["a_skip", 45], ["straight_leg_bounds", 45], ["strides", 90]],
                "Quick feet before faster running", SAFETY_DRILLS],
            "drills_form_8" => ["Running Form Drills", DR, [["walk_cool", 60], ["leg_swings", 60], ["high_knees", 45],
                ["a_skip", 60], ["b_skip", 60], ["butt_kicks", 45], ["straight_leg_bounds", 45], ["quick_feet", 30],
                ["strides", 75]], "Skips, bounds and strides", SAFETY_DRILLS],

            "core_quick_3" => ["Core Express", CO, [["plank", 45], ["dead_bug", 60], ["hollow_hold", 30],
                ["side_plank", 45]], "Three-minute core check", SAFETY_CORE],
            "core_5" => ["Runner Core", CO, [["dead_bug", 60], ["glute_bridge", 60], ["plank", 45], ["side_plank", 45],
                ["bird_dog", 60], ["reverse_crunch", 30]], "A steady trunk for better form", SAFETY_CORE],
            "core_runner_8" => ["Core Strength", CO, [["dead_bug", 90], ["plank", 60], ["side_plank", 90],
                ["reverse_crunch", 60], ["hollow_hold", 45], ["bird_dog", 90], ["glute_bridge", 45]],
                "Planks, dead bug, bird dog", SAFETY_CORE],

            "desk_reset_3" => ["Desk Reset", DE, [["chin_tuck", 45], ["shoulder_rolls", 45], ["wrist_stretch", 45],
                ["back_extension", 45]], "Neck, shoulders and wrists", SAFETY_GENERAL],
            "desk_standup_5" => ["Stand-Up Break", DE, [["back_extension", 45], ["hip_flexor", 90], ["chest_opener", 45],
                ["cross_body", 60], ["walk_cool", 60]], "Open the hips and chest", SAFETY_GENERAL],
            "desk_full_6" => ["Keyboard Unwind", DE, [["chin_tuck", 60], ["shoulder_rolls", 45], ["neck_side", 60],
                ["wrist_stretch", 60], ["back_extension", 45], ["hip_flexor", 90]], "Undo hours at the keyboard",
                SAFETY_GENERAL],

            "hips_open_6" => ["Hip Opener", HI, [["hip_circles", 60], ["hip_9090", 90], ["pigeon", 120], ["frog", 90]],
                "90/90, pigeon and frog", SAFETY_HIP],
            "hips_post_run_8" => ["Post-Run Hips", HI, [["walk_cool", 60], ["hip_flexor", 120], ["pigeon", 120],
                ["frog", 60], ["hip_mobility", 120]], "Release tight hips after a run", SAFETY_HIP],
            "hips_deep_10" => ["Deep Hip Release", HI, [["hip_circles", 60], ["hip_flexor", 120], ["hip_9090", 90],
                ["pigeon", 120], ["frog", 90], ["reclined_butterfly", 120]], "Long holds for stiff hips", SAFETY_HIP],

            "morning_3" => ["Quick Wake-Up", MW, [["slowbreath", 30], ["cat_cow", 45], ["shoulder_rolls", 30],
                ["hip_circles", 30], ["knee_raise", 45]], "Breathe, move, start the day", SAFETY_GENERAL],
            "morning_flow_6" => ["Morning Flow", MW, [["diaphragm", 60], ["cat_cow", 60], ["worlds_greatest", 60],
                ["chest_opener", 45], ["hip_circles", 45], ["high_knees", 45], ["slowbreath", 45]],
                "Gentle full-body wake-up", SAFETY_GENERAL],
            "morning_runner_8" => ["Pre-Run Morning", MW, [["cat_cow", 60], ["hip_flexor", 90], ["leg_swings", 60],
                ["calf_stretch", 90], ["worlds_greatest", 60], ["ankle_mob", 60], ["high_knees", 60]],
                "Loosen up before an early run", SAFETY_GENERAL]
        };
    }
}

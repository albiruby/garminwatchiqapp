import Toybox.Lang;

module WorkoutParser {

    public function getActivePlan() as SwimModels.WorkoutPlan {
        var idx = StorageManager.getActivePresetIdx();
        if (idx == 0) {
            return buildPreset8x100();
        } else if (idx == 1) {
            return buildPresetCssThreshold();
        } else if (idx == 2) {
            return buildPresetSpeedDrill();
        } else if (idx == 3) {
            return buildPresetPyramid();
        } else if (idx == 4) {
            return parseCustomDsl(
                StorageManager.getCustomWorkoutName(),
                StorageManager.getCustomWorkoutDsl()
            );
        }
        return buildFromQuickBuilder(StorageManager.loadQuickBuilder());
    }

    public function getPresetTitle(idx as Number) as String {
        if (idx == 0) { return "8x100m FREE"; }
        if (idx == 1) { return "CSS 6x200m"; }
        if (idx == 2) { return "Speed & Drill"; }
        if (idx == 3) { return "Pyramid 1500m"; }
        if (idx == 4) { return "Custom (Phone)"; }
        return "Quick Builder";
    }

    // Preset 0 (matches mockup hero): WU 200m + 8x100m FREE R20s + CD 200m = 1200m
    public function buildPreset8x100() as SwimModels.WorkoutPlan {
        var steps = [] as Array<SwimModels.WorkoutStep>;
        steps.add(new SwimModels.WorkoutStep(
            "WARMUP • FREE", "WU • 200m", "FREE", 200, 20,
            SwimModels.KIND_WARMUP, false, 1, 1
        ));
        for (var i = 1; i <= 8; i++) {
            steps.add(new SwimModels.WorkoutStep(
                "SET " + i + "/8 • FREE",
                i + "/8 • 100m",
                "FREE", 100, 20,
                SwimModels.KIND_MAIN, false, i, 8
            ));
        }
        steps.add(new SwimModels.WorkoutStep(
            "COOLDOWN • EASY", "CD • 200m", "EASY", 200, 0,
            SwimModels.KIND_COOLDOWN, false, 1, 1
        ));
        return new SwimModels.WorkoutPlan("8x100m FREE", "REST 20s • 1200m", 1200, steps);
    }

    // Preset 1: CSS Threshold (1600m)
    public function buildPresetCssThreshold() as SwimModels.WorkoutPlan {
        var steps = [] as Array<SwimModels.WorkoutStep>;
        steps.add(new SwimModels.WorkoutStep(
            "WARMUP • FREE", "WU • 200m", "FREE", 200, 20,
            SwimModels.KIND_WARMUP, false, 1, 1
        ));
        for (var i = 1; i <= 6; i++) {
            steps.add(new SwimModels.WorkoutStep(
                "CSS " + i + "/6 • FREE",
                i + "/6 • 200m",
                "FREE", 200, 25,
                SwimModels.KIND_MAIN, false, i, 6
            ));
        }
        steps.add(new SwimModels.WorkoutStep(
            "COOLDOWN • EASY", "CD • 200m", "EASY", 200, 0,
            SwimModels.KIND_COOLDOWN, false, 1, 1
        ));
        return new SwimModels.WorkoutPlan("6x200m CSS", "REST 25s • 1600m", 1600, steps);
    }

    // Preset 2: Speed & Drill (900m)
    public function buildPresetSpeedDrill() as SwimModels.WorkoutPlan {
        var steps = [] as Array<SwimModels.WorkoutStep>;
        steps.add(new SwimModels.WorkoutStep(
            "WARMUP • FREE", "WU • 200m", "FREE", 200, 20,
            SwimModels.KIND_WARMUP, false, 1, 1
        ));
        for (var d = 1; d <= 4; d++) {
            steps.add(new SwimModels.WorkoutStep(
                "DRILL " + d + "/4 • KICK",
                "KICK " + d + "/4 • 50m",
                "KICK", 50, 15,
                SwimModels.KIND_DRILL, true, d, 4
            ));
        }
        for (var s = 1; s <= 8; s++) {
            steps.add(new SwimModels.WorkoutStep(
                "FAST " + s + "/8 • FREE",
                s + "/8 • 50m",
                "FREE", 50, 20,
                SwimModels.KIND_MAIN, false, s, 8
            ));
        }
        steps.add(new SwimModels.WorkoutStep(
            "COOLDOWN • EASY", "CD • 100m", "EASY", 100, 0,
            SwimModels.KIND_COOLDOWN, false, 1, 1
        ));
        return new SwimModels.WorkoutPlan("SPEED & DRILL", "REST 20s • 900m", 900, steps);
    }

    // Preset 3: Pyramid (1500m)
    public function buildPresetPyramid() as SwimModels.WorkoutPlan {
        var steps = [] as Array<SwimModels.WorkoutStep>;
        steps.add(new SwimModels.WorkoutStep(
            "WARMUP • FREE", "WU • 200m", "FREE", 200, 20,
            SwimModels.KIND_WARMUP, false, 1, 1
        ));
        var dists = [100, 200, 300, 200, 100] as Array<Number>;
        for (var i = 0; i < dists.size(); i++) {
            var d = dists[i];
            steps.add(new SwimModels.WorkoutStep(
                "PYR " + (i + 1) + "/5 • FREE",
                (i + 1) + "/5 • " + d + "m",
                "FREE", d, 20,
                SwimModels.KIND_MAIN, false, i + 1, 5
            ));
        }
        for (var k = 1; k <= 4; k++) {
            steps.add(new SwimModels.WorkoutStep(
                "KICK " + k + "/4 • DRILL",
                "KICK " + k + "/4 • 50m",
                "KICK", 50, 15,
                SwimModels.KIND_DRILL, true, k, 4
            ));
        }
        steps.add(new SwimModels.WorkoutStep(
            "COOLDOWN • EASY", "CD • 200m", "EASY", 200, 0,
            SwimModels.KIND_COOLDOWN, false, 1, 1
        ));
        return new SwimModels.WorkoutPlan("PYRAMID 1500", "REST 20s • 1500m", 1500, steps);
    }

    // Preset 5: On-Watch Quick Builder
    public function buildFromQuickBuilder(cfg as SwimModels.QuickBuilderConfig) as SwimModels.WorkoutPlan {
        var steps = [] as Array<SwimModels.WorkoutStep>;
        var total = 0;

        if (cfg.includeWuCd) {
            steps.add(new SwimModels.WorkoutStep(
                "WARMUP • FREE", "WU • 200m", "FREE", 200, cfg.restSeconds,
                SwimModels.KIND_WARMUP, false, 1, 1
            ));
            total += 200;
        }

        for (var i = 1; i <= cfg.reps; i++) {
            var restForStep = (i == cfg.reps && !cfg.includeWuCd) ? 0 : cfg.restSeconds;
            steps.add(new SwimModels.WorkoutStep(
                "SET " + i + "/" + cfg.reps + " • FREE",
                i + "/" + cfg.reps + " • " + cfg.repDistance + "m",
                "FREE", cfg.repDistance, restForStep,
                SwimModels.KIND_MAIN, false, i, cfg.reps
            ));
            total += cfg.repDistance;
        }

        if (cfg.includeWuCd) {
            steps.add(new SwimModels.WorkoutStep(
                "COOLDOWN • EASY", "CD • 200m", "EASY", 200, 0,
                SwimModels.KIND_COOLDOWN, false, 1, 1
            ));
            total += 200;
        }

        var headline = cfg.reps + "x" + cfg.repDistance + "m FREE";
        var sub = "REST " + cfg.restSeconds + "s • " + total + "m";
        return new SwimModels.WorkoutPlan(headline, sub, total, steps);
    }

    // Preset 4: Parse custom DSL from Connect IQ mobile settings
    // Format: "WU 200 R20 | 8x100 FREE R20 | 4x50 KICK R15 | CD 200"
    public function parseCustomDsl(customName as String, dsl as String) as SwimModels.WorkoutPlan {
        var segments = splitByChar(dsl, '|');
        var steps = [] as Array<SwimModels.WorkoutStep>;
        var totalMeters = 0;
        var primaryRest = 20;
        var hasPrimaryRest = false;

        for (var s = 0; s < segments.size(); s++) {
            var seg = trimString(segments[s]).toUpper();
            if (seg.length() == 0) {
                continue;
            }
            var tokens = splitWhitespace(seg);
            if (tokens.size() == 0) {
                continue;
            }

            var reps = 1;
            var dist = 100;
            var rest = 20;
            var stroke = "FREE";
            var kind = SwimModels.KIND_MAIN;
            var isDrill = false;

            for (var t = 0; t < tokens.size(); t++) {
                var tok = tokens[t];
                if (tok.equals("WU") || tok.equals("WARMUP")) {
                    kind = SwimModels.KIND_WARMUP;
                } else if (tok.equals("CD") || tok.equals("COOLDOWN")) {
                    kind = SwimModels.KIND_COOLDOWN;
                    rest = 0;
                } else if (tok.equals("DRILL") || tok.equals("KICK")) {
                    kind = SwimModels.KIND_DRILL;
                    stroke = tok;
                    isDrill = true;
                } else if (tok.equals("FREE") || tok.equals("BACK") || tok.equals("BREAST") ||
                           tok.equals("FLY") || tok.equals("IM") || tok.equals("PULL") || tok.equals("EASY")) {
                    stroke = tok;
                } else if (startsWithChar(tok, 'R') && tok.length() >= 2) {
                    var restStr = tok.substring(1, tok.length());
                    if (restStr != null) {
                        var parsedRest = parseLeadingInt(restStr);
                        if (parsedRest >= 0 && parsedRest <= 300) {
                            rest = parsedRest;
                        }
                    }
                } else if (tok.find("X") != null) {
                    var xIdx = tok.find("X");
                    if (xIdx != null && xIdx > 0 && xIdx < tok.length() - 1) {
                        var left = tok.substring(0, xIdx);
                        var right = tok.substring(xIdx + 1, tok.length());
                        if (left != null && right != null) {
                            var rVal = parseLeadingInt(left);
                            var dVal = parseLeadingInt(right);
                            if (rVal >= 1 && rVal <= 40) { reps = rVal; }
                            if (dVal >= 20 && dVal <= 5000) { dist = dVal; }
                        }
                    }
                } else {
                    var maybeDist = parseLeadingInt(tok);
                    if (maybeDist >= 20 && maybeDist <= 5000) {
                        dist = maybeDist;
                    }
                }
            }

            if (kind == SwimModels.KIND_MAIN && !hasPrimaryRest) {
                primaryRest = rest;
                hasPrimaryRest = true;
            }

            for (var r = 1; r <= reps; r++) {
                var title = "";
                var shortLbl = "";
                if (kind == SwimModels.KIND_WARMUP) {
                    title = "WARMUP • " + stroke;
                    shortLbl = "WU • " + dist + "m";
                } else if (kind == SwimModels.KIND_COOLDOWN) {
                    title = "COOLDOWN • " + stroke;
                    shortLbl = "CD • " + dist + "m";
                } else if (kind == SwimModels.KIND_DRILL) {
                    title = stroke + " " + r + "/" + reps;
                    shortLbl = stroke + " " + r + "/" + reps + " • " + dist + "m";
                } else {
                    title = "SET " + r + "/" + reps + " • " + stroke;
                    shortLbl = r + "/" + reps + " • " + dist + "m";
                }

                steps.add(new SwimModels.WorkoutStep(
                    title, shortLbl, stroke, dist, rest, kind, isDrill, r, reps
                ));
                totalMeters += dist;
            }
        }

        if (steps.size() == 0) {
            return buildPreset8x100();
        }

        // Last step has no trailing rest
        steps[steps.size() - 1].restSeconds = 0;

        var titleOut = trimString(customName);
        if (titleOut.length() == 0) {
            titleOut = "LANEPILOT";
        }
        var subOut = "REST " + primaryRest + "s • " + totalMeters + "m";
        return new SwimModels.WorkoutPlan(titleOut, subOut, totalMeters, steps);
    }

    // --- String parsing utilities ---

    function splitByChar(input as String, delim as Char) as Array<String> {
        var result = [] as Array<String>;
        var chars = input.toCharArray();
        var current = "";
        for (var i = 0; i < chars.size(); i++) {
            if (chars[i] == delim) {
                result.add(current);
                current = "";
            } else {
                current += chars[i].toString();
            }
        }
        result.add(current);
        return result;
    }

    function splitWhitespace(input as String) as Array<String> {
        var result = [] as Array<String>;
        var chars = input.toCharArray();
        var current = "";
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i];
            if (c == ' ' || c == '\t' || c == ',') {
                if (current.length() > 0) {
                    result.add(current);
                    current = "";
                }
            } else {
                current += c.toString();
            }
        }
        if (current.length() > 0) {
            result.add(current);
        }
        return result;
    }

    function trimString(input as String) as String {
        var chars = input.toCharArray();
        var start = 0;
        var end = chars.size() - 1;
        while (start <= end && (chars[start] == ' ' || chars[start] == '\t' || chars[start] == '\n' || chars[start] == '\r')) {
            start++;
        }
        while (end >= start && (chars[end] == ' ' || chars[end] == '\t' || chars[end] == '\n' || chars[end] == '\r')) {
            end--;
        }
        if (start > end) {
            return "";
        }
        var sub = input.substring(start, end + 1);
        return (sub != null) ? sub : "";
    }

    function startsWithChar(s as String, c as Char) as Boolean {
        if (s.length() == 0) {
            return false;
        }
        var arr = s.toCharArray();
        return arr[0] == c;
    }

    function parseLeadingInt(s as String) as Number {
        var chars = s.toCharArray();
        var digits = "";
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i];
            if (c >= '0' && c <= '9') {
                digits += c.toString();
            } else {
                break;
            }
        }
        if (digits.length() == 0) {
            return -1;
        }
        var n = digits.toNumber();
        return (n != null) ? n : -1;
    }
}

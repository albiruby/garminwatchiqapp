"""Animation variants (pattern + grip + equipment) and the Garmin exercise
map. Every Garmin exercise points at one variant; variants are shared, so the
watch stores a few dozen animations, not one per exercise.

SQUAT_MAP values: (variant, approx). approx=True means the animation shows
the closest base movement, not the exact one (listed in the report)."""
import patterns as pt  # noqa: I001  (sets sys.path)
import motion_model as mm

AT_HANDS, AT_BACK, AT_FRONT, AT_ELBOW = 0, 1, 2, 3
BB_BACK = [mm.EQ_BARBELL, AT_BACK, 0]
BB_FRONT = [mm.EQ_BARBELL, AT_FRONT, 0]
BB_HANDS = [mm.EQ_BARBELL, AT_HANDS, 0]
BB_ELBOW = [mm.EQ_BARBELL, AT_ELBOW, 0]
BODYBAR = [mm.EQ_BAR, AT_BACK, 0]
DB_SIDES = [mm.EQ_DB, AT_HANDS, 1]
DB_ONE = [mm.EQ_DB, AT_HANDS, 0]
DB_ENDS = [mm.EQ_DB_END, AT_HANDS, 1]
DB_END1 = [mm.EQ_DB_END, AT_HANDS, 0]
KB = [mm.EQ_KB, AT_HANDS, 0]
KB_SW = [mm.EQ_KB_SWING, AT_HANDS, 0]
BALL = [mm.EQ_BALL, AT_HANDS, 0]
BAND = [mm.EQ_BAND, AT_HANDS, 1]
PLATE_BACK = [mm.EQ_PLATE, AT_BACK, 0]

# cue text (English source; Indonesian in tools/l10n via WK_CUE_ID)
CUES = []


def cue(text):
    if text not in CUES:
        CUES.append(text)
    return CUES.index(text)


def V(fn, *args, c=None, **kw):
    """Variant factory: called lazily so every build is fresh."""
    def build():
        a = fn(*args, **kw)
        if c:
            a["cue"] = cue(c)
        return a
    return build


SQ, BOX, JUMP, THR, CLEAN, SWING, SUMO = (pt.squat_anim, pt.box_squat_anim, pt.jump_squat_anim, pt.thruster_anim,
                                          pt.squat_clean_anim, pt.swing_anim, pt.sumo_anim)

VARIANTS = {
    # --- fallback: exercises without their own animation yet -----------------------------------------------------------
    "pending": V(pt.stand_anim, c="Animation coming soon"),
    # --- squat family ------------------------------------------------------
    "sq_bw": V(SQ, "reach", c="Chest up, knees out"),
    "sq_db": V(SQ, "sides", DB_SIDES, bal=3.0, c="Chest up, knees out"),
    "sq_db1": V(SQ, "sides", DB_ONE, bal=3.0, c="Stay square, brace"),
    "sq_band": V(SQ, "front_rack", BAND, bal=4.5, c="Push the band up"),
    "sq_prisoner": V(SQ, "prisoner", None, bal=3.5, c="Elbows open, chest up"),
    "sq_prisoner_w": V(SQ, "prisoner", PLATE_BACK, bal=3.5, c="Elbows open, chest up"),
    "sq_braced": V(SQ, "chest", None, bal=3.5, c="Brace, sit between heels"),
    "sq_back_bb": V(SQ, "back_rack", BB_BACK, bal=3.0, c="Bar over mid-foot"),
    "sq_back_bar": V(SQ, "back_rack", BODYBAR, bal=3.0, c="Bar over mid-foot"),
    "sq_quarter_bb": V(SQ, "back_rack", BB_BACK, depth=0.45, bal=3.0, c="Short, fast drive"),
    "sq_heels_bb": V(SQ, "back_rack", BB_BACK, heel_up=16.0, shin_b=-124.0, bal=4.0, c="Heels up, knees forward"),
    "sq_siff_bb": V(SQ, "back_rack", BB_BACK, heel_up=30.0, depth=0.8, shin_b=-132.0, thigh_b=-18.0, bal=6.0,
                    c="Up on toes, knees travel"),
    "sq_heels_bw": V(SQ, "reach", None, heel_up=24.0, shin_b=-124.0, bal=4.0, c="Stay tall on the toes"),
    "sq_front_bb": V(SQ, "front_rack", BB_FRONT, shin_b=-120.0, bal=5.0, c="Elbows high, chest up"),
    "sq_front_db": V(SQ, "front_rack", DB_ENDS, shin_b=-120.0, bal=5.0, c="Elbows high, chest up"),
    "sq_goblet_db": V(SQ, "goblet", DB_END1, shin_b=-120.0, bal=4.5, c="Elbows inside knees"),
    "sq_goblet_kb": V(SQ, "goblet", KB, shin_b=-120.0, bal=4.5, c="Elbows inside knees"),
    "sq_ball": V(SQ, "goblet", BALL, shin_b=-120.0, bal=4.5, c="Hug the ball, sit deep"),
    "sq_overhead_bb": V(SQ, "overhead", BB_HANDS, shin_b=-122.0, bal=5.5, c="Push the bar to the sky"),
    "sq_overhead_db": V(SQ, "overhead", DB_ENDS, shin_b=-122.0, bal=5.5, c="Lock the arms out"),
    "sq_overhead_db1": V(SQ, "overhead_one", DB_END1, shin_b=-122.0, bal=5.0, c="Lock the arm out"),
    "sq_hack_bb": V(SQ, "behind", BB_HANDS, bal=2.0, c="Bar behind the legs"),
    "sq_zercher": V(SQ, "zercher", BB_ELBOW, shin_b=-118.0, bal=4.5, c="Bar in the elbows"),
    "sq_suitcase": V(SQ, "sides", DB_ONE, bal=3.0, c="Stay square, brace"),
    "sumo_bw": V(SUMO, "chest", None, c="Knees over the toes"),
    "sumo_db": V(SUMO, "sides", DB_SIDES, c="Knees over the toes"),
    "sumo_kb": V(SUMO, "sides", KB, c="Knees over the toes"),
    "sumo_goblet": V(SUMO, "goblet", DB_END1, c="Knees over the toes"),
    "sumo_bb": V(SUMO, "back_rack", BB_BACK, c="Knees over the toes"),
    "plie_bw": V(SUMO, "hips", None, depth=0.8, c="Tall spine, knees open"),
    "plie_db": V(SUMO, "sides", DB_ONE, depth=0.8, c="Tall spine, knees open"),
    "releve": V(pt.releve_anim, c="Rise high, lower slowly"),
    "sumo_high_pull": V(pt.high_pull_anim, KB, c="Elbows high and wide"),
    "box_bw": V(BOX, "reach", c="Sit back, tap, stand"),
    "box_bb": V(BOX, "back_rack", BB_BACK, c="Sit back, tap, stand"),
    "box_chop": V(BOX, "reach", None, True, c="Chop down, reach high"),
    "box_chop_ball": V(BOX, "reach", BALL, True, c="Chop down, reach high"),
    "wall_sit": V(pt.wall_squat_anim, True, c="Back flat, knees at 90"),
    "wall_sit_db": V(pt.wall_squat_anim, True, DB_SIDES, c="Back flat, knees at 90"),
    "wall_swiss": V(pt.wall_squat_anim, False, None, True, c="Roll the ball down"),
    "wall_swiss_db": V(pt.wall_squat_anim, False, DB_SIDES, True, c="Roll the ball down"),
    "split_bw": V(pt.split_anim, "hips", c="Drop the back knee"),
    "split_db": V(pt.split_anim, "sides", DB_SIDES, c="Drop the back knee"),
    "stag_bw": V(pt.split_anim, "reach", None, staggered=True, c="Weight on the front leg"),
    "stag_db": V(pt.split_anim, "sides", DB_SIDES, staggered=True, c="Weight on the front leg"),
    "pistol": V(pt.single_leg_anim, "forward", "forward", c="Heel down, leg long"),
    "pistol_kb": V(pt.single_leg_anim, "forward", "goblet", KB, c="Heel down, leg long"),
    "sl_partial": V(pt.single_leg_anim, "hang", "reach", depth=0.5, c="Knee over the toes"),
    "sl_partial_db": V(pt.single_leg_anim, "hang", "sides", DB_SIDES, depth=0.5, c="Knee over the toes"),
    "sl_elev": V(pt.single_leg_anim, "hang", "reach", depth=0.8, step=12.0, c="Hips back, knee steady"),
    "sl_elev_db": V(pt.single_leg_anim, "hang", "sides", DB_SIDES, depth=0.8, step=12.0, c="Hips back, knee steady"),
    "sl_box": V(pt.single_leg_anim, "forward", "forward", None, depth=0.85, box=True, c="Sit to the bench"),
    "sl_box_db": V(pt.single_leg_anim, "forward", "goblet", DB_END1, depth=0.85, box=True, c="Sit to the bench"),
    "fig4": V(pt.single_leg_anim, "figure_four", "chest", depth=0.7, c="Ankle on the knee"),
    "fig4_db": V(pt.single_leg_anim, "figure_four", "goblet", DB_END1, depth=0.7, c="Ankle on the knee"),
    "step_bw": V(pt.step_up_anim, "hips", c="Drive through the heel"),
    "step_db": V(pt.step_up_anim, "sides", DB_SIDES, c="Drive through the heel"),
    "step_bb": V(pt.step_up_anim, "back_rack", BB_BACK, c="Drive through the heel"),
    "jump_sq": V(JUMP, "reach", c="Land soft, sink back"),
    "thruster_bb": V(THR, BB_HANDS, c="Drive and press"),
    "thruster_db": V(THR, DB_ENDS, c="Drive and press"),
    "wall_ball": V(THR, BALL, "goblet", ball=True, c="Squat, drive, throw"),
    "clean_db": V(CLEAN, DB_ENDS, c="Pull, drop, catch"),
    "snatch_bb": V(CLEAN, BB_HANDS, True, c="Pull, drop under the bar"),
    "snatch_db": V(CLEAN, DB_END1, True, c="Pull, drop, punch up"),
    "kb_swing": V(SWING, KB_SW, c="Snap the hips"),
    "kb_swing_oh": V(SWING, KB_SW, True, c="Snap the hips, arms long"),
    "leg_press": V(pt.leg_press_anim, c="Push the platform away"),
}

SQUAT_MAP = {
    "legPress": ("leg_press", False),
    "backSquatWithBodyBar": ("sq_back_bar", False),
    "backSquats": ("sq_back_bb", False),
    "weightedBackSquats": ("sq_back_bb", False),
    "balancingSquat": ("sq_heels_bw", True),
    "weightedBalancingSquat": ("sq_heels_bb", True),
    "barbellBackSquat": ("sq_back_bb", False),
    "barbellBoxSquat": ("box_bb", False),
    "barbellFrontSquat": ("sq_front_bb", False),
    "barbellHackSquat": ("sq_hack_bb", False),
    "barbellHangSquatSnatch": ("snatch_bb", False),
    "barbellLateralStepUp": ("step_bb", True),
    "barbellQuarterSquat": ("sq_quarter_bb", False),
    "barbellSiffSquat": ("sq_siff_bb", False),
    "barbellSquatSnatch": ("snatch_bb", False),
    "barbellSquatWithHeelsRaised": ("sq_heels_bb", False),
    "barbellStepover": ("step_bb", True),
    "barbellStepUp": ("step_bb", False),
    "benchSquatWithRotationalChop": ("box_chop", True),
    "weightedBenchSquatWithRotationalChop": ("box_chop_ball", True),
    "bodyWeightWallSquat": ("wall_sit", False),
    "weightedWallSquat": ("wall_sit_db", False),
    "boxStepSquat": ("step_bw", True),
    "weightedBoxStepSquat": ("step_db", True),
    "bracedSquat": ("sq_braced", False),
    "crossedArmBarbellFrontSquat": ("sq_front_bb", False),
    "crossoverDumbbellStepUp": ("step_db", True),
    "dumbbellFrontSquat": ("sq_front_db", False),
    "dumbbellSplitSquat": ("split_db", False),
    "dumbbellSquat": ("sq_db", False),
    "dumbbellSquatClean": ("clean_db", False),
    "dumbbellStepover": ("step_db", True),
    "dumbbellStepUp": ("step_db", False),
    "elevatedSingleLegSquat": ("sl_elev", False),
    "weightedElevatedSingleLegSquat": ("sl_elev_db", False),
    "figureFourSquats": ("fig4", False),
    "weightedFigureFourSquats": ("fig4_db", False),
    "gobletSquat": ("sq_goblet_db", False),
    "kettlebellSquat": ("sq_goblet_kb", False),
    "kettlebellSwingOverhead": ("kb_swing_oh", False),
    "kettlebellSwingWithFlipToSquat": ("sq_goblet_kb", True),
    "lateralDumbbellStepUp": ("step_db", True),
    "oneLeggedSquat": ("pistol", False),
    "overheadDumbbellSquat": ("sq_overhead_db", False),
    "overheadSquat": ("sq_overhead_bb", False),
    "partialSingleLegSquat": ("sl_partial", False),
    "weightedPartialSingleLegSquat": ("sl_partial_db", False),
    "pistolSquat": ("pistol", False),
    "weightedPistolSquat": ("pistol_kb", False),
    "plieSlides": ("plie_bw", True),
    "weightedPlieSlides": ("plie_db", True),
    "plieSquat": ("plie_bw", False),
    "weightedPlieSquat": ("plie_db", False),
    "prisonerSquat": ("sq_prisoner", False),
    "weightedPrisonerSquat": ("sq_prisoner_w", False),
    "singleLegBenchGetUp": ("sl_box", False),
    "weightedSingleLegBenchGetUp": ("sl_box_db", False),
    "singleLegBenchSquat": ("sl_box", False),
    "weightedSingleLegBenchSquat": ("sl_box_db", False),
    "singleLegSquatOnSwissBall": ("split_bw", True),
    "weightedSingleLegSquatOnSwissBall": ("split_db", True),
    "squat": ("sq_bw", False),
    "weightedSquat": ("sq_db", False),
    "squatsWithBand": ("sq_band", False),
    "staggeredSquat": ("stag_bw", False),
    "weightedStaggeredSquat": ("stag_db", False),
    "stepUp": ("step_bw", False),
    "weightedStepUp": ("step_db", False),
    "suitcaseSquats": ("sq_suitcase", False),
    "sumoSquat": ("sumo_bw", False),
    "sumoSquatSlideIn": ("sumo_bw", True),
    "weightedSumoSquatSlideIn": ("sumo_kb", True),
    "sumoSquatToHighPull": ("sumo_high_pull", False),
    "sumoSquatToStand": ("sumo_bw", True),
    "weightedSumoSquatToStand": ("sumo_kb", True),
    "sumoSquatWithRotation": ("sumo_bw", True),
    "weightedSumoSquatWithRotation": ("sumo_kb", True),
    "swissBallBodyWeightWallSquat": ("wall_swiss", False),
    "weightedSwissBallWallSquat": ("wall_swiss_db", False),
    "thrusters": ("thruster_bb", False),
    "unevenSquat": ("stag_bw", True),
    "weightedUnevenSquat": ("stag_db", True),
    "waistSlimmingSquat": ("sq_bw", True),
    "wallBall": ("wall_ball", False),
    "wideStanceBarbellSquat": ("sumo_bb", False),
    "wideStanceGobletSquat": ("sumo_goblet", False),
    "zercherSquat": ("sq_zercher", False),
    "kbsOverhead": ("kb_swing_oh", False),
    "squatAndSideKick": ("sq_bw", True),
    "squatJumpsInNOut": ("jump_sq", True),
    "pilatesPlieSquatsParallelTurnedOutFlatAndHeels": ("releve", True),
    "releveStraightLegAndKneeBentWithOneLegVariation": ("releve", True),
    "alternatingBoxDumbbellStepUps": ("step_db", False),
    "dumbbellOverheadSquatSingleArm": ("sq_overhead_db1", False),
    "dumbbellSquatSnatch": ("snatch_db", False),
    "medicineBallSquat": ("sq_ball", False),
    "wallBallSquatAndPress": ("wall_ball", False),
    "squatAmericanSwing": ("kb_swing_oh", False),
    "airSquat": ("sq_bw", False),
    "dumbbellThrusters": ("thruster_db", False),
    "overheadBarbellSquat": ("sq_overhead_bb", False),
}

CATEGORY_MAPS = {"Squat": SQUAT_MAP}

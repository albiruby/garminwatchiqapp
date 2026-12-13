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

# ---- stage B: lunges, deadlifts, bench presses ---------------------------------------------------------------------------
import patterns_b as pb  # noqa: E402

BB_OH = [mm.EQ_BARBELL, AT_HANDS, 0]
KB_BOTH = [mm.EQ_KB, AT_HANDS, 1]
LUNGE, JLUNGE, DL, BENCH = pb.lunge_anim, pb.split_jump_anim, pb.deadlift_anim, pb.bench_press_anim
C_LUNGE, C_BULG, C_BOX = "Front knee over the ankle", "Drop the back knee", "Step up, sink down"
C_DL, C_RDL, C_SLD = "Push the floor away", "Hips back, soft knees", "Legs long, hips back"

VARIANTS_B = {
    # --- lunge family --------------------------------------------------------------------------------------------------
    "lunge_fw": V(LUNGE, "forward", "hips", c=C_LUNGE),
    "lunge_fw_reach": V(LUNGE, "forward", "reach", c=C_LUNGE),
    "lunge_fw_db": V(LUNGE, "forward", "sides", DB_SIDES, c=C_LUNGE),
    "lunge_fw_db1": V(LUNGE, "forward", "sides", DB_ONE, c="Stay square, brace"),
    "lunge_fw_bb": V(LUNGE, "forward", "back_rack", BB_BACK, c=C_LUNGE),
    "lunge_fw_oh": V(LUNGE, "forward", "overhead", BB_OH, c="Lock the arms out"),
    "lunge_fw_oh_db": V(LUNGE, "forward", "overhead", DB_ENDS, c="Lock the arms out"),
    "lunge_rev": V(LUNGE, "reverse", "hips", c=C_LUNGE),
    "lunge_rev_reach": V(LUNGE, "reverse", "reach", c=C_LUNGE),
    "lunge_rev_db": V(LUNGE, "reverse", "sides", DB_SIDES, c=C_LUNGE),
    "lunge_rev_db1": V(LUNGE, "reverse", "sides", DB_ONE, c="Stay square, brace"),
    "lunge_rev_bb": V(LUNGE, "reverse", "back_rack", BB_BACK, c=C_LUNGE),
    "lunge_rev_oh_db": V(LUNGE, "reverse", "overhead", DB_ENDS, c="Lock the arms out"),
    "lunge_hold": V(LUNGE, "forward", "hips", hold=True, c="Hold low, squeeze in"),
    "box_lunge": V(LUNGE, "forward", "hips", front_y=12.0, c=C_BOX),
    "box_lunge_db": V(LUNGE, "forward", "sides", DB_SIDES, front_y=12.0, c=C_BOX),
    "box_lunge_bb": V(LUNGE, "forward", "back_rack", BB_BACK, front_y=12.0, c=C_BOX),
    "bulgarian": V(LUNGE, "reverse", "hips", rear_y=18.0, step=False, c=C_BULG),
    "bulgarian_db": V(LUNGE, "reverse", "sides", DB_SIDES, rear_y=18.0, step=False, c=C_BULG),
    "bulgarian_bb": V(LUNGE, "reverse", "back_rack", BB_BACK, rear_y=18.0, step=False, c=C_BULG),
    "bulgarian_oh": V(LUNGE, "reverse", "overhead", BB_OH, rear_y=18.0, step=False, c="Lock the arms out"),
    "bulgarian_oh_db": V(LUNGE, "reverse", "overhead", DB_ENDS, rear_y=18.0, step=False, c="Lock the arms out"),
    "ffe_split_db": V(LUNGE, "forward", "sides", DB_SIDES, front_y=10.0, step=False, c=C_BULG),
    "ffe_split_bb": V(LUNGE, "forward", "back_rack", BB_BACK, front_y=10.0, step=False, c=C_BULG),
    "split_bb": V(pt.split_anim, "back_rack", BB_BACK, c=C_BULG),
    "split_front_bb": V(pt.split_anim, "front_rack", BB_FRONT, c="Elbows high, chest up"),
    "split_oh_db": V(pt.split_anim, "overhead", DB_ENDS, c="Lock the arms out"),
    "split_oh_bb": V(pt.split_anim, "overhead", BB_OH, c="Lock the arms out"),
    "jump_lunge": V(JLUNGE, "reach", c="Switch legs in the air"),
    "jump_lunge_db": V(JLUNGE, "sides", DB_SIDES, c="Switch legs in the air"),
    # --- deadlift family -----------------------------------------------------------------------------------------------
    "dl_bb": V(DL, BB_HANDS, 22.0, 112.0, c=C_DL),
    "dl_db": V(DL, DB_SIDES, 22.0, 112.0, 12.0, c=C_DL),
    "dl_db1": V(DL, DB_ONE, 22.0, 112.0, 12.0, c="Stay square, brace"),
    "dl_kb": V(DL, KB, 20.0, 112.0, 12.0, bar_at=4.0, c=C_DL),
    "dl_trap": V(DL, BB_HANDS, 18.0, 112.0, 12.0, bar_at=1.0, c="Handles by your sides"),
    "dl_sumo": V(DL, BB_HANDS, 8.0, 104.0, c="Knees out, chest up"),
    "dl_sumo_kb": V(DL, KB, 8.0, 104.0, 12.0, bar_at=4.0, c="Knees out, chest up"),
    "rack_pull": V(DL, BB_HANDS, 22.0, 112.0, partial=0.6, c="Short pull, lock out"),
    "rdl_bb": V(DL, BB_HANDS, 4.0, 22.0, 24.0, c=C_RDL),
    "rdl_db": V(DL, DB_SIDES, 4.0, 22.0, 24.0, c=C_RDL),
    "sld_bb": V(DL, BB_HANDS, 2.0, 10.0, 18.0, c=C_SLD),
    "sld_db": V(DL, DB_SIDES, 2.0, 10.0, 18.0, c=C_SLD),
    "sl_rdl_db": V(DL, DB_ONE, 2.0, 18.0, 16.0, single=True, c=C_RDL),
    "sl_rdl_bb": V(DL, BB_HANDS, 2.0, 18.0, 16.0, single=True, c=C_RDL),
    "sl_rdl_row": V(DL, DB_ONE, 2.0, 18.0, 16.0, single=True, row=True, c="Pull to the hip"),
    # --- bench press family --------------------------------------------------------------------------------------------
    "bench_bb": V(BENCH, BB_HANDS, c="Bar to the lower chest"),
    "bench_db": V(BENCH, DB_ENDS, c="Elbows at an angle, press"),
    "bench_db1": V(BENCH, DB_END1, one=True, c="Stay square, brace"),
    "bench_kb": V(BENCH, KB_BOTH, c="Elbows at an angle, press"),
    "bench_board": V(BENCH, BB_HANDS, partial=0.35, c="Short press, lock out"),
    "bench_lockout": V(BENCH, BB_HANDS, partial=0.6, c="Short press, lock out"),
    "bench_iso": V(BENCH, BB_HANDS, hold=True, c="Hold the bar still"),
    "bench_triple": V(BENCH, BB_HANDS, pause=True, c="Pause, pause, press"),
    "incline_bb": V(BENCH, BB_HANDS, 150.0, c="Bar to the upper chest"),
    "incline_db": V(BENCH, DB_ENDS, 150.0, c="Elbows at an angle, press"),
    "decline_db": V(BENCH, DB_ENDS, 196.0, c="Elbows at an angle, press"),
    "floor_bb": V(BENCH, BB_HANDS, floor=True, c="Elbows touch, press up"),
    "floor_db": V(BENCH, DB_ENDS, floor=True, c="Elbows touch, press up"),
    "floor_db1": V(BENCH, DB_END1, floor=True, one=True, c="Elbows touch, press up"),
    "ball_db": V(BENCH, DB_ENDS, ball=True, c="Hips up, press up"),
    "ball_db1": V(BENCH, DB_END1, ball=True, one=True, c="Hips up, press up"),
    "cable_press": V(pb.standing_press_anim, None, c="Press straight ahead"),
}
VARIANTS.update(VARIANTS_B)


LUNGE_MAP = {
    "overheadLunge": ("lunge_fw_oh", False), "lungeMatrix": ("lunge_fw", True),
    "weightedLungeMatrix": ("lunge_fw_db", True), "alternatingBarbellForwardLunge": ("lunge_fw_bb", False),
    "alternatingDumbbellLungeWithReach": ("lunge_fw_db", True), "backFootElevatedDumbbellSplitSquat": ("bulgarian_db", False),
    "barbellBoxLunge": ("box_lunge_bb", False), "barbellBulgarianSplitSquat": ("bulgarian_bb", False),
    "barbellCrossoverLunge": ("lunge_rev_bb", True), "barbellFrontSplitSquat": ("split_front_bb", False),
    "barbellLunge": ("lunge_fw_bb", False), "barbellReverseLunge": ("lunge_rev_bb", False),
    "barbellSideLunge": ("sumo_bb", True), "barbellSplitSquat": ("split_bb", False),
    "coreControlRearLunge": ("lunge_rev_reach", False), "diagonalLunge": ("lunge_fw", True),
    "dropLunge": ("lunge_rev", True), "dumbbellBoxLunge": ("box_lunge_db", False),
    "dumbbellBulgarianSplitSquat": ("bulgarian_db", False), "dumbbellCrossoverLunge": ("lunge_rev_db", True),
    "dumbbellDiagonalLunge": ("lunge_fw_db", True), "dumbbellLunge": ("lunge_fw_db", False),
    "dumbbellLungeAndRotation": ("lunge_fw_db", True), "dumbbellOverheadBulgarianSplitSquat": ("bulgarian_oh_db", False),
    "dumbbellReverseLungeToHighKneeAndPress": ("lunge_rev_db", True), "dumbbellSideLunge": ("sumo_db", True),
    "elevatedFrontFootBarbellSplitSquat": ("ffe_split_bb", False),
    "frontFootElevatedDumbbellSplitSquat": ("ffe_split_db", False), "gunslingerLunge": ("lunge_rev", True),
    "lawnmowerLunge": ("lunge_rev_db1", True), "lowLungeWithIsometricAdduction": ("lunge_hold", False),
    "lowSideToSideLunge": ("sumo_bw", True), "lunge": ("lunge_fw", False), "weightedLunge": ("lunge_fw_db", False),
    "lungeWithArmReach": ("lunge_fw_reach", False), "lungeWithDiagonalReach": ("lunge_fw_reach", True),
    "lungeWithSideBend": ("lunge_fw", True), "offsetDumbbellLunge": ("lunge_fw_db1", False),
    "offsetDumbbellReverseLunge": ("lunge_rev_db1", False), "overheadBulgarianSplitSquat": ("bulgarian_oh", False),
    "overheadDumbbellReverseLunge": ("lunge_rev_oh_db", False), "overheadDumbbellSplitSquat": ("split_oh_db", False),
    "overheadLungeWithRotation": ("lunge_fw_oh", True), "reverseBarbellBoxLunge": ("lunge_rev_bb", True),
    "reverseBoxLunge": ("lunge_rev", True), "reverseDumbbellBoxLunge": ("lunge_rev_db", True),
    "reverseDumbbellCrossoverLunge": ("lunge_rev_db", True), "reverseDumbbellDiagonalLunge": ("lunge_rev_db", True),
    "reverseLungeWithReachBack": ("lunge_rev_reach", True), "weightedReverseLungeWithReachBack": ("lunge_rev_db", True),
    "reverseLungeWithTwistAndOverheadReach": ("lunge_rev_reach", True),
    "weightedReverseLungeWithTwistAndOverheadReach": ("lunge_rev_oh_db", True),
    "reverseSlidingBoxLunge": ("lunge_rev", True), "weightedReverseSlidingBoxLunge": ("lunge_rev_db", True),
    "reverseSlidingLunge": ("lunge_rev", True), "weightedReverseSlidingLunge": ("lunge_rev_db", True),
    "runnersLungeToBalance": ("lunge_rev_reach", True), "weightedRunnersLungeToBalance": ("lunge_rev_db", True),
    "shiftingSideLunge": ("sumo_bw", True), "sideAndCrossoverLunge": ("sumo_bw", True),
    "weightedSideAndCrossoverLunge": ("sumo_db", True), "sideLunge": ("sumo_bw", True),
    "weightedSideLunge": ("sumo_db", True), "sideLungeAndPress": ("sumo_bw", True),
    "sideLungeJumpOff": ("jump_lunge", True), "sideLungeSweep": ("sumo_bw", True),
    "weightedSideLungeSweep": ("sumo_db", True), "sideLungeToCrossoverTap": ("sumo_bw", True),
    "weightedSideLungeToCrossoverTap": ("sumo_db", True), "sideToSideLungeChops": ("sumo_bw", True),
    "weightedSideToSideLungeChops": ("sumo_db", True), "siffJumpLunge": ("jump_lunge", False),
    "weightedSiffJumpLunge": ("jump_lunge_db", False), "singleArmReverseLungeAndPress": ("lunge_rev_db1", True),
    "slidingLateralLunge": ("sumo_bw", True), "weightedSlidingLateralLunge": ("sumo_db", True),
    "walkingBarbellLunge": ("lunge_fw_bb", True), "walkingDumbbellLunge": ("lunge_fw_db", True),
    "walkingLunge": ("lunge_fw", True), "weightedWalkingLunge": ("lunge_fw_db", True),
    "wideGripOverheadBarbellSplitSquat": ("split_oh_bb", False), "alternatingDumbbellLunge": ("lunge_fw_db", False),
    "dumbbellReverseLunge": ("lunge_rev_db", False), "overheadDumbbellLunge": ("lunge_fw_oh_db", False),
    "scissorPowerSwitch": ("jump_lunge", False), "dumbbellOverheadWalkingLunge": ("lunge_fw_oh_db", True),
    "curtsyLunge": ("lunge_rev", True), "weightedCurtsyLunge": ("lunge_rev_db", True),
    "weightedShiftingSideLunge": ("sumo_db", True), "weightedSideLungeAndPress": ("sumo_db", True),
    "weightedSideLungeJumpOff": ("jump_lunge_db", True),
}

DEADLIFT_MAP = {
    "barbellDeadlift": ("dl_bb", False), "barbellStraightLegDeadlift": ("sld_bb", False),
    "dumbbellDeadlift": ("dl_db", False), "dumbbellSingleLegDeadliftToRow": ("sl_rdl_row", False),
    "dumbbellStraightLegDeadlift": ("sld_db", False), "kettlebellFloorToShelf": ("dl_kb", True),
    "oneArmOneLegDeadlift": ("sl_rdl_db", False), "rackPull": ("rack_pull", False),
    "rotationalDumbbellStraightLegDeadlift": ("sld_db", True), "singleArmDeadlift": ("dl_db1", False),
    "singleLegBarbellDeadlift": ("sl_rdl_bb", False), "singleLegBarbellStraightLegDeadlift": ("sl_rdl_bb", False),
    "singleLegDeadliftWithBarbell": ("sl_rdl_bb", False), "singleLegRdlCircuit": ("sl_rdl_db", True),
    "singleLegRomanianDeadliftWithDumbbell": ("sl_rdl_db", False), "sumoDeadlift": ("dl_sumo", False),
    "sumoDeadliftHighPull": ("sumo_high_pull", False), "trapBarDeadlift": ("dl_trap", False),
    "wideGripBarbellDeadlift": ("dl_bb", False), "kettlebellDeadlift": ("dl_kb", False),
    "kettlebellSumoDeadlift": ("dl_sumo_kb", False), "romanianDeadlift": ("rdl_bb", False),
    "singleLegRomanianDeadliftCircuit": ("sl_rdl_db", True), "straightLegDeadlift": ("sld_bb", False),
}

BENCH_MAP = {
    "alternatingDumbbellChestPressOnSwissBall": ("ball_db1", False), "barbellBenchPress": ("bench_bb", False),
    "barbellBoardBenchPress": ("bench_board", False), "barbellFloorPress": ("floor_bb", False),
    "closeGripBarbellBenchPress": ("bench_bb", False), "declineDumbbellBenchPress": ("decline_db", False),
    "dumbbellBenchPress": ("bench_db", False), "dumbbellFloorPress": ("floor_db", False),
    "inclineBarbellBenchPress": ("incline_bb", False), "inclineDumbbellBenchPress": ("incline_db", False),
    "inclineSmithMachineBenchPress": ("incline_bb", True), "isometricBarbellBenchPress": ("bench_iso", False),
    "kettlebellChestPress": ("bench_kb", False), "neutralGripDumbbellBenchPress": ("bench_db", False),
    "neutralGripDumbbellInclineBenchPress": ("incline_db", False), "oneArmFloorPress": ("floor_db1", False),
    "weightedOneArmFloorPress": ("floor_db1", False), "partialLockout": ("bench_lockout", False),
    "reverseGripBarbellBenchPress": ("bench_bb", False), "reverseGripInclineBenchPress": ("incline_bb", False),
    "singleArmCableChestPress": ("cable_press", False), "singleArmDumbbellBenchPress": ("bench_db1", False),
    "smithMachineBenchPress": ("bench_bb", True), "swissBallDumbbellChestPress": ("ball_db", False),
    "tripleStopBarbellBenchPress": ("bench_triple", False), "wideGripBarbellBenchPress": ("bench_bb", False),
    "alternatingDumbbellChestPress": ("bench_db1", False),
}

CATEGORY_MAPS.update({"Lunge": LUNGE_MAP, "Deadlift": DEADLIFT_MAP, "Bench Press": BENCH_MAP})

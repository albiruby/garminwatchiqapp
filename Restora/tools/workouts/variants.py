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

import patterns_c as pc  # noqa: E402
PL, PLM, MC, PU = pc.plank_anim, pc.plank_move_anim, pc.mountain_climber_anim, pc.pushup_anim
C_PLANK, C_PU = "Straight line, brace", "Chest to the floor"

VARIANTS_C = {
    "plank_elbow": V(PL, "elbow", c=C_PLANK),
    "plank_hand": V(PL, "hand", c=C_PLANK),
    "plank_knee": V(PL, "elbow", "knees", c=C_PLANK),
    "plank_feet_up": V(PL, "elbow", feet_y=16.0, c=C_PLANK),
    "plank_ball": V(PL, "elbow", ball="hands_swiss", c=C_PLANK),
    "plank_feet_ball": V(PL, "hand", ball="feet_swiss", c=C_PLANK),
    "plank_ext": V(PL, "hand", extended=True, c=C_PLANK),
    "plank_leg": V(PLM, "leg_lift", "hand", c="Hips square, leg long"),
    "plank_arm": V(PLM, "arm_raise", "hand", c="Hips square, reach long"),
    "plank_opp": V(PLM, "opposite", "hand", c="Hips square, reach long"),
    "plank_tap": V(PLM, "shoulder_tap", "hand", c="Hips still, tap"),
    "plank_knee_elbow": V(PLM, "knee_tuck", "hand", c="Knee to the elbow"),
    "climber": V(MC, c="Drive the knees fast"),
    "climber_ball": V(MC, ball="swiss", c="Drive the knees fast"),
    "pike": V(pc.pike_anim, c="Hips high, arms long"),
    "pike_ball": V(pc.pike_anim, ball=True, c="Hips high, arms long"),
    "pushup": V(PU, c=C_PU),
    "pushup_knee": V(PU, support="knees", c=C_PU),
    "pushup_incline": V(PU, hand_y=16.0, c=C_PU),
    "pushup_decline": V(PU, toe_y=16.0, c=C_PU),
    "pushup_one": V(PU, one=True, c=C_PU),
    "pushup_clap": V(PU, explode=True, c="Push hard, land soft"),
    "pushup_row": V(PU, hand_y=2.2, equip=DB_ENDS, row=True, c="Pull to the hip"),
    "pushup_wall": V(pc.wall_pushup_anim, c=C_PU),
    "pushup_pike": V(pc.pike_pushup_anim, c="Head between the hands"),
    "pushup_dive": V(pc.dive_pushup_anim, c="Swoop low, chest up"),
    "pushup_spider": V(PU, knee=True, c="Knee to the elbow"),
    "pushup_ball": V(PU, hand_y=2 * pc.R_SWISS, ball="hands_swiss", c=C_PU),
    "bear": V(pc.bear_anim, c="Knees low, back flat"),
    "inchworm": V(pc.inchworm_anim, c="Walk the hands out"),
    "rev_plank": V(pc.reverse_plank_anim, c="Hips up, straight line"),
    "bridge": V(pc.bridge_anim, c="Squeeze the glutes"),
    "bridge_1": V(pc.bridge_anim, single=True, c="Squeeze the glutes"),
    "bridge_ball": V(pc.bridge_anim, feet_ball="swiss", c="Squeeze the glutes"),
    "hip_thrust_bb": V(pc.bridge_anim, equip=BB_HANDS, shoulders_bench=True, c="Squeeze the glutes"),
    "pushup_pause": V(PU, pause=True, c=C_PU),
    "pushup_t": V(PU, raise_arm=True, c="Rotate, reach high"),
    "pushup_med": V(PU, hand_y=2 * pc.R_MED, ball="hands_med", c=C_PU),
    "pushup_bosu": V(PU, hand_y=pc.R_BOSU, ball="hands_bosu", c=C_PU),
    "pushup_feet_ball": V(PU, toe_y=2 * pc.R_SWISS - 1.0, ball="feet_swiss", c=C_PU),
    "pushup_pike_feet": V(pc.pike_pushup_anim, feet_y=16.0, c="Head between the hands"),
    "climber_cross": V(MC, cross=True, c="Knee to the opposite elbow"),
    "climber_bench": V(MC, hands_y=16.0, c="Drive the knees fast"),
    "climber_bosu": V(MC, feet_ball=True, c="Drive the knees fast"),
    "pike_jump": V(pc.pike_anim, jump=True, c="Hips high, arms long"),
    "plank_hand_ball": V(PL, "hand", ball="hands_swiss", c=C_PLANK),
    "plank_bosu": V(PL, "elbow", ball="hands_bosu", c=C_PLANK),
    "plank_feet_bosu": V(PL, "hand", ball="feet_bosu", c=C_PLANK),
    "rev_plank_leg": V(pc.reverse_plank_anim, leg_pull=True, c="Hips up, straight line"),
    "bridge_march": V(pc.bridge_anim, march=True, c="Squeeze the glutes"),
    "bridge_lower": V(pc.bridge_anim, lower=True, c="Squeeze the glutes"),
    "bridge_bench": V(pc.bridge_anim, feet_bench=True, c="Squeeze the glutes"),
}
VARIANTS.update(VARIANTS_C)


def _weighted(base):
    """Add the catalog's weightedX twin of every X, mapped the same way."""
    import csv
    import os
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "garmin-fit-exercises.csv")
    names = {r["Nama FIT"] for r in csv.DictReader(open(path, encoding="utf-8"))}
    out = dict(base)
    for k, v in base.items():
        w = "weighted" + k[0].upper() + k[1:]
        if w in names and w not in out:
            out[w] = v
    return out


SIDE = ("plank_elbow", True)      # side planks: no profile view, shown as a forearm plank
PLANK_MAP = _weighted({
    "45DegreePlank": ("plank_hand", True), "90DegreeStaticHold": ("plank_hand", True),
    "bearCrawl": ("bear", False), "crossBodyMountainClimber": ("climber_cross", False),
    "elbowPlankPikeJacks": ("pike", True), "elevatedFeetPlank": ("plank_feet_up", False),
    "elevatorAbs": ("plank_elbow", True), "extendedPlank": ("plank_ext", False),
    "fullPlankPasseTwist": ("plank_knee_elbow", True), "inchingElbowPlank": ("plank_elbow", True),
    "inchwormToSidePlank": ("inchworm", True), "kneelingPlank": ("plank_knee", False),
    "kneelingSidePlankWithLegLift": ("plank_knee", True), "lateralRoll": SIDE,
    "lyingReversePlank": ("rev_plank", False), "medicineBallMountainClimber": ("climber", True),
    "modifiedMountainClimberAndExtension": ("climber", True), "mountainClimber": ("climber", False),
    "mountainClimberOnSlidingDiscs": ("climber", True), "mountainClimberWithFeetOnBosuBall": ("climber_bosu", False),
    "mountainClimberWithHandsOnBench": ("climber_bench", False),
    "mountainClimberWithHandsOnSwissBall": ("climber_ball", False),
    "plank": ("plank_elbow", False), "plankJacksWithFeetOnSlidingDiscs": ("plank_hand", True),
    "plankKneeTwist": ("plank_knee_elbow", True), "plankPikeJumps": ("pike_jump", False),
    "plankPikes": ("pike", False), "plankToStandUp": ("inchworm", True),
    "plankWithArmRaise": ("plank_arm", False), "plankWithKneeToElbow": ("plank_knee_elbow", False),
    "plankWithObliqueCrunch": ("plank_knee_elbow", True),
    "plyometricSidePlank": SIDE, "rollingSidePlank": SIDE, "sideKickPlank": SIDE, "sidePlank": SIDE,
    "sidePlankAndRow": SIDE, "sidePlankLift": SIDE, "sidePlankWithElbowOnBosuBall": ("plank_bosu", True),
    "sidePlankWithFeetOnBench": ("plank_feet_up", True), "sidePlankWithKneeCircle": SIDE,
    "sidePlankWithKneeTuck": SIDE, "sidePlankWithLegLift": SIDE, "sidePlankWithReachUnder": SIDE,
    "singleLegElevatedFeetPlank": ("plank_feet_up", True), "singleLegFlexAndExtend": ("plank_leg", True),
    "singleLegSidePlank": SIDE, "spidermanPlank": ("plank_knee_elbow", True),
    "straightArmPlank": ("plank_hand", False), "straightArmPlankWithShoulderTouch": ("plank_tap", False),
    "swissBallPlank": ("plank_ball", False), "swissBallPlankLegLift": ("plank_ball", True),
    "swissBallPlankLegLiftAndHold": ("plank_ball", True), "swissBallPlankWithFeetOnBench": ("plank_ball", True),
    "swissBallProneJackknife": ("plank_feet_ball", True), "swissBallSidePlank": ("plank_ball", True),
    "threeWayPlank": ("plank_hand", True), "towelPlankAndKneeIn": ("climber", True),
    "tStabilization": ("plank_hand", True), "turkishGetUpToSidePlank": SIDE,
    "twoPointPlank": ("plank_opp", False), "weightedPlank": ("plank_elbow", False),
    "wideStancePlankWithDiagonalArmLift": ("plank_arm", True),
    "wideStancePlankWithDiagonalLegLift": ("plank_leg", True),
    "wideStancePlankWithLegLift": ("plank_leg", False),
    "wideStancePlankWithOppositeArmAndLegLift": ("plank_opp", False),
    "plankWithFeetOnSwissBall": ("plank_feet_ball", False), "sidePlankToPlankWithReachUnder": ("plank_hand", True),
    "bridgeWithGluteLowerLift": ("bridge_lower", False), "bridgeOneLegBridge": ("bridge_1", False),
    "plankWithArmVariations": ("plank_arm", True), "plankWithLegLift": ("plank_leg", False),
    "reversePlankWithLegPull": ("rev_plank_leg", False), "ringPlankSprawls": ("plank_hand", True),
})

HSPU = ("pushup_pike_feet", True)  # handstand push-ups: shown as a feet-up pike push-up
PUSHUP_MAP = _weighted({
    "chestPressWithBand": ("cable_press", True), "alternatingStaggeredPushUp": ("pushup", True),
    "alternatingHandsMedicineBallPushUp": ("pushup_med", True), "bosuBallPushUp": ("pushup_bosu", False),
    "clappingPushUp": ("pushup_clap", False), "closeGripMedicineBallPushUp": ("pushup_med", True),
    "closeHandsPushUp": ("pushup", False), "declinePushUp": ("pushup_decline", False),
    "diamondPushUp": ("pushup", False), "explosiveCrossoverPushUp": ("pushup_clap", True),
    "explosivePushUp": ("pushup_clap", False), "feetElevatedSideToSidePushUp": ("pushup_decline", True),
    "handReleasePushUp": ("pushup", True), "handstandPushUp": HSPU, "inclinePushUp": ("pushup_incline", False),
    "isometricExplosivePushUp": ("pushup_clap", True), "judoPushUp": ("pushup_dive", False),
    "kneelingPushUp": ("pushup_knee", False), "medicineBallChestPass": ("cable_press", True),
    "medicineBallPushUp": ("pushup_med", False), "oneArmPushUp": ("pushup_one", False),
    "weightedPushUp": ("pushup", False), "pushUpAndRow": ("pushup_row", False), "pushUpPlus": ("pushup", True),
    "pushUpWithFeetOnSwissBall": ("pushup_feet_ball", False),
    "pushUpWithOneHandOnMedicineBall": ("pushup_med", False), "shoulderPushUp": ("pushup_pike", True),
    "singleArmMedicineBallPushUp": ("pushup_med", True), "spidermanPushUp": ("pushup_spider", False),
    "stackedFeetPushUp": ("pushup", True), "staggeredHandsPushUp": ("pushup", True),
    "suspendedPushUp": ("pushup", True), "swissBallPushUp": ("pushup_ball", False),
    "swissBallPushUpPlus": ("pushup_ball", True), "tPushUp": ("pushup_t", False),
    "tripleStopPushUp": ("pushup_pause", False), "wideHandsPushUp": ("pushup", False),
    "paralletteHandstandPushUp": HSPU, "ringHandstandPushUp": HSPU, "ringPushUp": ("pushup", True),
    "pushUp": ("pushup", False), "pilatesPushup": ("pushup", True), "dynamicPushUp": ("pushup_clap", True),
    "kippingHandstandPushUp": HSPU, "shoulderTappingPushUp": ("plank_tap", True), "bicepsPushUp": ("pushup", True),
    "hinduPushUp": ("pushup_dive", False), "pikePushUp": ("pushup_pike", False), "wideGripPushUp": ("pushup", False),
    "kippingParalletteHandstandPushUp": HSPU, "wallPushUp": ("pushup_wall", False),
})
CATEGORY_MAPS.update({"Plank": PLANK_MAP, "Push Up": PUSHUP_MAP})

HIP_RAISE_MAP = _weighted({
    "barbellHipThrustOnFloor": ("bridge", True), "barbellHipThrustWithBench": ("hip_thrust_bb", False),
    "bentKneeSwissBallReverseHipRaise": ("bridge_ball", True), "bridgeWithLegExtension": ("bridge_1", True),
    "clamBridge": ("bridge", True), "hipExtensionAndCross": ("bridge_1", True),
    "hipRaise": ("bridge", False), "hipRaiseWithFeetOnSwissBall": ("bridge_ball", False),
    "hipRaiseWithHeadOnBosuBall": ("bridge", True), "hipRaiseWithHeadOnSwissBall": ("bridge", True),
    "hipRaiseWithKneeSqueeze": ("bridge", True), "kettlebellSwing": ("kb_swing", False),
    "marchingHipRaise": ("bridge_march", False), "marchingHipRaiseWithFeetOnASwissBall": ("bridge_march", True),
    "singleLegHipRaise": ("bridge_1", False), "singleLegHipRaiseWithFootOnBench": ("bridge_bench", True),
    "singleLegHipRaiseWithFootOnBosuBall": ("bridge_1", True),
    "singleLegHipRaiseWithFootOnFoamRoller": ("bridge_1", True),
    "singleLegHipRaiseWithFootOnMedicineBall": ("bridge_1", True),
    "singleLegHipRaiseWithHeadOnBosuBall": ("bridge_1", True),
    "singleLegSwissBallHipRaiseAndLegCurl": ("bridge_ball", True),
})
CATEGORY_MAPS["Hip Raise"] = HIP_RAISE_MAP


import patterns_d as pd  # noqa: E402
CR, SIT, LR = pd.crunch_anim, pd.situp_anim, pd.leg_raise_anim
VARIANTS_D = {
    "crunch": V(CR, c="Ribs to the hips"),
    "crunch_reach": V(CR, arms="reach", c="Ribs to the hips"),
    "crunch_chest": V(CR, arms="chest", c="Ribs to the hips"),
    "crunch_table": V(CR, legs="table", c="Ribs to the hips"),
    "crunch_legs_up": V(CR, arms="reach", legs=("straight", 80.0), c="Ribs to the hips"),
    "crunch_double": V(CR, legs="table", knee_drive=True, c="Ribs to the hips"),
    "crunch_ball": V(CR, ball=True, c="Ribs to the hips"),
    "crunch_mcgill": V(CR, arms="chest", tor_top=168.0, spine_top=1.2, c="Small lift, neck long"),
    "bicycle": V(pd.bicycle_anim, c="Elbow to the opposite knee"),
    "situp": V(SIT, c="Roll up, roll down"),
    "situp_chest": V(SIT, arms="chest", c="Roll up, roll down"),
    "rollup": V(SIT, kind="rollup", c="Roll up, roll down"),
    "vup": V(SIT, kind="vup", c="Reach for the toes"),
    "jackknife": V(SIT, kind="jackknife", c="Reach for the toes"),
    "rev_crunch": V(pd.reverse_crunch_anim, c="Curl the hips up"),
    "rev_crunch_bench": V(pd.reverse_crunch_anim, bench=True, c="Curl the hips up"),
    "leg_raise": V(LR, c="Low back stays down"),
    "leg_lever": V(LR, kind="lever", c="Low back stays down"),
    "flutter": V(LR, kind="flutter", c="Small fast kicks"),
    "scissor": V(LR, kind="scissor", c="Long legs, switch"),
    "leg_circle": V(LR, kind="circle", c="Hips still, draw circles"),
    "hollow": V(pd.hollow_anim, c="Low back pressed down"),
    "hollow_rock": V(pd.hollow_anim, rock=True, c="Low back pressed down"),
    "dead_bug": V(pd.dead_bug_anim, c="Low back pressed down"),
    "russian_twist": V(pd.russian_twist_anim, c="Turn from the ribs"),
    "russian_twist_up": V(pd.russian_twist_anim, feet_up=True, c="Turn from the ribs"),
    "russian_twist_w": V(pd.russian_twist_anim, equip=BALL, c="Turn from the ribs"),
    "lsit": V(pd.lsit_anim, c="Push down, legs long"),
    "superman": V(pd.superman_anim, c="Lift long, neck neutral"),
    "swimming": V(pd.superman_anim, kind="swim", c="Lift long, neck neutral"),
    "rollout": V(pd.rollout_anim, equip=BALL, c="Ribs down, roll out"),
    "rollout_bb": V(pd.rollout_anim, implement="barbell", equip=BB_HANDS, c="Ribs down, roll out"),
    "rollout_ball": V(pd.rollout_anim, implement="ball", c="Ribs down, roll out"),
    "kneel_crunch": V(pd.kneeling_crunch_anim, c="Curl down, hips still"),
    "bird_dog": V(pd.bird_dog_anim, c="Reach long, hips level"),
    "hang_knee": V(pd.hanging_raise_anim, c="Knees up, no swing"),
    "hang_toes": V(pd.hanging_raise_anim, kind="toes", c="Toes to the bar"),
    "hang_leg": V(pd.hanging_raise_anim, kind="legs", c="Knees up, no swing"),
    "cat_cow": V(pd.cat_cow_anim, c="Move one vertebra at a time"),
}
VARIANTS.update(VARIANTS_D)

CRUNCH_MAP = _weighted({
    "bicycleCrunch": ("bicycle", False), "cableCrunch": ("kneel_crunch", False),
    "circularArmCrunch": ("crunch_reach", True), "crossedArmsCrunch": ("crunch_chest", False),
    "crossLegReverseCrunch": ("rev_crunch", True), "crunchChop": ("crunch_reach", True),
    "doubleCrunch": ("crunch_double", False), "elbowToKneeCrunch": ("bicycle", True),
    "flutterKicks": ("flutter", False), "foamRollerReverseCrunchOnBench": ("rev_crunch_bench", True),
    "foamRollerReverseCrunchWithDumbbell": ("rev_crunch", True),
    "foamRollerReverseCrunchWithMedicineBall": ("rev_crunch", True), "frogPress": ("rev_crunch", True),
    "hangingKneeRaiseObliqueCrunch": ("hang_knee", True), "hipCrossover": ("rev_crunch", True),
    "hollowRock": ("hollow_rock", False), "inclineReverseCrunch": ("rev_crunch_bench", True),
    "kneelingCableCrunch": ("kneel_crunch", False), "kneelingCrossCrunch": ("kneel_crunch", True),
    "kneelingObliqueCableCrunch": ("kneel_crunch", True), "kneesToElbow": ("hang_knee", True),
    "legExtensions": ("crunch_double", True), "legLevers": ("leg_lever", False),
    "mcgillCurlUp": ("crunch_mcgill", False), "modifiedPilatesRollUpWithBall": ("rollup", True),
    "pilatesCrunch": ("crunch_reach", True), "pilatesRollUpWithBall": ("rollup", True),
    "raisedLegsCrunch": ("crunch_legs_up", False), "reverseCrunch": ("rev_crunch", False),
    "reverseCrunchOnABench": ("rev_crunch_bench", False), "reverseCurlAndLift": ("rev_crunch", True),
    "seatedAlternatingReverseCrunch": ("russian_twist_up", True), "seatedLegU": ("russian_twist_up", True),
    "sideToSideCrunchAndWeave": ("crunch", True), "singleLegReverseCrunch": ("rev_crunch", True),
    "standingCableCrunch": ("kneel_crunch", True), "stepClimb": ("crunch_legs_up", True),
    "swissBallCrunch": ("crunch_ball", False), "swissBallReverseCrunch": ("rev_crunch", True),
    "swissBallRussianTwist": ("russian_twist", True), "swissBallSideCrunch": ("crunch_ball", True),
    "thoracicCrunchesOnFoamRoller": ("crunch", True), "tricepsCrunch": ("crunch_reach", True),
    "toesToBar": ("hang_toes", False), "crunch": ("crunch", False),
    "straightLegCrunchWithBall": ("crunch_legs_up", True), "legClimbCrunch": ("crunch_legs_up", True),
})
CORE_MAP = _weighted({
    "alternatingPlateReach": ("crunch_reach", True), "barbellRollout": ("rollout_bb", False),
    "cyclingRussianTwist": ("russian_twist_up", True), "elevatedFeetRussianTwist": ("russian_twist_up", False),
    "kneelingAbWheel": ("rollout", False), "modifiedFrontLever": ("hang_leg", True),
    "openKneeTucks": ("vup", True), "swissBallJackknife": ("plank_feet_ball", True),
    "swissBallPike": ("pike_ball", False), "swissBallRollout": ("rollout_ball", False),
    "trxSuspendedJackknife": ("plank_feet_ball", True), "uBoat": ("vup", True),
    "alternatingSlideOut": ("rollout", True), "ghdBackExtensions": ("superman", True),
    "inchworm": ("inchworm", False), "russianTwist": ("russian_twist", False),
    "abdominalLegRotations": ("leg_circle", True), "armAndLegExtensionOnKnees": ("bird_dog", False),
    "bicycle": ("bicycle", False), "catCow": ("cat_cow", False), "corkscrew": ("leg_circle", True),
    "crissCross": ("bicycle", False), "crissCrossWithBall": ("bicycle", True),
    "doubleLegStretch": ("crunch_double", True), "kneeFolds": ("dead_bug", True),
    "lowerLift": ("leg_lever", True), "lowerLiftWithWeights": ("leg_lever", True), "neckPull": ("rollup", True),
    "pelvicClocks": ("bridge", True), "rollOver": ("rev_crunch", True), "rolling": ("hollow_rock", True),
    "rollUp": ("rollup", False), "scissors": ("scissor", False), "scissorsWithWeights": ("scissor", True),
    "singleLegCircles": ("leg_circle", False), "singleLegStretch": ("bicycle", True),
    "singleLegStretchWithWeights": ("bicycle", True), "swan": ("superman", True),
    "swimming": ("swimming", False), "teaser": ("vup", True), "theHundred": ("crunch_table", True),
    "hangingLSit": ("hang_leg", True), "ringLSit": ("lsit", True), "toesToElbows": ("hang_knee", True),
    "lSit": ("lsit", False),
})
HIP_RAISE_MAP.update({
    "frontKickTabletop": ("bird_dog", True), "inclineRearLegExtension": ("bird_dog", True),
    "reverseHipRaise": ("superman", True), "legCircles": ("leg_circle", True),
})
CATEGORY_MAPS.update({"Crunch": CRUNCH_MAP, "Core": CORE_MAP})

SIT_UP_MAP = _weighted({
    "alternatingSitUp": ("situp", True), "bentKneeVUp": ("vup", True), "butterflySitUp": ("situp", True),
    "crossPunchRollUp": ("rollup", True), "crossedArmsSitUp": ("situp_chest", False), "getUpSitUp": ("situp", True),
    "hoveringSitUp": ("situp", True), "kettlebellSitUp": ("situp_chest", True), "medicineBallAlternatingVUp": ("vup", True),
    "medicineBallSitUp": ("situp_chest", True), "medicineBallVUp": ("vup", True), "modifiedSitUp": ("situp", True),
    "negativeSitUp": ("situp", True), "oneArmFullSitUp": ("situp", True), "recliningCircle": ("rollup", True),
    "reverseCurlUp": ("rev_crunch", True), "singleLegSwissBallJackknife": ("plank_feet_ball", True),
    "theTeaser": ("vup", True), "theTeaserWeighted": ("vup", True), "threePartRollDown": ("rollup", True),
    "vUp": ("vup", False), "xAbs": ("vup", True), "sitUp": ("situp", False),
    "russianTwistOnSwissBall": ("russian_twist", True),
})
HYPEREXTENSION_MAP = _weighted({
    "backExtensionWithOppositeArmAndLegReach": ("swimming", True), "bentKneeReverseHyperextension": ("superman", True),
    "hollowHoldAndRoll": ("hollow_rock", True), "kneeRaises": ("hang_knee", True), "kneelingSuperman": ("bird_dog", False),
    "medicineBallDeadliftToReach": ("dl_db1", True), "overheadLungeWithMedicineBall": ("lunge_fw_oh", True),
    "plankKneeTucks": ("plank_knee_elbow", True), "singleLegBackExtension": ("superman", True),
    "spineExtension": ("superman", True), "staticBackExtension": ("superman", True),
    "supermanFromFloor": ("superman", False), "swissBallBackExtension": ("superman", True),
    "swissBallHyperextension": ("superman", True), "swissBallOppositeArmAndLegLift": ("swimming", True),
    "supermanOnSwissBall": ("superman", True), "cobra": ("superman", True),
})
CATEGORY_MAPS.update({"Sit Up": SIT_UP_MAP, "Hyperextension": HYPEREXTENSION_MAP})

import patterns_e as pe  # noqa: E402
VARIANTS_E = {
    "pullup": V(pe.pullup_anim, c="Chest to the bar"),
    "pullup_l": V(pe.pullup_anim, legs="l", c="Chest to the bar"),
    "pulldown": V(pe.pulldown_anim, c="Elbows down, chest up"),
    "pulldown_kneel": V(pe.pulldown_anim, kneeling=True, c="Elbows down, chest up"),
    "straight_pulldown": V(pe.straight_arm_anim, c="Long arms, sweep down"),
    "pullover": V(pe.straight_arm_anim, lying=True, equip=DB_ENDS, c="Long arms, sweep over"),
}
VARIANTS.update(VARIANTS_E)

PULL_UP_MAP = _weighted({
    "bandedPullUps": ("pullup", True), "30DegreeLatPulldown": ("pulldown", True), "bandAssistedChinUp": ("pullup", True),
    "closeGripChinUp": ("pullup", False), "closeGripLatPulldown": ("pulldown", False), "crossoverChinUp": ("pullup", True),
    "ezBarPullover": ("pullover", True), "hangingHurdle": ("hang_knee", True), "kneelingLatPulldown": ("pulldown_kneel", False),
    "kneelingUnderhandGripLatPulldown": ("pulldown_kneel", False), "latPulldown": ("pulldown", False),
    "mixedGripChinUp": ("pullup", False), "mixedGripPullUp": ("pullup", False), "reverseGripPulldown": ("pulldown", False),
    "standingCablePullover": ("straight_pulldown", True), "straightArmPulldown": ("straight_pulldown", False),
    "swissBallEzBarPullover": ("pullover", True), "towelPullUp": ("pullup", True), "wideGripLatPulldown": ("pulldown", False),
    "wideGripPullUp": ("pullup", False), "burpeePullUp": ("pullup", True), "jumpingPullUps": ("pullup", True),
    "kippingPullUp": ("pullup", True), "lPullUp": ("pullup_l", False), "suspendedChinUp": ("pullup", True),
    "pullUp": ("pullup", False), "chinUp": ("pullup", False), "neutralGripChinUp": ("pullup", False),
    "bandAssistedPullUp": ("pullup", True), "neutralGripPullUp": ("pullup", False),
})
CATEGORY_MAPS.update({"Pull Up": PULL_UP_MAP})

import patterns_f as pf  # noqa: E402
ROW, CURL, BAR = pf.row_anim, pf.curl_anim, pe.BAR
VARIANTS_F = {
    "row_bb": V(ROW, equip=BB_HANDS, c="Elbows back, back flat"),
    "row_db": V(ROW, equip=DB_SIDES, c="Elbows back, back flat"),
    "row_db1": V(ROW, equip=DB_ONE, one=True, c="Elbows back, back flat"),
    "row_kb": V(ROW, equip=KB, one=True, c="Elbows back, back flat"),
    "row_seated": V(ROW, kind="seated", equip=BAR, c="Chest tall, squeeze the back"),
    "row_seated_db": V(ROW, kind="seated", equip=DB_SIDES, c="Chest tall, squeeze the back"),
    "face_pull": V(ROW, kind="face", equip=BAR, c="Pull to the face, elbows high"),
    "row_inverted": V(ROW, kind="inverted", c="Body straight, chest to the bar"),
    "curl_db": V(CURL, equip=DB_SIDES, c="Elbows still, curl up"),
    "curl_db_alt": V(CURL, equip=DB_SIDES, alt=True, c="Elbows still, curl up"),
    "curl_bb": V(CURL, equip=BB_HANDS, c="Elbows still, curl up"),
    "curl_kb": V(CURL, equip=KB_BOTH, c="Elbows still, curl up"),
    "curl_seated": V(CURL, kind="seated", equip=DB_SIDES, c="Elbows still, curl up"),
    "curl_incline": V(CURL, kind="incline", equip=DB_SIDES, c="Elbows still, curl up"),
    "curl_preacher": V(CURL, kind="preacher", equip=DB_SIDES, c="Elbows still, curl up"),
    "curl_conc": V(CURL, kind="concentration", equip=DB_ONE, c="Elbows still, curl up"),
    "curl_cable": V(CURL, equip=BAR, c="Elbows still, curl up"),
}
VARIANTS.update(VARIANTS_F)

ROW_MAP = _weighted({
    "barbellStraightLegDeadliftToRow": ("sl_rdl_row", True), "cableRowStanding": ("row_seated", True),
    "dumbbellRow": ("row_db1", False), "elevatedFeetInvertedRow": ("row_inverted", True), "facePull": ("face_pull", False),
    "facePullWithExternalRotation": ("face_pull", True), "invertedRowWithFeetOnSwissBall": ("row_inverted", True),
    "kettlebellRow": ("row_kb", False), "modifiedInvertedRow": ("row_inverted", True),
    "neutralGripAlternatingDumbbellRow": ("row_db", True), "oneArmBentOverRow": ("row_db1", False),
    "oneLeggedDumbbellRow": ("sl_rdl_row", True), "renegadeRow": ("pushup_row", True), "reverseGripBarbellRow": ("row_bb", False),
    "ropeHandleCableRow": ("row_seated", False), "seatedCableRow": ("row_seated", False),
    "seatedDumbbellRow": ("row_seated_db", False), "singleArmCableRow": ("row_seated", True),
    "singleArmCableRowAndRotation": ("row_seated", True), "singleArmInvertedRow": ("row_inverted", True),
    "singleArmNeutralGripDumbbellRow": ("row_db1", False), "singleArmNeutralGripDumbbellRowAndRotation": ("row_db1", True),
    "suspendedInvertedRow": ("row_inverted", True), "tBarRow": ("row_bb", True), "towelGripInvertedRow": ("row_inverted", True),
    "underhandGripCableRow": ("row_seated", False), "vGripCableRow": ("row_seated", False),
    "wideGripSeatedCableRow": ("row_seated", False), "alternatingDumbbellRow": ("row_db", True),
    "invertedRow": ("row_inverted", False), "row": ("row_bb", True), "bandedFacePulls": ("face_pull", True),
    "chestSupportedDumbbellRow": ("row_db", True), "declineRingRow": ("row_inverted", True),
    "elevatedRingRow": ("row_inverted", True), "rdlBentOverRowWithBarbellDumbbell": ("row_bb", True),
    "ringRow": ("row_inverted", True), "barbellRow": ("row_bb", False), "bentOverRowWithBarbell": ("row_bb", False),
    "bentOverRowWithDumbell": ("row_db", False), "seatedUnderhandGripCableRow": ("row_seated", False),
    "trxInvertedRow": ("row_inverted", True), "dumbbellRowWheelchair": ("row_seated_db", True),
})
CURL_MAP = _weighted({
    "alternatingDumbbellBicepsCurl": ("curl_db_alt", False), "alternatingDumbbellBicepsCurlOnSwissBall": ("curl_seated", True),
    "alternatingInclineDumbbellBicepsCurl": ("curl_incline", True), "barbellBicepsCurl": ("curl_bb", False),
    "behindTheBackOneArmCableCurl": ("curl_cable", True), "cableBicepsCurl": ("curl_cable", False),
    "cableHammerCurl": ("curl_cable", True), "cheatingBarbellBicepsCurl": ("curl_bb", True),
    "closeGripEzBarBicepsCurl": ("curl_bb", False), "crossBodyDumbbellHammerCurl": ("curl_db_alt", True),
    "deadHangBicepsCurl": ("curl_db", True), "declineHammerCurl": ("curl_incline", True),
    "dumbbellBicepsCurlWithStaticHold": ("curl_db_alt", True), "dumbbellHammerCurl": ("curl_db", False),
    "ezBarPreacherCurl": ("curl_preacher", True), "forwardBendBicepsCurl": ("curl_conc", True),
    "hammerCurlToPress": ("curl_db", True), "inclineDumbbellBicepsCurl": ("curl_incline", False),
    "inclineOffsetThumbDumbbellCurl": ("curl_incline", True), "kettlebellBicepsCurl": ("curl_kb", False),
    "lyingConcentrationCableCurl": ("curl_conc", True), "oneArmPreacherCurl": ("curl_preacher", False),
    "platePinchCurl": ("curl_db", True), "preacherCurlWithCable": ("curl_preacher", True),
    "reverseEzBarCurl": ("curl_bb", False), "reverseGripBarbellBicepsCurl": ("curl_bb", False),
    "seatedAlternatingDumbbellBicepsCurl": ("curl_seated", True), "seatedDumbbellBicepsCurl": ("curl_seated", False),
    "seatedReverseDumbbellCurl": ("curl_seated", False), "splitStanceOffsetPinkyDumbbellCurl": ("curl_db", True),
    "standingAlternatingDumbbellCurls": ("curl_db_alt", False), "standingDumbbellBicepsCurl": ("curl_db", False),
    "standingEzBarBicepsCurl": ("curl_bb", False), "staticCurl": ("curl_db", True),
    "swissBallEzBarPreacherCurl": ("curl_preacher", True), "twistingStandingDumbbellBicepsCurl": ("curl_db", True),
    "wideGripEzBarBicepsCurl": ("curl_bb", False), "oneArmConcentrationCurl": ("curl_conc", False),
    "standingZottmanBicepsCurl": ("curl_db", True), "dumbbellBicepsCurl": ("curl_db", False),
    "dragCurlWheelchair": ("curl_seated", True), "dumbbellBicepsCurlWheelchair": ("curl_seated", True),
    "bottleCurl": ("curl_db", True), "seatedBottleCurl": ("curl_seated", True),
})
CATEGORY_MAPS.update({"Row": ROW_MAP, "Curl": CURL_MAP})

import patterns_g as pg  # noqa: E402
OHP, RAISE, TRI = pg.ohp_anim, pg.raise_anim, pg.triceps_anim
VARIANTS_G = {
    "ohp_bb": V(OHP, equip=BB_HANDS, c="Ribs down, press straight up"),
    "ohp_db": V(OHP, equip=DB_SIDES, c="Ribs down, press straight up"),
    "ohp_db1": V(OHP, equip=DB_ONE, one=True, c="Ribs down, press straight up"),
    "ohp_seated_db": V(OHP, kind="seated", equip=DB_SIDES, c="Ribs down, press straight up"),
    "ohp_seated_bb": V(OHP, kind="seated", equip=BB_HANDS, c="Ribs down, press straight up"),
    "push_press_bb": V(OHP, equip=BB_HANDS, push=True, c="Dip, drive, press"),
    "push_press_db": V(OHP, equip=DB_SIDES, push=True, c="Dip, drive, press"),
    "front_raise_db": V(RAISE, equip=DB_SIDES, c="Long arms, lift to eye level"),
    "front_raise_plate": V(RAISE, equip=[mm.EQ_PLATE, 0, 0], c="Long arms, lift to eye level"),
    "front_raise_seated": V(RAISE, equip=DB_SIDES, seated=True, c="Long arms, lift to eye level"),
    "rear_raise_db": V(RAISE, kind="rear", equip=DB_SIDES, c="Lead with the elbows"),
    "tri_oh_db": V(TRI, equip=DB_ONE, c="Elbows still, straighten"),
    "tri_oh_seated": V(TRI, equip=DB_ONE, seated=True, c="Elbows still, straighten"),
    "tri_lying": V(TRI, kind="lying", equip=BB_HANDS, c="Elbows still, straighten"),
    "tri_lying_db": V(TRI, kind="lying", equip=DB_SIDES, c="Elbows still, straighten"),
    "pressdown": V(TRI, kind="pressdown", equip=BAR, c="Elbows still, straighten"),
    "kickback": V(TRI, kind="kickback", equip=DB_SIDES, c="Elbows still, straighten"),
    "dip": V(pg.dip_anim, c="Lower to 90, press up"),
    "dip_bench": V(pg.dip_anim, kind="bench", c="Lower to 90, press up"),
}
VARIANTS.update(VARIANTS_G)

TRICEPS_MAP = _weighted({
    "benchDip": ("dip_bench", False), "bodyWeightDip": ("dip", False), "cableKickback": ("kickback", True),
    "cableLyingTricepsExtension": ("tri_lying", True), "cableOverheadTricepsExtension": ("tri_oh_db", True),
    "dumbbellKickback": ("kickback", False), "dumbbellLyingTricepsExtension": ("tri_lying_db", False),
    "ezBarOverheadTricepsExtension": ("tri_oh_db", True), "inclineDip": ("dip", True),
    "inclineEzBarLyingTricepsExtension": ("tri_lying", True), "lyingDumbbellPulloverToExtension": ("tri_lying_db", True),
    "lyingEzBarTricepsExtension": ("tri_lying", False), "lyingTricepsExtensionToCloseGripBenchPress": ("tri_lying", True),
    "overheadDumbbellTricepsExtension": ("tri_oh_db", False), "recliningTricepsPress": ("tri_lying_db", True),
    "reverseGripPressdown": ("pressdown", False), "reverseGripTricepsPressdown": ("pressdown", False),
    "ropePressdown": ("pressdown", False), "seatedBarbellOverheadTricepsExtension": ("tri_oh_seated", True),
    "seatedDumbbellOverheadTricepsExtension": ("tri_oh_seated", False),
    "seatedEzBarOverheadTricepsExtension": ("tri_oh_seated", True),
    "seatedSingleArmOverheadDumbbellExtension": ("tri_oh_seated", True),
    "singleArmDumbbellOverheadTricepsExtension": ("tri_oh_db", True),
    "singleDumbbellSeatedOverheadTricepsExtension": ("tri_oh_seated", False),
    "singleLegBenchDipAndKick": ("dip_bench", True), "singleLegDip": ("dip_bench", True),
    "staticLyingTricepsExtension": ("tri_lying", True), "suspendedDip": ("dip", True),
    "swissBallDumbbellLyingTricepsExtension": ("tri_lying_db", True),
    "swissBallEzBarLyingTricepsExtension": ("tri_lying", True),
    "swissBallEzBarOverheadTricepsExtension": ("tri_oh_seated", True), "tabletopDip": ("dip_bench", True),
    "tricepsExtensionOnFloor": ("tri_lying_db", True), "tricepsPressdown": ("pressdown", False),
    "alternatingDumbbellLyingTricepsExtension": ("tri_lying_db", True), "tricepsPress": ("pressdown", True),
    "dumbbellKickbackWheelchair": ("kickback", True), "overheadDumbbellTricepsExtensionWheelchair": ("tri_oh_seated", True),
})
LATERAL_RAISE_MAP = _weighted({
    "alternatingLateralRaiseWithStaticHold": ("front_raise_db", True), "barMuscleUp": ("pullup", True),
    "bentOverLateralRaise": ("rear_raise_db", False), "cableDiagonalRaise": ("front_raise_db", True),
    "cableFrontRaise": ("front_raise_db", True), "comboShoulderRaise": ("front_raise_db", True),
    "dumbbellDiagonalRaise": ("front_raise_db", True), "dumbbellVRaise": ("front_raise_db", True),
    "frontRaise": ("front_raise_db", False), "leaningDumbbellLateralRaise": ("front_raise_db", True),
    "muscleUp": ("pullup", True), "oneArmCableLateralRaise": ("front_raise_db", True),
    "overhandGripRearLateralRaise": ("rear_raise_db", False), "plateRaises": ("front_raise_plate", False),
    "ringDip": ("dip", True), "ringMuscleUp": ("pullup", True), "ropeClimb": ("pullup", True),
    "scaption": ("front_raise_db", True), "seatedLateralRaise": ("front_raise_seated", True),
    "seatedRearLateralRaise": ("rear_raise_db", True), "suspendedRow": ("row_inverted", True),
    "underhandGripRearLateralRaise": ("rear_raise_db", False), "dumbbellLateralRaise": ("front_raise_db", True),
    "ringDipKipping": ("dip", True), "dumbbellFrontRaiseWheelchair": ("front_raise_seated", True),
    "dumbbellLateralRaiseWheelchair": ("front_raise_seated", True),
})
SHOULDER_PRESS_MAP = _weighted({
    "alternatingDumbbellShoulderPress": ("ohp_db", True), "arnoldPress": ("ohp_seated_db", True),
    "barbellFrontSquatToPushPress": ("push_press_bb", True), "barbellPushPress": ("push_press_bb", False),
    "barbellShoulderPress": ("ohp_bb", False), "deadCurlPress": ("ohp_db", True),
    "dumbbellAlternatingShoulderPressAndTwist": ("ohp_db", True), "dumbbellHammerCurlToLungeToPress": ("ohp_db", True),
    "dumbbellPushPress": ("push_press_db", False), "oneArmPushPress": ("push_press_db", True),
    "overheadBarbellPress": ("ohp_bb", False), "overheadDumbbellPress": ("ohp_db", False),
    "seatedBarbellShoulderPress": ("ohp_seated_bb", False), "seatedDumbbellShoulderPress": ("ohp_seated_db", False),
    "singleArmDumbbellShoulderPress": ("ohp_db1", False), "singleArmStepUpAndPress": ("ohp_db1", True),
    "smithMachineOverheadPress": ("ohp_bb", True), "splitStanceHammerCurlToPress": ("ohp_db", True),
    "swissBallDumbbellShoulderPress": ("ohp_seated_db", True), "weightPlateFrontRaise": ("front_raise_plate", False),
    "dumbbellShoulderPress": ("ohp_db", False), "militaryPress": ("ohp_bb", False), "strictPress": ("ohp_bb", False),
    "dumbbellFrontRaise": ("front_raise_db", False), "dumbbellCurlToOverheadPressWheelchair": ("ohp_seated_db", True),
    "arnoldPressWheelchair": ("ohp_seated_db", True), "overheadDumbbellPressWheelchair": ("ohp_seated_db", True),
    "floorInvertedShoulderPress": ("pushup_pike", True), "invertedShoulderPress": ("pushup_pike", True),
})
CATEGORY_MAPS.update({"Triceps Extension": TRICEPS_MAP, "Lateral Raise": LATERAL_RAISE_MAP,
                      "Shoulder Press": SHOULDER_PRESS_MAP})

import patterns_h as ph  # noqa: E402
SHRUG, CALF, GM = ph.shrug_anim, ph.calf_anim, ph.good_morning_anim
VARIANTS_H = {
    "shrug_bb": V(SHRUG, equip=BB_HANDS, c="Shoulders up to the ears"),
    "shrug_db": V(SHRUG, equip=DB_SIDES, c="Shoulders up to the ears"),
    "upright_row_bb": V(ph.upright_row_anim, equip=BB_HANDS, c="Elbows lead, up to the chest"),
    "upright_row_db": V(ph.upright_row_anim, equip=DB_SIDES, c="Elbows lead, up to the chest"),
    "calf_bw": V(CALF, c="Rise tall, lower slow"),
    "calf_bb": V(CALF, equip=BB_BACK, c="Rise tall, lower slow"),
    "calf_db": V(CALF, equip=DB_SIDES, c="Rise tall, lower slow"),
    "calf_bent": V(CALF, bent=True, c="Rise tall, lower slow"),
    "calf_seated": V(CALF, seated=True, equip=DB_SIDES, c="Rise tall, lower slow"),
    "gm_bb": V(GM, equip=BB_BACK, c="Hips back, soft knees"),
    "gm_bar": V(GM, equip=BODYBAR, c="Hips back, soft knees"),
    "gm_zercher": V(GM, equip=BB_ELBOW, hold="zercher", c="Hips back, soft knees"),
    "leg_curl": V(ph.leg_curl_anim, c="Heels to the glutes"),
}
VARIANTS.update(VARIANTS_H)

SHRUG_MAP = _weighted({
    "barbellShrug": ("shrug_bb", False), "dumbbellShrug": ("shrug_db", False),
    "barbellUprightRow": ("upright_row_bb", False), "dumbbellUprightRow": ("upright_row_db", False),
    "uprightRow": ("upright_row_bb", False), "wideGripBarbellShrug": ("shrug_bb", True),
    "behindTheBackSmithMachineShrug": ("shrug_bb", True), "behindTheBackShrug": ("shrug_bb", True),
    "inclineDumbbellShrug": ("shrug_db", True), "barbellJumpShrug": ("shrug_bb", True),
    "dumbbellJumpShrug": ("shrug_db", True), "wideGripJumpShrug": ("shrug_bb", True),
    "dumbbellShrugWheelchair": ("shrug_db", True), "shrugWheelchair": ("shrug_db", True),
    "shrugArmDownWheelchair": ("shrug_db", True), "scaptionAndShrug": ("front_raise_db", True),
})
CALF_RAISE_MAP = _weighted({
    "standingCalfRaise": ("calf_bw", False), "standingBarbellCalfRaise": ("calf_bb", False),
    "standingDumbbellCalfRaise": ("calf_db", False), "singleLegStandingCalfRaise": ("calf_bw", True),
    "singleLegStandingDumbbellCalfRaise": ("calf_db", True), "seatedCalfRaise": ("calf_seated", False),
    "seatedDumbbellToeRaise": ("calf_seated", True), "singleLegBentKneeCalfRaise": ("calf_bent", True),
    "donkeyCalfRaise": ("calf_bent", True), "singleLegDonkeyCalfRaise": ("calf_bent", True),
    "3WayCalfRaise": ("calf_bw", True), "3WayWeightedCalfRaise": ("calf_db", True),
    "3WaySingleLegCalfRaise": ("calf_bw", True), "3WayWeightedSingleLegCalfRaise": ("calf_db", True),
    "singleLegDeclinePushUp": ("pushup_decline", True), "singleLegHipRaiseWithKneeHold": ("bridge_1", True),
})
LEG_CURL_MAP = _weighted({
    "legCurl": ("leg_curl", False), "goodMorning": ("gm_bb", False), "barGoodMorning": ("gm_bar", False),
    "zercherGoodMorning": ("gm_zercher", False), "bandGoodMorning": ("gm_bar", True),
    "seatedBarbellGoodMorning": ("gm_bb", True), "singleLegBarbellGoodMorning": ("gm_bb", True),
    "splitBarbellGoodMorning": ("gm_bb", True), "staggeredStanceGoodMorning": ("gm_bb", True),
    "slidingLegCurl": ("bridge", True), "singleLegSlidingLegCurl": ("bridge_1", True),
    "swissBallHipRaiseAndLegCurl": ("bridge_ball", True),
})
FLYE_MAP = _weighted({
    "dumbbellFlye": ("bench_db", True), "inclineDumbbellFlye": ("incline_db", True),
    "declineDumbbellFlye": ("decline_db", True), "kettlebellFlye": ("bench_kb", True),
    "swissBallDumbbellFlye": ("ball_db", True), "cableCrossover": ("cable_press", True),
    "hugATree": ("cable_press", True), "kneelingRearFlye": ("rear_raise_db", True),
    "singleArmStandingCableReverseFlye": ("rear_raise_db", True), "faceDownInclineReverseFlye": ("rear_raise_db", True),
    "inclineReverseFlye": ("rear_raise_db", True), "rearDeltFlyWheelchair": ("rear_raise_db", True),
})
LEG_RAISE_MAP = _weighted({
    "hangingKneeRaise": ("hang_knee", False), "hangingLegRaise": ("hang_leg", False),
    "hangingSingleLegRaise": ("hang_leg", True), "lyingStraightLegRaise": ("leg_raise", False),
    "kettlebellLegRaises": ("leg_raise", True), "medicineBallLegDrops": ("leg_raise", True),
    "legLoweringDrill": ("leg_lever", True), "singleLegLoweringDrill": ("leg_lever", True),
    "quadrupedLegRaise": ("bird_dog", True), "reverseLegRaise": ("superman", True),
    "reverseLegRaiseOnSwissBall": ("superman", True),
})
CATEGORY_MAPS.update({"Shrug": SHRUG_MAP, "Calf Raise": CALF_RAISE_MAP, "Leg Curl": LEG_CURL_MAP,
                      "Flye": FLYE_MAP, "Leg Raise": LEG_RAISE_MAP})

import patterns_i as pi  # noqa: E402
VARIANTS_I = {"r_" + k: V(pi.restora, k, c=a["cue"]) for k, a in mm.ANIMS.items()}
VARIANTS.update(VARIANTS_I)

WARM_UP_MAP = {
    "quadrupedRocking": ("r_frog", True), "neckTilts": ("r_neck_side", False),
    "ankleCircles": ("r_ankle_circles", False), "ankleDorsiflexionWithBand": ("r_ankle_mob", True),
    "ankleInternalRotation": ("r_ankle_circles", True), "armCircles": ("r_shoulder_mob", False),
    "bentOverReachToSky": ("r_thoracic_rot", True), "catCamel": ("r_cat_cow", False),
    "elbowToFootLunge": ("r_worlds_greatest", True), "forwardAndBackwardLegSwings": ("r_leg_swings", False),
    "groiners": ("r_worlds_greatest", True), "invertedHamstringStretch": ("r_hamstring", True),
    "lateralDuckUnder": ("r_reverse_lunge", True), "neckRotations": ("r_neck_side", True),
    "oppositeArmAndLegBalance": ("r_bird_dog", False), "reachRollAndLift": ("r_open_book", True),
    "scorpion": ("r_supine_twist", True), "shoulderCircles": ("r_shoulder_rolls", False),
    "sideToSideLegSwings": ("r_leg_swings_side", False), "sleeperStretch": ("r_cross_body", True),
    "slideOut": ("rollout", True), "swissBallHipCrossover": ("r_supine_twist", True),
    "swissBallReachRollAndLift": ("r_bird_dog", True), "swissBallWindshieldWipers": ("r_supine_twist", True),
    "thoracicRotation": ("r_thoracic_rot", False), "walkingHighKicks": ("r_leg_swings", True),
    "walkingHighKnees": ("r_high_knees", False), "walkingKneeHugs": ("r_knee_raise", True),
    "walkingLegCradles": ("r_knee_raise", True), "walkout": ("inchworm", False),
    "walkoutFromPushUpPosition": ("inchworm", True), "bicepsStretch": ("r_chest_opener", True),
    "glutesStretch": ("r_hip_mobility", False), "standingHamstringStretch": ("r_hamstring", False),
    "stretch90_90": ("r_hip_9090", False), "stretchAbs": ("r_back_extension", True),
    "stretchButterfly": ("r_reclined_butterfly", True), "stretchCalf": ("r_calf_stretch", False),
    "stretchCatCow": ("r_cat_cow", False), "stretchChildsPose": ("r_childs_pose", False),
    "stretchCobra": ("r_back_extension", True), "stretchForearms": ("r_wrist_stretch", False),
    "stretchForwardGlutes": ("r_pigeon", True), "stretchFrontSplit": ("r_hip_flexor", True),
    "stretchHamstring": ("r_hamstring", False), "stretchHipFlexorAndQuad": ("r_hip_flexor", True),
    "stretchLat": ("r_childs_pose", True), "stretchLevatorScapulae": ("r_neck_side", True),
    "stretchLungeWithSpinalTwist": ("r_worlds_greatest", True), "stretchLungingHipFlexor": ("r_hip_flexor", False),
    "stretchLyingAbduction": ("r_reclined_butterfly", True), "stretchLyingItBand": ("r_supine_twist", True),
    "stretchLyingKneeToChest": ("r_knee_chest", False), "stretchLyingPiriformis": ("r_hip_mobility", True),
    "stretchLyingSpinalTwist": ("r_supine_twist", False), "stretchNeck": ("r_neck_side", False),
    "stretchObliques": ("r_thoracic_rot", True), "stretchOverUnderShoulder": ("r_cross_body", True),
    "stretchPectoral": ("r_chest_opener", False), "stretchPigeonPose": ("r_pigeon", False),
    "stretchPiriformis": ("r_hip_mobility", False), "stretchQuad": ("r_quad_stretch", False),
    "stretchScorpion": ("r_supine_twist", True), "stretchShoulder": ("r_cross_body", False),
    "stretchSide": ("r_thoracic_rot", True), "stretchSideLunge": ("sumo_bw", True),
    "stretchSideSplit": ("r_frog", True), "stretchStandingItBand": ("r_hamstring", True),
    "stretchStraddle": ("r_frog", True), "stretchTriceps": ("r_cross_body", True),
    "stretchWallChestAndShoulder": ("r_chest_opener", True), "neckRotationsWheelchair": ("r_neck_side", True),
    "halfKneelingArmRotation": ("r_open_book", True), "threeWayAnkleMobilization": ("r_ankle_mob", True),
    "ninetyNinetyHipSwitch": ("r_hip_9090", False), "activeFrog": ("r_frog", False),
    "shoulderSweeps": ("r_shoulder_mob", True), "ankleLunges": ("r_ankle_mob", True),
    "backRollFoamRoller": ("r_glute_bridge", True), "bearCrawl": ("bear", False),
    "latissimusDorsiFoamRoll": ("r_side_plank", True), "reverseTHipOpener": ("r_single_leg_balance", True),
    "shoulderRolls": ("r_shoulder_rolls", False), "chestOpeners": ("r_chest_opener", False),
    "tricepsStretch": ("r_cross_body", True), "upperBackStretch": ("r_cross_body", True),
    "hipCircles": ("r_hip_circles", False), "ankleStretch": ("r_calf_stretch", True),
    "marchingInPlace": ("r_high_knees", True), "tricepsStretchWheelchair": ("r_cross_body", True),
    "upperBackStretchWheelchair": ("r_cross_body", True),
}
CATEGORY_MAPS.update({"Warm Up": WARM_UP_MAP})

import patterns_j as pj  # noqa: E402
VARIANTS_J = {
    "yoga_mountain": V(pj.mountain_anim, c="Stand tall, breathe slow"),
    "yoga_arms_up": V(pj.mountain_anim, arms_up=True, c="Reach up, shoulders down"),
    "yoga_chair": V(pj.chair_anim, c="Sit back, arms reach up"),
    "yoga_warrior": V(pj.warrior_anim, c="Front knee over the ankle"),
    "yoga_warrior_fw": V(pj.warrior_anim, arms="forward", c="Front knee over the ankle"),
    "yoga_fold": V(pj.fold_anim, c="Fold from the hips, relax"),
    "yoga_half_fold": V(pj.fold_anim, half=True, c="Long flat back, look down"),
    "yoga_warrior3": V(pj.warrior3_anim, c="Hips level, reach long"),
    "yoga_down_dog": V(pj.down_dog_anim, c="Hips high, heels down"),
    "yoga_dolphin": V(pj.down_dog_anim, elbows=True, c="Hips high, heels down"),
    "yoga_cobra": V(pj.cobra_anim, c="Lift the chest, hips down"),
    "yoga_up_dog": V(pj.cobra_anim, kind="updog", c="Lift the chest, hips down"),
    "yoga_sphinx": V(pj.cobra_anim, kind="sphinx", c="Lift the chest, hips down"),
    "yoga_boat": V(pj.boat_anim, c="Chest up, legs long"),
    "yoga_staff": V(pj.seated_fold_anim, fold=False, c="Sit tall, legs long"),
    "yoga_seated_fold": V(pj.seated_fold_anim, c="Fold from the hips, relax"),
    "yoga_kneel_sit": V(pj.kneel_sit_anim, c="Sit on the heels, spine tall"),
    "yoga_table": V(pj.table_anim, c="Hands under shoulders, back flat"),
}
VARIANTS.update(VARIANTS_J)

POSE_MAP = {
    "allFours": ("yoga_table", False), "ankleToKnee": ("r_hip_mobility", True), "babyCobra": ("yoga_cobra", True),
    "boat": ("yoga_boat", False), "boundAngle": ("r_reclined_butterfly", True),
    "boundSeatedSingleLegForwardBend": ("yoga_seated_fold", True), "bow": ("superman", True),
    "bowedHalfMoon": ("yoga_arms_up", True), "bridge": ("bridge", True), "cat": ("r_cat_cow", False),
    "chair": ("yoga_chair", False), "childs": ("r_childs_pose", False), "corpse": ("r_relax", False),
    "cowFace": ("yoga_kneel_sit", True), "cow": ("r_cat_cow", False), "devotionalWarrior": ("yoga_warrior", True),
    "dolphinPlank": ("plank_elbow", False), "dolphin": ("yoga_dolphin", False),
    "downDogKneeToNose": ("yoga_down_dog", True), "downDogSplit": ("yoga_down_dog", True),
    "downDogSplitOpenHipBentKnee": ("yoga_down_dog", True), "downwardFacingDog": ("yoga_down_dog", False),
    "eagle": ("r_single_leg_balance", True), "easySeated": ("yoga_staff", True),
    "extendedPuppy": ("r_childs_pose", True), "extendedSideAngle": ("yoga_warrior_fw", True),
    "fish": ("bridge", True), "fourLimbedStaff": ("pushup_pause", True), "fullSplit": ("r_hip_flexor", True),
    "gate": ("r_hip_flexor", True), "halfChairHalfAnkleToKnee": ("r_hip_mobility", True),
    "halfMoon": ("yoga_warrior3", True), "headToKnee": ("yoga_seated_fold", True),
    "heron": ("yoga_seated_fold", True), "heros": ("yoga_kneel_sit", False), "highLunge": ("yoga_warrior", False),
    "kneesChestChin": ("pushup_pause", True), "lizard": ("r_hip_flexor", True), "locust": ("superman", False),
    "lowLunge": ("r_hip_flexor", False), "lowLungeTwist": ("r_worlds_greatest", True),
    "lowLungeWithKneeDown": ("r_hip_flexor", False), "mermaid": ("yoga_kneel_sit", True),
    "mountain": ("yoga_mountain", False), "oneLeggedDownwardFacingPoseOpenHipBentKnee": ("yoga_down_dog", True),
    "oneLeggedPigeon": ("r_pigeon", False), "peacefulWarrior": ("yoga_warrior", True),
    "plank": ("plank_hand", False), "plow": ("rev_crunch", True), "reclinedHandToFoot": ("leg_raise", True),
    "revolvedHalfMoon": ("yoga_warrior3", True), "revolvedHeadToKnee": ("yoga_seated_fold", True),
    "revolvedTriangle": ("yoga_half_fold", True), "runnersLunge": ("r_hip_flexor", True),
    "seatedEasySideBend": ("yoga_staff", True), "seatedEasyTwist": ("yoga_staff", True),
    "seatedLongLegForwardBend": ("yoga_seated_fold", False), "seatedWideLegForwardBend": ("yoga_seated_fold", True),
    "shoulderStand": ("rev_crunch", True), "sideBoat": ("r_side_plank", True), "sidePlank": ("r_side_plank", False),
    "sphinx": ("yoga_sphinx", False), "squatOpenArmTwist": ("sumo_bw", True), "squatPalmPress": ("sumo_bw", True),
    "staff": ("yoga_staff", False), "standingArmsUp": ("yoga_arms_up", False),
    "standingForwardBendHalfwayUp": ("yoga_half_fold", False), "standingForwardBend": ("yoga_fold", False),
    "standingSideOpener": ("yoga_arms_up", True), "standingSingleLegForwardBend": ("yoga_fold", True),
    "standingSplit": ("yoga_warrior3", True), "standingWideLegForwardBend": ("yoga_fold", True),
    "standingWideLegForwardBendWithTwist": ("yoga_fold", True), "supineSpinalTwist": ("r_supine_twist", False),
    "tableTop": ("yoga_table", False), "threadTheNeedle": ("r_thoracic_rot", True),
    "thunderbolt": ("yoga_kneel_sit", False), "thunderboltPoseBothSidesArmStretch": ("yoga_kneel_sit", True),
    "tree": ("r_single_leg_balance", True), "triangle": ("yoga_half_fold", True), "upDog": ("yoga_up_dog", False),
    "upwardFacingPlank": ("rev_plank", False), "warriorOne": ("yoga_warrior", False),
    "warriorThree": ("yoga_warrior3", False), "warriorTwo": ("yoga_warrior_fw", True), "wheel": ("bridge", True),
    "wideSideLunge": ("sumo_bw", True), "deepBreathingWheelchair": ("r_chest_opener", True),
    "deepBreathingLowWheelchair": ("r_chest_opener", True), "deepBreathingMidWheelchair": ("r_chest_opener", True),
    "deepBreathingHighWheelchair": ("r_chest_opener", True), "prayerWheelchair": ("r_chest_opener", True),
    "overheadPrayerWheelchair": ("front_raise_seated", True), "cactusWheelchair": ("r_chest_opener", True),
    "breathingPunchesWheelchair": ("front_raise_seated", True),
    "breathingPunchesExtendedWheelchair": ("front_raise_seated", True),
    "breathingPunchesOverheadWheelchair": ("front_raise_seated", True),
    "breathingPunchesOverheadAndDownWheelchair": ("front_raise_seated", True),
    "breathingPunchesSideWheelchair": ("front_raise_seated", True),
    "breathingPunchesExtendedSideWheelchair": ("front_raise_seated", True),
    "breathingPunchesOverheadSideWheelchair": ("front_raise_seated", True),
    "breathingPunchesOverheadAndDownSideWheelchair": ("front_raise_seated", True),
    "leftHandBackWheelchair": ("r_cross_body", True), "triangleWheelchair": ("r_thoracic_ext", True),
    "threadTheNeedleWheelchair": ("r_thoracic_rot", True),
    "neckFlexionAndExtensionWheelchair": ("r_chin_tuck", True),
    "neckLateralFlexionWheelchair": ("r_neck_side", True),
    "spineFlexionAndExtensionWheelchair": ("r_thoracic_ext", True),
    "spineRotationWheelchair": ("r_thoracic_rot", True), "spineLateralFlexionWheelchair": ("r_thoracic_ext", True),
    "alternativeSkiingWheelchair": ("front_raise_seated", True),
    "reachForwardWheelchair": ("front_raise_seated", True), "warriorWheelchair": ("front_raise_seated", True),
    "reverseWarriorWheelchair": ("front_raise_seated", True), "downwardFacingDogToCobra": ("yoga_up_dog", True),
    "seatedCatCow": ("r_thoracic_ext", True),
}
CATEGORY_MAPS.update({"Pose": POSE_MAP})

import patterns_k as pk  # noqa: E402
VARIANTS_K = {
    "jacks": V(pk.jacks_anim, c="Arms up, feet out"),
    "jacks_seated": V(pk.jacks_anim, seated=True, c="Arms up and down"),
    "rope": V(pk.rope_anim, c="Light, quick hops"),
    "rope_double": V(pk.rope_anim, high=7.0, ms=150, c="Spin the rope fast"),
    "rope_jog": V(pk.rope_anim, jog=True, c="Jog on the spot"),
    "rope_cross": V(pk.rope_anim, cross=True, c="Cross and uncross"),
    "punch_fw": V(pk.punch_anim, c="Snap out, back to guard"),
    "punch_seated_fw": V(pk.punch_anim, seated=True, c="Snap out, back to guard"),
    "punch_seated_up": V(pk.punch_anim, direction="up", seated=True, c="Snap out, back to guard"),
    "punch_seated_down": V(pk.punch_anim, direction="down", seated=True, c="Snap out, back to guard"),
    "punch_seated_double_fw": V(pk.punch_anim, seated=True, double=True, c="Both fists drive out"),
    "punch_seated_double_up": V(pk.punch_anim, direction="up", seated=True, double=True, c="Both fists drive out"),
    "punch_seated_double_down": V(pk.punch_anim, direction="down", seated=True, double=True, c="Both fists drive out"),
    "slam_ball": V(pk.slam_anim, equip=BALL, c="Reach high, slam hard"),
    "jump_sq_bb": V(JUMP, "back_rack", BB_BACK, c="Land soft, sink back"),
    "jump_sq_db": V(JUMP, "sides", DB_SIDES, c="Land soft, sink back"),
}
VARIANTS.update(VARIANTS_K)

A = True    # shown as the nearest move
CARDIO_MAP = _weighted({
    "bobAndWeaveCircle": ("sq_bw", A), "cardioCoreCrawl": ("bear", A),
    "doubleUnder": ("rope_double", False), "jumpRope": ("rope", False), "jumpRopeCrossover": ("rope_cross", False),
    "jumpRopeJog": ("rope_jog", False), "jumpingJacks": ("jacks", False), "skiMoguls": ("jump_sq", A),
    "splitJacks": ("jump_lunge", A), "squatJacks": ("sumo_bw", A), "tripleUnder": ("rope_double", A),
    "elliptical": ("r_walk_cool", A), "spinning": ("r_seated_march", A),
    "polePaddleForwardWheelchair": ("front_raise_seated", A), "polePaddleBackwardWheelchair": ("front_raise_seated", A),
    "poleHandcycleForwardWheelchair": ("front_raise_seated", A),
    "poleHandcycleBackwardWheelchair": ("front_raise_seated", A), "poleRainbowWheelchair": ("front_raise_seated", A),
    "doublePunchForwardWheelchair": ("punch_seated_double_fw", False),
    "doublePunchDownWheelchair": ("punch_seated_double_down", False),
    "doublePunchSidewaysWheelchair": ("punch_seated_double_fw", A),
    "doublePunchUpWheelchair": ("punch_seated_double_up", False), "sitSkiWheelchair": ("front_raise_seated", A),
    "sittingJacksWheelchair": ("jacks_seated", False), "punchForwardWheelchair": ("punch_seated_fw", False),
    "punchDownWheelchair": ("punch_seated_down", False), "punchSidewaysWheelchair": ("punch_seated_fw", A),
    "punchUpWheelchair": ("punch_seated_up", False), "punchBagWheelchair": ("punch_seated_fw", A),
    "poleDdFfUuWheelchair": ("front_raise_seated", A), "butterflyArmsWheelchair": ("r_chest_opener", A),
    "punch": ("punch_fw", False),
})
PLYO_MAP = _weighted({
    "alternatingJumpLunge": ("jump_lunge", False), "barbellJumpSquat": ("jump_sq_bb", False),
    "bodyWeightJumpSquat": ("jump_sq", False), "jumpSquat": ("jump_sq", False),
    "dumbbellJumpSquat": ("jump_sq_db", False), "dumbbellSplitJump": ("jump_lunge_db", False),
    "crossKneeStrike": ("r_knee_raise", A), "frontKneeStrike": ("r_knee_raise", A),
    "depthJump": ("jump_sq", A), "highBoxJump": ("jump_sq", A), "boxJump": ("jump_sq", A),
    "boxJumpOvers": ("jump_sq", A), "boxJumpOversOverTheBox": ("jump_sq", A), "squatJumpOntoBox": ("jump_sq", A),
    "isometricExplosiveBodyWeightJumpSquat": ("jump_sq", A), "lateralLeapAndHop": ("jump_sq", A),
    "lateralPlyoSquats": ("sumo_bw", A), "lateralSlide": ("sumo_bw", A), "sideToSideShuffleJump": ("jump_sq", A),
    "medicineBallOverheadThrows": ("wall_ball", A), "medicineBallSideThrow": ("wall_ball", A),
    "medicineBallSlam": ("slam_ball", False), "sideToSideMedicineBallThrows": ("russian_twist_w", A),
    "squatJumpsInAndOut": ("jump_sq", A), "starJumpSquats": ("jacks", A),
})
PLYO_MAP["weightedJumpSquat"] = ("jump_sq_db", False)
PLYO_MAP["weightedIsometricExplosiveJumpSquat"] = ("jump_sq_db", A)
MOVE_MAP = {
    "archAndCurl": ("r_glute_bridge", A), "armCirclesWithBallBandAndWeight": ("r_shoulder_rolls", A),
    "armStretch": ("r_cross_body", False), "backMassage": ("r_knee_chest", A), "bellyBreathing": ("r_relax", A),
    "bridgeWithBall": ("bridge_ball", False), "diamondLegCrunch": ("crunch_legs_up", A),
    "diamondLegLift": ("leg_raise", A), "eightPointShoulderOpener": ("r_thoracic_rot", A),
    "footRolling": ("r_toe_curls", A), "footwork": ("leg_press", A), "footworkOnDisc": ("leg_press", A),
    "forwardFold": ("yoga_fold", False), "frogWithBand": ("r_frog", A), "halfRollUp": ("rollup", A),
    "hamstringCurl": ("leg_curl", False), "hamstringStretch": ("r_hamstring", False), "hipStretch": ("r_hip_flexor", A),
    "hugATreeWithBallBandAndWeight": ("r_chest_opener", A), "kneeCircles": ("r_hip_circles", A),
    "kneeFoldsOnDisc": ("dead_bug", A), "lateralFlexion": ("yoga_arms_up", A), "legStretchWithBand": ("r_hamstring", A),
    "legStretchWithLegCircles": ("leg_circle", A), "lowerLiftOnDisc": ("leg_lever", A), "lungeSquat": ("split_bw", A),
    "lungesWithKneeLift": ("lunge_rev", A), "mermaidStretch": ("r_hip_9090", A), "neutralPelvicPosition": ("r_relax", A),
    "pelvicClocksOnDisc": ("r_glute_bridge", A),
    "pilatesPlieSquatsParallelTurnedOutFlatAndHeelsWithChair": ("plie_bw", A),
    "piriformisStretch": ("r_pigeon", A), "plankKneeCrosses": ("plank_knee_elbow", A), "plankKneePulls": ("climber", A),
    "plankUpDowns": ("plank_hand", A), "prayerMudra": ("yoga_kneel_sit", A), "psoasLungeStretch": ("r_hip_flexor", False),
    "ribcageBreathing": ("r_relax", A), "rollDown": ("yoga_fold", A), "rollUpWithWeightAndBand": ("rollup", A),
    "saw": ("r_thoracic_rot", A), "scapularStabilization": ("r_shoulder_mob", A), "scissorsOnDisc": ("scissor", A),
    "seatedHipStretchup": ("r_hip_9090", A), "seatedTwist": ("r_thoracic_rot", A),
    "shavingTheHeadWithBallBandAndWeight": ("front_raise_seated", A), "spinalTwist": ("r_thoracic_rot", A),
    "spinalTwistStretch": ("r_supine_twist", False), "spineStretchForward": ("yoga_seated_fold", False),
    "squatOpenArmTwistPose": ("sumo_bw", A), "squatsWithBall": ("sq_ball", False), "standAndHang": ("yoga_fold", A),
    "standingSideStretch": ("yoga_arms_up", A), "standingSingleLegForwardBendWithItBandOpener": ("yoga_fold", A),
    "straightLegCrunchWithLegLift": ("crunch_legs_up", A), "straightLegCrunchWithLegLiftWithBall": ("crunch_legs_up", A),
    "straightLegCrunchWithLegsCrossed": ("crunch_legs_up", A),
    "straightLegCrunchWithLegsCrossedWithBall": ("crunch_legs_up", A),
    "straightLegDiagonalCrunch": ("bicycle", A), "straightLegDiagonalCrunchWithBall": ("bicycle", A),
    "tailboneCurl": ("r_glute_bridge", A), "throatLock": ("r_chin_tuck", A), "tickTockSideRoll": ("r_supine_twist", A),
    "twist": ("russian_twist", A), "vLegCrunches": ("vup", A), "vSit": ("yoga_boat", A),
    "forwardFoldWheelchair": ("r_thoracic_ext", A), "forwardFoldPlusWheelchair": ("r_thoracic_ext", A),
    "armCirclesLowForwardWheelchair": ("r_shoulder_rolls", A), "armCirclesMidForwardWheelchair": ("r_shoulder_rolls", A),
    "armCirclesHighForwardWheelchair": ("r_shoulder_rolls", A),
    "armCirclesLowBackwardWheelchair": ("r_shoulder_rolls", A),
    "armCirclesMidBackwardWheelchair": ("r_shoulder_rolls", A),
    "armCirclesHighBackwardWheelchair": ("r_shoulder_rolls", A), "coreTwistsWheelchair": ("r_thoracic_rot", A),
    "armRaiseWheelchair": ("front_raise_seated", A), "chestExpandWheelchair": ("r_chest_opener", A),
    "armExtendWheelchair": ("front_raise_seated", A), "forwardBendWheelchair": ("r_thoracic_ext", A),
    "toeTouchWheelchair": ("r_thoracic_ext", A), "extendedToeTouchWheelchair": ("r_thoracic_ext", A),
    "seatedArmCircles": ("r_shoulder_rolls", A), "trunkRotations": ("r_thoracic_rot", A),
    "seatedTrunkRotations": ("r_thoracic_rot", A), "toeTouch": ("yoga_fold", A),
}
CATEGORY_MAPS.update({"Cardio": CARDIO_MAP, "Plyo": PLYO_MAP, "Move": MOVE_MAP})

import patterns_l as pl  # noqa: E402
VARIANTS_L = {
    "ext_rot": V(pl.rotation_anim, c="Elbow pinned, rotate out"),
    "int_rot": V(pl.rotation_anim, internal=True, c="Elbow pinned, rotate in"),
    "ext_rot_90": V(pl.rotation_anim, abducted=True, c="Elbow at shoulder height"),
    "int_rot_90": V(pl.rotation_anim, abducted=True, internal=True, c="Elbow at shoulder height"),
    "prone_y": V(pl.prone_raise_anim, c="Thumbs up, lift the arms"),
    "prone_y_db": V(pl.prone_raise_anim, equip=DB_SIDES, c="Thumbs up, lift the arms"),
    "donkey_kick": V(pl.quad_leg_anim, c="Sole to the ceiling"),
    "quad_ext": V(pl.quad_leg_anim, straight=True, c="Leg long, hips level"),
}
VARIANTS.update(VARIANTS_L)

SWING_SIDE = ("r_leg_swings_side", A)
BANDED_MAP = {
    "abTwist": ("russian_twist", A), "backExtension": ("superman", A), "bicycleCrunch": ("bicycle", A),
    "calfRaises": ("calf_bw", A), "chestPress": ("cable_press", A), "clamShells": SWING_SIDE, "curl": ("curl_cable", A),
    "deadbug": ("dead_bug", A), "deadlift": ("dl_db", A), "donkeyKick": ("donkey_kick", A),
    "externalRotation": ("ext_rot", False), "externalRotationAt90DegreeAbduction": ("ext_rot_90", False),
    "facePull": ("face_pull", False), "fireHydrant": ("donkey_kick", A), "fly": ("cable_press", A),
    "frontRaise": ("front_raise_db", A), "gluteBridge": ("bridge", A), "hamstringCurls": ("leg_curl", A),
    "highPlankLegLifts": ("plank_leg", A), "hipExtension": ("quad_ext", A), "internalRotation": ("int_rot", False),
    "jumpingJack": ("jacks", A), "kneelingCrunch": ("kneel_crunch", A), "lateralBandWalks": ("sumo_bw", A),
    "lateralRaise": ("front_raise_db", A), "latpull": ("pulldown_kneel", A), "legAbduction": SWING_SIDE,
    "legAdduction": SWING_SIDE, "legExtension": ("leg_press", A), "lunge": ("lunge_fw", A), "plank": ("plank_hand", A),
    "pullApart": ("r_chest_opener", A), "pushUps": ("pushup", A), "reverseCrunch": ("rev_crunch", A),
    "row": ("row_seated", A), "shoulderAbduction": ("front_raise_db", A), "shoulderExtension": ("straight_pulldown", A),
    "shoulderExternalRotation": ("ext_rot", False), "shoulderFlexionTo90Degrees": ("front_raise_db", A),
    "sidePlankLegLifts": ("plank_elbow", A), "sideRaise": ("front_raise_db", A), "squat": ("sq_band", False),
    "squatToPress": ("thruster_db", A), "tricepExtension": ("tri_oh_db", A), "tricepKickback": ("kickback", A),
    "uprightRow": ("upright_row_db", A), "wallCrawlWithExternalRotation": ("ext_rot", A),
    "lateralRaiseWheelchair": ("front_raise_seated", A), "tricepsExtensionWheelchair": ("tri_oh_seated", A),
    "chestFlyInclineWheelchair": ("cable_press", A), "chestFlyDeclineWheelchair": ("cable_press", A),
    "pullDownWheelchair": ("pulldown", A), "straightArmPullDownWheelchair": ("straight_pulldown", A),
    "curlWheelchair": ("curl_seated", A), "overheadCurlWheelchair": ("curl_seated", A),
    "facePullWheelchair": ("face_pull", A), "aroundTheWorldWheelchair": ("r_shoulder_rolls", A),
    "pullApartWheelchair": ("r_chest_opener", A), "sideCurlWheelchair": ("curl_seated", A),
    "overheadPressWheelchair": ("ohp_seated_db", A),
}
REAR = ("rear_raise_db", A)
SHOULDER_STABILITY_MAP = _weighted({
    "90DegreeCableExternalRotation": ("ext_rot_90", False), "bandExternalRotation": ("ext_rot", False),
    "bandInternalRotation": ("int_rot", False), "bentArmLateralRaiseAndExternalRotation": ("ext_rot_90", A),
    "cableExternalRotation": ("ext_rot", False), "dumbbellFacePullWithExternalRotation": ("face_pull", A),
    "floorIRaise": ("prone_y", False), "floorTRaise": REAR, "floorYRaise": ("prone_y", False),
    "inclineIRaise": ("prone_y", A), "inclineLRaise": REAR, "inclineTRaise": REAR, "inclineWRaise": REAR,
    "inclineYRaise": ("prone_y", A), "lyingExternalRotation": ("ext_rot", A),
    "seatedDumbbellExternalRotation": ("ext_rot", A), "standingLRaise": ("ext_rot_90", A),
    "swissBallIRaise": ("prone_y", A), "swissBallTRaise": REAR, "swissBallWRaise": REAR,
    "swissBallYRaise": ("prone_y", A), "cableInternalRotation": ("int_rot", False),
    "lyingInternalRotation": ("int_rot", A), "seatedDumbbellInternalRotation": ("int_rot", A),
})
SHOULDER_STABILITY_MAP.update({"weightedFloorIRaise": ("prone_y_db", False),
                               "weightedFloorYRaise": ("prone_y_db", False)})
HIP_STABILITY_MAP = _weighted({
    "bandSideLyingLegRaise": SWING_SIDE, "deadBug": ("dead_bug", False), "externalHipRaise": ("bridge", A),
    "fireHydrantKicks": ("donkey_kick", A), "hipCircles": ("r_hip_circles", A), "innerThighLift": SWING_SIDE,
    "lateralWalksWithBandAtAnkles": ("sumo_bw", A), "pretzelSideKick": ("r_hip_9090", A),
    "proneHipInternalRotation": ("superman", A), "quadruped": ("yoga_table", A),
    "quadrupedHipExtension": ("quad_ext", False), "quadrupedWithLegLift": ("quad_ext", A),
    "sideLyingLegRaise": SWING_SIDE, "slidingHipAdduction": ("sumo_bw", A), "standingAdduction": SWING_SIDE,
    "standingCableHipAbduction": SWING_SIDE, "standingHipAbduction": ("r_leg_swings_side", False),
    "standingRearLegRaise": ("r_leg_swings", A), "supineHipInternalRotation": ("r_hip_mobility", A),
    "lyingAbductionStretch": ("r_reclined_butterfly", A),
})
SUSPENSION_MAP = {
    "chestFly": ("cable_press", A), "chestPress": ("pushup_incline", A), "crunch": ("plank_knee_elbow", A),
    "curl": ("row_inverted", A), "dip": ("dip", A), "facePull": ("face_pull", A), "gluteBridge": ("bridge", A),
    "hamstringCurl": ("bridge_ball", A), "hipDrop": ("plank_elbow", A), "invertedRow": ("row_inverted", A),
    "kneeDriveJump": ("jump_lunge", A), "kneeToChest": ("plank_knee_elbow", A), "latPullover": ("row_inverted", A),
    "lunge": ("bulgarian", A), "mountainClimber": ("climber", A), "pendulum": ("plank_hand", A), "pike": ("pike", A),
    "plank": ("plank_hand", A), "powerPull": ("row_db1", A), "pullUp": ("row_inverted", A),
    "pushUp": ("pushup_decline", A), "reverseMountainClimber": ("climber", A), "reversePlank": ("rev_plank", A),
    "rollout": ("rollout", A), "row": ("row_inverted", A), "sideLunge": ("sumo_bw", A),
    "sidePlank": ("plank_elbow", A), "singleLegDeadlift": ("sl_rdl_db", A), "singleLegSquat": ("pistol", A),
    "sitUp": ("situp", A), "split": ("bulgarian", A), "squat": ("sq_bw", A), "squatJump": ("jump_sq", A),
    "tricepPress": ("pushup_incline", A), "yFly": ("rear_raise_db", A),
}
CATEGORY_MAPS.update({"Banded Exercises": BANDED_MAP, "Shoulder Stability": SHOULDER_STABILITY_MAP,
                      "Hip Stability": HIP_STABILITY_MAP, "Suspension": SUSPENSION_MAP})

import patterns_m as pm  # noqa: E402
SANDBAG = [mm.EQ_BALL, AT_HANDS, 0]
VARIANTS_M = {
    "rope_wave": V(pm.wave_anim, c="Fast arms, stay low"),
    "rope_wave_double": V(pm.wave_anim, double=True, c="Both arms together"),
    "rope_slam": V(pk.slam_anim, c="Reach high, slam hard"),
    "chop": V(pm.chop_anim, c="High to low, turn the hips"),
    "chop_rev": V(pm.chop_anim, reverse=True, c="Low to high, turn the hips"),
    "chop_ball": V(pm.chop_anim, equip=BALL, c="High to low, turn the hips"),
    "chop_db": V(pm.chop_anim, equip=DB_END1, c="High to low, turn the hips"),
    "chop_kneel": V(pm.chop_anim, kneeling=True, c="High to low, turn the hips"),
    "chop_kneel_rev": V(pm.chop_anim, kneeling=True, reverse=True, c="Low to high, turn the hips"),
    "burpee": V(pm.burpee_anim, c="Down, back, in, jump"),
    "burpee_push": V(pm.burpee_anim, push=True, c="Chest to the floor, jump"),
    "carry_db": V(pm.carry_anim, equip=DB_SIDES, c="Tall walk, tight core"),
    "carry_kb": V(pm.carry_anim, equip=[mm.EQ_KB, AT_HANDS, 1], c="Tall walk, tight core"),
    "carry_oh": V(pm.carry_anim, hold="overhead", equip=DB_ENDS, c="Arms locked overhead"),
    "carry_front": V(pm.carry_anim, hold="goblet", equip=KB, c="Hug it high, walk tall"),
    "clean_bb": V(CLEAN, BB_HANDS, c="Pull, drop, catch"),
}
VARIANTS.update(VARIANTS_M)

SIDE_BEND = ("yoga_arms_up", A)
CORE_MAP.update(_weighted({
    "absJabs": ("punch_fw", A), "bodyBarObliqueTwist": ("russian_twist_up", A), "cableCorePress": ("cable_press", A),
    "cableSideBend": SIDE_BEND, "sideBend": SIDE_BEND, "crescentCircle": ("r_hip_circles", A),
    "halfTurkishGetUp": ("situp", A), "kettlebellWindmill": ("yoga_half_fold", A), "sideAbsLegLift": SIDE_BEND,
    "triangleHipPress": ("bridge", A), "windmillSwitches": ("yoga_half_fold", A), "overheadWalk": ("carry_oh", False),
    "bicepCurlWithLegExtension": ("curl_seated", A), "rowing1": ("row_seated", A), "rowing2": ("row_seated", A),
    "snakeTwist1And2": ("russian_twist", A), "turkishGetUp": ("situp", A),
    "sideBendLowWheelchair": ("r_thoracic_ext", A), "sideBendMidWheelchair": ("r_thoracic_ext", A),
    "sideBendHighWheelchair": ("r_thoracic_ext", A), "seatedSideBend": ("r_thoracic_ext", A),
}))
CORE_MAP.update({"bicepCurlWithLegExtensionWithWeights": ("curl_seated", A),
                 "rowing1WithWeights": ("row_seated", A), "rowing2WithWeights": ("row_seated", A)})
OLYMPIC_MAP = {
    "barbellHangPowerClean": ("clean_bb", A), "barbellHangSquatClean": ("clean_bb", False),
    "barbellPowerClean": ("clean_bb", A), "barbellPowerSnatch": ("snatch_bb", A),
    "barbellSquatClean": ("clean_bb", False), "cleanAndJerk": ("clean_bb", A),
    "barbellHangPowerSnatch": ("snatch_bb", A), "barbellHangPull": ("upright_row_bb", A),
    "barbellHighPull": ("upright_row_bb", A), "barbellSnatch": ("snatch_bb", False),
    "barbellSplitJerk": ("push_press_bb", A), "clean": ("clean_bb", False), "dumbbellClean": ("clean_db", False),
    "dumbbellHangPull": ("upright_row_db", A), "oneHandDumbbellSplitSnatch": ("snatch_db", A),
    "pushJerk": ("push_press_bb", A), "singleArmDumbbellSnatch": ("snatch_db", False),
    "singleArmHangSnatch": ("snatch_db", A), "singleArmKettlebellSnatch": ("snatch_db", A),
    "splitJerk": ("push_press_bb", A), "squatCleanAndJerk": ("clean_bb", A), "dumbbellHangSnatch": ("snatch_db", A),
    "dumbbellPowerCleanAndJerk": ("clean_db", A), "dumbbellPowerCleanAndPushPress": ("clean_db", A),
    "dumbbellPowerCleanAndStrictPress": ("clean_db", A), "dumbbellSnatch": ("snatch_db", False),
    "medicineBallClean": ("clean_db", A), "cleanAndPress": ("clean_bb", A), "snatch": ("snatch_bb", False),
}
WAVE, WAVE2 = ("rope_wave", False), ("rope_wave_double", False)
BATTLE_ROPE_MAP = {
    "alternatingFigureEight": ("rope_wave", A), "alternatingJumpWave": ("rope_wave", A),
    "alternatingKneelingToStandingWave": ("rope_wave", A), "alternatingLungeWave": ("rope_wave", A),
    "alternatingSquatWave": WAVE, "alternatingWave": WAVE, "alternatingWaveWithLateralShuffle": ("rope_wave", A),
    "clapWave": ("rope_wave_double", A), "doubleArmFigureEight": ("rope_wave_double", A),
    "doubleArmSideToSideSnake": ("rope_wave_double", A), "doubleArmSideWave": ("rope_wave_double", A),
    "doubleArmSlam": ("rope_slam", False), "doubleArmWave": WAVE2, "grapplerToss": ("chop", A),
    "hipToss": ("chop", A), "inAndOutWave": ("rope_wave_double", A), "insideCircle": ("rope_wave_double", A),
    "jumpingJacks": ("jacks", A), "outsideCircle": ("rope_wave_double", A), "rainbow": ("chop_rev", A),
    "sidePlankWave": ("plank_elbow", A), "sidewinder": ("rope_wave_double", A),
    "sittingRussianTwist": ("russian_twist", A), "snakeWave": ("rope_wave_double", A), "splitJack": ("jump_lunge", A),
    "stageCoach": ("rope_slam", A), "ultimateWarrior": ("rope_wave", A), "upperCuts": ("punch_fw", A),
}
CHOP_MAP = _weighted({
    "cablePullThrough": ("kb_swing", A), "cableRotationalLift": ("chop_rev", A), "cableWoodchop": ("chop", False),
    "crossChopToKnee": ("chop", A), "dumbbellChop": ("chop_db", False), "halfKneelingRotation": ("chop_kneel", A),
    "halfKneelingRotationalChop": ("chop_kneel", A), "halfKneelingRotationalReverseChop": ("chop_kneel_rev", A),
    "halfKneelingStabilityChop": ("chop_kneel", A), "halfKneelingStabilityReverseChop": ("chop_kneel_rev", A),
    "kneelingRotationalChop": ("chop_kneel", False), "kneelingRotationalReverseChop": ("chop_kneel_rev", False),
    "kneelingStabilityChop": ("chop_kneel", False), "kneelingWoodchopper": ("chop_kneel", False),
    "medicineBallWoodChops": ("chop_ball", False), "powerSquatChops": ("chop", A),
    "standingRotationalChop": ("chop", False), "standingSplitRotationalChop": ("chop", A),
    "standingSplitRotationalReverseChop": ("chop_rev", A), "standingStabilityReverseChop": ("chop_rev", False),
})
TOTAL_BODY_MAP = _weighted({
    "burpee": ("burpee", False), "burpeeBoxJump": ("burpee", A), "highPullBurpee": ("burpee", A),
    "manMakers": ("burpee_push", A), "oneArmBurpee": ("burpee", A), "squatThrusts": ("burpee", A),
    "squatPlankPushUp": ("burpee_push", A), "standingTRotationBalance": ("yoga_warrior3", A),
    "barbellBurpee": ("burpee", A), "burpeeBoxJumpOverYesLiterallyJumpingOverTheBox": ("burpee", A),
    "burpeeBoxJumpStepUpOver": ("burpee", A), "lateralBarbellBurpee": ("burpee", A),
    "totalBodyBurpeeOverBar": ("burpee", A), "burpeeBoxJumpOver": ("burpee", A),
    "burpeeWheelchair": ("front_raise_seated", A),
})
TOTAL_BODY_MAP["weightedBurpee"] = ("burpee", A)
SANDBAG_MAP = {
    "aroundTheWorld": ("r_shoulder_rolls", A), "backSquat": ("sq_back_bb", A), "bearCrawlPullThrough": ("bear", A),
    "bearHugSquat": ("sq_ball", A), "clean": ("clean_db", A), "cleanAndPress": ("thruster_db", A),
    "curl": ("curl_bb", A), "frontCarry": ("carry_front", A), "frontSquat": ("sq_front_bb", A),
    "lunge": ("lunge_fw_bb", A), "overheadPress": ("ohp_bb", A), "plankPullThrough": ("plank_arm", A),
    "rotationalLunge": ("lunge_fw_db", A), "row": ("row_bb", A), "russianTwist": ("russian_twist_w", A),
    "shouldering": ("clean_db", A), "shoveling": ("chop", A), "sideLunge": ("sumo_bw", A),
    "sprint": ("r_strides", A), "zercherSquat": ("sq_zercher", A),
}
CARRY_MAP = {
    "barHolds": ("shrug_bb", A), "farmersWalk": ("carry_db", False), "farmersWalkOnToes": ("carry_db", A),
    "hexDumbbellHold": ("shrug_db", A), "overheadCarry": ("carry_oh", False), "dumbbellWaiterCarry": ("carry_oh", A),
    "farmersCarryWalkLunge": ("lunge_fw_db", A), "farmersCarry": ("carry_db", False),
    "farmersCarryOnToes": ("carry_db", A),
}
CATEGORY_MAPS.update({"Olympic Lift": OLYMPIC_MAP, "Battle Rope": BATTLE_ROPE_MAP, "Chop": CHOP_MAP,
                      "Total Body": TOTAL_BODY_MAP, "Sandbag": SANDBAG_MAP, "Carry": CARRY_MAP})

# leftovers in categories mapped earlier, and the cardio machines
LATERAL_RAISE_MAP.update({
    "45DegreeCableExternalRotation": ("ext_rot_90", A), "calorieRow": ("row_seated", A),
    "lyingDumbbellRaise": ("rear_raise_db", A), "sideLyingLateralRaise": ("front_raise_db", A),
    "standingLift": ("front_raise_db", A), "wallSlide": ("ohp_db", A), "weightedWallSlide": ("ohp_db", A),
    "armCircles": ("r_shoulder_rolls", A), "shavingTheHead": ("front_raise_db", A), "wallWalk": ("plank_hand", A),
    "poleDoubleArmOverheadAndForwardWheelchair": ("front_raise_seated", A),
    "poleStraightArmOverheadWheelchair": ("front_raise_seated", A),
})
HYPEREXTENSION_MAP.update({
    "baseRotations": ("superman", A), "weightedBaseRotations": ("superman", A), "kicks": ("superman", A),
    "weightedKicks": ("superman", A), "latPullDownWithRow": ("superman", A), "oneArmOneLegRow": ("swimming", A),
    "oneArmRowWithBand": ("superman", A), "sideStep": ("superman", A), "weightedSideStep": ("superman", A),
    "supineFloorBarre": ("bridge", A),
})
SHRUG_MAP.update({
    "overheadBarbellShrug": ("sq_overhead_bb", A), "overheadDumbbellShrug": ("sq_overhead_db", A),
    "scapularRetraction": ("r_shoulder_rolls", A), "serratusChairShrug": ("dip_bench", A),
    "weightedSerratusChairShrug": ("dip_bench", A), "serratusShrug": ("plank_hand", A),
    "weightedSerratusShrug": ("plank_hand", A), "shrugArmMidWheelchair": ("r_shoulder_rolls", A),
    "shrugArmUpWheelchair": ("r_shoulder_rolls", A),
})
HIP_RAISE_MAP.update({
    "weightedFrontKickTabletop": ("bird_dog", A), "weightedInclineRearLegExtension": ("quad_ext", A),
    "weightedReverseHipRaise": ("superman", A), "clams": ("r_leg_swings_side", A),
    "innerThighCircles": ("r_leg_swings_side", A), "innerThighSideLift": ("r_leg_swings_side", A),
    "legLift": ("r_leg_swings_side", A), "legLiftInExternalRotation": ("r_leg_swings_side", A),
})
CURL_MAP.update({
    "barbellReverseWristCurl": ("curl_seated", A), "barbellWristCurl": ("curl_seated", A),
    "behindTheBackBarbellReverseWristCurl": ("curl_bb", A), "dumbbellReverseWristCurl": ("curl_seated", A),
    "dumbbellWristCurl": ("curl_seated", A), "reverseGripWristCurl": ("curl_seated", A),
    "swissBallDumbbellOverheadTricepsExtension": ("tri_oh_seated", A),
})
CRUNCH_MAP.update({
    "rotationalLift": ("chop_rev", A), "weightedRotationalLift": ("chop_rev", A),
    "skaterCrunchCross": ("r_knee_raise", A), "weightedSkaterCrunchCross": ("r_knee_raise", A),
    "standingSideCrunch": ("r_knee_raise", A),
})
SIT_UP_MAP.update({"weightedButterflySitup": ("situp", A), "ghdSitUps": ("situp", A), "sitUpTurkishGetUp": ("situp", A)})
LEG_RAISE_MAP.update({"lateralStepover": ("r_high_knees", A), "weightedLateralStepover": ("r_high_knees", A)})
FLYE_MAP.update({"armRotations": ("r_shoulder_rolls", A)})
LEG_CURL_MAP.update({"splitStanceExtension": ("r_hamstring", A)})
ROW_MAP.update({"indoorRow": ("row_seated", A)})
TRICEPS_MAP.update({"weightedDip": ("dip", False)})
CATEGORY_MAPS.update({
    "Run": {"run": ("r_strides", A), "walk": ("r_walk_cool", False), "jog": ("r_strides", A),
            "sprint": ("r_strides", A), "runOrWalk": ("r_walk_cool", A), "speedWalk": ("r_walk_cool", A),
            "warmUp": ("r_walk_cool", A)},
    "Sled": {"backwardDrag": ("r_walk_cool", A), "chestPress": ("pushup_incline", A),
             "forwardDrag": ("r_walk_cool", A), "lowPush": ("bear", A), "push": ("pushup_incline", A),
             "row": ("row_seated", A)},
    "Hip Swing": {"singleArmKettlebellSwing": ("kb_swing", A), "singleArmDumbbellSwing": ("kb_swing", A),
                  "stepOutSwing": ("kb_swing", A), "oneArmSwing": ("kb_swing", A)},
    "Bike": {"bike": ("r_seated_march", A), "ride": ("r_seated_march", A), "sprint": ("r_seated_march", A)},
    "Indoor Bike": {"airBike": ("r_seated_march", A), "assaultBike": ("r_seated_march", A),
                    "stationaryBike": ("r_seated_march", A)},
    "Ladder": {"agility": ("r_quick_feet", A), "speed": ("r_quick_feet", A)},
    "Sledge Hammer": {"lateralSwing": ("chop", A), "hammerSlam": ("rope_slam", A)},
    "Run Indoor": {"indoorTrackRun": ("r_strides", A), "treadmill": ("r_strides", A)},
    "Elliptical": {"elliptical": ("r_walk_cool", A)}, "Floor Climb": {"floorClimb": ("step_bw", A)},
    "Indoor Row": {"rowingMachine": ("row_seated", A)}, "Stair Stepper": {"stairStepper": ("step_bw", A)},
    "Tire": {"flip": ("dl_bb", A)}, "Bike Outdoor": {"bike": ("r_seated_march", A)},
})

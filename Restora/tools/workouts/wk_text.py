"""Workout text: Garmin category names and animation cues with their
Indonesian translation, phase labels new to the workout animations, and the
rule that shortens Garmin exercise names to fit the player title."""
import re

# Garmin category (English, as in the FIT exercise list) -> Indonesian
CAT_ID = {
    "Bench Press": "Bench Press", "Calf Raise": "Angkat Betis", "Cardio": "Kardio", "Carry": "Bawa Beban",
    "Chop": "Chop", "Core": "Core", "Crunch": "Crunch", "Curl": "Curl", "Deadlift": "Deadlift",
    "Flye": "Fly", "Hip Raise": "Angkat Pinggul", "Hip Stability": "Stabilitas Pinggul",
    "Hip Swing": "Ayun Pinggul", "Hyperextension": "Hiperekstensi", "Lateral Raise": "Angkat Samping",
    "Leg Curl": "Leg Curl", "Leg Raise": "Angkat Kaki", "Lunge": "Lunge", "Olympic Lift": "Angkat Olimpik",
    "Plank": "Plank", "Plyo": "Plyo", "Pull Up": "Pull Up", "Push Up": "Push Up", "Row": "Row",
    "Shoulder Press": "Press Bahu", "Shoulder Stability": "Stabilitas Bahu", "Shrug": "Shrug",
    "Sit Up": "Sit Up", "Squat": "Squat", "Total Body": "Seluruh Tubuh", "Move": "Gerak",
    "Pose": "Pose", "Triceps Extension": "Ekstensi Trisep", "Warm Up": "Pemanasan", "Run": "Lari",
    "Bike": "Sepeda", "Banded Exercises": "Latihan Band", "Battle Rope": "Battle Rope",
    "Elliptical": "Elliptical", "Floor Climb": "Naik Lantai", "Indoor Bike": "Sepeda Indoor",
    "Indoor Row": "Row Indoor", "Ladder": "Tangga", "Sandbag": "Sandbag", "Sled": "Sled",
    "Sledge Hammer": "Palu", "Stair Stepper": "Stair Stepper", "Suspension": "Suspensi", "Tire": "Ban",
    "Bike Outdoor": "Sepeda Luar", "Run Indoor": "Lari Indoor",
}

# animation cue (English) -> Indonesian
CUE_ID = {
    "Animation coming soon": "Animasi segera hadir",
    "Chest up, knees out": "Dada tegak, lutut keluar",
    "Stay square, brace": "Badan lurus, kencangkan",
    "Push the band up": "Dorong band ke atas",
    "Elbows open, chest up": "Siku buka, dada tegak",
    "Brace, sit between heels": "Kencangkan, duduk rendah",
    "Bar over mid-foot": "Bar di atas tengah kaki",
    "Short, fast drive": "Pendek, dorong cepat",
    "Heels up, knees forward": "Tumit naik, lutut maju",
    "Up on toes, knees travel": "Jinjit, lutut maju",
    "Stay tall on the toes": "Tegak di ujung kaki",
    "Elbows high, chest up": "Siku tinggi, dada tegak",
    "Elbows inside knees": "Siku di dalam lutut",
    "Hug the ball, sit deep": "Peluk bola, duduk dalam",
    "Push the bar to the sky": "Dorong bar ke atas",
    "Lock the arms out": "Kunci lengan lurus",
    "Lock the arm out": "Kunci lengan lurus",
    "Bar behind the legs": "Bar di belakang kaki",
    "Bar in the elbows": "Bar di lipatan siku",
    "Knees over the toes": "Lutut searah jari kaki",
    "Tall spine, knees open": "Punggung tegak, lutut buka",
    "Rise high, lower slowly": "Naik tinggi, turun pelan",
    "Elbows high and wide": "Siku tinggi dan lebar",
    "Sit back, tap, stand": "Duduk, sentuh, berdiri",
    "Chop down, reach high": "Tebas turun, raih atas",
    "Back flat, knees at 90": "Punggung rata, lutut 90",
    "Roll the ball down": "Gulirkan bola ke bawah",
    "Drop the back knee": "Turunkan lutut belakang",
    "Weight on the front leg": "Beban di kaki depan",
    "Heel down, leg long": "Tumit turun, kaki lurus",
    "Knee over the toes": "Lutut searah jari kaki",
    "Hips back, knee steady": "Pinggul mundur, lutut stabil",
    "Sit to the bench": "Duduk ke bangku",
    "Ankle on the knee": "Pergelangan di lutut",
    "Drive through the heel": "Dorong lewat tumit",
    "Land soft, sink back": "Mendarat lembut, turun",
    "Drive and press": "Dorong lalu tekan",
    "Squat, drive, throw": "Squat, dorong, lempar",
    "Pull, drop, catch": "Tarik, turun, tangkap",
    "Pull, drop under the bar": "Tarik, masuk ke bawah bar",
    "Pull, drop, punch up": "Tarik, turun, tinju atas",
    "Snap the hips": "Hentak pinggul",
    "Snap the hips, arms long": "Hentak pinggul, lengan lurus",
    "Push the platform away": "Dorong platform menjauh",
    "Step up, sink down": "Naik, lalu turun",
    "Legs long, hips back": "Kaki lurus, pinggul mundur",
    "Front knee over the ankle": "Lutut depan di atas tumit",
    "Push the floor away": "Dorong lantai menjauh",
    "Hips back, soft knees": "Pinggul mundur, lutut lentur",
    "Hold low, squeeze in": "Tahan rendah, rapatkan",
    "Switch legs in the air": "Ganti kaki di udara",
    "Handles by your sides": "Pegangan di samping badan",
    "Knees out, chest up": "Lutut keluar, dada tegak",
    "Short pull, lock out": "Tarik pendek, kunci",
    "Pull to the hip": "Tarik ke pinggul",
    "Bar to the lower chest": "Bar ke dada bawah",
    "Bar to the upper chest": "Bar ke dada atas",
    "Elbows at an angle, press": "Siku serong, dorong naik",
    "Short press, lock out": "Dorong pendek, kunci",
    "Hold the bar still": "Tahan bar diam",
    "Pause, pause, press": "Jeda, jeda, dorong",
    "Elbows touch, press up": "Siku sentuh, dorong naik",
    "Hips up, press up": "Pinggul naik, dorong",
    "Press straight ahead": "Dorong lurus ke depan",
    "Straight line, brace": "Badan lurus, perut kencang",
    "Chest to the floor": "Dada ke lantai",
    "Hips square, leg long": "Pinggul rata, kaki panjang",
    "Hips square, reach long": "Pinggul rata, raih jauh",
    "Hips still, tap": "Pinggul diam, sentuh",
    "Knee to the elbow": "Lutut ke siku",
    "Knee to the opposite elbow": "Lutut ke siku seberang",
    "Drive the knees fast": "Dorong lutut cepat",
    "Hips high, arms long": "Pinggul tinggi, lengan lurus",
    "Push hard, land soft": "Dorong kuat, mendarat lembut",
    "Head between the hands": "Kepala di antara tangan",
    "Swoop low, chest up": "Menukik rendah, dada naik",
    "Knees low, back flat": "Lutut rendah, punggung rata",
    "Walk the hands out": "Jalankan tangan ke depan",
    "Hips up, straight line": "Pinggul naik, badan lurus",
    "Squeeze the glutes": "Kencangkan bokong",
    "Rotate, reach high": "Putar, raih ke atas",
    "Ribs to the hips": "Rusuk ke arah pinggul",
    "Small lift, neck long": "Angkat sedikit, leher panjang",
    "Elbow to the opposite knee": "Siku ke lutut seberang",
    "Roll up, roll down": "Gulung naik, gulung turun",
    "Reach for the toes": "Raih ujung kaki",
    "Curl the hips up": "Gulung pinggul ke atas",
    "Low back stays down": "Punggung bawah tetap menempel",
    "Small fast kicks": "Tendangan kecil dan cepat",
    "Long legs, switch": "Kaki panjang, bergantian",
    "Hips still, draw circles": "Pinggul diam, gambar lingkaran",
    "Low back pressed down": "Punggung bawah menekan lantai",
    "Turn from the ribs": "Putar dari rusuk",
    "Push down, legs long": "Tekan ke bawah, kaki lurus",
    "Lift long, neck neutral": "Angkat memanjang, leher netral",
    "Ribs down, roll out": "Rusuk turun, gulirkan ke depan",
    "Curl down, hips still": "Gulung ke bawah, pinggul diam",
    "Reach long, hips level": "Raih jauh, pinggul rata",
    "Knees up, no swing": "Lutut naik, tanpa ayunan",
    "Toes to the bar": "Ujung kaki ke palang",
    "Move one vertebra at a time": "Gerakkan ruas demi ruas",
    "Chest to the bar": "Dada ke palang",
    "Elbows back, back flat": "Siku ke belakang, punggung rata",
    "Chest tall, squeeze the back": "Dada tegak, remas punggung",
    "Pull to the face, elbows high": "Tarik ke wajah, siku tinggi",
    "Body straight, chest to the bar": "Badan lurus, dada ke palang",
    "Elbows still, curl up": "Siku diam, angkat",
    "Ribs down, press straight up": "Rusuk turun, dorong lurus ke atas",
    "Dip, drive, press": "Tekuk, dorong, angkat",
    "Long arms, lift to eye level": "Lengan lurus, angkat ke depan",
    "Lead with the elbows": "Siku memimpin",
    "Elbows still, straighten": "Siku diam, luruskan",
    "Lower to 90, press up": "Turun ke 90, dorong naik",
    "Elbows down, chest up": "Siku turun, dada naik",
    "Long arms, sweep down": "Lengan lurus, sapu ke bawah",
    "Long arms, sweep over": "Lengan lurus, ayun ke atas",
}

# phase labels used only by workout animations -> Indonesian
PHASE_ID = {
    "JUMP": "LOMPAT", "PRESS": "TEKAN", "THROW": "LEMPAR", "CATCH": "TANGKAP", "STAND": "BERDIRI",
    "PUSH": "DORONG", "READY": "SIAP", "ROW": "TARIK", "TAP": "SENTUH", "WALK": "JALAN",
    "ROCK": "AYUN", "DIP": "TEKUK", "ROLL": "GULIR", "ROUND": "BULATKAN", "ARCH": "LENGKUNG",
}

# ------------------------------------------------------------ short names
# applied in order until the name fits the player title
ABBREV = [
    (r"\bWeighted\b", "W."), (r"\bDumbbells?\b", "DB"), (r"\bBarbell\b", "BB"), (r"\bKettlebell\b", "KB"),
    (r"\bMedicine Ball\b", "Med Ball"), (r"\bSwiss Ball\b", "Swiss"), (r"\bBody ?Weight\b", "BW"),
    (r"\bSingle Leg\b", "1-Leg"), (r"\bSingle Arm\b", "1-Arm"), (r"\bOne Legged\b", "1-Leg"),
    (r"\bAlternating\b", "Alt"), (r"\bWith\b", "w/"), (r"\bOverhead\b", "OH"), (r"\bRotational\b", "Rot."),
    (r"\bRotation\b", "Rot."), (r"\bLateral\b", "Lat."), (r"\bElevated\b", "Elev."), (r"\bPartial\b", "Part."),
    (r"\bStaggered\b", "Stag."), (r"\bResistance\b", "Res."), (r"\bExercises?\b", "Ex."),
    (r"\bAnd\b", "&"), (r"\bSquats\b", "Squat"), (r"\bPosition\b", "Pos."), (r"\bStraight\b", "Str."),
    (r"\bVariation\b", "Var."),
]


def short_name(name, fits):
    """Shortest readable form of a Garmin exercise name that fits; the
    original when it already fits. fits(s) -> bool measures the real font."""
    s = name
    if fits(s):
        return s
    for pat, rep in ABBREV:
        s = re.sub(pat, rep, s)
        s = re.sub(r"\s+", " ", s).strip()
        if fits(s):
            return s
    return s

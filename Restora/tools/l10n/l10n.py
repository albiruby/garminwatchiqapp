#!/usr/bin/env python3
"""RESTORA strings: English + Bahasa Indonesia.

One table for every on-watch text. Writes:
  resources/strings/strings.xml        UI strings (English)
  resources/strings/content.xml        exercise / session / phase text (English)
  resources-ind/strings/strings.xml    UI strings (Indonesian)
  resources-ind/strings/content.xml    content (Indonesian)
  source/Content/ContentText.mc        id -> string resource maps

UI code loads strings with Tr.s(Rez.Strings.X). Content (exercise and session
names, cues, descriptions, safety notes, animation phase labels) stays in the
Monkey C libraries as the English source; on a watch set to Bahasa Indonesia
Tr swaps in the resource text (ExerciseLibrary / SessionLibrary / Tr.phase).

Every Indonesian text is measured with the real bitmap fonts against the
space it is drawn in (same rules as the HUD width test), and the script fails
if a name or a cue would be cut.

Usage: python3 tools/l10n/l10n.py
"""
import math
import os
import re
import sys
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# ---------------------------------------------------------------- UI strings
# (id, English, Indonesian). $1$, $2$ are Lang.format arguments.
UI = [
    ("AppName", "RESTORA", "RESTORA"),
    # phone settings (Connect IQ app)
    ("SetHaptics", "Haptic feedback", "Getar"),
    ("SetCountdown", "Countdown (sec)", "Hitung mundur (detik)"),
    ("SetAutoAdvance", "Auto-advance exercises", "Lanjut latihan otomatis"),
    ("SetHrSnapshot", "HR & HRV (Garmin sensor)", "HR & HRV (sensor Garmin)"),
    ("SetMotion", "Motion", "Animasi"),
    ("SetReducedMotion", "Reduced motion", "Gerak minimal"),
    ("SetExerciseAnim", "Exercise animation", "Animasi latihan"),
    ("SetBreathingAnim", "Breathing animation", "Animasi napas"),
    ("SetMotionDetail", "Animation detail", "Detail animasi"),
    ("SetRecord", "Save to Garmin Connect", "Simpan ke Garmin Connect"),
    ("SetTones", "Sound cues", "Isyarat suara"),
    ("DetailStandard", "Standard", "Standar"),
    ("DetailLow", "Low", "Rendah"),
    # home
    ("HomeSub", "RECOVERY COMPANION", "TEMAN PEMULIHAN"),
    ("Continue", "Continue", "Lanjutkan"),
    ("ContinueSub", "$1$ · $2$ min", "$1$ · $2$ min"),
    ("History", "History", "Riwayat"),
    ("HistorySub", "Week and sessions", "Minggu dan sesi"),
    ("Settings", "Settings", "Pengaturan"),
    ("SettingsSub", "Haptics, countdown", "Getar, hitung mundur"),
    # modules
    ("Cat0", "Breathe", "Napas"),
    ("Cat1", "Mind", "Pikiran"),
    ("Cat2", "Circulate", "Sirkulasi"),
    ("Cat3", "Mobility", "Mobilitas"),
    ("Cat4", "Sleep", "Tidur"),
    ("Cat5", "Recover", "Pemulihan"),
    ("Cat6", "Warm Up", "Pemanasan"),
    ("Cat7", "Prehab", "Prehab"),
    ("Cat8", "Travel", "Perjalanan"),
    ("Cat9", "Running Drills", "Drill Lari"),
    ("Cat10", "Core", "Core"),
    ("Cat11", "Desk Break", "Jeda Meja"),
    ("Cat12", "Hip Opener", "Buka Pinggul"),
    ("Cat13", "Morning Wake-Up", "Bangun Pagi"),
    ("CatSub0", "Calm your breath", "Tenangkan napas"),
    ("CatSub1", "Meditate & focus", "Meditasi & fokus"),
    ("CatSub2", "Legs & circulation", "Kaki & sirkulasi"),
    ("CatSub3", "Stretch & move", "Peregangan & gerak"),
    ("CatSub4", "Wind down", "Bersiap tidur"),
    ("CatSub5", "Post-activity", "Setelah aktivitas"),
    ("CatSub6", "Before a run", "Sebelum lari"),
    ("CatSub7", "Strength for runners", "Kekuatan pelari"),
    ("CatSub8", "Long trips & sitting", "Perjalanan & duduk lama"),
    ("CatSub9", "Form & speed", "Teknik & kecepatan"),
    ("CatSub10", "Stable trunk", "Batang tubuh stabil"),
    ("CatSub11", "Neck, back & wrists", "Leher, punggung, pergelangan"),
    ("CatSub12", "Tight hips", "Pinggul kaku"),
    ("CatSub13", "Start the day", "Awali hari"),
    ("SessionsN", "$1$ SESSIONS", "$1$ SESI"),
    ("Sessions1", "1 SESSION", "1 SESI"),
    ("StepsMinN", "$1$ steps · $2$ min", "$1$ langkah · $2$ min"),
    ("StepsMin1", "1 step · $1$ min", "1 langkah · $1$ min"),
    # session detail
    ("MinStepsN", "$1$ min · $2$ steps", "$1$ min · $2$ langkah"),
    ("MinSteps1", "$1$ min · 1 step", "$1$ min · 1 langkah"),
    ("More", "+$1$ more", "+$1$ lagi"),
    ("Start", "Start", "Mulai"),
    # session HUD
    ("GetReady", "Get ready", "Bersiap"),
    ("Rest", "Rest", "Istirahat"),
    ("NextIn", "NEXT IN", "BERIKUTNYA"),
    ("StartsIn", "STARTS IN", "MULAI DALAM"),
    ("Paused", "PAUSED", "JEDA"),
    ("Inhale", "Inhale", "Tarik"),
    ("Hold", "Hold", "Tahan"),
    ("Exhale", "Exhale", "Hembus"),
    ("Left", "LEFT", "KIRI"),
    ("Right", "RIGHT", "KANAN"),
    ("LeftShort", "L", "KI"),
    ("RightShort", "R", "KA"),
    ("StartNext", "START: next exercise", "START: latihan berikut"),
    ("NextName", "Next: $1$", "Berikut: $1$"),
    ("Type0", "BREATHING", "NAPAS"),
    ("Type1", "HOLD", "TAHAN"),
    ("Type2", "REPEAT", "ULANGI"),
    ("Type3", "ALTERNATE", "BERGANTIAN"),
    ("Type4", "INTERVAL", "INTERVAL"),
    ("Type5", "REST", "ISTIRAHAT"),
    ("Type6", "TRANSITION", "TRANSISI"),
    # end prompt
    ("SessionRunning", "SESSION RUNNING", "SESI BERJALAN"),
    ("EndSession", "End session?", "Akhiri sesi?"),
    ("SavedIfOver", "Saved if over 10 seconds", "Disimpan jika lebih dari 10 detik"),
    ("End", "End", "Akhiri"),
    ("BackKeepGoing", "BACK · KEEP GOING", "BACK · LANJUTKAN"),
    # summary
    ("SessionComplete", "Session complete", "Sesi selesai"),
    ("SessionEnded", "Session ended", "Sesi diakhiri"),
    ("SavedConnect", "Saved to Garmin Connect", "Tersimpan di Connect"),
    ("RestoraCalc", "RESTORA calc", "hitungan RESTORA"),
    ("NotSaved", "not saved", "tidak disimpan"),
    ("Duration", "Duration", "Durasi"),
    ("BreathCycles", "Breathing cycles", "Siklus napas"),
    ("LegElevation", "Leg elevation", "Elevasi kaki"),
    ("Exercises", "Exercises", "Latihan"),
    ("HrvGarmin", "HRV · Garmin RR", "HRV · Garmin RR"),
    ("HrChange", "HR change · Garmin", "Perubahan HR · Garmin"),
    ("Completed", "Completed", "Selesai"),
    ("Done", "Done", "Selesai"),
    # history
    ("ThisWeek", "This week", "Minggu ini"),
    ("TotalsStreak", "Totals and streak", "Total dan hari beruntun"),
    ("NoSessions", "No sessions yet", "Belum ada sesi"),
    ("StartFromModule", "Start one from a module", "Mulai dari salah satu modul"),
    ("Ended", "Ended", "Diakhiri"),
    ("Session", "Session", "Sesi"),
    ("CompletedCaps", "COMPLETED", "SELESAI"),
    ("EndedEarly", "ENDED EARLY", "DIAKHIRI LEBIH AWAL"),
    ("ExercisesSkip", "$1$/$2$  skip $3$", "$1$/$2$  lewati $3$"),
    ("HrBeforeAfter", "HR before → after", "HR sebelum → sesudah"),
    ("AvgHr", "Avg HR", "HR rata-rata"),
    ("SourceLine", "HR · GARMIN   HRV · RESTORA CALC", "HR GARMIN · HRV DARI RESTORA"),
    ("SessionsCaps", "SESSIONS", "SESI"),
    ("MinutesCaps", "MINUTES", "MENIT"),
    ("ModulesCaps", "MODULES", "MODUL"),
    ("StreakCaps", "DAY STREAK", "HARI BERUNTUN"),
    ("PctCompleted", "$1$% completed", "$1$% selesai"),
    ("RestoraCalcCaps", "RESTORA CALC", "HITUNGAN RESTORA"),
    ("Circulation", "Circulation", "Sirkulasi"),
    ("WindDown", "Wind-down", "Relaksasi malam"),
    ("AvgSession", "Avg session", "Rata-rata sesi"),
    ("PreHr", "Pre-session HR (14 d)", "HR pra-sesi (14 hr)"),
    ("Top", "Top: $1$", "Teratas: $1$"),
    # on-watch settings
    ("Haptics", "Haptics", "Getar"),
    ("HapticsSub", "Vibration cues", "Isyarat getar"),
    ("Countdown", "Countdown", "Hitung mundur"),
    ("CountdownSub", "Before start", "Sebelum mulai"),
    ("RestSub", "Between exercises", "Antar latihan"),
    ("AutoNext", "Auto next", "Lanjut otomatis"),
    ("AutoNextSub", "Advance exercises", "Pindah latihan sendiri"),
    ("HrHrv", "HR & HRV", "HR & HRV"),
    ("HrHrvSub", "Garmin sensor: $1$", "Sensor Garmin: $1$"),
    ("SensorNone", "None", "Tidak ada"),
    ("Connect", "Garmin Connect", "Garmin Connect"),
    ("ConnectSub", "Save as activity", "Simpan sebagai aktivitas"),
    ("Tones", "Sound cues", "Isyarat suara"),
    ("TonesSub", "Tones with vibration", "Nada bersama getar"),
    ("Motion", "Motion", "Animasi"),
    ("MotionSub", "Animations on/off", "Animasi nyala/mati"),
    ("Reduced", "Reduced motion", "Gerak minimal"),
    ("ReducedSub", "Key poses only", "Pose utama saja"),
    ("FigureGuide", "Figure guide", "Panduan figur"),
    ("FigureGuideSub", "Animated exercise figure", "Figur latihan beranimasi"),
    ("BreathPulse", "Breath pulse", "Denyut napas"),
    ("BreathPulseSub", "Pulse with each breath", "Berdenyut tiap napas"),
    ("Xray", "X-ray figure", "Figur X-ray"),
    ("XraySub", "Off: natural figure", "Mati: figur natural"),
    ("MotionDetail", "Motion detail", "Detail animasi"),
    ("MotionDetailSub", "Low saves battery", "Rendah hemat baterai"),
    ("CustomIn", "Custom: inhale", "Kustom: tarik"),
    ("CustomHold", "Custom: hold", "Kustom: tahan"),
    ("CustomOut", "Custom: exhale", "Kustom: hembus"),
    ("CustomPause", "Custom: pause", "Kustom: jeda"),
    ("CustomLen", "Custom: length", "Kustom: durasi"),
    ("CustomBreathingSub", "Custom breathing", "Napas kustom"),
    ("AfterInhale", "After inhale", "Setelah tarik"),
    ("AfterExhale", "After exhale", "Setelah hembus"),
    ("SessionMinutes", "Session minutes", "Menit per sesi"),
    ("About", "About & safety", "Tentang & keamanan"),
    ("AboutSub", "Intro and health note", "Intro dan catatan kesehatan"),
    ("On", "On", "Nyala"),
    ("Off", "Off", "Mati"),
    ("Low", "Low", "Rendah"),
    ("Std", "Std", "Std"),
    # custom breathing
    ("CustomBreathing", "Custom Breathing", "Napas Kustom"),
    ("CustomCue", "Your own rhythm", "Ritme sendiri"),
    ("CustomSession", "Custom $1$", "Kustom $1$"),
    ("CustomDesc", "Your pattern (edit in Settings)", "Pola Anda (ubah di Pengaturan)"),
    # first launch
    ("WelcomeCaps", "WELCOME", "SELAMAT DATANG"),
    ("WelcomeBody", "Guided breathing, mobility and recovery sessions for runners. "
                    "Every step is timed and shown on the watch.",
     "Sesi napas, mobilitas dan pemulihan terpandu untuk pelari. "
     "Setiap langkah diberi waktu dan tampil di jam."),
    ("Next", "Next", "Lanjut"),
    ("HealthCaps", "BEFORE YOU START", "SEBELUM MULAI"),
    ("HealthTitle", "Health note", "Catatan kesehatan"),
    ("HealthBody", "RESTORA is not medical advice. Stop if you feel pain, dizziness or "
                   "shortness of breath. Ask a doctor first if you have a heart, "
                   "circulation or eye condition, or are pregnant.",
     "RESTORA bukan saran medis. Berhenti jika terasa nyeri, pusing atau sesak "
     "napas. Tanya dokter dulu jika punya masalah jantung, sirkulasi atau mata, "
     "atau sedang hamil."),
    ("Understand", "I understand", "Saya paham"),
]

# ------------------------------------------------------------ content: ind
# exercise id -> (name, cue). English comes from ExerciseLibrary.mc.
EX_ID = {
    "box": ("Napas Kotak", "Ikuti lingkaran"),
    "b478": ("Napas 4-7-8", "Hembus pelan lewat mulut"),
    "equal": ("Napas Seimbang", "Tarik dan hembus sama"),
    "extexh": ("Hembus Panjang", "Hembus lebih lama"),
    "resonance": ("Napas Resonansi", "Ritme pelan dan halus"),
    "diaphragm": ("Napas Perut", "Tangan di perut, napas dalam"),
    "slowbreath": ("Napas Pelan", "Bernapas pelan dan lembut"),
    "mindful": ("Napas Sadar", "Fokus pada napas"),
    "bodyscan": ("Pindai Tubuh", "Perhatian: kaki ke kepala"),
    "present": ("Saat Ini", "Dengar suara, lalu tubuh"),
    "unwind": ("Tenangkan Pikiran", "Biarkan pikiran lewat"),
    "tension": ("Sadari Tegang", "Sadari tegang, lemaskan"),
    "gratitude": ("Jeda Syukur", "Ingat tiga hal baik"),
    "quiet": ("Duduk Tenang", "Duduk nyaman, istirahat"),
    "supine_elev": ("Kaki Diangkat", "Kaki di bantal, rileks"),
    "toe_curls": ("Tekuk Jari Kaki", "Tekuk, lalu buka jari"),
    "legs_wall": ("Kaki ke Dinding", "Pinggul dekat dinding"),
    "legs_chair": ("Kaki di Kursi", "Betis bersandar di kursi"),
    "ankle_pumps": ("Pompa Ankle", "Jinjitkan lalu tarik kaki"),
    "ankle_circles": ("Putar Ankle", "Putar ankle perlahan"),
    "heel_raises": ("Angkat Tumit", "Jinjit, turun perlahan"),
    "seated_march": ("Marching Duduk", "Angkat lutut bergantian"),
    "knee_bends": ("Tekuk Lutut", "Geser tumit maju mundur"),
    "calf_stretch": ("Regang Betis", "Tumit turun, condong pelan"),
    "hip_mobility": ("Mobilitas Pinggul", "Posisi angka 4, perlahan"),
    "cat_cow": ("Cat-Cow", "Bungkuk, lalu lengkungkan"),
    "childs_pose": ("Child's Pose", "Pinggul mundur, lengan lurus"),
    "thoracic_rot": ("Rotasi Punggung", "Buka dada ke samping"),
    "neck_side": ("Regang Leher", "Telinga ke bahu, lembut"),
    "hamstring": ("Regang Hamstring", "Tekuk pinggul, punggung lurus"),
    "quad_stretch": ("Regang Paha Depan", "Tumit ke bokong, lutut rapat"),
    "hip_flexor": ("Regang Hip Flexor", "Panggul masuk, geser maju"),
    "knee_chest": ("Lutut ke Dada", "Peluk lutut, punggung rileks"),
    "walk_cool": ("Jalan Pendinginan", "Langkah santai, lengan lemas"),
    "shoulder_mob": ("Mobilitas Bahu", "Putar pelan, gerak ringan"),
    "ankle_mob": ("Mobilitas Ankle", "Lutut ke depan, tumit turun"),
    "hip_9090": ("Pinggul 90/90", "Lutut kanan-kiri, pelan"),
    "worlds_greatest": ("World's Greatest", "Lunge, tangan turun, raih"),
    "hip_circles": ("Putar Pinggul", "Putar pelan, lutut lemas"),
    "knee_raise": ("Angkat Lutut", "Angkat lutut, badan tegak"),
    "cross_body": ("Regang Lengan", "Lengan menyilang, tahan"),
    "chest_opener": ("Buka Dada", "Buka lengan, angkat dada"),
    "thoracic_ext": ("Ekstensi Punggung", "Condong ke belakang kursi"),
    "open_book": ("Open Book", "Lengan atas buka ke belakang"),
    "reclined_butterfly": ("Kupu-kupu Rebah", "Telapak bertemu, lutut buka"),
    "supine_twist": ("Puntir Berbaring", "Lutut ke satu sisi"),
    "supported_rest": ("Istirahat Topang", "Bantal di bawah betis"),
    "shoulder_rolls": ("Putar Bahu", "Putar bahu ke belakang"),
    "leg_swings": ("Ayun Kaki", "Ayun lurus, pegang dinding"),
    "leg_swings_side": ("Ayun Kaki Samping", "Ayun keluar dan menyilang"),
    "high_knees": ("High Knees", "Langkah cepat, lengan aktif"),
    "butt_kicks": ("Butt Kicks", "Lompat ringan, tumit cepat"),
    "reverse_lunge": ("Lunge Mundur", "Lutut depan di atas ankle"),
    "ankle_bounce": ("Pantul Ankle", "Kecil, cepat dan ringan"),
    "glute_bridge": ("Glute Bridge", "Kencangkan bokong"),
    "bird_dog": ("Bird Dog", "Punggung rata, raih jauh"),
    "slow_calf_raise": ("Jinjit Pelan", "Naik 1, turun 3"),
    "single_leg_balance": ("Seimbang 1 Kaki", "Lutut lemas, lihat depan"),
    "wall_sit": ("Wall Sit", "Lutut di atas ankle"),
    "seated_heel_toe": ("Tumit-Jari Duduk", "Ayun tumit, lalu jari"),
    "seated_knee_hug": ("Peluk Lutut Duduk", "Duduk tegak, peluk lutut"),
    "relax": ("Relaksasi", "Berbaring diam, lemaskan"),
    "transition": ("Transisi Pelan", "Keluar posisi perlahan"),
    "a_skip": ("A-Skip", "Lutut naik, lompat cepat"),
    "b_skip": ("B-Skip", "Lutut naik, luruskan, tarik"),
    "straight_leg_bounds": ("Lompat Kaki Lurus", "Kaki lurus, pijak ringan"),
    "quick_feet": ("Kaki Cepat", "Langkah kecil cepat, jinjit"),
    "strides": ("Strides", "Rileks, cepat, tegak"),
    "plank": ("Plank", "Tubuh satu garis lurus"),
    "dead_bug": ("Dead Bug", "Punggung bawah tetap rapat"),
    "hollow_hold": ("Hollow Hold", "Punggung bawah menempel"),
    "reverse_crunch": ("Crunch Terbalik", "Angkat pinggul, turun pelan"),
    "side_plank": ("Side Plank", "Pinggul tinggi, tubuh lurus"),
    "chin_tuck": ("Tarik Dagu", "Dagu mundur, mata lurus"),
    "back_extension": ("Lenting Berdiri", "Pinggul maju, dada naik"),
    "wrist_stretch": ("Regang Tangan", "Jari ke belakang, lengan lurus"),
    "pigeon": ("Pigeon Stretch", "Pinggul lurus, condong maju"),
    "frog": ("Frog Stretch", "Lutut lebar, pinggul mundur"),
}

# session id -> (name, description)
SES_ID = {
    "box_5": ("Napas Kotak", "Napas terstruktur 4-4-4-4"),
    "b478_4": ("4-7-8", "Ritme 4-7-8 menenangkan"),
    "extexh_5": ("Hembus Panjang", "Ritme 4-6 menurunkan tempo"),
    "resonance_10": ("Resonansi", "Napas pelan 5-5"),
    "gratitude_5": ("Syukur", "Tenang, lalu tiga hal baik"),
    "unwind_8": ("Tenangkan Pikiran", "Lepaskan beban hari ini"),
    "mindful_5": ("Napas Sadar", "Sadari napas"),
    "bodyscan_10": ("Pindai Tubuh", "Perhatian dari kaki ke kepala"),
    "focus_3": ("Fokus Ulang", "Reset singkat ke saat ini"),
    "leg_reset_5": ("Reset Kaki", "Gerak ankle dan elevasi"),
    "leg_relief_10": ("Lega Kaki", "Napas, ankle, kaki ke dinding"),
    "desk_break_5": ("Jeda Kerja", "Gerak duduk saat lama duduk"),
    "circulation_8": ("Dorong Sirkulasi", "Kaki, ankle, elevasi"),
    "joint_mobility_6": ("Mobilitas Sendi", "Ankle, pinggul, bahu"),
    "full_mobility_10": ("Mobilitas Seluruh Tubuh", "Pinggul, tulang belakang, bahu"),
    "upper_body_6": ("Lepas Tubuh Atas", "Bahu, dada, punggung atas"),
    "lower_body_8": ("Mobilitas Tubuh Bawah", "Betis, pinggul dan punggung"),
    "spine_6": ("Mobilitas Punggung", "Gerak tulang belakang lembut"),
    "neck_shoulder_5": ("Leher & Bahu", "Lepas tegang tubuh atas"),
    "bedtime_breath_6": ("Napas Sebelum Tidur", "Napas pelan untuk tidur"),
    "sleep_relax_10": ("Relaksasi Tidur", "Pindai tubuh, lalu diam"),
    "night_mobility_8": ("Mobilitas Malam", "Peregangan ringan sebelum tidur"),
    "legs_rest_10": ("Istirahat Kaki Naik", "Kaki naik, napas pelan"),
    "deep_rest_10": ("Istirahat Dalam", "Buka pinggul, puntir, rileks"),
    "wind_down_5": ("Relaksasi 5 Menit", "Napas tenang sebelum tidur"),
    "evening_restore_20": ("Pemulihan Malam", "Rutinitas malam lengkap"),
    "lower_reset_10": ("Reset Tubuh Bawah", "Betis, paha, hamstring, pinggul"),
    "easy_day_12": ("Pemulihan Hari Ringan", "Gerak lembut dan istirahat"),
    "long_run_20": ("Pemulihan Long Run", "Pendinginan, regang, kaki naik"),
    "full_recovery_15": ("Pemulihan Seluruh Tubuh", "Pendinginan kepala sampai kaki"),
    "post_run_15": ("Turun Tempo Usai Lari", "Pendinginan, regang, elevasi"),
    "cooldown_5": ("Pendinginan Latihan", "Pendinginan singkat bertahap"),
    "warmup_5": ("Pemanasan Cepat", "Naikkan nadi sebelum lari santai"),
    "warmup_mobile_6": ("Pemanasan Mobilitas", "Buka pinggul dan ankle dulu"),
    "prerun_8": ("Pemanasan Pra-Lari", "Rutinitas dinamis sebelum lari"),
    "prehab_feet_7": ("Kekuatan Kaki & Ankle", "Betis, ankle dan keseimbangan"),
    "prehab_hips_8": ("Kekuatan Pinggul", "Bridge, bird dog, keseimbangan"),
    "prehab_runner_12": ("Prehab Pelari", "Kekuatan ringan, 2-3 kali seminggu"),
    "travel_seat_5": ("Reset di Kursi", "Kaki dan leher di kursi Anda"),
    "travel_after_8": ("Setelah Perjalanan", "Lemaskan badan usai lama duduk"),
    "travel_long_10": ("Rutinitas Perjalanan Jauh", "Tiap satu-dua jam di kursi"),
    "drills_5": ("Drill Pembuka", "Drill teknik usai jogging ringan"),
    "drills_speed_6": ("Persiapan Cepat", "Kaki cepat sebelum lari kencang"),
    "drills_form_8": ("Drill Teknik Lari", "Skip, bound dan strides"),
    "core_quick_3": ("Core Kilat", "Cek core tiga menit"),
    "core_5": ("Core Pelari", "Batang tubuh stabil, teknik lebih baik"),
    "core_runner_8": ("Kekuatan Core", "Plank, dead bug, bird dog"),
    "desk_reset_3": ("Reset Meja", "Leher, bahu dan pergelangan"),
    "desk_standup_5": ("Jeda Berdiri", "Buka pinggul dan dada"),
    "desk_full_6": ("Lepas Penat Keyboard", "Atasi jam-jam di depan keyboard"),
    "hips_open_6": ("Buka Pinggul", "90/90, pigeon dan frog"),
    "hips_post_run_8": ("Pinggul Usai Lari", "Lepas pinggul kaku usai lari"),
    "hips_deep_10": ("Pinggul Dalam", "Tahan lama untuk pinggul kaku"),
    "morning_3": ("Bangun Kilat", "Napas, gerak, mulai hari"),
    "morning_flow_6": ("Alur Pagi", "Bangun lembut seluruh tubuh"),
    "morning_runner_8": ("Pagi Sebelum Lari", "Lemaskan badan sebelum lari pagi"),
}

# SessionLibrary safety constant -> Indonesian
SAFETY_ID = {
    "SAFETY_GENERAL": "Berhenti jika terasa nyeri, pusing atau sesak napas.",
    "SAFETY_ELEVATION": "Lewati jika ada masalah jantung, ginjal atau glaukoma. Bukan terapi.",
    "SAFETY_BREATH": "Bernapas dengan nyaman. Berhenti jika kepala terasa ringan.",
    "SAFETY_WARMUP": "Mulai ringan, pegang dinding bila perlu. Berhenti jika ada yang sakit.",
    "SAFETY_STRENGTH": "Pelan dan terkontrol. Lewati gerakan yang membuat sendi sakit.",
    "SAFETY_TRAVEL": "Sering bergerak di perjalanan jauh. Tanya dokter soal risiko trombosis.",
    "SAFETY_DRILLS": "Lakukan usai jogging ringan. Berhenti jika ada yang sakit.",
    "SAFETY_CORE": "Tetap bernapas. Berhenti jika punggung terasa sakit.",
    "SAFETY_HIP": "Masuk perlahan. Lewati pose yang membebani lutut.",
}

# animation phase label -> Indonesian (labels are drawn in capitals)
PHASE_ID = {
    "BACK": "KEMBALI", "BALANCE": "SEIMBANG", "BOUNCE": "PANTUL", "CAT": "CAT", "CENTRE": "TENGAH",
    "CIRCLE": "PUTAR", "CLOSE": "TUTUP", "COW": "COW", "CROSS": "SILANG", "CURL": "TEKUK",
    "DOWN": "TURUN", "DRAW IN": "TARIK", "DRIVE": "DORONG", "EXTEND": "LURUSKAN", "FLEX": "TEKUK",
    "HAND DOWN": "TANGAN TURUN", "HEEL UP": "TUMIT NAIK", "HEELS UP": "TUMIT NAIK", "HINGE": "TEKUK",
    "HOLD": "TAHAN", "HOP": "LOMPAT", "KICK": "TENDANG", "KNEE UP": "LUTUT NAIK", "LAND": "MENDARAT",
    "LEGS UP": "KAKI NAIK", "LIFT": "ANGKAT", "LOWER": "TURUNKAN", "LOWER SLOWLY": "TURUN PELAN",
    "OPEN": "BUKA", "PAUSE": "JEDA", "POINT": "JINJIT", "PUSH UP": "DORONG", "REACH": "RAIH",
    "REACH UP": "RAIH ATAS", "RELAX": "RILEKS", "REST": "ISTIRAHAT", "RETURN": "KEMBALI",
    "RISE": "NAIK", "ROLL UP": "GULUNG NAIK", "ROTATE": "PUTAR", "SET UP": "SIAP", "SHIFT": "GESER",
    "SINK BACK": "MUNDUR", "SIT": "DUDUK", "SIT UP": "DUDUK TEGAK", "SLIDE DOWN": "TURUN",
    "SLIDE IN": "GESER MASUK", "SLIDE OUT": "GESER KELUAR", "SPREAD": "BUKA", "SQUEEZE": "KENCANGKAN",
    "STEP": "LANGKAH", "STEP BACK": "MUNDUR", "STEP IN": "MAJU", "SWING": "AYUN", "THREAD": "SELIP",
    "TILT": "MIRING", "TOES UP": "JARI NAIK", "TWIST": "PUNTIR", "UP": "NAIK",
    "SKIP": "SKIP", "PAW BACK": "TARIK", "BOUND": "LOMPAT", "QUICK": "CEPAT", "STRIDE": "LANGKAH",
    "CURL UP": "ANGKAT", "TUCK": "TARIK", "RELEASE": "LEPAS", "LEAN BACK": "CONDONG", "PULL": "TARIK",
    "FOLD": "LIPAT", "SINK": "TURUN", "ROCK BACK": "MUNDUR", "FORWARD": "MAJU",
}


# ------------------------------------------------------------------ reading
def read(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        return f.read()


def exercises_en():
    src = read("source/Content/ExerciseLibrary.mc")
    return {i: (n, c) for i, n, c in re.findall(r'"(\w+)" => \["([^"]+)", \w, Models\.\w+, "([^"]+)"', src)}


def sessions_en():
    src = read("source/Content/SessionLibrary.mc")
    out = {}
    for m in re.finditer(r'"(\w+)" => \["([^"]+)", (\w\w), \[((?:\["\w+", \d+\],?\s*)+)\],\s*"([^"]+)",\s*(SAFETY_\w+)\]', src):
        out[m.group(1)] = (m.group(2), m.group(5), m.group(6))
    return out


def safety_en():
    src = read("source/Content/SessionLibrary.mc")
    return dict(re.findall(r'const (SAFETY_\w+) = "([^"]+)";', src))


def phases_en():
    src = read("source/Motion/Exercise/ExercisePoseData.mc")
    labels = set(re.findall(r'"([A-Z][A-Z &/-]*)"\]', src))
    labels |= set(re.findall(r':holdLabel => "([^"]+)"', src))
    return sorted(labels)


# ------------------------------------------------------------- measuring
def adv(fnt):
    t = read("resources/fonts/" + fnt)
    return {int(a): int(b) for a, b in re.findall(r'char id=(\d+).*?xadvance=(\d+)', t)}


FONT = {k: adv("rc_%s.fnt" % k) for k in ("title", "body", "small", "label")}
LH = {"title": 34, "body": 28, "small": 25, "label": 23}


def width(font, s):
    return sum(FONT[font].get(ord(c), 0) for c in s)


def missing_glyphs(s):
    return sorted({c for c in s if ord(c) not in FONT["small"]})


def half(y, r):
    d = y - 195
    return int(math.sqrt(r * r - d * d)) if r * r > d * d else 0


def line_w(top, h, r):
    return 2 * min(half(top, r), half(top + h, r))


def wrap(font, s, max_w, max_lines):
    """Theme.wrap: returns (lines, cut) where cut means the text was truncated."""
    lines, rest = [], s
    while rest and len(lines) < max_lines:
        if len(lines) == max_lines - 1 or width(font, rest) <= max_w:
            lines.append(rest)
            return lines, width(font, rest) > max_w
        best = -1
        cut = len(rest)
        while cut > 0:
            sp = rest.rfind(" ", 0, cut)
            if sp <= 0:
                break
            if width(font, rest[:sp]) <= max_w:
                best = sp
                break
            cut = sp
        if best <= 0:
            lines.append(rest)
            return lines, True
        lines.append(rest[:best])
        rest = rest[best + 1:]
    return lines, False


def check(ex_en, ses_en):
    problems = []
    hud = line_w(54, LH["title"], 160) - 8           # HUD title (falls back to body)
    cue = line_w(286, LH["small"], 160) - 8          # HUD state line
    det = line_w(84, LH["title"], 170) - 8           # session detail title
    for i, (n, c) in EX_ID.items():
        if width("body", n) > hud:
            problems.append("exercise name cut on HUD: %s (%d > %d)" % (n, width("body", n), hud))
        if width("small", c) > cue:
            problems.append("cue cut on HUD: %s (%d > %d)" % (c, width("small", c), cue))
        if width("small", "Berikut: " + n) > cue:
            problems.append("'Berikut: %s' cut on HUD" % n)
    for i, (n, d) in SES_ID.items():
        if width("body", n) > det:
            problems.append("session name cut on detail: %s" % n)
    for i, (en, id_) in [(u[0], (u[1], u[2])) for u in UI]:
        bad = missing_glyphs(id_)
        if bad:
            problems.append("missing glyphs %s in %s" % (bad, i))
    for k in PHASE_ID.values():
        if width("label", k + " · 12 · KA") > line_w(236, LH["label"], 160) - 8:
            problems.append("phase label too wide: %s" % k)
    note = line_w(266, 40, 170) - 8
    for k, v in SAFETY_ID.items():
        if wrap("label", v, note, 2)[1]:
            problems.append("safety note cut: %s" % k)
    # first-launch pages: body text in small font, 5 lines from y 120
    body_w = min(line_w(120 + 25 * i, 25, 170) for i in range(5)) - 8
    for k in ("WelcomeBody", "HealthBody"):
        for en_or_id in [u for u in UI if u[0] == k][0][1:]:
            if wrap("small", en_or_id, body_w, 5)[1]:
                problems.append("first-launch text cut: %s" % k)
    ui = {k: (en, ind) for k, en, ind in UI}

    def need(key, font, maxw, where, lang=(1, 2)):
        for n in lang:
            t = ui[key][n - 1]
            if "$" in t:
                t = re.sub(r"\$\d\$", "00", t)
            if width(font, t) > maxw:
                problems.append("%s cut (%s): %s (%d > %d)" % (where, ("en", "id")[n - 1], t, width(font, t), maxw))

    # action pills: 120 wide, title font
    for k in ("Start", "Done", "Next", "Understand"):
        need(k, "title", 112, "pill")
    # menu rows (focused name uses the title font)
    chevron_right = 324 - 12
    value_w = max(width("body", v) for v in ("Nyala", "Mati", "Rendah", "On", "Off", "Low", "15 min", "10 s"))
    setting_rows = [("Haptics", "HapticsSub"), ("Tones", "TonesSub"), ("Countdown", "CountdownSub"),
                    ("Rest", "RestSub"), ("AutoNext", "AutoNextSub"), ("Connect", "ConnectSub"),
                    ("HrHrv", "HrHrvSub"), ("Motion", "MotionSub"), ("Reduced", "ReducedSub"),
                    ("FigureGuide", "FigureGuideSub"), ("BreathPulse", "BreathPulseSub"), ("Xray", "XraySub"),
                    ("MotionDetail", "MotionDetailSub"), ("CustomIn", "CustomBreathingSub"),
                    ("CustomHold", "AfterInhale"), ("CustomPause", "AfterExhale"), ("CustomLen", "SessionMinutes")]
    room = 324 - value_w - 8 - 84
    for n, sub in setting_rows:
        need(n, "title", room, "settings row")
        need(sub, "small", room, "settings row")
    need("About", "title", chevron_right - 84, "settings row")
    need("AboutSub", "small", chevron_right - 84, "settings row")
    for k in ("Continue", "History", "Settings", "HistorySub", "SettingsSub", "ThisWeek", "TotalsStreak",
              "NoSessions", "StartFromModule") + tuple("Cat%d" % i for i in range(9)) + tuple("CatSub%d" % i for i in range(9)):
        need(k, "small" if "Sub" in k or k in ("TotalsStreak", "StartFromModule") else "title", chevron_right - 116, "menu row")
    for i, (n, d) in SES_ID.items():
        if width("title", n) > chevron_right - 84:
            problems.append("session name cut in module list: %s" % n)
    # summary subtitle: "<session> · <saved state>"
    sub_w = line_w(134, 25, 170) - 8
    for k in ("SavedConnect", "RestoraCalc", "NotSaved"):
        for names, n in ((list(SES_ID.values()), 2), ([(v[0],) for v in ses_en.values()], 1)):
            for nm in names:
                t = nm[0] + " · " + ui[k][n - 1]
                if width("small", t) > sub_w:
                    problems.append("summary subtitle cut: " + t)
    # session end prompt and summary
    need("SavedIfOver", "small", line_w(158, 25, 170) - 8, "end prompt")
    need("EndSession", "title", line_w(120, 34, 170) - 8, "end prompt")
    need("SourceLine", "label", line_w(296, 23, 170) - 8, "history footer")
    need("StartNext", "small", line_w(286, 25, 160) - 8, "HUD")

    # every id in the libraries must have been parsed
    for rel, found in (("source/Content/SessionLibrary.mc", ses_en), ("source/Content/ExerciseLibrary.mc", ex_en)):
        ids = set(re.findall(r'^\s*"([a-z0-9_]+)" => \["', read(rel), re.M))
        for i in sorted(ids - set(found)):
            problems.append("could not read %s from %s" % (i, rel))

    missing = [i for i in ex_en if i not in EX_ID] + [i for i in ses_en if i not in SES_ID]
    missing += [p for p in phases_en() if p not in PHASE_ID]
    for m in missing:
        problems.append("no Indonesian text for " + m)
    return problems


# ---------------------------------------------------------------- writing
def rid(prefix, key):
    return prefix + re.sub(r'[^A-Za-z0-9]', '_', key)


def xml(entries):
    lines = ["<strings>"]
    for k, v in entries:
        lines.append('    <string id="%s">%s</string>' % (k, escape(v)))
    lines.append("</strings>")
    return "\n".join(lines) + "\n"


def write(rel, text):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def main():
    ex_en, ses_en, saf_en = exercises_en(), sessions_en(), safety_en()
    problems = check(ex_en, ses_en)

    write("resources/strings/strings.xml", xml([(k, en) for k, en, _ in UI]))
    write("resources-ind/strings/strings.xml", xml([(k, ind) for k, _, ind in UI]))

    en, ind = [], []
    for i in sorted(ex_en):
        en += [(rid("XN_", i), ex_en[i][0]), (rid("XC_", i), ex_en[i][1])]
        ind += [(rid("XN_", i), EX_ID[i][0]), (rid("XC_", i), EX_ID[i][1])]
    for i in sorted(ses_en):
        en += [(rid("SN_", i), ses_en[i][0]), (rid("SD_", i), ses_en[i][1])]
        ind += [(rid("SN_", i), SES_ID[i][0]), (rid("SD_", i), SES_ID[i][1])]
    for k in sorted(saf_en):
        en.append((rid("SF_", k), saf_en[k]))
        ind.append((rid("SF_", k), SAFETY_ID[k]))
    for p in phases_en():
        en.append((rid("PL_", p), p))
        ind.append((rid("PL_", p), PHASE_ID[p]))
    write("resources/strings/content.xml", xml(en))
    write("resources-ind/strings/content.xml", xml(ind))

    mc = ["// Generated by tools/l10n/l10n.py - do not edit by hand.",
          "import Toybox.Lang;", "",
          "//! Content id -> string resources, used by Tr on a watch set to a",
          "//! language other than English. English source text stays in",
          "//! ExerciseLibrary / SessionLibrary / ExercisePoseData.",
          "module ContentText {", "",
          "    //! exercise id -> [name, cue]",
          "    function exercises() as Dictionary {",
          "        return {"]
    mc += ['            "%s" => [Rez.Strings.%s, Rez.Strings.%s],' % (i, rid("XN_", i), rid("XC_", i)) for i in sorted(ex_en)]
    mc[-1] = mc[-1].rstrip(",")
    mc += ["        };", "    }", "",
           "    //! session id -> [name, description]",
           "    function sessions() as Dictionary {", "        return {"]
    mc += ['            "%s" => [Rez.Strings.%s, Rez.Strings.%s],' % (i, rid("SN_", i), rid("SD_", i)) for i in sorted(ses_en)]
    mc[-1] = mc[-1].rstrip(",")
    mc += ["        };", "    }", "",
           "    //! English safety note -> resource",
           "    function safety() as Dictionary {", "        return {"]
    mc += ['            "%s" => Rez.Strings.%s,' % (saf_en[k], rid("SF_", k)) for k in sorted(saf_en)]
    mc[-1] = mc[-1].rstrip(",")
    mc += ["        };", "    }", "",
           "    //! English animation phase label -> resource",
           "    function phases() as Dictionary {", "        return {"]
    mc += ['            "%s" => Rez.Strings.%s,' % (p, rid("PL_", p)) for p in phases_en()]
    mc[-1] = mc[-1].rstrip(",")
    mc += ["        };", "    }", "}", ""]
    write("source/Content/ContentText.mc", "\n".join(mc))

    print("UI strings: %d, content strings: %d" % (len(UI), len(en)))
    if problems:
        print("\n".join("PROBLEM: " + p for p in problems))
        sys.exit(1)
    print("all Indonesian text fits")


if __name__ == "__main__":
    main()

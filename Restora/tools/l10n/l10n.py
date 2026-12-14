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
import json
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
    ("GroupSub", "$1$ sessions", "$1$ sesi"),
    ("Grp0", "Calm & De-stress", "Tenang & Lepas Stres"),
    ("Grp1", "Breathe for Sleep", "Napas untuk Tidur"),
    ("Grp2", "Focus & Energy", "Fokus & Energi"),
    ("Grp3", "Run & Recovery", "Lari & Pemulihan"),
    ("Grp4", "Work Breaks", "Jeda Kerja"),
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
    # ---- personal features
    # phone settings
    ("SetAdaptive", "Adaptive sessions", "Sesi adaptif"),
    ("RtNone", "(none)", "(kosong)"),
    ("SetRt1Name", "Routine 1: name", "Rutinitas 1: nama"),
    ("SetRt1Move1", "Routine 1: move 1", "Rutinitas 1: gerakan 1"),
    ("SetRt1Move2", "Routine 1: move 2", "Rutinitas 1: gerakan 2"),
    ("SetRt1Move3", "Routine 1: move 3", "Rutinitas 1: gerakan 3"),
    ("SetRt1Move4", "Routine 1: move 4", "Rutinitas 1: gerakan 4"),
    ("SetRt1Move5", "Routine 1: move 5", "Rutinitas 1: gerakan 5"),
    ("SetRt1Secs", "Routine 1: seconds per move", "Rutinitas 1: detik per gerakan"),
    ("SetRt2Name", "Routine 2: name", "Rutinitas 2: nama"),
    ("SetRt2Move1", "Routine 2: move 1", "Rutinitas 2: gerakan 1"),
    ("SetRt2Move2", "Routine 2: move 2", "Rutinitas 2: gerakan 2"),
    ("SetRt2Move3", "Routine 2: move 3", "Rutinitas 2: gerakan 3"),
    ("SetRt2Move4", "Routine 2: move 4", "Rutinitas 2: gerakan 4"),
    ("SetRt2Move5", "Routine 2: move 5", "Rutinitas 2: gerakan 5"),
    ("SetRt2Secs", "Routine 2: seconds per move", "Rutinitas 2: detik per gerakan"),
    # today's pick
    ("TodaysPick", "Today's pick", "Pilihan hari ini"),
    ("PickCaps", "TODAY'S PICK", "PILIHAN HARI INI"),
    ("PickSub", "$1$ min · $2$", "$1$ min · $2$"),
    ("Why0", "Long run of $1$ min, $2$ ago. Full leg reset.", "Lari jauh $1$ min, $2$ lalu. Pulihkan kaki."),
    ("Why1", "You ran $1$ min, $2$ ago. Ease your legs.", "Lari $1$ min, $2$ lalu. Lemaskan kaki."),
    ("Why2", "Short run $1$ ago. A quick cool-down.", "Lari singkat $1$ lalu. Pendinginan cepat."),
    ("Why3", "Recovery time $1$ h. Keep it gentle.", "Waktu pulih $1$ jam. Santai saja."),
    ("Why4", "Stress is $1$. Slow breathing first.", "Stres $1$. Napas pelan dulu."),
    ("Why5", "Stress $1$ before bed. Breathe down.", "Stres $1$ jelang tidur. Tenangkan napas."),
    ("Why6", "Late evening. Wind down for sleep.", "Sudah malam. Bersiap untuk tidur."),
    ("Why7", "Body Battery $1$. An easy day.", "Body Battery $1$. Hari yang santai."),
    ("Why8", "Body Battery $1$. Warm up and move.", "Body Battery $1$. Pemanasan dan bergerak."),
    ("Why9", "Morning. Wake the body gently.", "Pagi. Bangunkan tubuh pelan-pelan."),
    ("Why10", "Midday. A short break from sitting.", "Siang. Jeda singkat dari duduk."),
    ("Why11", "Evening. Loosen the spine.", "Sore hari. Lemaskan punggung."),
    ("BatteryCaps", "BATTERY", "BATERAI"),
    ("StressCaps", "STRESS", "STRES"),
    ("LastRunCaps", "LAST RUN", "LARI"),
    ("StepsHint", "DOWN: STEPS", "BAWAH: LANGKAH"),
    ("AgoMin", "$1$ min", "$1$ mnt"),
    ("AgoHour", "$1$ h", "$1$ jam"),
    ("AgoDay", "$1$ d", "$1$ hr"),
    # sore spot
    ("SoreSpot", "Sore spot", "Area pegal"),
    ("SoreSpotSub", "Pick where it aches", "Pilih yang terasa pegal"),
    ("SoreCaps", "SORE SPOT", "AREA PEGAL"),
    ("Sore0", "Neck", "Leher"),
    ("Sore1", "Shoulders", "Bahu & lengan"),
    ("Sore2", "Back", "Punggung"),
    ("Sore3", "Hips", "Pinggul"),
    ("Sore4", "Glutes", "Bokong"),
    ("Sore5", "Quads", "Paha depan"),
    ("Sore6", "Hamstrings", "Paha belakang"),
    ("Sore7", "Calves", "Betis"),
    ("Sore8", "Feet & ankles", "Kaki & pergelangan"),
    ("SoreSession", "Ease: $1$", "Lega: $1$"),
    ("SoreDesc", "Gentle moves for this area", "Gerakan ringan untuk area ini"),
    ("SoreSub", "$1$ moves · $2$ min", "$1$ gerakan · $2$ min"),
    # my routines
    ("MyRoutines", "My routines", "Rutinitas saya"),
    ("RoutinesCaps", "FROM GARMIN CONNECT", "DARI GARMIN CONNECT"),
    ("RoutinesSub0", "Set up in Connect app", "Atur di aplikasi Connect"),
    ("RoutinesSubN", "$1$ ready", "$1$ siap"),
    ("RoutineN", "Routine $1$", "Rutinitas $1$"),
    ("RoutineDesc", "Your moves from the Connect app", "Gerakan Anda dari aplikasi Connect"),
    ("NoRoutines", "No routines yet", "Belum ada rutinitas"),
    ("NoRoutinesSub", "Add moves in Connect app", "Tambah di aplikasi Connect"),
    # progress
    ("Progress", "Progress", "Kemajuan"),
    ("ProgressSub0", "Streaks and badges", "Streak dan lencana"),
    ("ProgressSubN", "$1$-day streak", "Streak $1$ hari"),
    ("ProgressCaps", "PROGRESS", "KEMAJUAN"),
    ("DayStreak1", "day streak", "hari beruntun"),
    ("DayStreakN", "days in a row", "hari beruntun"),
    ("BestStreak", "Best: $1$ days", "Terbaik: $1$ hari"),
    ("ThisWeekCaps", "THIS WEEK", "MINGGU INI"),
    ("LastWeekCaps", "LAST WEEK", "MINGGU LALU"),
    ("WeekValue", "$1$ · $2$ min", "$1$ · $2$ min"),
    ("Last7Days", "LAST 7 DAYS", "7 HARI TERAKHIR"),
    ("BadgesCaps", "BADGES", "LENCANA"),
    ("BadgesEarned", "$1$ of $2$ earned", "$1$ dari $2$ didapat"),
    ("NextBadge", "Next: $1$", "Berikutnya: $1$"),
    ("AllBadges", "All badges earned", "Semua lencana didapat"),
    ("NewBadge", "New badge: $1$", "Lencana baru: $1$"),
    ("Badge0", "First session", "Sesi pertama"),
    ("Badge1", "10 sessions", "10 sesi"),
    ("Badge2", "50 sessions", "50 sesi"),
    ("Badge3", "100 sessions", "100 sesi"),
    ("Badge4", "3-day streak", "Streak 3 hari"),
    ("Badge5", "7-day streak", "Streak 7 hari"),
    ("Badge6", "30-day streak", "Streak 30 hari"),
    ("Badge7", "30 Mobility", "30 Mobilitas"),
    ("Badge8", "20 Breathe", "20 Napas"),
    ("Badge9", "10 Core", "10 Core"),
    ("Badge10", "10 hours", "10 jam"),
    ("Badge11", "10 modules tried", "Coba 10 modul"),
    # adaptive
    ("Adaptive", "Adaptive", "Adaptif"),
    ("AdaptiveSub", "Learns from your skips", "Belajar dari yang dilewati"),
    # glance
    ("GlancePick", "$1$ · $2$ min", "$1$ · $2$ min"),
    ("GlanceStreak", "Streak: $1$ days", "Streak: $1$ hari"),
    ("GlanceNoStreak", "Start a streak today", "Mulai streak hari ini"),
    # ---- custom workouts (Garmin exercise catalog)
    ("Workouts", "Workouts", "Workout"),
    ("WorkoutsSub0", "Build your own", "Buat sendiri"),
    ("WorkoutsSubN", "$1$ saved", "$1$ tersimpan"),
    ("WorkoutsCaps", "MY WORKOUTS", "WORKOUT SAYA"),
    ("NewWorkout", "New workout", "Workout baru"),
    ("NewWorkoutSub", "From Garmin's catalog", "Dari katalog Garmin"),
    ("WorkoutN", "Workout $1$", "Workout $1$"),
    ("WorkoutSub", "$1$ moves · $2$ sets", "$1$ gerakan · $2$ set"),
    ("WorkoutEmpty", "No moves yet", "Belum ada gerakan"),
    ("AddMove", "Add move", "Tambah gerakan"),
    ("AddMoveSub", "Garmin exercise catalog", "Katalog latihan Garmin"),
    ("Rename", "Rename", "Ganti nama"),
    ("DeleteWorkout", "Delete workout", "Hapus workout"),
    ("DeleteAsk", "Delete this workout?", "Hapus workout ini?"),
    ("CategoryCaps", "CATEGORY", "KATEGORI"),
    ("CatMoves", "$1$ moves · $2$ animated", "$1$ gerakan · $2$ animasi"),
    ("CatMovesN", "$1$ moves", "$1$ gerakan"),
    ("PageMore", "More moves", "Gerakan lain"),
    ("PagePrev", "Previous moves", "Gerakan sebelumnya"),
    ("PageSub", "$1$-$2$ of $3$", "$1$-$2$ dari $3$"),
    ("Animated", "Own animation", "Animasi sendiri"),
    ("Similar", "Similar animation", "Animasi mirip"),
    ("BasicFigure", "Basic figure", "Figur dasar"),
    ("StepSubReps", "$1$ x $2$ · rest $3$ s", "$1$ x $2$ · jeda $3$ dtk"),
    ("StepSubTime", "$1$ x $2$ s · rest $3$ s", "$1$ x $2$ dtk · jeda $3$ dtk"),
    ("Sets", "Sets", "Set"),
    ("CountBy", "Count by", "Hitung"),
    ("ByReps", "Reps", "Repetisi"),
    ("ByTime", "Time", "Waktu"),
    ("Secs", "$1$ s", "$1$ dtk"),
    ("MoveUp", "Move up", "Pindah ke atas"),
    ("MoveDown", "Move down", "Pindah ke bawah"),
    ("RemoveMove", "Remove move", "Hapus gerakan"),
    ("MaxMoves", "Up to $1$ moves", "Maksimal $1$ gerakan"),
    ("MaxWorkouts", "Up to $1$ workouts", "Maksimal $1$ workout"),
    ("Added", "Added", "Ditambahkan"),
    ("SetOf", "SET $1$/$2$", "SET $1$/$2$"),
    ("RepsN", "$1$ reps", "$1$ repetisi"),
    ("StartSetDone", "START: set done", "START: set selesai"),
    ("StartSkipRest", "START: skip rest", "START: lewati jeda"),
    ("WorkoutDone", "Workout done", "Workout selesai"),
    ("WorkoutEnded", "Workout ended", "Workout diakhiri"),
    ("SetsDone", "Sets done", "Set selesai"),
    ("EndWorkout", "End workout?", "Akhiri workout?"),
]

# Strings the glance loads (resource scope "glance"; everything else stays
# foreground only and costs the glance no memory).
GLANCE = {"GlancePick", "GlanceStreak", "GlanceNoStreak"} | {"Cat%d" % i for i in range(14)}

# ------------------------------------------------------------ content: ind
# exercise id -> (name, cue). English comes from ExerciseLibrary.mc.
EX_ID = {
    "box": ("Napas Kotak", "Ikuti lingkaran"),
    "b478": ("Napas 4-7-8", "Hembus pelan lewat mulut"),
    "equal": ("Napas Seimbang", "Tarik dan hembus sama"),
    "extexh": ("Hembus Panjang", "Hembus lebih lama"),
    "resonance": ("Napas Resonansi", "Ritme pelan dan halus"),
    "hr_paced": ("Pelatih Napas", "Ritme ikut detak jantung"),
    "diaphragm": ("Napas Perut", "Tangan di perut, napas dalam"),
    "slowbreath": ("Napas Pelan", "Bernapas pelan dan lembut"),
    "sigh": ("Helaan Napas Ganda", "Dua hirupan, hembus lama"),
    "ratio21": ("Napas 2 Banding 1", "Hembus dua kali lebih lama"),
    "box3": ("Kotak Ringan", "Hitungan 3 tiap sisi"),
    "hum": ("Napas Bergumam", "Bergumam pelan saat hembus"),
    "pursed": ("Bibir Mengerucut", "Hidung masuk, bibir kerucut"),
    "count": ("Hitung Napas", "Hitung hembusan 1 sampai 10"),
    "triangle": ("Napas Segitiga", "Tarik, tahan, hembus sama"),
    "b478_lite": ("4-7-8 Pemula", "Hitungan pendek, ritme sama"),
    "s36": ("Napas 3-6", "Hembus pelan dan lembut"),
    "countdown": ("Hitung Mundur", "Hitung mundur 10 ke 1"),
    "moon": ("Napas Bulan", "Napas lewat hidung kiri"),
    "sleep_res": ("Resonansi Tidur", "Pelan, halus, tanpa usaha"),
    "box5": ("Napas Kotak 5", "Hitungan 5 di tiap sisi"),
    "energize": ("Penyegar 4-2-4", "Isi penuh, tahan, lepas"),
    "wake": ("Napas Bangun", "Tarik dalam, hembus tegas"),
    "alt_nostril": ("Hidung Bergantian", "Tarik satu sisi, hembus lain"),
    "sunrise": ("Napas Matahari", "Lengan naik tarik, turun lepas"),
    "recover_br": ("Napas Pemulihan", "Biarkan detak jantung turun"),
    "int_recover": ("Jeda Interval", "Hembus panjang dan ringan"),
    "rhythm32": ("Ritme 3:2", "Tarik 3 langkah, hembus 2"),
    "nasal": ("Napas Hidung", "Hanya lewat hidung"),
    "screen": ("Jeda Layar", "Lihat jauh, lemaskan mata"),
    "tall_seat": ("Napas Duduk Tegak", "Duduk tegak, rusuk melebar"),
    "shoulder_drop": ("Bahu Turun", "Angkat bahu, lepas turun"),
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
    "box_5": ("Napas Kotak", "Menstabilkan pikiran saat tertekan dengan hitungan 4 yang sama."),
    "b478_4": ("4-7-8", "Merilekskan tubuh dan pikiran dengan hembusan panjang lewat mulut."),
    "extexh_5": ("Hembus Panjang", "Turun tempo lembut: hembusan lebih panjang menenangkan tubuh."),
    "resonance_10": ("Resonansi", "Enam napas pelan per menit untuk menyeimbangkan stres."),
    "breath_coach_8": ("Pelatih Napas", "Ritme melambat seiring detak jantung Anda turun."),
    "calm_sigh_2": ("Helaan Napas Ganda", "Cara cepat menenangkan diri: dua hirupan, satu helaan panjang."),
    "calm_quick_3": ("Tenang Kilat", "Reset tiga menit saat Anda merasa tegang."),
    "calm_46_5": ("Tenang 4-6", "Meredakan cemas. Hembus lebih panjang memperlambat jantung."),
    "calm_lips_3": ("Bibir Mengerucut", "Meredakan sesak dengan hembusan pelan dan ringan."),
    "calm_box3_4": ("Kotak Ringan", "Menstabilkan saraf sebelum momen berat. Tahan singkat."),
    "calm_triangle_4": ("Napas Segitiga", "Memberi pikiran cemas pola yang sederhana dan stabil."),
    "calm_hum_5": ("Napas Bergumam", "Menenangkan pikiran ramai dengan gumam lembut saat hembus."),
    "calm_count_5": ("Hitung Napas", "Meredam pikiran yang berpacu. Hitung tiap hembusan sampai sepuluh."),
    "calm_21_6": ("Napas 2 Banding 1", "Tenang dalam saat stres tinggi: hembus dua kali tarikan."),
    "calm_ground_6": ("Napas Membumi", "Membawa Anda turun lagi saat stres memuncak."),
    "calm_coherence_8": ("Koherensi Jantung", "Enam napas pelan per menit untuk menyeimbangkan jantung dan stres."),
    "sleep_478_beg_5": ("4-7-8 Pemula", "4-7-8 versi ringan agar mudah terlelap."),
    "sleep_478_6": ("4-7-8 untuk Tidur", "Ritme klasik sebelum tidur. Napas dan pikiran melambat."),
    "sleep_36_6": ("Napas Tidur 3-6", "Hembusan panjang dan lembut merilekskan tubuh sebelum tidur."),
    "sleep_countdown_5": ("Hitung Mundur Napas", "Menghitung mundur napas menenangkan pikiran untuk tidur."),
    "sleep_belly_6": ("Napas Perut Berbaring", "Berbaring dan napas ke perut untuk melepas penat hari ini."),
    "sleep_moon_5": ("Napas Bulan", "Napas lewat satu lubang hidung yang menenangkan sebelum tidur."),
    "sleep_settle_5": ("Hela & Diam", "Lepaskan tegang lewat helaan, lalu diam sepenuhnya."),
    "sleep_back_5": ("Kembali Tidur", "Saat terbangun malam. Pelan, tenang, tanpa usaha."),
    "sleep_ladder_6": ("Tangga Melambat", "Memperlambat napas selangkah demi selangkah menuju tidur."),
    "sleep_res_8": ("Resonansi Tidur", "Ritme sangat pelan yang mengantar Anda ke tidur."),
    "sleep_scan_8": ("Napas & Pindai Tubuh", "Napas pelan, lalu rilekskan tubuh bagian demi bagian."),
    "morning_wake_3": ("Napas Bangun Pagi", "Membangunkan tubuh dan pikiran. Tegas, tidak terburu-buru."),
    "morning_sunrise_3": ("Napas Matahari", "Napas dengan gerak lengan untuk memulai hari dengan lembut."),
    "energy_424_4": ("Penyegar 4-2-4", "Menaikkan kewaspadaan dengan tarikan penuh dan jeda singkat."),
    "energy_ladder_4": ("Tangga Energi", "Naik dari tenang ke segar dalam empat menit."),
    "focus_box_3": ("Fokus Kotak", "Kotak singkat untuk menjernihkan kepala dan fokus lagi."),
    "focus_pretask_3": ("Fokus Pra-Tugas", "Tenang dulu, lalu fokus penuh sebelum tugas berat."),
    "focus_box5_5": ("Napas Kotak 5", "Fokus tajam dan tenang sebelum kerja berat."),
    "focus_equal_5": ("Fokus Seimbang", "Ritme seimbang untuk perhatian yang stabil."),
    "focus_count_5": ("Fokus Menghitung", "Melatih perhatian. Mulai lagi dari satu jika buyar."),
    "focus_alt_5": ("Napas Selang-seling", "Menyeimbangkan dan menjernihkan pikiran sebelum kerja fokus."),
    "focus_deep_5": ("Bekal Kerja Fokus", "Tenang dan siaga sebelum sesi fokus panjang."),
    "run_interval_2": ("Pulih Antar Interval", "Pulih di antara repetisi berat dengan hembusan panjang."),
    "run_prerun_3": ("Napas Pra-Lari", "Membuka napas dan menyegarkan sebelum lari."),
    "run_rhythm_3": ("Latihan Ritme 3:2", "Pelajari ritme lari 3:2 sambil berjalan."),
    "run_prerace_4": ("Tenang Pra-Lomba", "Meredam gugup lomba tanpa kehilangan semangat."),
    "run_postrun_5": ("Napas Usai Lari", "Membantu detak jantung turun usai lari berat."),
    "run_cooldown_5": ("Napas Pendinginan", "Mengalihkan tubuh ke mode istirahat usai latihan."),
    "run_nasal_5": ("Napas Hidung", "Melatih napas hidung yang santai untuk lari ringan."),
    "run_belly_5": ("Napas Perut Pelari", "Melatih napas perut dalam yang bisa meredakan kram samping."),
    "run_coach_6": ("Pelatih Usai Lari", "Ritme melambat seiring detak jantung turun usai lari."),
    "run_raceeve_6": ("Malam Sebelum Lomba", "Menenangkan gugup malam sebelum lomba agar tidur lebih baik."),
    "run_restday_10": ("Resonansi Hari Rehat", "Napas pelan untuk mendukung pemulihan di hari istirahat."),
    "work_reset_1": ("Reset 1 Menit", "Satu menit untuk reset di antara tugas."),
    "work_meeting_2": ("Sebelum Rapat", "Tenangkan gugup dan berpikir jernih sebelum bicara."),
    "work_shoulder_2": ("Bahu Turun", "Melepas tegang leher dan bahu akibat kerja di meja."),
    "work_calls_2": ("Antar Panggilan", "Reset singkat di antara panggilan atau rapat."),
    "work_screen_3": ("Jeda Layar", "Mengistirahatkan mata dan pikiran saat lama di depan layar."),
    "work_posture_3": ("Napas Duduk Tegak", "Melawan posisi bungkuk. Napas rusuk lebar membuka dada."),
    "work_afternoon_3": ("Segar Siang", "Melawan kantuk siang tanpa tambah kopi."),
    "work_clear_3": ("Kepala Jernih", "Menyeimbangkan dan menjernihkan pikiran di tengah hari."),
    "work_deadline_4": ("Tenang Tenggat", "Menurunkan stres saat pekerjaan menumpuk."),
    "work_switchoff_5": ("Napas Pulang Kerja", "Tinggalkan urusan kerja dan masuki malam dengan tenang."),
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
    # custom-workout animations (tools/workouts/gen_workouts.py)
    wdir = os.path.join(ROOT, "resources/workouts")
    if os.path.isdir(wdir):
        for fn in os.listdir(wdir):
            if re.match(r"v\d+\.json$", fn):
                with open(os.path.join(wdir, fn), encoding="utf-8") as f:
                    a = json.load(f)
                labels |= {seg[4] for seg in a["s"]}
                if a.get("hl"):
                    labels.add(a["hl"])
    return sorted(labels)


def workout_text():
    """Category names, cues and phase labels of the custom-workout catalog."""
    path = os.path.join(ROOT, "tools/workouts/wk_strings.json")
    if not os.path.exists(path):
        return {"cats": [], "cues": [], "phases": {}}
    with open(path, encoding="utf-8") as f:
        return json.load(f)


WK = workout_text()
PHASE_ID.update(WK["phases"])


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
              "NoSessions", "StartFromModule") + tuple("Cat%d" % i for i in range(14)) + tuple("CatSub%d" % i for i in range(14)) + (
              "TodaysPick", "SoreSpot", "SoreSpotSub", "MyRoutines", "RoutinesSub0", "RoutinesSubN", "Progress",
              "ProgressSub0", "ProgressSubN", "NoRoutines", "NoRoutinesSub"):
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

    # ---- personal features
    def wrap_need(key, font, maxw, lines, where):
        for n in (1, 2):
            t = re.sub(r"\$\d\$", "00", ui[key][n - 1])
            if wrap(font, t, maxw, lines)[1]:
                problems.append("%s cut (%s): %s" % (where, ("en", "id")[n - 1], t))
    pick_w = line_w(174, 25, 170) - 24
    for i in range(12):
        # run reasons get "120" minutes and "23 h" ago at most
        for n in (1, 2):
            ago = ui["AgoHour"][n - 1].replace("$1$", "47")
            t = ui["Why%d" % i][n - 1].replace("$1$", "120" if i < 2 else (ago if i == 2 else "100")).replace("$2$", ago)
            if wrap("small", t, pick_w, 2)[1]:
                problems.append("pick reason cut (%s): %s" % (("en", "id")[n - 1], t))
    need("PickCaps", "label", line_w(66, 23, 170) - 8, "pick label")
    for k in ("BatteryCaps", "StressCaps", "LastRunCaps"):
        need(k, "label", 92, "pick stat label")
    need("StepsHint", "label", line_w(270, 23, 170) - 8, "pick hint")
    for k, v in (("AgoMin", "59"), ("AgoHour", "47"), ("AgoDay", "99")):
        for n in (1, 2):
            if width("body", ui[k][n - 1].replace("$1$", v)) > 92:
                problems.append("pick stat value cut (%s): %s" % (("en", "id")[n - 1], k))
    for i in range(14):
        for n in (1, 2):
            t = ui["PickSub"][n - 1].replace("$1$", "20").replace("$2$", ui["Cat%d" % i][n - 1])
            if width("small", t) > line_w(113, 25, 170) - 8:
                problems.append("pick subtitle cut: " + t)
    for i in range(9):
        need("Sore%d" % i, "title", line_w(272, 34, 170) - 8, "sore area name")
        for n in (1, 2):
            t = ui["SoreSession"][n - 1].replace("$1$", ui["Sore%d" % i][n - 1])
            if width("body", t) > det:
                problems.append("sore session name cut on detail: " + t)
            if width("small", t + " · " + ui["SavedConnect"][n - 1]) > sub_w:
                problems.append("summary subtitle cut: " + t)
    need("SoreSub", "small", line_w(306, 25, 170) - 8, "sore subtitle")
    need("SoreCaps", "label", line_w(64, 23, 170) - 8, "sore label")
    for k in ("ProgressCaps", "BadgesCaps"):
        need(k, "label", line_w(64, 23, 170) - 8, "progress label")
    for k in ("DayStreak1", "DayStreakN", "BestStreak", "BadgesEarned"):
        need(k, "small", line_w(188, 25, 170) - 8, "progress line")
    for k in ("ThisWeekCaps", "LastWeekCaps"):
        need(k, "label", 132, "week label")
    need("WeekValue", "body", 132, "week value")
    need("Last7Days", "label", line_w(306, 23, 170) - 8, "progress footer")
    need("AllBadges", "small", line_w(272, 25, 170) - 8, "badges")
    for i in range(12):
        for n in (1, 2):
            t = ui["NextBadge"][n - 1].replace("$1$", ui["Badge%d" % i][n - 1])
            if width("small", t) > line_w(262, 25, 170) - 8:
                problems.append("next badge cut: " + t)
            t = ui["NewBadge"][n - 1].replace("$1$", ui["Badge%d" % i][n - 1])
            if width("small", t) > sub_w:
                problems.append("new badge line cut on summary: " + t)
    need("Adaptive", "title", room, "settings row")
    need("AdaptiveSub", "small", room, "settings row")

    # ---- custom workouts
    row_w = chevron_right - 84                       # menu row without icon
    for k in ("Workouts", "NewWorkout", "AddMove", "Rename", "DeleteWorkout", "PageMore", "PagePrev",
              "MoveUp", "MoveDown", "RemoveMove", "WorkoutEmpty"):
        need(k, "title", row_w, "workout menu row")
    need("Workouts", "title", chevron_right - 116, "home row")
    for k in ("WorkoutsSub0", "WorkoutsSubN"):
        need(k, "small", chevron_right - 116, "home row")
    for k in ("NewWorkoutSub", "WorkoutSub", "AddMoveSub", "CatMoves", "CatMovesN", "PageSub",
              "Animated", "Similar", "BasicFigure", "StepSubReps", "StepSubTime"):
        need(k, "small", row_w, "workout menu sub")
    for k in ("WorkoutsCaps", "CategoryCaps"):
        need(k, "label", line_w(113, 23, 164) - 8, "menu caps")
    need("WorkoutN", "title", row_w, "workout name")
    opt_vals = [ui[k][n] for k in ("ByReps", "ByTime") for n in (0, 1)] + [ui["Secs"][n].replace("$1$", "300") for n in (0, 1)]
    opt_room = 324 - max(width("body", v) for v in opt_vals) - 8 - 84
    for k in ("Sets", "CountBy", "ByReps", "ByTime", "Rest"):
        need(k, "title", opt_room, "step option row")
    for k in ("MaxMoves", "MaxWorkouts", "Added", "DeleteAsk"):
        need(k, "body", line_w(180, 28, 170) - 8, "toast")
    need("EndWorkout", "title", line_w(120, 34, 170) - 8, "end prompt")
    hud_state = line_w(286, LH["small"], 160) - 8
    for k in ("StartSetDone", "StartSkipRest"):
        need(k, "small", hud_state, "workout HUD")
    for k in ("SetOf",):
        need(k, "label", line_w(236, LH["label"], 160) - 8, "workout HUD")
    need("RepsN", "body", line_w(194, 40, 160) - 8, "workout HUD")
    for k in ("WorkoutDone", "WorkoutEnded"):
        need(k, "title", line_w(84, 34, 170) - 8, "workout summary")
    need("SetsDone", "body", 132, "workout summary")
    for en_c, id_c in WK["cats"]:
        for n, t in ((1, en_c), (2, id_c)):
            if width("title", t) > row_w:
                problems.append("workout category cut in menu (%s): %s" % (("en", "id")[n - 1], t))
            bad = missing_glyphs(t)
            if bad:
                problems.append("missing glyphs %s in %s" % (bad, t))
    for q, en_q, id_q in WK["cues"]:
        for t in (en_q, id_q):
            if width("small", t) > hud_state:
                problems.append("workout cue cut on HUD: %s" % t)

    # ---- breathing groups and session purpose lines
    for i in range(5):
        need("Grp%d" % i, "title", chevron_right - 116, "breathing group row")
        need("Grp%d" % i, "title", line_w(84, 34, 170) - 8, "breathing group title")
    need("GroupSub", "small", chevron_right - 116, "breathing group row")
    # session detail: the purpose line sits above a step table of 1-3 rows
    # (3 lines with one step, else 5 - steps)
    nsteps = {m.group(1): len(re.findall(r'\["\w+", \d+\]', m.group(2))) for m in re.finditer(
        r'"(\w+)" => \["[^"]+", \w\w, \[((?:\["\w+", \d+\],?\s*)+)\]', read("source/Content/SessionLibrary.mc"))}
    for sid, (name_en, desc_en, _s) in ses_en.items():
        n = nsteps.get(sid, 9)
        if n > 3:
            continue
        dl = min(3, 5 - n)
        dw = line_w(146, 22 * dl, 170) - 8
        for t in (desc_en, SES_ID.get(sid, ("", ""))[1]):
            if t and wrap("small", t, dw, dl)[1]:
                problems.append("session purpose cut on detail: %s" % t)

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
        scope = ' scope="glance"' if k in GLANCE else ""
        lines.append('    <string id="%s"%s>%s</string>' % (k, scope, escape(v)))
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
    for i, (en_c, id_c) in enumerate(WK["cats"]):
        en.append(("WkCat%d" % i, en_c))
        ind.append(("WkCat%d" % i, id_c))
    for q, en_q, id_q in WK["cues"]:
        en.append(("WkQ%d" % q, en_q))
        ind.append(("WkQ%d" % q, id_q))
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

import csv, re, collections, sys
r = list(csv.reader(open(sys.argv[1])))[1:]
EQUIP = [("barbell","barbell"),("body bar","barbell"),("dumbbell","dumbbell"),("kettlebell","kettlebell"),("kb","kettlebell"),
         ("band","band"),("banded","band"),("cable","cable"),("swiss ball","ball"),("stability ball","ball"),("medicine ball","medball"),
         ("trx","suspension"),("suspension","suspension"),("sandbag","sandbag"),("plate","plate"),("smith","barbell"),("ez bar","barbell"),
         ("bench","bench"),("box","box"),("bosu","ball"),("sled","sled"),("rope","rope")]
def equip(cat, n):
    n = n.lower()
    for k, v in EQUIP:
        if re.search(r"\b" + k + r"\b", n): return v
    if cat == "Banded Exercises": return "band"
    if cat == "Suspension": return "suspension"
    if cat == "Sandbag": return "sandbag"
    if cat == "Battle Rope": return "rope"
    return "body" if not n.startswith("weighted") else "weight"
STOP = r"\b(weighted|barbell|body bar|dumbbells?|kettlebells?|kb|band(ed)?|with band|cable|swiss ball|stability ball|medicine ball|trx|suspended|suspension|sandbag|plate|smith machine|ez bar|single arm|single leg|one arm|one leg|alternating|alternate|on|with|and|the|a|to|in|of|bench|box|bosu|reverse|incline|decline|seated|standing|kneeling|lying|wide|narrow|close|grip|stance|s)\b"
def stem(n):
    s = re.sub(STOP, " ", n.lower())
    return " ".join(s.split())
# keyword -> base pattern
PAT = [
 (r"pose|asana|warrior|down dog|downward|cobra|child|pigeon|tree|lotus|corpse|mountain\b|triangle|camel|bow\b|boat|eagle|half moon|split|mudra|fish|locust|gate|heron|lizard|puppy|dolphin|seated forward|head to knee|bound angle|cow face|plow|crow|wheel", "yoga_static"),
 (r"stretch|fold|opener|massage|rolling|breathing|circles|tilts|rotations?\b|dorsiflex|mobility", "stretch_static"),
 (r"thruster|squat (and|to) press|wall ball", "thruster"),
 (r"snatch|clean|jerk|high pull", "olympic"),
 (r"step ?up|stepover|get up", "step_up"),
 (r"split squat|lunge|bulgarian|curtsy", "lunge"),
 (r"pistol|single leg squat|one legged squat|single leg bench squat", "squat_1leg"),
 (r"squat|plie|leg press|sit to stand", "squat"),
 (r"deadlift|good morning|rdl|hinge|stiff", "hinge"),
 (r"swing", "kb_swing"),
 (r"hip thrust|hip raise|bridge|hip extension|glute", "bridge"),
 (r"calf|heel raise|releve", "calf_raise"),
 (r"leg curl|hamstring curl|nordic", "leg_curl"),
 (r"leg extension", "leg_ext"),
 (r"abduction|adduction|clam|fire hydrant|donkey|kickback leg|leg lift|band walk|monster", "hip_iso"),
 (r"bench press|chest press|floor press|press on swiss", "bench_press"),
 (r"push ?up|press up", "push_up"),
 (r"dip", "dip"),
 (r"fly|flye", "flye"),
 (r"shoulder press|overhead press|military|arnold|push press|press\b", "oh_press"),
 (r"tricep|triceps|skull|kickback", "triceps"),
 (r"curl", "curl"),
 (r"pull ?up|chin ?up|chin-up|muscle up|pulldown|latpull|lat pull", "pull_up"),
 (r"row", "row"),
 (r"shrug", "shrug"),
 (r"lateral raise|side raise|front raise|y raise|t raise|raise", "raise"),
 (r"face pull|pull apart|external rotation|internal rotation|scap", "shoulder_rot"),
 (r"side plank", "side_plank"),
 (r"plank|mountain climber|bear crawl|walkout|inchworm|rollout|ab wheel|slide out", "plank"),
 (r"crunch|sit ?up|v ?up|jackknife|tuck|roll ?up|roll down|hundred|teaser", "crunch"),
 (r"leg raise|flutter|scissor|hollow", "leg_raise"),
 (r"twist|chop|woodchop|windmill|side bend|rotation", "twist"),
 (r"dead ?bug|bird ?dog|superman|hyperextension|back extension|swimming|quadruped", "quadruped"),
 (r"jack|burpee|jump|hop|skater|high knees|butt kick|bound|plyo|tuck jump|skip", "plyo"),
 (r"carry|walk", "carry"),
 (r"rope|wave|slam", "battle_rope"),
 (r"sled|push|drag", "sled"),
 (r"run|jog|sprint|bike|cycle|row\b|elliptical|stair|climb|ladder", "cardio_machine"),
 (r"hammer|tire|flip", "strike"),
]
CAT_DEFAULT = {"Pose":"yoga_static","Warm Up":"stretch_static","Move":"stretch_static","Cardio":"plyo","Plyo":"plyo","Run":"cardio_machine",
  "Bike":"cardio_machine","Indoor Bike":"cardio_machine","Run Indoor":"cardio_machine","Elliptical":"cardio_machine","Floor Climb":"cardio_machine",
  "Indoor Row":"cardio_machine","Stair Stepper":"cardio_machine","Bike Outdoor":"cardio_machine","Plank":"plank","Crunch":"crunch",
  "Sit Up":"crunch","Leg Raise":"leg_raise","Hip Raise":"bridge","Hip Stability":"hip_iso","Shoulder Stability":"shoulder_rot",
  "Hyperextension":"quadruped","Total Body":"plyo","Core":"twist","Chop":"twist","Lunge":"lunge","Squat":"squat","Deadlift":"hinge",
  "Row":"row","Curl":"curl","Pull Up":"pull_up","Push Up":"push_up","Bench Press":"bench_press","Shoulder Press":"oh_press",
  "Triceps Extension":"triceps","Lateral Raise":"raise","Shrug":"shrug","Flye":"flye","Calf Raise":"calf_raise","Leg Curl":"leg_curl",
  "Olympic Lift":"olympic","Carry":"carry","Sled":"sled","Battle Rope":"battle_rope","Hip Swing":"kb_swing","Sandbag":"squat",
  "Suspension":"row","Banded Exercises":"hip_iso","Ladder":"cardio_machine","Sledge Hammer":"strike","Tire":"strike"}
pats = collections.Counter(); bycat = collections.defaultdict(collections.Counter); stems=set(); eq=collections.Counter()
kw_hit = 0
rows = []
for no, cat, name, fit in r:
    n = name.lower()
    p = None
    for rx, pp in PAT:
        if re.search(rx, n):
            p = pp; break
    if p: kw_hit += 1
    else: p = CAT_DEFAULT.get(cat, "fallback")
    pats[p] += 1; bycat[cat][p] += 1
    stems.add((cat, stem(name)))
    e = equip(cat, name); eq[e] += 1
    rows.append((cat, name, fit, p, e))
print("exercises", len(r), "keyword-mapped", kw_hit, "category-default", len(r) - kw_hit)
print("distinct movement stems (equipment/variant words removed):", len(stems))
print("weighted twins:", sum(1 for x in r if x[2].lower().startswith("weighted")))
print("patterns used", len(pats)); print(pats.most_common())
print("equipment", eq.most_common())
if len(sys.argv) > 2:
    w = csv.writer(open(sys.argv[2], "w")); w.writerow(["category","name","fit","pattern","equipment"]); w.writerows(rows)

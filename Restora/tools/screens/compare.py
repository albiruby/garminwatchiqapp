"""Before/after pictures for the responsiveness fixes (December 2026).

The "before" side re-draws the old code paths (phase label drawn whole,
workout name on one line then cut, pill fixed at 120 px) next to today's
code. These are this repo's own renders, not the Connect IQ simulator.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import render_screens as r  # noqa: E402
import watchdc as W  # noqa: E402

GREEN, WHITE = W.GREEN, W.WHITE


def old_phase(text):
    def f(T, dc, ph, rep, sd):
        T.centerText(dc, T.px(dc, 236), T.label(), GREEN, text)
    return f


def old_title(T, dc, name, short):
    y = T.px(dc, 54)
    w = T.lineWidth(dc, y, T.title().line_h, W.SAFE_HUD) - T.px(dc, W.SP_M)
    for f in (T.title(), T.body(), T.small()):
        if f.width(name) <= w:
            T.centerText(dc, y, f, GREEN, name)
            return
    T.centerText(dc, y, T.small(), GREEN, T.fit(dc, name, T.small(), w))


def old_next(T, dc, name, short):
    w = T.lineWidth(dc, T.px(dc, 232), T.body().line_h, 80) - T.px(dc, W.SP_M)
    lines = T.wrap(dc, name, T.body(), w, 2)
    y = T.px(dc, 214 if len(lines) == 1 else 202)
    lh = T.body().line_h - T.px(dc, 4)
    for i, ln in enumerate(lines):
        T.centerText(dc, y + i * lh, T.body(), WHITE, ln)


def old_pill(self, dc, y, label, color=GREEN):
    w, h, yy = self.px(dc, 120), self.px(dc, 30), self.px(dc, y)
    dc.setColor(W.SURFACE, -1)
    dc.fillRoundedRectangle(self.cx(dc) - w // 2, yy, w, h, h // 2)
    self.centerText(dc, yy + self.px(dc, 1), self.title(), color, label)


def pair(make_before, make_after, caption, out):
    a, b = make_before(), make_after()
    S = a.res
    pad, top = 24, 70
    img = Image.new("RGB", (S * 2 + pad * 3, S + top + pad), (16, 18, 20))
    d = ImageDraw.Draw(img)
    try:
        fnt = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 22)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
    except OSError:
        fnt = small = ImageFont.load_default()
    d.text((pad, 10), caption, fill=(230, 230, 230), font=fnt)
    for i, (sc, lab) in enumerate(((a, "Sebelum"), (b, "Sesudah"))):
        x = pad + i * (S + pad)
        mask = Image.new("L", (S, S), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, S - 1, S - 1), fill=255)
        img.paste(sc.cv.img.convert("RGB"), (x, top), mask)
        d.ellipse((x, top, x + S - 1, top + S - 1), outline=(70, 70, 70), width=2)
        d.text((x, 42), "%s · %d px" % (lab, S), fill=(150, 200, 150) if i else (220, 150, 120), font=small)
    img.save(out)


def main(out):
    os.makedirs(out, exist_ok=True)
    ID, EN = r.Lang("id"), r.Lang("en")
    keep_phase, keep_title, keep_next, keep_pill = r.phase_label, r.title_line, r.next_name, W.Theme.pill

    def before(fn, **patch):
        def run():
            r.phase_label = patch.get("phase", keep_phase)
            r.title_line = patch.get("title", keep_title)
            r.next_name = patch.get("next", keep_next)
            W.Theme.pill = patch.get("pill", keep_pill)
            try:
                return fn()
            finally:
                r.phase_label, r.title_line, r.next_name, W.Theme.pill = keep_phase, keep_title, keep_next, keep_pill
        return run

    fig = lambda: r.player_figure(390, ID, "worlds_greatest", reps=4, side=True, t=2400)
    pair(before(fig, phase=old_phase("TANGAN TURUN · 4 · KI")), fig,
         "Label gerakan di dalam cincin (Bahasa Indonesia, 390 px)", os.path.join(out, "1_label_cincin_390_id.png"))

    fig2 = lambda: r.player_figure(416, EN, "slow_calf_raise", reps=3, side=False, t=2600)
    pair(before(fig2, phase=old_phase("LOWER SLOWLY · 3")), fig2,
         "Label gerakan di dalam cincin (English, 416 px)", os.path.join(out, "2_label_cincin_416_en.png"))

    nm = "Incline Smith Machine Bench Press"
    sh = next(e[1] or e[0] for c in r.WK_CATS for e in c if e[0] == nm)
    work = lambda: r.workout_player_work(390, EN, nm, False, short=sh)
    pair(before(work, title=old_title), work,
         "Nama gerakan workout di atas (390 px)", os.path.join(out, "3_nama_workout_390.png"))

    nm2 = "Weighted Single Leg Hip Raise With Foot On Medicine Ball"
    sh2 = next(e[1] or e[0] for c in r.WK_CATS for e in c if e[0] == nm2)
    rest = lambda: r.workout_player_rest(390, EN, nm2, short=sh2)
    pair(before(rest, next=old_next), rest,
         "Gerakan berikutnya saat istirahat (390 px)", os.path.join(out, "4_istirahat_390.png"))

    onb = lambda: r.onboarding(390, EN, health=True)
    pair(before(onb, pill=old_pill), onb,
         "Tombol persetujuan di layar pertama (390 px)", os.path.join(out, "5_tombol_390.png"))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "build", "compare"))

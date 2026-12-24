import Toybox.Lang;
import Toybox.Math;

//! Geometri rel. Satu putaran = 180 langkah (2 derajat per langkah), searah jarum jam,
//! langkah 0 di kanan. Posisi layar dihitung sekali lalu dibaca dari tabel (RISK-001).
module ConveyorMath {
    const STEPS = 180;
    const SLOT_GAP = 30;
    //! BR-003: jendela +/-15 derajat; 7 langkah = 14 derajat.
    const WINDOW = 7;

    const SEAT_BOTTOM = 45;
    const SEAT_LEFT = 90;
    const SEAT_RIGHT = 0;

    //! Tabel [x0, y0, x1, y1, ...] untuk lingkaran beradius r.
    function buildTable(cx as Number, cy as Number, r as Number) as Array<Number> {
        var t = new [STEPS * 2] as Array<Number>;
        for (var i = 0; i < STEPS; i++) {
            var a = i * 2.0 * Math.PI / STEPS;
            t[i * 2] = cx + Math.round(r * Math.cos(a)).toNumber();
            t[i * 2 + 1] = cy + Math.round(r * Math.sin(a)).toNumber();
        }
        return t;
    }

    function slotStep(offset as Number, slot as Number) as Number {
        return (offset + slot * SLOT_GAP) % STEPS;
    }

    //! Jarak bertanda dari kursi: negatif = belum lewat, positif = sudah lewat (-90..89).
    function distance(step as Number, seat as Number) as Number {
        return (step - seat + STEPS + STEPS / 2) % STEPS - STEPS / 2;
    }

    function inWindow(step as Number, seat as Number) as Boolean {
        var d = distance(step, seat);
        return d >= -WINDOW && d <= WINDOW;
    }

    function seatStep(seat as Number, seats as Number) as Number {
        if (seats == 1) {
            return SEAT_BOTTOM;
        }
        return seat == 0 ? SEAT_LEFT : SEAT_RIGHT;
    }

    //! Slot kosong yang paling cepat sampai ke tamu tanpa muncul di dalam jendela. -1 = rel penuh.
    function bestFreeSlot(plates as Array<Number>, offset as Number, seats as Number) as Number {
        var best = -1;
        var bestWait = STEPS * 2;
        for (var i = 0; i < plates.size(); i++) {
            if (plates[i] >= 0) {
                continue;
            }
            var wait = STEPS;
            for (var k = 0; k < seats; k++) {
                var w = (seatStep(k, seats) - WINDOW - slotStep(offset, i) + STEPS * 2) % STEPS;
                // Terlalu dekat atau di dalam jendela: tunggu satu putaran berikutnya.
                if (w < 5 || w > STEPS - 2 * WINDOW - 2) {
                    w = STEPS;
                }
                wait = w < wait ? w : wait;
            }
            if (wait < bestWait) {
                bestWait = wait;
                best = i;
            }
        }
        return best;
    }
}

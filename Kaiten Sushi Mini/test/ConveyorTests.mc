import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;

// BR-003: jendela sudut, dan geometri rel di layar 390 px.

(:test)
function windowEdges(logger as Logger) as Boolean {
    var seats = [ConveyorMath.SEAT_BOTTOM, ConveyorMath.SEAT_LEFT, ConveyorMath.SEAT_RIGHT] as Array<Number>;
    for (var i = 0; i < seats.size(); i++) {
        var seat = seats[i];
        var inside = 0;
        for (var step = 0; step < ConveyorMath.STEPS; step++) {
            if (ConveyorMath.inWindow(step, seat)) {
                inside++;
            }
        }
        // 15 posisi = -14..+14 derajat; 16 derajat sudah di luar.
        Test.assertEqual(15, inside);
        Test.assert(ConveyorMath.inWindow((seat + 173) % 180, seat));
        Test.assert(!ConveyorMath.inWindow((seat + 172) % 180, seat));
        Test.assert(ConveyorMath.inWindow((seat + 7) % 180, seat));
        Test.assert(!ConveyorMath.inWindow((seat + 8) % 180, seat));
    }
    return true;
}

(:test)
function platesStayOnScreen(logger as Logger) as Boolean {
    var t = ConveyorMath.buildTable(195, 195, 148);
    for (var i = 0; i < ConveyorMath.STEPS; i++) {
        var dx = t[i * 2] - 195;
        var dy = t[i * 2 + 1] - 195;
        var r = Math.sqrt(dx * dx + dy * dy);
        // Piring berjari-jari 20: tepi luar < 195, tepi dalam di luar area HUD (124).
        Test.assert(r + 20 < 195);
        Test.assert(r - 20 > 124);
    }
    return true;
}

(:test)
function plateSpacing(logger as Logger) as Boolean {
    var t = ConveyorMath.buildTable(195, 195, 148);
    for (var i = 0; i < ConveyorMath.STEPS; i++) {
        var a = i * 2;
        var b = (i + 1) % ConveyorMath.STEPS * 2;
        var move = (t[a] - t[b]).abs() + (t[a + 1] - t[b + 1]).abs();
        Test.assert(move > 0 && move <= 9);
        var n = (i + ConveyorMath.SLOT_GAP) % ConveyorMath.STEPS * 2;
        var dx = t[a] - t[n];
        var dy = t[a + 1] - t[n + 1];
        Test.assert(dx * dx + dy * dy > 40 * 40);
    }
    return true;
}

(:test)
function freeSlotChoice(logger as Logger) as Boolean {
    var plates = [-1, -1, -1, -1, -1, -1] as Array<Number>;
    for (var offset = 0; offset < ConveyorMath.STEPS; offset++) {
        for (var seats = 1; seats <= 2; seats++) {
            var slot = ConveyorMath.bestFreeSlot(plates, offset, seats);
            Test.assert(slot >= 0);
            for (var k = 0; k < seats; k++) {
                Test.assert(!ConveyorMath.inWindow(ConveyorMath.slotStep(offset, slot), ConveyorMath.seatStep(k, seats)));
            }
        }
    }
    Test.assertEqual(-1, ConveyorMath.bestFreeSlot([1, 2, 3, 4, 5, 6] as Array<Number>, 0, 1));
    return true;
}

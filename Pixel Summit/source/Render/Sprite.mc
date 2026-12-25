import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Run-length pixel sprites made by tools/make-sprites.py (format described there).
module Sprite {
    function draw(dc as Graphics.Dc, sprite as Array<Number>, x as Number, y as Number, px as Number) as Void {
        var width = sprite[0];
        var firstRun = 5 + sprite[4];
        var col = 0;
        var row = 0;
        for (var i = firstRun; i < sprite.size(); i++) {
            var length = sprite[i] & 63;
            var color = sprite[i] >> 6;
            if (color > 0) {
                dc.setColor(sprite[4 + color], Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + col * px, y + row * px, length * px, px);
            }
            col += length;
            if (col >= width) {
                col = 0;
                row++;
            }
        }
    }

    function drawCentered(dc as Graphics.Dc, sprite as Array<Number>, cx as Number, cy as Number, px as Number) as Void {
        draw(dc, sprite, cx - sprite[0] * px / 2, cy - sprite[1] * px / 2, px);
    }

    function icon(id as ResourceId) as Array<Number> {
        return WatchUi.loadResource(id) as Array<Number>;
    }

    function gear(gearId as Number) as Array<Number> {
        return WatchUi.loadResource([
            Rez.JsonData.Gear00, Rez.JsonData.Gear01, Rez.JsonData.Gear02, Rez.JsonData.Gear03,
            Rez.JsonData.Gear04, Rez.JsonData.Gear05, Rez.JsonData.Gear06, Rez.JsonData.Gear07,
            Rez.JsonData.Gear08, Rez.JsonData.Gear09, Rez.JsonData.Gear10, Rez.JsonData.Gear11,
            Rez.JsonData.Gear12, Rez.JsonData.Gear13, Rez.JsonData.Gear14, Rez.JsonData.Gear15,
            Rez.JsonData.Gear16, Rez.JsonData.Gear17, Rez.JsonData.Gear18, Rez.JsonData.Gear19,
            Rez.JsonData.Gear20, Rez.JsonData.Gear21, Rez.JsonData.Gear22, Rez.JsonData.Gear23
        ][gearId]) as Array<Number>;
    }

    //! Two walking frames.
    function animal(animalId as Number) as Array<Array<Number>> {
        return WatchUi.loadResource([
            Rez.JsonData.Animal00, Rez.JsonData.Animal01,
            Rez.JsonData.Animal02, Rez.JsonData.Animal03
        ][animalId]) as Array<Array<Number>>;
    }
}

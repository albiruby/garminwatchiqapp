import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Draws the run-length encoded 16x16 cars (tools/sprites.txt). At most four
// decoded cars are kept in memory.
module CarSprites {
    const SIZE = 16;
    const MAX_CACHED = 4;
    const PALETTE = [
        0x000000, 0x101014, 0xFFFFFF, 0x8A8F98, 0xE23B2E, 0x8E1F1A, 0xF58A1F, 0xFFD23F,
        0x2F7BEA, 0x7FD4FF, 0x7A4A21, 0xD9A066, 0x4FBF45, 0x2A7A32, 0xFF7EB6, 0x8B5CD6
    ] as Array<Number>;

    var cachedIds as Array<Number> = [];
    var cachedRuns as Array<Array<Number>> = [];

    function resourceId(id as Number) as ResourceId {
        var ids = [
            Rez.JsonData.Sprite00, Rez.JsonData.Sprite01, Rez.JsonData.Sprite02, Rez.JsonData.Sprite03,
            Rez.JsonData.Sprite04, Rez.JsonData.Sprite05, Rez.JsonData.Sprite06, Rez.JsonData.Sprite07,
            Rez.JsonData.Sprite08, Rez.JsonData.Sprite09, Rez.JsonData.Sprite10, Rez.JsonData.Sprite11,
            Rez.JsonData.Sprite12, Rez.JsonData.Sprite13, Rez.JsonData.Sprite14, Rez.JsonData.Sprite15,
            Rez.JsonData.Sprite16, Rez.JsonData.Sprite17, Rez.JsonData.Sprite18, Rez.JsonData.Sprite19,
            Rez.JsonData.Sprite20, Rez.JsonData.Sprite21, Rez.JsonData.Sprite22, Rez.JsonData.Sprite23
        ] as Array<ResourceId>;
        return ids[id];
    }

    function runsOf(id as Number) as Array<Number> {
        for (var i = 0; i < cachedIds.size(); i++) {
            if (cachedIds[i] == id) {
                return cachedRuns[i];
            }
        }
        if (cachedIds.size() >= MAX_CACHED) {
            cachedIds = cachedIds.slice(1, null);
            cachedRuns = cachedRuns.slice(1, null);
        }
        var runs = WatchUi.loadResource(resourceId(id)) as Array<Number>;
        cachedIds.add(id);
        cachedRuns.add(runs);
        return runs;
    }

    // Upright, centred on (cx, cy)
    function draw(dc as Graphics.Dc, id as Number, cx as Number, cy as Number, scale as Number) as Void {
        var runs = runsOf(id);
        var left = cx - (SIZE * scale) / 2;
        var top = cy - (SIZE * scale) / 2;
        var pos = 0;
        for (var i = 0; i < runs.size(); i++) {
            var length = runs[i] / 16;
            var colour = runs[i] % 16;
            if (colour != 0) {
                dc.setColor(PALETTE[colour], Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(left + (pos % SIZE) * scale, top + (pos / SIZE) * scale, length * scale, scale);
            }
            pos += length;
        }
    }

    // Facing along the track at the given degree. Rotated pixel by pixel with
    // the sine table; mirrored on the lower half so cars never drive on their
    // roofs.
    function drawOnTrack(dc as Graphics.Dc, id as Number, cx as Number, cy as Number, deg as Number, scale as Number) as Void {
        var runs = runsOf(id);
        var sin = TrackLut.sin1000(deg);
        var cos = TrackLut.sin1000(deg + 90);
        var flip = cos < 0 ? -1 : 1;
        var pos = 0;
        for (var i = 0; i < runs.size(); i++) {
            var length = runs[i] / 16;
            var colour = runs[i] % 16;
            if (colour != 0) {
                dc.setColor(PALETTE[colour], Graphics.COLOR_TRANSPARENT);
                // Offsets from the centre in half pixels
                var v = (2 * (pos / SIZE) - 15) * flip;
                for (var k = 0; k < length; k++) {
                    var u = 2 * (pos % SIZE + k) - 15;
                    var x = cx + ((u * cos - v * sin) * scale) / 2000;
                    var y = cy + ((u * sin + v * cos) * scale) / 2000;
                    // One pixel larger, which closes the gaps rotation leaves
                    dc.fillRectangle(x - scale / 2, y - scale / 2, scale + 1, scale + 1);
                }
            }
            pos += length;
        }
    }
}

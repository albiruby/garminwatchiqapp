import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Resource lookup for the 48 sky objects. Nothing is loaded until it is asked for (NFR-002).
module Catalog {
    function name(id as Number) as String {
        var ids = [
            Rez.Strings.N01, Rez.Strings.N02, Rez.Strings.N03, Rez.Strings.N04, Rez.Strings.N05, Rez.Strings.N06,
            Rez.Strings.N07, Rez.Strings.N08, Rez.Strings.N09, Rez.Strings.N10, Rez.Strings.N11, Rez.Strings.N12,
            Rez.Strings.N13, Rez.Strings.N14, Rez.Strings.N15, Rez.Strings.N16, Rez.Strings.N17, Rez.Strings.N18,
            Rez.Strings.N19, Rez.Strings.N20, Rez.Strings.N21, Rez.Strings.N22, Rez.Strings.N23, Rez.Strings.N24,
            Rez.Strings.N25, Rez.Strings.N26, Rez.Strings.N27, Rez.Strings.N28, Rez.Strings.N29, Rez.Strings.N30,
            Rez.Strings.N31, Rez.Strings.N32, Rez.Strings.N33, Rez.Strings.N34, Rez.Strings.N35, Rez.Strings.N36,
            Rez.Strings.N37, Rez.Strings.N38, Rez.Strings.N39, Rez.Strings.N40, Rez.Strings.N41, Rez.Strings.N42,
            Rez.Strings.N43, Rez.Strings.N44, Rez.Strings.N45, Rez.Strings.N46, Rez.Strings.N47, Rez.Strings.N48
        ] as Array<ResourceId>;
        return WatchUi.loadResource(ids[id - 1]) as String;
    }

    function note(id as Number) as String {
        var ids = [
            Rez.Strings.D01, Rez.Strings.D02, Rez.Strings.D03, Rez.Strings.D04, Rez.Strings.D05, Rez.Strings.D06,
            Rez.Strings.D07, Rez.Strings.D08, Rez.Strings.D09, Rez.Strings.D10, Rez.Strings.D11, Rez.Strings.D12,
            Rez.Strings.D13, Rez.Strings.D14, Rez.Strings.D15, Rez.Strings.D16, Rez.Strings.D17, Rez.Strings.D18,
            Rez.Strings.D19, Rez.Strings.D20, Rez.Strings.D21, Rez.Strings.D22, Rez.Strings.D23, Rez.Strings.D24,
            Rez.Strings.D25, Rez.Strings.D26, Rez.Strings.D27, Rez.Strings.D28, Rez.Strings.D29, Rez.Strings.D30,
            Rez.Strings.D31, Rez.Strings.D32, Rez.Strings.D33, Rez.Strings.D34, Rez.Strings.D35, Rez.Strings.D36,
            Rez.Strings.D37, Rez.Strings.D38, Rez.Strings.D39, Rez.Strings.D40, Rez.Strings.D41, Rez.Strings.D42,
            Rez.Strings.D43, Rez.Strings.D44, Rez.Strings.D45, Rez.Strings.D46, Rez.Strings.D47, Rez.Strings.D48
        ] as Array<ResourceId>;
        return WatchUi.loadResource(ids[id - 1]) as String;
    }

    function silhouette(id as Number) as BitmapType {
        var ids = [
            Rez.Drawables.S01, Rez.Drawables.S02, Rez.Drawables.S03, Rez.Drawables.S04, Rez.Drawables.S05, Rez.Drawables.S06,
            Rez.Drawables.S07, Rez.Drawables.S08, Rez.Drawables.S09, Rez.Drawables.S10, Rez.Drawables.S11, Rez.Drawables.S12,
            Rez.Drawables.S13, Rez.Drawables.S14, Rez.Drawables.S15, Rez.Drawables.S16, Rez.Drawables.S17, Rez.Drawables.S18,
            Rez.Drawables.S19, Rez.Drawables.S20, Rez.Drawables.S21, Rez.Drawables.S22, Rez.Drawables.S23, Rez.Drawables.S24,
            Rez.Drawables.S25, Rez.Drawables.S26, Rez.Drawables.S27, Rez.Drawables.S28, Rez.Drawables.S29, Rez.Drawables.S30,
            Rez.Drawables.S31, Rez.Drawables.S32, Rez.Drawables.S33, Rez.Drawables.S34, Rez.Drawables.S35, Rez.Drawables.S36,
            Rez.Drawables.S37, Rez.Drawables.S38, Rez.Drawables.S39, Rez.Drawables.S40, Rez.Drawables.S41, Rez.Drawables.S42,
            Rez.Drawables.S43, Rez.Drawables.S44, Rez.Drawables.S45, Rez.Drawables.S46, Rez.Drawables.S47, Rez.Drawables.S48
        ] as Array<ResourceId>;
        return WatchUi.loadResource(ids[id - 1]) as BitmapType;
    }

    function layerName(layer as Number) as String {
        var ids = [Rez.Strings.Layer1, Rez.Strings.Layer2, Rez.Strings.Layer3, Rez.Strings.Layer4] as Array<ResourceId>;
        return WatchUi.loadResource(ids[layer - 1]) as String;
    }
}

//! Sprites are shared with the Glance.
(:glance)
module Sprites {
    const SIZE = 32;

    function load(id as Number) as BitmapType {
        var ids = [
            Rez.Drawables.O01, Rez.Drawables.O02, Rez.Drawables.O03, Rez.Drawables.O04, Rez.Drawables.O05, Rez.Drawables.O06,
            Rez.Drawables.O07, Rez.Drawables.O08, Rez.Drawables.O09, Rez.Drawables.O10, Rez.Drawables.O11, Rez.Drawables.O12,
            Rez.Drawables.O13, Rez.Drawables.O14, Rez.Drawables.O15, Rez.Drawables.O16, Rez.Drawables.O17, Rez.Drawables.O18,
            Rez.Drawables.O19, Rez.Drawables.O20, Rez.Drawables.O21, Rez.Drawables.O22, Rez.Drawables.O23, Rez.Drawables.O24,
            Rez.Drawables.O25, Rez.Drawables.O26, Rez.Drawables.O27, Rez.Drawables.O28, Rez.Drawables.O29, Rez.Drawables.O30,
            Rez.Drawables.O31, Rez.Drawables.O32, Rez.Drawables.O33, Rez.Drawables.O34, Rez.Drawables.O35, Rez.Drawables.O36,
            Rez.Drawables.O37, Rez.Drawables.O38, Rez.Drawables.O39, Rez.Drawables.O40, Rez.Drawables.O41, Rez.Drawables.O42,
            Rez.Drawables.O43, Rez.Drawables.O44, Rez.Drawables.O45, Rez.Drawables.O46, Rez.Drawables.O47, Rez.Drawables.O48
        ] as Array<ResourceId>;
        return WatchUi.loadResource(ids[id - 1]) as BitmapType;
    }

    //! Draws a 32x32 sprite centered on (x, y), enlarged without blurring the pixels.
    function draw(dc as Dc, bitmap as BitmapType, x as Number, y as Number, scale as Number) as Void {
        var t = new Graphics.AffineTransform();
        t.scale(scale.toFloat(), scale.toFloat());
        var half = SIZE * scale / 2;
        dc.drawBitmap2(x - half, y - half, bitmap, {:transform => t, :filterMode => Graphics.FILTER_MODE_POINT});
    }
}

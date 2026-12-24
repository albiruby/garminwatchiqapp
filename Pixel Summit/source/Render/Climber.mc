import Toybox.Graphics;
import Toybox.Lang;

//! The chosen animal with its gear. Only the sprites in use are loaded.
class Climber {
    const GRID = 24;

    private var _frames as Array<Array<Number>>;
    private var _gear as Array<Array<Number>> = [];

    function initialize(state as ClimbState) {
        _frames = Sprite.animal(state.activeAnimalId);
        for (var slot = 0; slot < GearCatalog.SLOT_COUNT; slot++) {
            if (state.equippedGearIds[slot] >= 0) {
                _gear.add(Sprite.gear(state.equippedGearIds[slot]));
            }
        }
    }

    //! Draws the climber standing on (footX, footY).
    function draw(dc as Graphics.Dc, footX as Number, footY as Number, px as Number, frame as Number) as Void {
        var left = footX - GRID * px / 2;
        var top = footY - GRID * px;
        layer(dc, _frames[frame], left, top, px);
        for (var i = 0; i < _gear.size(); i++) {
            layer(dc, _gear[i], left, top, px);
        }
    }

    private function layer(dc as Graphics.Dc, sprite as Array<Number>, left as Number, top as Number, px as Number) as Void {
        Sprite.draw(dc, sprite, left + sprite[2] * px, top + sprite[3] * px, px);
    }
}

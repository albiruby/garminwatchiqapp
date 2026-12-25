import Toybox.Attention;
import Toybox.Lang;

module Haptics {
    function pulse(enabled as Boolean, strength as Number, ms as Number) as Void {
        if (enabled && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)] as Array<Attention.VibeProfile>);
        }
    }
}

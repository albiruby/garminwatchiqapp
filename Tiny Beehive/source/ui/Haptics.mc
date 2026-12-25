import Toybox.Attention;
import Toybox.Lang;

module Haptics {
    var enabled as Boolean = true;

    function tick() as Void {
        play([new Attention.VibeProfile(30, 35)] as Array<Attention.VibeProfile>);
    }

    function sweet() as Void {
        play([
            new Attention.VibeProfile(40, 60), new Attention.VibeProfile(0, 60),
            new Attention.VibeProfile(70, 120)
        ] as Array<Attention.VibeProfile>);
    }

    function deny() as Void {
        play([
            new Attention.VibeProfile(30, 40), new Attention.VibeProfile(0, 40),
            new Attention.VibeProfile(30, 40)
        ] as Array<Attention.VibeProfile>);
    }

    function play(profile as Array<Attention.VibeProfile>) as Void {
        if (enabled && (Attention has :vibrate)) {
            Attention.vibrate(profile);
        }
    }
}

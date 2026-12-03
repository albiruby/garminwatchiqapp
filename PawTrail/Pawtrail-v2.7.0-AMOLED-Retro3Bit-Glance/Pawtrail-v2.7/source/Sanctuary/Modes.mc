import Toybox.Lang;

// Class constants are instance-scoped in Monkey C; expose shared mode ids as module
// constants so menus/renderers can read them.
module PlayModes {
    const NONE = 0;
    const YARN = 1;
    const LASER = 2;
}

module MiniGameModes {
    const YARN_POP = 0;
    const BOX_HUNT = 1;
    const ZOOMIES = 2;
}

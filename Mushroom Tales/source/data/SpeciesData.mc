import Toybox.Lang;

module SpeciesData {
    // 60 Fantasy Mushroom Species (5 Biomes x 12 Species: 10 Launch + 2 Hidden)
    const NAMES = [
        "MOSSBELL", "ACORN CAP", "LITTLE TOADSTOOL", "DEWDROP CAP", "FERNLING", "LICHEN LANTERN", "BARK BUTTON", "MOSSLING CROWN", "HOLLOW WHISPER", "SUNBEAM CAP", "ELDERSTUMP", "HEARTWOOD SOVEREIGN", "GLOWCAP", "PEBBLE PUFF", "DRIPCAP", "CAVEBELL", "BLUE WISP", "MOON JELLY FUNGUS", "CRYSTAL CAP", "ECHO SHELF", "STARSPORE", "LUMEN VEIL", "DEEPGLOW BLOOM", "ABYSSAL CROWN", "BUBBLECAP", "MARSHBELL", "REED CAP", "PUDDLE PUFF", "MUDSKIRT", "RAINROOT", "FROGSONG CAP", "MISTCAP", "LILY SHELF", "DRIZZLE CROWN", "STORMROOT BLOOM", "TIDECALLER", "EMBERCAP", "AUTUMN PUFF", "LEAFCURL", "CINDER BUTTON", "RUSSET CAP", "FLAME CROWN", "ASHVEIL", "MAPLE SHELF", "SPARKGILL", "HARVEST LANTERN", "INFERNO BLOOM", "PHOENIX CAP", "MOONVEIL", "DUSK PUFF", "SILVERTHREAD", "NIGHTBELL", "PALE WISP", "LUNAR SHELF", "DREAMDUST CAP", "ECLIPSE CAP", "TWILIGHT CROWN", "ASTRAL BLOOM", "VOIDSPORE", "WORLDROOT"
    ];

    const RARITIES = [
        0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3, 4
    ];

    const BIOMES = [
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4
    ];

    const IS_HIDDEN = [
        0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0
    ];

    // 0 = none, 1 = Nocturnal, 2 = Seasonal
    const VARIANT_TYPE = [
        1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0
    ];

    const HABITATS = [
        "MOSS", "BARK", "MOSS", "MOSS", "MOSS", "BARK", "BARK", "MOSS", "STONE", "MOSS", "BARK", "BARK", "CAVE", "STONE", "CAVE", "STONE", "CAVE", "CAVE", "STONE", "STONE", "CAVE", "CAVE", "CAVE", "CAVE", "WATER", "MUD", "WATER", "WATER", "MUD", "MUD", "WATER", "WATER", "WATER", "WATER", "MUD", "WATER", "ASH", "ASH", "BARK", "ASH", "BARK", "ASH", "ASH", "BARK", "ASH", "BARK", "ASH", "ASH", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON", "MOON"
    ];

    const LORES = [
        "A shy bell that rings only when the rain stops.", "Its cap is a tiny acorn that never falls.", "A storybook toadstool with a polite little bow.", "It collects morning dew and glows at dusk.", "A fern that decided to become a mushroom.", "A lantern of lichen that lights the way home.", "A button of bark that holds the forest together.", "A tiny crown for the moss king nobody has met.", "It whispers the names of lost travelers.", "A cap that stores a single sunbeam for winter.", "An elder stump that remembers every footstep.", "The heart of the forest, beating once a year.", "A blue cap that glows brighter when someone is near.", "A puffball that pretends to be a pebble.", "It drips light instead of water.", "A bell that rings in colors, not sounds.", "A wisp of blue that follows curious explorers.", "A soft jelly that hums to the moon.", "Its cap grows in perfect, impossible angles.", "It repeats the last kind word it heard.", "Its spores are tiny stars that only fall at night.", "A veil of light that hides the grotto's deepest door.", "A bloom that only opens where the cave is darkest.", "A crown worn by something that has never seen the sun.", "It blows tiny bubbles to say hello.", "A bell that sounds like a frog's dream.", "A cap that sways with the reeds, even when there is no wind.", "A puffball that lives in a puddle and dreams of the sea.", "A modest cap with a skirt of mud.", "Its roots remember every rain that ever fell.", "It hums along with the frogs after dark.", "A cap made of mist that never quite disappears.", "A shelf of lily-light floating on black water.", "It wears the first drizzle of the season as a crown.", "A bloom that opens only when thunder is close.", "The marsh listens when it calls.", "A warm cap that never burns out.", "A puff of autumn that smells like the last warm day.", "A cap that curls like a leaf avoiding the cold.", "A small button that stays warm for days.", "A russet cap that matches the oldest trees.", "A crown of flame that gives light without heat.", "A veil of ash that hides the grove's quiet heart.", "A shelf of maple light for small forest guests.", "Its gills spark when the wind changes.", "A lantern that ripens with the harvest moon.", "A bloom that burns brightest at the end of autumn.", "It leaves a trail of warm ash and returns every year.", "A veil of moonlight that drifts between the trees.", "A puff that holds the last color of dusk.", "A thread of silver that hums when the moon is full.", "A bell that only rings for those who are awake.", "A pale wisp that guides lost dreams home.", "A shelf of moonstone for the forest's smallest guests.", "A cap that sheds dreamdust when touched.", "A cap that holds a tiny eclipse in its center.", "A crown for the hour between day and night.", "A bloom that maps constellations on its gills.", "A spore from the quiet place between stars.", "The root that holds every forest in its dream."
    ];

    function getDrawableId(speciesIdx as Number) as ResourceId {
        switch (speciesIdx) {
            case 0: return Rez.Drawables.Sp_mossbell;
            case 1: return Rez.Drawables.Sp_acorn_cap;
            case 2: return Rez.Drawables.Sp_little_toadstool;
            case 3: return Rez.Drawables.Sp_dewdrop_cap;
            case 4: return Rez.Drawables.Sp_fernling;
            case 5: return Rez.Drawables.Sp_lichen_lantern;
            case 6: return Rez.Drawables.Sp_bark_button;
            case 7: return Rez.Drawables.Sp_mossling_crown;
            case 8: return Rez.Drawables.Sp_hollow_whisper;
            case 9: return Rez.Drawables.Sp_sunbeam_cap;
            case 10: return Rez.Drawables.Sp_elderstump;
            case 11: return Rez.Drawables.Sp_heartwood_sovereign;
            case 12: return Rez.Drawables.Sp_glowcap;
            case 13: return Rez.Drawables.Sp_pebble_puff;
            case 14: return Rez.Drawables.Sp_dripcap;
            case 15: return Rez.Drawables.Sp_cavebell;
            case 16: return Rez.Drawables.Sp_blue_wisp;
            case 17: return Rez.Drawables.Sp_moon_jelly_fungus;
            case 18: return Rez.Drawables.Sp_crystal_cap;
            case 19: return Rez.Drawables.Sp_echo_shelf;
            case 20: return Rez.Drawables.Sp_starspore;
            case 21: return Rez.Drawables.Sp_lumen_veil;
            case 22: return Rez.Drawables.Sp_deepglow_bloom;
            case 23: return Rez.Drawables.Sp_abyssal_crown;
            case 24: return Rez.Drawables.Sp_bubblecap;
            case 25: return Rez.Drawables.Sp_marshbell;
            case 26: return Rez.Drawables.Sp_reed_cap;
            case 27: return Rez.Drawables.Sp_puddle_puff;
            case 28: return Rez.Drawables.Sp_mudskirt;
            case 29: return Rez.Drawables.Sp_rainroot;
            case 30: return Rez.Drawables.Sp_frogsong_cap;
            case 31: return Rez.Drawables.Sp_mistcap;
            case 32: return Rez.Drawables.Sp_lily_shelf;
            case 33: return Rez.Drawables.Sp_drizzle_crown;
            case 34: return Rez.Drawables.Sp_stormroot_bloom;
            case 35: return Rez.Drawables.Sp_tidecaller;
            case 36: return Rez.Drawables.Sp_embercap;
            case 37: return Rez.Drawables.Sp_autumn_puff;
            case 38: return Rez.Drawables.Sp_leafcurl;
            case 39: return Rez.Drawables.Sp_cinder_button;
            case 40: return Rez.Drawables.Sp_russet_cap;
            case 41: return Rez.Drawables.Sp_flame_crown;
            case 42: return Rez.Drawables.Sp_ashveil;
            case 43: return Rez.Drawables.Sp_maple_shelf;
            case 44: return Rez.Drawables.Sp_sparkgill;
            case 45: return Rez.Drawables.Sp_harvest_lantern;
            case 46: return Rez.Drawables.Sp_inferno_bloom;
            case 47: return Rez.Drawables.Sp_phoenix_cap;
            case 48: return Rez.Drawables.Sp_moonveil;
            case 49: return Rez.Drawables.Sp_dusk_puff;
            case 50: return Rez.Drawables.Sp_silverthread;
            case 51: return Rez.Drawables.Sp_nightbell;
            case 52: return Rez.Drawables.Sp_pale_wisp;
            case 53: return Rez.Drawables.Sp_lunar_shelf;
            case 54: return Rez.Drawables.Sp_dreamdust_cap;
            case 55: return Rez.Drawables.Sp_eclipse_cap;
            case 56: return Rez.Drawables.Sp_twilight_crown;
            case 57: return Rez.Drawables.Sp_astral_bloom;
            case 58: return Rez.Drawables.Sp_voidspore;
            case 59: return Rez.Drawables.Sp_worldroot;
            default: return Rez.Drawables.Sp_mossbell;
        }
    }
}

import Toybox.Lang;
// Generated from docs/CONTENT-BIBLE.md by tools/gen-species.py.
// Authentic pixel art: parallel arrays, no dictionaries.
module SpeciesData {
    const COUNT = 60;
    const NAME = ["Mossbell", "Acorn Cap", "Little Toadstool", "Dewdrop Cap", "Fernling", "Lichen Lantern", "Bark Button", "Mossling Crown", "Hollow Whisper", "Sunbeam Cap", "Elderstump", "Heartwood Sovereign", "Glowcap", "Pebble Puff", "Dripcap", "Cavebell", "Blue Wisp", "Moon Jelly Fungus", "Crystal Cap", "Echo Shelf", "Starspore", "Lumen Veil", "Deepglow Bloom", "Abyssal Crown", "Bubblecap", "Marshbell", "Reed Cap", "Puddle Puff", "Mudskirt", "Rainroot", "Frogsong Cap", "Mistcap", "Lily Shelf", "Drizzle Crown", "Stormroot Bloom", "Tidecaller", "Embercap", "Autumn Puff", "Leafcurl", "Cinder Button", "Russet Cap", "Flame Crown", "Ashveil", "Maple Shelf", "Sparkgill", "Harvest Lantern", "Inferno Bloom", "Phoenix Cap", "Moonveil", "Dusk Puff", "Silverthread", "Nightbell", "Pale Wisp", "Lunar Shelf", "Dreamdust Cap", "Eclipse Cap", "Twilight Crown", "Astral Bloom", "Voidspore", "Worldroot"];

    const BIOME = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4];

    const RARITY = [0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3, 4];

    const CAP = [0, 1, 1, 3, 2, 7, 3, 8, 9, 3, 4, 8, 1, 6, 0, 0, 9, 6, 2, 4, 8, 9, 5, 8, 1, 0, 2, 6, 3, 4, 1, 9, 4, 8, 5, 8, 1, 6, 3, 3, 1, 8, 9, 4, 2, 7, 5, 8, 9, 6, 2, 0, 9, 4, 1, 3, 8, 5, 6, 8];

    const STEM = [1, 0, 0, 1, 1, 0, 5, 1, 1, 0, 5, 4, 0, 5, 1, 0, 5, 1, 0, 5, 1, 5, 4, 4, 0, 1, 0, 5, 1, 4, 1, 5, 5, 0, 4, 4, 0, 5, 1, 5, 1, 0, 5, 5, 1, 0, 4, 4, 5, 5, 1, 0, 5, 5, 1, 0, 1, 4, 5, 4];

    const HAB = [0, 1, 0, 0, 0, 1, 1, 0, 2, 0, 1, 1, 3, 2, 3, 2, 3, 3, 2, 2, 3, 3, 3, 3, 4, 5, 4, 4, 5, 5, 4, 4, 4, 4, 5, 4, 6, 6, 1, 6, 1, 6, 6, 1, 6, 1, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7];

    const DISC = [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6];

    const VAR = [1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0];

    const LAUNCH = [0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0];

    const PAL = [
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF735A, 0xFFF1C2, 0x38CDBB],
        [0xFF735A, 0xFFF1C2, 0x38CDBB],
        [0xFF735A, 0xFFF1C2, 0x38CDBB],
        [0xFF8166, 0xFFF1C2, 0x9862E8],
        [0xFF8166, 0xFFF1C2, 0x9862E8],
        [0xFF8F71, 0xFFF1C2, 0xFFC83D],
        [0xFF9D7D, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0xA270E4, 0xFFF1C2, 0x38CDBB],
        [0xA270E4, 0xFFF1C2, 0x38CDBB],
        [0xA270E4, 0xFFF1C2, 0x38CDBB],
        [0xAC7EE0, 0xFFF1C2, 0x9862E8],
        [0xAC7EE0, 0xFFF1C2, 0x9862E8],
        [0xB68CDC, 0xFFF1C2, 0xFFC83D],
        [0xC19BD8, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF654F, 0xFFF1C2, 0x38CDBB],
        [0xFF735A, 0xFFF1C2, 0x38CDBB],
        [0xFF735A, 0xFFF1C2, 0x38CDBB],
        [0xFF735A, 0xFFF1C2, 0x38CDBB],
        [0xFF8166, 0xFFF1C2, 0x9862E8],
        [0xFF8166, 0xFFF1C2, 0x9862E8],
        [0xFF8F71, 0xFFF1C2, 0xFFC83D],
        [0xFF9D7D, 0xFFF1C2, 0x38CDBB],
        [0xFFC83D, 0xFFF1C2, 0x38CDBB],
        [0xFFC83D, 0xFFF1C2, 0x38CDBB],
        [0xFFC83D, 0xFFF1C2, 0x38CDBB],
        [0xFFC83D, 0xFFF1C2, 0x38CDBB],
        [0xFFC83D, 0xFFF1C2, 0x38CDBB],
        [0xFFCC4A, 0xFFF1C2, 0x38CDBB],
        [0xFFCC4A, 0xFFF1C2, 0x38CDBB],
        [0xFFCC4A, 0xFFF1C2, 0x38CDBB],
        [0xFFD057, 0xFFF1C2, 0x9862E8],
        [0xFFD057, 0xFFF1C2, 0x9862E8],
        [0xFFD464, 0xFFF1C2, 0xFFC83D],
        [0xFFD872, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0x9862E8, 0xFFF1C2, 0x38CDBB],
        [0xA270E4, 0xFFF1C2, 0x38CDBB],
        [0xA270E4, 0xFFF1C2, 0x38CDBB],
        [0xA270E4, 0xFFF1C2, 0x38CDBB],
        [0xAC7EE0, 0xFFF1C2, 0x9862E8],
        [0xAC7EE0, 0xFFF1C2, 0x9862E8],
        [0xB68CDC, 0xFFF1C2, 0xFFC83D],
        [0xB68CDC, 0xFFF1C2, 0xFFC83D],
        [0xC19BD8, 0xFFF1C2, 0x38CDBB]
    ];
    const LORE = ["A shy bell that rings only when the rain stops.", "Its cap is a tiny acorn that never falls.", "A storybook toadstool with a polite little bow.", "It collects morning dew and glows at dusk.", "A fern that decided to become a mushroom.", "A lantern of lichen that lights the way home.", "A button of bark that holds the forest together.", "A tiny crown for the moss king nobody has met.", "It whispers the names of lost travelers.", "A cap that stores a single sunbeam for winter.", "An elder stump that remembers every footstep.", "The heart of the forest, beating once a year.", "A blue cap that glows brighter when someone is near.", "A puffball that pretends to be a pebble.", "It drips light instead of water.", "A bell that rings in colors, not sounds.", "A wisp of blue that follows curious explorers.", "A soft jelly that hums to the moon.", "Its cap grows in perfect, impossible angles.", "It repeats the last kind word it heard.", "Its spores are tiny stars that only fall at night.", "A veil of light that hides the grotto's deepest door.", "A bloom that only opens where the cave is darkest.", "A crown worn by something that has never seen the sun.", "It blows tiny bubbles to say hello.", "A bell that sounds like a frog's dream.", "A cap that sways with the reeds, even when there is no wind.", "A puffball that lives in a puddle and dreams of the sea.", "A modest cap with a skirt of mud.", "Its roots remember every rain that ever fell.", "It hums along with the frogs after dark.", "A cap made of mist that never quite disappears.", "A shelf of lily-light floating on black water.", "It wears the first drizzle of the season as a crown.", "A bloom that opens only when thunder is close.", "The marsh listens when it calls.", "A warm cap that never burns out.", "A puff of autumn that smells like the last warm day.", "A cap that curls like a leaf avoiding the cold.", "A small button that stays warm for days.", "A russet cap that matches the oldest trees.", "A crown of flame that gives light without heat.", "A veil of ash that hides the grove's quiet heart.", "A shelf of maple light for small forest guests.", "Its gills spark when the wind changes.", "A lantern that ripens with the harvest moon.", "A bloom that burns brightest at the end of autumn.", "It leaves a trail of warm ash and returns every year.", "A veil of moonlight that drifts between the trees.", "A puff that holds the last color of dusk.", "A thread of silver that hums when the moon is full.", "A bell that only rings for those who are awake.", "A pale wisp that guides lost dreams home.", "A shelf of moonstone for the forest's smallest guests.", "A cap that sheds dreamdust when touched.", "A cap that holds a tiny eclipse in its center.", "A crown for the hour between day and night.", "A bloom that maps constellations on its gills.", "A spore from the quiet place between stars.", "The root that holds every forest in its dream."];

    function pool(biome as Number, launchOnly as Boolean) as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < COUNT; i++) {
            if (BIOME[i] == biome && (!launchOnly || LAUNCH[i] == 0)) { out.add(i); }
        }
        return out;
    }
    function countLaunch() as Number {
        var n = 0;
        for (var i = 0; i < COUNT; i++) { if (LAUNCH[i] == 0) { n++; } }
        return n;
    }
}

import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Complete catalog for Build Mode (16 furniture items, 6 room themes, 3 art styles),
// 33 Trophies, and 15 Auto-Computed Yearly Events.
module ContentCatalog {
    // 16 Cat Furniture Items for Build Mode
    const FURNITURE_NAMES = [
        "Plush Cushion", "Scratching Post", "Mini Cat Tree", "Fish Lamp",
        "Sun Potted Plant", "Yarn Basket", "Cozy Cat Bed", "Cardboard Box",
        "Window Hammock", "Bookshelf Perch", "Play Tunnel", "Feather Tower",
        "Warm Tea Table", "Fairy Lights", "Cactus Scratcher", "Golden Throne"
    ];

    const FURNITURE_COSTS = [
        0, 0, 0, 45,
        55, 65, 80, 40,
        110, 130, 145, 160,
        180, 210, 240, 450
    ];

    // 6 Room Themes: [name, wallTop, wallBot, floorLight, floorDark, rugMain, rugBorder]
    const THEME_NAMES = [
        "Warm Oak", "Sage Sunroom", "Midnight Attic",
        "Pine Cabin", "Neon Rooftop", "Sakura Lounge"
    ];

    const THEME_COLORS = [
        [0xE6CCA8, 0xD4B288, 0xB8824D, 0x996535, 0xC45A3B, 0xF0C25B], // Warm Oak
        [0xC7DEC4, 0xA8C7A5, 0xC29663, 0xA37949, 0xD97D48, 0xF5D67B], // Sage Sunroom
        [0x3E3557, 0x2B2440, 0x5E473B, 0x453228, 0x7D4273, 0xE6B85C], // Midnight Attic
        [0xB58E69, 0x96704D, 0x7A5436, 0x5E3E24, 0x9E3B3B, 0xE8D4A2], // Pine Cabin
        [0x242A42, 0x181C2E, 0x3D4359, 0x2B3042, 0x3E8A9E, 0xFF6EC7], // Neon Rooftop
        [0xF2D4DC, 0xE3B6C3, 0xC99873, 0xA87A56, 0xD16B86, 0xFFE394]  // Sakura Lounge
    ];

    // 3 Art Styles
    const STYLE_NAMES = [
        "Cozy 16-Bit", "Warm Retro", "Midnight AMOLED"
    ];

    // 33 Trophies
    const TROPHY_NAMES = [
        "First Friend", "Trio of Paws", "Cozy Half-Dozen", "Full House (12)",
        "Cat Spotter (5)", "Cat Collector (12)", "Breed Expert (24)", "Master CatDex (36)",
        "First Bowl", "Chef Whiskers (20)", "Grand Feast (100)", "First Brush",
        "Silky Coats (25)", "First Playtime", "Toy Champion (25)", "Mini-Game Rookie",
        "Arcade Cat (10)", "Arcade Legend (30)", "First Unboxing", "Carrier Pro (10)",
        "First Kitten Born", "Sanctuary Lineage", "3K Step Stroll", "8K Daily Walker",
        "12K Trail Blazer", "5K Weekly Runner", "20K Ultra Paws", "Iron Strength (30m)",
        "Coin Hoarder (500)", "Golden Sanctuary", "League Contender", "All 5 Habitats",
        "Zoomies Champion"
    ];

    // 15 Auto-Computed Yearly Events: [name, month(1..12), startDay, endDay, bonusLabel]
    const EVENT_NAMES = [
        "New Year Purr", "Lunar Cat Fest", "Valentine Paws", "Spring Bloom",
        "Earth Paws Day", "Golden Sunbeam", "Mid-Year Zoomies", "Summer Nap Fest",
        "Independence Paws", "Harvest Moon", "Spooky Black Cat", "Cozy Autumn",
        "Frosty Whiskers", "Winter Yarn Fest", "Year-End Gala"
    ];

    const EVENT_MONTHS = [1, 2, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 12, 12];
    const EVENT_START  = [1, 1, 12, 18, 18, 15, 15, 15, 14, 15, 24, 15, 1, 18, 28];
    const EVENT_END    = [10, 10, 20, 30, 28, 30, 28, 28, 24, 28, 31, 28, 12, 26, 31];

    function getActiveEventIndex() as Number {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var m = info.month;
        var d = info.day;
        for (var i = 0; i < 15; i++) {
            if ((EVENT_MONTHS[i] as Number) == m && d >= (EVENT_START[i] as Number) && d <= (EVENT_END[i] as Number)) {
                return i;
            }
        }
        return -1;
    }

    function getActiveEventName() as String or Null {
        var idx = getActiveEventIndex();
        if (idx >= 0) {
            return EVENT_NAMES[idx] as String;
        }
        return null;
    }
}

import Toybox.Lang;

module ItemData {
    // ---- Equipment: passive, always active when owned ------------------------
    const EQUIP_COUNT = 4;
    const EQUIP_NAME = ["Lantern", "Specimen Basket", "Field Compass", "Magnifying Glass"];
    const EQUIP_DESC = [
        "Variant +15%",
        "Ticket cap 5 to 7",
        "Biome unlock hints",
        "Rare weight +10"
    ];
    const EQUIP_PRICE = [250, 300, 400, 600];

    // ---- Garden decorations: cosmetic, auto-placed when bought ---------------
    const DECOR_COUNT = 20;
    const DECOR_NAME = [
        "Moss Carpet", "Stone Lantern", "Twisted Root", "Glow Fern", "Mushroom Ring",
        "Fallen Log", "Crystal Cluster", "Spore Fountain", "Root Arch", "Moonstone",
        "Ember Brazier", "Mist Pool", "Ancient Stump", "Lantern Tree", "Marsh Reed",
        "Ash Cairn", "Silver Web", "Glowcap Cluster", "Heartwood Idol", "Worldroot Shard"
    ];
    const DECOR_PRICE = [40, 60, 50, 80, 90, 70, 120, 150, 130, 180,
                         160, 140, 200, 220, 110, 170, 190, 210, 250, 250];

    // Garden positions in 390 x 390 coordinates. Each owned piece is drawn once.
    const DECOR_X = [90, 315, 60, 330, 160, 250, 320, 70, 195, 330,
                     60, 130, 95, 300, 170, 210, 75, 305, 225, 335];
    const DECOR_Y = [275, 275, 245, 245, 280, 280, 205, 195, 165, 220,
                     215, 255, 205, 155, 270, 275, 260, 270, 215, 260];
}

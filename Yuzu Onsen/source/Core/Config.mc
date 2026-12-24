import Toybox.Lang;

// Every balancing number lives here so tuning never touches game logic (RISK-004).
(:glance)
module Config {
    // Economy
    const STEPS_PER_YUZU = 100;
    const START_YUZU = 30;
    const START_SNACKS = [3, 1, 0, 0];
    const MAX_YUZU = 999999;
    const MAX_STOCK = 99;
    const BREATHE_REWARD = 5;
    const BREATHE_REWARDS_PER_DAY = 3;

    // Prices, in SnackData / DecorData / ThemeData order
    const SNACK_PRICE = [5, 8, 10, 12];
    const DECOR_PRICE = [60, 40, 90, 120, 100, 160, 260, 150, 110, 200];
    const THEME_PRICE = [0, 300, 450];

    // Water: fully warm after a toss or a refill, no steam left after 6 hours
    const WARM_SECS = 21600;

    // Visitors
    const SPAWN_SECS = 1800;
    const SNACK_SECS = 7200;
    const UNSEEN_BOOST = 3;
    const SECOND_GUEST_PCT = 75;

    // Familiarity stamps by visit count, and what each one pays
    const STAMP_AT = [1, 5, 15, 40];
    const STAMP_YUZU = [0, 10, 25, 60];

    // Guestbook milestones by guests met, and what each one pays
    const BOOK_AT = [9, 18, 27, 36];
    const BOOK_YUZU = [25, 50, 75, 200];

    // Onsen rank never ends: rank r is reached at 5 * r * (r + 1) total visits
    const RANK_STEP = 5;
    const RANK_YUZU_MAX = 100;

    // Biometrics: a gentle nudge, never a health reading
    const STRESS_HIGH = 60;
    const BODY_BATTERY_LOW = 25;

    // Animation
    const FRAME_MS = 200;
}

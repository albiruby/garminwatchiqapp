// Screenshot mode. tools/capture.ps1 rewrites ON and SCREEN while it runs and
// always restores ON = false. No real save is touched when ON is true.
module Preview {
    const ON = false;
    const SCREEN = 0;   // 0 forest, 1 dex, 2 gear, 3 biomes, 4 settings,
                              // 5 quick, 6 pick, 7 card, 8 onboarding, 9 menu
}

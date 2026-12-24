import Toybox.Lang;

//! 12 turnamen Mini Olympics (FR-003). Turnamen dibuka berurutan.
//! Angka dan namanya didokumentasikan di docs/FASE-0.md.
module OlympicsLogic {

    const TOURNAMENT_COUNT = 12;
    const NONE = -1;

    //! Syarat minimum [Cardio, Power, Agility].
    const REQUIREMENTS as Array<Array<Number>> = [
        [10, 10, 10],
        [40, 20, 30],
        [60, 70, 50],
        [110, 90, 90],
        [170, 130, 130],
        [240, 170, 190],
        [310, 260, 250],
        [400, 330, 320],
        [540, 400, 400],
        [650, 530, 500],
        [800, 650, 630],
        [1000, 800, 800]
    ] as Array<Array<Number>>;

    const REWARD_COINS as Array<Number> =
        [50, 60, 70, 80, 100, 120, 140, 160, 180, 200, 250, 400] as Array<Number>;

    //! Turnamen berikutnya yang medalinya belum dimiliki, atau NONE bila semua sudah.
    function nextTournament(store as StorageManager) as Number {
        for (var i = 0; i < TOURNAMENT_COUNT; i++) {
            if (!store.hasMedal(i)) {
                return i;
            }
        }
        return NONE;
    }

    //! XP yang masih kurang untuk satu turnamen: [Cardio, Power, Agility].
    function missingXp(store as StorageManager, index as Number) as Array<Number> {
        var required = REQUIREMENTS[index];
        return [
            shortfall(required[0], store.cardioXp),
            shortfall(required[1], store.powerXp),
            shortfall(required[2], store.agilityXp)
        ] as Array<Number>;
    }

    function canCompete(store as StorageManager) as Boolean {
        var index = nextTournament(store);
        if (index == NONE) {
            return false;
        }
        var missing = missingXp(store, index);
        return missing[0] == 0 && missing[1] == 0 && missing[2] == 0;
    }

    //! Ikuti turnamen berikutnya. Mengembalikan indeks medali yang dimenangkan,
    //! atau NONE bila syarat belum terpenuhi atau hasilnya gagal disimpan.
    function compete(store as StorageManager) as Number {
        if (!canCompete(store)) {
            return NONE;
        }
        var index = nextTournament(store);
        store.addMedal(index);
        store.quackCoins += REWARD_COINS[index];
        if (!store.save()) {
            store.load();
            return NONE;
        }
        return index;
    }

    function medalCount(store as StorageManager) as Number {
        var count = 0;
        for (var i = 0; i < TOURNAMENT_COUNT; i++) {
            if (store.hasMedal(i)) {
                count++;
            }
        }
        return count;
    }

    function shortfall(required as Number, current as Number) as Number {
        return required > current ? required - current : 0;
    }
}

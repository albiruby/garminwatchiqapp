import Toybox.Lang;
import Toybox.WatchUi;

module SwimMenus {

    // =========================================================================
    // 1. PRE-START SETUP MENU
    // =========================================================================
    public function pushPreStartMenu(ctrl as SwimSessionController) as Void {
        var menu = new WatchUi.Menu2({ :title => "LanePilot Setup" });

        menu.addItem(new WatchUi.MenuItem(
            "Workout",
            WorkoutParser.getPresetTitle(StorageManager.getActivePresetIdx()),
            :menu_preset,
            null
        ));
        menu.addItem(new WatchUi.MenuItem(
            "Pool Length",
            StorageManager.getPoolLengthLabel(),
            :menu_pool,
            null
        ));
        menu.addItem(new WatchUi.MenuItem(
            "Quick Builder",
            formatQuickBuilderSub(StorageManager.loadQuickBuilder()),
            :menu_qb,
            null
        ));
        menu.addItem(new WatchUi.ToggleMenuItem(
            "Touch Lock",
            { :enabled => "Locked in water", :disabled => "Touch active" },
            :menu_lock,
            StorageManager.isAutoTouchLockEnabled(),
            null
        ));
        menu.addItem(new WatchUi.ToggleMenuItem(
            "Alerts",
            { :enabled => "Vibe + Tone ON", :disabled => "Silent" },
            :menu_alerts,
            StorageManager.isAlertsEnabled(),
            null
        ));

        WatchUi.pushView(menu, new PreStartMenuDelegate(ctrl), WatchUi.SLIDE_UP);
    }

    function formatQuickBuilderSub(cfg as SwimModels.QuickBuilderConfig) as String {
        return cfg.reps + "x" + cfg.repDistance + "m • R" + cfg.restSeconds + "s";
    }

    class PreStartMenuDelegate extends WatchUi.Menu2InputDelegate {
        private var _ctrl as SwimSessionController;

        public function initialize(ctrl as SwimSessionController) {
            Menu2InputDelegate.initialize();
            _ctrl = ctrl;
        }

        public function onSelect(item as WatchUi.MenuItem) as Void {
            var id = item.getId();
            if (id == :menu_preset) {
                pushPresetMenu(_ctrl);
            } else if (id == :menu_pool) {
                var nextCode = (StorageManager.getPoolLengthCode() + 1) % 4;
                StorageManager.setPoolLengthCode(nextCode);
                item.setSubLabel(StorageManager.getPoolLengthLabel());
                _ctrl.reloadPlan();
            } else if (id == :menu_qb) {
                pushQuickBuilderMenu(_ctrl);
            } else if (id == :menu_lock && item instanceof WatchUi.ToggleMenuItem) {
                StorageManager.setAutoTouchLockEnabled((item as WatchUi.ToggleMenuItem).isEnabled());
                _ctrl.reloadPlan();
            } else if (id == :menu_alerts && item instanceof WatchUi.ToggleMenuItem) {
                StorageManager.setAlertsEnabled((item as WatchUi.ToggleMenuItem).isEnabled());
            }
        }

        public function onBack() as Void {
            _ctrl.reloadPlan();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }

    // =========================================================================
    // 2. WORKOUT PRESET PICKER
    // =========================================================================
    public function pushPresetMenu(ctrl as SwimSessionController) as Void {
        var menu = new WatchUi.Menu2({ :title => "Select Workout" });
        menu.addItem(new WatchUi.MenuItem("8x100m FREE", "WU+8x100+CD • 1200m", 0, null));
        menu.addItem(new WatchUi.MenuItem("CSS 6x200m", "WU+6x200+CD • 1600m", 1, null));
        menu.addItem(new WatchUi.MenuItem("Speed & Drill", "4x50 Kick + 8x50 • 900m", 2, null));
        menu.addItem(new WatchUi.MenuItem("Pyramid 1500m", "100-200-300-200-100", 3, null));
        menu.addItem(new WatchUi.MenuItem("Custom (Phone)", StorageManager.getCustomWorkoutName(), 4, null));
        menu.addItem(new WatchUi.MenuItem("Quick Builder", formatQuickBuilderSub(StorageManager.loadQuickBuilder()), 5, null));

        WatchUi.pushView(menu, new PresetPickerDelegate(ctrl), WatchUi.SLIDE_LEFT);
    }

    class PresetPickerDelegate extends WatchUi.Menu2InputDelegate {
        private var _ctrl as SwimSessionController;

        public function initialize(ctrl as SwimSessionController) {
            Menu2InputDelegate.initialize();
            _ctrl = ctrl;
        }

        public function onSelect(item as WatchUi.MenuItem) as Void {
            var id = item.getId();
            if (id instanceof Number) {
                StorageManager.setActivePresetIdx(id as Number);
                _ctrl.reloadPlan();
            }
            // Return to Pre-Start screen
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }

        public function onBack() as Void {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }

    // =========================================================================
    // 3. ON-WATCH QUICK BUILDER MENU
    // =========================================================================
    public function pushQuickBuilderMenu(ctrl as SwimSessionController) as Void {
        var cfg = StorageManager.loadQuickBuilder();
        var menu = new WatchUi.Menu2({ :title => "Quick Builder" });

        menu.addItem(new WatchUi.MenuItem("Repetitions", cfg.reps.toString() + " sets", :qb_reps, null));
        menu.addItem(new WatchUi.MenuItem("Distance / Rep", cfg.repDistance.toString() + " m", :qb_dist, null));
        menu.addItem(new WatchUi.MenuItem("Rest Time", cfg.restSeconds.toString() + " sec", :qb_rest, null));
        menu.addItem(new WatchUi.ToggleMenuItem(
            "WU + CD (200m)",
            { :enabled => "Included (+400m)", :disabled => "Main set only" },
            :qb_wucd,
            cfg.includeWuCd,
            null
        ));
        menu.addItem(new WatchUi.MenuItem("Use This Workout", "Activate Quick Builder", :qb_apply, null));

        WatchUi.pushView(menu, new QuickBuilderDelegate(ctrl, cfg), WatchUi.SLIDE_LEFT);
    }

    class QuickBuilderDelegate extends WatchUi.Menu2InputDelegate {
        private var _ctrl as SwimSessionController;
        private var _cfg as SwimModels.QuickBuilderConfig;

        public function initialize(ctrl as SwimSessionController, cfg as SwimModels.QuickBuilderConfig) {
            Menu2InputDelegate.initialize();
            _ctrl = ctrl;
            _cfg = cfg;
        }

        public function onSelect(item as WatchUi.MenuItem) as Void {
            var id = item.getId();
            if (id == :qb_reps) {
                var repOpts = [4, 6, 8, 10, 12, 16, 20] as Array<Number>;
                _cfg.reps = nextOption(repOpts, _cfg.reps);
                item.setSubLabel(_cfg.reps.toString() + " sets");
                StorageManager.saveQuickBuilder(_cfg);
            } else if (id == :qb_dist) {
                var distOpts = [25, 50, 100, 150, 200, 300, 400] as Array<Number>;
                _cfg.repDistance = nextOption(distOpts, _cfg.repDistance);
                item.setSubLabel(_cfg.repDistance.toString() + " m");
                StorageManager.saveQuickBuilder(_cfg);
            } else if (id == :qb_rest) {
                var restOpts = [0, 10, 15, 20, 25, 30, 45, 60] as Array<Number>;
                _cfg.restSeconds = nextOption(restOpts, _cfg.restSeconds);
                item.setSubLabel(_cfg.restSeconds.toString() + " sec");
                StorageManager.saveQuickBuilder(_cfg);
            } else if (id == :qb_wucd && item instanceof WatchUi.ToggleMenuItem) {
                _cfg.includeWuCd = (item as WatchUi.ToggleMenuItem).isEnabled();
                StorageManager.saveQuickBuilder(_cfg);
            } else if (id == :qb_apply) {
                StorageManager.saveQuickBuilder(_cfg);
                StorageManager.setActivePresetIdx(5);
                _ctrl.reloadPlan();
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
                WatchUi.popView(WatchUi.SLIDE_DOWN);
            }
        }

        public function onBack() as Void {
            StorageManager.saveQuickBuilder(_cfg);
            _ctrl.reloadPlan();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }

        private function nextOption(opts as Array<Number>, cur as Number) as Number {
            for (var i = 0; i < opts.size(); i++) {
                if (opts[i] == cur) {
                    return opts[(i + 1) % opts.size()];
                }
            }
            return opts[0];
        }
    }

    // =========================================================================
    // 4. PAUSE / SAVE / DISCARD MENU
    // =========================================================================
    public function pushPauseMenu(ctrl as SwimSessionController) as Void {
        var menu = new WatchUi.Menu2({ :title => "Swim Paused" });
        menu.addItem(new WatchUi.MenuItem("Resume", "Continue workout", :act_resume, null));
        menu.addItem(new WatchUi.MenuItem("Save Swim", "Save FIT to Garmin Connect", :act_save, null));
        menu.addItem(new WatchUi.MenuItem("Discard", "Delete current session", :act_discard, null));

        WatchUi.pushView(menu, new PauseMenuDelegate(ctrl), WatchUi.SLIDE_UP);
    }

    class PauseMenuDelegate extends WatchUi.Menu2InputDelegate {
        private var _ctrl as SwimSessionController;

        public function initialize(ctrl as SwimSessionController) {
            Menu2InputDelegate.initialize();
            _ctrl = ctrl;
        }

        public function onSelect(item as WatchUi.MenuItem) as Void {
            var id = item.getId();
            if (id == :act_resume) {
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                _ctrl.resumeWorkout();
            } else if (id == :act_save) {
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                _ctrl.saveAndFinish();
            } else if (id == :act_discard) {
                var confirm = new WatchUi.Confirmation("Discard Swim?");
                WatchUi.pushView(confirm, new DiscardConfirmDelegate(_ctrl), WatchUi.SLIDE_IMMEDIATE);
            }
        }

        public function onBack() as Void {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _ctrl.resumeWorkout();
        }
    }

    class DiscardConfirmDelegate extends WatchUi.ConfirmationDelegate {
        private var _ctrl as SwimSessionController;

        public function initialize(ctrl as SwimSessionController) {
            ConfirmationDelegate.initialize();
            _ctrl = ctrl;
        }

        public function onResponse(response as WatchUi.Confirm) as Boolean {
            if (response == WatchUi.CONFIRM_YES) {
                // Pop pause menu and reset session
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                _ctrl.discardAndReset();
            }
            return true;
        }
    }
}

import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// SCR-01: bola salju penuh dengan animasi partikel.
class GlobeView extends WatchUi.View {
    // 180 ms = ~5,5 FPS (NFR-001).
    const TICK_MS = 180;
    const TOAST_TICKS = 11;

    public var state as GameState;
    private var _renderer as GlobeRenderer?;
    private var _physics as ParticlePhysics?;
    private var _sceneRef as BufferedBitmapReference?;
    private var _particle as Number = 0;
    private var _timer as Timer.Timer;
    private var _running as Boolean = false;
    private var _toast as String = "";
    private var _toastTicks as Number = 0;
    private var _small as FontResource?;
    private var _shakeLabel as String = "";

    function initialize(gameState as GameState) {
        View.initialize();
        state = gameState;
        _timer = new Timer.Timer();
    }

    function onLayout(dc as Dc) as Void {
        var w = dc.getWidth();
        var renderer = new GlobeRenderer(w / 2, (w * 0.445).toNumber(), (w * 0.435).toNumber());
        _renderer = renderer;
        _physics = new ParticlePhysics(renderer.particleLimit(), renderer.floorTop(), renderer.floorBottom());
        _small = WatchUi.loadResource(Rez.Fonts.PixelSmall) as FontResource;
        _shakeLabel = WatchUi.loadResource(Rez.Strings.Shake) as String;
    }

    function onShow() as Void {
        var earned = state.claimSteps(StepEconomy.currentSteps(), StepEconomy.today());
        if (earned > 0) {
            showToast("+" + earned);
        }
        _sceneRef = null;
        var physics = _physics;
        if (_toastTicks > 0 || (physics != null && physics.isMoving())) {
            startTimer();
        }
    }

    // NFR-003: tidak ada timer yang hidup di luar layar ini.
    function onHide() as Void {
        stopTimer();
        _sceneRef = null;
    }

    function shake() as Void {
        var physics = _physics;
        if (physics == null) {
            return;
        }
        physics.shake();
        if (state.hapticEnabled && (Attention has :vibrate)) {
            Attention.vibrate([new Attention.VibeProfile(35, 70)]);
        }
        startTimer();
        WatchUi.requestUpdate();
    }

    function cycleTheme(direction as Number) as Void {
        state.cycleTheme(direction);
        _sceneRef = null;
        showToast(ThemeCatalog.name(state.activeThemeId));
        startTimer();
        WatchUi.requestUpdate();
    }

    private function showToast(text as String) as Void {
        _toast = text;
        _toastTicks = TOAST_TICKS;
    }

    private function startTimer() as Void {
        if (!_running) {
            _running = true;
            _timer.start(method(:onTick), TICK_MS, true);
        }
    }

    private function stopTimer() as Void {
        if (_running) {
            _running = false;
            _timer.stop();
        }
    }

    function onTick() as Void {
        var physics = _physics;
        var moving = physics != null && physics.step();
        if (_toastTicks > 0) {
            _toastTicks--;
        }
        // BR-002: berhenti begitu partikel mengendap dan toast hilang.
        if (!moving && _toastTicks == 0) {
            stopTimer();
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var renderer = _renderer;
        var physics = _physics;
        var font = _small;
        if (renderer == null || physics == null || font == null) {
            return;
        }
        var ref = _sceneRef;
        var scene = ref != null ? ref.get() : null;
        if (scene == null) {
            scene = renderScene(renderer, dc.getWidth(), dc.getHeight(), font);
        }
        dc.drawBitmap(0, 0, scene as BufferedBitmap);
        renderer.drawParticles(dc, physics, _particle);
        renderer.drawGlass(dc);
        if (_toastTicks > 0) {
            drawToast(dc, font);
        }
    }

    // Bagian statis digambar sekali ke buffer. Data figurin langsung dilepas
    // setelahnya, jadi tidak pernah ada dua figurin di RAM (NFR-002).
    private function renderScene(renderer as GlobeRenderer, w as Number, h as Number, font as FontResource) as BufferedBitmap {
        _sceneRef = null;
        var ref = Graphics.createBufferedBitmap({:width => w, :height => h});
        var bitmap = ref.get() as BufferedBitmap;
        var dc = bitmap.getDc();
        var theme = new ThemeScene(state.activeThemeId);
        var hour = System.getClockTime().hour;
        var night = state.autoTimeSkyEnabled && theme.autoSky && (hour < 6 || hour >= 18);
        _particle = state.customParticleId >= 0 ? state.customParticleId : theme.particle;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        renderer.drawScene(dc, theme, night, false);
        renderer.drawBase(dc, state.customBaseId >= 0 ? state.customBaseId : theme.base);
        drawBaseText(dc, renderer, font, w);
        _sceneRef = ref;
        return bitmap;
    }

    // Saldo di kiri dan tombol Shake di kanan alas.
    private function drawBaseText(dc as Dc, renderer as GlobeRenderer, font as FontResource, w as Number) as Void {
        var y = (w * 0.445).toNumber() + renderer.baseTop() + 6 + (w * 0.435).toNumber() / 8;
        var buttonWidth = dc.getTextWidthInPixels(_shakeLabel, font) + 14;
        var buttonLeft = w / 2 + 4;
        dc.setColor(0xFFF4E3, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(buttonLeft, y - 13, buttonWidth, 26);
        dc.setColor(0x3A2418, Graphics.COLOR_TRANSPARENT);
        dc.drawText(buttonLeft + buttonWidth / 2, y, font, _shakeLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2 - 8, y, font, state.starflakes.toString(), Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        StarflakeIcon.draw(dc, w / 2 - 20 - dc.getTextWidthInPixels(state.starflakes.toString(), font), y);
    }

    private function drawToast(dc as Dc, font as FontResource) as Void {
        var w = dc.getWidth();
        var y = (w * 0.17).toNumber();
        var width = dc.getTextWidthInPixels(_toast, font) + 20;
        dc.setColor(0x0B1026, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(w / 2 - width / 2, y - 17, width, 34);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, y, font, _toast, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

// Lambang Starflakes 14x14 px berpusat di (x, y).
module StarflakeIcon {
    function draw(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(0xFFE08A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 1, y - 7, 2, 14);
        dc.fillRectangle(x - 7, y - 1, 14, 2);
        dc.fillRectangle(x - 3, y - 3, 6, 6);
        dc.fillRectangle(x - 5, y - 5, 2, 2);
        dc.fillRectangle(x + 3, y - 5, 2, 2);
        dc.fillRectangle(x - 5, y + 3, 2, 2);
        dc.fillRectangle(x + 3, y + 3, 2, 2);
    }
}

class GlobeDelegate extends WatchUi.BehaviorDelegate {
    private var _view as GlobeView;

    function initialize(view as GlobeView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.shake();
        return true;
    }

    function onNextPage() as Boolean {
        _view.cycleTheme(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.cycleTheme(-1);
        return true;
    }

    function onMenu() as Boolean {
        Menus.openMain(_view.state);
        return true;
    }

    // Jam tanpa tombol Menu: tekan lama layar.
    function onHold(event as ClickEvent) as Boolean {
        return onMenu();
    }
}

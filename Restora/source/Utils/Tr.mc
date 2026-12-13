import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Translations. UI text lives in resources/strings (English) and
//! resources-ind/strings (Bahasa Indonesia); the SDK picks the file that
//! matches the watch language. Exercise and session content stays in the
//! Monkey C libraries as the English source and is swapped through
//! ContentText only when the watch is set to Bahasa Indonesia, so English
//! watches load no extra strings. Strings come from tools/l10n/l10n.py.
module Tr {

    var _ind = null;
    var _cache as Dictionary = {};

    //! Watch language is Bahasa Indonesia.
    function indonesian() as Boolean {
        if (_ind == null) {
            _ind = (System has :LANGUAGE_IND) && System.getDeviceSettings().systemLanguage == System.LANGUAGE_IND;
        }
        return _ind;
    }

    //! A UI string, loaded once and kept.
    function s(id) as String {
        var v = _cache.get(id);
        if (v == null) {
            v = WatchUi.loadResource(id) as String;
            _cache.put(id, v);
        }
        return v;
    }

    //! A UI string with $1$, $2$ ... filled in.
    function f(id, args as Array) as String {
        return Lang.format(s(id), args);
    }

    //! "On" / "Off".
    function onOff(on as Boolean) as String {
        return s(on ? Rez.Strings.On : Rez.Strings.Off);
    }

    //! Text loaded straight from a resource, not cached (content, read once
    //! per entry by the libraries).
    function load(id) as String {
        return WatchUi.loadResource(id) as String;
    }

    //! Animation phase label ("SWING") in the watch language.
    function phase(label as String) as String {
        if (!indonesian()) {
            return label;
        }
        var v = _cache.get(label);
        if (v == null) {
            var id = ContentText.phases().get(label);
            v = (id != null) ? load(id) : label;
            _cache.put(label, v);
        }
        return v;
    }
}

import Toybox.Lang;
import Toybox.WatchUi;

module L {
    function s(resId as ResourceId) as String {
        var val = WatchUi.loadResource(resId);
        if (val != null) {
            return val.toString();
        }
        return "";
    }
}

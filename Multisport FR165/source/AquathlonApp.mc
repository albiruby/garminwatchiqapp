import Toybox.Application;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.WatchUi;

class AquathlonApp extends Application.AppBase {
    private var _model as AquathlonModel?;
    private var _text as AquathlonText?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        getModel();
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        Sensor.enableSensorEvents(method(:onSensor));
        getModel().enableGps();
    }

    function onStop(state as Dictionary?) as Void {
        var model = _model;
        if (model != null) {
            model.shutdown();
        }
        Sensor.enableSensorEvents(null);
        Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
    }

    function onSensor(sensorInfo as Sensor.Info) as Void {
        var model = _model;
        if (model != null) {
            model.updateSensorInfo(sensorInfo);
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var model = getModel();
        var text = getText();
        return [new AquathlonView(model, text), new AquathlonDelegate(model, text)];
    }

    private function getText() as AquathlonText {
        var text = _text;
        if (text == null) {
            text = new AquathlonText();
            _text = text;
        }
        return text;
    }

    private function getModel() as AquathlonModel {
        var model = _model;
        if (model == null) {
            model = new AquathlonModel(getText());
            _model = model;
        }
        return model;
    }
}

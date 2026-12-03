import Toybox.Application;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.WatchUi;

class AquathlonApp extends Application.AppBase {
    private var _model as AquathlonModel?;
    private var _view as AquathlonView?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        var model = new AquathlonModel();
        _model = model;
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        Sensor.enableSensorEvents(method(:onSensor));
        model.enableGps();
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
        var model = _model;
        if (model == null) {
            model = new AquathlonModel();
            _model = model;
        }
        var view = new AquathlonView(model);
        _view = view;
        var delegate = new AquathlonDelegate(model, view);
        return [view, delegate];
    }
}

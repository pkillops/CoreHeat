using Toybox.Application as App;
using Toybox.WatchUi as Ui;

class SaunaApp extends App.AppBase {
    var mModel;

    function initialize() {
        AppBase.initialize();
        mModel = new SaunaModel();
    }

    function onStart(state) {
        mModel.reloadSettings();
    }

    function onStop(state) {
    }

    function getInitialView() {
        return [new HudPageView(mModel), new SaunaDelegate(mModel)];
    }
}

function getApp() {
    return App.getApp();
}

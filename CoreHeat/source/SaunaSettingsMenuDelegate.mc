using Toybox.WatchUi as Ui;

class SaunaSettingsMenuDelegate extends Ui.MenuInputDelegate {
    var mModel;

    function initialize(model) {
        MenuInputDelegate.initialize();
        mModel = model;
    }

    function onMenuItem(item) {
        if (item == :TimeAlarm) {
            Ui.pushView(new Rez.Menus.SettingsTimeAlarmMenu(), new SaunaSettingsOptionDelegate(mModel, :timeAlarm), Ui.SLIDE_UP);
        } else if (item == :Sounds) {
            Ui.pushView(new Rez.Menus.SettingsSoundsMenu(), new SaunaSettingsOptionDelegate(mModel, :sounds), Ui.SLIDE_UP);
        } else if (item == :Vibrations) {
            Ui.pushView(new Rez.Menus.SettingsVibrationsMenu(), new SaunaSettingsOptionDelegate(mModel, :vibrations), Ui.SLIDE_UP);
        } else if (item == :FirstPhase) {
            Ui.pushView(new Rez.Menus.SettingsFirstPhaseMenu(), new SaunaSettingsOptionDelegate(mModel, :firstPhase), Ui.SLIDE_UP);
        } else if (item == :FitFileSetting) {
            Ui.pushView(new Rez.Menus.SettingsFitFileMenu(), new SaunaSettingsOptionDelegate(mModel, :fitFile), Ui.SLIDE_UP);
        }
    }
}

class SaunaSettingsOptionDelegate extends Ui.MenuInputDelegate {
    var mModel;
    var mType;

    function initialize(model, type) {
        MenuInputDelegate.initialize();
        mModel = model;
        mType = type;
    }

    function onMenuItem(item) {
        if (mType == :timeAlarm) {
            if (item == :Alarm5) {
                mModel.setTimeAlarmMin(5);
            } else if (item == :Alarm10) {
                mModel.setTimeAlarmMin(10);
            } else if (item == :Alarm15) {
                mModel.setTimeAlarmMin(15);
            } else if (item == :Alarm20) {
                mModel.setTimeAlarmMin(20);
            }
        } else if (mType == :sounds) {
            if (item == :SoundsOn) {
                mModel.setSoundsEnabled(true);
            } else if (item == :SoundsOff) {
                mModel.setSoundsEnabled(false);
            }
        } else if (mType == :vibrations) {
            if (item == :VibrationsOn) {
                mModel.setVibrationsEnabled(true);
            } else if (item == :VibrationsOff) {
                mModel.setVibrationsEnabled(false);
            }
        } else if (mType == :firstPhase) {
            if (item == :StartWarming) {
                mModel.setFirstPhase(0);
            } else if (item == :StartCooling) {
                mModel.setFirstPhase(1);
            }
        } else if (mType == :fitFile) {
            if (item == :FitRecommended) {
                mModel.setFitFileMode(0);
            } else if (item == :FitHealth) {
                mModel.setFitFileMode(1);
            }
        }

        Ui.requestUpdate();
        Ui.popView(Ui.SLIDE_DOWN);
    }
}

using Toybox.WatchUi as Ui;

class SaunaDelegate extends Ui.BehaviorDelegate {
    var mModel;

    function initialize(model) {
        BehaviorDelegate.initialize();
        mModel = model;
    }

    function onSelect() {
        if (!mModel.isSessionActive()) {
            mModel.startSession();
            Ui.requestUpdate();
            return true;
        }

        // Session is active — open pause menu
        var menu = new HudMenuView("", ["Resume", "Save", "Discard"]);
        Ui.pushView(menu, new HudPauseMenuDelegate(mModel, menu), Ui.SLIDE_UP);
        Ui.requestUpdate();
        return true;
    }

    function onBack() {
        if (mModel.isSessionActive()) {
            // During active session, BACK/LAP toggles phase (warming <-> cooling)
            mModel.togglePhase();
            Ui.requestUpdate();
            return true;
        }

        // Not in session — allow default back behavior (exit app)
        return false;
    }

    function onUp() {
        mModel.prevPage();
        Ui.requestUpdate();
        return true;
    }

    function onDown() {
        mModel.nextPage();
        Ui.requestUpdate();
        return true;
    }

    function onNextPage() {
        return onDown();
    }

    function onPreviousPage() {
        return onUp();
    }

    function onMenu() {
        if (mModel.isSessionActive()) {
            var menu = new HudMenuView("", ["Resume", "Save", "Discard"]);
            Ui.pushView(menu, new HudPauseMenuDelegate(mModel, menu), Ui.SLIDE_UP);
        } else {
            // Open settings when session is not active
            Ui.pushView(new Rez.Menus.SettingsMainMenu(), new SaunaSettingsMenuDelegate(mModel), Ui.SLIDE_UP);
        }
        return true;
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();

        // LAP key explicitly toggles phase
        if (key == Ui.KEY_LAP) {
            if (mModel.isSessionActive()) {
                mModel.togglePhase();
                Ui.requestUpdate();
                return true;
            }
        }

        return false;
    }
}

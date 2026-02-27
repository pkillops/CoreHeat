using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;

class HudMenuView extends Ui.View {
    var mTitle;
    var mItems;
    var mSelected;

    function initialize(title, items) {
        View.initialize();
        mTitle = title;
        mItems = items;
        mSelected = 0;
    }

    function moveUp() {
        mSelected -= 1;
        if (mSelected < 0) {
            mSelected = mItems.size() - 1;
        }
    }

    function moveDown() {
        mSelected += 1;
        if (mSelected >= mItems.size()) {
            mSelected = 0;
        }
    }

    function getSelection() {
        return mSelected;
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();

        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();

        // Title
        if (mTitle != null && mTitle != "") {
            dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
            dc.drawText(width / 2, height / 5, Gfx.FONT_MEDIUM, mTitle, Gfx.TEXT_JUSTIFY_CENTER);
        }

        // Menu items - centered vertically
        var rowHeight = dc.getFontHeight(Gfx.FONT_LARGE) + 12;
        var totalMenuH = mItems.size() * rowHeight;
        var startY = (height / 2) - (totalMenuH / 2);

        var i = 0;
        while (i < mItems.size()) {
            var y = startY + (i * rowHeight);

            if (i == mSelected) {
                // Highlight bar
                dc.setColor(0x333333, 0x333333);
                dc.fillRectangle(20, y - 2, width - 40, rowHeight);
                // Selection indicator
                dc.setColor(Gfx.COLOR_YELLOW, Gfx.COLOR_YELLOW);
                dc.fillRectangle(24, y + 4, 4, rowHeight - 12);
            }

            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(width / 2, y, Gfx.FONT_LARGE, mItems[i], Gfx.TEXT_JUSTIFY_CENTER);
            i += 1;
        }

        // Navigation hint at bottom
        dc.setColor(Gfx.COLOR_DK_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(width / 2, height - 40, Gfx.FONT_XTINY, "UP/DOWN to select, START to confirm", Gfx.TEXT_JUSTIFY_CENTER);
    }
}

class HudPauseMenuDelegate extends Ui.BehaviorDelegate {
    var mModel;
    var mView;

    function initialize(model, view) {
        BehaviorDelegate.initialize();
        mModel = model;
        mView = view;
    }

    function onNextPage() {
        mView.moveDown();
        Ui.requestUpdate();
        return true;
    }

    function onPreviousPage() {
        mView.moveUp();
        Ui.requestUpdate();
        return true;
    }

    function onUp() {
        mView.moveUp();
        Ui.requestUpdate();
        return true;
    }

    function onDown() {
        mView.moveDown();
        Ui.requestUpdate();
        return true;
    }

    function onSelect() {
        var idx = mView.getSelection();

        // Resume (index 0)
        if (idx == 0) {
            Ui.popView(Ui.SLIDE_DOWN);
            return true;
        }

        // Save (index 1)
        if (idx == 1) {
            mModel.stopSession();
            Ui.popView(Ui.SLIDE_DOWN);
            // Show summary after save
            var summary = mModel.getLastSummary();
            if (summary != null) {
                Ui.pushView(new SaunaSummaryView(summary), new SaunaSummaryDelegate(), Ui.SLIDE_UP);
            }
            return true;
        }

        // Discard (index 2)
        var confirm = new HudMenuView("Discard session?", ["Yes", "No"]);
        Ui.pushView(confirm, new HudDiscardMenuDelegate(mModel, confirm), Ui.SLIDE_UP);
        return true;
    }

    function onBack() {
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }

    function onMenu() {
        return onSelect();
    }
}

class HudDiscardMenuDelegate extends Ui.BehaviorDelegate {
    var mModel;
    var mView;

    function initialize(model, view) {
        BehaviorDelegate.initialize();
        mModel = model;
        mView = view;
    }

    function onNextPage() {
        mView.moveDown();
        Ui.requestUpdate();
        return true;
    }

    function onPreviousPage() {
        mView.moveUp();
        Ui.requestUpdate();
        return true;
    }

    function onUp() {
        mView.moveUp();
        Ui.requestUpdate();
        return true;
    }

    function onDown() {
        mView.moveDown();
        Ui.requestUpdate();
        return true;
    }

    function onSelect() {
        var idx = mView.getSelection();
        if (idx == 0) {
            // Yes - discard
            mModel.discardSession();
            Ui.popView(Ui.SLIDE_DOWN);  // pop confirmation
            Ui.popView(Ui.SLIDE_DOWN);  // pop pause menu
            Ui.requestUpdate();
        } else {
            // No - go back
            Ui.popView(Ui.SLIDE_DOWN);
        }
        return true;
    }

    function onBack() {
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }

    function onMenu() {
        return onSelect();
    }
}

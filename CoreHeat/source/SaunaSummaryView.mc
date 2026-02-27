using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;

class SaunaSummaryView extends Ui.View {
    var mSummary;

    function initialize(summary) {
        View.initialize();
        mSummary = summary;
    }

    function onUpdate(dc) {
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var y = 20;

        dc.setColor(Gfx.COLOR_ORANGE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(width / 2, y, Gfx.FONT_MEDIUM, "Session Summary", Gfx.TEXT_JUSTIFY_CENTER);

        y += 38;
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        drawRow(dc, y, "Duration", formatDuration(mSummary[:durationSec]));

        y += 24;
        drawRow(dc, y, "Warm Total", formatDuration(mSummary[:totalWarmSec]));

        y += 24;
        drawRow(dc, y, "Cool Total", formatDuration(mSummary[:totalCoolSec]));

        y += 24;
        drawRow(dc, y, "Warm Cycles", mSummary[:warmCycles].toString());

        y += 24;
        drawRow(dc, y, "Cool Cycles", mSummary[:coolCycles].toString());

        y += 24;
        drawRow(dc, y, "Alarm", mSummary[:timeAlarmMin].toString() + " min");

        y += 24;
        drawRow(dc, y, "FIT Mode", mSummary[:fitModeLabel]);

        y += 24;
        drawRow(dc, y, "FIT Saved", yesNo(mSummary[:fitSaved]));

        y += 24;
        drawRow(dc, y, "Local Saved", yesNo(mSummary[:localSaved]));

        y += 24;
        drawRow(dc, y, "Saved Sessions", mSummary[:savedCount].toString());

        y += 26;
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(width / 2, y, Gfx.FONT_XTINY, "Back to return", Gfx.TEXT_JUSTIFY_CENTER);
    }

    function drawRow(dc, y, label, value) {
        var width = dc.getWidth();
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(14, y, Gfx.FONT_TINY, label, Gfx.TEXT_JUSTIFY_LEFT);
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(width - 14, y, Gfx.FONT_TINY, value, Gfx.TEXT_JUSTIFY_RIGHT);
    }

    function formatDuration(totalSeconds) {
        if (totalSeconds == null || (!(totalSeconds instanceof Number) && !(totalSeconds instanceof Float))) {
            return "0:00";
        }
        var secondsAll = totalSeconds.toNumber();
        if (secondsAll < 0) {
            secondsAll = 0;
        }

        var minutes = (secondsAll / 60).toNumber();
        var seconds = (secondsAll % 60).toNumber();

        var secondsText = seconds.toString();
        if (seconds < 10) {
            secondsText = "0" + secondsText;
        }

        return minutes.toString() + ":" + secondsText;
    }

    function yesNo(value) {
        if (value == true) {
            return "Yes";
        }
        return "No";
    }
}

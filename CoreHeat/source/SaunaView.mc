using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Timer;

class SaunaView extends Ui.View {
    const FONT_TIMER = Gfx.FONT_NUMBER_THAI_HOT; // Largest available number font usually
    const FONT_LABEL = Gfx.FONT_XTINY;
    const FONT_VALUE = Gfx.FONT_SMALL;

    var mModel;
    var mUpdateTimer;

    function initialize(model) {
        View.initialize();
        mModel = model;
        mUpdateTimer = new Timer.Timer();
    }

    function onShow() {
        mUpdateTimer.start(method(:onTick), 1000, true);
    }

    function onHide() {
        mUpdateTimer.stop();
    }

    function onTick() {
        mModel.onTick();
        Ui.requestUpdate();
    }

    function onUpdate(dc) {
        var state = mModel.getUiState();
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        var isWarming = state[:isWarming];
        
        // Colors
        var bgColor = Gfx.COLOR_BLACK;
        var phaseColor = isWarming ? Gfx.COLOR_RED : Gfx.COLOR_BLUE;
        var phaseTextColor = Gfx.COLOR_WHITE;
        
        dc.setColor(bgColor, bgColor);
        dc.clear();

        // 1. TOP HEADER (Phase Name & Status)
        // Draw a colored arc or rectangle at the top for phase indication
        dc.setColor(phaseColor, phaseColor);
        // Fill top 25% of screen for phase header
        dc.fillRectangle(0, 0, width, height * 0.25);
        
        dc.setColor(phaseTextColor, Gfx.COLOR_TRANSPARENT);
        var phaseName = state[:phaseLabel];
        dc.drawText(centerX, height * 0.10, Gfx.FONT_MEDIUM, phaseName, Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        
        // 2. MAIN TIMER (Center)
        var timerStr = formatDuration(state[:phaseElapsedSec]);
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        // Adjust Y to be vertically centered in the remaining space or true center
        dc.drawText(centerX, centerY, FONT_TIMER, timerStr, Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // 3. SECONDARY METRICS (Bottom)
        // Grid layout for additional data
        var bottomY = height * 0.70;
        
        // Left: Heart Rate
        var hr = state[:heartRate];
        var hrStr = (hr != null) ? hr.toString() : "--";
        drawMetric(dc, width * 0.25, bottomY, "HR", hrStr, Gfx.COLOR_RED);

        // Center: Temperature (Device)
        var temp = state[:temperatureC];
        var tempStr = (temp != null) ? temp.format("%.1f") + "°" : "--";
        drawMetric(dc, centerX, bottomY, "TEMP", tempStr, Gfx.COLOR_ORANGE);

        // Right: Calories
        var cal = state[:sessionCalories];
        var calStr = (cal != null) ? cal.format("%d") : "--";
        drawMetric(dc, width * 0.75, bottomY, "KCAL", calStr, Gfx.COLOR_YELLOW);

        // 4. FOOTER (Status / Instructions)
        var footerY = height - 25;
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        if (!state[:sessionActive]) {
            dc.drawText(centerX, footerY, Gfx.FONT_XTINY, "PRESS START", Gfx.TEXT_JUSTIFY_CENTER);
        } else {
             dc.drawText(centerX, footerY, Gfx.FONT_XTINY, "BACK=LAP/SWITCH", Gfx.TEXT_JUSTIFY_CENTER);
        }

        // 5. BATTERY INDICATOR (Small, Top Edge)
        drawBattery(dc, width, state[:batteryPercent]);
    }

    function drawMetric(dc, x, y, label, value, color) {
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(x, y - 10, FONT_LABEL, label, Gfx.TEXT_JUSTIFY_CENTER);
        
        dc.setColor(color, Gfx.COLOR_TRANSPARENT);
        dc.drawText(x, y + 10, FONT_VALUE, value, Gfx.TEXT_JUSTIFY_CENTER);
    }

    function drawBattery(dc, width, percent) {
        var w = 20;
        var h = 10;
        var x = (width / 2) - (w / 2);
        var y = 5;
        
        dc.setColor(Gfx.COLOR_DK_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawRectangle(x, y, w, h);
        
        var fillW = (w - 2) * percent / 100;
        var color = Gfx.COLOR_GREEN;
        if (percent < 20) { color = Gfx.COLOR_RED; }
        else if (percent < 50) { color = Gfx.COLOR_YELLOW; }
        
        dc.setColor(color, Gfx.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 1, y + 1, fillW, h - 2);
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

        var secondsText = seconds.format("%02d");
        return minutes.toNumber().format("%d") + ":" + secondsText;
    }
}

using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Timer;

class HudPageView extends Ui.View {
    var mModel;
    var mUpdateTimer;
    var mMetrics = null;
    var mLastWidth = 0;
    var mLastHeight = 0;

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
        var w = dc.getWidth();
        var h = dc.getHeight();
        if (mMetrics == null || w != mLastWidth || h != mLastHeight) {
            mMetrics = new HudMetrics(dc);
            mLastWidth = w;
            mLastHeight = h;
        }
        var metrics = mMetrics;

        var state = mModel.getUiState();
        var index = safeInt(state[:pageIndex], 0);
        if (index < 0 || index >= 5) {
            index = 0;
        }

        var isWarming = (state[:isWarming] == true);
        var page = buildCurrentPage(state, index);

        // Clear to dark background
        dc.setColor(HudTheme.HUD_BG(), HudTheme.HUD_BG());
        dc.clear();

        // Draw the single continuous panel background
        HudDraw.drawMainPanel(dc, metrics, isWarming);

        // Draw each row
        HudDraw.drawHeader(dc, metrics, page[:title], page[:hrZone], isWarming);
        HudDraw.drawTopData(dc, metrics, page[:topLeftValue], page[:unitLabel], page[:badge], page[:phaseTime], isWarming);
        HudDraw.drawMainTimer(dc, metrics, page[:heroTime], isWarming);
        HudDraw.drawBottomData(dc, metrics, page[:bottomValue], page[:bottomUnit], page[:bottomRightTime], page[:bottomRightCounter], isWarming);
        HudDraw.drawBottomLabel(dc, metrics, page[:bottomLabel], page[:bottomIcon], isWarming);
        HudDraw.drawFooter(dc, metrics, page[:footerDuration], isWarming);
        HudDraw.drawPageDots(dc, metrics, index, 5);
    }

    function safeInt(value, fallback) {
        if (value == null) { return fallback; }
        if (value instanceof Number || value instanceof Float) {
            return value.toNumber();
        }
        return fallback;
    }

    function buildCurrentPage(state, index) {
        var elapsed = SaunaFormat.formatStopwatch(state[:elapsedSec]);
        var phaseElapsed = SaunaFormat.formatStopwatch(state[:phaseElapsedSec]);
        var warmBadge = safeInt(state[:warmCycles], 0).format("%d");
        var coolCounter = safeInt(state[:coolCycles], 0).format("%d");
        var coolTime = SaunaFormat.formatStopwatch(state[:totalCoolSec]);
        var hrZone = state[:heartRateZone];

        var batteryHours = null;
        if (state[:batteryDays] != null) {
            batteryHours = state[:batteryDays].toFloat() * 24.0;
        }
        var footerDuration = SaunaFormat.formatTimeHrs(batteryHours);

        // Page 1: Heart Rate
        if (index == 0) {
            return {
                :title => "Heart Rate",
                :hrZone => hrZone,
                :topLeftValue => SaunaFormat.formatInt(state[:heartRate]),
                :unitLabel => "bpm",
                :badge => warmBadge,
                :phaseTime => phaseElapsed,
                :heroTime => elapsed,
                :bottomValue => SaunaFormat.format1dp(state[:temperatureC]),
                :bottomUnit => "\u00B0C",
                :bottomLabel => "Ext. temp.",
                :bottomIcon => :thermometer,
                :bottomRightTime => coolTime,
                :bottomRightCounter => coolCounter,
                :footerDuration => footerDuration
            };

        // Page 2: Steps
        } else if (index == 1) {
            return {
                :title => "Steps",
                :hrZone => hrZone,
                :topLeftValue => SaunaFormat.formatInt(state[:sessionSteps]),
                :unitLabel => "steps",
                :badge => warmBadge,
                :phaseTime => phaseElapsed,
                :heroTime => elapsed,
                :bottomValue => SaunaFormat.formatInt(state[:sessionCalories]),
                :bottomUnit => "kCal",
                :bottomLabel => "Calories",
                :bottomIcon => :energy,
                :bottomRightTime => coolTime,
                :bottomRightCounter => coolCounter,
                :footerDuration => footerDuration
            };

        // Page 3: Stress
        } else if (index == 2) {
            return {
                :title => "Stress",
                :hrZone => hrZone,
                :topLeftValue => SaunaFormat.formatInt(state[:stressScore]),
                :unitLabel => "score",
                :badge => warmBadge,
                :phaseTime => phaseElapsed,
                :heroTime => elapsed,
                :bottomValue => SaunaFormat.format1dp(state[:energyRate]),
                :bottomUnit => "kCal/min",
                :bottomLabel => "Energy",
                :bottomIcon => :energy,
                :bottomRightTime => coolTime,
                :bottomRightCounter => coolCounter,
                :footerDuration => footerDuration
            };

        // Page 4: Respiration
        } else if (index == 3) {
            return {
                :title => "Respiration",
                :hrZone => hrZone,
                :topLeftValue => SaunaFormat.formatInt(state[:respirationRate]),
                :unitLabel => "b/min",
                :badge => warmBadge,
                :phaseTime => phaseElapsed,
                :heroTime => elapsed,
                :bottomValue => SaunaFormat.formatInt(state[:oxygenSaturation]),
                :bottomUnit => "SpO2",
                :bottomLabel => "Oxygen",
                :bottomIcon => :oxygen,
                :bottomRightTime => coolTime,
                :bottomRightCounter => coolCounter,
                :footerDuration => footerDuration
            };

        // Page 5: Time
        } else {
            return {
                :title => "Time",
                :hrZone => hrZone,
                :topLeftValue => state[:clockText],
                :unitLabel => "",
                :badge => warmBadge,
                :phaseTime => phaseElapsed,
                :heroTime => elapsed,
                :bottomValue => SaunaFormat.format1dp(state[:batteryPercent]),
                :bottomUnit => "%",
                :bottomLabel => "Battery",
                :bottomIcon => :battery,
                :bottomRightTime => coolTime,
                :bottomRightCounter => coolCounter,
                :footerDuration => footerDuration
            };
        }
    }
}

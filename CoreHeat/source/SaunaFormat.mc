using Toybox.Lang;
using Toybox.Math;

module SaunaFormat {
    const PLACEHOLDER = "--";

    function isNumeric(value) {
        return (value instanceof Lang.Number) || (value instanceof Lang.Float);
    }

    function fmtText(value) {
        if (value == null) {
            return PLACEHOLDER;
        }
        var text = value.toString();
        if (text == null || text == "") {
            return PLACEHOLDER;
        }
        return text;
    }

    function formatInt(value) {
        if (!isNumeric(value)) {
            return PLACEHOLDER;
        }
        return Math.round(value.toFloat()).toNumber().format("%d");
    }

    function format1dp(value) {
        if (!isNumeric(value)) {
            return PLACEHOLDER;
        }

        var rounded = Math.round(value.toFloat() * 10.0) / 10.0;
        var sign = "";
        if (rounded < 0) {
            sign = "-";
            rounded = 0.0 - rounded;
        }

        var whole = rounded.toNumber();
        var decimal = Math.round((rounded - whole) * 10.0).toNumber();

        if (decimal == 10) {
            whole += 1;
            decimal = 0;
        }

        return sign + whole.format("%d") + "." + decimal.format("%d");
    }

    function formatPercent1dp(value) {
        var base = format1dp(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + "%";
    }

    function fmtPercent(value) {
        if (!isNumeric(value)) {
            return PLACEHOLDER;
        }
        return Math.round(value.toFloat()).toNumber().format("%d") + "%";
    }

    function fmtTempC(value) {
        var base = format1dp(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + "\u00B0C";
    }

    function fmtBpm(value) {
        var base = formatInt(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + " bpm";
    }

    function fmtKcal(value) {
        if (!isNumeric(value)) {
            return PLACEHOLDER;
        }
        var base = formatInt(Math.round(value.toFloat()));
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + " kcal";
    }

    function fmtMinutes(value) {
        var base = formatInt(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + " min";
    }

    function fmtDays(value) {
        if (!isNumeric(value)) {
            return PLACEHOLDER;
        }
        return Math.round(value.toFloat()).toNumber().format("%d") + " d";
    }

    function fmtRespiration(value) {
        var base = formatInt(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + " b/min";
    }

    function fmtKcalPerMinute(value) {
        var base = format1dp(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + " kcal/min";
    }

    function formatTimeHrs(value) {
        var base = format1dp(value);
        if (base == PLACEHOLDER) {
            return PLACEHOLDER;
        }
        return base + " h";
    }

    function formatStopwatch(totalSeconds) {
        if (!isNumeric(totalSeconds)) {
            return "0:00:00";
        }

        var secondsAll = totalSeconds.toNumber();
        if (secondsAll < 0) {
            secondsAll = 0;
        }

        var hours = (secondsAll / 3600).toNumber();
        var minutes = ((secondsAll % 3600) / 60).toNumber();
        var seconds = (secondsAll % 60).toNumber();

        return hours.format("%d") + ":" + minutes.format("%02d") + ":" + seconds.format("%02d");
    }
}

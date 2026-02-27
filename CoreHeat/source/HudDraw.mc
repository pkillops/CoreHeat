using Toybox.Graphics as Gfx;

module HudDraw {

    // ── Text helpers ──

    function fitTextToWidth(dc, text, fontList, maxWidth) {
        var i = 0;
        while (i < fontList.size()) {
            var font = fontList[i];
            if (dc.getTextWidthInPixels(text, font) <= maxWidth) {
                return font;
            }
            i += 1;
        }
        return fontList[fontList.size() - 1];
    }

    function ellipsize(dc, text, font, maxWidth) {
        if (text == null) { return "--"; }
        var value = text.toString();
        if (dc.getTextWidthInPixels(value, font) <= maxWidth) { return value; }

        var ellipsis = "...";
        if (dc.getTextWidthInPixels(ellipsis, font) > maxWidth) { return ""; }

        var lo = 0;
        var hi = value.length();
        var bestLen = 0;
        while (lo <= hi) {
            var mid = (lo + hi) / 2;
            var candidate = value.substring(0, mid) + ellipsis;
            if (dc.getTextWidthInPixels(candidate, font) <= maxWidth) {
                bestLen = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        if (bestLen == 0) { return ellipsis; }
        return value.substring(0, bestLen) + ellipsis;
    }

    function drawCapsule(dc, cx, cy, w, h, radius, fillColor, text, textColor, fontList) {
        dc.setColor(fillColor, fillColor);
        dc.fillRoundedRectangle(cx, cy, w, h, radius);

        var safeText = (text == null) ? "--" : text.toString();
        var maxTextWidth = w - 6;
        var drawFont = fitTextToWidth(dc, safeText, fontList, maxTextWidth);
        var clipped = ellipsize(dc, safeText, drawFont, maxTextWidth);

        dc.setColor(textColor, Gfx.COLOR_TRANSPARENT);
        var fontH = dc.getFontHeight(drawFont);
        dc.drawText(cx + (w / 2), cy + (h / 2) - (fontH / 2), drawFont, clipped, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // ── Main background panel ──

    function drawMainPanel(dc, metrics, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.outerPadding;
        var w = metrics.contentWidth;
        var h = metrics.contentHeight;
        var r = metrics.cornerRadius;

        // Main fill
        dc.setColor(HudTheme.PHASE_BASE(isWarming), HudTheme.PHASE_BASE(isWarming));
        dc.fillRoundedRectangle(x, y, w, h, r);

        // Accent border
        dc.setColor(HudTheme.PHASE_ACCENT_1(isWarming), Gfx.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, y, w, h, r);
    }

    // ── Heat strip ──

    function drawHeatStrip(dc, metrics, isWarming) {
        var x = metrics.outerPadding + 4;
        var y = metrics.headerY + 3;
        var w = metrics.contentWidth - 8;
        var h = 3;
        var segment = (w / 5).toNumber();
        var lastSeg = w - (segment * 4);

        dc.setColor(HudTheme.PHASE_ACCENT_1(isWarming), HudTheme.PHASE_ACCENT_1(isWarming));
        dc.fillRectangle(x, y, segment, h);
        dc.setColor(HudTheme.PHASE_ACCENT_2(isWarming), HudTheme.PHASE_ACCENT_2(isWarming));
        dc.fillRectangle(x + segment, y, segment, h);
        dc.setColor(HudTheme.PHASE_ACCENT_3(isWarming), HudTheme.PHASE_ACCENT_3(isWarming));
        dc.fillRectangle(x + (segment * 2), y, segment, h);
        dc.setColor(HudTheme.PHASE_ACCENT_4(isWarming), HudTheme.PHASE_ACCENT_4(isWarming));
        dc.fillRectangle(x + (segment * 3), y, segment, h);
        dc.setColor(HudTheme.PHASE_HIGHLIGHT(isWarming), HudTheme.PHASE_HIGHLIGHT(isWarming));
        dc.fillRectangle(x + (segment * 4), y, lastSeg, h);
    }

    // ── Header: Z-badge + title ──

    function drawHeader(dc, metrics, titleText, hrZoneBadge, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.headerY;
        var w = metrics.contentWidth;
        var h = metrics.headerH;

        // Darker header background
        dc.setColor(HudTheme.PHASE_ALT(isWarming), HudTheme.PHASE_ALT(isWarming));
        dc.fillRectangle(x + 1, y, w - 2, h);

        drawHeatStrip(dc, metrics, isWarming);

        // Z-badge (small)
        var zoneTxt = (hrZoneBadge != null) ? "Z" + hrZoneBadge.toString() : "";
        var badgeW = 24;
        var badgeH = h - 10;
        if (badgeH < 14) { badgeH = 14; }
        var badgeY = y + h - badgeH - 2;

        drawCapsule(dc, x + 6, badgeY, badgeW, badgeH, 3,
            HudTheme.PHASE_DARK(isWarming), zoneTxt, HudTheme.PHASE_HIGHLIGHT(isWarming), [Gfx.FONT_XTINY]);

        // Title text right of badge
        var titleX = x + 34;
        var titleMaxW = w - 44;
        var titleFont = fitTextToWidth(dc, titleText, [Gfx.FONT_MEDIUM, Gfx.FONT_SMALL, Gfx.FONT_TINY], titleMaxW);
        var clipped = ellipsize(dc, titleText, titleFont, titleMaxW);

        dc.setColor(HudTheme.TEXT_PRIMARY(), Gfx.COLOR_TRANSPARENT);
        dc.drawText(titleX, badgeY - 2, titleFont, clipped, Gfx.TEXT_JUSTIFY_LEFT);
    }

    // ── Top data row: large value + unit + badge + phase timer ──

    function drawTopData(dc, metrics, largeValue, unitLabel, badge, phaseTime, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.topDataY;
        var w = metrics.contentWidth;
        var h = metrics.topDataH;

        // Divider line
        dc.setColor(HudTheme.PHASE_ACCENT_1(isWarming), Gfx.COLOR_TRANSPARENT);
        dc.drawLine(x + 4, y, x + w - 4, y);

        // Large value on left
        var safeVal = (largeValue == null) ? "--" : largeValue.toString();
        var valMaxW = ((w * 45) / 100).toNumber();
        var valFont = fitTextToWidth(dc, safeVal, [Gfx.FONT_NUMBER_MEDIUM, Gfx.FONT_NUMBER_HOT, Gfx.FONT_LARGE], valMaxW);

        dc.setColor(HudTheme.TEXT_PRIMARY(), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x + 8, y + 2, valFont, safeVal, Gfx.TEXT_JUSTIFY_LEFT);

        // Unit label (right of center)
        dc.setColor(HudTheme.TEXT_MUTED(), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x + ((w * 50) / 100).toNumber(), y + 8, Gfx.FONT_SMALL, (unitLabel != null) ? unitLabel : "", Gfx.TEXT_JUSTIFY_LEFT);

        // Round badge (far right)
        var badgeSz = 22;
        drawCapsule(dc, x + w - badgeSz - 6, y + 4, badgeSz, badgeSz, badgeSz / 2,
            HudTheme.PHASE_HIGHLIGHT(isWarming), badge, HudTheme.SHADOW_DARK(255), [Gfx.FONT_SMALL, Gfx.FONT_TINY]);

        // Phase timer capsule
        var capW = ((w * 32) / 100).toNumber();
        var capH = 20;
        drawCapsule(dc, x + w - badgeSz - capW - 10, y + h - capH - 4, capW, capH, metrics.capsuleRadius,
            HudTheme.PHASE_ACCENT_3(isWarming), phaseTime, HudTheme.TEXT_PRIMARY(), [Gfx.FONT_TINY, Gfx.FONT_XTINY]);
    }

    // ── Main timer ──

    function drawMainTimer(dc, metrics, timeString, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.timerY;
        var w = metrics.contentWidth;
        var h = metrics.timerH;

        // Divider
        dc.setColor(HudTheme.PHASE_ACCENT_1(isWarming), Gfx.COLOR_TRANSPARENT);
        dc.drawLine(x + 4, y, x + w - 4, y);

        var timerFont = fitTextToWidth(dc, timeString, [Gfx.FONT_NUMBER_THAI_HOT, Gfx.FONT_NUMBER_MEDIUM, Gfx.FONT_NUMBER_HOT, Gfx.FONT_LARGE], w - 16);
        var fontH = dc.getFontHeight(timerFont);

        // Shadow
        dc.setColor(HudTheme.SHADOW_DARK(160), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x + (w / 2) + 2, y + (h / 2) - (fontH / 2) + 2, timerFont, timeString, Gfx.TEXT_JUSTIFY_CENTER);

        // Main text
        dc.setColor(HudTheme.TEXT_PRIMARY(), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x + (w / 2), y + (h / 2) - (fontH / 2), timerFont, timeString, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // ── Bottom data row ──

    function drawBottomData(dc, metrics, leftValue, leftUnit, rightTime, rightCounter, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.bottomDataY;
        var w = metrics.contentWidth;
        var h = metrics.bottomDataH;

        // Divider
        dc.setColor(HudTheme.PHASE_ACCENT_1(isWarming), Gfx.COLOR_TRANSPARENT);
        dc.drawLine(x + 4, y, x + w - 4, y);

        // Large value on left
        var safeVal = (leftValue == null) ? "--" : leftValue.toString();
        var valMaxW = ((w * 40) / 100).toNumber();
        var valFont = fitTextToWidth(dc, safeVal, [Gfx.FONT_NUMBER_MEDIUM, Gfx.FONT_NUMBER_HOT, Gfx.FONT_LARGE], valMaxW);

        dc.setColor(HudTheme.TEXT_PRIMARY(), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x + 8, y + 2, valFont, safeVal, Gfx.TEXT_JUSTIFY_LEFT);

        // Unit label
        dc.setColor(HudTheme.TEXT_MUTED(), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x + ((w * 46) / 100).toNumber(), y + 8, Gfx.FONT_SMALL, (leftUnit != null) ? leftUnit : "", Gfx.TEXT_JUSTIFY_LEFT);

        // Counter badge (far right, blue)
        var badgeSz = 22;
        drawCapsule(dc, x + w - badgeSz - 6, y + 4, badgeSz, badgeSz, badgeSz / 2,
            HudTheme.CAPSULE_BLUE(), rightCounter, HudTheme.TEXT_PRIMARY(), [Gfx.FONT_SMALL, Gfx.FONT_TINY]);

        // Timer capsule
        var capW = ((w * 32) / 100).toNumber();
        var capH = 20;
        drawCapsule(dc, x + w - badgeSz - capW - 10, y + 4, capW, capH, metrics.capsuleRadius,
            HudTheme.CAPSULE_BLUE(), rightTime, HudTheme.TEXT_PRIMARY(), [Gfx.FONT_TINY, Gfx.FONT_XTINY]);
    }

    // ── Bottom label row ──

    function drawBottomLabel(dc, metrics, labelText, iconType, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.bottomLabelY;
        var w = metrics.contentWidth;
        var h = metrics.bottomLabelH;

        // Icon
        var iconX = x + 10;
        var iconY = y + (h / 2) - 5;

        if (iconType == :thermometer) {
            drawThermometerIcon(dc, iconX, iconY, isWarming);
        } else if (iconType == :oxygen) {
            drawOxygenIcon(dc, iconX, iconY);
        } else if (iconType == :stress) {
            drawStressIcon(dc, iconX, iconY, isWarming);
        } else if (iconType == :energy) {
            drawEnergyIcon(dc, iconX, iconY, isWarming);
        } else {
            drawBatteryIcon(dc, iconX, iconY);
        }

        // Label text centered
        dc.setColor(HudTheme.TEXT_PRIMARY(), Gfx.COLOR_TRANSPARENT);
        var labelFont = fitTextToWidth(dc, labelText, [Gfx.FONT_MEDIUM, Gfx.FONT_SMALL], w - 40);
        dc.drawText(x + (w / 2), y + (h / 2) - (dc.getFontHeight(labelFont) / 2), labelFont, labelText, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // ── Footer ──

    function drawFooter(dc, metrics, durationText, isWarming) {
        var x = metrics.outerPadding;
        var y = metrics.footerY;
        var w = metrics.contentWidth;
        var h = metrics.footerH;

        // Darker footer
        dc.setColor(HudTheme.PHASE_DARK(isWarming), HudTheme.PHASE_DARK(isWarming));
        dc.fillRectangle(x + 1, y, w - 2, h - 1);

        // Battery icon left
        drawBatteryIcon(dc, x + 10, y + (h / 2) - 4);

        // Duration capsule centered
        var capW = ((w * 30) / 100).toNumber();
        var capH = 18;
        drawCapsule(dc, x + (w / 2) - (capW / 2), y + (h - capH) / 2, capW, capH, metrics.capsuleRadius,
            HudTheme.SHADOW_DARK(200), durationText, HudTheme.TEXT_PRIMARY(), [Gfx.FONT_TINY, Gfx.FONT_XTINY]);
    }

    // ── Page dots ──

    function drawPageDots(dc, metrics, pageIndex, count) {
        var x = metrics.outerPadding + 6;
        var centerY = metrics.timerY + (metrics.timerH / 2);
        var totalH = (count - 1) * 10;
        var startY = centerY - (totalH / 2);

        var i = 0;
        while (i < count) {
            if (i == pageIndex) {
                dc.setColor(HudTheme.TEXT_PRIMARY(), HudTheme.TEXT_PRIMARY());
                dc.fillCircle(x, startY + (i * 10), 3);
            } else {
                dc.setColor(HudTheme.TEXT_MUTED(), HudTheme.TEXT_MUTED());
                dc.fillCircle(x, startY + (i * 10), 2);
            }
            i += 1;
        }
    }

    // ── Icons ──

    function drawBatteryIcon(dc, x, y) {
        dc.setColor(HudTheme.TEXT_PRIMARY(), HudTheme.TEXT_PRIMARY());
        dc.drawRoundedRectangle(x, y, 14, 8, 2);
        dc.fillRectangle(x + 14, y + 2, 2, 4);
        dc.setColor(HudTheme.BATTERY_GREEN(), HudTheme.BATTERY_GREEN());
        dc.fillRoundedRectangle(x + 2, y + 2, 9, 4, 1);
    }

    function drawThermometerIcon(dc, x, y, isWarming) {
        dc.setColor(HudTheme.PHASE_HIGHLIGHT(isWarming), HudTheme.PHASE_HIGHLIGHT(isWarming));
        dc.fillRectangle(x + 5, y, 3, 6);
        dc.fillCircle(x + 6, y + 8, 3);
    }

    function drawOxygenIcon(dc, x, y) {
        dc.setColor(HudTheme.BATTERY_GREEN(), HudTheme.BATTERY_GREEN());
        dc.fillCircle(x + 4, y + 4, 3);
        dc.setColor(HudTheme.HUD_RED_BASE(), HudTheme.HUD_RED_BASE());
        dc.fillCircle(x + 10, y + 4, 3);
    }

    function drawStressIcon(dc, x, y, isWarming) {
        dc.setColor(HudTheme.PHASE_HIGHLIGHT(isWarming), Gfx.COLOR_TRANSPARENT);
        dc.drawLine(x, y + 4, x + 4, y);
        dc.drawLine(x + 4, y, x + 8, y + 8);
        dc.drawLine(x + 8, y + 8, x + 12, y + 4);
    }

    function drawEnergyIcon(dc, x, y, isWarming) {
        dc.setColor(HudTheme.PHASE_HIGHLIGHT(isWarming), HudTheme.PHASE_HIGHLIGHT(isWarming));
        dc.fillRectangle(x + 4, y, 5, 3);
        dc.fillRectangle(x + 2, y + 3, 5, 3);
        dc.fillRectangle(x + 6, y + 6, 5, 3);
    }
}

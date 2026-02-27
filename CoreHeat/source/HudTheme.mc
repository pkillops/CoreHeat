using Toybox.Graphics as Gfx;

module HudTheme {
    const HUD_BG_HEX = 0x0A0A0A;
    const HEAT_YELLOW_HEX = 0xFFFF00;
    const HEAT_WHITE_HEX = 0xFFFFFF;
    const HEAT_ORANGE_1_HEX = 0xCC4422;
    const HEAT_ORANGE_2_HEX = 0xDD5533;
    const HEAT_ORANGE_3_HEX = 0xEE7744;
    const HEAT_ORANGE_4_HEX = 0xFF9955;
    const CAPSULE_BLUE_HEX = 0x1E90FF;
    const TEXT_MUTED_HEX = 0xBBBBBB;
    const HUD_RED_BASE_HEX = 0x3A0A10;
    const HUD_RED_ALT_HEX = 0x4A1018;
    const HUD_RED_DARK_HEX = 0x200508;
    const BATTERY_GREEN_HEX = 0x00DD44;

    // Blue / Cooling palette
    const COOL_BLUE_BASE_HEX = 0x0A1A3A;
    const COOL_BLUE_ALT_HEX = 0x102848;
    const COOL_BLUE_DARK_HEX = 0x060E20;
    const COOL_CYAN_1_HEX = 0x2266AA;
    const COOL_CYAN_2_HEX = 0x3388CC;
    const COOL_CYAN_3_HEX = 0x55AADD;
    const COOL_CYAN_4_HEX = 0x88CCEE;
    const COOL_ACCENT_HEX = 0x00CCFF;

    var _cHudBg = null;
    var _cTextPrimary = null;
    var _cTextMuted = null;
    var _cHeatWhite = null;
    var _cHeatYellow = null;
    var _cHeatOrange1 = null;
    var _cHeatOrange2 = null;
    var _cHeatOrange3 = null;
    var _cHeatOrange4 = null;
    var _cCapsuleBlue = null;
    var _cHudRedBase = null;
    var _cHudRedAlt = null;
    var _cHudRedDark = null;
    var _cBatteryGreen = null;
    var _cDotInactive = null;
    var _cShadow80 = null;
    var _cShadow120 = null;
    var _cShadow200 = null;
    var _cShadow255 = null;
    var _cGlowOrange60 = null;
    var _cGlowOrange90 = null;
    var _cGlowYellow120 = null;
    var _cGlowWhite180 = null;

    // Blue cached colors
    var _cCoolBlueBase = null;
    var _cCoolBlueAlt = null;
    var _cCoolBlueDark = null;
    var _cCoolCyan1 = null;
    var _cCoolCyan2 = null;
    var _cCoolCyan3 = null;
    var _cCoolCyan4 = null;
    var _cCoolAccent = null;
    var _cGlowBlue60 = null;
    var _cGlowBlue90 = null;
    var _cGlowCyan120 = null;

    function fromHex(hex, alpha) {
        var r = ((hex >> 16) & 0xFF);
        var g = ((hex >> 8) & 0xFF);
        var b = (hex & 0xFF);
        return Gfx.createColor(alpha, r, g, b);
    }

    function blendHex(hexA, hexB, ratioPercent, alpha) {
        var rA = ((hexA >> 16) & 0xFF);
        var gA = ((hexA >> 8) & 0xFF);
        var bA = (hexA & 0xFF);

        var rB = ((hexB >> 16) & 0xFF);
        var gB = ((hexB >> 8) & 0xFF);
        var bB = (hexB & 0xFF);

        var r = ((rA * (100 - ratioPercent)) + (rB * ratioPercent)) / 100;
        var g = ((gA * (100 - ratioPercent)) + (gB * ratioPercent)) / 100;
        var b = ((bA * (100 - ratioPercent)) + (bB * ratioPercent)) / 100;

        return Gfx.createColor(alpha, r.toNumber(), g.toNumber(), b.toNumber());
    }

    function HUD_BG() {
        if (_cHudBg == null) { _cHudBg = fromHex(HUD_BG_HEX, 255); }
        return _cHudBg;
    }

    function PANEL_DARK() {
        return blendHex(HUD_BG_HEX, HEAT_WHITE_HEX, 12, 255);
    }

    function PANEL_STROKE() {
        return blendHex(HUD_BG_HEX, HEAT_WHITE_HEX, 22, 255);
    }

    function TEXT_PRIMARY() {
        if (_cTextPrimary == null) { _cTextPrimary = fromHex(HEAT_WHITE_HEX, 255); }
        return _cTextPrimary;
    }

    function TEXT_MUTED() {
        if (_cTextMuted == null) { _cTextMuted = fromHex(TEXT_MUTED_HEX, 255); }
        return _cTextMuted;
    }

    function HEAT_WHITE() {
        if (_cHeatWhite == null) { _cHeatWhite = fromHex(HEAT_WHITE_HEX, 255); }
        return _cHeatWhite;
    }

    function HEAT_YELLOW() {
        if (_cHeatYellow == null) { _cHeatYellow = fromHex(HEAT_YELLOW_HEX, 255); }
        return _cHeatYellow;
    }

    function HEAT_ORANGE_1() {
        if (_cHeatOrange1 == null) { _cHeatOrange1 = fromHex(HEAT_ORANGE_1_HEX, 255); }
        return _cHeatOrange1;
    }

    function HEAT_ORANGE_2() {
        if (_cHeatOrange2 == null) { _cHeatOrange2 = fromHex(HEAT_ORANGE_2_HEX, 255); }
        return _cHeatOrange2;
    }

    function HEAT_ORANGE_3() {
        if (_cHeatOrange3 == null) { _cHeatOrange3 = fromHex(HEAT_ORANGE_3_HEX, 255); }
        return _cHeatOrange3;
    }

    function HEAT_ORANGE_4() {
        if (_cHeatOrange4 == null) { _cHeatOrange4 = fromHex(HEAT_ORANGE_4_HEX, 255); }
        return _cHeatOrange4;
    }

    function CAPSULE_BLUE() {
        if (_cCapsuleBlue == null) { _cCapsuleBlue = fromHex(CAPSULE_BLUE_HEX, 255); }
        return _cCapsuleBlue;
    }

    function HUD_RED_BASE() {
        if (_cHudRedBase == null) { _cHudRedBase = fromHex(HUD_RED_BASE_HEX, 255); }
        return _cHudRedBase;
    }

    function HUD_RED_ALT() {
        if (_cHudRedAlt == null) { _cHudRedAlt = fromHex(HUD_RED_ALT_HEX, 255); }
        return _cHudRedAlt;
    }

    function HUD_RED_DARK() {
        if (_cHudRedDark == null) { _cHudRedDark = fromHex(HUD_RED_DARK_HEX, 255); }
        return _cHudRedDark;
    }

    function BATTERY_GREEN() {
        if (_cBatteryGreen == null) { _cBatteryGreen = fromHex(BATTERY_GREEN_HEX, 255); }
        return _cBatteryGreen;
    }

    function DOT_INACTIVE() {
        if (_cDotInactive == null) { _cDotInactive = fromHex(HEAT_WHITE_HEX, 110); }
        return _cDotInactive;
    }

    function SHADOW_DARK(alpha) {
        if (alpha == 80) {
            if (_cShadow80 == null) { _cShadow80 = fromHex(0x000000, 80); }
            return _cShadow80;
        }
        if (alpha == 120) {
            if (_cShadow120 == null) { _cShadow120 = fromHex(0x000000, 120); }
            return _cShadow120;
        }
        if (alpha == 200) {
            if (_cShadow200 == null) { _cShadow200 = fromHex(0x000000, 200); }
            return _cShadow200;
        }
        if (alpha == 255) {
            if (_cShadow255 == null) { _cShadow255 = fromHex(0x000000, 255); }
            return _cShadow255;
        }
        return fromHex(0x000000, alpha);
    }

    function GLOW_RING_1() {
        if (_cGlowOrange60 == null) { _cGlowOrange60 = fromHex(HEAT_ORANGE_1_HEX, 60); }
        return _cGlowOrange60;
    }

    function GLOW_RING_2() {
        if (_cGlowOrange90 == null) { _cGlowOrange90 = fromHex(HEAT_ORANGE_3_HEX, 90); }
        return _cGlowOrange90;
    }

    function GLOW_RING_3() {
        if (_cGlowYellow120 == null) { _cGlowYellow120 = fromHex(HEAT_YELLOW_HEX, 120); }
        return _cGlowYellow120;
    }

    function GLOW_RING_4() {
        if (_cGlowWhite180 == null) { _cGlowWhite180 = fromHex(HEAT_WHITE_HEX, 180); }
        return _cGlowWhite180;
    }

    // --- Blue / Cooling accessors ---
    function COOL_BLUE_BASE() {
        if (_cCoolBlueBase == null) { _cCoolBlueBase = fromHex(COOL_BLUE_BASE_HEX, 255); }
        return _cCoolBlueBase;
    }

    function COOL_BLUE_ALT() {
        if (_cCoolBlueAlt == null) { _cCoolBlueAlt = fromHex(COOL_BLUE_ALT_HEX, 255); }
        return _cCoolBlueAlt;
    }

    function COOL_BLUE_DARK() {
        if (_cCoolBlueDark == null) { _cCoolBlueDark = fromHex(COOL_BLUE_DARK_HEX, 255); }
        return _cCoolBlueDark;
    }

    function COOL_CYAN_1() {
        if (_cCoolCyan1 == null) { _cCoolCyan1 = fromHex(COOL_CYAN_1_HEX, 255); }
        return _cCoolCyan1;
    }

    function COOL_CYAN_2() {
        if (_cCoolCyan2 == null) { _cCoolCyan2 = fromHex(COOL_CYAN_2_HEX, 255); }
        return _cCoolCyan2;
    }

    function COOL_CYAN_3() {
        if (_cCoolCyan3 == null) { _cCoolCyan3 = fromHex(COOL_CYAN_3_HEX, 255); }
        return _cCoolCyan3;
    }

    function COOL_CYAN_4() {
        if (_cCoolCyan4 == null) { _cCoolCyan4 = fromHex(COOL_CYAN_4_HEX, 255); }
        return _cCoolCyan4;
    }

    function COOL_ACCENT() {
        if (_cCoolAccent == null) { _cCoolAccent = fromHex(COOL_ACCENT_HEX, 255); }
        return _cCoolAccent;
    }

    function GLOW_BLUE_1() {
        if (_cGlowBlue60 == null) { _cGlowBlue60 = fromHex(COOL_CYAN_1_HEX, 60); }
        return _cGlowBlue60;
    }

    function GLOW_BLUE_2() {
        if (_cGlowBlue90 == null) { _cGlowBlue90 = fromHex(COOL_CYAN_3_HEX, 90); }
        return _cGlowBlue90;
    }

    function GLOW_BLUE_3() {
        if (_cGlowCyan120 == null) { _cGlowCyan120 = fromHex(COOL_ACCENT_HEX, 120); }
        return _cGlowCyan120;
    }

    // --- Phase-aware accessors ---
    // Pass isWarming=true for red/heat, false for blue/cool
    function PHASE_BASE(isWarming) {
        return isWarming ? HUD_RED_BASE() : COOL_BLUE_BASE();
    }

    function PHASE_ALT(isWarming) {
        return isWarming ? HUD_RED_ALT() : COOL_BLUE_ALT();
    }

    function PHASE_DARK(isWarming) {
        return isWarming ? HUD_RED_DARK() : COOL_BLUE_DARK();
    }

    function PHASE_ACCENT_1(isWarming) {
        return isWarming ? HEAT_ORANGE_1() : COOL_CYAN_1();
    }

    function PHASE_ACCENT_2(isWarming) {
        return isWarming ? HEAT_ORANGE_2() : COOL_CYAN_2();
    }

    function PHASE_ACCENT_3(isWarming) {
        return isWarming ? HEAT_ORANGE_3() : COOL_CYAN_3();
    }

    function PHASE_ACCENT_4(isWarming) {
        return isWarming ? HEAT_ORANGE_4() : COOL_CYAN_4();
    }

    function PHASE_HIGHLIGHT(isWarming) {
        return isWarming ? HEAT_YELLOW() : COOL_ACCENT();
    }

    function PHASE_GLOW_1(isWarming) {
        return isWarming ? GLOW_RING_1() : GLOW_BLUE_1();
    }

    function PHASE_GLOW_2(isWarming) {
        return isWarming ? GLOW_RING_2() : GLOW_BLUE_2();
    }

    function PHASE_GLOW_3(isWarming) {
        return isWarming ? GLOW_RING_3() : GLOW_BLUE_3();
    }

    function PHASE_GLOW_4(isWarming) {
        return isWarming ? GLOW_RING_4() : GLOW_RING_4();
    }
}

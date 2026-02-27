class HudMetrics {
    var width;
    var height;

    var outerPadding;
    var innerPadding;
    var cornerRadius;
    var capsuleRadius;
    var contentWidth;
    var contentHeight;

    // Row heights
    var headerH;
    var topDataH;
    var timerH;
    var bottomDataH;
    var bottomLabelH;
    var footerH;

    // Row Y positions
    var headerY;
    var topDataY;
    var timerY;
    var bottomDataY;
    var bottomLabelY;
    var footerY;

    function initialize(dc) {
        width = dc.getWidth();
        height = dc.getHeight();

        // Minimal padding — fill as much of the round screen as possible
        // The round clipping naturally hides the corners
        outerPadding = ((width * 7) / 100).toNumber();
        innerPadding = ((width * 1) / 100).toNumber();
        if (innerPadding < 3) { innerPadding = 3; }

        cornerRadius = ((width * 3) / 100).toNumber();
        if (cornerRadius < 6) { cornerRadius = 6; }
        if (cornerRadius > 12) { cornerRadius = 12; }
        capsuleRadius = ((cornerRadius * 7) / 10).toNumber();

        contentWidth = width - (outerPadding * 2);
        contentHeight = height - (outerPadding * 2);

        // Row proportions (% of contentHeight):
        // Header (heat strip + Z-badge + title):  8%
        // Top data (large value + unit + badge):  16%
        // Main timer:                             30%
        // Bottom data (value + unit + capsules):  16%
        // Bottom label (icon + label text):       14%
        // Footer (battery + duration):            16%

        headerH = ((contentHeight * 8) / 100).toNumber();
        topDataH = ((contentHeight * 16) / 100).toNumber();
        timerH = ((contentHeight * 30) / 100).toNumber();
        bottomDataH = ((contentHeight * 16) / 100).toNumber();
        bottomLabelH = ((contentHeight * 14) / 100).toNumber();
        footerH = contentHeight - headerH - topDataH - timerH - bottomDataH - bottomLabelH;

        headerY = outerPadding;
        topDataY = headerY + headerH;
        timerY = topDataY + topDataH;
        bottomDataY = timerY + timerH;
        bottomLabelY = bottomDataY + bottomDataH;
        footerY = bottomLabelY + bottomLabelH;
    }
}

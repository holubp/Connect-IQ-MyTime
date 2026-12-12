using Toybox.Graphics as Gc;

// Map Garmin conditions independently for each day. Unknown conditions have no icon.
function forecastIcon(condition) {
	if (condition == 0) { return "01"; }
	if (condition == 23 || condition == 52) { return "02"; }
	if (condition == 1 || condition == 22) { return "03"; }
	if (condition == 2) { return "04"; }
	if (condition == 10 || condition == 15 || condition == 19 || condition == 26) { return "09"; }
	if (condition == 3 || condition == 11 || condition == 14 || condition == 18 || condition == 24 || condition == 25 || condition == 27 || condition == 31 || condition == 44 || condition == 45 || condition == 47 || condition == 49 || condition == 50) { return "10"; }
	if (condition == 6 || condition == 12 || condition == 28) { return "11"; }
	if (condition == 4 || condition == 7 || condition == 16 || condition == 17 || condition == 21 || condition == 34 || condition == 43 || condition == 46 || condition == 48 || condition == 51) { return "13"; }
	if (condition == 5 || condition == 8 || condition == 9 || condition == 20 || condition == 29 || condition == 30 || condition == 32 || condition == 33 || condition == 35 || condition == 36 || condition == 37 || condition == 38 || condition == 39 || condition == 40 || condition == 41 || condition == 42) { return "50"; }
	return null;
}

function drawWeatherIcon(dc, icon, x, y) {
	if (icon.equals("01")) { draw_icon_01(dc, x, y); }
	else if (icon.equals("02")) { draw_icon_02(dc, x, y); }
	else if (icon.equals("03")) { draw_icon_03(dc, x, y); }
	else if (icon.equals("04")) { draw_icon_04(dc, x, y); }
	else if (icon.equals("09")) { draw_icon_09(dc, x, y); }
	else if (icon.equals("10")) { draw_icon_10(dc, x, y); }
	else if (icon.equals("11")) { draw_icon_11(dc, x, y); }
	else if (icon.equals("13")) { draw_icon_13(dc, x, y); }
	else if (icon.equals("50")) { draw_icon_50(dc, x, y); }
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
}

function draw_icon_01(dc,xI,yI) {
	dc.setColor(0xffff00, Gc.COLOR_TRANSPARENT);
	dc.fillCircle(xI, yI + 1, 7);
}

function draw_icon_02(dc,xI,yI) {
	dc.setColor(0xffff00, Gc.COLOR_TRANSPARENT);
	dc.fillCircle(xI + 4, yI - 1, 5);
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 3, 10, 5);
	dc.fillCircle(xI - 4, yI + 4, 3);
	dc.fillCircle(xI + 6, yI + 4, 2);
	dc.fillCircle(xI - 2, yI + 1, 3);
	dc.fillCircle(xI + 3, yI + 2, 3);
}

function draw_icon_03(dc,xI,yI) {
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 2);
	dc.fillCircle(xI + 6, yI + 3, 3);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
}

function draw_icon_04(dc,xI,yI) {
	xI = xI + 2;
	yI = yI - 2;
	dc.setColor(Gc.COLOR_LT_GRAY, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
	xI = xI - 3;
	yI = yI + 3;
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
}

function draw_icon_09(dc,xI,yI) {
	xI = xI + 2;
	yI = yI - 3;
	dc.setColor(Gc.COLOR_LT_GRAY, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
	xI = xI - 3;
	yI = yI + 3;
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
	dc.setColor(Gc.COLOR_BLUE, Gc.COLOR_TRANSPARENT);
	dc.setPenWidth(2);
	xI = xI + 1;
	yI = yI - 3;
	dc.drawLine(xI + 4, yI + 5, xI + 4, yI + 7);									
	dc.drawLine(xI + 4, yI + 9, xI + 4, yI + 11);									
	dc.drawLine(xI + 1, yI + 7, xI + 1, yI + 9);									
	dc.drawLine(xI + 1, yI + 11, xI + 1, yI + 13);									
	dc.drawLine(xI - 2, yI + 5, xI - 2, yI + 7);									
	dc.drawLine(xI - 2, yI + 9, xI - 2, yI + 11);									
	dc.drawLine(xI - 5, yI + 7, xI - 5, yI + 9);									
	dc.drawLine(xI - 5, yI + 11, xI - 5, yI + 13);									
	dc.setPenWidth(1);
}

function draw_icon_10(dc,xI,yI) {
	xI = xI;
	yI = yI + 1;
	dc.setColor(0xffff00, Gc.COLOR_TRANSPARENT);
	dc.fillCircle(xI + 4, yI - 2, 5);
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
	dc.setColor(Gc.COLOR_BLUE, Gc.COLOR_TRANSPARENT);
	dc.setPenWidth(2);
	xI = xI + 1;
	yI = yI - 2;
	dc.drawLine(xI + 4, yI + 5, xI + 4, yI + 7);									
	dc.drawLine(xI + 4, yI + 9, xI + 4, yI + 11);									
	dc.drawLine(xI + 1, yI + 7, xI + 1, yI + 9);									
	dc.drawLine(xI + 1, yI + 11, xI + 1, yI + 13);									
	dc.drawLine(xI - 2, yI + 5, xI - 2, yI + 7);									
	dc.drawLine(xI - 2, yI + 9, xI - 2, yI + 11);									
	dc.drawLine(xI - 5, yI + 7, xI - 5, yI + 9);									
	dc.drawLine(xI - 5, yI + 11, xI - 5, yI + 13);									
	dc.setPenWidth(1);
}

function draw_icon_11(dc,xI,yI) {
	xI = xI + 2;
	yI = yI - 3;
	dc.setColor(Gc.COLOR_LT_GRAY, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
	xI = xI - 3;
	yI = yI + 3;
	dc.setColor(MyTimeFg, Gc.COLOR_TRANSPARENT);
	dc.fillRectangle(xI - 4, yI + 2, 10, 5);
	dc.fillCircle(xI - 4, yI + 3, 3);
	dc.fillCircle(xI + 6, yI + 3, 2);
	dc.fillCircle(xI - 2, yI, 3);
	dc.fillCircle(xI + 3, yI + 1, 3);
	dc.setColor(Gc.COLOR_ORANGE, Gc.COLOR_TRANSPARENT);
	dc.setPenWidth(2);
	dc.drawLine(xI + 2, yI + 1, xI - 1, yI + 5);							
	dc.drawLine(xI - 1, yI + 5, xI + 3, yI + 5);							
	dc.drawLine(xI + 3, yI + 5, xI - 1, yI + 11);							
	dc.setPenWidth(1);
}
//Schnee
function draw_icon_13(dc, xI, yI) {
	dc.drawLine(xI, yI + 1, xI, yI + 7);
	dc.drawPoint(xI + 1, yI + 5);
	dc.drawPoint(xI - 1, yI + 5);
	dc.drawLine(xI, yI + 1, xI, yI - 5);
	dc.drawPoint(xI + 1, yI - 3);
	dc.drawPoint(xI - 1, yI - 3);
	dc.drawLine(xI, yI + 1, xI - 6, yI - 2);
	dc.drawPoint(xI - 4, yI);
	dc.drawPoint(xI - 3, yI - 1);
	dc.drawLine(xI, yI + 1, xI + 6, yI + 4);
	dc.drawPoint(xI + 4, yI);
	dc.drawPoint(xI + 3, yI - 1);
	dc.drawLine(xI, yI + 1, xI + 6, yI - 2);
	dc.drawPoint(xI - 4, yI + 3);
	dc.drawPoint(xI - 3, yI + 4);
	dc.drawLine(xI, yI + 1, xI - 6, yI + 4);
	dc.drawPoint(xI + 4, yI + 3);
	dc.drawPoint(xI + 3, yI + 4);
}
//Nebel
function draw_icon_50(dc, xI, yI) {
	dc.drawLine(xI - 3, yI - 3, xI + 7, yI - 3);
	dc.drawLine(xI - 7, yI - 1, xI + 3, yI - 1);
	dc.drawLine(xI - 4, yI + 1, xI + 8, yI + 1);
	dc.drawLine(xI - 8, yI + 3, xI + 4, yI + 3);
	dc.drawLine(xI - 6, yI + 5, xI + 3, yI + 5);
	dc.drawLine(xI - 5, yI + 7, xI + 8, yI + 7);
}

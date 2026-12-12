// The compiler includes (:test) functions only in simulator test builds.
(:test)
function roundLayout(logger) {
    var face = new MyTimeView();
    face.getScreen();
    var width = Toybox.System.getDeviceSettings().screenWidth;
    return r * 2 == width && face.ModelTyp == (width - 240) / 20;
}

(:test)
function clockHands(logger) {
    var face = new MyTimeView();
    face.getScreen();
    dis = 20;
    Winkel = 0;
    face.Koord();
    if ((X - r).abs() > 0.01 || (Y - r + 20).abs() > 0.01) { return false; }
    Winkel = 90;
    face.Koord();
    return (X - r - 20).abs() < 0.01 && (Y - r).abs() < 0.01;
}

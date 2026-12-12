using Toybox.Application as App;
using Toybox.Application.Storage as Ast;
using Toybox.Background as Bg;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Communications as Comm;
using Toybox.Lang;

	var title;
	//Hauptfarbe
	var mainCol;
	//Keys
	var appid1, appid2;
	//Low-Power
	var lowPowView, anaZeig, anaOut, anaDig, anaCen, calView, battView, dateView;
	var anaZeigSet, anaOutSet, anaDigSet, anaCenSet;
	//Stunden, Minuten usw...
	var h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12;
	var vor, ab, vorh, abh;
	var m5_25_35_55, m10_50, m15_45, m20_40, m30,m0;
	//Fore and Background Things,DoNotDisturb
	var MyTimeBg, MyTimeFg;
	var dnd, dndOffline, sw, moveBar, oxy;
	
(:background)	
class MyTimeApp extends App.AppBase {

	const X_MINUTES = new Time.Duration(10 * 60);
		
    function initialize() {
        AppBase.initialize(); 
    }

	// Validate saved settings when loading them. Leave user preferences untouched.
	function choice(key, count, fallback) {
		var index = getProperty(key);
		if (index instanceof Lang.Number && index >= 0 && index < count) { return index; }
		return fallback;
	}

	function dialDigits(key, fallback) {
		var value = getProperty(key);
		if (!(value instanceof Lang.String) || value.length() != fallback.length()) { return fallback; }
		for (var i = 0; i < value.length(); i++) {
			if (value.substring(i, i + 1).toNumber() == null) { return fallback; }
		}
		return value;
	}

	function onSettingsChanged() { // Bei Änderungen der Settings in der GC App
	    
		title = getProperty("title");
		if (!(title instanceof Lang.String)) { title = "MyTime"; }
	
		var arrmainCol = [Graphics.COLOR_WHITE,Graphics.COLOR_BLUE,Graphics.COLOR_DK_BLUE,Graphics.COLOR_RED,Graphics.COLOR_DK_RED,Graphics.COLOR_GREEN,Graphics.COLOR_DK_GREEN,Graphics.COLOR_ORANGE,Graphics.COLOR_YELLOW,Graphics.COLOR_PINK,Graphics.COLOR_PURPLE,Graphics.COLOR_LT_GRAY,Graphics.COLOR_DK_GRAY,Graphics.COLOR_BLACK,0,102,204,13056,13158,13260,26112,26214,26316,39168,39270,39372,52224,52326,52428,65280,65382,65484,3342336,3342438,3342540,3355392,3355494,3355596,3368448,3368550,3368652,3381504,3381606,3381708,3394560,3394662,3394764,3407616,3407718,3407820,6684672,6684774,6684876,6697728,6697830,6697932,6710784,6710886,6710988,6723840,6723942,6724044,6736896,6736998,6737100,6749952,6750054,6750156,10027008,10027110,10027212,10040064,10040166,10040268,10053120,10053222,10053324,10066176,10066278,10066380,10079232,10079334,10079436,10092288,10092390,10092492,13369344,13369446,13369548,13382400,13382502,13382604,13395456,13395558,13395660,13408512,13408614,13408716,13421568,13421670,13421772,13434624,13434726,13434828,16711680,16711782,16711884,16724736,16724838,16724940,16737792,16737894,16737996,16750848,16750950,16751052,16763904,16764006,16764108,16776960,16777062,16777164];

		mainCol = arrmainCol[choice("mainCol", arrmainCol.size(), 1)];
		
		appid1 = getProperty("appid1");
		if (!(appid1 instanceof Lang.String)) { appid1 = ""; }
		Ast.setValue("appid1", appid1);

		appid2 = getProperty("appid2");
		if (!(appid2 instanceof Lang.String)) { appid2 = ""; }
		Ast.setValue("appid2", appid2);

		calView = getProperty("calView");

		battView = getProperty("battView");

		dateView = getProperty("dateView");

		lowPowView = choice("lowPowView", 4, 2);
		
		moveBar = getProperty("moveBar");
		
		dndOffline = getProperty("dndOffline");
		Ast.setValue("dndOffline", dndOffline);

		oxy = getProperty("oxy");
		
		sw = getProperty("sw");
		
		anaZeig = choice("anaZeig", 3, 0);
		anaZeigSet = dialDigits("anaZeigSet", "865433");
		
		anaOut = choice("anaOut", 7, 3);
		anaOutSet = dialDigits("anaOutSet", "326424");
		
		anaDig = choice("anaDig", 3, 1);
		anaDigSet = dialDigits("anaDigSet", "33");
		
		anaCen = choice("anaCen", 3, 2);
		anaCenSet = dialDigits("anaCenSet", "48");

		var arrlowCol = [Graphics.COLOR_WHITE, Graphics.COLOR_BLUE, Graphics.COLOR_DK_BLUE, Graphics.COLOR_RED, Graphics.COLOR_DK_RED, Graphics.COLOR_GREEN, Graphics.COLOR_DK_GREEN, Graphics.COLOR_ORANGE, Graphics.COLOR_YELLOW, Graphics.COLOR_PINK, Graphics.COLOR_PURPLE, Graphics.COLOR_LT_GRAY, Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK];
		
		MyTimeFg = arrlowCol[choice("MyTimeFg", arrlowCol.size(), 0)];
		Ast.setValue("FgCol", MyTimeFg);
		MyTimeBg = arrlowCol[choice("MyTimeBg", arrlowCol.size(), 13)];
		Ast.setValue("BgCol", MyTimeBg);
		
		var tempUnits = System.getDeviceSettings().temperatureUnits;
		if (tempUnits == 0){//allf. Imperial Einstellungen in owm übersetzen
			tempUnits = "metric";
		} else {
			tempUnits = "imperial";
		}
		Ast.setValue("tempUnits",tempUnits);
		
		h1 = getProperty("h1");
		h2 = getProperty("h2");
		h3 = getProperty("h3");
		h4 = getProperty("h4");
		h5 = getProperty("h5");
		h6 = getProperty("h6");
		h7 = getProperty("h7");
		h8 = getProperty("h8");
		h9 = getProperty("h9");
		h10 = getProperty("h10");
		h11 = getProperty("h11");
		h12 = getProperty("h12");
		
		vor = getProperty("vor");
		ab = getProperty("ab");
		vorh = getProperty("vorh");
		abh = getProperty("abh");
		
		m5_25_35_55 = getProperty("m5_25_35_55");
		m10_50 = getProperty("m10_50");
		m15_45 = getProperty("m15_45");
		m20_40 = getProperty("m20_40");
		m30 = getProperty("m30");
		m0 = getProperty("m0");

		dnd = getProperty("dnd");

		registerEvents();	    
	    WatchUi.requestUpdate();   //Screenupdate
	}
	
    // onStart() is called on application start up
    function onStart(state) {
    	registerEvents();
    }

    // onStop() is called when your application is exiting
    function onStop(state) {
	}

    // Return the initial view of your application here
    function getInitialView() {
		onSettingsChanged();
        return [new MyTimeView()];
    }
        
	function onBackgroundData(data) {
		// Schedule first, even if a request was skipped or its result is incomplete.
		registerEvents();
		if (!(data instanceof Lang.Array) || data.size() != 4) { return; }
		if (data[2] == 200 && hasServiceKey(getProperty("appid1"))) { storeWeather(data[0]); }
		if (data[3] != null && hasServiceKey(getProperty("appid2"))) { storeElevation(data[1], data[3]); }
		WatchUi.requestUpdate();
	}

	function registerEvents(){
		var lastTime = Bg.getLastTemporalEventTime();
		if (lastTime != null) {
		    // Events scheduled for a time in the past trigger immediately
		    var nextTime = lastTime.add(X_MINUTES);
		    Bg.registerForTemporalEvent(nextTime);
		} else {
		    Bg.registerForTemporalEvent(Time.now());
		}
	}
	
	function getServiceDelegate(){
        return [new MyServiceDelegate()];
    }
}
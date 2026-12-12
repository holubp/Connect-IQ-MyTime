using Toybox.Background as Bg;
using Toybox.Communications as Comm;
using Toybox.System as Sys;
using Toybox.Application.Storage as Ast;
using Toybox.Lang;

(:background)
class MyServiceDelegate extends Sys.ServiceDelegate {
	function initialize() {
		ServiceDelegate.initialize();
	}

	var weather = null;
	var weatherCode = null;
	var lat = Ast.getValue("lastLat");
	var lon = Ast.getValue("lastLong");

	function onTemporalEvent() {
		var device = Sys.getDeviceSettings();
		if (!device.phoneConnected || (device.doNotDisturb && Ast.getValue("dndOffline") == true)
				|| !isNumeric(lat) || lat < -90 || lat > 90
				|| !isNumeric(lon) || lon < -180 || lon > 180) {
			// A non-null result lets the app schedule the next one-shot event.
			Bg.exit([null, null, null, null]);
			return;
		}

		var key = Ast.getValue("appid1");
		if (hasServiceKey(key)) {
			var params = {"lat" => lat, "lon" => lon, "appid" => key,
				"units" => Ast.getValue("tempUnits"), "lang" => Ast.getValue("langi")};
			Comm.makeWebRequest("https://api.openweathermap.org/data/2.5/weather",
				params, {}, method(:responseCallback1));
		} else {
			requestElevation();
		}
	}

	function responseCallback1(responseCode as Lang.Number, data as Lang.Dictionary or Lang.String or Toybox.PersistedContent.Iterator or Null) as Void {
		weatherCode = responseCode;
		if (responseCode == 200 && data instanceof Lang.Dictionary) {
			weather = data;
		}
		requestElevation();
	}

	function requestElevation() {
		var key = Ast.getValue("appid2");
		if (hasServiceKey(key)) {
			var url = "https://api.jawg.io/elevations?locations=" + lat + "," + lon + "&access-token=" + key;
			Comm.makeWebRequest(url, {}, {}, method(:responseCallback2));
		} else {
			finishRequest(null, null);
		}
	}

	function responseCallback2(responseCode as Lang.Number, data as Lang.Dictionary or Lang.String or Toybox.PersistedContent.Iterator or Null) as Void {
		finishRequest(responseCode, data);
	}

	function finishRequest(responseCode, data) {
		if (responseCode != 200 || !(data instanceof Lang.Array)) { data = null; }
		try {
			Bg.exit([weather, data, weatherCode, responseCode]);
		} catch (ex instanceof Bg.ExitDataSizeLimitException) {
			Bg.exit([null, null, null, null]);
		}
	}
}

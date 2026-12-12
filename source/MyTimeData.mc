using Toybox.Lang;
using Toybox.Application.Storage as Ast;

(:background)
function isNumeric(value) {
	return value instanceof Lang.Number || value instanceof Lang.Float
		|| value instanceof Lang.Double || value instanceof Lang.Long;
}

(:background)
function hasServiceKey(key) {
	return key instanceof Lang.String && key.length() > 0;
}

function isTimestamp(value) {
	return value instanceof Lang.Number && value > 0;
}

// Keep the existing storage offset, including for a calm (zero) reading.
function storedWindValue(value) {
	return isNumeric(value) ? value + 50 : null;
}

function storeWeather(data) {
	// Validate the full observation before replacing any cached fields.
	if (!(data instanceof Lang.Dictionary) || !isTimestamp(data["dt"])
			|| !(data["name"] instanceof Lang.String)) { return; }
	var main = data["main"];
	var icons = data["weather"];
	if (!(main instanceof Lang.Dictionary) || !isNumeric(main["temp"])
			|| !(icons instanceof Lang.Array) || icons.size() == 0
			|| !(icons[0] instanceof Lang.Dictionary)) { return; }
	var icon = icons[0]["icon"];
	if (!(icon instanceof Lang.String) || icon.length() < 2) { return; }

	// Optional fields must not carry over from another observation.
	var wind = data["wind"];
	var sys = data["sys"];
	if (!(wind instanceof Lang.Dictionary)) { wind = {}; }
	if (!(sys instanceof Lang.Dictionary)) { sys = {}; }
	Ast.setValue("WebTemp", main["temp"]);
	Ast.setValue("WebOrt", data["name"]);
	Ast.setValue("WebIcon", icon);
	Ast.setValue("WebWindDeg", storedWindValue(wind["deg"]));
	Ast.setValue("WebWindSpeed", storedWindValue(wind["speed"]));
	Ast.setValue("WebSunrise", isTimestamp(sys["sunrise"]) ? sys["sunrise"] : null);
	Ast.setValue("WebSunset", isTimestamp(sys["sunset"]) ? sys["sunset"] : null);
	Ast.setValue("WebPressure", isNumeric(main["pressure"]) ? main["pressure"] : null);
	Ast.setValue("WebHumidity", isNumeric(main["humidity"]) ? main["humidity"] : null);
	Ast.setValue("WebCountry", sys["country"] instanceof Lang.String ? sys["country"] : null);
	Ast.setValue("WebWeatherTR", data["dt"]);
	Ast.setValue("WebWeatherCode", 200);
}

function storeElevation(data, code) {
	if (code == 200 && data instanceof Lang.Array && data.size() > 0
			&& data[0] instanceof Lang.Dictionary && isNumeric(data[0]["elevation"])) {
		Ast.setValue("WebH", data[0]["elevation"]);
		Ast.setValue("WebHCode", 200);
	} else {
		// Mark failed and malformed responses so the view uses local altitude.
		Ast.setValue("WebHCode", code instanceof Lang.Number && code != 200 ? code : null);
	}
}

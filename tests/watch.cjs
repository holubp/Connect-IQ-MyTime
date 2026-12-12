// Host smoke tests only. Run the watch face's function bodies against a small
// Toybox fixture. This does not model Garmin's compiler, memory limits or VM.
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');

function load(name) {
    // Each test uses a single instance of each class in its own context.
    // The delegate runs separately so its globals cannot leak into the view.
    return readFileSync(join(__dirname, '../source', name + '.mc'), 'utf8')
        .replace(/\b(\d+)L\b/g, '$1') // All moon timestamps are exact JavaScript integers.
        .replace(/^\s*using .*?;|^\s*\(:background\)\s*$/gm, '')
        .replace(/ as (?:Lang\.Number|Lang\.Dictionary or Lang\.String or Toybox\.PersistedContent\.Iterator or Null|Void)\b/g, '')
        .replace(/class \w+ extends [\w.]+\s*\{([\s\S]*)\}\s*$/, '$1')
        .replace(/([\w.]+(?:\(\))?) has :(\w+)/g, '("$2" in $1)')
        .replace(/method\(:(\w+)\)/g, '$1')
        .replace(/" => /g, '": ')
        .replace(/new \[(\d+)\]/g, 'new Array($1)')
        .replace(/catch \((\w+) instanceof ([\w.]+)\) \{/g,
            'catch ($1) { if (!($1 instanceof $2)) throw $1;')
        .replace(/\.size\(\)/g, '.length')
        .replace(/\.length\(\)/g, '.length');
}

const foreground = ['MyTimeApp', 'MyTimeView', 'MyTimeDrawTop', 'MyTimeDrawSysIcon',
    'MyTimeDrawDF6', 'MyTimeMoon', 'MyTimeWeatherIcon'].map(load).join('\n');
const background = load('MyTimeBG');

function watch({ properties = {}, store = {}, service = false } = {}) {
    const device = { screenWidth: 260, is24Hour: true, phoneConnected: true,
        temperatureUnits: 0, doNotDisturb: false, alarmCount: 0, notificationCount: 0 };
    const activity = { altitude: 300, currentHeartRate: 70, currentOxygenSaturation: 97 };
    const monitor = { steps: 500, stepGoal: 5000, calories: 300, distance: 40000,
        floorsClimbed: 3, floorsClimbedGoal: 10, moveBarLevel: 0 };
    const profile = { birthYear: 1980, weight: 75000, height: 180, gender: 1 };
    const settings = { mainCol: 1, MyTimeFg: 0, MyTimeBg: 13, title: 'MyTime',
        appid1: '', appid2: '', dnd: true, lowPowView: 2, calView: 0,
        anaZeig: 0, anaOut: 3, anaDig: 1, anaCen: 2, anaZeigSet: '865433',
        anaOutSet: '326424', anaDigSet: '33', anaCenSet: '48', ...properties };
    const draws = [], requests = [], exits = [], events = [];
    const graphics = new Proxy({}, { get: (_, key) => key });
    const dc = new Proxy({}, { get(_, name) {
        if (name === 'getTextWidthInPixels') return s => s.length * 6;
        if (name === 'getTextDimensions') return () => [12, 12];
        return (...args) => {
            assert.ok(args.every(a => a != null && (typeof a !== 'number' || Number.isFinite(a))),
                name + ' received missing or non-finite data');
            draws.push([name, ...args]);
        };
    } });
    const Sys = { getDeviceSettings: () => device, getSystemStats: () => ({ battery: 85 }) };
    const Ac = { getActivityInfo: () => activity };
    const Ui = { requestUpdate() {}, loadResource: id => id };
    const ctx = vm.createContext({ device, activity, profile, monitor, store, settings,
        dc, draws, requests, exits, events, Sys, System: Sys, Ac, Activity: Ac, Ui, WatchUi: Ui,
        Gc: graphics, Graphics: graphics, UP: { getProfile: () => profile },
        AM: { getInfo: () => monitor }, getProperty: k => settings[k] ?? null,
        Ast: { getValue: k => store[k] ?? null, setValue: (k, v) => { store[k] = v; } },
        Bg: { ExitDataSizeLimitException: class extends Error {}, getLastTemporalEventTime: () => null, registerForTemporalEvent: t => events.push(t),
            exit: data => exits.push(data) },
        Comm: { makeWebRequest: (url, params, opts, callback) => requests.push({url, params, callback}) },
        W: { getCurrentConditions: () => null, getDailyForecast: () => null },
        Rez: { Layouts: { WatchFace() {} }, Fonts: graphics, Strings: graphics }, setLayout() {},
        Gregorian: { info: () => ({ year: 2026, month: 12, day: 12, day_of_week: 7,
            hour: 14, min: 30, sec: 0 }) },
    });
    vm.runInContext(`
        Number.prototype.toNumber = function () { return Math.trunc(this); };
        Number.prototype.toFloat = function () { return Number(this); };
        Number.prototype.abs = function () { return Math.abs(this); };
        Number.prototype.format = function (f) {
            return f === "%.1f" ? this.toFixed(1) : String(this).padStart(2, "0");
        };
        String.prototype.toNumber = function () { return parseInt(this, 10) || (this == "0" ? 0 : null); };
        String.prototype.equals = function (s) { return String(this) === s; };
        Math.toRadians = x => x * Math.PI / 180;
        Math.rand = () => 1;
        var Time = { Duration: class {}, now: () => new Time.Moment(1797078600),
            Moment: class { constructor(t) { this.value = () => t; }
                greaterThan(other) { return this.value() > other.value(); }
                lessThan(other) { return this.value() < other.value(); } } };
        var Lang = { format: (fmt, values) => String(values[0]) };
    `, ctx);
    // Detect primitive Monkey C types, including fixtures from the host realm.
    for (const [type, check] of Object.entries({
        String: v => typeof v === 'string', Number: Number.isInteger, Array: Array.isArray,
        Float: v => typeof v === 'number', Long: Number.isInteger, Double: v => typeof v === 'number',
        Dictionary: v => v != null && typeof v === 'object' && !Array.isArray(v)
    })) ctx.Lang[type] = { [Symbol.hasInstance]: check };
    vm.runInContext(load('MyTimeData') + '\n' + (service ? background : foreground), ctx);
    ctx.render = () => {
        draws.length = 0;
        ctx.onUpdate(dc);
        return draws.filter(d => d[0] === 'drawText').map(d => d[4]);
    };
    return ctx;
}

module.exports = watch;

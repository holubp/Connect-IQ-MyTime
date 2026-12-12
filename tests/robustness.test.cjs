const test = require('node:test');
const assert = require('node:assert/strict');
const watch = require('./watch.cjs');

function start(options) {
    const w = watch(options);
    w.onSettingsChanged();
    w.onLayout(w.dc);
    return w;
}

test('layout and wake preserve the last good fix with missing altitude and station', () => {
    const w = watch({ store: { alti: 25, lastLat: 5, lastLong: 15 } });
    w.activity.altitude = null;
    w.W.getCurrentConditions = () => ({ observationLocationPosition: null });
    w.onLayout(w.dc);
    w.onExitSleep();
    assert.equal(w.store.alti, 25);
    assert.equal(w.store.lastLat, 5);
    assert.equal(w.store.lastLong, 15);
    w.activity.altitude = 0;
    w.W.getCurrentConditions = () => ({ observationLocationPosition: { toDegrees: () => [0, -5] } });
    w.onExitSleep();
    assert.equal(w.store.alti, 0);
    assert.equal(w.store.lastLat, 0);
    assert.equal(w.store.lastLong, -5);
});

test('normal activity data and time render at every supported width', () => {
    for (const width of [240, 260, 280]) {
        const w = start();
        w.device.screenWidth = width;
        w.getScreen();
        const text = w.render();
        for (const item of ['14:30', '0.4', 500, 300, 3, '23.1', '70']) {
            assert.ok(text.includes(item), 'missing ' + item);
        }
    }
});

test('missing activity and profile fields leave the time visible without invented values', () => {
    const w = start({ properties: { calView: 1 } });
    for (const obj of [w.monitor, w.profile, w.activity]) {
        for (const key of Object.keys(obj)) obj[key] = null;
    }
    const text = w.render();
    assert.ok(text.includes('14:30'));
    assert.ok(!text.includes('0.0'));
    assert.ok(!text.includes('cal'));
    assert.ok(!text.includes('NaN'));
});

test('missing and zero goals keep counts visible without filling progress arcs', () => {
    for (const goal of [null, 0]) {
        const w = start();
        w.monitor.stepGoal = w.monitor.floorsClimbedGoal = goal;
        const text = w.render();
        assert.ok(text.includes(500) && text.includes(3));
        const arcs = w.draws.filter(d => d[0] === 'drawArc' && d[3] === 127);
        assert.equal(arcs.length, 10);
    }
});

test('zero height and devices without floors or oxygen still show the time', () => {
    const w = start();
    w.profile.height = 0;
    delete w.monitor.floorsClimbed;
    delete w.monitor.floorsClimbedGoal;
    delete w.activity.currentOxygenSaturation;
    const text = w.render();
    assert.ok(text.includes('14:30'));
    assert.ok(!text.includes('Infinity'));
});

test('zero elevation renders and incomplete web elevation falls back to local', () => {
    const w = start({ properties: { appid2: 'height' } });
    Object.assign(w.store, { alti: 0, WebHCode: 200 });
    assert.ok(w.render().includes('0*'));
    Object.assign(w.store, { alti: null, WebH: 123 });
    assert.ok(w.render().includes(123));
});

function service(overrides = {}, device = {}) {
    const store = { lastLat: 0, lastLong: -1, appid1: 'weather', appid2: 'height',
        langi: 'en', tempUnits: 'metric', dndOffline: true, ...overrides };
    const w = watch({ service: true, store });
    Object.assign(w.device, device);
    w.onTemporalEvent();
    return w;
}

test('skipped updates finish once and allow the next update to be scheduled', () => {
    for (const args of [[{}, { phoneConnected: false }], [{}, { doNotDisturb: true }],
        [{ lastLat: null }], [{ lastLong: 181 }], [{ appid1: '', appid2: null }]]) {
        const w = service(...args);
        assert.equal(w.requests.length, 0);
        assert.equal(w.exits.length, 1);
        const app = watch();
        app.onBackgroundData(w.exits[0]);
        assert.equal(app.events.length, 1);
    }
});

test('each configured service works without the other key', () => {
    const weather = service({ appid2: '' });
    assert.equal(weather.requests[0].params.lat, 0);
    weather.requests[0].callback(200, { name: 'Town' });
    assert.equal(weather.requests.length, 1);
    assert.deepEqual([...weather.exits[0]], [{ name: 'Town' }, null, 200, null]);
    const elevation = service({ appid1: null });
    assert.match(elevation.requests[0].url, /elevations/);
    elevation.requests[0].callback(200, [{ elevation: 0 }]);
    assert.deepEqual([...elevation.exits[0]], [null, [{ elevation: 0 }], null, 200]);
});

test('weather failure still allows elevation and discards error response bodies', () => {
    const w = service({ dndOffline: false }, { doNotDisturb: true });
    w.requests[0].callback(503, 'unavailable');
    w.requests[1].callback(200, [{ elevation: 123 }]);
    assert.equal(w.exits.length, 1);
    assert.deepEqual([...w.exits[0]], [null, [{ elevation: 123 }], 503, 200]);
});

test('an oversized response still completes the background event', () => {
    const w = service();
    const exit = w.Bg.exit;
    w.Bg.exit = data => {
        if (data[0] != null) throw new w.Bg.ExitDataSizeLimitException();
        exit(data);
    };
    w.requests[0].callback(200, { name: 'Oversized' });
    w.requests[1].callback(500, null);
    assert.equal(w.exits.length, 1);
    assert.deepEqual([...w.exits[0]], [null, null, null, null]);
});

const conditions = {
    dt: 1797078500, name: 'Town', main: { temp: 0, humidity: 0, pressure: 1000 },
    weather: [{ icon: '01d' }], wind: { deg: 0, speed: 0 },
    sys: { sunrise: 1797055200, sunset: 1797087600, country: 'XX' }
};

test('a complete update keeps zero readings and renders the town, weather and elevation', () => {
    const w = start({ properties: { appid1: 'weather', appid2: 'height' } });
    w.onBackgroundData([conditions, [{ elevation: 0 }], 200, 200]);
    assert.equal(w.store.WebWindDeg, 50);
    assert.equal(w.store.WebWindSpeed, 50);
    assert.equal(w.store.WebHumidity, 0);
    assert.equal(w.store.WebH, 0);
    const text = w.render();
    assert.ok(text.includes('Town') && text.includes('0°'));
    assert.ok(w.draws.some(d => d[0] === 'fillCircle' && d[1] === 130 && d[3] === 7));
});

test('missing or truncated background results preserve cached values and reschedule', () => {
    for (const data of [null, [], [conditions, [], 200], 'bad', {}, [null, [], 503, 503]]) {
        const w = watch({ properties: { appid1: 'weather', appid2: 'height' }, store: { WebTemp: 7, WebWeatherTR: 42, WebH: 2 } });
        w.onBackgroundData(data);
        assert.equal(w.store.WebTemp, 7);
        assert.equal(w.store.WebWeatherTR, 42);
        assert.equal(w.store.WebH, 2);
        assert.equal(w.events.length, 1);
    }
});

test('malformed weather never partially replaces a good observation or blocks elevation', () => {
    for (const data of [null, {}, [], { ...conditions, weather: [] },
        { ...conditions, weather: [{icon: '0'}] }, { ...conditions, main: { temp: 'bad' } },
        { ...conditions, name: null }, { ...conditions, dt: 'bad' }]) {
        const w = watch({ properties: { appid1: 'weather', appid2: 'height' }, store: { WebTemp: 7, WebWeatherTR: 42 } });
        w.onBackgroundData([data, [{ elevation: -1 }], 200, 200]);
        assert.equal(w.store.WebTemp, 7);
        assert.equal(w.store.WebWeatherTR, 42);
        assert.equal(w.store.WebH, -1);
        assert.equal(w.events.length, 1);
    }
});

test('missing ancillary weather and bad elevation leave the new core observation usable', () => {
    const w = start({ properties: { appid1: 'weather', appid2: 'height' } });
    w.onBackgroundData([conditions, [{ elevation: 5 }], 200, 200]);
    const partial = { ...conditions, name: 'West', wind: null, sys: null, main: { temp: -4 } };
    for (const elevation of [null, [], [null], [{}], [{ elevation: 'bad' }]]) {
        w.onBackgroundData([partial, elevation, 200, 200]);
        assert.equal(w.store.WebTemp, -4);
        assert.equal(w.store.WebWindSpeed, null);
        assert.equal(w.store.WebSunrise, null);
        const text = w.render();
        assert.ok(text.includes('West') && text.includes('300*'));
    }
});

test('partial stored weather cannot break drawing during any rotating field', () => {
    const w = start({ properties: { appid1: 'weather', sw: true },
        store: { WebWeatherCode: 200, WebIcon: '', WebWindSpeed: 'bad',
            WebPressure: 1002, WebSunrise: 'bad', WebSunset: 42 } });
    for (let i = 0; i < 12; i++) {
        const text = w.render();
        assert.ok(text.includes('14:30'));
        assert.ok(!text.includes('null %'));
        assert.ok(!text.includes('NaN km/h'));
    }
});

test('forecast handles empty, short and sparse days and converts each valid zero independently', () => {
    const w = start({ properties: { appid1: 'weather' } });
    w.device.temperatureUnits = 1;
    for (const df of [[], [null], [null, null], [null, { lowTemperature: null, highTemperature: null, condition: null }]]) {
        w.W.getDailyForecast = () => df;
        w.onBackgroundData([null, null, null, null]);
        assert.ok(w.render().includes('no data'));
    }
    w.W.getDailyForecast = () => [null, { lowTemperature: 0, highTemperature: null, condition: 0 }];
    w.onBackgroundData([null, null, null, null]);
    assert.ok(w.render().includes(32));
    w.W.getDailyForecast = () => [null, null, { highTemperature: 10, lowTemperature: null, condition: null }];
    const text = w.render();
    assert.ok(text.includes(50) && !text.includes(32));
});

test('forecast stops at three future days and an unknown condition never borrows a previous icon', () => {
    const w = start({ properties: { appid1: 'weather' } });
    const day = { lowTemperature: -4, highTemperature: 5, condition: 0 };
    w.W.getDailyForecast = () => [null, day, { ...day, condition: 53 }, day, day];
    w.onBackgroundData([null, null, null, null]);
    const text = w.render();
    assert.equal(text.filter(t => t === -4).length, 3);
    const suns = w.draws.filter(d => d[0] === 'fillCircle' && d[1] > 130 && d[3] === 7);
    assert.deepEqual(suns.map(d => d[1]), [185, 231]);
});

test('out-of-range colours and missing title or keys use defaults without modifying preferences', () => {
    const w = start({ properties: { mainCol: 9999, MyTimeFg: -1, MyTimeBg: null,
        title: null, appid1: null, appid2: null } });
    const text = w.render();
    assert.ok(text.includes('MyTime') && text.includes('No Openweathermap-Key!'));
    assert.equal(w.store.FgCol, 'COLOR_WHITE');
    assert.equal(w.store.BgCol, 'COLOR_BLACK');
    assert.ok(w.draws.some(d => d[0] === 'setColor' && d[1] === 'COLOR_BLUE'));
    assert.equal(w.settings.mainCol, 9999);
    assert.equal(w.store.appid1, '');
    assert.equal(w.store.appid2, '');
});

test('bad analogue preferences render the default dial while valid custom hands survive', () => {
    function dial(properties) {
        const w = start({ properties: { lowPowView: 0, ...properties } });
        w.onEnterSleep();
        w.render();
        return w.draws;
    }
    const expected = dial({});
    assert.deepEqual(dial({ anaZeigSet: '8x5433', anaCenSet: '4!', anaDigSet: null,
        anaOutSet: 'abc123' }), expected);
    assert.deepEqual(dial({ anaZeig: 99, anaZeigSet: null, anaCenSet: 'x' }), expected);
    assert.notDeepEqual(dial({ anaZeigSet: '745433' }), expected);
});

test('invalid low power mode and missing word clock text still show the time', () => {
    for (const lowPowView of [99, null, 1]) {
        const w = start({ properties: { lowPowView, m30: null } });
        w.onEnterSleep();
        assert.ok(w.render().includes('14:30'));
        w.onExitSleep();
        assert.ok(w.render().includes('14:30'));
    }
});

test('word, normal and digital sleep modes survive wake and Do Not Disturb', () => {
    for (const lowPowView of [1, 2, 3]) {
        const w = start({ properties: { lowPowView, h3: 'Three', m30: 'Half' } });
        w.onEnterSleep();
        const text = w.render();
        assert.ok(lowPowView === 1 ? text.includes('Three') && text.includes('Half') : text.includes('14:30'));
        w.device.doNotDisturb = true;
        assert.deepEqual(w.render(), []);
        assert.equal(w.draws.filter(d => d[0] === 'fillCircle').length, 3);
        w.device.doNotDisturb = false;
        w.onExitSleep();
        assert.ok(w.render().includes('14:30'));
    }
});

test('moon redraw uses the frame time and follows month boundaries and clock corrections', () => {
    const w = start();
    let now = 1797078600, reads = 0;
    w.Time.now = () => { reads++; return new w.Time.Moment(now); };
    const info = w.Gregorian.info;
    w.Gregorian.info = moment => ({ ...info(), day: new Date(moment.value() * 1000).getUTCDate() });
    function moonDay() {
        w.render();
        // The small day label is 22 pixels to the right of the moon.
        return w.draws.find(d => d[0] === 'drawText' && d[1] === 173 && d[2] === 238)?.[4];
    }
    assert.equal(moonDay(), '24');
    assert.equal(reads, 1);
    now = 1798075689; // full moon, 24 December 2026
    assert.equal(moonDay(), '22');
    assert.ok(w.draws.some(d => d[0] === 'drawText' && d[4] === 'F'));
    now = 1797078600;
    assert.equal(moonDay(), '24');
    now = 0;
    assert.equal(moonDay(), undefined);
});

test('removing the elevation key restores local altitude even if a late reply arrives', () => {
    const w = start({ properties: { appid2: 'height' } });
    w.onBackgroundData([null, [{ elevation: 55 }], null, 200]);
    assert.ok(w.render().includes(55));
    w.settings.appid2 = '';
    w.onSettingsChanged();
    assert.ok(w.render().includes('300*'));
    w.onBackgroundData([null, [{ elevation: 56 }], null, 200]);
    assert.ok(w.render().includes('300*'));
    assert.notEqual(w.store.WebH, 56);
});

test('a later update after reconnection reaches the view through the background payload', () => {
    const app = start({ properties: { appid1: 'weather', appid2: 'height' } });
    app.W.getCurrentConditions = () => ({ observationLocationPosition: { toDegrees: () => [0, -5] } });
    app.onExitSleep();
    const offline = watch({ service: true, store: app.store });
    offline.device.phoneConnected = false;
    offline.onTemporalEvent();
    app.onBackgroundData(offline.exits[0]);
    assert.ok(app.render().includes('14:30'));

    const online = watch({ service: true, store: app.store });
    online.onTemporalEvent();
    assert.equal(online.requests[0].params.lat, 0);
    assert.equal(online.requests[0].params.lon, -5);
    online.requests[0].callback(200, conditions);
    online.requests[1].callback(200, [{ elevation: 132 }]);
    app.onBackgroundData(online.exits[0]);
    const text = app.render();
    assert.ok(text.includes(132) && text.includes('Town') && text.includes('0°'));
});

test('removing the weather key stops cached fields, colour changes and late updates', () => {
    const w = start({ properties: { appid1: 'weather', appid2: 'height', sw: true } });
    const night = { ...conditions, sys: { sunrise: 1797055200, sunset: 1797060000 } };
    w.onBackgroundData([night, null, 200, null]);
    const cycle = () => Array.from({ length: 12 }, () => w.render()).flat();
    const before = cycle();
    assert.ok(before.includes('Town') && before.includes('0 km/h') && before.includes(1000));
    assert.equal(w.MyTimeBg, 'COLOR_WHITE');

    w.settings.appid1 = '';
    w.onSettingsChanged();
    w.onBackgroundData([{ ...night, name: 'Late' }, [{ elevation: 41 }], 200, 200]);
    const after = cycle();
    assert.ok(after.includes('No Openweathermap-Key!'));
    assert.ok(!after.includes('0 km/h') && !after.includes(1000) && !after.includes('0 %'));
    assert.ok(after.includes('No Sun'));
    assert.equal(w.MyTimeBg, 'COLOR_BLACK');
    assert.notEqual(w.store.WebOrt, 'Late');
    assert.equal(w.store.WebH, 41);
});

test('automatic colours reset when an observation loses its sunrise or sunset', () => {
    const w = start({ properties: { appid1: 'weather', sw: true } });
    const night = { sunrise: 1797055200, sunset: 1797060000 };
    for (const sys of [null, { sunrise: night.sunrise }, { sunset: night.sunset }]) {
        w.onBackgroundData([{ ...conditions, sys: night }, null, 200, null]);
        w.render();
        assert.equal(w.MyTimeBg, 'COLOR_WHITE');
        assert.equal(w.MyTimeFg, 'COLOR_BLACK');
        w.onBackgroundData([{ ...conditions, sys }, null, 200, null]);
        w.render();
        assert.equal(w.MyTimeBg, 'COLOR_BLACK');
        assert.equal(w.MyTimeFg, 'COLOR_WHITE');
    }
});

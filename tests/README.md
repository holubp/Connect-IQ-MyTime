# Watch face regression checks

Run the host tests from the project root with Node.js. They use built-in
modules and make no network requests.

```sh
node --test tests/*.test.cjs
```

`watch.cjs` adapts a subset of Monkey C syntax to JavaScript and runs the
source functions with simulated Toybox data. It records drawing calls,
background requests and storage updates. JavaScript and Monkey C differ
in numeric precision, integer division, type checking and object lifetimes.
These tests cannot verify SDK compilation, visual fit, memory or battery use.

## Simulator and watch checks

Build a debug program for each of `fenix6s`, `fenix6` and `fenix6xpro` to
cover the 240, 260 and 280 pixel layouts. With the Connect IQ SDK on
`PATH`, the simulator running and `DEVELOPER_KEY` pointing to a local
signing key, run the following for each target.

```sh
device=fenix6
mkdir -p bin
monkeyc -f monkey.jungle -d "$device" -y "$DEVELOPER_KEY" -o "bin/MyTime-$device.prg" -g
monkeydo "bin/MyTime-$device.prg" "$device"
```

1. Start without API keys, a location fix or heart rate. Check that the time
   appears. Cycle through all four low-power modes and wake the watch.
2. With Do Not Disturb enabled and offline updates selected, trigger the
   background service. Repeat with the phone disconnected. Reconnect and
   check that the next scheduled update works with the configured services.
3. Check an empty forecast and a forecast containing zero temperatures.
   Verify that missing days stay blank and the remaining days keep their
   positions. Check the local altitude marked with `*` when online
   elevation is unavailable.
4. On a watch, repeat sleep and wake cycles and let an update run on its
   actual schedule. Record the model, firmware, SDK, memory readings and any
   exceptions separately from host and simulator results. Redact keys and
   location data before sharing diagnostics.

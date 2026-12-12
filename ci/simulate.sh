#!/usr/bin/env bash
# Run under xvfb-run and dbus-run-session with a job timeout.
set -euo pipefail
simulator > "$RUNNER_TEMP/simulator.log" 2>&1 &
pid=$!
cleanup() {
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  tail -50 "$RUNNER_TEMP/simulator.log"
}
trap cleanup EXIT
for attempt in {1..60}; do
  kill -0 "$pid"
  if (: >/dev/tcp/127.0.0.1/1234) 2>/dev/null; then break; fi
  if (( attempt == 60 )); then echo "Simulator did not start" >&2; exit 1; fi
  sleep 0.5
done
for device in fenix6s fenix6 fenix6xpro; do
  log="$RUNNER_TEMP/$device.log"
  echo "Testing $device"
  # The Linux launcher can exit nonzero after a passing test summary.
  status=0
  timeout --kill-after=5s 90s monkeydo "bin/$device.prg" "$device" -t > "$log" 2>&1 || status=$?
  cat "$log"
  if (( status >= 124 )) || grep -q '^FAILED ' "$log" ||
     ! grep -Eq '^PASSED \(passed=([2-9]|[1-9][0-9]+), failed=0, errors=0\)[[:space:]]*$' "$log"; then
    echo "Missing or unsuccessful simulator results for $device (exit $status)" >&2
    exit 1
  fi
done

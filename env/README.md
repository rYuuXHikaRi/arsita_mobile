# Environment files

Copy an `*.example.json` to the same name without `.example` (for example `local-sim.json`). Only `*.example.json`
is tracked; every other `env/*.json` is git-ignored. This repository is public: never commit a real address, PIN or
device id, and never put them in a tracked file.

| File | Target | Notes |
| --- | --- | --- |
| `dev.example.json` | Anything; all values empty | The original template. |
| `local-sim.example.json` | Local Docker simulation of the server | Plain `http` on the loopback address. Run `adb reverse tcp:3000 tcp:3000` first so the phone reaches the laptop. Debug and profile builds only. |
| `dev-server.example.json` | The development server | Must be `https` for a release build. Replace both placeholders in your private copy. |
| `prod.example.json` | Production | Same rule as above. Build it only after the release signing key is in place. |

Run with a file:

    tool/flutterw run --dart-define-from-file=env/local-sim.json

A release build ignores a non-`https` `API_BASE_URL` (the app shows a configuration error instead of connecting) and
the release manifest forbids cleartext traffic, so the local simulation can only be used from a debug or profile build.

`DEVICE_ID` is optional and honored only in non-release builds (empty means the app generates its own).
`TEST_PIN` is read only by `tool/api_smoke.sh`, which needs all three values non-empty.

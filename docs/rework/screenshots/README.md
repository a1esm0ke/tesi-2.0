# QA Screenshots

`visual-qa` saves emulator captures here:
- `baseline/` — current placeholder app before the rework (before/after evidence).
- `iteration-NN/<slug>-<state>-<theme>.png` — one folder per QA round, e.g. `iteration-03/main-menu-default-light.png`, `...-dark.png`, `...-font130.png`.
- `final/` — accepted ship captures (light + dark + font scale for every main route).

Capture on Windows: `adb shell screencap -p /sdcard/qa.png` then `adb pull /sdcard/qa.png <path>`.

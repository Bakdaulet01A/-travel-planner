# Manual checks

**State 2026-12-11:** sections 1–5 done by the user on the Pixel 7 emulator
(screenshots in `docs/screenshots/`: `r12_navigation_check.png`, `r26_double_tap.png`,
`r31_camera_blocked.png`, `r32_persistence.png`, `fake_mode_offline.png`).
Section 6 (real Android phone) and section 7 (team) are still open.

Each check gives a proof file. Put screenshots in `docs/manual/`, then update
`docs/requirements.md` and the README checklist with what you actually saw.
Commands run in PowerShell from `C:\Users\huawei\hello\lab2`.

## 1. R12 — pop during a load, console stays clean

1. `flutter run --dart-define-from-file=env/dev.json` (debug, emulator).
2. In Explore tap a country and press Back **at once**, while the detail is loading.
   Repeat 5 times; also type in search and switch tabs mid-load.
3. Look at the `flutter run` console: there must be no red error and no
   `was used after being disposed` / `setState() called after dispose()`.
4. Proof: screenshot of the console → `docs/manual/r12_console.png`.

## 2. R26 — double tap sends one request (DevTools)

1. Same debug run; press `v` in the console (or open the DevTools link) → **Network** tab, clear it.
2. Open a country → Add to my trips → fill the form → double-tap **Save** fast.
3. Network must show **one** `POST …/trips` (201). The button shows a spinner while it runs.
4. Proof: `docs/manual/r26_devtools_network.png`. Delete the test trip afterwards.

## 3. R31 — camera permission, every path

On the emulator (camera is emulated): Profile → tap the photo.

1. **Deny** in the system dialog → the app shows its message, no crash.
2. Tap again → **Don't allow** again (Android then treats it as permanently denied) →
   the app's own dialog → **Open settings** opens the app's settings page.
3. In settings allow Camera, go back, tap the photo → camera opens → take a photo.
4. Tap again → press Back in the camera (Cancel) → nothing changes, no crash.
5. Proof: `docs/manual/r31_denied.png`, `r31_settings_dialog.png`, `r31_photo.png`.
   To start over: `adb shell pm revoke kz.bakdaulet.travelplanner android.permission.CAMERA`.

## 4. R32 — photo and settings survive kill-and-reopen

1. With a photo set, turn on dark mode and pick a default region.
2. `adb shell am force-stop kz.bakdaulet.travelplanner`, then open the app again.
3. Photo, dark mode and region must still be there.
4. Proof: `docs/manual/r32_after_restart.png`.

## 5. Checklist box 5 — fakes with Wi-Fi off

1. `adb shell svc wifi disable` and `adb shell svc data disable`.
2. `flutter run --dart-define=USE_FAKES=true --dart-define=ENV=fake`; sign in with password `demo123`.
3. Explore, open a country, create, edit and delete a trip — no network error anywhere.
4. Proof: `docs/manual/fakes_offline.png`. Turn the network back on:
   `adb shell svc wifi enable` and `adb shell svc data enable`.

## 6. R43 / checklist box 13 — real Android phone over mobile data

Needs an Android phone (borrow one; an iPhone cannot install an APK).

1. Download `app-arm64-v8a-release.apk` from Release v1.0.1 on the phone
   (or send it to yourself in Telegram).
2. Allow "Install unknown apps" for that app, install it.
3. Turn **Wi-Fi off**, keep mobile data on.
4. Sign in (DummyJSON test user), open the catalogue, create a trip, open About:
   it must show `1.0.1 (2)`, `release`, `prod`, the MockAPI host.
5. Proof: a photo or screenshot of About on the phone → `docs/manual/r43_phone_about.png`
   (status bar visible, showing mobile data). Delete the test trip.

## 7. Team part (R1, R2, R3, R45)

Not technical, needs the second person: owners and reviewers in `TEAM.md`,
pull requests reviewed by the partner, `git shortlog -sn` with both names
(each at least 35 %), the team table and 8–12 Decisions sentences with names in README.

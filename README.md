# Travel Planner

Lab 2 (Mobile Development): a production-ready REST API client in Flutter.
Explore countries from **countries.dev**, open one, and plan a trip that is
stored on your own **MockAPI** backend (full CRUD). Sign-in goes through **DummyJSON**.

_Screenshots: to be added (`docs/screenshots/`)._

## Run

```powershell
flutter pub get
# Offline, no network needed (the defence mode); password: demo123
flutter run --dart-define=USE_FAKES=true --dart-define=ENV=fake
# Real APIs: countries.dev + MockAPI + DummyJSON (sign in with a test user from dummyjson.com/users)
flutter run --dart-define-from-file=env/dev.json
flutter test
bash tool/check_layers.sh
```

Release: see [docs/release.md](docs/release.md). Postman checks: [docs/postman.md](docs/postman.md) — 13 requests, screenshots in `docs/postman/`.

## Architecture in five lines

1. `lib/core/api/ApiClient` is the only HTTP code: `Uri.https`, 10 s timeout, status → sealed `ApiException`, Bearer token from `SecureStore`.
2. Each resource has an `abstract interface` repository with an `Http…` and a `Fake…` implementation (`features/<name>/`).
3. One `ChangeNotifier` per feature (`CountriesModel`, `TripsModel`, `AuthModel`, `SettingsModel`) holds loading / error / data, no `BuildContext`.
4. Screens `watch` in build, `read` in callbacks, and show four states with the shared views in `core/widgets/`.
5. `main.dart` is the composition root: it picks real or fake repositories by `USE_FAKES` and reads prefs and the token before `runApp`.

## Quality

- Tests: **41**, all green offline (`flutter test`, about 3 s of test time on the dev laptop).
- `flutter analyze` (2026-12-11): `No issues found! (ran in 3.4s)`
- `dart format .` (2026-12-11): `Formatted 74 files (0 changed) in 0.33 seconds.`

## Team

See [TEAM.md](TEAM.md). _To be filled in by the team._

## Decisions

_To be written by the team: 8–12 sentences, each with the owner's name (R45)._

## Pre-release checklist (14 boxes, R44)

State for v1.0.0 (2026-12-11): 9 of 14 ticked. Open: 5 (fakes with Wi-Fi off not re-checked), 6 (version bump comes with v1.0.1), 9 (symbols folder not found), 13 (no Android phone yet), 14 (no GitHub remote yet).

- [x] 1. `flutter analyze` shows 0 issues — proof: output above (2026-12-11)
- [x] 2. `dart format .` makes no changes — proof: output above (2026-12-11)
- [x] 3. All tests green offline — proof: 41 tests passed (2026-12-11)
- [x] 4. `tool/check_layers.sh` prints nothing (2026-12-11)
- [ ] 5. App runs with `USE_FAKES=true` with Wi-Fi off
- [ ] 6. applicationId `kz.bakdaulet.travelplanner`, version bumped (`1.0.1+2` or later)
- [x] 7. Own keystore; `key.properties` and `*.jks` not in git history — proof: `git log --all -- "*.jks"` prints nothing (2026-12-11)
- [x] 8. Release signed with it — proof: `docs/printcert.txt` (`CN=Bakdaulet Absatarov`)
- [ ] 9. Built with `--release --split-per-abi --obfuscate --split-debug-info`; symbols archived
- [x] 10. About shows version, release mode, `prod`, the host — proof: `docs/screenshot_about_release.png`
- [x] 11. Own icon, Android 12 splash, app name "Travel Planner" — proof: `assets/`, `AndroidManifest.xml`
- [x] 12. Only INTERNET and CAMERA permissions; iOS camera usage string — proof: `AndroidManifest.xml`, `Info.plist`
- [ ] 13. APK installed from the file on a real phone over mobile data
- [ ] 14. GitHub Releases v1.0.0 and v1.0.1 with the arm64 APK; CHANGELOG matches

## APIs

| Role | API | Notes |
|---|---|---|
| Catalogue (read-only) | `https://countries.dev` — `/countries`, `/name/{q}`, `/region/{r}`, `/alpha/{code}` | no key; REST Countries v3.1 was shut down (it now answers "version deprecated" and v5 needs an API key), so the catalogue moved here on 2026-12-10 |
| Collection (CRUD) | MockAPI `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/trips` | see [docs/mockapi.md](docs/mockapi.md) |
| Login | DummyJSON `POST https://dummyjson.com/auth/login` | public test users only |

Only the MockAPI client sends `Authorization: Bearer` (R9); the catalogue and login clients never send the token.

Requirement status R1–R45: [docs/requirements.md](docs/requirements.md).

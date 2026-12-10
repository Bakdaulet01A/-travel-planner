# Travel Planner — a Flutter REST client

Explore countries, open one, and plan a trip: a Flutter app for travellers that reads the
**countries.dev** catalogue, stores trips on a **MockAPI** backend with full CRUD, and signs in
through **DummyJSON**.

| Explore | Offline | Country detail | Profile | About (release build) |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/catalogue.png" width="160" alt="Explore: countries from countries.dev"> | <img src="docs/screenshots/offline_catalogue.png" width="160" alt="Offline: banner and the saved catalogue"> | <img src="docs/screenshots/country_detail.png" width="160" alt="Country detail with nested currency and language"> | <img src="docs/screenshots/r32_persistence.png" width="160" alt="Profile: dark mode, default region, profile photo"> | <img src="docs/screenshot_about_release.png" width="160" alt="About screen: version, release mode, prod environment, hosts"> |

Screenshots from the Android emulator, 2026-12-11. Offline: with the network off, the catalogue shows the list saved earlier under a banner with the save time.

## Try it on your phone

**[Download the APK (v1.0.1, arm64)](https://github.com/Bakdaulet01A/-travel-planner/releases/download/v1.0.1/app-arm64-v8a-release.apk)** —
a signed release build for arm64-v8a, the CPU of modern Android phones. All versions: [Releases](https://github.com/Bakdaulet01A/-travel-planner/releases) · changes: [CHANGELOG.md](CHANGELOG.md).

## Run it

```powershell
flutter pub get
# Offline, no network needed (demo mode); password: demo123
flutter run --dart-define=USE_FAKES=true --dart-define=ENV=fake
# Real APIs: countries.dev + MockAPI + DummyJSON (sign in with a test user from dummyjson.com/users)
flutter run --dart-define-from-file=env/dev.json
flutter test
bash tool/check_layers.sh
```

## Features

- **Explore** — countries from countries.dev: search through the API, region filter, list/grid layout, detail screen, offline cache with a banner.
- **My trips** — create, edit and delete trips stored on MockAPI.
- **Sign in** — DummyJSON login; the token is kept in secure storage.
- **Profile** — dark mode, default region, profile photo, About screen with version, build mode and hosts.

## Architecture in five lines

1. `lib/core/api/ApiClient` is the only HTTP code: `Uri.https`, 10 s timeout, status → sealed `ApiException`, Bearer token from `SecureStore`.
2. Each resource has an `abstract interface` repository with an `Http…` and a `Fake…` implementation (`features/<name>/`).
3. One `ChangeNotifier` per feature (`CountriesModel`, `TripsModel`, `AuthModel`, `SettingsModel`) holds loading / error / data, no `BuildContext`.
4. Screens `watch` in build, `read` in callbacks, and show four states with the shared views in `core/widgets/`.
5. `main.dart` is the composition root: it picks real or fake repositories by `USE_FAKES` and reads prefs and the token before `runApp`.

## Quality

- Tests: **48**, all green offline (`flutter test`: `00:02 +48: All tests passed!`, 2026-12-11).
- `flutter analyze` (2026-12-11): `No issues found! (ran in 3.0s)`
- `dart format .` (2026-12-11): `Formatted 77 files (0 changed) in 0.53 seconds.`

## APIs

| Role | API | Notes |
|---|---|---|
| Catalogue (read-only) | `https://countries.dev` — `/countries`, `/name/{q}`, `/region/{r}`, `/alpha/{code}` | no key; REST Countries v3.1 was shut down (it now answers "version deprecated" and v5 needs an API key), so the catalogue moved here on 2026-12-10 |
| Collection (CRUD) | MockAPI `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/trips` | see [docs/mockapi.md](docs/mockapi.md) |
| Login | DummyJSON `POST https://dummyjson.com/auth/login` | public test users only |

Only the MockAPI client sends `Authorization: Bearer` (R9); the catalogue and login clients never send the token.

## Documentation

| Document | What is in it |
|---|---|
| [docs/requirements.md](docs/requirements.md) | Status of requirements R1–R45 |
| [docs/release.md](docs/release.md) | Signing, build commands, release archive |
| [docs/postman.md](docs/postman.md) | 13 Postman requests, screenshots in `docs/postman/` |
| [docs/manual-checks.md](docs/manual-checks.md) | Manual checks R12, R26, R31, R32 and fake mode (done by the user on 2026-12-11; real phone still open) |
| [docs/trace.md](docs/trace.md) | A planted crash and its annotated stack trace |
| [docs/mockapi.md](docs/mockapi.md) | MockAPI resource and fields |
| [docs/packages.md](docs/packages.md) | Packages used, with data from pub.dev (R33) |

Releases: v1.0.0 and v1.0.1 both contain the arm64 APK; v1.0.1 also has `symbols-1.0.1.zip`. SHA-256 of the assets match the local builds.

## Pre-release checklist (14 boxes, R44)

State after both releases and the manual checks (2026-12-11): 13 of 14 ticked. Open: 13 (no Android phone yet — the user has only an iPhone). Note: symbols of v1.0.0 were not kept; v1.0.1 symbols are attached to its Release.

- [x] 1. `flutter analyze` shows 0 issues — proof: output above (2026-12-11)
- [x] 2. `dart format .` makes no changes — proof: output above (2026-12-11)
- [x] 3. All tests green offline — proof: 48 tests passed (2026-12-11)
- [x] 4. `tool/check_layers.sh` prints nothing (2026-12-11)
- [x] 5. App runs with `USE_FAKES=true` with Wi-Fi off — proof: `docs/screenshots/fake_mode_offline.png` (user, emulator in airplane mode: catalogue and CRUD)
- [x] 6. applicationId `kz.bakdaulet.travelplanner`, version bumped (`1.0.1+2` or later) — proof: `pubspec.yaml`; `aapt dump badging`: `versionName='1.0.1'`
- [x] 7. Own keystore; `key.properties` and `*.jks` not in git history — proof: `git log --all -- "*.jks"` prints nothing (2026-12-11)
- [x] 8. Release signed with it — proof: `docs/printcert.txt` (`CN=Bakdaulet Absatarov`)
- [x] 9. Built with `--release --split-per-abi --obfuscate --split-debug-info`; symbols archived — proof: `symbols-1.0.1.zip` kept outside git (`release_archive/v1.0.1/`, to attach to the GitHub Release). v1.0.0 symbols were not kept
- [x] 10. About shows version, release mode, `prod`, the host — proof: `docs/screenshot_about_release.png`
- [x] 11. Own icon, Android 12 splash, app name "Travel Planner" — proof: `assets/`, `AndroidManifest.xml`
- [x] 12. Only INTERNET and CAMERA permissions; iOS camera usage string — proof: `AndroidManifest.xml`, `Info.plist`
- [ ] 13. APK installed from the file on a real phone over mobile data
- [x] 14. GitHub Releases v1.0.0 and v1.0.1 with the arm64 APK; CHANGELOG matches — proof: the Releases page; asset SHA-256 equal to `release_archive/` (checked through the GitHub API)

## Team

See [TEAM.md](TEAM.md). _To be filled in by the team._

## Decisions

_To be written by the team: 8–12 sentences, each with the owner's name (R45)._

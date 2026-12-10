# Requirements R1–R45: status

Catalogue API: countries.dev (REST Countries v3.1 was shut down; see README).

Postman evidence (sections 1–2 of the brief): **done** — 13 screenshots in `docs/postman/`, mapped in `docs/postman.md`: countries.dev list, search, region, detail and 404; DummyJSON 200 and 400; MockAPI GET list, POST 201, GET by id, PUT, DELETE and the 500 for a missing id. Tokens are hidden.

Legend: **Done** — in code and checked (tests, analyzer or emulator run);
**Partial** — some parts missing; **Not met** — needs the team.

Final audit (2026-12-11, after the user's manual checks): **Done 39** · **Partial 3** (R43 — no real Android phone, v1.0.0 symbols missing; R44 — checklist box 13; R45 — team table and Decisions) · **Not met 3** (R1, R2, R3 — team work).

Manual checks by the user on the Pixel 7 emulator: R12, R26, R31, R32 and fake mode offline — screenshots in `docs/screenshots/`.

| R | Status | Where / what is left |
|---|---|---|
| R1 | Not met | `TEAM.md` has the four sections, the backend and the repository, but owners, reviewers and decisions are `_TBD_` — the team has not been given yet |
| R2 | Not met | GitHub shows 0 pull requests; all 5 commits went to `main` directly |
| R3 | Not met | `git shortlog -sn`: one author (`Bakdaulet01A`, 5 commits). Commit messages name the change (no fix / wip / final) |
| R4 | Done | `CHANGELOG.md`: `[1.0.0]` and `[1.0.1]`, matching the two GitHub Releases |
| R5 | Done | `lib/core/api/api_client.dart`; tests in `test/core/api/` |
| R6 | Done | `api_exception.dart` (6 subclasses); exhaustive switch in `core/widgets/error_view.dart` |
| R7 | Done | `*_repository.dart`, `http_*`, `fake_*` per resource; fakes have `failWith` and `delay` |
| R8 | Done | `http_trip_repository.dart` (POST 201, PUT 200, DELETE 200/204); checked against MockAPI from curl and the app on 2026-12-10 and in Postman (`docs/postman/02–05, 13`) on 2026-12-11; host in `TEAM.md` and `env/*.json` — confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R9 | Done | Only the trips `ApiClient` gets `SecureStore`; `AuthUser` has no token field |
| R10 | Done | `package:http` only in `lib/core/api/api_client.dart` (repositories use `ApiClient`); `tool/check_layers.sh` committed, prints nothing |
| R11 | Done | `ApiClient._log`, `kDebugMode` only, no headers logged |
| R12 | Done | Generation counter in `CountriesModel`; `CountryDetailModel` drops late answers after dispose (test, red when the guard is removed). Manual (2026-12-11, user, Pixel 7 emulator): opened a country and went back at once 5 times — no dispose error in the console (`docs/screenshots/r12_navigation_check.png`, only system `EGL` / `OnBackInvokedCallback` lines) |
| R13 | Done | Immutable models, `copyWith`, round-trip tests; nested `Currency.fromJson`, `flags`, `maps`, `languages` from countries.dev |
| R14 | Done | `json_read.dart`: `num` → `toInt`/`toDouble`, nullable `T?`, no `!` |
| R15 | Done | Repositories wrap `FormatException` → `BadResponseException('trips: field "budget" …')`; tested |
| R16 | Done | `Trip.durationDays`, `Trip.daysUntilStart`, `Country.populationLabel` |
| R17 | Done | One `ChangeNotifier` per feature, repository through the constructor |
| R18 | Done | `select` in `TripsBadge` (with a comment), `ProfilePhoto`, `TravelApp` |
| R19 | Done | `main.dart` only; `USE_FAKES=true` and real-API runs both checked on the emulator |
| R20 | Done | `SettingsModel(prefs)`, prefs loaded before `runApp` |
| R21 | Done | `LoadingView`, `ErrorView`, `EmptyView`, `OfflineBanner` in `core/widgets/`; widget tests |
| R22 | Done | countries.dev `/name/{q}`, `/region/{r}`, `/countries?fields=…`; 400 ms debounce and submit; `RefreshIndicator`. Search checked on the emulator; confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R23 | Done | Create / edit / delete; `ConfirmDialog` (`showDialog<bool>`); list updated from the server's answer — confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R24 | Done | `trip_form_screen.dart` |
| R25 | Done | `PopScope`, Save pops with the trip, callers check `null` and `mounted` |
| R26 | Done | `BusyButton` disables and shows a spinner; test `a double tap on Save sends one request`. Manual (2026-12-11, user): double tap on Save — DevTools Network shows exactly one `POST …/trips` with 201 (`docs/screenshots/r26_double_tap.png`) |
| R27 | Done | Grid from 600 px (`CountryList`); Google Maps (when the API has it) and Wikipedia opened on the emulator. countries.dev has no e-mail or phone, so no `mailto:` / `tel:` |
| R28 | Done | `Routes` constants, no `leading:`; first route from the stored token (a stacked-route bug was found on the emulator and fixed) |
| R29 | Done | Token from DummyJSON in `flutter_secure_storage`; app opened signed in after a restart (emulator, real APIs) — confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R30 | Done | `CountryCache` in documents directory; `fromCache` flag; tested, and checked on the emulator with Wi-Fi and data off (banner with save time) — confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R31 | Done | `ProfilePhoto`: request at tap, every `PermissionStatus`, own dialog → `openAppSettings()`, Cancel → null; CAMERA in manifest, `NSCameraUsageDescription`. Manual (2026-12-11, user, emulator): request, deny, permanent denial, settings, photo, cancel — screenshot of the app's own dialog `docs/screenshots/r31_camera_blocked.png`. iOS build not done (needs macOS) |
| R32 | Done | Photo in the documents directory, path and settings in prefs; nothing user-visible in the temporary directory. Manual (2026-12-11, user): photo, dark mode and region `Asia` kept after a restart (`docs/screenshots/r32_persistence.png`) |
| R33 | Done | `docs/packages.md`; `pubspec.lock` committed |
| R34 | Done | `lib/core`, `lib/features/<name>`, `test/` mirrors `lib/`; builds ≤ 60 lines; no `utils.dart`. Two classes per file only for a `StatefulWidget` with its `State`, and the sealed `ApiException` family (subclasses of a sealed class must share its library) |
| R35 | Done | 48 tests, offline, `00:02 +48: All tests passed!` |
| R36 | Done | Rules with red-if-broken tests: double save, failed delete keeps the item, offline cache, stale search, late detail answer, budget above 0, end date not before start (`trip_rules_test.dart`; checked red by breaking `budget <= 0`) |
| R37 | Done | `flutter analyze`: `No issues found!`; `dart format .`: `Formatted 74 files (0 changed)`; both pasted in the README (2026-12-11) |
| R38 | Done | No `print()` in `lib/`; `log()` in debug only; `docs/trace.md` — real trace of a planted `as double` crash: message, first own frame `trip.dart 26:28`, path |
| R39 | Done | `kz.bakdaulet.travelplanner`; `flutter.*` values; `version: 1.0.1+2` (APK: `versionName='1.0.1'`, versionCode 2002 for arm64) |
| R40 | Done | Own keystore (`CN=Bakdaulet Absatarov`); `android/key.properties` and `*.jks` gitignored, never in history (full-history scan 2026-12-11); release signed with it — `docs/printcert.txt` (apksigner output: `keytool -printcert -jarfile` cannot read v2-only APKs); SHA-256 matches the built arm64 APK |
| R41 | Done | `lib/core/env.dart`, `env/dev.json`, `env/prod.json` (MockAPI host set), About screen; no host switch |
| R42 | Done | Own adaptive icon and Android 12 splash, name "Travel Planner", INTERNET + CAMERA, iOS camera string. iOS not built (Windows) |
| R43 | Partial | v1.0.1 built with `--release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.1`, `env/prod.json`; `symbols-1.0.1.zip` attached to Release v1.0.1 (Build IDs match the APKs). **Not done:** install from the file on a real Android phone over mobile data (the user has only an iPhone). **Symbols of v1.0.0 are missing:** they were not kept when v1.0.0 was built, so crashes from the v1.0.0 APK cannot be symbolicated |
| R44 | Partial | Releases v1.0.0 and v1.0.1 published with the arm64 APK (asset SHA-256 equal to the local builds); checklist 13/14 — box 13 (real phone) open |
| R45 | Partial | Done: what it is, two screenshots, run lines with `USE_FAKES`, architecture in five lines, test count. **Missing:** team table and the Decisions section with owner names |

# Requirements R1–R45: status

Catalogue API: countries.dev (REST Countries v3.1 was shut down; see README).

Postman evidence (sections 1–2 of the brief): **done** — 13 screenshots in `docs/postman/`, mapped in `docs/postman.md`: countries.dev list, search, region, detail and 404; DummyJSON 200 and 400; MockAPI GET list, POST 201, GET by id, PUT, DELETE and the 500 for a missing id. Tokens are hidden.

Legend: **Done** — in code and checked (tests, analyzer or emulator run);
**Code** — implemented, not yet checked by hand; **Partial**; **Pending** — needs the team or an action outside the code.

Summary (2026-12-11, v1.0.1): Done 35 · Code 4 (R12, R26, R31, R32) · Partial 3 (R43, R44, R45) · Pending 3 (R1, R2, R3).

| R | Status | Where / what is left |
|---|---|---|
| R1 | Pending | `TEAM.md` is a template; names, owners and decisions are not filled in yet |
| R2 | Pending | Pull requests on GitHub with reviews by the partner |
| R3 | Pending | `git shortlog -sn` with both names, at least 35 % each |
| R4 | Done | `CHANGELOG.md`: `[1.0.0]` and `[1.0.1]`; GitHub Release v1.0.0 published, v1.0.1 still to publish (R44) |
| R5 | Done | `lib/core/api/api_client.dart`; tests in `test/core/api/` |
| R6 | Done | `api_exception.dart` (6 subclasses); exhaustive switch in `core/widgets/error_view.dart` |
| R7 | Done | `*_repository.dart`, `http_*`, `fake_*` per resource; fakes have `failWith` and `delay` |
| R8 | Done | `http_trip_repository.dart` (POST 201, PUT 200, DELETE 200/204); checked against MockAPI from curl and the app on 2026-12-10 and in Postman (`docs/postman/02–05, 13`) on 2026-12-11; host in `TEAM.md` and `env/*.json` Confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R9 | Done | Only the trips `ApiClient` gets `SecureStore`; `AuthUser` has no token field |
| R10 | Done | `tool/check_layers.sh` prints nothing |
| R11 | Done | `ApiClient._log`, `kDebugMode` only, no headers logged |
| R12 | Code | Generation counter in `CountriesModel`; `CountryDetailModel` drops late answers after dispose — test `leaving the screen mid-load drops the late answer` (red when the guard is removed: "used after being disposed"). The console check while popping mid-load on a device is still to do by hand |
| R13 | Done | Immutable models, `copyWith`, round-trip tests; nested `Currency.fromJson`, `flags`, `maps`, `languages` from countries.dev |
| R14 | Done | `json_read.dart`: `num` → `toInt`/`toDouble`, nullable `T?`, no `!` |
| R15 | Done | Repositories wrap `FormatException` → `BadResponseException('trips: field "budget" …')`; tested |
| R16 | Done | `Trip.durationDays`, `Trip.daysUntilStart`, `Country.populationLabel` |
| R17 | Done | One `ChangeNotifier` per feature, repository through the constructor |
| R18 | Done | `select` in `TripsBadge` (with a comment), `ProfilePhoto`, `TravelApp` |
| R19 | Done | `main.dart` only; `USE_FAKES=true` and real-API runs both checked on the emulator |
| R20 | Done | `SettingsModel(prefs)`, prefs loaded before `runApp` |
| R21 | Done | `LoadingView`, `ErrorView`, `EmptyView`, `OfflineBanner` in `core/widgets/`; widget tests |
| R22 | Done | countries.dev `/name/{q}`, `/region/{r}`, `/countries?fields=…`; 400 ms debounce and submit; `RefreshIndicator`. Search checked on the emulator Confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R23 | Done | Create / edit / delete; `ConfirmDialog` (`showDialog<bool>`); list updated from the server's answer Confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R24 | Done | `trip_form_screen.dart` |
| R25 | Done | `PopScope`, Save pops with the trip, callers check `null` and `mounted` |
| R26 | Code | `BusyButton` and a model guard (test "double tap sends one request"); DevTools proof is to be recorded |
| R27 | Done | Grid from 600 px (`CountryList`); Google Maps (when the API has it) and Wikipedia opened on the emulator. countries.dev has no e-mail or phone, so no `mailto:` / `tel:` |
| R28 | Done | `Routes` constants, no `leading:`; first route from the stored token (a stacked-route bug was found on the emulator and fixed) |
| R29 | Done | Token from DummyJSON in `flutter_secure_storage`; app opened signed in after a restart (emulator, real APIs) Confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R30 | Done | `CountryCache` in documents directory; `fromCache` flag; tested, and checked on the emulator with Wi-Fi and data off (banner with save time) Confirmed by the user on the emulator with real APIs on 2026-12-11. |
| R31 | Code | `ProfilePhoto`: every `PermissionStatus`, settings dialog; not yet tried on a device. iOS: `Podfile` needs `PERMISSION_CAMERA=1` (Podfile appears on the first iOS build, needs macOS) |
| R32 | Code | Photo copied to documents directory, path in prefs; kill-and-reopen with a photo not yet checked |
| R33 | Done | `docs/packages.md`; `pubspec.lock` committed |
| R34 | Done | `lib/core`, `lib/features/<name>`; builds ≤ 60 lines; sealed `ApiException` subclasses share one file by language rule |
| R35 | Done | 41 tests, offline, about 3 s of test time |
| R36 | Done | Rules with red-if-broken tests: double save, failed delete keeps the item, offline cache, stale search, late detail answer, budget above 0, end date not before start (`trip_rules_test.dart`; checked red by breaking `budget <= 0`) |
| R37 | Done | `flutter analyze`: `No issues found!`; `dart format .`: `Formatted 74 files (0 changed)`; both pasted in the README (2026-12-11) |
| R38 | Done | No `print()` in `lib/`; `log()` in debug only; `docs/trace.md` — real trace of a planted `as double` crash: message, first own frame `trip.dart 26:28`, path |
| R39 | Done | `kz.bakdaulet.travelplanner`; `flutter.*` values; `version: 1.0.1+2` (APK: `versionName='1.0.1'`, versionCode 2002 for arm64) |
| R40 | Done | Own keystore (`CN=Bakdaulet Absatarov`); `android/key.properties` and `*.jks` gitignored, never in history (full-history scan 2026-12-11); release signed with it — `docs/printcert.txt` (apksigner output: `keytool -printcert -jarfile` cannot read v2-only APKs); SHA-256 matches the built arm64 APK |
| R41 | Done | `lib/core/env.dart`, `env/dev.json`, `env/prod.json` (MockAPI host set), About screen; no host switch |
| R42 | Done | Own adaptive icon and Android 12 splash, name "Travel Planner", INTERNET + CAMERA, iOS camera string. iOS not built (Windows) |
| R43 | Partial | v1.0.1 built with `--release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.1` and `env/prod.json`; symbols zipped (outside git); signature `docs/printcert_v1.0.1.txt` (same certificate as v1.0.0). v1.0.0 symbols were not kept. **Missing:** install from the file on a real Android phone over mobile data |
| R44 | Partial | GitHub Release v1.0.0 with the arm64 APK is published (by the user); v1.0.1 is built but not yet published; checklist 11/14 ticked |
| R45 | Partial | README skeleton; screenshots, team table and Decisions to be written |

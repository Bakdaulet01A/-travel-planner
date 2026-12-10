# Requirements R1–R45: status

Legend: **Done** — in code and checked (tests, analyzer or emulator run);
**Code** — implemented, not yet checked by hand; **Partial**; **Pending** — needs the team or an action outside the code.

| R | Status | Where / what is left |
|---|---|---|
| R1 | Pending | `TEAM.md` is a template; names, owners and decisions are not filled in yet |
| R2 | Pending | Pull requests on GitHub with reviews by the partner |
| R3 | Pending | `git shortlog -sn` with both names, at least 35 % each |
| R4 | Partial | `CHANGELOG.md` has only `[Unreleased]`; two released entries come with v1.0.0 / v1.0.1 |
| R5 | Done | `lib/core/api/api_client.dart`; tests in `test/core/api/` |
| R6 | Done | `api_exception.dart` (6 subclasses); exhaustive switch in `core/widgets/error_view.dart` |
| R7 | Done | `*_repository.dart`, `http_*`, `fake_*` per resource; fakes have `failWith` and `delay` |
| R8 | Code | `http_trip_repository.dart` (POST 201, PUT, DELETE 200/204); the MockAPI URL is not set yet |
| R9 | Done | Only the trips `ApiClient` gets `SecureStore`; `AuthUser` has no token field |
| R10 | Done | `tool/check_layers.sh` prints nothing |
| R11 | Done | `ApiClient._log`, `kDebugMode` only, no headers logged |
| R12 | Code | Generation counter in `CountriesModel`; `CountryDetailModel` ignores late answers after dispose. Console check while popping mid-load is still to do by hand |
| R13 | Done | Immutable models, `copyWith`, round-trip tests; nested `CountryName`, `Currency` |
| R14 | Done | `json_read.dart`: `num` → `toInt`/`toDouble`, nullable `T?`, no `!` |
| R15 | Done | Repositories wrap `FormatException` → `BadResponseException('trips: field "budget" …')`; tested |
| R16 | Done | `Trip.durationDays`, `Trip.daysUntilStart`, `Country.populationLabel` |
| R17 | Done | One `ChangeNotifier` per feature, repository through the constructor |
| R18 | Done | `select` in `TripsBadge` (with a comment), `ProfilePhoto`, `TravelApp` |
| R19 | Done | `main.dart` only; `USE_FAKES=true` run checked on the emulator |
| R20 | Done | `SettingsModel(prefs)`, prefs loaded before `runApp` |
| R21 | Done | `LoadingView`, `ErrorView`, `EmptyView`, `OfflineBanner` in `core/widgets/`; widget tests |
| R22 | Done | `/v3.1/name/{q}`, `/v3.1/region/{r}`; 400 ms debounce and submit; `RefreshIndicator` |
| R23 | Done | Create / edit / delete; `ConfirmDialog` (`showDialog<bool>`); list updated from the server's answer |
| R24 | Done | `trip_form_screen.dart` |
| R25 | Done | `PopScope`, Save pops with the trip, callers check `null` and `mounted` |
| R26 | Code | `BusyButton` and a model guard (test "double tap sends one request"); DevTools proof is to be recorded |
| R27 | Done | Grid from 600 px (`CountryList`); Maps and Wikipedia links opened on the emulator. REST Countries has no e-mail or phone, so no `mailto:` / `tel:` |
| R28 | Done | `Routes` constants, no `leading:`; first route from the stored token (a stacked-route bug was found on the emulator and fixed) |
| R29 | Done | Token in `flutter_secure_storage`; app opened signed in after a restart (emulator, fake mode) |
| R30 | Done | `CountryCache` in documents directory; `fromCache` flag; tested |
| R31 | Code | `ProfilePhoto`: every `PermissionStatus`, settings dialog; not yet tried on a device. iOS: `Podfile` needs `PERMISSION_CAMERA=1` (Podfile appears on the first iOS build, needs macOS) |
| R32 | Code | Photo copied to documents directory, path in prefs; kill-and-reopen with a photo not yet checked |
| R33 | Done | `docs/packages.md`; `pubspec.lock` committed with the repo |
| R34 | Done | `lib/core`, `lib/features/<name>`; builds ≤ 60 lines; sealed `ApiException` subclasses share one file by language rule |
| R35 | Done | 41 tests, offline, about 3 s of test time |
| R36 | Partial | Rules covered: double save, delete after server, cache offline, dates, stale search. Add a test for any other rule you plan to name at the defence |
| R37 | Partial | Local: `No issues found!`, format 0 changed; outputs still to be pasted into the README by the team |
| R38 | Partial | No `print()`; `docs/trace.md` (annotated planted crash) is still to do |
| R39 | Partial | `kz.bakdaulet.travelplanner`, `flutter.*` values; version is `1.0.0+1`, bump at the second release |
| R40 | Pending | Keystore and `key.properties` by you (`docs/release.md`); gradle is ready |
| R41 | Done | `lib/core/env.dart`, `env/dev.json`, `env/prod.json` (host placeholder), About screen; no host switch |
| R42 | Done | Own adaptive icon and Android 12 splash, name "Travel Planner", INTERNET + CAMERA, iOS camera string. iOS not built (Windows) |
| R43 | Pending | Release build, symbols, install on a phone over mobile data |
| R44 | Pending | Two GitHub Releases; checklist in README |
| R45 | Partial | README skeleton; screenshots, team table and Decisions to be written |

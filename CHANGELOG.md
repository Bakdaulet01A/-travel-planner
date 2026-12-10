# Changelog

All notable changes. Each released version matches a GitHub Release (R4, R44).

## [Unreleased]

_Nothing yet._

## [1.0.1] - 2026-12-11

Second signed release (`1.0.1+2`, `env/prod.json`, same upload key).

### Changed
- Trip form rules (budget above 0, end date not before start) moved to
  `TripRules`, so each rule has a test; the form looks and behaves the same.

### Added
- Tests for the form rules and for leaving the country screen mid-load (48 tests).
- `docs/trace.md`: a planted crash with its real stack trace, annotated.
- Obfuscation symbols archived for this version (`symbols-1.0.1.zip`).

## [1.0.0] - 2026-12-11

First signed release (`1.0.0+1`, `env/prod.json`).

### Added
- Catalogue of countries from countries.dev (REST Countries v3.1 was shut down): search through the API, region
  filter, offline cache with a banner, list/grid layout, detail screen.
- "My trips" collection with full CRUD against MockAPI.
- Login through DummyJSON, token in secure storage.
- Settings: dark mode, default region, profile photo; About screen.
- Fake repositories for `USE_FAKES=true`.
- Postman evidence for all three APIs (`docs/postman/`).
- Release signed with the team's own upload key (`docs/printcert.txt`).

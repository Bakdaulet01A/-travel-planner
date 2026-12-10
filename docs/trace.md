# Planted crash and its stack trace (R38)

Recorded on 2026-12-11. The crash was planted on purpose, the test was run,
and the line was put back (`git checkout`); it is not in any commit.

## The planted defect

`lib/features/trips/trip.dart`, line 26, in `Trip.fromJson`:

```dart
// correct:
budget: json.read<num>('budget').toDouble(),
// planted:
budget: json['budget'] as double, // PLANTED
```

MockAPI returns `"budget": 2500` — a JSON integer, which Dart decodes as `int`.

## The output (real, unedited)

Command: `flutter test test/features/trips/trip_test.dart --plain-name "an int budget"`

```
00:00 +0 -1: fromJson reads every field; an int budget becomes double [E]
  type 'int' is not a subtype of type 'double' in type cast
  package:travel_planner/features/trips/trip.dart 26:28  new Trip.fromJson
  test\features\trips\trip_test.dart 9:23                main.<fn>
```

## Reading it

| Part | Value | Meaning |
|---|---|---|
| Message | `type 'int' is not a subtype of type 'double' in type cast` | a `TypeError`: an `as double` met an `int` |
| First own frame | `package:travel_planner/features/trips/trip.dart 26:28` | our code, not the SDK: file `trip.dart`, **line 26, column 28** — column 28 is the `as` keyword |
| Function | `new Trip.fromJson` | the factory constructor that parses one trip |
| Caller | `test\features\trips\trip_test.dart 9:23` | the test that fed it `"budget": 2500` |
| Path | test → `Trip.fromJson` → the cast | the crash happens while parsing, before any widget sees the data |

## Why the real code does not crash

`json.read<num>('budget').toDouble()` accepts both `2500` and `2500.5`; a wrong type
throws a `FormatException` naming the field, and `HttpTripRepository` turns it into
`BadResponseException('trips: …')`, which the UI shows as a message (R6, R13).
The test `fromJson reads every field; an int budget becomes double` is the guard:
it was red with the planted line and is green with the real one.

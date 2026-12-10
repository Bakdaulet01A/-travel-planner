import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_status.dart';

import 'trip_fixture.dart';

void main() {
  test('fromJson reads every field; an int budget becomes double', () {
    final trip = Trip.fromJson(tripJson());

    expect(trip.id, '7');
    expect(trip.startDate, DateTime(2027, 4, 1));
    expect(trip.budget, 2500.0);
    expect(trip.status, TripStatus.booked);
    expect(trip.notes, isNull);
  });

  test('a wrong type names the field', () {
    final json = tripJson()..['budget'] = '2500';

    expect(
      () => Trip.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('budget'),
        ),
      ),
    );
  });

  test('toJson round-trips', () {
    final trip = Trip.fromJson(tripJson());
    final again = Trip.fromJson(trip.toJson());

    expect(again.toJson(), trip.toJson());
  });

  test('durationDays counts both the first and the last day', () {
    final trip = Trip.fromJson(tripJson());

    expect(trip.durationDays, 10);
    expect(trip.daysUntilStart(DateTime(2027, 3, 30, 23)), 2);
  });
}

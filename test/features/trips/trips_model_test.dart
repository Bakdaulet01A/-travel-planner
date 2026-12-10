import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import 'trip_fixture.dart';

void main() {
  late FakeTripRepository repo;
  late TripsModel model;

  setUp(() {
    repo = FakeTripRepository(delay: Duration.zero);
    model = TripsModel(repo);
  });

  test('load shows the server data', () async {
    await model.load();

    expect(model.count, FakeTripRepository.sample.length);
    expect(model.error, isNull);
    expect(model.loading, isFalse);
  });

  test('NoConnection on load is kept as the error', () async {
    repo.failWith = const NoConnectionException();

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.items, isEmpty);
  });

  test('a double tap on Save sends one request', () async {
    await model.load();
    final before = repo.requestCount;
    final newTrip = Trip.fromJson(tripJson()..remove('id'));

    final first = model.save(newTrip);
    final second = model.save(newTrip);
    final results = await Future.wait([first, second]);

    expect(repo.requestCount - before, 1);
    expect(results[1], isNull);
    expect(model.count, FakeTripRepository.sample.length + 1);
  });

  test('a failed delete keeps the trip in the list', () async {
    await model.load();
    final trip = model.items.first;
    repo.failWith = const ServerException(500);

    await expectLater(model.delete(trip), throwsA(isA<ServerException>()));

    expect(model.items, contains(trip));
    expect(model.deleting, isEmpty);
  });

  test(
    'a successful delete removes the trip after the server answers',
    () async {
      await model.load();
      final trip = model.items.first;

      await model.delete(trip);

      expect(model.items.where((t) => t.id == trip.id), isEmpty);
    },
  );
}

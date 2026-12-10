import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester, FakeTripRepository repo) async {
    final model = TripsModel(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: TripsScreen(onExplore: () {})),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();
  }

  testWidgets('error state with Retry loads the trips', (tester) async {
    final repo = FakeTripRepository(
      delay: Duration.zero,
      failWith: const NoConnectionException(),
    );
    await pumpScreen(tester, repo);

    expect(find.textContaining('No connection'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
  });

  testWidgets('empty state explains and offers an action', (tester) async {
    await pumpScreen(
      tester,
      FakeTripRepository(seed: const [], delay: Duration.zero),
    );

    expect(find.textContaining('No trips yet'), findsOneWidget);
    expect(find.text('Explore countries'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the trip', (tester) async {
    await pumpScreen(tester, FakeTripRepository(delay: Duration.zero));

    await tester.tap(find.byTooltip('Trip actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete trip?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/catalogue_screen.dart';
import 'package:travel_planner/features/catalogue/countries_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  Future<CountriesModel> pumpScreen(
    WidgetTester tester,
    FakeCountryRepository repo,
  ) async {
    final model = CountriesModel(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    unawaited(model.search());
    await tester.pumpAndSettle();
    return model;
  }

  testWidgets('error state shows the status and Retry loads the data', (
    tester,
  ) async {
    final repo = FakeCountryRepository(
      delay: Duration.zero,
      failWith: const ServerException(503),
    );
    await pumpScreen(tester, repo);

    expect(find.textContaining('503'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Kazakhstan'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('offline cache shows the banner', (tester) async {
    await pumpScreen(
      tester,
      FakeCountryRepository(delay: Duration.zero, fromCache: true),
    );

    expect(find.textContaining('Offline'), findsOneWidget);
  });
}

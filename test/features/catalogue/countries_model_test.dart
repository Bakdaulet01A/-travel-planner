import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/countries_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  test('search loads data and clears loading', () async {
    final model = CountriesModel(FakeCountryRepository(delay: Duration.zero));

    await model.search(region: 'Europe');

    expect(model.loading, isFalse);
    expect(model.error, isNull);
    expect(model.items.map((c) => c.region).toSet(), {'Europe'});
  });

  test('NoConnection is kept as the error', () async {
    final model = CountriesModel(
      FakeCountryRepository(
        delay: Duration.zero,
        failWith: const NoConnectionException(),
      ),
    );

    await model.search();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('an older, slower answer does not overwrite a newer one', () async {
    final repo = FakeCountryRepository(delay: const Duration(milliseconds: 80));
    final model = CountriesModel(repo);

    final slow = model.search(query: 'japan');
    repo.delay = Duration.zero;
    final fast = model.search(query: 'turkey');
    await Future.wait([slow, fast]);

    expect(model.items.single.name.common, 'Turkey');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country_detail_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  test('load replaces the preview with the details', () async {
    final repository = FakeCountryRepository(delay: Duration.zero);
    final preview = await repository.getByCode('JPN');
    final model = CountryDetailModel(repository, preview);

    await model.load();

    expect(model.loading, isFalse);
    expect(model.details?.code, 'JPN');
  });

  test('leaving the screen mid-load drops the late answer (R12)', () async {
    final repository = FakeCountryRepository(delay: Duration.zero);
    final preview = await repository.getByCode('JPN');
    repository.delay = const Duration(milliseconds: 50);
    final model = CountryDetailModel(repository, preview);
    var notified = 0;
    model.addListener(() => notified++);

    final pending = model.load(); // in flight
    expect(notified, 1); // loading = true
    model.dispose(); // the route is popped

    // A notifyListeners() after dispose would throw here.
    await expectLater(pending, completes);
    expect(notified, 1);
    expect(model.details, isNull);
  });
}

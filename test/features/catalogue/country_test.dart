import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';

import 'country_fixture.dart';

void main() {
  test('fromJson reads nested name, currencies and languages', () {
    final country = Country.fromJson(kazakhstanJson());

    expect(country.name.official, 'Republic of Kazakhstan');
    expect(country.capital, 'Astana');
    expect(country.currencies.single.code, 'KZT');
    expect(country.languages, ['Kazakh', 'Russian']);
    expect(country.populationLabel, '19.6 M');
  });

  test('missing optional fields become null', () {
    final json = kazakhstanJson()
      ..remove('capital')
      ..remove('subregion')
      ..remove('maps');

    final country = Country.fromJson(json);

    expect(country.capital, isNull);
    expect(country.subregion, isNull);
    expect(country.mapsUrl, isNull);
  });

  test('a wrong type names the field', () {
    final json = kazakhstanJson()..['population'] = '19 million';

    expect(
      () => Country.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('population'),
        ),
      ),
    );
  });

  test('toJson round-trips', () {
    final country = Country.fromJson(kazakhstanJson());
    final again = Country.fromJson(country.toJson());

    expect(again.name.common, country.name.common);
    expect(again.currencies.single.symbol, '₸');
    expect(again.mapsUrl, country.mapsUrl);
  });
}

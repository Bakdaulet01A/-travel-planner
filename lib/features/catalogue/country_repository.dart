import 'country.dart';
import 'country_page.dart';

abstract interface class CountryRepository {
  /// Searches by name through the API when [query] is not empty,
  /// otherwise lists one [region] (or all countries when it is null).
  Future<CountryPage> search({String query = '', String? region});

  Future<Country> getByCode(String code);
}

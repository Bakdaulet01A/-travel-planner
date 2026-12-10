import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_cache.dart';
import 'country_page.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  /// REST Countries allows at most 10 fields per request.
  static const listFields = 'name,cca3,flag,capital,region,population';
  static const detailFields =
      'name,cca3,flags,capital,region,subregion,population,'
      'currencies,languages,maps';

  final ApiClient _api;
  final CountryCache _cache;

  @override
  Future<CountryPage> search({String query = '', String? region}) async {
    final path = query.trim().isNotEmpty
        ? '/v3.1/name/${query.trim()}'
        : region == null
        ? '/v3.1/all'
        : '/v3.1/region/$region';
    try {
      final json = await _api.get(path, query: {'fields': listFields});
      var items = _parseList(json);
      if (query.trim().isNotEmpty && region != null) {
        items = items.where((c) => c.region == region).toList();
      }
      items.sort((a, b) => a.name.common.compareTo(b.name.common));
      await _cache.write(items);
      return CountryPage(items);
    } on NotFoundException {
      // REST Countries answers 404 when a name search finds nothing.
      return const CountryPage([]);
    } on NoConnectionException {
      final cached = await _cache.read();
      if (cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<Country> getByCode(String code) async {
    final json = await _api.get(
      '/v3.1/alpha/$code',
      query: {'fields': detailFields},
    );
    final object = json is List && json.isNotEmpty ? json.first : json;
    return _parse(() => Country.fromJson(object as Map<String, dynamic>));
  }

  List<Country> _parseList(dynamic json) => _parse(
    () => (json as List<dynamic>)
        .map((e) => Country.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException catch (error) {
      throw BadResponseException('countries: ${error.message}');
    } on TypeError catch (error) {
      throw BadResponseException('countries: $error');
    }
  }
}

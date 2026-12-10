import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_name.dart';
import 'country_page.dart';
import 'country_repository.dart';
import 'currency.dart';

/// Deterministic, offline catalogue. Set [failWith] to make it fail.
class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({
    this.delay = const Duration(milliseconds: 400),
    this.failWith,
    this.fromCache = false,
  });

  Duration delay;
  ApiException? failWith;
  bool fromCache;
  int requestCount = 0;

  static final countries = [
    _country(
      'KAZ',
      'Kazakhstan',
      'Republic of Kazakhstan',
      '🇰🇿',
      'Asia',
      'Astana',
      19622000,
      const Currency(code: 'KZT', name: 'Kazakhstani tenge', symbol: '₸'),
    ),
    _country(
      'JPN',
      'Japan',
      'Japan',
      '🇯🇵',
      'Asia',
      'Tokyo',
      124500000,
      const Currency(code: 'JPY', name: 'Japanese yen', symbol: '¥'),
    ),
    _country(
      'TUR',
      'Turkey',
      'Republic of Türkiye',
      '🇹🇷',
      'Asia',
      'Ankara',
      85300000,
      const Currency(code: 'TRY', name: 'Turkish lira', symbol: '₺'),
    ),
    _country(
      'FRA',
      'France',
      'French Republic',
      '🇫🇷',
      'Europe',
      'Paris',
      68000000,
      const Currency(code: 'EUR', name: 'Euro', symbol: '€'),
    ),
    _country(
      'ITA',
      'Italy',
      'Italian Republic',
      '🇮🇹',
      'Europe',
      'Rome',
      58900000,
      const Currency(code: 'EUR', name: 'Euro', symbol: '€'),
    ),
    _country(
      'NOR',
      'Norway',
      'Kingdom of Norway',
      '🇳🇴',
      'Europe',
      'Oslo',
      5500000,
      const Currency(code: 'NOK', name: 'Norwegian krone', symbol: 'kr'),
    ),
    _country(
      'EGY',
      'Egypt',
      'Arab Republic of Egypt',
      '🇪🇬',
      'Africa',
      'Cairo',
      105000000,
      const Currency(code: 'EGP', name: 'Egyptian pound', symbol: '£'),
    ),
    _country(
      'MAR',
      'Morocco',
      'Kingdom of Morocco',
      '🇲🇦',
      'Africa',
      'Rabat',
      37000000,
      const Currency(code: 'MAD', name: 'Moroccan dirham', symbol: 'DH'),
    ),
    _country(
      'BRA',
      'Brazil',
      'Federative Republic of Brazil',
      '🇧🇷',
      'Americas',
      'Brasília',
      203000000,
      const Currency(code: 'BRL', name: 'Brazilian real', symbol: r'R$'),
    ),
    _country(
      'CAN',
      'Canada',
      'Canada',
      '🇨🇦',
      'Americas',
      'Ottawa',
      40000000,
      const Currency(code: 'CAD', name: 'Canadian dollar', symbol: r'$'),
    ),
    _country(
      'AUS',
      'Australia',
      'Commonwealth of Australia',
      '🇦🇺',
      'Oceania',
      'Canberra',
      26600000,
      const Currency(code: 'AUD', name: 'Australian dollar', symbol: r'$'),
    ),
    _country(
      'NZL',
      'New Zealand',
      'New Zealand',
      '🇳🇿',
      'Oceania',
      'Wellington',
      5200000,
      const Currency(code: 'NZD', name: 'New Zealand dollar', symbol: r'$'),
    ),
  ];

  @override
  Future<CountryPage> search({String query = '', String? region}) async {
    await _step();
    final q = query.trim().toLowerCase();
    final items = countries
        .where((c) => region == null || c.region == region)
        .where((c) => q.isEmpty || c.name.common.toLowerCase().contains(q))
        .toList();
    return CountryPage(
      items,
      fromCache: fromCache,
      savedAt: fromCache ? DateTime(2026, 12, 1, 9) : null,
    );
  }

  @override
  Future<Country> getByCode(String code) async {
    await _step();
    for (final country in countries) {
      if (country.code == code) return country;
    }
    throw const NotFoundException();
  }

  Future<void> _step() async {
    requestCount++;
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }

  static Country _country(
    String code,
    String common,
    String official,
    String flag,
    String region,
    String capital,
    int population,
    Currency currency,
  ) => Country(
    code: code,
    name: CountryName(common: common, official: official),
    flag: flag,
    region: region,
    capital: capital,
    population: population,
    currencies: [currency],
    mapsUrl: 'https://www.google.com/maps/search/$common',
  );
}

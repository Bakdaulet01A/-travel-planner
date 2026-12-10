import '../../core/api/json_read.dart';
import 'currency.dart';

/// One country from countries.dev. The list request asks for a few fields,
/// the detail request gets the whole object, so the extras are nullable.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flag,
    required this.region,
    required this.population,
    this.nativeName,
    this.capital,
    this.subregion,
    this.flagPng,
    this.mapsUrl,
    this.currencies = const [],
    this.languages = const [],
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final flags = json.readOrNull<Map<String, dynamic>>('flags');
    final maps = json.readOrNull<Map<String, dynamic>>('maps');
    final currencies = json.readOrNull<List<dynamic>>('currencies') ?? const [];
    final languages = json.readOrNull<List<dynamic>>('languages') ?? const [];

    return Country(
      code: json.read<String>('alpha3Code'),
      name: json.read<String>('name'),
      nativeName: json.readOrNull<String>('nativeName'),
      flag: json.readOrNull<String>('flag') ?? '',
      region: json.read<String>('region'),
      population: json.read<num>('population').toInt(),
      capital: json.readOrNull<String>('capital'),
      subregion: json.readOrNull<String>('subregion'),
      flagPng: flags?.readOrNull<String>('png'),
      mapsUrl: maps?.readOrNull<String>('googleMaps'),
      currencies: [
        for (final item in currencies)
          Currency.fromJson(_object(item, 'currencies')),
      ],
      languages: [
        for (final item in languages)
          _object(item, 'languages').read<String>('name'),
      ],
    );
  }

  /// ISO 3166-1 alpha-3, for example KAZ.
  final String code;
  final String name;
  final String? nativeName;
  final String flag;
  final String region;
  final int population;
  final String? capital;
  final String? subregion;
  final String? flagPng;
  final String? mapsUrl;
  final List<Currency> currencies;
  final List<String> languages;

  /// Derived value kept in the model, not in build (R16): "19.6 M".
  String get populationLabel {
    if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)} M';
    }
    if (population >= 1000) return '${(population / 1000).round()} K';
    return '$population';
  }

  Map<String, dynamic> toJson() => {
    'alpha3Code': code,
    'name': name,
    'nativeName': ?nativeName,
    'flag': flag,
    'region': region,
    'population': population,
    'capital': ?capital,
    'subregion': ?subregion,
    'flags': {'png': ?flagPng},
    'maps': {'googleMaps': ?mapsUrl},
    'currencies': [for (final c in currencies) c.toJson()],
    'languages': [
      for (final l in languages) {'name': l},
    ],
  };

  Country copyWith({String? capital, int? population}) => Country(
    code: code,
    name: name,
    nativeName: nativeName,
    flag: flag,
    region: region,
    population: population ?? this.population,
    capital: capital ?? this.capital,
    subregion: subregion,
    flagPng: flagPng,
    mapsUrl: mapsUrl,
    currencies: currencies,
    languages: languages,
  );

  static Map<String, dynamic> _object(Object? value, String field) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('field "$field" expected an object');
  }
}

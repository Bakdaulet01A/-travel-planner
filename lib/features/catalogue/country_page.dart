import 'country.dart';

/// A list of countries and where it came from.
class CountryPage {
  const CountryPage(this.items, {this.fromCache = false, this.savedAt});

  final List<Country> items;

  /// True when the network failed and the last saved list was returned.
  final bool fromCache;
  final DateTime? savedAt;
}

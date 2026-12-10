import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

/// State of the catalogue list. No BuildContext, no Navigator (R17).
class CountriesModel extends ChangeNotifier {
  CountriesModel(this._repository, {this.region});

  final CountryRepository _repository;

  List<Country> items = const [];
  bool loading = false;
  ApiException? error;
  bool fromCache = false;
  DateTime? savedAt;
  String query = '';
  String? region;

  /// Increases with every search; an older answer is ignored (R12).
  int _generation = 0;
  bool _disposed = false;

  Future<void> search({
    String? query,
    String? region,
    bool allRegions = false,
  }) async {
    this.query = query ?? this.query;
    this.region = allRegions ? null : (region ?? this.region);
    final generation = ++_generation;
    loading = true;
    error = null;
    _notify();
    try {
      final page = await _repository.search(
        query: this.query,
        region: this.region,
      );
      if (generation != _generation) return;
      items = page.items;
      fromCache = page.fromCache;
      savedAt = page.savedAt;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      error = e;
    }
    loading = false;
    _notify();
  }

  Future<void> refresh() => search();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

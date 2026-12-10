import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

/// Loads the full country for the detail screen. Lives only as long as the
/// route: when the user pops mid-flight, the late answer is dropped (R12).
class CountryDetailModel extends ChangeNotifier {
  CountryDetailModel(this._repository, this.preview);

  final CountryRepository _repository;

  /// The list item, shown at once while the details load.
  final Country preview;

  Country? details;
  bool loading = false;
  ApiException? error;
  bool _disposed = false;

  Country get country => details ?? preview;

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      final result = await _repository.getByCode(preview.code);
      if (_disposed) return;
      details = result;
    } on ApiException catch (e) {
      if (_disposed) return;
      error = e;
    }
    loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

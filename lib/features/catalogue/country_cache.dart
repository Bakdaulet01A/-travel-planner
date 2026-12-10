import 'dart:convert';
import 'dart:io';

import 'country.dart';
import 'country_page.dart';

/// Keeps the last good list in the documents directory (not temporary).
class CountryCache {
  CountryCache(this._directory);

  static const fileName = 'countries_cache.json';

  final Future<Directory> Function() _directory;

  Future<File> get _file async =>
      File('${(await _directory()).path}/$fileName');

  Future<void> write(List<Country> items) async {
    final data = {
      'savedAt': DateTime.now().toIso8601String(),
      'items': [for (final c in items) c.toJson()],
    };
    await (await _file).writeAsString(jsonEncode(data));
  }

  /// Null when there is no cache or it cannot be read.
  Future<CountryPage?> read() async {
    final file = await _file;
    if (!await file.exists()) return null;
    try {
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final items = (json['items'] as List<dynamic>)
          .map((e) => Country.fromJson(e as Map<String, dynamic>))
          .toList();
      return CountryPage(
        items,
        fromCache: true,
        savedAt: DateTime.tryParse(json['savedAt'] as String),
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}

import 'package:flutter/foundation.dart';

/// The only place that reads --dart-define values (R41).
abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  /// MockAPI host that stores the user's trips.
  static const host = String.fromEnvironment('API_HOST');

  /// MockAPI path prefix, for example /api/v1.
  static const basePath = String.fromEnvironment(
    'API_BASE_PATH',
    defaultValue: '/api/v1',
  );

  static const countriesHost = String.fromEnvironment(
    'COUNTRIES_HOST',
    defaultValue: 'restcountries.com',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static String get buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }
}

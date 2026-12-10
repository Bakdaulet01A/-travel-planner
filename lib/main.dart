import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/app/routes.dart';
import 'core/app/travel_app.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/catalogue/countries_model.dart';
import 'features/catalogue/country_cache.dart';
import 'features/catalogue/country_repository.dart';
import 'features/catalogue/fake_country_repository.dart';
import 'features/catalogue/http_country_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_model.dart';

/// Composition root: the only file that names Http… and Fake… classes (R19).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance(); // before runApp (R20)
  final store = SecureStore();

  final AuthRepository auth;
  final CountryRepository countries;
  final TripRepository trips;
  if (Env.useFakes) {
    auth = FakeAuthRepository(store);
    countries = FakeCountryRepository();
    trips = FakeTripRepository();
  } else {
    if (Env.host.isEmpty) {
      throw StateError(
        'API_HOST is missing: run with --dart-define-from-file=env/dev.json',
      );
    }
    auth = HttpAuthRepository(ApiClient.network(host: Env.authHost), store);
    countries = HttpCountryRepository(
      ApiClient.network(host: Env.countriesHost),
      CountryCache(getApplicationDocumentsDirectory),
    );
    // Only the trips client sends the Bearer token.
    trips = HttpTripRepository(
      ApiClient.network(host: Env.host, store: store),
      basePath: Env.basePath,
    );
  }

  final authModel = AuthModel(auth, prefs);
  final signedIn = await authModel.hasSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<CountryRepository>.value(value: countries),
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
        ChangeNotifierProvider.value(value: authModel),
        ChangeNotifierProvider(create: (_) => CountriesModel(countries)),
        ChangeNotifierProvider(create: (_) => TripsModel(trips)),
      ],
      child: TravelApp(initialRoute: signedIn ? Routes.home : Routes.login),
    ),
  );
}

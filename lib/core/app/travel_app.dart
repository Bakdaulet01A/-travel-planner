import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/login_screen.dart';
import '../../features/catalogue/country.dart';
import '../../features/catalogue/country_detail_model.dart';
import '../../features/catalogue/country_detail_screen.dart';
import '../../features/catalogue/country_repository.dart';
import '../../features/home/home_shell.dart';
import '../../features/settings/about_screen.dart';
import '../../features/settings/settings_model.dart';
import '../../features/trips/trip.dart';
import '../../features/trips/trip_form_screen.dart';
import 'app_theme.dart';
import 'routes.dart';

class TravelApp extends StatelessWidget {
  const TravelApp({super.key, required this.initialRoute});

  /// Login or home, decided in main from the stored token (R28).
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.darkMode);
    return MaterialApp(
      title: 'Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: initialRoute,
      // Exactly one first route: without this, '/login' would also push
      // '/' underneath it and the next screen would get a back arrow.
      onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
      onGenerateRoute: _route,
    );
  }

  Route<dynamic> _route(RouteSettings settings) {
    if (settings.name == Routes.tripForm) {
      // Typed: the caller awaits pushNamed<Trip> for the saved trip.
      return MaterialPageRoute<Trip>(
        settings: settings,
        builder: (_) => TripFormScreen(trip: settings.arguments as Trip),
      );
    }
    final page = switch (settings.name) {
      Routes.login => const LoginScreen(),
      Routes.about => const AboutScreen(),
      Routes.country => _countryPage(settings.arguments as Country),
      _ => const HomeShell(),
    };
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
  }

  /// The detail model lives only as long as this route.
  Widget _countryPage(Country country) => ChangeNotifierProvider(
    create: (context) =>
        CountryDetailModel(context.read<CountryRepository>(), country)..load(),
    child: const CountryDetailScreen(),
  );
}

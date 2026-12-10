import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalogue/catalogue_screen.dart';
import '../catalogue/countries_model.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import '../trips/trips_model.dart';
import '../trips/trips_screen.dart';
import 'trips_badge.dart';

/// Bottom navigation with three tabs; each tab keeps its state.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final region = context.read<SettingsModel>().defaultRegion;
      context.read<CountriesModel>().search(
        region: region,
        allRegions: region == null,
      );
      context.read<TripsModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const CatalogueScreen(),
          TripsScreen(onExplore: () => setState(() => _index = 0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(icon: TripsBadge(), label: 'My trips'),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

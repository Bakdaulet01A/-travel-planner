import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app/routes.dart';
import '../../core/widgets/error_view.dart';
import '../trips/trip.dart';
import '../trips/trip_status.dart';
import 'country.dart';
import 'country_detail_model.dart';
import 'widgets/country_header.dart';
import 'widgets/fact_tile.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key});

  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open ${uri.host}')));
  }

  Future<void> _planTrip(BuildContext context, Country country) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final draft = Trip(
      countryCode: country.code,
      countryName: country.name.common,
      flag: country.flag,
      startDate: today.add(const Duration(days: 30)),
      endDate: today.add(const Duration(days: 37)),
      budget: 1000,
      rating: 0,
      status: TripStatus.planned,
    );
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: draft,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trip to ${saved.countryName} saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CountryDetailModel>();
    final country = model.country;
    final error = model.error;
    final maps = country.mapsUrl;
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (model.loading) const LinearProgressIndicator(),
          CountryHeader(country: country),
          const SizedBox(height: 16),
          if (error != null)
            SizedBox(
              height: 260,
              child: ErrorView(error: error, onRetry: model.load),
            ),
          _facts(country),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _planTrip(context, country),
            icon: const Icon(Icons.add_location_alt_rounded),
            label: const Text('Add to my trips'),
          ),
          const SizedBox(height: 8),
          if (maps != null)
            OutlinedButton.icon(
              onPressed: () => _open(context, Uri.parse(maps)),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open in Google Maps'),
            ),
          OutlinedButton.icon(
            onPressed: () => _open(
              context,
              Uri.https('en.wikipedia.org', '/wiki/${country.name.common}'),
            ),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('Read on Wikipedia'),
          ),
        ],
      ),
    );
  }

  Widget _facts(Country country) => Card(
    child: Column(
      children: [
        FactTile(
          icon: Icons.location_city_rounded,
          label: 'Capital',
          value: country.capital ?? '—',
        ),
        FactTile(
          icon: Icons.public_rounded,
          label: 'Region',
          value: [country.region, ?country.subregion].join(', '),
        ),
        FactTile(
          icon: Icons.people_alt_outlined,
          label: 'Population',
          value: country.populationLabel,
        ),
        for (final currency in country.currencies)
          FactTile(
            icon: Icons.payments_outlined,
            label: 'Currency',
            value: currency.label,
          ),
        if (country.languages.isNotEmpty)
          FactTile(
            icon: Icons.translate_rounded,
            label: 'Languages',
            value: country.languages.join(', '),
          ),
      ],
    ),
  );
}

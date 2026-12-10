import 'package:flutter/material.dart';

import '../../../core/app/routes.dart';
import '../country.dart';
import 'country_card.dart';

/// A list on phones, a grid from 600 px (R27).
class CountryList extends StatelessWidget {
  const CountryList({super.key, required this.items});

  static const gridBreakpoint = 600.0;

  final List<Country> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(16, 4, 16, 24);
        if (constraints.maxWidth >= gridBreakpoint) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              mainAxisExtent: 96,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _card(context, items[i]),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _card(context, items[i]),
        );
      },
    );
  }

  Widget _card(BuildContext context, Country country) => CountryCard(
    country: country,
    onTap: () =>
        Navigator.pushNamed(context, Routes.country, arguments: country),
  );
}

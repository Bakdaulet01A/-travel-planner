import 'package:flutter/material.dart';

import '../country.dart';

/// Flag picture (falls back to the emoji offline) and both names.
class CountryHeader extends StatelessWidget {
  const CountryHeader({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final emoji = Text(country.flag, style: const TextStyle(fontSize: 96));
    final png = country.flagPng;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: png == null
              ? emoji
              : Image.network(
                  png,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => emoji,
                ),
        ),
        const SizedBox(height: 16),
        Text(
          country.name.common,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        Text(
          country.name.official,
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

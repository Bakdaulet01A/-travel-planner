import 'package:flutter/material.dart';

import '../../settings/settings_model.dart';

/// "All" plus one chip per region. Null means all regions.
class RegionChips extends StatelessWidget {
  const RegionChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final region in [null, ...SettingsModel.regions])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(region ?? 'All'),
                selected: region == selected,
                onSelected: (_) => onSelected(region),
              ),
            ),
        ],
      ),
    );
  }
}

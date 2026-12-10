import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trips/trips_model.dart';

/// The "My trips" icon with a counter.
class TripsBadge extends StatelessWidget {
  const TripsBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch: the badge rebuilds only when the count changes,
    // not on every loading / saving / deleting notification of TripsModel.
    final count = context.select<TripsModel, int>((m) => m.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.luggage_outlined),
    );
  }
}

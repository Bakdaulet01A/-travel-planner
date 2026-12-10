import 'package:flutter/material.dart';

import '../trip_status.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      TripStatus.planned => scheme.primaryContainer,
      TripStatus.booked => scheme.tertiaryContainer,
      TripStatus.completed => scheme.surfaceContainerHighest,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(status.label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/date_label.dart';
import '../trip.dart';
import 'status_pill.dart';
import 'trip_action.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.deleting,
    required this.onAction,
  });

  final Trip trip;
  final bool deleting;
  final ValueChanged<TripAction> onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: deleting ? null : () => onAction(TripAction.edit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: scheme.secondaryContainer,
                child: Text(trip.flag, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.countryName,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${trip.startDate.dayMonth} – ${trip.endDate.dayMonthYear} · '
                      '${trip.durationDays} days',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _chips(context),
                  ],
                ),
              ),
              deleting
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : _menu(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chips(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      StatusPill(status: trip.status),
      Text('\$${trip.budget.toStringAsFixed(0)}'),
      if (trip.rating > 0)
        Text('${'★' * trip.rating}${'☆' * (5 - trip.rating)}'),
    ],
  );

  Widget _menu() => PopupMenuButton<TripAction>(
    tooltip: 'Trip actions',
    onSelected: onAction,
    itemBuilder: (_) => const [
      PopupMenuItem(value: TripAction.edit, child: Text('Edit')),
      PopupMenuItem(value: TripAction.delete, child: Text('Delete')),
    ],
  );
}

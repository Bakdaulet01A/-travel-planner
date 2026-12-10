import 'package:flutter/material.dart';

/// Five tappable stars; tapping the current value clears it to 0.
class RatingInput extends StatelessWidget {
  const RatingInput({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        const Text('Rating'),
        const SizedBox(width: 12),
        for (var star = 1; star <= 5; star++)
          IconButton(
            tooltip: '$star stars',
            visualDensity: VisualDensity.compact,
            onPressed: () => onChanged(star == value ? 0 : star),
            icon: Icon(
              star <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              color: color,
            ),
          ),
      ],
    );
  }
}

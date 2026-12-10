import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/app/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trip.dart';
import 'trips_model.dart';
import 'widgets/trip_action.dart';
import 'widgets/trip_tile.dart';

/// "My trips": the user's collection from MockAPI.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, required this.onExplore});

  /// Switches to the catalogue tab: a trip always starts from a country.
  final VoidCallback onExplore;

  Future<void> _onAction(
    BuildContext context,
    Trip trip,
    TripAction action,
  ) async {
    switch (action) {
      case TripAction.edit:
        final saved = await Navigator.pushNamed<Trip>(
          context,
          Routes.tripForm,
          arguments: trip,
        );
        if (saved == null || !context.mounted) return;
        _snack(context, 'Trip to ${saved.countryName} updated');
      case TripAction.delete:
        await _delete(context, trip);
    }
  }

  Future<void> _delete(BuildContext context, Trip trip) async {
    final yes = await ConfirmDialog.show(
      context,
      title: 'Delete trip?',
      message:
          'The trip to ${trip.countryName} will be removed from the server.',
      confirmLabel: 'Delete',
    );
    if (!yes || !context.mounted) return;
    try {
      await context.read<TripsModel>().delete(trip);
      if (context.mounted) _snack(context, 'Trip deleted');
    } on ApiException catch (error) {
      if (context.mounted) _snack(context, ErrorView.messageFor(error));
    }
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onExplore,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New trip'),
      ),
      body: RefreshIndicator(
        onRefresh: model.load,
        child: _body(context, model),
      ),
    );
  }

  Widget _body(BuildContext context, TripsModel model) {
    final error = model.error;
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (error != null) return ErrorView(error: error, onRetry: model.load);
    if (model.items.isEmpty) {
      return EmptyView(
        icon: Icons.luggage_rounded,
        message: 'No trips yet. Pick a country to plan your first one.',
        actionLabel: 'Explore countries',
        onAction: onExplore,
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: model.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final trip = model.items[i];
        return TripTile(
          trip: trip,
          deleting: model.deleting.contains(trip.id),
          onAction: (action) => _onAction(context, trip, action),
        );
      },
    );
  }
}

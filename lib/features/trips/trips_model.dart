import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

/// State of "My trips". The list always shows what the server answered (R23).
class TripsModel extends ChangeNotifier {
  TripsModel(this._repository);

  final TripRepository _repository;

  List<Trip> items = const [];
  bool loading = false;
  ApiException? error;

  /// True while a create or update is in flight; a second save is ignored.
  bool saving = false;

  /// Ids being deleted right now, so their tiles can show progress.
  final Set<String> deleting = {};

  int get count => items.length;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.getAll();
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  /// Creates or updates. Returns the server's copy, or null when a save is
  /// already running. Throws [ApiException] so the form can show it.
  Future<Trip?> save(Trip trip) async {
    if (saving) return null;
    saving = true;
    notifyListeners();
    try {
      final isNew = trip.id == null;
      final saved = isNew
          ? await _repository.create(trip)
          : await _repository.update(trip);
      items = isNew
          ? [...items, saved]
          : [for (final t in items) t.id == saved.id ? saved : t];
      return saved;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  /// Removes the trip only after the server confirmed. Throws on failure.
  Future<void> delete(Trip trip) async {
    final id = trip.id;
    if (id == null || deleting.contains(id)) return;
    deleting.add(id);
    notifyListeners();
    try {
      await _repository.delete(id);
      items = items.where((t) => t.id != id).toList();
    } finally {
      deleting.remove(id);
      notifyListeners();
    }
  }
}

import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll();

  Future<Trip> getById(String id);

  /// Returns the trip as the server stored it, with its new id.
  Future<Trip> create(Trip trip);

  Future<Trip> update(Trip trip);

  Future<void> delete(String id);
}

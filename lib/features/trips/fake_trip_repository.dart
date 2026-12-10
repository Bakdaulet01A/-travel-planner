import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

/// Deterministic in-memory trips. Set [failWith] to make the next calls fail.
class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    List<Trip>? seed,
    this.delay = const Duration(milliseconds: 400),
    this.failWith,
  }) : _trips = [...(seed ?? sample)];

  static final sample = [
    Trip(
      id: '1',
      countryCode: 'JPN',
      countryName: 'Japan',
      flag: '🇯🇵',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 10),
      budget: 2500,
      rating: 0,
      status: TripStatus.booked,
      notes: 'Cherry blossom season',
    ),
    Trip(
      id: '2',
      countryCode: 'TUR',
      countryName: 'Turkey',
      flag: '🇹🇷',
      startDate: DateTime(2026, 6, 12),
      endDate: DateTime(2026, 6, 20),
      budget: 1200,
      rating: 5,
      status: TripStatus.completed,
    ),
  ];

  final List<Trip> _trips;
  Duration delay;
  ApiException? failWith;
  int requestCount = 0;
  int _nextId = 100;

  @override
  Future<List<Trip>> getAll() async {
    await _step();
    return List.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _step();
    return _trips.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<Trip> create(Trip trip) async {
    await _step();
    final saved = trip.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _step();
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index < 0) throw const NotFoundException();
    _trips[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _step();
    final before = _trips.length;
    _trips.removeWhere((t) => t.id == id);
    if (_trips.length == before) throw const NotFoundException();
  }

  Future<void> _step() async {
    requestCount++;
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }
}

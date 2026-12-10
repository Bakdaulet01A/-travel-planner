import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

/// Trips on MockAPI: GET / POST (201) / PUT (200) / DELETE (200 or 204).
class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api, {required String basePath})
    : _path = '$basePath/trips';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<Trip>> getAll() async {
    final json = await _api.get(_path);
    return _parse(
      () => (json as List<dynamic>)
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<Trip> getById(String id) async =>
      _parseOne(await _api.get('$_path/$id'));

  @override
  Future<Trip> create(Trip trip) async {
    final body = trip.toJson()..remove('id');
    return _parseOne(await _api.post(_path, body, expected: const {201}));
  }

  @override
  Future<Trip> update(Trip trip) async =>
      _parseOne(await _api.put('$_path/${trip.id}', trip.toJson()));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  Trip _parseOne(dynamic json) =>
      _parse(() => Trip.fromJson(json as Map<String, dynamic>));

  /// A wrong type inside fromJson becomes BadResponseException (R15).
  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException catch (error) {
      throw BadResponseException('trips: ${error.message}');
    } on TypeError catch (error) {
      throw BadResponseException('trips: $error');
    }
  }
}

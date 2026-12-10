import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/http_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

import 'trip_fixture.dart';

void main() {
  HttpTripRepository repoWith(MockClientHandler handler) => HttpTripRepository(
    ApiClient(MockClient(handler), host: 'demo.mockapi.io'),
    basePath: '/api/v1',
  );

  test('create sends JSON with POST and expects 201', () async {
    http.Request? sent;
    final repo = repoWith((request) async {
      sent = request;
      return http.Response.bytes(utf8.encode(jsonEncode(tripJson())), 201);
    });
    final draft = Trip.fromJson(tripJson()..remove('id'));

    final saved = await repo.create(draft);

    expect(sent?.method, 'POST');
    expect(sent?.url.path, '/api/v1/trips');
    expect(sent?.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent?.body ?? '{}'), isNot(contains('id')));
    expect(saved.id, '7');
  });

  test('delete accepts 200 and uses DELETE on the item path', () async {
    http.Request? sent;
    final repo = repoWith((request) async {
      sent = request;
      return http.Response.bytes(utf8.encode(jsonEncode(tripJson())), 200);
    });

    await repo.delete('7');

    expect(sent?.method, 'DELETE');
    expect(sent?.url.path, '/api/v1/trips/7');
  });

  test('a wrong type becomes BadResponseException with resource and field', () {
    final bad = tripJson()..['budget'] = 'cheap';
    final repo = repoWith(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode([bad])), 200),
    );

    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('trips'), contains('budget')),
        ),
      ),
    );
  });
}

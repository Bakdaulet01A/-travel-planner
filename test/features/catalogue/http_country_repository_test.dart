import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/features/catalogue/country_cache.dart';
import 'package:travel_planner/features/catalogue/http_country_repository.dart';

import 'country_fixture.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('cache_test'));
  tearDown(() => dir.delete(recursive: true));

  HttpCountryRepository repoWith(MockClientHandler handler) =>
      HttpCountryRepository(
        ApiClient(MockClient(handler), host: 'restcountries.com'),
        CountryCache(() async => dir),
      );

  test('searches by name through the API query', () async {
    Uri? asked;
    final repo = repoWith((request) async {
      asked = request.url;
      return http.Response.bytes(
        utf8.encode(jsonEncode([kazakhstanJson()])),
        200,
      );
    });

    final page = await repo.search(query: 'kaz');

    expect(asked?.path, '/v3.1/name/kaz');
    expect(asked?.queryParameters['fields'], HttpCountryRepository.listFields);
    expect(page.items.single.code, 'KAZ');
    expect(page.fromCache, isFalse);
  });

  test('a 404 from a name search is an empty list, not an error', () async {
    final repo = repoWith((_) async => http.Response('{"status":404}', 404));

    final page = await repo.search(query: 'zzz');

    expect(page.items, isEmpty);
  });

  test('offline returns the cached list with a flag', () async {
    await CountryCache(() async => dir)
        .write([Country.fromJson(kazakhstanJson())]);
    final repo = repoWith((_) async => throw const SocketException('offline'));

    final page = await repo.search();

    expect(page.fromCache, isTrue);
    expect(page.savedAt, isNotNull);
    expect(page.items.single.name.common, 'Kazakhstan');
  });

  test('offline with no cache rethrows NoConnectionException', () {
    final repo = repoWith((_) async => throw const SocketException('offline'));

    expect(repo.search(), throwsA(isA<NoConnectionException>()));
  });

  test('a wrong type becomes BadResponseException naming the field', () {
    final bad = kazakhstanJson()..['population'] = 'many';
    final repo = repoWith(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode([bad])), 200),
    );

    expect(
      repo.search(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('countries'), contains('population')),
        ),
      ),
    );
  });
}

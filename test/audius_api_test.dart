import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tunedrift/data/audius_api.dart';

import 'support/fixtures.dart';

void main() {
  http.Response ok(List<Map<String, dynamic>> data) => http.Response.bytes(
        utf8.encode(jsonEncode({'data': data})),
        200,
        headers: {'content-type': 'application/json'},
      );

  test('trending asks for the genre and range, and drops unplayable tracks', () async {
    late Uri requested;
    final api = AudiusApi(
      client: MockClient((request) async {
        requested = request.url;
        return ok([trackJson('a'), trackJson('b', streamable: false)]);
      }),
    );

    final tracks = await api.trendingTracks(genre: 'Lo-Fi', range: TrendingRange.month);

    expect(requested.path, '/v1/tracks/trending');
    expect(requested.queryParameters, containsPair('genre', 'Lo-Fi'));
    expect(requested.queryParameters, containsPair('time', 'month'));
    expect(requested.queryParameters, containsPair('app_name', 'tunedrift_flutter'));
    expect(tracks.map((track) => track.id), ['a']);
  });

  test('keeps accented characters intact', () async {
    final api = AudiusApi(client: MockClient((_) async => ok([trackJson('a', title: 'Été')])));

    expect((await api.searchTracks('ete')).single.title, 'Été');
  });

  test('a server error is retried once before giving up', () async {
    var calls = 0;
    final flaky = AudiusApi(
      client: MockClient((_) async => ++calls == 1 ? http.Response('down', 500) : ok([])),
    );
    expect(await flaky.trendingPlaylists(), isEmpty);
    expect(calls, 2);

    calls = 0;
    final down = AudiusApi(
      client: MockClient((_) async {
        calls++;
        return http.Response('down', 503);
      }),
    );
    await expectLater(down.trendingPlaylists(), throwsA(isA<ApiException>()));
    expect(calls, 2);
  });

  test('a network failure becomes an ApiException', () {
    final api = AudiusApi(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );

    expect(api.searchArtists('x'), throwsA(isA<ApiException>()));
  });

  test('the stream address points at the track', () {
    final uri = AudiusApi().streamUri(track('JNXQ74Z'));

    expect(uri.toString(),
        'https://api.audius.co/v1/tracks/JNXQ74Z/stream?app_name=tunedrift_flutter');
  });
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models/artist.dart';
import 'models/playlist.dart';
import 'models/track.dart';

enum TrendingRange {
  week('This week'),
  month('This month'),
  allTime('All time');

  const TrendingRange(this.label);

  final String label;
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Client for the public Audius API (https://docs.audius.org).
///
/// The API is free and needs no key, only an `app_name` on each request.
class AudiusApi {
  AudiusApi({
    http.Client? client,
    this.host = 'api.audius.co',
    this.appName = 'tunedrift_flutter',
  }) : _client = client ?? http.Client();

  static const _maxAttempts = 2;
  static const _timeout = Duration(seconds: 20);

  final http.Client _client;
  final String host;
  final String appName;

  Future<List<Track>> trendingTracks({
    String? genre,
    TrendingRange range = TrendingRange.week,
    int limit = 30,
  }) =>
      _tracks('tracks/trending', {
        'time': range.name,
        'limit': '$limit',
        if (genre != null) 'genre': genre,
      });

  Future<List<Playlist>> trendingPlaylists({int limit = 10}) =>
      _playlists('playlists/trending', {'limit': '$limit'});

  Future<List<Track>> searchTracks(String query, {int limit = 25}) =>
      _tracks('tracks/search', {'query': query, 'limit': '$limit'});

  Future<List<Artist>> searchArtists(String query, {int limit = 25}) async {
    final data = await _getList('users/search', {'query': query, 'limit': '$limit'});
    return [for (final json in data) Artist.fromJson(json)];
  }

  Future<List<Playlist>> searchPlaylists(String query, {int limit = 25}) =>
      _playlists('playlists/search', {'query': query, 'limit': '$limit'});

  Future<List<Track>> artistTracks(String artistId, {int limit = 50}) =>
      _tracks('users/$artistId/tracks', {'limit': '$limit'});

  Future<List<Track>> playlistTracks(String playlistId) =>
      _tracks('playlists/$playlistId/tracks', const {});

  /// The URL the audio player streams a track from.
  Uri streamUri(Track track) => _uri('tracks/${track.id}/stream', const {});

  void close() => _client.close();

  Future<List<Track>> _tracks(String path, Map<String, String> query) async {
    final data = await _getList(path, query);
    return [
      for (final json in data)
        if (Track.isPlayable(json)) Track.fromJson(json),
    ];
  }

  Future<List<Playlist>> _playlists(String path, Map<String, String> query) async {
    final data = await _getList(path, query);
    return [for (final json in data) Playlist.fromJson(json)];
  }

  Uri _uri(String path, Map<String, String> query) =>
      Uri.https(host, '/v1/$path', {...query, 'app_name': appName});

  Future<List<Map<String, dynamic>>> _getList(String path, Map<String, String> query) async {
    final response = await _getWithRetry(_uri(path, query));
    if (response.statusCode != 200) {
      throw ApiException('The music service answered with an error (${response.statusCode}).');
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final data = body['data'] as List? ?? const [];
      return data.cast<Map<String, dynamic>>();
    } on Object {
      throw const ApiException('The music service sent an unreadable answer.');
    }
  }

  /// Sends a GET, and once more when the network or the server fails.
  ///
  /// Audius nodes answer with a 5xx now and then; a second try usually works.
  Future<http.Response> _getWithRetry(Uri uri) async {
    for (var attempt = 1;; attempt++) {
      final isLastAttempt = attempt == _maxAttempts;
      try {
        final response = await _client.get(uri).timeout(_timeout);
        if (response.statusCode < 500 || isLastAttempt) return response;
      } on Exception {
        if (isLastAttempt) {
          throw const ApiException('No connection. Check your network and try again.');
        }
      }
    }
  }
}

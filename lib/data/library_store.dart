import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/local_playlist.dart';
import 'models/track.dart';

/// Saves the user's library (likes, playlists, history) on the device.
class LibraryStore {
  LibraryStore(this._prefs);

  static const _likesKey = 'library.likes';
  static const _recentsKey = 'library.recents';
  static const _playlistsKey = 'library.playlists';

  final SharedPreferences _prefs;

  List<Track> readLikes() => _read(_likesKey, Track.fromJson);

  List<Track> readRecents() => _read(_recentsKey, Track.fromJson);

  List<LocalPlaylist> readPlaylists() => _read(_playlistsKey, LocalPlaylist.fromJson);

  Future<void> writeLikes(List<Track> tracks) =>
      _write(_likesKey, [for (final track in tracks) track.toJson()]);

  Future<void> writeRecents(List<Track> tracks) =>
      _write(_recentsKey, [for (final track in tracks) track.toJson()]);

  Future<void> writePlaylists(List<LocalPlaylist> playlists) =>
      _write(_playlistsKey, [for (final playlist in playlists) playlist.toJson()]);

  /// Saved data that can no longer be read is dropped instead of crashing.
  List<T> _read<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List) fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      return [];
    }
  }

  Future<void> _write(String key, List<Map<String, dynamic>> items) =>
      _prefs.setString(key, jsonEncode(items));
}

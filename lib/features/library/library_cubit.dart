import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/library_store.dart';
import '../../data/models/local_playlist.dart';
import '../../data/models/track.dart';

class LibraryState extends Equatable {
  const LibraryState({
    this.likes = const [],
    this.recents = const [],
    this.playlists = const [],
  });

  /// Most recently liked first.
  final List<Track> likes;

  /// Most recently played first.
  final List<Track> recents;
  final List<LocalPlaylist> playlists;

  bool isLiked(String trackId) => likes.any((track) => track.id == trackId);

  LibraryState copyWith({
    List<Track>? likes,
    List<Track>? recents,
    List<LocalPlaylist>? playlists,
  }) =>
      LibraryState(
        likes: likes ?? this.likes,
        recents: recents ?? this.recents,
        playlists: playlists ?? this.playlists,
      );

  @override
  List<Object?> get props => [likes, recents, playlists];
}

/// The user's likes, playlists and listening history, kept on the device.
class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this._store)
      : super(LibraryState(
          likes: _store.readLikes(),
          recents: _store.readRecents(),
          playlists: _store.readPlaylists(),
        ));

  static const maxRecents = 30;

  final LibraryStore _store;

  void toggleLike(Track track) {
    final likes = state.isLiked(track.id)
        ? state.likes.where((liked) => liked.id != track.id).toList()
        : [track, ...state.likes];
    emit(state.copyWith(likes: likes));
    _store.writeLikes(likes);
  }

  void addRecent(Track track) {
    final recents = [
      track,
      ...state.recents.where((recent) => recent.id != track.id),
    ].take(maxRecents).toList();
    emit(state.copyWith(recents: recents));
    _store.writeRecents(recents);
  }

  /// Creates a playlist and returns it. [first] becomes its first track.
  LocalPlaylist createPlaylist(String name, {Track? first}) {
    final playlist = LocalPlaylist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      tracks: [if (first != null) first],
    );
    _savePlaylists([playlist, ...state.playlists]);
    return playlist;
  }

  void deletePlaylist(String playlistId) => _savePlaylists(
        state.playlists.where((playlist) => playlist.id != playlistId).toList(),
      );

  /// Does nothing when the track is already in the playlist.
  void addToPlaylist(String playlistId, Track track) => _updatePlaylist(
        playlistId,
        (playlist) => playlist.contains(track.id)
            ? playlist
            : playlist.copyWith(tracks: [...playlist.tracks, track]),
      );

  void removeFromPlaylist(String playlistId, String trackId) => _updatePlaylist(
        playlistId,
        (playlist) => playlist.copyWith(
          tracks: playlist.tracks.where((track) => track.id != trackId).toList(),
        ),
      );

  void _updatePlaylist(String playlistId, LocalPlaylist Function(LocalPlaylist) update) =>
      _savePlaylists([
        for (final playlist in state.playlists)
          playlist.id == playlistId ? update(playlist) : playlist,
      ]);

  void _savePlaylists(List<LocalPlaylist> playlists) {
    emit(state.copyWith(playlists: playlists));
    _store.writePlaylists(playlists);
  }
}

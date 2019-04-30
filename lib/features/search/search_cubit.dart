import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_value.dart';
import '../../data/audius_api.dart';
import '../../data/models/artist.dart';
import '../../data/models/playlist.dart';
import '../../data/models/track.dart';

class SearchResults extends Equatable {
  const SearchResults({
    this.tracks = const [],
    this.artists = const [],
    this.playlists = const [],
  });

  final List<Track> tracks;
  final List<Artist> artists;
  final List<Playlist> playlists;

  @override
  List<Object?> get props => [tracks, artists, playlists];
}

class SearchState extends Equatable {
  const SearchState({this.query = '', this.results});

  final String query;

  /// Null until the user has typed something to search for.
  final Async<SearchResults>? results;

  @override
  List<Object?> get props => [query, results];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._api, {this.debounce = const Duration(milliseconds: 400)})
      : super(const SearchState());

  final AudiusApi _api;

  /// How long to wait after the last keystroke before searching.
  final Duration debounce;

  Timer? _timer;

  void queryChanged(String text) {
    final query = text.trim();
    if (query == state.query) return;
    _timer?.cancel();
    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(SearchState(query: query, results: const AsyncLoading()));
    _timer = Timer(debounce, () => _search(query));
  }

  /// Runs the current query again, after an error.
  Future<void> retry() {
    emit(SearchState(query: state.query, results: const AsyncLoading()));
    return _search(state.query);
  }

  Future<void> _search(String query) async {
    Async<SearchResults> results;
    try {
      final tracks = _api.searchTracks(query);
      final artists = _api.searchArtists(query);
      final playlists = _api.searchPlaylists(query);
      await Future.wait([tracks, artists, playlists]);
      results = AsyncData(SearchResults(
        tracks: await tracks,
        artists: await artists,
        playlists: await playlists,
      ));
    } on ApiException catch (error) {
      results = AsyncFailure(error.message);
    }
    // The user may have typed something else while this was loading.
    if (isClosed || query != state.query) return;
    emit(SearchState(query: query, results: results));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

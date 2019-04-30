import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_value.dart';
import '../../data/audius_api.dart';
import '../../data/models/playlist.dart';
import '../../data/models/track.dart';

/// Genre names as the Audius API expects them.
const trendingGenres = [
  'Electronic',
  'Hip-Hop/Rap',
  'Pop',
  'Rock',
  'Lo-Fi',
  'House',
  'Techno',
  'R&B/Soul',
  'Jazz',
  'Ambient',
  'Alternative',
  'Classical',
];

class HomeState extends Equatable {
  const HomeState({
    this.genre,
    this.range = TrendingRange.week,
    this.tracks = const AsyncLoading(),
    this.playlists = const AsyncLoading(),
  });

  /// Null means every genre.
  final String? genre;
  final TrendingRange range;
  final Async<List<Track>> tracks;
  final Async<List<Playlist>> playlists;

  HomeState copyWith({
    String? Function()? genre,
    TrendingRange? range,
    Async<List<Track>>? tracks,
    Async<List<Playlist>>? playlists,
  }) =>
      HomeState(
        genre: genre != null ? genre() : this.genre,
        range: range ?? this.range,
        tracks: tracks ?? this.tracks,
        playlists: playlists ?? this.playlists,
      );

  @override
  List<Object?> get props => [genre, range, tracks, playlists];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._api) : super(const HomeState());

  final AudiusApi _api;

  /// Identifies the latest track request, so an older answer is ignored.
  int _tracksRequest = 0;

  Future<void> load() => Future.wait([_loadTracks(), _loadPlaylists()]);

  Future<void> selectGenre(String? genre) {
    emit(state.copyWith(genre: () => genre));
    return _loadTracks();
  }

  Future<void> selectRange(TrendingRange range) {
    emit(state.copyWith(range: range));
    return _loadTracks();
  }

  Future<void> _loadTracks() async {
    final request = ++_tracksRequest;
    emit(state.copyWith(tracks: const AsyncLoading()));
    try {
      final tracks = await _api.trendingTracks(genre: state.genre, range: state.range);
      if (request != _tracksRequest || isClosed) return;
      emit(state.copyWith(tracks: AsyncData(tracks)));
    } on ApiException catch (error) {
      if (request != _tracksRequest || isClosed) return;
      emit(state.copyWith(tracks: AsyncFailure(error.message)));
    }
  }

  Future<void> _loadPlaylists() async {
    emit(state.copyWith(playlists: const AsyncLoading()));
    try {
      final playlists = await _api.trendingPlaylists();
      if (!isClosed) emit(state.copyWith(playlists: AsyncData(playlists)));
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(playlists: AsyncFailure(error.message)));
    }
  }
}

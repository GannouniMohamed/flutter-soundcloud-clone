import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/track.dart';
import 'audio_engine.dart';

part 'player_state.dart';

/// Owns the play queue and drives the [AudioEngine].
class PlayerCubit extends Cubit<PlayerState> {
  PlayerCubit({
    required AudioEngine engine,
    required Uri Function(Track) streamUri,
    void Function(Track)? onTrackStarted,
    Random? random,
  })  : _engine = engine,
        _streamUri = streamUri,
        _onTrackStarted = onTrackStarted,
        _random = random ?? Random(),
        super(const PlayerState()) {
    _subscriptions = [
      engine.playing.listen((playing) => _emit(state.copyWith(isPlaying: playing))),
      engine.buffering.listen((buffering) => _emit(state.copyWith(isBuffering: buffering))),
      engine.position.listen((position) => _emit(state.copyWith(position: position))),
      engine.duration.listen((duration) {
        if (duration != null) _emit(state.copyWith(duration: duration));
      }),
      engine.completed.listen((_) => _onCompleted()),
    ];
  }

  /// Pressing "previous" after this point restarts the track instead.
  static const _restartThreshold = Duration(seconds: 3);

  final AudioEngine _engine;
  final Uri Function(Track) _streamUri;
  final void Function(Track)? _onTrackStarted;
  final Random _random;
  late final List<StreamSubscription<void>> _subscriptions;

  /// Identifies the latest load, so a slow earlier one cannot overwrite it.
  int _loadId = 0;

  /// Replaces the queue with [tracks] and starts playing at [startIndex].
  Future<void> playQueue(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    _emit(state.copyWith(queue: List.unmodifiable(tracks)));
    await playAt(startIndex);
  }

  Future<void> playAt(int index) async {
    if (index < 0 || index >= state.queue.length) return;
    final loadId = ++_loadId;
    final track = state.queue[index];
    _emit(state.copyWith(
      index: index,
      isBuffering: true,
      position: Duration.zero,
      duration: track.duration,
      error: () => null,
    ));
    try {
      await _engine.load(_streamUri(track));
      if (loadId != _loadId) return;
      _onTrackStarted?.call(track);
      await _engine.play();
    } on Object {
      if (loadId != _loadId) return;
      _emit(state.copyWith(
        isBuffering: false,
        isPlaying: false,
        error: () => 'Could not play "${track.title}".',
      ));
    }
  }

  Future<void> togglePlay() async {
    if (state.current == null) return;
    if (state.error != null) return playAt(state.index);
    return state.isPlaying ? _engine.pause() : _engine.play();
  }

  Future<void> next() async {
    final index = _nextIndex(wrap: true);
    if (index != null) await playAt(index);
  }

  Future<void> previous() async {
    if (state.current == null) return;
    if (state.position > _restartThreshold || state.index == 0) {
      return _engine.seek(Duration.zero);
    }
    await playAt(state.index - 1);
  }

  Future<void> seek(Duration position) => _engine.seek(position);

  void toggleShuffle() => _emit(state.copyWith(shuffle: !state.shuffle));

  void cycleRepeat() {
    const modes = RepeatMode.values;
    _emit(state.copyWith(repeat: modes[(state.repeat.index + 1) % modes.length]));
  }

  Future<void> _onCompleted() async {
    if (state.repeat == RepeatMode.one) {
      await _engine.seek(Duration.zero);
      return _engine.play();
    }
    final index = _nextIndex(wrap: state.repeat == RepeatMode.all);
    if (index != null) return playAt(index);
    await _engine.pause();
    await _engine.seek(Duration.zero);
  }

  /// The track to play after the current one, or null at the end of the queue.
  int? _nextIndex({required bool wrap}) {
    final length = state.queue.length;
    if (length == 0) return null;
    if (state.shuffle && length > 1) {
      // Pick among the other tracks so the same one never plays twice in a row.
      final offset = 1 + _random.nextInt(length - 1);
      return (state.index + offset) % length;
    }
    if (state.index < length - 1) return state.index + 1;
    return wrap ? 0 : null;
  }

  void _emit(PlayerState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _engine.dispose();
    return super.close();
  }
}

import 'dart:async';

import 'package:tunedrift/player/audio_engine.dart';

/// An [AudioEngine] that plays nothing and records what it was asked to do.
class FakeAudioEngine implements AudioEngine {
  final _playing = StreamController<bool>.broadcast(sync: true);
  final _buffering = StreamController<bool>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _duration = StreamController<Duration?>.broadcast(sync: true);
  final _completed = StreamController<void>.broadcast(sync: true);

  final loaded = <Uri>[];

  /// When set, the next [load] throws it.
  Object? loadError;

  @override
  Stream<bool> get playing => _playing.stream;
  @override
  Stream<bool> get buffering => _buffering.stream;
  @override
  Stream<Duration> get position => _position.stream;
  @override
  Stream<Duration?> get duration => _duration.stream;
  @override
  Stream<void> get completed => _completed.stream;

  /// Simulates the current track reaching its end.
  void finishTrack() => _completed.add(null);

  void moveTo(Duration position) => _position.add(position);

  @override
  Future<void> load(Uri uri) async {
    if (loadError case final error?) {
      loadError = null;
      throw error;
    }
    loaded.add(uri);
    _buffering.add(false);
    _position.add(Duration.zero);
  }

  @override
  Future<void> play() async => _playing.add(true);

  @override
  Future<void> pause() async => _playing.add(false);

  @override
  Future<void> seek(Duration position) async => _position.add(position);

  @override
  Future<void> dispose() async {}
}

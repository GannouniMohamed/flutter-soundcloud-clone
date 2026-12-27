import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// The small part of an audio player the app relies on.
///
/// Kept behind an interface so the player logic can be tested without audio.
abstract interface class AudioEngine {
  Stream<bool> get playing;
  Stream<bool> get buffering;
  Stream<Duration> get position;
  Stream<Duration?> get duration;

  /// Emits each time the loaded track reaches its end.
  Stream<void> get completed;

  Future<void> load(Uri uri);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> dispose();
}

class JustAudioEngine implements AudioEngine {
  final AudioPlayer _player = AudioPlayer();

  @override
  Stream<bool> get playing => _player.playingStream;

  @override
  Stream<bool> get buffering => _player.processingStateStream
      .map((state) => state == ProcessingState.loading || state == ProcessingState.buffering)
      .distinct();

  @override
  Stream<Duration> get position => _player.positionStream;

  @override
  Stream<Duration?> get duration => _player.durationStream;

  @override
  Stream<void> get completed => _player.processingStateStream
      .where((state) => state == ProcessingState.completed)
      .map((_) {});

  @override
  Future<void> load(Uri uri) => _player.setAudioSource(AudioSource.uri(uri));

  /// `AudioPlayer.play` only completes when playback stops, so it is not awaited.
  @override
  Future<void> play() async => unawaited(_player.play());

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> dispose() => _player.dispose();
}

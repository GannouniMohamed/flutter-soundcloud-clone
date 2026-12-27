part of 'player_cubit.dart';

enum RepeatMode { off, all, one }

class PlayerState extends Equatable {
  const PlayerState({
    this.queue = const [],
    this.index = 0,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.shuffle = false,
    this.repeat = RepeatMode.off,
    this.error,
  });

  final List<Track> queue;
  final int index;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final bool shuffle;
  final RepeatMode repeat;

  /// Set when the current track failed to load.
  final String? error;

  Track? get current => queue.isEmpty ? null : queue[index];

  /// Progress through the current track, from 0 to 1.
  double get progress {
    if (duration <= Duration.zero) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1).toDouble();
  }

  PlayerState copyWith({
    List<Track>? queue,
    int? index,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    bool? shuffle,
    RepeatMode? repeat,
    String? Function()? error,
  }) =>
      PlayerState(
        queue: queue ?? this.queue,
        index: index ?? this.index,
        isPlaying: isPlaying ?? this.isPlaying,
        isBuffering: isBuffering ?? this.isBuffering,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        shuffle: shuffle ?? this.shuffle,
        repeat: repeat ?? this.repeat,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props =>
      [queue, index, isPlaying, isBuffering, position, duration, shuffle, repeat, error];
}

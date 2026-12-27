import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tunedrift/data/models/track.dart';
import 'package:tunedrift/player/player_cubit.dart';

import 'support/fake_audio_engine.dart';
import 'support/fixtures.dart';

void main() {
  late FakeAudioEngine engine;
  late List<Track> started;
  late PlayerCubit player;
  final queue = [track('a'), track('b'), track('c')];

  setUp(() {
    engine = FakeAudioEngine();
    started = [];
    player = PlayerCubit(
      engine: engine,
      streamUri: (track) => Uri.parse('https://stream.example/${track.id}'),
      onTrackStarted: started.add,
      random: Random(1),
    );
  });

  tearDown(() => player.close());

  test('playing a queue loads and starts the chosen track', () async {
    await player.playQueue(queue, startIndex: 1);

    expect(player.state.current?.id, 'b');
    expect(player.state.isPlaying, isTrue);
    expect(engine.loaded.single.toString(), 'https://stream.example/b');
    expect(started.single.id, 'b');
  });

  test('toggling pauses then resumes', () async {
    await player.playQueue(queue);

    await player.togglePlay();
    expect(player.state.isPlaying, isFalse);

    await player.togglePlay();
    expect(player.state.isPlaying, isTrue);
  });

  test('the next track starts when one ends, and playback stops after the last', () async {
    await player.playQueue(queue, startIndex: 1);

    engine.finishTrack();
    await pumpEventQueue();
    expect(player.state.current?.id, 'c');

    engine.finishTrack();
    await pumpEventQueue();
    expect(player.state.current?.id, 'c');
    expect(player.state.isPlaying, isFalse);
  });

  test('repeat queue goes back to the first track after the last', () async {
    await player.playQueue(queue, startIndex: 2);
    player.cycleRepeat();
    expect(player.state.repeat, RepeatMode.all);

    engine.finishTrack();
    await pumpEventQueue();

    expect(player.state.current?.id, 'a');
  });

  test('repeat track replays the same track', () async {
    await player.playQueue(queue);
    player
      ..cycleRepeat()
      ..cycleRepeat();
    expect(player.state.repeat, RepeatMode.one);

    engine.finishTrack();
    await pumpEventQueue();

    expect(player.state.current?.id, 'a');
    expect(engine.loaded, hasLength(1));
    expect(player.state.isPlaying, isTrue);
  });

  test('pressing next on the last track wraps to the first', () async {
    await player.playQueue(queue, startIndex: 2);

    await player.next();

    expect(player.state.current?.id, 'a');
  });

  test('previous restarts the track once it has played for a while', () async {
    await player.playQueue(queue, startIndex: 1);
    engine.moveTo(const Duration(seconds: 10));

    await player.previous();
    expect(player.state.current?.id, 'b');
    expect(player.state.position, Duration.zero);

    await player.previous();
    expect(player.state.current?.id, 'a');
  });

  test('shuffle never picks the track that is already playing', () async {
    await player.playQueue(queue);
    player.toggleShuffle();

    for (var i = 0; i < 20; i++) {
      final before = player.state.index;
      await player.next();
      expect(player.state.index, isNot(before));
    }
  });

  test('a track that fails to load reports an error, and toggling retries it', () async {
    engine.loadError = Exception('404');

    await player.playQueue(queue);
    expect(player.state.error, contains('Song'));
    expect(player.state.isPlaying, isFalse);
    expect(started, isEmpty);

    await player.togglePlay();
    expect(player.state.error, isNull);
    expect(player.state.isPlaying, isTrue);
  });

  test('progress is the share of the track already played', () async {
    await player.playQueue(queue);
    engine.moveTo(const Duration(seconds: 45));

    expect(player.state.progress, 0.25);
  });
}

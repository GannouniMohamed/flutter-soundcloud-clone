import 'package:flutter_test/flutter_test.dart';
import 'package:tunedrift/core/format.dart';
import 'package:tunedrift/data/models/image_set.dart';
import 'package:tunedrift/data/models/track.dart';

import 'support/fixtures.dart';

void main() {
  group('Track', () {
    test('reads the fields of an API track', () {
      final parsed = Track.fromJson(trackJson('t1', title: 'Night Drive'));

      expect(parsed.id, 't1');
      expect(parsed.title, 'Night Drive');
      expect(parsed.duration, const Duration(seconds: 185));
      expect(parsed.playCount, 1200);
      expect(parsed.artist.name, 'DJ Test');
      expect(parsed.artist.isVerified, isTrue);
      expect(parsed.artwork.medium, 'https://node.example/content/abc/480x480.jpg');
    });

    test('survives being saved and read back', () {
      final original = Track.fromJson(trackJson('t1'));
      final restored = Track.fromJson(original.toJson());

      expect(restored.title, original.title);
      expect(restored.duration, original.duration);
      expect(restored.artist.followerCount, 96);
      expect(restored.artwork, original.artwork);
    });

    test('a gated track is not playable', () {
      expect(Track.isPlayable(trackJson('t1')), isTrue);
      expect(Track.isPlayable(trackJson('t1', streamable: false)), isFalse);
    });
  });

  group('ImageSet', () {
    test('offers the same image on each mirror host after the main one', () {
      final artwork = Track.fromJson(trackJson('t1')).artwork;

      expect(artwork.candidates(ImageQuality.small), [
        'https://node.example/content/abc/150x150.jpg',
        'https://mirror.example/content/abc/150x150.jpg',
      ]);
    });

    test('has no candidates when there is no image', () {
      expect(const ImageSet.empty().candidates(ImageQuality.large), isEmpty);
    });
  });

  group('formatting', () {
    test('durations', () {
      expect(formatDuration(const Duration(seconds: 7)), '0:07');
      expect(formatDuration(const Duration(minutes: 3, seconds: 5)), '3:05');
      expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 45)), '1:02:45');
    });

    test('counts', () {
      expect(formatCount(950), '950');
      expect(formatCount(1200), '1.2K');
      expect(formatCount(2000), '2K');
      expect(formatCount(3400000), '3.4M');
    });
  });
}

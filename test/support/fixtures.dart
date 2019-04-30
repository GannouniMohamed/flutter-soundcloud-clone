import 'package:tunedrift/data/models/artist.dart';
import 'package:tunedrift/data/models/track.dart';

/// A track as the Audius API returns it, trimmed to the fields the app reads.
Map<String, dynamic> trackJson(String id, {String title = 'Song', bool streamable = true}) => {
      'id': id,
      'title': title,
      'duration': 185,
      'genre': 'Electronic',
      'play_count': 1200,
      'favorite_count': 40,
      'is_streamable': streamable,
      'access': {'stream': streamable, 'download': false},
      'artwork': {
        '150x150': 'https://node.example/content/abc/150x150.jpg',
        '480x480': 'https://node.example/content/abc/480x480.jpg',
        '1000x1000': 'https://node.example/content/abc/1000x1000.jpg',
        'mirrors': ['https://mirror.example'],
      },
      'user': {
        'id': 'artist-$id',
        'handle': 'dj',
        'name': 'DJ Test',
        'is_verified': true,
        'follower_count': 96,
        'track_count': 57,
      },
    };

Track track(String id, {String title = 'Song'}) => Track(
      id: id,
      title: title,
      artist: const Artist(id: 'artist', handle: 'dj', name: 'DJ Test'),
      duration: const Duration(minutes: 3),
    );

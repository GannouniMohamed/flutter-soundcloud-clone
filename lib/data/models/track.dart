import 'package:equatable/equatable.dart';

import 'artist.dart';
import 'image_set.dart';

class Track extends Equatable {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    this.genre,
    this.playCount = 0,
    this.favoriteCount = 0,
    this.artwork = const ImageSet.empty(),
  });

  factory Track.fromJson(Map<String, dynamic> json) => Track(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Untitled',
        artist: Artist.fromJson(json['user'] as Map<String, dynamic>),
        duration: Duration(seconds: (json['duration'] as num?)?.toInt() ?? 0),
        genre: json['genre'] as String?,
        playCount: (json['play_count'] as num?)?.toInt() ?? 0,
        favoriteCount: (json['favorite_count'] as num?)?.toInt() ?? 0,
        artwork: ImageSet.fromArtworkJson(json['artwork']),
      );

  /// Whether the API allows this track to be streamed without paying.
  static bool isPlayable(Map<String, dynamic> json) {
    final access = json['access'];
    return json['is_streamable'] != false &&
        json['is_stream_gated'] != true &&
        json['is_delete'] != true &&
        (access is! Map || access['stream'] != false);
  }

  final String id;
  final String title;
  final Artist artist;
  final Duration duration;
  final String? genre;
  final int playCount;
  final int favoriteCount;
  final ImageSet artwork;

  /// Same shape as the API, so [Track.fromJson] reads it back.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'user': artist.toJson(),
        'duration': duration.inSeconds,
        'genre': genre,
        'play_count': playCount,
        'favorite_count': favoriteCount,
        'artwork': artwork.toArtworkJson(),
      };

  @override
  List<Object?> get props => [id];
}

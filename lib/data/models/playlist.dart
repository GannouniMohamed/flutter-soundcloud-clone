import 'package:equatable/equatable.dart';

import 'artist.dart';
import 'image_set.dart';

/// A playlist or album published on Audius.
class Playlist extends Equatable {
  const Playlist({
    required this.id,
    required this.name,
    required this.owner,
    this.description,
    this.trackCount = 0,
    this.isAlbum = false,
    this.artwork = const ImageSet.empty(),
  });

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
        id: json['id'] as String,
        name: json['playlist_name'] as String? ?? 'Untitled playlist',
        owner: Artist.fromJson(json['user'] as Map<String, dynamic>),
        description: json['description'] as String?,
        trackCount: (json['track_count'] as num?)?.toInt() ?? 0,
        isAlbum: json['is_album'] as bool? ?? false,
        artwork: ImageSet.fromArtworkJson(json['artwork']),
      );

  final String id;
  final String name;
  final Artist owner;
  final String? description;
  final int trackCount;
  final bool isAlbum;
  final ImageSet artwork;

  @override
  List<Object?> get props => [id];
}

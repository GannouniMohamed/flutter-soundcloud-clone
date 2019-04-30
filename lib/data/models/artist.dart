import 'package:equatable/equatable.dart';

import 'image_set.dart';

class Artist extends Equatable {
  const Artist({
    required this.id,
    required this.handle,
    required this.name,
    this.bio,
    this.location,
    this.isVerified = false,
    this.followerCount = 0,
    this.trackCount = 0,
    this.picture = const ImageSet.empty(),
    this.cover = const ImageSet.empty(),
  });

  factory Artist.fromJson(Map<String, dynamic> json) => Artist(
        id: json['id'] as String,
        handle: json['handle'] as String? ?? '',
        name: json['name'] as String? ?? 'Unknown artist',
        bio: json['bio'] as String?,
        location: json['location'] as String?,
        isVerified: json['is_verified'] as bool? ?? false,
        followerCount: (json['follower_count'] as num?)?.toInt() ?? 0,
        trackCount: (json['track_count'] as num?)?.toInt() ?? 0,
        picture: ImageSet.fromArtworkJson(json['profile_picture']),
        cover: ImageSet.fromCoverJson(json['cover_photo']),
      );

  final String id;
  final String handle;
  final String name;
  final String? bio;
  final String? location;
  final bool isVerified;
  final int followerCount;
  final int trackCount;
  final ImageSet picture;
  final ImageSet cover;

  /// Same shape as the API, so [Artist.fromJson] reads it back.
  Map<String, dynamic> toJson() => {
        'id': id,
        'handle': handle,
        'name': name,
        'bio': bio,
        'location': location,
        'is_verified': isVerified,
        'follower_count': followerCount,
        'track_count': trackCount,
        'profile_picture': picture.toArtworkJson(),
        'cover_photo': cover.toCoverJson(),
      };

  @override
  List<Object?> get props => [id];
}

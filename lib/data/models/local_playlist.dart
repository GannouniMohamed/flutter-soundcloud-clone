import 'package:equatable/equatable.dart';

import 'track.dart';

/// A playlist the user created on this device.
class LocalPlaylist extends Equatable {
  const LocalPlaylist({required this.id, required this.name, this.tracks = const []});

  factory LocalPlaylist.fromJson(Map<String, dynamic> json) => LocalPlaylist(
        id: json['id'] as String,
        name: json['name'] as String,
        tracks: [
          for (final track in json['tracks'] as List)
            Track.fromJson(track as Map<String, dynamic>),
        ],
      );

  final String id;
  final String name;
  final List<Track> tracks;

  bool contains(String trackId) => tracks.any((track) => track.id == trackId);

  LocalPlaylist copyWith({String? name, List<Track>? tracks}) =>
      LocalPlaylist(id: id, name: name ?? this.name, tracks: tracks ?? this.tracks);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tracks': [for (final track in tracks) track.toJson()],
      };

  @override
  List<Object?> get props => [id, name, tracks];
}

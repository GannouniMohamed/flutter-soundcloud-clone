import 'package:equatable/equatable.dart';

enum ImageQuality { small, medium, large }

/// An image served in several sizes, with mirror hosts to fall back on.
///
/// Audius content nodes go down from time to time, so every image comes with
/// a list of other hosts that serve the same path.
class ImageSet extends Equatable {
  const ImageSet({this.small, this.medium, this.large, this.mirrors = const []});

  const ImageSet.empty() : this();

  /// Parses a square artwork object (`150x150`, `480x480`, `1000x1000`).
  factory ImageSet.fromArtworkJson(Object? json) =>
      ImageSet._fromJson(json, '150x150', '480x480', '1000x1000');

  /// Parses a cover photo object (`640x`, `2000x`).
  factory ImageSet.fromCoverJson(Object? json) =>
      ImageSet._fromJson(json, '640x', '640x', '2000x');

  factory ImageSet._fromJson(
    Object? json,
    String smallKey,
    String mediumKey,
    String largeKey,
  ) {
    if (json is! Map) return const ImageSet.empty();
    final mirrors = json['mirrors'];
    return ImageSet(
      small: json[smallKey] as String?,
      medium: json[mediumKey] as String?,
      large: json[largeKey] as String?,
      mirrors: mirrors is List ? mirrors.whereType<String>().toList() : const [],
    );
  }

  final String? small;
  final String? medium;
  final String? large;
  final List<String> mirrors;

  Map<String, dynamic> toArtworkJson() => {
        '150x150': small,
        '480x480': medium,
        '1000x1000': large,
        'mirrors': mirrors,
      };

  Map<String, dynamic> toCoverJson() => {
        '640x': medium ?? small,
        '2000x': large,
        'mirrors': mirrors,
      };

  /// The URLs to try, in order: the main host first, then each mirror.
  List<String> candidates(ImageQuality quality) {
    final url = switch (quality) {
      ImageQuality.small => small ?? medium ?? large,
      ImageQuality.medium => medium ?? large ?? small,
      ImageQuality.large => large ?? medium ?? small,
    };
    if (url == null) return const [];
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) return [url];
    return [
      url,
      for (final mirror in mirrors)
        if (Uri.tryParse(mirror) case final host? when host.hasAuthority)
          uri.replace(scheme: host.scheme, host: host.host, port: host.port).toString(),
    ];
  }

  @override
  List<Object?> get props => [small, medium, large, mirrors];
}

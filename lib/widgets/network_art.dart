import 'package:flutter/material.dart';

import '../data/models/image_set.dart';

/// Artwork loaded from the network, with a placeholder while it is missing.
///
/// When the main host fails, the image is retried on its mirror hosts.
class NetworkArt extends StatefulWidget {
  const NetworkArt({
    super.key,
    required this.image,
    this.size,
    this.radius = 6,
    this.quality = ImageQuality.small,
    this.icon = Icons.music_note,
  });

  final ImageSet image;

  /// Width and height. Null lets the parent decide the size.
  final double? size;
  final double radius;
  final ImageQuality quality;

  /// Shown when there is no image to display.
  final IconData icon;

  @override
  State<NetworkArt> createState() => _NetworkArtState();
}

class _NetworkArtState extends State<NetworkArt> {
  static const _maxAttempts = 3;

  late List<String> _urls = widget.image.candidates(widget.quality);
  int _attempt = 0;

  @override
  void didUpdateWidget(NetworkArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image || oldWidget.quality != widget.quality) {
      _urls = widget.image.candidates(widget.quality);
      _attempt = 0;
    }
  }

  void _tryNextHost() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _attempt++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(widget.icon, color: colors.onSurfaceVariant, size: (widget.size ?? 48) / 2),
      ),
    );
    final hasUrl = _attempt < _urls.length && _attempt < _maxAttempts;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: !hasUrl
            ? placeholder
            : Image.network(
                _urls[_attempt],
                key: ValueKey(_urls[_attempt]),
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, wasSync) =>
                    frame == null && !wasSync ? placeholder : child,
                errorBuilder: (context, error, stackTrace) {
                  _tryNextHost();
                  return placeholder;
                },
              ),
      ),
    );
  }
}

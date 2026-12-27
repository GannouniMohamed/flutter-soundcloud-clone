import 'package:flutter/material.dart';

import '../data/models/image_set.dart';
import '../data/models/playlist.dart';
import '../features/playlist/playlist_page.dart';
import 'network_art.dart';

/// A square playlist cover with its name, for horizontal carousels.
class PlaylistCard extends StatelessWidget {
  const PlaylistCard({super.key, required this.playlist});

  static const width = 140.0;

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).push(PlaylistPage.route(playlist)),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetworkArt(
              image: playlist.artwork,
              size: width,
              radius: 8,
              quality: ImageQuality.medium,
              icon: Icons.queue_music,
            ),
            const SizedBox(height: 8),
            Text(
              playlist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              playlist.owner.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

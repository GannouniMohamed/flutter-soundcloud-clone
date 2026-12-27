import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/local_playlist.dart';
import '../../widgets/collection_header.dart';
import '../../widgets/status_views.dart';
import '../../widgets/track_menu.dart';
import '../../widgets/track_tile.dart';
import 'library_cubit.dart';

/// A playlist the user created on this device.
class LocalPlaylistPage extends StatelessWidget {
  const LocalPlaylistPage({super.key, required this.playlistId});

  final String playlistId;

  static Route<void> route(String playlistId) => MaterialPageRoute(
        builder: (context) => LocalPlaylistPage(playlistId: playlistId),
      );

  Future<void> _confirmDelete(BuildContext context, LocalPlaylist playlist) async {
    final library = context.read<LibraryCubit>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${playlist.name}"?'),
        content: const Text('The playlist is removed from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    navigator.pop();
    library.deletePlaylist(playlist.id);
  }

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryCubit>();
    final playlist = context.select<LibraryCubit, LocalPlaylist?>(
      (cubit) => cubit.state.playlists.firstWhereOrNull((item) => item.id == playlistId),
    );
    // The playlist was just deleted and this page is closing.
    if (playlist == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete playlist',
            onPressed: () => _confirmDelete(context, playlist),
          ),
        ],
      ),
      body: playlist.tracks.isEmpty
          ? const MessageView(
              icon: Icons.queue_music,
              message: 'This playlist is empty.\nAdd tracks from their "more" menu.',
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: PlayButtons(tracks: playlist.tracks)),
                TrackSliverList(
                  tracks: playlist.tracks,
                  extraActions: (track) => [
                    TrackAction(
                      icon: Icons.remove_circle_outline,
                      label: 'Remove from this playlist',
                      onSelected: () => library.removeFromPlaylist(playlist.id, track.id),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

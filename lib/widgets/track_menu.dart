import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/track.dart';
import '../features/artist/artist_page.dart';
import '../features/library/library_cubit.dart';
import 'network_art.dart';

/// An extra entry in a track's "more" menu.
class TrackAction {
  const TrackAction({required this.icon, required this.label, required this.onSelected});

  final IconData icon;
  final String label;
  final VoidCallback onSelected;
}

/// Opens the bottom sheet of actions for [track].
///
/// [showArtistLink] is off where the artist page cannot be opened in place.
Future<void> showTrackMenu(
  BuildContext context,
  Track track, {
  List<TrackAction> extraActions = const [],
  bool showArtistLink = true,
}) {
  final library = context.read<LibraryCubit>();
  final navigator = Navigator.of(context);
  final isLiked = library.state.isLiked(track.id);

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      void close() => Navigator.of(sheetContext).pop();
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: NetworkArt(image: track.artwork, size: 48),
                title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(track.artist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const Divider(),
              ListTile(
                leading: Icon(isLiked ? Icons.favorite : Icons.favorite_border),
                title: Text(isLiked ? 'Remove from likes' : 'Like'),
                onTap: () {
                  library.toggleLike(track);
                  close();
                },
              ),
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Add to playlist'),
                onTap: () {
                  close();
                  showAddToPlaylistSheet(context, track);
                },
              ),
              if (showArtistLink)
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Go to artist'),
                  onTap: () {
                    close();
                    navigator.push(ArtistPage.route(track.artist));
                  },
                ),
              for (final action in extraActions)
                ListTile(
                  leading: Icon(action.icon),
                  title: Text(action.label),
                  onTap: () {
                    close();
                    action.onSelected();
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Lets the user pick one of their playlists, or create one, for [track].
Future<void> showAddToPlaylistSheet(BuildContext context, Track track) {
  final library = context.read<LibraryCubit>();
  final messenger = ScaffoldMessenger.of(context);

  void confirm(String playlistName) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('Added to "$playlistName"')));

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('New playlist'),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final name = await showPlaylistNameDialog(context);
                if (name == null) return;
                library.createPlaylist(name, first: track);
                confirm(name);
              },
            ),
            for (final playlist in library.state.playlists)
              ListTile(
                leading: const Icon(Icons.queue_music),
                title: Text(playlist.name),
                subtitle: Text(
                  playlist.contains(track.id) ? 'Already added' : '${playlist.tracks.length} tracks',
                ),
                enabled: !playlist.contains(track.id),
                onTap: () {
                  library.addToPlaylist(playlist.id, track);
                  Navigator.of(sheetContext).pop();
                  confirm(playlist.name);
                },
              ),
          ],
        ),
      ),
    ),
  );
}

/// Asks for a playlist name. Returns null when cancelled or left empty.
Future<String?> showPlaylistNameDialog(BuildContext context) async {
  final controller = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('New playlist'),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Playlist name'),
        onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(controller.text),
          child: const Text('Create'),
        ),
      ],
    ),
  );
  controller.dispose();
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

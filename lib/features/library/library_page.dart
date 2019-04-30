import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/local_playlist.dart';
import '../../data/models/track.dart';
import '../../widgets/status_views.dart';
import '../../widgets/track_menu.dart';
import '../../widgets/track_tile.dart';
import 'library_cubit.dart';
import 'local_playlist_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Likes'), Tab(text: 'Playlists'), Tab(text: 'History')],
          ),
        ),
        body: BlocBuilder<LibraryCubit, LibraryState>(
          builder: (context, state) => TabBarView(
            children: [
              _TrackTab(
                tracks: state.likes,
                emptyIcon: Icons.favorite_border,
                emptyMessage: 'Tracks you like will show up here.',
              ),
              _PlaylistsTab(playlists: state.playlists),
              _TrackTab(
                tracks: state.recents,
                emptyIcon: Icons.history,
                emptyMessage: 'Tracks you play will show up here.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackTab extends StatelessWidget {
  const _TrackTab({required this.tracks, required this.emptyIcon, required this.emptyMessage});

  final List<Track> tracks;
  final IconData emptyIcon;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) => tracks.isEmpty
      ? MessageView(icon: emptyIcon, message: emptyMessage)
      : ListView.builder(
          itemCount: tracks.length,
          itemBuilder: (context, index) => TrackTile(queue: tracks, index: index),
        );
}

class _PlaylistsTab extends StatelessWidget {
  const _PlaylistsTab({required this.playlists});

  final List<LocalPlaylist> playlists;

  Future<void> _create(BuildContext context) async {
    final library = context.read<LibraryCubit>();
    final name = await showPlaylistNameDialog(context);
    if (name != null) library.createPlaylist(name);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.add)),
          title: const Text('New playlist'),
          onTap: () => _create(context),
        ),
        for (final playlist in playlists)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.queue_music)),
            title: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${playlist.tracks.length} tracks'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(LocalPlaylistPage.route(playlist.id)),
          ),
      ],
    );
  }
}

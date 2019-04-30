import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_value.dart';
import '../../core/format.dart';
import '../../data/models/artist.dart';
import '../../data/models/playlist.dart';
import '../../widgets/network_art.dart';
import '../../widgets/status_views.dart';
import '../../widgets/track_tile.dart';
import '../artist/artist_page.dart';
import '../playlist/playlist_page.dart';
import 'search_cubit.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: SearchBar(
            controller: _controller,
            hintText: 'Tracks, artists, playlists',
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: cubit.queryChanged,
            trailing: [
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Clear',
                onPressed: () {
                  _controller.clear();
                  cubit.queryChanged('');
                },
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [Tab(text: 'Tracks'), Tab(text: 'Artists'), Tab(text: 'Playlists')],
          ),
        ),
        body: BlocBuilder<SearchCubit, SearchState>(
          builder: (context, state) => switch (state.results) {
            null => const MessageView(
                icon: Icons.search,
                message: 'Search millions of free tracks.',
              ),
            AsyncLoading() => const LoadingView(),
            AsyncFailure(:final message) =>
              MessageView.error(message: message, onRetry: cubit.retry),
            AsyncData(:final value) => TabBarView(
                children: [
                  _ResultList(
                    count: value.tracks.length,
                    itemBuilder: (context, index) => TrackTile(queue: value.tracks, index: index),
                  ),
                  _ResultList(
                    count: value.artists.length,
                    itemBuilder: (context, index) => _ArtistTile(artist: value.artists[index]),
                  ),
                  _ResultList(
                    count: value.playlists.length,
                    itemBuilder: (context, index) =>
                        _PlaylistTile(playlist: value.playlists[index]),
                  ),
                ],
              ),
          },
        ),
      ),
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({required this.count, required this.itemBuilder});

  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => count == 0
      ? const MessageView(icon: Icons.search_off, message: 'No results.')
      : ListView.builder(itemCount: count, itemBuilder: itemBuilder);
}

class _ArtistTile extends StatelessWidget {
  const _ArtistTile({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: NetworkArt(image: artist.picture, size: 48, radius: 24, icon: Icons.person),
        title: Text(artist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${formatCount(artist.followerCount)} followers'),
        onTap: () => Navigator.of(context).push(ArtistPage.route(artist)),
      );
}

class _PlaylistTile extends StatelessWidget {
  const _PlaylistTile({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: NetworkArt(image: playlist.artwork, size: 48, icon: Icons.queue_music),
        title: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${playlist.owner.name} · ${playlist.trackCount} tracks',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () => Navigator.of(context).push(PlaylistPage.route(playlist)),
      );
}

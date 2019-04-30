import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_value.dart';
import '../../core/fetch_cubit.dart';
import '../../data/audius_api.dart';
import '../../data/models/image_set.dart';
import '../../data/models/playlist.dart';
import '../../data/models/track.dart';
import '../../widgets/async_track_slivers.dart';
import '../../widgets/network_art.dart';
import '../artist/artist_page.dart';

typedef _TracksCubit = FetchCubit<List<Track>>;

/// A playlist or album published on Audius.
class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key, required this.playlist});

  final Playlist playlist;

  static Route<void> route(Playlist playlist) => MaterialPageRoute(
        builder: (context) => BlocProvider<_TracksCubit>(
          create: (context) =>
              FetchCubit(() => context.read<AudiusApi>().playlistTracks(playlist.id)),
          child: PlaylistPage(playlist: playlist),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(playlist.isAlbum ? 'Album' : 'Playlist')),
      body: BlocBuilder<_TracksCubit, Async<List<Track>>>(
        builder: (context, tracks) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    NetworkArt(
                      image: playlist.artwork,
                      size: 112,
                      radius: 8,
                      quality: ImageQuality.medium,
                      icon: Icons.queue_music,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            playlist.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () =>
                                Navigator.of(context).push(ArtistPage.route(playlist.owner)),
                            child: Text(
                              playlist.owner.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: theme.colorScheme.primary),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${playlist.trackCount} tracks',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...asyncTrackSlivers(
              tracks,
              onRetry: context.read<_TracksCubit>().load,
              emptyMessage: 'This playlist has no tracks to stream.',
            ),
          ],
        ),
      ),
    );
  }
}

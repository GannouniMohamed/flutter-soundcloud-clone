import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_value.dart';
import '../../core/fetch_cubit.dart';
import '../../core/format.dart';
import '../../data/audius_api.dart';
import '../../data/models/artist.dart';
import '../../data/models/image_set.dart';
import '../../data/models/track.dart';
import '../../widgets/async_track_slivers.dart';
import '../../widgets/network_art.dart';

typedef _TracksCubit = FetchCubit<List<Track>>;

class ArtistPage extends StatelessWidget {
  const ArtistPage({super.key, required this.artist});

  final Artist artist;

  static Route<void> route(Artist artist) => MaterialPageRoute(
        builder: (context) => BlocProvider<_TracksCubit>(
          create: (context) => FetchCubit(() => context.read<AudiusApi>().artistTracks(artist.id)),
          child: ArtistPage(artist: artist),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<_TracksCubit, Async<List<Track>>>(
        builder: (context, tracks) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 180,
              flexibleSpace: FlexibleSpaceBar(
                background: NetworkArt(
                  image: artist.cover,
                  radius: 0,
                  quality: ImageQuality.medium,
                  icon: Icons.landscape,
                ),
              ),
            ),
            SliverToBoxAdapter(child: _ArtistHeader(artist: artist)),
            ...asyncTrackSlivers(
              tracks,
              onRetry: context.read<_TracksCubit>().load,
              emptyMessage: 'This artist has no tracks to stream.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtistHeader extends StatelessWidget {
  const _ArtistHeader({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final bio = artist.bio?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NetworkArt(
                image: artist.picture,
                size: 72,
                radius: 36,
                quality: ImageQuality.medium,
                icon: Icons.person,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            artist.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (artist.isVerified) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.verified, size: 18, color: theme.colorScheme.primary),
                        ],
                      ],
                    ),
                    Text('@${artist.handle}', style: muted),
                    Text(
                      '${formatCount(artist.followerCount)} followers · '
                      '${formatCount(artist.trackCount)} tracks',
                      style: muted,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (bio.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(bio, maxLines: 4, overflow: TextOverflow.ellipsis, style: muted),
          ],
        ],
      ),
    );
  }
}

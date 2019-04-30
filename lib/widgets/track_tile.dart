import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/format.dart';
import '../data/models/track.dart';
import '../player/player_cubit.dart';
import 'network_art.dart';
import 'track_menu.dart';

/// One track in a list. Tapping it plays [queue] starting at [index].
class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.queue,
    required this.index,
    this.extraActions = const [],
  });

  final List<Track> queue;
  final int index;

  /// Added to the track's "more" menu, after the standard actions.
  final List<TrackAction> extraActions;

  @override
  Widget build(BuildContext context) {
    final track = queue[index];
    final theme = Theme.of(context);
    final isCurrent = context.select<PlayerCubit, bool>(
      (player) => player.state.current?.id == track.id,
    );
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: NetworkArt(image: track.artwork, size: 48),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isCurrent ? theme.colorScheme.primary : null,
        ),
      ),
      subtitle: Text(
        '${track.artist.name} · ${formatDuration(track.duration)} · '
        '${formatCount(track.playCount)} plays',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_vert),
        tooltip: 'More',
        onPressed: () => showTrackMenu(context, track, extraActions: extraActions),
      ),
      onTap: () => context.read<PlayerCubit>().playQueue(queue, startIndex: index),
    );
  }
}

/// A sliver list of [TrackTile]s that all share [tracks] as their queue.
class TrackSliverList extends StatelessWidget {
  const TrackSliverList({super.key, required this.tracks, this.extraActions});

  final List<Track> tracks;
  final List<TrackAction> Function(Track track)? extraActions;

  @override
  Widget build(BuildContext context) => SliverList.builder(
        itemCount: tracks.length,
        itemBuilder: (context, index) => TrackTile(
          queue: tracks,
          index: index,
          extraActions: extraActions?.call(tracks[index]) ?? const [],
        ),
      );
}

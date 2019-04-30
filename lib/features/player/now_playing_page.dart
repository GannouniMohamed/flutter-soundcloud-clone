import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../data/models/image_set.dart';
import '../../data/models/track.dart';
import '../../player/player_cubit.dart';
import '../../widgets/network_art.dart';
import '../../widgets/track_menu.dart';
import '../library/library_cubit.dart';
import 'mini_player.dart';

/// The full-screen player.
class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  static Route<void> route() => MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const NowPlayingPage(),
      );

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerCubit>();
    final theme = Theme.of(context);
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final track = state.current;
        if (track == null) return const Scaffold();
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.keyboard_arrow_down),
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Now playing',
              style: theme.textTheme.titleMedium,
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.queue_music),
                tooltip: 'Queue',
                onPressed: () => _showQueue(context),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                tooltip: 'More',
                onPressed: () => showTrackMenu(context, track, showArtistLink: false),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: NetworkArt(
                            image: track.artwork,
                            radius: 12,
                            quality: ImageQuality.large,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _TitleRow(track: track),
                  if (state.error case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
                    ),
                  const SizedBox(height: 8),
                  _SeekBar(
                    position: state.position,
                    duration: state.duration,
                    onSeek: player.seek,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shuffle),
                        tooltip: 'Shuffle',
                        isSelected: state.shuffle,
                        color: state.shuffle ? theme.colorScheme.primary : null,
                        onPressed: player.toggleShuffle,
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_previous),
                        iconSize: 36,
                        tooltip: 'Previous',
                        onPressed: player.previous,
                      ),
                      PlayPauseButton(
                        state: state,
                        onPressed: player.togglePlay,
                        size: 40,
                        filled: true,
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next),
                        iconSize: 36,
                        tooltip: 'Next',
                        onPressed: player.next,
                      ),
                      IconButton(
                        icon: Icon(
                          state.repeat == RepeatMode.one ? Icons.repeat_one : Icons.repeat,
                        ),
                        tooltip: switch (state.repeat) {
                          RepeatMode.off => 'Repeat: off',
                          RepeatMode.all => 'Repeat: queue',
                          RepeatMode.one => 'Repeat: track',
                        },
                        color: state.repeat == RepeatMode.off ? null : theme.colorScheme.primary,
                        onPressed: player.cycleRepeat,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showQueue(BuildContext context) {
    final player = context.read<PlayerCubit>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => BlocBuilder<PlayerCubit, PlayerState>(
        bloc: player,
        buildWhen: (previous, current) =>
            previous.queue != current.queue || previous.index != current.index,
        builder: (context, state) => ListView.builder(
          itemCount: state.queue.length,
          itemBuilder: (context, index) {
            final track = state.queue[index];
            final isCurrent = index == state.index;
            return ListTile(
              selected: isCurrent,
              leading: NetworkArt(image: track.artwork, size: 40),
              title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(track.artist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: isCurrent ? const Icon(Icons.equalizer) : null,
              onTap: () => player.playAt(index),
            );
          },
        ),
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLiked = context.select<LibraryCubit, bool>(
      (library) => library.state.isLiked(track.id),
    );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                track.artist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(isLiked ? Icons.favorite : Icons.favorite_border),
          color: isLiked ? theme.colorScheme.primary : null,
          tooltip: isLiked ? 'Remove from likes' : 'Like',
          onPressed: () => context.read<LibraryCubit>().toggleLike(track),
        ),
      ],
    );
  }
}

/// A slider that follows playback, except while the user is dragging it.
class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.position, required this.duration, required this.onSeek});

  final Duration position;
  final Duration duration;
  final ValueChanged<Duration> onSeek;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  /// The position under the user's finger, in milliseconds, while dragging.
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final max = widget.duration.inMilliseconds.toDouble();
    final value = (_dragValue ?? widget.position.inMilliseconds.toDouble()).clamp(0.0, max);
    final style = Theme.of(context).textTheme.bodySmall;
    return Column(
      children: [
        Slider(
          max: max > 0 ? max : 1,
          value: max > 0 ? value : 0,
          onChanged: max > 0 ? (next) => setState(() => _dragValue = next) : null,
          onChangeEnd: (next) {
            widget.onSeek(Duration(milliseconds: next.round()));
            setState(() => _dragValue = null);
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(Duration(milliseconds: value.round())), style: style),
              Text(formatDuration(widget.duration), style: style),
            ],
          ),
        ),
      ],
    );
  }
}

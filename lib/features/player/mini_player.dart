import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../player/player_cubit.dart';
import '../../widgets/network_art.dart';
import 'now_playing_page.dart';

/// The bar above the navigation that shows the current track.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerCubit>();
    final theme = Theme.of(context);
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final track = state.current;
        if (track == null) return const SizedBox.shrink();
        return Material(
          color: theme.colorScheme.surfaceContainerHigh,
          child: InkWell(
            onTap: () => Navigator.of(context, rootNavigator: true).push(NowPlayingPage.route()),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: state.progress, minHeight: 2),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                  child: Row(
                    children: [
                      NetworkArt(image: track.artwork, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              state.error ?? track.artist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: state.error != null
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PlayPauseButton(state: state, onPressed: player.togglePlay),
                      IconButton(
                        icon: const Icon(Icons.skip_next),
                        tooltip: 'Next',
                        onPressed: player.next,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Play, pause, retry or a spinner, depending on the player state.
class PlayPauseButton extends StatelessWidget {
  const PlayPauseButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.size = 28,
    this.filled = false,
  });

  final PlayerState state;
  final VoidCallback onPressed;
  final double size;

  /// Draws the button as a filled circle, for the full-screen player.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final (icon, tooltip) = switch (state) {
      PlayerState(error: _?) => (Icons.refresh, 'Try again'),
      PlayerState(isPlaying: true) => (Icons.pause, 'Pause'),
      _ => (Icons.play_arrow, 'Play'),
    };
    final child = state.isBuffering && state.error == null
        ? SizedBox.square(
            dimension: size,
            child: Padding(
              padding: EdgeInsets.all(size / 6),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: filled ? Theme.of(context).colorScheme.onPrimary : null,
              ),
            ),
          )
        : Icon(icon, size: size);
    return filled
        ? IconButton.filled(
            onPressed: onPressed,
            tooltip: tooltip,
            padding: EdgeInsets.all(size / 2.5),
            icon: child,
          )
        : IconButton(onPressed: onPressed, tooltip: tooltip, icon: child);
  }
}

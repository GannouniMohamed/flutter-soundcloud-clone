import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/track.dart';
import '../player/player_cubit.dart';

/// "Play" and "Shuffle" buttons shown above a list of tracks.
class PlayButtons extends StatelessWidget {
  const PlayButtons({super.key, required this.tracks});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: tracks.isEmpty ? null : () => player.playQueue(tracks),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: tracks.isEmpty
                  ? null
                  : () => player.playQueue([...tracks]..shuffle()),
              icon: const Icon(Icons.shuffle),
              label: const Text('Shuffle'),
            ),
          ),
        ],
      ),
    );
  }
}

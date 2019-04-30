import 'package:flutter/material.dart';

import '../core/async_value.dart';
import '../data/models/track.dart';
import 'collection_header.dart';
import 'status_views.dart';
import 'track_tile.dart';

/// The slivers for a fetched track list: play buttons then the tracks, or the
/// loading, error or empty state.
List<Widget> asyncTrackSlivers(
  Async<List<Track>> tracks, {
  required VoidCallback onRetry,
  required String emptyMessage,
}) =>
    switch (tracks) {
      AsyncLoading() => const [SliverToBoxAdapter(child: LoadingView())],
      AsyncFailure(:final message) => [
          SliverToBoxAdapter(child: MessageView.error(message: message, onRetry: onRetry)),
        ],
      AsyncData(:final value) when value.isEmpty => [
          SliverToBoxAdapter(child: MessageView(icon: Icons.music_off, message: emptyMessage)),
        ],
      AsyncData(:final value) => [
          SliverToBoxAdapter(child: PlayButtons(tracks: value)),
          TrackSliverList(tracks: value),
        ],
    };

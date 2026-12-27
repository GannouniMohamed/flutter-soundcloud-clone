import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_value.dart';
import '../../data/audius_api.dart';
import '../../data/models/playlist.dart';
import '../../widgets/playlist_card.dart';
import '../../widgets/status_views.dart';
import '../../widgets/track_tile.dart';
import 'home_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: RefreshIndicator(
        onRefresh: cubit.load,
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: _SectionTitle('Trending playlists')),
              SliverToBoxAdapter(child: _PlaylistCarousel(playlists: state.playlists)),
              const SliverToBoxAdapter(child: _SectionTitle('Trending tracks')),
              SliverToBoxAdapter(child: _Filters(state: state)),
              switch (state.tracks) {
                AsyncLoading() => const SliverToBoxAdapter(child: LoadingView()),
                AsyncFailure(:final message) => SliverToBoxAdapter(
                    child: MessageView.error(message: message, onRetry: cubit.load),
                  ),
                AsyncData(:final value) when value.isEmpty => const SliverToBoxAdapter(
                    child: MessageView(
                      icon: Icons.music_off,
                      message: 'Nothing is trending here yet.',
                    ),
                  ),
                AsyncData(:final value) => TrackSliverList(tracks: value),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      );
}

class _PlaylistCarousel extends StatelessWidget {
  const _PlaylistCarousel({required this.playlists});

  static const _height = 196.0;

  final Async<List<Playlist>> playlists;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: _height,
        child: switch (playlists) {
          AsyncLoading() => const LoadingView(),
          AsyncFailure(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: context.read<HomeCubit>().load,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          AsyncData(value: []) => const MessageView(
              icon: Icons.queue_music,
              message: 'No playlists to show.',
            ),
          AsyncData(:final value) => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: value.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => PlaylistCard(playlist: value[index]),
            ),
        },
      );
}

/// Genre chips and the time range selector for the trending list.
class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final genre in <String?>[null, ...trendingGenres])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(genre ?? 'All'),
                    selected: state.genre == genre,
                    onSelected: (_) => cubit.selectGenre(genre),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SegmentedButton<TrendingRange>(
            showSelectedIcon: false,
            segments: [
              for (final range in TrendingRange.values)
                ButtonSegment(value: range, label: Text(range.label)),
            ],
            selected: {state.range},
            onSelectionChanged: (selection) => cubit.selectRange(selection.first),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme.dart';
import 'data/audius_api.dart';
import 'data/library_store.dart';
import 'features/home/home_cubit.dart';
import 'features/library/library_cubit.dart';
import 'features/search/search_cubit.dart';
import 'features/shell/app_shell.dart';
import 'player/audio_engine.dart';
import 'player/player_cubit.dart';

class TunedriftApp extends StatelessWidget {
  const TunedriftApp({
    super.key,
    required this.api,
    required this.store,
    required this.engine,
  });

  final AudiusApi api;
  final LibraryStore store;
  final AudioEngine engine;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: api,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => LibraryCubit(store)),
          BlocProvider(
            create: (context) => PlayerCubit(
              engine: engine,
              streamUri: api.streamUri,
              onTrackStarted: context.read<LibraryCubit>().addRecent,
            ),
          ),
          BlocProvider(create: (context) => HomeCubit(api)..load()),
          BlocProvider(create: (context) => SearchCubit(api)),
        ],
        child: MaterialApp(
          title: 'Tunedrift',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: const AppShell(),
        ),
      ),
    );
  }
}

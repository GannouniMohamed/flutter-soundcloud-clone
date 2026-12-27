import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/audius_api.dart';
import 'data/library_store.dart';
import 'player/audio_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(TunedriftApp(
    api: AudiusApi(),
    store: LibraryStore(prefs),
    engine: JustAudioEngine(),
  ));
}

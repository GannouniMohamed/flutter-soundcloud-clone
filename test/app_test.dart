import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tunedrift/app.dart';
import 'package:tunedrift/data/audius_api.dart';
import 'package:tunedrift/data/library_store.dart';
import 'package:tunedrift/features/player/mini_player.dart';

import 'support/fake_audio_engine.dart';
import 'support/fixtures.dart';

void main() {
  late FakeAudioEngine engine;
  var online = true;

  Future<void> pumpApp(WidgetTester tester) async {
    // A phone-sized screen tall enough to show the track list under the header.
    tester.view
      ..physicalSize = const Size(420, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    engine = FakeAudioEngine();
    final api = AudiusApi(
      client: MockClient((request) async {
        if (!online) return http.Response('down', 503);
        final data = request.url.path.contains('playlists')
            ? const <Map<String, dynamic>>[]
            : [trackJson('a', title: 'First Song'), trackJson('b', title: 'Second Song')];
        return http.Response(jsonEncode({'data': data}), 200);
      }),
    );
    await tester.pumpWidget(
      TunedriftApp(api: api, store: LibraryStore(prefs), engine: engine),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => online = true);

  testWidgets('home lists trending tracks and tapping one starts playback', (tester) async {
    await pumpApp(tester);

    expect(find.text('First Song'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.tap(find.text('Second Song'));
    await tester.pumpAndSettle();

    expect(engine.loaded.single.path, '/v1/tracks/b/stream');
    final miniPlayer = find.byType(MiniPlayer);
    expect(find.descendant(of: miniPlayer, matching: find.text('Second Song')), findsOneWidget);
    expect(find.descendant(of: miniPlayer, matching: find.byIcon(Icons.pause)), findsOneWidget);
  });

  testWidgets('a played track shows up in the library history', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('First Song'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Tracks you play will show up here.'), findsNothing);
    expect(find.widgetWithText(ListTile, 'First Song'), findsWidgets);
  });

  testWidgets('liking a track from its menu adds it to the library', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Like'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('Tracks you like will show up here.'), findsNothing);
    expect(find.text('First Song'), findsWidgets);
  });

  testWidgets('a failed load offers a retry that recovers', (tester) async {
    online = false;
    await pumpApp(tester);
    // One retry for the playlists row, one for the track list.
    expect(find.text('Try again'), findsNWidgets(2));

    online = true;
    await tester.tap(find.text('Try again').last);
    await tester.pumpAndSettle();

    expect(find.text('First Song'), findsOneWidget);
  });
}

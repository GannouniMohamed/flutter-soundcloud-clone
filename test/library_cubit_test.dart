import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tunedrift/data/library_store.dart';
import 'package:tunedrift/features/library/library_cubit.dart';

import 'support/fixtures.dart';

void main() {
  late SharedPreferences prefs;

  LibraryCubit newCubit() => LibraryCubit(LibraryStore(prefs));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('liking twice removes the like', () {
    final cubit = newCubit()..toggleLike(track('a'));
    expect(cubit.state.isLiked('a'), isTrue);

    cubit.toggleLike(track('a'));
    expect(cubit.state.isLiked('a'), isFalse);
  });

  test('the library is still there after a restart', () {
    final first = newCubit()
      ..toggleLike(track('a', title: 'Liked'))
      ..addRecent(track('b'));
    final playlist = first.createPlaylist('Road trip', first: track('c'));

    final restarted = newCubit();

    expect(restarted.state.likes.single.title, 'Liked');
    expect(restarted.state.recents.single.id, 'b');
    expect(restarted.state.playlists.single.name, 'Road trip');
    expect(restarted.state.playlists.single.id, playlist.id);
    expect(restarted.state.playlists.single.tracks.single.id, 'c');
  });

  test('history puts the latest track first, once, and is capped', () {
    final cubit = newCubit();
    for (var i = 0; i < LibraryCubit.maxRecents + 5; i++) {
      cubit.addRecent(track('t$i'));
    }
    cubit.addRecent(track('t10'));

    expect(cubit.state.recents, hasLength(LibraryCubit.maxRecents));
    expect(cubit.state.recents.first.id, 't10');
    expect(cubit.state.recents.where((recent) => recent.id == 't10'), hasLength(1));
  });

  test('a playlist takes each track once, and tracks can be removed', () {
    final cubit = newCubit();
    final id = cubit.createPlaylist('Mix').id;

    cubit
      ..addToPlaylist(id, track('a'))
      ..addToPlaylist(id, track('a'))
      ..addToPlaylist(id, track('b'));
    expect(cubit.state.playlists.single.tracks.map((item) => item.id), ['a', 'b']);

    cubit.removeFromPlaylist(id, 'a');
    expect(cubit.state.playlists.single.tracks.map((item) => item.id), ['b']);

    cubit.deletePlaylist(id);
    expect(cubit.state.playlists, isEmpty);
  });

  test('unreadable saved data is ignored', () async {
    SharedPreferences.setMockInitialValues({'library.likes': 'not json'});
    prefs = await SharedPreferences.getInstance();

    expect(newCubit().state.likes, isEmpty);
  });
}

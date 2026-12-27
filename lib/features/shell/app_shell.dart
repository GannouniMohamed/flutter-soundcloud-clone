import 'package:flutter/material.dart';

import '../home/home_page.dart';
import '../library/library_page.dart';
import '../player/mini_player.dart';
import '../search/search_page.dart';

/// The three main tabs, with the mini player and navigation bar below them.
///
/// Each tab has its own navigator, so opening an artist or a playlist keeps
/// the mini player and the navigation bar on screen.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _tabs = <Widget>[HomePage(), SearchPage(), LibraryPage()];

  final _navigatorKeys = [for (final _ in _tabs) GlobalKey<NavigatorState>()];
  int _index = 0;

  void _selectTab(int index) {
    if (index == _index) {
      // Tapping the active tab again goes back to its first screen.
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _index = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _navigatorKeys[_index].currentState?.maybePop();
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Navigator(
                      key: _navigatorKeys[i],
                      onGenerateRoute: (settings) =>
                          MaterialPageRoute(builder: (context) => _tabs[i]),
                    ),
                ],
              ),
            ),
            const MiniPlayer(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music),
              label: 'Library',
            ),
          ],
        ),
      ),
    );
  }
}

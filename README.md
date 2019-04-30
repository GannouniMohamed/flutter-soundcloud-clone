<h1 align="center">Tunedrift</h1>

<p align="center">
  A music streaming app built with Flutter. It plays real, full-length tracks
  for free: discover what is trending, search, and keep your own library.
</p>

<p align="center">
  <img src="docs/demo.gif" alt="Tunedrift demo: discover, play, search, playlists and library" width="320">
</p>

<p align="center">
  <a href="docs/demo.webm">Watch the walkthrough as a video</a> (no sound)
</p>

Tunedrift is inspired by apps like SoundCloud. The music comes from
[Audius](https://audius.co), whose public API is free and needs no key.

## Features

- **Discover**: trending tracks by genre and time range, trending playlists
- **Search**: tracks, artists and playlists
- **Artist and playlist pages**, with play and shuffle
- **Player**: mini player on every screen, full-screen player with seek, queue,
  shuffle and repeat
- **Library**, saved on the device: likes, your own playlists, listening history

There is no account or login: the library lives on the device only.

## Run

```sh
flutter pub get
flutter run -d chrome   # or -d macos
flutter test
```

## Structure

```
lib/
  core/       theme, formatting, async state helpers
  data/       Audius API client, models, on-device library storage
  player/     play queue logic and the audio engine behind an interface
  features/   one folder per screen: home, search, artist, playlist, library, player, shell
  widgets/    widgets shared between screens
```

State is managed with `flutter_bloc` cubits, audio with `just_audio`, storage
with `shared_preferences`.

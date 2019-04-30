# Tunedrift

A music streaming app built with Flutter, inspired by apps like SoundCloud.
It plays real, full-length tracks from [Audius](https://audius.co), whose public
API is free and needs no key.

## Demo

![Tunedrift demo](docs/demo.gif)

The same walkthrough as a video: [docs/demo.webm](docs/demo.webm) (no sound).
It shows Discover with genre filters, playing a track, the full-screen player
and queue, search, an artist page, a playlist, adding a track to a new
playlist, and the library.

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

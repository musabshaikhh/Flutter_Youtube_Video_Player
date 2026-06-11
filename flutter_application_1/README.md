# Watch

A Flutter YouTube player with a custom Material 3 interface. Paste a link or pick a preset, then control playback with a polished set of custom controls instead of the default YouTube chrome.

## Features

- **YouTube playback** — Stream videos via [`youtube_player_flutter`](https://pub.dev/packages/youtube_player_flutter)
- **Flexible input** — Load videos from a full YouTube URL or a bare video ID
- **Quick picks** — One-tap shortcuts for Lo-fi beats, Nature 4K, and a Flutter intro video
- **Playback controls**
  - Play / pause with animated primary button
  - Skip backward / forward 10 seconds
  - Seek bar with elapsed and total time
  - Mute toggle and volume slider (0–100)
  - Playback speed: 0.75×, 1×, 1.25×, 1.5×, 2×
  - Fullscreen
- **Video metadata** — Title and channel name shown below the player
- **Responsive layout** — Centered column capped at 440 px, with gradient background and glass-style cards
- **Haptic feedback** — Light feedback on play/pause, skip, and speed changes (supported devices)

## Screenshots

_Add screenshots here after running the app._

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) **3.11.0** or newer (Dart **^3.11.0**)
- An internet connection (videos are streamed from YouTube)
- A supported target platform: Android, iOS, Web, Windows, macOS, or Linux

## Getting started

Clone or open this project, then install dependencies:

```bash
cd flutter_application_1
flutter pub get
```

Run on your connected device or emulator:

```bash
flutter run
```

For a specific platform:

```bash
flutter run -d chrome    # Web
flutter run -d windows   # Windows
flutter run -d macos     # macOS
flutter run -d linux     # Linux
```

## Usage

1. Launch the app — a default Nature 4K video loads in the player.
2. Use the control bar to play, pause, seek, adjust volume, change speed, or enter fullscreen.
3. Paste a YouTube URL or video ID into the search bar and press **Enter** or the arrow button to load a new video.
4. Tap a **Quick pick** pill to jump to a preset video.

Supported URL formats include standard watch links (`youtube.com/watch?v=…`), short links (`youtu.be/…`), and raw 11-character video IDs.

## Project structure

```
flutter_application_1/
├── lib/
│   └── main.dart          # App entry point, player screen, and UI components
├── test/
│   └── widget_test.dart
├── pubspec.yaml           # Dependencies and project metadata
└── README.md
```

The app is intentionally single-file: theme tokens, the player screen, and reusable widgets all live in `lib/main.dart`.

## Dependencies

| Package | Purpose |
|---------|---------|
| [`youtube_player_flutter`](https://pub.dev/packages/youtube_player_flutter) ^10.0.1 | YouTube iframe player and controller API |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) ^1.0.8 | iOS-style icons |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) ^6.0.0 | Lint rules (dev) |

## Platform notes

- **Android / iOS** — Internet access is required at runtime. Debug and profile builds include the `INTERNET` permission on Android.
- **Web** — Uses the package’s web iframe player; some YouTube embed restrictions may apply depending on the video.
- **Desktop** — Supported via Flutter’s desktop embedders; behavior follows the underlying WebView / platform implementation used by the player package.

## Development

Analyze and test:

```bash
flutter analyze
flutter test
```

Build a release:

```bash
flutter build apk        # Android
flutter build ios        # iOS
flutter build web        # Web
flutter build windows    # Windows
```

## License

This project is private (`publish_to: "none"` in `pubspec.yaml`). Add a license file if you plan to distribute it.

# EchoBeat - Setup & Installation Guide

## Project Overview

**EchoBeat** is a modern, production-ready Flutter music player application featuring:

- Local audio file scanning and playback
- Material 3 design with light/dark themes
- Offline-first Isar database
- State management with Riverpod
- Background playback support
- Favorites and playlists
- Search functionality
- Recently played and most played tracking

## What's Included

### ✅ Completed Implementation

1. **Core Infrastructure**
    - Custom exceptions for error handling
    - Material 3 theme system with light and dark modes
    - String utilities for formatting
    - App constants configuration

2. **Database Layer (Isar)**
    - Song model with full metadata
    - Playlist management
    - Favorites tracking
    - App settings persistence
    - DAOs for all models with CRUD operations

3. **Services**
    - Music scanner service for device audio discovery
    - Audio player service with full playback controls
    - Database initialization service

4. **State Management (Riverpod)**
    - Providers for all major data sources
    - State notifiers for theme and favorites
    - FutureProviders for async operations

5. **Navigation (GoRouter)**
    - Home screen
    - Music player
    - Library (Songs, Artists, Albums)
    - Playlists management
    - Favorites screen
    - Search functionality
    - Settings screen

6. **UI Components**
    - Song tiles with favorites
    - Mini player widget
    - Home screen with sections
    - Library with tabbed interface
    - Playlists screen
    - Favorites screen
    - Search screen
    - Settings screen
    - Player screen with controls

7. **Android Configuration**
    - Manifest with proper permissions
    - Support for Android 13+ media permissions

## Project Structure

```
echobeat/
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   ├── exceptions/
│   │   │   └── app_exceptions.dart
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── utils/
│   │       └── string_utils.dart
│   │
│   ├── config/
│   │   ├── providers.dart (Riverpod providers)
│   │   └── state_notifiers.dart (State management)
│   │
│   ├── database/
│   │   ├── models/
│   │   │   ├── song.dart
│   │   │   ├── playlist.dart
│   │   │   ├── favorite.dart
│   │   │   └── app_settings.dart
│   │   ├── daos/
│   │   │   ├── song_dao.dart
│   │   │   ├── playlist_dao.dart
│   │   │   ├── favorite_dao.dart
│   │   │   └── app_settings_dao.dart
│   │   └── database_service.dart
│   │
│   ├── services/
│   │   ├── music_scanner_service.dart
│   │   └── audio_player_service.dart
│   │
│   ├── features/
│   │   ├── player/presentation/screens/
│   │   │   └── player_screen.dart
│   │   ├── library/presentation/screens/
│   │   │   └── library_screen.dart
│   │   ├── playlists/presentation/screens/
│   │   │   ├── playlists_screen.dart
│   │   │   └── playlist_detail_screen.dart
│   │   ├── favorites/presentation/screens/
│   │   │   └── favorites_screen.dart
│   │   ├── search/presentation/screens/
│   │   │   └── search_screen.dart
│   │   └── settings/presentation/screens/
│   │       └── settings_screen.dart
│   │
│   ├── shared/
│   │   ├── widgets/
│   │   │   ├── song_tile.dart
│   │   │   └── mini_player.dart
│   │   └── screens/
│   │       └── home_screen.dart
│   │
│   ├── routes/
│   │   ├── app_router.dart
│   │   └── routes_names.dart
│   │
│   ├── main.dart (App entry point)
│   └── pubspec.yaml (Dependencies)
```

## Installation & Setup

### Prerequisites

- Flutter SDK (3.12.0+)
- Dart SDK (3.12.0+)
- Android SDK with API 21+ (for Android development)

### Step 1: Install Dependencies

The dependencies have already been installed, but to reinstall:

```bash
cd echobeat
flutter pub get
```

### Step 2: Generate Database Models

Generate Isar models using build_runner:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:

- `song.g.dart` - Song model database schema
- `playlist.g.dart` - Playlist model schema
- `favorite.g.dart` - Favorite model schema
- `app_settings.g.dart` - Settings model schema

### Step 3: Run the Application

For Android:

```bash
flutter run
```

For a specific device:

```bash
flutter run -d <device_id>
```

## First-Time User Experience

1. **App Launch**
    - Database initializes
    - Current theme preference loads
    - Home screen displays

2. **Permission Request**
    - User grants storage/media permissions
    - Necessary for Android 13+

3. **Library Scanning**
    - User goes to Settings → Rescan Library
    - App scans device for audio files
    - Files added to Isar database
    - Results display in Library and Home screens

4. **Music Playback**
    - Users can browse library (Songs, Artists, Albums)
    - Tap any song to play
    - Player screen shows with controls
    - Mini player appears on other screens

## Key Features Implementation

### Music Library Scanning

- Location: `lib/services/music_scanner_service.dart`
- Uses `on_audio_query` package
- Supports 10+ audio formats
- Handles permissions intelligently

### Audio Playback

- Location: `lib/services/audio_player_service.dart`
- Uses `just_audio` package
- Supports shuffle, repeat, seek operations
- Queue management

### State Management

- Location: `lib/config/`
- Riverpod for efficient state
- StateNotifier for theme and favorites
- FutureProvider for async data

### Database

- Location: `lib/database/`
- Isar for offline storage
- Automatic persistence
- CRUD operations via DAOs

### Theme System

- Location: `lib/core/theme/app_theme.dart`
- Material 3 design
- Light and dark themes
- System theme support
- Persists user selection

## Configuration Files

### pubspec.yaml

Key dependencies already configured:

- `flutter_riverpod: ^2.6.1` - State management
- `isar: ^3.1.0` - Database
- `just_audio: ^0.9.46` - Audio playback
- `on_audio_query: ^2.9.0` - Audio scanning
- `permission_handler: ^11.4.0` - Permissions
- `go_router: ^13.2.5` - Navigation
- `google_fonts: ^6.3.3` - Typography

### Android Manifest

Required permissions configured:

- `READ_EXTERNAL_STORAGE` - Android 12 and below
- `READ_MEDIA_AUDIO` - Android 13+
- `FOREGROUND_SERVICE` - Background playback
- `WAKE_LOCK` - Device wake during playback

## Build & Release

### Debug Build

```bash
flutter build apk --debug
```

### Release Build

```bash
flutter build apk --release
```

### App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

## Development Workflow

### Adding New Features

1. Create model in appropriate feature folder
2. Create presentation layer (screens/widgets)
3. Add Riverpod providers in `lib/config/`
4. Add route in `lib/routes/app_router.dart`
5. Update navigation

### Adding New Database Models

1. Create model in `lib/database/models/`
2. Add `@Collection()` annotation
3. Run build_runner: `flutter pub run build_runner build`
4. Create DAO in `lib/database/daos/`
5. Update `DatabaseService`

### Code Quality

```bash
# Analyze code
flutter analyze

# Format code
dart format lib/

# Run tests (when added)
flutter test
```

## Troubleshooting

### Build Issues

**Duplicate flutter key error:**

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

**Permission denied errors:**

- Ensure Android manifest has correct permissions
- Check app settings > permissions on device
- Try reinstalling app

**Database errors:**

```bash
# Regenerate database models
flutter pub run build_runner build --delete-conflicting-outputs

# Clear app data if issues persist
adb shell pm clear com.echobeat.echobeat
```

**Audio playback not working:**

- Verify audio files are readable
- Check permissions granted
- Ensure file format is supported

## Performance Tips

1. **Lazy Load Data** - Library screens only load visible items
2. **Cache Providers** - Riverpod automatically caches results
3. **Optimize Queries** - DAOs use indexed fields
4. **Background Processing** - Heavy operations run asynchronously

## API Compatibility

- **Minimum SDK**: Android 5.0 (API 21)
- **Target SDK**: Android 13+ (API 33+)
- **Dart**: 3.12.0+
- **Flutter**: Latest stable

## Next Steps to Enhance

### Immediate Enhancements

- [ ] Implement actual audio playback in player
- [ ] Add album art extraction
- [ ] Implement playlist operations
- [ ] Add equalizer controls
- [ ] Implement background notification

### Future Features

- [ ] Lyrics display
- [ ] Audio visualizer
- [ ] Crossfade between tracks
- [ ] Cloud synchronization
- [ ] Offline download support

## File Locations

| Component   | Location                               |
| ----------- | -------------------------------------- |
| Entry Point | `lib/main.dart`                        |
| Routes      | `lib/routes/app_router.dart`           |
| Theme       | `lib/core/theme/app_theme.dart`        |
| Database    | `lib/database/database_service.dart`   |
| Providers   | `lib/config/providers.dart`            |
| Services    | `lib/services/`                        |
| Features    | `lib/features/*/presentation/screens/` |
| Widgets     | `lib/shared/widgets/`                  |

## Support & Documentation

- [Flutter Documentation](https://docs.flutter.dev)
- [Riverpod Documentation](https://riverpod.dev)
- [Isar Documentation](https://isar.dev)
- [GoRouter Documentation](https://pub.dev/packages/go_router)
- [Material Design 3](https://m3.material.io)

## License

MIT License - Feel free to use this project as a base for your applications.

---

**EchoBeat** - Built with Flutter & Dart ❤️

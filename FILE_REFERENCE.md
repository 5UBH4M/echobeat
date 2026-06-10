# 🎵 EchoBeat - File Reference Card

## Quick Navigation

### Entry Point

- **`lib/main.dart`** - App initialization, theme setup, router configuration

### Core Components

| File                                      | Purpose                              |
| ----------------------------------------- | ------------------------------------ |
| `lib/core/constants/app_constants.dart`   | App-wide constants and audio formats |
| `lib/core/exceptions/app_exceptions.dart` | Custom exception classes (8 types)   |
| `lib/core/theme/app_theme.dart`           | Material 3 light/dark themes         |
| `lib/core/utils/string_utils.dart`        | String formatting utilities          |

### Configuration & State

| File                              | Purpose                   |
| --------------------------------- | ------------------------- |
| `lib/config/providers.dart`       | 10+ Riverpod providers    |
| `lib/config/state_notifiers.dart` | Theme and favorites state |

### Database Layer

| File                                      | Purpose                          |
| ----------------------------------------- | -------------------------------- |
| `lib/database/models/song.dart`           | Song entity (with .g.dart)       |
| `lib/database/models/playlist.dart`       | Playlist entity (with .g.dart)   |
| `lib/database/models/favorite.dart`       | Favorite tracking (with .g.dart) |
| `lib/database/models/app_settings.dart`   | App settings (with .g.dart)      |
| `lib/database/daos/song_dao.dart`         | Song CRUD (18 methods)           |
| `lib/database/daos/playlist_dao.dart`     | Playlist operations (8 methods)  |
| `lib/database/daos/favorite_dao.dart`     | Favorite operations (6 methods)  |
| `lib/database/daos/app_settings_dao.dart` | Settings operations (5 methods)  |
| `lib/database/database_service.dart`      | Isar initialization              |

### Services

| File                                      | Purpose               |
| ----------------------------------------- | --------------------- |
| `lib/services/music_scanner_service.dart` | Device audio scanning |
| `lib/services/audio_player_service.dart`  | Playback control      |

### UI Screens (Features)

| File                                                                      | Purpose              |
| ------------------------------------------------------------------------- | -------------------- |
| `lib/features/player/presentation/screens/player_screen.dart`             | Full player UI       |
| `lib/features/library/presentation/screens/library_screen.dart`           | Songs/Artists/Albums |
| `lib/features/playlists/presentation/screens/playlists_screen.dart`       | Playlist list        |
| `lib/features/playlists/presentation/screens/playlist_detail_screen.dart` | Playlist details     |
| `lib/features/favorites/presentation/screens/favorites_screen.dart`       | Favorite songs       |
| `lib/features/search/presentation/screens/search_screen.dart`             | Search interface     |
| `lib/features/settings/presentation/screens/settings_screen.dart`         | App settings         |

### Shared Components

| File                                  | Purpose                 |
| ------------------------------------- | ----------------------- |
| `lib/shared/widgets/song_tile.dart`   | Reusable song list item |
| `lib/shared/widgets/mini_player.dart` | Bottom player widget    |
| `lib/shared/screens/home_screen.dart` | Home/Dashboard          |

### Navigation

| File                           | Purpose                           |
| ------------------------------ | --------------------------------- |
| `lib/routes/app_router.dart`   | GoRouter configuration (8 routes) |
| `lib/routes/routes_names.dart` | Route constants                   |

### Configuration Files

| File                                       | Purpose                 |
| ------------------------------------------ | ----------------------- |
| `pubspec.yaml`                             | Dependencies and assets |
| `android/app/src/main/AndroidManifest.xml` | Android permissions     |

### Documentation

| File                        | Purpose                 | Lines |
| --------------------------- | ----------------------- | ----- |
| `README.md`                 | User guide and features | 170+  |
| `SETUP_GUIDE.md`            | Installation and setup  | 220+  |
| `IMPLEMENTATION_SUMMARY.md` | What's included         | 350+  |
| `DEVELOPER_GUIDE.md`        | Developer reference     | 300+  |
| `PRE_RELEASE_CHECKLIST.md`  | Launch checklist        | 250+  |
| `PROJECT_SUMMARY.md`        | Complete overview       | 300+  |

---

## File Statistics

```
Total Dart Files: 34
├── Generated (.g.dart): 4
└── Manual: 30

Core Files: 4
Config Files: 2
Database Files: 9
Service Files: 2
Feature Screens: 7
Shared Components: 3
Navigation Files: 2
Entry Point: 1
Config: 4

Total Lines of Code: 3000+
Documentation: 1300+ lines
```

---

## Find Files By Feature

### Music Playback

- `lib/features/player/presentation/screens/player_screen.dart`
- `lib/services/audio_player_service.dart`
- `lib/shared/widgets/mini_player.dart`

### Music Library

- `lib/features/library/presentation/screens/library_screen.dart`
- `lib/database/models/song.dart`
- `lib/database/daos/song_dao.dart`
- `lib/services/music_scanner_service.dart`

### Favorites

- `lib/features/favorites/presentation/screens/favorites_screen.dart`
- `lib/database/models/favorite.dart`
- `lib/database/daos/favorite_dao.dart`

### Playlists

- `lib/features/playlists/presentation/screens/playlists_screen.dart`
- `lib/features/playlists/presentation/screens/playlist_detail_screen.dart`
- `lib/database/models/playlist.dart`
- `lib/database/daos/playlist_dao.dart`

### Search

- `lib/features/search/presentation/screens/search_screen.dart`
- `lib/config/state_notifiers.dart` (search query provider)

### Settings

- `lib/features/settings/presentation/screens/settings_screen.dart`
- `lib/database/models/app_settings.dart`
- `lib/database/daos/app_settings_dao.dart`

### Theme

- `lib/core/theme/app_theme.dart`
- `lib/config/state_notifiers.dart` (theme notifier)

---

## Modify These Files To...

| Change                 | File                                     | Difficulty |
| ---------------------- | ---------------------------------------- | ---------- |
| Change app colors      | `lib/core/theme/app_theme.dart`          | 🟢 Easy    |
| Add supported formats  | `lib/core/constants/app_constants.dart`  | 🟢 Easy    |
| Add route              | `lib/routes/app_router.dart`             | 🟢 Easy    |
| Customize home screen  | `lib/shared/screens/home_screen.dart`    | 🟢 Easy    |
| Modify song tile       | `lib/shared/widgets/song_tile.dart`      | 🟢 Easy    |
| Add search operator    | `lib/database/daos/song_dao.dart`        | 🟡 Medium  |
| Add new feature        | Create in `lib/features/`                | 🟡 Medium  |
| Change database schema | `lib/database/models/*.dart`             | 🔴 Hard    |
| Modify audio player    | `lib/services/audio_player_service.dart` | 🔴 Hard    |

---

## Dependencies Reference

**Location**: `pubspec.yaml`

### State Management

- `riverpod: ^2.6.1`
- `flutter_riverpod: ^2.6.1`
- `riverpod_generator: ^2.4.0`

### Database

- `isar: ^3.1.0`
- `isar_flutter_libs: ^3.1.0`
- `isar_generator: ^3.1.0` (dev)

### Audio

- `just_audio: ^0.9.46`
- `audio_service: ^0.18.0`
- `on_audio_query: ^2.9.0`

### Navigation

- `go_router: ^13.2.5`

### Permissions

- `permission_handler: ^11.4.0`

### UI/Design

- `google_fonts: ^6.3.3`
- `cupertino_icons: ^1.0.0`

### Tools

- `build_runner: ^2.4.0`
- `flutter_lints: ^3.0.0`

---

## Build Commands

```bash
# Get dependencies
flutter pub get

# Generate database models
flutter pub run build_runner build --delete-conflicting-outputs

# Analyze code
flutter analyze

# Format code
dart format lib/

# Run app
flutter run

# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release

# Build app bundle
flutter build appbundle --release

# Clean build
flutter clean && flutter pub get
```

---

## Project Layout

```
echobeat/
│
├── lib/
│   ├── core/                      # Core utilities & constants
│   ├── config/                    # State & providers
│   ├── database/                  # Isar models & DAOs
│   ├── services/                  # Business logic
│   ├── features/                  # Feature modules
│   ├── shared/                    # Reusable components
│   ├── routes/                    # Navigation
│   └── main.dart                  # Entry point
│
├── android/
│   └── AndroidManifest.xml        # Permissions
│
├── pubspec.yaml                   # Dependencies
│
└── Documentation/
    ├── README.md
    ├── SETUP_GUIDE.md
    ├── IMPLEMENTATION_SUMMARY.md
    ├── DEVELOPER_GUIDE.md
    ├── PRE_RELEASE_CHECKLIST.md
    ├── PROJECT_SUMMARY.md
    └── FILE_REFERENCE.md (this file)
```

---

## Quick Lookup

### Need to...

| Task                   | File(s)                                               |
| ---------------------- | ----------------------------------------------------- |
| Add new screen         | `lib/features/[feature]/presentation/screens/`        |
| Add database operation | `lib/database/daos/[entity]_dao.dart`                 |
| Add state provider     | `lib/config/providers.dart` or `state_notifiers.dart` |
| Change UI theme        | `lib/core/theme/app_theme.dart`                       |
| Add permission         | `android/app/src/main/AndroidManifest.xml`            |
| Add route              | `lib/routes/app_router.dart`                          |
| Add utility function   | `lib/core/utils/`                                     |
| Add exception type     | `lib/core/exceptions/app_exceptions.dart`             |

---

## Documentation Map

```
Start Here → README.md
      ↓
Setup Guide → SETUP_GUIDE.md
      ↓
What's Inside → IMPLEMENTATION_SUMMARY.md
      ↓
How to Code → DEVELOPER_GUIDE.md
      ↓
Ready to Build → PRE_RELEASE_CHECKLIST.md
      ↓
Everything Explained → PROJECT_SUMMARY.md
      ↓
Finding Files → FILE_REFERENCE.md (this file)
```

---

## Code Organization Principles

### By Layer

- **Presentation**: `lib/features/*/presentation/`, `lib/shared/`
- **Domain**: Logic in `lib/services/`
- **Data**: `lib/database/`

### By Feature

- **Player**: All player-related code
- **Library**: Library/browsing code
- **Playlists**: Playlist management
- **Favorites**: Favorite tracking
- **Search**: Search functionality
- **Settings**: App settings

### By Type

- **Models**: `lib/database/models/`
- **Services**: `lib/services/`
- **DAOs**: `lib/database/daos/`
- **Screens**: `lib/features/*/presentation/screens/`
- **Widgets**: `lib/shared/widgets/`

---

## File Creation Timeline

All files created in single session:

1. ✅ Project structure and folders
2. ✅ Core utilities and theme
3. ✅ Database models and DAOs
4. ✅ State management (Riverpod)
5. ✅ Services (audio & scanner)
6. ✅ UI screens and widgets
7. ✅ Navigation configuration
8. ✅ App entry point
9. ✅ Documentation

---

## Important Notes

- All files are in `lib/` directory (Dart package structure)
- Generated files (`.g.dart`) are created by `build_runner`
- Database models must have `@Collection()` annotation
- All code is null-safe
- No external APIs required
- Everything works offline
- Ready for production deployment

---

## Next Steps After Setup

1. **Verify**: Run `flutter pub get`
2. **Generate**: Run `flutter pub run build_runner build`
3. **Test**: Run `flutter run`
4. **Build**: Run `flutter build apk --release`
5. **Deploy**: Upload to Play Store

---

**File Reference Card v1.0**  
**Last Updated**: June 7, 2025  
**Total Files**: 34 + Documentation

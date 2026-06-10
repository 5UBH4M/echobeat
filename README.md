# EchoBeat - Modern Music Player

A modern, offline-first local music player for Flutter built with Material 3 design, featuring comprehensive music library management, playlists, favorites, and background playback support.

## 📸 Screenshots

| Home | Player |
|------|---------|
| ![](screenshots/home.png) | ![](screenshots/player.png) |

| Playlist | Favorites |
|-----------|-----------|
| ![](screenshots/playlist.png) | ![](screenshots/favorites.png) |

| Search | Settings |
|---------|---------|
| ![](screenshots/search.png) | ![](screenshots/settings.png) |

## Features

### 🎵 Music Library

- **Scan Local Storage**: Automatically scan device storage for audio files
- **Organize by Category**: Browse songs by artists, albums, and genres
- **Folder Browser**: Navigate music organized in device folders
- **Advanced Filtering**: Filter songs by minimum/maximum duration and exclude specific folders from your library
- **Support Multiple Formats**: MP3, M4A, AAC, WAV, FLAC, OGG, OPUS, WMA, AIFF, ALAC
- **Metadata Display**: Show song title, artist, album, duration, and artwork

### 🎶 Music Playback

- **Play Controls**: Play, pause, resume, seek, next, previous
- **Shuffle & Repeat**: Shuffle songs, repeat one or all songs
- **Queue Management**: View upcoming songs, drag-and-drop to rearrange, swipe to remove, or instantly shuffle your upcoming queue
- **Player Menu**: Add the current song to a playlist, view the upcoming queue, or permanently delete the file from your device
- **Mini Player**: Quick playback control at bottom of screens
- **Full Player**: Detailed now-playing screen with album art

### 🎧 Background Playback

- **Continues When Minimized**: Music plays when app is in background
- **Lock Screen Controls**: Control playback from lock screen
- **Notifications**: Media notifications with playback controls
- **Media Session Integration**: Works with system media controls

### ❤️ Favorites

- **Add/Remove Favorites**: Mark songs as favorites
- **Favorites Screen**: View all favorite songs
- **Quick Access**: Fast favorite button on song tiles
- **Persistent Storage**: Favorites saved locally using Isar

### 📝 Playlists

- **Create Playlists**: Create custom playlists
- **Manage Playlists**: Rename and delete playlists
- **Bulk Add Songs**: Easily select multiple songs at once to add to your playlists
- **Add/Remove Songs**: Add or remove songs from playlists individually
- **Persistent Storage**: Playlists saved locally using Isar

### 🔍 Search

- **Instant Filtering**: Real-time search results
- **Search By**: Song title, artist name, album name
- **Quick Access**: Dedicated search screen

### 📊 History

- **Recently Played**: View recently played songs
- **Most Played**: See your most frequently played songs
- **Play Count**: Automatic tracking of play counts
- **Last Played Date**: Know when you last played each song

### 🎨 Theme Support

- **Light Theme**: Clean Material 3 light theme
- **Dark Theme**: AMOLED-friendly dark theme
- **System Theme**: Follow device theme preferences
- **Persistent Selection**: Theme choice saved locally

### ⚙️ Settings

- **Theme Selection**: Choose between light, dark, or system themes
- **Library Rescan**: Manually rescan device for music files
- **Library Filters**: Configure duration limits and folder exclusions
- **App Information**: Version and about section
- **User Preferences**: Customize app behavior

## Technical Stack

### Core

- **Framework**: Flutter (latest stable)
- **Language**: Dart with null safety
- **Design**: Material 3

### State Management

- **Riverpod**: Provider pattern for state management

### Database

- **Isar**: Local-first database for offline functionality

### Audio

- **just_audio**: Audio playback engine
- **audio_service**: Background playback and notifications
- **on_audio_query**: Device audio file scanning
- **audio_metadata_reader**: Audio metadata extraction

### Permissions

- **permission_handler**: Runtime permission handling

### Navigation

- **go_router**: Modern navigation and routing

### Architecture

- **Clean Architecture**: Separation of concerns
- **Repository Pattern**: Data access abstraction
- **Dependency Injection**: Service locator pattern
- **SOLID Principles**: Best practices implementation

## Installation & Setup

### Prerequisites

- Flutter SDK (latest stable)
- Dart SDK (3.12.0 or higher)
- Android SDK (for Android development)

### Steps

1. **Clone the Repository**

    ```bash
    git clone https://github.com/yourusername/echobeat.git
    cd echobeat
    ```

2. **Install Dependencies**

    ```bash
    flutter pub get
    ```

3. **Generate Database Models**

    ```bash
    flutter pub run build_runner build
    ```

4. **Run the App**
    ```bash
    flutter run
    ```

### Android-Specific Setup

The app requests the following permissions:

- **READ_EXTERNAL_STORAGE**: Read audio files from device
- **READ_MEDIA_AUDIO** (Android 13+): Read audio files
- **FOREGROUND_SERVICE**: Display media notification
- **WAKE_LOCK**: Keep device awake during playback

These are automatically requested at runtime based on Android version.

## Usage

### First Launch

1. Grant storage/media permissions when prompted
2. Navigate to Settings and tap "Rescan Library"
3. Wait for music files to be discovered
4. Start exploring your music library

### Playing Music

1. Browse songs in Library section
2. Tap a song to start playback
3. Use player controls to manage playback
4. Tap mini-player to open full player screen

### Creating Playlists

1. Go to Playlists section
2. Tap the + button to create new playlist
3. Name your playlist
4. Add songs from library

### Setting Favorites

1. Tap heart icon on any song tile
2. View all favorites in Favorites section
3. Quick access to favorite songs

### Customizing Theme

1. Open Settings
2. Choose Light, Dark, or System theme
3. Selection is saved automatically

## Architecture & Best Practices

### Clean Architecture

- **Presentation Layer**: UI widgets and screens
- **Domain Layer**: Business logic and entities
- **Data Layer**: Repositories and data sources

### State Management

- **Riverpod**: Efficient provider pattern
- **StateNotifier**: Mutable state management
- **FutureProvider**: Async data fetching

### Database

- **Isar**: Efficient local-first storage
- **DAOs**: Data access layer abstraction
- **Models**: Type-safe database entities

### Error Handling

- **Custom Exceptions**: Specific exception types
- **Try-Catch Blocks**: Proper error handling
- **User Feedback**: Snackbars and dialogs

## Performance Optimizations

- **Lazy Loading**: Load data only when needed
- **Caching**: Provider caching strategy
- **Async Operations**: Non-blocking operations
- **Efficient Queries**: Optimized Isar queries

## Permission Handling

The app intelligently handles permissions:

- **Android 13+**: Uses scoped media permissions
- **Android 12 and below**: Uses broad storage access
- **Runtime Requests**: Requests only necessary permissions
- **User Feedback**: Clear permission dialogs

## Supported Formats

- MP3 (.mp3)
- M4A (.m4a)
- AAC (.aac)
- WAV (.wav)
- FLAC (.flac)
- OGG (.ogg)
- OPUS (.opus)
- WMA (.wma)
- AIFF (.aiff)
- ALAC (.alac)

## Building for Release

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

## Running Tests

```bash
flutter test
```

## Code Analysis

```bash
flutter analyze
```

## License

This project is open-source and available under the MIT License.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

**Developed by Subham with ❤️**

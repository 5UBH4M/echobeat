# EchoBeat - Developer Quick Reference

## Quick Start

```bash
# Clone/Navigate to project
cd echobeat

# Install dependencies
flutter pub get

# Generate database models
flutter pub run build_runner build

# Run app
flutter run

# Build APK
flutter build apk --release
```

## Project Structure at a Glance

| Folder          | Purpose                                 |
| --------------- | --------------------------------------- |
| `lib/core/`     | Constants, exceptions, theme, utilities |
| `lib/config/`   | Riverpod providers and state notifiers  |
| `lib/database/` | Isar models, DAOs, database service     |
| `lib/services/` | Music scanner, audio player             |
| `lib/features/` | Feature modules (player, library, etc)  |
| `lib/shared/`   | Reusable widgets and screens            |
| `lib/routes/`   | Navigation configuration                |

## Common Tasks

### Add a New Song to Favorites

```dart
// In any widget with WidgetRef
final favoritesNotifier = ref.read(favoritesNotifierProvider.notifier);
await favoritesNotifier.addFavorite(songId);
```

### Get All Songs

```dart
final songs = ref.watch(songsProvider);
// Handle loading/error states
```

### Play a Song

```dart
final audioPlayer = ref.read(audioPlayerProvider);
List<Song> playlist = [...];
await audioPlayer.loadPlaylist(playlist, startIndex: 0);
await audioPlayer.play();
```

### Rescan Music Library

```dart
final scanner = ref.read(musicScannerProvider);
await scanner.scanLocalMusic();
```

### Change Theme

```dart
final themeNotifier = ref.read(themeNotifierProvider.notifier);
await themeNotifier.setTheme('dark');
```

### Search Songs

```dart
ref.read(searchQueryProvider.notifier).state = 'query';
final results = ref.watch(searchResultsProvider);
```

## Key Classes

### Services

- `MusicScannerService` - Scan device for music
- `AudioPlayerService` - Handle audio playback
- `DatabaseService` - Isar initialization

### Models

- `Song` - Music file entity
- `Playlist` - User playlist
- `Favorite` - Favorite tracking
- `AppSettings` - App configuration

### DAOs

- `SongDao` - Song operations
- `PlaylistDao` - Playlist operations
- `FavoriteDao` - Favorite operations
- `AppSettingsDao` - Settings operations

## State Management Patterns

### Reading State

```dart
// Watch provider for rebuilds
final data = ref.watch(dataProvider);

// Read provider without rebuild
final data = ref.read(dataProvider);
```

### Listening to Changes

```dart
ref.listen(dataProvider, (prev, next) {
  // Do something when data changes
});
```

### Updating State

```dart
final notifier = ref.read(stateNotifierProvider.notifier);
await notifier.updateState(newValue);
```

## Database Operations

### Add Data

```dart
final song = Song()..title = 'Song'..artist = 'Artist';
await DatabaseService.songDao.insertSong(song);
```

### Query Data

```dart
final songs = await DatabaseService.songDao.getAllSongs();
final favorite = await DatabaseService.songDao.searchSongs('query');
```

### Update Data

```dart
final song = await DatabaseService.songDao.getSongById(id);
if (song != null) {
  song.playCount += 1;
  await DatabaseService.songDao.insertSong(song);
}
```

### Delete Data

```dart
await DatabaseService.songDao.deleteSong(songId);
```

## Navigation

### Push New Screen

```dart
context.pushNamed(RoutesNames.playerNamed);
```

### Push With Parameters

```dart
context.pushNamed(RoutesNames.playlistDetailNamed, pathParameters: {'id': '1'});
```

### Replace Screen

```dart
context.replaceNamed(RoutesNames.homeNamed);
```

### Go Back

```dart
context.pop();
```

## Building UI

### Song List

```dart
ListView.builder(
  itemCount: songs.length,
  itemBuilder: (context, index) {
    return SongTile(
      title: songs[index].title,
      artist: songs[index].artist,
      onTap: () => playSong(songs[index]),
      onFavoriteTap: () => toggleFavorite(songs[index].id),
    );
  },
)
```

### Show Dialog

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Title'),
    content: Text('Content'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
      TextButton(onPressed: () => doAction(), child: Text('OK')),
    ],
  ),
);
```

### Show Snackbar

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Message')),
);
```

## Error Handling

### Try-Catch Pattern

```dart
try {
  await audioPlayer.play();
} on PlaybackException catch (e) {
  print('Playback error: $e');
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.message)),
  );
} catch (e) {
  print('Unknown error: $e');
}
```

### Handle Permissions

```dart
final hasPermission = await MusicScannerService().requestPermissions();
if (!hasPermission) {
  // Show permission error
}
```

## Performance Tips

1. **Use `watch` only when rebuilds needed**

    ```dart
    // Good - rebuilds when data changes
    final data = ref.watch(provider);

    // Better - doesn't rebuild
    final data = ref.read(provider);
    ```

2. **Cache expensive queries**
    - Providers already do this automatically

3. **Use `select` for partial data**

    ```dart
    final titles = ref.watch(songsProvider.select((songs) =>
      songs.map((s) => s.title).toList()
    ));
    ```

4. **Lazy load long lists**
    - Use `ListView.builder` not `ListView`

5. **Dispose resources**
    ```dart
    @override
    void dispose() {
      audioPlayer.dispose();
      super.dispose();
    }
    ```

## Debugging

### Enable Debug Logging

```dart
// In main.dart
final router = GoRouter(...);
```

### Print Database State

```dart
final songs = await DatabaseService.songDao.getAllSongs();
for (var song in songs) {
  print('${song.title} - ${song.artist}');
}
```

### Check Riverpod State

```dart
// In Flutter DevTools, use Riverpod Inspector
```

## Testing

### Mock Services

```dart
class MockMusicScanner extends MusicScannerService {
  @override
  Future<List<Song>> scanLocalMusic() async => [];
}
```

### Mock Database

```dart
class MockSongDao extends SongDao {
  MockSongDao() : super(null);

  @override
  Future<List<Song>> getAllSongs() async => testSongs;
}
```

## Common Issues & Solutions

| Issue              | Solution                                 |
| ------------------ | ---------------------------------------- |
| Permission errors  | Call `requestPermissions()` first        |
| Database locked    | Close other connections                  |
| No songs found     | Run rescan from settings                 |
| Audio not playing  | Check file format and path               |
| Null safety errors | Add `!` or handle nulls properly         |
| Rebuild loops      | Use `.select()` to watch specific fields |

## File Locations

| What             | Where                                   |
| ---------------- | --------------------------------------- |
| App entry point  | `lib/main.dart`                         |
| Theme colors     | `lib/core/theme/app_theme.dart`         |
| Routes           | `lib/routes/app_router.dart`            |
| Constants        | `lib/core/constants/app_constants.dart` |
| Models           | `lib/database/models/`                  |
| Service logic    | `lib/services/`                         |
| Screen code      | `lib/features/*/presentation/screens/`  |
| Reusable widgets | `lib/shared/widgets/`                   |

## Useful Commands

```bash
# Analyze code for issues
flutter analyze

# Format code
dart format lib/

# Clean build
flutter clean

# Full rebuild
flutter pub get && flutter pub run build_runner build

# Build APK debug
flutter build apk --debug

# Build APK release
flutter build apk --release

# Install on device
flutter install

# Run with verbose output
flutter run -v

# Run tests
flutter test

# Update dependencies
flutter pub upgrade
```

## Resources

- [Flutter Docs](https://docs.flutter.dev)
- [Riverpod Docs](https://riverpod.dev)
- [Isar Docs](https://isar.dev)
- [GoRouter Docs](https://pub.dev/packages/go_router)
- [Material 3](https://m3.material.io)
- [Dart Documentation](https://dart.dev/guides)

## Module Architecture

### Adding a New Feature

1. Create feature folder: `lib/features/feature_name/`
2. Create structure:
    ```
    feature_name/
    ├── data/
    ├── domain/
    └── presentation/
        └── screens/
    ```
3. Create screens in `presentation/screens/`
4. Add Riverpod providers in `lib/config/providers.dart`
5. Add route in `lib/routes/app_router.dart`

### Adding Database Model

1. Create model in `lib/database/models/model_name.dart`
2. Add `@Collection()` annotation
3. Run: `flutter pub run build_runner build`
4. Create DAO in `lib/database/daos/model_name_dao.dart`
5. Update `DatabaseService` to include new DAO

## Code Style

- Use `final` by default
- Use `const` for immutable values
- Follow Dart naming conventions
- Use meaningful variable names
- Add comments for complex logic
- Keep functions small and focused
- Use null-coalescing operators (`??`)
- Avoid nested ternaries

---

**Last Updated**: 2025-06-07
**EchoBeat v1.0.0**

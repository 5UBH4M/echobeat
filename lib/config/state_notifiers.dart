import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../database/models/song.dart';
import '../database/database_service.dart';
import 'providers.dart';

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Search results provider
final searchResultsProvider = FutureProvider<List<Song>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  return DatabaseService.songDao.searchSongs(query);
});

// Current queue provider
final queueProvider = Provider<List<Song>>((ref) {
  return ref.watch(audioPlayerProvider).queue;
});

// Stream of current index
final playerCurrentIndexProvider = StreamProvider<int?>((ref) {
  return ref.watch(audioPlayerProvider).currentIndexStream;
});

// Current playing song provider
final currentPlayingSongProvider = Provider<Song?>((ref) {
  final playerService = ref.watch(audioPlayerProvider);
  final indexAsync = ref.watch(playerCurrentIndexProvider);
  final index = indexAsync.value ?? playerService.currentIndex;
  if (index >= 0 && index < playerService.queue.length) {
    return playerService.queue[index];
  }
  return null;
});

// Player state provider
final playerStateProvider = StreamProvider<PlayerState>((ref) {
  return ref.watch(audioPlayerProvider).playerStateStream;
});

// Current position provider
final currentPositionProvider = StreamProvider<Duration?>((ref) {
  return ref.watch(audioPlayerProvider).positionStream;
});

// Duration provider
final durationProvider = StreamProvider<Duration?>((ref) {
  return ref.watch(audioPlayerProvider).durationStream;
});

// Loop mode provider
final loopModeProvider = StreamProvider<LoopMode>((ref) {
  return ref.watch(audioPlayerProvider).player.loopModeStream;
});

// Shuffle mode provider
final shuffleProvider = StreamProvider<bool>((ref) {
  return ref.watch(audioPlayerProvider).player.shuffleModeEnabledStream;
});

// Theme mode provider (state)
final themeNotifierProvider = StateNotifierProvider<ThemeNotifier, String>((
  ref,
) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<String> {
  ThemeNotifier() : super('system') {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final theme = await DatabaseService.appSettingsDao.getThemeMode();
      state = theme;
    } catch (_) {}
  }

  Future<void> setTheme(String theme) async {
    state = theme;
    await DatabaseService.appSettingsDao.updateThemeMode(theme);
  }
}

// Favorites list provider (state)
final favoritesNotifierProvider =
    StateNotifierProvider<FavoritesNotifier, List<int>>((ref) {
      return FavoritesNotifier();
    });

class FavoritesNotifier extends StateNotifier<List<int>> {
  FavoritesNotifier() : super([]) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      state = await DatabaseService.favoriteDao.getAllFavoriteSongIds();
    } catch (_) {}
  }

  Future<void> addFavorite(int songId) async {
    await DatabaseService.favoriteDao.addFavorite(songId);
    state = [...state, songId];
  }

  Future<void> removeFavorite(int songId) async {
    await DatabaseService.favoriteDao.removeFavorite(songId);
    state = state.where((id) => id != songId).toList();
  }

  bool isFavorite(int songId) => state.contains(songId);
}

// Duration filter state: 'all', 'short' (<60s), 'medium' (60s-300s), 'long' (>300s)
final songDurationFilterProvider = StateProvider<String>((ref) => 'all');

// Folder filter state: 'all' or specific folder path
final songFolderFilterProvider = StateProvider<String>((ref) => 'all');

// Unique folders provider
final uniqueFoldersProvider = Provider<List<MapEntry<String, String>>>((ref) {
  final songsAsync = ref.watch(songsProvider);
  return songsAsync.maybeWhen(
    data: (songs) {
      final folders = <String, String>{}; // path -> name
      for (final song in songs) {
        final lastIndex = song.filePath.lastIndexOf('/');
        if (lastIndex != -1) {
          final path = song.filePath.substring(0, lastIndex);
          final name = path.substring(path.lastIndexOf('/') + 1);
          folders[path] = name.isNotEmpty ? name : 'Root';
        }
      }
      return folders.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    },
    orElse: () => [],
  );
});

// Filtered songs provider
final filteredSongsProvider = Provider<AsyncValue<List<Song>>>((ref) {
  final songsAsync = ref.watch(songsProvider);
  final durationFilter = ref.watch(songDurationFilterProvider);
  final folderFilter = ref.watch(songFolderFilterProvider);

  return songsAsync.whenData((songs) {
    var filtered = songs;

    // Filter by duration
    if (durationFilter != 'all') {
      filtered = filtered.where((song) {
        final seconds = song.duration / 1000;
        if (durationFilter == 'short') return seconds < 60;
        if (durationFilter == 'medium') return seconds >= 60 && seconds <= 300;
        if (durationFilter == 'long') return seconds > 300;
        return true;
      }).toList();
    }

    // Filter by folder
    if (folderFilter != 'all') {
      filtered = filtered.where((song) {
        final lastIndex = song.filePath.lastIndexOf('/');
        final path = lastIndex == -1 ? '' : song.filePath.substring(0, lastIndex);
        return path == folderFilter;
      }).toList();
    }

    return filtered;
  });
});


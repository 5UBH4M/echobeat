import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_service.dart';
import '../database/models/song.dart';
import '../database/models/playlist.dart';
import '../services/music_scanner_service.dart';
import '../services/audio_player_service.dart';

// Database providers
final databaseProvider = FutureProvider<void>((ref) async {
  await DatabaseService.initialize();
});

// Service providers
final musicScannerProvider = Provider((ref) => MusicScannerService());

final audioPlayerProvider = Provider((ref) => AudioPlayerService());

// Songs list provider
final songsProvider = FutureProvider<List<Song>>((ref) async {
  final songs = await DatabaseService.songDao.getAllSongs();
  final settings = await DatabaseService.appSettingsDao.getSettings();
  
  return songs.where((song) {
    if (song.duration < settings.minSongDurationMs || song.duration > settings.maxSongDurationMs) {
      return false;
    }
    
    final lastIndex = song.filePath.lastIndexOf('/');
    final path = lastIndex == -1 ? '' : song.filePath.substring(0, lastIndex);
    if (settings.excludedFolders.contains(path)) {
      return false;
    }
    
    return true;
  }).toList();
});

// Recently played songs provider
final recentlyPlayedProvider = FutureProvider<List<Song>>((ref) async {
  return DatabaseService.songDao.getRecentlyPlayed(limit: 20);
});

// Most played songs provider
final mostPlayedProvider = FutureProvider<List<Song>>((ref) async {
  return DatabaseService.songDao.getMostPlayed(limit: 20);
});

class AlbumInfo {
  final String name;
  final int songId;
  AlbumInfo(this.name, this.songId);
}

class ArtistInfo {
  final String name;
  final int songId;
  ArtistInfo(this.name, this.songId);
}

// Artists provider
final artistsProvider = FutureProvider<List<String>>((ref) async {
  return DatabaseService.songDao.getAllArtists();
});

// Artists with representative artwork provider
final artistsWithArtProvider = FutureProvider<List<ArtistInfo>>((ref) async {
  final songs = await DatabaseService.songDao.getAllSongs();
  final artistMap = <String, int>{};
  for (final song in songs) {
    if (song.artist.isNotEmpty && !artistMap.containsKey(song.artist)) {
      artistMap[song.artist] = song.id ?? 0;
    }
  }
  final artistList = artistMap.entries.map((e) => ArtistInfo(e.key, e.value)).toList();
  artistList.sort((a, b) => a.name.compareTo(b.name));
  return artistList;
});

// Albums provider
final albumsProvider = FutureProvider<List<String>>((ref) async {
  return DatabaseService.songDao.getAllAlbums();
});

// Albums with representative artwork provider
final albumsWithArtProvider = FutureProvider<List<AlbumInfo>>((ref) async {
  final songs = await DatabaseService.songDao.getAllSongs();
  final albumMap = <String, int>{};
  for (final song in songs) {
    if (song.album.isNotEmpty && !albumMap.containsKey(song.album)) {
      albumMap[song.album] = song.id ?? 0;
    }
  }
  final albumList = albumMap.entries.map((e) => AlbumInfo(e.key, e.value)).toList();
  albumList.sort((a, b) => a.name.compareTo(b.name));
  return albumList;
});

// Songs by artist provider
final songsByArtistProvider = FutureProvider.family<List<Song>, String>((ref, artistName) async {
  return DatabaseService.songDao.getSongsByArtist(artistName);
});

// Songs by album provider
final songsByAlbumProvider = FutureProvider.family<List<Song>, String>((ref, albumName) async {
  return DatabaseService.songDao.getSongsByAlbum(albumName);
});

// Genres provider
final genresProvider = FutureProvider<List<String>>((ref) async {
  return DatabaseService.songDao.getAllGenres();
});

// Favorites provider
final favoritesProvider = FutureProvider<List<int>>((ref) async {
  return DatabaseService.favoriteDao.getAllFavoriteSongIds();
});

// App settings provider
final appSettingsProvider = FutureProvider((ref) async {
  return DatabaseService.appSettingsDao.getSettings();
});

// All folders provider (unfiltered)
final allFoldersProvider = FutureProvider<List<String>>((ref) async {
  final songs = await DatabaseService.songDao.getAllSongs();
  final folders = <String>{};
  for (final song in songs) {
    final lastIndex = song.filePath.lastIndexOf('/');
    if (lastIndex != -1) {
      folders.add(song.filePath.substring(0, lastIndex));
    }
  }
  return folders.toList()..sort();
});

// Theme mode provider
final themeModeProvider = FutureProvider<String>((ref) async {
  return DatabaseService.appSettingsDao.getThemeMode();
});

// Playlists list provider
final playlistsProvider = FutureProvider<List<Playlist>>((ref) async {
  return DatabaseService.playlistDao.getAllPlaylists();
});

// Single playlist provider
final playlistProvider = FutureProvider.family<Playlist?, int>((ref, id) async {
  return DatabaseService.playlistDao.getPlaylistById(id);
});

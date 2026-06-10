import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/exceptions/app_exceptions.dart';
import '../database/models/song.dart';
import '../database/database_service.dart';

class MusicScannerService {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<bool> requestPermissions() async {
    // Request notification permission for Android 13+ background audio notifications
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // Check if either audio or storage permission is already granted.
    if (await Permission.audio.isGranted || await Permission.storage.isGranted) {
      return true;
    }

    // Request both permissions (permission_handler handles this gracefully).
    final statuses = await [
      Permission.audio,
      Permission.storage,
    ].request();

    return statuses[Permission.audio]?.isGranted == true ||
           statuses[Permission.storage]?.isGranted == true;
  }

  Future<List<Song>> scanLocalMusic() async {
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw PermissionDeniedException('Audio permission denied');
      }

      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.DISPLAY_NAME,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
      );

      final scannedSongs = <Song>[];
      final existingSongsList = await DatabaseService.songDao.getAllSongs();
      final existingSongsMap = {for (final s in existingSongsList) s.id: s};

      for (final song in songs) {
        try {
          final existing = existingSongsMap[song.id];
          if (existing != null) {
            // Update existing song with any new metadata
            existing.title = song.displayName;
            existing.artist = song.artist ?? 'Unknown';
            existing.album = song.album ?? 'Unknown';
            existing.genre = song.genre ?? 'Unknown';
            existing.duration = song.duration ?? 0;
            existing.fileSize = song.size;
            existing.filePath = song.data; // Crucial for folder path
            existing.displayName = song.displayName;
            existing.dateModified = song.dateModified;
            scannedSongs.add(existing);
          } else {
            // Add new song
            final audioSong = Song()
              ..id = song.id
              ..title = song.displayName
              ..artist = song.artist ?? 'Unknown'
              ..album = song.album ?? 'Unknown'
              ..genre = song.genre ?? 'Unknown'
              ..duration = song.duration ?? 0
              ..fileSize = song.size
              ..filePath = song.data // Crucial for folder path
              ..displayName = song.displayName
              ..dateModified = song.dateModified
              ..playCount = 0;

            scannedSongs.add(audioSong);
          }
        } catch (e) {
          // Skip songs that fail to parse
          continue;
        }
      }

      // Save to database
      if (scannedSongs.isNotEmpty) {
        // Delete songs that are no longer on the device
        final currentIds = scannedSongs.map((s) => s.id).toSet();
        final idsToDelete = existingSongsList.map((s) => s.id!).where((id) => !currentIds.contains(id)).toList();
        
        await DatabaseService.songDao.isar.writeTxn(() async {
          await DatabaseService.songDao.isar.songs.putAll(scannedSongs);
          if (idsToDelete.isNotEmpty) {
            await DatabaseService.songDao.isar.songs.deleteAll(idsToDelete);
          }
        });
        
        await DatabaseService.appSettingsDao.updateLastScannedDate(
          DateTime.now().millisecondsSinceEpoch,
        );
      }

      return scannedSongs;
    } catch (e) {
      if (e is PermissionDeniedException) rethrow;
      throw AudioLoadException('Failed to scan music: $e');
    }
  }

  Future<List<Song>> getLocalSongs() async {
    return DatabaseService.songDao.getAllSongs();
  }

  Future<void> rescanLibrary() async {
    await scanLocalMusic();
  }
}

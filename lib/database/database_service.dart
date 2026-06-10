import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'models/app_settings.dart';
import 'models/favorite.dart';
import 'models/playlist.dart';
import 'models/song.dart';
import 'daos/app_settings_dao.dart';
import 'daos/favorite_dao.dart';
import 'daos/playlist_dao.dart';
import 'daos/song_dao.dart';

class DatabaseService {
  static Isar? _isar;

  static SongDao? _songDao;
  static PlaylistDao? _playlistDao;
  static FavoriteDao? _favoriteDao;
  static AppSettingsDao? _appSettingsDao;

  static Future<void> initialize() async {
    if (_isar != null) return; // Prevent re-initialization error

    // Double check with Isar.getInstance() in case it was opened elsewhere
    final existingInstance = Isar.getInstance();
    if (existingInstance != null) {
      _isar = existingInstance;
      _songDao = SongDao(_isar!);
      _playlistDao = PlaylistDao(_isar!);
      _favoriteDao = FavoriteDao(_isar!);
      _appSettingsDao = AppSettingsDao(_isar!);
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open([
      SongSchema,
      PlaylistSchema,
      FavoriteSchema,
      AppSettingsSchema,
    ], directory: dir.path);

    _songDao = SongDao(_isar!);
    _playlistDao = PlaylistDao(_isar!);
    _favoriteDao = FavoriteDao(_isar!);
    _appSettingsDao = AppSettingsDao(_isar!);
  }

  static Isar get isar {
    if (_isar == null) {
      throw StateError('DatabaseService has not been initialized. Call initialize() first.');
    }
    return _isar!;
  }

  static SongDao get songDao {
    if (_songDao == null) {
      throw StateError('DatabaseService has not been initialized. Call initialize() first.');
    }
    return _songDao!;
  }

  static PlaylistDao get playlistDao {
    if (_playlistDao == null) {
      throw StateError('DatabaseService has not been initialized. Call initialize() first.');
    }
    return _playlistDao!;
  }

  static FavoriteDao get favoriteDao {
    if (_favoriteDao == null) {
      throw StateError('DatabaseService has not been initialized. Call initialize() first.');
    }
    return _favoriteDao!;
  }

  static AppSettingsDao get appSettingsDao {
    if (_appSettingsDao == null) {
      throw StateError('DatabaseService has not been initialized. Call initialize() first.');
    }
    return _appSettingsDao!;
  }

  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
    _songDao = null;
    _playlistDao = null;
    _favoriteDao = null;
    _appSettingsDao = null;
  }
}

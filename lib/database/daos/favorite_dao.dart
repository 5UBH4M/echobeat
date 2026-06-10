import 'package:isar/isar.dart';
import '../models/favorite.dart';

class FavoriteDao {
  final Isar isar;

  FavoriteDao(this.isar);

  Future<void> addFavorite(int songId) async {
    final existing = await isar.favorites
        .filter()
        .songIdEqualTo(songId)
        .findFirst();
    if (existing == null) {
      final favorite = Favorite()
        ..songId = songId
        ..addedDate = DateTime.now().millisecondsSinceEpoch;
      await isar.writeTxn(() => isar.favorites.put(favorite));
    }
  }

  Future<void> removeFavorite(int songId) async {
    final favorite = await isar.favorites
        .filter()
        .songIdEqualTo(songId)
        .findFirst();
    if (favorite != null) {
      await isar.writeTxn(() => isar.favorites.delete(favorite.id!));
    }
  }

  Future<bool> isFavorite(int songId) async {
    final favorite = await isar.favorites
        .filter()
        .songIdEqualTo(songId)
        .findFirst();
    return favorite != null;
  }

  Future<List<int>> getAllFavoriteSongIds() async {
    final favorites = await isar.favorites.where().findAll();
    return favorites.map((f) => f.songId).toList();
  }

  Future<List<Favorite>> getAllFavorites() => isar.favorites.where().findAll();

  Future<int> getFavoriteCount() => isar.favorites.count();

  Future<void> clearAllFavorites() =>
      isar.writeTxn(() => isar.favorites.clear());
}

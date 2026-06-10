import 'package:isar/isar.dart';
import '../models/song.dart';

class SongDao {
  final Isar isar;

  SongDao(this.isar);

  Future<void> insertSongs(List<Song> songs) =>
      isar.writeTxn(() => isar.songs.putAll(songs));

  Future<void> insertSong(Song song) =>
      isar.writeTxn(() => isar.songs.put(song));

  Future<void> deleteSong(int id) => isar.writeTxn(() => isar.songs.delete(id));

  Future<void> deleteSongByPath(String filePath) async {
    final song = await isar.songs
        .filter()
        .filePathEqualTo(filePath)
        .findFirst();
    if (song != null) {
      await isar.writeTxn(() => isar.songs.delete(song.id!));
    }
  }

  Future<void> deleteAllSongs() => isar.writeTxn(() => isar.songs.clear());

  Future<List<Song>> getAllSongs() => isar.songs.where().findAll();

  Future<List<Song>> getSongsByArtist(String artist) =>
      isar.songs.filter().artistEqualTo(artist).findAll();

  Future<List<Song>> getSongsByAlbum(String album) =>
      isar.songs.filter().albumEqualTo(album).findAll();

  Future<List<Song>> getSongsByGenre(String genre) =>
      isar.songs.filter().genreEqualTo(genre).findAll();

  Future<List<String>> getAllArtists() async {
    final songs = await isar.songs.where().findAll();
    final artists = <String>{};
    for (final song in songs) {
      if (song.artist.isNotEmpty) {
        artists.add(song.artist);
      }
    }
    return artists.toList()..sort();
  }

  Future<List<String>> getAllAlbums() async {
    final songs = await isar.songs.where().findAll();
    final albums = <String>{};
    for (final song in songs) {
      if (song.album.isNotEmpty) {
        albums.add(song.album);
      }
    }
    return albums.toList()..sort();
  }

  Future<List<String>> getAllGenres() async {
    final songs = await isar.songs.where().findAll();
    final genres = <String>{};
    for (final song in songs) {
      if (song.genre != null && song.genre!.isNotEmpty) {
        genres.add(song.genre!);
      }
    }
    return genres.toList()..sort();
  }

  Future<Song?> getSongById(int id) => isar.songs.get(id);

  Future<Song?> getSongByPath(String filePath) =>
      isar.songs.filter().filePathEqualTo(filePath).findFirst();

  Future<int> getTotalSongCount() => isar.songs.count();

  Future<void> updateLastPlayed(int songId) async {
    final song = await isar.songs.get(songId);
    if (song != null) {
      song
        ..lastPlayedDate = DateTime.now().millisecondsSinceEpoch
        ..playCount = (song.playCount) + 1;
      await isar.writeTxn(() => isar.songs.put(song));
    }
  }

  Future<List<Song>> getRecentlyPlayed({int limit = 20}) async {
    return isar.songs
        .filter()
        .lastPlayedDateIsNotNull()
        .sortByLastPlayedDateDesc()
        .limit(limit)
        .findAll();
  }

  Future<List<Song>> getMostPlayed({int limit = 20}) async {
    return isar.songs.where().sortByPlayCountDesc().limit(limit).findAll();
  }

  Future<List<Song>> searchSongs(String query) async {
    return isar.songs
        .filter()
        .group(
          (q) => q
              .titleContains(query, caseSensitive: false)
              .or()
              .artistContains(query, caseSensitive: false)
              .or()
              .albumContains(query, caseSensitive: false),
        )
        .findAll();
  }
}

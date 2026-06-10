import 'package:isar/isar.dart';
import '../models/playlist.dart';

class PlaylistDao {
  final Isar isar;

  PlaylistDao(this.isar);

  Future<void> createPlaylist(Playlist playlist) =>
      isar.writeTxn(() => isar.playlists.put(playlist));

  Future<void> updatePlaylist(Playlist playlist) =>
      isar.writeTxn(() => isar.playlists.put(playlist));

  Future<void> deletePlaylist(int id) =>
      isar.writeTxn(() => isar.playlists.delete(id));

  Future<List<Playlist>> getAllPlaylists() => isar.playlists.where().findAll();

  Future<Playlist?> getPlaylistById(int id) => isar.playlists.get(id);

  Future<Playlist?> getPlaylistByName(String name) =>
      isar.playlists.filter().nameEqualTo(name).findFirst();

  Future<void> addSongToPlaylist(int playlistId, int songId) async {
    final playlist = await isar.playlists.get(playlistId);
    if (playlist != null && !playlist.songIds.contains(songId)) {
      playlist.songIds.add(songId);
      playlist.modifiedDate = DateTime.now().millisecondsSinceEpoch;
      await isar.writeTxn(() => isar.playlists.put(playlist));
    }
  }

  Future<void> removeSongFromPlaylist(int playlistId, int songId) async {
    final playlist = await isar.playlists.get(playlistId);
    if (playlist != null) {
      playlist.songIds.remove(songId);
      playlist.modifiedDate = DateTime.now().millisecondsSinceEpoch;
      await isar.writeTxn(() => isar.playlists.put(playlist));
    }
  }

  Future<void> addSongsToPlaylist(int playlistId, List<int> songIds) async {
    final playlist = await isar.playlists.get(playlistId);
    if (playlist != null) {
      for (final songId in songIds) {
        if (!playlist.songIds.contains(songId)) {
          playlist.songIds.add(songId);
        }
      }
      playlist.modifiedDate = DateTime.now().millisecondsSinceEpoch;
      await isar.writeTxn(() => isar.playlists.put(playlist));
    }
  }

  Future<int> getPlaylistSongCount(int playlistId) async {
    final playlist = await isar.playlists.get(playlistId);
    return playlist?.songIds.length ?? 0;
  }
}
